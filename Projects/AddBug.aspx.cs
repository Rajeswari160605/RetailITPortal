using RetailITPortal.App_Code;

using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Runtime.InteropServices;
using System.Web.UI;

public partial class Projects_AddBug : Page
{
    private int _crID;

    protected void Page_Load(object sender, EventArgs e)
    {
        AuthHelper.RequireAuth(this);

        int.TryParse(Request.QueryString["crid"], out _crID);

        if (_crID == 0)
        {
            Response.Redirect("~/Projects/ChangeRequestList.aspx");
            return;
        }

        hfCRID.Value = _crID.ToString();
        lnkCancel.NavigateUrl = "~/Projects/CRDetail.aspx?id=" + _crID;

        if (!IsPostBack)
        {
            LoadCRInfo();
            LoadUsers();
        }
    }

    private void LoadCRInfo()
    {
        string sql = @"
            SELECT cr.CRNumber,
                   cr.CRTitle,
                   ws.StageName
            FROM ChangeRequests cr
            LEFT JOIN WorkflowStages ws
                ON cr.CurrentStageID = ws.StageID
            WHERE cr.CRID = @ID";

        var p = new List<SqlParameter>();
        p.Add(DatabaseHelper.Param("@ID", _crID));

        DataTable dt = DatabaseHelper.ExecuteDataTable(sql, p);

        if (dt.Rows.Count == 0)
        {
            Response.Redirect("~/Projects/ChangeRequestList.aspx");
            return;
        }

        lblCRRef.Text = dt.Rows[0]["CRNumber"].ToString();
        lblCRNumber.Text = dt.Rows[0]["CRNumber"].ToString();
        lblCRTitle.Text = dt.Rows[0]["CRTitle"].ToString();
        lblCRStage.Text = dt.Rows[0]["StageName"].ToString();
    }

    private void LoadUsers()
    {
        DataTable dt = DatabaseHelper.ExecuteDataTable(
            "SELECT UserID, FullName FROM Users WHERE IsActive=1 ORDER BY FullName",
            null);

        ddlAssignedTo.Items.Clear();

        ddlAssignedTo.Items.Add(
            new System.Web.UI.WebControls.ListItem(
                "-- Unassigned --",
                "0"));

        foreach (DataRow row in dt.Rows)
        {
            ddlAssignedTo.Items.Add(
                new System.Web.UI.WebControls.ListItem(
                    row["FullName"].ToString(),
                    row["UserID"].ToString()));
        }
    }

    protected void btnSave_Click(object sender, EventArgs e)
    {
        if (!Page.IsValid)
            return;

        try
        {
            int userID = Convert.ToInt32(Session["UserID"]);

            // Generate task number
            string numSql = @"
SELECT ISNULL(
    MAX(
        TRY_CAST(
            RIGHT(TaskNumber,4)
            AS INT
        )
    ),
    0
) + 1
FROM Tasks
WHERE TaskNumber LIKE 'TSK-%'";

            int nextNum = Convert.ToInt32(
    DatabaseHelper.ExecuteScalar(numSql, null));

            string taskNumber =
                "TSK-" +
                DateTime.Now.Year +
                "-" +
                nextNum.ToString("D4");

            // Initial workflow stage
            int initialStage = WorkflowHelper.GetInitialStage("Task");

            string sql = @"
                INSERT INTO Tasks
                (
                    TaskNumber,
                    TaskTitle,
                    Description,
                    Priority,
                    TaskType,
                    AssignedTo,
                    CRID,
                    DueDate,
                    EstimatedHours,
                    CreatedBy,
                    CurrentStageID,
                    CreatedOn,
                    ModifiedOn,
                    Tags
                )
                OUTPUT INSERTED.TaskID
                VALUES
                (
                    @Num,
                    @Title,
                    @Desc,
                    @Priority,
                    @Type,
                    @Assigned,
                    @CRID,
                    @Due,
                    NULL,
                    @Creator,
                    @Stage,
                    GETDATE(),
                    GETDATE(),
                    @Tags
                )";

            var p = new List<SqlParameter>();

            p.Add(DatabaseHelper.Param("@Num", taskNumber));
            p.Add(DatabaseHelper.Param("@Title", txtTitle.Text.Trim()));
            p.Add(DatabaseHelper.Param("@Desc", txtDescription.Text.Trim()));
            p.Add(DatabaseHelper.Param("@Priority", ddlSeverity.SelectedValue));
            p.Add(DatabaseHelper.Param("@Type", ddlType.SelectedValue));

            if (ddlAssignedTo.SelectedValue == "0")
                p.Add(DatabaseHelper.Param("@Assigned", DBNull.Value));
            else
                p.Add(DatabaseHelper.Param("@Assigned",
                    int.Parse(ddlAssignedTo.SelectedValue)));

            p.Add(DatabaseHelper.Param("@CRID", _crID));

            if (string.IsNullOrEmpty(txtTargetDate.Text))
                p.Add(DatabaseHelper.Param("@Due", DBNull.Value));
            else
                p.Add(DatabaseHelper.Param("@Due",
                    DateTime.Parse(txtTargetDate.Text)));

            p.Add(DatabaseHelper.Param("@Creator", userID));
            p.Add(DatabaseHelper.Param("@Stage", initialStage));

            p.Add(DatabaseHelper.Param("@Tags",
                ddlType.SelectedValue + "," + ddlSeverity.SelectedValue));

            int taskID = Convert.ToInt32(
                DatabaseHelper.ExecuteScalar(sql, p));
            if (ddlAssignedTo.SelectedValue != "0")
            {
                DatabaseHelper.ExecuteNonQuery(
                    @"INSERT INTO TaskAssignments
          (TaskID, UserID)
          VALUES
          (@TaskID, @UserID)",
                    new List<SqlParameter>
                    {
            DatabaseHelper.Param("@TaskID", taskID),
            DatabaseHelper.Param("@UserID",
                int.Parse(ddlAssignedTo.SelectedValue))
                    });
            }

            // Notification
            if (ddlAssignedTo.SelectedValue != "0")
            {
                string notifySql = @"
                    INSERT INTO Notifications
                    (
                        UserID,
                        Title,
                        Message,
                        EntityType,
                        EntityID,
                        IsRead,
                        CreatedOn
                    )
                    VALUES
                    (
                        @UID,
                        @Title,
                        @Msg,
                        'Task',
                        @EntityID,
                        0,
                        GETDATE()
                    )";

                var np = new List<SqlParameter>();

                np.Add(DatabaseHelper.Param("@UID",
                    int.Parse(ddlAssignedTo.SelectedValue)));

                np.Add(DatabaseHelper.Param("@Title",
                    ddlType.SelectedValue + " Assigned"));

                np.Add(DatabaseHelper.Param("@Msg",
                    txtTitle.Text.Trim() + " assigned to you"));

                np.Add(DatabaseHelper.Param("@EntityID", taskID));

                DatabaseHelper.ExecuteNonQuery(notifySql, np);
            }

            // Audit log
            AuditHelper.Log(
                userID,
                ddlType.SelectedValue + " Logged",
                "Task",
                taskID,
                "",
                taskNumber,
                Request.UserHostAddress);

            Response.Redirect(
                "~/Projects/CRDetail.aspx?id=" +
                _crID +
                "&msg=bug_added");
        }
        catch (Exception ex)
        {
            lblMessage.Text = "Error: " + ex.Message;
            lblMessage.CssClass =
                "alert alert-danger d-block mb-3";
            lblMessage.Visible = true;
        }
    }
}

