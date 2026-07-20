using RetailITPortal.App_Code;
using System;
using System.Collections.Generic;
using System.Data;
using System.Web.UI;
using System.Web.UI.WebControls;

public partial class MeetingMinutes_EditActionItem : Page
{
    private int _actionId;

    protected void Page_Load(object sender, EventArgs e)
    {
        AuthHelper.RequireAuth(this);

        txtDueDate.Attributes["min"] =
        DateTime.Today.ToString("yyyy-MM-dd");

        int.TryParse(Request.QueryString["id"], out _actionId);

        if (_actionId == 0)
        {
            Response.Redirect("MeetingList.aspx");
            return;
        }

        if (!IsPostBack)
        {
            LoadUsers();
            LoadActionItem();
        }
    }

    private void LoadUsers()
    {
        DataTable dt = DatabaseHelper.ExecuteDataTable(
            "SELECT UserID, FullName FROM Users WHERE IsActive = 1 ORDER BY FullName");

        ddlAssignedTo.DataSource = dt;
        ddlAssignedTo.DataTextField = "FullName";
        ddlAssignedTo.DataValueField = "UserID";
        ddlAssignedTo.DataBind();

        ddlAssignedTo.Items.Insert(0, new ListItem("-- Select --", ""));
    }

    private void LoadActionItem()
    {
        string sql = @"
    SELECT *
    FROM MeetingActionItems
    WHERE ActionID = @ActionID";

        var p = new List<System.Data.SqlClient.SqlParameter>();

        p.Add(DatabaseHelper.Param("@ActionID", _actionId));

        DataTable dt = DatabaseHelper.ExecuteDataTable(sql, p);

        if (dt.Rows.Count == 0)
        {
            Response.Redirect("MeetingList.aspx");
            return;
        }

        DataRow r = dt.Rows[0];

        txtDescription.Text = r["ActionDescription"].ToString();

        if (r["AssignedTo"] != DBNull.Value &&
            ddlAssignedTo.Items.FindByValue(r["AssignedTo"].ToString()) != null)
        {
            ddlAssignedTo.SelectedValue =
                r["AssignedTo"].ToString();
        }

        if (r["DueDate"] != DBNull.Value)
        {
            txtDueDate.Text =
                Convert.ToDateTime(r["DueDate"])
                .ToString("yyyy-MM-dd");
        }

        if (ddlPriority.Items.FindByText(r["Priority"].ToString()) != null)
        {
            ddlPriority.SelectedValue =
                r["Priority"].ToString();
        }

        if (ddlStatus.Items.FindByText(r["Status"].ToString()) != null)
        {
            ddlStatus.SelectedValue =
                r["Status"].ToString();
        }

        txtNotes.Text = r["Notes"].ToString();
    }

    protected void btnSave_Click(object sender, EventArgs e)
    {
        try
        {
            string sql = @"
UPDATE MeetingActionItems
SET
    ActionDescription = @Description,
    AssignedTo = @AssignedTo,
    DueDate = @DueDate,
    Priority = @Priority,
    Status = @Status,
    Notes = @Notes
WHERE ActionID = @ActionID";

            var p = new List<System.Data.SqlClient.SqlParameter>();

            p.Add(DatabaseHelper.Param("@Description", txtDescription.Text.Trim()));

            p.Add(DatabaseHelper.NullableParam("@AssignedTo", ddlAssignedTo.SelectedValue));

            p.Add(DatabaseHelper.NullableParam("@DueDate", txtDueDate.Text));

            p.Add(DatabaseHelper.Param("@Priority", ddlPriority.SelectedValue));

            p.Add(DatabaseHelper.Param("@Status", ddlStatus.SelectedValue));

            p.Add(DatabaseHelper.Param("@Notes", txtNotes.Text.Trim()));

            p.Add(DatabaseHelper.Param("@ActionID", _actionId));

            // Get previous assignee before update
            object oldAssignedObj = DatabaseHelper.ExecuteScalar(
                "SELECT AssignedTo FROM MeetingActionItems WHERE ActionID=@ActionID",
                new List<System.Data.SqlClient.SqlParameter>
                {
        DatabaseHelper.Param("@ActionID", _actionId)
                });

            int oldAssignedTo = 0;

            if (oldAssignedObj != null && oldAssignedObj != DBNull.Value)
            {
                oldAssignedTo = Convert.ToInt32(oldAssignedObj);
            }

            DatabaseHelper.ExecuteNonQuery(sql, p);

            // Notify only if assignee changed

            if (!string.IsNullOrEmpty(ddlAssignedTo.SelectedValue))
            {
                int newAssignedTo = Convert.ToInt32(ddlAssignedTo.SelectedValue);

                if (newAssignedTo != oldAssignedTo)
                {
                    NotificationHelper.Create(
                        newAssignedTo,
                        "Action Item Assigned",
                        "Action Item: " + txtDescription.Text.Trim(),
                        "Meeting",
                        GetMeetingId(_actionId));
                }
            }

            Response.Redirect("MeetingDetail.aspx?id=" +
                GetMeetingId(_actionId));
        }
        catch (Exception ex)
        {
            pnlError.Visible = true;
            litError.Text = ex.Message;
        }
    }

    private int GetMeetingId(int actionId)
    {
        object result = DatabaseHelper.ExecuteScalar(
            "SELECT MeetingID FROM MeetingActionItems WHERE ActionID=@ActionID",
            new List<System.Data.SqlClient.SqlParameter>
            {
            DatabaseHelper.Param("@ActionID", actionId)
            });

        return Convert.ToInt32(result);
    }
}