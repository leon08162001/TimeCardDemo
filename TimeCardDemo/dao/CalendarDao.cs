using DataAccess.DB;
//using System.Data.OracleClient;
using Oracle.ManagedDataAccess.Client;
using System;
using System.Collections.Generic;
using System.Data;
using System.Reflection;
using TimeCardDemo.common;
using TimeCardDemo.vo;

namespace TimeCardDemo.dao
{
    public class CalendarDao
    {
        private log4net.ILog log = log4net.LogManager.GetLogger(System.Reflection.MethodBase.GetCurrentMethod().DeclaringType);
        private Dac TCdb = new Dac(dbtype.Oracle);

        public int GetWorkLocationId()
        {
            int val = -1;
            String Sql = "SELECT RC_WORK_LOCATION_S.NEXTVAL  WORK_LOCATION_ID FROM DUAL";
            try
            {
                DataTable DT = TCdb.RunSQL(Sql, "", GlobalVariables.DBConnectionString);
                if (DT.Rows.Count > 0)
                {
                    val = Convert.ToInt32(DT.Rows[0][0]);
                }
            }
            catch (Exception ex)
            {
                String Info = String.Concat("error：", MethodBase.GetCurrentMethod().DeclaringType.Name, "-", MethodBase.GetCurrentMethod().Name, "-", ex.Message);
                if (log.IsErrorEnabled) log.Error(Info, ex);
                throw ex;
            }
            return val;
        }
        public int GetCalendarId()
        {
            int val = -1;
            String Sql = "SELECT RC_CALENDAR_S.NEXTVAL  CALENDAR_ID FROM DUAL";
            try
            {
                DataTable DT = TCdb.RunSQL(Sql, "", GlobalVariables.DBConnectionString);
                if (DT.Rows.Count > 0)
                {
                    val = Convert.ToInt32(DT.Rows[0][0]);
                }
            }
            catch (Exception ex)
            {
                String Info = String.Concat("error：", MethodBase.GetCurrentMethod().DeclaringType.Name, "-", MethodBase.GetCurrentMethod().Name, "-", ex.Message);
                if (log.IsErrorEnabled) log.Error(Info, ex);
                throw ex;
            }
            return val;
        }
        public void InsertWorkLocation(int pWorkLocationId, String pWorkLocation, String pWorkLocationStartDate, String pUserId)
        {
            String Sql = "INSERT INTO RC_WORK_LOCATION(WORK_LOCATION_ID,USER_ID,WORK_LOCATION,START_DATE," +
                         "CREATION_DATE,CREATED_BY,UPDATE_DATE,UPDATED_BY)VALUES" +
                         "({0},'{1}','{2}',TO_DATE('{3}', 'YYYY/MM/DD'),SYSDATE,'{4}',SYSDATE,'{4}')";
            Sql = String.Format(Sql, pWorkLocationId, pUserId, pWorkLocation, pWorkLocationStartDate, pUserId);
            try
            {
                bool IsUpdate = TCdb.ExecuteSQL(Sql, GlobalVariables.DBConnectionString);
            }
            catch (Exception ex)
            {
                String Info = String.Concat("error：", MethodBase.GetCurrentMethod().DeclaringType.Name, "-", MethodBase.GetCurrentMethod().Name, "-", ex.Message);
                if (log.IsErrorEnabled) log.Error(Info, ex);
                throw ex;
            }
        }
        public void UpdateWorkLocation(int pWorkLocationId, String pWorkLocation, String pWorkLocationStartDate, String pUserId)
        {
            String Sql = "UPDATE RC_WORK_LOCATION SET WORK_LOCATION = '{0}',START_DATE = TO_DATE('{1}', 'YYYY/MM/DD HH24:MI:SS')," +
                         "UPDATE_DATE = SYSDATE,UPDATED_BY = '{2}' WHERE WORK_LOCATION_ID = {3}";
            Sql = String.Format(Sql, pWorkLocation, pWorkLocationStartDate, pUserId, pWorkLocationId);
            try
            {
                bool IsUpdate = TCdb.ExecuteSQL(Sql, GlobalVariables.DBConnectionString);
            }
            catch (Exception ex)
            {
                String Info = String.Concat("error：", MethodBase.GetCurrentMethod().DeclaringType.Name, "-", MethodBase.GetCurrentMethod().Name, "-", ex.Message);
                if (log.IsErrorEnabled) log.Error(Info, ex);
                throw ex;
            }
        }
        public void DeleteWorkLocation(int pWorkLocationId)
        {
            String Sql = "DELETE RC_WORK_LOCATION WHERE WORK_LOCATION_ID ={0}";
            Sql = String.Format(Sql, pWorkLocationId);
            try
            {
                bool IsUpdate = TCdb.ExecuteSQL(Sql, GlobalVariables.DBConnectionString);
            }
            catch (Exception ex)
            {
                String Info = String.Concat("error：", MethodBase.GetCurrentMethod().DeclaringType.Name, "-", MethodBase.GetCurrentMethod().Name, "-", ex.Message);
                if (log.IsErrorEnabled) log.Error(Info, ex);
                throw ex;
            }
        }
        public void CallDeleteDailyCal(int calendarId)
        {
            String Sql = "begin rc_tc_main.daily_delete({0}); end;";
            Sql = String.Format(Sql, calendarId);
            try
            {
                bool IsUpdate = TCdb.ExecuteSQL(Sql, GlobalVariables.DBConnectionString);
            }
            catch (Exception ex)
            {
                String Info = String.Concat("error：", MethodBase.GetCurrentMethod().DeclaringType.Name, "-", MethodBase.GetCurrentMethod().Name, "-", ex.Message);
                if (log.IsErrorEnabled) log.Error(Info, ex);
                throw ex;
            }
        }
        public void CallDailyCal(String userId, String startDate)
        {
            String Sql = " begin rc_tc_main.daily_calc('{0}',TO_DATE('{1}', 'YYYY/MM/DD HH24:MI:SS')); end;";
            Sql = String.Format(Sql, userId, startDate);
            try
            {
                bool IsUpdate = TCdb.ExecuteSQL(Sql, GlobalVariables.DBConnectionString);
            }
            catch (Exception ex)
            {
                String Info = String.Concat("error：", MethodBase.GetCurrentMethod().DeclaringType.Name, "-", MethodBase.GetCurrentMethod().Name, "-", ex.Message);
                if (log.IsErrorEnabled) log.Error(Info, ex);
                throw ex;
            }
        }
        public void DeleteCalendar(int calendarId)
        {
            String Sql = "DELETE FROM RC_CALENDAR WHERE CALENDAR_ID = {0}";
            Sql = String.Format(Sql, calendarId);
            try
            {
                bool IsUpdate = TCdb.ExecuteSQL(Sql, GlobalVariables.DBConnectionString);
            }
            catch (Exception ex)
            {
                String Info = String.Concat("error：", MethodBase.GetCurrentMethod().DeclaringType.Name, "-", MethodBase.GetCurrentMethod().Name, "-", ex.Message);
                if (log.IsErrorEnabled) log.Error(Info, ex);
                throw ex;
            }
        }
        public void InsertCalendar(int pCalendarId, int pProjectId, String pModuleCode, String pJob, String pJobTypeCode, String pContext, String pStartDate, String pEndDate, String pUserId)
        {
            String Sql = "INSERT INTO RC_CALENDAR(CALENDAR_ID,PROJECT_ID,MODULE_CODE,PROGRAM_CODE,JOB_TYPE_CODE," +
                         "EVENT_CONTEXT,START_DATE,END_DATE,USER_ID,CREATION_DATE,CREATED_BY,UPDATE_DATE,UPDATED_BY)" +
                         "VALUES ({0},{1},'{2}','{3}','{4}','{5}',TO_DATE('{6}', 'YYYY/MM/DD HH24:MI:SS')," +
                         "TO_DATE('{7}', 'YYYY/MM/DD HH24:MI:SS'),'{8}',SYSDATE,'{8}',SYSDATE,'{8}')";
            Sql = String.Format(Sql, pCalendarId, pProjectId, pModuleCode, pJob, pJobTypeCode, pContext.Replace("'","''"), pStartDate, pEndDate, pUserId);
            try
            {
                bool IsUpdate = TCdb.ExecuteSQL(Sql, GlobalVariables.DBConnectionString);
            }
            catch (Exception ex)
            {
                String Info = String.Concat("error：", MethodBase.GetCurrentMethod().DeclaringType.Name, "-", MethodBase.GetCurrentMethod().Name, "-", ex.Message);
                if (log.IsErrorEnabled) log.Error(Info, ex);
                throw ex;
            }
        }
        public void UpdateCalendarDate(int pCalendarId, String pStartDate, String pEndDate, String pUserId)
        {
            String Sql = "UPDATE RC_CALENDAR SET START_DATE = TO_DATE('{0}', 'YYYY/MM/DD HH24:MI:SS')," +
                         "END_DATE = TO_DATE('{1}', 'YYYY/MM/DD HH24:MI:SS'),USER_ID = '{2}',UPDATE_DATE = SYSDATE," +
                         "UPDATED_BY = '{2}' WHERE CALENDAR_ID = {3}";
            Sql = String.Format(Sql, pStartDate, pEndDate, pUserId, pCalendarId);
            try
            {
                bool IsUpdate = TCdb.ExecuteSQL(Sql, GlobalVariables.DBConnectionString);
            }
            catch (Exception ex)
            {
                String Info = String.Concat("error：", MethodBase.GetCurrentMethod().DeclaringType.Name, "-", MethodBase.GetCurrentMethod().Name, "-", ex.Message);
                if (log.IsErrorEnabled) log.Error(Info, ex);
                throw ex;
            }
        }
        public String GetWorkLocationTheSameFlag(String pDate, String pWorkLocation)
        {
            String val = String.Empty;
            String Sql = "SELECT DECODE(COUNT(1), 0, 'N', 'Y') WORK_LOCATION_THE_SAME_FLAG FROM RC_WORK_LOCATION_V" +
                         " WHERE START_DATE = TO_DATE('{0}', 'YYYY/MM/DD') AND WORK_LOCATION = '{1}'";
            Sql = String.Format(Sql, pDate, pWorkLocation);
            try
            {
                DataTable DT = TCdb.RunSQL(Sql, "", GlobalVariables.DBConnectionString);
                if (DT.Rows.Count > 0)
                {
                    val = DT.Rows[0][0].ToString();
                }
            }
            catch (Exception ex)
            {
                String Info = String.Concat("error：", MethodBase.GetCurrentMethod().DeclaringType.Name, "-", MethodBase.GetCurrentMethod().Name, "-", ex.Message);
                if (log.IsErrorEnabled) log.Error(Info, ex);
                throw ex;
            }
            return val;
        }
        public List<CalendarVo> QueryUpdateCalendar(int pCalendarId)
        {
            List<CalendarVo> CalendarVoList = new List<CalendarVo>();
            String Sql = "SELECT UPPER(USER_ID) USER_ID,CALENDAR_ID,MODULE_CODE,PROJECT_CODE,PROJECT_ID," +
                         "PROGRAM_CODE,JOB_TYPE_CODE,EVENT_CONTEXT,TO_CHAR(START_DATE, 'YYYY-MM-DD HH24:MI:SS') START_DATE," +
                         "TO_CHAR(END_DATE, 'YYYY-MM-DD HH24:MI:SS') END_DATE FROM RC_CALENDAR_V WHERE CALENDAR_ID={0}";
            Sql = String.Format(Sql, pCalendarId);
            try
            {
                DataTable DT = TCdb.RunSQL(Sql, "", GlobalVariables.DBConnectionString);
                if (DT.Rows.Count > 0)
                {
                    foreach (DataRow row in DT.Rows)
                    {
                        CalendarVo cv = new CalendarVo();
                        cv.UserId = (row["USER_ID"] == DBNull.Value) ? string.Empty : row["USER_ID"].ToString();
                        cv.CalendarId = (row["CALENDAR_ID"] == DBNull.Value) ? cv.CalendarId : Convert.ToInt32(row["CALENDAR_ID"].ToString());
                        cv.ModuleCode = (row["MODULE_CODE"] == DBNull.Value) ? string.Empty : row["MODULE_CODE"].ToString();
                        cv.Project = (row["PROJECT_CODE"] == DBNull.Value) ? string.Empty : row["PROJECT_CODE"].ToString();
                        cv.ProjectId = (row["PROJECT_ID"] == DBNull.Value) ? cv.ProjectId : Convert.ToInt32(row["PROJECT_ID"].ToString());
                        cv.Job = (row["PROGRAM_CODE"] == DBNull.Value) ? string.Empty : row["PROGRAM_CODE"].ToString();
                        cv.JobTypeCode = (row["JOB_TYPE_CODE"] == DBNull.Value) ? string.Empty : row["JOB_TYPE_CODE"].ToString();
                        cv.EventContext = (row["EVENT_CONTEXT"] == DBNull.Value) ? string.Empty : row["EVENT_CONTEXT"].ToString();
                        cv.StartDate = (row["START_DATE"] == DBNull.Value) ? string.Empty : row["START_DATE"].ToString();
                        cv.EndDate = (row["END_DATE"] == DBNull.Value) ? string.Empty : row["END_DATE"].ToString();
                        CalendarVoList.Add(cv);
                    }
                }
            }
            catch (Exception ex)
            {
                String Info = String.Concat("error：", MethodBase.GetCurrentMethod().DeclaringType.Name, "-", MethodBase.GetCurrentMethod().Name, "-", ex.Message);
                if (log.IsErrorEnabled) log.Error(Info, ex);
                throw ex;
            }
            return CalendarVoList;
        }
        public List<ModuleLovVo> QueryModuleLov(int projectId)
        {
            List<ModuleLovVo> ModuleLovVoList = new List<ModuleLovVo>();
            String Sql = "SELECT MODULE_CODE, MODULE_NAME, PROJECT_ID FROM RC_Module_V WHERE PROJECT_ID ={0}";
            Sql = String.Format(Sql, projectId);
            try
            {
                DataTable DT = TCdb.RunSQL(Sql, "", GlobalVariables.DBConnectionString);
                if (DT.Rows.Count > 0)
                {
                    foreach (DataRow row in DT.Rows)
                    {
                        ModuleLovVo mv = new ModuleLovVo();
                        mv.ProjectId = (row["PROJECT_ID"] == DBNull.Value) ? mv.ProjectId : Convert.ToInt32(row["PROJECT_ID"].ToString());
                        mv.ModuleCode = (row["MODULE_CODE"] == DBNull.Value) ? string.Empty : row["MODULE_CODE"].ToString();
                        mv.ModuleName = (row["MODULE_NAME"] == DBNull.Value) ? string.Empty : row["MODULE_NAME"].ToString();
                        ModuleLovVoList.Add(mv);
                    }
                }
            }
            catch (Exception ex)
            {
                String Info = String.Concat("error：", MethodBase.GetCurrentMethod().DeclaringType.Name, "-", MethodBase.GetCurrentMethod().Name, "-", ex.Message);
                if (log.IsErrorEnabled) log.Error(Info, ex);
                throw ex;
            }
            return ModuleLovVoList;
        }
        public String CallGetTcInf(String userId, String projectId, String moduleCode, String programCode, String jobTypeCode)
        {
            String Val = String.Empty;
            IDataReader dr = null;
            try
            {
                OracleParameter op1 = new OracleParameter("x_user_id", userId);
                OracleParameter op2 = new OracleParameter("x_project_id", projectId);
                OracleParameter op3 = new OracleParameter("x_module_code", moduleCode);
                OracleParameter op4 = new OracleParameter("x_program_code", programCode);
                OracleParameter op5 = new OracleParameter("x_job_type_code", jobTypeCode);
                OracleParameter op6 = new OracleParameter("x_status_code", OracleDbType.Varchar2, 1);
                op6.Direction = ParameterDirection.Output;

                OracleParameter op7 = new OracleParameter("x_status_desc", OracleDbType.Varchar2, 255);
                op7.Direction = ParameterDirection.Output;
                IDataParameter[] paramList = new OracleParameter[] { op1, op2, op3, op4, op5, op6, op7 };

                dr = TCdb.RunProcedure("rc_tc_main.get_tc_inf", paramList, GlobalVariables.DBConnectionString);
                dr.Read();
                String statusCode = op6.Value != DBNull.Value ? op6.Value.ToString() : "";
                String  statusDesc = op7.Value != DBNull.Value ? op7.Value.ToString() : "";
                if (statusDesc != null && statusDesc.Length > 0)
                {
                    Val = statusDesc;
                }
            }
            catch (Exception ex)
            {
                String Info = String.Concat("error：", MethodBase.GetCurrentMethod().DeclaringType.Name, "-", MethodBase.GetCurrentMethod().Name, "-", ex.Message);
                if (log.IsErrorEnabled) log.Error(Info, ex);
                throw ex;
            }
            finally
            {
                dr.Close();
            }
            return Val;
        }
        public List<JobLovVo> QueryJobLov(int projectId, String moduleCode)
        {
            List<JobLovVo> JobLovVoList = new List<JobLovVo>();
            String Sql = "SELECT PROJECT_ID, MODULE_CODE, PROGRAM_CODE, PROGRAM_NAME FROM RC_Job_V WHERE PROJECT_ID = {0} " +
                "AND MODULE_CODE = '{1}' ORDER BY PROGRAM_CODE";
            Sql = String.Format(Sql, projectId, moduleCode);
            try
            {
                DataTable DT = TCdb.RunSQL(Sql, "", GlobalVariables.DBConnectionString);
                if (DT.Rows.Count > 0)
                {
                    foreach (DataRow row in DT.Rows)
                    {
                        JobLovVo jv = new JobLovVo();
                        jv.ProjectId = (row["PROJECT_ID"] == DBNull.Value) ? jv.ProjectId : Convert.ToInt32(row["PROJECT_ID"].ToString());
                        jv.ModuleCode = (row["MODULE_CODE"] == DBNull.Value) ? string.Empty : row["MODULE_CODE"].ToString();
                        jv.ProgramCode = (row["PROGRAM_CODE"] == DBNull.Value) ? string.Empty : row["PROGRAM_CODE"].ToString();
                        jv.ProgramName = (row["PROGRAM_NAME"] == DBNull.Value) ? string.Empty : row["PROGRAM_NAME"].ToString();
                        JobLovVoList.Add(jv);
                    }
                }
            }
            catch (Exception ex)
            {
                String Info = String.Concat("error：", MethodBase.GetCurrentMethod().DeclaringType.Name, "-", MethodBase.GetCurrentMethod().Name, "-", ex.Message);
                if (log.IsErrorEnabled) log.Error(Info, ex);
                throw ex;
            }
            return JobLovVoList;
        }
        public List<CustomerLovVo> QueryLocationLov()
        {
            List<CustomerLovVo> CustomerLovVoList = new List<CustomerLovVo>();
            String Sql = "SELECT DISTINCT customer_id, dis_location_name FROM RC_PROJECT_MAIN_V ORDER BY " +
                         "customer_id ASC";
            try
            {
                DataTable DT = TCdb.RunSQL(Sql, "", GlobalVariables.DBConnectionString);
                if (DT.Rows.Count > 0)
                {
                    foreach (DataRow row in DT.Rows)
                    {
                        CustomerLovVo clv = new CustomerLovVo();
                        clv.CustomerId = (row["customer_id"] == DBNull.Value) ? clv.CustomerId : Convert.ToInt32(row["customer_id"].ToString());
                        clv.EndCustomerName = (row["dis_location_name"] == DBNull.Value) ? string.Empty : row["dis_location_name"].ToString();
                        CustomerLovVoList.Add(clv);
                    }
                }
            }
            catch (Exception ex)
            {
                String Info = String.Concat("error：", MethodBase.GetCurrentMethod().DeclaringType.Name, "-", MethodBase.GetCurrentMethod().Name, "-", ex.Message);
                if (log.IsErrorEnabled) log.Error(Info, ex);
                throw ex;
            }
            return CustomerLovVoList;
        }
        public List<ProjectLovVo> QueryProjectLov(String userId)
        {
            List<ProjectLovVo> ProjectLovVoList = new List<ProjectLovVo>();
            String Sql = "select DISTINCT rpm.project_id,rpm.project_code || '-' ||rpm.project_name dis_project_name, rpm.project_code, rpm.project_name, rpm.customer_id" +
                         " from  rc_project_main rpm, rc_project_member rpmr " +
                         " where sysdate between NVL(start_date, sysdate-1) and NVL(end_date, sysdate+1) and " +
                         "rpm.project_id = rpmr.project_id and rpmr.member_id in" +
                         " ( select ruv.user_id from rc_user_v ruv where  ruv.user_id = '{0}'" +
                         " or  ruv.dept in ( select role from rc_user_v ruv2" +
                         " where ruv2.user_id = '{0}') or  ( ruv.dept is not null" +
                         "  and 'ALL' in ( select role from rc_user_v ruv2" +
                         " where ruv2.user_id = '{0}') ) ) ORDER BY 2";
            Sql = String.Format(Sql, userId);
            try
            {
                DataTable DT = TCdb.RunSQL(Sql, "", GlobalVariables.DBConnectionString);
                if (DT.Rows.Count > 0)
                {
                    foreach (DataRow row in DT.Rows)
                    {
                        ProjectLovVo plv = new ProjectLovVo();
                        plv.ProjectId = (row["project_id"] == DBNull.Value) ? plv.ProjectId : Convert.ToInt32(row["project_id"].ToString());
                        plv.ProjectCode = (row["project_code"] == DBNull.Value) ? string.Empty : row["project_code"].ToString();
                        plv.ProjectName = (row["dis_project_name"] == DBNull.Value) ? string.Empty : row["dis_project_name"].ToString();
                        plv.CustomerId = (row["customer_id"] == DBNull.Value) ? plv.CustomerId : Convert.ToInt32(row["customer_id"].ToString());
                        ProjectLovVoList.Add(plv);
                    }
                }
            }
            catch (Exception ex)
            {
                String Info = String.Concat("error：", MethodBase.GetCurrentMethod().DeclaringType.Name, "-", MethodBase.GetCurrentMethod().Name, "-", ex.Message);
                if (log.IsErrorEnabled) log.Error(Info, ex);
                throw ex;
            }
            return ProjectLovVoList;
        }
        public List<String> QueryJobTypeCodeLov()
        {
            List<String> JobTypeCodeLovList = new List<String>();
            String Sql = "SELECT LOOKUP_CODE JOB_TYPE_CODE FROM RC_JOB_TYPE_V";
            try
            {
                DataTable DT = TCdb.RunSQL(Sql, "", GlobalVariables.DBConnectionString);
                if (DT.Rows.Count > 0)
                {
                    foreach (DataRow row in DT.Rows)
                    {
                        String jobType = (row["JOB_TYPE_CODE"] == DBNull.Value) ? string.Empty : row["JOB_TYPE_CODE"].ToString();
                        JobTypeCodeLovList.Add(jobType);
                    }
                }
            }
            catch (Exception ex)
            {
                String Info = String.Concat("error：", MethodBase.GetCurrentMethod().DeclaringType.Name, "-", MethodBase.GetCurrentMethod().Name, "-", ex.Message);
                if (log.IsErrorEnabled) log.Error(Info, ex);
                throw ex;
            }
            return JobTypeCodeLovList;
        }
        public List<String> QueryUser(String userId)
        {
            List<String> UserList = new List<String>();
            String Sql = "select UPPER(ruv.user_id) user_id " + " from rc_user_v ruv " +
                         " where  ruv.user_id = '{0}' " + " or ruv.dept in ( select role " +
                         " from rc_user_v ruv2 " + " where ruv2.user_id = '{0}' )" +
                         " or  ( ruv.dept is not null" + "  and 'ALL' in ( select role " +
                         " from rc_user_v ruv2 " + " where ruv2.user_id = '{0}')" + "  )" +
                         " or ruv.user_id in (" + " select rpmr.member_id" +
                         " from  rc_project_main rpm" + " ,rc_project_member rpmr" +
                         " where rpm.project_id = rpmr.project_id" +
                         " and rpm.pm_id = '{0}') ORDER BY UPPER(ruv.user_id) ";
            Sql = String.Format(Sql, userId);
            try
            {
                DataTable DT = TCdb.RunSQL(Sql, "", GlobalVariables.DBConnectionString);
                if (DT.Rows.Count > 0)
                {
                    foreach (DataRow row in DT.Rows)
                    {
                        String User = (row["user_id"] == DBNull.Value) ? string.Empty : row["user_id"].ToString();
                        UserList.Add(User);
                    }
                }
            }
            catch (Exception ex)
            {
                String Info = String.Concat("error：", MethodBase.GetCurrentMethod().DeclaringType.Name, "-", MethodBase.GetCurrentMethod().Name, "-", ex.Message);
                if (log.IsErrorEnabled) log.Error(Info, ex);
                throw ex;
            }
            return UserList;
        }
        public List<CalendarVo> QueryCalendar(String pUserId)
        {
            List<CalendarVo> CalendarVoList = new List<CalendarVo>();
            String Sql = "SELECT UPPER(USER_ID) USER_ID,CALENDAR_ID,MODULE_CODE,PROJECT_CODE,PROJECT_ID," +
                         "PROGRAM_CODE,JOB_TYPE_CODE,EVENT_CONTEXT,TO_CHAR(START_DATE, 'YYYY-MM-DD HH24:MI:SS') START_DATE," +
                         "TO_CHAR(END_DATE, 'YYYY-MM-DD HH24:MI:SS') END_DATE FROM RC_CALENDAR_V WHERE USER_ID = UPPER('{0}')";
            Sql = String.Format(Sql, pUserId);
            try
            {
                DataTable DT = TCdb.RunSQL(Sql, "", GlobalVariables.DBConnectionString);
                if (DT.Rows.Count > 0)
                {
                    foreach (DataRow row in DT.Rows)
                    {
                        CalendarVo cv = new CalendarVo();
                        cv.UserId = (row["USER_ID"] == DBNull.Value) ? string.Empty : row["USER_ID"].ToString();
                        cv.CalendarId = (row["CALENDAR_ID"] == DBNull.Value) ? cv.CalendarId : Convert.ToInt32(row["CALENDAR_ID"].ToString());
                        cv.ModuleCode = (row["MODULE_CODE"] == DBNull.Value) ? string.Empty : row["MODULE_CODE"].ToString();
                        cv.Project = (row["PROJECT_CODE"] == DBNull.Value) ? string.Empty : row["PROJECT_CODE"].ToString();
                        cv.ProjectId = (row["PROJECT_ID"] == DBNull.Value) ? cv.ProjectId : Convert.ToInt32(row["PROJECT_ID"].ToString());
                        cv.Job = (row["PROGRAM_CODE"] == DBNull.Value) ? string.Empty : row["PROGRAM_CODE"].ToString();
                        cv.JobTypeCode = (row["JOB_TYPE_CODE"] == DBNull.Value) ? string.Empty : row["JOB_TYPE_CODE"].ToString();
                        //cv.EventContext= (row["EVENT_CONTEXT"] == DBNull.Value) ? string.Empty : row["EVENT_CONTEXT"].ToString().Replace("\'","\\\\\'").Replace("%", "')+'%'+decodeURIComponent('").Replace("[\\n]","\\\\\n");
                        //cv.EventContext = (row["EVENT_CONTEXT"] == DBNull.Value) ? string.Empty : row["EVENT_CONTEXT"].ToString().Replace("%", "')+'%'+decodeURIComponent('").Replace("\n", "\\n");
                        cv.EventContext = (row["EVENT_CONTEXT"] == DBNull.Value) ? string.Empty : row["EVENT_CONTEXT"].ToString().Replace("'", "\\'").Replace("%", "')+'%'+decodeURIComponent('").Replace("\n","<br/>");
                        cv.StartDate = (row["START_DATE"] == DBNull.Value) ? string.Empty : row["START_DATE"].ToString();
                        cv.EndDate = (row["END_DATE"] == DBNull.Value) ? string.Empty : row["END_DATE"].ToString();
                        CalendarVoList.Add(cv);
                    }
                }
            }
            catch (Exception ex)
            {
                String Info = String.Concat("error：", MethodBase.GetCurrentMethod().DeclaringType.Name, "-", MethodBase.GetCurrentMethod().Name, "-", ex.Message);
                if (log.IsErrorEnabled) log.Error(Info, ex);
                throw ex;
            }
            return CalendarVoList;
        }
        public List<WorkLocationVo> QueryWorkLocation(String pUserId)
        {
            List<WorkLocationVo> WorkLocationVoList = new List<WorkLocationVo>();
            String Sql = "SELECT WORK_LOCATION_ID,WORK_LOCATION,START_DATE,UPPER(USER_ID) USER_ID" +
                         "  FROM RC_WORK_LOCATION_V WHERE USER_ID = UPPER('{0}')";
            Sql = String.Format(Sql, pUserId);
            try
            {
                DataTable DT = TCdb.RunSQL(Sql, "", GlobalVariables.DBConnectionString);
                if (DT.Rows.Count > 0)
                {
                    foreach (DataRow row in DT.Rows)
                    {
                        WorkLocationVo wv = new WorkLocationVo();
                        wv.UserId = (row["USER_ID"] == DBNull.Value) ? string.Empty : row["USER_ID"].ToString();
                        wv.WorkLocationId = (row["WORK_LOCATION_ID"] == DBNull.Value) ? wv.WorkLocationId : Convert.ToInt32(row["WORK_LOCATION_ID"].ToString());
                        wv.WorkLocation = (row["WORK_LOCATION"] == DBNull.Value) ? string.Empty : row["WORK_LOCATION"].ToString();
                        wv.WorkLocationStartDate = (row["START_DATE"] == DBNull.Value) ? string.Empty : row["START_DATE"].ToString();
                        WorkLocationVoList.Add(wv);
                    }
                }
            }
            catch (Exception ex)
            {
                String Info = String.Concat("error：", MethodBase.GetCurrentMethod().DeclaringType.Name, "-", MethodBase.GetCurrentMethod().Name, "-", ex.Message);
                if (log.IsErrorEnabled) log.Error(Info, ex);
                throw ex;
            }
            return WorkLocationVoList;
        }
        public List<CalendarVo> QueryDailySum(String pUserId)
        {
            List<CalendarVo> CalendarVoList = new List<CalendarVo>();
            String Sql = "SELECT message_display, actual_day" + " FROM RC_CALENDAR_DAILY_SUM WHERE user_id = '{0}'";
            Sql = String.Format(Sql, pUserId);
            try
            {
                DataTable DT = TCdb.RunSQL(Sql, "", GlobalVariables.DBConnectionString);
                if (DT.Rows.Count > 0)
                {
                    foreach (DataRow row in DT.Rows)
                    {
                        CalendarVo cv = new CalendarVo();
                        cv.SumMessage = (row["message_display"] == DBNull.Value) ? string.Empty : row["message_display"].ToString();
                        cv.SumActualDate = (row["actual_day"] == DBNull.Value) ? string.Empty : row["actual_day"].ToString();
                        CalendarVoList.Add(cv);
                    }
                }
            }
            catch (Exception ex)
            {
                String Info = String.Concat("error：", MethodBase.GetCurrentMethod().DeclaringType.Name, "-", MethodBase.GetCurrentMethod().Name, "-", ex.Message);
                if (log.IsErrorEnabled) log.Error(Info, ex);
                throw ex;
            }
            return CalendarVoList;
        }
        public void DeleteDailySumZero(String pUserId)
        {
            String Sql = "delete from rc_calendar_daily_sum where user_id='{0}' and MESSAGE_DISPLAY=0";
            Sql = String.Format(Sql, pUserId);
            try
            {
                bool IsUpdate = TCdb.ExecuteSQL(Sql, GlobalVariables.DBConnectionString);
            }
            catch (Exception ex)
            {
                String Info = String.Concat("error：", MethodBase.GetCurrentMethod().DeclaringType.Name, "-", MethodBase.GetCurrentMethod().Name, "-", ex.Message);
                if (log.IsErrorEnabled) log.Error(Info, ex);
                throw ex;
            }
        }
        public String GetWorkIDStartDate(int CalendarId)
        {
            String val = String.Empty;
            String Sql = "SELECT TO_CHAR(START_DATE, 'YYYY/MM/DD') FROM RC_CALENDAR WHERE CALENDAR_ID ={0}";
            Sql = String.Format(Sql, CalendarId);
            try
            {
                DataTable DT = TCdb.RunSQL(Sql, "", GlobalVariables.DBConnectionString);
                if (DT.Rows.Count > 0)
                {
                    val = DT.Rows[0][0].ToString();
                }
            }
            catch (Exception ex)
            {
                String Info = String.Concat("error：", MethodBase.GetCurrentMethod().DeclaringType.Name, "-", MethodBase.GetCurrentMethod().Name, "-", ex.Message);
                if (log.IsErrorEnabled) log.Error(Info, ex);
                throw ex;
            }
            return val;
        }
        public String GetWorkIDEndDate(int CalendarId)
        {
            String val = String.Empty;
            String Sql = "SELECT TO_CHAR(END_DATE, 'YYYY/MM/DD') FROM RC_CALENDAR WHERE CALENDAR_ID ={0}";
            Sql = String.Format(Sql, CalendarId);
            try
            {
                DataTable DT = TCdb.RunSQL(Sql, "", GlobalVariables.DBConnectionString);
                if (DT.Rows.Count > 0)
                {
                    val = DT.Rows[0][0].ToString();
                }
            }
            catch (Exception ex)
            {
                String Info = String.Concat("error：", MethodBase.GetCurrentMethod().DeclaringType.Name, "-", MethodBase.GetCurrentMethod().Name, "-", ex.Message);
                if (log.IsErrorEnabled) log.Error(Info, ex);
                throw ex;
            }
            return val;
        }
    }
}