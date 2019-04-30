using DataAccess.Utility;
using System;
using System.Configuration;
using System.Reflection;

namespace TimeCardDemo.common
{
    public static class GlobalVariables
    {
        //Product資料庫
        public static String DBConnectionString = DBConnection.GetOraclePlainConnString(ConfigurationManager.ConnectionStrings["TIMECARD_ProdDB"].ConnectionString);
        //Develop資料庫
        //public static String DBConnectionString = DBConnection.GetOraclePlainConnString(ConfigurationManager.ConnectionStrings["TIMECARD_DevDB"].ConnectionString);
        public static String BuildVersion
        {
            get
            {
                String Version = Assembly.GetExecutingAssembly().GetName().Version.ToString();
                String NewVersion = Version.Substring(0, Version.LastIndexOf("."));
                return NewVersion;
            }
        }
    }
}