using RollsMary.Share.Global.Constants;
namespace RollsMary.Data.ReportTemplate.ActiveReport {
    /// <summary>
    /// Summary description for AtRptCounterBalSettle_Sub.
    /// </summary>
    partial class AtRptMthEndExpenseTran_SubDtl2 {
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
            this.wEndDate = new DataDynamics.ActiveReports.TextBox();
            this.wDrinkGrp = new DataDynamics.ActiveReports.TextBox();
            this.wBalDebutExpensePoint = new DataDynamics.ActiveReports.TextBox();
            this.pageFooter = new DataDynamics.ActiveReports.PageFooter();
            this.reportHeader1 = new DataDynamics.ActiveReports.ReportHeader();
            this.label7 = new DataDynamics.ActiveReports.Label();
            this.label10 = new DataDynamics.ActiveReports.Label();
            this.label2 = new DataDynamics.ActiveReports.Label();
            this.reportFooter1 = new DataDynamics.ActiveReports.ReportFooter();
            ((System.ComponentModel.ISupportInitialize)(this.wEndDate)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wDrinkGrp)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wBalDebutExpensePoint)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label7)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label10)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label2)).BeginInit();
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
            this.wEndDate,
            this.wDrinkGrp,
            this.wBalDebutExpensePoint});
            this.detail.Height = 0.2083334F;
            this.detail.Name = "detail";
            this.detail.Format += new System.EventHandler(this.detail_Format);
            // 
            // wEndDate
            // 
            this.wEndDate.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.wEndDate.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.wEndDate.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.wEndDate.DataField = "wEndDate";
            this.wEndDate.Height = 0.2F;
            this.wEndDate.Left = 1.427F;
            this.wEndDate.Name = "wEndDate";
            this.wEndDate.OutputFormat = "yyyy-MM-dd";
            this.wEndDate.Padding = new DataDynamics.ActiveReports.PaddingEx(0, 0, 1, 0);
            this.wEndDate.Style = "font-family: Arial; text-align: left; vertical-align: middle";
            this.wEndDate.Text = "wEndDate";
            this.wEndDate.Top = 0F;
            this.wEndDate.Width = 0.9169998F;
            // 
            // wDrinkGrp
            // 
            this.wDrinkGrp.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.wDrinkGrp.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.wDrinkGrp.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.wDrinkGrp.DataField = "wDrinkGrp";
            this.wDrinkGrp.Height = 0.2F;
            this.wDrinkGrp.Left = 0.719F;
            this.wDrinkGrp.Name = "wDrinkGrp";
            this.wDrinkGrp.OutputFormat = "";
            this.wDrinkGrp.Padding = new DataDynamics.ActiveReports.PaddingEx(0, 0, 1, 0);
            this.wDrinkGrp.Style = "font-family: Arial; text-align: center; vertical-align: middle";
            this.wDrinkGrp.Text = "wDrinkGrp";
            this.wDrinkGrp.Top = 0F;
            this.wDrinkGrp.Width = 0.708F;
            // 
            // wBalDebutExpensePoint
            // 
            this.wBalDebutExpensePoint.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.wBalDebutExpensePoint.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.wBalDebutExpensePoint.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.wBalDebutExpensePoint.DataField = "wBalDebutExpensePoint";
            this.wBalDebutExpensePoint.Height = 0.2F;
            this.wBalDebutExpensePoint.Left = 0F;
            this.wBalDebutExpensePoint.Name = "wBalDebutExpensePoint";
            this.wBalDebutExpensePoint.OutputFormat = ConstantString.STR_AMT_FORMAT;
            this.wBalDebutExpensePoint.Style = "text-align: right; vertical-align: middle";
            this.wBalDebutExpensePoint.Text = "wBalDebutExpensePoint";
            this.wBalDebutExpensePoint.Top = 0F;
            this.wBalDebutExpensePoint.Width = 0.719F;
            // 
            // pageFooter
            // 
            this.pageFooter.Height = 0F;
            this.pageFooter.Name = "pageFooter";
            // 
            // reportHeader1
            // 
            this.reportHeader1.Controls.AddRange(new DataDynamics.ActiveReports.ARControl[] {
            this.label7,
            this.label10,
            this.label2});
            this.reportHeader1.Height = 0.2104167F;
            this.reportHeader1.Name = "reportHeader1";
            this.reportHeader1.Format += new System.EventHandler(this.reportHeader1_Format);
            // 
            // label7
            // 
            this.label7.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label7.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label7.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label7.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label7.Height = 0.2F;
            this.label7.HyperLink = null;
            this.label7.Left = 0F;
            this.label7.Name = "label7";
            this.label7.Style = "font-family: PMingLiU; font-size: 10pt; font-weight: bold; text-align: right; ddo" +
    "-char-set: 0";
            this.label7.Text = "積分結餘";
            this.label7.Top = 0F;
            this.label7.Width = 0.719F;
            // 
            // label10
            // 
            this.label10.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label10.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label10.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label10.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label10.Height = 0.2F;
            this.label10.HyperLink = null;
            this.label10.Left = 0.719F;
            this.label10.Name = "label10";
            this.label10.Style = "font-family: PMingLiU; font-size: 10pt; font-weight: bold; text-align: center; dd" +
    "o-char-set: 0";
            this.label10.Text = "類型";
            this.label10.Top = 0F;
            this.label10.Width = 0.708F;
            // 
            // label2
            // 
            this.label2.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label2.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label2.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label2.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label2.Height = 0.2F;
            this.label2.HyperLink = null;
            this.label2.Left = 1.427F;
            this.label2.Name = "label2";
            this.label2.Style = "font-family: PMingLiU; font-size: 10pt; font-weight: bold; text-align: left; ddo-" +
    "char-set: 0";
            this.label2.Text = "到期日";
            this.label2.Top = 0F;
            this.label2.Width = 0.9170001F;
            // 
            // reportFooter1
            // 
            this.reportFooter1.Height = 0F;
            this.reportFooter1.Name = "reportFooter1";
            // 
            // AtRptMthEndExpenseTran_SubDtl2
            // 
            this.PageSettings.PaperHeight = 11F;
            this.PageSettings.PaperWidth = 8.5F;
            this.PrintWidth = 2.374999F;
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
            ((System.ComponentModel.ISupportInitialize)(this.wEndDate)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wDrinkGrp)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wBalDebutExpensePoint)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label7)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label10)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label2)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this)).EndInit();

        }
        #endregion

        private DataDynamics.ActiveReports.ReportHeader reportHeader1;
        private DataDynamics.ActiveReports.ReportFooter reportFooter1;
        private DataDynamics.ActiveReports.TextBox wEndDate;
        private DataDynamics.ActiveReports.TextBox wDrinkGrp;
        private DataDynamics.ActiveReports.TextBox wBalDebutExpensePoint;
        private DataDynamics.ActiveReports.Label label7;
        private DataDynamics.ActiveReports.Label label10;
        private DataDynamics.ActiveReports.Label label2;
    }
}
