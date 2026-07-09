using RetailITPortal.App_Code;
using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;

public partial class Rollout_RolloutDetail : Page
{
    private int _srid;

    protected void Page_Load(object sender, EventArgs e)
    {
        AuthHelper.RequireAuth(this);

        _srid = Utilities.SafeInt(
            Request.QueryString["srid"],
            0
        );

        if (_srid == 0)
            Response.Redirect("RolloutPlans.aspx");

        if (!IsPostBack)
            LoadDetail();
    }

    private void LoadDetail()
    {
        var p0 = new List<SqlParameter>();

        p0.Add(
            DatabaseHelper.Param("@id", _srid)
        );

        DataRow r =
            DatabaseHelper.ExecuteDataTable(@"

            SELECT 
                sr.*,
                s.StoreCode,
                s.StoreName,
                rs.StageName,
                rs.StageColor,
                rp.PlanName

            FROM StoreRolloutTracking sr

            JOIN Stores s
                ON sr.StoreID = s.StoreID

            JOIN RolloutStages rs
                ON sr.CurrentStageID =
                   rs.RolloutStageID

            JOIN RolloutPlans rp
                ON sr.RolloutPlanID =
                   rp.RolloutPlanID

            WHERE sr.TrackingID = @id

            ", p0).Rows[0];

        litStoreName.Text =
            r["StoreName"].ToString();

        litPlanName.Text =
            r["PlanName"].ToString();

        litCode.Text =
            r["StoreCode"].ToString();

        litCity.Text = "-";

        litState.Text = "-";

        litZone.Text = "-";

        litStageBadge.Text =
            "<span class='badge bg-secondary'>" +
            r["StageName"] +
            "</span>";

        txtNotes.Text =
            r["Notes"] != DBNull.Value
            ? r["Notes"].ToString()
            : "";

        lnkBack.NavigateUrl =
            "StoreWiseStatus.aspx?rid=" +
            r["RolloutPlanID"];

        // NEXT STAGES

        var p1 = new List<SqlParameter>();

        p1.Add(
            DatabaseHelper.Param(
                "@sid",
                (int)r["CurrentStageID"]
            )
        );

        DataTable nextStages =
            DatabaseHelper.ExecuteDataTable(@"

            SELECT
                RolloutStageID,
                StageName,
                StageColor

            FROM RolloutStages

            WHERE RolloutStageID > @sid

            ORDER BY StageOrder

            ", p1);

        rptNextStages.DataSource =
            nextStages;

        rptNextStages.DataBind();

        // ALL STAGES

        DataTable allStages =
            DatabaseHelper.ExecuteDataTable(@"

            SELECT
                RolloutStageID,
                StageName,
                StageColor

            FROM RolloutStages

            ORDER BY StageOrder

            ");

        rptAllStages.DataSource =
            allStages;

        rptAllStages.DataBind();

        // HISTORY

        var p3 = new List<SqlParameter>();

        p3.Add(
            DatabaseHelper.Param("@id", _srid)
        );

        DataTable hist =
     DatabaseHelper.ExecuteDataTable(@"

    SELECT
        rs.StageName,
        rs.StageColor,
        srh.ChangedBy,
        srh.ChangedOn AS ChangedDate

    FROM StoreRolloutHistory srh

LEFT JOIN RolloutStages rs
    ON srh.ToStageID =
       rs.RolloutStageID

    WHERE srh.TrackingID = @id

    ORDER BY srh.ChangedOn DESC

    ", p3);

        rptHistory.DataSource =
            hist;

        rptHistory.DataBind();
    }

    protected void rptNextStages_ItemCommand(
        object source,
        RepeaterCommandEventArgs e
    )
    {
        if (e.CommandName == "MoveStage")
        {
            int newStage =
                int.Parse(
                    e.CommandArgument.ToString()
                );

            int uid =
                AuthHelper.GetUserId();

            WorkflowHelper.MoveStoreRolloutStage(
                _srid,
                newStage,
                uid,
                ""
            );

            LoadDetail();
        }
    }

    protected void btnSaveNotes_Click(
        object sender,
        EventArgs e
    )
    {
        int uid = AuthHelper.GetUserId();

        var p4 = new List<SqlParameter>();

        p4.Add(
            DatabaseHelper.Param(
                "@notes",
                txtNotes.Text.Trim()
            )
        );

        p4.Add(
            DatabaseHelper.Param(
                "@uid",
                uid
            )
        );

        p4.Add(
            DatabaseHelper.Param(
                "@id",
                _srid
            )
        );

        DatabaseHelper.ExecuteNonQuery(@"

            UPDATE StoreRolloutTracking

            SET
                Notes = @notes,
                ModifiedBy = @uid,
                ModifiedOn = GETDATE()

            WHERE TrackingID = @id

            ", p4);
    }
}