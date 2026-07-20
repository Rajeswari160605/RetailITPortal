using System;
using System.Data;
using System.Web.UI;
using System.Web.UI.WebControls;
using RetailITPortal.App_Code;

public partial class Projects_ProjectList : Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
        AuthHelper.RequireAuth(this);
        if (!IsPostBack) { LoadDepts(); LoadProjects(); }
    }


    private void LoadDepts()
    {
        DataTable dt = DatabaseHelper.ExecuteDataTable(
            @"SELECT DepartmentID, DepartmentName
          FROM Departments
          ORDER BY DepartmentName");

        ddlDept.DataSource = dt;
        ddlDept.DataTextField = "DepartmentName";
        ddlDept.DataValueField = "DepartmentName";
        ddlDept.DataBind();

        ddlDept.Items.Insert(0, new ListItem("All Depts", ""));
    }


    private void LoadProjects()
    {
        int userId = AuthHelper.GetCurrentUserId(Session);
        bool isAdmin = userId == 1;

        string sql = @"SELECT
    p.ProjectID,
    p.ProjectTitle AS ProjectName,
    p.Description,
    p.PlannedStartDate AS StartDate,
    p.ProjectStatus,
    p.IsActive,
    u.FullName AS ManagerName,
    d.DepartmentName,
    (SELECT COUNT(*) FROM ChangeRequests WHERE ProjectID=p.ProjectID) AS CRCount,
    (SELECT COUNT(*) FROM Tasks WHERE ProjectID=p.ProjectID) AS TaskCount
FROM Projects p
LEFT JOIN Users u ON p.AssignedTo = u.UserID
LEFT JOIN Departments d ON p.DepartmentID = d.DepartmentID
WHERE 1=1";

        if (!isAdmin)
        {
            sql += " AND p.AssignedTo = " + userId;
        }

        if (!string.IsNullOrEmpty(ddlStatus.SelectedValue))
        {
            sql += " AND p.ProjectStatus = '" +
                   ddlStatus.SelectedValue.Replace("'", "''") + "'";
        }

        if (!string.IsNullOrEmpty(ddlDept.SelectedValue))
           
sql += " AND d.DepartmentName='" +
       ddlDept.SelectedValue.Replace("'", "''") + "'";



        if (!string.IsNullOrEmpty(txtSearch.Text.Trim()))
            sql += " AND p.ProjectTitle LIKE '%" + txtSearch.Text.Trim().Replace("'", "''") + "%'";

        sql += " ORDER BY p.CreatedOn DESC";

        DataTable dt = DatabaseHelper.ExecuteDataTable(sql);

        if (dt.Rows.Count == 0)
        {
            rptProjects.Visible = false;
            pnlNoProjects.Visible = true;
        }
        else
        {
            rptProjects.Visible = true;
            pnlNoProjects.Visible = false;

            rptProjects.DataSource = dt;
            rptProjects.DataBind();
        }
    }

    protected void btnFilter_Click(object sender, EventArgs e) { LoadProjects(); }
    protected void btnReset_Click(object sender, EventArgs e)
    {
        ddlStatus.SelectedIndex = 0; ddlDept.SelectedIndex = 0; txtSearch.Text = "";
        LoadProjects();
    }
}
