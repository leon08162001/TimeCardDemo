using System;
using System.Collections.Generic;
using TimeCardDemo.dao;
using TimeCardDemo.vo;

namespace TimeCardDemo.web
{
    public partial class WorkCalendar : System.Web.UI.Page
    {
        private string loginUserId;
        private CalendarDao CalendarDao = new CalendarDao();
        private List<CustomerLovVo> vCustomerTagLovList = new List<CustomerLovVo>();
        private List<ProjectLovVo> vProjectLovList = new List<ProjectLovVo>();
        private List<String> vJobTypeCodeLovList = new List<String>();
        private List<String> vUserLovList = new List<String>();
        private List<ModuleLovVo> vModuleLovList = new List<ModuleLovVo>();
        private List<JobLovVo> vJobLovList = new List<JobLovVo>();

        private List<CalendarVo> vCalendarList = new List<CalendarVo>();
        private List<WorkLocationVo> vWorkLocationList = new List<WorkLocationVo>();
        private List<CalendarVo> vSumList = new List<CalendarVo>();
        protected void Page_Load(object sender, EventArgs e)
        {
            loginUserId = Session["userid"] == null ? "" : Session["userid"].ToString();
            //tmpUserId.Value = loginUserId;
            if (tmpUserId.Value.Equals("") || (!tmpUserId.Value.Equals("") && tmpUserId.Value.ToUpper().Equals(loginUserId.ToUpper())))
            {
                tmpUserId.Value = "";
                LoadDefaultData(loginUserId);
            }
            else
            {
                LoadDefaultData(tmpUserId.Value);
            }
        }
        protected String GetUserId()
        {
            return loginUserId;
        }
        protected List<CustomerLovVo> GetCustomerTagLovList()
        {
            return vCustomerTagLovList;
        }
        protected List<ProjectLovVo> GetProjectLovList()
        {
            return vProjectLovList;
        }
        protected List<String> GetJobTypeCodeLovList()
        {
            return vJobTypeCodeLovList;
        }
        protected List<String> GetUserLovList()
        {
            return vUserLovList;
        }
        protected List<ModuleLovVo> GetModuleLovList()
        {
            return vModuleLovList;
        }
        protected List<JobLovVo> GetJobLovList()
        {
            return vJobLovList;
        }
        protected List<CalendarVo> GetQueryCalendarList()
        {
            return vCalendarList;
        }
        protected List<WorkLocationVo> GetQueryWorkLocationList()
        {
            return vWorkLocationList;
        }
        protected List<CalendarVo> GetQuerySumList()
        {
            return vSumList;
        }

        private void LoadDefaultData(String pUserId)
        {
            vCustomerTagLovList = CalendarDao.QueryLocationLov();
            vProjectLovList = CalendarDao.QueryProjectLov(pUserId);
            vJobTypeCodeLovList = CalendarDao.QueryJobTypeCodeLov();
            vUserLovList = CalendarDao.QueryUser(loginUserId);
            if (vProjectLovList != null && vProjectLovList.Count > 0)
            {
                vModuleLovList = CalendarDao.QueryModuleLov(vProjectLovList[0].ProjectId);
            }
            if (vProjectLovList != null && vModuleLovList != null)
            {
                if (vProjectLovList.Count > 0 && vModuleLovList.Count > 0)
                {
                    vJobLovList = CalendarDao.QueryJobLov(vProjectLovList[0].ProjectId, vModuleLovList[0].ModuleCode);
                }
            }

            vCalendarList = CalendarDao.QueryCalendar(pUserId);
            vWorkLocationList = CalendarDao.QueryWorkLocation(pUserId);
            vSumList = CalendarDao.QueryDailySum(pUserId);
        }
    }
}