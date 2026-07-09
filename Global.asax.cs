using System;
using System.Web;
using System.Web.Security;

namespace RetailITPortal
{
    public partial class Global : HttpApplication
    {
        void Application_Start(object sender, EventArgs e)
        {
            // Application startup logic
        }

        void Application_End(object sender, EventArgs e)
        {
        }


        void Application_Error(object sender, EventArgs e)
        {
            Exception ex = Server.GetLastError();

            Response.Clear();
            Response.Write("<h2 style='color:red;'>ERROR:</h2>");

            if (ex != null)
            {
                Response.Write("<b>Message:</b><br/>" + ex.Message + "<br/><br/>");
                Response.Write("<b>StackTrace:</b><br/>" + ex.StackTrace);
            }

            Response.End();
        }

        void Session_Start(object sender, EventArgs e)
        {
        }

        void Session_End(object sender, EventArgs e)
        {
        }

        void Application_BeginRequest(object sender, EventArgs e)
        {
        }

        void Application_AuthenticateRequest(object sender, EventArgs e)
        {
        }
    }
}
