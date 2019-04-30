using DataAccess.DB;
//using System.Data.OracleClient;
using System;
using System.Data;
using System.Reflection;
using TimeCardDemo.common;

namespace TimeCardDemo.dao
{
    public class ChangePwdDao
    {
        private log4net.ILog log = log4net.LogManager.GetLogger(System.Reflection.MethodBase.GetCurrentMethod().DeclaringType);
        private Dac TCdb = new Dac(dbtype.Oracle);
        public bool CheckUser(String userId, String password)
        {
            bool Val = false;
            String Sql = "SELECT count(*) from RC_USER_MAIN where USER_ID='{0}' and USER_PWD='{1}'";
            Sql = String.Format(Sql, userId, password);
            try
            {
                DataTable DT = TCdb.RunSQL(Sql, "", GlobalVariables.DBConnectionString);
                if (DT.Rows.Count > 0)
                {
                    Val = DT.Rows[0][0].ToString().Equals("0") ? false : true;
                }
            }
            catch (Exception ex)
            {
                String Info = String.Concat("error：", MethodBase.GetCurrentMethod().DeclaringType.Name, "-", MethodBase.GetCurrentMethod().Name, "-", ex.Message);
                if (log.IsErrorEnabled) log.Error(Info, ex);
                throw ex;
            }
            return Val;
        }
        public void UpdatePwd(String password, String userId)
        {
            String Sql = "UPDATE RC_USER_MAIN set USER_PWD='{0}' WHERE USER_ID='{1}'";
            Sql = String.Format(Sql, password, userId);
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
    }
}