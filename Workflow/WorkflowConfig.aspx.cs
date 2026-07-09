using System;
using System.Data;
using System.Web.UI;
using System.Web.UI.WebControls;
using RetailITPortal.App_Code;
using System.Collections.Generic;
using System.Data.SqlClient;

public partial class Workflow_WorkflowConfig : Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
        // FIX 1: Only one role allowed
        AuthHelper.RequireRole(this, "Admin");

        if (!IsPostBack) LoadAllWorkflows();
    }

    private void LoadAllWorkflows()
    {
        LoadStages("CR", gvCR);
        LoadStages("Task", gvTask);
        LoadStages("Meeting", gvMeeting);
        LoadStages("Discussion", gvDiscussion);

        // FIX 2: ExecuteDataTable instead of ExecuteQuery
        DataTable rollout = DatabaseHelper.ExecuteDataTable(
            "SELECT StageName, StageColor, StageOrder, IsFinal FROM RolloutStages ORDER BY StageOrder");

        gvRollout.DataSource = rollout;
        gvRollout.DataBind();

        // FIX 3: Transitions query
        string transSql = @"SELECT fs.StageName AS FromStage, ts.StageName AS ToStage, 
                    wt.TransitionLabel
                    FROM WorkflowTransitions wt
                    JOIN WorkflowStages fs ON wt.FromStageID=fs.StageID
                    JOIN WorkflowStages ts ON wt.ToStageID=ts.StageID
                    ORDER BY fs.StageOrder, ts.StageOrder";

        DataTable trans = DatabaseHelper.ExecuteDataTable(transSql);

        gvCRTransitions.DataSource = trans;
        gvCRTransitions.DataBind();
    }

    private void LoadStages(string workflowType, GridView gv)
    {
        DataTable dt = DatabaseHelper.ExecuteDataTable(
            "SELECT StageID, StageName, StageOrder, IsFinal FROM WorkflowStages ORDER BY StageOrder");

        gv.DataSource = dt;
        gv.DataBind();
    }
}