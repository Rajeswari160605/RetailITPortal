using System;
using System.Data;
using System.Web.UI;
using System.Web.UI.WebControls;
using RetailITPortal.App_Code;
public partial class Tasks_TaskList : Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
        AuthHelper.RequireAuth(this);
        if (!IsPostBack) LoadTasks();
    }
    protected void Filter_Changed(object sender, EventArgs e)
    {
        LoadTasks();
    }

    private void LoadTasks()
    {
        string userId = Session["UserID"] != null ? Session["UserID"].ToString() : "";
        bool isAdmin = Session["Role"] != null && Session["Role"].ToString() == "Admin";
       
        bool isPM = AuthHelper.IsProjectManager(Session);

        string view = ddlView.SelectedValue;
        string stage = ddlStage.SelectedValue;
        string priority = ddlPriority.SelectedValue;
        string assignee = ddlAssignee.SelectedValue;
        string search = txtSearch.Text.Trim();

        string sql = @"

SELECT


t.TaskID,

t.TaskNumber,

t.TaskTitle,

t.Priority,

t.DueDate,

t.EstimatedHours,

t.ActualHours,

ws.StageName,

ws.StageColor,

t.CreatedOn,

cr.CRNumber,

p.ProjectTitle,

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

LEFT JOIN WorkflowStages ws
ON t.CurrentStageID = ws.StageID

LEFT JOIN ChangeRequests cr
ON t.CRID = cr.CRID

LEFT JOIN Projects p
ON t.ProjectID = p.ProjectID

WHERE 1=1
";


        if (!isAdmin && !isPM)
        {
            sql += @" AND
    (
        EXISTS
        (
            SELECT 1
            FROM TaskAssignments ta
            WHERE ta.TaskID = t.TaskID
            AND ta.UserID = " + userId + @"
        )

        OR

        EXISTS
        (
            SELECT 1
            FROM SubTasks st
            WHERE st.TaskID = t.TaskID
            AND st.AssignedTo = " + userId + @"
        )
    )";
        }


        if (view == "overdue")
            sql += " AND t.DueDate < GETDATE() AND ws.IsTerminal = 0";

        if (!string.IsNullOrEmpty(stage))
            sql += " AND t.CurrentStageID = " + stage;

        if (!string.IsNullOrEmpty(priority))
            sql += " AND t.Priority = '" + priority + "'";

        if (isAdmin || isPM)
        {
            if (!string.IsNullOrEmpty(assignee))
                sql += " AND t.AssignedTo = " + assignee;
        }

        if (!string.IsNullOrEmpty(search))
        {
            sql += " AND (t.TaskTitle LIKE '%" + search.Replace("'", "''") + "%' " +
                   "OR t.TaskNumber LIKE '%" + search.Replace("'", "''") + "%')";
        }

        sql += " ORDER BY t.CreatedOn DESC";

        DataTable dt = DatabaseHelper.ExecuteDataTable(sql);
        gvTask.DataSource = dt;
        gvTask.DataBind();
        lblCount.Text = dt.Rows.Count + " task(s) found";

        // Load stage dropdown
        if (ddlStage.Items.Count <= 1)
        {
            DataTable stages = DatabaseHelper.ExecuteDataTable(
                "SELECT StageID, StageName FROM WorkflowStages WHERE WorkflowTypeID = 1 ORDER BY StageOrder");
            ddlStage.DataSource = stages;
            ddlStage.DataTextField = "StageName";
            ddlStage.DataValueField = "StageID";
            ddlStage.DataBind();
            ddlStage.Items.Insert(0, new ListItem("All Stages",""));
        }

        // Load assignee dropdown (admin/PM only)
        if ((isAdmin || isPM) && ddlAssignee.Items.Count <= 1)
        {
            DataTable users = DatabaseHelper.ExecuteDataTable(
                "SELECT UserID, FullName FROM Users WHERE IsActive=1 ORDER BY FullName");
            ddlAssignee.DataSource = users;
            ddlAssignee.DataTextField = "FullName";
            ddlAssignee.DataValueField = "UserID";
            ddlAssignee.DataBind();
            ddlAssignee.Items.Insert(0, new ListItem("All Assignees",""));
        }
        else if (!isAdmin && !isPM)
        {
            ddlAssignee.Visible = false;
            lblAssignee.Visible = false;
        }
    }

    protected void btnFilter_Click(object sender, EventArgs e) { LoadTasks(); }
    protected void btnReset_Click(object sender, EventArgs e)
    {
        
ddlPriority.SelectedIndex = 0;

        if (ddlAssignee.Items.Count > 0)
        {
            ddlAssignee.SelectedIndex = 0;
        }

        txtSearch.Text = "";

        LoadTasks();


    }

    protected string GetPriorityBadge(string priority)
    {
        return priority; 
    }
    protected string FormatDate(object dt)
    {
        if (dt == null || dt == DBNull.Value)
            return "";

        return Convert.ToDateTime(dt).ToString("yyyy-MM-dd");
    }
    protected bool IsOverdue(object dueDate, object stageColor)
    {
        if (dueDate == DBNull.Value || dueDate == null)
            return false;

        string color = "";

        if (stageColor != null)
            color = stageColor.ToString();

        return (DateTime)dueDate < DateTime.Today && color != "#6c757d";
    }
}
