using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using RetailITPortal.App_Code;

public partial class Projects_ChangeRequestList : Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
        AuthHelper.RequireAuth(this);
        if (!IsPostBack) { LoadFilters(); LoadGrid(); }
    }

    private void LoadFilters()
    {
        // Stage dropdown
        ddlStage.Items.Add(new System.Web.UI.WebControls.ListItem("All Stages", ""));
        var stages = WorkflowHelper.GetStages("CR");
        foreach (DataRow row in stages.Rows)
            ddlStage.Items.Add(new System.Web.UI.WebControls.ListItem(row["StageName"].ToString(), row["StageID"].ToString()));

        // Assignee dropdown
        ddlAssignee.Items.Add(new System.Web.UI.WebControls.ListItem("All Assignees", ""));
        var devs = DatabaseHelper.ExecuteDataTable(@"
            SELECT DISTINCT u.UserID, u.FullName FROM Users u
            JOIN UserRoles ur ON u.UserID=ur.UserID
            JOIN Roles r ON ur.RoleID=r.RoleID
            WHERE r.RoleName IN ('Developer','Project Manager','Admin') AND u.IsActive=1
            ORDER BY u.FullName");
        foreach (DataRow row in devs.Rows)
            ddlAssignee.Items.Add(new System.Web.UI.WebControls.ListItem(row["FullName"].ToString(), row["UserID"].ToString()));
    }

    private void LoadGrid()
    {
        var sql = BuildQuery();
        var dt  = DatabaseHelper.ExecuteDataTable(sql.Item1, sql.Item2);
        lblCount.Text = "Change Requests (" + dt.Rows.Count.ToString() + ")";
        gvCR.DataSource = dt;
        gvCR.DataBind();
    }

    private Tuple<string, List<SqlParameter>> BuildQuery()
    {
        var p = new List<SqlParameter>();

        var where =
            new System.Text.StringBuilder(
                "WHERE cr.IsActive=1 ");

        if (!string.IsNullOrEmpty(ddlStage.SelectedValue))
        {
            where.Append(
                "AND cr.CurrentStageID=@stg ");

            p.Add(
                DatabaseHelper.Param(
                    "@stg",
                    ddlStage.SelectedValue));
        }

        if (!string.IsNullOrEmpty(ddlPriority.SelectedValue))
        {
            where.Append(
                "AND cr.Priority=@pri ");

            p.Add(
                DatabaseHelper.Param(
                    "@pri",
                    ddlPriority.SelectedValue));
        }

        if (!string.IsNullOrEmpty(ddlAppType.SelectedValue))
        {
            where.Append(
                "AND cr.ApplicationType=@at ");

            p.Add(
                DatabaseHelper.Param(
                    "@at",
                    ddlAppType.SelectedValue));
        }

        if (!string.IsNullOrEmpty(ddlAssignee.SelectedValue))
        {
            where.Append(
                "AND cr.AssignedTo=@ass ");

            p.Add(
                DatabaseHelper.Param(
                    "@ass",
                    ddlAssignee.SelectedValue));
        }

        // Non-admin restriction

        if (!AuthHelper.IsProjectManager(Session))
        {
            where.Append(
                "AND cr.AssignedTo=@me ");

            p.Add(
                DatabaseHelper.Param(
                    "@me",
                    AuthHelper.GetCurrentUserId(Session)));
        }

        var sql = @"

SELECT
    cr.CRID,
    cr.CRNumber,
    cr.CRTitle,
    cr.Priority,
    cr.ApplicationName,
    cr.ApplicationType,
    cr.PlannedDelivery,
    cr.CreatedOn,

    ws.StageName,
    ws.StageColor,
    ws.IsFinal AS StageFinal,

    ua.FullName AS AssigneeName,
    ur.FullName AS RequesterName

FROM ChangeRequests cr

JOIN WorkflowStages ws
    ON cr.CurrentStageID = ws.StageID

LEFT JOIN Users ua
    ON cr.AssignedTo = ua.UserID

LEFT JOIN Users ur
    ON cr.RequestedBy = ur.UserID

" + where.ToString() + @"

ORDER BY cr.CreatedOn DESC";

        return Tuple.Create(sql, p);
    }
    protected void Filter_Changed(object sender, EventArgs e)
    {
        LoadGrid();
    }
    protected void btnReset_Click(object sender, EventArgs e)
    {
        ddlStage.SelectedIndex = 0;
        ddlPriority.SelectedIndex = 0;
        ddlAppType.SelectedIndex = 0;
        ddlAssignee.SelectedIndex = 0;
        LoadGrid();
    }

    protected string GetInitials(string name)
    {
        if (string.IsNullOrEmpty(name)) return "?";
        var parts = name.Split(' ');

        if (parts.Length > 1)
        {
            return (parts[0][0].ToString() + parts[parts.Length - 1][0].ToString()).ToUpper();
        }
        else
        {
            return name.Substring(0, Math.Min(2, name.Length)).ToUpper();
        }
    }

    protected bool IsOverdue(object due, object isFinal)
    {
        if (Convert.ToBoolean(isFinal)) return false;
        if (due == DBNull.Value || due == null) return false;
        return Convert.ToDateTime(due).Date < DateTime.Today;
    }
}
