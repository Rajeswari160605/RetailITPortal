using RetailITPortal.App_Code;
using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.IO;
using System.Linq;
using System.Text;
using System.Web;
using System.Web.Script.Serialization;
using System.Web.UI;
using System.Web.UI.WebControls;


public partial class Tasks_CreateTask : Page
{
private int editTaskId = 0;


    protected void Page_Load(object sender, EventArgs e)
    {
        AuthHelper.RequireAuth(this);
        // ==========================================
        // AJAX TEST

        // ==========================================


        if (Request.QueryString["action"] == "test")
        {
            Response.Clear();
            Response.Write("OK");
            Response.End();
            return;
        }
        if (Request.QueryString["action"] == "uploadtemp")
        {
            string tempFolderName = "";

            if (Session["TaskTempFolder"] == null)
            {
                tempFolderName = Guid.NewGuid().ToString();

                Session["TaskTempFolder"] = tempFolderName;
            }
            else
            {
                tempFolderName = Session["TaskTempFolder"].ToString();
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
        if (Request.QueryString["action"] == "uploadsubtasktemp")
        {
            if (Request.Files.Count == 0)
            {
                Response.Write("NO FILES");
                Response.End();
                return;
            }

            string tempFolderName = "";

            if (Session["CurrentSubTaskTempFolder"] == null)
            {
                tempFolderName = Guid.NewGuid().ToString();

                Session["CurrentSubTaskTempFolder"] = tempFolderName;
            }
            else
            {
                tempFolderName =
                    Session["CurrentSubTaskTempFolder"].ToString();
            }

            string tempFolderPath = Path.Combine(
                Server.MapPath("~/Uploads/Temp"),
                tempFolderName);

            if (!Directory.Exists(tempFolderPath))
            {
                Directory.CreateDirectory(tempFolderPath);
            }

            foreach (string key in Request.Files)
            {
                HttpPostedFile postedFile = Request.Files[key];

                if (postedFile == null || postedFile.ContentLength == 0)
                    continue;

                string fileName = Path.GetFileName(postedFile.FileName);

                string destination = Path.Combine(tempFolderPath, fileName);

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

           

            Response.Write("SUCCESS");

            Response.End();

            return;
        }
        if (Request.QueryString["action"] == "getsubtasktempfiles")
        {
            string tempFolderName = "";

            if (Session["CurrentSubTaskTempFolder"] != null)
            {
                tempFolderName = Session["CurrentSubTaskTempFolder"].ToString();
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
        // ==========================================
        // GET TEMP FILES
        // ==========================================

        if (Request.QueryString["action"] == "gettempfiles")
        {
            Response.Clear();
            Response.ContentType = "application/json";

            List<string> files = new List<string>();

            // If session doesn't exist, return empty list
            if (Session["TaskTempFolder"] != null)
            {
                string tempFolderName = Session["TaskTempFolder"].ToString();

                string tempFolderPath = Path.Combine(
                    Server.MapPath("~/Uploads/Temp"),
                    tempFolderName);

                if (Directory.Exists(tempFolderPath))
                {
                    foreach (string file in Directory.GetFiles(tempFolderPath))
                    {
                        files.Add(Path.GetFileName(file));
                    }
                }
            }

            JavaScriptSerializer js = new JavaScriptSerializer();
            Response.Write(js.Serialize(files));
            Response.End();
            return;
        }
        // ==========================================
        // REMOVE TEMP FILE
        // ==========================================

        if (Request.QueryString["action"] == "removetempfile")
        {
            string tempFolderName = Session["TaskTempFolder"].ToString();

            string fileName = Request["filename"];

            string filePath = Path.Combine(
                Server.MapPath("~/Uploads/Temp"),
                tempFolderName,
                fileName);

            if (File.Exists(filePath))
            {
                File.Delete(filePath);
            }

            Response.Clear();
            Response.Write("SUCCESS");
            Response.End();
            return;
        }

        if (!string.IsNullOrEmpty(Request.QueryString["edit"]))
        {
            int.TryParse(
                Request.QueryString["edit"],



                out editTaskId);
        }



        if (!IsPostBack)
        {
            if (Session["TaskTempFolder"] == null)
            {
                string tempFolderName = "";

                if (Session["CurrentSubTaskTempFolder"] == null)
                {
                    tempFolderName = Guid.NewGuid().ToString();
                    Session["CurrentSubTaskTempFolder"] = tempFolderName;
                }
                else
                {
                    tempFolderName = Session["CurrentSubTaskTempFolder"].ToString();
                }
                ;
            }
            PopulateDropdowns();
            // Prevent selecting past dates
            txtDueDate.Attributes["min"] = DateTime.Today.ToString("yyyy-MM-dd");
            txtSubTaskDueDate.Attributes["min"] = DateTime.Today.ToString("yyyy-MM-dd");

            CreateSubTaskTable();
            if (editTaskId > 0)
            {
                LoadExistingDocuments();
            }

            // Set Cancel button
            if (!string.IsNullOrEmpty(Request.QueryString["edit"]))
            {
                int.TryParse(
                    Request.QueryString["edit"],
                    out editTaskId);

                lnkCancel.NavigateUrl =
                    "~/Tasks/TaskDetail.aspx?id=" + editTaskId;

                LoadTaskForEdit();
            }
            else
            {
                lnkCancel.NavigateUrl =
                    "~/Tasks/TaskList.aspx";
            }
        }
    }


    private void PopulateDropdowns()
    {

        // Users
        DataTable users = DatabaseHelper.ExecuteDataTable(
            "SELECT UserID, FullName FROM Users WHERE IsActive=1 ORDER BY FullName");

        lstAssignees.DataSource = users;

        lstAssignees.DataTextField = "FullName";

        lstAssignees.DataValueField = "UserID";

        lstAssignees.DataBind();
        // Load subtask users

        ddlSubTaskUser.DataSource = users;

        ddlSubTaskUser.DataTextField = "FullName";

        ddlSubTaskUser.DataValueField = "UserID";

        ddlSubTaskUser.DataBind();

        ddlSubTaskUser.Items.Insert(0,
            new ListItem("-- Select User --", ""));



        // Departments

        DataTable depts = DatabaseHelper.ExecuteDataTable(
    @"SELECT DISTINCT DepartmentName
      FROM Departments
      ORDER BY DepartmentName");

        ddlDepartment.DataSource = depts;

        ddlDepartment.DataTextField = "DepartmentName";

        ddlDepartment.DataValueField = "DepartmentName";

        ddlDepartment.DataBind();

        StringBuilder html = new StringBuilder();

        foreach (ListItem item in lstAssignees.Items)
        {
            html.Append(@"
<div class='form-check'>
    <input class='form-check-input assigneeCheck'
           type='checkbox'
           value='" + item.Value + @"'
           id='assignee_" + item.Value + @"' />

    <label class='form-check-label'
           for='assignee_" + item.Value + @"'>
        " + item.Text + @"
    </label>
</div>");
        }

        assigneeCheckboxes.InnerHtml = html.ToString();



        ddlDepartment.Items.Insert(0,
            new ListItem("-- None --", ""));

        // CRs
        DataTable crs = DatabaseHelper.ExecuteDataTable(
            @"SELECT CRID,
                     CRNumber + ' - ' + SUBSTRING(CRTitle,1,50) AS CRTitle
              FROM ChangeRequests
              ORDER BY CreatedOn DESC");

        ddlCR.DataSource = crs;
        ddlCR.DataTextField = "CRTitle";
        ddlCR.DataValueField = "CRID";
        ddlCR.DataBind();

        ddlCR.Items.Insert(0,
            new ListItem("-- None --", ""));

        // Projects
        DataTable projects = DatabaseHelper.ExecuteDataTable(
            @"SELECT ProjectID,
                     ProjectTitle
              FROM Projects
              WHERE IsActive=1
              ORDER BY ProjectTitle");

        ddlProject.DataSource = projects;
        ddlProject.DataTextField = "ProjectTitle";
        ddlProject.DataValueField = "ProjectID";
        ddlProject.DataBind();

        ddlProject.Items.Insert(0,
            new ListItem("-- None --", ""));

        // Current user
        int uid = AuthHelper.GetUserId();

        if (lstAssignees.Items.FindByValue(uid.ToString()) != null)
            lstAssignees.Items.FindByValue(uid.ToString()).Selected = true;        // Querystring CR
        if (!string.IsNullOrEmpty(Request.QueryString["crid"]))
        {
            string crid = Request.QueryString["crid"];

            if (ddlCR.Items.FindByValue(crid) != null)
                ddlCR.SelectedValue = crid;
        }
        // ===============================
        // Load Applications
        // ===============================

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

    private void LoadTaskForEdit()
    {
        int taskId =
            Convert.ToInt32(
                Request.QueryString["edit"]);

        string sql = @"
SELECT
    *,
    ISNULL(WorkItemType,'Task') AS WorkItemType
FROM Tasks
WHERE TaskID = " + taskId;

        DataTable dt =
            DatabaseHelper.ExecuteDataTable(sql);

        if (dt.Rows.Count == 0)
            return;

        DataRow r = dt.Rows[0];

        string workItemType =
            r["WorkItemType"] != DBNull.Value
                ? r["WorkItemType"].ToString()
                : "Task";
        hfWorkItemType.Value = workItemType;
        // Change page title
        litBreadcrumb.Text = "Edit";

        if (workItemType == "Task")
        {
            litPageTitle.Text = "Edit Task";
            btnSave.Text = "Update Task";
        }
        else if (workItemType == "Bug")
        {
            litPageTitle.Text = "Edit Bug";
            btnSave.Text = "Update Bug";
        }
        else if (workItemType == "Issue")
        {
            litPageTitle.Text = "Edit Issue";
            btnSave.Text = "Update Issue";
        }
        else if (workItemType == "Enhancement")
        {
            litPageTitle.Text = "Edit Enhancement";
            btnSave.Text = "Update Enhancement";
        }
        txtTitle.Text =
            r["TaskTitle"].ToString();

        txtDescription.Text =
            r["Description"].ToString();

        ddlPriority.SelectedValue =
            r["Priority"].ToString();
        if (workItemType != "Task")
        {
            ddlTaskType.Enabled = false;
        }
        if (ddlTaskType.Items.FindByValue(r["TaskType"].ToString()) != null)
        {
            ddlTaskType.SelectedValue =
                r["TaskType"].ToString();
        }

        if (r["ProjectID"] != DBNull.Value)
            ddlProject.SelectedValue =
                r["ProjectID"].ToString();

        if (r["CRID"] != DBNull.Value)
            ddlCR.SelectedValue =
                r["CRID"].ToString();

        if (r["DueDate"] != DBNull.Value)
        {
            txtDueDate.Text =
                Convert.ToDateTime(r["DueDate"])
                .ToString("yyyy-MM-dd");
        }

        if (r["EstimatedHours"] != DBNull.Value)
            txtEstHours.Text =
                r["EstimatedHours"].ToString();

        string assigneeSql = @"
    SELECT UserID
    FROM TaskAssignments
    WHERE TaskID = " + taskId;

        DataTable assignees =
            DatabaseHelper.ExecuteDataTable(
                assigneeSql);

        foreach (DataRow ar in assignees.Rows)
        {
            ListItem item =
               lstAssignees.Items.FindByValue(
                    ar["UserID"].ToString());

            if (item != null)
                item.Selected = true;
        }
        // ======================================
        // LOAD APPLICATION SUMMARY
        // ======================================

        DataTable dtApps = DatabaseHelper.ExecuteDataTable(
        @"SELECT
    ApplicationName,
    ModuleName,
    SubModuleName,
    HostedServer,
    DatabaseServer,
    SchemaName
FROM TaskApplications
WHERE TaskID=@TaskID",
        new List<SqlParameter>
        {
    DatabaseHelper.Param("@TaskID", taskId)
        });

        List<ApplicationSummary> apps = new List<ApplicationSummary>();

        foreach (DataRow row in dtApps.Rows)
        {
            apps.Add(new ApplicationSummary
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
        hfApplicationSummary.Value = js.Serialize(apps);
    }

    private void CreateSubTaskTable()
    {
        DataTable dt = new DataTable();

        dt.Columns.Add("SubTaskTitle");

        dt.Columns.Add("AssignedTo");

        dt.Columns.Add("AssignedToName");

        dt.Columns.Add("Priority");

        dt.Columns.Add("DueDate");
        dt.Columns.Add("DocumentCount");
        dt.Columns.Add("Documents");
        dt.Columns.Add("TempFolder");

        ViewState["SubTasks"] = dt;

        gvSubTasks.DataSource = dt;

        gvSubTasks.DataBind();
    }
    protected void btnAddSubTask_Click(object sender, EventArgs e)
    {
        DataTable dt =
            (DataTable)ViewState["SubTasks"];

        DataRow dr = dt.NewRow();

        dr["SubTaskTitle"] =
            txtSubTaskTitle.Text.Trim();

        dr["AssignedTo"] =
            ddlSubTaskUser.SelectedValue;

        dr["AssignedToName"] =
            ddlSubTaskUser.SelectedItem.Text;

        dr["Priority"] =
            ddlSubTaskPriority.SelectedValue;

        dr["DueDate"] =
            txtSubTaskDueDate.Text;

        string tempFolderName = "";

        if (Session["CurrentSubTaskTempFolder"] != null)
        {
            tempFolderName =
                Session["CurrentSubTaskTempFolder"].ToString();
        }

        int fileCount = 0;

        if (!string.IsNullOrWhiteSpace(tempFolderName))
        {
            string tempFolderPath = Path.Combine(
                Server.MapPath("~/Uploads/Temp"),
                tempFolderName);

            if (Directory.Exists(tempFolderPath))
            {
                fileCount = Directory.GetFiles(tempFolderPath).Length;
            }
        }

       dr["DocumentCount"] = fileCount + " File(s)";
dr["TempFolder"] = tempFolderName;

// ==========================
// Build document name list
// ==========================
string documentList = "";

if (!string.IsNullOrWhiteSpace(tempFolderName))
{
    string tempFolderPath = Path.Combine(
        Server.MapPath("~/Uploads/Temp"),
        tempFolderName);

    if (Directory.Exists(tempFolderPath))
    {
        foreach (string file in Directory.GetFiles(tempFolderPath))
        {
            documentList += Path.GetFileName(file) + "<br/>";
        }
    }
}

dr["Documents"] = documentList;

dt.Rows.Add(dr);

        ViewState["SubTasks"] = dt;

        gvSubTasks.DataSource = dt;
        gvSubTasks.DataBind();

        Session.Remove("CurrentSubTaskTempFolder");

        // Clear fields
        txtSubTaskTitle.Text = "";
        ddlSubTaskUser.SelectedIndex = 0;
        ddlSubTaskPriority.SelectedIndex = 0;
        txtSubTaskDueDate.Text = "";
    }
    protected void btnAttachSubTaskFiles_Click(object sender, EventArgs e)
    {
        Response.Write("Attach Button Clicked");
        Response.End();
        // No files selected
        if (fuSubTaskDocuments.PostedFiles.Count == 0)
            return;

        // Create a new Temp Folder for THIS SubTask
        string tempFolderName = Guid.NewGuid().ToString();

        string tempFolderPath = Path.Combine(
            Server.MapPath("~/Uploads/Temp"),
            tempFolderName);

        if (!Directory.Exists(tempFolderPath))
        {
            Directory.CreateDirectory(tempFolderPath);
        }
        foreach (HttpPostedFile postedFile in fuSubTaskDocuments.PostedFiles)
        {
            if (postedFile == null || postedFile.ContentLength == 0)
                continue;

            string fileName = Path.GetFileName(postedFile.FileName);

            string destination = Path.Combine(tempFolderPath, fileName);

            // Prevent duplicate file names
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
        Session["CurrentSubTaskTempFolder"] = tempFolderName;
    }

    /*protected void btnAttachTaskFiles_Click(object sender, EventArgs e)
    {
        Response.Write("<h2>ATTACH BUTTON CLICKED</h2>");
        Response.End();
    }*/
    protected void btnSave_Click(object sender, EventArgs e)
    {
        if (!Page.IsValid)
            return;

        try
        {
            bool hasSelected = false; foreach (ListItem item in lstAssignees.Items) { if (item.Selected) { hasSelected = true; break; } }
            if (!hasSelected) { pnlError.Visible = true; litError.Text = "Please select at least one assignee."; return; }

            bool isEdit =
                Request.QueryString["edit"] != null;
            



            string taskNum = "TEMP";
            WorkItemNumberResult workItem = null;

            if (!isEdit)
            {
                string workItemType =
                    string.IsNullOrWhiteSpace(hfWorkItemType.Value)


                        ? "Task"
                        : hfWorkItemType.Value;

                workItem = WorkItemNumberHelper.Generate(workItemType);

                taskNum = workItem.Number;
            }

            int stageId =
                WorkflowHelper.GetInitialStage("Task");


            int userId = AuthHelper.GetUserId();


            string sql = "";

            if (isEdit)
            {
                sql = @"

UPDATE Tasks

SET

    TaskTitle = @TaskTitle,
    Description = @Description,
    TaskType = @TaskType,
    WorkItemType=@WorkItemType,
    Priority = @Priority,
    ProjectID = @ProjectID,
    CRID = @CRID,
    DueDate = @DueDate,
    EstimatedHours = @EstHours,
    ModifiedOn = GETDATE(),
    ModifiedBy = @ModifiedBy

WHERE TaskID = " + editTaskId;
            }
            else
            {
                sql = @"

INSERT INTO Tasks
(
    TaskNumber,
    TaskTitle,
    Description,
    DepartmentName,
    TaskType,
    WorkItemType,
    WorkItemSequence,
    Priority,
    ProjectID,
    CRID,
    WorkflowTypeID,
    CurrentStageID,
    AssignedTo,
    AssignedBy,
    CreatedBy,
    CreatedOn,
    DueDate,
    EstimatedHours,
    IsActive,
    ModifiedOn,
    ModifiedBy
)

VALUES
(
    @TaskNumber,
    @TaskTitle,
    @Description,
@DepartmentName,
   @TaskType,
@WorkItemType,
@WorkItemSequence,
@Priority,
    @ProjectID,
    @CRID,
    @WorkflowTypeID,
    @StageID,
    @AssignedTo,
    @AssignedBy,
    @CreatedBy,
    GETDATE(),
    @DueDate,
    @EstHours,
    1,
    GETDATE(),
    @ModifiedBy
);

SELECT SCOPE_IDENTITY();
";
            }



            List<SqlParameter> p =
    new List<SqlParameter>
{
    DatabaseHelper.Param("@TaskNumber", taskNum),

    DatabaseHelper.Param("@TaskTitle",
        txtTitle.Text.Trim()),

    DatabaseHelper.Param("@Description",
        txtDescription.Text.Trim()),

    DatabaseHelper.Param(
        "@DepartmentName",
        ddlDepartment.SelectedValue),

    DatabaseHelper.Param("@TaskType",
    ddlTaskType.SelectedValue),

DatabaseHelper.Param(
    "@WorkItemType",
    string.IsNullOrWhiteSpace(hfWorkItemType.Value)
        ? "Task"
        : hfWorkItemType.Value),

    DatabaseHelper.Param(
    "@WorkItemSequence",
    workItem != null ? workItem.Sequence : (object)DBNull.Value),

    DatabaseHelper.Param("@Priority",
        ddlPriority.SelectedValue),

    DatabaseHelper.NullableParam("@ProjectID",
        ddlProject.SelectedValue),

    DatabaseHelper.NullableParam("@CRID",
        ddlCR.SelectedValue),

    DatabaseHelper.Param("@WorkflowTypeID", 1),

    DatabaseHelper.Param("@StageID",
        stageId),

   DatabaseHelper.NullableParam("@AssignedTo",
    null),

    DatabaseHelper.Param("@AssignedBy",
        userId),

    DatabaseHelper.Param("@CreatedBy",
        userId),

    DatabaseHelper.NullableParam("@DueDate",
        txtDueDate.Text),

    DatabaseHelper.NullableParam("@EstHours",
        txtEstHours.Text),

    DatabaseHelper.Param("@ModifiedBy",
        userId)
};

            int taskId = editTaskId;

            if (isEdit)
            {
                DatabaseHelper.ExecuteNonQuery(sql, p);
            }
            else
            {
                taskId =
                    DatabaseHelper.InsertAndGetId(sql, p);
            }
            

            // ==========================================
            // Remove old assignments
            // ==========================================

            DatabaseHelper.ExecuteNonQuery(
                @"DELETE FROM TaskAssignments
      WHERE TaskID = @tid",
                new List<SqlParameter>
                {
        DatabaseHelper.Param("@tid", taskId)
                });

            foreach (ListItem item in lstAssignees.Items)
            {
                if (item.Selected)
                {
                    DatabaseHelper.ExecuteNonQuery(

                    @"INSERT INTO TaskAssignments
        (
            TaskID,
            UserID,
            AssignedBy
        )

        VALUES
        (
            @tid,
            @uid,
            @by
        )",

                    new List<SqlParameter>
                    {
            DatabaseHelper.Param("@tid", taskId),

            DatabaseHelper.Param("@uid",
                int.Parse(item.Value)),

            DatabaseHelper.Param("@by",
                userId)
                    });

                    if (item.Value != userId.ToString())
                    {
                        NotificationHelper.Create(
                            int.Parse(item.Value),
                           "New Task Assigned",
                           taskNum + " - " + txtTitle.Text.Trim(),
                           "Task",
                            taskId
                        );
                    }
                }
            }
            // SAVE SUBTASKS

            // SAVE SUBTASKS

            if (ViewState["SubTasks"] != null)
            {
                DataTable dtSubTasks =
                    (DataTable)ViewState["SubTasks"];

                foreach (DataRow row in dtSubTasks.Rows)
                {
                    string subTaskSql = @"

        INSERT INTO SubTasks
        (
            TaskID,
            SubTaskTitle,
            AssignedTo,
            Priority,
            DueDate,
            CreatedBy,
            CreatedOn,
            IsActive
        )

        VALUES
        (
            @TaskID,
            @SubTaskTitle,
            @AssignedTo,
            @Priority,
            @DueDate,
            @CreatedBy,
            GETDATE(),
            1
        );
                    SELECT SCOPE_IDENTITY()";
             

                    List<SqlParameter> subParams =
                        new List<SqlParameter>
                    {
            DatabaseHelper.Param(
                "@TaskID",
                taskId),

            DatabaseHelper.Param(
                "@SubTaskTitle",
                row["SubTaskTitle"].ToString()),

            DatabaseHelper.Param(
                "@AssignedTo",
                row["AssignedTo"].ToString()),

            DatabaseHelper.Param(
                "@Priority",
                row["Priority"].ToString()),

            DatabaseHelper.NullableParam(
                "@DueDate",
                row["DueDate"].ToString()),

            DatabaseHelper.Param(
                "@CreatedBy",
                userId)
                    };

                    int subTaskId =
     DatabaseHelper.InsertAndGetId(
         subTaskSql,
         subParams);
                    int assignedUserId = Convert.ToInt32(row["AssignedTo"]);

                    if (assignedUserId != userId)
                    {
                        NotificationHelper.Create(
                            assignedUserId,
                            "New Subtask Assigned",
                            row["SubTaskTitle"].ToString(),
                            "Task",
                            taskId
                        );
                    }
                    // ==========================================
                    // MOVE TEMP FILES TO FINAL SUBTASK FOLDER
                    // ==========================================

                    string tempFolderName = row["TempFolder"].ToString();

                    if (!string.IsNullOrWhiteSpace(tempFolderName))
                    {
                        string tempFolder = Path.Combine(
                            Server.MapPath("~/Uploads/Temp"),
                            tempFolderName);

                        if (Directory.Exists(tempFolder))
                        {
                            string subTaskFolder = Path.Combine(
                                Server.MapPath("~/Uploads/Tasks"),
                                "TASK" + taskId,
                                "SubTasks",
                                "SUB" + subTaskId);

                            if (!Directory.Exists(subTaskFolder))
                            {
                                Directory.CreateDirectory(subTaskFolder);
                            }

                            foreach (string file in Directory.GetFiles(tempFolder))
                            {
                                string fileName = Path.GetFileName(file);

                                string destinationFile =
                                    Path.Combine(subTaskFolder, fileName);

                                File.Move(file, destinationFile);

                                string relativePath =
                                    "Uploads/Tasks/TASK" + taskId +
                                    "/SubTasks/SUB" + subTaskId +
                                    "/" + fileName;

                                DatabaseHelper.ExecuteNonQuery(
                                @"INSERT INTO SubTaskDocuments
            (
                SubTaskID,
                OriginalFileName,
                StoredFileName,
                FilePath,
                UploadedBy,
                UploadedOn,
                IsActive
            )
            VALUES
            (
                @SubTaskID,
                @OriginalFileName,
                @StoredFileName,
                @FilePath,
                @UploadedBy,
                GETDATE(),
                1
            )",
                                new List<SqlParameter>
                                {
                DatabaseHelper.Param("@SubTaskID", subTaskId),
                DatabaseHelper.Param("@OriginalFileName", fileName),
                DatabaseHelper.Param("@StoredFileName", fileName),
                DatabaseHelper.Param("@FilePath", relativePath),
                DatabaseHelper.Param("@UploadedBy", userId)
                                });
                            }

                            Directory.Delete(tempFolder, true);
                        }
                    }
                }
            }
            // Notes
            if (!string.IsNullOrEmpty(txtNotes.Text.Trim()))
            {
                DatabaseHelper.ExecuteNonQuery(
                @"INSERT INTO Comments
(
EntityType,
EntityID,
CommentText,
AddedBy,
AddedOn
)


    VALUES
    (
        'Task',
        @eid,
        @txt,
        @uid,
        GETDATE()
    )",

                    new List<SqlParameter>
                    {
        DatabaseHelper.Param("@eid", taskId),

        DatabaseHelper.Param("@txt",
            txtNotes.Text.Trim()),

        DatabaseHelper.Param("@uid",
            userId)
                    }
                );


            }


            // Notify
            // Notify

            // ==========================================
            // SAVE APPLICATION DETAILS
            // ==========================================

            if (!string.IsNullOrWhiteSpace(hfApplicationSummary.Value))
            {
                JavaScriptSerializer js = new JavaScriptSerializer();

                var rows = js.Deserialize<List<ApplicationSummary>>(hfApplicationSummary.Value);

                // If editing, remove old records
                DatabaseHelper.ExecuteNonQuery(
    "DELETE FROM TaskApplications WHERE TaskID=@TaskID",
    new List<SqlParameter>
    {
        DatabaseHelper.Param("@TaskID", taskId)
    });

                foreach (var row in rows)
                {
                    DatabaseHelper.ExecuteNonQuery(
                    @"INSERT INTO TaskApplications
        (
            TaskID,
            ApplicationName,
            ModuleName,
            SubModuleName,
            HostedServer,
            DatabaseServer,
            SchemaName
        )
        VALUES
        (
            @TaskID,
            @Application,
            @Module,
            @SubModule,
            @HostedServer,
            @DatabaseServer,
            @SchemaName
        )",
                    new List<SqlParameter>
                    {
            DatabaseHelper.Param("@TaskID", taskId),
            DatabaseHelper.Param("@Application", row.Application),
            DatabaseHelper.Param("@Module", row.Module),
            DatabaseHelper.Param("@SubModule", row.SubModule),
            DatabaseHelper.Param("@HostedServer", row.HostedServer),
            DatabaseHelper.Param("@DatabaseServer", row.DatabaseServer),
            DatabaseHelper.Param("@SchemaName", row.SchemaName)
                    });
                }
            }
            // ==========================================
            // SAVE TASK DOCUMENTS (PHYSICAL FILES ONLY)
            // ==========================================

            // ==========================================
            // MOVE TEMP FILES TO FINAL TASK FOLDER
            // ==========================================

            // ==========================================
            // MOVE TEMP FILES TO FINAL TASK FOLDER
            // ==========================================

            string taskTempFolderName = "";

            if (Session["TaskTempFolder"] != null)
            {
                taskTempFolderName = Session["TaskTempFolder"].ToString();
            }

            if (!string.IsNullOrWhiteSpace(taskTempFolderName))
            {
                string tempFolder = Path.Combine(
                    Server.MapPath("~/Uploads/Temp"),
                    taskTempFolderName);

                if (Directory.Exists(tempFolder))
                {
                    string taskFolder = Path.Combine(
                        Server.MapPath("~/Uploads/Tasks"),
                        "TASK" + taskId,
                        "TaskDocuments");

                    if (!Directory.Exists(taskFolder))
                    {
                        Directory.CreateDirectory(taskFolder);
                    }

                    foreach (string file in Directory.GetFiles(tempFolder))
                    {
                        string fileName = Path.GetFileName(file);

                        string destinationFile =
                            Path.Combine(taskFolder, fileName);

                        // Prevent duplicate names
                        if (File.Exists(destinationFile))
                        {
                            string extension = Path.GetExtension(fileName);

                            fileName =
                                Path.GetFileNameWithoutExtension(fileName)
                                + "_"
                                + DateTime.Now.ToString("yyyyMMddHHmmssfff")
                                + extension;

                            destinationFile =
                                Path.Combine(taskFolder, fileName);
                        }

                        File.Move(file, destinationFile);

                        string relativePath =
                            "Uploads/Tasks/TASK" + taskId +
                            "/TaskDocuments/" +
                            fileName;

                        DatabaseHelper.ExecuteNonQuery(
                        @"INSERT INTO TaskDocuments
            (
                TaskID,
                OriginalFileName,
                StoredFileName,
                FilePath,
                UploadedBy,
                UploadedOn,
                IsActive
            )
            VALUES
            (
                @TaskID,
                @OriginalFileName,
                @StoredFileName,
                @FilePath,
                @UploadedBy,
                GETDATE(),
                1
            )",
                        new List<SqlParameter>
                        {
                DatabaseHelper.Param("@TaskID", taskId),
                DatabaseHelper.Param("@OriginalFileName", fileName),
                DatabaseHelper.Param("@StoredFileName", fileName),
                DatabaseHelper.Param("@FilePath", relativePath),
                DatabaseHelper.Param("@UploadedBy", userId)
                        });
                    }

                    Directory.Delete(tempFolder, true);

                    Session.Remove("TaskTempFolder");
                }
            }
            // Audit
            AuditHelper.Log(
                userId,
                "CREATE",
                "Task",
                taskId,
                "",
                "Created task " + taskNum,
                ""
            );

            Response.Redirect(
                "/Tasks/TaskDetail.aspx?id=" + taskId);
        }
        catch (Exception ex)
        {
            Response.Write("<h2>ERROR MESSAGE</h2>");
            Response.Write(ex.Message);

            if (ex.InnerException != null)
            {
                Response.Write("<br/><br/><b>INNER:</b><br/>");
                Response.Write(ex.InnerException.Message);
            }

            Response.Write("<br/><br/><pre>");
            Response.Write(ex.ToString());
            Response.Write("</pre>");
        }
    }
    private void LoadExistingDocuments()
    {
        if (editTaskId == 0)
            return;

        pnlExistingDocuments.Visible = true;

        DataTable dt = DatabaseHelper.ExecuteDataTable(
        @"SELECT
        DocumentID,
        OriginalFileName,
        UploadedOn
      FROM TaskDocuments
      WHERE TaskID = @TaskID
      AND IsActive = 1
      ORDER BY UploadedOn DESC",
        new List<SqlParameter>
        {
        DatabaseHelper.Param("@TaskID", editTaskId)
        });

        gvExistingDocuments.DataSource = dt;
        gvExistingDocuments.DataBind();
    }
    protected void gvExistingDocuments_RowCommand(object sender, GridViewCommandEventArgs e)
    {
        int documentId = Convert.ToInt32(e.CommandArgument);

        if (e.CommandName == "Download")
        {
            DataTable dt = DatabaseHelper.ExecuteDataTable(
            @"SELECT
            StoredFileName,
            OriginalFileName,
            FilePath
          FROM TaskDocuments
          WHERE DocumentID=@DocumentID",
            new List<SqlParameter>
            {
            DatabaseHelper.Param("@DocumentID", documentId)
            });

            if (dt.Rows.Count == 0)
                return;

            string physicalPath =
                Server.MapPath("~/" + dt.Rows[0]["FilePath"].ToString());

            if (!System.IO.File.Exists(physicalPath))
            {
                pnlError.Visible = true;
                litError.Text = "File not found.";
                return;
            }

            Response.Clear();
            Response.ContentType = "application/octet-stream";
            Response.AddHeader(
                "Content-Disposition",
                "attachment; filename=\"" +
                dt.Rows[0]["OriginalFileName"].ToString() + "\"");

            Response.TransmitFile(physicalPath);
            Response.Flush();
            Response.End();
        }
        else if (e.CommandName == "DeleteDoc")
        {
            DataTable dt = DatabaseHelper.ExecuteDataTable(
            @"SELECT FilePath
      FROM TaskDocuments
      WHERE DocumentID=@DocumentID",
            new List<SqlParameter>
            {
        DatabaseHelper.Param("@DocumentID", documentId)
            });

            if (dt.Rows.Count > 0)
            {
                string physicalPath =
                    Server.MapPath("~/" + dt.Rows[0]["FilePath"].ToString());

                if (System.IO.File.Exists(physicalPath))
                {
                    System.IO.File.Delete(physicalPath);
                }

                DatabaseHelper.ExecuteNonQuery(
                @"UPDATE TaskDocuments
          SET IsActive = 0
          WHERE DocumentID=@DocumentID",
                new List<SqlParameter>
                {
            DatabaseHelper.Param("@DocumentID", documentId)
                });

                LoadExistingDocuments();
            }
        }
    }
}
public class TaskApplicationItem
{
    public string Application { get; set; }
    public string Module { get; set; }
    public string SubModule { get; set; }
    public string HostedServer { get; set; }
    public string DatabaseServer { get; set; }
    public string SchemaName { get; set; }
}
public class ApplicationSummary
{
    public string Application { get; set; }
    public string Module { get; set; }
    public string SubModule { get; set; }
    public string HostedServer { get; set; }
    public string DatabaseServer { get; set; }
    public string SchemaName { get; set; }
}
