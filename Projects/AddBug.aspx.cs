using RetailITPortal.App_Code;

using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.IO;
using System.Runtime.InteropServices;
using System.Web;
using System.Web.Script.Serialization;
using System.Web.UI;

public partial class Projects_AddBug : Page
{
    private int _crID;
    private int _taskID;

    protected void Page_Load(object sender, EventArgs e)
    {
        AuthHelper.RequireAuth(this);


        if (Request.QueryString["action"] == "uploadtemp")
        {
            UploadTempFiles();
            return;
        }

        if (Request.QueryString["action"] == "gettempfiles")
        {
            GetTempFiles();
            return;
        }

        if (Request.QueryString["action"] == "removetempfile")
        {
            RemoveTempFile();
            return;
        }

        int.TryParse(Request.QueryString["crid"], out _crID);
        int.TryParse(Request.QueryString["taskid"], out _taskID);

        // Must come from either CR or Task
        if (_crID == 0 && _taskID == 0)
        {
            Response.Redirect("~/Projects/ChangeRequestList.aspx");
            return;
        }

        if (_crID > 0)
        {
            hfCRID.Value = _crID.ToString();
            lnkCancel.NavigateUrl =
                "~/Projects/CRDetail.aspx?id=" + _crID;
        }
        else
        {
            lnkCancel.NavigateUrl =
                "~/Tasks/TaskDetail.aspx?id=" + _taskID;
        }


        if (!IsPostBack)
        {
            if (_crID > 0)
            {
                LoadCRInfo();
            }

            LoadUsers();
        }
    }

    // ==========================================
    // UPLOAD BUG TEMP FILES
    // ==========================================

    private void UploadTempFiles()
    {
        string tempFolderName = "";

        if (Session["BugTempFolder"] == null)
        {
            tempFolderName = Guid.NewGuid().ToString();
            Session["BugTempFolder"] = tempFolderName;
        }
        else
        {
            tempFolderName = Session["BugTempFolder"].ToString();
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
    }


    // ==========================================
    // GET BUG TEMP FILES
    // ==========================================

    private void GetTempFiles()
    {
        Response.Clear();
        Response.ContentType = "application/json";

        List<string> files = new List<string>();

        if (Session["BugTempFolder"] != null)
        {
            string tempFolderName = Session["BugTempFolder"].ToString();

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
    }


    // ==========================================
    // REMOVE BUG TEMP FILE
    // ==========================================

    private void RemoveTempFile()
    {
        if (Session["BugTempFolder"] != null)
        {
            string tempFolderName = Session["BugTempFolder"].ToString();

            string fileName = Request["filename"];

            string filePath = Path.Combine(
                Server.MapPath("~/Uploads/Temp"),
                tempFolderName,
                fileName);

            if (File.Exists(filePath))
            {
                File.Delete(filePath);
            }
        }

        Response.Clear();
        Response.Write("SUCCESS");
        Response.End();

    }

    private void SaveBugDocuments(int taskID, int userID)
    {
        if (Session["BugTempFolder"] == null)
            return;

        string tempFolder = Path.Combine(
            Server.MapPath("~/Uploads/Temp"),
            Session["BugTempFolder"].ToString());

        if (!Directory.Exists(tempFolder))
            return;

        string taskFolder = Path.Combine(
            Server.MapPath("~/Uploads/Tasks"),
            "TASK" + taskID);

        if (!Directory.Exists(taskFolder))
            Directory.CreateDirectory(taskFolder);

        foreach (string file in Directory.GetFiles(tempFolder))
        {
            string originalFile = Path.GetFileName(file);

            string newFile = originalFile;

            string destination = Path.Combine(taskFolder, newFile);

            // Prevent overwriting files with the same name
            if (File.Exists(destination))
            {
                string extension = Path.GetExtension(newFile);
                string fileName = Path.GetFileNameWithoutExtension(newFile);

                newFile =
                    fileName + "_" +
                    DateTime.Now.ToString("yyyyMMddHHmmssfff") +
                    extension;

                destination = Path.Combine(taskFolder, newFile);
            }

            

            File.Move(file, destination);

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
    DatabaseHelper.Param("@TaskID", taskID),
    DatabaseHelper.Param("@OriginalFileName", originalFile),
    DatabaseHelper.Param("@StoredFileName", newFile),
    DatabaseHelper.Param("@FilePath",
        "~/Uploads/Tasks/TASK" + taskID + "/" + newFile),
    DatabaseHelper.Param("@UploadedBy", userID)
    });
        }

        Directory.Delete(tempFolder, true);

        Session.Remove("BugTempFolder");
    }

    private void LoadCRInfo()
    {
        string sql = @"
            SELECT cr.CRNumber,
                   cr.CRTitle,
                   ws.StageName
            FROM ChangeRequests cr
            LEFT JOIN WorkflowStages ws
                ON cr.CurrentStageID = ws.StageID
            WHERE cr.CRID = @ID";

        var p = new List<SqlParameter>();

        p.Add(DatabaseHelper.Param("@ID", _crID));

        DataTable dt =
            DatabaseHelper.ExecuteDataTable(sql, p);
        if (dt.Rows.Count == 0)
        {
            Response.Redirect("~/Projects/ChangeRequestList.aspx");
            return;
        }

        lblCRRef.Text = dt.Rows[0]["CRNumber"].ToString();
        lblCRNumber.Text = dt.Rows[0]["CRNumber"].ToString();
        lblCRTitle.Text = dt.Rows[0]["CRTitle"].ToString();
        lblCRStage.Text = dt.Rows[0]["StageName"].ToString();
    }

    private void LoadUsers()
    {
        DataTable dt = DatabaseHelper.ExecuteDataTable(
            "SELECT UserID, FullName FROM Users WHERE IsActive=1 ORDER BY FullName",
            null);

        ddlAssignedTo.Items.Clear();

        ddlAssignedTo.Items.Add(
            new System.Web.UI.WebControls.ListItem(
                "-- Unassigned --",
                "0"));

        foreach (DataRow row in dt.Rows)
        {
            ddlAssignedTo.Items.Add(
                new System.Web.UI.WebControls.ListItem(
                    row["FullName"].ToString(),
                    row["UserID"].ToString()));
        }
    }

    protected void btnSave_Click(object sender, EventArgs e)
    {
        if (!Page.IsValid)
            return;

        try
        {
            int userID = Convert.ToInt32(Session["UserID"]);

            // Generate task number
            string numSql = @"
SELECT ISNULL(
    MAX(
        TRY_CAST(
            RIGHT(TaskNumber,4)
            AS INT
        )
    ),
    0
) + 1
FROM Tasks
WHERE TaskNumber LIKE 'TSK-%'";

            int nextNum = Convert.ToInt32(
    DatabaseHelper.ExecuteScalar(numSql, null));

            WorkItemNumberResult workItem =
     WorkItemNumberHelper.Generate(ddlType.SelectedValue);

            string taskNumber = workItem.Number;

            // Initial workflow stage
            int initialStage = WorkflowHelper.GetInitialStage("Task");

            string sql = @"
                  INSERT INTO Tasks
                  (
                    TaskNumber,
                    TaskTitle,
                    Description,
                    Priority,
                    TaskType,
                    WorkItemType,
                    WorkItemSequence,
                    AssignedTo,
                    CRID,
                    ParentTaskID,
                    DueDate,
                    EstimatedHours,
                    CreatedBy,
                    CurrentStageID,
                    CreatedOn,
                    ModifiedOn,
                    Tags
                 )
                OUTPUT INSERTED.TaskID
                VALUES
               
(
    @Num,
    @Title,
    @Desc,
    @Priority,
    @TaskCategory,
    @WorkItemType,
@WorkItemSequence,
    @Assigned,
    @CRID,
    @ParentTaskID,
    @Due,
    NULL,
    @Creator,
    @Stage,
    GETDATE(),
    GETDATE(),
    @Tags
)";

            var p = new List<SqlParameter>();

            p.Add(DatabaseHelper.Param("@Num", taskNumber));
            p.Add(DatabaseHelper.Param("@Title", txtTitle.Text.Trim()));
            p.Add(DatabaseHelper.Param("@Desc", txtDescription.Text.Trim()));
            p.Add(DatabaseHelper.Param("@Priority", ddlSeverity.SelectedValue));

            // Work Category
            p.Add(DatabaseHelper.Param("@TaskCategory", "Bug Fix"));

            // Work Item Type
            p.Add(DatabaseHelper.Param("@WorkItemType", ddlType.SelectedValue));
            p.Add(DatabaseHelper.Param(
    "@WorkItemSequence",
    workItem.Sequence));

            if (ddlAssignedTo.SelectedValue == "0")
                p.Add(DatabaseHelper.Param("@Assigned", DBNull.Value));
            else
                p.Add(DatabaseHelper.Param("@Assigned",
                    int.Parse(ddlAssignedTo.SelectedValue)));

            p.Add(
               DatabaseHelper.NullableParam(
               "@CRID",
                _crID == 0 ? null : (object)_crID));
            p.Add(
                 DatabaseHelper.NullableParam(
                "@ParentTaskID",
                _taskID == 0 ? null : (object)_taskID));

            if (string.IsNullOrEmpty(txtTargetDate.Text))
                p.Add(DatabaseHelper.Param("@Due", DBNull.Value));
            else
                p.Add(DatabaseHelper.Param("@Due",
                    DateTime.Parse(txtTargetDate.Text))); 

            p.Add(DatabaseHelper.Param("@Creator", userID));
            p.Add(DatabaseHelper.Param("@Stage", initialStage));

            p.Add(DatabaseHelper.Param("@Tags",
                ddlType.SelectedValue + "," + ddlSeverity.SelectedValue));

            int taskID = Convert.ToInt32(
                DatabaseHelper.ExecuteScalar(sql, p));

            SaveBugDocuments(taskID, userID);

            lblMessage.Visible = true;
            lblMessage.CssClass = "alert alert-info";
            lblMessage.Text = "_taskID = " + _taskID;


            if (_taskID > 0)
            {
                string bugSql = @"
    INSERT INTO TaskBugs
    (
        TaskID,
        BugTaskID,
        BugTitle,
        Description,
        Priority,
        Status,
        ReportedBy,
        AssignedTo,
        CreatedOn,
        IsActive
    )
    VALUES
    (
        @TaskID,
        @BugTaskID,
        @BugTitle,
        @Description,
        @Priority,
        'Open',
        @ReportedBy,
        @AssignedTo,
        GETDATE(),
        1
    )";

                DatabaseHelper.ExecuteNonQuery(
                    bugSql,
                    new List<SqlParameter>
                    {
            DatabaseHelper.Param("@TaskID", _taskID),
            DatabaseHelper.Param("@BugTaskID", taskID),
            DatabaseHelper.Param("@BugTitle", txtTitle.Text.Trim()),
            DatabaseHelper.Param("@Description", txtDescription.Text.Trim()),
            DatabaseHelper.Param("@Priority", ddlSeverity.SelectedValue),
            DatabaseHelper.Param("@ReportedBy", userID),

            ddlAssignedTo.SelectedValue == "0"
                ? DatabaseHelper.Param("@AssignedTo", DBNull.Value)
                : DatabaseHelper.Param("@AssignedTo", int.Parse(ddlAssignedTo.SelectedValue))
                    });
            }
            if (ddlAssignedTo.SelectedValue != "0")
            {
                DatabaseHelper.ExecuteNonQuery(
                    @"INSERT INTO TaskAssignments
          (TaskID, UserID)
          VALUES
          (@TaskID, @UserID)",
                    new List<SqlParameter>
                    {
            DatabaseHelper.Param("@TaskID", taskID),
            DatabaseHelper.Param("@UserID",
                int.Parse(ddlAssignedTo.SelectedValue))
                    });
            }

            // Notification
            if (ddlAssignedTo.SelectedValue != "0")
            {
                string notifySql = @"
                    INSERT INTO Notifications
                    (
                        UserID,
                        Title,
                        Message,
                        EntityType,
                        EntityID,
                        IsRead,
                        CreatedOn
                    )
                    VALUES
                    (
                        @UID,
                        @Title,
                        @Msg,
                        'Task',
                        @EntityID,
                        0,
                        GETDATE()
                    )";

                var np = new List<SqlParameter>();

                np.Add(DatabaseHelper.Param("@UID",
                    int.Parse(ddlAssignedTo.SelectedValue)));

                np.Add(DatabaseHelper.Param("@Title",
                    ddlType.SelectedValue + " Assigned"));

                np.Add(DatabaseHelper.Param("@Msg",
                    txtTitle.Text.Trim() + " assigned to you"));

                np.Add(DatabaseHelper.Param("@EntityID", taskID));

                DatabaseHelper.ExecuteNonQuery(notifySql, np);
            }

            // Audit log
            AuditHelper.Log(
                userID,
                ddlType.SelectedValue + " Logged",
                "Task",
                taskID,
                "",
                taskNumber,
                Request.UserHostAddress);

            if (_crID > 0)
            {
                Response.Redirect(
                    "~/Projects/CRDetail.aspx?id=" +
                    _crID +
                    "&tab=bugs&msg=bug_added");
            }
            else
            {
                Response.Redirect(
                    "~/Tasks/TaskDetail.aspx?id=" +
                    _taskID +
                    "&msg=bug_added");
            }
        }
        catch (Exception ex)
        {
            lblMessage.Text = "Error: " + ex.Message;
            lblMessage.CssClass =
                "alert alert-danger d-block mb-3";
            lblMessage.Visible = true;
        }
    }
}

