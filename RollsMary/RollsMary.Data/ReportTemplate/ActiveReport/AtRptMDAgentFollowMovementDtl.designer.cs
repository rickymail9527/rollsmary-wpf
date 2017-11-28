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
            this.hTeamName = new DataDynamics.ActiveReports.Label();
            this.hIsMainInCharge = new DataDynamics.ActiveReports.Label();
            this.hUsrCName_org = new DataDynamics.ActiveReports.Label();
            this.tbOutExportPDFDate = new DataDynamics.ActiveReports.Label();
            this.hUsrCName = new DataDynamics.ActiveReports.Label();
            this.txtOutExportPDFByCName = new DataDynamics.ActiveReports.TextBox();
            this.tbOutExportPDFByCName = new DataDynamics.ActiveReports.TextBox();
            this.hAction = new DataDynamics.ActiveReports.Label();
            this.hTeamName_org = new DataDynamics.ActiveReports.Label();
            this.txtOutExportPDFDate = new DataDynamics.ActiveReports.TextBox();
            this.tbOutExportPDFVersion = new DataDynamics.ActiveReports.Label();
            this.txtOutExportPDFVersion = new DataDynamics.ActiveReports.TextBox();
            this.hIsMainInCharge_org = new DataDynamics.ActiveReports.Label();
            this.detail = new DataDynamics.ActiveReports.Detail();
            this.wAgentCode_Display = new DataDynamics.ActiveReports.TextBox();
            this.line21 = new DataDynamics.ActiveReports.Line();
            this.wIsMainInCharge_Title = new DataDynamics.ActiveReports.TextBox();
            this.wUsrCName_org = new DataDynamics.ActiveReports.TextBox();
            this.wUsrCName = new DataDynamics.ActiveReports.TextBox();
            this.wTeamName = new DataDynamics.ActiveReports.TextBox();
            this.wAgentCName = new DataDynamics.ActiveReports.TextBox();
            this.wTeamName_org = new DataDynamics.ActiveReports.TextBox();
            this.wIsMainInCharge_org_Title = new DataDynamics.ActiveReports.TextBox();
            this.wAction_Title = new DataDynamics.ActiveReports.TextBox();
            this.pageFooter = new DataDynamics.ActiveReports.PageFooter();
            this.groupHeader1 = new DataDynamics.ActiveReports.GroupHeader();
            this.groupFooter1 = new DataDynamics.ActiveReports.GroupFooter();
            this.reportHeader1 = new DataDynamics.ActiveReports.ReportHeader();
            this.reportFooter1 = new DataDynamics.ActiveReports.ReportFooter();
            ((System.ComponentModel.ISupportInitialize)(this.pTitle)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.hAgentCode_Display)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.hAgentCName)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.hTeamName)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.hIsMainInCharge)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.hUsrCName_org)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbOutExportPDFDate)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.hUsrCName)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtOutExportPDFByCName)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbOutExportPDFByCName)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.hAction)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.hTeamName_org)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtOutExportPDFDate)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbOutExportPDFVersion)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtOutExportPDFVersion)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.hIsMainInCharge_org)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wAgentCode_Display)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wIsMainInCharge_Title)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wUsrCName_org)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wUsrCName)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wTeamName)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wAgentCName)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wTeamName_org)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wIsMainInCharge_org_Title)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wAction_Title)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this)).BeginInit();
            // 
            // pageHeader
            // 
            this.pageHeader.Controls.AddRange(new DataDynamics.ActiveReports.ARControl[] {
            this.pTitle,
            this.hAgentCode_Display,
            this.hAgentCName,
            this.hTeamName,
            this.hIsMainInCharge,
            this.hUsrCName_org,
            this.tbOutExportPDFDate,
            this.hUsrCName,
            this.txtOutExportPDFByCName,
            this.tbOutExportPDFByCName,
            this.hAction,
            this.hTeamName_org,
            this.txtOutExportPDFDate,
            this.tbOutExportPDFVersion,
            this.txtOutExportPDFVersion,
            this.hIsMainInCharge_org});
            this.pageHeader.Height = 1.32725F;
            this.pageHeader.Name = "pageHeader";
            this.pageHeader.Format += new System.EventHandler(this.pageHeader_Format);
            // 
            // pTitle
            // 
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
            // hTeamName
            // 
            this.hTeamName.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.hTeamName.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.hTeamName.Height = 0.2F;
            this.hTeamName.HyperLink = null;
            this.hTeamName.Left = 7.292F;
            this.hTeamName.Name = "hTeamName";
            this.hTeamName.Style = "font-family: PMingLiU; font-weight: bold; text-align: left";
            this.hTeamName.Text = "跟進組別(新)";
            this.hTeamName.Top = 1.121F;
            this.hTeamName.Width = 1.3F;
            // 
            // hIsMainInCharge
            // 
            this.hIsMainInCharge.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.hIsMainInCharge.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.hIsMainInCharge.Height = 0.2F;
            this.hIsMainInCharge.HyperLink = null;
            this.hIsMainInCharge.Left = 9.892F;
            this.hIsMainInCharge.Name = "hIsMainInCharge";
            this.hIsMainInCharge.Style = "font-family: PMingLiU; font-weight: bold";
            this.hIsMainInCharge.Text = "主/副跟進(新)";
            this.hIsMainInCharge.Top = 1.121F;
            this.hIsMainInCharge.Width = 1.3F;
            // 
            // hUsrCName_org
            // 
            this.hUsrCName_org.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.hUsrCName_org.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.hUsrCName_org.Height = 0.2F;
            this.hUsrCName_org.HyperLink = null;
            this.hUsrCName_org.Left = 3.902F;
            this.hUsrCName_org.Name = "hUsrCName_org";
            this.hUsrCName_org.Style = "font-family: PMingLiU; font-weight: bold; text-align: left";
            this.hUsrCName_org.Text = "跟進員工(現)";
            this.hUsrCName_org.Top = 1.121F;
            this.hUsrCName_org.Width = 1.3F;
            // 
            // tbOutExportPDFDate
            // 
            this.tbOutExportPDFDate.Height = 0.2F;
            this.tbOutExportPDFDate.HyperLink = null;
            this.tbOutExportPDFDate.Left = 8.239F;
            this.tbOutExportPDFDate.Name = "tbOutExportPDFDate";
            this.tbOutExportPDFDate.Style = "font-family: PMingLiU; text-align: right; vertical-align: middle";
            this.tbOutExportPDFDate.Text = "列印日期: ";
            this.tbOutExportPDFDate.Top = 0.517F;
            this.tbOutExportPDFDate.Width = 1.387001F;
            // 
            // hUsrCName
            // 
            this.hUsrCName.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.hUsrCName.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.hUsrCName.Height = 0.2F;
            this.hUsrCName.HyperLink = null;
            this.hUsrCName.Left = 8.592F;
            this.hUsrCName.Name = "hUsrCName";
            this.hUsrCName.Style = "font-family: PMingLiU; font-weight: bold; text-align: left";
            this.hUsrCName.Text = "跟進員工(新)";
            this.hUsrCName.Top = 1.121F;
            this.hUsrCName.Width = 1.3F;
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
            // hAction
            // 
            this.hAction.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.hAction.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.hAction.Height = 0.2F;
            this.hAction.HyperLink = null;
            this.hAction.Left = 6.512F;
            this.hAction.Name = "hAction";
            this.hAction.Style = "font-family: PMingLiU; font-weight: bold; text-align: right";
            this.hAction.Text = "";
            this.hAction.Top = 1.121F;
            this.hAction.Width = 0.78F;
            // 
            // hTeamName_org
            // 
            this.hTeamName_org.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.hTeamName_org.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.hTeamName_org.Height = 0.2F;
            this.hTeamName_org.HyperLink = null;
            this.hTeamName_org.Left = 2.602F;
            this.hTeamName_org.Name = "hTeamName_org";
            this.hTeamName_org.Style = "font-family: PMingLiU; font-weight: bold";
            this.hTeamName_org.Text = "跟進組別(現)";
            this.hTeamName_org.Top = 1.121F;
            this.hTeamName_org.Width = 1.3F;
            // 
            // txtOutExportPDFDate
            // 
            this.txtOutExportPDFDate.DataField = "=param:pOutExportPDFDate";
            this.txtOutExportPDFDate.Height = 0.2F;
            this.txtOutExportPDFDate.Left = 9.629001F;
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
            this.txtOutExportPDFVersion.Left = 9.629001F;
            this.txtOutExportPDFVersion.Name = "txtOutExportPDFVersion";
            this.txtOutExportPDFVersion.Text = "@pOutExportPDFVersion";
            this.txtOutExportPDFVersion.Top = 0.802F;
            this.txtOutExportPDFVersion.Width = 1.222F;
            // 
            // hIsMainInCharge_org
            // 
            this.hIsMainInCharge_org.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.hIsMainInCharge_org.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.hIsMainInCharge_org.Height = 0.2F;
            this.hIsMainInCharge_org.HyperLink = null;
            this.hIsMainInCharge_org.Left = 5.212F;
            this.hIsMainInCharge_org.Name = "hIsMainInCharge_org";
            this.hIsMainInCharge_org.Style = "font-family: PMingLiU; font-weight: bold; text-align: left";
            this.hIsMainInCharge_org.Text = "主/副跟進(現)";
            this.hIsMainInCharge_org.Top = 1.121F;
            this.hIsMainInCharge_org.Width = 1.3F;
            // 
            // detail
            // 
            this.detail.ColumnSpacing = 0F;
            this.detail.Controls.AddRange(new DataDynamics.ActiveReports.ARControl[] {
            this.wAgentCode_Display,
            this.line21,
            this.wIsMainInCharge_Title,
            this.wUsrCName_org,
            this.wUsrCName,
            this.wTeamName,
            this.wAgentCName,
            this.wTeamName_org,
            this.wIsMainInCharge_org_Title,
            this.wAction_Title});
            this.detail.Height = 0.22125F;
            this.detail.Name = "detail";
            this.detail.Format += new System.EventHandler(this.detail_Format);
            // 
            // wAgentCode_Display
            // 
            this.wAgentCode_Display.DataField = "wAgentCode_Display";
            this.wAgentCode_Display.Height = 0.2F;
            this.wAgentCode_Display.Left = 0F;
            this.wAgentCode_Display.Name = "wAgentCode_Display";
            this.wAgentCode_Display.OutputFormat = "yyyy-MM-dd";
            this.wAgentCode_Display.Style = "font-family: PMingLiU; text-align: left";
            this.wAgentCode_Display.Text = "wAgentCode_Display";
            this.wAgentCode_Display.Top = 0F;
            this.wAgentCode_Display.Width = 1.302F;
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
            // wIsMainInCharge_Title
            // 
            this.wIsMainInCharge_Title.DataField = "wIsMainInCharge_Title";
            this.wIsMainInCharge_Title.Height = 0.2F;
            this.wIsMainInCharge_Title.Left = 9.892F;
            this.wIsMainInCharge_Title.Name = "wIsMainInCharge_Title";
            this.wIsMainInCharge_Title.Style = "font-family: PMingLiU";
            this.wIsMainInCharge_Title.Text = "wIsMainInCharge_Title";
            this.wIsMainInCharge_Title.Top = 0F;
            this.wIsMainInCharge_Title.Width = 1.3F;
            // 
            // wUsrCName_org
            // 
            this.wUsrCName_org.DataField = "wUsrCName_org";
            this.wUsrCName_org.Height = 0.2F;
            this.wUsrCName_org.Left = 3.902F;
            this.wUsrCName_org.Name = "wUsrCName_org";
            this.wUsrCName_org.OutputFormat = "#,##0.0###";
            this.wUsrCName_org.Style = "color: Black; font-family: PMingLiU; font-size: 10pt; text-align: left";
            this.wUsrCName_org.Text = "wUsrCName_org";
            this.wUsrCName_org.Top = 0F;
            this.wUsrCName_org.Width = 1.299999F;
            // 
            // wUsrCName
            // 
            this.wUsrCName.DataField = "wUsrCName";
            this.wUsrCName.Height = 0.2F;
            this.wUsrCName.Left = 8.592F;
            this.wUsrCName.Name = "wUsrCName";
            this.wUsrCName.Style = "font-family: PMingLiU; text-align: left";
            this.wUsrCName.Text = "wUsrCName";
            this.wUsrCName.Top = 0F;
            this.wUsrCName.Width = 1.3F;
            // 
            // wTeamName
            // 
            this.wTeamName.DataField = "wTeamName";
            this.wTeamName.Height = 0.2F;
            this.wTeamName.Left = 7.292F;
            this.wTeamName.Name = "wTeamName";
            this.wTeamName.Style = "font-family: PMingLiU; text-align: left";
            this.wTeamName.Text = "wTeamName";
            this.wTeamName.Top = 0F;
            this.wTeamName.Width = 1.3F;
            // 
            // wAgentCName
            // 
            this.wAgentCName.DataField = "wAgentCName";
            this.wAgentCName.Height = 0.2F;
            this.wAgentCName.Left = 1.302F;
            this.wAgentCName.Name = "wAgentCName";
            this.wAgentCName.OutputFormat = "HH:mm";
            this.wAgentCName.Style = "font-family: PMingLiU; text-align: left";
            this.wAgentCName.Text = "wAgentCName";
            this.wAgentCName.Top = 0F;
            this.wAgentCName.Width = 1.3F;
            // 
            // wTeamName_org
            // 
            this.wTeamName_org.DataField = "wTeamName_org";
            this.wTeamName_org.Height = 0.2F;
            this.wTeamName_org.Left = 2.602F;
            this.wTeamName_org.Name = "wTeamName_org";
            this.wTeamName_org.OutputFormat = "#,##0.0###";
            this.wTeamName_org.Style = "font-family: PMingLiU; font-size: 10pt; text-align: left; ddo-char-set: 0";
            this.wTeamName_org.Text = "wTeamName_org";
            this.wTeamName_org.Top = 0F;
            this.wTeamName_org.Width = 1.3F;
            // 
            // wIsMainInCharge_org_Title
            // 
            this.wIsMainInCharge_org_Title.DataField = "wIsMainInCharge_org_Title";
            this.wIsMainInCharge_org_Title.Height = 0.2F;
            this.wIsMainInCharge_org_Title.Left = 5.202F;
            this.wIsMainInCharge_org_Title.Name = "wIsMainInCharge_org_Title";
            this.wIsMainInCharge_org_Title.Style = "font-family: PMingLiU; font-size: 9pt; text-align: left";
            this.wIsMainInCharge_org_Title.Text = "wIsMainInCharge_org_Title";
            this.wIsMainInCharge_org_Title.Top = 0F;
            this.wIsMainInCharge_org_Title.Width = 1.31F;
            // 
            // wAction_Title
            // 
            this.wAction_Title.DataField = "wAction_Title";
            this.wAction_Title.Height = 0.2F;
            this.wAction_Title.Left = 6.512F;
            this.wAction_Title.Name = "wAction_Title";
            this.wAction_Title.Style = "font-family: PMingLiU; font-size: 9pt; text-align: left";
            this.wAction_Title.Text = "wAction_Title";
            this.wAction_Title.Top = 0F;
            this.wAction_Title.Width = 0.7800002F;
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
            ((System.ComponentModel.ISupportInitialize)(this.hTeamName)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.hIsMainInCharge)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.hUsrCName_org)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbOutExportPDFDate)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.hUsrCName)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtOutExportPDFByCName)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbOutExportPDFByCName)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.hAction)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.hTeamName_org)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtOutExportPDFDate)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbOutExportPDFVersion)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtOutExportPDFVersion)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.hIsMainInCharge_org)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wAgentCode_Display)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wIsMainInCharge_Title)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wUsrCName_org)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wUsrCName)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wTeamName)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wAgentCName)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wTeamName_org)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wIsMainInCharge_org_Title)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wAction_Title)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this)).EndInit();

        }
        #endregion
        private DataDynamics.ActiveReports.Label hAgentCode_Display;
        private DataDynamics.ActiveReports.Label hAgentCName;
        private DataDynamics.ActiveReports.Label hTeamName;
        private DataDynamics.ActiveReports.Label hIsMainInCharge;
        private DataDynamics.ActiveReports.Label hUsrCName_org;
        private DataDynamics.ActiveReports.Label tbOutExportPDFDate;
        private DataDynamics.ActiveReports.Line line21;
        private DataDynamics.ActiveReports.TextBox wIsMainInCharge_Title;
        private DataDynamics.ActiveReports.Label hUsrCName;
        private DataDynamics.ActiveReports.GroupHeader groupHeader1;
        private DataDynamics.ActiveReports.GroupFooter groupFooter1;
        private DataDynamics.ActiveReports.TextBox tbOutExportPDFByCName;
        private DataDynamics.ActiveReports.Label hAction;
        private DataDynamics.ActiveReports.Label hTeamName_org;
        private DataDynamics.ActiveReports.ReportHeader reportHeader1;
        private DataDynamics.ActiveReports.ReportFooter reportFooter1;
        private DataDynamics.ActiveReports.Label tbOutExportPDFVersion;
        private DataDynamics.ActiveReports.TextBox wUsrCName;
        private DataDynamics.ActiveReports.TextBox wTeamName;
        private DataDynamics.ActiveReports.Label pTitle;
        private DataDynamics.ActiveReports.TextBox txtOutExportPDFByCName;
        private DataDynamics.ActiveReports.TextBox txtOutExportPDFDate;
        private DataDynamics.ActiveReports.TextBox txtOutExportPDFVersion;
        private DataDynamics.ActiveReports.TextBox wAgentCode_Display;
        private DataDynamics.ActiveReports.TextBox wUsrCName_org;
        private DataDynamics.ActiveReports.TextBox wAgentCName;
        private DataDynamics.ActiveReports.TextBox wTeamName_org;
        private DataDynamics.ActiveReports.TextBox wIsMainInCharge_org_Title;
        private DataDynamics.ActiveReports.TextBox wAction_Title;
        private DataDynamics.ActiveReports.Label hIsMainInCharge_org;
    }
}
