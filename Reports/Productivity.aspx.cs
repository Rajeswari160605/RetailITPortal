
using System;
using System.Collections.Generic;
using System.Data;
using System.Web.UI;
using RetailITPortal.App_Code;
using System.Data.SqlClient;

public partial class Reports_Productivity : Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
        AuthHelper.RequireAuth(this);
        if (!IsPostBack)
        {
            LoadUsers();
            LoadReport();
        }
    }

    private void LoadUsers()
    {
        DataTable dt = DatabaseHelper.ExecuteDataTable(
            "SELECT UserID, FullName FROM Users WHERE IsActive=1 ORDER BY FullName", null);

        foreach (DataRow r in dt.Rows)
            ddlUser.Items.Add(new System.Web.UI.WebControls.ListItem(
                r["FullName"].ToString(),
                r["UserID"].ToString()));
    }

    protected void btnFilter_Click(object sender, EventArgs e)
    {
        LoadReport();
    }

    private List<SqlParameter> GetParams(int days)
    {
        var p = new List<SqlParameter>();

        if (days > 0)
            p.Add(DatabaseHelper.Param("@Days", days));

        if (ddlUser.SelectedValue != "0")
            p.Add(DatabaseHelper.Param("@UserID", int.Parse(ddlUser.SelectedValue)));

        return p;
    }

    private void LoadReport()
    {
        int days = int.Parse(ddlDateRange.SelectedValue);

        string userFilter = ddlUser.SelectedValue != "0" ? " AND u.UserID=@UserID" : "";

        string prodSql = @"
            SELECT 
                u.UserID, u.FullName, u.WorkLocation,

                (SELECT COUNT(*) 
                 FROM Tasks t 
                 WHERE t.AssignedTo = u.UserID " +
                 (days > 0 ? " AND t.CreatedOn >= DATEADD(day,-@Days,GETDATE())" : "") + @"
                ) AS TasksAssigned,

                (SELECT COUNT(*) 
                 FROM Tasks t2 
                 JOIN WorkflowStages ws ON t2.CurrentStageID=ws.StageID 
                 WHERE t2.AssignedTo = u.UserID 
                   AND ws.IsFinal=1 " +
                 (days > 0 ? " AND t2.CreatedOn >= DATEADD(day,-@Days,GETDATE())" : "") + @"
                ) AS TasksCompleted,

                (SELECT COUNT(*) 
                 FROM ChangeRequests cr 
                 WHERE cr.AssignedTo = u.UserID " +
                 (days > 0 ? " AND cr.CreatedOn >= DATEADD(day,-@Days,GETDATE())" : "") + @"
                ) AS CRsAssigned,

                (SELECT ISNULL(SUM(HoursSpent),0) 
                 FROM TimeLogs tl 
                 WHERE tl.UserID = u.UserID " +
                 (days > 0 ? " AND tl.LogDate >= DATEADD(day,-@Days,GETDATE())" : "") + @"
                ) AS HoursLogged,

                (SELECT COUNT(*) 
                 FROM Tasks t3 
                 JOIN WorkflowStages ws3 ON t3.CurrentStageID=ws3.StageID
                 WHERE t3.AssignedTo = u.UserID 
                   AND ws3.IsFinal=0 
                   AND t3.DueDate < GETDATE()
                ) AS OverdueTasks

            FROM Users u
            WHERE u.IsActive=1 " + userFilter + @"
            ORDER BY TasksCompleted DESC, HoursLogged DESC";

        DataTable dt = DatabaseHelper.ExecuteDataTable(prodSql, GetParams(days));

        // Completion %
        dt.Columns.Add("CompletionPct", typeof(int));
        foreach (DataRow row in dt.Rows)
        {
            int assigned = Convert.ToInt32(row["TasksAssigned"]);
            int done = Convert.ToInt32(row["TasksCompleted"]);
            row["CompletionPct"] = assigned > 0 ? (done * 100 / assigned) : 0;
        }

        gvProductivity.DataSource = dt;
        gvProductivity.DataBind();

        // Charts
        var taskLabels = new List<string>();
        var taskData = new List<string>();
        var hourLabels = new List<string>();
        var hourData = new List<string>();

        foreach (DataRow row in dt.Rows)
        {
            string name = row["FullName"].ToString().Replace("\"", "'");
            taskLabels.Add("\"" + name + "\"");
            taskData.Add(row["TasksCompleted"].ToString());
            hourLabels.Add("\"" + name + "\"");
            hourData.Add(row["HoursLogged"].ToString());
        }

        hfTasksData.Value = "{\"labels\":[" + string.Join(",", taskLabels) + "],\"data\":[" + string.Join(",", taskData) + "]}";
        hfHoursData.Value = "{\"labels\":[" + string.Join(",", hourLabels) + "],\"data\":[" + string.Join(",", hourData) + "]}";

        // Time Logs
        string tlSql = @"
            SELECT tl.LogDate, u.FullName, tl.EntityType, tl.EntityID, tl.HoursSpent, tl.Notes
            FROM TimeLogs tl
            JOIN Users u ON tl.UserID = u.UserID
            WHERE 1=1 " +
            (days > 0 ? " AND tl.LogDate >= DATEADD(day,-@Days,GETDATE())" : "") +
            (ddlUser.SelectedValue != "0" ? " AND tl.UserID=@UserID" : "") + @"
            ORDER BY tl.LogDate DESC";

        DataTable tlDt = DatabaseHelper.ExecuteDataTable(tlSql, GetParams(days));
        gvTimeLogs.DataSource = tlDt;
        gvTimeLogs.DataBind();
    }
}

