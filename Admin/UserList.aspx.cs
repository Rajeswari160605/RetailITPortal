using RetailITPortal.App_Code;
using System;
using System.Collections.Generic;
using System.Data;
using System.Web.UI;
using System.Web.UI.WebControls;


public partial class Admin_UserList : Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
        AuthHelper.RequireRole(this, "Admin");
        if (!IsPostBack) LoadUsers();
    }

    private void LoadUsers()
    {
        DataTable dt = DatabaseHelper.ExecuteDataTable(@"
    SELECT u.UserID, u.FullName, u.Username, u.Email,
           u.Designation, u.WorkLocation, u.IsActive
    FROM Users u
    ORDER BY u.FullName");
        gvUsers.DataSource = dt;
        gvUsers.DataBind();
    }

    protected void gvUsers_RowCommand(object sender, GridViewCommandEventArgs e)
    {
        if (e.CommandName == "ToggleActive")
        {
            string[] parts = e.CommandArgument.ToString().Split('|');
            int userId = int.Parse(parts[0]);
            bool isActive = parts[1] == "True";

            DatabaseHelper.ExecuteNonQuery(
                "UPDATE Users SET IsActive=@v WHERE UserID=@id",
                new List<System.Data.SqlClient.SqlParameter>
                {
            DatabaseHelper.Param("@v", !isActive),
            DatabaseHelper.Param("@id", userId)
                });

            int uid = AuthHelper.GetUserId();

            AuditHelper.Log(
                    uid,"TOGGLE_USER", "User", userId, isActive.ToString(),          // old value
                    (!isActive).ToString(),       // new value
                    "Status toggled"
                           );

            LoadUsers();
        }
    }
}
