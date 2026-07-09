using System;
using System.Web.Security;
using RetailITPortal.App_Code;

public partial class Login_Login : System.Web.UI.Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
        if (Session[AuthHelper.SESSION_USER_ID] != null)
            Response.Redirect("~/Dashboard/Dashboard.aspx");
    }

    protected void btnLogin_Click(object sender, EventArgs e)
    {
        if (!Page.IsValid) return;

        string username = txtUsername.Text.Trim();
        string password = txtPassword.Text.Trim();
        int userId;
        string error;

        if (AuthHelper.ValidateLogin(username, password, out userId, out error))
        {
            FormsAuthentication.SetAuthCookie(username, false);
            AuthHelper.SetUserSession(Session, userId);

            string returnUrl = Request.QueryString["ReturnUrl"];
            if (!string.IsNullOrEmpty(returnUrl))
                Response.Redirect(returnUrl);
            else
                Response.Redirect("~/Dashboard/Dashboard.aspx");
        }
        else
        {
            pnlError.Visible = true;
            lblError.Text    = error;
        }
    }
}
