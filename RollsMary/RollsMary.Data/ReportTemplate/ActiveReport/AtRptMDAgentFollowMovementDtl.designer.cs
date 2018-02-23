namespace RollsMary.Data.ReportTemplate.ActiveReport {
    /// <summary>
    /// Summary description for AtRptMDAgentFollow.
    /// </summary>
    partial class AtRptMDAgentFollowMovementDtl {
        private DataDynamics.ActiveReports.PageHeader pageHeader;
        private DataDynamics.ActiveReports.Detail detail;
        private DataDynamics.ActiveReports.PageFooter pageFooter;

        /// <summary>
        /// Clean up any resources being used.
        /// </summary>
        protected override void Dispose(bool disposing) {
            if (disposing) {
            }
            base.Dispose(disposing);
        }

        #region ActiveReport Designer generated code
        /// <summary>
        /// Required method for Designer support - do not modify
        /// the contents of this method with the code editor.
        /// </summary>
        private void InitializeComponent() {
            this.pageHeader = new DataDynamics.ActiveReports.PageHeader();
            this.pTitle = new DataDynamics.ActiveReports.Label();
            this.hAgentCode_Display = new DataDynamics.ActiveReports.Label();
            this.hAgentCName = new DataDynamics.ActiveReports.Label();
            this.hCustomer = new DataDynamics.ActiveReports.Label();
            this.hRemark = new DataDynamics.ActiveReports.Label();
            this.hDeposit = new DataDynamics.ActiveReports.Label();
            this.tbPrintDate = new DataDynamics.ActiveReports.Label();
            this.hUpdBy = new DataDynamics.ActiveReports.Label();
            this.hWithdraw = new DataDynamics.ActiveReports.Label();
            this.txtOutExportPDFByCName = new DataDynamics.ActiveReports.TextBox();
            this.tbOutExportPDFByCName = new DataDynamics.ActiveReports.TextBox();
            this.hBalance = new DataDynamics.ActiveReports.Label();
            this.hComp = new DataDynamics.ActiveReports.Label();
            this.txtOutExportPDFDate = new DataDynamics.ActiveReports.TextBox();
            this.tbOutExportPDFVersion = new DataDynamics.ActiveReports.Label();
            this.txtOutExportPDFVersion = new DataDynamics.ActiveReports.TextBox();
            this.detail = new DataDynamics.ActiveReports.Detail();
            this.wTranDate = new DataDynamics.ActiveReports.TextBox();
            this.line21 = new DataDynamics.ActiveReports.Line();
            this.wRemark = new DataDynamics.ActiveReports.TextBox();
            this.wBalAmt = new DataDynamics.ActiveReports.TextBox();
            this.wCRAmt = new DataDynamics.ActiveReports.TextBox();
            this.wUpUserName = new DataDynamics.ActiveReports.TextBox();
            this.wDepositor = new DataDynamics.ActiveReports.TextBox();
            this.wCompName = new DataDynamics.ActiveReports.TextBox();
            this.wCSAmt = new DataDynamics.ActiveReports.TextBox();
            this.wTranTypeDesc = new DataDynamics.ActiveReports.TextBox();
            this.pageFooter = new DataDynamics.ActiveReports.PageFooter();
            this.groupHeader1 = new DataDynamics.ActiveReports.GroupHeader();
            this.groupFooter1 = new DataDynamics.ActiveReports.GroupFooter();
            this.reportHeader1 = new DataDynamics.ActiveReports.ReportHeader();
            this.reportFooter1 = new DataDynamics.ActiveReports.ReportFooter();
            ((System.ComponentModel.ISupportInitialize)(this.pTitle)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.hAgentCode_Display)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.hAgentCName)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.hCustomer)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.hRemark)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.hDeposit)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbPrintDate)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.hUpdBy)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.hWithdraw)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtOutExportPDFByCName)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbOutExportPDFByCName)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.hBalance)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.hComp)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtOutExportPDFDate)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbOutExportPDFVersion)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtOutExportPDFVersion)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wTranDate)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wRemark)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wBalAmt)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wCRAmt)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wUpUserName)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wDepositor)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wCompName)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wCSAmt)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wTranTypeDesc)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this)).BeginInit();
            // 
            // pageHeader
            // 
            this.pageHeader.Controls.AddRange(new DataDynamics.ActiveReports.ARControl[] {
            this.pTitle,
            this.hAgentCode_Display,
            this.hAgentCName,
            this.hCustomer,
            this.hRemark,
            this.hDeposit,
            this.tbPrintDate,
            this.hUpdBy,
            this.hWithdraw,
            this.txtOutExportPDFByCName,
            this.tbOutExportPDFByCName,
            this.hBalance,
            this.hComp,
            this.txtOutExportPDFDate,
            this.tbOutExportPDFVersion,
            this.txtOutExportPDFVersion});
            this.pageHeader.Height = 1.32725F;
            this.pageHeader.Name = "pageHeader";
            this.pageHeader.Format += new System.EventHandler(this.pageHeader_Format);
            // 
            // pTitle
            // 
            this.pTitle.DataField = "=param:pCompGroupName";
            this.pTitle.Height = 0.294F;
            this.pTitle.HyperLink = null;
            this.pTitle.Left = 0.002000093F;
            this.pTitle.Name = "pTitle";
            this.pTitle.Style = "font-family: PMingLiU; font-size: 16pt; font-weight: bold; text-align: center";
            this.pTitle.Text = "[市場部系統]新代理跟進";
            this.pTitle.Top = 0F;
            this.pTitle.Width = 11.18F;
            // 
            // hAgentCode_Display
            // 
            this.hAgentCode_Display.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.hAgentCode_Display.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.hAgentCode_Display.Height = 0.2F;
            this.hAgentCode_Display.HyperLink = null;
            this.hAgentCode_Display.Left = 0.002F;
            this.hAgentCode_Display.Name = "hAgentCode_Display";
            this.hAgentCode_Display.Style = "font-family: PMingLiU; font-weight: bold";
            this.hAgentCode_Display.Text = "戶口編號";
            this.hAgentCode_Display.Top = 1.121F;
            this.hAgentCode_Display.Width = 1.3F;
            // 
            // hAgentCName
            // 
            this.hAgentCName.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.hAgentCName.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.hAgentCName.Height = 0.2F;
            this.hAgentCName.HyperLink = null;
            this.hAgentCName.Left = 1.302F;
            this.hAgentCName.Name = "hAgentCName";
            this.hAgentCName.Style = "font-family: PMingLiU; font-weight: bold";
            this.hAgentCName.Text = "戶口名稱";
            this.hAgentCName.Top = 1.121F;
            this.hAgentCName.Width = 1.3F;
            // 
            // hCustomer
            // 
            this.hCustomer.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.hCustomer.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.hCustomer.Height = 0.2F;
            this.hCustomer.HyperLink = null;
            this.hCustomer.Left = 7.282001F;
            this.hCustomer.Name = "hCustomer";
            this.hCustomer.Style = "font-family: PMingLiU; font-weight: bold; text-align: center";
            this.hCustomer.Text = "跟進組別(新)";
            this.hCustomer.Top = 1.121F;
            this.hCustomer.Width = 1.3F;
            // 
            // hRemark
            // 
            this.hRemark.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.hRemark.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.hRemark.Height = 0.2F;
            this.hRemark.HyperLink = null;
            this.hRemark.Left = 9.882001F;
            this.hRemark.Name = "hRemark";
            this.hRemark.Style = "font-family: PMingLiU; font-weight: bold";
            this.hRemark.Text = "主/副跟進(新)";
            this.hRemark.Top = 1.121F;
            this.hRemark.Width = 1.3F;
            // 
            // hDeposit
            // 
            this.hDeposit.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.hDeposit.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.hDeposit.Height = 0.2F;
            this.hDeposit.HyperLink = null;
            this.hDeposit.Left = 3.902F;
            this.hDeposit.Name = "hDeposit";
            this.hDeposit.Style = "font-family: PMingLiU; font-weight: bold; text-align: left";
            this.hDeposit.Text = "跟進員工(現)";
            this.hDeposit.Top = 1.121F;
            this.hDeposit.Width = 1.3F;
            // 
            // tbPrintDate
            // 
            this.tbPrintDate.Height = 0.2F;
            this.tbPrintDate.HyperLink = null;
            this.tbPrintDate.Left = 8.239F;
            this.tbPrintDate.Name = "tbPrintDate";
            this.tbPrintDate.Style = "font-family: PMingLiU; text-align: right; vertical-align: middle";
            this.tbPrintDate.Text = "列印日期: ";
            this.tbPrintDate.Top = 0.517F;
            this.tbPrintDate.Width = 1.387001F;
            // 
            // hUpdBy
            // 
            this.hUpdBy.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.hUpdBy.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.hUpdBy.Height = 0.2F;
            this.hUpdBy.HyperLink = null;
            this.hUpdBy.Left = 8.582001F;
            this.hUpdBy.Name = "hUpdBy";
            this.hUpdBy.Style = "font-family: PMingLiU; font-weight: bold; text-align: center";
            this.hUpdBy.Text = "跟進員工(新)";
            this.hUpdBy.Top = 1.121F;
            this.hUpdBy.Width = 1.3F;
            // 
            // hWithdraw
            // 
            this.hWithdraw.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.hWithdraw.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.hWithdraw.Height = 0.2F;
            this.hWithdraw.HyperLink = null;
            this.hWithdraw.Left = 5.212F;
            this.hWithdraw.Name = "hWithdraw";
            this.hWithdraw.Style = "font-family: PMingLiU; font-weight: bold; text-align: left";
            this.hWithdraw.Text = "主/副跟進(現)";
            this.hWithdraw.Top = 1.121F;
            this.hWithdraw.Width = 1.3F;
            // 
            // txtOutExportPDFByCName
            // 
            this.txtOutExportPDFByCName.DataField = "=param:pOutExportPDFByCName";
            this.txtOutExportPDFByCName.Height = 0.1995F;
            this.txtOutExportPDFByCName.Left = 0.58F;
            this.txtOutExportPDFByCName.Name = "txtOutExportPDFByCName";
            this.txtOutExportPDFByCName.Style = "font-family: PMingLiU";
            this.txtOutExportPDFByCName.Text = "@pOutExportPDFByCName";
            this.txtOutExportPDFByCName.Top = 0.518F;
            this.txtOutExportPDFByCName.Width = 1.503F;
            // 
            // tbOutExportPDFByCName
            // 
            this.tbOutExportPDFByCName.Height = 0.2F;
            this.tbOutExportPDFByCName.Left = 0F;
            this.tbOutExportPDFByCName.Name = "tbOutExportPDFByCName";
            this.tbOutExportPDFByCName.Style = "font-family: PMingLiU; text-align: left";
            this.tbOutExportPDFByCName.Text = "經手人:";
            this.tbOutExportPDFByCName.Top = 0.517F;
            this.tbOutExportPDFByCName.Width = 0.58F;
            // 
            // hBalance
            // 
            this.hBalance.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.hBalance.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.hBalance.Height = 0.2F;
            this.hBalance.HyperLink = null;
            this.hBalance.Left = 6.502F;
            this.hBalance.Name = "hBalance";
            this.hBalance.Style = "font-family: PMingLiU; font-weight: bold; text-align: right";
            this.hBalance.Text = "";
            this.hBalance.Top = 1.121F;
            this.hBalance.Width = 0.78F;
            // 
            // hComp
            // 
            this.hComp.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.hComp.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.hComp.Height = 0.2F;
            this.hComp.HyperLink = null;
            this.hComp.Left = 2.602F;
            this.hComp.Name = "hComp";
            this.hComp.Style = "font-family: PMingLiU; font-weight: bold";
            this.hComp.Text = "跟進組別(現)";
            this.hComp.Top = 1.121F;
            this.hComp.Width = 1.3F;
            // 
            // txtOutExportPDFDate
            // 
            this.txtOutExportPDFDate.DataField = "=param:pOutExportPDFDate";
            this.txtOutExportPDFDate.Height = 0.2F;
            this.txtOutExportPDFDate.Left = 9.639F;
            this.txtOutExportPDFDate.Name = "txtOutExportPDFDate";
            this.txtOutExportPDFDate.Text = "@pOutExportPDFDate";
            this.txtOutExportPDFDate.Top = 0.517F;
            this.txtOutExportPDFDate.Width = 1.222F;
            // 
            // tbOutExportPDFVersion
            // 
            this.tbOutExportPDFVersion.Height = 0.2F;
            this.tbOutExportPDFVersion.HyperLink = null;
            this.tbOutExportPDFVersion.Left = 8.239F;
            this.tbOutExportPDFVersion.Name = "tbOutExportPDFVersion";
            this.tbOutExportPDFVersion.Style = "font-family: PMingLiU; text-align: right; vertical-align: middle";
            this.tbOutExportPDFVersion.Text = "版本: ";
            this.tbOutExportPDFVersion.Top = 0.802F;
            this.tbOutExportPDFVersion.Width = 1.387001F;
            // 
            // txtOutExportPDFVersion
            // 
            this.txtOutExportPDFVersion.DataField = "=param:pOutExportPDFVersion";
            this.txtOutExportPDFVersion.Height = 0.2F;
            this.txtOutExportPDFVersion.Left = 9.639F;
            this.txtOutExportPDFVersion.Name = "txtOutExportPDFVersion";
            this.txtOutExportPDFVersion.Text = "@pOutExportPDFVersion";
            this.txtOutExportPDFVersion.Top = 0.802F;
            this.txtOutExportPDFVersion.Width = 1.222F;
            // 
            // detail
            // 
            this.detail.ColumnSpacing = 0F;
            this.detail.Controls.AddRange(new DataDynamics.ActiveReports.ARControl[] {
            this.wTranDate,
            this.line21,
            this.wRemark,
            this.wBalAmt,
            this.wCRAmt,
            this.wUpUserName,
            this.wDepositor,
            this.wCompName,
            this.wCSAmt,
            this.wTranTypeDesc});
            this.detail.Height = 0.22125F;
            this.detail.Name = "detail";
            this.detail.Format += new System.EventHandler(this.detail_Format);
            // 
            // wTranDate
            // 
            this.wTranDate.DataField = "wAgentCode_Display";
            this.wTranDate.Height = 0.2F;
            this.wTranDate.Left = 0F;
            this.wTranDate.Name = "wTranDate";
            this.wTranDate.OutputFormat = "yyyy-MM-dd";
            this.wTranDate.Style = "font-family: PMingLiU; text-align: left";
            this.wTranDate.Text = "wAgentCode_Display";
            this.wTranDate.Top = 0F;
            this.wTranDate.Width = 1.302F;
            // 
            // line21
            // 
            this.line21.AnchorBottom = true;
            this.line21.Height = 0.2F;
            this.line21.Left = 11.8F;
            this.line21.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line21.LineWeight = 1F;
            this.line21.Name = "line21";
            this.line21.Top = 0F;
            this.line21.Width = 0F;
            this.line21.X1 = 11.8F;
            this.line21.X2 = 11.8F;
            this.line21.Y1 = 0F;
            this.line21.Y2 = 0.2F;
            // 
            // wRemark
            // 
            this.wRemark.DataField = "wIsMainInCharge";
            this.wRemark.Height = 0.2F;
            this.wRemark.Left = 9.882001F;
            this.wRemark.Name = "wRemark";
            this.wRemark.Style = "font-family: PMingLiU";
            this.wRemark.Text = "wIsMainInCharge";
            this.wRemark.Top = 0F;
            this.wRemark.Width = 1.3F;
            // 
            // wBalAmt
            // 
            this.wBalAmt.DataField = "wAction";
            this.wBalAmt.Height = 0.2F;
            this.wBalAmt.Left = 6.502F;
            this.wBalAmt.Name = "wBalAmt";
            this.wBalAmt.OutputFormat = "#,##0.0###";
            this.wBalAmt.Style = "color: Black; font-family: PMingLiU; font-size: 10pt; text-align: left; ddo-char-" +
    "set: 0";
            this.wBalAmt.Text = "wAction";
            this.wBalAmt.Top = 0F;
            this.wBalAmt.Width = 0.7799997F;
            // 
            // wCRAmt
            // 
            this.wCRAmt.DataField = "wUsrCName";
            this.wCRAmt.Height = 0.2F;
            this.wCRAmt.Left = 3.902F;
            this.wCRAmt.Name = "wCRAmt";
            this.wCRAmt.OutputFormat = "#,##0.0###";
            this.wCRAmt.Style = "color: Black; font-family: PMingLiU; font-size: 10pt; text-align: left";
            this.wCRAmt.Text = "wUsrCName";
            this.wCRAmt.Top = 0F;
            this.wCRAmt.Width = 1.3F;
            // 
            // wUpUserName
            // 
            this.wUpUserName.DataField = "wUsrCName";
            this.wUpUserName.Height = 0.2F;
            this.wUpUserName.Left = 8.582001F;
            this.wUpUserName.Name = "wUpUserName";
            this.wUpUserName.Style = "font-family: PMingLiU; text-align: left";
            this.wUpUserName.Text = "wUsrCName";
            this.wUpUserName.Top = 0F;
            this.wUpUserName.Width = 1.299999F;
            // 
            // wDepositor
            // 
            this.wDepositor.DataField = "wTeamName";
            this.wDepositor.Height = 0.2F;
            this.wDepositor.Left = 7.282001F;
            this.wDepositor.Name = "wDepositor";
            this.wDepositor.Style = "font-family: PMingLiU; text-align: left";
            this.wDepositor.Text = "wTeamName";
            this.wDepositor.Top = 0F;
            this.wDepositor.Width = 1.3F;
            // 
            // wCompName
            // 
            this.wCompName.DataField = "wAgentCName";
            this.wCompName.Height = 0.2F;
            this.wCompName.Left = 1.302F;
            this.wCompName.Name = "wCompName";
            this.wCompName.OutputFormat = "HH:mm";
            this.wCompName.Style = "font-family: PMingLiU; text-align: left";
            this.wCompName.Text = "wAgentCName";
            this.wCompName.Top = 0F;
            this.wCompName.Width = 1.3F;
            // 
            // wCSAmt
            // 
            this.wCSAmt.DataField = "wTeamName_org";
            this.wCSAmt.Height = 0.2F;
            this.wCSAmt.Left = 2.602F;
            this.wCSAmt.Name = "wCSAmt";
            this.wCSAmt.OutputFormat = "#,##0.0###";
            this.wCSAmt.Style = "font-family: PMingLiU; font-size: 10pt; text-align: left; ddo-char-set: 0";
            this.wCSAmt.Text = "wTeamName_org";
            this.wCSAmt.Top = 0F;
            this.wCSAmt.Width = 1.3F;
            // 
            // wTranTypeDesc
            // 
            this.wTranTypeDesc.DataField = "wIsMainInCharge_org";
            this.wTranTypeDesc.Height = 0.2F;
            this.wTranTypeDesc.Left = 5.202F;
            this.wTranTypeDesc.Name = "wTranTypeDesc";
            this.wTranTypeDesc.Style = "font-family: PMingLiU; font-size: 9pt; text-align: left";
            this.wTranTypeDesc.Text = "wIsMainInCharge_org";
            this.wTranTypeDesc.Top = 0F;
            this.wTranTypeDesc.Width = 1.3F;
            // 
            // pageFooter
            // 
            this.pageFooter.Height = 0F;
            this.pageFooter.Name = "pageFooter";
            this.pageFooter.Format += new System.EventHandler(this.pageFooter_Format);
            // 
            // groupHeader1
            // 
            this.groupHeader1.Height = 0F;
            this.groupHeader1.Name = "groupHeader1";
            // 
            // groupFooter1
            // 
            this.groupFooter1.Height = 0F;
            this.groupFooter1.Name = "groupFooter1";
            this.groupFooter1.Format += new System.EventHandler(this.groupFooter1_Format);
            // 
            // reportHeader1
            // 
            this.reportHeader1.Height = 0F;
            this.reportHeader1.Name = "reportHeader1";
            // 
            // reportFooter1
            // 
            this.reportFooter1.Height = 0F;
            this.reportFooter1.Name = "reportFooter1";
            // 
            // AtRptMDAgentFollowMovementDtl
            // 
            this.PageSettings.PaperHeight = 11F;
            this.PageSettings.PaperWidth = 8.5F;
            this.PrintWidth = 11.201F;
            this.Sections.Add(this.reportHeader1);
            this.Sections.Add(this.pageHeader);
            this.Sections.Add(this.groupHeader1);
            this.Sections.Add(this.detail);
            this.Sections.Add(this.groupFooter1);
            this.Sections.Add(this.pageFooter);
            this.Sections.Add(this.reportFooter1);
            this.StyleSheet.Add(new DDCssLib.StyleSheetRule("font-family: Arial; font-style: normal; text-decoration: none; font-weight: norma" +
            "l; font-size: 10pt; color: Black", "Normal"));
            this.StyleSheet.Add(new DDCssLib.StyleSheetRule("font-size: 16pt; font-weight: bold", "Heading1", "Normal"));
            this.StyleSheet.Add(new DDCssLib.StyleSheetRule("font-family: Times New Roman; font-size: 14pt; font-weight: bold; font-style: ita" +
            "lic", "Heading2", "Normal"));
            this.StyleSheet.Add(new DDCssLib.StyleSheetRule("font-size: 13pt; font-weight: bold", "Heading3", "Normal"));
            ((System.ComponentModel.ISupportInitialize)(this.pTitle)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.hAgentCode_Display)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.hAgentCName)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.hCustomer)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.hRemark)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.hDeposit)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbPrintDate)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.hUpdBy)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.hWithdraw)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtOutExportPDFByCName)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbOutExportPDFByCName)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.hBalance)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.hComp)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtOutExportPDFDate)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbOutExportPDFVersion)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtOutExportPDFVersion)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wTranDate)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wRemark)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wBalAmt)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wCRAmt)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wUpUserName)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wDepositor)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wCompName)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wCSAmt)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wTranTypeDesc)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this)).EndInit();

        }
        #endregion

        private DataDynamics.ActiveReports.Label pTitle;
        private DataDynamics.ActiveReports.Label hAgentCode_Display;
        private DataDynamics.ActiveReports.Label hAgentCName;
        private DataDynamics.ActiveReports.Label hCustomer;
        private DataDynamics.ActiveReports.Label hRemark;
        private DataDynamics.ActiveReports.Label hDeposit;
        private DataDynamics.ActiveReports.Label tbPrintDate;
        private DataDynamics.ActiveReports.TextBox wTranDate;
        private DataDynamics.ActiveReports.TextBox wDepositor;
        private DataDynamics.ActiveReports.TextBox wTranTypeDesc;
        private DataDynamics.ActiveReports.TextBox wCSAmt;
        private DataDynamics.ActiveReports.Line line21;
        private DataDynamics.ActiveReports.TextBox wRemark;
        private DataDynamics.ActiveReports.Label hUpdBy;
        private DataDynamics.ActiveReports.TextBox wUpUserName;
        private DataDynamics.ActiveReports.GroupHeader groupHeader1;
        private DataDynamics.ActiveReports.GroupFooter groupFooter1;
        private DataDynamics.ActiveReports.Label hWithdraw;
        private DataDynamics.ActiveReports.TextBox txtOutExportPDFByCName;
        private DataDynamics.ActiveReports.TextBox tbOutExportPDFByCName;
        private DataDynamics.ActiveReports.TextBox wCRAmt;
        private DataDynamics.ActiveReports.Label hBalance;
        private DataDynamics.ActiveReports.TextBox wBalAmt;
        private DataDynamics.ActiveReports.Label hComp;
        private DataDynamics.ActiveReports.TextBox wCompName;
        private DataDynamics.ActiveReports.ReportHeader reportHeader1;
        private DataDynamics.ActiveReports.ReportFooter reportFooter1;
        private DataDynamics.ActiveReports.TextBox txtOutExportPDFDate;
        private DataDynamics.ActiveReports.Label tbOutExportPDFVersion;
        private DataDynamics.ActiveReports.TextBox txtOutExportPDFVersion;
    }
}
