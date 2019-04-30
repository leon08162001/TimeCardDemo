using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Data.SqlClient;
using System.Data.OracleClient;

namespace DataAccess.Utility
{
    public class DBConnection
    {
        /// <summary>
        /// 取得SQL Server解密後的連線字串
        /// </summary>
        /// <param name="EncryptConnString">加密的連線字串</param>
        /// <returns></returns>
        public static string GetSqlServerPlainConnString(string EncryptConnString)
        {
            SqlConnectionStringBuilder SCSB = new SqlConnectionStringBuilder(EncryptConnString);
            SCSB.DataSource = DecEncCode.AESDecrypt(SCSB.DataSource);
            SCSB.UserID = DecEncCode.AESDecrypt(SCSB.UserID);
            SCSB.Password = DecEncCode.AESDecrypt(SCSB.Password);
            SCSB.InitialCatalog = DecEncCode.AESDecrypt(SCSB.InitialCatalog);
            return SCSB.ToString();
        }
        /// <summary>
        /// 取得Oracle解密後的連線字串
        /// </summary>
        /// <param name="EncryptConnString">加密的連線字串</param>
        /// <returns></returns>
        public static string GetOraclePlainConnString(string EncryptConnString)
        {
            StringBuilder SB = new StringBuilder();
            string[] ConnStr = EncryptConnString.Split(new char[] { ';' });
            foreach (string ConKeyWord in ConnStr)
            {
                if (ConKeyWord.Contains("="))
                {
                    string LeftWord = "";
                    string RightWord = "";
                    string[] WholeKeyWord = ConKeyWord.Split(new char[] { '=' });
                    if (WholeKeyWord.Length == 2)
                    {
                        LeftWord = WholeKeyWord[0];
                        RightWord = DecEncCode.AESDecrypt(WholeKeyWord[1]);
                    }
                    else if (WholeKeyWord.Length > 2)
                    {
                        LeftWord = WholeKeyWord[0];
                        string RightEncryptWord = "";
                        for (int i = 1; i < WholeKeyWord.Length; i++)
                        {
                            if (WholeKeyWord[i] != "")
                            {
                                RightEncryptWord += WholeKeyWord[i];
                            }
                            else
                            {
                                RightEncryptWord += "=";
                            }
                        }
                        RightWord = DecEncCode.AESDecrypt(RightEncryptWord);
                    } 
                    SB.AppendFormat("{0}={1};", LeftWord, RightWord);
                }
            }
            return SB.ToString();
        }
    }
}
