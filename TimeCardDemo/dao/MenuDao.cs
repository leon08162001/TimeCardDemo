using DataAccess.DB;
//using System.Data.OracleClient;
using System;
using System.Collections.Generic;
using System.Data;
using System.Reflection;
using TimeCardDemo.common;
using TimeCardDemo.vo;

namespace TimeCardDemo.dao
{
    public class MenuDao
    {
        private log4net.ILog log = log4net.LogManager.GetLogger(System.Reflection.MethodBase.GetCurrentMethod().DeclaringType);
        private Dac TCdb = new Dac(dbtype.Oracle);
        public List<MenuVo> GetMenuList(String userId)
        {
            List<MenuVo> MenuVoList = new List<MenuVo>();
            String Sql = "SELECT MM.MENU_ID ,MM.MENU_NAME ,MM.SEQ_NUM ,MM.FUNCTION_ID ,US.FUNCTION_PATH,MM.PARENT_MENU ,US.USER_ID,US.GROUP_ID" +
                         " FROM (SELECT DISTINCT GP.FUNCTION_ID, UG.USER_ID,FM.ASPX_FUNCTION_PATH FUNCTION_PATH,GP.GROUP_ID FROM RC_USER_GROUP UG ,RC_GROUP_PRIV GP ," + 
                         " RC_FUNCTION_MAIN FM WHERE UG.GROUP_ID = GP.GROUP_ID AND FM.FUNCTION_ID = GP.FUNCTION_ID) US,RC_MENU_MAIN MM" +
                         " WHERE MM.FUNCTION_ID = US.FUNCTION_ID(+) AND (UPPER(US.USER_ID) = UPPER('{0}') OR US.USER_ID IS NULL)" +
                         " AND US.FUNCTION_PATH is not null ORDER BY SEQ_NUM";
            Sql = String.Format(Sql, userId);
            try
            {
                DataTable DT = TCdb.RunSQL(Sql, "", GlobalVariables.DBConnectionString);
                if (DT.Rows.Count > 0)
                {
                    foreach (DataRow row in DT.Rows)
                    {
                        MenuVo mv = new MenuVo();
                        if(row["FUNCTION_ID"] == DBNull.Value)
                        {
                            mv.MenuName = (row["MENU_NAME"] == DBNull.Value) ? string.Empty : row["MENU_NAME"].ToString();
                            mv.FunctionList = GetFunction(userId, Convert.ToInt32(row["MENU_ID"].ToString()));
                        }
                        else
                        {
                            mv.MenuName = (row["MENU_NAME"] == DBNull.Value) ? string.Empty : row["MENU_NAME"].ToString();
                            mv.FunctionId= (row["FUNCTION_ID"] == DBNull.Value) ? string.Empty : row["FUNCTION_ID"].ToString();
                            mv.FunctionPath = GetFunctionPath(Convert.ToInt32(row["FUNCTION_ID"].ToString()));
                        }
                        MenuVoList.Add(mv);
                    }
                }
            }
            catch (Exception ex)
            {
                String Info = String.Concat("error：", MethodBase.GetCurrentMethod().DeclaringType.Name, "-", MethodBase.GetCurrentMethod().Name, "-", ex.Message);
                if (log.IsErrorEnabled) log.Error(Info, ex);
                throw ex;
            }
            return MenuVoList;
        }
        public List<MenuVo> GetFunction(String userId, int menuId)
        {
            List<MenuVo> MenuVoList = new List<MenuVo>();
            String Sql = "SELECT DISTINCT RFM.FUNCTION_ID FUNCTION_ID,RFM.FUNCTION_NAME, RFM.ASPX_FUNCTION_PATH FUNCTION_PATH" +
                         " FROM RC_FUNCTION_MAIN RFM, RC_MENU_MAIN RMM, RC_GROUP_PRIV RGP,(SELECT DISTINCT GP.FUNCTION_ID," +
                         " UG.USER_ID, FM.ASPX_FUNCTION_PATH FUNCTION_PATH, GP.GROUP_ID FROM RC_USER_GROUP UG, RC_GROUP_PRIV GP, RC_FUNCTION_MAIN FM" +
                         " WHERE UG.GROUP_ID = GP.GROUP_ID AND FM.FUNCTION_ID = GP.FUNCTION_ID) US" +
                         " WHERE RMM.FUNCTION_ID = RFM.FUNCTION_ID" +
                         " AND RMM.PARENT_MENU = {0}" +
                         " AND RGP.FUNCTION_ID = RFM.FUNCTION_ID" +
                         " AND RGP.FUNCTION_ID = US.FUNCTION_ID" +
                         " AND UPPER(US.USER_ID) = UPPER('{1}')" +
                         " ORDER BY RFM.FUNCTION_ID";
            Sql = String.Format(Sql, menuId, userId);
            try
            {
                DataTable DT = TCdb.RunSQL(Sql, "", GlobalVariables.DBConnectionString);
                if (DT.Rows.Count > 0)
                {
                    foreach (DataRow row in DT.Rows)
                    {
                        MenuVo mv = new MenuVo();
                        mv.FunctionId = (row["FUNCTION_ID"] == DBNull.Value) ? mv.FunctionId : row["FUNCTION_ID"].ToString();
                        mv.FunctionName = (row["FUNCTION_NAME"] == DBNull.Value) ? string.Empty : row["FUNCTION_NAME"].ToString();
                        mv.FunctionPath = (row["FUNCTION_PATH"] == DBNull.Value) ? string.Empty : row["FUNCTION_PATH"].ToString();
                        MenuVoList.Add(mv);
                    }
                }
            }
            catch (Exception ex)
            {
                String Info = String.Concat("error：", MethodBase.GetCurrentMethod().DeclaringType.Name, "-", MethodBase.GetCurrentMethod().Name, "-", ex.Message);
                if (log.IsErrorEnabled) log.Error(Info, ex);
                throw ex;
            }
            return MenuVoList;
        }

        public String GetFunctionPath(int functionId)
        {
            String Val = String.Empty;
            String Sql = "SELECT RFM.ASPX_FUNCTION_PATH FUNCTION_PATH FROM RC_FUNCTION_MAIN RFM WHERE RFM.FUNCTION_ID = {0}";
            Sql = String.Format(Sql, functionId);
            try
            {
                DataTable DT = TCdb.RunSQL(Sql, "", GlobalVariables.DBConnectionString);
                if (DT.Rows.Count > 0)
                {
                    foreach (DataRow row in DT.Rows)
                    {
                        Val = (row["FUNCTION_PATH"] == DBNull.Value) ? string.Empty : row["FUNCTION_PATH"].ToString();
                    }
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
    }
}