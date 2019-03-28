<%@ Page Title="Query Builder" Language="C#" AutoEventWireup="true" CodeBehind="QueryBuilder.aspx.cs" Inherits="QueryBuilder.QueryBuilder" %>
<%@ Implements Interface="System.Web.UI.ICallbackEventHandler" %>
<%@ Register Assembly="DevExpress.Web.v18.1, Version=18.1.3.0, Culture=neutral, PublicKeyToken=b88d1754d700e49a" Namespace="DevExpress.Web" TagPrefix="dx" %>
<%@ Register Assembly="DevExpress.XtraReports.v18.1.Web.WebForms, Version=18.1.3.0, Culture=neutral, PublicKeyToken=b88d1754d700e49a" Namespace="DevExpress.XtraReports.Web" TagPrefix="dx" %>

<html>
<head>
    <title>Query Builder</title>
    <link rel="stylesheet" href="Content/Site.css"/>
    <link rel="stylesheet" href="https://use.fontawesome.com/releases/v5.0.13/css/all.css" integrity="sha384-DNOHZ68U8hZfKXOrtjWvjxusGo9WQnrNx2sqG0tfsghAvtVlRW3tvkXWZh58N9jp" crossorigin="anonymous">
    <link rel="stylesheet" href="Scripts/codemirror/lib/codemirror.css"/>
    <link rel="stylesheet" href="Scripts/codemirror/addon/hint/show-hint.css" />
    <script src="Scripts/codemirror/lib/codemirror.js"></script>
    <script src="Scripts/codemirror/addon/hint/show-hint.js"></script>
    <script src="Scripts/codemirror/addon/hint/sql-hint.js"></script>
    <script src="Scripts/sql.js"></script>

    <script>

        var queryeditor; 

        function queryBuilder_CustomizeToolbarActions(s, e) {
            var dataPreviewAction = e.GetById(DevExpress.Designer.QueryBuilder.ActionId.DataPreview);
            dataPreviewAction.visible = false;
            //var SaveAction = e.GetById(DevExpress.Designer.QueryBuilder.ActionId.Save);
            //SaveAction.visible = false;       
        }

        function load() {
            queryeditor = CodeMirror.fromTextArea(document.getElementById('txtquery'), {
		            mode: 'text/x-mariadb',
                indentWithTabs: true,
                smartIndent: true,
                lineNumbers: true,
                matchBrackets : true                
            });
            queryeditor.setSize('99%', $('#txtquery').height());

		    $("#loadingpanel").hide();
        }
        
        function GenerateQuery() {
            if (qbCreateQuery.IsQueryValid()) {
                qbCreateQuery.Save();
                $('#lblMsg').text("");
            }                
            else
                $('#lblMsg').text("Query builder found the query is invalid.");
        }
	
	    function queryBuilder_BeginCallBack(s, e) {
		    $("#loadingpanel").show();
	    }

        function queryBuilder_EndCallBack(s, e) {
            	
            CallServer('getquery', 'queryBuilder_getqueryfromserver');		
            
        }

        function queryBuilder_CallBackError(s, e) {
           
              $("#loadingpanel").hide();
        }

        function ReceiveServerData(arg, context) {
            if (context == 'queryBuilder_getqueryfromserver') {
                queryeditor.getDoc().setValue(arg);
            }            
            $("#loadingpanel").hide();		
        }
  
        function validateForm() {
            var sQuery = queryeditor.getDoc().getValue();
            document.getElementById('txtquery').value = sQuery;
          
		    if (document.getElementById('txtquery').value.trim() == "") {
			     $('#lblMsg').text("Query is empty");
			    return false;
		    }
		    else{
			    $("#loadingpanel").show();		
			    return true;
            }
        }        

        function StartQuery_onclick(){
            $('#formStartQuery').submit();
        }

        function queryBuilder_SaveCommandExecute(s, e) {
            if (qbCreateQuery.IsQueryValid()) {
                
                $('#lblMsg').text("");
                e.handled = false;
            }
            else {
                $('#lblMsg').text("Query builder found the query is invalid.");
                qbCreateQuery.ShowPreview();
                e.handled = true;
            }
                
        }

    </script>
</head>
    <body onload="load();">
        <div id="loadingpanel" class="loadingfa" > <i class="fas fa-spinner fa-pulse fa-7x"></i> </div>
        <asp:label id="lblUser" runat="server" text=""></asp:label>
        <a runat="server" id="btnLogout1" onserverclick="btnLogout_Click" onclick=" $('#loadingpanel').show();" title="Logout">
            <i class="fas fa-sign-out-alt fa-1x"></i></a>
        <br/>
        <label id="lblMsg" style="color:red;"></label>
        <form id="form2" runat="server">
            <!--<input type="button" value="Generate Query"  onclick="GenerateQuery();"/>-->
            <br/>
            <dx:ASPxQueryBuilder ID="qbCreateQuery" ClientInstanceName="qbCreateQuery" runat="server"  ClientSideEvents-CustomizeToolbarActions="queryBuilder_CustomizeToolbarActions" OnSaveQuery="queryBuilder_OnSaveQuery" DisableHttpHandlerValidation="False" Height="72%">
                <ClientSideEvents CustomizeToolbarActions="queryBuilder_CustomizeToolbarActions" EndCallback="queryBuilder_EndCallBack" BeginCallback="queryBuilder_BeginCallBack" CallbackError="queryBuilder_CallBackError" SaveCommandExecute="queryBuilder_SaveCommandExecute"></ClientSideEvents>
                <Border BorderWidth="1px" />
               
            </dx:ASPxQueryBuilder>
         
        </form>
        <form id="formStartQuery" method="post" onsubmit="return validateForm()" action="QueryResult.aspx" >
            <textarea id="txtquery" class="queryeditor" name="query" style="margin-bottom:5px; height: 161px;"></textarea>
        </form>
        <a class="btnLogin" id="StartQuery" onclick="StartQuery_onclick();"  >Execute Query<i class="fas fa-search fa-1x"></i></a>
    </body>
</html>

