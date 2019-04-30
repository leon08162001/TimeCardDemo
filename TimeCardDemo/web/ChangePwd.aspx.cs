using System;

namespace TimeCardDemo.web
{
    public partial class ChangePwd : System.Web.UI.Page
    {
        private string loginUserId;
        protected void Page_Load(object sender, EventArgs e)
        {
            loginUserId = Session["userid"] == null ? "" : Session["userid"].ToString();
            userId.Value = loginUserId;
            oldPassword.Value = "";
            newPassword.Value = "";
            checkPassword.Value = "";
        }
    }
}