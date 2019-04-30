using System;

namespace TimeCardDemo.vo
{
    public class CalendarVo
    {
        public String UserId {get; set; }
        public String ModuleCode { get; set; }
        public int CalendarId { get; set; } = 0;
        public int ProjectId { get; set; } = 0;
        public String Project { get; set; }
        public String Job { get; set; }
        public String JobTypeCode { get; set; }
        public String EventContext { get; set; }
        public String StartDate { get; set; }
        public String EndDate { get; set; }
        public String SumMessage { get; set; }
        public String SumActualDate { get; set; }
    }
}