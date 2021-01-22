namespace RollsMary.Data.ReportTemplate.ActiveReport
{
    /// <summary>
    /// Summary description for RptNewCodeLst.
    /// </summary>
    partial class RptNewCodeLst
    {
        private DataDynamics.ActiveReports.PageHeader pageHeader;
        public DataDynamics.ActiveReports.Detail detail;
        private DataDynamics.ActiveReports.PageFooter pageFooter;

        /// <summary>
        /// Clean up any resources being used.
        /// </summary>
        protected override void Dispose(bool disposing)
        {
            if (disposing)
            {
            }
            base.Dispose(disposing);
        }

        #region ActiveReport Designer generated code
        /// <summary>
        /// Required method for Designer support - do not modify
        /// the contents of this method with the code editor.
        /// </summary>
        private void InitializeComponent()
        {
            this.pageHeader = new DataDynamics.ActiveReports.PageHeader();
            this.label3 = new DataDynamics.ActiveReports.Label();
            this.pAgentCode = new DataDynamics.ActiveReports.TextBox();
            this.label21 = new DataDynamics.ActiveReports.Label();
            this.reportInfo1 = new DataDynamics.ActiveReports.ReportInfo();
            this.reportInfo2 = new DataDynamics.ActiveReports.ReportInfo();
            this.label20 = new DataDynamics.ActiveReports.Label();
            this.label1 = new DataDynamics.ActiveReports.Label();
            this.txtPrtDateTime = new DataDynamics.ActiveReports.TextBox();
            this.txtPrintedSite = new DataDynamics.ActiveReports.TextBox();
            this.lblPrintedSite = new DataDynamics.ActiveReports.Label();
            this.detail = new DataDynamics.ActiveReports.Detail();
            this.tbAgentCode1 = new DataDynamics.ActiveReports.TextBox();
            this.pageFooter = new DataDynamics.ActiveReports.PageFooter();
            ((System.ComponentModel.ISupportInitialize)(this.label3)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.pAgentCode)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label21)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.reportInfo1)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.reportInfo2)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label20)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label1)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtPrtDateTime)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtPrintedSite)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.lblPrintedSite)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbAgentCode1)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this)).BeginInit();
            // 
            // pageHeader
            // 
            this.pageHeader.Controls.AddRange(new DataDynamics.ActiveReports.ARControl[] {
            this.label3,
            this.pAgentCode,
            this.label21,
            this.reportInfo1,
            this.reportInfo2,
            this.label20,
            this.label1,
            this.txtPrtDateTime,
            this.txtPrintedSite,
            this.lblPrintedSite});
            this.pageHeader.Height = 1.00625F;
            this.pageHeader.Name = "pageHeader";
            // 
            // label3
            // 
            this.label3.Height = 0.2F;
            this.label3.HyperLink = null;
            this.label3.Left = 0F;
            this.label3.Name = "label3";
            this.label3.Style = "font-family: PMingLiU; text-align: right; vertical-align: middle";
            this.label3.Text = "戶口:";
            this.label3.Top = 0.8060001F;
            this.label3.Width = 0.406F;
            // 
            // pAgentCode
            // 
            this.pAgentCode.DataField = "=pAgentCode";
            this.pAgentCode.Height = 0.2F;
            this.pAgentCode.Left = 0.406F;
            this.pAgentCode.Name = "pAgentCode";
            this.pAgentCode.Style = "font-family: PMingLiU; vertical-align: middle";
            this.pAgentCode.Text = "@pAgentCode";
            this.pAgentCode.Top = 0.8060001F;
            this.pAgentCode.Width = 2.546F;
            // 
            // label21
            // 
            this.label21.Height = 0.2F;
            this.label21.HyperLink = null;
            this.label21.Left = 4.249F;
            this.label21.Name = "label21";
            this.label21.Style = "font-family: PMingLiU; text-align: right; vertical-align: middle";
            this.label21.Text = "頁數: ";
            this.label21.Top = 0.8059999F;
            this.label21.Width = 0.7289993F;
            // 
            // reportInfo1
            // 
            this.reportInfo1.FormatString = "{PageNumber} / {PageCount}";
            this.reportInfo1.Height = 0.2F;
            this.reportInfo1.Left = 4.992F;
            this.reportInfo1.MultiLine = false;
            this.reportInfo1.Name = "reportInfo1";
            this.reportInfo1.Style = "font-family: PMingLiU; text-align: right; vertical-align: middle";
            this.reportInfo1.Top = 0.8059999F;
            this.reportInfo1.Width = 1.248001F;
            // 
            // reportInfo2
            // 
            this.reportInfo2.FormatString = "{RunDateTime:yyyy-MM-dd HH:mm}";
            this.reportInfo2.Height = 0.2F;
            this.reportInfo2.Left = 2.81F;
            this.reportInfo2.MultiLine = false;
            this.reportInfo2.Name = "reportInfo2";
            this.reportInfo2.Style = "font-family: PMingLiU; text-align: right; vertical-align: middle";
            this.reportInfo2.Top = 0.543F;
            this.reportInfo2.Visible = false;
            this.reportInfo2.Width = 1.248F;
            // 
            // label20
            // 
            this.label20.Height = 0.2F;
            this.label20.HyperLink = null;
            this.label20.Left = 4.249F;
            this.label20.Name = "label20";
            this.label20.Style = "font-family: PMingLiU; text-align: right; vertical-align: middle";
            this.label20.Text = "列印日期: ";
            this.label20.Top = 0.406F;
            this.label20.Width = 0.729F;
            // 
            // label1
            // 
            this.label1.DataField = "=param:pCompGroupName + \"開戶格仔表\"";
            this.label1.Height = 0.294F;
            this.label1.HyperLink = null;
            this.label1.Left = 0F;
            this.label1.Name = "label1";
            this.label1.Style = "font-family: PMingLiU; font-size: 16pt; font-weight: bold; text-align: center";
            this.label1.Text = "[@pCompGroupName] + 開戶格仔表";
            this.label1.Top = 0F;
            this.label1.Width = 6.5F;
            // 
            // txtPrtDateTime
            // 
            this.txtPrtDateTime.DataField = "=param:pPrtDateTime";
            this.txtPrtDateTime.Height = 0.2F;
            this.txtPrtDateTime.Left = 4.992F;
            this.txtPrtDateTime.Name = "txtPrtDateTime";
            this.txtPrtDateTime.Style = "font-family: PMingLiU";
            this.txtPrtDateTime.Text = "@pPrtDateTime";
            this.txtPrtDateTime.Top = 0.406F;
            this.txtPrtDateTime.Width = 1.248F;
            // 
            // txtPrintedSite
            // 
            this.txtPrintedSite.DataField = "=param:pPrtSiteCName";
            this.txtPrintedSite.Height = 0.2F;
            this.txtPrintedSite.Left = 4.992F;
            this.txtPrintedSite.Name = "txtPrintedSite";
            this.txtPrintedSite.Style = "font-family: PMingLiU";
            this.txtPrintedSite.Text = "@pPrtSiteCName";
            this.txtPrintedSite.Top = 0.606F;
            this.txtPrintedSite.Width = 1.257001F;
            // 
            // lblPrintedSite
            // 
            this.lblPrintedSite.Height = 0.2F;
            this.lblPrintedSite.HyperLink = null;
            this.lblPrintedSite.Left = 4.249F;
            this.lblPrintedSite.Name = "lblPrintedSite";
            this.lblPrintedSite.Style = "font-family: PMingLiU; text-align: right; vertical-align: middle; ddo-char-set: 1" +
    "";
            this.lblPrintedSite.Text = "列印地點: ";
            this.lblPrintedSite.Top = 0.606F;
            this.lblPrintedSite.Width = 0.7429991F;
            // 
            // detail
            // 
            this.detail.ColumnCount = 8;
            this.detail.ColumnDirection = DataDynamics.ActiveReports.ColumnDirection.AcrossDown;
            this.detail.ColumnSpacing = 0F;
            this.detail.Controls.AddRange(new DataDynamics.ActiveReports.ARControl[] {
            this.tbAgentCode1});
            this.detail.Height = 0.203F;
            this.detail.Name = "detail";
            // 
            // tbAgentCode1
            // 
            this.tbAgentCode1.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbAgentCode1.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbAgentCode1.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbAgentCode1.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbAgentCode1.DataField = "wAgentCode";
            this.tbAgentCode1.Height = 0.2F;
            this.tbAgentCode1.Left = 0F;
            this.tbAgentCode1.Name = "tbAgentCode1";
            this.tbAgentCode1.Style = "font-family: PMingLiU; font-size: 10.2pt; text-align: left; ddo-char-set: 0";
            this.tbAgentCode1.Text = "AgentCode";
            this.tbAgentCode1.Top = 0.003F;
            this.tbAgentCode1.Width = 0.8100001F;
            // 
            // pageFooter
            // 
            this.pageFooter.Height = 0.25F;
            this.pageFooter.Name = "pageFooter";
            // 
            // RptNewCodeLst
            // 
            this.PageSettings.PaperHeight = 11F;
            this.PageSettings.PaperWidth = 8.5F;
            this.Sections.Add(this.pageHeader);
            this.Sections.Add(this.detail);
            this.Sections.Add(this.pageFooter);
            this.StyleSheet.Add(new DDCssLib.StyleSheetRule("font-family: Arial; font-style: normal; text-decoration: none; font-weight: norma" +
            "l; font-size: 10pt; color: Black", "Normal"));
            this.StyleSheet.Add(new DDCssLib.StyleSheetRule("font-size: 16pt; font-weight: bold", "Heading1", "Normal"));
            this.StyleSheet.Add(new DDCssLib.StyleSheetRule("font-family: Times New Roman; font-size: 14pt; font-weight: bold; font-style: ita" +
            "lic", "Heading2", "Normal"));
            this.StyleSheet.Add(new DDCssLib.StyleSheetRule("font-size: 13pt; font-weight: bold", "Heading3", "Normal"));
            ((System.ComponentModel.ISupportInitialize)(this.label3)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.pAgentCode)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label21)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.reportInfo1)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.reportInfo2)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label20)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label1)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtPrtDateTime)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtPrintedSite)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.lblPrintedSite)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbAgentCode1)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this)).EndInit();

        }
        #endregion

        private DataDynamics.ActiveReports.TextBox tbAgentCode1;
        private DataDynamics.ActiveReports.Label label3;
        private DataDynamics.ActiveReports.TextBox pAgentCode;
        private DataDynamics.ActiveReports.Label label21;
        private DataDynamics.ActiveReports.ReportInfo reportInfo1;
        private DataDynamics.ActiveReports.ReportInfo reportInfo2;
        private DataDynamics.ActiveReports.Label label20;
        private DataDynamics.ActiveReports.Label label1;
        private DataDynamics.ActiveReports.TextBox txtPrtDateTime;
        private DataDynamics.ActiveReports.TextBox txtPrintedSite;
        private DataDynamics.ActiveReports.Label lblPrintedSite;
    }
}
