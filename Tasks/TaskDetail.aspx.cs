using RetailITPortal.App_Code;
using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.IO;
using System.Web;
using System.Web.Script.Serialization;
using System.Web.UI;
using System.Web.UI.WebControls;
using System.Web.UI.WebControls.WebParts;

public partial class Tasks_TaskDetail : Page
{
    private int _taskId;

    protected void Page_Load(object sender, EventArgs e)
    {
        try
        {
            if (Request.QueryString["id"] == null)
            {
                Response.Write("ID is missing");
                return;
            }

            if (!int.TryParse(Request.QueryString["id"], out _taskId))
            {
                Response.Write("Invalid ID");
                return;
            }

            // ==========================================
            // TEMP FILE UPLOAD
            // ==========================================

            // ⬇⬇ PASTE YOUR ENTIRE uploadtemp CODE HERE ⬇⬇

            if (Request.QueryString["action"] == "uploadtemp")
            {
                string tempFolderName = "";

                if (Session["EditSubTaskTempFolder"] == null)
                {
                    tempFolderName = Guid.NewGuid().ToString();
                    Session["EditSubTaskTempFolder"] = tempFolderName;
                }
                else
                {
                    tempFolderName = Session["EditSubTaskTempFolder"].ToString();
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
                return;
            }

            // ==========================================
            // GET TEMP FILES
            // ==========================================

            if (Request.QueryString["action"] == "gettempfiles")
            {
                string tempFolderName = "";

                if (Session["EditSubTaskTempFolder"] != null)
                {
                    tempFolderName = Session["EditSubTaskTempFolder"].ToString();
                }

                string tempFolderPath = Path.Combine(
                    Server.MapPath("~/Uploads/Temp"),
                    tempFolderName);

                Response.Clear();
                Response.ContentType = "application/json";

                List<string> files = new List<string>();

                if (Directory.Exists(tempFolderPath))
                {
                    foreach (string file in Directory.GetFiles(tempFolderPath))
                    {
                        files.Add(Path.GetFileName(file));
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
                string fileName = Request.Form["filename"];

                if (Session["EditSubTaskTempFolder"] != null)
                {
                    string tempFolderPath = Path.Combine(
                        Server.MapPath("~/Uploads/Temp"),
                        Session["EditSubTaskTempFolder"].ToString());

                    string filePath = Path.Combine(tempFolderPath, fileName);

                    if (File.Exists(filePath))
                    {
                        File.Delete(filePath);
                    }
                }

                Response.Clear();
                Response.Write("SUCCESS");
                Response.End();
                return;
            }

            if (!IsPostBack)
            {
                LoadTask();
                LoadSubTaskUsers();
            }
        }
        catch (Exception ex)
        {
            Response.Write("<h2 style='color:red;'>ERROR:</h2>");
            Response.Write(ex.Message + "<br/>");
            Response.Write(ex.StackTrace);
        }
    }

    protected void rptNextStages_ItemCommand(
    object source,
    RepeaterCommandEventArgs e)
    {
        if (e.CommandName == "MoveStage")
        {
            int toStageId =
                Convert.ToInt32(
                    e.CommandArgument);

            string stageSql = @"
SELECT StageName
FROM WorkflowStages
WHERE StageID = " + toStageId;

            string stageName =
                Convert.ToString(
                    DatabaseHelper.ExecuteScalar(
                        stageSql));
            int userId =
                Convert.ToInt32(
                    Session["UserID"]);

            // CHECK PENDING SUBTASKS

            if (stageName == "Completed")
            {
                string sql = @"

    SELECT COUNT(*)

    FROM SubTasks

    WHERE TaskID = " + _taskId + @"

    AND Status <> 'Completed'";

                int pendingCount =
                    Convert.ToInt32(
                        DatabaseHelper.ExecuteScalar(
                            sql));

                if (pendingCount > 0)
                {
                    lblMessage.Text =
                        "Cannot complete task. All subtasks must be completed first.";

                    lblMessage.CssClass =
                        "alert alert-danger d-block";

                    lblMessage.Visible = true;

                    return;
                }
            }

            bool ok =
                WorkflowHelper.MoveTaskStage(
                    _taskId,
                    toStageId,
                    userId,
                    "Stage updated"
                );

            Response.Redirect(
                "TaskDetail.aspx?id=" + _taskId);
        }
    }


    private void LoadTask()
    {
        string sql = @"

SELECT


t.*,

ws.StageName,

ws.StageColor,

ws.IsFinal,

p.ProjectTitle,

cr.CRNumber,
pt.TaskNumber AS ParentTaskNumber,

uCreated.FullName AS CreatedByName,


ISNULL(
(
    SELECT SUM(HoursSpent)
    FROM TimeLogs tl
    WHERE tl.EntityType = 'Task'
      AND tl.EntityID = t.TaskID
),0) AS ActualHoursLogged,

STUFF(
(
    SELECT ', ' + u2.FullName

    FROM TaskAssignments ta

    JOIN Users u2
        ON ta.UserID = u2.UserID

    WHERE ta.TaskID = t.TaskID

    FOR XML PATH('')
),1,2,'') AS AssigneeNames


FROM Tasks t

JOIN WorkflowStages ws
ON t.CurrentStageID = ws.StageID

LEFT JOIN Projects p
ON t.ProjectID = p.ProjectID

LEFT JOIN ChangeRequests cr
ON t.CRID = cr.CRID

LEFT JOIN Tasks pt
ON t.ParentTaskID = pt.TaskID

LEFT JOIN Users uCreated
ON t.CreatedBy = uCreated.UserID

WHERE t.TaskID = @id

";


        DataTable dt =
DatabaseHelper.ExecuteDataTable(
sql,
new List<System.Data.SqlClient.SqlParameter>
{
DatabaseHelper.Param("@id", _taskId)
});


        if (dt.Rows.Count == 0)
        {
            Response.Redirect("/Tasks/TaskList.aspx");
            return;
        }

        DataRow r = dt.Rows[0];
        ViewState["IsSubTaskManager"] = IsSubTaskManager();


        // Header
        litTaskNumber.Text = r["TaskNumber"].ToString();

        litTitle.Text = r["TaskTitle"].ToString();

        // Description
        litDescription.Text =
            r["Description"] != DBNull.Value
            ? r["Description"].ToString()
            : "<em>No description</em>";

        // Basic info
        string workItemType =
     r["WorkItemType"] != DBNull.Value
         ? r["WorkItemType"].ToString()
         : "Task";
        switch (workItemType)
        {
            case "Bug":
                litWorkItemBadge.Text =
     "<span class='badge bg-danger'>" +

     "<i class='fas fa-bug me-1'></i>BUG" +
     "</span>";
                break;

            case "Issue":
                litWorkItemBadge.Text =
            "<span class='badge bg-warning text-dark'><i class='fas fa-exclamation-circle me-1'></i>ISSUE</span>";
                break;

            case "Enhancement":
                litWorkItemBadge.Text =
                   "<span class='badge bg-success'><i class='fas fa-magic me-1'></i>ENHANCEMENT</span>";
                break;

            default:
                litWorkItemBadge.Text =
                    "<span class='badge bg-primary'><i class='fas fa-tasks me-1'></i>TASK</span>";
                break;
        }

        // Work Item
        litWorkItemType.Text = workItemType;

        // Task Category
        litTaskType.Text = r["TaskType"].ToString();

        litAssignee.Text =
    r["AssigneeNames"] != DBNull.Value
    ? r["AssigneeNames"].ToString()
    : "-";

        litDept.Text =
    r["DepartmentName"] != DBNull.Value
    ? r["DepartmentName"].ToString()
    : "-";

        litProject.Text =
            r["ProjectTitle"] != DBNull.Value
            ? r["ProjectTitle"].ToString()
            : "-";

        // Dates
        litDueDate.Text =
            r["DueDate"] != DBNull.Value
            ? Convert.ToDateTime(r["DueDate"])
                .ToString("dd-MMM-yyyy")
            : "-";

        // Origin (Change Request)
        // Origin
        if (r["CRNumber"] != DBNull.Value)
        {
            lnkOrigin.Text = r["CRNumber"].ToString();
            lnkOrigin.NavigateUrl =
                "/Projects/CRDetail.aspx?id=" + r["CRID"].ToString();
        }
        else if (r["ParentTaskNumber"] != DBNull.Value)
        {
            lnkOrigin.Text = r["ParentTaskNumber"].ToString();
            lnkOrigin.NavigateUrl =
                "/Tasks/TaskDetail.aspx?id=" + r["ParentTaskID"].ToString();
        }
        else
        {
            lnkOrigin.Text = "-";
            lnkOrigin.NavigateUrl = "";
        }

        litCreatedDate.Text =
            r["CreatedOn"] != DBNull.Value
            ? Convert.ToDateTime(r["CreatedOn"])
                .ToString("dd-MMM-yyyy HH:mm")
            : "-";

        // Hours
        litEstHours.Text =
            r["EstimatedHours"] != DBNull.Value
            ? r["EstimatedHours"].ToString() + "h"
            : "0h";

        litActualHours.Text =
   Convert.ToDecimal(r["ActualHoursLogged"]).ToString("0.##") + "h";

        // Created by
        litCreatedBy.Text =
            r["CreatedByName"] != DBNull.Value
            ? r["CreatedByName"].ToString()
            : "-";

        // Stage
        string stageColor =
            r["StageColor"] != DBNull.Value
            ? r["StageColor"].ToString()
            : "#6c757d";

        string stageName =
            r["StageName"] != DBNull.Value
            ? r["StageName"].ToString()
            : "Unknown";

        litCurrentStage.Text =
            "<span class='badge' style='background:"
            + stageColor +
            ";color:white;'>"
            + stageName +
            "</span>";

        // Edit link
        lnkEdit.NavigateUrl =
            "/Tasks/CreateTask.aspx?edit=" + _taskId;
        // LOAD NEXT STAGES

        int currentStageId =
            r["CurrentStageID"] != DBNull.Value
            ? Convert.ToInt32(r["CurrentStageID"])
            : 0;

        DataTable nextStages =
            WorkflowHelper.GetNextStages(
                currentStageId,
                "Task");

        rptNextStages.DataSource = nextStages;
        rptNextStages.DataBind();

        pnlNoTransition.Visible =
            nextStages.Rows.Count == 0;

        LoadApplicationSummary();

        LoadDocuments();

        LoadComments();
        LoadTimeLogs();
        LoadSubTasks();
        LoadBugs();

    }
    private void LoadApplicationSummary()
    {
        DataTable dt = DatabaseHelper.ExecuteDataTable(
        @"SELECT
        ApplicationName,
        ModuleName,
        SubModuleName,
        HostedServer,
        DatabaseServer,
        SchemaName
      FROM TaskApplications
      WHERE TaskID=@TaskID",
        new List<System.Data.SqlClient.SqlParameter>
        {
        DatabaseHelper.Param("@TaskID", _taskId)
        });

        gvApplications.DataSource = dt;
        gvApplications.DataBind();
    }
    private void LoadDocuments()
    {
        DataTable dt = DatabaseHelper.ExecuteDataTable(
        @"SELECT
    OriginalFileName,
    StoredFileName,
    FilePath,
    UploadedOn
FROM TaskDocuments
WHERE TaskID = @TaskID
AND IsActive = 1
ORDER BY UploadedOn DESC",
        new List<System.Data.SqlClient.SqlParameter>
        {
        DatabaseHelper.Param("@TaskID", _taskId)
        });

        gvDocuments.DataSource = dt;
        gvDocuments.DataBind();
    }
    private void LoadBugs()
    {
        string sql = @"
        SELECT
    t.TaskID AS BugTaskID,
    t.TaskNumber AS BugNumber,
    tb.BugTitle,
    tb.Priority,
    u.FullName AS AssignedTo,
    t.DueDate,
    ws.StageName AS Status

FROM TaskBugs tb

INNER JOIN Tasks t
    ON tb.BugTaskID = t.TaskID

LEFT JOIN Users u
    ON tb.AssignedTo = u.UserID

LEFT JOIN WorkflowStages ws
    ON t.CurrentStageID = ws.StageID

WHERE tb.TaskID = " + _taskId + @"

ORDER BY tb.BugID DESC";

        DataTable dt =
            DatabaseHelper.ExecuteDataTable(sql);

        gvBugs.DataSource = dt;

        gvBugs.DataBind();

        lblBugCount.Text =
            dt.Rows.Count.ToString();
    }


    protected void gvSubTasks_RowCommand(
    object sender,
    GridViewCommandEventArgs e)
    {
        int subTaskId =
            Convert.ToInt32(e.CommandArgument);

        // DELETE

        if (e.CommandName == "DeleteSubTask")
        {
            // STEP 1 - Read all documents of this subtask

            DataTable dtDocuments = DatabaseHelper.ExecuteDataTable(
            @"
    SELECT
        DocumentID,
        FilePath
    FROM SubTaskDocuments
    WHERE SubTaskID = @SubTaskID",
            new List<SqlParameter>
            {
        DatabaseHelper.Param("@SubTaskID", subTaskId)
            });


            // STEP 2 - Delete physical files

            foreach (DataRow doc in dtDocuments.Rows)
            {
                string relativePath = doc["FilePath"].ToString();

                string physicalPath = Server.MapPath("~/" + relativePath);

                if (File.Exists(physicalPath))
                {
                    File.Delete(physicalPath);
                }
            }

            // STEP 3 - Delete empty folder

            string subTaskFolder = Path.Combine(
                Server.MapPath("~/Uploads/Tasks"),
                "TASK" + _taskId,
                "SubTasks",
                "SUB" + subTaskId);

            if (Directory.Exists(subTaskFolder) &&
                Directory.GetFiles(subTaskFolder).Length == 0)
            {
                Directory.Delete(subTaskFolder);
            }


            // ==========================================
            // STEP 4 - DELETE DATABASE RECORDS
            // ==========================================

            DatabaseHelper.ExecuteNonQuery(
            @"DELETE FROM SubTaskDocuments
            WHERE SubTaskID = @SubTaskID",
            new List<SqlParameter>
            {
               DatabaseHelper.Param("@SubTaskID", subTaskId)
            });


            // ==========================================
            // STEP 5 - DELETE SUBTASK
            // ==========================================

            DatabaseHelper.ExecuteNonQuery(
            @"DELETE FROM SubTasks
             WHERE SubTaskID = @SubTaskID",
            new List<SqlParameter>
            {
         DatabaseHelper.Param("@SubTaskID", subTaskId)
            });


            // Refresh Grid
            LoadSubTasks();



        }

        if (e.CommandName == "SubTaskBug")
        {
            Response.Redirect(
                "~/Tasks/SubTaskBug.aspx?subtaskid="
                + subTaskId);
        }



        // EDIT



        if (e.CommandName == "EditSubTask")
        {
            pnlEditSubTask.Visible = true;

            hfSubTaskID.Value =
                subTaskId.ToString();

            LoadSubTaskDocuments(subTaskId);
            string sql = @"

    SELECT *
    FROM SubTasks
    WHERE SubTaskID = " + subTaskId;

            DataTable dt =
                DatabaseHelper.ExecuteDataTable(sql);

            if (dt.Rows.Count > 0)
            {
                DataRow r = dt.Rows[0];

                txtEditSubTaskTitle.Text =
                    r["SubTaskTitle"].ToString();

                ddlEditPriority.SelectedValue =
                    r["Priority"].ToString();

                string status = r["Status"] != DBNull.Value ? r["Status"].ToString() : "Pending"; if (ddlEditStatus.Items.FindByValue(status) != null) { ddlEditStatus.SelectedValue = status; }


                if (r["DueDate"] != DBNull.Value)
                {
                    txtEditDueDate.Text =
                        Convert.ToDateTime(r["DueDate"])
                        .ToString("yyyy-MM-dd");
                }
                // Load current assignee
                if (r["AssignedTo"] != DBNull.Value)
                {
                    if (ddlEditAssignedTo.Items.FindByValue(r["AssignedTo"].ToString()) != null)
                    {
                        ddlEditAssignedTo.SelectedValue = r["AssignedTo"].ToString();
                    }
                }
                // Permission: Only Admin or Main Task Assignee can reassign
                bool canManage = ViewState["IsSubTaskManager"] != null &&
                                 Convert.ToBoolean(ViewState["IsSubTaskManager"]);

                ddlEditAssignedTo.Enabled = canManage;
            }
        }
    }

    private void LoadComments()
    {
        string sql = @"
    SELECT
        c.*,
        u.FullName

    FROM Comments c

    JOIN Users u
        ON c.AddedBy = u.UserID

    WHERE c.EntityType='Task'
    AND c.EntityID=" + _taskId + @"

    ORDER BY c.AddedOn DESC";

        DataTable dt =
            DatabaseHelper.ExecuteDataTable(sql);

        rptComments.DataSource = dt;
        rptComments.DataBind();
    }

    private void LoadTimeLogs()
    {
        string sql = @"
        SELECT
            tl.*,
            u.FullName

        FROM TimeLogs tl

        JOIN Users u
            ON tl.UserID = u.UserID

        WHERE tl.EntityType='Task'
        AND tl.EntityID=" + _taskId + @"

        ORDER BY tl.CreatedOn DESC";

        DataTable dt =
            DatabaseHelper.ExecuteDataTable(sql);

        gvTimeLogs.DataSource = dt;
        gvTimeLogs.DataBind();
    }

    protected void btnAddComment_Click(
     object sender,
     EventArgs e)
    {
        if (string.IsNullOrWhiteSpace(txtComment.Text))
            return;

        int uid =
            Convert.ToInt32(Session["UserID"]);

        string sql = @"
    INSERT INTO Comments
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
        " + _taskId + @",
        '" + txtComment.Text.Trim().Replace("'", "''") + @"',
        " + uid + @",
        GETDATE()
    )";

        DatabaseHelper.ExecuteNonQuery(sql);

        txtComment.Text = "";

        LoadComments();
    }
    private void LoadSubTasks()
    {
        string sql = @"

SELECT

    st.SubTaskID,
    st.SubTaskTitle,
    st.Priority,
    st.Status,
    st.DueDate,
    u.FullName AS AssignedToName,
    COUNT(std.DocumentID) AS DocumentCount

FROM SubTasks st

LEFT JOIN Users u
    ON st.AssignedTo = u.UserID

LEFT JOIN SubTaskDocuments std
    ON st.SubTaskID = std.SubTaskID
    AND std.IsActive = 1

WHERE st.TaskID = " + _taskId + @"

GROUP BY

    st.SubTaskID,
    st.SubTaskTitle,
    st.Priority,
    st.Status,
    st.DueDate,
    u.FullName

ORDER BY st.SubTaskID ASC";

        DataTable dt =
     DatabaseHelper.ExecuteDataTable(sql);

        Response.Write("Subtasks Count = " + dt.Rows.Count);

        gvSubTasks.DataSource = dt;

        gvSubTasks.DataBind();
    }
    private void LoadSubTaskDocuments(int subTaskId)
    {
        DataTable dt = DatabaseHelper.ExecuteDataTable(
        @"
    SELECT
        DocumentID,
        OriginalFileName,
        FilePath,
        UploadedOn
    FROM SubTaskDocuments
    WHERE SubTaskID=@SubTaskID
    AND IsActive=1
    ORDER BY UploadedOn DESC",
        new List<SqlParameter>
        {
        DatabaseHelper.Param("@SubTaskID", subTaskId)
        });

        gvSubTaskDocuments.DataSource = dt;
        gvSubTaskDocuments.DataBind();
    }


    protected void btnLogTime_Click(
        object sender,
        EventArgs e)
    {
        decimal hours;

        if (!decimal.TryParse(
            txtLogHours.Text,
            out hours) || hours <= 0)
            return;

        int uid =
            Convert.ToInt32(Session["UserID"]);

        DateTime logDate =
            string.IsNullOrEmpty(txtLogDate.Text)
            ? DateTime.Today
            : DateTime.Parse(txtLogDate.Text);

        string sql = @"
        INSERT INTO TimeLogs
        (
            EntityType,
            EntityID,
            LogDate,
            HoursSpent,
            Activity,
            UserID,
            CreatedOn
        )

        VALUES
        (
            'Task',
            " + _taskId + @",
            '" + logDate.ToString("yyyy-MM-dd") + @"',
            " + hours + @",
            '" + txtLogActivity.Text.Trim().Replace("'", "''") + @"',
            " + uid + @",
            GETDATE()
        )";

        DatabaseHelper.ExecuteNonQuery(sql);

        txtLogHours.Text = "";
        txtLogActivity.Text = "";

        LoadTimeLogs();
    }
    
protected void btnUpdateSubTask_Click(
    object sender,
    EventArgs e)
    {
        int subTaskId =
            Convert.ToInt32(
                hfSubTaskID.Value);

        string sql = @"
UPDATE SubTasks
SET
    SubTaskTitle = '" + txtEditSubTaskTitle.Text.Replace("'", "''") + @"',
    Priority = '" + ddlEditPriority.SelectedValue + @"',
    Status = '" + ddlEditStatus.SelectedValue + @"',
    DueDate = '" + txtEditDueDate.Text + @"',
    AssignedTo = " + ddlEditAssignedTo.SelectedValue + @"
WHERE SubTaskID = " + subTaskId;

        DatabaseHelper.ExecuteNonQuery(sql);
        // ==========================================
        // ADD NEW DOCUMENTS
        // ==========================================

        if (fuEditSubTaskDocuments.HasFiles)
        {
            string subTaskFolder = Path.Combine(
                Server.MapPath("~/Uploads/Tasks"),
                "TASK" + _taskId,
                "SubTasks",
                "SUB" + subTaskId);

            if (!Directory.Exists(subTaskFolder))
            {
                Directory.CreateDirectory(subTaskFolder);
            }

            foreach (HttpPostedFile postedFile in fuEditSubTaskDocuments.PostedFiles)
            {
                if (postedFile == null || postedFile.ContentLength == 0)
                    continue;

                string originalFileName = Path.GetFileName(postedFile.FileName);

                string storedFileName = originalFileName;

                string destination = Path.Combine(subTaskFolder, storedFileName);

                // Prevent duplicate file names
                if (File.Exists(destination))
                {
                    string extension = Path.GetExtension(originalFileName);

                    storedFileName =
                        Path.GetFileNameWithoutExtension(originalFileName)
                        + "_"
                        + DateTime.Now.ToString("yyyyMMddHHmmssfff")
                        + extension;

                    destination = Path.Combine(subTaskFolder, storedFileName);
                }

                postedFile.SaveAs(destination);

                string relativePath =
                    "Uploads/Tasks/TASK" + _taskId +
                    "/SubTasks/SUB" + subTaskId +
                    "/" + storedFileName;

                DatabaseHelper.ExecuteNonQuery(
                @"
        INSERT INTO SubTaskDocuments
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
            DatabaseHelper.Param("@OriginalFileName", originalFileName),
            DatabaseHelper.Param("@StoredFileName", storedFileName),
            DatabaseHelper.Param("@FilePath", relativePath),
            DatabaseHelper.Param("@UploadedBy",
                Convert.ToInt32(Session["UserID"]))
                });
            }

            // Refresh document grid after upload
            LoadSubTaskDocuments(subTaskId);
        }

        pnlEditSubTask.Visible = false;

        LoadSubTasks();
    }


    protected void btnAddBug_Click(
        object sender,
        EventArgs e)
    {
        Response.Redirect(
            "~/Projects/AddBug.aspx?taskid="
            + _taskId);
    }
    protected void gvDocuments_RowCommand(object sender, GridViewCommandEventArgs e)
    {
        if (e.CommandName == "Download")
        {
            string[] parts = e.CommandArgument.ToString().Split('|');

            string relativePath = parts[0];
            string originalFileName = parts[1];

            // Remove leading "~/" if it already exists
            if (relativePath.StartsWith("~/"))
            {
                relativePath = relativePath.Substring(2);
            }

            string physicalPath = Server.MapPath("~/" + relativePath);
            lblMessage.Visible = true;
            lblMessage.CssClass = "alert alert-info d-block";
            lblMessage.Text = physicalPath;

            if (!System.IO.File.Exists(physicalPath))
            {
                lblMessage.Text = "File not found.";
                lblMessage.CssClass = "alert alert-danger d-block";
                lblMessage.Visible = true;
                return;
            }

            FileInfo file = new FileInfo(physicalPath);

            Response.Clear();
            Response.ClearContent();
            Response.ClearHeaders();

            Response.ContentType = "application/octet-stream";
            Response.AddHeader(
    "Content-Disposition",
    "attachment; filename=\"" + originalFileName + "\"");
            Response.AddHeader("Content-Length", file.Length.ToString());

            Response.TransmitFile(file.FullName);

            Response.Flush();

            Response.SuppressContent = true;

            HttpContext.Current.ApplicationInstance.CompleteRequest();
        }
    }
    protected void gvSubTaskDocuments_RowCommand(
    object sender,
    GridViewCommandEventArgs e)
    {
        if (e.CommandName == "Download")
        {
            string relativePath = e.CommandArgument.ToString();

            string physicalPath = Server.MapPath("~/" + relativePath);

            if (File.Exists(physicalPath))
            {
                Response.Clear();
                Response.ContentType = "application/octet-stream";
                Response.AppendHeader(
                    "Content-Disposition",
                    "attachment; filename=" + Path.GetFileName(physicalPath));

                Response.TransmitFile(physicalPath);
                Response.End();
            }

        }
        if (e.CommandName == "DeleteDocument")
        {
            int documentId = Convert.ToInt32(e.CommandArgument);

            DataTable dt = DatabaseHelper.ExecuteDataTable(
            @"
    SELECT FilePath
    FROM SubTaskDocuments
    WHERE DocumentID=@DocumentID",
            new List<SqlParameter>
            {
        DatabaseHelper.Param("@DocumentID", documentId)
            });

            if (dt.Rows.Count > 0)
            {
                string relativePath = dt.Rows[0]["FilePath"].ToString();

                string physicalPath = Server.MapPath("~/" + relativePath);

                if (File.Exists(physicalPath))
                {
                    File.Delete(physicalPath);
                }

                DatabaseHelper.ExecuteNonQuery(
                @"
        DELETE FROM SubTaskDocuments
        WHERE DocumentID=@DocumentID",
                new List<SqlParameter>
                {
            DatabaseHelper.Param("@DocumentID", documentId)
                });

                LoadSubTaskDocuments(
                    Convert.ToInt32(hfSubTaskID.Value));
            }
        }

    }
    private void LoadSubTaskUsers()
    {
        DataTable dt = DatabaseHelper.ExecuteDataTable(
            @"SELECT
            UserID,
            FullName
          FROM Users
          WHERE IsActive = 1
          ORDER BY FullName");

        ddlEditAssignedTo.DataSource = dt;
        ddlEditAssignedTo.DataTextField = "FullName";
        ddlEditAssignedTo.DataValueField = "UserID";
        ddlEditAssignedTo.DataBind();
    }
    private bool IsSubTaskManager()
    {
        int userId = Convert.ToInt32(Session["UserID"]);

        // Admin
        if (userId == 1)
            return true;

        string sql = @"
SELECT COUNT(*)
FROM TaskAssignments
WHERE TaskID = @TaskID
AND UserID = @UserID";

        int count = Convert.ToInt32(
            DatabaseHelper.ExecuteScalar(
                sql,
                new List<SqlParameter>
                {
                DatabaseHelper.Param("@TaskID", _taskId),
                DatabaseHelper.Param("@UserID", userId)
                }));

        return count > 0;
    }

}