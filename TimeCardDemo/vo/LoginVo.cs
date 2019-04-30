using System;

namespace TimeCardDemo.vo
{
    public class LoginVo
    {
        public String UserId { get; set; }
        public String UserName { get; set; }
        public int EmployeeID { get; set; } = 0;
        public bool IsLoginOk { get; set; } = false;
    }
}