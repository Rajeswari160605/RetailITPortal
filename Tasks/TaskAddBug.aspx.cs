
using RetailITPortal.App_Code;

using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;

public partial class Projects_AddBug : Page
{
    private int _taskID;

    protected void Page_Load(
        object sender,
        EventArgs e)
    {
        AuthHelper.RequireAuth(this);

        int.TryParse(
            Request.QueryString["taskID"],
            out _taskID);

        if (_taskID == 0)
        {
            Response.Redirect(
                "~/Tasks/TaskList.aspx");

            return;
        }

        hftaskid.Value =
            _taskID.ToString();

        lnkCancel.NavigateUrl =
            "~/Tasks/TaskDetail.aspx?id="
            + _taskID;

        if (!IsPostBack)
        {
            LoadTaskInfo();
            LoadUsers();
        }
    }

    private void LoadTaskInfo()
    {
        string sql = @"

        SELECT
            t.TaskNumber,
            t.TaskTitle,
            ws.StageName

        FROM Tasks t

        LEFT JOIN WorkflowStages ws
            ON t.CurrentStageID = ws.StageID

        WHERE t.TaskID = @ID";

        var p = new List<SqlParameter>();

        p.Add(
            DatabaseHelper.Param(
                "@ID",
                _taskID));

        DataTable dt =
            DatabaseHelper.ExecuteDataTable(
                sql,
                p);

        if (dt.Rows.Count == 0)
        {
            Response.Redirect(
                "~/Tasks/TaskList.aspx");

            return;
        }

        lblCRRef.Text =
            dt.Rows[0]["TaskNumber"]
            .ToString();

        lblCRNumber.Text =
            dt.Rows[0]["TaskNumber"]
            .ToString();

        lblCRTitle.Text =
            dt.Rows[0]["TaskTitle"]
            .ToString();

        lblCRStage.Text =
            dt.Rows[0]["StageName"]
            .ToString();
    }

    private void LoadUsers()
    {
        DataTable dt =
            DatabaseHelper.ExecuteDataTable(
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

    protected void btnSave_Click(
        object sender,
        EventArgs e)
    {
        if (!Page.IsValid)
            return;

        try
        {
            int userID =
                Convert.ToInt32(
                    Session["UserID"]);

            string sql = @"

            INSERT INTO TaskBugs
            (
                TaskID,
                BugTitle,
                Description,
                Priority,
                Status,
                ReportedBy,
                AssignedTo,
                CreatedOn,
                IsActive
            )

            OUTPUT INSERTED.BugID

            VALUES
            (
                @TaskID,
                @Title,
                @Desc,
                @Priority,
                'Open',
                @ReportedBy,
                @AssignedTo,
                GETDATE(),
                1
            )";

            var p =
                new List<SqlParameter>();

            p.Add(DatabaseHelper.Param(
                "@TaskID",
                _taskID));

            p.Add(DatabaseHelper.Param(
                "@Title",
                txtTitle.Text.Trim()));

            p.Add(DatabaseHelper.Param(
                "@Desc",
                txtDescription.Text.Trim()));

            p.Add(DatabaseHelper.Param(
                "@Priority",
                ddlSeverity.SelectedValue));

            p.Add(DatabaseHelper.Param(
                "@ReportedBy",
                userID));

            if (ddlAssignedTo.SelectedValue == "0")
            {
                p.Add(DatabaseHelper.Param(
                    "@AssignedTo",
                    DBNull.Value));
            }
            else
            {
                p.Add(DatabaseHelper.Param(
                    "@AssignedTo",
                    ddlAssignedTo.SelectedValue));
            }

            int bugID =
                Convert.ToInt32(
                    DatabaseHelper.ExecuteScalar(
                        sql,
                        p));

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
                    'Bug',
                    @EntityID,
                    0,
                    GETDATE()
                )";

                var np =
                    new List<SqlParameter>();

                np.Add(DatabaseHelper.Param(
                    "@UID",
                    int.Parse(
                        ddlAssignedTo.SelectedValue)));

                np.Add(DatabaseHelper.Param(
                    "@Title",
                    "Bug Assigned"));

                np.Add(DatabaseHelper.Param(
                    "@Msg",
                    txtTitle.Text.Trim()
                    + " assigned to you"));

                np.Add(DatabaseHelper.Param(
                    "@EntityID",
                    bugID));

                DatabaseHelper.ExecuteNonQuery(
                    notifySql,
                    np);
            }

            Response.Redirect(
                "~/Tasks/TaskDetail.aspx?id="
                + _taskID);
        }
        catch (Exception ex)
        {
            lblMessage.Text =
                "Error: " + ex.Message;

            lblMessage.CssClass =
                "alert alert-danger d-block mb-3";

            lblMessage.Visible = true;
        }
    }
}

