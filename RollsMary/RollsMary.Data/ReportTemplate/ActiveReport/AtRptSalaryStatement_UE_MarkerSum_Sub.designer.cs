namespace RollsMary.Data.ReportTemplate.ActiveReport
{
    /// <summary>
    /// Summary description for AtRptChipTran2_Sub.
    /// </summary>
    partial class AtRptSalaryStatement_UE_MarkerSum_Sub {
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
            this.txtOutstanding = new DataDynamics.ActiveReports.TextBox();
            this.txtPenalty = new DataDynamics.ActiveReports.TextBox();
            this.txtAmount = new DataDynamics.ActiveReports.TextBox();
            this.txtLocalCurrency = new DataDynamics.ActiveReports.TextBox();
            this.pageFooter = new DataDynamics.ActiveReports.PageFooter();
            this.reportHeader1 = new DataDynamics.ActiveReports.ReportHeader();
            this.txtAmountNotyYetReturn = new DataDynamics.ActiveReports.Label();
            this.txtInterest = new DataDynamics.ActiveReports.Label();
            this.txtLoanAmount = new DataDynamics.ActiveReports.Label();
            this.txtAreaCurrency = new DataDynamics.ActiveReports.TextBox();
            this.reportFooter1 = new DataDynamics.ActiveReports.ReportFooter();
            ((System.ComponentModel.ISupportInitialize)(this.txtOutstanding)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtPenalty)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtAmount)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtLocalCurrency)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtAmountNotyYetReturn)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtInterest)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtLoanAmount)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtAreaCurrency)).BeginInit();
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
            this.txtOutstanding,
            this.txtPenalty,
            this.txtAmount,
            this.txtLocalCurrency});
            this.detail.Height = 0.2020833F;
            this.detail.KeepTogether = true;
            this.detail.Name = "detail";
            // 
            // txtOutstanding
            // 
            this.txtOutstanding.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtOutstanding.DataField = "wOutstanding";
            this.txtOutstanding.Height = 0.2F;
            this.txtOutstanding.Left = 6.16F;
            this.txtOutstanding.Name = "txtOutstanding";
            this.txtOutstanding.OutputFormat = "#,##0.####萬";
            this.txtOutstanding.Style = "background-color: White; font-family: PMingLiU; text-align: right; vertical-align" +
    ": middle";
            this.txtOutstanding.Text = "wOutstanding";
            this.txtOutstanding.Top = 0F;
            this.txtOutstanding.Width = 2.25F;
            // 
            // txtPenalty
            // 
            this.txtPenalty.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtPenalty.DataField = "wPenalty";
            this.txtPenalty.Height = 0.2F;
            this.txtPenalty.Left = 3.91F;
            this.txtPenalty.Name = "txtPenalty";
            this.txtPenalty.OutputFormat = "#,##0.####萬";
            this.txtPenalty.Style = "background-color: White; font-family: PMingLiU; text-align: right; vertical-align" +
    ": middle";
            this.txtPenalty.Text = "wPenalty";
            this.txtPenalty.Top = 0F;
            this.txtPenalty.Width = 2.25F;
            // 
            // txtAmount
            // 
            this.txtAmount.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtAmount.DataField = "wAmount";
            this.txtAmount.Height = 0.2F;
            this.txtAmount.Left = 1.66F;
            this.txtAmount.Name = "txtAmount";
            this.txtAmount.OutputFormat = "#,##0.####萬";
            this.txtAmount.Style = "background-color: White; font-family: PMingLiU; text-align: right; vertical-align" +
    ": middle";
            this.txtAmount.Text = "wAmount";
            this.txtAmount.Top = 0F;
            this.txtAmount.Width = 2.25F;
            // 
            // txtLocalCurrency
            // 
            this.txtLocalCurrency.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtLocalCurrency.DataField = "wLocalCurrency";
            this.txtLocalCurrency.Height = 0.2F;
            this.txtLocalCurrency.Left = 0F;
            this.txtLocalCurrency.Name = "txtLocalCurrency";
            this.txtLocalCurrency.Style = "background-color: White; font-family: PMingLiU; text-align: right; vertical-align" +
    ": middle";
            this.txtLocalCurrency.Text = "wLocalCurrency";
            this.txtLocalCurrency.Top = 0F;
            this.txtLocalCurrency.Width = 1.66F;
            // 
            // pageFooter
            // 
            this.pageFooter.Height = 0F;
            this.pageFooter.Name = "pageFooter";
            this.pageFooter.Visible = false;
            // 
            // reportHeader1
            // 
            this.reportHeader1.Controls.AddRange(new DataDynamics.ActiveReports.ARControl[] {
            this.txtAmountNotyYetReturn,
            this.txtInterest,
            this.txtLoanAmount,
            this.txtAreaCurrency});
            this.reportHeader1.Height = 0.2114167F;
            this.reportHeader1.Name = "reportHeader1";
            // 
            // txtAmountNotyYetReturn
            // 
            this.txtAmountNotyYetReturn.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtAmountNotyYetReturn.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtAmountNotyYetReturn.Height = 0.2F;
            this.txtAmountNotyYetReturn.HyperLink = null;
            this.txtAmountNotyYetReturn.Left = 6.16F;
            this.txtAmountNotyYetReturn.Name = "txtAmountNotyYetReturn";
            this.txtAmountNotyYetReturn.Style = "background-color: White; font-family: Microsoft Sans Serif; font-size: 8.25pt; fo" +
    "nt-weight: bold; text-align: right; vertical-align: middle; ddo-char-set: 0";
            this.txtAmountNotyYetReturn.Text = "未歸還";
            this.txtAmountNotyYetReturn.Top = 0F;
            this.txtAmountNotyYetReturn.Width = 2.25F;
            // 
            // txtInterest
            // 
            this.txtInterest.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtInterest.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtInterest.Height = 0.2F;
            this.txtInterest.HyperLink = null;
            this.txtInterest.Left = 3.91F;
            this.txtInterest.Name = "txtInterest";
            this.txtInterest.Style = "background-color: White; font-family: Microsoft Sans Serif; font-size: 8.25pt; fo" +
    "nt-weight: bold; text-align: right; vertical-align: middle; ddo-char-set: 0";
            this.txtInterest.Text = "利息*";
            this.txtInterest.Top = 0F;
            this.txtInterest.Width = 2.25F;
            // 
            // txtLoanAmount
            // 
            this.txtLoanAmount.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtLoanAmount.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtLoanAmount.Height = 0.2F;
            this.txtLoanAmount.HyperLink = null;
            this.txtLoanAmount.Left = 1.66F;
            this.txtLoanAmount.Name = "txtLoanAmount";
            this.txtLoanAmount.Style = "background-color: White; font-family: Microsoft Sans Serif; font-size: 8.25pt; fo" +
    "nt-weight: bold; text-align: right; vertical-align: middle; ddo-char-set: 0";
            this.txtLoanAmount.Text = "借貸額";
            this.txtLoanAmount.Top = 0.001F;
            this.txtLoanAmount.Width = 2.25F;
            // 
            // txtAreaCurrency
            // 
            this.txtAreaCurrency.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtAreaCurrency.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtAreaCurrency.Height = 0.2F;
            this.txtAreaCurrency.Left = 0F;
            this.txtAreaCurrency.Name = "txtAreaCurrency";
            this.txtAreaCurrency.OutputFormat = "";
            this.txtAreaCurrency.Style = "background-color: White; font-family: PMingLiU; font-size: 8.25pt; font-weight: b" +
    "old; text-align: right; vertical-align: middle; ddo-char-set: 0";
            this.txtAreaCurrency.Text = "地區貨幣";
            this.txtAreaCurrency.Top = 0F;
            this.txtAreaCurrency.Width = 1.66F;
            // 
            // reportFooter1
            // 
            this.reportFooter1.Height = 0F;
            this.reportFooter1.KeepTogether = true;
            this.reportFooter1.Name = "reportFooter1";
            this.reportFooter1.Visible = false;
            // 
            // AtRptSalaryStatement_UE_MarkerSum_Sub
            // 
            this.PageSettings.PaperHeight = 11F;
            this.PageSettings.PaperWidth = 8.5F;
            this.PrintWidth = 8.499584F;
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
            ((System.ComponentModel.ISupportInitialize)(this.txtOutstanding)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtPenalty)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtAmount)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtLocalCurrency)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtAmountNotyYetReturn)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtInterest)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtLoanAmount)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtAreaCurrency)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this)).EndInit();

        }
        #endregion

        private DataDynamics.ActiveReports.ReportHeader reportHeader1;
        private DataDynamics.ActiveReports.ReportFooter reportFooter1;
        private DataDynamics.ActiveReports.Label txtLoanAmount;
        private DataDynamics.ActiveReports.Label txtInterest;
        private DataDynamics.ActiveReports.Label txtAmountNotyYetReturn;
        private DataDynamics.ActiveReports.TextBox txtLocalCurrency;
        private DataDynamics.ActiveReports.TextBox txtOutstanding;
        private DataDynamics.ActiveReports.TextBox txtAreaCurrency;
        private DataDynamics.ActiveReports.TextBox txtPenalty;
        private DataDynamics.ActiveReports.TextBox txtAmount;
	}
}
