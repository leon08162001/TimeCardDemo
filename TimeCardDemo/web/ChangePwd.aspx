<%@ Page Title="變更密碼" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="ChangePwd.aspx.cs" Inherits="TimeCardDemo.web.ChangePwd" %>

<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
    <script type="text/javascript">
        function validate() {
            var oldPassword = encodeURI($('#oldPassword').val());
            var newPassword = encodeURI($('#newPassword').val());
            var checkPassword = encodeURI($('#checkPassword').val());
            var url = '../ajax/CalendarAction.ashx';
            if (newPassword == "" || oldPassword == "") {
                alert("請輸入密碼");
            } else if (newPassword != checkPassword) {
                alert("兩次密碼輸入不一樣");
            } else {
                $.ajax({
                    url: url,
                    type: "get",
                    data: { oldPassword: oldPassword, newPassword: newPassword, command: "changePwd" },
                    dataType: 'text',
                    success: function (msg) {
                        alert(msg);
                        if (msg != "") {
                            $('#oldPassword').val('');
                            $('#newPassword').val('');
                            $('#checkPassword').val('');
                        }
                    }
                });
            }
        }
    </script>
        <input type="hidden" name="command" id="command" ClientIDMode="static" runat="server" />
        <table align="center" width="30%">
            <tr>
                <td>User Name
                </td>
                <td>
                    <input type="text" name="userId" id="userId" size="20" value="" readonly="readonly" ClientIDMode="static" runat="server" />
                </td>
            </tr>
            <tr>
                <td>Old Password
                </td>
                <td>
                    <input type="password" name="password" id="oldPassword" size="20" autocomplete="off" readonly onfocus="this.removeAttribute('readonly');" ClientIDMode="static" runat="server" />
                </td>
            </tr>
            <tr>
                <td>New Password
                </td>
                <td>
                    <input type="password" name="newPassword" id="newPassword" size="20" autocomplete="off" readonly onfocus="this.removeAttribute('readonly');" ClientIDMode="static" runat="server" />
                </td>
            </tr>
            <tr>
                <td>Check Password
                </td>
                <td>
                    <input type="password" name="checkPassword" id="checkPassword" size="20" autocomplete="off" readonly onfocus="this.removeAttribute('readonly');" ClientIDMode="static" runat="server" />
                </td>
            </tr>
            <tr>
                <td colspan="2" style="text-align: center">
                    <input type="button" value="ChangePwd" onclick="validate()" />
                    <input type="reset" value="Reset" />
                </td>
            </tr>
        </table>
</asp:Content>
