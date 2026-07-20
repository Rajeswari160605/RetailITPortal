
using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;
using RetailITPortal.App_Code;

public partial class Admin_Notifications : Page
{
    private int _userID;

    protected void Page_Load(object sender, EventArgs e)
    {
        AuthHelper.RequireAuth(this);

        _userID = Convert.ToInt32(Session["UserID"]);

        if (!IsPostBack)
            LoadNotifications();
    }

    private void LoadNotifications()
    {
        string sql = @"
SELECT NotificationID,
       Title,
       Message,
       EntityType,
       EntityID,
       IsRead,
       ReadOn,
       CreatedOn
FROM Notifications
WHERE UserID=@UID
ORDER BY CreatedOn DESC";

        var p = new List<SqlParameter>();
        p.Add(DatabaseHelper.Param("@UID", _userID));

        DataTable dt = DatabaseHelper.ExecuteDataTable(sql, p);

        if (dt.Rows.Count == 0)
        {
            rptNotifications.Visible = false;
            lblEmpty.Visible = true;
        }
        else
        {
            rptNotifications.Visible = true;
            lblEmpty.Visible = false;

            rptNotifications.DataSource = dt;
            rptNotifications.DataBind();
        }
    }

    protected void btnMarkAll_Click(object sender, EventArgs e)
    {
        string sql = @"
            UPDATE Notifications
            SET IsRead = 1,
                ReadOn = GETDATE()
            WHERE UserID = @UID
              AND IsRead = 0";

        var p = new List<SqlParameter>();
        p.Add(DatabaseHelper.Param("@UID", _userID));

        DatabaseHelper.ExecuteNonQuery(sql, p);

        LoadNotifications();
    }

    protected void rptNotifications_ItemCommand(object source, RepeaterCommandEventArgs e)
    {
        if (e.CommandName == "MarkRead")
        {
            int id = Convert.ToInt32(e.CommandArgument);

            string sql = @"
                UPDATE Notifications
                SET IsRead = 1,
                    ReadOn = GETDATE()
                WHERE NotificationID = @ID
                  AND UserID = @UID";

            var p = new List<SqlParameter>();
            p.Add(DatabaseHelper.Param("@ID", id));
            p.Add(DatabaseHelper.Param("@UID", _userID));

            DatabaseHelper.ExecuteNonQuery(sql, p);

            LoadNotifications();
        }
    }
    protected string GetNotificationUrl(string entityType, object entityId)
    {
        if (entityId == DBNull.Value || entityId == null)
            return "#";

        switch (entityType)
        {
            case "Task":
            case "Bug":
                return "../Tasks/TaskDetail.aspx?id=" + entityId;

            case "CR":
                return "../Projects/CRDetail.aspx?id=" + entityId;

            case "Meeting":
                return "../MeetingMinutes/MeetingDetail.aspx?id=" + entityId;

            case "Discussion":
                return "../Discussions/DiscussionDetail.aspx?id=" + entityId;

            default:
                return "#";
        }
    }
}

