using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Security.Cryptography;
using System.Text;
using System.Web;
using System.Web.Security;
using System.Web.SessionState;
using RetailITPortal.App_Code;

namespace RetailITPortal.App_Code
{
    public static class AuthHelper
    {
        public const string SESSION_USER_ID = "UserID";
        public const string SESSION_USERNAME = "Username";
        public const string SESSION_FULLNAME = "FullName";
        public const string SESSION_ROLES = "Roles";
        public const string SESSION_EMAIL = "Email";
        public const string SESSION_DEPT_ID = "DepartmentID";

    // ─── Hash password ───────────────────────────────────────────────────
    public static string HashPassword(string password, string salt)
        {
            using (var sha256 = SHA256.Create())
            {
                var bytes = Encoding.UTF8.GetBytes(password + salt);
                var hash = sha256.ComputeHash(bytes);
                return BitConverter.ToString(hash).Replace("-", "").ToUpper();
            }
        }

        public static string GenerateSalt()
        {
            var rng = new RNGCryptoServiceProvider();
            var bytes = new byte[16];
            rng.GetBytes(bytes);
            return Convert.ToBase64String(bytes);
        }

        // ─── Validate login ──────────────────────────────────────────────────
        public static bool ValidateLogin(string username, string password, out int userId, out string errorMessage)
        {
            userId = 0; errorMessage = "";
            try
            {
                var dt = DatabaseHelper.ExecuteDataTable(
                    "SELECT UserID, PasswordHash, PasswordSalt, IsActive FROM Users WHERE Username = @u",
                    new List<SqlParameter> { DatabaseHelper.Param("@u", username) });

                if (dt.Rows.Count == 0) { errorMessage = "Invalid username or password."; return false; }

                var row = dt.Rows[0];
                if (!Convert.ToBoolean(row["IsActive"])) { errorMessage = "Account is inactive. Contact admin."; return false; }

                var hash = HashPassword(password, row["PasswordSalt"].ToString());
                if (hash != row["PasswordHash"].ToString()) { errorMessage = "Invalid username or password."; return false; }

                userId = Convert.ToInt32(row["UserID"]);

                DatabaseHelper.ExecuteNonQuery(
                    "UPDATE Users SET LastLoginOn = GETDATE() WHERE UserID = @uid",
                    new List<SqlParameter> { DatabaseHelper.Param("@uid", userId) });

                AuditHelper.Log(userId, "LOGIN", null, null, null, null, GetClientIP());
                return true;
            }
            catch (Exception ex)
            {
                errorMessage = "System error: " + ex.Message;
                return false;
            }
        }

        // ─── Load user into session ──────────────────────────────────────────
        public static void SetUserSession(HttpSessionState session, int userId)
        {
            var dt = DatabaseHelper.ExecuteDataTable(@"
            SELECT u.UserID, u.Username, u.FullName, u.Email, u.DepartmentID,
                   STUFF((SELECT ',' + r.RoleName FROM UserRoles ur
                          JOIN Roles r ON ur.RoleID=r.RoleID
                          WHERE ur.UserID=u.UserID FOR XML PATH('')),1,1,'') AS Roles
            FROM Users u WHERE u.UserID = @uid",
                new List<SqlParameter> { DatabaseHelper.Param("@uid", userId) });

            if (dt.Rows.Count > 0)
            {
                var row = dt.Rows[0];
                session[SESSION_USER_ID] = Convert.ToInt32(row["UserID"]);
                session[SESSION_USERNAME] = row["Username"].ToString();
                session[SESSION_FULLNAME] = row["FullName"].ToString();
                session[SESSION_EMAIL] = row["Email"].ToString();
                session[SESSION_ROLES] = row["Roles"].ToString();
                session[SESSION_DEPT_ID] = row["DepartmentID"] == DBNull.Value ? 0 : Convert.ToInt32(row["DepartmentID"]);
            }
        }

        // ─── Session accessors ───────────────────────────────────────────────
        public static int GetCurrentUserId(HttpSessionState s)
        {
            if (s[SESSION_USER_ID] != null)
                return (int)s[SESSION_USER_ID];
            else
                return 0;
        }

        public static string GetCurrentUsername(HttpSessionState s)
        {
            if (s[SESSION_USERNAME] != null)
                return s[SESSION_USERNAME].ToString();
            else
                return "";
        }

        public static string GetCurrentFullName(HttpSessionState s)
        {
            if (s[SESSION_FULLNAME] != null)
                return s[SESSION_FULLNAME].ToString();
            else
                return "";
        }

        // ─── Role methods ────────────────────────────────────────────────────
        public static string GetCurrentRoles(HttpSessionState session)
        {
            if (session["Roles"] != null)
                return session["Roles"].ToString();
            else
                return "";
        }

        public static bool IsInRole(HttpSessionState session, string roleName)
        {
            string roles = GetCurrentRoles(session);
            return roles.IndexOf(roleName, StringComparison.OrdinalIgnoreCase) >= 0;
        }

        public static bool IsAdmin(HttpSessionState s)
        {
            return IsInRole(s, "Admin");
        }

        public static bool IsProjectManager(HttpSessionState s)
        {
            return IsInRole(s, "Project Manager") || IsAdmin(s);
        }

        public static bool IsDeveloper(HttpSessionState s)
        {
            return IsInRole(s, "Developer") || IsAdmin(s);
        }

        public static bool IsTester(HttpSessionState s)
        {
            return IsInRole(s, "Tester") || IsAdmin(s);
        }

        // ─── Require auth ─────────────────────────────────────────────────────
        public static void RequireAuth(System.Web.UI.Page page)
        {
            if (page.Session[SESSION_USER_ID] == null)
                page.Response.Redirect("~/Login/Login.aspx?ReturnUrl=" + HttpUtility.UrlEncode(page.Request.RawUrl));
        }

        public static void RequireRole(System.Web.UI.Page page, string roleName)
        {
            RequireAuth(page);
            if (!IsInRole(page.Session, roleName))
                page.Response.Redirect("~/ErrorPages/Forbidden.aspx");
        }

        // ─── Sign out ─────────────────────────────────────────────────────────
        public static void SignOut(HttpSessionState session, HttpResponse response)
        {
            FormsAuthentication.SignOut();
            session.Clear();
            session.Abandon();
            response.Redirect("~/Login/Login.aspx");
        }

        // ─── Change password ──────────────────────────────────────────────────
        public static bool ChangePassword(int userId, string oldPassword, string newPassword, out string error)
        {
            error = "";
            var dt = DatabaseHelper.ExecuteDataTable(
                "SELECT PasswordHash, PasswordSalt FROM Users WHERE UserID=@uid",
                new List<SqlParameter> { DatabaseHelper.Param("@uid", userId) });

            if (dt.Rows.Count == 0) { error = "User not found."; return false; }

            var row = dt.Rows[0];
            var hash = HashPassword(oldPassword, row["PasswordSalt"].ToString());

            if (hash != row["PasswordHash"].ToString())
            {
                error = "Current password is incorrect.";
                return false;
            }

            var newSalt = GenerateSalt();
            var newHash = HashPassword(newPassword, newSalt);

            DatabaseHelper.ExecuteNonQuery(
                "UPDATE Users SET PasswordHash=@h, PasswordSalt=@s, ModifiedOn=GETDATE() WHERE UserID=@uid",
                new List<SqlParameter> {
                DatabaseHelper.Param("@h", newHash),
                DatabaseHelper.Param("@s", newSalt),
                DatabaseHelper.Param("@uid", userId)
                });

            return true;
        }

        private static string GetClientIP()
        {
            try { return HttpContext.Current != null ? HttpContext.Current.Request.UserHostAddress : ""; }
            catch { return ""; }
        }
        public static int GetUserId()
        {
            if (System.Web.HttpContext.Current.Session["UserID"] != null)
                return Convert.ToInt32(System.Web.HttpContext.Current.Session["UserID"]);

            return 0;
        }
    }


}
