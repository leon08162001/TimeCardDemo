using System;

namespace TimeCardDemo.vo
{
    public class ProjectLovVo
    {
        public int ProjectId { get; set; } = 0;
        public String ProjectCode { get; set; }
        public String ProjectName { get; set; }
        public int CustomerId { get; set; } = 0;
        public String CustomerShortName { get; set; }
    }
}