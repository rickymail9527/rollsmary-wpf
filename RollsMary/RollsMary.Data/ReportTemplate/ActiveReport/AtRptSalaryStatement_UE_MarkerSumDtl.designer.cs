namespace RollsMary.Data.ReportTemplate.ActiveReport {
    /// <summary>
    /// Summary description for AtRptMarker.
    /// </summary>
    partial class AtRptSalaryStatement_UE_MarkerSumDtl {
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
            this.wAmount = new DataDynamics.ActiveReports.TextBox();
            this.wOutstanding = new DataDynamics.ActiveReports.TextBox();
            this.wAgentCodeIn = new DataDynamics.ActiveReports.Label();
            this.wPenalty = new DataDynamics.ActiveReports.TextBox();
            this.wCurrCode = new DataDynamics.ActiveReports.TextBox();
            this.wAgentCode = new DataDynamics.ActiveReports.TextBox();
            this.textBox8 = new DataDynamics.ActiveReports.TextBox();
            this.pageFooter = new DataDynamics.ActiveReports.PageFooter();
            this.groupHeader1 = new DataDynamics.ActiveReports.GroupHeader();
            this.txtInterest = new DataDynamics.ActiveReports.Label();
            this.txtLoanAmount = new DataDynamics.ActiveReports.Label();
            this.txtAmountNotYetReturn = new DataDynamics.ActiveReports.Label();
            this.txtAgentName = new DataDynamics.ActiveReports.Label();
            this.txtCurrency = new DataDynamics.ActiveReports.Label();
            this.txtArea = new DataDynamics.ActiveReports.Label();
            this.groupFooter1 = new DataDynamics.ActiveReports.GroupFooter();
            this.reportHeader1 = new DataDynamics.ActiveReports.ReportHeader();
            this.txtTitle = new DataDynamics.ActiveReports.Label();
            this.subReport1 = new DataDynamics.ActiveReports.SubReport();
            this.label17 = new DataDynamics.ActiveReports.Label();
            this.label18 = new DataDynamics.ActiveReports.Label();
            this.textBox1 = new DataDynamics.ActiveReports.TextBox();
            this.label16 = new DataDynamics.ActiveReports.Label();
            this.label1 = new DataDynamics.ActiveReports.Label();
            this.label3 = new DataDynamics.ActiveReports.Label();
            this.label4 = new DataDynamics.ActiveReports.Label();
            this.textBox2 = new DataDynamics.ActiveReports.TextBox();
            this.reportFooter1 = new DataDynamics.ActiveReports.ReportFooter();
            ((System.ComponentModel.ISupportInitialize)(this.wAmount)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wOutstanding)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wAgentCodeIn)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wPenalty)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wCurrCode)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wAgentCode)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox8)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtInterest)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtLoanAmount)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtAmountNotYetReturn)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtAgentName)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtCurrency)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtArea)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtTitle)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label17)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label18)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox1)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label16)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label1)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label3)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label4)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox2)).BeginInit();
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
            this.wAmount,
            this.wOutstanding,
            this.wAgentCodeIn,
            this.wPenalty,
            this.wCurrCode,
            this.wAgentCode,
            this.textBox8});
            this.detail.Height = 0.2723334F;
            this.detail.KeepTogether = true;
            this.detail.Name = "detail";
            this.detail.Format += new System.EventHandler(this.detail_Format);
            // 
            // wAmount
            // 
            this.wAmount.DataField = "wAmount";
            this.wAmount.Height = 0.25F;
            this.wAmount.Left = 7.252F;
            this.wAmount.Name = "wAmount";
            this.wAmount.OutputFormat = "#,##0.####萬";
            this.wAmount.Style = "font-family: PMingLiU; font-size: 9pt; text-align: right; vertical-align: middle;" +
    " ddo-char-set: 0";
            this.wAmount.Text = "wAmount";
            this.wAmount.Top = 0F;
            this.wAmount.Width = 1.07F;
            // 
            // wOutstanding
            // 
            this.wOutstanding.DataField = "wOutstanding";
            this.wOutstanding.Height = 0.25F;
            this.wOutstanding.Left = 9.392F;
            this.wOutstanding.Name = "wOutstanding";
            this.wOutstanding.OutputFormat = "#,##0.####萬";
            this.wOutstanding.Style = "color: Red; font-family: PMingLiU; font-size: 9pt; text-align: right; vertical-al" +
    "ign: middle; ddo-char-set: 0";
            this.wOutstanding.Text = "wOutstanding";
            this.wOutstanding.Top = 0F;
            this.wOutstanding.Width = 1.070001F;
            // 
            // wAgentCodeIn
            // 
            this.wAgentCodeIn.DataField = "wAgentCodeIn";
            this.wAgentCodeIn.Height = 0.09400001F;
            this.wAgentCodeIn.HyperLink = null;
            this.wAgentCodeIn.Left = 0.167F;
            this.wAgentCodeIn.Name = "wAgentCodeIn";
            this.wAgentCodeIn.Style = "";
            this.wAgentCodeIn.Text = "";
            this.wAgentCodeIn.Top = 0.22F;
            this.wAgentCodeIn.Visible = false;
            this.wAgentCodeIn.Width = 0F;
            // 
            // wPenalty
            // 
            this.wPenalty.DataField = "wPenalty";
            this.wPenalty.Height = 0.25F;
            this.wPenalty.Left = 8.322001F;
            this.wPenalty.Name = "wPenalty";
            this.wPenalty.OutputFormat = "#,##0.####萬";
            this.wPenalty.Padding = new DataDynamics.ActiveReports.PaddingEx(3, 0, 0, 0);
            this.wPenalty.Style = "font-family: PMingLiU; font-size: 9pt; text-align: right; vertical-align: middle;" +
    " ddo-char-set: 0";
            this.wPenalty.Text = "wPenalty";
            this.wPenalty.Top = 0F;
            this.wPenalty.Width = 1.07F;
            // 
            // wCurrCode
            // 
            this.wCurrCode.DataField = "wCurrCode";
            this.wCurrCode.Height = 0.25F;
            this.wCurrCode.Left = 5.752F;
            this.wCurrCode.Name = "wCurrCode";
            this.wCurrCode.OutputFormat = "";
            this.wCurrCode.Style = "font-family: PMingLiU; font-size: 9pt; text-align: right; vertical-align: middle;" +
    " ddo-char-set: 0";
            this.wCurrCode.Text = "wCurrCode";
            this.wCurrCode.Top = 0F;
            this.wCurrCode.Width = 1.5F;
            // 
            // wAgentCode
            // 
            this.wAgentCode.DataField = "wAgentCode";
            this.wAgentCode.Height = 0.25F;
            this.wAgentCode.Left = 2.052F;
            this.wAgentCode.Name = "wAgentCode";
            this.wAgentCode.OutputFormat = "";
            this.wAgentCode.Style = "font-family: PMingLiU; font-size: 9pt; text-align: right; vertical-align: middle;" +
    " ddo-char-set: 0";
            this.wAgentCode.Text = "wAgentCode";
            this.wAgentCode.Top = 0F;
            this.wAgentCode.Width = 2.2F;
            // 
            // textBox8
            // 
            this.textBox8.DataField = "wLocationCName";
            this.textBox8.Height = 0.25F;
            this.textBox8.Left = 4.252F;
            this.textBox8.Name = "textBox8";
            this.textBox8.OutputFormat = "({0})";
            this.textBox8.Style = "font-family: PMingLiU; font-size: 9pt; text-align: right; vertical-align: middle;" +
    " ddo-char-set: 0";
            this.textBox8.Text = "wLocationCName";
            this.textBox8.Top = 0F;
            this.textBox8.Width = 1.5F;
            // 
            // pageFooter
            // 
            this.pageFooter.Height = 0F;
            this.pageFooter.Name = "pageFooter";
            // 
            // groupHeader1
            // 
            this.groupHeader1.Controls.AddRange(new DataDynamics.ActiveReports.ARControl[] {
            this.txtInterest,
            this.txtLoanAmount,
            this.txtAmountNotYetReturn,
            this.txtAgentName,
            this.txtCurrency,
            this.txtArea});
            this.groupHeader1.DataField = "wAgentCode";
            this.groupHeader1.Height = 0.5210001F;
            this.groupHeader1.Name = "groupHeader1";
            // 
            // txtInterest
            // 
            this.txtInterest.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtInterest.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtInterest.Height = 0.25F;
            this.txtInterest.HyperLink = null;
            this.txtInterest.Left = 8.322001F;
            this.txtInterest.Name = "txtInterest";
            this.txtInterest.Padding = new DataDynamics.ActiveReports.PaddingEx(3, 0, 0, 0);
            this.txtInterest.Style = "color: #494529; font-family: PMingLiU; font-size: 9pt; font-weight: bold; text-al" +
    "ign: right; vertical-align: middle; ddo-char-set: 136";
            this.txtInterest.Text = "利息";
            this.txtInterest.Top = 0.25F;
            this.txtInterest.Width = 1.07F;
            // 
            // txtLoanAmount
            // 
            this.txtLoanAmount.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtLoanAmount.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtLoanAmount.Height = 0.25F;
            this.txtLoanAmount.HyperLink = null;
            this.txtLoanAmount.Left = 7.252F;
            this.txtLoanAmount.Name = "txtLoanAmount";
            this.txtLoanAmount.Style = "color: #494529; font-family: PMingLiU; font-size: 9pt; font-weight: bold; text-al" +
    "ign: right; vertical-align: middle; ddo-char-set: 136";
            this.txtLoanAmount.Text = "借貸額";
            this.txtLoanAmount.Top = 0.25F;
            this.txtLoanAmount.Width = 1.07F;
            // 
            // txtAmountNotYetReturn
            // 
            this.txtAmountNotYetReturn.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtAmountNotYetReturn.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtAmountNotYetReturn.Height = 0.25F;
            this.txtAmountNotYetReturn.HyperLink = null;
            this.txtAmountNotYetReturn.Left = 9.392F;
            this.txtAmountNotYetReturn.Name = "txtAmountNotYetReturn";
            this.txtAmountNotYetReturn.Style = "color: #494529; font-family: PMingLiU; font-size: 9pt; font-weight: bold; text-al" +
    "ign: right; vertical-align: middle; ddo-char-set: 136";
            this.txtAmountNotYetReturn.Text = "未歸還";
            this.txtAmountNotYetReturn.Top = 0.25F;
            this.txtAmountNotYetReturn.Width = 1.07F;
            // 
            // txtAgentName
            // 
            this.txtAgentName.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtAgentName.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtAgentName.Height = 0.25F;
            this.txtAgentName.HyperLink = null;
            this.txtAgentName.Left = 2.052F;
            this.txtAgentName.Name = "txtAgentName";
            this.txtAgentName.Style = "color: #494529; font-family: PMingLiU; font-size: 9pt; font-weight: bold; text-al" +
    "ign: right; vertical-align: middle; ddo-char-set: 136";
            this.txtAgentName.Text = "戶口";
            this.txtAgentName.Top = 0.25F;
            this.txtAgentName.Width = 2.2F;
            // 
            // txtCurrency
            // 
            this.txtCurrency.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtCurrency.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtCurrency.Height = 0.25F;
            this.txtCurrency.HyperLink = null;
            this.txtCurrency.Left = 5.752F;
            this.txtCurrency.Name = "txtCurrency";
            this.txtCurrency.Style = "color: #494529; font-family: PMingLiU; font-size: 9pt; font-weight: bold; text-al" +
    "ign: right; vertical-align: middle; ddo-char-set: 136";
            this.txtCurrency.Text = "貨幣";
            this.txtCurrency.Top = 0.25F;
            this.txtCurrency.Width = 1.5F;
            // 
            // txtArea
            // 
            this.txtArea.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtArea.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtArea.Height = 0.25F;
            this.txtArea.HyperLink = null;
            this.txtArea.Left = 4.252F;
            this.txtArea.Name = "txtArea";
            this.txtArea.Style = "color: #494529; font-family: PMingLiU; font-size: 9pt; font-weight: bold; text-al" +
    "ign: right; vertical-align: middle; ddo-char-set: 136";
            this.txtArea.Text = "地區";
            this.txtArea.Top = 0.25F;
            this.txtArea.Width = 1.5F;
            // 
            // groupFooter1
            // 
            this.groupFooter1.CanGrow = false;
            this.groupFooter1.Height = 0.25F;
            this.groupFooter1.Name = "groupFooter1";
            this.groupFooter1.Format += new System.EventHandler(this.groupFooter1_Format);
            // 
            // reportHeader1
            // 
            this.reportHeader1.Controls.AddRange(new DataDynamics.ActiveReports.ARControl[] {
            this.txtTitle,
            this.subReport1,
            this.label17,
            this.label18,
            this.textBox1,
            this.label16,
            this.label1,
            this.label3,
            this.label4,
            this.textBox2});
            this.reportHeader1.Height = 2.93275F;
            this.reportHeader1.Name = "reportHeader1";
            this.reportHeader1.Format += new System.EventHandler(this.reportHeader1_Format);
            // 
            // txtTitle
            // 
            this.txtTitle.Height = 0.8F;
            this.txtTitle.HyperLink = null;
            this.txtTitle.Left = 4.942F;
            this.txtTitle.Name = "txtTitle";
            this.txtTitle.Style = "color: Black; font-family: 微軟正黑體; font-size: 20.25pt; font-weight: bold; text-ali" +
    "gn: left; vertical-align: middle";
            this.txtTitle.Text = "環球帝國佣金單 - 借款概況";
            this.txtTitle.Top = 0F;
            this.txtTitle.Width = 5.297F;
            // 
            // subReport1
            // 
            this.subReport1.CloseBorder = false;
            this.subReport1.Height = 1.447F;
            this.subReport1.Left = 1.962F;
            this.subReport1.Name = "subReport1";
            this.subReport1.Report = null;
            this.subReport1.ReportName = "subReport1";
            this.subReport1.Top = 1.434F;
            this.subReport1.Width = 8.410001F;
            // 
            // label17
            // 
            this.label17.DataField = "=param: pMonth";
            this.label17.Height = 0.4F;
            this.label17.HyperLink = null;
            this.label17.Left = 3.271F;
            this.label17.Name = "label17";
            this.label17.Style = "color: Black; font-family: 微軟正黑體; font-size: 13pt; text-align: left; vertical-ali" +
    "gn: middle; ddo-char-set: 0";
            this.label17.Text = "@pMonth";
            this.label17.Top = 0.973F;
            this.label17.Width = 0.9300002F;
            // 
            // label18
            // 
            this.label18.DataField = "=param: pYear";
            this.label18.Height = 0.4F;
            this.label18.HyperLink = null;
            this.label18.Left = 2.541F;
            this.label18.Name = "label18";
            this.label18.Style = "color: Black; font-family: 微軟正黑體; font-size: 13pt; text-align: left; vertical-ali" +
    "gn: middle; ddo-char-set: 0";
            this.label18.Text = "@pYear";
            this.label18.Top = 0.969F;
            this.label18.Width = 0.73F;
            // 
            // textBox1
            // 
            this.textBox1.DataField = "=param: pAgentCode";
            this.textBox1.Height = 0.396F;
            this.textBox1.Left = 5.536F;
            this.textBox1.MultiLine = false;
            this.textBox1.Name = "textBox1";
            this.textBox1.Style = "color: Black; font-family: 微軟正黑體; font-size: 13pt; text-align: left; vertical-ali" +
    "gn: middle; ddo-char-set: 0";
            this.textBox1.Text = "@pAgentCode";
            this.textBox1.Top = 0.973F;
            this.textBox1.Width = 1.156F;
            // 
            // label16
            // 
            this.label16.DataField = "=param: pAgentCName";
            this.label16.Height = 0.4F;
            this.label16.HyperLink = null;
            this.label16.Left = 6.692F;
            this.label16.Name = "label16";
            this.label16.Style = "color: Black; font-family: 微軟正黑體; font-size: 13pt; text-align: left; vertical-ali" +
    "gn: middle; ddo-char-set: 0";
            this.label16.Text = "@pAgentCName";
            this.label16.Top = 0.973F;
            this.label16.Width = 1.494001F;
            // 
            // label1
            // 
            this.label1.Height = 0.4F;
            this.label1.HyperLink = null;
            this.label1.Left = 1.962F;
            this.label1.Name = "label1";
            this.label1.Style = "color: Black; font-family: 微軟正黑體; font-size: 13pt; text-align: right; vertical-al" +
    "ign: middle; ddo-char-set: 0";
            this.label1.Text = "週期：";
            this.label1.Top = 0.973F;
            this.label1.Width = 0.579F;
            // 
            // label3
            // 
            this.label3.Height = 0.4F;
            this.label3.HyperLink = null;
            this.label3.Left = 4.942F;
            this.label3.Name = "label3";
            this.label3.Style = "color: Black; font-family: 微軟正黑體; font-size: 13pt; text-align: right; vertical-al" +
    "ign: middle; ddo-char-set: 0";
            this.label3.Text = "戶口：";
            this.label3.Top = 0.969F;
            this.label3.Width = 0.579F;
            // 
            // label4
            // 
            this.label4.Height = 0.4F;
            this.label4.HyperLink = null;
            this.label4.Left = 8.522F;
            this.label4.Name = "label4";
            this.label4.Style = "color: Black; font-family: 微軟正黑體; font-size: 13pt; text-align: right; vertical-al" +
    "ign: middle; ddo-char-set: 0";
            this.label4.Text = "列印日期:";
            this.label4.Top = 0.973F;
            this.label4.Width = 0.8700007F;
            // 
            // textBox2
            // 
            this.textBox2.DataField = "=param: pPrintTime";
            this.textBox2.Height = 0.3999999F;
            this.textBox2.Left = 9.392F;
            this.textBox2.MultiLine = false;
            this.textBox2.Name = "textBox2";
            this.textBox2.Style = "color: Black; font-family: 微軟正黑體; font-size: 13pt; text-align: left; vertical-ali" +
    "gn: middle; ddo-char-set: 0";
            this.textBox2.Text = " @pPrintTime";
            this.textBox2.Top = 0.973F;
            this.textBox2.Width = 1.217F;
            // 
            // reportFooter1
            // 
            this.reportFooter1.Height = 0F;
            this.reportFooter1.KeepTogether = true;
            this.reportFooter1.Name = "reportFooter1";
            this.reportFooter1.Format += new System.EventHandler(this.reportFooter1_Format);
            // 
            // AtRptSalaryStatement_UE_MarkerSumDtl
            // 
            this.PageSettings.PaperHeight = 11F;
            this.PageSettings.PaperWidth = 8.5F;
            this.PrintWidth = 12.91258F;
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
            this.ReportStart += new System.EventHandler(this.AtRptMarker_ReportStart);
            ((System.ComponentModel.ISupportInitialize)(this.wAmount)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wOutstanding)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wAgentCodeIn)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wPenalty)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wCurrCode)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wAgentCode)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox8)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtInterest)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtLoanAmount)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtAmountNotYetReturn)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtAgentName)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtCurrency)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtArea)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtTitle)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label17)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label18)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox1)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label16)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label1)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label3)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label4)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox2)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this)).EndInit();

        }
        #endregion

        private DataDynamics.ActiveReports.GroupHeader groupHeader1;
        private DataDynamics.ActiveReports.GroupFooter groupFooter1;
        private DataDynamics.ActiveReports.TextBox wAmount;
        private DataDynamics.ActiveReports.TextBox wOutstanding;
        private DataDynamics.ActiveReports.Label wAgentCodeIn;
        private DataDynamics.ActiveReports.ReportHeader reportHeader1;
        private DataDynamics.ActiveReports.ReportFooter reportFooter1;
        private DataDynamics.ActiveReports.TextBox wCurrCode;
        private DataDynamics.ActiveReports.Label txtLoanAmount;
        private DataDynamics.ActiveReports.Label txtAmountNotYetReturn;
        private DataDynamics.ActiveReports.Label txtInterest;
        private DataDynamics.ActiveReports.Label txtAgentName;
        private DataDynamics.ActiveReports.Label txtCurrency;
        private DataDynamics.ActiveReports.Label txtTitle;
        private DataDynamics.ActiveReports.Label txtArea;
        private DataDynamics.ActiveReports.TextBox wAgentCode;
        private DataDynamics.ActiveReports.TextBox textBox8;
        private DataDynamics.ActiveReports.SubReport subReport1;
        private DataDynamics.ActiveReports.TextBox wPenalty;
        private DataDynamics.ActiveReports.Label label17;
        private DataDynamics.ActiveReports.Label label18;
        private DataDynamics.ActiveReports.TextBox textBox1;
        private DataDynamics.ActiveReports.Label label16;
        private DataDynamics.ActiveReports.Label label1;
        private DataDynamics.ActiveReports.Label label3;
        private DataDynamics.ActiveReports.Label label4;
        private DataDynamics.ActiveReports.TextBox textBox2;
    }
}
