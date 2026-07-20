using RetailITPortal.App_Code;
using System;
using System.Collections.Generic;
using System.Data;
using System.Web.UI;
using System.Web.UI.WebControls;
public partial class Discussions_DiscussionList : Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
        AuthHelper.RequireAuth(this);
        if (!IsPostBack) { LoadDropdowns(); LoadDiscussions(); }
    }

    private void LoadDropdowns()
    {
        DataTable stages = DatabaseHelper.ExecuteDataTable(
            "SELECT StageID, StageName FROM WorkflowStages  WHERE WorkflowTypeID = 4 ORDER BY StageOrder");
        ddlStage.DataSource = stages; ddlStage.DataTextField = "StageName"; ddlStage.DataValueField = "StageID";
        ddlStage.DataBind(); ddlStage.Items.Insert(0, new ListItem("All Stages",""));
      

        // ADD THIS
        foreach (ListItem item in ddlStage.Items)
        {
            System.Diagnostics.Debug.WriteLine(item.Text + " = " + item.Value);
        }


        DataTable depts = DatabaseHelper.ExecuteDataTable(
    @"SELECT DISTINCT DepartmentName
      FROM Departments
      ORDER BY DepartmentName");

        ddlDept.DataSource = depts;

        ddlDept.DataTextField = "DepartmentName";

        ddlDept.DataValueField = "DepartmentName";

        ddlDept.DataBind();

        ddlDept.Items.Insert(0,
            new ListItem("All Depts", ""));


    }

    private void LoadDiscussions()
    {
        int userId = AuthHelper.GetCurrentUserId(Session);
        bool isAdmin = userId == 1;
        string sql = @"SELECT 
        d.DiscussionID, 
        d.DiscNumber,
        d.DiscTitle AS Title, 
        d.Description, 
        d.Category,
        d.CreatedOn,
        ws.StageName, 
        ws.StageColor, 
        u.FullName AS CreatedByName,
        (
    SELECT COUNT(*)
    FROM DiscussionReplies dr
    WHERE dr.DiscussionID = d.DiscussionID
    AND dr.IsActive = 1
) AS ReplyCount
        FROM Discussions d
        LEFT JOIN WorkflowStages ws ON d.CurrentStageID = ws.StageID
        LEFT JOIN Users u ON d.CreatedBy = u.UserID
        WHERE 1=1 ";

        if (!isAdmin)
        {
            sql += @"
    AND
    (
        d.CreatedBy = " + userId + @"

        OR

        EXISTS
        (
            SELECT 1
            FROM DiscussionParticipants dp
            WHERE dp.DiscussionID = d.DiscussionID
            AND dp.UserID = " + userId + @"
        )

        OR

        EXISTS
        (
            SELECT 1
            FROM DiscussionReplies dr
            WHERE dr.DiscussionID = d.DiscussionID
            AND dr.RepliedByID = " + userId + @"
        )
    )";
        }

        var p = new List<System.Data.SqlClient.SqlParameter>();

        // ✅ Stage filter
        if (!string.IsNullOrEmpty(ddlStage.SelectedValue))
        {
            sql += " AND d.CurrentStageID = @stage";
            p.Add(DatabaseHelper.Param("@stage", ddlStage.SelectedValue));
        }

        // ❌ Department removed (not in your table)

        // ✅ Category filter (instead of Priority)
        if (!string.IsNullOrEmpty(ddlPriority.SelectedValue))
        {
            sql += " AND d.Category = @cat";
            p.Add(DatabaseHelper.Param("@cat", ddlPriority.SelectedValue));
        }

        // ✅ Search (DiscTitle instead of Title)
        if (!string.IsNullOrEmpty(txtSearch.Text.Trim()))
        {
            sql += " AND d.DiscTitle LIKE @search";
            p.Add(DatabaseHelper.Param("@search", "%" + txtSearch.Text.Trim() + "%"));
        }

        // ✅ Correct column name
        sql += " ORDER BY d.CreatedOn DESC";

        // ADD THIS
        System.Diagnostics.Debug.WriteLine("========== SQL ==========");
        System.Diagnostics.Debug.WriteLine(sql);

        foreach (var param in p)
        {
            System.Diagnostics.Debug.WriteLine(param.ParameterName + " = " + param.Value);
        }

        DataTable dt = DatabaseHelper.ExecuteDataTable(sql, p);

        rptDiscussions.DataSource = dt;
        rptDiscussions.DataBind();

        lblCount.Text = dt.Rows.Count + " discussion(s)";
    }


    protected void btnFilter_Click(object sender, EventArgs e) { LoadDiscussions(); }
    protected void btnReset_Click(object sender, EventArgs e)
    {
        ddlStage.SelectedIndex = 0; ddlDept.SelectedIndex = 0; ddlPriority.SelectedIndex = 0; txtSearch.Text = "";
        LoadDiscussions();
    }
}
