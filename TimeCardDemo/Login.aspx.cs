using System;
using System.Reflection;
using System.Web;
using System.Web.Security;
using System.Web.UI;
using TimeCardDemo.dao;
using TimeCardDemo.vo;

namespace TimeCardDemo
{
    public partial class Login : System.Web.UI.Page
    {
        private log4net.ILog log = log4net.LogManager.GetLogger(System.Reflection.MethodBase.GetCurrentMethod().DeclaringType);
        LoginDao loginDao = new LoginDao();
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!Page.IsPostBack)
            {
                if (Session["logFlag"] != null)
                {
                    bool logFlag = Convert.ToBoolean(Session["logFlag"]);
                    if (logFlag)
                    {
                        Response.Redirect("~/web/Default.aspx");
                    }
                    if (Request["loginerror"] != null)
                    {
                        Page.ClientScript.RegisterClientScriptBlock(this.GetType(), "loginerror", "alert('" + HttpUtility.UrlDecode(Request["loginerror"].ToString()) + "')", true);
                    }
                }
            }
        }
        protected void login_Click(object sender, EventArgs e)
        {
            try
            {
                if (ValidateUser(userId.Value, password.Value))
                {
                    FormsAuthentication.RedirectFromLoginPage(userId.Value, false);
                }
                else
                {
                    String loginError = HttpUtility.UrlEncode("UserID and Password is incorrect, Please retry!");
                    Response.Redirect("login.aspx?loginerror=" + loginError, true);
                }
            }
            catch (Exception ex)
            {
                String Info = String.Concat("error：", MethodBase.GetCurrentMethod().DeclaringType.Name, "-", MethodBase.GetCurrentMethod().Name, "-", ex.Message);
                if (log.IsErrorEnabled) log.Error(Info, ex);
                Page.ClientScript.RegisterClientScriptBlock(this.GetType(), "loginerror", "alert('" + ex.Message + "')", true);
            }
        }
        private bool ValidateUser(string userName, string passWord)
        {
            bool val = false;
            LoginVo checkVo = new LoginVo();
            checkVo = loginDao.CheckUserLogin(userName, passWord);
            if (checkVo.IsLoginOk)
            {
                Session["logFlag"] = true;
                Session["userid"] = checkVo.UserId;
                Session["username"] = checkVo.UserName;
                Session["employeeId"] = checkVo.EmployeeID;
                Session["browser"] = browser.Value;
                val = true;
            }
            else
            {
                Session["logFlag"] = false;
                val = false;
            }
            return val;
        }
    }
}