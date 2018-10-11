using RollsMary.Share.Global.Constants;
namespace RollsMary.Data.ReportTemplate.ActiveReport {
    /// <summary>
    /// Summary description for AtRptMarker.
    /// </summary>
    partial class AtRptSalaryStatement_MarkerDtl {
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
            System.ComponentModel.ComponentResourceManager resources = new System.ComponentModel.ComponentResourceManager(typeof(AtRptSalaryStatement_MarkerDtl));
            this.pageHeader = new DataDynamics.ActiveReports.PageHeader();
            this.txtLoanBalance = new DataDynamics.ActiveReports.TextBox();
            this.tbLocationName = new DataDynamics.ActiveReports.TextBox();
            this.detail = new DataDynamics.ActiveReports.Detail();
            this.wCurDateTime = new DataDynamics.ActiveReports.TextBox();
            this.wCName = new DataDynamics.ActiveReports.TextBox();
            this.wRefNo = new DataDynamics.ActiveReports.TextBox();
            this.wBorrower = new DataDynamics.ActiveReports.TextBox();
            this.textBox2 = new DataDynamics.ActiveReports.TextBox();
            this.wAmount = new DataDynamics.ActiveReports.TextBox();
            this.wOutstanding = new DataDynamics.ActiveReports.TextBox();
            this.wAgentCodeIn = new DataDynamics.ActiveReports.Label();
            this.wPenalty = new DataDynamics.ActiveReports.TextBox();
            this.wPassDays = new DataDynamics.ActiveReports.TextBox();
            this.wCurrCode = new DataDynamics.ActiveReports.TextBox();
            this.wAgentCode = new DataDynamics.ActiveReports.TextBox();
            this.textBox8 = new DataDynamics.ActiveReports.TextBox();
            this.wTotIOURateDiff = new DataDynamics.ActiveReports.TextBox();
            this.pageFooter = new DataDynamics.ActiveReports.PageFooter();
            this.groupHeader1 = new DataDynamics.ActiveReports.GroupHeader();
            this.txtInterest = new DataDynamics.ActiveReports.Label();
            this.txtOrderNumber = new DataDynamics.ActiveReports.Label();
            this.txtClub = new DataDynamics.ActiveReports.Label();
            this.txtBorrower = new DataDynamics.ActiveReports.Label();
            this.txtExpirationDate = new DataDynamics.ActiveReports.Label();
            this.txtLoanAmount = new DataDynamics.ActiveReports.Label();
            this.txtAmountNotYetReturn = new DataDynamics.ActiveReports.Label();
            this.txtDate = new DataDynamics.ActiveReports.Label();
            this.txtDays = new DataDynamics.ActiveReports.Label();
            this.txtAgentName = new DataDynamics.ActiveReports.Label();
            this.txtCurrency = new DataDynamics.ActiveReports.Label();
            this.txtArea = new DataDynamics.ActiveReports.Label();
            this.txtTotIOURateDiff = new DataDynamics.ActiveReports.Label();
            this.groupFooter1 = new DataDynamics.ActiveReports.GroupFooter();
            this.reportHeader1 = new DataDynamics.ActiveReports.ReportHeader();
            this.txtTitle = new DataDynamics.ActiveReports.Label();
            this.subReport1 = new DataDynamics.ActiveReports.SubReport();
            this.picture1 = new DataDynamics.ActiveReports.Picture();
            this.txtMacau = new DataDynamics.ActiveReports.Label();
            this.txtPhilippines = new DataDynamics.ActiveReports.Label();
            this.txtAustralia = new DataDynamics.ActiveReports.Label();
            this.txtKorea = new DataDynamics.ActiveReports.Label();
            this.txtUnitedStates = new DataDynamics.ActiveReports.Label();
            this.txtItaly = new DataDynamics.ActiveReports.Label();
            this.txtCambodia = new DataDynamics.ActiveReports.Label();
            this.txtVietnam = new DataDynamics.ActiveReports.Label();
            this.txtMalaysia = new DataDynamics.ActiveReports.Label();
            this.txtSingapore = new DataDynamics.ActiveReports.Label();
            this.txtCzechRepublic = new DataDynamics.ActiveReports.Label();
            this.label6 = new DataDynamics.ActiveReports.Label();
            this.label7 = new DataDynamics.ActiveReports.Label();
            this.label11 = new DataDynamics.ActiveReports.Label();
            this.label8 = new DataDynamics.ActiveReports.Label();
            this.label16 = new DataDynamics.ActiveReports.Label();
            this.label17 = new DataDynamics.ActiveReports.Label();
            this.label18 = new DataDynamics.ActiveReports.Label();
            this.label36 = new DataDynamics.ActiveReports.Label();
            this.label37 = new DataDynamics.ActiveReports.Label();
            this.label38 = new DataDynamics.ActiveReports.Label();
            this.label1 = new DataDynamics.ActiveReports.Label();
            this.label2 = new DataDynamics.ActiveReports.Label();
            this.textBox1 = new DataDynamics.ActiveReports.TextBox();
            this.label3 = new DataDynamics.ActiveReports.Label();
            this.textBox7 = new DataDynamics.ActiveReports.TextBox();
            this.txtTranditionalChinese = new DataDynamics.ActiveReports.TextBox();
            this.tbTranditionalChinese = new DataDynamics.ActiveReports.TextBox();
            this.tbSimplifiedChinese = new DataDynamics.ActiveReports.TextBox();
            this.txtSimplifiedChinese = new DataDynamics.ActiveReports.TextBox();
            this.txtEnglish = new DataDynamics.ActiveReports.TextBox();
            this.tbEnglish = new DataDynamics.ActiveReports.TextBox();
            this.tbKorean = new DataDynamics.ActiveReports.TextBox();
            this.txtKorean = new DataDynamics.ActiveReports.TextBox();
            this.tbThailand = new DataDynamics.ActiveReports.TextBox();
            this.txtThailand = new DataDynamics.ActiveReports.TextBox();
            this.txtJapanese = new DataDynamics.ActiveReports.TextBox();
            this.tbJapanese = new DataDynamics.ActiveReports.TextBox();
            this.reportFooter1 = new DataDynamics.ActiveReports.ReportFooter();
            ((System.ComponentModel.ISupportInitialize)(this.txtLoanBalance)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbLocationName)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wCurDateTime)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wCName)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wRefNo)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wBorrower)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox2)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wAmount)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wOutstanding)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wAgentCodeIn)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wPenalty)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wPassDays)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wCurrCode)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wAgentCode)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox8)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wTotIOURateDiff)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtInterest)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtOrderNumber)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtClub)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtBorrower)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtExpirationDate)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtLoanAmount)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtAmountNotYetReturn)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtDate)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtDays)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtAgentName)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtCurrency)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtArea)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtTotIOURateDiff)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtTitle)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.picture1)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtMacau)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtPhilippines)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtAustralia)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtKorea)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtUnitedStates)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtItaly)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtCambodia)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtVietnam)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtMalaysia)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtSingapore)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtCzechRepublic)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label6)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label7)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label11)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label8)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label16)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label17)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label18)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label36)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label37)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label38)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label1)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label2)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox1)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label3)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox7)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtTranditionalChinese)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbTranditionalChinese)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbSimplifiedChinese)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtSimplifiedChinese)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtEnglish)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbEnglish)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbKorean)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtKorean)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbThailand)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtThailand)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtJapanese)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbJapanese)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this)).BeginInit();
            // 
            // pageHeader
            // 
            this.pageHeader.Height = 0F;
            this.pageHeader.Name = "pageHeader";
            this.pageHeader.Format += new System.EventHandler(this.pageHeader_Format);
            // 
            // txtLoanBalance
            // 
            this.txtLoanBalance.Height = 0.25F;
            this.txtLoanBalance.Left = 2.099F;
            this.txtLoanBalance.MultiLine = false;
            this.txtLoanBalance.Name = "txtLoanBalance";
            this.txtLoanBalance.Style = "background-color: #C4BD97; font-family: PMingLiU; font-size: 12pt; font-weight: b" +
    "old; text-align: center; vertical-align: middle";
            this.txtLoanBalance.Text = "貸借狀況明細";
            this.txtLoanBalance.Top = 0F;
            this.txtLoanBalance.Width = 10.367F;
            // 
            // tbLocationName
            // 
            this.tbLocationName.DataField = "wLocationCName";
            this.tbLocationName.Height = 0.25F;
            this.tbLocationName.Left = 0.5990002F;
            this.tbLocationName.MultiLine = false;
            this.tbLocationName.Name = "tbLocationName";
            this.tbLocationName.Style = "background-color: #C4BD97; font-family: PMingLiU; font-size: 12pt; font-weight: b" +
    "old; text-align: center; vertical-align: middle";
            this.tbLocationName.SummaryFunc = DataDynamics.ActiveReports.SummaryFunc.Max;
            this.tbLocationName.Text = "wLocationCName";
            this.tbLocationName.Top = 0F;
            this.tbLocationName.Width = 1.5F;
            // 
            // detail
            // 
            this.detail.ColumnSpacing = 0F;
            this.detail.Controls.AddRange(new DataDynamics.ActiveReports.ARControl[] {
            this.wCurDateTime,
            this.wCName,
            this.wRefNo,
            this.wBorrower,
            this.textBox2,
            this.wAmount,
            this.wOutstanding,
            this.wAgentCodeIn,
            this.wPenalty,
            this.wPassDays,
            this.wCurrCode,
            this.wAgentCode,
            this.textBox8,
            this.wTotIOURateDiff});
            this.detail.Height = 0.314F;
            this.detail.KeepTogether = true;
            this.detail.Name = "detail";
            this.detail.Format += new System.EventHandler(this.detail_Format);
            // 
            // wCurDateTime
            // 
            this.wCurDateTime.DataField = "wCurDateTime";
            this.wCurDateTime.Height = 0.25F;
            this.wCurDateTime.Left = 0.599F;
            this.wCurDateTime.Name = "wCurDateTime";
            this.wCurDateTime.OutputFormat = "yyyy-MM-dd";
            this.wCurDateTime.Padding = new DataDynamics.ActiveReports.PaddingEx(0, 0, 1, 0);
            this.wCurDateTime.Style = "font-family: PMingLiU; font-size: 9pt; text-align: center; vertical-align: middle" +
    "; ddo-char-set: 0";
            this.wCurDateTime.Text = "wCurDateTime";
            this.wCurDateTime.Top = 0F;
            this.wCurDateTime.Width = 0.9999999F;
            // 
            // wCName
            // 
            this.wCName.DataField = "wCompCName";
            this.wCName.Height = 0.25F;
            this.wCName.Left = 4.214F;
            this.wCName.Name = "wCName";
            this.wCName.OutputFormat = "({0})";
            this.wCName.Style = "font-family: PMingLiU; font-size: 9pt; text-align: center; vertical-align: middle" +
    "; ddo-char-set: 0";
            this.wCName.Text = "wCompCName";
            this.wCName.Top = 0F;
            this.wCName.Width = 0.7F;
            // 
            // wRefNo
            // 
            this.wRefNo.DataField = "wRefNo";
            this.wRefNo.Height = 0.25F;
            this.wRefNo.Left = 2.599F;
            this.wRefNo.Name = "wRefNo";
            this.wRefNo.OutputFormat = "";
            this.wRefNo.Style = "font-family: PMingLiU; font-size: 9pt; text-align: center; vertical-align: middle" +
    "; ddo-char-set: 0";
            this.wRefNo.Text = "wRefNo";
            this.wRefNo.Top = 0F;
            this.wRefNo.Width = 0.915F;
            // 
            // wBorrower
            // 
            this.wBorrower.DataField = "wBorrower";
            this.wBorrower.Height = 0.25F;
            this.wBorrower.Left = 4.932F;
            this.wBorrower.Name = "wBorrower";
            this.wBorrower.OutputFormat = "";
            this.wBorrower.Style = "font-family: PMingLiU; font-size: 9pt; text-align: center; vertical-align: middle" +
    "; ddo-char-set: 0";
            this.wBorrower.Text = "wBorrower";
            this.wBorrower.Top = 0F;
            this.wBorrower.Width = 1.382F;
            // 
            // textBox2
            // 
            this.textBox2.DataField = "wDueDate";
            this.textBox2.Height = 0.25F;
            this.textBox2.Left = 6.314F;
            this.textBox2.Name = "textBox2";
            this.textBox2.OutputFormat = "yyyy-MM-dd";
            this.textBox2.Style = "font-family: PMingLiU; font-size: 9pt; text-align: center; vertical-align: middle" +
    "; ddo-char-set: 0";
            this.textBox2.Text = "wDueDate";
            this.textBox2.Top = 0F;
            this.textBox2.Width = 1F;
            // 
            // wAmount
            // 
            this.wAmount.DataField = "wAmount";
            this.wAmount.Height = 0.25F;
            this.wAmount.Left = 9.914001F;
            this.wAmount.Name = "wAmount";
            this.wAmount.OutputFormat = "#,##0.####萬";
            this.wAmount.Style = "font-family: PMingLiU; font-size: 9pt; text-align: center; vertical-align: middle" +
    "; ddo-char-set: 0";
            this.wAmount.Text = "wAmount";
            this.wAmount.Top = 0F;
            this.wAmount.Width = 1F;
            // 
            // wOutstanding
            // 
            this.wOutstanding.DataField = "wOutstanding";
            this.wOutstanding.Height = 0.25F;
            this.wOutstanding.Left = 10.914F;
            this.wOutstanding.Name = "wOutstanding";
            this.wOutstanding.OutputFormat = "#,##0.####萬";
            this.wOutstanding.Style = "color: Red; font-family: PMingLiU; font-size: 9pt; text-align: center; vertical-a" +
    "lign: middle; ddo-char-set: 0";
            this.wOutstanding.Text = "wOutstanding";
            this.wOutstanding.Top = 0F;
            this.wOutstanding.Width = 0.854001F;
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
            this.wPenalty.Left = 8.914001F;
            this.wPenalty.Name = "wPenalty";
            this.wPenalty.OutputFormat = "#,##0.####萬";
            this.wPenalty.Padding = new DataDynamics.ActiveReports.PaddingEx(3, 0, 0, 0);
            this.wPenalty.Style = "font-family: PMingLiU; font-size: 9pt; text-align: center; vertical-align: middle" +
    "; ddo-char-set: 0";
            this.wPenalty.Text = "wPenalty";
            this.wPenalty.Top = 0F;
            this.wPenalty.Width = 1F;
            // 
            // wPassDays
            // 
            this.wPassDays.DataField = "wPassDays";
            this.wPassDays.Height = 0.25F;
            this.wPassDays.Left = 7.314001F;
            this.wPassDays.Name = "wPassDays";
            this.wPassDays.OutputFormat = "";
            this.wPassDays.Style = "font-family: PMingLiU; font-size: 9pt; text-align: center; vertical-align: middle" +
    "; ddo-char-set: 0";
            this.wPassDays.Text = "wPassDays";
            this.wPassDays.Top = 0F;
            this.wPassDays.Width = 0.8F;
            // 
            // wCurrCode
            // 
            this.wCurrCode.DataField = "wCurrCode";
            this.wCurrCode.Height = 0.25F;
            this.wCurrCode.Left = 8.114F;
            this.wCurrCode.Name = "wCurrCode";
            this.wCurrCode.OutputFormat = "";
            this.wCurrCode.Style = "font-family: PMingLiU; font-size: 9pt; text-align: center; vertical-align: middle" +
    "; ddo-char-set: 0";
            this.wCurrCode.Text = "wCurrCode";
            this.wCurrCode.Top = 0F;
            this.wCurrCode.Width = 0.7999999F;
            // 
            // wAgentCode
            // 
            this.wAgentCode.DataField = "wAgentCode";
            this.wAgentCode.Height = 0.25F;
            this.wAgentCode.Left = 1.599F;
            this.wAgentCode.Name = "wAgentCode";
            this.wAgentCode.OutputFormat = "";
            this.wAgentCode.Style = "font-family: PMingLiU; font-size: 9pt; text-align: center; vertical-align: middle" +
    "; ddo-char-set: 0";
            this.wAgentCode.Text = "wAgentCode";
            this.wAgentCode.Top = 0F;
            this.wAgentCode.Width = 1F;
            // 
            // textBox8
            // 
            this.textBox8.DataField = "wLocationCName";
            this.textBox8.Height = 0.25F;
            this.textBox8.Left = 3.514F;
            this.textBox8.Name = "textBox8";
            this.textBox8.OutputFormat = "({0})";
            this.textBox8.Style = "font-family: PMingLiU; font-size: 9pt; text-align: center; vertical-align: middle" +
    "; ddo-char-set: 0";
            this.textBox8.Text = "wLocationCName";
            this.textBox8.Top = 0F;
            this.textBox8.Width = 0.7F;
            // 
            // wTotIOURateDiff
            // 
            this.wTotIOURateDiff.DataField = "wTotIOURateDiff";
            this.wTotIOURateDiff.Height = 0.25F;
            this.wTotIOURateDiff.Left = 11.768F;
            this.wTotIOURateDiff.Name = "wTotIOURateDiff";
            this.wTotIOURateDiff.OutputFormat = "#,##0.####萬";
            this.wTotIOURateDiff.Style = "font-family: PMingLiU; font-size: 9pt; text-align: center; vertical-align: middle" +
    "; ddo-char-set: 0";
            this.wTotIOURateDiff.Text = "wTotIOURateDiff";
            this.wTotIOURateDiff.Top = 0F;
            this.wTotIOURateDiff.Width = 0.698F;
            // 
            // pageFooter
            // 
            this.pageFooter.Height = 0F;
            this.pageFooter.Name = "pageFooter";
            // 
            // groupHeader1
            // 
            this.groupHeader1.Controls.AddRange(new DataDynamics.ActiveReports.ARControl[] {
            this.txtTotIOURateDiff,
            this.txtInterest,
            this.txtOrderNumber,
            this.txtClub,
            this.txtBorrower,
            this.txtExpirationDate,
            this.txtLoanAmount,
            this.txtAmountNotYetReturn,
            this.txtDate,
            this.txtDays,
            this.txtAgentName,
            this.txtCurrency,
            this.txtArea,
            this.tbLocationName,
            this.txtLoanBalance});
            this.groupHeader1.DataField = "wLocationCName";
            this.groupHeader1.Height = 0.5210001F;
            this.groupHeader1.Name = "groupHeader1";
            this.groupHeader1.Format += new System.EventHandler(this.groupHeader1_Format);
            // 
            // txtInterest
            // 
            this.txtInterest.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtInterest.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtInterest.Height = 0.25F;
            this.txtInterest.HyperLink = null;
            this.txtInterest.Left = 8.914001F;
            this.txtInterest.Name = "txtInterest";
            this.txtInterest.Padding = new DataDynamics.ActiveReports.PaddingEx(3, 0, 0, 0);
            this.txtInterest.Style = "background-color: #EEECE1; font-family: PMingLiU; font-size: 9pt; font-weight: bo" +
    "ld; text-align: center; vertical-align: middle; ddo-char-set: 136";
            this.txtInterest.Text = "利息";
            this.txtInterest.Top = 0.26F;
            this.txtInterest.Width = 1F;
            // 
            // txtOrderNumber
            // 
            this.txtOrderNumber.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtOrderNumber.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtOrderNumber.Height = 0.25F;
            this.txtOrderNumber.HyperLink = null;
            this.txtOrderNumber.Left = 2.614F;
            this.txtOrderNumber.Name = "txtOrderNumber";
            this.txtOrderNumber.Style = "background-color: #EEECE1; font-family: PMingLiU; font-size: 9pt; font-weight: bo" +
    "ld; text-align: center; vertical-align: middle; ddo-char-set: 136";
            this.txtOrderNumber.Text = "單號";
            this.txtOrderNumber.Top = 0.26F;
            this.txtOrderNumber.Width = 0.9F;
            // 
            // txtClub
            // 
            this.txtClub.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtClub.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtClub.Height = 0.25F;
            this.txtClub.HyperLink = null;
            this.txtClub.Left = 4.214F;
            this.txtClub.Name = "txtClub";
            this.txtClub.Style = "background-color: #EEECE1; font-family: PMingLiU; font-size: 9pt; font-weight: bo" +
    "ld; text-align: center; vertical-align: middle; ddo-char-set: 136";
            this.txtClub.Text = "場館";
            this.txtClub.Top = 0.26F;
            this.txtClub.Width = 0.7F;
            // 
            // txtBorrower
            // 
            this.txtBorrower.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtBorrower.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtBorrower.Height = 0.25F;
            this.txtBorrower.HyperLink = null;
            this.txtBorrower.Left = 4.914F;
            this.txtBorrower.Name = "txtBorrower";
            this.txtBorrower.Style = "background-color: #EEECE1; font-family: PMingLiU; font-size: 9pt; font-weight: bo" +
    "ld; text-align: center; vertical-align: middle; ddo-char-set: 136";
            this.txtBorrower.Text = "借款人";
            this.txtBorrower.Top = 0.26F;
            this.txtBorrower.Width = 1.4F;
            // 
            // txtExpirationDate
            // 
            this.txtExpirationDate.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtExpirationDate.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtExpirationDate.Height = 0.25F;
            this.txtExpirationDate.HyperLink = null;
            this.txtExpirationDate.Left = 6.314F;
            this.txtExpirationDate.Name = "txtExpirationDate";
            this.txtExpirationDate.Style = "background-color: #EEECE1; font-family: PMingLiU; font-size: 9pt; font-weight: bo" +
    "ld; text-align: center; vertical-align: middle; ddo-char-set: 136";
            this.txtExpirationDate.Text = "到期日";
            this.txtExpirationDate.Top = 0.26F;
            this.txtExpirationDate.Width = 1F;
            // 
            // txtLoanAmount
            // 
            this.txtLoanAmount.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtLoanAmount.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtLoanAmount.Height = 0.25F;
            this.txtLoanAmount.HyperLink = null;
            this.txtLoanAmount.Left = 9.914001F;
            this.txtLoanAmount.Name = "txtLoanAmount";
            this.txtLoanAmount.Style = "background-color: #EEECE1; font-family: PMingLiU; font-size: 9pt; font-weight: bo" +
    "ld; text-align: center; vertical-align: middle; ddo-char-set: 136";
            this.txtLoanAmount.Text = "借貸額";
            this.txtLoanAmount.Top = 0.26F;
            this.txtLoanAmount.Width = 1F;
            // 
            // txtAmountNotYetReturn
            // 
            this.txtAmountNotYetReturn.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtAmountNotYetReturn.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtAmountNotYetReturn.Height = 0.25F;
            this.txtAmountNotYetReturn.HyperLink = null;
            this.txtAmountNotYetReturn.Left = 10.914F;
            this.txtAmountNotYetReturn.Name = "txtAmountNotYetReturn";
            this.txtAmountNotYetReturn.Style = "background-color: #EEECE1; font-family: PMingLiU; font-size: 9pt; font-weight: bo" +
    "ld; text-align: center; vertical-align: middle; ddo-char-set: 136";
            this.txtAmountNotYetReturn.Text = "未歸還額";
            this.txtAmountNotYetReturn.Top = 0.26F;
            this.txtAmountNotYetReturn.Width = 0.854001F;
            // 
            // txtDate
            // 
            this.txtDate.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtDate.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtDate.Height = 0.25F;
            this.txtDate.HyperLink = null;
            this.txtDate.Left = 0.5990002F;
            this.txtDate.Name = "txtDate";
            this.txtDate.Style = "background-color: #EEECE1; font-family: PMingLiU; font-size: 9pt; font-weight: bo" +
    "ld; text-align: center; vertical-align: middle; ddo-char-set: 136";
            this.txtDate.Text = "日期";
            this.txtDate.Top = 0.26F;
            this.txtDate.Width = 1F;
            // 
            // txtDays
            // 
            this.txtDays.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtDays.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtDays.Height = 0.25F;
            this.txtDays.HyperLink = null;
            this.txtDays.Left = 7.314001F;
            this.txtDays.Name = "txtDays";
            this.txtDays.Style = "background-color: #EEECE1; font-family: PMingLiU; font-size: 9pt; font-weight: bo" +
    "ld; text-align: center; vertical-align: middle; ddo-char-set: 136";
            this.txtDays.Text = "天數*";
            this.txtDays.Top = 0.26F;
            this.txtDays.Width = 0.8F;
            // 
            // txtAgentName
            // 
            this.txtAgentName.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtAgentName.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtAgentName.Height = 0.25F;
            this.txtAgentName.HyperLink = null;
            this.txtAgentName.Left = 1.599F;
            this.txtAgentName.Name = "txtAgentName";
            this.txtAgentName.Style = "background-color: #EEECE1; font-family: PMingLiU; font-size: 9pt; font-weight: bo" +
    "ld; text-align: center; vertical-align: middle; ddo-char-set: 136";
            this.txtAgentName.Text = "代理 (姓名)";
            this.txtAgentName.Top = 0.26F;
            this.txtAgentName.Width = 1F;
            // 
            // txtCurrency
            // 
            this.txtCurrency.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtCurrency.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtCurrency.Height = 0.25F;
            this.txtCurrency.HyperLink = null;
            this.txtCurrency.Left = 8.114F;
            this.txtCurrency.Name = "txtCurrency";
            this.txtCurrency.Style = "background-color: #EEECE1; font-family: PMingLiU; font-size: 9pt; font-weight: bo" +
    "ld; text-align: center; vertical-align: middle; ddo-char-set: 136";
            this.txtCurrency.Text = "貨幣";
            this.txtCurrency.Top = 0.26F;
            this.txtCurrency.Width = 0.8F;
            // 
            // txtArea
            // 
            this.txtArea.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtArea.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtArea.Height = 0.25F;
            this.txtArea.HyperLink = null;
            this.txtArea.Left = 3.514F;
            this.txtArea.Name = "txtArea";
            this.txtArea.Style = "background-color: #EEECE1; font-family: PMingLiU; font-size: 9pt; font-weight: bo" +
    "ld; text-align: center; vertical-align: middle; ddo-char-set: 136";
            this.txtArea.Text = "地區";
            this.txtArea.Top = 0.26F;
            this.txtArea.Width = 0.7F;
            // 
            // txtTotIOURateDiff
            // 
            this.txtTotIOURateDiff.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtTotIOURateDiff.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtTotIOURateDiff.Height = 0.25F;
            this.txtTotIOURateDiff.HyperLink = null;
            this.txtTotIOURateDiff.Left = 11.768F;
            this.txtTotIOURateDiff.Name = "txtTotIOURateDiff";
            this.txtTotIOURateDiff.Style = "background-color: #EEECE1; font-family: PMingLiU; font-size: 9pt; font-weight: bo" +
    "ld; text-align: center; vertical-align: middle; ddo-char-set: 136";
            this.txtTotIOURateDiff.Text = "特批差佣";
            this.txtTotIOURateDiff.Top = 0.26F;
            this.txtTotIOURateDiff.Width = 0.6979996F;
            // 
            // groupFooter1
            // 
            this.groupFooter1.CanGrow = false;
            this.groupFooter1.Height = 0F;
            this.groupFooter1.Name = "groupFooter1";
            this.groupFooter1.Format += new System.EventHandler(this.groupFooter1_Format);
            // 
            // reportHeader1
            // 
            this.reportHeader1.Controls.AddRange(new DataDynamics.ActiveReports.ARControl[] {
            this.txtTitle,
            this.subReport1,
            this.picture1,
            this.txtMacau,
            this.txtPhilippines,
            this.txtAustralia,
            this.txtKorea,
            this.txtUnitedStates,
            this.txtItaly,
            this.txtCambodia,
            this.txtVietnam,
            this.txtMalaysia,
            this.txtSingapore,
            this.txtCzechRepublic,
            this.label6,
            this.label7,
            this.label11,
            this.label8,
            this.label16,
            this.label17,
            this.label18,
            this.label36,
            this.label37,
            this.label38,
            this.label1,
            this.label2,
            this.textBox1,
            this.label3,
            this.textBox7,
            this.txtTranditionalChinese,
            this.tbTranditionalChinese,
            this.tbSimplifiedChinese,
            this.txtSimplifiedChinese,
            this.txtEnglish,
            this.tbEnglish,
            this.tbKorean,
            this.txtKorean,
            this.tbThailand,
            this.txtThailand,
            this.txtJapanese,
            this.tbJapanese});
            this.reportHeader1.Height = 3.203416F;
            this.reportHeader1.Name = "reportHeader1";
            this.reportHeader1.Format += new System.EventHandler(this.reportHeader1_Format);
            // 
            // txtTitle
            // 
            this.txtTitle.Height = 0.8F;
            this.txtTitle.HyperLink = null;
            this.txtTitle.Left = 3.661F;
            this.txtTitle.Name = "txtTitle";
            this.txtTitle.Style = "color: #494529; font-family: 微軟正黑體; font-size: 20.25pt; font-weight: bold; text-a" +
    "lign: left; vertical-align: middle";
            this.txtTitle.Text = "戶口借貸狀況";
            this.txtTitle.Top = 0F;
            this.txtTitle.Width = 3.836F;
            // 
            // subReport1
            // 
            this.subReport1.CloseBorder = false;
            this.subReport1.Height = 1.447F;
            this.subReport1.Left = 2F;
            this.subReport1.Name = "subReport1";
            this.subReport1.Report = null;
            this.subReport1.ReportName = "subReport1";
            this.subReport1.Top = 1.474F;
            this.subReport1.Width = 8.410001F;
            // 
            // picture1
            // 
            this.picture1.Height = 0.8200001F;
            this.picture1.HyperLink = null;
            this.picture1.ImageData = ((System.IO.Stream)(resources.GetObject("picture1.ImageData")));
            this.picture1.Left = 10.579F;
            this.picture1.Name = "picture1";
            this.picture1.SizeMode = DataDynamics.ActiveReports.SizeModes.Zoom;
            this.picture1.Top = 0F;
            this.picture1.Width = 2F;
            // 
            // txtMacau
            // 
            this.txtMacau.Height = 0.479F;
            this.txtMacau.HyperLink = null;
            this.txtMacau.Left = 0F;
            this.txtMacau.Name = "txtMacau";
            this.txtMacau.Style = "background-color: #C4BD97; color: White; font-family: 微軟正黑體; font-size: 13pt; fon" +
    "t-weight: bold; text-align: center; vertical-align: middle; ddo-char-set: 1";
            this.txtMacau.Text = "澳門";
            this.txtMacau.Top = 0.863F;
            this.txtMacau.Width = 1.006F;
            // 
            // txtPhilippines
            // 
            this.txtPhilippines.Height = 0.479F;
            this.txtPhilippines.HyperLink = null;
            this.txtPhilippines.Left = 1.156F;
            this.txtPhilippines.Name = "txtPhilippines";
            this.txtPhilippines.Style = "background-color: #C4BD97; color: White; font-family: 微軟正黑體; font-size: 13pt; fon" +
    "t-weight: bold; text-align: center; vertical-align: middle; ddo-char-set: 1";
            this.txtPhilippines.Text = "菲律賓";
            this.txtPhilippines.Top = 0.8625F;
            this.txtPhilippines.Width = 1.006F;
            // 
            // txtAustralia
            // 
            this.txtAustralia.Height = 0.479F;
            this.txtAustralia.HyperLink = null;
            this.txtAustralia.Left = 2.312F;
            this.txtAustralia.Name = "txtAustralia";
            this.txtAustralia.Style = "background-color: #C4BD97; color: White; font-family: 微軟正黑體; font-size: 13pt; fon" +
    "t-weight: bold; text-align: center; vertical-align: middle; ddo-char-set: 1";
            this.txtAustralia.Text = "澳洲";
            this.txtAustralia.Top = 0.8625F;
            this.txtAustralia.Width = 1.006F;
            // 
            // txtKorea
            // 
            this.txtKorea.Height = 0.479F;
            this.txtKorea.HyperLink = null;
            this.txtKorea.Left = 3.474001F;
            this.txtKorea.Name = "txtKorea";
            this.txtKorea.Style = "background-color: #C4BD97; color: White; font-family: 微軟正黑體; font-size: 13pt; fon" +
    "t-weight: bold; text-align: center; vertical-align: middle; ddo-char-set: 1";
            this.txtKorea.Text = "韓國";
            this.txtKorea.Top = 0.8625F;
            this.txtKorea.Width = 1.006F;
            // 
            // txtUnitedStates
            // 
            this.txtUnitedStates.Height = 0.479F;
            this.txtUnitedStates.HyperLink = null;
            this.txtUnitedStates.Left = 4.63F;
            this.txtUnitedStates.Name = "txtUnitedStates";
            this.txtUnitedStates.Style = "background-color: #C4BD97; color: White; font-family: 微軟正黑體; font-size: 13pt; fon" +
    "t-weight: bold; text-align: center; vertical-align: middle; ddo-char-set: 1";
            this.txtUnitedStates.Text = "美國";
            this.txtUnitedStates.Top = 0.8625F;
            this.txtUnitedStates.Width = 1.006F;
            // 
            // txtItaly
            // 
            this.txtItaly.Height = 0.479F;
            this.txtItaly.HyperLink = null;
            this.txtItaly.Left = 5.786001F;
            this.txtItaly.Name = "txtItaly";
            this.txtItaly.Style = "background-color: #C4BD97; color: White; font-family: 微軟正黑體; font-size: 13pt; fon" +
    "t-weight: bold; text-align: center; vertical-align: middle; ddo-char-set: 1";
            this.txtItaly.Text = "意大利";
            this.txtItaly.Top = 0.8625F;
            this.txtItaly.Width = 1.006F;
            // 
            // txtCambodia
            // 
            this.txtCambodia.Height = 0.479F;
            this.txtCambodia.HyperLink = null;
            this.txtCambodia.Left = 6.942F;
            this.txtCambodia.Name = "txtCambodia";
            this.txtCambodia.Style = "background-color: #C4BD97; color: White; font-family: 微軟正黑體; font-size: 13pt; fon" +
    "t-weight: bold; text-align: center; vertical-align: middle; ddo-char-set: 1";
            this.txtCambodia.Text = "柬埔寨";
            this.txtCambodia.Top = 0.8625F;
            this.txtCambodia.Width = 1.006F;
            // 
            // txtVietnam
            // 
            this.txtVietnam.Height = 0.479F;
            this.txtVietnam.HyperLink = null;
            this.txtVietnam.Left = 9.254F;
            this.txtVietnam.Name = "txtVietnam";
            this.txtVietnam.Style = "background-color: #C4BD97; color: White; font-family: 微軟正黑體; font-size: 13pt; fon" +
    "t-weight: bold; text-align: center; vertical-align: middle; ddo-char-set: 1";
            this.txtVietnam.Text = "越南";
            this.txtVietnam.Top = 0.8625F;
            this.txtVietnam.Width = 1.006F;
            // 
            // txtMalaysia
            // 
            this.txtMalaysia.Height = 0.479F;
            this.txtMalaysia.HyperLink = null;
            this.txtMalaysia.Left = 8.098001F;
            this.txtMalaysia.Name = "txtMalaysia";
            this.txtMalaysia.Style = "background-color: #C4BD97; color: White; font-family: 微軟正黑體; font-size: 13pt; fon" +
    "t-weight: bold; text-align: center; vertical-align: middle; ddo-char-set: 1";
            this.txtMalaysia.Text = "馬來西亞";
            this.txtMalaysia.Top = 0.8625F;
            this.txtMalaysia.Width = 1.006F;
            // 
            // txtSingapore
            // 
            this.txtSingapore.Height = 0.479F;
            this.txtSingapore.HyperLink = null;
            this.txtSingapore.Left = 10.41F;
            this.txtSingapore.Name = "txtSingapore";
            this.txtSingapore.Style = "background-color: #C4BD97; color: White; font-family: 微軟正黑體; font-size: 13pt; fon" +
    "t-weight: bold; text-align: center; vertical-align: middle; ddo-char-set: 1";
            this.txtSingapore.Text = "新加坡";
            this.txtSingapore.Top = 0.8625F;
            this.txtSingapore.Width = 1.006F;
            // 
            // txtCzechRepublic
            // 
            this.txtCzechRepublic.Height = 0.479F;
            this.txtCzechRepublic.HyperLink = null;
            this.txtCzechRepublic.Left = 11.573F;
            this.txtCzechRepublic.Name = "txtCzechRepublic";
            this.txtCzechRepublic.Style = "background-color: #C4BD97; color: White; font-family: 微軟正黑體; font-size: 13pt; fon" +
    "t-weight: bold; text-align: center; vertical-align: middle; ddo-char-set: 1";
            this.txtCzechRepublic.Text = "捷克";
            this.txtCzechRepublic.Top = 0.8625F;
            this.txtCzechRepublic.Width = 1.006F;
            // 
            // label6
            // 
            this.label6.Height = 0.479F;
            this.label6.HyperLink = null;
            this.label6.Left = 1.006F;
            this.label6.Name = "label6";
            this.label6.Style = "background-color: #C4BD97; color: White; font-family: 微軟正黑體; font-size: 13pt; fon" +
    "t-weight: bold; text-align: center; vertical-align: middle; ddo-char-set: 1";
            this.label6.Text = "。";
            this.label6.Top = 0.8625F;
            this.label6.Width = 0.15F;
            // 
            // label7
            // 
            this.label7.Height = 0.479F;
            this.label7.HyperLink = null;
            this.label7.Left = 2.162F;
            this.label7.Name = "label7";
            this.label7.Style = "background-color: #C4BD97; color: White; font-family: 微軟正黑體; font-size: 13pt; fon" +
    "t-weight: bold; text-align: center; vertical-align: middle; ddo-char-set: 1";
            this.label7.Text = "。";
            this.label7.Top = 0.8625F;
            this.label7.Width = 0.15F;
            // 
            // label11
            // 
            this.label11.Height = 0.479F;
            this.label11.HyperLink = null;
            this.label11.Left = 3.324F;
            this.label11.Name = "label11";
            this.label11.Style = "background-color: #C4BD97; color: White; font-family: 微軟正黑體; font-size: 13pt; fon" +
    "t-weight: bold; text-align: center; vertical-align: middle; ddo-char-set: 1";
            this.label11.Text = "。";
            this.label11.Top = 0.8625F;
            this.label11.Width = 0.15F;
            // 
            // label8
            // 
            this.label8.Height = 0.479F;
            this.label8.HyperLink = null;
            this.label8.Left = 4.480001F;
            this.label8.Name = "label8";
            this.label8.Style = "background-color: #C4BD97; color: White; font-family: 微軟正黑體; font-size: 13pt; fon" +
    "t-weight: bold; text-align: center; vertical-align: middle; ddo-char-set: 1";
            this.label8.Text = "。";
            this.label8.Top = 0.8625F;
            this.label8.Width = 0.15F;
            // 
            // label16
            // 
            this.label16.Height = 0.479F;
            this.label16.HyperLink = null;
            this.label16.Left = 5.635999F;
            this.label16.Name = "label16";
            this.label16.Style = "background-color: #C4BD97; color: White; font-family: 微軟正黑體; font-size: 13pt; fon" +
    "t-weight: bold; text-align: center; vertical-align: middle; ddo-char-set: 1";
            this.label16.Text = "。";
            this.label16.Top = 0.8625F;
            this.label16.Width = 0.15F;
            // 
            // label17
            // 
            this.label17.Height = 0.479F;
            this.label17.HyperLink = null;
            this.label17.Left = 6.792F;
            this.label17.Name = "label17";
            this.label17.Style = "background-color: #C4BD97; color: White; font-family: 微軟正黑體; font-size: 13pt; fon" +
    "t-weight: bold; text-align: center; vertical-align: middle; ddo-char-set: 1";
            this.label17.Text = "。";
            this.label17.Top = 0.8625F;
            this.label17.Width = 0.15F;
            // 
            // label18
            // 
            this.label18.Height = 0.479F;
            this.label18.HyperLink = null;
            this.label18.Left = 7.948F;
            this.label18.Name = "label18";
            this.label18.Style = "background-color: #C4BD97; color: White; font-family: 微軟正黑體; font-size: 13pt; fon" +
    "t-weight: bold; text-align: center; vertical-align: middle; ddo-char-set: 1";
            this.label18.Text = "。";
            this.label18.Top = 0.8625F;
            this.label18.Width = 0.15F;
            // 
            // label36
            // 
            this.label36.Height = 0.479F;
            this.label36.HyperLink = null;
            this.label36.Left = 9.104F;
            this.label36.Name = "label36";
            this.label36.Style = "background-color: #C4BD97; color: White; font-family: 微軟正黑體; font-size: 13pt; fon" +
    "t-weight: bold; text-align: center; vertical-align: middle; ddo-char-set: 1";
            this.label36.Text = "。";
            this.label36.Top = 0.8625F;
            this.label36.Width = 0.15F;
            // 
            // label37
            // 
            this.label37.Height = 0.479F;
            this.label37.HyperLink = null;
            this.label37.Left = 10.26F;
            this.label37.Name = "label37";
            this.label37.Style = "background-color: #C4BD97; color: White; font-family: 微軟正黑體; font-size: 13pt; fon" +
    "t-weight: bold; text-align: center; vertical-align: middle; ddo-char-set: 1";
            this.label37.Text = "。";
            this.label37.Top = 0.8625F;
            this.label37.Width = 0.15F;
            // 
            // label38
            // 
            this.label38.Height = 0.479F;
            this.label38.HyperLink = null;
            this.label38.Left = 11.423F;
            this.label38.Name = "label38";
            this.label38.Style = "background-color: #C4BD97; color: White; font-family: 微軟正黑體; font-size: 13pt; fon" +
    "t-weight: bold; text-align: center; vertical-align: middle; ddo-char-set: 1";
            this.label38.Text = "。";
            this.label38.Top = 0.8625F;
            this.label38.Width = 0.15F;
            // 
            // label1
            // 
            this.label1.DataField = "=param: pMonth";
            this.label1.Height = 0.4F;
            this.label1.HyperLink = null;
            this.label1.Left = 0F;
            this.label1.Name = "label1";
            this.label1.Style = "color: #C4BD97; font-family: 微軟正黑體; font-size: 15.75pt; font-weight: bold; text-a" +
    "lign: center; vertical-align: middle; ddo-char-set: 136";
            this.label1.Text = "@pMonth";
            this.label1.Top = 0F;
            this.label1.Width = 1.5F;
            // 
            // label2
            // 
            this.label2.DataField = "=param: pYear";
            this.label2.Height = 0.4F;
            this.label2.HyperLink = null;
            this.label2.Left = 0F;
            this.label2.Name = "label2";
            this.label2.Style = "color: #C4BD97; font-family: 微軟正黑體; font-size: 15.75pt; font-weight: bold; text-a" +
    "lign: center; vertical-align: middle; ddo-char-set: 136";
            this.label2.Text = "@pYear";
            this.label2.Top = 0.4F;
            this.label2.Width = 1.5F;
            // 
            // textBox1
            // 
            this.textBox1.DataField = "=param: pAgentCode";
            this.textBox1.Height = 0.2F;
            this.textBox1.Left = 1.514F;
            this.textBox1.MultiLine = false;
            this.textBox1.Name = "textBox1";
            this.textBox1.Style = "background-color: #494529; color: White; font-family: 微軟正黑體; font-size: 11.25pt; " +
    "text-align: center; vertical-align: middle; ddo-char-set: 136";
            this.textBox1.Text = "@pAgentCode";
            this.textBox1.Top = 0.404F;
            this.textBox1.Width = 2F;
            // 
            // label3
            // 
            this.label3.DataField = "=param: pAgentCName";
            this.label3.Height = 0.4F;
            this.label3.HyperLink = null;
            this.label3.Left = 1.514F;
            this.label3.Name = "label3";
            this.label3.Style = "background-color: #C4BD97; color: White; font-family: 微軟正黑體; font-size: 15.75pt; " +
    "font-weight: bold; text-align: center; vertical-align: middle; ddo-char-set: 136" +
    "";
            this.label3.Text = "@pAgentCName";
            this.label3.Top = 0F;
            this.label3.Width = 2F;
            // 
            // textBox7
            // 
            this.textBox7.DataField = "=param: pAccountType";
            this.textBox7.Height = 0.2F;
            this.textBox7.Left = 1.514F;
            this.textBox7.MultiLine = false;
            this.textBox7.Name = "textBox7";
            this.textBox7.Style = "background-color: #494529; color: White; font-family: 微軟正黑體; font-size: 12pt; tex" +
    "t-align: center; vertical-align: middle; ddo-char-set: 136";
            this.textBox7.Text = "@pAccountType";
            this.textBox7.Top = 0.6000001F;
            this.textBox7.Width = 2F;
            // 
            // txtTranditionalChinese
            // 
            this.txtTranditionalChinese.Height = 0.19F;
            this.txtTranditionalChinese.Left = 7.896F;
            this.txtTranditionalChinese.MultiLine = false;
            this.txtTranditionalChinese.Name = "txtTranditionalChinese";
            this.txtTranditionalChinese.Style = "font-family: 微軟正黑體; font-size: 9.75pt; text-align: left; vertical-align: middle; " +
    "ddo-char-set: 136";
            this.txtTranditionalChinese.Text = "繁體中文";
            this.txtTranditionalChinese.Top = 1.303852E-08F;
            this.txtTranditionalChinese.Width = 1.562999F;
            // 
            // tbTranditionalChinese
            // 
            this.tbTranditionalChinese.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbTranditionalChinese.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbTranditionalChinese.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbTranditionalChinese.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbTranditionalChinese.Height = 0.19F;
            this.tbTranditionalChinese.Left = 7.627F;
            this.tbTranditionalChinese.MultiLine = false;
            this.tbTranditionalChinese.Name = "tbTranditionalChinese";
            this.tbTranditionalChinese.Style = "font-family: 微軟正黑體; font-size: 8.25pt; text-align: center; vertical-align: middle" +
    "; ddo-char-set: 136";
            this.tbTranditionalChinese.Text = "✓";
            this.tbTranditionalChinese.Top = 1.303852E-08F;
            this.tbTranditionalChinese.Width = 0.19F;
            // 
            // tbSimplifiedChinese
            // 
            this.tbSimplifiedChinese.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbSimplifiedChinese.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbSimplifiedChinese.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbSimplifiedChinese.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbSimplifiedChinese.Height = 0.19F;
            this.tbSimplifiedChinese.Left = 7.627F;
            this.tbSimplifiedChinese.MultiLine = false;
            this.tbSimplifiedChinese.Name = "tbSimplifiedChinese";
            this.tbSimplifiedChinese.Style = "font-family: 微軟正黑體; font-size: 8.25pt; text-align: center; vertical-align: middle" +
    "; ddo-char-set: 136";
            this.tbSimplifiedChinese.Text = null;
            this.tbSimplifiedChinese.Top = 0.21F;
            this.tbSimplifiedChinese.Width = 0.19F;
            // 
            // txtSimplifiedChinese
            // 
            this.txtSimplifiedChinese.Height = 0.19F;
            this.txtSimplifiedChinese.Left = 7.896F;
            this.txtSimplifiedChinese.MultiLine = false;
            this.txtSimplifiedChinese.Name = "txtSimplifiedChinese";
            this.txtSimplifiedChinese.Style = "font-family: 微軟正黑體; font-size: 9.75pt; text-align: left; vertical-align: middle; " +
    "ddo-char-set: 136";
            this.txtSimplifiedChinese.Text = "簡體中文";
            this.txtSimplifiedChinese.Top = 0.21F;
            this.txtSimplifiedChinese.Width = 1.562999F;
            // 
            // txtEnglish
            // 
            this.txtEnglish.Height = 0.19F;
            this.txtEnglish.Left = 7.896F;
            this.txtEnglish.MultiLine = false;
            this.txtEnglish.Name = "txtEnglish";
            this.txtEnglish.Style = "font-family: 微軟正黑體; font-size: 9.75pt; text-align: left; vertical-align: middle; " +
    "ddo-char-set: 136";
            this.txtEnglish.Text = "English";
            this.txtEnglish.Top = 0.42F;
            this.txtEnglish.Width = 1.562999F;
            // 
            // tbEnglish
            // 
            this.tbEnglish.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbEnglish.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbEnglish.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbEnglish.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbEnglish.Height = 0.19F;
            this.tbEnglish.Left = 7.627F;
            this.tbEnglish.MultiLine = false;
            this.tbEnglish.Name = "tbEnglish";
            this.tbEnglish.Style = "font-family: 微軟正黑體; font-size: 8.25pt; text-align: center; vertical-align: middle" +
    "; ddo-char-set: 136";
            this.tbEnglish.Text = null;
            this.tbEnglish.Top = 0.42F;
            this.tbEnglish.Width = 0.19F;
            // 
            // tbKorean
            // 
            this.tbKorean.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbKorean.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbKorean.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbKorean.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbKorean.Height = 0.19F;
            this.tbKorean.Left = 7.627F;
            this.tbKorean.MultiLine = false;
            this.tbKorean.Name = "tbKorean";
            this.tbKorean.Style = "font-family: 微軟正黑體; font-size: 8.25pt; text-align: center; vertical-align: middle" +
    "; ddo-char-set: 136";
            this.tbKorean.Text = null;
            this.tbKorean.Top = 0.6300001F;
            this.tbKorean.Width = 0.19F;
            // 
            // txtKorean
            // 
            this.txtKorean.Height = 0.19F;
            this.txtKorean.Left = 7.896F;
            this.txtKorean.MultiLine = false;
            this.txtKorean.Name = "txtKorean";
            this.txtKorean.Style = "font-family: 微軟正黑體; font-size: 9.75pt; text-align: left; vertical-align: middle; " +
    "ddo-char-set: 136";
            this.txtKorean.Text = "韓文";
            this.txtKorean.Top = 0.6300003F;
            this.txtKorean.Width = 1.562999F;
            // 
            // tbThailand
            // 
            this.tbThailand.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbThailand.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbThailand.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbThailand.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbThailand.Height = 0.19F;
            this.tbThailand.Left = 9.603F;
            this.tbThailand.MultiLine = false;
            this.tbThailand.Name = "tbThailand";
            this.tbThailand.Style = "font-family: 微軟正黑體; font-size: 8.25pt; text-align: center; vertical-align: middle" +
    "; ddo-char-set: 136";
            this.tbThailand.Text = null;
            this.tbThailand.Top = 0F;
            this.tbThailand.Width = 0.19F;
            // 
            // txtThailand
            // 
            this.txtThailand.Height = 0.19F;
            this.txtThailand.Left = 9.882F;
            this.txtThailand.MultiLine = false;
            this.txtThailand.Name = "txtThailand";
            this.txtThailand.Style = "font-family: 微軟正黑體; font-size: 9.75pt; text-align: left; vertical-align: middle; " +
    "ddo-char-set: 136";
            this.txtThailand.Text = "泰文";
            this.txtThailand.Top = 1.303852E-08F;
            this.txtThailand.Width = 1.031999F;
            // 
            // txtJapanese
            // 
            this.txtJapanese.Height = 0.19F;
            this.txtJapanese.Left = 9.873F;
            this.txtJapanese.MultiLine = false;
            this.txtJapanese.Name = "txtJapanese";
            this.txtJapanese.Style = "font-family: 微軟正黑體; font-size: 9.75pt; text-align: left; vertical-align: middle; " +
    "ddo-char-set: 136";
            this.txtJapanese.Text = "日文";
            this.txtJapanese.Top = 0.2F;
            this.txtJapanese.Width = 1.031999F;
            // 
            // tbJapanese
            // 
            this.tbJapanese.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbJapanese.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbJapanese.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbJapanese.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbJapanese.Height = 0.19F;
            this.tbJapanese.Left = 9.603999F;
            this.tbJapanese.MultiLine = false;
            this.tbJapanese.Name = "tbJapanese";
            this.tbJapanese.Style = "font-family: 微軟正黑體; font-size: 8.25pt; text-align: center; vertical-align: middle" +
    "; ddo-char-set: 136";
            this.tbJapanese.Text = null;
            this.tbJapanese.Top = 0.21F;
            this.tbJapanese.Width = 0.19F;
            // 
            // reportFooter1
            // 
            this.reportFooter1.Height = 0F;
            this.reportFooter1.KeepTogether = true;
            this.reportFooter1.Name = "reportFooter1";
            this.reportFooter1.Format += new System.EventHandler(this.reportFooter1_Format);
            // 
            // AtRptSalaryStatement_MarkerDtl
            // 
            this.PageSettings.PaperHeight = 11F;
            this.PageSettings.PaperWidth = 8.5F;
            this.PrintWidth = 12.65217F;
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
            ((System.ComponentModel.ISupportInitialize)(this.txtLoanBalance)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbLocationName)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wCurDateTime)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wCName)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wRefNo)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wBorrower)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox2)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wAmount)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wOutstanding)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wAgentCodeIn)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wPenalty)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wPassDays)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wCurrCode)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wAgentCode)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox8)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wTotIOURateDiff)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtInterest)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtOrderNumber)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtClub)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtBorrower)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtExpirationDate)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtLoanAmount)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtAmountNotYetReturn)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtDate)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtDays)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtAgentName)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtCurrency)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtArea)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtTotIOURateDiff)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtTitle)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.picture1)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtMacau)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtPhilippines)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtAustralia)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtKorea)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtUnitedStates)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtItaly)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtCambodia)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtVietnam)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtMalaysia)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtSingapore)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtCzechRepublic)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label6)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label7)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label11)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label8)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label16)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label17)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label18)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label36)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label37)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label38)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label1)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label2)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox1)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label3)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox7)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtTranditionalChinese)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbTranditionalChinese)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbSimplifiedChinese)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtSimplifiedChinese)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtEnglish)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbEnglish)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbKorean)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtKorean)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbThailand)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtThailand)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtJapanese)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbJapanese)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this)).EndInit();

        }
        #endregion

        private DataDynamics.ActiveReports.GroupHeader groupHeader1;
        private DataDynamics.ActiveReports.GroupFooter groupFooter1;
        private DataDynamics.ActiveReports.TextBox wCurDateTime;
        private DataDynamics.ActiveReports.TextBox wCName;
        private DataDynamics.ActiveReports.TextBox wRefNo;
        private DataDynamics.ActiveReports.TextBox wBorrower;
        private DataDynamics.ActiveReports.TextBox textBox2;
        private DataDynamics.ActiveReports.TextBox wAmount;
        private DataDynamics.ActiveReports.TextBox wOutstanding;
        private DataDynamics.ActiveReports.Label wAgentCodeIn;
        private DataDynamics.ActiveReports.ReportHeader reportHeader1;
        private DataDynamics.ActiveReports.ReportFooter reportFooter1;
        private DataDynamics.ActiveReports.TextBox wPenalty;
        private DataDynamics.ActiveReports.TextBox wPassDays;
        private DataDynamics.ActiveReports.TextBox wCurrCode;
		private DataDynamics.ActiveReports.Label txtDate;
		private DataDynamics.ActiveReports.Label txtOrderNumber;
		private DataDynamics.ActiveReports.Label txtClub;
		private DataDynamics.ActiveReports.Label txtBorrower;
		private DataDynamics.ActiveReports.Label txtExpirationDate;
		private DataDynamics.ActiveReports.Label txtLoanAmount;
		private DataDynamics.ActiveReports.Label txtAmountNotYetReturn;
		private DataDynamics.ActiveReports.Label txtInterest;
		private DataDynamics.ActiveReports.Label txtDays;
		private DataDynamics.ActiveReports.Label txtAgentName;
		private DataDynamics.ActiveReports.Label txtCurrency;
		private DataDynamics.ActiveReports.TextBox tbLocationName;
		private DataDynamics.ActiveReports.TextBox txtLoanBalance;
		private DataDynamics.ActiveReports.Label txtTitle;
		private DataDynamics.ActiveReports.Label txtArea;
		private DataDynamics.ActiveReports.TextBox wAgentCode;
		private DataDynamics.ActiveReports.TextBox textBox8;
		private DataDynamics.ActiveReports.SubReport subReport1;
		private DataDynamics.ActiveReports.Picture picture1;
		private DataDynamics.ActiveReports.Label txtMacau;
		private DataDynamics.ActiveReports.Label txtPhilippines;
		private DataDynamics.ActiveReports.Label txtAustralia;
		private DataDynamics.ActiveReports.Label txtKorea;
		private DataDynamics.ActiveReports.Label txtUnitedStates;
		private DataDynamics.ActiveReports.Label txtItaly;
		private DataDynamics.ActiveReports.Label txtCambodia;
		private DataDynamics.ActiveReports.Label txtVietnam;
		private DataDynamics.ActiveReports.Label txtMalaysia;
		private DataDynamics.ActiveReports.Label txtSingapore;
		private DataDynamics.ActiveReports.Label txtCzechRepublic;
		private DataDynamics.ActiveReports.Label label6;
		private DataDynamics.ActiveReports.Label label7;
		private DataDynamics.ActiveReports.Label label11;
		private DataDynamics.ActiveReports.Label label8;
		private DataDynamics.ActiveReports.Label label16;
		private DataDynamics.ActiveReports.Label label17;
		private DataDynamics.ActiveReports.Label label18;
		private DataDynamics.ActiveReports.Label label36;
		private DataDynamics.ActiveReports.Label label37;
		private DataDynamics.ActiveReports.Label label38;
		private DataDynamics.ActiveReports.Label label1;
		private DataDynamics.ActiveReports.Label label2;
		private DataDynamics.ActiveReports.TextBox textBox1;
		private DataDynamics.ActiveReports.Label label3;
		private DataDynamics.ActiveReports.TextBox textBox7;
        private DataDynamics.ActiveReports.TextBox txtTranditionalChinese;
        private DataDynamics.ActiveReports.TextBox tbTranditionalChinese;
        private DataDynamics.ActiveReports.TextBox tbSimplifiedChinese;
        private DataDynamics.ActiveReports.TextBox txtSimplifiedChinese;
        private DataDynamics.ActiveReports.TextBox txtEnglish;
        private DataDynamics.ActiveReports.TextBox tbEnglish;
        private DataDynamics.ActiveReports.TextBox tbKorean;
        private DataDynamics.ActiveReports.TextBox txtKorean;
        private DataDynamics.ActiveReports.TextBox tbThailand;
        private DataDynamics.ActiveReports.TextBox txtThailand;
        private DataDynamics.ActiveReports.TextBox txtJapanese;
        private DataDynamics.ActiveReports.TextBox tbJapanese;
        private DataDynamics.ActiveReports.Label txtTotIOURateDiff;
        private DataDynamics.ActiveReports.TextBox wTotIOURateDiff;
    }
}
