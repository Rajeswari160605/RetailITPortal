using RetailITPortal.App_Code;
using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.IO;
using System.Runtime.Remoting.Contexts;
using System.Security.Cryptography;
using System.Web;
using System.Web.Script.Serialization;
using System.Web.UI;
using System.Web.UI.WebControls;
public partial class Projects_CreateProject : Page
{
    private int _editId = 0;

    protected void Page_Load(object sender, EventArgs e)
    {
        // FIXED ROLE CHECK
        AuthHelper.RequireRole(this, "Admin");

        // FIXED SafeInt
        _editId = Utilities.SafeInt(Request.QueryString["edit"], 0);
        // ==========================================
        // GET TEMP FILES
        // ==========================================

        if (Request.QueryString["action"] == "gettempfiles")
        {
            string tempFolderName = "";

            if (Session["ProjectTempFolder"] != null)
            {
                tempFolderName = Session["ProjectTempFolder"].ToString();
            }

            List<string> files = new List<string>();

            if (!string.IsNullOrWhiteSpace(tempFolderName))
            {
                string tempFolder = Path.Combine(
                    Server.MapPath("~/Uploads/Temp"),
                    tempFolderName);

                if (Directory.Exists(tempFolder))
                {
                    foreach (string file in Directory.GetFiles(tempFolder))
                    {
                        files.Add(Path.GetFileName(file));
                    }
                }
            }

            JavaScriptSerializer js = new JavaScriptSerializer();

            Response.Clear();
            Response.ContentType = "application/json";
            Response.Write(js.Serialize(files));
            Response.End();
            return;
        }

        if (!IsPostBack)
        {
            PopulateDropdowns();
            ddlProjectStatus.SelectedValue = "New";

            if (_editId > 0)
            {
                LoadForEdit();

                LoadProjectDocuments();
            }
            else
            {
                txtStart.Text = DateTime.Today.ToString("yyyy-MM-dd");
            }
        }

        // ==========================================
        // UPLOAD TEMP FILES
        // ==========================================

        if (Request.QueryString["action"] == "uploadtemp")
        {
            string tempFolderName = "";

            if (Session["ProjectTempFolder"] == null)
            {
                tempFolderName = Guid.NewGuid().ToString();

                Session["ProjectTempFolder"] = tempFolderName;
            }
            else
            {
                tempFolderName = Session["ProjectTempFolder"].ToString();
            }

            string tempFolderPath = Path.Combine(
                Server.MapPath("~/Uploads/Temp"),
                tempFolderName);

            if (!Directory.Exists(tempFolderPath))
            {
                Directory.CreateDirectory(tempFolderPath);
            }

            for (int i = 0; i < Request.Files.Count; i++)
            {
                HttpPostedFile postedFile = Request.Files[i];

                if (postedFile == null || postedFile.ContentLength == 0)
                    continue;

                string fileName = Path.GetFileName(postedFile.FileName);

                string destination = Path.Combine(tempFolderPath, fileName);

                // Prevent duplicate names
                if (File.Exists(destination))
                {
                    string extension = Path.GetExtension(fileName);

                    fileName =
                        Path.GetFileNameWithoutExtension(fileName)
                        + "_"
                        + DateTime.Now.ToString("yyyyMMddHHmmssfff")
                        + extension;

                    destination = Path.Combine(tempFolderPath, fileName);
                }

                postedFile.SaveAs(destination);
            }

            Response.Clear();
            Response.Write("SUCCESS");
            Response.End();
            return;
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
                SaveProjectDocuments(_editId, uid);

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
                SaveProjectDocuments(projId, uid);
                Response.Redirect("ProjectDetail.aspx?id=" + projId);
            }
        }
        catch (Exception ex)
        {
            pnlError.Visible = true;
            litError.Text = "Error: " + ex.Message;
        }
    }
    private void SaveProjectDocuments(int projectId, int uploadedBy)
    {
       

        // ==========================================
        // GET TEMP FOLDER
        // ==========================================

        if (Session["ProjectTempFolder"] == null)
            return;

        string tempFolderName = Session["ProjectTempFolder"].ToString();

        string tempFolderPath = Path.Combine(
            Server.MapPath("~/Uploads/Temp"),
            tempFolderName);

        if (!Directory.Exists(tempFolderPath))
            return;
        // ==========================================
        // CREATE PROJECT FOLDER
        // ==========================================

        string projectFolder = Path.Combine(
            Server.MapPath("~/Uploads/Projects"),
            "PROJECT" + projectId);

        if (!Directory.Exists(projectFolder))
        {
            Directory.CreateDirectory(projectFolder);
        }
        // ==========================================
        // MOVE FILES TO PROJECT FOLDER
        // ==========================================

        foreach (string tempFile in Directory.GetFiles(tempFolderPath))
        {
            string fileName = Path.GetFileName(tempFile);

            string destinationFile = Path.Combine(
                projectFolder,
                fileName);

            File.Move(tempFile, destinationFile);

            FileInfo fileInfo = new FileInfo(destinationFile);

            DatabaseHelper.ExecuteNonQuery(
                @"INSERT INTO ProjectDocuments
        (
            ProjectID,
            OriginalFileName,
            StoredFileName,
            FilePath,
            FileSize,
            FileType,
            UploadedBy,
            UploadedOn,
            IsActive
        )
        VALUES
        (
            @ProjectID,
            @OriginalFileName,
            @StoredFileName,
            @FilePath,
            @FileSize,
            @FileType,
            @UploadedBy,
            GETDATE(),
            1
        )",
                new List<SqlParameter>
                {
            DatabaseHelper.Param("@ProjectID", projectId),
            DatabaseHelper.Param("@OriginalFileName", fileName),
            DatabaseHelper.Param("@StoredFileName", fileName),
            DatabaseHelper.Param("@FilePath", destinationFile),
            DatabaseHelper.Param("@FileSize", fileInfo.Length),
            DatabaseHelper.Param("@FileType", fileInfo.Extension),
            DatabaseHelper.Param("@UploadedBy", uploadedBy)
                });
        }
        // ==========================================
        // CLEAN TEMP FOLDER
        // ==========================================

        Directory.Delete(tempFolderPath, true);

        Session.Remove("ProjectTempFolder");
    }

    private void LoadProjectDocuments()
    {
       
        DataTable dt = DatabaseHelper.ExecuteDataTable(
            @"SELECT
            DocumentID,
            OriginalFileName,

            UploadedOn,
            UploadedBy,
            FileSize,
            FileType
          FROM ProjectDocuments
          WHERE ProjectID=@ProjectID
            AND IsActive=1
          ORDER BY UploadedOn DESC",
            new List<SqlParameter>
            {
            DatabaseHelper.Param("@ProjectID", _editId)
            });

        if (dt.Rows.Count > 0)
        {
            pnlExistingDocuments.Visible = true;

            gvProjectDocuments.DataSource = dt;
            gvProjectDocuments.DataBind();
        }
        else
        {
            pnlExistingDocuments.Visible = false;
        }
    }
    protected void gvProjectDocuments_RowCommand(object sender, GridViewCommandEventArgs e)
    {
        if (e.CommandName == "Delete")
        {
            int documentId = Convert.ToInt32(e.CommandArgument);

            DataTable dt = DatabaseHelper.ExecuteDataTable(
                @"SELECT FilePath
          FROM ProjectDocuments
          WHERE DocumentID=@DocumentID",
                new List<SqlParameter>
                {
            DatabaseHelper.Param("@DocumentID", documentId)
                });

            if (dt.Rows.Count == 0)
                return;

            string filePath = dt.Rows[0]["FilePath"].ToString();

            // Delete physical file
            if (File.Exists(filePath))
            {
                File.Delete(filePath);
            }

            // Soft delete in database
            DatabaseHelper.ExecuteNonQuery(
                @"UPDATE ProjectDocuments
          SET IsActive = 0
          WHERE DocumentID=@DocumentID",
                new List<SqlParameter>
                {
            DatabaseHelper.Param("@DocumentID", documentId)
                });

            // Reload Grid
            Response.Redirect("CreateProject.aspx?edit=" + _editId);
        }
        if (e.CommandName == "Download")
        {
            int documentId = Convert.ToInt32(e.CommandArgument);

            DataTable dt = DatabaseHelper.ExecuteDataTable(
                @"SELECT OriginalFileName,
                     FilePath
              FROM ProjectDocuments
              WHERE DocumentID=@DocumentID",
                new List<SqlParameter>
                {
                DatabaseHelper.Param("@DocumentID", documentId)
                });

            if (dt.Rows.Count == 0)
                return;

            string filePath = dt.Rows[0]["FilePath"].ToString();
            string originalFileName = dt.Rows[0]["OriginalFileName"].ToString();

            if (!File.Exists(filePath))
            {
                ScriptManager.RegisterStartupScript(
                    this,
                    GetType(),
                    "msg",
                    "alert('File not found.');",
                    true);

                return;
            }

            Response.Clear();
            Response.ContentType = "application/octet-stream";
            Response.AppendHeader(
                "Content-Disposition",
                "attachment; filename=\"" + originalFileName + "\"");

            Response.TransmitFile(filePath);
            Response.End();
        }
        if (e.CommandName == "View")
        {
            int documentId = Convert.ToInt32(e.CommandArgument);

            DataTable dt = DatabaseHelper.ExecuteDataTable(
                @"SELECT OriginalFileName,
                 FilePath
          FROM ProjectDocuments
          WHERE DocumentID=@DocumentID",
                new List<SqlParameter>
                {
            DatabaseHelper.Param("@DocumentID", documentId)
                });

            if (dt.Rows.Count == 0)
                return;

            string filePath = dt.Rows[0]["FilePath"].ToString();

            if (!File.Exists(filePath))
            {
                ScriptManager.RegisterStartupScript(
                    this,
                    GetType(),
                    "msg",
                    "alert('File not found.');",
                    true);

                return;
            }

            Response.Clear();

            Response.ContentType = MimeMapping.GetMimeMapping(filePath);

            Response.AppendHeader(
                "Content-Disposition",
                "inline; filename=\"" + Path.GetFileName(filePath) + "\"");

            Response.TransmitFile(filePath);

            Response.End();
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