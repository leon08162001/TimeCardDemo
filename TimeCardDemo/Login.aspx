<%@ Page Title="登入" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Login.aspx.cs" Inherits="TimeCardDemo.Login" %>

<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
    <script src='<%= ResolveUrl("~/Scripts/browserDetector.js") %>' type="text/javascript"></script>
    <script type="text/javascript">
        var req;
        //鎖上一頁  20090917
        history.forward();
        function doSend(){
            if((event.keyCode==13)){
                if (goLogin()) {
                    document.getElementById("login").click();
                }
            }
        }
        function goLogin(){
            var id = encodeURI(document.getElementById("userId").value);
            id = id.toUpperCase();
            var pw = encodeURI(document.getElementById("password").value);
            document.getElementById("browser").value = BrowserDetect.browser;
            if (document.getElementById("userId").value.match(/[^\n^\s]/) == null) {   
                alert('User ID cannot be blank!! Please retry!!');   
                document.getElementById("userId").focus();
                return false;
            }else if(document.getElementById("password").value.match(/[^\n^\s]/)==null){   
                alert('Passowrd cannot be blank!! Please retry!!');   
                document.getElementById("password").focus();
                return false;
            } else {
                return true;
            }
        }
      </script>
        <input type="hidden" name="command" id="command" ClientIDMode="static" runat="server" />
        <input type="hidden" name="browser" id="browser" ClientIDMode="static" runat="server" />
         <div align="center">
          <img src="images/123.gif" width="25%" height="15%" />
         </div>
         <table align="center" width="30%">
            <tr>
               <td>
                  User Name
               </td>
               <td><input type="text" name="userId" id="userId" size="20" ClientIDMode="static" runat="server" />
                  
               </td>
            </tr>
            <tr>
               <td>
                  Password
               </td>
               <td>
                  <input type="password" name="password" id="password" size="20" ClientIDMode="static" runat="server" />
               </td>
            </tr>
            <tr>
               <td colspan="2" align="center">
                  <!--<input type="button" value="Login" onclick="goLogin()">-->
                   <asp:Button ID="login" OnClientClick="return goLogin()" Text="Login" ClientIDMode="static" runat="server" OnClick="login_Click" />
               </td>
            </tr>
         </table>
</asp:Content>