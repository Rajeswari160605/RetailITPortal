using System;
using System.Web.UI;
using RetailITPortal.App_Code;


public partial class Admin_ChangePassword : Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
        AuthHelper.RequireAuth(this);
    }

    protected void btnChange_Click(object sender, EventArgs e)
    {
        if (!Page.IsValid) return;

        string newPwd = txtNewPassword.Text;
        if (newPwd.Length < 8)
        {
            ShowMessage("Password must be at least 8 characters.", "danger");
            return;
        }

        int userID = Convert.ToInt32(Session["UserID"]);
        string error;

        bool ok = AuthHelper.ChangePassword(
            userID,
            txtCurrentPassword.Text,
            txtNewPassword.Text,
            out error);

        if (ok)
        {
            AuditHelper.Log(
                userID,
                "PASSWORD_CHANGE",
                "USER",
                userID,
                "",
                "",
                Request.UserHostAddress); ShowMessage("Password changed successfully!", "success");
            txtCurrentPassword.Text = "";
            txtNewPassword.Text = "";
            txtConfirmPassword.Text = "";
        }
        else
        {
            ShowMessage("Current password is incorrect.", "danger");
        }
    }

    private void ShowMessage(string msg, string type)
    {
        lblMessage.Text = msg;
        lblMessage.CssClass = "alert alert-" + type + " d-block mb-3";
        lblMessage.Visible = true;
    }
}
