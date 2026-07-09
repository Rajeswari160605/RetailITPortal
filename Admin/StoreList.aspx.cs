using System;
using System.Collections.Generic;
using System.Data;
using System.Web.UI;
using System.Web.UI.WebControls;
using RetailITPortal.App_Code;
using System.Data.SqlClient;

public partial class Admin_StoreList : Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
        AuthHelper.RequireRole(this, "Admin");
        if (!IsPostBack)
        {
            LoadFilters();
            LoadStores();
        }
    }

    private void LoadFilters()
    {
        // Zone
        DataTable zones = DatabaseHelper.ExecuteDataTable(
            "SELECT DISTINCT StoreZone FROM Stores WHERE StoreZone IS NOT NULL AND StoreZone <> '' ORDER BY StoreZone");

        ddlZone.Items.Clear();
        ddlZone.Items.Add(new ListItem("--All--", ""));
        foreach (DataRow r in zones.Rows)
            ddlZone.Items.Add(new ListItem(r["StoreZone"].ToString(), r["StoreZone"].ToString()));

        // State
        DataTable states = DatabaseHelper.ExecuteDataTable(
            "SELECT DISTINCT StoreState FROM Stores WHERE StoreState IS NOT NULL AND StoreState <> '' ORDER BY StoreState");

        ddlState.Items.Clear();
        ddlState.Items.Add(new ListItem("--All--", ""));
        foreach (DataRow r in states.Rows)
            ddlState.Items.Add(new ListItem(r["StoreState"].ToString(), r["StoreState"].ToString()));
    }

    private void LoadStores()
    {
        string sql = @"SELECT StoreID, StoreCode, StoreName, 
                              StoreCity, StoreState, StoreZone, StoreRegion, IsActive 
                       FROM Stores WHERE 1=1";

        var parameters = new List<SqlParameter>();

        if (!string.IsNullOrEmpty(txtSearch.Text))
        {
            sql += " AND (StoreCode LIKE @S OR StoreName LIKE @S)";
            parameters.Add(DatabaseHelper.Param("@S", "%" + txtSearch.Text.Trim() + "%"));
        }

        if (!string.IsNullOrEmpty(ddlZone.SelectedValue))
        {
            sql += " AND StoreZone=@Z";
            parameters.Add(DatabaseHelper.Param("@Z", ddlZone.SelectedValue));
        }

        if (!string.IsNullOrEmpty(ddlState.SelectedValue))
        {
            sql += " AND StoreState=@ST";
            parameters.Add(DatabaseHelper.Param("@ST", ddlState.SelectedValue));
        }

        if (!string.IsNullOrEmpty(ddlStatus.SelectedValue))
        {
            sql += " AND IsActive=@A";
            parameters.Add(DatabaseHelper.Param("@A", ddlStatus.SelectedValue));
        }

        sql += " ORDER BY StoreCode";

        DataTable dt = DatabaseHelper.ExecuteDataTable(sql, parameters);

        lblCount.Text = dt.Rows.Count + " stores";
        gvStores.DataSource = dt;
        gvStores.DataBind();
    }

    protected void btnFilter_Click(object sender, EventArgs e)
    {
        LoadStores();
    }

    protected void gvStores_RowCommand(object sender, GridViewCommandEventArgs e)
    {
        int storeID = Convert.ToInt32(e.CommandArgument);

        if (e.CommandName == "Toggle")
        {
            string sql = "UPDATE Stores SET IsActive = CASE WHEN IsActive=1 THEN 0 ELSE 1 END WHERE StoreID=@ID";

            DatabaseHelper.ExecuteNonQuery(
                sql,
                new List<SqlParameter>
                {
                    DatabaseHelper.Param("@ID", storeID)
                });

            int uid = AuthHelper.GetUserId();

            AuditHelper.Log(
                uid,
                "TOGGLE_STORE",
                "Store",
                storeID,
                "",
                "Toggled",
                "Status changed"
            );

            LoadStores();
        }
        else if (e.CommandName == "Edit")
        {
            DataTable dt = DatabaseHelper.ExecuteDataTable(
                "SELECT * FROM Stores WHERE StoreID=@ID",
                new List<SqlParameter>
                {
                    DatabaseHelper.Param("@ID", storeID)
                });

            if (dt.Rows.Count > 0)
            {
                DataRow row = dt.Rows[0];

                hfStoreID.Value = storeID.ToString();
                txtStoreCode.Text = row["StoreCode"].ToString();
                txtStoreName.Text = row["StoreName"].ToString();
                txtCity.Text = row["StoreCity"].ToString();
                txtState.Text = row["StoreState"].ToString();
                txtZone.Text = row["StoreZone"].ToString();
                txtRegion.Text = row["StoreRegion"] == DBNull.Value ? "" : row["StoreRegion"].ToString();

                ShowMessage("Edit data loaded successfully.", "success");
            }
        }
    }

    protected void btnSaveStore_Click(object sender, EventArgs e)
    {
        if (string.IsNullOrEmpty(txtStoreCode.Text) || string.IsNullOrEmpty(txtStoreName.Text))
        {
            ShowMessage("Store code and name are required.", "danger");
            return;
        }

        int storeID = int.Parse(hfStoreID.Value);

        try
        {
            if (storeID == 0)
            {
                string sql = @"INSERT INTO Stores 
                               (StoreCode, StoreName, StoreCity, StoreState, StoreZone, StoreRegion, IsActive)
                               VALUES (@Code, @Name, @City, @State, @Zone, @Region, 1)";

                DatabaseHelper.ExecuteNonQuery(sql, BuildParams());

                int uid = AuthHelper.GetUserId();

                AuditHelper.Log(
                    uid,
                    "CREATE_STORE",
                    "Store",
                    0,
                    "",
                    txtStoreCode.Text,
                    "Store created"
                );

                ShowMessage("Store added successfully.", "success");
            }
            else
            {
                string sql = @"UPDATE Stores SET 
                               StoreCode=@Code, StoreName=@Name, 
                               StoreCity=@City, StoreState=@State, 
                               StoreZone=@Zone, StoreRegion=@Region 
                               WHERE StoreID=@ID";

                var p = BuildParams();
                p.Add(DatabaseHelper.Param("@ID", storeID));

                DatabaseHelper.ExecuteNonQuery(sql, p);

                int uid = AuthHelper.GetUserId();

                AuditHelper.Log(
                    uid,
                    "UPDATE_STORE",
                    "Store",
                    storeID,
                    "",
                    txtStoreCode.Text,
                    "Store updated"
                );

                ShowMessage("Store updated successfully.", "success");
            }

            LoadStores();
        }
        catch (Exception ex)
        {
            ShowMessage("Error: " + ex.Message, "danger");
        }
    }

    private List<SqlParameter> BuildParams()
    {
        return new List<SqlParameter>
        {
            DatabaseHelper.Param("@Code", txtStoreCode.Text.Trim()),
            DatabaseHelper.Param("@Name", txtStoreName.Text.Trim()),
            DatabaseHelper.Param("@City", txtCity.Text.Trim()),
            DatabaseHelper.Param("@State", txtState.Text.Trim()),
            DatabaseHelper.Param("@Zone", txtZone.Text.Trim()),
            DatabaseHelper.Param("@Region", txtRegion.Text.Trim())
        };
    }

    private void ShowMessage(string msg, string type)
    {
        lblMessage.Text = msg;
        lblMessage.CssClass = "alert alert-" + type + " d-block mb-3";
        lblMessage.Visible = true;
    }
}