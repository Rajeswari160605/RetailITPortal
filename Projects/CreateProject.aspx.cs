using System;
using System.Data;
using System.Data.SqlClient;
using System.Collections.Generic;
using System.Web.UI;
using System.Web.UI.WebControls;
using RetailITPortal.App_Code;
using System.Web.Script.Serialization;
public partial class Projects_CreateProject : Page
{
    private int _editId = 0;

    protected void Page_Load(object sender, EventArgs e)
    {
        // FIXED ROLE CHECK
        AuthHelper.RequireRole(this, "Admin");

        // FIXED SafeInt
        _editId = Utilities.SafeInt(Request.QueryString["edit"], 0);

        if (!IsPostBack)
        {
            PopulateDropdowns();
            ddlProjectStatus.SelectedValue = "New";

            if (_editId > 0)
                LoadForEdit();
            else
                txtStart.Text = DateTime.Today.ToString("yyyy-MM-dd");
        }
    }

    private void PopulateDropdowns()
    {
        DataTable users = DatabaseHelper.ExecuteDataTable(
            "SELECT UserID, FullName FROM Users WHERE IsActive=1 ORDER BY FullName"
        );

        ddlManager.DataSource = users;
        ddlManager.DataTextField = "FullName";
        ddlManager.DataValueField = "UserID";
        ddlManager.DataBind();

        ddlManager.Items.Insert(0, new ListItem("-- Select --", ""));

        // FIXED int
        int uid = AuthHelper.GetUserId();

        if (ddlManager.Items.FindByValue(uid.ToString()) != null)
            ddlManager.SelectedValue = uid.ToString();


        ddlDept.Items.Clear();

        DataTable depts = DatabaseHelper.ExecuteDataTable(
            @"SELECT DepartmentID, DepartmentName
      FROM Departments
      ORDER BY DepartmentName"
        );

        ddlDept.DataSource = depts;
        ddlDept.DataTextField = "DepartmentName";
        ddlDept.DataValueField = "DepartmentID";
        ddlDept.DataBind();
        Response.Write("Department Count = " + ddlDept.Items.Count);

        ddlDept.Items.Insert(0, new ListItem("-- None --", ""));
        // Load Applications

        lstApplications.Items.Clear();

        DataTable apps = DatabaseHelper.ExecuteDataTable(@"
SELECT DISTINCT ApplicationName
FROM ApplicationMaster
WHERE IsActive = 1
ORDER BY ApplicationName");

        foreach (DataRow row in apps.Rows)
        {
            lstApplications.Items.Add(
                new ListItem(
                    row["ApplicationName"].ToString(),
                    row["ApplicationName"].ToString()));
        }
    }

    private void LoadForEdit()
    {
        litTitle.Text = "Edit Project";

        DataTable dt = DatabaseHelper.ExecuteDataTable(
            "SELECT * FROM Projects WHERE ProjectID=@id",
            new List<SqlParameter>
            {
                DatabaseHelper.Param("@id", _editId)
            }
        );

        if (dt.Rows.Count == 0)
            return;

        DataRow r = dt.Rows[0];

        txtName.Text = r["ProjectTitle"].ToString();

        txtDesc.Text =
            r["Description"] != DBNull.Value
            ? r["Description"].ToString()
            : "";

        if (r["AssignedTo"] != DBNull.Value &&
            ddlManager.Items.FindByValue(r["AssignedTo"].ToString()) != null)
        {
            ddlManager.SelectedValue = r["AssignedTo"].ToString();
        }

        if (r["DepartmentID"] != DBNull.Value &&
            ddlDept.Items.FindByValue(r["DepartmentID"].ToString()) != null)
        {
            ddlDept.SelectedValue = r["DepartmentID"].ToString();
        }

        if (r["PlannedStartDate"] != DBNull.Value)
        {
            txtStart.Text =
                Convert.ToDateTime(r["PlannedStartDate"])
                .ToString("yyyy-MM-dd");
        }

        if (r["PlannedEndDate"] != DBNull.Value)
        {
            txtEnd.Text =
                Convert.ToDateTime(r["PlannedEndDate"])
                .ToString("yyyy-MM-dd");
        }

        if (r["BudgetAmount"] != DBNull.Value)
        {
            txtBudget.Text = r["BudgetAmount"].ToString();
        }
        if (r["ProjectStatus"] != DBNull.Value)
        {
            if (ddlProjectStatus.Items.FindByValue(
                r["ProjectStatus"].ToString()) != null)
            {
                ddlProjectStatus.SelectedValue =
                    r["ProjectStatus"].ToString();
            }
        }
        // ===============================
        // Load Application Details Summary
        // ===============================

        DataTable appDetails = DatabaseHelper.ExecuteDataTable(@"
SELECT
    ApplicationName,
    ModuleName,
    SubModuleName,
    HostedServer,
    DatabaseServer,
    SchemaName
FROM ProjectApplications
WHERE ProjectID=@ProjectID
ORDER BY ApplicationName, ModuleName, SubModuleName",
        new List<SqlParameter>
        {
    DatabaseHelper.Param("@ProjectID", _editId)
        });

        JavaScriptSerializer js = new JavaScriptSerializer();

        var rows = new List<ApplicationDetailItem>();

        foreach (DataRow dr in appDetails.Rows)
        {
            rows.Add(new ApplicationDetailItem
            {
                Application = dr["ApplicationName"].ToString(),
                Module = dr["ModuleName"].ToString(),
                SubModule = dr["SubModuleName"].ToString(),
                HostedServer = dr["HostedServer"].ToString(),
                DatabaseServer = dr["DatabaseServer"].ToString(),
                SchemaName = dr["SchemaName"].ToString()
            });
        }

        hfApplicationSummary.Value = js.Serialize(rows);
    }


    protected void btnSave_Click(object sender, EventArgs e)
    {
        if (!Page.IsValid)
            return;

        try
        {
            int uid = AuthHelper.GetUserId();

            if (_editId > 0)
            {
                DatabaseHelper.ExecuteNonQuery(
     @"UPDATE Projects
     SET ProjectTitle=@title,
    Description=@desc,
    ProjectStatus=@status,
          AssignedTo=@mgr,
          DepartmentID=@dept,
          PlannedStartDate=@start,
          PlannedEndDate=@end,
          BudgetAmount=@budget,
          ModifiedOn=GETDATE()
      WHERE ProjectID=@id",

     new List<SqlParameter>
     {
        DatabaseHelper.Param("@title", txtName.Text.Trim()),
        DatabaseHelper.Param("@desc", txtDesc.Text.Trim()),
        DatabaseHelper.NullableParam("@mgr", ddlManager.SelectedValue),
        DatabaseHelper.NullableParam("@dept", ddlDept.SelectedValue),
        DatabaseHelper.NullableParam("@start", txtStart.Text),
        DatabaseHelper.NullableParam("@end", txtEnd.Text),
        DatabaseHelper.NullableParam("@budget", txtBudget.Text),
        DatabaseHelper.Param("@status",
    ddlProjectStatus.SelectedValue),
        DatabaseHelper.Param("@id", _editId)
     }

 );
                // ==========================================
                // Delete old Application Details
                // ==========================================

                DatabaseHelper.ExecuteNonQuery(
                    "DELETE FROM ProjectApplications WHERE ProjectID=@ProjectID",
                    new List<SqlParameter>
                    {
        DatabaseHelper.Param("@ProjectID", _editId)
                    });

                // ==========================================
                // Insert updated Application Details
                // ==========================================

                if (!string.IsNullOrWhiteSpace(hfApplicationSummary.Value))
                {
                    JavaScriptSerializer js = new JavaScriptSerializer();

                    List<ApplicationDetailItem> items =
                        js.Deserialize<List<ApplicationDetailItem>>(hfApplicationSummary.Value);

                    foreach (ApplicationDetailItem item in items)
                    {
                        DatabaseHelper.ExecuteNonQuery(@"
INSERT INTO ProjectApplications
(
    ProjectID,
    ApplicationName,
    ModuleName,
    SubModuleName,
    HostedServer,
    DatabaseServer,
    SchemaName,
    CreatedBy
)
VALUES
(
    @ProjectID,
    @ApplicationName,
    @ModuleName,
    @SubModuleName,
    @HostedServer,
    @DatabaseServer,
    @SchemaName,
    @CreatedBy
)",
                        new List<SqlParameter>
                        {
            DatabaseHelper.Param("@ProjectID", _editId),
            DatabaseHelper.Param("@ApplicationName", item.Application),
            DatabaseHelper.Param("@ModuleName", item.Module),
            DatabaseHelper.Param("@SubModuleName", item.SubModule),
            DatabaseHelper.Param("@HostedServer", item.HostedServer),
            DatabaseHelper.Param("@DatabaseServer", item.DatabaseServer),
            DatabaseHelper.Param("@SchemaName", item.SchemaName),
            DatabaseHelper.Param("@CreatedBy", uid)
                        });
                    }
                }
                // FIXED AuditHelper.Log
                AuditHelper.Log(
                    uid,
                    "UPDATE",
                    "Project",
                    _editId,
                    "",
                    "Updated project",
                    Request.UserHostAddress
                );

                Response.Redirect("ProjectDetail.aspx?id=" + _editId);
            }
            else
            {
                string projectCode = "PRJ" + DateTime.Now.ToString("yyyyMMddHHmmss");

                int projId = DatabaseHelper.InsertAndGetId(
                    @"INSERT INTO Projects
    (
        ProjectCode,
        ProjectTitle,
        Description,
 ProjectStatus,
        DepartmentID,
 
        AssignedTo,
        PlannedStartDate,
        PlannedEndDate,
        BudgetAmount,
        IsActive,
        CreatedBy,
        CreatedOn,
        ModifiedOn
    )
    VALUES
    (
        @code,
        @title,
        @desc,
@status,
        @dept,
        @mgr,
        @start,
        @end,
        @budget,
        1,
        @uid,
        GETDATE(),
        GETDATE()
    );

    SELECT SCOPE_IDENTITY();",

                    new List<SqlParameter>
                    {
        DatabaseHelper.Param("@code", projectCode),
        DatabaseHelper.Param("@title", txtName.Text.Trim()),
        DatabaseHelper.Param("@desc", txtDesc.Text.Trim()),
        DatabaseHelper.NullableParam("@dept", ddlDept.SelectedValue),
        DatabaseHelper.NullableParam("@mgr", ddlManager.SelectedValue),
        DatabaseHelper.NullableParam("@start", txtStart.Text),
        DatabaseHelper.NullableParam("@end", txtEnd.Text),
        DatabaseHelper.NullableParam("@budget", txtBudget.Text),
        DatabaseHelper.Param("@status",
    ddlProjectStatus.SelectedValue),
        DatabaseHelper.Param("@uid", uid)
                    }
                );
                // Save Application Details
                if (!string.IsNullOrWhiteSpace(hfApplicationSummary.Value))
                {
                    JavaScriptSerializer js = new JavaScriptSerializer();

                    List<ApplicationDetailItem> items =
                        js.Deserialize<List<ApplicationDetailItem>>(hfApplicationSummary.Value);

                    foreach (ApplicationDetailItem item in items)
                    {
                        DatabaseHelper.ExecuteNonQuery(@"
INSERT INTO ProjectApplications
(
    ProjectID,
    ApplicationName,
    ModuleName,
    SubModuleName,
    HostedServer,
    DatabaseServer,
    SchemaName,
    CreatedBy
)
VALUES
(
    @ProjectID,
    @ApplicationName,
    @ModuleName,
    @SubModuleName,
    @HostedServer,
    @DatabaseServer,
    @SchemaName,
    @CreatedBy
)",
                        new List<SqlParameter>
                        {
            DatabaseHelper.Param("@ProjectID", projId),
            DatabaseHelper.Param("@ApplicationName", item.Application),
            DatabaseHelper.Param("@ModuleName", item.Module),
            DatabaseHelper.Param("@SubModuleName", item.SubModule),
            DatabaseHelper.Param("@HostedServer", item.HostedServer),
            DatabaseHelper.Param("@DatabaseServer", item.DatabaseServer),
            DatabaseHelper.Param("@SchemaName", item.SchemaName),
            DatabaseHelper.Param("@CreatedBy", uid)
                        });
                    }
                }
                // FIXED AuditHelper.Log
                AuditHelper.Log(
                    uid,
                    "CREATE",
                    "Project",
                    projId,
                    "",
                    "Created project",
                    Request.UserHostAddress
                );

                Response.Redirect("ProjectDetail.aspx?id=" + projId);
            }
        }
        catch (Exception ex)
        {
            pnlError.Visible = true;
            litError.Text = "Error: " + ex.Message;
        }
    }
}
public class ApplicationDetailItem
{
    public string Application { get; set; }
    public string Module { get; set; }
    public string SubModule { get; set; }
    public string HostedServer { get; set; }
    public string DatabaseServer { get; set; }
    public string SchemaName { get; set; }
}