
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

    // Check Login
    if (context.Session["UserID"] == null)
    {
        context.Response.Write("{\"error\":\"Unauthorized\"}");
        return;
    }

    int userId = Convert.ToInt32(context.Session["UserID"]);

    string action = (context.Request["action"] ?? "").ToLower();

    try
    {
        switch (action)
        {
            // ============================
            // Application Master
            // ============================

            case "modules":
                GetModules(context);
                break;

            case "submodules":
                GetSubModules(context);
                break;

            case "details":
                GetDetails(context);
                break;

            case "summary":
                GetSummary(context);
                break;

            // ============================
            // Notifications
            // ============================

            case "notifications":
                GetNotifications(context, userId);
                break;

            case "count":
                GetCount(context, userId);
                break;

            case "markread":
            {
                int id = Convert.ToInt32(context.Request["id"]);
                MarkRead(context, userId, id);
                break;
            }

            case "markallread":
                MarkAllRead(context, userId);
                break;

            default:
                context.Response.Write("{\"error\":\"Invalid Action\"}");
                break;
        }
    }
    catch (Exception ex)
    {
        context.Response.Write(
            "{\"error\":\"" +
            EscapeJson(ex.Message) +
            "\"}");
    }
}
        private void GetModules(HttpContext context)
{
    string applications = context.Request["applications"];

    if (string.IsNullOrWhiteSpace(applications))
    {
        context.Response.Write("[]");
        return;
    }

    string[] apps = applications.Split(',');

    string inClause = "";

    for (int i = 0; i < apps.Length; i++)
    {
        if (i > 0)
            inClause += ",";

        inClause += "@App" + i;
    }

    string sql = @"
        SELECT DISTINCT ModuleName
        FROM ApplicationMaster
        WHERE IsActive = 1
          AND ApplicationName IN (" + inClause + @")
        ORDER BY ModuleName";

    List<SqlParameter> p = new List<SqlParameter>();

    for (int i = 0; i < apps.Length; i++)
    {
        p.Add(DatabaseHelper.Param("@App" + i, apps[i].Trim()));
    }

    DataTable dt = DatabaseHelper.ExecuteDataTable(sql, p);

    StringBuilder sb = new StringBuilder();

    sb.Append("[");

    for (int i = 0; i < dt.Rows.Count; i++)
    {
        if (i > 0)
            sb.Append(",");

        sb.Append("\"");
        sb.Append(EscapeJson(dt.Rows[i]["ModuleName"].ToString()));
        sb.Append("\"");
    }

    sb.Append("]");

    context.Response.Write(sb.ToString());
}
        private void GetSubModules(HttpContext context)
{
    string applications = context.Request["applications"];
    string modules = context.Request["modules"];

    if (string.IsNullOrWhiteSpace(applications) ||
        string.IsNullOrWhiteSpace(modules))
    {
        context.Response.Write("[]");
        return;
    }

    string[] appArray = applications.Split(',');
    string[] moduleArray = modules.Split(',');

    List<SqlParameter> p = new List<SqlParameter>();

    string appClause = "";
    string moduleClause = "";

    for (int i = 0; i < appArray.Length; i++)
    {
        if (i > 0)
            appClause += ",";

        appClause += "@App" + i;

        p.Add(DatabaseHelper.Param("@App" + i,
            appArray[i].Trim()));
    }

    for (int i = 0; i < moduleArray.Length; i++)
    {
        if (i > 0)
            moduleClause += ",";

        moduleClause += "@Mod" + i;

        p.Add(DatabaseHelper.Param("@Mod" + i,
            moduleArray[i].Trim()));
    }

    string sql = @"
        SELECT DISTINCT SubModuleName
        FROM ApplicationMaster
        WHERE IsActive = 1
        AND ApplicationName IN (" + appClause + @")
        AND ModuleName IN (" + moduleClause + @")
        ORDER BY SubModuleName";

    DataTable dt = DatabaseHelper.ExecuteDataTable(sql, p);

    StringBuilder sb = new StringBuilder();

    sb.Append("[");

    for (int i = 0; i < dt.Rows.Count; i++)
    {
        if (i > 0)
            sb.Append(",");

        sb.Append("\"");
        sb.Append(EscapeJson(dt.Rows[i]["SubModuleName"].ToString()));
        sb.Append("\"");
    }

    sb.Append("]");

    context.Response.Write(sb.ToString());
}
      private void GetDetails(HttpContext context)
{
    string applications = context.Request["application"];
    string modules = context.Request["module"];
    string submodules = context.Request["submodule"];

    if (string.IsNullOrWhiteSpace(applications) ||
        string.IsNullOrWhiteSpace(modules) ||
        string.IsNullOrWhiteSpace(submodules))
    {
        context.Response.Write("{}");
        return;
    }

    string appClause = "'" + applications.Replace(",", "','") + "'";
    string moduleClause = "'" + modules.Replace(",", "','") + "'";
    string subClause = "'" + submodules.Replace(",", "','") + "'";

    string sql = @"
    SELECT DISTINCT
        HostedServer,
        DatabaseServer,
        SchemaName
    FROM ApplicationMaster
    WHERE IsActive=1
      AND ApplicationName IN (" + appClause + @")
      AND ModuleName IN (" + moduleClause + @")
      AND SubModuleName IN (" + subClause + @")";

    DataTable dt = DatabaseHelper.ExecuteDataTable(sql);

    if (dt.Rows.Count == 0)
    {
        context.Response.Write("{}");
        return;
    }

    List<string> hosted = new List<string>();
    List<string> database = new List<string>();
    List<string> schema = new List<string>();

    foreach (DataRow row in dt.Rows)
    {
        string hs = row["HostedServer"].ToString();

        if (!hosted.Contains(hs))
            hosted.Add(hs);

        string db = row["DatabaseServer"].ToString();

        if (!database.Contains(db))
            database.Add(db);

        string sc = row["SchemaName"].ToString();

        if (!schema.Contains(sc))
            schema.Add(sc);
    }

    context.Response.Write(
        "{"
        + "\"HostedServer\":\"" + EscapeJson(string.Join(", ", hosted.ToArray())) + "\","
        + "\"DatabaseServer\":\"" + EscapeJson(string.Join(", ", database.ToArray())) + "\","
        + "\"SchemaName\":\"" + EscapeJson(string.Join(", ", schema.ToArray())) + "\""
        + "}");
}

private void GetSummary(HttpContext context)
{
    string applications = context.Request["applications"];
    string modules = context.Request["modules"];
    string submodules = context.Request["submodules"];

    if (string.IsNullOrWhiteSpace(applications) ||
        string.IsNullOrWhiteSpace(modules) ||
        string.IsNullOrWhiteSpace(submodules))
    {
        context.Response.Write("[]");
        return;
    }

    string[] appArray = applications.Split(',');
    string[] moduleArray = modules.Split(',');
    string[] subArray = submodules.Split(',');

    List<SqlParameter> p = new List<SqlParameter>();

    string appClause = "";
    string moduleClause = "";
    string subClause = "";

    for (int i = 0; i < appArray.Length; i++)
    {
        if (i > 0) appClause += ",";
        appClause += "@A" + i;
        p.Add(DatabaseHelper.Param("@A" + i, appArray[i].Trim()));
    }

    for (int i = 0; i < moduleArray.Length; i++)
    {
        if (i > 0) moduleClause += ",";
        moduleClause += "@M" + i;
        p.Add(DatabaseHelper.Param("@M" + i, moduleArray[i].Trim()));
    }

    for (int i = 0; i < subArray.Length; i++)
    {
        if (i > 0) subClause += ",";
        subClause += "@S" + i;
        p.Add(DatabaseHelper.Param("@S" + i, subArray[i].Trim()));
    }

    string sql = @"
    SELECT
        ApplicationName,
        ModuleName,
        SubModuleName,
        HostedServer,
        DatabaseServer,
        SchemaName
    FROM ApplicationMaster
    WHERE IsActive = 1
      AND ApplicationName IN (" + appClause + @")
      AND ModuleName IN (" + moduleClause + @")
      AND SubModuleName IN (" + subClause + @")
    ORDER BY ApplicationName, ModuleName, SubModuleName";

    DataTable dt = DatabaseHelper.ExecuteDataTable(sql, p);

    StringBuilder sb = new StringBuilder();

    sb.Append("[");

    for (int i = 0; i < dt.Rows.Count; i++)
    {
        if (i > 0)
            sb.Append(",");

        DataRow row = dt.Rows[i];

        sb.Append("{");

        sb.AppendFormat("\"Application\":\"{0}\",", EscapeJson(row["ApplicationName"].ToString()));
        sb.AppendFormat("\"Module\":\"{0}\",", EscapeJson(row["ModuleName"].ToString()));
        sb.AppendFormat("\"SubModule\":\"{0}\",", EscapeJson(row["SubModuleName"].ToString()));
        sb.AppendFormat("\"HostedServer\":\"{0}\",", EscapeJson(row["HostedServer"].ToString()));
        sb.AppendFormat("\"DatabaseServer\":\"{0}\",", EscapeJson(row["DatabaseServer"].ToString()));
        sb.AppendFormat("\"SchemaName\":\"{0}\"", EscapeJson(row["SchemaName"].ToString()));

        sb.Append("}");
    }

    sb.Append("]");

    context.Response.Write(sb.ToString());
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
