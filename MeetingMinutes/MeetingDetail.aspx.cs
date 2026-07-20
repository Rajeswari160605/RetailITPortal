using RetailITPortal.App_Code;
using System;
using System.Collections.Generic;
using System.Data;
using System.Web.UI;
using System.Web.UI.WebControls;

public partial class MeetingMinutes_MeetingDetail : Page
{
    protected int _meetingId;

    protected void Page_Load(object sender, EventArgs e)
    {
        if (Session["UserID"] == null)
        {
            Response.Redirect("~/Login/Login.aspx");
            return;
        }

        int.TryParse(Request.QueryString["id"], out _meetingId);
        if (_meetingId == 0)
        {
            Response.Redirect("MeetingList.aspx");
            return;
        }

        if (!IsPostBack)
            LoadMeeting();
    }

    private void LoadMeeting()
    {
        string sql = @"SELECT 
        m.*,
        ws.StageName,
        ws.StageColor,
        u.FullName AS OrganizerName,
        p.ProjectTitle
    FROM Meetings m
    LEFT JOIN WorkflowStages ws ON m.CurrentStageID = ws.StageID
    LEFT JOIN Users u ON m.OrganizedBy = u.UserID
    LEFT JOIN Projects p ON m.ProjectID = p.ProjectID
    WHERE m.MeetingID = " + _meetingId;

        DataTable dt = DatabaseHelper.ExecuteDataTable(sql);
        if (dt.Rows.Count == 0) return;

        DataRow r = dt.Rows[0];
        Response.Write("CurrentStageID = " + r["CurrentStageID"] + "<br/>");

        litMtgNumber.Text = r["MeetingNumber"].ToString();

        litMtgDate.Text = r["MeetingDate"] != DBNull.Value
            ? Convert.ToDateTime(r["MeetingDate"]).ToString("dddd, dd MMMM yyyy")
            : "-";

        // ✅ FIXED
        litTitle.Text = r["MeetingTitle"].ToString();

        litOrganizer.Text = r["OrganizerName"].ToString();

        
        litDept.Text =
    r["DepartmentName"] != DBNull.Value
        ? r["DepartmentName"].ToString()
        : "-";

        litProject.Text = r["ProjectTitle"] != DBNull.Value
            ? r["ProjectTitle"].ToString()
            : "-";

        litAgenda.Text = r["Agenda"] != DBNull.Value
            ? r["Agenda"].ToString().Replace("\n", "<br/>")
            : "<em>No agenda</em>";

        // ✅ FIXED (Notes → Summary)
        litNotes.Text = r["Summary"] != DBNull.Value
            ? r["Summary"].ToString().Replace("\n", "<br/>")
            : "<em>No notes</em>";

        litStageBadge.Text = "<span class='badge' style='background:" +
                             r["StageColor"] + "'>" + r["StageName"] + "</span>";
        int currentStageId =
    Convert.ToInt32(r["CurrentStageID"]);

        DataTable nextStages =
            WorkflowHelper.GetNextStages(
                currentStageId,
                "");

        rptNextStages.DataSource =
            nextStages;

        rptNextStages.DataBind();
        Response.Write("Rows = " + nextStages.Rows.Count);

        if (nextStages.Rows.Count > 0)
        {
            Response.Write("<br/>Label = " +
                nextStages.Rows[0]["TransitionLabel"].ToString());

            Response.Write("<br/>StageID = " +
                nextStages.Rows[0]["StageID"].ToString());
        }

        lnkEdit.NavigateUrl = "CreateMeeting.aspx?edit=" + _meetingId;

        // Attendees
        DataTable attendees = DatabaseHelper.ExecuteDataTable(
            "SELECT u.FullName FROM MeetingAttendees ma " +
            "JOIN Users u ON ma.UserID = u.UserID WHERE ma.MeetingID = " + _meetingId);

        rptAttendees.DataSource = attendees;
        rptAttendees.DataBind();
        litAttendeeCount.Text = attendees.Rows.Count.ToString();

        // Action Items
        DataTable ai = DatabaseHelper.ExecuteDataTable(
     "SELECT ai.*, u.FullName AS AssigneeName FROM MeetingActionItems ai " +
     "LEFT JOIN Users u ON ai.AssignedTo = u.UserID WHERE ai.MeetingID = " + _meetingId);

        Response.Write("Action Items Count = " + ai.Rows.Count + "<br/>");

        gvActionItems.DataSource = ai;
        gvActionItems.DataBind();
        litActionCount.Text = ai.Rows.Count.ToString();

        // Comments
        DataTable comments = DatabaseHelper.ExecuteDataTable(
     "SELECT c.*, u.FullName FROM Comments c " +
     "JOIN Users u ON c.AddedBy = u.UserID " +
     "WHERE c.EntityType='Meeting' AND c.EntityID=" + _meetingId);

        rptComments.DataSource = comments;
        rptComments.DataBind();
    }
    protected void rptNextStages_ItemCommand(
    object source,
    RepeaterCommandEventArgs e)
    {
        if (e.CommandName == "MoveStage")
        {
            int toStageId =
                Convert.ToInt32(
                    e.CommandArgument);

            DatabaseHelper.ExecuteNonQuery(
                "UPDATE Meetings " +
                "SET CurrentStageID=" + toStageId +
                " WHERE MeetingID=" + _meetingId);

            Response.Redirect(
                "MeetingDetail.aspx?id=" +
                _meetingId);
        }
    }

    protected void btnComment_Click(
    object sender,
    EventArgs e)
    {
        if (string.IsNullOrWhiteSpace(
            txtComment.Text))
            return;

        int userId =
            Convert.ToInt32(
                Session["UserID"]);

        string sql = @"

    INSERT INTO Comments
    (
        EntityType,
        EntityID,
        CommentText,
        AddedBy,
        AddedOn,
        IsEdited
    )

    VALUES
    (
        'Meeting',
        @EntityID,
        @Comment,
        @UserID,
        GETDATE(),
        0
    )";

        var p =
            new List<System.Data.SqlClient.SqlParameter>();

        p.Add(
            DatabaseHelper.Param(
                "@EntityID",
                _meetingId));

        p.Add(
            DatabaseHelper.Param(
                "@Comment",
                txtComment.Text.Trim()));

        p.Add(
            DatabaseHelper.Param(
                "@UserID",
                userId));

        DatabaseHelper.ExecuteNonQuery(
            sql,
            p);

        Response.Redirect(
            "MeetingDetail.aspx?id="
            + _meetingId);
    }
}
