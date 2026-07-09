using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using RetailITPortal.App_Code;

public partial class Admin_Profile : Page
{
    private int _userID;

    protected void Page_Load(object sender, EventArgs e)
    {
        AuthHelper.RequireAuth(this);

        _userID = Convert.ToInt32(Session["UserID"]);

        if (!IsPostBack)
            LoadProfile();
    }

    private void LoadProfile()
    {
        string sql = @"
            SELECT u.UserID,
                   u.FullName,
                   u.Username,
                   u.Email,
                  u.Phone,
                   u.Designation,
                   u.WorkLocation,
                   u.IsActive,
                   u.LastLoginOn,
                   r.RoleName,
                   d.DepartmentName
            FROM Users u
            LEFT JOIN Roles r ON u.RoleID = r.RoleID
            LEFT JOIN Departments d ON u.DepartmentID = d.DepartmentID
            WHERE u.UserID = @UserID";

        var p = new List<SqlParameter>();
        p.Add(DatabaseHelper.Param("@UserID", _userID));

        DataTable dt = DatabaseHelper.ExecuteDataTable(sql, p);

        if (dt.Rows.Count == 0)
            return;

        DataRow row = dt.Rows[0];

        txtFullName.Text = row["FullName"].ToString();
        txtEmail.Text = row["Email"].ToString();
        txtMobile.Text = row["Phone"].ToString();
        txtDesignation.Text = row["Designation"].ToString();
        txtUsername.Text = row["Username"].ToString();

        if (ddlWorkLocation.Items.FindByValue(row["WorkLocation"].ToString()) != null)
            ddlWorkLocation.SelectedValue = row["WorkLocation"].ToString();

        avatarDisplay.InnerHtml = GetInitials(row["FullName"].ToString());
        nameDisplay.InnerText = row["FullName"].ToString();

        roleDisplay.InnerText =
            row["RoleName"] == DBNull.Value ? "" : row["RoleName"].ToString();

        deptDisplay.InnerText =
            row["DepartmentName"] == DBNull.Value ? "" : row["DepartmentName"].ToString();

        lastLoginDisplay.InnerText =
     row["LastLoginOn"] == DBNull.Value
         ? "Never"
         : Convert.ToDateTime(row["LastLoginOn"]).ToString("dd-MMM-yyyy HH:mm");

        LoadStats();
        LoadRecentActivity();
    }

    private void LoadStats()
    {
        string sql = @"
            SELECT
            (SELECT COUNT(*) FROM Tasks WHERE AssignedTo=@UID) AS TotalTasks,
            (SELECT COUNT(*)
             FROM Tasks t
             JOIN WorkflowStages ws ON t.CurrentStageID = ws.StageID
             WHERE t.AssignedTo=@UID AND ws.IsFinal = 1) AS DoneTasks,
            (SELECT COUNT(*) FROM ChangeRequests WHERE AssignedTo=@UID) AS TotalCRs,
            (SELECT ISNULL(SUM(HoursSpent),0)
             FROM TimeLogs
             WHERE UserID=@UID) AS TotalHours";

        var p = new List<SqlParameter>();
        p.Add(DatabaseHelper.Param("@UID", _userID));

        DataTable dt = DatabaseHelper.ExecuteDataTable(sql, p);

        if (dt.Rows.Count > 0)
        {
            lblTaskCount.Text = dt.Rows[0]["TotalTasks"].ToString();
            lblTaskDone.Text = dt.Rows[0]["DoneTasks"].ToString();
            lblCRCount.Text = dt.Rows[0]["TotalCRs"].ToString();
            lblHours.Text = dt.Rows[0]["TotalHours"].ToString();
        }
    }

    private void LoadRecentActivity()
    {
        string sql = @"
        SELECT TOP 10
               Action,
               EntityType,
               EntityID,
               ActionOn
        FROM AuditLog
        WHERE UserID=@UID
        ORDER BY ActionOn DESC";

        var p = new List<System.Data.SqlClient.SqlParameter>();
        p.Add(DatabaseHelper.Param("@UID", _userID));

        DataTable dt = DatabaseHelper.ExecuteDataTable(sql, p);

        gvActivity.DataSource = dt;
        gvActivity.DataBind();
    }

    protected void btnSave_Click(object sender, EventArgs e)
    {
        if (!Page.IsValid)
            return;

        try
        {
            string sql = @"
                UPDATE Users
                SET FullName=@Name,
                    Email=@Email,
                     Phone=@Mobile,
                    Designation=@Desig,
                    WorkLocation=@Loc
                WHERE UserID=@UID";

            var p = new List<SqlParameter>();

            p.Add(DatabaseHelper.Param("@Name", txtFullName.Text.Trim()));
            p.Add(DatabaseHelper.Param("@Email", txtEmail.Text.Trim()));
            p.Add(DatabaseHelper.Param("@Mobile", txtMobile.Text.Trim()));
            p.Add(DatabaseHelper.Param("@Desig", txtDesignation.Text.Trim()));
            p.Add(DatabaseHelper.Param("@Loc", ddlWorkLocation.SelectedValue));
            p.Add(DatabaseHelper.Param("@UID", _userID));

            DatabaseHelper.ExecuteNonQuery(sql, p);

            Session["FullName"] = txtFullName.Text.Trim();

            ShowMessage("Profile updated successfully.", "success");

            LoadProfile();
        }
        catch (Exception ex)
        {
            ShowMessage("Error: " + ex.Message, "danger");
        }
    }

    private void ShowMessage(string msg, string type)
    {
        lblMessage.Text = msg;
        lblMessage.CssClass = "alert alert-" + type + " d-block mb-3";
        lblMessage.Visible = true;
    }

    private string GetInitials(string name)
    {
        string[] parts = name.Split(' ');

        string ini = "";

        foreach (string part in parts)
        {
            if (part.Length > 0)
                ini += part[0];
        }

        return ini.Length > 2
            ? ini.Substring(0, 2).ToUpper()
            : ini.ToUpper();
    }
}