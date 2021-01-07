<%@ Page Title="Home Page" Language="C#"  AutoEventWireup="true" CodeBehind="DBLogin.aspx.cs" Inherits="QueryBuilder.DBLogin" %>

 <!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>

    <script src="Scripts/jquery-1.10.2.min.js"></script>
    <link rel="stylesheet" href="Content/Site.css"/>
    <link rel="stylesheet" href="https://use.fontawesome.com/releases/v5.0.13/css/all.css" integrity="sha384-DNOHZ68U8hZfKXOrtjWvjxusGo9WQnrNx2sqG0tfsghAvtVlRW3tvkXWZh58N9jp" crossorigin="anonymous"/>
</head>

 <body>
    <form id="form1" runat="server">
      
            <h2>Login Page</h2>
            <asp:Label ID="Label1" runat="server" Text="Please log in below to access the query builder."></asp:Label>
            <br />
            <br />
 
        
            <asp:Login DisplayRememberMe="False" ID="LoginControl" runat="server"  
                onauthenticate="LoginControl_Authenticate">
                <LayoutTemplate>

                    <table cellpadding="1" cellspacing="0" style="border-collapse:collapse;">
                        <tr>
                            <td>
                                <table cellpadding="1" style="border-collapse:separate;border-spacing:1em;" >
                                    <tr>
                                        <td align="center" colspan="2">Log In</td>                                        
                                    </tr>                                   
                                    <tr>
                                        <td align="right">
                                            <asp:Label ID="UserNameLabel" runat="server" AssociatedControlID="UserName"><i class="fas fa-user"></i></asp:Label>
                                        </td>
                                        <td>
                                            <asp:TextBox ID="UserName" CssClass="inputbox" runat="server"></asp:TextBox>
                                            <asp:RequiredFieldValidator ID="UserNameRequired" runat="server" ControlToValidate="UserName" ErrorMessage="User Name is required." ToolTip="User Name is required." ValidationGroup="LoginControl">*</asp:RequiredFieldValidator>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td align="right">
                                            <asp:Label ID="PasswordLabel" runat="server" AssociatedControlID="Password"><i class="fas fa-key"></i></asp:Label>
                                        </td>
                                        <td>
                                            <asp:TextBox ID="Password" runat="server" TextMode="Password" CssClass="inputbox"></asp:TextBox>
                                            <asp:RequiredFieldValidator ID="PasswordRequired" runat="server" ControlToValidate="Password" ErrorMessage="Password is required." ToolTip="Password is required." ValidationGroup="LoginControl">*</asp:RequiredFieldValidator>
                                        </td>
                                    </tr>
                                    <tr>
                                
                                        <td align="right" colspan="2">
                                            <button id="LoginControl_LoginButton" class="btnLogin" name="LoginControl$LoginButton" onclick="javascript:WebForm_DoPostBackWithOptions(new WebForm_PostBackOptions(&quot;LoginControl$LoginButton&quot;, &quot;&quot;, true, &quot;LoginControl&quot;, &quot;&quot;, false, false))" type="submit" value="Log In">
                                                <i class="fas fa-sign-in-alt"></i>&nbsp;Login
                                            </button>
                                            <!--<asp:Button ID="LoginButton" runat="server" CommandName="Login" Text="Log In" ValidationGroup="LoginControl" CssClass="fas fa-sign-in-alt" />--></td>
                                
                                    </tr>
                                </table>
                                
                            </td>
                           
                        </tr>
                        
                    </table>
            <div style="color:Red;">
            <asp:Literal ID="FailureText" runat="server" EnableViewState="False" ></asp:Literal>
        </div>
                </LayoutTemplate>
                   
            </asp:Login>
       
            
         
    </form>
 </body>   
</html> 




