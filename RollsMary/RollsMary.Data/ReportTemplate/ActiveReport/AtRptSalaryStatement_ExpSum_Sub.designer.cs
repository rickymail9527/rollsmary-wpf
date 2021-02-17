namespace RollsMary.Data.ReportTemplate.ActiveReport
{
    /// <summary>
    /// Summary description for AtRptChipTran2_Sub.
    /// </summary>
    partial class AtRptSalaryStatement_ExpSum_Sub {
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
            this.txtExpTypeCName = new DataDynamics.ActiveReports.TextBox();
            this.txtAmount = new DataDynamics.ActiveReports.TextBox();
            this.pageFooter = new DataDynamics.ActiveReports.PageFooter();
            this.textBox1 = new DataDynamics.ActiveReports.TextBox();
            this.txtTotal = new DataDynamics.ActiveReports.TextBox();
            this.line1 = new DataDynamics.ActiveReports.Line();
            this.line2 = new DataDynamics.ActiveReports.Line();
            this.line3 = new DataDynamics.ActiveReports.Line();
            this.reportHeader1 = new DataDynamics.ActiveReports.ReportHeader();
            this.txtTotalHKD = new DataDynamics.ActiveReports.Label();
            this.txtExpensesItems = new DataDynamics.ActiveReports.TextBox();
            this.reportFooter1 = new DataDynamics.ActiveReports.ReportFooter();
            ((System.ComponentModel.ISupportInitialize)(this.txtExpTypeCName)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtAmount)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox1)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtTotal)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtTotalHKD)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtExpensesItems)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this)).BeginInit();
            // 
            // pageHeader
            // 
            this.pageHeader.Height = 0F;
            this.pageHeader.Name = "pageHeader";
            // 
            // detail
            // 
            this.detail.ColumnSpacing = 0F;
            this.detail.Controls.AddRange(new DataDynamics.ActiveReports.ARControl[] {
            this.txtExpTypeCName,
            this.txtAmount});
            this.detail.Height = 0.2020833F;
            this.detail.KeepTogether = true;
            this.detail.Name = "detail";
            // 
            // txtExpTypeCName
            // 
            this.txtExpTypeCName.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtExpTypeCName.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtExpTypeCName.DataField = "wExpTypeCName";
            this.txtExpTypeCName.Height = 0.2F;
            this.txtExpTypeCName.Left = 0F;
            this.txtExpTypeCName.Name = "txtExpTypeCName";
            this.txtExpTypeCName.OutputFormat = "";
            this.txtExpTypeCName.Style = "background-color: #EEECE1; font-family: PMingLiU; text-align: right; vertical-ali" +
    "gn: middle";
            this.txtExpTypeCName.Text = "wExpTypeCName";
            this.txtExpTypeCName.Top = 0.002F;
            this.txtExpTypeCName.Width = 1F;
            // 
            // txtAmount
            // 
            this.txtAmount.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtAmount.DataField = "wAmount";
            this.txtAmount.Height = 0.2F;
            this.txtAmount.Left = 1F;
            this.txtAmount.Name = "txtAmount";
            this.txtAmount.OutputFormat = "#,##0.#### 元";
            this.txtAmount.Style = "background-color: #EEECE1; font-family: PMingLiU; text-align: right; vertical-ali" +
    "gn: middle";
            this.txtAmount.Text = "wAmount";
            this.txtAmount.Top = 0F;
            this.txtAmount.Width = 1.5F;
            // 
            // pageFooter
            // 
            this.pageFooter.Height = 0F;
            this.pageFooter.Name = "pageFooter";
            // 
            // textBox1
            // 
            this.textBox1.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox1.DataField = "wAmount";
            this.textBox1.Height = 0.2F;
            this.textBox1.Left = 1F;
            this.textBox1.Name = "textBox1";
            this.textBox1.OutputFormat = "#,##0.#### 元";
            this.textBox1.Style = "background-color: #EEECE1; font-family: PMingLiU; text-align: right; vertical-ali" +
    "gn: middle";
            this.textBox1.SummaryGroup = "detail";
            this.textBox1.SummaryRunning = DataDynamics.ActiveReports.SummaryRunning.Group;
            this.textBox1.SummaryType = DataDynamics.ActiveReports.SummaryType.GrandTotal;
            this.textBox1.Text = "wAmount";
            this.textBox1.Top = 0F;
            this.textBox1.Width = 1.5F;
            // 
            // txtTotal
            // 
            this.txtTotal.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtTotal.Height = 0.2F;
            this.txtTotal.Left = 0F;
            this.txtTotal.Name = "txtTotal";
            this.txtTotal.OutputFormat = "";
            this.txtTotal.Style = "background-color: #EEECE1; font-family: PMingLiU; text-align: right; vertical-ali" +
    "gn: middle";
            this.txtTotal.Text = "合計";
            this.txtTotal.Top = 0F;
            this.txtTotal.Width = 1F;
            // 
            // line1
            // 
            this.line1.Height = 0F;
            this.line1.Left = 0F;
            this.line1.LineStyle = DataDynamics.ActiveReports.LineStyle.Dash;
            this.line1.LineWeight = 1F;
            this.line1.Name = "line1";
            this.line1.Top = 0F;
            this.line1.Width = 2.5F;
            this.line1.X1 = 0F;
            this.line1.X2 = 2.5F;
            this.line1.Y1 = 0F;
            this.line1.Y2 = 0F;
            // 
            // line2
            // 
            this.line2.Height = 0F;
            this.line2.Left = 0F;
            this.line2.LineWeight = 1F;
            this.line2.Name = "line2";
            this.line2.Top = 0.2F;
            this.line2.Width = 2.5F;
            this.line2.X1 = 0F;
            this.line2.X2 = 2.5F;
            this.line2.Y1 = 0.2F;
            this.line2.Y2 = 0.2F;
            // 
            // line3
            // 
            this.line3.Height = 0F;
            this.line3.Left = 0F;
            this.line3.LineWeight = 1F;
            this.line3.Name = "line3";
            this.line3.Top = 0.222F;
            this.line3.Width = 2.5F;
            this.line3.X1 = 0F;
            this.line3.X2 = 2.5F;
            this.line3.Y1 = 0.222F;
            this.line3.Y2 = 0.222F;
            // 
            // reportHeader1
            // 
            this.reportHeader1.Controls.AddRange(new DataDynamics.ActiveReports.ARControl[] {
            this.txtExpensesItems,
            this.txtTotalHKD});
            this.reportHeader1.Height = 0.2114166F;
            this.reportHeader1.Name = "reportHeader1";
            // 
            // txtTotalHKD
            // 
            this.txtTotalHKD.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtTotalHKD.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtTotalHKD.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtTotalHKD.Height = 0.2F;
            this.txtTotalHKD.HyperLink = null;
            this.txtTotalHKD.Left = 1F;
            this.txtTotalHKD.Name = "txtTotalHKD";
            this.txtTotalHKD.Style = "background-color: #C4BD97; font-family: Microsoft Sans Serif; font-size: 8.25pt; " +
    "font-weight: bold; text-align: right; vertical-align: middle; ddo-char-set: 0";
            this.txtTotalHKD.Text = "總額 (港元)";
            this.txtTotalHKD.Top = 0F;
            this.txtTotalHKD.Width = 1.5F;
            // 
            // txtExpensesItems
            // 
            this.txtExpensesItems.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtExpensesItems.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtExpensesItems.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtExpensesItems.Height = 0.2F;
            this.txtExpensesItems.Left = 0F;
            this.txtExpensesItems.Name = "txtExpensesItems";
            this.txtExpensesItems.OutputFormat = "";
            this.txtExpensesItems.Style = "background-color: #C4BD97; font-family: PMingLiU; font-size: 8.25pt; font-weight:" +
    " bold; text-align: right; vertical-align: middle; ddo-char-set: 0";
            this.txtExpensesItems.Text = "消費事項";
            this.txtExpensesItems.Top = 0F;
            this.txtExpensesItems.Width = 1F;
            // 
            // reportFooter1
            // 
            this.reportFooter1.Controls.AddRange(new DataDynamics.ActiveReports.ARControl[] {
            this.textBox1,
            this.txtTotal,
            this.line1,
            this.line2,
            this.line3});
            this.reportFooter1.Height = 0.2291667F;
            this.reportFooter1.KeepTogether = true;
            this.reportFooter1.Name = "reportFooter1";
            // 
            // AtRptSalaryStatement_ExpSum_Sub
            // 
            this.PageSettings.PaperHeight = 11F;
            this.PageSettings.PaperWidth = 8.5F;
            this.PrintWidth = 2.520583F;
            this.Sections.Add(this.reportHeader1);
            this.Sections.Add(this.pageHeader);
            this.Sections.Add(this.detail);
            this.Sections.Add(this.pageFooter);
            this.Sections.Add(this.reportFooter1);
            this.StyleSheet.Add(new DDCssLib.StyleSheetRule("font-family: Arial; font-style: normal; text-decoration: none; font-weight: norma" +
            "l; font-size: 10pt; color: Black", "Normal"));
            this.StyleSheet.Add(new DDCssLib.StyleSheetRule("font-size: 16pt; font-weight: bold", "Heading1", "Normal"));
            this.StyleSheet.Add(new DDCssLib.StyleSheetRule("font-family: Times New Roman; font-size: 14pt; font-weight: bold; font-style: ita" +
            "lic", "Heading2", "Normal"));
            this.StyleSheet.Add(new DDCssLib.StyleSheetRule("font-size: 13pt; font-weight: bold", "Heading3", "Normal"));
            ((System.ComponentModel.ISupportInitialize)(this.txtExpTypeCName)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtAmount)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox1)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtTotal)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtTotalHKD)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtExpensesItems)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this)).EndInit();

        }
        #endregion

        private DataDynamics.ActiveReports.ReportHeader reportHeader1;
        private DataDynamics.ActiveReports.ReportFooter reportFooter1;
        private DataDynamics.ActiveReports.Label txtTotalHKD;
        private DataDynamics.ActiveReports.TextBox txtExpTypeCName;
        private DataDynamics.ActiveReports.TextBox txtExpensesItems;
        private DataDynamics.ActiveReports.TextBox txtAmount;
		private DataDynamics.ActiveReports.TextBox textBox1;
		private DataDynamics.ActiveReports.TextBox txtTotal;
		private DataDynamics.ActiveReports.Line line1;
		private DataDynamics.ActiveReports.Line line2;
		private DataDynamics.ActiveReports.Line line3;
	}
}
