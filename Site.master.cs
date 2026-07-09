using System;
using System.Web.UI;
using RetailITPortal.App_Code;

public partial class SiteMaster : MasterPage
{
    public string CurrentUserName { get; private set; }

    protected void Page_Load(object sender, EventArgs e)
    {
        AuthHelper.RequireAuth(Page);
        CurrentUserName = AuthHelper.GetCurrentFullName(Session);

        if (!IsPostBack)
        {
            // Show admin menu only for Admins
            pnlAdmin.Visible = AuthHelper.IsAdmin(Session);
        }
    }

    protected void btnSignOut_Click(object sender, EventArgs e)
    {
        AuthHelper.SignOut(Session, Response);
    }
}
