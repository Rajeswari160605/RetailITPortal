using RetailITPortal.App_Code;
using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using System.Web.Script.Services;
using System.Web.Services;
using System.Web.UI;
using System.Web.UI.WebControls;
using System.Web.Script.Serialization;
using System.Collections;

public partial class Projects_CreateCR : Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
        AuthHelper.RequireAuth(this);
        if (!IsPostBack) LoadDropdowns();
    }

    private void LoadDropdowns()
    {
        // Departments
        ddlReqDept.Items.Add(new ListItem("-- Select --", ""));

        var depts = DatabaseHelper.ExecuteDataTable(
            @"SELECT DepartmentID,
             DepartmentName
      FROM Departments
      WHERE IsActive = 1
      ORDER BY DepartmentName");

        ddlReqDept.Items.Clear();

        foreach (DataRow row in depts.Rows)
        {
            ddlReqDept.Items.Add(
                new ListItem(
                    row["DepartmentName"].ToString(),
                    row["DepartmentID"].ToString()));
        }



        // Requesters (all active users)
        ddlRequester.Items.Add(new ListItem("-- Select --", ""));
        var users = DatabaseHelper.ExecuteDataTable("SELECT UserID, FullName FROM Users WHERE IsActive=1 ORDER BY FullName");
        foreach (DataRow row in users.Rows)
            ddlRequester.Items.Add(new ListItem(row["FullName"].ToString(), row["UserID"].ToString()));

        // Assignees (developers + PM)
        ddlAssignee.Items.Add(new ListItem("-- Not Assigned --", ""));
        var devs = DatabaseHelper.ExecuteDataTable(@"
            SELECT DISTINCT u.UserID, u.FullName FROM Users u
            JOIN UserRoles ur ON u.UserID=ur.UserID JOIN Roles r ON ur.RoleID=r.RoleID
            WHERE r.RoleName IN ('Developer','Project Manager','Admin') AND u.IsActive=1
            ORDER BY u.FullName");
        foreach (DataRow row in devs.Rows)
            ddlAssignee.Items.Add(new ListItem(row["FullName"].ToString(), row["UserID"].ToString()));
        // Applications
        lstApplications.Items.Clear();

        var apps = DatabaseHelper.ExecuteDataTable(@"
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

        // Projects
        ddlProject.Items.Add(new ListItem("-- None --", ""));
        var projs = DatabaseHelper.ExecuteDataTable("SELECT ProjectID, ProjectCode+' - '+ProjectTitle AS Name FROM Projects WHERE IsActive=1 ORDER BY ProjectCode");
        foreach (DataRow row in projs.Rows)
            ddlProject.Items.Add(new ListItem(row["Name"].ToString(), row["ProjectID"].ToString()));
    }

    protected void btnSave_Click(object sender, EventArgs e)
    {
        if (!Page.IsValid)
            return;

        try
        {
            var crNumber = DatabaseHelper.GetNextSequence("CR");
            int initStage = WorkflowHelper.GetInitialStage("CR");
            int userId = AuthHelper.GetCurrentUserId(Session);

            // Get selected application names
            string selectedApps = string.Join(",",
                lstApplications.Items.Cast<ListItem>()
                .Where(x => x.Selected)
                .Select(x => x.Value));

            var p = new List<SqlParameter>
        {
            DatabaseHelper.Param("@crn", crNumber),
            DatabaseHelper.Param("@title", txtTitle.Text.Trim()),
            DatabaseHelper.Param("@desc", txtDescription.Text.Trim()),
            DatabaseHelper.Param("@pri", ddlPriority.SelectedValue),
            DatabaseHelper.Param("@app", selectedApps),
            DatabaseHelper.NullableParam("@apptype", ddlAppType.SelectedValue),
            DatabaseHelper.NullableParam("@dept", ddlReqDept.SelectedValue),
            DatabaseHelper.NullableParam("@reqby", ddlRequester.SelectedValue),
            DatabaseHelper.NullableParam("@ass", ddlAssignee.SelectedValue),
            DatabaseHelper.NullableParam("@proj", ddlProject.SelectedValue),
            DatabaseHelper.NullableParam("@del", txtDelivery.Text),
            DatabaseHelper.NullableParam("@esthr", txtEstHrs.Text),
            DatabaseHelper.Param("@stage", initStage),
            DatabaseHelper.Param("@wf", GetCRWorkflowId()),
            DatabaseHelper.Param("@uid", userId)
        };

            int crId = DatabaseHelper.InsertAndGetId(@"
            INSERT INTO ChangeRequests
                (CRNumber, CRTitle, Description, Priority, ApplicationName, ApplicationType,
                 RequestedByDept, RequestedBy, AssignedTo, ProjectID, PlannedDelivery, EstimatedHours,
                 CurrentStageID, WorkflowTypeID, CreatedBy, CreatedOn, IsActive)
            VALUES
                (@crn, @title, @desc, @pri, @app, @apptype,
                 @dept, @reqby, @ass, @proj, @del, @esthr,
                 @stage, @wf, @uid, GETDATE(), 1)", p);

            // Log initial stage
            WorkflowHelper.MoveCRStage(
                crId,
                initStage,
                userId,
                "CR Created",
                null
            );

            // Notify assignee
            if (!string.IsNullOrEmpty(ddlAssignee.SelectedValue))
            {
                NotificationHelper.Create(
                    int.Parse(ddlAssignee.SelectedValue),
                    "New CR Assigned",
                    "CR " + crNumber + " has been assigned to you.",
                    "CR",
                    crId
                );
            }
            // Save Application Details
            if (!string.IsNullOrWhiteSpace(hfApplicationSummary.Value))
            {
                JavaScriptSerializer js = new JavaScriptSerializer();

                List<CRApplicationItem> items =
                    js.Deserialize<List<CRApplicationItem>>(hfApplicationSummary.Value);

                foreach (CRApplicationItem item in items)
                {
                    DatabaseHelper.ExecuteNonQuery(@"
INSERT INTO ChangeRequestApplications
(
    CRID,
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
    @CRID,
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
            DatabaseHelper.Param("@CRID", crId),
            DatabaseHelper.Param("@ApplicationName", item.Application),
            DatabaseHelper.Param("@ModuleName", item.Module),
            DatabaseHelper.Param("@SubModuleName", item.SubModule),
            DatabaseHelper.Param("@HostedServer", item.HostedServer),
            DatabaseHelper.Param("@DatabaseServer", item.DatabaseServer),
            DatabaseHelper.Param("@SchemaName", item.SchemaName),
            DatabaseHelper.Param("@CreatedBy", userId)
                    });
                }
            }

            Response.Redirect("CRDetail.aspx?id=" + crId +
                "&msg=Change+Request+created+successfully.&t=success");
        }
        catch (Exception ex)
        {
            pnlMsg.CssClass = "alert alert-danger mb-3";
            pnlMsg.Visible = true;
            lblMsg.Text = "Error: " + ex.Message;
        }
    }

    private int GetCRWorkflowId()
    {
        var result = DatabaseHelper.ExecuteScalar("SELECT WorkflowTypeID FROM WorkflowTypes WHERE TypeCode='CR'");
        return result != null ? Convert.ToInt32(result) : 1;

    }
    public class CRApplicationItem
    {
        public string Application { get; set; }
        public string Module { get; set; }
        public string SubModule { get; set; }
        public string HostedServer { get; set; }
        public string DatabaseServer { get; set; }
        public string SchemaName { get; set; }
    }
    [WebMethod]
    [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
    public static List<string> GetModules(string applications)
    {
        List<string> modules = new List<string>();

        if (string.IsNullOrWhiteSpace(applications))
            return modules;

        string[] appList = applications.Split(',');

        string inClause = string.Join(",",
            appList.Select(a => "'" + a.Trim().Replace("'", "''") + "'"));

        string sql = @"
        SELECT DISTINCT ModuleName
        FROM ApplicationMaster
        WHERE IsActive = 1
        AND ApplicationName IN (" + inClause + @")
        ORDER BY ModuleName";

        DataTable dt = DatabaseHelper.ExecuteDataTable(sql);

        foreach (DataRow row in dt.Rows)
        {
            modules.Add(row["ModuleName"].ToString());
        }

        return modules;
    }
}
