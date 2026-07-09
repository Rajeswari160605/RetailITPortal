using RetailITPortal.App_Code;
using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;

public partial class Admin_AuditLog : Page
{
    private int _pageSize = 50;

    private int _currentPage
    {
        get { return ViewState["Page"] == null ? 1 : (int)ViewState["Page"]; }
        set { ViewState["Page"] = value; }
    }

    protected void Page_Load(object sender, EventArgs e)
    {
        if (!(AuthHelper.IsInRole(Session, "Admin") || AuthHelper.IsInRole(Session, "AGM")))
        {
            Response.Redirect("~/Login/Login.aspx");
        }

        if (!IsPostBack)
        {
            LoadUsers();
            txtFromDate.Text = DateTime.Now.AddDays(-30).ToString("yyyy-MM-dd");
            txtToDate.Text = DateTime.Now.ToString("yyyy-MM-dd");
            LoadAuditLog();
        }
    }

    private void LoadUsers()
    {
        ddlUser.Items.Clear();

        DataTable dt = DatabaseHelper.ExecuteDataTable(
            "SELECT UserID, FullName FROM Users WHERE IsActive = 1"
        );

        foreach (DataRow row in dt.Rows)
        {
            ddlUser.Items.Add(new System.Web.UI.WebControls.ListItem(
                row["FullName"].ToString(),
                row["UserID"].ToString()
            ));
        }
    }

    private void LoadAuditLog()
    {
        string where = "WHERE 1=1";

        if (!string.IsNullOrEmpty(ddlUser.SelectedValue))
        {
            where += " AND al.UserID=@UID";
        }

        if (!string.IsNullOrEmpty(ddlEntityType.SelectedValue))
        {
            where += " AND al.EntityType=@ET";
        }

        if (!string.IsNullOrEmpty(txtFromDate.Text))
        {
            where += " AND al.ActionOn >= @From";
        }

        if (!string.IsNullOrEmpty(txtToDate.Text))
        {
            where += " AND al.ActionOn < DATEADD(day,1,@To)";
        }

        if (!string.IsNullOrEmpty(txtSearch.Text))
        {
            where += " AND (al.Action LIKE @S OR al.EntityType LIKE @S)";
        }

        // COUNT PARAMETERS
        var countParams = new List<SqlParameter>();

        if (!string.IsNullOrEmpty(ddlUser.SelectedValue))
            countParams.Add(DatabaseHelper.Param("@UID", int.Parse(ddlUser.SelectedValue)));

        if (!string.IsNullOrEmpty(ddlEntityType.SelectedValue))
            countParams.Add(DatabaseHelper.Param("@ET", ddlEntityType.SelectedValue));

        if (!string.IsNullOrEmpty(txtFromDate.Text))
            countParams.Add(DatabaseHelper.Param("@From", DateTime.Parse(txtFromDate.Text)));

        if (!string.IsNullOrEmpty(txtToDate.Text))
            countParams.Add(DatabaseHelper.Param("@To", DateTime.Parse(txtToDate.Text)));

        if (!string.IsNullOrEmpty(txtSearch.Text))
            countParams.Add(DatabaseHelper.Param("@S", "%" + txtSearch.Text.Trim() + "%"));

        // COUNT QUERY
        string countSql = "SELECT COUNT(*) FROM AuditLog al " + where;

        int total = Convert.ToInt32(
            DatabaseHelper.ExecuteScalar(countSql, countParams)
        );

        int totalPages = (int)Math.Ceiling((double)total / _pageSize);
        int offset = (_currentPage - 1) * _pageSize;

        lblCount.Text = "Showing " + (offset + 1).ToString() + "-" +
                        Math.Min(offset + _pageSize, total).ToString() +
                        " of " + total.ToString() + " records";

        lblPage.Text = "Page " + _currentPage.ToString() +
                       " of " + Math.Max(1, totalPages).ToString();

        btnPrev.Enabled = _currentPage > 1;
        btnNext.Enabled = _currentPage < totalPages;

        // DATA PARAMETERS
        var dataParams = new List<SqlParameter>();

        if (!string.IsNullOrEmpty(ddlUser.SelectedValue))
            dataParams.Add(DatabaseHelper.Param("@UID", int.Parse(ddlUser.SelectedValue)));

        if (!string.IsNullOrEmpty(ddlEntityType.SelectedValue))
            dataParams.Add(DatabaseHelper.Param("@ET", ddlEntityType.SelectedValue));

        if (!string.IsNullOrEmpty(txtFromDate.Text))
            dataParams.Add(DatabaseHelper.Param("@From", DateTime.Parse(txtFromDate.Text)));

        if (!string.IsNullOrEmpty(txtToDate.Text))
            dataParams.Add(DatabaseHelper.Param("@To", DateTime.Parse(txtToDate.Text)));

        if (!string.IsNullOrEmpty(txtSearch.Text))
            dataParams.Add(DatabaseHelper.Param("@S", "%" + txtSearch.Text.Trim() + "%"));

        // MAIN QUERY
        string sql =
            "SELECT al.ActionOn, u.FullName, al.Action, al.EntityType, " +
            "al.EntityID, al.IPAddress, al.NewValue " +
            "FROM AuditLog al " +
            "LEFT JOIN Users u ON al.UserID = u.UserID " +
            where + " " +
            "ORDER BY al.ActionOn DESC " +
            "OFFSET " + offset.ToString() +
            " ROWS FETCH NEXT " + _pageSize.ToString() + " ROWS ONLY";

        DataTable dt = DatabaseHelper.ExecuteDataTable(sql, dataParams);

        gvAudit.DataSource = dt;
        gvAudit.DataBind();
    }

    protected void btnFilter_Click(object sender, EventArgs e)
    {
        _currentPage = 1;
        LoadAuditLog();
    }

    protected void btnPrev_Click(object sender, EventArgs e)
    {
        if (_currentPage > 1)
        {
            _currentPage--;
            LoadAuditLog();
        }
    }

    protected void btnNext_Click(object sender, EventArgs e)
    {
        _currentPage++;
        LoadAuditLog();
    }
}