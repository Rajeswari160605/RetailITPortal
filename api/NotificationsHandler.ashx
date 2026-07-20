
<%@ WebHandler Language="C#" Class="ApplicationMasterHandler" %>

using System;
using System.Web;
using System.Web.SessionState;
using System.Data;
using System.Data.SqlClient;
using System.Collections.Generic;
using System.Text;
using RetailITPortal.App_Code;

public class ApplicationMasterHandler  : IHttpHandler, IRequiresSessionState

{
    public void ProcessRequest(HttpContext context)
{
    context.Response.ContentType = "application/json";

    if (context.Session["UserID"] == null)
    {
        context.Response.Write("{\"error\":\"Unauthorized\"}");
        return;
    }

    int userID = Convert.ToInt32(context.Session["UserID"]);

    string action = context.Request["action"];

    switch (action)
    {
        case "list":
            GetNotifications(context, userID);
            break;

        case "count":
            GetCount(context, userID);
            break;

        case "markread":
            int id = Convert.ToInt32(context.Request["id"]);
            MarkRead(context, userID, id);
            break;

        case "markall":
            MarkAllRead(context, userID);
            break;

        default:
            context.Response.Write("{\"error\":\"Invalid action\"}");
            break;
    }
}

    private void GetNotifications(HttpContext context, int userID)
    {
        string sql = @"
            SELECT TOP 3
                   NotificationID,
                   Title,
                   Message,
                   IsRead,
                   EntityType,
                   EntityID,
                   CreatedOn
            FROM Notifications
            WHERE UserID = @UserID
            ORDER BY CreatedOn DESC";

        var p = new List<SqlParameter>();
        p.Add(DatabaseHelper.Param("@UserID", userID));

        DataTable dt =
            DatabaseHelper.ExecuteDataTable(sql, p);

        StringBuilder sb = new StringBuilder();

        sb.Append("{\"notifications\":[");

        for (int i = 0; i < dt.Rows.Count; i++)
        {
            DataRow row = dt.Rows[i];

            if (i > 0)
                sb.Append(",");

            sb.Append("{");

            sb.AppendFormat(
                "\"id\":{0},",
                row["NotificationID"]);

            sb.AppendFormat(
                "\"title\":\"{0}\",",
                EscapeJson(row["Title"].ToString()));

            sb.AppendFormat(
                "\"message\":\"{0}\",",
                EscapeJson(row["Message"].ToString()));

            sb.AppendFormat(
                "\"isRead\":{0},",
                row["IsRead"].ToString().ToLower());

            sb.AppendFormat(
                "\"entityType\":\"{0}\",",
                EscapeJson(row["EntityType"].ToString()));

            if (row["EntityID"] == DBNull.Value)
            {
                sb.Append("\"entityId\":null,");
            }
            else
            {
                sb.AppendFormat(
                    "\"entityId\":{0},",
                    row["EntityID"]);
            }

            string entityType = row["EntityType"].ToString();

string icon = "fas fa-bell";

switch (entityType)
{
    case "Task":
        icon = "fas fa-clipboard-list";
        break;

    case "Bug":
        icon = "fas fa-bug";
        break;

    case "CR":
        icon = "fas fa-code-branch";
        break;

    case "Meeting":
        icon = "fas fa-calendar-check";
        break;

    case "Discussion":
        icon = "fas fa-comments";
        break;
}
                string url = "#";

switch (entityType)
{
    case "Task":
    case "Bug":
        url = "/Tasks/TaskDetail.aspx?id=" + row["EntityID"];
        break;

    case "CR":
        url = "/Projects/CRDetail.aspx?id=" + row["EntityID"];
        break;

    case "Meeting":
        url = "/MeetingMinutes/MeetingDetail.aspx?id=" + row["EntityID"];
        break;

    case "Discussion":
        url = "/Discussions/DiscussionDetail.aspx?id=" + row["EntityID"];
        break;
}

            sb.AppendFormat(
                 "\"icon\":\"{0}\",",
                  icon);

            sb.AppendFormat(
                 "\"url\":\"{0}\",",
                 url);

            sb.AppendFormat(
                "\"date\":\"{0}\"",
                Convert.ToDateTime(row["CreatedOn"])
                    .ToString("dd-MMM-yyyy hh:mm tt"));

            sb.Append("}");
        }

        sb.Append("]}");

        context.Response.Write(sb.ToString());
    }

    private void MarkRead(
        HttpContext context,
        int userID,
        int notifID)
    {
        string sql = @"
            UPDATE Notifications
            SET IsRead = 1,
                ReadOn = GETDATE()
            WHERE NotificationID = @ID
              AND UserID = @UserID";

        var p = new List<SqlParameter>();

        p.Add(DatabaseHelper.Param("@ID", notifID));
        p.Add(DatabaseHelper.Param("@UserID", userID));

        DatabaseHelper.ExecuteNonQuery(sql, p);

        context.Response.Write("{\"success\":true}");
    }

    private void MarkAllRead(
        HttpContext context,
        int userID)
    {
        string sql = @"
            UPDATE Notifications
            SET IsRead = 1,
                ReadOn = GETDATE()
            WHERE UserID = @UserID
              AND IsRead = 0";

        var p = new List<SqlParameter>();

        p.Add(DatabaseHelper.Param("@UserID", userID));

        DatabaseHelper.ExecuteNonQuery(sql, p);

        context.Response.Write("{\"success\":true}");
    }

    private void GetCount(
        HttpContext context,
        int userID)
    {
        string sql = @"
            SELECT COUNT(*)
            FROM Notifications
            WHERE UserID=@UID
              AND IsRead=0";

        var p = new List<SqlParameter>();

        p.Add(DatabaseHelper.Param("@UID", userID));

        int count = Convert.ToInt32(
            DatabaseHelper.ExecuteScalar(sql, p));

        context.Response.Write(
            "{\"count\":" + count + "}");
    }

    private string EscapeJson(string s)
    {
        if (string.IsNullOrEmpty(s))
            return "";

        return s.Replace("\\", "\\\\")
                .Replace("\"", "\\\"")
                .Replace("\r", "")
                .Replace("\n", " ");
    }

    public bool IsReusable
    {
        get { return false; }
    }
}
