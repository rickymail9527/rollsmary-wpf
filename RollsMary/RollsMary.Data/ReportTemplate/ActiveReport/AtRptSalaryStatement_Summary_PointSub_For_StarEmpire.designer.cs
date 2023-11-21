namespace RollsMary.Data.ReportTemplate.ActiveReport {
    /// <summary>
    /// Summary description for AtRptSalarySummaryLocalComplex.
    /// </summary>
    partial class AtRptSalaryStatement_Summary_PointSub_For_StarEmpire {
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
            this.wYearMth = new DataDynamics.ActiveReports.TextBox();
            this.wHKD_SharePoint = new DataDynamics.ActiveReports.TextBox();
            this.wExpirePeriod = new DataDynamics.ActiveReports.TextBox();
            this.pageFooter = new DataDynamics.ActiveReports.PageFooter();
            this.groupHeader1 = new DataDynamics.ActiveReports.GroupHeader();
            this.groupFooter1 = new DataDynamics.ActiveReports.GroupFooter();
            this.groupHeader2 = new DataDynamics.ActiveReports.GroupHeader();
            this.groupFooter2 = new DataDynamics.ActiveReports.GroupFooter();
            this.reportHeader1 = new DataDynamics.ActiveReports.ReportHeader();
            this.txtPointsExpirationDate = new DataDynamics.ActiveReports.TextBox();
            this.txtCycle = new DataDynamics.ActiveReports.TextBox();
            this.textBox3 = new DataDynamics.ActiveReports.TextBox();
            this.txtExpirationDate = new DataDynamics.ActiveReports.TextBox();
            this.reportFooter1 = new DataDynamics.ActiveReports.ReportFooter();
            this.txtBalance = new DataDynamics.ActiveReports.TextBox();
            this.textBox7 = new DataDynamics.ActiveReports.TextBox();
            this.line4 = new DataDynamics.ActiveReports.Line();
            this.line6 = new DataDynamics.ActiveReports.Line();
            ((System.ComponentModel.ISupportInitialize)(this.wYearMth)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wHKD_SharePoint)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wExpirePeriod)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtPointsExpirationDate)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtCycle)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox3)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtExpirationDate)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtBalance)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox7)).BeginInit();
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
            this.wYearMth,
            this.wHKD_SharePoint,
            this.wExpirePeriod});
            this.detail.Height = 0.262F;
            this.detail.Name = "detail";
            this.detail.Format += new System.EventHandler(this.detail_Format);
            // 
            // wYearMth
            // 
            this.wYearMth.DataField = "wYearMth";
            this.wYearMth.Height = 0.215F;
            this.wYearMth.Left = 0F;
            this.wYearMth.Name = "wYearMth";
            this.wYearMth.Style = "font-family: 微軟正黑體; font-size: 9pt; text-align: center; vertical-align: middle; w" +
    "hite-space: nowrap; ddo-char-set: 0";
            this.wYearMth.Text = "wYearMth";
            this.wYearMth.Top = 0.02F;
            this.wYearMth.Width = 0.7F;
            // 
            // wHKD_SharePoint
            // 
            this.wHKD_SharePoint.DataField = "wHKD_SharePoint";
            this.wHKD_SharePoint.Height = 0.215F;
            this.wHKD_SharePoint.Left = 0.994F;
            this.wHKD_SharePoint.Name = "wHKD_SharePoint";
            this.wHKD_SharePoint.OutputFormat = "#,###;-#,###";
            this.wHKD_SharePoint.Style = "font-family: 微軟正黑體; font-size: 9pt; text-align: center; vertical-align: middle; w" +
    "hite-space: nowrap; ddo-char-set: 0";
            this.wHKD_SharePoint.Text = "wHKD_SharePoint";
            this.wHKD_SharePoint.Top = 0.02F;
            this.wHKD_SharePoint.Width = 0.8000001F;
            // 
            // wExpirePeriod
            // 
            this.wExpirePeriod.DataField = "wExpirePeriod";
            this.wExpirePeriod.Height = 0.215F;
            this.wExpirePeriod.Left = 2.165F;
            this.wExpirePeriod.Name = "wExpirePeriod";
            this.wExpirePeriod.Style = "font-family: 微軟正黑體; font-size: 9pt; text-align: center; vertical-align: middle; w" +
    "hite-space: nowrap; ddo-char-set: 0";
            this.wExpirePeriod.Text = "wExpirePeriod";
            this.wExpirePeriod.Top = 0.047F;
            this.wExpirePeriod.Width = 0.7F;
            // 
            // pageFooter
            // 
            this.pageFooter.Height = 0.21875F;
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
            this.txtPointsExpirationDate,
            this.txtCycle,
            this.textBox3,
            this.txtExpirationDate});
            this.reportHeader1.Height = 0.7500001F;
            this.reportHeader1.Name = "reportHeader1";
            this.reportHeader1.Format += new System.EventHandler(this.reportHeader1_Format);
            // 
            // txtPointsExpirationDate
            // 
            this.txtPointsExpirationDate.Height = 0.35F;
            this.txtPointsExpirationDate.Left = 0F;
            this.txtPointsExpirationDate.Name = "txtPointsExpirationDate";
            this.txtPointsExpirationDate.Style = "font-family: 微軟正黑體; font-size: 15.75pt; font-weight: bold; text-align: left; vert" +
    "ical-align: bottom; white-space: nowrap; ddo-char-set: 136";
            this.txtPointsExpirationDate.Text = "積分到期日:";
            this.txtPointsExpirationDate.Top = 0F;
            this.txtPointsExpirationDate.Width = 1.365F;
            // 
            // txtCycle
            // 
            this.txtCycle.Height = 0.4F;
            this.txtCycle.Left = 0F;
            this.txtCycle.Name = "txtCycle";
            this.txtCycle.Style = "font-family: 微軟正黑體; font-size: 9.75pt; font-weight: bold; text-align: center; ver" +
    "tical-align: middle; ddo-char-set: 136";
            this.txtCycle.Text = "週期";
            this.txtCycle.Top = 0.35F;
            this.txtCycle.Width = 0.7F;
            // 
            // textBox3
            // 
            this.textBox3.Height = 0.4F;
            this.textBox3.Left = 0.994F;
            this.textBox3.Name = "textBox3";
            this.textBox3.Style = "font-family: 微軟正黑體; font-size: 9.75pt; font-weight: bold; text-align: center; ver" +
    "tical-align: middle; ddo-char-set: 136";
            this.textBox3.Text = "HKD";
            this.textBox3.Top = 0.35F;
            this.textBox3.Width = 0.8F;
            // 
            // txtExpirationDate
            // 
            this.txtExpirationDate.Height = 0.4F;
            this.txtExpirationDate.Left = 2.165F;
            this.txtExpirationDate.Name = "txtExpirationDate";
            this.txtExpirationDate.Style = "font-family: 微軟正黑體; font-size: 9.75pt; font-weight: bold; text-align: center; ver" +
    "tical-align: middle; ddo-char-set: 136";
            this.txtExpirationDate.Text = "到期日";
            this.txtExpirationDate.Top = 0.35F;
            this.txtExpirationDate.Width = 0.7F;
            // 
            // reportFooter1
            // 
            this.reportFooter1.Controls.AddRange(new DataDynamics.ActiveReports.ARControl[] {
            this.txtBalance,
            this.textBox7,
            this.line4,
            this.line6});
            this.reportFooter1.Height = 0.2254167F;
            this.reportFooter1.KeepTogether = true;
            this.reportFooter1.Name = "reportFooter1";
            this.reportFooter1.Format += new System.EventHandler(this.reportFooter1_Format);
            // 
            // txtBalance
            // 
            this.txtBalance.Height = 0.215F;
            this.txtBalance.Left = 0F;
            this.txtBalance.Name = "txtBalance";
            this.txtBalance.Style = "font-family: 微軟正黑體; font-size: 9pt; vertical-align: middle; white-space: nowrap; " +
    "ddo-char-set: 0";
            this.txtBalance.Text = "結餘";
            this.txtBalance.Top = 0F;
            this.txtBalance.Width = 0.7F;
            // 
            // textBox7
            // 
            this.textBox7.DataField = "wHKD_SharePoint";
            this.textBox7.Height = 0.215F;
            this.textBox7.Left = 0.994F;
            this.textBox7.Name = "textBox7";
            this.textBox7.OutputFormat = "#,##0;-#,##0";
            this.textBox7.Style = "font-family: 微軟正黑體; font-size: 9pt; text-align: center; vertical-align: middle; w" +
    "hite-space: nowrap; ddo-char-set: 0";
            this.textBox7.SummaryGroup = "detail";
            this.textBox7.SummaryRunning = DataDynamics.ActiveReports.SummaryRunning.Group;
            this.textBox7.SummaryType = DataDynamics.ActiveReports.SummaryType.GrandTotal;
            this.textBox7.Text = "wHKD_SharePoint";
            this.textBox7.Top = 0F;
            this.textBox7.Width = 0.8000001F;
            // 
            // line4
            // 
            this.line4.Height = 0.00999999F;
            this.line4.Left = 0F;
            this.line4.LineWeight = 1F;
            this.line4.Name = "line4";
            this.line4.Top = 0.215F;
            this.line4.Width = 4.619F;
            this.line4.X1 = 0F;
            this.line4.X2 = 4.619F;
            this.line4.Y1 = 0.215F;
            this.line4.Y2 = 0.225F;
            // 
            // line6
            // 
            this.line6.Height = 0F;
            this.line6.Left = 0F;
            this.line6.LineWeight = 1F;
            this.line6.Name = "line6";
            this.line6.Top = 0F;
            this.line6.Width = 7.8F;
            this.line6.X1 = 0F;
            this.line6.X2 = 7.8F;
            this.line6.Y1 = 0F;
            this.line6.Y2 = 0F;
            // 
            // AtRptSalaryStatement_Summary_PointSub_For_StarEmpire
            // 
            this.Culture = new System.Globalization.CultureInfo("zh-HK");
            this.PageSettings.Orientation = DataDynamics.ActiveReports.Document.PageOrientation.Landscape;
            this.PageSettings.PaperHeight = 11F;
            this.PageSettings.PaperWidth = 8.5F;
            this.PrintWidth = 3.494942F;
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
            ((System.ComponentModel.ISupportInitialize)(this.wYearMth)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wHKD_SharePoint)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wExpirePeriod)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtPointsExpirationDate)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtCycle)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox3)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtExpirationDate)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtBalance)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox7)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this)).EndInit();

        }
        #endregion
        private DataDynamics.ActiveReports.TextBox wYearMth;
        private DataDynamics.ActiveReports.TextBox wHKD_SharePoint;
        private DataDynamics.ActiveReports.GroupHeader groupHeader1;
        private DataDynamics.ActiveReports.GroupFooter groupFooter1;
        private DataDynamics.ActiveReports.GroupHeader groupHeader2;
        private DataDynamics.ActiveReports.GroupFooter groupFooter2;
        private DataDynamics.ActiveReports.ReportHeader reportHeader1;
        private DataDynamics.ActiveReports.ReportFooter reportFooter1;
        private DataDynamics.ActiveReports.TextBox txtPointsExpirationDate;
        private DataDynamics.ActiveReports.TextBox txtCycle;
        private DataDynamics.ActiveReports.TextBox textBox3;
        private DataDynamics.ActiveReports.TextBox txtBalance;
        private DataDynamics.ActiveReports.TextBox textBox7;
        private DataDynamics.ActiveReports.Line line6;
        private DataDynamics.ActiveReports.TextBox txtExpirationDate;
        private DataDynamics.ActiveReports.TextBox wExpirePeriod;
        private DataDynamics.ActiveReports.Line line4;
    }
}
