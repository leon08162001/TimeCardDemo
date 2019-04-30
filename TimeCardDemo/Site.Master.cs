using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using TimeCardDemo.dao;
using TimeCardDemo.vo;

namespace TimeCardDemo
{
    public partial class Site : System.Web.UI.MasterPage
    {
        private string loginUserId;
        MenuDao dao = new MenuDao();
        protected void Page_Load(object sender, EventArgs e)
        {
            List<MenuVo> menuList = new List<MenuVo>();
            loginUserId = Session["userid"] == null ? "" : Session["userid"].ToString();
            menuList = dao.GetMenuList(loginUserId);
            Session["menuList"] = menuList;
            Menu.Controls.Add(new LiteralControl(GetMenuHtml()));
            //string currentPage = System.IO.Path.GetFileName(Request.Url.AbsolutePath);
        }
        protected List<MenuVo> GetQueryCalendarList()
        {
            return Session["menuList"] as List<MenuVo>;
        }
        protected String GetMenuHtml()
        {
            StringBuilder HtmlBuilder = new StringBuilder("");
            String currentPage = System.IO.Path.GetFileName(Request.Url.AbsolutePath);
            if (!currentPage.ToUpper().Equals("LOGIN"))
            {
                if (this.GetQueryCalendarList() != null && this.GetQueryCalendarList().Count > 0)
                {
                    List<MenuVo> menuList = this.GetQueryCalendarList();
                    HtmlBuilder.Append("<div id='cssFlyoutmenu'>");
                    HtmlBuilder.Append("<ul>");
                    for (int i = 0; i < menuList.Count; i++)
                    {
                        MenuVo vo = new MenuVo();
                        vo = (MenuVo)menuList[i];
                        String MenuName = vo.MenuName;
                        String MenuId = vo.FunctionId;
                        String MenuPath = vo.FunctionPath;
                        String MenuDetalName = vo.FunctionName;
                        if (MenuId != null)
                        {
                            HtmlBuilder.Append("<li>");
                            HtmlBuilder.Append("<a onclick='changeAction(\"" + MenuPath + "\")' style='cursor: pointer'><span>" + MenuName + "</span></a>");
                            HtmlBuilder.Append("</li>");
                        }
                        else
                        {
                            List<MenuVo> functionList = new List<MenuVo>();
                            functionList = vo.FunctionList;
                            if (functionList.Count > 0)
                            {
                                HtmlBuilder.Append("<li class='has -sub'>");
                                HtmlBuilder.Append("<a><span>" + MenuName + "</span></a>");
                                HtmlBuilder.Append("<ul>");
                                for (int x = 0; x < functionList.Count; x++)
                                {
                                    MenuVo functionVo = new MenuVo();
                                    functionVo = (MenuVo)functionList[x];
                                    String functuinName = functionVo.FunctionName;
                                    String functuinId = functionVo.FunctionId;
                                    String functuinPath = functionVo.FunctionPath;
                                    if(x < (functionList.Count - 1))
                                    {
                                        HtmlBuilder.Append("<li><a onclick='changeAction(\"" + functuinPath + "\")' style='cursor: pointer'><span>" + functuinName + "</span></a></li>");
                                    }
                                    else
                                    {
                                        HtmlBuilder.Append("<li class='last'><a onclick='changeAction(\"" + functuinPath + "\")' style='cursor: pointer'><span>" + functuinName + "</span></a></li>");
                                        HtmlBuilder.Append("</ul>");
                                        HtmlBuilder.Append("</li>");
                                    }
                                }
                            }
                            else
                            {
                                HtmlBuilder.Append("<li></li>");
                            }
                        }
                    }
                    HtmlBuilder.Append("<li class='last'>");
                    HtmlBuilder.Append("<a onclick='logOut()' style='cursor: pointer'><span>Log Out</span></a>");
                    HtmlBuilder.Append("</li>");
                    HtmlBuilder.Append("</ul>");
                    HtmlBuilder.Append("</div>");
                }
                else
                {
                    HtmlBuilder.Append("<div id = 'cssFlyoutmenu'>");
                    HtmlBuilder.Append("<ul>");
                    HtmlBuilder.Append("<li class='last'>");
                    HtmlBuilder.Append("<a onclick='logOut()'><span> Log Out</span></a>");
                    HtmlBuilder.Append("</li>");
                    HtmlBuilder.Append("</ul>");
                    HtmlBuilder.Append("</div>");
                }
            }
            return HtmlBuilder.ToString();
        }
        protected String GetBanner2Image()
        {
            String currentPage = System.IO.Path.GetFileName(Request.Url.AbsolutePath);
            if (!currentPage.ToUpper().Equals("LOGIN"))
            {
                return "images/Banner2.jpg";
            }
            else
            {
                return "../images/Banner2.jpg";
            }
        }
    }
}