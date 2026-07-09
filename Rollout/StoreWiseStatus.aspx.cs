using RetailITPortal.App_Code;
using System;
using System.Collections.Generic;
using System.Data;
using System.Web.UI;
using System.Web.UI.WebControls;

public partial class Rollout_StoreWiseStatus : Page
{
    private int _rolloutId;

    protected void Page_Load(object sender, EventArgs e)
    {
        AuthHelper.RequireAuth(this);

        _rolloutId = Utilities.SafeInt(
            Request.QueryString["rid"],
            0
        );

        if (_rolloutId == 0)
            Response.Redirect("RolloutPlans.aspx");

        if (!IsPostBack)
        {
            LoadPlanHeader();
            LoadStageDropdowns();
            LoadStores();
        }
    }

    private void LoadPlanHeader()
    {
        var p = new List<System.Data.SqlClient.SqlParameter>();

        p.Add(DatabaseHelper.Param("@id", _rolloutId));

        DataRow r = DatabaseHelper.ExecuteDataTable(
            @"SELECT *
              FROM RolloutPlans
              WHERE RolloutPlanID=@id",
            p
        ).Rows[0];

        litPlanName.Text = r["PlanName"].ToString();

        litPlanDesc.Text =
            r["Notes"] != DBNull.Value
            ? r["Notes"].ToString()
            : "";
    }

    private void LoadStageDropdowns()
    {
        DataTable stages = DatabaseHelper.ExecuteDataTable(
            @"SELECT 
                RolloutStageID,
                StageName,
                StageColor
              FROM RolloutStages
              ORDER BY StageOrder"
        );

        ddlFilterStage.DataSource = stages;
        ddlFilterStage.DataTextField = "StageName";
        ddlFilterStage.DataValueField = "RolloutStageID";
        ddlFilterStage.DataBind();

        ddlFilterStage.Items.Insert(
            0,
            new ListItem("All Stages", "")
        );

        DataTable bulkStages = DatabaseHelper.ExecuteDataTable(
            @"SELECT
                RolloutStageID,
                StageName
              FROM RolloutStages
              ORDER BY StageOrder"
        );

        ddlBulkStage.DataSource = bulkStages;
        ddlBulkStage.DataTextField = "StageName";
        ddlBulkStage.DataValueField = "RolloutStageID";
        ddlBulkStage.DataBind();
    }

    private void LoadStores()
    {
        string stageFilter =
            ddlFilterStage.SelectedValue;

        string sql = @"
        SELECT
            sr.TrackingID,
            s.StoreCode,
            s.StoreName,
            rs.StageName,
            rs.StageColor,
            sr.ModifiedOn,
            sr.Notes,
            u.FullName AS UpdatedByName
        FROM StoreRolloutTracking sr
        JOIN Stores s
            ON sr.StoreID = s.StoreID
        JOIN RolloutStages rs
            ON sr.CurrentStageID = rs.RolloutStageID
        LEFT JOIN Users u
            ON sr.ModifiedBy = u.UserID
        WHERE sr.RolloutPlanID = @rid";

        if (!string.IsNullOrEmpty(stageFilter))
        {
            sql +=
                " AND sr.CurrentStageID=" +
                stageFilter;
        }

        sql += " ORDER BY s.StoreCode";

        var p = new List<System.Data.SqlClient.SqlParameter>();

        p.Add(DatabaseHelper.Param("@rid", _rolloutId));

        DataTable dt =
            DatabaseHelper.ExecuteDataTable(sql, p);

        rptStores.DataSource = dt;
        rptStores.DataBind();

        // Stage summary
        var p2 = new List<System.Data.SqlClient.SqlParameter>();

        p2.Add(DatabaseHelper.Param("@rid", _rolloutId));

        DataTable summary =
            DatabaseHelper.ExecuteDataTable(
                @"
                SELECT
                    rs.StageName,
                    rs.StageColor,
                    COUNT(sr.TrackingID) AS Count
                FROM RolloutStages rs
                LEFT JOIN StoreRolloutTracking sr
                    ON sr.CurrentStageID = rs.RolloutStageID
                    AND sr.RolloutPlanID = @rid
                GROUP BY
                    rs.RolloutStageID,
                    rs.StageName,
                    rs.StageColor,
                    rs.StageOrder
                ORDER BY rs.StageOrder",
                p2
            );

        rptStageSummary.DataSource = summary;
        rptStageSummary.DataBind();

        // Progress
        var p1 = new List<System.Data.SqlClient.SqlParameter>();

        p1.Add(DatabaseHelper.Param("@rid", _rolloutId));

        int total = Utilities.SafeInt(
            DatabaseHelper.ExecuteScalar(
                @"SELECT COUNT(*)
                  FROM StoreRolloutTracking
                  WHERE RolloutPlanID=@rid",
                p1
            ),
            0
        );

        var p3 = new List<System.Data.SqlClient.SqlParameter>();

        p3.Add(DatabaseHelper.Param("@rid", _rolloutId));

        int live = Utilities.SafeInt(
    DatabaseHelper.ExecuteScalar(
        @"
        SELECT COUNT(*)
        FROM StoreRolloutTracking
        WHERE RolloutPlanID=@rid
        AND CurrentStageID =
        (
            SELECT MAX(RolloutStageID)
            FROM RolloutStages
        )",
        p3
    ),
    0
);

        int pct =
            total > 0
            ? live * 100 / total
            : 0;

        litTotal.Text = total.ToString();
        litLive.Text = live.ToString();
        litPending.Text = (total - live).ToString();
        litProgress.Text = pct + "%";

        mainProgressBar.Style["width"] =
            pct + "%";
    }

    protected void ddlFilterStage_Changed(
        object sender,
        EventArgs e)
    {
        LoadStores();
    }

    protected void btnSearch_Click(
        object sender,
        EventArgs e)
    {
        LoadStores();
    }

    protected void btnBulkUpdate_Click(
        object sender,
        EventArgs e)
    {
        string ids = hdnSelectedIds.Value;

        if (string.IsNullOrEmpty(ids))
            return;

        int newStageId =
            int.Parse(ddlBulkStage.SelectedValue);

        int uid = AuthHelper.GetUserId();

        foreach (string id in ids.Split(','))
        {
            if (string.IsNullOrEmpty(id.Trim()))
                continue;

            int trackingId =
                int.Parse(id.Trim());

            var p1 =
                new List<System.Data.SqlClient.SqlParameter>();

            p1.Add(DatabaseHelper.Param(
                "@sid",
                newStageId));

            p1.Add(DatabaseHelper.Param(
                "@uid",
                uid));

            p1.Add(DatabaseHelper.Param(
                "@tid",
                trackingId));

            DatabaseHelper.ExecuteNonQuery(
                @"
                UPDATE StoreRolloutTracking
                SET
                    CurrentStageID=@sid,
                    ModifiedBy=@uid,
                    ModifiedOn=GETDATE()
                WHERE TrackingID=@tid",
                p1
            );
        }

        AuditHelper.Log(
            uid,
            "BULK_UPDATE",
            "Rollout",
            _rolloutId,
            "",
            "Bulk stage update to " +
            ddlBulkStage.SelectedItem.Text,
            ""
        );

        LoadStores();
    }
}