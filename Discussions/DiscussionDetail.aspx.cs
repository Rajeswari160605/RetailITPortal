
using RetailITPortal.App_Code;
using System;
using System.Collections.Generic;
using System.Data;
using System.Web.UI;
using System.Web.UI.WebControls;

public partial class Discussions_DiscussionDetail : Page
{
    private int _discId;

    protected void Page_Load(object sender, EventArgs e)
    {
        AuthHelper.RequireAuth(this);

        _discId = Utilities.SafeInt(Request.QueryString["id"], 0);

        if (_discId == 0)
        {
            Response.Redirect("DiscussionList.aspx");
            return;
        }

        if (!IsPostBack)
            LoadDiscussion();
    }

    private void LoadDiscussion()
    {
        // ================= MAIN DISCUSSION =================

        var p0 = new List<System.Data.SqlClient.SqlParameter>();
        p0.Add(DatabaseHelper.Param("@id", _discId));

        DataTable dt = DatabaseHelper.ExecuteDataTable(@"
            SELECT
                d.*,
                ws.StageName,
                ws.StageColor,
                u.FullName AS CreatedByName

            FROM Discussions d

            LEFT JOIN WorkflowStages ws
                ON d.CurrentStageID = ws.StageID

           
LEFT JOIN Users u
    ON d.CreatedBy = u.UserID



            WHERE d.DiscussionID=@id", p0);

        if (dt.Rows.Count == 0)
        {
            Response.Redirect("DiscussionList.aspx");
            return;
        }

        DataRow r = dt.Rows[0];
        DataTable stages = DatabaseHelper.ExecuteDataTable(@"
    SELECT StageID, StageName, StageOrder
    FROM WorkflowStages
    WHERE WorkflowTypeID = 4
    ORDER BY StageOrder");

        rptStages.DataSource = stages;
        rptStages.DataBind();

        litTitle.Text = r["DiscTitle"].ToString();

        litDescription.Text =
            r["Description"] != DBNull.Value
            ? r["Description"].ToString().Replace("\n", "<br/>")
            : "<em class='text-muted'>No description</em>";

        litCreatedBy.Text = r["CreatedByName"].ToString();

        litBadges.Text =
            "<span class='badge me-1' style='background:" +
            r["StageColor"] + "'>" +
            r["StageName"] + "</span>";

        // ================= NEXT STAGES =================

        int currentStageId =
            Utilities.SafeInt(r["CurrentStageID"], 0);

        var next =
            WorkflowHelper.GetNextStages(
                currentStageId,
                "Discussion");

        rptNextStages.DataSource = next;
        rptNextStages.DataBind();

        // ================= REPLIES =================

        var p1 = new List<System.Data.SqlClient.SqlParameter>();

        p1.Add(DatabaseHelper.Param("@id", _discId));

        DataTable replies =
            DatabaseHelper.ExecuteDataTable(@"
                SELECT
                    dr.*,
                    u.FullName

                FROM DiscussionReplies dr

                JOIN Users u
                    ON dr.RepliedByID = u.UserID

                WHERE dr.DiscussionID=@id

                ORDER BY dr.CreatedOn ASC", p1);

        rptReplies.DataSource = replies;
        rptReplies.DataBind();

        litReplyCount.Text = replies.Rows.Count.ToString();
    }

    protected void rptNextStages_ItemCommand(
        object source,
        RepeaterCommandEventArgs e)
    {
        if (e.CommandName == "MoveStage")
        {
            int stageId =
                int.Parse(e.CommandArgument.ToString());

            var p = new List<System.Data.SqlClient.SqlParameter>();

            p.Add(DatabaseHelper.Param("@sid", stageId));
            p.Add(DatabaseHelper.Param("@did", _discId));

            DatabaseHelper.ExecuteNonQuery(@"
                UPDATE Discussions

                SET
                    CurrentStageID=@sid,
                    ModifiedOn=GETDATE()

                WHERE DiscussionID=@did", p);

            Response.Redirect(Request.Url.ToString());
        }
    }

    protected void btnReply_Click(object sender, EventArgs e)
    {
        if (string.IsNullOrWhiteSpace(txtReply.Text))
            return;

        int uid = AuthHelper.GetUserId();

        var p = new List<System.Data.SqlClient.SqlParameter>();

        p.Add(DatabaseHelper.Param("@did", _discId));
        p.Add(DatabaseHelper.Param("@msg", txtReply.Text.Trim()));
        p.Add(DatabaseHelper.Param("@uid", uid));

        // INSERT REPLY

        DatabaseHelper.ExecuteNonQuery(@"
            INSERT INTO DiscussionReplies
            (
                DiscussionID,
                ReplyMessage,
                RepliedByID,
                CreatedOn,
                IsActive
            )

            VALUES
            (
                @did,
                @msg,
                @uid,
                GETDATE(),
                1
            )

            UPDATE Discussions
            SET ModifiedOn=GETDATE()
            WHERE DiscussionID=@did", p);

        txtReply.Text = "";

        LoadDiscussion();
    }

    protected void rptReplies_ItemCommand(
        object source,
        RepeaterCommandEventArgs e)
    {
        if (e.CommandName == "ConvertToTask")
        {
            int replyId =
                int.Parse(e.CommandArgument.ToString());

            // ================= GET REPLY =================

            var p3 = new List<System.Data.SqlClient.SqlParameter>();

            p3.Add(DatabaseHelper.Param("@id", replyId));

            DataTable repDt =
                DatabaseHelper.ExecuteDataTable(
                    "SELECT * FROM DiscussionReplies WHERE ReplyID=@id",
                    p3);

            if (repDt.Rows.Count == 0)
                return;

            DataRow rep = repDt.Rows[0];

            string taskNum =
                DatabaseHelper.GetNextSequence("TSK");

            int stageId =
                WorkflowHelper.GetInitialStage("Task");

            int uid = AuthHelper.GetUserId();

            string msg =
                rep["ReplyMessage"].ToString();

            // ================= INSERT TASK =================

            var p4 =
                new List<System.Data.SqlClient.SqlParameter>();

            p4.Add(DatabaseHelper.Param("@num", taskNum));

            p4.Add(DatabaseHelper.Param(
                "@title",
                "Discussion Point: " +
                msg.Substring(0, Math.Min(100, msg.Length))));

            p4.Add(DatabaseHelper.Param(
                "@desc",
                "Converted from Discussion #" + _discId));

            p4.Add(DatabaseHelper.Param("@stage", stageId));

            p4.Add(DatabaseHelper.Param("@uid", uid));

            int taskId =
                DatabaseHelper.InsertAndGetId(@"

INSERT INTO Tasks
(
    TaskNumber,
    TaskTitle,
    Description,
    Priority,
    TaskType,
    CurrentStageID,
    CreatedBy,
    CreatedOn,
    ModifiedOn
)


                VALUES
                (
                    @num,
                    @title,
                    @desc,
                    'Medium',
                    'Other',
                    @stage,
                    @uid,
                    GETDATE(),
                    GETDATE()
                );

                SELECT SCOPE_IDENTITY();", p4);

            Response.Redirect(
                "/Tasks/TaskDetail.aspx?id=" + taskId);
        }
    }
}
