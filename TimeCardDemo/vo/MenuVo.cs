using System;
using System.Collections.Generic;

namespace TimeCardDemo.vo
{
    public class MenuVo
    {
        public String FunctionId { get; set; }
        public String FunctionName { get; set; }
        public String FunctionPath { get; set; }
        public String MenuName { get; set; }
        public List<MenuVo> FunctionList { get; set; }
    }
}