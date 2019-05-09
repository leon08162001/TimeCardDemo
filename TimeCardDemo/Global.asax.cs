using Newtonsoft.Json.Linq;
using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Web;
using System.Web.Optimization;
using System.Web.Routing;
using System.Web.Security;
using System.Web.SessionState;

namespace TimeCardDemo
{
    public class Global : HttpApplication
    {
        void Application_Start(object sender, EventArgs e)
        {
            // 應用程式啟動時執行的程式碼
            RouteConfig.RegisterRoutes(RouteTable.Routes);
            BundleConfig.RegisterBundles(BundleTable.Bundles);
            #region system log init
            log4net.Config.XmlConfigurator.Configure(new System.IO.FileInfo(AppDomain.CurrentDomain.BaseDirectory + @"\log4net.config"));
            #endregion
        }
        void Application_AcquireRequestState(object sender, EventArgs e)
        {
            var url = HttpContext.Current.Request.Url.OriginalString;
            var extension = Path.GetExtension(url);
            if (Path.GetExtension(extension).IndexOf(".ashx") != -1 && HttpContext.Current.Session.Contents.Count == 0 
                || url.IndexOf("returnurl", StringComparison.InvariantCultureIgnoreCase) != -1 && url.IndexOf(".ashx", StringComparison.InvariantCultureIgnoreCase) != -1)
            {
                HttpContext.Current.Response.StatusCode = 440;
                HttpContext.Current.Response.TrySkipIisCustomErrors = true;
                HttpContext.Current.Response.Write(new JObject(new JProperty("sessionExpired")).ToString());
                HttpContext.Current.Response.End();
            }
        }
        void Session_Start(object sender, EventArgs e)
        {
            if (HttpContext.Current.Request.IsAuthenticated)
            {
                //old authentication, kill it
                FormsAuthentication.SignOut();
                //or use Response.Redirect to go to a different page
                FormsAuthentication.RedirectToLoginPage("Session=Expired");
                HttpContext.Current.Response.End();
            }
        }
    }
}