<%@ Page Title="工作日誌" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="WorkCalendar.aspx.cs" Inherits="TimeCardDemo.web.WorkCalendar" %>

<%@ Import Namespace="TimeCardDemo.vo" %>
<%@ Import Namespace="System.Globalization" %>
<%@ Import Namespace="TimeCardDemo.common" %>

<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
    <link rel="stylesheet" type="text/css" href='<%= ResolveUrl("~/css/fullcalendar.min.css") %>' />
    <link rel="stylesheet" type="text/css" href='<%= ResolveUrl("~/css/fullcalendar.print.min.css") %>' media="print" />
    <link rel="stylesheet" type="text/css" href='<%= ResolveUrl("~/css/jquery-ui.css") %>' />
    <link rel="stylesheet" type="text/css" href='<%= ResolveUrl("~/css/jquery-ui-timepicker-addon.css") %>' />
    <link rel="stylesheet" type="text/css" href='<%= ResolveUrl("~/css/jquery.qtip.min.css") %>' />

    <script src='<%= ResolveUrl("~/Scripts/moment.min.js") %>' type="text/javascript"></script>
    <script src='<%= ResolveUrl("~/Scripts/jquery-ui.custom.min.js") %>' type="text/javascript"></script>
    <script src='<%= ResolveUrl("~/Scripts/fullcalendar.min.js") %>' type="text/javascript"></script>
    <script src='<%= ResolveUrl("~/Scripts/jquery.qtip.min.js") %>' type="text/javascript"></script>
    <script src='<%= ResolveUrl("~/Scripts/jquery-ui.min.js") %>' type="text/javascript"></script>
    <script src='<%= ResolveUrl("~/Scripts/jquery.blockUI_calender.js") %>' type="text/javascript"></script>
    <script src='<%= ResolveUrl("~/Scripts/jquery-ui-timepicker-addon.js") %>' type="text/javascript"></script>
    <script src='<%= ResolveUrl("~/Scripts/jquery-ui-sliderAccess.js") %>' type="text/javascript"></script>
    <script src='<%= ResolveUrl("~/Scripts/jquery.contextmenu.r2.js") %>' type="text/javascript"></script>
    <!-- 右鍵選單功能 -->
    <!-- C# Code Start -->
    <%
        //request會呼叫Action，再由Action會對應到Form bean。
        //getAttribute裡的form bean要與struts-config.xml裡的大小寫一模一樣，
        //不然會抓到null，則到下一行就會出現error 500錯誤。
        String loginUserId = this.GetUserId();

        //get LOV List
        List<CustomerLovVo> customerTagLovList = this.GetCustomerTagLovList();
        List<ProjectLovVo> newProjectLovList = this.GetProjectLovList();
        List<String> newJobTypeCodeLovList = this.GetJobTypeCodeLovList();
        List<String> userLovList = this.GetUserLovList();
        List<ModuleLovVo> moduleLovList = this.GetModuleLovList();
        List<JobLovVo> newJobLovList = this.GetJobLovList();

        //Query Table List
        List<CalendarVo> calendarList = this.GetQueryCalendarList();
        List<WorkLocationVo> workLocationList = this.GetQueryWorkLocationList();
        List<CalendarVo> sumList = this.GetQuerySumList();

        ProjectLovVo vNewProjectVo = null;
        ProjectLovVo vUpdateProjectVo = null;
        CalendarVo vCalendarVo = null;
        WorkLocationVo vWorkLocationVo = null;
        CalendarVo sumVo = null;
        DateTime vStartDate;
        DateTime vEndDate;
        DateTime calStartDate = DateTime.Now;
        DateTime calEndDate = DateTime.Now;

    %>
    <!-- C# Code End -->
    <script type='text/javascript'>
        var vDeleteEventId = "";
        var currentMousePos = {
            x: -1,
            y: -1
        };

        function isElemOverDiv() {
            var trashEl = $('#trash');

            var ofs = trashEl.offset();

            var x1 = ofs.left;
            var x2 = ofs.left + trashEl.outerWidth(true);
            var y1 = ofs.top;
            var y2 = ofs.top + trashEl.outerHeight(true);

            if (currentMousePos.x >= x1 && currentMousePos.x <= x2 &&
                currentMousePos.y >= y1 && currentMousePos.y <= y2) {
                return true;
            }
            return false;
        }



        var calendar = null;
        var copiedEventObject = null;
        var updateCalEvent = null;
        var updateCalEventFirstFlag = "";
        var vQueryEditCalendarId = "";

        var vQueryEditProjectId = "";
        var vQueryEditModuleCode = "";
        var vQueryEditJob = "";
        var vQueryEditJobTypeCode = "";
        var vQueryEditEventContext = "";
        var vQueryEditStartDate = "";
        var vQueryEditEndDate = "";
        var vQueryEditUserId = "";

        var vTriggerEventArray = new Array(100); //記錄異動 or click過的event.id
        var vArrayCount = 0;
        var vEditable = true;
        //var vWorkLocationTheSameFlag = "";

        //異動過後的顏色與字型變化設定
        var vTriggerColor = "#cc3399";
        var vTriggerFontWeight = "blod";

        $(document).ready(function () {

            //判斷右上方所選的user是否與loginUser相同，如相同則允許「新增、修改、刪除」；反之只能「唯讀」!
            if ($("#tmpUserId").val() != '') {

                if ('<%=loginUserId%>' != $("#tmpUserId").val()) {
                    $("#updateProject").prop("disabled", true);
                    $("#updateModule").prop("disabled", true);  //Add "Module" Column
                    $("#updateJob").prop("disabled", true);
                    $("#updateJobTypeCode").prop("disabled", true);
                    $("#updateEventContext").prop("disabled", true);
                    $("#updateStartDate").prop("disabled", true);
                    $("#updateEndDate").prop("disabled", true);
                    $("#updateEventDelete").prop("disabled", true);
                    $("#updateEventSave").prop("disabled", true);
                    $("#copyToDate").prop("disabled", true);
                    vEditable = false;

                } else {
                    vEditable = true;

                }//if ('<%=loginUserId%>' != $("#tmpUserId").val())

            }//if ($("#tmpUserId").val() != null && $("#tmpUserId").val() != 'null')





            /* initialize the external events
            -----------------------------------------------------------------*/

            $('#external-events div.external-event').each(function () {

                // create an Event Object (http://arshaw.com/fullcalendar/docs/event_data/Event_Object/)
                // it doesn't need to have a start or end
                var eventObject = {
                    title: $.trim($(this).text()) // use the element's text as the event title
                };

                // store the Event Object in the DOM element so we can get to it later
                $(this).data('eventObject', eventObject);

                // make the event draggable using jQuery UI
                $(this).draggable({
                    zIndex: 999,
                    revert: true,      // will cause the event to go back to its
                    revertDuration: 0  //  original position after the drag
                });

            });


            /* initialize the calendar
            -----------------------------------------------------------------*/

            var date = new Date();
            var d = date.getDate();
            var m = date.getMonth();
            var y = date.getFullYear();

            calendar = $('#calendar').fullCalendar({
                header: {
                    left: 'prev,next today',
                    center: 'title',
                    right: 'month,agendaWeek,agendaDay'
                },
                selectable: vEditable,
                selectHelper: true,
                select: function (start, end, allDay) {

                    $("#projectTriggerType").val('new');

                    reset();

                    var pointY = start.year();
                    var pointM = start.month() + 1;  //1~12月
                    var pointD = start.date();

                    var newStartDate = document.getElementById("newStartDate");
                    newStartDate.value = pointY + "/" + pointM + "/" + pointD + " 10:00:00";

                    var newEndDate = document.getElementById("newEndDate");
                    newEndDate.value = pointY + "/" + pointM + "/" + pointD + " 18:00:00";

                    //pup視窗
                    $.blockUI({
                        message: $('#newEventBlock'),
                        css: { //設定message的大小
                            width: '600px',
                            height: '350px',
                            left: ($(window).width() - 500) / 2 + 'px',
                            top: ($(window).height() - 300) / 2 + 'px',
                            border: 'none'
                        }
                    }); // $.blockUI                                           

                },//function(start, end, allDay)

                eventMouseover: function (event, jsEvent, view) {
                    if (vEditable) {

                        $(this).contextMenu('rightMenu', {
                            bindings: {
                                'delete': function () {

                                    return rightMouseDelete(event);

                                    //畫面效果的remove
                                    $('#calendar').fullCalendar('removeEvents', event.id);

                                }//'delete': function(t)
                            } //bindings: 

                        });//$(this).contextMenu


                    }//if (vEditable)

                }, //function( event, jsEvent, view )
                editable: true,
                startEditable: true,
                durationEditable: true,
                eventClick: //點下事件後觸發的程式
                    function (calEvent, jsEvent, view) {
                        //alert('Event id: ' + calEvent.id);                                    
                        // alert('Event title: ' + calEvent.title);
                        //寫修改內容   

                        if (calEvent.className == "timeSheet") {
                            //TimeSheet Event
                            updateCalEvent = calEvent;
                            updateCalEventFirstFlag = "Y";

                            $("#projectTriggerType").val('update');
                            $("#updateCalendarId").val(calEvent.id);
                            queryUpdateCalendar();


                            //pup視窗

                            $.blockUI({
                                message: $('#updateEventBlock'),
                                // bindEvents : false,
                                //showOverlay : false,
                                css: { //設定message的大小
                                    width: '600px',
                                    height: '400px',
                                    left: ($(window).width() - 500) / 2 + 'px',
                                    top: ($(window).height() - 300) / 2 + 'px',
                                    border: 'none'
                                }
                            }); // $.blockUI
                        } //if (calEvent.className == "timeSheet")

                        // change the border color just for fun
                        /*vTriggerEventArray[vArrayCount] = calEvent.id;
                        vArrayCount++;
                       */
                        $(this).css('border-color', vTriggerColor);
                        $(this).css('background-color', vTriggerColor);
                        $(this).css('font-weight', vTriggerFontWeight);
                    },

                droppable: vEditable, // this allows things to be dropped onto the calendar !!!
                drop: function (date, allDay) { // this function is called when something is dropped
                    //由external-dragging(Work Location)拖曳到calendar會觸發的事件

                    // retrieve the dropped element's stored Event Object
                    var originalEventObject = $(this).data('eventObject');

                    // we need to copy it, so that multiple events don't have a reference to the same object
                    copiedEventObject = $.extend({}, originalEventObject); //全域變數

                    // assign it the date that was reported

                    copiedEventObject.color = '#3366CC';
                    copiedEventObject.start = date;
                    copiedEventObject.allDay = allDay;
                    copiedEventObject.className = 'workLocation';

                    //DB update START_DATE & END_DATE
                    insertWorkLocation(copiedEventObject);
                },

                eventDrop: function (event, dayDelta, minuteDelta, allDay, revertFunc, jsEvent, ui, view) {
                    //拖曳後的新日期       
                    if (event.className[0] == "workLocation") {
                        afterDropWorkLocationUpdate(event);
                    } else {
                        afterDropEventUpdate(event);
                    }//if (allDay)
                },
                eventRender: function (event, element) {
                    if (event.description) {
                        element.find('.fc-title').append("<br/>" + event.description);
                        element.qtip({
                            content: event.description,
                            hide: { when: { event: 'mouseout mouseleave unfocus' }, fixed: true, delay: 100 },
                            position: {
                                my: 'top left', //my:是指三角的位置 at:是在提示在组件的相对位置（top 上 bottom下  ）（ left左 right右center中）两组配合使用
                                at: 'bottom left',
                            }
                        });
                    }
                },
                events: [
        //SUM LIST
        <% if (sumList != null)
        {
            for (int i = 0; i < sumList.Count; i++)
            {
                sumVo = new CalendarVo();
                sumVo = (CalendarVo)sumList[i];
                vStartDate = DateTime.ParseExact(sumVo.SumActualDate, "yyyy/M/d tt hh:mm:ss", new CultureInfo("zh-TW", true));
                calStartDate = vStartDate;

                if ((i < sumList.Count - 1) || (sumList.Count > 0))
                {
                %>
                    {
                        id: 'w' +<%=sumVo.SumMessage%>,
                        title: '<%=sumVo.SumMessage%>',
                        start: new Date(<%=calStartDate.Year%>, <%=calStartDate.Month-1%>, <%=calStartDate.Day%>),
                allDay: true,
                    editable: false,
                        startEditable: false,
                            durationEditable: false,
                                className: 'dailySum',
                                    color: '#FF0000'
        },
                <%
        }
        else
        {
                %>              
            {
                id: 'w' +<%=sumVo.SumMessage%>,
                        title: '<%=sumVo.SumMessage%>',
                        start: new Date(<%=calStartDate.Year%>, <%=calStartDate.Month-1%>, <%=calStartDate.Day%>),
                allDay: true,
                editable: false,
                startEditable: false,
                durationEditable: false,
                className: 'dailySum',
                color: '#FF0000'
            }
                <%
                }
            }
        }
        %>
        //Work Location original event
        <% if (workLocationList != null)
        {
            for (int i = 0; i < workLocationList.Count; i++)
            {

                vWorkLocationVo = new WorkLocationVo();
                vWorkLocationVo = (WorkLocationVo)workLocationList[i];
                vStartDate = DateTime.ParseExact(vWorkLocationVo.WorkLocationStartDate, "yyyy/M/d tt hh:mm:ss", new CultureInfo("zh-TW", true));

                calStartDate = vStartDate;
                if ((i < workLocationList.Count - 1) || (calendarList.Count > 0))
                {
                %>
                    {
                id: 'w' +<%=vWorkLocationVo.WorkLocationId%>,
                        title: '<%=vWorkLocationVo.WorkLocation%>',
                        start: new Date(<%=calStartDate.Year%>, <%=calStartDate.Month-1%>, <%=calStartDate.Day%>),
                allDay: true,
                editable: vEditable,
                startEditable: vEditable,
                durationEditable: vEditable,
                className: 'workLocation',
                color: '#3366CC'
            },
                 <%
        }
        else
        {
                %>              
            {
                id: 'w' +<%=vWorkLocationVo.WorkLocationId%>,
                        title: '<%=vWorkLocationVo.WorkLocation%>',
                        start: new Date(<%=calStartDate.Year%>, <%=calStartDate.Month-1%>, <%=calStartDate.Day%>),
                allDay: true,
                editable: vEditable,
                startEditable: vEditable,
                durationEditable: vEditable,
                className: 'workLocation',
                color: '#3366CC'
            }
                <%
                }//if (i < workLocationList.size()-1)

            }//for(int i=0;i<workLocationList.size();i++)

        }//if (workLocationList != null)
        %>
        //Calendar original event
        <% if (calendarList != null)
        {
            for (int i = 0; i < calendarList.Count; i++)
            {
                vCalendarVo = new CalendarVo();
                vCalendarVo = (CalendarVo)calendarList[i];
                vStartDate = DateTime.ParseExact(vCalendarVo.StartDate, "yyyy-MM-dd HH:mm:ss", CultureInfo.InvariantCulture);
                vEndDate = DateTime.ParseExact(vCalendarVo.EndDate, "yyyy-MM-dd HH:mm:ss", CultureInfo.InvariantCulture);
                calStartDate = vStartDate;
                calEndDate = vEndDate;

                if (i < calendarList.Count - 1)
                {
                %>         
                    {
                id: <%=vCalendarVo.CalendarId%>,
                        title: '【' + '<%=vCalendarVo.Project%>' + '】',
                        description: decodeURIComponent('<%=vCalendarVo.EventContext%>'),
                        start: new Date(<%=calStartDate.Year%>, <%=calStartDate.Month-1%>, <%=calStartDate.Day%>, <%=calStartDate.Hour%>, <%=calStartDate.Minute%>),
                        end: new Date(<%=calEndDate.Year%>, <%=calEndDate.Month-1%>, <%=calEndDate.Day%>, <%=calEndDate.Hour%>, <%=calEndDate.Minute%>),
                allDay: false,
                editable: vEditable,
                startEditable: vEditable,
                durationEditable: vEditable,
                className: 'timeSheet'
            },
                <%
        }
        else
        {
                %>        
            {
                id: <%=vCalendarVo.CalendarId%>,
                        title: '【' + '<%=vCalendarVo.Project%>' + '】',
                        description: decodeURIComponent('<%=vCalendarVo.EventContext%>'),
                        start: new Date(<%=calStartDate.Year%>, <%=calStartDate.Month-1%>, <%=calStartDate.Day%>, <%=calStartDate.Hour%>, <%=calStartDate.Minute%>),
                        end: new Date(<%=calEndDate.Year%>, <%=calEndDate.Month-1%>, <%=calEndDate.Day%>, <%=calEndDate.Hour%>, <%=calEndDate.Minute%>),
                allDay: false,
                editable: vEditable,
                startEditable: vEditable,
                durationEditable: vEditable,
                className: 'timeSheet'
            }
                <%        
                }//if (i < calendarList.size())
            } // for(int i=0;i<calendarList.size();i++)
        } // if (calendarList != null)
        %>
            ]//events:
        });

        // 新事件的「確認」Button 
        //modified by Ivan @2015/12/17: 把function抽出來
        $("#newEventSave").click(click_newEventSave); // $("#newEventSave").click(function()
        function click_newEventSave() {
            var vNewProjectId = $('#newProject').val();
            var vNewProjectCode = $('#newProject option:selected').text().split(" - ", 1);  //抓取被畫面選定的那筆
            var vNewModuleCode = $('#newModule option:selected').text();
            var vNewJob = $('#newJob option:selected').text();
            var vNewJobTypeCode = $('#newJobTypeCode').val();
            var vNewContext = $('#newEventContext').val();
            var vNewStartDate = new Date($('#newStartDate').val());
            var vNewEndDate = new Date($('#newEndDate').val());

            if (vNewEndDate != null && vNewEndDate != "" && vNewStartDate != "") {
                if ((Date.parse(vNewStartDate)).valueOf() > (Date.parse(vNewEndDate)).valueOf()) {
                    alert("The start date later than end date, please check it!!");
                    $("#newEndDate").focus();
                    return; //跳出此function不執行後續的程式
                }
            }//if(vNewEndDate != null && vNewEndDate != "" && vNewStartDate != "")


            //ajax
            var url = "../ajax/CalendarAction.ashx?command=insertCalendar&newProject=" + vNewProjectId + "&newJob=" + vNewJob
                + "&newJobTypeCode=" + vNewJobTypeCode + "&newModuleCode=" + encodeURIComponent(vNewModuleCode) + "&newEventContext="
                + encodeURIComponent(vNewContext) + "&newStartDate=" + $('#newStartDate').val() + "&newEndDate=" + $('#newEndDate').val();

            if (window.XMLHttpRequest) {
                req = new XMLHttpRequest();
            } else if (window.ActiveXObject) {
                req = new ActiveXObject("Microsoft.XMLHTTP");
            }

            req.open("POST", url, true);        //用get的方式導到url
            //req.onreadystatechange = insertCallback; //當發生onreadystatechange事件時，就執行callback function，來取得WEB伺服器傳回的結果
            req.onreadystatechange = insertCallbackNew;
            req.send(null);

            $.unblockUI();// 跳開畫面
            //try {
            //    document.getElementById("command").value = "insertCalendar";
            //    document.forms[0].submit();
            //}
            //catch (e) {
            //    var error;
            //}
        }



        // 新事件的「取消」Button
        //modified by Ivan @2015/12/17 加confirm 
        $("#newEventCancel").click(function () {
            if (confirm('資料將不儲存，是否繼續')) {
                $.unblockUI(); // 跳開畫面
            } else {
                //do nothing
            }
        }); //$("#newEventCancel").click(function()

        // 修改的「存檔」Button
        $("#updateEventSave").click(function () {

            var vUpdateCalendarId = $('#updateCalendarId').val();

            var vUpdateProjectId = $('#updateProject').val();
            var vUpdateProjectCode = $('#updateProject option:selected').text().split(" - ", 1);  //抓取被畫面選定的那筆
            var vUpdateJob = $('#updateJob option:selected').text();
            var vUpdateModule = $('#updateModule option:selected').text();
            var vUpdateJobTypeCode = $('#updateJobTypeCode').val();
            var vUpdateContext = $('#updateEventContext').val();
            var vUpdateStartDate = new Date($('#updateStartDate').val().replace(/-/g, "/")); //.replace(/-/g,"/")→將-取代成/，因為jsp日期格式必須為/隔開(不可用-隔開)，否則無法轉型成日期
            var vUpdateEndDate = new Date($('#updateEndDate').val().replace(/-/g, "/"));

            if (vUpdateEndDate != null && vUpdateEndDate != "" && vUpdateStartDate != "") {
                if ((Date.parse(vUpdateStartDate)).valueOf() > (Date.parse(vUpdateEndDate)).valueOf()) {
                    alert("The start date later than end date, please check it!!");
                    $("#updateEndDate").focus();
                    return;
                }
            }

            //ajax
            var url = "../ajax/CalendarAction.ashx?command=updateCalendar&updateCalendarId=" + vUpdateCalendarId + "&updateProject=" + vUpdateProjectId + "&updateModule=" + vUpdateModule + "&updateJob=" + vUpdateJob + "&updateJobTypeCode=" + vUpdateJobTypeCode + "&updateEventContext=" + encodeURIComponent(vUpdateContext) + "&updateStartDate=" + $('#updateStartDate').val() + "&updateEndDate=" + $('#updateEndDate').val();

            if (window.XMLHttpRequest) {
                req = new XMLHttpRequest();
            } else if (window.ActiveXObject) {
                req = new ActiveXObject("Microsoft.XMLHTTP");
            }

            req.open("POST", url, true);        //用get的方式導到url
            //req.onreadystatechange = updateCallback; //當發生onreadystatechange事件時，就執行callback function，來取得WEB伺服器傳回的結果
            req.onreadystatechange = updateCallbackNew;
            req.send(null);
            /************************************************************************/
            //畫面效果的update
            updateCalEvent.title = '【' + vUpdateProjectCode + '】';
            updateCalEvent.start = new Date(vUpdateStartDate.getFullYear(),
                vUpdateStartDate.getMonth(),
                vUpdateStartDate.getDate(),
                vUpdateStartDate.getHours(),
                vUpdateStartDate.getMinutes());
            updateCalEvent.end = new Date(vUpdateEndDate.getFullYear(),
                vUpdateEndDate.getMonth(),
                vUpdateEndDate.getDate(),
                vUpdateEndDate.getHours(),
                vUpdateEndDate.getMinutes());

            updateCalEvent.allDay = false;
            updateCalEvent.description = vUpdateContext.replace(/\n/g, '<br/>');

            $('#calendar').fullCalendar('updateEvent', updateCalEvent);

            $.unblockUI(); // 跳開畫面
            //  try {
            //        document.getElementById("command").value = "updateCalendar";
            //        document.forms[0].submit();
            //  }
            //  catch (e) {
            //      var error;
            //}
        });//$("updateEventSave").click(function()

        //add by Ivan @2015/12/17
        $("#copyToDate").click(function () {
            var startTime = $('#updateStartDate').val().split(' ')[1];
            var endTime = $('#updateEndDate').val().split(' ')[1];
            var copyToWhichDate = $('#updateCopyToDate').val().split(' ')[0];

            if ($("#updateCopyToDate").val().trim()) {
                //set Data From 'Update' To 'New'
                $('#newProject').val($('#updateProject').val());
                $('#newProject option:selected').text($('#updateProject option:selected').text().split(" - ", 1));
                $('#newModule option:selected').text($('#updateModule option:selected').text());
                $('#newJob option:selected').text($('#updateJob option:selected').text());
                $('#newJobTypeCode').val($('#updateJobTypeCode').val());
                $('#newEventContext').val($('#updateEventContext').val());
                $('#newStartDate').val(copyToWhichDate + ' ' + startTime);
                $('#newEndDate').val(copyToWhichDate + ' ' + endTime);
                click_newEventSave();
            } else {
                alert('請選擇日期');
            }

        });
        // 修改的「取消」Button
        //modified by Ivan @2015/12/17 加confirm 
        $("#updateEventCancel").click(function () {
            if (confirm('資料將不更改，是否繼續')) {
                $.unblockUI(); // 跳開畫面
            } else {
                //do nothing
            }
        }); //$("#newEventCancel").click(function()

        // 修改的「刪除」Button
        $("#updateEventDelete").click(function () {

            if (confirm('是否確定刪除?')) {
                var vDeleteCalendarId = $('#updateCalendarId').val();
                //ajax
                var url = "../ajax/CalendarAction.ashx?command=deleteCalendar&deleteCalendarId=" + vDeleteCalendarId;

                if (window.XMLHttpRequest) {
                    req = new XMLHttpRequest();
                } else if (window.ActiveXObject) {
                    req = new ActiveXObject("Microsoft.XMLHTTP");
                }

                req.open("POST", url, true);        //用get的方式導到url
                //req.onreadystatechange = deleteCallback; //當發生onreadystatechange事件時，就執行callback function，來取得WEB伺服器傳回的結果
                req.onreadystatechange = deleteCallbackNew;
                req.send(null);
                /************************************************************************/
                //畫面效果的remove
                var vDeleteCalendarId = $('#updateCalendarId').val();

                $('#calendar').fullCalendar('removeEvents', vDeleteCalendarId);

                $.unblockUI(); // 跳開畫面
                //try {
                //    document.getElementById("command").value = "deleteCalendar";
                //    document.forms[0].submit();
                //}
                //catch (e) {
                //    var error;
                //}
            }//if (confirm('是否確定刪除?'))
        }); //$("#newEventCancel").click(function()




        //Date
        $("#newStartDate").datetimepicker({
            showOn: "focus", //both:不管遊標點選「input欄位 or 日曆小圖」，這二者都會被觸發並執行日曆功能
            gotoCurrent: true,
            changeMonth: true,
            changeYear: true,
            buttonImageOnly: true,
            buttonImage: "./images/cal.gif",
            dateFormat: "yy/mm/dd",
            timeFormat: "hh:mm:ss",
            hour: 9
        });


        $("#newEndDate").datetimepicker({
            showOn: "focus", //both:不管遊標點選「input欄位 or 日曆小圖」，這二者都會被觸發並執行日曆功能
            gotoCurrent: true,
            changeMonth: true,
            changeYear: true,
            buttonImageOnly: true,
            buttonImage: "./images/cal.gif",
            dateFormat: "yy/mm/dd",
            timeFormat: "hh:mm:ss",
            hour: 18
        });


        $("#updateStartDate").datetimepicker({
            showOn: "focus", //both:不管遊標點選「input欄位 or 日曆小圖」，這二者都會被觸發並執行日曆功能
            gotoCurrent: true,
            changeMonth: true,
            changeYear: true,
            buttonImageOnly: true,
            showMonthAfterYear: true,
            buttonImage: "./images/cal.gif",
            dateFormat: "yy/mm/dd",
            timeFormat: "hh:mm:ss",

        });


        $("#updateEndDate").datetimepicker({
            showOn: "focus", //both:不管遊標點選「input欄位 or 日曆小圖」，這二者都會被觸發並執行日曆功能
            gotoCurrent: true,
            changeMonth: true,
            changeYear: true,
            buttonImageOnly: true,
            showMonthAfterYear: true,
            buttonImage: "./images/cal.gif",
            dateFormat: "yy/mm/dd",
            timeFormat: "hh:mm:ss"
        });

        //add by Ivan @2015/12/17
        $("#updateCopyToDate").datetimepicker({
            showOn: "focus", //both:不管遊標點選「input欄位 or 日曆小圖」，這二者都會被觸發並執行日曆功能
            gotoCurrent: true,
            changeMonth: true,
            changeYear: true,
            buttonImageOnly: true,
            showMonthAfterYear: true,
            buttonImage: "./images/cal.gif",
            dateFormat: "yy/mm/dd",
            timeFormat: "hh:mm:ss"
        });

        var vProjectTriggerType = $("#projectTriggerType").val();
        if (vProjectTriggerType == "new" || vProjectTriggerType == '') {
            $('#newProject')[0].selectedIndex = 0;
            if ($('#newProject').val() != null) {
                projectChange($('#newProject').val());
            }
        } else if (vProjectTriggerType == "update") {
            if ($('#updateProject').val() != null) {
                projectChange($('#updateProject').val());
            }
        }
        
      
    });// $(document).ready(function() {



        function rightMouseDelete(deleteEvent) {

            var url = "";
            //var vDeleteEventId = "";

            if (deleteEvent.className == "workLocation") {
                vDeleteEventId = deleteEvent.id.substring(1, deleteEvent.id.length);
                url = "../ajax/CalendarAction.ashx?command=deleteWorkLocation&workLocationId=" + vDeleteEventId;
            } else if (deleteEvent.className == "timeSheet") {
                //timesheet
                vDeleteEventId = deleteEvent.id;
                url = "../ajax/CalendarAction.ashx?command=deleteCalendar&deleteCalendarId=" + vDeleteEventId;
            }
            else if (deleteEvent.className == "dailySum") {
                alert("工時無法直接刪除");
                return;
            }
            //if (deleteEvent.className == "workLocation")


            if (window.XMLHttpRequest) {
                req = new XMLHttpRequest();
            } else if (window.ActiveXObject) {
                req = new ActiveXObject("Microsoft.XMLHTTP");
            }

            req.open("POST", url, true);        //用get的方式導到url
            //req.onreadystatechange = updateCallback; //當發生onreadystatechange事件時，就執行callback function，來取得WEB伺服器傳回的結果
            req.onreadystatechange = updateCallbackNew;
            req.send(null);
            //try {
            //    if (deleteEvent.className == "workLocation") {
            //        document.getElementById("command").value = "deleteWorkLocation";
            //    }
            //    else if (deleteEvent.className == "timeSheet") {
            //        document.getElementById("command").value = "deleteCalendar";
            //    }
            //    document.forms[0].submit();
            //}
            //catch (e) {
            //    var error;
            //}

        }//function rightMouseDelete(deleteEvent)

        function insertWorkLocation(newEvent) {
            var vStartDateY = newEvent.start.year();
            var vStartDateM = newEvent.start.month() + 1;
            var vStartDateD = newEvent.start.date();
            var vStartDate = vStartDateY + "/" + vStartDateM + "/" + vStartDateD;

            //ajax      
            var url = "../ajax/CalendarAction.ashx?command=insertWorkLocation&workLocation=" + encodeURIComponent(newEvent.title) + "&workLocationStartDate=" + vStartDate;

            if (window.XMLHttpRequest) {
                req = new XMLHttpRequest();
            } else if (window.ActiveXObject) {
                req = new ActiveXObject("Microsoft.XMLHTTP");
            }

            req.open("GET", url, true);        //用get的方式導到url
            req.onreadystatechange = insertWorkLocationCallback; //當發生onreadystatechange事件時，就執行callback function，來取得WEB伺服器傳回的結果
            req.send(null);

        }//function insertWorkLocation

        function afterDropEventUpdate(newEvent) {

            var vStartDateY = newEvent.start.year();
            var vStartDateM = newEvent.start.month() + 1;
            var vStartDateD = newEvent.start.date();
            var vStartDateHH = newEvent.start.hours();
            var vStartDateMM = newEvent.start.minutes();
            var vStartDateSS = newEvent.start.seconds();
            var vStartDate = vStartDateY + "/" + vStartDateM + "/" + vStartDateD + " " + vStartDateHH + ":" + vStartDateMM + ":" + vStartDateSS;

            var vEndDateY = newEvent.end.year();
            var vEndDateM = newEvent.end.month() + 1;
            var vEndDateD = newEvent.end.date();
            var vEndDateHH = newEvent.end.hours();
            var vEndDateMM = newEvent.end.minutes();
            var vEndDateSS = newEvent.end.seconds();
            var vEndDate = vEndDateY + "/" + vEndDateM + "/" + vEndDateD + " " + vEndDateHH + ":" + vEndDateMM + ":" + vEndDateSS;


            //ajax
            var url = "../ajax/CalendarAction.ashx?command=updateCalendarDate&updateCalendarId=" + newEvent.id + "&updateStartDate=" + vStartDate + "&updateEndDate=" + vEndDate;

            if (window.XMLHttpRequest) {
                req = new XMLHttpRequest();
            } else if (window.ActiveXObject) {
                req = new ActiveXObject("Microsoft.XMLHTTP");
            }

            //req.open("GET", url, true);        //用get的方式導到url
            req.open("POST", url, true);
            req.onreadystatechange = updateCallbackNew; //當發生onreadystatechange事件時，就執行callback function，來取得WEB伺服器傳回的結果
            req.send(null);
            //try {
            //    document.getElementById("command").value = "updateCalendarDate";
            //    document.forms[0].submit();
            //}
            //catch (e) {
            //    var error;
            //}

        }//function afterDropEventUpdate

        function afterDropWorkLocationUpdate(newEvent) {

            var vStartDateY = newEvent.start.year();
            var vStartDateM = newEvent.start.month() + 1;
            var vStartDateD = newEvent.start.date();
            var vStartDate = vStartDateY + "/" + vStartDateM + "/" + vStartDateD;
            var vEventId = newEvent.id.substring(1, newEvent.id.length);


            //ajax
            var url = "../ajax/CalendarAction.ashx?command=updateWorkLocation&workLocationId=" + vEventId + "&workLocation=" + encodeURIComponent(newEvent.title) + "&workLocationStartDate=" + vStartDate;

            if (window.XMLHttpRequest) {
                req = new XMLHttpRequest();
            } else if (window.ActiveXObject) {
                req = new ActiveXObject("Microsoft.XMLHTTP");
            }

            req.open("GET", url, true);        //用get的方式導到url
            req.onreadystatechange = updateCallback; //當發生onreadystatechange事件時，就執行callback function，來取得WEB伺服器傳回的結果
            req.send(null);

        }//function afterDropWorkLocationUpdate

        function queryUpdateCalendar() {
            var vUpdateCalendarId = $("#updateCalendarId").val();
            var url = "../ajax/CalendarAction.ashx?command=queryUpdate&ajaxParamCol=calendarId&ajaxParamVal=" + vUpdateCalendarId;

            if (window.XMLHttpRequest) {
                req = new XMLHttpRequest();
            } else if (window.ActiveXObject) {
                req = new ActiveXObject("Microsoft.XMLHTTP");
            }

            req.open("GET", url, true);        //用get的方式導到url        
            req.onreadystatechange = updateEditCallback; //當發生onreadystatechange事件時，就執行callback function，來取得WEB伺服器傳回的結果
            req.send(null);
        }

        function insertWorkLocationCallback() {
            if (req.readyState == 4) {
                if (req.status == 200) {

                    var vResponseText = req.responseText;
                    var vWorkLocationId = vResponseText.split("#")[1];

                    if (vWorkLocationId == "error") {
                        alert("Insert Work Location Error!!");
                    } else {
                        //success               
                        $("#workLocationId").val('w' + vWorkLocationId);
                        copiedEventObject.id = 'w' + vWorkLocationId;

                        // render the event on the calendar
                        // the last `true` argument determines if the event "sticks" (http://arshaw.com/fullcalendar/docs/event_rendering/renderEvent/)
                        $('#calendar').fullCalendar('renderEvent', copiedEventObject, true);

                        // is the "remove after drop" checkbox checked?
                        if ($('#drop-remove').is(':checked')) {
                            // if so, remove the element from the "Draggable Events" list
                            $(this).remove();
                        }


                    }//if (vWorkLocationId == "error")

                } //if(req.status == 200)
                else if (req.status == 440) {
                    timeoutAlert();
                    window.location.replace("../login.aspx");
                }
            } //if (req.readyState==4)

        }//function insertWorkLocationCallback()

        function insertCallback() {
            var vNewProjectId = "";
            var vNewProjectCode = "";  //抓取被畫面選定的那筆
            var vNewModuleCode = "";
            var vNewJob = "";
            var vNewContext = "";
            var vNewStartDate = "";
            var vNewEndDate = "";


            if (req.readyState == 4) {
                if (req.status == 200) {

                    var vResponseText = req.responseText;
                    var vCalendarId = vResponseText.split("#")[1];


                    vNewProjectId = $('#newProject').val();
                    vNewProjectCode = $('#newProject option:selected').text().split(" - ", 1);  //抓取被畫面選定的那筆
                    vNewModuleCode = $('#newModule option:selected').text();
                    vNewJob = $('#newJob option:selected').text();
                    vNewContext = $('#newEventContext').val();
                    vNewStartDate = new Date($('#newStartDate').val());
                    vNewEndDate = new Date($('#newEndDate').val());

                    if (!vCalendarId) {
                        document.getElementById("command").value = "";
                        document.forms[0].submit();
                    } else if (vCalendarId == "error") {
                        alert("Insert Calendar Error!!");
                    } else {
                        //success
                        $("#newCalendarId").val(vCalendarId);

                        //在畫面上建立日期事件
                        calendar.fullCalendar('renderEvent',
                            {
                                id: vCalendarId,
                                title: '【' + vNewProjectCode + '】',
                                description: vNewContext.replace(/\n/g, '<br/>'),
                                start: new Date(vNewStartDate.getFullYear(),
                                    vNewStartDate.getMonth(),
                                    vNewStartDate.getDate(),
                                    vNewStartDate.getHours(),
                                    vNewStartDate.getMinutes()),

                                end: new Date(vNewEndDate.getFullYear(),
                                    vNewEndDate.getMonth(),
                                    vNewEndDate.getDate(),
                                    vNewEndDate.getHours(),
                                    vNewEndDate.getMinutes()),
                                allDay: false,
                                className: 'timeSheet'
                            },
                            true // make the event "stick"
                        ); // calendar.fullCalendar('renderEvent',

                    }//if (vCalendarId == "error")

                } //if(req.status == 200)
                else if (req.status == 440) {
                    timeoutAlert();
                    window.location.replace("../login.aspx");
                }
            } //if (req.readyState==4)

        }//function insertCallback()

        function insertCallbackNew() {
            var vNewProjectId = "";
            var vNewProjectCode = "";  //抓取被畫面選定的那筆
            var vNewModuleCode = "";
            var vNewJob = "";
            var vNewContext = "";
            var vNewStartDate = "";
            var vNewEndDate = "";


            if (req.readyState == 4) {
                if (req.status == 200) {

                    var vResponseText = req.responseText;
                    var vCalendarId = vResponseText.split("#")[1];


                    vNewProjectId = $('#newProject').val();
                    vNewProjectCode = $('#newProject option:selected').text().split(" - ", 1);  //抓取被畫面選定的那筆
                    vNewModuleCode = $('#newModule option:selected').text();
                    vNewJob = $('#newJob option:selected').text();
                    vNewContext = $('#newEventContext').val();
                    vNewStartDate = new Date($('#newStartDate').val());
                    vNewEndDate = new Date($('#newEndDate').val());

                    if (!vCalendarId) {
                        document.getElementById("command").value = "";
                        document.forms[0].submit();
                    } else if (vCalendarId == "error") {
                        alert("Insert Calendar Error!!");
                    } else {
                        //success
                        $("#newCalendarId").val(vCalendarId);

                        //在畫面上建立日期事件
                        //calendar.fullCalendar('renderEvent',
                        //    { 
                        //            id: vCalendarId,
                        //            title: '【' + vNewProjectCode + '】',
                        //            description: vNewContext.replace(/\n/g,'<br/>'),
                        //            start: new Date(vNewStartDate.getFullYear(), 
                        //                            vNewStartDate.getMonth(), 
                        //                            vNewStartDate.getDate(), 
                        //                            vNewStartDate.getHours(), 
                        //                            vNewStartDate.getMinutes()),

                        //              end: new Date(vNewEndDate.getFullYear(), 
                        //                            vNewEndDate.getMonth(), 
                        //                            vNewEndDate.getDate(), 
                        //                            vNewEndDate.getHours(), 
                        //                            vNewEndDate.getMinutes()),
                        //            allDay: false,
                        //            className: 'timeSheet'
                        //    },
                        //    true // make the event "stick"
                        //  ); // calendar.fullCalendar('renderEvent',

                        try {
                            var newEvents = JSON.parse(req.responseText);
                            $('#calendar').fullCalendar('removeEvents');
                            $('#calendar').fullCalendar('addEventSource', newEvents);
                            $('#calendar').fullCalendar('refetchEvents')
                        }
                        catch (e) {
                            alert(e.message);
                        }

                    }//if (vCalendarId == "error")

                } //if(req.status == 200)
                else if (req.status == 440) {
                    timeoutAlert();
                    window.location.replace("../login.aspx");
                }
            } //if (req.readyState==4)

        }

        function updateCallback() {
            if (req.readyState == 4) {
                if (req.status == 200) {

                    var vResponseText = req.responseText;
                    var vStatus = vResponseText.split("#")[1];
                    var vCommand = vResponseText.split("#")[0];

                    if (vStatus == "error") {
                        alert("Update Error!!");
                    }
                    //else {
                    //    if (vCommand.toUpperCase() == "deleteWorkLocation".toUpperCase()) {
                    //        deleteEvents(vDeleteEventId);
                    //    }
                    //}
                }
                else if (req.status == 440) {
                    timeoutAlert();
                    window.location.replace("../login.aspx");
                }
            }

        }//function updateCallback()

        function updateCallbackNew() {
            if (req.readyState == 4) {
                if (req.status == 200) {
                    var vResponseText = req.responseText;
                    var vStatus = vResponseText.split("#")[1];
                    var vCommand = vResponseText.split("#")[0];
                    if (vStatus == "error") {
                        alert("Update Error!!");
                    }
                    else {
                        try {
                            var newEvents = JSON.parse(req.responseText);
                            $('#calendar').fullCalendar('removeEvents');
                            $('#calendar').fullCalendar('addEventSource', newEvents);
                            $('#calendar').fullCalendar('refetchEvents')
                        }
                        catch (e) {
                            alert(e.message);
                        }
                    }
                }
                else if (req.status == 440) {
                    timeoutAlert();
                    window.location.replace("../login.aspx");
                }
            }
        }

        function updateEditCallback() {

            if (req.readyState == 4) {
                if (req.status == 200) {

                    var vResponseText = req.responseText;
                    var vAjaxParamCol = vResponseText.split("#")[0]; //ex: vUpdateCalendarId
                    var vAjaxParamVal = vResponseText.split("#")[1]; //ex: 1-=-1-=-1-=-PM-=-test-=-2013/01/01 13:00:00-=-2013/01/01 14:00:00
                    if (!vAjaxParamVal) {
                        document.getElementById("command").value = "";
                        document.forms[0].submit();
                    } else if (vAjaxParamVal == "error") {
                        alert("Update Edit Error!!");
                    } else {

                        vQueryEditCalendarId = vAjaxParamVal.split("-=-")[0];

                        vQueryEditProjectId = vAjaxParamVal.split("-=-")[1];
                        vQueryEditModuleCode = vAjaxParamVal.split("-=-")[2];
                        vQueryEditJob = vAjaxParamVal.split("-=-")[3];
                        vQueryEditJobTypeCode = vAjaxParamVal.split("-=-")[4];
                        vQueryEditEventContext = vAjaxParamVal.split("-=-")[5];
                        vQueryEditStartDate = vAjaxParamVal.split("-=-")[6].replace(/-/g, "/");
                        vQueryEditEndDate = vAjaxParamVal.split("-=-")[7].replace(/-/g, "/");
                        vQueryEditUserId = vAjaxParamVal.split("-=-")[8];

                        $("#updateEventContext").val(vQueryEditEventContext);
                        $("#updateStartDate").val(vQueryEditStartDate);
                        $("#updateEndDate").val(vQueryEditEndDate);
                        $("#updateCopyToDate").val(''); //add by Ivan @2015/12/17



                        //set Project LOV
                        $("#projectTriggerType").val('update');
                        //setProjectLov();
                        $("#updateProject").empty();

                 <%if (newProjectLovList != null)
        {
            for (int i = 0; i < newProjectLovList.Count; i++)
            {
                vUpdateProjectVo = new ProjectLovVo();
                vUpdateProjectVo = (ProjectLovVo)newProjectLovList[i];
                  %>
                    if (<%=vUpdateProjectVo.ProjectId%> == vQueryEditProjectId) {
                        $("#updateProject").append("<option value='<%=vUpdateProjectVo.ProjectId%>' selected><%=vUpdateProjectVo.ProjectName%></option>");
                    } else {
                        $("#updateProject").append("<option value='<%=vUpdateProjectVo.ProjectId%>'><%=vUpdateProjectVo.ProjectName%></option>");
                    }//if (projectId == vQueryEditProjectId)
                 <%
            }
        }
                 %>

                    //set Module LOV
                    //$("#updateProject").val(vQueryEditProjectId);
                    projectChange(vQueryEditProjectId);


                    //set Job LOV


                    //set JobType LOV
                 <%
        if (newJobTypeCodeLovList != null)
        {
                 %>
                    $("#updateJobTypeCode").empty();
                 <%

        for (int i = 0; i < newJobTypeCodeLovList.Count; i++)
        {

                 %> 

                    if ('<%=newJobTypeCodeLovList[i]%>' == vQueryEditJobTypeCode) {
                        $("#updateJobTypeCode").append("<option value='<%=newJobTypeCodeLovList[i]%>' selected><%=newJobTypeCodeLovList[i]%></option>");

                    } else {
                        $("#updateJobTypeCode").append("<option value='<%=newJobTypeCodeLovList[i]%>' ><%=newJobTypeCodeLovList[i]%></option>");
                    }
                 <%     

            }//for(int i=0;i<newJobTypeCodeLovList.size();i++)
        } //if (newJobTypeCodeLovList != null)      

                 %>

                    }//if (vAjaxParamVal == "error")

                } //if(req.status == 200)
                else if (req.status == 440) {
                    timeoutAlert();
                    window.location.replace("../login.aspx");
                }
            } //if (req.readyState==4)


        }//function updateEditCallback()




        function deleteCallback() {
            if (req.readyState == 4) {
                if (req.status == 200) {

                    var vResponseText = req.responseText;
                    var vStatus = vResponseText.split("#")[1];

                    if (vStatus == "error") {
                        alert("Delete Error!!");
                    }//if (vStatus == "error")


                } //if(req.status == 200)
                else if (req.status == 440) {
                    timeoutAlert();
                    window.location.replace("../login.aspx");
                }
            } //if (req.readyState==4)

        }//function deleteCallback()

        function deleteCallbackNew() {
            if (req.readyState == 4) {
                if (req.status == 200) {

                    var vResponseText = req.responseText;
                    var vStatus = vResponseText.split("#")[1];

                    if (vStatus == "error") {
                        alert("Delete Error!!");
                    }
                    else {
                        try {
                            var newEvents = JSON.parse(req.responseText);
                            $('#calendar').fullCalendar('removeEvents');
                            $('#calendar').fullCalendar('addEventSource', newEvents);
                            $('#calendar').fullCalendar('refetchEvents')
                        }
                        catch (e) {
                            alert(e.message);
                        }
                    }
                } //if(req.status == 200)
                else if (req.status == 440) {
                    timeoutAlert();
                    window.location.replace("../login.aspx");
                }
            } //if (req.readyState==4) 
        }

        function callbackLov() {

            if (req.readyState == 4) {
                if (req.status == 200) {
                    getAjaxData();

                } //if(req.status == 200)
                else if (req.status == 440) {
                    timeoutAlert();
                    window.location.replace("../login.aspx");
                }
            } //if (req.readyState==4)

        } //function callbackLov()


        function getAjaxData() {

            var vProjectTriggerType = $("#projectTriggerType").val();
            var vResponseText = req.responseText;
            var vAjaxParamCol = vResponseText.split("#")[0]; //ex: project
            var vAjaxParamVal = vResponseText.split("#")[1].split("==>"); //ex: 5-=-ASUS001-=-華碩Oracle

            if (vAjaxParamVal == "error") {
                alert("Set Project Lov Error!!");

            } else {

                if (vAjaxParamCol == "project") {

                    var projectId, projectCode, projectName;

                    if (vProjectTriggerType == "new") {
                        $("#newProject").empty();
                    } else {
                        $("#updateProject").empty();
                    }


                    for (var i in vAjaxParamVal) {

                        projectId = vAjaxParamVal[i].split("-=-")[0];
                        projectCode = vAjaxParamVal[i].split("-=-")[1];
                        projectName = vAjaxParamVal[i].split("-=-")[2];

                        if (vProjectTriggerType == "new") {
                            $("#newProject").append("<option value='" + projectId + "'>" + projectCode + "<\/option>");
                        } else {
                            //update

                            if ((projectId == vQueryEditProjectId) && (updateCalEventFirstFlag == "Y")) {
                                $("#updateProject").append("<option value='" + projectId + "' selected>" + projectCode + "<\/option>");
                                updateCalEventFirstFlag = "N";
                            } else {
                                $("#updateProject").append("<option value='" + projectId + "'>" + projectCode + "<\/option>");
                            }//if (projectId == vQueryEditProjectId)

                        }//if (vProjectTriggerType == 'new')

                    }//for (var i in vAjaxParamVal)

                }// if (vAjaxParamCol == "project")

            }//if (vAjaxParamVal == "error")

        } //function getAjaxData()


        function reset() {
            $("#newEventContext2").val('');
            $("#updateEventContext2").val('');
        //Reset newProject LOV
        <% 
        if (newProjectLovList != null)
        {
      %>
        $("#newProject").empty();
      <%   
        for (int i = 0; i < newProjectLovList.Count; i++)
        {
            vNewProjectVo = new ProjectLovVo();
            vNewProjectVo = (ProjectLovVo)newProjectLovList[i];
      %>
        $("#newProject").append("<option value='<%=vNewProjectVo.ProjectId%>'> <%=vNewProjectVo.ProjectName%><\/option>");
      <%  }
        }
      %>  

      //Reset newJobTypeCode
      <% 
        if (newJobTypeCodeLovList != null)
        {
      %>
        $("#newJobTypeCode").empty();
      <%   
        for (int i = 0; i < newJobTypeCodeLovList.Count; i++)
        {

      %>
        $("#newJobTypeCode").append("<option value='<%=newJobTypeCodeLovList[i]%>'><%=newJobTypeCodeLovList[i]%><\/option>");
      <%  }
        }
      %> 
            //Reset newEventContext
            $("#newEventContext").val('');
        }//function resetLov()


        function doChangeCalendar() {

            $("#tmpUserId").val($("#userIdLov").val());
            document.getElementById("command").value = "changeCalendar";
            document.forms[0].submit();
        }//function doChangeCalendar()


        function getWorkLocationTheSameFlag(pDate, pWorkLocation) {

            //ajax
            var url = "../ajax/CalendarAction.ashx?command=getWorkLocationTheSameFlag&tmpWorkLocationDate=" + pDate + "&tmpWorkLocation=" + encodeURIComponent(pWorkLocation);
            alert("url = " + url);
            if (window.XMLHttpRequest) {
                req = new XMLHttpRequest();
            } else if (window.ActiveXObject) {
                req = new ActiveXObject("Microsoft.XMLHTTP");
            }

            req.open("GET", url, true);        //用get的方式導到url
            req.onreadystatechange = getWorkLocationTheSameFlagCallback; //當發生onreadystatechange事件時，就執行callback function，來取得WEB伺服器傳回的結果
            req.send(null);

        }//function getWorkLocationTheSameFlag(pEventDate, pWorkLocation)


        function getWorkLocationTheSameFlagCallback() {

            if (req.readyState == 4) {
                if (req.status == 200) {

                    var vResponseText = req.responseText;
                    var vWorkTheSameFlag = vResponseText.split("#")[1];
                    alert("callback vWorkTheSameFlag = " + vWorkTheSameFlag);
                    if (vWorkTheSameFlag == "error") {
                        alert("Update Error!!");

                    } else {
                        $("#workLocationTheSameFlag").val(vWorkTheSameFlag);
                        alert("1 #workLocationTheSameFlag = " + $("#workLocationTheSameFlag").val());
                    }//if (vWorkTheSameFlag == "error")

                } //if(req.status == 200)
                else if (req.status == 440) {
                    timeoutAlert();
                    window.location.replace("../login.aspx");
                }
            } //if (req.readyState==4)


        }//function getWorkLocationTheSameFlagCallback()
        var httpRequest;
        //選擇project後，連動帶出module
        function projectChange(projectId) {
            //ajax      

            var newModule = document.getElementById("newModuleCode");
            var url = "../ajax/CalendarAction.ashx?command=queryModuleList&projectId=" + projectId;

            if (window.XMLHttpRequest) {
                req = new XMLHttpRequest();
            } else if (window.ActiveXObject) {
                req = new ActiveXObject("Microsoft.XMLHTTP");
            }

            req.open("GET", url, true);        //用get的方式導到url
            req.onreadystatechange = projectChangeData; //當發生onreadystatechange事件時，就執行callback function，來取得WEB伺服器傳回的結果
            req.send(null);
            changeStatus(projectId);
            //alert(1);
        }//function projectChange
        function changeStatus(projectId) {

            var moduleCode;
            var job;
            var jobType;
            var vProjectTriggerType = $("#projectTriggerType").val();
            if (vProjectTriggerType == "new" || vProjectTriggerType == '') {
                moduleCode = $('select[name="newModule"]').val();
                job = $('select[name="newJob"]').val();
                jobType = $('select[name="newJobTypeCode"]').val();



            } else if (vProjectTriggerType == "update") {
                moduleCode = $('select[name="updateModule"]').val();
                job = $('select[name="updateJob"]').val();
                jobType = $('select[name="updateJobTypeCode"]').val();
            }

            //ajax   

            var url2 = "../ajax/CalendarAction.ashx?command=queryModuleList2&projectId=" + projectId

            if (!(moduleCode == '' || moduleCode == null)) {
                url2 = url2 + "&moduleCode=" + moduleCode;
            }
            if (!(job == '' || job == null)) {
                url2 = url2 + "&job=" + job;
            }
            if (!(jobType == '' || jobType == null)) {
                url2 = url2 + "&jobType=" + jobType;
            }

            if (window.XMLHttpRequest) {
                httpRequest = new XMLHttpRequest();
            } else if (window.ActiveXObject) {
                httpRequest = new ActiveXObject("Microsoft.XMLHTTP");
            }

            httpRequest.open("GET", url2, true);        //用get的方式導到url

            httpRequest.onreadystatechange = projectChangeData2; //當發生onreadystatechange事件時，就執行callback function，來取得WEB伺服器傳回的結果

            httpRequest.send(null);
        }
        var module_name = {};
        //選擇project後，連動帶出module
        function projectChangeData() {
            var vProjectTriggerType = $("#projectTriggerType").val();

            if (req.readyState == 4) {
                if (req.status == 200) {
                    var vResponseText = req.responseText;
                    var vWorkLocationId = vResponseText.split("#")[1];
                    var len = vWorkLocationId.length;
                    var moduleDataArr = vWorkLocationId.substring(0, len - 2);

                    if (vWorkLocationId == "error") {
                        alert("Insert Work Location Error!!");
                    } else {
                        if (vProjectTriggerType == "new" || vProjectTriggerType == '') {
                            $("#newModule").empty();
                            $("#newJob").empty();
                            $('#newModule').append('<option value="" selected=\"selected\">-- Please Select --</option>');
                            $('#newJob').append('<option value="" selected=\"selected\">-- Please Select --</option>');
                        } else if (vProjectTriggerType == "update") {
                            $("#updateModule").empty();
                            $("#updateJob").empty();
                            $('#updateModule').append('<option value="" selected=\"selected\">-- Please Select --</option>');
                            $('#updateJob').append('<option value="" selected=\"selected\">-- Please Select --</option>');
                        }

                        //取得module的值，從後端送來是 [1, aa, 2, bb]，所以需要拆解取值
                        var dataArray = moduleDataArr.split(", ");
                        for (var i = 0; i < dataArray.length; i = i + 2) {
                            if (vProjectTriggerType == "new" || vProjectTriggerType == '') {
                                $('#newModule').append('<option value="' + dataArray[i] + '">' + dataArray[i + 1] + '</option>');
                            } else if (vProjectTriggerType == "update") {
                                $('#updateModule').append('<option value="' + dataArray[i] + '">' + dataArray[i + 1] + '</option>');
                            }
                            //設定module的name
                            module_name[dataArray[i]] = dataArray[i + 1];
                        } //end for (var i=0; i < dataArray.length; i=i+2)

                        if (dataArray != '') {
                            if (vProjectTriggerType == "new" || vProjectTriggerType == '') {
                                $('#newModule')[0].selectedIndex = 1; //當選擇project後，module要停在第一筆資料
                                moduleChange($('#newModule').val());
                                $('#moduleName').text(module_name[$('#newModule').val()]);
                                // $("#newEventContext2").val(vResponseText);
                            } else if (vProjectTriggerType == "update") {
                                if (vQueryEditModuleCode != '') {
                                    $('#updateModule').val(vQueryEditModuleCode);
                                    vQueryEditModuleCode = '';
                                } else {
                                    $('#updateModule')[0].selectedIndex = 1;
                                }
                                $('#moduleNameUpdate').text(module_name[$('#updateModule').val()]);
                                moduleChange($('#updateModule').val());
                                // $("#updateEventContext2").val(vResponseText);
                                //alert(5);
                                //changeStatus(projectId);
                            }
                        } else {
                            if (vProjectTriggerType == "new" || vProjectTriggerType == '') {
                                $('#newModule')[0].selectedIndex = 0;
                                $('#newJob')[0].selectedIndex = 0;
                                $('#moduleName').text('');
                                $('#jobName').text('');

                            } else if (vProjectTriggerType == "update") {
                                $('#updateModule')[0].selectedIndex = 0;
                                $('#updateJob')[0].selectedIndex = 0;
                                $('#moduleNameUpdate').text('');
                                $('#jobNameUpdate').text('');

                            }
                        }

                    } //end if (vWorkLocationId == "error"){
                }
                else if (req.status == 440) {
                    timeoutAlert();
                    window.location.replace("../login.aspx");
                }
            }
        }

        function projectChangeData2() {
            var vProjectTriggerType = $("#projectTriggerType").val();

            if (httpRequest.readyState == 4) {

                if (httpRequest.status == 200) {

                    var vResponseText = httpRequest.responseText;
                    var vWorkLocationId = vResponseText.split("#")[1];
                    var status = vResponseText.split("#")[0];
                    //alert(vResponseText);

                    if (vWorkLocationId == "error") {
                        alert("Insert Work Location Error!!");
                    } else {
                        if (vProjectTriggerType == "new") {
                            $("#newEventContext2").val(status);
                        } else if (vProjectTriggerType == "update") {
                            $("#updateEventContext2").val(status);
                        }


                    } //end if (vWorkLocationId == "error"){
                }
            }
        }



        var job_name = {};
        //選擇module後，連動帶出job
        function moduleChange(moduleCode) {
            var projectId;
            var vProjectTriggerType = $("#projectTriggerType").val();
            if (vProjectTriggerType == "new" || vProjectTriggerType == '') {
                projectId = $('select[name="newProject"]').val();
                $('#moduleName').text(module_name[moduleCode]);
            } else if (vProjectTriggerType == "update") {
                projectId = $('select[name="updateProject"]').val();
                $('#moduleNameUpdate').text(module_name[moduleCode]);
            }

            //ajax      
            var url = "../ajax/CalendarAction.ashx?command=queryJobList&moduleCode=" + encodeURIComponent(moduleCode) + "&projectId=" + projectId;

            if (window.XMLHttpRequest) {
                req = new XMLHttpRequest();
            } else if (window.ActiveXObject) {
                req = new ActiveXObject("Microsoft.XMLHTTP");
            }

            req.open("GET", url, true);        //用get的方式導到url
            req.onreadystatechange = moduleChangeData; //當發生onreadystatechange事件時，就執行callback function，來取得WEB伺服器傳回的結果
            req.send(null);
            //alert(2);
            changeStatus(projectId);


        }//function moduleChange



        //選擇module後，連動帶出job
        function moduleChangeData() {
            var vProjectTriggerType = $("#projectTriggerType").val();
            if (req.readyState == 4) {
                if (req.status == 200) {
                    var vResponseText = req.responseText;
                    var vWorkLocationId = vResponseText.split("#")[1];
                    var len = vWorkLocationId.length;
                    var jobDataArr = vWorkLocationId.substring(0, len - 2);

                    if (vWorkLocationId == "error") {
                        alert("Insert Work Location Error!!");
                    } else {
                        if (vProjectTriggerType == "new" || vProjectTriggerType == '') {
                            $("#newJob").empty();
                            $('#newJob').append('<option value="" selected=\"selected\">-- Please Select --</option>');
                        } else if (vProjectTriggerType == "update") {
                            $("#updateJob").empty();
                            $('#updateJob').append('<option value="" selected=\"selected\">-- Please Select --</option>');
                        }

                        var dataArray = jobDataArr.split(", ");
                        for (var i = 0; i < dataArray.length; i = i + 2) {
                            if (vProjectTriggerType == "new" || vProjectTriggerType == '') {
                                $('#newJob').append('<option value="' + dataArray[i] + '">' + dataArray[i] + '</option>');
                            } else if (vProjectTriggerType == "update") {
                                $('#updateJob').append('<option value="' + dataArray[i] + '">' + dataArray[i] + '</option>');
                            }

                            job_name[dataArray[i]] = dataArray[i + 1];
                        } //end for (var i=0; i < dataArray.length; i=i+2) 
                        if (dataArray != '') {
                            if (vProjectTriggerType == "new" || vProjectTriggerType == '') {
                                $('#newJob')[0].selectedIndex = 1;
                                $('#jobName').text(job_name[$('#newJob').val()]);
                            } else if (vProjectTriggerType == "update") {
                                if (vQueryEditJob != '') {
                                    $('#updateJob').val(vQueryEditJob);
                                    vQueryEditJob = '';
                                } else {
                                    $('#updateJob')[0].selectedIndex = 1;
                                }
                                $('#jobNameUpdate').text(job_name[$('#updateJob').val()]);
                                //alert(6);
                                doChangeStatus();
                            }
                        } else {
                            if (vProjectTriggerType == "new" || vProjectTriggerType == '') {
                                $('#newJob')[0].selectedIndex = 0;
                                $('#moduleName').text('');
                                $('#jobName').text('');
                            } else if (vProjectTriggerType == "update") {
                                $('#updateJob')[0].selectedIndex = 0;
                                $('#moduleNameUpdate').text('');
                                $('#jobNameUpdate').text('');
                            }
                        }

                    } //end if (vWorkLocationId == "error"){
                }
                else if (req.status == 440) {
                    timeoutAlert();
                    window.location.replace("../login.aspx");
                }
            }
        }


        function jobChange(programCode) {
            var vProjectTriggerType = $("#projectTriggerType").val();
            if (vProjectTriggerType == "new" || vProjectTriggerType == '') {
                $('#jobName').text(job_name[programCode]);
            } else if (vProjectTriggerType == "update") {
                $('#jobNameUpdate').text(job_name[programCode]);
            }
            doChangeStatus();
            //alert(3);

        }

        function doChangeStatus() {
            var projectId;
            var vProjectTriggerType = $("#projectTriggerType").val();
            if (vProjectTriggerType == "new" || vProjectTriggerType == '') {
                projectId = $('select[name="newProject"]').val();
            } else if (vProjectTriggerType == "update") {
                projectId = $('select[name="updateProject"]').val();
            }
            changeStatus(projectId);
        }
        function jobTypeChange() {
            var projectId;
            var vProjectTriggerType = $("#projectTriggerType").val();
            if (vProjectTriggerType == "new" || vProjectTriggerType == '') {
                projectId = $('select[name="newProject"]').val();
            } else if (vProjectTriggerType == "update") {
                projectId = $('select[name="updateProject"]').val();
            }
            //alert(4);
            changeStatus(projectId);
        }

        function doAddRadio(addTime) {
            var newStartDate = document.getElementById("newStartDate");
            var newEndDate = document.getElementById("newEndDate");
            var startDate = newStartDate.value.substring(0, newStartDate.value.length - 9);
            var endDate = newEndDate.value.substring(0, newEndDate.value.length - 9);
            if (addTime == "am") {
                newStartDate.value = startDate + " 09:00:00";
                newEndDate.value = endDate + " 12:00:00";
            } else if (addTime == "pm") {
                newStartDate.value = startDate + " 13:00:00";
                newEndDate.value = endDate + " 18:00:00";
            } else if (addTime == "allDate") {
                newStartDate.value = startDate + " 10:00:00";
                newEndDate.value = endDate + " 18:00:00";
            }
        }

        function doModifyadio(addTime) {
            var modifyStartDate = document.getElementById("updateStartDate");
            var modifyEndDate = document.getElementById("updateEndDate");
            var startDate = modifyStartDate.value.substring(0, modifyStartDate.value.length - 9);
            var endDate = modifyEndDate.value.substring(0, modifyEndDate.value.length - 9);
            if (addTime == "am") {
                modifyStartDate.value = startDate + " 09:00:00";
                modifyEndDate.value = endDate + " 12:00:00";
            } else if (addTime == "pm") {
                modifyStartDate.value = startDate + " 13:00:00";
                modifyEndDate.value = endDate + " 18:00:00";
            } else if (addTime == "allDate") {
                modifyStartDate.value = startDate + " 10:00:00";
                modifyEndDate.value = endDate + " 18:00:00";
            }
        }
        function deleteEvents(eventid) {
            $('#calendar').fullCalendar('removeEvents', eventid);
        }
        function timeoutAlert() {
            alert('您已超過10分鐘未在系統動作，已被系統自動登出，請重新登入！！！');
        }
    </script>
    <style type='text/css'>
        body {
            margin-top: 40px;
            text-align: center;
            font-size: 14px;
            font-family: "Lucida Grande",Helvetica,Arial,Verdana,sans-serif;
        }

        #wrap {
            width: 1100px;
            margin: 0 auto;
        }

        #external-events {
            float: left;
            width: 150px;
            padding: 0 10px;
            border: 1px solid #ccc;
            background: #eee;
            text-align: left;
        }

            #external-events h4 {
                font-size: 16px;
                margin-top: 0;
                padding-top: 1em;
            }

        .external-event { /* try to mimick the look of a real event */
            margin: 10px 0;
            padding: 2px 4px;
            background: #3366CC;
            color: #fff;
            font-size: .85em;
            cursor: pointer;
        }

        #external-events p {
            margin: 1.5em 0;
            font-size: 11px;
            color: #666;
        }

            #external-events p input {
                margin: 0;
                vertical-align: middle;
            }

        #calendar {
            float: right;
            width: 900px;
        }


        #calendar {
            padding-left: 3%;
            float: left;
            width: 95%;
        }

        .tdLable {
            width: 25%;
            text-align: right;
            font-weight: bold;
        }

        .tdInput {
            width: 25%;
            text-align: left;
            padding-left: 5%;
        }

        select:focus,
        textarea:focus,
        input:focus {
            border: 2px double rgb(0,173,255);
        }
    </style>
    <%--<form id="calendarForm" name="calendarForm" runat="server">--%>
    <input type="hidden" name="command" id="command" clientidmode="static" runat="server" />
    <input type="hidden" name="projectTriggerType" id="projectTriggerType" clientidmode="static" runat="server" />
    <input type="hidden" name="workLocationId" id="workLocationId" clientidmode="static" runat="server" />
    <input type="hidden" name="workLocation" id="workLocation" clientidmode="static" runat="server" />
    <input type="hidden" name="workLocationStartDate" id="workLocationStartDate" clientidmode="static" runat="server" />
    <input type="hidden" name="tmpUserId" id="tmpUserId" clientidmode="static" runat="server" />
    <input type="hidden" name="workLocationTheSameFlag" id="workLocationTheSameFlag" clientidmode="static" runat="server" />
    <asp:ScriptManager ID="ScriptManager1" ClientIDMode="static" runat="server" />
    <table id="mainTable" width="100%" border="0" cellpadding="0" cellspacing="0">
        <tr>
            <td rowspan="2" valign="top" width="10%">
                <!-- 工作地點畫面 -->
                <table id="workLocationTable" width="100%" border="0" cellpadding="0" cellspacing="0">
                    <tr>
                        <td>&nbsp;</td>
                    </tr>
                    <tr>
                        <td valign="top" width="5%">
                            <div id='external-events'>
                                <h4>Work Location</h4>
                                <%  
                                    if (this.GetCustomerTagLovList() != null)
                                    {
                                        for (int i = 0; i < this.GetCustomerTagLovList().Count; i++)
                                        {
                                            CustomerLovVo vCustomerTagVo = new CustomerLovVo();
                                            vCustomerTagVo = (CustomerLovVo)this.GetCustomerTagLovList()[i];
                                %>
                                <div id='location' class='external-event'><%=vCustomerTagVo.EndCustomerName%></div>

                                <%
                                        } //for(int i=0;i<customerTagLovList.size();i++){
                                    }//if (customerTagLovList != null)
                                %>
                                <div id='location' class='external-event'>HOME</div>

                            </div>
                        </td>
                    </tr>

                </table>
                <!-- <table id="workLocationTable" width="80%" align="center" >  -->
            </td>
            <td>
                <!-- User選單 Start-->
                <table id="userTable" width="100%" style="padding-right: 1.5%">
                    <tr>
                        <td align="left">Version: <%= GlobalVariables.BuildVersion %> </td>
                        <td align="right">
                            <select id="userIdLov" name="userIdLov" onchange="doChangeCalendar()">
                                <%if (this.GetUserLovList() != null)
                                    {

                                        String checkUserId = "";

                                        if (String.IsNullOrEmpty(tmpUserId.Value))
                                        {
                                            checkUserId = this.GetUserId();
                                        }
                                        else
                                        {
                                            checkUserId = tmpUserId.Value;
                                        }
                                        //System.out.println("getTmpUserId="+myForm.getTmpUserId() );
                                        //System.out.println("getUserId="+myForm.getUserId());
                                        // System.out.println("----checkUserId="+checkUserId+"--------");
                                        for (int i = 0; i < this.GetUserLovList().Count; i++)
                                        {

                                %>
                                <option value="<%=this.GetUserLovList()[i]%>" <%=this.GetUserLovList()[i].Equals(checkUserId)?"selected":""%>><%=this.GetUserLovList()[i]%></option>
                                <%
                                        }
                                    }
                                %>
                            </select>
                        </td>
                    </tr>
                </table>
                <!-- User選單 End-->
            </td>
        </tr>
        <tr>
            <td>
                <div id='calendar'></div>
            </td>
        </tr>
    </table>
    <!-- <table id="mainTable" border="1"> -->
    <!-- 日曆主畫面(新增事件畫面) Start-->
    <div id="newEventBlock" style="display: none">
        <input type="hidden" id="newCalendarId" name="newCalendarId">
        <input type="hidden" id="readyType" name="readyType" value="readyNew">
        <table id="newEventTable">
            <tr>
                <td class="tdLable">
                    <label>Project: </label>
                </td>
                <td class="tdInput" nowrap="nowrap">
                    <select id="newProject" name="newProject" style="width: 100%;" onchange="projectChange(this.value)">
                        <%if (this.GetProjectLovList() != null)
                            {
                                for (int i = 0; i < this.GetProjectLovList().Count; i++)
                                {
                                    vNewProjectVo = new ProjectLovVo();
                                    vNewProjectVo = (ProjectLovVo)this.GetProjectLovList()[i];
                        %>
                        <option value="<%=vNewProjectVo.ProjectId%>"><%=vNewProjectVo.ProjectName%></option>
                        <%
                                }
                            }
                        %>
                    </select>
                </td>
            </tr>
            <tr>
                <td class="tdLable">
                    <label>Module: </label>
                </td>
                <td class="tdInput" nowrap="nowrap">
                    <select id="newModule" name="newModule" style="width: 100%;" onchange="moduleChange(this.value)">
                    </select>
                    <span id="moduleName"></span>
                </td>
            </tr>
            <tr>
                <td class="tdLable">
                    <label>Job: </label>
                </td>
                <td class="tdInput" nowrap="nowrap">
                    <select id="newJob" name="newJob" style="width: 100%;" onchange="jobChange(this.value)">
                    </select>
                    <span id="jobName"></span>
                </td>
            </tr>
            <!---->
            <tr>
                <td class="tdLable">
                    <label>Job Type: </label>
                </td>
                <td class="tdInput">
                    <select id="newJobTypeCode" name="newJobTypeCode" style="width: 100%;" onchange="jobTypeChange()">
                        <%if (this.GetJobTypeCodeLovList() != null)
                            {
                                for (int i = 0; i < this.GetJobTypeCodeLovList().Count; i++)
                                {
                        %>
                        <option value="<%=this.GetJobTypeCodeLovList()[i]%>"><%=this.GetJobTypeCodeLovList()[i]%></option>
                        <%
                                }
                            }
                        %>
                    </select>
                </td>
            </tr>
            <tr>
                <td class="tdLable">
                    <label>Context: </label>
                </td>
                <td class="tdInput">
                    <textarea cols="30%" rows="8%" id="newEventContext" name="newEventContext"></textarea></td>
                <td class="tdInput">
                    <textarea cols="12%" readonly="true" rows="8%" id="newEventContext2" name="newEventContext2"></textarea></td>
            </tr>
            <tr>
                <td class="tdLable">
                    <label>Start Date: </label>
                </td>
                <td class="tdInput">
                    <input type="radio" id="addRadio1" name="addRadio" clientidmode="static" onclick="doAddRadio('am')" value="am" runat="server" />上午
                 <input type="radio" id="addRadio2" name="addRadio" clientidmode="static" onclick="doAddRadio('pm')" value="pm" runat="server" />下午
                 <input type="radio" id="addRadio3" name="addRadio" clientidmode="static" onclick="doAddRadio('allDate')" value="allDate" runat="server" />全天
                 <input type="text" id="newStartDate" name="newStartDate" clientidmode="static" class="newDate" style="width: 98%" runat="server" />
                </td>
            </tr>
            <tr>
                <td class="tdLable">
                    <label>End Date: </label>
                </td>
                <td class="tdInput">
                    <input type="text" id="newEndDate" name="newEndDate" clientidmode="static" class="newDate" style="width: 98%" runat="server" />
                </td>
            </tr>
            <tr>
                <td></td>
                <td>
                    <input type="button" id="newEventSave" clientidmode="static" value="確認" runat="server" />
                    <input type="button" id="newEventCancel" clientidmode="static" value="取消" runat="server" />
                </td>
                <td></td>
            </tr>
        </table>
        <!-- <table id="newEventTable" width="80%" align="left" > -->
    </div>
    <!-- <div id="newEventBlock" style="display:none"> -->
    <!-- 日曆主畫面(新增事件畫面) End-->


    <!-- 日曆主畫面(修改事件畫面) Start -->
    <div id="updateEventBlock" style="display: none">
        <input type="hidden" id="updateCalendarId" name="updateCalendarId" clientidmode="static" runat="server" />
        <input type="hidden" id="readyType" name="readyType" value="readyUpdate" clientidmode="static" runat="server" />
        <table id="updateEventTable">
            <tr>
                <td class="tdLable">
                    <label>Project: </label>
                </td>
                <td class="tdInput">
                    <select id="updateProject" name="updateProject" style="width: 100%;" onchange="projectChange(this.value)">
                    </select>
                </td>
            </tr>
            <tr>
                <td class="tdLable">
                    <label>Module: </label>
                </td>
                <td class="tdInput" nowrap="nowrap">
                    <select id="updateModule" name="updateModule" style="width: 100%;" onchange="moduleChange(this.value)">
                    </select>
                    <span id="moduleNameUpdate"></span>
                </td>
            </tr>
            <tr>
                <td class="tdLable">
                    <label>Job: </label>
                </td>
                <td class="tdInput" nowrap="nowrap">
                    <select id="updateJob" name="updateJob" style="width: 100%;" onchange="jobChange(this.value)">
                    </select>
                    <span id="jobNameUpdate"></span>
                </td>
            </tr>
            <!-- -->
            <tr>
                <td class="tdLable">
                    <label>Job Type: </label>
                </td>
                <td class="tdInput">
                    <select id="updateJobTypeCode" name="updateJobTypeCode" style="width: 100%;" onchange="jobTypeChange()">
                    </select>
                </td>
            </tr>

            <tr>
                <td class="tdLable">
                    <label>Context: </label>
                </td>
                <td class="tdInput">
                    <textarea cols="30%" rows="8%" id="updateEventContext" name="updateEventContext"></textarea></td>
                <td class="tdInput">
                    <textarea cols="12%" readonly="true" rows="8%" id="updateEventContext2" name="updateEventContext2"></textarea></td>
            </tr>

            <tr>
                <td class="tdLable">
                    <label>Start Date: </label>
                </td>
                <td class="tdInput">
                    <input type="radio" id="modifyRadio1" name="modifyRadio" clientidmode="static" onclick="doModifyadio('am')" value="am" runat="server" />上午
                     <input type="radio" id="modifyRadio2" name="modifyRadio" clientidmode="static" onclick="doModifyadio('pm')" value="pm" runat="server" />下午
                     <input type="radio" id="modifyRadio3" name="modifyRadio" clientidmode="static" onclick="doModifyadio('allDate')" value="allDate" runat="server" />全天
                     <input type="text" id="updateStartDate" name="updateStartDate" clientidmode="static" class="newDate" style="width: 98%" runat="server" />
                </td>
            </tr>

            <tr>
                <td class="tdLable">
                    <label>End Date: </label>
                </td>
                <td class="tdInput">
                    <input type="text" id="updateEndDate" name="updateEndDate" clientidmode="static" class="newDate" style="width: 98%" runat="server" />
                </td>
            </tr>
            <!--add by Ivan @2015/12/17 -->
            <tr>
                <td class="tdLable">
                    <label>Copy to Date: </label>
                </td>
                <td class="tdInput">
                    <input type="text" id="updateCopyToDate" name="copyToDate" clientidmode="static" class="newDate" style="width: 75%" runat="server" />
                    <input type="button" id="copyToDate" clientidmode="static" value="複製" runat="server" />
                </td>
            </tr>

            <tr>
                <td></td>
                <td>
                    <input type="button" id="updateEventDelete" clientidmode="static" value="刪除" runat="server" />
                    <input type="button" id="updateEventSave" clientidmode="static" value="存檔" runat="server" />
                    <input type="button" id="updateEventCancel" clientidmode="static" value="取消" runat="server" />
                </td>
                <td></td>
            </tr>

        </table>
        <!-- <table id="updateEventTable"> -->
    </div>
    <!-- <div id="updateEventBlock" style="display:none"> -->
    <!-- 日曆主畫面(修改事件畫面) End -->


    <!-- 右鍵功能選單 Start-->
    <div class="contextMenu" id="rightMenu">
        <ul>
            <li id="delete">
                <img width="18px" height="18px" src="../images/delete.jpg" />
                Delete</li>
        </ul>
    </div>
    <!-- 右鍵功能選單 End-->
    <%--</form>--%>
</asp:Content>
