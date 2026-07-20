using System;
using System.Data;
using System.Web.UI;
using System.Web.UI.WebControls;
using RetailITPortal.App_Code;

public partial class MeetingMinutes_MeetingList : Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
        try
        {
            AuthHelper.RequireAuth(this);

            if (!IsPostBack)
            {
                LoadDropdowns();
                LoadMeetings();
            }
        }
        catch (Exception ex)
        {
            Response.Write("<h2>ERROR:</h2>");
            Response.Write(ex.Message);
            Response.Write("<br/><br/>");
            Response.Write(ex.StackTrace);
        }
    }

    private void LoadDropdowns()
    {
        // ================= STAGES =================

        DataTable stages =
            DatabaseHelper.ExecuteDataTable(
            @"SELECT StageID, StageName
              FROM WorkflowStages
              WHERE WorkflowTypeID = 3
              ORDER BY StageOrder");

        ddlStage.DataSource = stages;
        ddlStage.DataTextField = "StageName";
        ddlStage.DataValueField = "StageID";
        ddlStage.DataBind();

        ddlStage.Items.Insert(
            0,
            new ListItem("All Stages", ""));

        // ================= DEPARTMENTS =================

        
DataTable depts =
    DatabaseHelper.ExecuteDataTable(
    @"SELECT DISTINCT DepartmentName
      FROM Departments
      ORDER BY DepartmentName");

        ddlDept.DataSource = depts;

        ddlDept.DataTextField = "DepartmentName";

        ddlDept.DataValueField = "DepartmentName";

        ddlDept.DataBind();



        ddlDept.Items.Insert(
            0,
            new ListItem("All Departments", ""));
    }

    private void LoadMeetings()
    {
        int userId = AuthHelper.GetCurrentUserId(Session);
        bool isAdmin = userId == 1;

        string sql = @"
SELECT
    m.MeetingID,
    m.MeetingNumber,
    m.MeetingTitle AS Title,
    m.MeetingDate,
    ws.StageName,
    ws.StageColor,
    u.FullName AS OrganizerName,

    (
        SELECT COUNT(*)
        FROM MeetingAttendees
        WHERE MeetingID = m.MeetingID
    ) AS AttendeesCount,

   (
    SELECT COUNT(*)
    FROM MeetingActionItems
    WHERE MeetingID = m.MeetingID
      AND Status <> 'Completed'
) AS ActionItemsCount

FROM Meetings m

LEFT JOIN WorkflowStages ws
    ON m.CurrentStageID = ws.StageID

LEFT JOIN Users u
    ON m.OrganizedBy = u.UserID

WHERE 1=1";
        if (!isAdmin)
        {
            sql += @"
    AND
    (
        m.CreatedBy = " + userId + @"
        OR
        m.OrganizedBy = " + userId + @"
        OR
        EXISTS
        (
            SELECT 1
            FROM MeetingAttendees ma
            WHERE ma.MeetingID = m.MeetingID
            AND ma.UserID = " + userId + @"
        )
    )";
        }

        // ================= FILTERS =================

        if (!string.IsNullOrEmpty(ddlStage.SelectedValue))
        {
            sql += " AND m.CurrentStageID = " + ddlStage.SelectedValue;
        }

        if (!string.IsNullOrEmpty(ddlDept.SelectedValue))
        {
            sql += " AND m.DepartmentName = '" +
        ddlDept.SelectedValue.Replace("'", "''") +
        "'";
        }

        if (!string.IsNullOrEmpty(txtFrom.Text))
        {
            sql +=
                " AND CONVERT(date,m.MeetingDate) >= CONVERT(date,'" +
                txtFrom.Text +
                "')";
        }

        if (!string.IsNullOrEmpty(txtSearch.Text.Trim()))
        {
            string search =
                txtSearch.Text.Trim().Replace("'", "''");

            sql +=
                " AND (" +
                "m.MeetingTitle LIKE '%" + search + "%'" +
                " OR " +
                "m.MeetingNumber LIKE '%" + search + "%'" +
                ")";
        }

        sql += " ORDER BY m.MeetingDate DESC";

        DataTable dt =
            DatabaseHelper.ExecuteDataTable(sql);

        gvMeetings.DataSource = dt;
        gvMeetings.DataBind();

        lblCount.Text =
            dt.Rows.Count + " meeting(s)";
    }

    protected void btnFilter_Click(
        object sender,
        EventArgs e)
    {
        LoadMeetings();
    }

    protected void btnReset_Click(
        object sender,
        EventArgs e)
    {
        ddlStage.SelectedIndex = 0;
        ddlDept.SelectedIndex = 0;

        txtFrom.Text = "";
        txtSearch.Text = "";

        LoadMeetings();
    }
}

