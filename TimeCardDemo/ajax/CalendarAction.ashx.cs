using System;
using System.Collections.Generic;
using System.Globalization;
using System.Reflection;
using System.Text;
using System.Web;
using System.Web.Security;
using TimeCardDemo.dao;
using TimeCardDemo.vo;

namespace TimeCardDemo.ajax
{
    /// <summary>
    /// CalendarAction 的摘要描述
    /// </summary>
    public class CalendarAction : IHttpHandler, System.Web.SessionState.IRequiresSessionState
    {
        private log4net.ILog log = log4net.LogManager.GetLogger(System.Reflection.MethodBase.GetCurrentMethod().DeclaringType);
        CalendarDao dao = new CalendarDao();
        ChangePwdDao chgPwDao = new ChangePwdDao();
        LoginDao loginDao = new LoginDao();
        public void ProcessRequest(HttpContext context)
        {
            String ResponseJson = String.Empty;
            String pUserId = context.Session["userId"] == null ? "" : context.Session["userId"].ToString();
            context.Response.ContentType = "text/plain";
            String command = context.Request["command"].ToString();
            try
            {
                if (String.Equals(command, "insertCalendar", StringComparison.OrdinalIgnoreCase))
                {
                    int vCalendarId = dao.GetCalendarId();
                    int vNewProjectId = Convert.ToInt32(context.Request["newProject"].ToString());
                    String vNewModuleCode = context.Request["newModuleCode"].ToString();
                    String vNewJob = context.Request["newJob"].ToString();
                    String vNewJobTypeCode = context.Request["newJobTypeCode"].ToString();
                    String vNewEventContext = context.Request["newEventContext"].ToString();
                    String vNewStartDate = context.Request["newStartDate"].ToString();
                    String vNewEndDate = context.Request["newEndDate"].ToString();
                    dao.InsertCalendar(vCalendarId, vNewProjectId, vNewModuleCode, vNewJob, vNewJobTypeCode,
                                       vNewEventContext, vNewStartDate, vNewEndDate, pUserId);
                    dao.CallDailyCal(pUserId, vNewStartDate);
                    ResponseJson = GetCalendarJson(context, pUserId, true);
                    //ResponseJson = CreateResponseJsonString("vCalendarId", vCalendarId.ToString());
                }
                else if (String.Equals(command, "insertWorkLocation", StringComparison.OrdinalIgnoreCase))
                {
                    String workLocation = context.Request["WorkLocation"].ToString();
                    String workLocationStartDate = context.Request["workLocationStartDate"].ToString();
                    int workLocationId = dao.GetWorkLocationId();
                    dao.InsertWorkLocation(workLocationId, workLocation, workLocationStartDate, pUserId);
                    ResponseJson = CreateResponseJsonString("vWorkLocationId", workLocationId.ToString());
                }
                else if (String.Equals(command, "updateCalendar", StringComparison.OrdinalIgnoreCase))
                {
                    int vUpdateCalendarId = Convert.ToInt32(context.Request["updateCalendarId"].ToString());
                    int vUpdateProjectId = Convert.ToInt32(context.Request["updateProject"].ToString());
                    String vUpdateModule = context.Request["updateModule"].ToString();
                    String vUpdateJob = context.Request["updateJob"].ToString();
                    String vUpdateJobTypeCode = context.Request["updateJobTypeCode"].ToString();
                    String vUpdateEventContext = context.Request["updateEventContext"].ToString();
                    String vUpdateStartDate = context.Request["updateStartDate"].ToString();
                    String vUpdateEndDate = context.Request["updateEndDate"].ToString();
                    //delete first
                    dao.CallDeleteDailyCal(vUpdateCalendarId);
                    dao.DeleteCalendar(vUpdateCalendarId);
                    //insert new
                    int vCalendarId = dao.GetCalendarId();
                    dao.InsertCalendar(vCalendarId, vUpdateProjectId, vUpdateModule, vUpdateJob, vUpdateJobTypeCode,
                                       vUpdateEventContext, vUpdateStartDate, vUpdateEndDate, pUserId);
                    dao.CallDailyCal(pUserId, vUpdateStartDate);
                    ResponseJson = GetCalendarJson(context, pUserId, true);
                    //ResponseJson = CreateResponseJsonString("update", "success");
                }
                else if (String.Equals(command, "updateWorkLocation", StringComparison.OrdinalIgnoreCase))
                {
                    int vUpdateWorkLocationId = Convert.ToInt32(context.Request["workLocationId"].ToString());
                    String vUpdateWorkLocation = context.Request["workLocation"].ToString();
                    String vUpdateWorkLocationStartDate = context.Request["workLocationStartDate"].ToString();
                    dao.UpdateWorkLocation(vUpdateWorkLocationId, vUpdateWorkLocation, vUpdateWorkLocationStartDate, pUserId);
                    ResponseJson = CreateResponseJsonString("updateWorkLocation", "success");
                }
                else if (String.Equals(command, "updateCalendarDate", StringComparison.OrdinalIgnoreCase))
                {
                    int vUpdateCalendarId = Convert.ToInt32(context.Request["updateCalendarId"].ToString());
                    String vUpdateStartDate = context.Request["updateStartDate"].ToString();
                    String vUpdateEndDate = context.Request["updateEndDate"].ToString();
                    String vOldStartDate = dao.GetWorkIDStartDate(vUpdateCalendarId);
                    String vOldEndDate = dao.GetWorkIDEndDate(vUpdateCalendarId);
                    dao.UpdateCalendarDate(vUpdateCalendarId, vUpdateStartDate, vUpdateEndDate, pUserId);
                    dao.CallDailyCal(pUserId, vUpdateStartDate);
                    dao.CallDailyCal(pUserId, vOldStartDate);
                    dao.DeleteDailySumZero(pUserId);
                    ResponseJson = GetCalendarJson(context, pUserId, true);
                   //ResponseJson = CreateResponseJsonString("updateDate", "success");
                }
                else if (String.Equals(command, "deleteCalendar", StringComparison.OrdinalIgnoreCase))
                {
                    int vDeleteCalendarId = Convert.ToInt32(context.Request["deleteCalendarId"].ToString());
                    dao.CallDeleteDailyCal(vDeleteCalendarId);
                    dao.DeleteCalendar(vDeleteCalendarId);
                    dao.DeleteDailySumZero(pUserId);
                    ResponseJson = GetCalendarJson(context, pUserId, true);
                    //ResponseJson = CreateResponseJsonString("delete", "success");
                }
                else if (String.Equals(command, "deleteWorkLocation", StringComparison.OrdinalIgnoreCase))
                {
                    String workLocationId = context.Request["workLocationId"].ToString();
                    dao.DeleteWorkLocation(Convert.ToInt32(workLocationId));
                    ResponseJson = GetCalendarJson(context, pUserId, true);
                    //ResponseJson = CreateResponseJsonString("deleteWorkLocation", "success");
                }
                else if (String.Equals(command, "getWorkLocationTheSameFlag", StringComparison.OrdinalIgnoreCase))
                {
                    String vTmpWorkLocationDate = context.Request["tmpWorkLocationDate"].ToString();
                    String vTmpWorkLocation = context.Request["tmpWorkLocation"].ToString();
                    String vSameFlag = dao.GetWorkLocationTheSameFlag(vTmpWorkLocationDate, vTmpWorkLocation);
                    ResponseJson = CreateResponseJsonString("getWorkLocationTheSameFlag", vSameFlag);
                }
                else if (String.Equals(command, "queryUpdate", StringComparison.OrdinalIgnoreCase))
                {
                    int vUpdateCalendarId = Convert.ToInt32(context.Request["ajaxParamVal"].ToString());
                    List<CalendarVo> CalendarVoList = new List<CalendarVo>();
                    StringBuilder vUpdateCalendarText = new StringBuilder();
                    CalendarVoList = dao.QueryUpdateCalendar(vUpdateCalendarId);
                    foreach (CalendarVo cv in CalendarVoList)
                    {
                        String CalendarText = cv.CalendarId + "-=-" + cv.ProjectId + "-=-" + cv.ModuleCode + "-=-" +
                                              cv.Job + "-=-" + cv.JobTypeCode + "-=-" + cv.EventContext + "-=-" +
                                              cv.StartDate + "-=-" + cv.EndDate + "-=-" + cv.UserId;
                        vUpdateCalendarText.Append(CalendarText);
                    }
                    ResponseJson = CreateResponseJsonString("vUpdateCalendarId", vUpdateCalendarText.ToString());
                }
                else if (String.Equals(command, "queryModuleList", StringComparison.OrdinalIgnoreCase))
                {
                    List<String> arrData = new List<String>();
                    List<ModuleLovVo> ModuleLovVoList = new List<ModuleLovVo>();
                    int projectId = Convert.ToInt32(context.Request["projectId"].ToString());
                    ModuleLovVoList = dao.QueryModuleLov(projectId);
                    foreach (ModuleLovVo mv in ModuleLovVoList)
                    {
                        arrData.Add(mv.ModuleCode);
                        arrData.Add(mv.ModuleName);
                    }
                    ResponseJson = CreateResponseJsonString("arrData", arrData);
                }
                else if (String.Equals(command, "queryModuleList2", StringComparison.OrdinalIgnoreCase))
                {
                    List<String> arrData = new List<String>();
                    String projectId = context.Request["projectId"].ToString();
                    String moduleCode = context.Request["moduleCode"] ?? null;
                    String job = context.Request["job"] ?? null;
                    String jobType = context.Request["jobType"] ?? null;
                    String statusCode = String.Empty;
                    if (moduleCode == null || job == null || jobType == null)
                    {
                        statusCode = "";
                    }
                    else
                    {
                        statusCode = dao.CallGetTcInf(pUserId, projectId, moduleCode, job, jobType);
                    }
                    ResponseJson = CreateResponseJsonString("statusCode", arrData);
                }
                else if (String.Equals(command, "queryJobList", StringComparison.OrdinalIgnoreCase))
                {
                    List<String> arrData = new List<String>();
                    List<JobLovVo> JobLovVoList = new List<JobLovVo>();
                    int projectId = Convert.ToInt32(context.Request["projectId"].ToString());
                    String moduleCode = context.Request["moduleCode"].ToString();
                    JobLovVoList = dao.QueryJobLov(projectId, moduleCode);
                    foreach (JobLovVo jv in JobLovVoList)
                    {
                        arrData.Add(jv.ProgramCode);
                        arrData.Add(jv.ProgramName);
                    }
                    ResponseJson = CreateResponseJsonString("jobArrData", arrData);
                }
                else if (String.Equals(command, "checkUser", StringComparison.OrdinalIgnoreCase))
                {
                    String id = context.Request["userId"].ToString();
                    String pw = context.Request["password"].ToString();
                    String browser = context.Request["browser"].ToString();
                    LoginVo checkVo = new LoginVo();
                    checkVo = loginDao.CheckUserLogin(id, pw);
                    if (checkVo.IsLoginOk)
                    {
                        context.Session["logFlag"] = true;
                        context.Session["userid"] = checkVo.UserId;
                        context.Session["username"] = checkVo.UserName;
                        context.Session["employeeId"] = checkVo.EmployeeID;
                        context.Session["browser"] = browser;
                        ResponseJson = "ok";
                    }
                    else
                    {
                        context.Session["logFlag"] = false;
                        ResponseJson = "UserID and Password is incorrect, Please retry!";
                    }
                }
                else if (String.Equals(command, "changePwd", StringComparison.OrdinalIgnoreCase))
                {
                    String oldPassword = context.Request["oldPassword"].ToString();
                    String newPassword = context.Request["newPassword"].ToString();
                    String sCommand = context.Request["command"].ToString();
                    bool userCount = chgPwDao.CheckUser(pUserId, oldPassword);
                    if (userCount)
                    {
                        chgPwDao.UpdatePwd(newPassword, pUserId);
                        ResponseJson = "Password Change Successful!";
                    }
                    else
                    {
                        ResponseJson = "Old Password is not correct, please re-enter!!";
                    }
                }
                else if (String.Equals(command, "logOut", StringComparison.OrdinalIgnoreCase))
                {
                    context.Session.RemoveAll();
                    FormsAuthentication.SignOut();
                }
            }
            catch (Exception ex)
            {
                String Info = String.Concat("error：", MethodBase.GetCurrentMethod().DeclaringType.Name, "-", MethodBase.GetCurrentMethod().Name, "-", ex.Message);
                if (log.IsErrorEnabled) log.Error(Info, ex);
                ResponseJson = CreateResponseJsonString(command, "error");
            }
            context.Response.Write(ResponseJson);
        }

        public bool IsReusable
        {
            get
            {
                return false;
            }
        }
        private String CreateResponseJsonString(string QueryStatus, string QueryData)
        {
            return QueryStatus + "#" + QueryData;
        }
        private String CreateResponseJsonString(string QueryStatus, List<String> QueryData)
        {
            String StringArr = String.Empty;
            foreach (string s in QueryData)
            {
                StringArr += s + ", ";
            }
            return QueryStatus + "#" + StringArr;
        }
        private String GetCalendarJson(HttpContext context, String pUserId, bool vEditable)
        {
            string strJson = String.Empty;
            try
            {
                List<CalendarEvent> CalendarEvents = new List<CalendarEvent>();
                List<CalendarVo> CalendarList = dao.QueryCalendar(pUserId);
                List<WorkLocationVo> WorkLocationList = dao.QueryWorkLocation(pUserId);
                List<CalendarVo> SumList = dao.QueryDailySum(pUserId);
                //SUM LIST
                if (SumList != null)
                {
                    for (int i = 0; i < SumList.Count; i++)
                    {
                        CalendarVo sumVo = new CalendarVo();
                        sumVo = (CalendarVo)SumList[i];
                        DateTime vStartDate = DateTime.ParseExact(sumVo.SumActualDate, "yyyy/M/d tt hh:mm:ss", new CultureInfo("zh-TW", true));
                        DateTime calStartDate = vStartDate;
                        if ((i < SumList.Count - 1) || (SumList.Count > 0))
                        {
                            CalendarEvent ce = new CalendarEvent();
                            ce.id = "w" + sumVo.SumMessage;
                            ce.title = sumVo.SumMessage;
                            ce.start = calStartDate.ToString("yyyy-MM-dd");
                            ce.allDay = true;
                            ce.editable = false;
                            ce.startEditable = false;
                            ce.durationEditable = false;
                            ce.className = "dailySum";
                            ce.color = "#FF0000";
                            CalendarEvents.Add(ce);
                        }
                        else
                        {
                            CalendarEvent ce = new CalendarEvent();
                            ce.id = "w" + sumVo.SumMessage;
                            ce.title = sumVo.SumMessage;
                            ce.start = calStartDate.ToString("yyyy-MM-dd");
                            ce.allDay = true;
                            ce.editable = false;
                            ce.startEditable = false;
                            ce.durationEditable = false;
                            ce.className = "dailySum";
                            ce.color = "#FF0000";
                            CalendarEvents.Add(ce);
                        }
                    }
                }
                //Work Location original event
                if (WorkLocationList != null)
                {
                    for (int i = 0; i < WorkLocationList.Count; i++)
                    {
                        WorkLocationVo vWorkLocationVo = new WorkLocationVo();
                        vWorkLocationVo = (WorkLocationVo)WorkLocationList[i];
                        DateTime vStartDate = DateTime.ParseExact(vWorkLocationVo.WorkLocationStartDate, "yyyy/M/d tt hh:mm:ss", new CultureInfo("zh-TW", true));
                        DateTime calStartDate = vStartDate;
                        if ((i < WorkLocationList.Count - 1) || (CalendarList.Count > 0))
                        {
                            CalendarEvent ce = new CalendarEvent();
                            ce.id = "w" + vWorkLocationVo.WorkLocationId.ToString();
                            ce.title = vWorkLocationVo.WorkLocation;
                            ce.start = calStartDate.ToString("yyyy-MM-dd");
                            ce.allDay = true;
                            ce.editable = vEditable;
                            ce.startEditable = vEditable;
                            ce.durationEditable = vEditable;
                            ce.className = "workLocation";
                            ce.color = "#3366CC";
                            CalendarEvents.Add(ce);
                        }
                        else
                        {
                            CalendarEvent ce = new CalendarEvent();
                            ce.id = "w" + vWorkLocationVo.WorkLocationId.ToString();
                            ce.title = vWorkLocationVo.WorkLocation;
                            ce.start = calStartDate.ToString("yyyy-MM-dd");
                            ce.allDay = true;
                            ce.editable = vEditable;
                            ce.startEditable = vEditable;
                            ce.durationEditable = vEditable;
                            ce.className = "workLocation";
                            ce.color = "#3366CC";
                            CalendarEvents.Add(ce);
                        }
                    }
                }
                //Calendar original event
                if (CalendarList != null)
                {
                    for (int i = 0; i < CalendarList.Count; i++)
                    {
                        CalendarVo vCalendarVo = new CalendarVo();
                        vCalendarVo = (CalendarVo)CalendarList[i];
                        DateTime vStartDate = DateTime.ParseExact(vCalendarVo.StartDate, "yyyy-MM-dd HH:mm:ss", CultureInfo.InvariantCulture);
                        DateTime vEndDate = DateTime.ParseExact(vCalendarVo.EndDate, "yyyy-MM-dd HH:mm:ss", CultureInfo.InvariantCulture);
                        DateTime calStartDate = vStartDate;
                        DateTime calEndDate = vEndDate;
                        if (i < CalendarList.Count - 1)
                        {
                            CalendarEvent ce = new CalendarEvent();
                            ce.id = vCalendarVo.CalendarId.ToString();
                            ce.title = "【" + vCalendarVo.Project + "】";
                            ce.description = HttpContext.Current.Server.UrlDecode(vCalendarVo.EventContext.Replace("\\'", "'"));
                            ce.start = calStartDate.ToString("yyyy-MM-dd HH:mm");
                            ce.end = calEndDate.ToString("yyyy-MM-dd HH:mm");
                            ce.allDay = false;
                            ce.editable = vEditable;
                            ce.startEditable = vEditable;
                            ce.durationEditable = vEditable;
                            ce.className = "timeSheet";
                            CalendarEvents.Add(ce);

                        }
                        else
                        {
                            CalendarEvent ce = new CalendarEvent();
                            ce.id = vCalendarVo.CalendarId.ToString();
                            ce.title = "【" + vCalendarVo.Project + "】";
                            ce.description = HttpContext.Current.Server.UrlDecode(vCalendarVo.EventContext.Replace("\\'", "'"));
                            ce.start = calStartDate.ToString("yyyy-MM-dd HH:mm");
                            ce.end = calEndDate.ToString("yyyy-MM-dd HH:mm");
                            ce.allDay = false;
                            ce.editable = vEditable;
                            ce.startEditable = vEditable;
                            ce.durationEditable = vEditable;
                            ce.className = "timeSheet";
                            CalendarEvents.Add(ce);
                        }
                    }
                }
                strJson = Newtonsoft.Json.JsonConvert.SerializeObject(CalendarEvents);
            }
            catch (Exception ex)
            {
                String Info = String.Concat("error：", MethodBase.GetCurrentMethod().DeclaringType.Name, "-", MethodBase.GetCurrentMethod().Name, "-", ex.Message);
                if (log.IsErrorEnabled) log.Error(Info, ex);
                strJson = CreateResponseJsonString(context.Request["command"].ToString(), "error");
            }
            return strJson;
        }
    }
}