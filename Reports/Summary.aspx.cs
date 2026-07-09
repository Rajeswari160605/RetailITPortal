
using System;
using System.Collections.Generic;
using System.Data;
using System.Web.UI;
using RetailITPortal.App_Code;
using System.Data.SqlClient;

public partial class Reports_Summary : Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
        AuthHelper.RequireAuth(this);
        if (!IsPostBack)
        {
            LoadDepartments();
            LoadReport();
        }
    }

    
private void LoadDepartments()
    {
        DataTable dt = DatabaseHelper.ExecuteDataTable(
            @"SELECT DISTINCT DepartmentName
          FROM Departments
          ORDER BY DepartmentName",
            null);

        foreach (DataRow r in dt.Rows)
        {
            ddlDepartment.Items.Add(
                new System.Web.UI.WebControls.ListItem(
                    r["DepartmentName"].ToString(),
                    r["DepartmentName"].ToString()));
        }
    }



    protected void ApplyFilters(object sender, EventArgs e)
    {
        LoadReport();
    }

    // ✅ NEW METHOD (fix for parameter error)
    private List<SqlParameter> GetParams(int days)
    {
        var p = new List<SqlParameter>();

        if (days > 0)
            p.Add(DatabaseHelper.Param("@Days", days));

        if (ddlDepartment.SelectedValue != "0")
            p.Add(DatabaseHelper.Param("@DeptID", int.Parse(ddlDepartment.SelectedValue)));

        return p;
    }

    private void LoadReport()
    {
        int days = int.Parse(ddlDateRange.SelectedValue);

        string dateFilter = "";
        string deptFilter = "";

        if (days > 0)
            dateFilter = " AND cr.CreatedOn >= DATEADD(day,-@Days,GETDATE())";

        if (ddlDepartment.SelectedValue != "0")
            deptFilter = " AND cr.RequestedByDept=@DeptID";

        string crWhere = "WHERE 1=1 " + dateFilter + " " + deptFilter;

        // KPI
        string kpiSql = @"
            SELECT 
                (SELECT COUNT(*) FROM ChangeRequests cr " + crWhere + @") AS TotalCRs,
                (SELECT COUNT(*) FROM ChangeRequests cr 
                    JOIN WorkflowStages ws ON cr.CurrentStageID=ws.StageID 
                    " + crWhere + @" AND ws.IsFinal=1) AS DoneCRs,
                (SELECT COUNT(*) FROM Tasks t WHERE 1=1 " +
                (days > 0 ? " AND t.CreatedOn >= DATEADD(day,-@Days,GETDATE())" : "") + @") AS TotalTasks,
                (SELECT COUNT(*) FROM Tasks t 
                    JOIN WorkflowStages ws ON t.CurrentStageID=ws.StageID 
                    WHERE ws.IsFinal=0 AND t.DueDate < GETDATE()) AS Overdue";

        DataTable kpi = DatabaseHelper.ExecuteDataTable(kpiSql, GetParams(days));

        if (kpi.Rows.Count > 0)
        {
            lblTotalCRs.Text = kpi.Rows[0]["TotalCRs"].ToString();
            lblDoneCRs.Text = kpi.Rows[0]["DoneCRs"].ToString();
            lblTotalTasks.Text = kpi.Rows[0]["TotalTasks"].ToString();
            lblOverdue.Text = kpi.Rows[0]["Overdue"].ToString();
        }

        // CR by Stage
        string stageSql = @"
            SELECT ws.StageName, COUNT(*) AS Count
            FROM ChangeRequests cr 
            JOIN WorkflowStages ws ON cr.CurrentStageID=ws.StageID
            " + crWhere + @"
            GROUP BY ws.StageName 
            ORDER BY Count DESC";

        DataTable stagesDt = DatabaseHelper.ExecuteDataTable(stageSql, GetParams(days));
        gvCRStages.DataSource = stagesDt;
        gvCRStages.DataBind();

        // CR by Department
        string deptSql = @"
            SELECT d.DepartmentName,
                   COUNT(*) AS Total,
                   SUM(CASE WHEN ws.IsFinal=1 THEN 1 ELSE 0 END) AS Done,
                   SUM(CASE WHEN ws.IsFinal=0 THEN 1 ELSE 0 END) AS InProgress
            FROM ChangeRequests cr
            JOIN WorkflowStages ws ON cr.CurrentStageID=ws.StageID
            JOIN Departments d ON cr.RequestedByDept = d.DepartmentID
            " + crWhere + @"
            GROUP BY d.DepartmentName 
            ORDER BY Total DESC";

        DataTable deptDt = DatabaseHelper.ExecuteDataTable(deptSql, GetParams(days));
        gvCRDepts.DataSource = deptDt;
        gvCRDepts.DataBind();

        // Charts
        hfCRStatusData.Value = BuildChartJson(stagesDt, "StageName", "Count");

        string taskSql = @"
            SELECT ws.StageName, COUNT(*) AS Count
            FROM Tasks t 
            JOIN WorkflowStages ws ON t.CurrentStageID=ws.StageID " +
            (days > 0 ? "WHERE t.CreatedOn >= DATEADD(day,-@Days,GETDATE())" : "") + @"
            GROUP BY ws.StageName ORDER BY Count DESC";

        DataTable taskDt = DatabaseHelper.ExecuteDataTable(taskSql, GetParams(days));
        hfTaskStatusData.Value = BuildChartJson(taskDt, "StageName", "Count");

        string priSql = @"
            SELECT Priority, COUNT(*) AS Count 
            FROM ChangeRequests cr " + crWhere + @"
            GROUP BY Priority";

        DataTable priDt = DatabaseHelper.ExecuteDataTable(priSql, GetParams(days));
        hfCRPriorityData.Value = BuildChartJson(priDt, "Priority", "Count");

        string trendSql = @"
            SELECT FORMAT(CreatedOn,'MMM yyyy') AS Month, COUNT(*) AS Count 
            FROM ChangeRequests 
            WHERE CreatedOn >= DATEADD(month,-6,GETDATE())
            GROUP BY FORMAT(CreatedOn,'MMM yyyy'), YEAR(CreatedOn), MONTH(CreatedOn)
            ORDER BY YEAR(CreatedOn), MONTH(CreatedOn)";

        DataTable trendDt = DatabaseHelper.ExecuteDataTable(trendSql, null);
        hfCRTrendData.Value = BuildChartJson(trendDt, "Month", "Count");
    }

    private string BuildChartJson(DataTable dt, string labelCol, string dataCol)
    {
        var labels = new List<string>();
        var data = new List<string>();

        foreach (DataRow row in dt.Rows)
        {
            labels.Add("\"" + row[labelCol].ToString().Replace("\"", "'") + "\"");
            data.Add(row[dataCol].ToString());
        }

        return "{\"labels\":[" + string.Join(",", labels) + "],\"data\":[" + string.Join(",", data) + "]}";
    }
}

