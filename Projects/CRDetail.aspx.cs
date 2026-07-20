using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using RetailITPortal.App_Code;

public partial class Projects_CRDetail : Page
{
    public int CRID { get; private set; }
    private int _currentStageId;

    protected void Page_Load(object sender, EventArgs e)
    {
        AuthHelper.RequireAuth(this);

        CRID = Utilities.SafeInt(Request.QueryString["id"], 0);

        if (CRID == 0)
            Response.Redirect("ChangeRequestList.aspx");

        if (!IsPostBack)
        {
            LoadDetail();

            string tab = Request.QueryString["tab"];

            if (!string.IsNullOrEmpty(tab))
            {
                ViewState["ActiveTab"] = tab;
            }
        }
    }

    private void LoadDetail()
    {
        var dt = DatabaseHelper.ExecuteDataTable(@"
            SELECT cr.*, ws.StageName, ws.StageColor, ws.IsFinal,
                   ua.FullName AS AssigneeName, ur.FullName AS RequesterName,
                   d.DepartmentName, p.ProjectTitle,
                   cr.ModifiedOn AS LastUpdated
            FROM ChangeRequests cr
            JOIN WorkflowStages ws ON cr.CurrentStageID = ws.StageID
            LEFT JOIN Users ua    ON cr.AssignedTo   = ua.UserID
            LEFT JOIN Users ur    ON cr.RequestedBy  = ur.UserID
            LEFT JOIN Departments d ON cr.RequestedByDept = d.DepartmentID
            LEFT JOIN Projects p    ON cr.ProjectID = p.ProjectID
            WHERE cr.CRID = @id",
            new List<SqlParameter> { DatabaseHelper.Param("@id", CRID) });

        if (dt.Rows.Count == 0) { Response.Redirect("ChangeRequestList.aspx"); return; }

        var row = dt.Rows[0];
        _currentStageId = Utilities.SafeInt(row["CurrentStageID"], 0);

        lblCRNumber.Text = lblCRNum2.Text = row["CRNumber"].ToString();
        lblTitle.Text    = Server.HtmlEncode(row["CRTitle"].ToString());
        lblApp.Text      = row["ApplicationName"].ToString();
        lblAppType.Text  = row["ApplicationType"].ToString();
        spnPriority.InnerText = row["Priority"].ToString();
        spnPriority.Attributes["class"] += " bg-" +
     Utilities.GetPriorityBadge(row["Priority"].ToString());
        lblDept.Text      = row["DepartmentName"].ToString();
        lblRequester.Text = row["RequesterName"].ToString();
        lblAssignee.Text  = row["AssigneeName"].ToString();
        lblProject.Text   = row["ProjectTitle"].ToString();
        lblDelivery.Text  = Utilities.FormatDate(row["PlannedDelivery"]);
        lblActualDel.Text = Utilities.FormatDate(row["ActualDelivery"]);
        lblEstHrs.Text    = Utilities.SafeDecimal(row["EstimatedHours"], 0) > 0 ? row["EstimatedHours"] + "h" : "-";
        lblActHrs.Text    = Utilities.SafeDecimal(row["ActualHours"], 0) > 0 ? row["ActualHours"] + "h" : "-";
        lblDescription.Text = Server.HtmlEncode(row["Description"].ToString());
        lblLastUpdated.Text = Utilities.FormatDateTime(row["LastUpdated"]);

        spnCurrentStage.InnerText = row["StageName"].ToString();
        spnCurrentStage.Style["background"] = row["StageColor"].ToString();
        spnCurrentStage.Style["color"] = "#fff";

        // Next stage buttons
        var isFinal = Convert.ToBoolean(row["IsFinal"]);
        if (!isFinal)
        {
            var nextStages = WorkflowHelper.GetNextStages(_currentStageId, AuthHelper.GetCurrentRoles(Session));
            rptNextStages.DataSource = nextStages;
            rptNextStages.DataBind();
        }
        else lblNoTransition.Visible = true;
        // Application Details Summary
        LoadApplicationSummary();
        // Bugs
        LoadBugs();
        LoadComments();
        LoadTimeLogs();
        LoadHistory();
    }

    private void LoadApplicationSummary()
    {
        DataTable dt = DatabaseHelper.ExecuteDataTable(@"
SELECT
    ApplicationName,
    ModuleName,
    SubModuleName,
    HostedServer,
    DatabaseServer,
    SchemaName
FROM ChangeRequestApplications
WHERE CRID = @CRID
ORDER BY
    ApplicationName,
    ModuleName,
    SubModuleName",
        new List<SqlParameter>
        {
        DatabaseHelper.Param("@CRID", CRID)
        });

        gvApplicationSummary.DataSource = dt;
        gvApplicationSummary.DataBind();
    }

    private void LoadBugs()
    {
        var dt = DatabaseHelper.ExecuteDataTable(@"
        SELECT
  t.TaskID,
            t.TaskNumber AS BugNumber,
            t.TaskTitle AS BugTitle,
            t.Priority AS Severity,
            t.WorkItemType AS BugType,
            ws.StageName AS Status,
            u.FullName AS AssigneeName,
            t.CreatedOn AS ReportedOn
        FROM Tasks t
        LEFT JOIN Users u
            ON t.AssignedTo = u.UserID
        LEFT JOIN WorkflowStages ws
            ON t.CurrentStageID = ws.StageID
        WHERE t.CRID = @id
        AND t.WorkItemType IN ('Bug','Issue','Enhancement')
        ORDER BY t.CreatedOn DESC",
            new List<SqlParameter>
            {
            DatabaseHelper.Param("@id", CRID)
            });

        lblBugCount.Text = dt.Rows.Count.ToString();

        gvBugs.DataSource = dt;
        gvBugs.DataBind();
    }
    private void LoadComments()
    {
        var dt = DatabaseHelper.ExecuteDataTable(@"
            SELECT c.*, u.FullName AS AddedByName FROM Comments c
            JOIN Users u ON c.AddedBy=u.UserID
            WHERE c.EntityType='CR' AND c.EntityID=@id
            ORDER BY c.AddedOn",
            new List<SqlParameter> { DatabaseHelper.Param("@id", CRID) });
        rptComments.DataSource = dt;
        rptComments.DataBind();
    }

    private void LoadTimeLogs()
    {
        var dt = DatabaseHelper.ExecuteDataTable(@"
            SELECT tl.*, u.FullName AS UserName FROM TimeLogs tl
            JOIN Users u ON tl.UserID=u.UserID
            WHERE tl.EntityType='CR' AND tl.EntityID=@id
            ORDER BY tl.LogDate DESC",
            new List<SqlParameter> { DatabaseHelper.Param("@id", CRID) });
        gvTimeLogs.DataSource = dt;
        gvTimeLogs.DataBind();
    }

    private void LoadHistory()
    {
        var dt = WorkflowHelper.GetCRHistory(CRID);
        rptHistory.DataSource = dt;
        rptHistory.DataBind();
    }

    protected void btnConfirmStage_Click(object sender, EventArgs e)
    {
        int toStage = Utilities.SafeInt(hdnToStage.Value, 0);

        if (toStage == 0)
            return;

        decimal? hours = null;
        decimal h;

        if (decimal.TryParse(txtStageHours.Text.Trim(), out h))
            hours = h;

        bool ok = WorkflowHelper.MoveCRStage(
            CRID,
            toStage,
            AuthHelper.GetCurrentUserId(Session),
            txtStageNote.Text.Trim(),
            hours
        );

        Response.Redirect(
            "CRDetail.aspx?id=" + CRID +
            "&msg=" + Uri.EscapeDataString(
                ok ? "Stage updated." : "Failed."
            ) +
            "&t=" + (ok ? "success" : "danger")
        );
    }
    protected void btnAddComment_Click(object sender, EventArgs e)
    {
        if (string.IsNullOrWhiteSpace(txtComment.Text)) return;
        DatabaseHelper.ExecuteNonQuery(
            "INSERT INTO Comments(EntityType,EntityID,CommentText,AddedBy) VALUES('CR',@eid,@txt,@uid)",
            new List<SqlParameter> {
                DatabaseHelper.Param("@eid", CRID),
                DatabaseHelper.Param("@txt", txtComment.Text.Trim()),
                DatabaseHelper.Param("@uid", AuthHelper.GetCurrentUserId(Session)) });
        Response.Redirect(
      "CRDetail.aspx?id=" + CRID +
      "&tab=comments");
    }

    protected void btnSaveLog_Click(object sender, EventArgs e)
    {
        decimal h;
        if (!decimal.TryParse(txtLogHours.Text.Trim(), out h)) return;
        DatabaseHelper.ExecuteNonQuery(
            "INSERT INTO TimeLogs(EntityType,EntityID,UserID,LogDate,HoursSpent,Activity,Notes) VALUES('CR',@eid,@uid,@dt,@h,@act,@notes)",
            new List<SqlParameter> {
                DatabaseHelper.Param("@eid",   CRID),
                DatabaseHelper.Param("@uid",   AuthHelper.GetCurrentUserId(Session)),
                DatabaseHelper.Param("@dt",    txtLogDate.Text),
                DatabaseHelper.Param("@h",     h),
                DatabaseHelper.NullableParam("@act",   txtLogActivity.Text.Trim()),
                DatabaseHelper.NullableParam("@notes", txtLogNotes.Text.Trim()) });
        // Update actual hours
        DatabaseHelper.ExecuteNonQuery(
            "UPDATE ChangeRequests SET ActualHours = ISNULL(ActualHours,0) + @h WHERE CRID=@id",
            new List<SqlParameter> { DatabaseHelper.Param("@h", h), DatabaseHelper.Param("@id", CRID) });
        Response.Redirect(
    "CRDetail.aspx?id=" + CRID +
    "&tab=timelogs");
    }

    protected void btnAddBug_Click(object sender, EventArgs e)
    {
        Response.Redirect("AddBug.aspx?crid=" + CRID);
    }

    protected void btnMovePrev_Click(object sender, EventArgs e) { }

    protected string GetInitials(string name)
    {
        if (string.IsNullOrEmpty(name)) return "?";
        var parts = name.Split(' ');
        return parts.Length > 1
            ? (parts[0][0].ToString() +
   parts[parts.Length - 1][0].ToString()).ToUpper()
            : name.Substring(0, Math.Min(2, name.Length)).ToUpper();
    }
}
