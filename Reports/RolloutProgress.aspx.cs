
using System;
using System.Collections.Generic;
using System.Data;
using System.Web.UI;
using RetailITPortal.App_Code;
using System.Data.SqlClient;

public partial class Reports_RolloutProgress : Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
        AuthHelper.RequireAuth(this);
        if (!IsPostBack)
        {
            LoadDropdowns();
        }
    }

    private void LoadDropdowns()
    {
        // Rollout plans
        DataTable plans = DatabaseHelper.ExecuteDataTable(
            "SELECT RolloutPlanID, PlanName FROM RolloutPlans WHERE IsActive=1 ORDER BY PlanName", null);

        foreach (DataRow r in plans.Rows)
            ddlRollout.Items.Add(new System.Web.UI.WebControls.ListItem(
                r["PlanName"].ToString(), r["RolloutPlanID"].ToString()));

        // Zones (FIXED)
        DataTable zones = DatabaseHelper.ExecuteDataTable(
            "SELECT DISTINCT StoreZone FROM Stores WHERE StoreZone IS NOT NULL AND StoreZone<>'' ORDER BY StoreZone", null);

        foreach (DataRow r in zones.Rows)
            ddlZone.Items.Add(new System.Web.UI.WebControls.ListItem(
                r["StoreZone"].ToString(), r["StoreZone"].ToString()));

        // Stages
        DataTable stages = DatabaseHelper.ExecuteDataTable(
            "SELECT RolloutStageID, StageName FROM RolloutStages ORDER BY StageOrder", null);

        foreach (DataRow r in stages.Rows)
            ddlStage.Items.Add(new System.Web.UI.WebControls.ListItem(
                r["StageName"].ToString(), r["RolloutStageID"].ToString()));
    }

    protected void LoadRolloutReport(object sender, EventArgs e)
    {
        if (ddlRollout.SelectedValue == "0")
        {
            pnlReport.Visible = false;
            lblSelectPrompt.Visible = true;
            return;
        }

        int rolloutID = int.Parse(ddlRollout.SelectedValue);

        
        string stageFilter = ddlStage.SelectedValue != "0"
            ? " AND sr.CurrentStageID=" + ddlStage.SelectedValue : "";

        string zoneFilter = !string.IsNullOrEmpty(ddlZone.SelectedValue)
            ? " AND s.StoreZone='" + ddlZone.SelectedValue + "'" : "";

        // ================= KPI =================
        string kpiSql = @"
            SELECT
                COUNT(*) AS Total,
                SUM(CASE WHEN rs.IsFinal=1 THEN 1 ELSE 0 END) AS Completed,
                SUM(CASE WHEN rs.IsFinal=0 AND rs.StageOrder>1 THEN 1 ELSE 0 END) AS InProgress,
                SUM(CASE WHEN rs.StageOrder=1 THEN 1 ELSE 0 END) AS NotStarted
            FROM StoreRolloutTracking sr
            JOIN RolloutStages rs ON sr.CurrentStageID=rs.RolloutStageID
            JOIN Stores s ON sr.StoreID=s.StoreID
            WHERE sr.RolloutPlanID=@RID " + zoneFilter;

        var p1 = new List<SqlParameter>();

        p1.Add(DatabaseHelper.Param("@RID", rolloutID));

        DataTable kpi =
    DatabaseHelper.ExecuteDataTable(kpiSql, p1);

        int total = 0, completed = 0, inProgress = 0, notStarted = 0;

        if (kpi.Rows.Count > 0)
        {
            total = kpi.Rows[0]["Total"] != DBNull.Value
    ? Convert.ToInt32(kpi.Rows[0]["Total"])
    : 0;

            completed = kpi.Rows[0]["Completed"] != DBNull.Value
                ? Convert.ToInt32(kpi.Rows[0]["Completed"])
                : 0;

            inProgress = kpi.Rows[0]["InProgress"] != DBNull.Value
                ? Convert.ToInt32(kpi.Rows[0]["InProgress"])
                : 0;

            notStarted = kpi.Rows[0]["NotStarted"] != DBNull.Value
                ? Convert.ToInt32(kpi.Rows[0]["NotStarted"])
                : 0;
        }

        lblTotal.Text = total.ToString();
        lblCompleted.Text = completed.ToString();
        lblInProgress.Text = inProgress.ToString();
        lblNotStarted.Text = notStarted.ToString();

        int pct = total > 0 ? (completed * 100 / total) : 0;
        lblPct.Text = pct.ToString();
        lblProgressBar.Text =
            "<div class='progress-bar bg-success' style='width:" + pct + "%'>" + pct + "%</div>";

        // ================= STAGE CHART =================
        string stageSql = @"
            SELECT rs.StageName, rs.StageColor, COUNT(*) AS Count
            FROM StoreRolloutTracking sr
            JOIN RolloutStages rs ON sr.CurrentStageID=rs.RolloutStageID
            JOIN Stores s ON sr.StoreID = s.StoreID
            WHERE sr.RolloutPlanID=@RID
            GROUP BY rs.StageName, rs.StageColor, rs.StageOrder
            ORDER BY rs.StageOrder";
        var p2 = new List<SqlParameter>();

        p2.Add(DatabaseHelper.Param("@RID", rolloutID));
        DataTable stageDt = DatabaseHelper.ExecuteDataTable(stageSql, p2);

        var stageLabels = new List<string>();
        var stageData = new List<string>();
        var stageColors = new List<string>();

        foreach (DataRow row in stageDt.Rows)
        {
            stageLabels.Add("\"" + row["StageName"] + "\"");
            stageData.Add(row["Count"].ToString());
            stageColors.Add("\"" + row["StageColor"] + "\"");
        }

        hfStageData.Value =
            "{\"labels\":[" + string.Join(",", stageLabels) + "],"
            + "\"data\":[" + string.Join(",", stageData) + "],"
            + "\"colors\":[" + string.Join(",", stageColors) + "]}";

        // ================= ZONE CHART =================
        string zoneSql = @"
            SELECT s.StoreZone,
                SUM(CASE WHEN rs.IsFinal=1 THEN 1 ELSE 0 END) AS Done,
                SUM(CASE WHEN rs.IsFinal=0 AND rs.StageOrder>1 THEN 1 ELSE 0 END) AS InProg,
                SUM(CASE WHEN rs.StageOrder=1 THEN 1 ELSE 0 END) AS NotStart
            FROM StoreRolloutTracking sr
            JOIN RolloutStages rs ON sr.CurrentStageID = rs.RolloutStageID
            JOIN Stores s ON sr.StoreID = s.StoreID
            WHERE sr.RolloutPlanID=@RID AND s.StoreZone IS NOT NULL AND s.StoreZone<>''
            GROUP BY s.StoreZone
            ORDER BY s.StoreZone";
        var p3 = new List<SqlParameter>();

        p3.Add(DatabaseHelper.Param("@RID", rolloutID));

        DataTable zoneDt = DatabaseHelper.ExecuteDataTable(zoneSql, p3);

        var zLabels = new List<string>();
        var zDone = new List<string>();
        var zInProg = new List<string>();
        var zNot = new List<string>();

        foreach (DataRow row in zoneDt.Rows)
        {
            zLabels.Add("\"" + row["StoreZone"] + "\"");
            zDone.Add(row["Done"].ToString());
            zInProg.Add(row["InProg"].ToString());
            zNot.Add(row["NotStart"].ToString());
        }

        hfZoneData.Value =
            "{\"labels\":[" + string.Join(",", zLabels) + "],"
            + "\"done\":[" + string.Join(",", zDone) + "],"
            + "\"inprog\":[" + string.Join(",", zInProg) + "],"
            + "\"notStarted\":[" + string.Join(",", zNot) + "]}";

        // ================= STORE DETAILS =================
       


string storeSql = @"
    SELECT
        s.StoreCode,
        s.StoreName,
        s.StoreZone,
        rs.StageName,
        rs.StageColor,
        sr.ModifiedOn

    FROM StoreRolloutTracking sr

    JOIN RolloutStages rs
        ON sr.CurrentStageID = rs.RolloutStageID

    JOIN Stores s
        ON sr.StoreID = s.StoreID

    WHERE sr.RolloutPlanID=@RID "
    + stageFilter + " "
    + zoneFilter +
    " ORDER BY s.StoreZone, s.StoreCode";

        var p4 = new List<SqlParameter>();

        p4.Add(DatabaseHelper.Param("@RID", rolloutID));

        DataTable storeDt =
            DatabaseHelper.ExecuteDataTable(storeSql, p4);

        gvStores.DataSource = storeDt;

        gvStores.DataBind();

        pnlReport.Visible = true;

        lblSelectPrompt.Visible = false;



    }
}

