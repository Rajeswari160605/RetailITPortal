using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using RetailITPortal.App_Code;

public partial class Admin_CreateUser : Page
{
    private int _editId = 0;

    protected void Page_Load(object sender, EventArgs e)
    {
        AuthHelper.RequireRole(this, "Admin");

        _editId = Utilities.SafeInt(
            Request.QueryString["edit"],
            0
        );

        if (!IsPostBack)
        {
            LoadRoles();

            if (_editId > 0)
            {
                litTitle.Text = "Edit User";
                btnSave.Text = "Save Changes";

                passwordDiv.Visible = false;
                confirmDiv.Visible = false;

                LoadForEdit();
            }
        }
    }

    private void LoadRoles()
    {
        DataTable dt = DatabaseHelper.ExecuteDataTable(
            "SELECT RoleID, RoleName FROM Roles ORDER BY RoleName"
        );

        ddlRole.DataSource = dt;
        ddlRole.DataTextField = "RoleName";
        ddlRole.DataValueField = "RoleID";

        ddlRole.DataBind();
    }

    private void LoadForEdit()
    {
        var p = new List<SqlParameter>();

        p.Add(DatabaseHelper.Param("@id", _editId));

        DataRow r = DatabaseHelper.ExecuteDataTable(
            "SELECT * FROM Users WHERE UserID=@id",
            p
        ).Rows[0];

        txtFullName.Text = r["FullName"].ToString();
        txtUsername.Text = r["Username"].ToString();

        txtEmail.Text =
            r["Email"] != DBNull.Value
            ? r["Email"].ToString()
            : "";

        txtMobile.Text =
    r["Phone"] != DBNull.Value
    ? r["Phone"].ToString()
    : "";

        txtDesignation.Text =
            r["Designation"] != DBNull.Value
            ? r["Designation"].ToString()
            : "";

        if (ddlRole.Items.FindByValue(
          r["RoleID"].ToString()) != null)
        {
           ddlRole.SelectedValue =
                r["RoleID"].ToString();
       }

        if (r["WorkLocation"] != DBNull.Value &&
            ddlLocation.Items.FindByText(
                r["WorkLocation"].ToString()) != null)
        {
            ddlLocation.SelectedValue =
                r["WorkLocation"].ToString();
        }
    }

    protected void btnSave_Click(
        object sender,
        EventArgs e)
    {
        if (!Page.IsValid)
            return;

        try
        {
            int uid = AuthHelper.GetUserId();

            if (_editId > 0)
            {
                string sql = @"
UPDATE Users SET
    FullName=@fn,
    Username=@un,
    Email=@em,
    Phone=@phone,
    RoleID=@role,
    Designation=@des,
    WorkLocation=@loc,
    ModifiedOn=GETDATE()
WHERE UserID=@id";

                var p = new List<SqlParameter>();

                p.Add(DatabaseHelper.Param(
                    "@fn",
                    txtFullName.Text.Trim()));

                p.Add(DatabaseHelper.Param(
                    "@un",
                    txtUsername.Text.Trim()));

                p.Add(DatabaseHelper.Param(
                    "@em",
                    txtEmail.Text.Trim()));

                p.Add(DatabaseHelper.Param(
     "@phone",
     txtMobile.Text.Trim()));

                p.Add(DatabaseHelper.Param(
                    "@des",
                    txtDesignation.Text.Trim()));

                p.Add(DatabaseHelper.Param(
                    "@loc",
                    ddlLocation.SelectedValue));

                p.Add(DatabaseHelper.Param(
                    "@id",
                    _editId));
                p.Add(DatabaseHelper.Param(
    "@role",
    int.Parse(ddlRole.SelectedValue)));

                DatabaseHelper.ExecuteNonQuery(
                    sql,
                    p
                );
                // Update UserRoles table
                DatabaseHelper.ExecuteNonQuery(
                    "DELETE FROM UserRoles WHERE UserID=@uid",
                    new List<SqlParameter>
                    {
        DatabaseHelper.Param("@uid", _editId)
                    });

                DatabaseHelper.ExecuteNonQuery(
                    "INSERT INTO UserRoles (UserID, RoleID) VALUES (@uid, @rid)",
                    new List<SqlParameter>
                    {
        DatabaseHelper.Param("@uid", _editId),
        DatabaseHelper.Param("@rid", int.Parse(ddlRole.SelectedValue))
                    });

                AuditHelper.Log(
                    uid,
                    "UPDATE",
                    "User",
                    _editId,
                    null,
                    "Updated user",
                    null
                );
            }
            else
            {
                var pCheck = new List<SqlParameter>();

                pCheck.Add(DatabaseHelper.Param(
                    "@un",
                    txtUsername.Text.Trim()));

                int existing = Utilities.SafeInt(
                    DatabaseHelper.ExecuteScalar(
                        "SELECT COUNT(*) FROM Users WHERE Username=@un",
                        pCheck
                    ).ToString(),
                    0
                );

                if (existing > 0)
                {
                    pnlError.Visible = true;
                    litError.Text =
                        "Username already exists.";

                    return;
                }

                string salt =
                    AuthHelper.GenerateSalt();

                string hash =
                    AuthHelper.HashPassword(
                        txtPassword.Text,
                        salt
                    );

                string sql = @"
INSERT INTO Users
(
    FullName,
    Username,
    Email,
    Phone,
    PasswordHash,
    PasswordSalt,
    RoleID,
    Designation,
    DepartmentID,
    WorkLocation,
    IsActive,
    CreatedOn,
    ModifiedOn
)
VALUES
(
    @fn,
    @un,
    @em,
    @phone,
    @hash,
    @salt,
    @role,
    @des,
    @dept,
    @loc,
    1,
    GETDATE(),
    GETDATE()
);

SELECT SCOPE_IDENTITY();";

                var p = new List<SqlParameter>();

                p.Add(DatabaseHelper.Param(
                    "@fn",
                    txtFullName.Text.Trim()));

                p.Add(DatabaseHelper.Param(
                    "@un",
                    txtUsername.Text.Trim()));

                p.Add(DatabaseHelper.Param(
                    "@em",
                    txtEmail.Text.Trim()));

                p.Add(DatabaseHelper.Param(
                    "@phone",
                    txtMobile.Text.Trim()));
                p.Add(DatabaseHelper.Param(
    "@role",
    int.Parse(ddlRole.SelectedValue)));

                p.Add(DatabaseHelper.Param(
                    "@hash",
                    hash));

                p.Add(DatabaseHelper.Param(
                    "@salt",
                    salt));
               

                p.Add(DatabaseHelper.Param(
                    "@des",
                    txtDesignation.Text.Trim()));

                p.Add(DatabaseHelper.Param(
                    "@loc",
                    ddlLocation.SelectedValue));
                p.Add(DatabaseHelper.Param("@dept", 10));

                int newId =
                    DatabaseHelper.InsertAndGetId(
                        sql,
                        p
                    );
                DatabaseHelper.ExecuteNonQuery(
    "INSERT INTO UserRoles (UserID, RoleID) VALUES (@uid, @rid)",
    new List<SqlParameter>
    {
        DatabaseHelper.Param("@uid", newId),
        DatabaseHelper.Param("@rid", int.Parse(ddlRole.SelectedValue))
    });

                AuditHelper.Log(
                    uid,
                    "CREATE",
                    "User",
                    newId,
                    null,
                    "Created user " +
                    txtUsername.Text.Trim(),
                    null
                );
            }

            Response.Redirect("UserList.aspx");
        }
        catch (Exception ex)
        {
            pnlError.Visible = true;

            litError.Text =
                "Error: " + ex.Message;
        }
    }
}