using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Text;
using System.Web.UI;
using RetailITPortal.App_Code;

public partial class Dashboard_Dashboard : Page
{
    public string CRStageLabels = "[]";
    public string CRStageData = "[]";
    public string CRStageColors = "[]";
    public string WeeklyLabels = "[]";
    public string WeeklyCRData = "[]";
    public string WeeklyTaskData = "[]";
    protected void Page_Load(object sender, EventArgs e)
    {
        try
        {
            AuthHelper.RequireAuth(this);   

            if (!IsPostBack)
            {
                LoadDashboard();
            }
        }
        catch (Exception ex)
        {
            Response.Write("<h2 style='color:red'>" + ex.ToString() + "</h2>");
        }
    }

    private void LoadDashboard()
    {
        int userId = AuthHelper.GetCurrentUserId(Session);
        bool isAdmin = userId == 1;

        // ── Stat counters ─────────────────────────────────────────
        var summary = DatabaseHelper.ExecuteStoredProc("sp_GetDashboardSummary",
            new List<SqlParameter> { DatabaseHelper.Param("@UserID", userId) });

        foreach (DataRow row in summary.Rows)
        {
            switch (row["Metric"].ToString())
            {
                case "OpenCRs":         lblOpenCRs.Text       = row["Value"].ToString(); break;
                case "MyTasks":         lblMyTasks.Text       = row["Value"].ToString(); break;
                case "OverdueTasks":    lblOverdue.Text       = row["Value"].ToString(); break;
                case "OpenMeetings":    lblMeetings.Text      = row["Value"].ToString(); break;
                case "OpenDiscussions": lblDiscussions.Text   = row["Value"].ToString(); break;
            }
        }

        // Stores rolled out
        var storesLive = DatabaseHelper.ExecuteScalar(@"
            SELECT COUNT(DISTINCT srt.StoreID)
            FROM StoreRolloutTracking srt
            JOIN RolloutStages rs ON srt.CurrentStageID = rs.RolloutStageID
            WHERE rs.IsFinal = 1");
        if (storesLive != null)
            lblStoresRolled.Text = storesLive.ToString();
        else
            lblStoresRolled.Text = "0";

        // ── My Tasks grid ─────────────────────────────────────────
        var tasks = DatabaseHelper.ExecuteDataTable(@"
            SELECT TOP 10 t.TaskID, t.TaskNumber, t.TaskTitle, t.Priority, t.DueDate,
                   ws.StageName, ws.StageColor
            FROM Tasks t
            JOIN WorkflowStages ws ON t.CurrentStageID = ws.StageID
           WHERE
(
    EXISTS
    (
        SELECT 1
        FROM TaskAssignments ta
        WHERE ta.TaskID = t.TaskID
        AND ta.UserID = @uid
    )

    OR

    EXISTS
    (
        SELECT 1
        FROM SubTasks st
        WHERE st.TaskID = t.TaskID
        AND st.AssignedTo = @uid
    )
)

AND t.IsActive = 1
AND ws.IsFinal = 0
            ORDER BY CASE t.Priority WHEN 'Critical' THEN 1 WHEN 'High' THEN 2
                     WHEN 'Medium' THEN 3 ELSE 4 END, t.DueDate",
            new List<SqlParameter> { DatabaseHelper.Param("@uid", userId) });
        gvMyTasks.DataSource = tasks;
        gvMyTasks.DataBind();
        LoadTeamWork(userId);

        // ── Recent CRs grid ───────────────────────────────────────
        var crQuery = AuthHelper.IsProjectManager(Session)
            ? @"SELECT TOP 10 cr.CRID, cr.CRNumber, cr.CRTitle, cr.Priority,
                       cr.ApplicationName, ws.StageName, ws.StageColor
                FROM ChangeRequests cr JOIN WorkflowStages ws ON cr.CurrentStageID=ws.StageID
                WHERE cr.IsActive=1 ORDER BY cr.CreatedOn DESC"
            : @"SELECT TOP 10 cr.CRID, cr.CRNumber, cr.CRTitle, cr.Priority,
                       cr.ApplicationName, ws.StageName, ws.StageColor
                FROM ChangeRequests cr JOIN WorkflowStages ws ON cr.CurrentStageID=ws.StageID
                WHERE cr.IsActive=1 AND cr.AssignedTo=@uid ORDER BY cr.CreatedOn DESC";

        var crParams = AuthHelper.IsProjectManager(Session)
            ? null
            : new List<SqlParameter> { DatabaseHelper.Param("@uid", userId) };
        var crs = DatabaseHelper.ExecuteDataTable(crQuery, crParams);
        gvRecentCRs.DataSource = crs;
        gvRecentCRs.DataBind();

        // ── Meetings ──────────────────────────────────────────────
        string meetingQuery = isAdmin
 ? @"
SELECT TOP 6 m.MeetingID, m.MeetingNumber, m.MeetingTitle, m.MeetingDate,
      (SELECT COUNT(*)
 FROM MeetingActionItems
 WHERE MeetingID = m.MeetingID
 AND Status <> 'Completed') AS OpenActions
FROM Meetings m
JOIN WorkflowStages ws ON m.CurrentStageID = ws.StageID
WHERE m.IsActive=1
AND ws.IsFinal=0
ORDER BY m.MeetingDate DESC"
 : @"
SELECT TOP 6 m.MeetingID, m.MeetingNumber, m.MeetingTitle, m.MeetingDate,
      (SELECT COUNT(*)
 FROM MeetingActionItems
 WHERE MeetingID = m.MeetingID
 AND Status <> 'Completed') AS OpenActions
FROM Meetings m
JOIN WorkflowStages ws ON m.CurrentStageID = ws.StageID
WHERE m.IsActive=1
AND ws.IsFinal=0
AND
(
    m.OrganizedBy = @uid

    OR

    m.CreatedBy = @uid

    OR

    EXISTS
    (
        SELECT 1
        FROM MeetingAttendees ma
        WHERE ma.MeetingID = m.MeetingID
        AND ma.UserID = @uid
    )
)ORDER BY m.MeetingDate DESC";

        var meetings = DatabaseHelper.ExecuteDataTable(
            meetingQuery,
            isAdmin ? null :
            new List<SqlParameter>
            {
        DatabaseHelper.Param("@uid", userId)
            });

        gvMeetings.DataSource = meetings;
        gvMeetings.DataBind();

        // ── Discussions ───────────────────────────────────────────
        string discussionQuery = isAdmin
        ? @"
SELECT TOP 6
    d.DiscussionID,
    d.DiscNumber,
    d.DiscTitle,
    d.Category,
    d.CreatedOn,
    ws.StageName,
    ws.StageColor
FROM Discussions d
JOIN WorkflowStages ws
    ON d.CurrentStageID = ws.StageID
WHERE d.IsActive = 1
AND ws.IsFinal = 0
ORDER BY d.CreatedOn DESC"

        : @"
SELECT TOP 6
    d.DiscussionID,
    d.DiscNumber,
    d.DiscTitle,
    d.Category,
 d.CreatedOn,
    ws.StageName,
    ws.StageColor
FROM Discussions d
JOIN WorkflowStages ws
    ON d.CurrentStageID = ws.StageID
WHERE d.IsActive = 1
AND ws.IsFinal = 0
AND
(
    d.CreatedBy = @uid

    OR

    EXISTS
    (
        SELECT 1
        FROM DiscussionParticipants dp
        WHERE dp.DiscussionID = d.DiscussionID
        AND dp.UserID = @uid
    )

    OR

    EXISTS
    (
        SELECT 1
        FROM DiscussionReplies dr
        WHERE dr.DiscussionID = d.DiscussionID
        AND dr.RepliedByID = @uid
    )
)
ORDER BY d.CreatedOn DESC";

        var discs = DatabaseHelper.ExecuteDataTable(
            discussionQuery,
            isAdmin ? null :
            new List<SqlParameter>
            {
        DatabaseHelper.Param("@uid", userId)
            });

        gvDiscussions.DataSource = discs;
        gvDiscussions.DataBind();

        // ── Rollout summary ───────────────────────────────────────
        var rollout = DatabaseHelper.ExecuteDataTable(@"
            SELECT rs.StageName, rs.StageColor, COUNT(srt.TrackingID) AS StoreCount
            FROM RolloutStages rs
            LEFT JOIN StoreRolloutTracking srt ON rs.RolloutStageID = srt.CurrentStageID
            GROUP BY rs.StageName, rs.StageColor, rs.StageOrder
            HAVING COUNT(srt.TrackingID) > 0
            ORDER BY rs.StageOrder");
        if (rollout.Rows.Count > 0)
        {
            rptRolloutSummary.DataSource = rollout;
            rptRolloutSummary.DataBind();
        }
        else lblNoRollout.Visible = true;

        // ── CR Stage Chart ────────────────────────────────────────
        var crStages = DatabaseHelper.ExecuteDataTable(@"
            SELECT ws.StageName, ws.StageColor, COUNT(cr.CRID) AS Cnt
            FROM WorkflowStages ws
            LEFT JOIN ChangeRequests cr ON ws.StageID=cr.CurrentStageID AND cr.IsActive=1
            JOIN WorkflowTypes wt ON ws.WorkflowTypeID=wt.WorkflowTypeID
            WHERE wt.TypeCode='CR' AND ws.IsFinal=0 AND ws.IsActive=1
            GROUP BY ws.StageName, ws.StageColor, ws.StageOrder
            HAVING COUNT(cr.CRID) > 0
            ORDER BY ws.StageOrder");
        string lbl;
        string dat;
        string col;

        BuildChartData(crStages, "StageName", "StageColor", "Cnt",
            out lbl, out dat, out col);

        CRStageLabels = lbl;
        CRStageData = dat;
        CRStageColors = col;
        CRStageLabels = lbl; CRStageData = dat; CRStageColors = col;

        // ── Weekly Activity Chart ─────────────────────────────────
        BuildWeeklyChart();
    }

    private void BuildWeeklyChart()
    {
        var labels = new StringBuilder("[");
        var crData = new StringBuilder("[");
        var tkData = new StringBuilder("[");
        for (int i = 6; i >= 0; i--)
        {
            var d = DateTime.Today.AddDays(-i);
            labels.Append("'" + d.ToString("ddd dd/MM") + "',");

            var crc = DatabaseHelper.ExecuteScalar(
                "SELECT COUNT(*) FROM CRStatusHistory WHERE CAST(ChangedOn AS DATE)=@d",
                new List<SqlParameter> { DatabaseHelper.Param("@d", d.ToString("yyyy-MM-dd")) });
            crData.Append((crc ?? 0) + ",");

            var tkc = DatabaseHelper.ExecuteScalar(
                "SELECT COUNT(*) FROM TaskStatusHistory WHERE CAST(ChangedOn AS DATE)=@d AND ToStageID IN (SELECT StageID FROM WorkflowStages WHERE IsFinal=1)",
                new List<SqlParameter> { DatabaseHelper.Param("@d", d.ToString("yyyy-MM-dd")) });
            tkData.Append((tkc ?? 0) + ",");
        }
        WeeklyLabels   = labels.ToString().TrimEnd(',') + "]";
        WeeklyCRData   = crData.ToString().TrimEnd(',') + "]";
        WeeklyTaskData = tkData.ToString().TrimEnd(',') + "]";
    }

    private void BuildChartData(
     DataTable dt,
     string labelCol,
     string colorCol,
     string dataCol,
     out string labels,
     out string data,
     out string colors)
    {
        StringBuilder l = new StringBuilder("[");
        StringBuilder d = new StringBuilder("[");
        StringBuilder c = new StringBuilder("[");

        foreach (DataRow row in dt.Rows)
        {
            l.Append("'" + row[labelCol].ToString().Replace("'", "\\'") + "',");
            d.Append(row[dataCol].ToString() + ",");
            c.Append("'" + row[colorCol].ToString() + "',");
        }

        labels = l.ToString().TrimEnd(',') + "]";
        data = d.ToString().TrimEnd(',') + "]";
        colors = c.ToString().TrimEnd(',') + "]";
    }

    protected bool IsOverdue(object dueDate)
    {
        if (dueDate == DBNull.Value || dueDate == null) return false;
        return Convert.ToDateTime(dueDate).Date < DateTime.Today;
    }
    private void LoadTeamWork(int userId)
    {
        string sql = @"
SELECT
    t.TaskID,
    t.TaskNumber,
t.TaskTitle,
    u.FullName AS AssignedToName,
    st.SubTaskTitle,
    st.DueDate,
    st.Status
FROM Tasks t

INNER JOIN TaskAssignments ta
    ON ta.TaskID = t.TaskID

INNER JOIN SubTasks st
    ON st.TaskID = t.TaskID

LEFT JOIN Users u
    ON u.UserID = st.AssignedTo

WHERE
    ta.UserID = @UserID
    AND st.IsActive = 1

ORDER BY
    t.TaskID DESC,
    st.SubTaskID ASC";
        DataTable dt = DatabaseHelper.ExecuteDataTable(
            sql,
            new List<SqlParameter>
            {
            DatabaseHelper.Param("@UserID", userId)
            });

        gvTeamWork.DataSource = dt;
        gvTeamWork.DataBind();
    }
}
