using RetailITPortal.App_Code;
using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Web.Script.Serialization;
using System.Web.UI;

public partial class Projects_EditCR : Page
{
    private int _crID;

    protected void Page_Load(object sender, EventArgs e)
    {
        AuthHelper.RequireAuth(this);

        int.TryParse(Request.QueryString["id"], out _crID);

        if (_crID == 0)
        {
            Response.Redirect("~/Projects/ChangeRequestList.aspx");
            return;
        }

        hfCRID.Value = _crID.ToString();
        lnkCancel.NavigateUrl = "~/Projects/CRDetail.aspx?id=" + _crID;

        if (!IsPostBack)
            LoadCR();
    }

    private void LoadCR()
    {
        string sql = @"
        SELECT 
            cr.*,
            u.FullName AS AssigneeName,
            ws.StageName,
            cb.FullName AS CreatedByName
        FROM ChangeRequests cr
        LEFT JOIN Users u 
            ON cr.AssignedTo = u.UserID
        LEFT JOIN WorkflowStages ws 
            ON cr.CurrentStageID = ws.StageID
        LEFT JOIN Users cb 
            ON cr.CreatedBy = cb.UserID
        WHERE cr.CRID = @ID";

        var p = new List<System.Data.SqlClient.SqlParameter>();

        p.Add(DatabaseHelper.Param("@ID", _crID));

        DataTable dt = DatabaseHelper.ExecuteDataTable(sql, p);

        if (dt.Rows.Count == 0)
        {
            Response.Redirect("~/Projects/ChangeRequestList.aspx");
            return;
        }

        DataRow row = dt.Rows[0];

        txtTitle.Text = row["CRTitle"].ToString();
        txtDescription.Text = row["Description"].ToString();
        txtRequestedBy.Text = row["RequestedBy"].ToString();

        txtNotes.Text =
            row["Description"] == DBNull.Value
            ? ""
            : row["Description"].ToString();

        if (row["PlannedDelivery"] != DBNull.Value)
        {
            txtDueDate.Text =
                Convert.ToDateTime(row["PlannedDelivery"])
                .ToString("yyyy-MM-dd");
        }

        if (row["EstimatedHours"] != DBNull.Value)
        {
            txtEstHours.Text =
                row["EstimatedHours"].ToString();
        }

        lblCRNumber.Text = row["CRNumber"].ToString();
        lblStage.Text = row["StageName"].ToString();
        lblCreatedBy.Text = row["CreatedByName"].ToString();

        lblCreatedDate.Text =
            Utilities.FormatDateTime(
                Convert.ToDateTime(row["CreatedOn"])
            );

       
LoadDropdowns(
    row["RequestedByDept"] == DBNull.Value
        ? 0
        : Convert.ToInt32(row["RequestedByDept"]),

    row["AssignedTo"] == DBNull.Value
        ? 0
        : Convert.ToInt32(row["AssignedTo"]),

    row["ProjectID"] == DBNull.Value
        ? 0
        : Convert.ToInt32(row["ProjectID"]),

    row["Priority"] == DBNull.Value
        ? ""
        : row["Priority"].ToString()
);
        LoadApplicationSummary();


    }


    private void LoadApplicationSummary()
    {
        DataTable dt = DatabaseHelper.ExecuteDataTable(@"
SELECT
    ApplicationName,
    ModuleName,
    SubModuleName,
    HostedServer,
    DatabaseServer,
    SchemaName
FROM ChangeRequestApplications
WHERE CRID = @CRID
ORDER BY CRApplicationID",
        new List<System.Data.SqlClient.SqlParameter>
        {
        DatabaseHelper.Param("@CRID", _crID)
        });

        List<object> summary = new List<object>();

        foreach (DataRow row in dt.Rows)
        {
            summary.Add(new
            {
                Application = row["ApplicationName"].ToString(),
                Module = row["ModuleName"].ToString(),
                SubModule = row["SubModuleName"].ToString(),
                HostedServer = row["HostedServer"].ToString(),
                DatabaseServer = row["DatabaseServer"].ToString(),
                SchemaName = row["SchemaName"].ToString()
            });
        }

        JavaScriptSerializer js = new JavaScriptSerializer();

        hfApplicationSummary.Value = js.Serialize(summary);
    }

    private void LoadDropdowns(
        int deptID,
        int assignedID,
        int projectID,
        string priority)
    {
        // Departments
        DataTable depts = DatabaseHelper.ExecuteDataTable(
            "SELECT DepartmentID, DepartmentName FROM Departments ORDER BY DepartmentName",
            null);

        ddlDepartment.Items.Add(
            new System.Web.UI.WebControls.ListItem(
                "-- Select --", "0"));

        foreach (DataRow r in depts.Rows)
        {
            ddlDepartment.Items.Add(
                new System.Web.UI.WebControls.ListItem(
                    r["DepartmentName"].ToString(),
                    r["DepartmentID"].ToString()));
        }

        if (deptID > 0)
            ddlDepartment.SelectedValue = deptID.ToString();

        // Users
        DataTable users = DatabaseHelper.ExecuteDataTable(
            "SELECT UserID, FullName FROM Users WHERE IsActive=1 ORDER BY FullName",
            null);

        ddlAssignedTo.Items.Add(
            new System.Web.UI.WebControls.ListItem(
                "-- Unassigned --", "0"));

        foreach (DataRow r in users.Rows)
        {
            ddlAssignedTo.Items.Add(
                new System.Web.UI.WebControls.ListItem(
                    r["FullName"].ToString(),
                    r["UserID"].ToString()));
        }

        if (assignedID > 0)
            ddlAssignedTo.SelectedValue = assignedID.ToString();

        // Projects
        DataTable projs = DatabaseHelper.ExecuteDataTable(
            "SELECT ProjectID, ProjectTitle FROM Projects WHERE IsActive=1 ORDER BY ProjectTitle",
            null);

        ddlProject.Items.Add(
            new System.Web.UI.WebControls.ListItem(
                "-- None --", "0"));

        foreach (DataRow r in projs.Rows)
        {
            ddlProject.Items.Add(
                new System.Web.UI.WebControls.ListItem(
                    r["ProjectTitle"].ToString(),
                    r["ProjectID"].ToString()));
        }

        if (projectID > 0)
            ddlProject.SelectedValue = projectID.ToString();
        // Applications
        lstApplications.Items.Clear();

        DataTable apps = DatabaseHelper.ExecuteDataTable(@"
SELECT DISTINCT ApplicationName
FROM ApplicationMaster
WHERE IsActive = 1
ORDER BY ApplicationName");

        foreach (DataRow row in apps.Rows)
        {
            lstApplications.Items.Add(
                new System.Web.UI.WebControls.ListItem(
                    row["ApplicationName"].ToString(),
                    row["ApplicationName"].ToString()));
        }

        ddlPriority.SelectedValue = priority;
    }

    protected void btnSave_Click(object sender, EventArgs e)
    {
        if (!Page.IsValid)
            return;

        try
        {
            string sql = @"
            UPDATE ChangeRequests SET
                CRTitle = @Title,
                Description = @Desc,
                RequestedByDept = @Dept,
                Priority = @Pri,
                AssignedTo = @Assigned,
                ProjectID = @Proj,
                RequestedBy = @ReqBy,
                PlannedDelivery = @Due,
                EstimatedHours = @Est,
                ModifiedOn = GETDATE()
            WHERE CRID = @ID";

            var p = new List<System.Data.SqlClient.SqlParameter>();

            p.Add(DatabaseHelper.Param(
                "@Title",
                txtTitle.Text.Trim()));

            p.Add(DatabaseHelper.Param(
                "@Desc",
                txtDescription.Text.Trim()));

            p.Add(DatabaseHelper.Param(
                "@Dept",
                int.Parse(ddlDepartment.SelectedValue)));

            p.Add(DatabaseHelper.Param(
                "@Pri",
                ddlPriority.SelectedValue));

            p.Add(DatabaseHelper.Param(
                "@Assigned",
                ddlAssignedTo.SelectedValue == "0"
                    ? (object)DBNull.Value
                    : int.Parse(ddlAssignedTo.SelectedValue)
            ));

            p.Add(DatabaseHelper.Param(
                "@Proj",
                ddlProject.SelectedValue == "0"
                    ? (object)DBNull.Value
                    : int.Parse(ddlProject.SelectedValue)
            ));

            p.Add(DatabaseHelper.Param(
                "@ReqBy",
                txtRequestedBy.Text.Trim()));

            p.Add(DatabaseHelper.Param(
                "@Due",
                string.IsNullOrEmpty(txtDueDate.Text)
                    ? (object)DBNull.Value
                    : DateTime.Parse(txtDueDate.Text)
            ));

            p.Add(DatabaseHelper.Param(
                "@Est",
                string.IsNullOrEmpty(txtEstHours.Text)
                    ? (object)DBNull.Value
                    : decimal.Parse(txtEstHours.Text)
            ));

            p.Add(DatabaseHelper.Param(
                "@ID",
                _crID));

            DatabaseHelper.ExecuteNonQuery(sql, p);

            // Delete old Application Details
            DatabaseHelper.ExecuteNonQuery(
                "DELETE FROM ChangeRequestApplications WHERE CRID=@CRID",
                new List<SqlParameter>
                {
        DatabaseHelper.Param("@CRID", _crID)
                });

            // Insert updated Application Details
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
            DatabaseHelper.Param("@CRID", _crID),
            DatabaseHelper.Param("@ApplicationName", item.Application),
            DatabaseHelper.Param("@ModuleName", item.Module),
            DatabaseHelper.Param("@SubModuleName", item.SubModule),
            DatabaseHelper.Param("@HostedServer", item.HostedServer),
            DatabaseHelper.Param("@DatabaseServer", item.DatabaseServer),
            DatabaseHelper.Param("@SchemaName", item.SchemaName),
            DatabaseHelper.Param("@CreatedBy", AuthHelper.GetCurrentUserId(Session))
                    });
                }
            }


            AuditHelper.Log(
                Convert.ToInt32(Session["UserID"]),
                "UPDATE",
                "ChangeRequest",
                _crID,
                null,
                "Updated " + lblCRNumber.Text,
                null
            );

            Response.Redirect(
                "~/Projects/CRDetail.aspx?id=" + _crID);
        }
        catch (Exception ex)
        {
            lblMessage.Text = "Error: " + ex.Message;
            lblMessage.CssClass =
                "alert alert-danger d-block mb-3";

            lblMessage.Visible = true;
        }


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
}