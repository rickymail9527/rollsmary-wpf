namespace RollsMary.Data.ReportTemplate.ActiveReport
{
    /// <summary>
    /// Summary description for AtRptSalarySummaryLocalComplex.
    /// </summary>
    partial class AtRptSalaryStatement_Summary_RollSub_For_StarEmpire {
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
            this.detail = new DataDynamics.ActiveReports.Detail();
            this.textBox16 = new DataDynamics.ActiveReports.TextBox();
            this.wAgentAll_RollOrg = new DataDynamics.ActiveReports.TextBox();
            this.wDnAgentAll_RollOrg = new DataDynamics.ActiveReports.TextBox();
            this.wAllAgent_RollOrg = new DataDynamics.ActiveReports.TextBox();
            this.pageFooter = new DataDynamics.ActiveReports.PageFooter();
            this.groupHeader1 = new DataDynamics.ActiveReports.GroupHeader();
            this.groupFooter1 = new DataDynamics.ActiveReports.GroupFooter();
            this.groupHeader2 = new DataDynamics.ActiveReports.GroupHeader();
            this.groupFooter2 = new DataDynamics.ActiveReports.GroupFooter();
            this.reportHeader1 = new DataDynamics.ActiveReports.ReportHeader();
            this.txtTotalAmount = new DataDynamics.ActiveReports.TextBox();
            this.txtOriginalCurrency = new DataDynamics.ActiveReports.TextBox();
            this.txtThisAccount = new DataDynamics.ActiveReports.TextBox();
            this.txtSubAgent = new DataDynamics.ActiveReports.TextBox();
            this.txtOverall = new DataDynamics.ActiveReports.TextBox();
            this.line1 = new DataDynamics.ActiveReports.Line();
            this.line2 = new DataDynamics.ActiveReports.Line();
            this.reportFooter1 = new DataDynamics.ActiveReports.ReportFooter();
            this.txtTotalCount = new DataDynamics.ActiveReports.TextBox();
            this.txtTotalRollingInHKD = new DataDynamics.ActiveReports.TextBox();
            this.wTotAgentAll_RollOrg = new DataDynamics.ActiveReports.TextBox();
            this.wTotDnAgentAll_RollOrg = new DataDynamics.ActiveReports.TextBox();
            this.wTotAllAgent_RollOrg = new DataDynamics.ActiveReports.TextBox();
            this.line3 = new DataDynamics.ActiveReports.Line();
            this.line4 = new DataDynamics.ActiveReports.Line();
            this.line6 = new DataDynamics.ActiveReports.Line();
            this.line5 = new DataDynamics.ActiveReports.Line();
            ((System.ComponentModel.ISupportInitialize)(this.textBox16)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wAgentAll_RollOrg)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wDnAgentAll_RollOrg)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wAllAgent_RollOrg)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtTotalAmount)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtOriginalCurrency)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtThisAccount)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtSubAgent)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtOverall)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtTotalCount)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtTotalRollingInHKD)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wTotAgentAll_RollOrg)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wTotDnAgentAll_RollOrg)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wTotAllAgent_RollOrg)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this)).BeginInit();
            // 
            // pageHeader
            // 
            this.pageHeader.Height = 0F;
            this.pageHeader.Name = "pageHeader";
            this.pageHeader.Format += new System.EventHandler(this.pageHeader_Format);
            // 
            // detail
            // 
            this.detail.ColumnSpacing = 0F;
            this.detail.Controls.AddRange(new DataDynamics.ActiveReports.ARControl[] {
            this.textBox16,
            this.wAgentAll_RollOrg,
            this.wDnAgentAll_RollOrg,
            this.wAllAgent_RollOrg});
            this.detail.Height = 0.2308334F;
            this.detail.Name = "detail";
            this.detail.Format += new System.EventHandler(this.detail_Format);
            // 
            // textBox16
            // 
            this.textBox16.DataField = "wCurrCode";
            this.textBox16.Height = 0.215F;
            this.textBox16.Left = 0F;
            this.textBox16.Name = "textBox16";
            this.textBox16.Style = "font-family: 微軟正黑體; font-size: 9pt; vertical-align: middle; white-space: nowrap; " +
    "ddo-char-set: 0";
            this.textBox16.Text = "wCurrCode";
            this.textBox16.Top = 0F;
            this.textBox16.Width = 1.2F;
            // 
            // wAgentAll_RollOrg
            // 
            this.wAgentAll_RollOrg.DataField = "wAgentAll_RollOrg";
            this.wAgentAll_RollOrg.Height = 0.215F;
            this.wAgentAll_RollOrg.Left = 0.8570001F;
            this.wAgentAll_RollOrg.Name = "wAgentAll_RollOrg";
            this.wAgentAll_RollOrg.OutputFormat = "#,###.##萬;-#,###.##萬";
            this.wAgentAll_RollOrg.Style = "font-family: 微軟正黑體; font-size: 9pt; text-align: right; vertical-align: middle; wh" +
    "ite-space: nowrap; ddo-char-set: 0";
            this.wAgentAll_RollOrg.Text = "wAgentAll_RollOrg";
            this.wAgentAll_RollOrg.Top = 0F;
            this.wAgentAll_RollOrg.Width = 1.2F;
            // 
            // wDnAgentAll_RollOrg
            // 
            this.wDnAgentAll_RollOrg.DataField = "wDnAgentAll_RollOrg";
            this.wDnAgentAll_RollOrg.Height = 0.215F;
            this.wDnAgentAll_RollOrg.Left = 2.071F;
            this.wDnAgentAll_RollOrg.Name = "wDnAgentAll_RollOrg";
            this.wDnAgentAll_RollOrg.OutputFormat = "#,###.##萬;-#,###.##萬";
            this.wDnAgentAll_RollOrg.Style = "font-family: 微軟正黑體; font-size: 9pt; text-align: right; vertical-align: middle; wh" +
    "ite-space: nowrap; ddo-char-set: 0";
            this.wDnAgentAll_RollOrg.Text = "wDnAgentAll_RollOrg";
            this.wDnAgentAll_RollOrg.Top = 0F;
            this.wDnAgentAll_RollOrg.Width = 1.2F;
            // 
            // wAllAgent_RollOrg
            // 
            this.wAllAgent_RollOrg.DataField = "wAllAgent_RollOrg";
            this.wAllAgent_RollOrg.Height = 0.215F;
            this.wAllAgent_RollOrg.Left = 3.254F;
            this.wAllAgent_RollOrg.Name = "wAllAgent_RollOrg";
            this.wAllAgent_RollOrg.OutputFormat = "#,###.##萬;-#,###.##萬";
            this.wAllAgent_RollOrg.Style = "font-family: 微軟正黑體; font-size: 9pt; text-align: right; vertical-align: middle; wh" +
    "ite-space: nowrap; ddo-char-set: 0";
            this.wAllAgent_RollOrg.Text = "wAllAgent_RollOrg";
            this.wAllAgent_RollOrg.Top = 0F;
            this.wAllAgent_RollOrg.Width = 1.2F;
            // 
            // pageFooter
            // 
            this.pageFooter.Height = 0F;
            this.pageFooter.Name = "pageFooter";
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
            // 
            // groupHeader2
            // 
            this.groupHeader2.Height = 0F;
            this.groupHeader2.Name = "groupHeader2";
            this.groupHeader2.Format += new System.EventHandler(this.groupHeader2_Format);
            // 
            // groupFooter2
            // 
            this.groupFooter2.Height = 0F;
            this.groupFooter2.Name = "groupFooter2";
            // 
            // reportHeader1
            // 
            this.reportHeader1.Controls.AddRange(new DataDynamics.ActiveReports.ARControl[] {
            this.txtTotalAmount,
            this.txtOriginalCurrency,
            this.txtThisAccount,
            this.txtSubAgent,
            this.txtOverall,
            this.line1,
            this.line2});
            this.reportHeader1.Height = 0.6145835F;
            this.reportHeader1.Name = "reportHeader1";
            this.reportHeader1.Format += new System.EventHandler(this.reportHeader1_Format);
            // 
            // txtTotalAmount
            // 
            this.txtTotalAmount.Height = 0.35F;
            this.txtTotalAmount.Left = 0F;
            this.txtTotalAmount.Name = "txtTotalAmount";
            this.txtTotalAmount.Style = "font-family: 微軟正黑體; font-size: 11.25pt; font-weight: bold; text-align: left; vert" +
    "ical-align: bottom; white-space: nowrap; ddo-char-set: 136";
            this.txtTotalAmount.Text = "本月全線總轉碼數:";
            this.txtTotalAmount.Top = 0F;
            this.txtTotalAmount.Width = 4.79F;
            // 
            // txtOriginalCurrency
            // 
            this.txtOriginalCurrency.Height = 0.2F;
            this.txtOriginalCurrency.Left = 0F;
            this.txtOriginalCurrency.Name = "txtOriginalCurrency";
            this.txtOriginalCurrency.Style = "font-family: 微軟正黑體; font-size: 9.75pt; text-align: center; vertical-align: bottom" +
    "; ddo-char-set: 0";
            this.txtOriginalCurrency.Text = "原幣值";
            this.txtOriginalCurrency.Top = 0.402F;
            this.txtOriginalCurrency.Width = 1.2F;
            // 
            // txtThisAccount
            // 
            this.txtThisAccount.Height = 0.2F;
            this.txtThisAccount.Left = 0.8570001F;
            this.txtThisAccount.Name = "txtThisAccount";
            this.txtThisAccount.Style = "font-family: 微軟正黑體; font-size: 9.75pt; text-align: right; vertical-align: bottom;" +
    " ddo-char-set: 0";
            this.txtThisAccount.Text = "本户";
            this.txtThisAccount.Top = 0.402F;
            this.txtThisAccount.Width = 1.2F;
            // 
            // txtSubAgent
            // 
            this.txtSubAgent.Height = 0.2F;
            this.txtSubAgent.Left = 2.071F;
            this.txtSubAgent.Name = "txtSubAgent";
            this.txtSubAgent.Style = "font-family: 微軟正黑體; font-size: 9.75pt; text-align: right; vertical-align: bottom;" +
    " ddo-char-set: 0";
            this.txtSubAgent.Text = "下線";
            this.txtSubAgent.Top = 0.402F;
            this.txtSubAgent.Width = 1.2F;
            // 
            // txtOverall
            // 
            this.txtOverall.Height = 0.2F;
            this.txtOverall.Left = 3.254F;
            this.txtOverall.Name = "txtOverall";
            this.txtOverall.Style = "font-family: 微軟正黑體; font-size: 9.75pt; text-align: right; vertical-align: bottom;" +
    " ddo-char-set: 0";
            this.txtOverall.Text = "全線";
            this.txtOverall.Top = 0.402F;
            this.txtOverall.Width = 1.2F;
            // 
            // line1
            // 
            this.line1.Height = 0F;
            this.line1.Left = 0F;
            this.line1.LineWeight = 1F;
            this.line1.Name = "line1";
            this.line1.Top = 0.6020001F;
            this.line1.Width = 4.79F;
            this.line1.X1 = 0F;
            this.line1.X2 = 4.79F;
            this.line1.Y1 = 0.6020001F;
            this.line1.Y2 = 0.6020001F;
            // 
            // line2
            // 
            this.line2.Height = 0F;
            this.line2.Left = 0F;
            this.line2.LineWeight = 1F;
            this.line2.Name = "line2";
            this.line2.Top = 0.35F;
            this.line2.Width = 4.79F;
            this.line2.X1 = 0F;
            this.line2.X2 = 4.79F;
            this.line2.Y1 = 0.35F;
            this.line2.Y2 = 0.35F;
            // 
            // reportFooter1
            // 
            this.reportFooter1.Controls.AddRange(new DataDynamics.ActiveReports.ARControl[] {
            this.txtTotalCount,
            this.txtTotalRollingInHKD,
            this.wTotAgentAll_RollOrg,
            this.wTotDnAgentAll_RollOrg,
            this.wTotAllAgent_RollOrg,
            this.line3,
            this.line4,
            this.line6,
            this.line5});
            this.reportFooter1.Height = 0.5927777F;
            this.reportFooter1.KeepTogether = true;
            this.reportFooter1.Name = "reportFooter1";
            this.reportFooter1.Format += new System.EventHandler(this.reportFooter1_Format);
            // 
            // txtTotalCount
            // 
            this.txtTotalCount.DataField = "=\"本月全線轉碼戶口數: \" + param:pRollAgentCount";
            this.txtTotalCount.Height = 0.35F;
            this.txtTotalCount.Left = 0F;
            this.txtTotalCount.Name = "txtTotalCount";
            this.txtTotalCount.Style = "font-family: 微軟正黑體; font-size: 11.25pt; font-weight: bold; text-align: left; vert" +
    "ical-align: bottom; white-space: nowrap; ddo-char-set: 0";
            this.txtTotalCount.Text = "本月全線轉碼戶口數:";
            this.txtTotalCount.Top = 0.215F;
            this.txtTotalCount.Width = 4.79F;
            // 
            // txtTotalRollingInHKD
            // 
            this.txtTotalRollingInHKD.Height = 0.215F;
            this.txtTotalRollingInHKD.Left = 0F;
            this.txtTotalRollingInHKD.Name = "txtTotalRollingInHKD";
            this.txtTotalRollingInHKD.Style = "font-family: 微軟正黑體; font-size: 9pt; vertical-align: middle; white-space: nowrap; " +
    "ddo-char-set: 0";
            this.txtTotalRollingInHKD.Text = "折合港幣總轉碼:";
            this.txtTotalRollingInHKD.Top = 0F;
            this.txtTotalRollingInHKD.Width = 1.2F;
            // 
            // wTotAgentAll_RollOrg
            // 
            this.wTotAgentAll_RollOrg.DataField = "wAgentAll_RollOrgHKD";
            this.wTotAgentAll_RollOrg.Height = 0.215F;
            this.wTotAgentAll_RollOrg.Left = 0.8570001F;
            this.wTotAgentAll_RollOrg.Name = "wTotAgentAll_RollOrg";
            this.wTotAgentAll_RollOrg.OutputFormat = "#,###.##萬;-#,###.##萬";
            this.wTotAgentAll_RollOrg.Style = "font-family: 微軟正黑體; font-size: 9pt; text-align: right; vertical-align: middle; wh" +
    "ite-space: nowrap; ddo-char-set: 0";
            this.wTotAgentAll_RollOrg.SummaryGroup = "detail";
            this.wTotAgentAll_RollOrg.SummaryRunning = DataDynamics.ActiveReports.SummaryRunning.Group;
            this.wTotAgentAll_RollOrg.SummaryType = DataDynamics.ActiveReports.SummaryType.GrandTotal;
            this.wTotAgentAll_RollOrg.Text = "wAgentAll_RollOrg";
            this.wTotAgentAll_RollOrg.Top = 0F;
            this.wTotAgentAll_RollOrg.Width = 1.2F;
            // 
            // wTotDnAgentAll_RollOrg
            // 
            this.wTotDnAgentAll_RollOrg.DataField = "wDnAgentAll_RollOrgHKD";
            this.wTotDnAgentAll_RollOrg.Height = 0.215F;
            this.wTotDnAgentAll_RollOrg.Left = 2.071F;
            this.wTotDnAgentAll_RollOrg.Name = "wTotDnAgentAll_RollOrg";
            this.wTotDnAgentAll_RollOrg.OutputFormat = "#,###.##萬;-#,###.##萬";
            this.wTotDnAgentAll_RollOrg.Style = "font-family: 微軟正黑體; font-size: 9pt; text-align: right; vertical-align: middle; wh" +
    "ite-space: nowrap; ddo-char-set: 0";
            this.wTotDnAgentAll_RollOrg.SummaryGroup = "detail";
            this.wTotDnAgentAll_RollOrg.SummaryRunning = DataDynamics.ActiveReports.SummaryRunning.Group;
            this.wTotDnAgentAll_RollOrg.SummaryType = DataDynamics.ActiveReports.SummaryType.GrandTotal;
            this.wTotDnAgentAll_RollOrg.Text = "wDnAgentAll_RollOrg";
            this.wTotDnAgentAll_RollOrg.Top = 0F;
            this.wTotDnAgentAll_RollOrg.Width = 1.2F;
            // 
            // wTotAllAgent_RollOrg
            // 
            this.wTotAllAgent_RollOrg.DataField = "wAllAgent_RollOrgHKD";
            this.wTotAllAgent_RollOrg.Height = 0.215F;
            this.wTotAllAgent_RollOrg.Left = 3.254F;
            this.wTotAllAgent_RollOrg.Name = "wTotAllAgent_RollOrg";
            this.wTotAllAgent_RollOrg.OutputFormat = "#,###.##萬;-#,###.##萬";
            this.wTotAllAgent_RollOrg.Style = "font-family: 微軟正黑體; font-size: 9pt; text-align: right; vertical-align: middle; wh" +
    "ite-space: nowrap; ddo-char-set: 0";
            this.wTotAllAgent_RollOrg.SummaryGroup = "detail";
            this.wTotAllAgent_RollOrg.SummaryRunning = DataDynamics.ActiveReports.SummaryRunning.Group;
            this.wTotAllAgent_RollOrg.SummaryType = DataDynamics.ActiveReports.SummaryType.GrandTotal;
            this.wTotAllAgent_RollOrg.Text = "wAllAgent_RollOrg";
            this.wTotAllAgent_RollOrg.Top = 0F;
            this.wTotAllAgent_RollOrg.Width = 1.2F;
            // 
            // line3
            // 
            this.line3.Height = 0F;
            this.line3.Left = 0F;
            this.line3.LineWeight = 1F;
            this.line3.Name = "line3";
            this.line3.Top = 0.565F;
            this.line3.Width = 4.79F;
            this.line3.X1 = 0F;
            this.line3.X2 = 4.79F;
            this.line3.Y1 = 0.565F;
            this.line3.Y2 = 0.565F;
            // 
            // line4
            // 
            this.line4.Height = 0F;
            this.line4.Left = 0F;
            this.line4.LineWeight = 1F;
            this.line4.Name = "line4";
            this.line4.Top = 0.215F;
            this.line4.Width = 4.79F;
            this.line4.X1 = 0F;
            this.line4.X2 = 4.79F;
            this.line4.Y1 = 0.215F;
            this.line4.Y2 = 0.215F;
            // 
            // line6
            // 
            this.line6.Height = 0F;
            this.line6.Left = 0F;
            this.line6.LineWeight = 1F;
            this.line6.Name = "line6";
            this.line6.Top = 0F;
            this.line6.Width = 4.79F;
            this.line6.X1 = 0F;
            this.line6.X2 = 4.79F;
            this.line6.Y1 = 0F;
            this.line6.Y2 = 0F;
            // 
            // line5
            // 
            this.line5.Height = 0F;
            this.line5.Left = 0F;
            this.line5.LineWeight = 1F;
            this.line5.Name = "line5";
            this.line5.Top = 0.237F;
            this.line5.Width = 4.790001F;
            this.line5.X1 = 0F;
            this.line5.X2 = 4.790001F;
            this.line5.Y1 = 0.237F;
            this.line5.Y2 = 0.237F;
            // 
            // AtRptSalaryStatement_Summary_RollSub_For_StarEmpire
            // 
            this.Culture = new System.Globalization.CultureInfo("zh-HK");
            this.PageSettings.Orientation = DataDynamics.ActiveReports.Document.PageOrientation.Landscape;
            this.PageSettings.PaperHeight = 11F;
            this.PageSettings.PaperWidth = 8.5F;
            this.PrintWidth = 4.851912F;
            this.Sections.Add(this.reportHeader1);
            this.Sections.Add(this.pageHeader);
            this.Sections.Add(this.groupHeader1);
            this.Sections.Add(this.groupHeader2);
            this.Sections.Add(this.detail);
            this.Sections.Add(this.groupFooter2);
            this.Sections.Add(this.groupFooter1);
            this.Sections.Add(this.pageFooter);
            this.Sections.Add(this.reportFooter1);
            this.StyleSheet.Add(new DDCssLib.StyleSheetRule("font-family: Arial; font-style: normal; text-decoration: none; font-weight: norma" +
            "l; font-size: 10pt; color: Black; ddo-char-set: 186", "Normal"));
            this.StyleSheet.Add(new DDCssLib.StyleSheetRule("font-size: 16pt; font-weight: bold", "Heading1", "Normal"));
            this.StyleSheet.Add(new DDCssLib.StyleSheetRule("font-family: Times New Roman; font-size: 14pt; font-weight: bold; font-style: ita" +
            "lic", "Heading2", "Normal"));
            this.StyleSheet.Add(new DDCssLib.StyleSheetRule("font-size: 13pt; font-weight: bold", "Heading3", "Normal"));
            ((System.ComponentModel.ISupportInitialize)(this.textBox16)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wAgentAll_RollOrg)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wDnAgentAll_RollOrg)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wAllAgent_RollOrg)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtTotalAmount)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtOriginalCurrency)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtThisAccount)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtSubAgent)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtOverall)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtTotalCount)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtTotalRollingInHKD)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wTotAgentAll_RollOrg)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wTotDnAgentAll_RollOrg)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wTotAllAgent_RollOrg)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this)).EndInit();

        }
        #endregion
        private DataDynamics.ActiveReports.TextBox textBox16;
        private DataDynamics.ActiveReports.TextBox wAgentAll_RollOrg;
        private DataDynamics.ActiveReports.TextBox wDnAgentAll_RollOrg;
        private DataDynamics.ActiveReports.TextBox wAllAgent_RollOrg;
        private DataDynamics.ActiveReports.GroupHeader groupHeader1;
        private DataDynamics.ActiveReports.GroupFooter groupFooter1;
        private DataDynamics.ActiveReports.GroupHeader groupHeader2;
        private DataDynamics.ActiveReports.GroupFooter groupFooter2;
        private DataDynamics.ActiveReports.ReportHeader reportHeader1;
        private DataDynamics.ActiveReports.ReportFooter reportFooter1;
		private DataDynamics.ActiveReports.TextBox txtTotalAmount;
		private DataDynamics.ActiveReports.TextBox txtTotalCount;
		private DataDynamics.ActiveReports.TextBox txtOriginalCurrency;
		private DataDynamics.ActiveReports.TextBox txtThisAccount;
		private DataDynamics.ActiveReports.TextBox txtSubAgent;
		private DataDynamics.ActiveReports.TextBox txtOverall;
		private DataDynamics.ActiveReports.TextBox txtTotalRollingInHKD;
		private DataDynamics.ActiveReports.TextBox wTotAgentAll_RollOrg;
		private DataDynamics.ActiveReports.TextBox wTotDnAgentAll_RollOrg;
		private DataDynamics.ActiveReports.TextBox wTotAllAgent_RollOrg;
		private DataDynamics.ActiveReports.Line line1;
		private DataDynamics.ActiveReports.Line line2;
		private DataDynamics.ActiveReports.Line line3;
		private DataDynamics.ActiveReports.Line line4;
		private DataDynamics.ActiveReports.Line line6;
		private DataDynamics.ActiveReports.Line line5;
	}
}
