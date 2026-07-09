using RetailITPortal.App_Code;
using System;
using System.Collections.Generic;
using System.Data;
using System.Web.UI;
using System.Web.UI.WebControls;
public partial class Rollout_CreateRollout : Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
        AuthHelper.RequireAuth(this);
        if (!IsPostBack)
        {
            txtStart.Text = DateTime.Today.ToString("yyyy-MM-dd");
            LoadStores();
            LoadCRs();
        }
    }

    private void LoadStores()
    {
        DataTable dt = DatabaseHelper.ExecuteDataTable(
            "SELECT StoreID, StoreCode, StoreName FROM Stores WHERE IsActive=1 ORDER BY StoreCode");
        rptStores.DataSource = dt;
        rptStores.DataBind();
        litStoreCount.Text = dt.Rows.Count.ToString();
    }

    private void LoadCRs()
    {
        DataTable crs = DatabaseHelper.ExecuteDataTable(
            "SELECT CRID, CRNumber+' - '+SUBSTRING(CRTitle,1,50) AS CRTitle FROM ChangeRequests ORDER BY CreatedOn DESC");
        ddlCR.DataSource = crs; ddlCR.DataTextField = "CRTitle"; ddlCR.DataValueField = "CRID";
        ddlCR.DataBind(); ddlCR.Items.Insert(0, new ListItem("-- None --",""));
    }

    protected void btnSave_Click(object sender, EventArgs e)
    {
        if (!Page.IsValid) return;
        try
        {
            int uid = AuthHelper.GetUserId();

            int initialStageId = Utilities.SafeInt(
                DatabaseHelper.ExecuteScalar("SELECT TOP 1 RolloutStageID FROM RolloutStages ORDER BY StageOrder ASC"),
                0
            );

            // 🔹 create parameter list
            var p = new List<System.Data.SqlClient.SqlParameter>();

            p.Add(DatabaseHelper.Param("@name", txtName.Text.Trim()));
            p.Add(DatabaseHelper.Param("@desc", txtDesc.Text.Trim()));
            p.Add(DatabaseHelper.NullableParam("@crid", ddlCR.SelectedValue));
            p.Add(DatabaseHelper.NullableParam("@start", txtStart.Text));
            p.Add(DatabaseHelper.NullableParam("@end", txtEnd.Text));
            p.Add(DatabaseHelper.Param("@uid", uid));
            p.Add(DatabaseHelper.NullableParam("@projectid", ddlCR.SelectedValue));

            // 🔹 insert
            int rolloutId = DatabaseHelper.InsertAndGetId(
    @"INSERT INTO RolloutPlans
    (
        ProjectID,
        PlanName,
        RolloutType,
        PlannedStartDate,
        PlannedEndDate,
        CreatedBy,
        Notes,
        IsActive,
        CreatedOn
    )
    VALUES
    (
        @projectid,
        @name,
        'Software Deployment',
        @start,
        @end,
        @uid,
        @desc,
        1,
        GETDATE()
    );

    SELECT SCOPE_IDENTITY();",
    p);

            // Create store rollout records
            string selectedStores = hdnSelectedStores.Value;
            if (string.IsNullOrEmpty(selectedStores))
            {
                // All stores if nothing selected via JS
                DataTable all = DatabaseHelper.ExecuteDataTable("SELECT StoreID FROM Stores WHERE IsActive=1");
                foreach (DataRow row in all.Rows)
                {
                    var p2 = new List<System.Data.SqlClient.SqlParameter>();

                    p2.Add(DatabaseHelper.Param("@rid", rolloutId));
                    p2.Add(DatabaseHelper.Param("@sid", row["StoreID"]));
                    p2.Add(DatabaseHelper.Param("@stageid", initialStageId));
                    p2.Add(DatabaseHelper.Param("@uid", uid));
                    DatabaseHelper.ExecuteNonQuery(
                        @"INSERT INTO StoreRolloutTracking
(
    RolloutPlanID,
    StoreID,
    CurrentStageID,
    ModifiedOn,
    ModifiedBy
)
VALUES
(
    @rid,
    @sid,
    @stageid,
    GETDATE(),
    @uid
) ",
                        p2);
                }
            }
            else
            {
                string[] storeIds = selectedStores.Split(',');
                foreach (string sid in storeIds)
                {
                    if (string.IsNullOrEmpty(sid.Trim())) continue;

                    var p1 = new List<System.Data.SqlClient.SqlParameter>();

                    p1.Add(DatabaseHelper.Param("@rid", rolloutId));
                    p1.Add(DatabaseHelper.Param("@sid", int.Parse(sid.Trim())));
                    p1.Add(DatabaseHelper.Param("@stageid", initialStageId));
                    p1.Add(DatabaseHelper.Param("@uid", uid));

                    DatabaseHelper.ExecuteNonQuery(
     @"INSERT INTO StoreRolloutTracking
(
    RolloutPlanID,
    StoreID,
    CurrentStageID,
    ModifiedOn,
    ModifiedBy
)
VALUES
(
    @rid,
    @sid,
    @stageid,
    GETDATE(),
    @uid
)",
     p1);
                }
            }

            AuditHelper.Log(
     uid,
     "CREATE",
     "Rollout",
     rolloutId,
     "",
     "Created rollout plan " + txtName.Text.Trim(),
     ""
 );
            Response.Redirect("StoreWiseStatus.aspx?rid=" + rolloutId);
        }
        catch (Exception ex)
        {
            pnlError.Visible = true;
            litError.Text = "Error creating rollout: " + ex.Message;
        }
    }
}
