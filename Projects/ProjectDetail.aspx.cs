using RetailITPortal.App_Code;
using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.IO;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
public partial class Projects_ProjectDetail : Page
{
    private int _projId;

    protected void Page_Load(object sender, EventArgs e)
    {
        AuthHelper.RequireAuth(this);

        // FIXED SafeInt
        _projId = Utilities.SafeInt(Request.QueryString["id"], 0);

        if (_projId == 0)
            Response.Redirect("ProjectList.aspx");
        if (!IsPostBack)
        {
            LoadProject();
            LoadProjectDocuments();
        }

    }

    private void LoadProject()
    {
        // FIXED COLUMN NAMES
        DataTable dt = DatabaseHelper.ExecuteDataTable(
            @"SELECT p.*, 
                     u.FullName AS ManagerName, 
                     d.DepartmentName
              FROM Projects p
              LEFT JOIN Users u ON p.AssignedTo=u.UserID
              LEFT JOIN Departments d ON p.DepartmentID=d.DepartmentID
              WHERE p.ProjectID=@id",

            new List<SqlParameter>
            {
                DatabaseHelper.Param("@id", _projId)
            }
        );

        if (dt.Rows.Count == 0)
        {
            Response.Redirect("ProjectList.aspx");
            return;
        }

        DataRow r = dt.Rows[0];

        // FIXED COLUMN NAMES
        litName.Text = r["ProjectTitle"].ToString();

        litDesc.Text =
            r["Description"] != DBNull.Value
            ? r["Description"].ToString()
            : "<em class='text-muted'>No description</em>";

        litManager.Text =
            r["ManagerName"] != DBNull.Value
            ? r["ManagerName"].ToString()
            : "-";

        litDept.Text =
            r["DepartmentName"] != DBNull.Value
            ? r["DepartmentName"].ToString()
            : "-";

        litStart.Text =
            r["PlannedStartDate"] != DBNull.Value
            ? Convert.ToDateTime(r["PlannedStartDate"]).ToString("dd-MMM-yyyy")
            : "-";

        litEnd.Text =
            r["PlannedEndDate"] != DBNull.Value
            ? Convert.ToDateTime(r["PlannedEndDate"]).ToString("dd-MMM-yyyy")
            : "-";

        litBudget.Text =
            r["BudgetAmount"] != DBNull.Value
            ? "₹" + string.Format("{0:N0}", r["BudgetAmount"])
            : "-";

        string status = r["ProjectStatus"].ToString();

        string badgeClass = "bg-success";

        if (status == "New")
            badgeClass = "bg-primary";
        else if (status == "In Progress")
            badgeClass = "bg-warning text-dark";
        else if (status == "On Hold")
            badgeClass = "bg-secondary";
        else if (status == "Completed")
            badgeClass = "bg-success";

        litBadge.Text =
            "<span class='badge " + badgeClass + "'>" +
            status +
            "</span>";
        lnkEdit.NavigateUrl =
    ResolveUrl("~/Projects/CreateProject.aspx?edit=" + _projId);

        // FIXED COLUMN NAME
        litCreated.Text =
            Convert.ToDateTime(r["CreatedOn"]).ToString("dd-MMM-yyyy");

        // CRs
        DataTable crs = DatabaseHelper.ExecuteDataTable(
    @"SELECT cr.CRID,
             cr.CRNumber,
             cr.CRTitle AS Title,
             cr.Priority,
             ws.StageName,
             ws.StageColor,
             u.FullName AS AssigneeName
      FROM ChangeRequests cr
      LEFT JOIN WorkflowStages ws
            ON cr.CurrentStageID=ws.StageID
      LEFT JOIN Users u
            ON cr.AssignedTo=u.UserID
      WHERE cr.ProjectID=@id
      ORDER BY cr.CreatedOn DESC",

    new List<SqlParameter>
    {
        DatabaseHelper.Param("@id", _projId)
    }
);

        gvCRs.DataSource = crs;
        gvCRs.DataBind();

        litCRCount.Text = crs.Rows.Count.ToString();

        // Tasks
        DataTable tasks = DatabaseHelper.ExecuteDataTable(
    @"SELECT t.TaskID,
             t.TaskNumber,
             t.TaskTitle AS Title,
             t.DueDate,
             ws.StageName,
             ws.StageColor,
             u.FullName AS AssigneeName
      FROM Tasks t
      LEFT JOIN WorkflowStages ws
            ON t.CurrentStageID=ws.StageID
      LEFT JOIN Users u
            ON t.AssignedTo=u.UserID
      WHERE t.ProjectID=@id
      ORDER BY t.CreatedOn DESC",

    new List<SqlParameter>
    {
        DatabaseHelper.Param("@id", _projId)
    }
);

        gvTasks.DataSource = tasks;
        gvTasks.DataBind();

        litTaskCount.Text = tasks.Rows.Count.ToString();

        int open = 0;

        foreach (DataRow tr in tasks.Rows)
        {
            if (tr["StageName"].ToString() != "Completed")
                open++;
        }

        litOpenTasks.Text = open.ToString();

        // Meetings
        DataTable mtgs = DatabaseHelper.ExecuteDataTable(
            @"SELECT m.MeetingID,
             m.MeetingNumber,
             m.MeetingTitle AS Title,
             m.MeetingDate,
             u.FullName AS OrganizerName
      FROM Meetings m
      LEFT JOIN Users u
            ON m.OrganizedBy=u.UserID
      WHERE m.ProjectID=@id
      ORDER BY m.MeetingDate DESC",

            new List<SqlParameter>
            {
        DatabaseHelper.Param("@id", _projId)
            }
        );

        gvMeetings.DataSource = mtgs;
        gvMeetings.DataBind();

        // Hours
        object hrs = DatabaseHelper.ExecuteScalar(
    @"SELECT ISNULL(SUM(tl.HoursSpent),0)
      FROM TimeLogs tl
      JOIN Tasks t
        ON tl.EntityID=t.TaskID
       AND tl.EntityType='Task'
      WHERE t.ProjectID=@id",

    new List<SqlParameter>
    {
        DatabaseHelper.Param("@id", _projId)
    }
);

        litHours.Text = hrs + "h";


        // ================================
        // Application Details
        // ================================
        DataTable apps = DatabaseHelper.ExecuteDataTable(
        @"
    SELECT
        ApplicationName,
        ModuleName,
        SubModuleName,
        HostedServer,
        DatabaseServer,
        SchemaName
    FROM ProjectApplications
    WHERE ProjectID = @ProjectID
    ORDER BY ApplicationName, ModuleName, SubModuleName
    ",
        new List<SqlParameter>
        {
        DatabaseHelper.Param("@ProjectID", _projId)
        });

        gvApplications.DataSource = apps;
        gvApplications.DataBind();
    }
    private void LoadProjectDocuments()
    {
        DataTable dt = DatabaseHelper.ExecuteDataTable(
            @"SELECT
            DocumentID,
            OriginalFileName,
            UploadedOn
          FROM ProjectDocuments
          WHERE ProjectID = @ProjectID
            AND IsActive = 1
          ORDER BY UploadedOn DESC",
            new List<SqlParameter>
            {
            DatabaseHelper.Param("@ProjectID", _projId)
            });

        gvProjectDocuments.DataSource = dt;
        gvProjectDocuments.DataBind();

        // Set Download URL for each row
       
    }
    protected void gvProjectDocuments_RowCommand(object sender, GridViewCommandEventArgs e)
    {
       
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
            Response.ContentType = MimeMapping.GetMimeMapping(originalFileName);
            Response.AppendHeader(
                "Content-Disposition",
                   "attachment; filename=\"" + originalFileName + "\"");

            Response.TransmitFile(filePath);
            Response.End();
        }
    }
    


}
