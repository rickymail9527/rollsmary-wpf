<%@ Page Async="true" Title="Query Builder" Language="C#" AutoEventWireup="true" CodeBehind="QueryResult.aspx.cs" Inherits="QueryBuilder.QueryResult" %>
<%@ Register Assembly="DevExpress.Web.v18.1, Version=18.1.3.0, Culture=neutral, PublicKeyToken=b88d1754d700e49a" Namespace="DevExpress.Web" TagPrefix="dx" %>
<%@ Register Assembly="DevExpress.XtraReports.v18.1.Web.WebForms, Version=18.1.3.0, Culture=neutral, PublicKeyToken=b88d1754d700e49a" Namespace="DevExpress.XtraReports.Web" TagPrefix="dx" %>
<html>
    <head>
        <title></title>
        <link rel="stylesheet" href="Content/Site.css"/>
        <link rel="stylesheet" href="https://use.fontawesome.com/releases/v5.0.13/css/all.css" integrity="sha384-DNOHZ68U8hZfKXOrtjWvjxusGo9WQnrNx2sqG0tfsghAvtVlRW3tvkXWZh58N9jp" crossorigin="anonymous">
	    <script src="Scripts/jquery-1.10.2.min.js"></script>
        <script src="https://unpkg.com/ag-grid-enterprise@18.0.1/dist/ag-grid-enterprise.min.noStyle.js"></script>
        <link rel="stylesheet" href="https://unpkg.com/ag-grid@18.0.1/dist/styles/ag-grid.css">
        <link rel="stylesheet" href="https://unpkg.com/ag-grid@18.0.1/dist/styles/ag-theme-balham.css">
        
    </head>

    <script>
        var gridOptions;
        agGrid.LicenseManager.setLicenseKey("ACS_Internal_CRM_1Devs13_June_2019__MTU2MDM4MDQwMDAwMA==00744a9e9b28f1fea1887de0cbb4f57e");
        

        function onload() {
            try {
                if ($('#<%=lblResult.ClientID%>').html() == '') {                    
                
                    var columnDefs = JSON.parse($('#hiddencolumns').val());
                    var rowData = JSON.parse($('#hiddendata').val());

                    // let the grid know which columns and what data to use
                    gridOptions = {
                        columnDefs: columnDefs,
                        rowData: rowData,
                        enableRangeSelection: true,
                        enableSorting: true,
                        floatingFilter: true,
                         showToolPanel: false,
                        enableFilter: true
                    };
                    // lookup the container we want the Grid to use
                    var eGridDiv = document.querySelector('#myGrid');
                    // create the grid passing in the div to use together with the columns & data we want to use
                    grid = new agGrid.Grid(eGridDiv, gridOptions);
                }
            }
            catch (ex) {
                 $('#<%=lblResult.ClientID%>').html(ex.message); 
            }
           
            hideloading();
        }

        function hideloading() {
            $("#loadingpanel").hide();
        }

        function btnBack_Click() {
             $('#loadingpanel').show();
            window.location.replace("QueryBuilder.aspx");
        }

        function getBooleanValue(cssSelector) {
            return document.querySelector(cssSelector).checked === true;
        }

        function onBtExport() {
             var params = {
                skipHeader: getBooleanValue('#skipHeader'),
                columnGroups: getBooleanValue('#columnGroups'),
                skipFooters: getBooleanValue('#skipFooters'),
                skipGroups: getBooleanValue('#skipGroups'),
                skipPinnedTop: getBooleanValue('#skipPinnedTop'),
                skipPinnedBottom: getBooleanValue('#skipPinnedBottom'),
                allColumns: getBooleanValue('#allColumns'),
                onlySelected: getBooleanValue('#onlySelected'),
                fileName: document.querySelector('#fileName').value,
                sheetName: document.querySelector('#sheetName').value
            };

            if (getBooleanValue('#skipGroupR')) {
                params.shouldRowBeSkipped = function(params) {
                    return params.node.data.country.charAt(0) === 'R';
                };
            }

            if (getBooleanValue('#useCellCallback')) {
                params.processCellCallback = function(params) {
                    if (params.value && params.value.toUpperCase) {
                        return params.value.toUpperCase();
                    } else {
                        return params.value;
                    }
                };
            }
      
            if (getBooleanValue('#processHeaders')) {
                params.processHeaderCallback  = function(params) {
                    return params.column.getColDef().headerName.toUpperCase();
                };
            }
            gridOptions.api.exportDataAsExcel(params);
        }

        function onBtCopyRows() {
            gridOptions.api.copySelectedRowsToClipboard();
        }

        function onBtCopyRange() {
            gridOptions.api.copySelectedRangeToClipboard();
        }



    </script>

    <body onload="onload();">
        <div id="loadingpanel" class="loadingfa"><i class="fas fa-spinner fa-pulse fa-5x"></i></div>

         <a id="btnBack" class="btnLogin" onclick="btnBack_Click();" >
            <i class="fas fa-arrow-left" ></i>&nbsp;Back to Query Builder</a><br />
        <hr />
        
        <a id="btnExport" class="btnLogin" onclick="onBtExport();" title="Export">
            <i class="far fa-save"></i>&nbsp;Export</a>
         <label>
            File Name:
            <input type="text" id="fileName"/>
        </label>
        <label>
            Sheet Name:
            <input type="text" id="sheetName"/>
        </label>
        <div style="padding-bottom: 4px;">
    <span style="display: inline-block;">
        <label style="margin-right: 20px;">
            <input type="checkbox" id="skipHeader"/>
            Skip Header
        </label>
        <br/>
        <label style="margin-right: 20px;">
            <input type="checkbox" id="columnGroups"/>
            Column groups
        </label>
        <br/>
        <label style="margin-right: 20px;">
            <input type="checkbox" id="skipFooters"/>
            Skip Footers
        </label>
    </span>
    <span style="display: inline-block;">
    </span>
    <span style="display: inline-block;">
        <label style="margin-right: 20px;">
            <input type="checkbox" id="onlySelected"/>
            Only Selected
        </label>
        <br/>
        <label style="margin-right: 20px;">
            <input type="checkbox" id="useCellCallback"/>
            Use Cell Callback
        </label>
        <br/>
        <label style="margin-right: 20px;">
            <input type="checkbox" id="processHeaders"/>
            Format Headers
        </label>
        <br/>
    </span>
    <span style="display: inline-block;">
        <label style="margin-right: 20px;">
            <input type="checkbox" id="skipPinnedTop"/>
            Skip Pinned Top
        </label>
        <br/>
        <label style="margin-right: 20px;">
            <input type="checkbox" id="skipPinnedBottom"/>
            Skip Pinned Bottom
        </label>
        <br/>
        <label style="margin-right: 20px;">
            <input type="checkbox" id="skipGroups"/>
            Skip Groups
        </label>
    </span>
    <span style="display: inline-block;">
           <label style="margin-right: 20px;">
            <input type="checkbox" id="allColumns"/>
            All Columns
        </label>
        <br/>
         <label style="margin-right: 20px;">
            <input type="checkbox" id="skipGroupR"/>
            Skip Group R
        </label>
        <br/>
    </span>
   
</div>
        <br />
        <br />
        <form id="form1" method="post" runat="server">
            <a id="btnPDF" runat="server" onserverclick="ExportPDF" class="btnLogin" title="PDF"> <i class="far fa-save" ></i>&nbsp;Export PDF</a>
            <label>
            File Name:
                <input runat="server" type="text" id="pdffileName"/>
            </label>
            <br /><br />
            <asp:label id="lblResult" runat="server" text=""></asp:label>
            <asp:hiddenfield  ID="hiddenlogintype" runat="server"></asp:hiddenfield>
            <asp:hiddenfield  ID="hiddenlogin" runat="server"></asp:hiddenfield>
            <asp:hiddenfield  ID="hiddenpassword" runat="server"></asp:hiddenfield>
            <asp:hiddenfield  ID="hiddendata" runat="server"></asp:hiddenfield>
            <asp:hiddenfield ID="hiddencolumns" runat="server"></asp:hiddenfield>       
            <div id="myGrid" class="ag-theme-balham" style="width:100%;height:650px;" ></div>
        </form>
        
    </body>

</html>