using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace TimeCardDemo
{
    public class CalendarEvent
    {
        public String id { get; set; }
        public String title { get; set; }
        public String description { get; set; } = String.Empty;
        public String start { get; set; }
        public String end { get; set; } = String.Empty;
        public bool allDay { get; set; }
        public bool editable { get; set; }
        public bool startEditable { get; set; }
        public bool durationEditable { get; set; }
        public String className { get; set; }
        public String color { get; set; } = String.Empty;
    }
}