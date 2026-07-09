using System;
using System.Data;
using System.Web.UI;
using RetailITPortal.App_Code;
public partial class Rollout_RolloutPlans : Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
        AuthHelper.RequireAuth(this);
        if (!IsPostBack) LoadPlans();
    }

    private void LoadPlans()
    {
        string sql = @"
    SELECT rp.RolloutPlanID, rp.PlanName, rp.Notes, rp.IsActive, rp.CreatedOn,
    COUNT(sr.TrackingID) AS TotalStores,
    SUM(CASE WHEN rs.IsFinal=1 THEN 1 ELSE 0 END) AS LiveStores,
    SUM(CASE WHEN rs.IsFinal=0 AND rs.StageOrder>1 THEN 1 ELSE 0 END) AS InProgressStores,
    SUM(CASE WHEN rs.StageOrder=1 THEN 1 ELSE 0 END) AS PendingStores,
    CASE WHEN COUNT(sr.TrackingID)=0 THEN 0
         ELSE CAST(SUM(CASE WHEN rs.IsFinal=1 THEN 1 ELSE 0 END)*100/COUNT(sr.TrackingID) AS INT) END AS CompletionPct
    FROM RolloutPlans rp
    LEFT JOIN StoreRolloutTracking sr ON sr.RolloutPlanID = rp.RolloutPlanID
    LEFT JOIN RolloutStages rs ON sr.CurrentStageID = rs.RolloutStageID
    GROUP BY rp.RolloutPlanID, rp.PlanName, rp.Notes, rp.IsActive, rp.CreatedOn
    ORDER BY rp.CreatedOn DESC";
        DataTable dt = DatabaseHelper.ExecuteDataTable(sql);
        rptPlans.DataSource = dt;
        rptPlans.DataBind();
        pnlEmpty.Visible = dt.Rows.Count == 0;
    }
}
