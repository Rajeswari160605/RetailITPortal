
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

        // Check login
        if (context.Session["UserID"] == null)
        {
            context.Response.Write("{\"error\":\"Unauthorized\"}");
            return;
        }
        
       
    }

    private void GetNotifications(HttpContext context, int userID)
    {
        string sql = @"
            SELECT TOP 20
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
