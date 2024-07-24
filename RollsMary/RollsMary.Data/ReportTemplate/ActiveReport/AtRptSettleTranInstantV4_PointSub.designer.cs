namespace RollsMary.Data.ReportTemplate.ActiveReport {
    /// <summary>
    /// Summary description for AtRptSalarySummaryLocalComplex.
    /// </summary>
    partial class AtRptSettleTranInstantV4_PointSub {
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
            this.wRpt_Philip_CNY = new DataDynamics.ActiveReports.TextBox();
            this.wRpt_Philip_PHP = new DataDynamics.ActiveReports.TextBox();
            this.wFxRateStr = new DataDynamics.ActiveReports.TextBox();
            this.txtPointTransfer = new DataDynamics.ActiveReports.TextBox();
            this.line34 = new DataDynamics.ActiveReports.Line();
            this.wRpt_Philip_UDC = new DataDynamics.ActiveReports.TextBox();
            this.wRpt_Philip_HKD = new DataDynamics.ActiveReports.TextBox();
            this.line1 = new DataDynamics.ActiveReports.Line();
            this.line2 = new DataDynamics.ActiveReports.Line();
            this.line3 = new DataDynamics.ActiveReports.Line();
            this.line4 = new DataDynamics.ActiveReports.Line();
            this.line5 = new DataDynamics.ActiveReports.Line();
            this.line6 = new DataDynamics.ActiveReports.Line();
            this.line7 = new DataDynamics.ActiveReports.Line();
            this.pageFooter = new DataDynamics.ActiveReports.PageFooter();
            this.groupHeader1 = new DataDynamics.ActiveReports.GroupHeader();
            this.groupFooter1 = new DataDynamics.ActiveReports.GroupFooter();
            this.groupHeader2 = new DataDynamics.ActiveReports.GroupHeader();
            this.groupFooter2 = new DataDynamics.ActiveReports.GroupFooter();
            this.reportHeader1 = new DataDynamics.ActiveReports.ReportHeader();
            this.reportFooter1 = new DataDynamics.ActiveReports.ReportFooter();
            ((System.ComponentModel.ISupportInitialize)(this.wRpt_Philip_CNY)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wRpt_Philip_PHP)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wFxRateStr)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtPointTransfer)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wRpt_Philip_UDC)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wRpt_Philip_HKD)).BeginInit();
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
            this.wRpt_Philip_CNY,
            this.wRpt_Philip_PHP,
            this.wFxRateStr,
            this.txtPointTransfer,
            this.line34,
            this.wRpt_Philip_UDC,
            this.wRpt_Philip_HKD,
            this.line1,
            this.line2,
            this.line3,
            this.line4,
            this.line5,
            this.line6,
            this.line7});
            this.detail.Height = 0.2429444F;
            this.detail.Name = "detail";
            this.detail.Format += new System.EventHandler(this.detail_Format);
            // 
            // wRpt_Philip_CNY
            // 
            this.wRpt_Philip_CNY.DataField = "wRpt_Philip_CNY";
            this.wRpt_Philip_CNY.Height = 0.242F;
            this.wRpt_Philip_CNY.Left = 8.245001F;
            this.wRpt_Philip_CNY.Name = "wRpt_Philip_CNY";
            this.wRpt_Philip_CNY.OutputFormat = "#,###;(#,###)";
            this.wRpt_Philip_CNY.Padding = new DataDynamics.ActiveReports.PaddingEx(0, 2, 0, 0);
            this.wRpt_Philip_CNY.Style = "font-size: 9pt; vertical-align: middle; white-space: nowrap; ddo-char-set: 1";
            this.wRpt_Philip_CNY.Text = "wRpt_Philip_CNY";
            this.wRpt_Philip_CNY.Top = 0F;
            this.wRpt_Philip_CNY.Width = 2F;
            // 
            // wRpt_Philip_PHP
            // 
            this.wRpt_Philip_PHP.DataField = "wRpt_Philip_PHP";
            this.wRpt_Philip_PHP.Height = 0.242F;
            this.wRpt_Philip_PHP.Left = 2.243F;
            this.wRpt_Philip_PHP.Name = "wRpt_Philip_PHP";
            this.wRpt_Philip_PHP.OutputFormat = "#,###;(#,###)";
            this.wRpt_Philip_PHP.Padding = new DataDynamics.ActiveReports.PaddingEx(0, 2, 0, 0);
            this.wRpt_Philip_PHP.Style = "font-size: 9pt; vertical-align: middle; white-space: nowrap; ddo-char-set: 1";
            this.wRpt_Philip_PHP.Text = "wRpt_Philip_PHP";
            this.wRpt_Philip_PHP.Top = 0.002F;
            this.wRpt_Philip_PHP.Width = 2F;
            // 
            // wFxRateStr
            // 
            this.wFxRateStr.DataField = "wFxRateStr";
            this.wFxRateStr.Height = 0.242F;
            this.wFxRateStr.Left = 1.016F;
            this.wFxRateStr.Name = "wFxRateStr";
            this.wFxRateStr.OutputFormat = "#,###;(#,###)";
            this.wFxRateStr.Padding = new DataDynamics.ActiveReports.PaddingEx(0, 2, 0, 0);
            this.wFxRateStr.Style = "font-size: 9pt; vertical-align: middle; white-space: nowrap; ddo-char-set: 1";
            this.wFxRateStr.Text = "wFxRateStr";
            this.wFxRateStr.Top = 0.001999999F;
            this.wFxRateStr.Width = 1.227F;
            // 
            // txtPointTransfer
            // 
            this.txtPointTransfer.Height = 0.242F;
            this.txtPointTransfer.Left = 0.293F;
            this.txtPointTransfer.Name = "txtPointTransfer";
            this.txtPointTransfer.Padding = new DataDynamics.ActiveReports.PaddingEx(0, 2, 0, 0);
            this.txtPointTransfer.Style = "font-size: 9pt; vertical-align: middle; white-space: nowrap; ddo-char-set: 1";
            this.txtPointTransfer.Text = "調配積分";
            this.txtPointTransfer.Top = 0.001999999F;
            this.txtPointTransfer.Width = 0.72F;
            // 
            // line34
            // 
            this.line34.Height = 0.243F;
            this.line34.Left = 0.293F;
            this.line34.LineWeight = 1F;
            this.line34.Name = "line34";
            this.line34.Top = 0F;
            this.line34.Width = 0F;
            this.line34.X1 = 0.293F;
            this.line34.X2 = 0.293F;
            this.line34.Y1 = 0F;
            this.line34.Y2 = 0.243F;
            // 
            // wRpt_Philip_UDC
            // 
            this.wRpt_Philip_UDC.DataField = "wRpt_Philip_CNY";
            this.wRpt_Philip_UDC.Height = 0.242F;
            this.wRpt_Philip_UDC.Left = 6.243001F;
            this.wRpt_Philip_UDC.Name = "wRpt_Philip_UDC";
            this.wRpt_Philip_UDC.OutputFormat = "#,###;(#,###)";
            this.wRpt_Philip_UDC.Padding = new DataDynamics.ActiveReports.PaddingEx(0, 2, 0, 0);
            this.wRpt_Philip_UDC.Style = "font-size: 9pt; vertical-align: middle; white-space: nowrap; ddo-char-set: 1";
            this.wRpt_Philip_UDC.Text = "wRpt_Philip_UDC";
            this.wRpt_Philip_UDC.Top = 0F;
            this.wRpt_Philip_UDC.Width = 2F;
            // 
            // wRpt_Philip_HKD
            // 
            this.wRpt_Philip_HKD.DataField = "wRpt_Philip_HKD";
            this.wRpt_Philip_HKD.Height = 0.242F;
            this.wRpt_Philip_HKD.Left = 4.243F;
            this.wRpt_Philip_HKD.Name = "wRpt_Philip_HKD";
            this.wRpt_Philip_HKD.OutputFormat = "#,###;(#,###)";
            this.wRpt_Philip_HKD.Padding = new DataDynamics.ActiveReports.PaddingEx(0, 2, 0, 0);
            this.wRpt_Philip_HKD.Style = "font-size: 9pt; vertical-align: middle; white-space: nowrap; ddo-char-set: 1";
            this.wRpt_Philip_HKD.Text = "wRpt_Philip_HKD";
            this.wRpt_Philip_HKD.Top = 0F;
            this.wRpt_Philip_HKD.Width = 2F;
            // 
            // line1
            // 
            this.line1.Height = 0.006999999F;
            this.line1.Left = 0.296F;
            this.line1.LineWeight = 1F;
            this.line1.Name = "line1";
            this.line1.Top = 0.235F;
            this.line1.Width = 9.954F;
            this.line1.X1 = 0.296F;
            this.line1.X2 = 10.25F;
            this.line1.Y1 = 0.235F;
            this.line1.Y2 = 0.242F;
            // 
            // line2
            // 
            this.line2.Height = 0.243F;
            this.line2.Left = 1.016F;
            this.line2.LineWeight = 1F;
            this.line2.Name = "line2";
            this.line2.Top = 0F;
            this.line2.Width = 0F;
            this.line2.X1 = 1.016F;
            this.line2.X2 = 1.016F;
            this.line2.Y1 = 0F;
            this.line2.Y2 = 0.243F;
            // 
            // line3
            // 
            this.line3.Height = 0.243F;
            this.line3.Left = 2.246F;
            this.line3.LineWeight = 1F;
            this.line3.Name = "line3";
            this.line3.Top = 0F;
            this.line3.Width = 0F;
            this.line3.X1 = 2.246F;
            this.line3.X2 = 2.246F;
            this.line3.Y1 = 0F;
            this.line3.Y2 = 0.243F;
            // 
            // line4
            // 
            this.line4.Height = 0.243F;
            this.line4.Left = 4.246F;
            this.line4.LineWeight = 1F;
            this.line4.Name = "line4";
            this.line4.Top = 0F;
            this.line4.Width = 0F;
            this.line4.X1 = 4.246F;
            this.line4.X2 = 4.246F;
            this.line4.Y1 = 0F;
            this.line4.Y2 = 0.243F;
            // 
            // line5
            // 
            this.line5.Height = 0.243F;
            this.line5.Left = 6.246F;
            this.line5.LineWeight = 1F;
            this.line5.Name = "line5";
            this.line5.Top = 0F;
            this.line5.Width = 0F;
            this.line5.X1 = 6.246F;
            this.line5.X2 = 6.246F;
            this.line5.Y1 = 0F;
            this.line5.Y2 = 0.243F;
            // 
            // line6
            // 
            this.line6.Height = 0.243F;
            this.line6.Left = 8.245001F;
            this.line6.LineWeight = 1F;
            this.line6.Name = "line6";
            this.line6.Top = 0F;
            this.line6.Width = 0F;
            this.line6.X1 = 8.245001F;
            this.line6.X2 = 8.245001F;
            this.line6.Y1 = 0F;
            this.line6.Y2 = 0.243F;
            // 
            // line7
            // 
            this.line7.Height = 0.243F;
            this.line7.Left = 10.245F;
            this.line7.LineWeight = 1F;
            this.line7.Name = "line7";
            this.line7.Top = 0F;
            this.line7.Width = 0F;
            this.line7.X1 = 10.245F;
            this.line7.X2 = 10.245F;
            this.line7.Y1 = 0F;
            this.line7.Y2 = 0.243F;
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
            this.reportHeader1.Height = 0F;
            this.reportHeader1.Name = "reportHeader1";
            this.reportHeader1.Format += new System.EventHandler(this.reportHeader1_Format);
            // 
            // reportFooter1
            // 
            this.reportFooter1.Height = 0F;
            this.reportFooter1.KeepTogether = true;
            this.reportFooter1.Name = "reportFooter1";
            this.reportFooter1.Format += new System.EventHandler(this.reportFooter1_Format);
            // 
            // AtRptSettleTranInstantV4_PointSub
            // 
            this.Culture = new System.Globalization.CultureInfo("zh-HK");
            this.PageSettings.Orientation = DataDynamics.ActiveReports.Document.PageOrientation.Landscape;
            this.PageSettings.PaperHeight = 11F;
            this.PageSettings.PaperWidth = 8.5F;
            this.PrintWidth = 11.97F;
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
            ((System.ComponentModel.ISupportInitialize)(this.wRpt_Philip_CNY)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wRpt_Philip_PHP)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wFxRateStr)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtPointTransfer)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wRpt_Philip_UDC)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wRpt_Philip_HKD)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this)).EndInit();

        }
        #endregion
        private DataDynamics.ActiveReports.GroupHeader groupHeader1;
        private DataDynamics.ActiveReports.GroupFooter groupFooter1;
        private DataDynamics.ActiveReports.GroupHeader groupHeader2;
        private DataDynamics.ActiveReports.GroupFooter groupFooter2;
        private DataDynamics.ActiveReports.ReportHeader reportHeader1;
        private DataDynamics.ActiveReports.ReportFooter reportFooter1;
        private DataDynamics.ActiveReports.TextBox txtPointTransfer;
        private DataDynamics.ActiveReports.Line line34;
        private DataDynamics.ActiveReports.TextBox wFxRateStr;
        private DataDynamics.ActiveReports.TextBox wRpt_Philip_UDC;
        private DataDynamics.ActiveReports.TextBox wRpt_Philip_HKD;
        private DataDynamics.ActiveReports.Line line1;
        private DataDynamics.ActiveReports.Line line2;
        private DataDynamics.ActiveReports.Line line3;
        private DataDynamics.ActiveReports.Line line4;
        private DataDynamics.ActiveReports.Line line5;
        private DataDynamics.ActiveReports.Line line6;
        private DataDynamics.ActiveReports.TextBox wRpt_Philip_PHP;
        private DataDynamics.ActiveReports.TextBox wRpt_Philip_CNY;
        private DataDynamics.ActiveReports.Line line7;
    }
}
