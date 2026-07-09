using System;
using System.Collections.Generic;
using System.Data.SqlClient;


namespace RetailITPortal.App_Code
{
    public static class AuditHelper
    {
        public static void Log(int userId, string action, string entityType, int? entityId,
                               string oldValue, string newValue, string ipAddress)
        {
            try
            {
                DatabaseHelper.ExecuteNonQuery(@"
                    INSERT INTO AuditLog (UserID, Action, EntityType, EntityID, OldValue, NewValue, IPAddress, ActionOn)
                    VALUES (@uid, @act, @etype, @eid, @old, @new, @ip, GETDATE())",
                    new List<SqlParameter> {
                        DatabaseHelper.Param("@uid",   userId),
                        DatabaseHelper.Param("@act",   action),
                        DatabaseHelper.NullableParam("@etype", entityType),
                        DatabaseHelper.NullableParam("@eid",   entityId),
                        DatabaseHelper.NullableParam("@old",   oldValue),
                        DatabaseHelper.NullableParam("@new",   newValue),
                        DatabaseHelper.NullableParam("@ip",    ipAddress) });
            }
            catch { /* Audit should never break the app */ }
        }
    }

    public static class NotificationHelper
    {
        public static void Create(int userId, string title, string message,
                                  string entityType = null, int? entityId = null)
        {
            try
            {
                DatabaseHelper.ExecuteNonQuery(@"
                    INSERT INTO Notifications (UserID, Title, Message, EntityType, EntityID, CreatedOn)
                    VALUES (@uid, @title, @msg, @etype, @eid, GETDATE())",
                    new List<SqlParameter> {
                        DatabaseHelper.Param("@uid",   userId),
                        DatabaseHelper.Param("@title", title),
                        DatabaseHelper.Param("@msg",   message),
                        DatabaseHelper.NullableParam("@etype", entityType),
                        DatabaseHelper.NullableParam("@eid",   entityId) });
            }
            catch { }
        }

        public static int GetUnreadCount(int userId)
        {
            var result = DatabaseHelper.ExecuteScalar(
                "SELECT COUNT(*) FROM Notifications WHERE UserID=@uid AND IsRead=0",
                new List<SqlParameter> { DatabaseHelper.Param("@uid", userId) });
            return result != null ? Convert.ToInt32(result) : 0;
        }

        public static void MarkRead(int notificationId, int userId)
        {
            DatabaseHelper.ExecuteNonQuery(
                "UPDATE Notifications SET IsRead=1, ReadOn=GETDATE() WHERE NotificationID=@id AND UserID=@uid",
                new List<SqlParameter> {
                    DatabaseHelper.Param("@id",  notificationId),
                    DatabaseHelper.Param("@uid", userId) });
        }
    }

    public static class Utilities
    {
        public static int SafeInt(object val, int def = 0)
        {
            if (val == null || val == DBNull.Value)
                return def;

            int result;

            if (int.TryParse(val.ToString(), out result))
                return result;

            return def;
        }

        public static decimal SafeDecimal(object val, decimal def)
        {
            if (val == null || val == DBNull.Value)
                return def;
            else
                return Convert.ToDecimal(val);
        }

        public static DateTime? SafeDateTime(object val)
        {
            if (val == null || val == DBNull.Value)
                return null;
            else
                return Convert.ToDateTime(val);
        }

        public static string FormatDate(object val, string format = "dd-MMM-yyyy")
        {
            var dt = SafeDateTime(val);
            return dt.HasValue ? dt.Value.ToString(format) : "-";
        }

        public static string FormatDateTime(object val)
        {
            return FormatDate(val, "dd-MMM-yyyy hh:mm tt");
        }

        public static string GetPriorityBadge(string priority)
        {
            switch ((priority ?? "").ToLower())
            {
                case "critical": return "danger";
                case "high":     return "warning";
                case "medium":   return "info";
                case "low":      return "secondary";
                default:         return "secondary";
            }
        }

        public static string TimeAgo(DateTime dt)
        {
            var span = DateTime.Now - dt;
            if (span.TotalMinutes  < 1)   return "just now";
            if (span.TotalMinutes < 60) return ((int)span.TotalMinutes) + "m ago";
            if (span.TotalHours < 24) return ((int)span.TotalHours) + "h ago";
            if (span.TotalDays < 7) return ((int)span.TotalDays) + "d ago";
            return dt.ToString("dd-MMM-yyyy");
        }
    }
}
