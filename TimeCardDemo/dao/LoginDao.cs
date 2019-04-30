using DataAccess.DB;
//using System.Data.OracleClient;
using System;
using System.Data;
using System.Reflection;
using TimeCardDemo.common;
using TimeCardDemo.vo;

namespace TimeCardDemo.dao
{
    public class LoginDao
    {
        private log4net.ILog log = log4net.LogManager.GetLogger(System.Reflection.MethodBase.GetCurrentMethod().DeclaringType);
        private Dac TCdb = new Dac(dbtype.Oracle);
        public LoginVo CheckUserLogin(String userId, String password)
        {
            LoginVo lv = new LoginVo();
            String Sql = "SELECT USER_ID,FIRST_NAME,EMPLOYEE_ID FROM RC_USER_MAIN" +
                         " WHERE UPPER(USER_ID) = UPPER('{0}')  AND USER_PWD = '{1}' and rownum = 1 AND end_date is null";
            Sql = String.Format(Sql, userId, password);
            try
            {
                DataTable DT = TCdb.RunSQL(Sql, "", GlobalVariables.DBConnectionString);
                if (DT.Rows.Count > 0)
                {
                    foreach (DataRow row in DT.Rows)
                    {
                        lv.UserId= (row["USER_ID"] == DBNull.Value) ? string.Empty : row["USER_ID"].ToString();
                        lv.UserName = (row["FIRST_NAME"] == DBNull.Value) ? string.Empty : row["FIRST_NAME"].ToString();
                        lv.EmployeeID= (row["EMPLOYEE_ID"] == DBNull.Value) ? -1 : Convert.ToInt32(row["EMPLOYEE_ID"].ToString());
                        lv.IsLoginOk = true;
                    }
                }
                else
                {
                    lv.IsLoginOk = false;
                }
            }
            catch (Exception ex)
            {
                String Info = String.Concat("error：", MethodBase.GetCurrentMethod().DeclaringType.Name, "-", MethodBase.GetCurrentMethod().Name, "-", ex.Message);
                if (log.IsErrorEnabled) log.Error(Info, ex);
                throw ex;
            }
            return lv;
        }
    }
}