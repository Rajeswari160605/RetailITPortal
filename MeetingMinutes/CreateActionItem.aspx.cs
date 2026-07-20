using RetailITPortal.App_Code;
using System;
using System.Collections.Generic;
using System.Data;
using System.Web.UI;
using System.Web.UI.WebControls;

public partial class MeetingMinutes_CreateActionItem : Page
{
    private int _meetingId;

    protected void Page_Load(object sender, EventArgs e)
    {
        AuthHelper.RequireAuth(this);

        int.TryParse(Request.QueryString["meetingid"], out _meetingId);

        if (_meetingId == 0)
        {
            Response.Redirect("MeetingList.aspx");
            return;
        }

        if (!IsPostBack)
        {
            LoadUsers();

            txtDueDate.Attributes["min"] =
                DateTime.Today.ToString("yyyy-MM-dd");
        }
    }

    private void LoadUsers()
    {
        DataTable dt = DatabaseHelper.ExecuteDataTable(
            "SELECT UserID, FullName FROM Users WHERE IsActive=1 ORDER BY FullName");

        ddlAssignedTo.DataSource = dt;
        ddlAssignedTo.DataTextField = "FullName";
        ddlAssignedTo.DataValueField = "UserID";
        ddlAssignedTo.DataBind();

        ddlAssignedTo.Items.Insert(0,
            new ListItem("-- Select --", ""));
    }

    protected void btnSave_Click(object sender, EventArgs e)
    {
        try
        {
            string sql = @"
INSERT INTO MeetingActionItems
(
    MeetingID,
    ActionDescription,
    AssignedTo,
    DueDate,
    Priority,
    Status,
    Notes,
    CreatedOn
)
VALUES
(
    @MeetingID,
    @Description,
    @AssignedTo,
    @DueDate,
    @Priority,
    @Status,
    @Notes,
    GETDATE()
)";

            var p = new List<System.Data.SqlClient.SqlParameter>();

            p.Add(DatabaseHelper.Param("@MeetingID", _meetingId));
            p.Add(DatabaseHelper.Param("@Description", txtDescription.Text.Trim()));
            p.Add(DatabaseHelper.NullableParam("@AssignedTo", ddlAssignedTo.SelectedValue));
            p.Add(DatabaseHelper.NullableParam("@DueDate", txtDueDate.Text));
            p.Add(DatabaseHelper.Param("@Priority", ddlPriority.SelectedValue));
            p.Add(DatabaseHelper.Param("@Status", ddlStatus.SelectedValue));
            p.Add(DatabaseHelper.Param("@Notes", txtNotes.Text.Trim()));

            DatabaseHelper.ExecuteNonQuery(sql, p);
            // ================= NOTIFY ASSIGNED USER =================

            if (!string.IsNullOrEmpty(ddlAssignedTo.SelectedValue))
            {
                NotificationHelper.Create(
                    Convert.ToInt32(ddlAssignedTo.SelectedValue),
                    "New Action Item Assigned",
                    "Action Item: " + txtDescription.Text.Trim(),
                    "Meeting",
                    _meetingId);
            }


            Response.Redirect("MeetingDetail.aspx?id=" + _meetingId);
        }
        catch (Exception ex)
        {
            pnlError.Visible = true;
            litError.Text = ex.Message;
        }
    }
}