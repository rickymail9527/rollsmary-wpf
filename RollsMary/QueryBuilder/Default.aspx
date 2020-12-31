<%@ Page Title="Home Page" Language="C#"  AutoEventWireup="true" CodeBehind="Default.aspx.cs" Inherits="QueryBuilder._Default" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
</head>
<body>
    <form id="form1" runat="server">
    <div>
        <h2>Home Page</h2>
        <asp:Label ID="lblWelcome" runat="server" Text="Welcome to Query Builder!"></asp:Label>
        <br />
        <br />
        <asp:HyperLink ID="HLDBLogin" runat="server" NavigateUrl="~/DBLogin.aspx">Access Query Builder With DB Login</asp:HyperLink><br />
        <asp:HyperLink ID="HLWinLogin" runat="server" NavigateUrl="~/WinLogin.aspx">Access Query Builder With Windows Login</asp:HyperLink>
    </div>
    </form>
</body>
</html>
