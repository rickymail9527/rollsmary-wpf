using RollsMary.Share.Global.Constants;
namespace RollsMary.Data.ReportTemplate.ActiveReport {
    /// <summary>
    /// Summary description for AtRptMarker.
    /// </summary>
    partial class AtRptMarker {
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
            System.ComponentModel.ComponentResourceManager resources = new System.ComponentModel.ComponentResourceManager(typeof(AtRptMarker));
            this.pageHeader = new DataDynamics.ActiveReports.PageHeader();
            this.txtCutOffDate = new DataDynamics.ActiveReports.Label();
            this.txtAgentCodeIns = new DataDynamics.ActiveReports.Label();
            this.txtCompany = new DataDynamics.ActiveReports.Label();
            this.reportInfo1 = new DataDynamics.ActiveReports.ReportInfo();
            this.reportInfo2 = new DataDynamics.ActiveReports.ReportInfo();
            this.pSettleDate = new DataDynamics.ActiveReports.TextBox();
            this.pAgentCodeIns = new DataDynamics.ActiveReports.TextBox();
            this.tbpComp = new DataDynamics.ActiveReports.TextBox();
            this.tbpShowAll = new DataDynamics.ActiveReports.TextBox();
            this.txtDate = new DataDynamics.ActiveReports.Label();
            this.txtRefNo = new DataDynamics.ActiveReports.Label();
            this.label9 = new DataDynamics.ActiveReports.Label();
            this.txtBorrower = new DataDynamics.ActiveReports.Label();
            this.txtDueDate = new DataDynamics.ActiveReports.Label();
            this.txtMarkerAmount = new DataDynamics.ActiveReports.Label();
            this.txtOutstanding = new DataDynamics.ActiveReports.Label();
            this.txtPrintDate = new DataDynamics.ActiveReports.Label();
            this.txtPage = new DataDynamics.ActiveReports.Label();
            this.txtRemark = new DataDynamics.ActiveReports.Label();
            this.txtPassedDay = new DataDynamics.ActiveReports.Label();
            this.txtUse10KBased = new DataDynamics.ActiveReports.Label();
            this.txtLineGrp = new DataDynamics.ActiveReports.Label();
            this.textBox3 = new DataDynamics.ActiveReports.TextBox();
            this.textBox11 = new DataDynamics.ActiveReports.TextBox();
            this.txtLevel = new DataDynamics.ActiveReports.Label();
            this.textBox12 = new DataDynamics.ActiveReports.TextBox();
            this.txtLocation = new DataDynamics.ActiveReports.Label();
            this.textBox13 = new DataDynamics.ActiveReports.TextBox();
            this.txtCurrCode = new DataDynamics.ActiveReports.Label();
            this.textBox14 = new DataDynamics.ActiveReports.TextBox();
            this.txtPrintedSite = new DataDynamics.ActiveReports.TextBox();
            this.txtPrtDateTime = new DataDynamics.ActiveReports.TextBox();
            this.lblPrintedSite = new DataDynamics.ActiveReports.Label();
            this.lblCurrency = new DataDynamics.ActiveReports.Label();
            this.picture1 = new DataDynamics.ActiveReports.Picture();
            this.txtMacau = new DataDynamics.ActiveReports.Label();
            this.txtPhilippines = new DataDynamics.ActiveReports.Label();
            this.txtAustralia = new DataDynamics.ActiveReports.Label();
            this.txtKorea = new DataDynamics.ActiveReports.Label();
            this.label8 = new DataDynamics.ActiveReports.Label();
            this.label7 = new DataDynamics.ActiveReports.Label();
            this.label11 = new DataDynamics.ActiveReports.Label();
            this.textBox18 = new DataDynamics.ActiveReports.TextBox();
            this.textBox19 = new DataDynamics.ActiveReports.TextBox();
            this.textBox20 = new DataDynamics.ActiveReports.TextBox();
            this.textBox16 = new DataDynamics.ActiveReports.TextBox();
            this.textBox21 = new DataDynamics.ActiveReports.TextBox();
            this.textBox22 = new DataDynamics.ActiveReports.TextBox();
            this.textBox23 = new DataDynamics.ActiveReports.TextBox();
            this.tbTick1 = new DataDynamics.ActiveReports.TextBox();
            this.label1 = new DataDynamics.ActiveReports.TextBox();
            this.txtUnitedStates = new DataDynamics.ActiveReports.Label();
            this.txtItaly = new DataDynamics.ActiveReports.Label();
            this.txtCambodia = new DataDynamics.ActiveReports.Label();
            this.txtMalaysia = new DataDynamics.ActiveReports.Label();
            this.txtVietnam = new DataDynamics.ActiveReports.Label();
            this.txtSingapore = new DataDynamics.ActiveReports.Label();
            this.txtCzechRepublic = new DataDynamics.ActiveReports.Label();
            this.label2 = new DataDynamics.ActiveReports.Label();
            this.label3 = new DataDynamics.ActiveReports.Label();
            this.label4 = new DataDynamics.ActiveReports.Label();
            this.label5 = new DataDynamics.ActiveReports.Label();
            this.label6 = new DataDynamics.ActiveReports.Label();
            this.label10 = new DataDynamics.ActiveReports.Label();
            this.label12 = new DataDynamics.ActiveReports.Label();
            this.detail = new DataDynamics.ActiveReports.Detail();
            this.wCurDateTime = new DataDynamics.ActiveReports.TextBox();
            this.wCName = new DataDynamics.ActiveReports.TextBox();
            this.wRefNo = new DataDynamics.ActiveReports.TextBox();
            this.textBox1 = new DataDynamics.ActiveReports.TextBox();
            this.textBox2 = new DataDynamics.ActiveReports.TextBox();
            this.textBox4 = new DataDynamics.ActiveReports.TextBox();
            this.textBox5 = new DataDynamics.ActiveReports.TextBox();
            this.subRpt = new DataDynamics.ActiveReports.SubReport();
            this.wAgentCodeIn = new DataDynamics.ActiveReports.Label();
            this.wRemark = new DataDynamics.ActiveReports.TextBox();
            this.line1 = new DataDynamics.ActiveReports.Line();
            this.line2 = new DataDynamics.ActiveReports.Line();
            this.line3 = new DataDynamics.ActiveReports.Line();
            this.line4 = new DataDynamics.ActiveReports.Line();
            this.line5 = new DataDynamics.ActiveReports.Line();
            this.line6 = new DataDynamics.ActiveReports.Line();
            this.line7 = new DataDynamics.ActiveReports.Line();
            this.line8 = new DataDynamics.ActiveReports.Line();
            this.line9 = new DataDynamics.ActiveReports.Line();
            this.line10 = new DataDynamics.ActiveReports.Line();
            this.line11 = new DataDynamics.ActiveReports.Line();
            this.line12 = new DataDynamics.ActiveReports.Line();
            this.wPassDays = new DataDynamics.ActiveReports.TextBox();
            this.wPenaltyRate = new DataDynamics.ActiveReports.TextBox();
            this.wCurrCode = new DataDynamics.ActiveReports.TextBox();
            this.pageFooter = new DataDynamics.ActiveReports.PageFooter();
            this.groupHeader1 = new DataDynamics.ActiveReports.GroupHeader();
            this.txtAccount = new DataDynamics.ActiveReports.Label();
            this.textBox6 = new DataDynamics.ActiveReports.TextBox();
            this.wTranGroup = new DataDynamics.ActiveReports.TextBox();
            this.groupFooter1 = new DataDynamics.ActiveReports.GroupFooter();
            this.label19 = new DataDynamics.ActiveReports.Label();
            this.wAgentSum = new DataDynamics.ActiveReports.Label();
            this.textBox10 = new DataDynamics.ActiveReports.TextBox();
            this.textBox8 = new DataDynamics.ActiveReports.TextBox();
            this.wTranTypeInSum = new DataDynamics.ActiveReports.Label();
            this.groupHeader2 = new DataDynamics.ActiveReports.GroupHeader();
            this.groupFooter2 = new DataDynamics.ActiveReports.GroupFooter();
            this.label17 = new DataDynamics.ActiveReports.Label();
            this.textBox9 = new DataDynamics.ActiveReports.TextBox();
            this.textBox7 = new DataDynamics.ActiveReports.TextBox();
            this.subReportSummary = new DataDynamics.ActiveReports.SubReport();
            this.reportHeader1 = new DataDynamics.ActiveReports.ReportHeader();
            this.reportFooter1 = new DataDynamics.ActiveReports.ReportFooter();
            ((System.ComponentModel.ISupportInitialize)(this.txtCutOffDate)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtAgentCodeIns)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtCompany)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.reportInfo1)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.reportInfo2)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.pSettleDate)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.pAgentCodeIns)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbpComp)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbpShowAll)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtDate)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtRefNo)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label9)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtBorrower)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtDueDate)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtMarkerAmount)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtOutstanding)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtPrintDate)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtPage)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtRemark)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtPassedDay)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtUse10KBased)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtLineGrp)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox3)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox11)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtLevel)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox12)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtLocation)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox13)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtCurrCode)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox14)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtPrintedSite)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtPrtDateTime)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.lblPrintedSite)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.lblCurrency)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.picture1)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtMacau)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtPhilippines)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtAustralia)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtKorea)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label8)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label7)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label11)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox18)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox19)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox20)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox16)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox21)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox22)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox23)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbTick1)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label1)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtUnitedStates)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtItaly)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtCambodia)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtMalaysia)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtVietnam)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtSingapore)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtCzechRepublic)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label2)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label3)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label4)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label5)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label6)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label10)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label12)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wCurDateTime)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wCName)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wRefNo)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox1)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox2)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox4)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox5)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wAgentCodeIn)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wRemark)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wPassDays)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wPenaltyRate)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wCurrCode)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtAccount)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox6)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wTranGroup)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label19)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wAgentSum)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox10)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox8)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wTranTypeInSum)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label17)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox9)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox7)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this)).BeginInit();
            // 
            // pageHeader
            // 
            this.pageHeader.Controls.AddRange(new DataDynamics.ActiveReports.ARControl[] {
            this.txtCutOffDate,
            this.txtAgentCodeIns,
            this.txtCompany,
            this.reportInfo1,
            this.reportInfo2,
            this.pSettleDate,
            this.pAgentCodeIns,
            this.tbpComp,
            this.tbpShowAll,
            this.txtDate,
            this.txtRefNo,
            this.label9,
            this.txtBorrower,
            this.txtDueDate,
            this.txtMarkerAmount,
            this.txtOutstanding,
            this.txtPrintDate,
            this.txtPage,
            this.txtRemark,
            this.txtPassedDay,
            this.txtUse10KBased,
            this.txtLineGrp,
            this.textBox3,
            this.textBox11,
            this.txtLevel,
            this.textBox12,
            this.txtLocation,
            this.textBox13,
            this.txtCurrCode,
            this.textBox14,
            this.txtPrintedSite,
            this.txtPrtDateTime,
            this.lblPrintedSite,
            this.lblCurrency,
            this.picture1,
            this.txtMacau,
            this.txtPhilippines,
            this.txtAustralia,
            this.txtKorea,
            this.label8,
            this.label7,
            this.label11,
            this.textBox18,
            this.textBox19,
            this.textBox20,
            this.textBox16,
            this.textBox21,
            this.textBox22,
            this.textBox23,
            this.tbTick1,
            this.label1,
            this.txtUnitedStates,
            this.txtItaly,
            this.txtCambodia,
            this.txtMalaysia,
            this.txtVietnam,
            this.txtSingapore,
            this.txtCzechRepublic,
            this.label2,
            this.label3,
            this.label4,
            this.label5,
            this.label6,
            this.label10,
            this.label12});
            this.pageHeader.Height = 3.159001F;
            this.pageHeader.Name = "pageHeader";
            this.pageHeader.Format += new System.EventHandler(this.pageHeader_Format);
            // 
            // txtCutOffDate
            // 
            this.txtCutOffDate.Height = 0.22F;
            this.txtCutOffDate.HyperLink = null;
            this.txtCutOffDate.Left = 0F;
            this.txtCutOffDate.Name = "txtCutOffDate";
            this.txtCutOffDate.Style = "font-family: PMingLiU; text-align: right; vertical-align: middle";
            this.txtCutOffDate.Text = "截數日:";
            this.txtCutOffDate.Top = 1.502001F;
            this.txtCutOffDate.Width = 0.85F;
            // 
            // txtAgentCodeIns
            // 
            this.txtAgentCodeIns.Height = 0.22F;
            this.txtAgentCodeIns.HyperLink = null;
            this.txtAgentCodeIns.Left = 0.014F;
            this.txtAgentCodeIns.Name = "txtAgentCodeIns";
            this.txtAgentCodeIns.Style = "font-family: PMingLiU; text-align: right; vertical-align: middle";
            this.txtAgentCodeIns.Text = "戶口:";
            this.txtAgentCodeIns.Top = 1.922001F;
            this.txtAgentCodeIns.Width = 0.836F;
            // 
            // txtCompany
            // 
            this.txtCompany.Height = 0.2F;
            this.txtCompany.HyperLink = null;
            this.txtCompany.Left = 0.014F;
            this.txtCompany.Name = "txtCompany";
            this.txtCompany.Style = "font-family: PMingLiU; text-align: right; vertical-align: middle";
            this.txtCompany.Text = "公司:";
            this.txtCompany.Top = 2.142F;
            this.txtCompany.Width = 0.836F;
            // 
            // reportInfo1
            // 
            this.reportInfo1.FormatString = "{PageNumber} / {PageCount}";
            this.reportInfo1.Height = 0.2F;
            this.reportInfo1.Left = 7.488F;
            this.reportInfo1.MultiLine = false;
            this.reportInfo1.Name = "reportInfo1";
            this.reportInfo1.Style = "font-family: PMingLiU; text-align: right; vertical-align: middle";
            this.reportInfo1.Top = 1.922001F;
            this.reportInfo1.Width = 1.262F;
            // 
            // reportInfo2
            // 
            this.reportInfo2.FormatString = "{RunDateTime:yyyy-MM-dd HH:mm}";
            this.reportInfo2.Height = 0.2F;
            this.reportInfo2.Left = 6.758999F;
            this.reportInfo2.MultiLine = false;
            this.reportInfo2.Name = "reportInfo2";
            this.reportInfo2.Style = "font-family: PMingLiU; text-align: right; vertical-align: middle";
            this.reportInfo2.Top = 2.122001F;
            this.reportInfo2.Visible = false;
            this.reportInfo2.Width = 1.248F;
            // 
            // pSettleDate
            // 
            this.pSettleDate.DataField = "=param: pSettleDate";
            this.pSettleDate.Height = 0.22F;
            this.pSettleDate.Left = 0.85F;
            this.pSettleDate.Name = "pSettleDate";
            this.pSettleDate.OutputFormat = "yyyy-MM-dd";
            this.pSettleDate.Style = "font-family: PMingLiU; vertical-align: middle";
            this.pSettleDate.Text = "@pSettleDate";
            this.pSettleDate.Top = 1.502001F;
            this.pSettleDate.Width = 1.146F;
            // 
            // pAgentCodeIns
            // 
            this.pAgentCodeIns.DataField = "=param: pAgentCodeIns";
            this.pAgentCodeIns.Height = 0.22F;
            this.pAgentCodeIns.Left = 0.85F;
            this.pAgentCodeIns.Name = "pAgentCodeIns";
            this.pAgentCodeIns.Style = "font-family: PMingLiU; vertical-align: middle";
            this.pAgentCodeIns.Text = "@pAgentCodeIns";
            this.pAgentCodeIns.Top = 1.922001F;
            this.pAgentCodeIns.Width = 1.582F;
            // 
            // tbpComp
            // 
            this.tbpComp.DataField = "=param: pCompanies";
            this.tbpComp.Height = 0.4390001F;
            this.tbpComp.Left = 0.85F;
            this.tbpComp.Name = "tbpComp";
            this.tbpComp.Style = "font-family: PMingLiU";
            this.tbpComp.Text = "@pComp";
            this.tbpComp.Top = 2.142F;
            this.tbpComp.Width = 5.876F;
            // 
            // tbpShowAll
            // 
            this.tbpShowAll.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbpShowAll.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbpShowAll.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbpShowAll.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbpShowAll.DataField = "= param:pShowAll";
            this.tbpShowAll.Height = 0.2F;
            this.tbpShowAll.Left = 3.305F;
            this.tbpShowAll.Name = "tbpShowAll";
            this.tbpShowAll.Style = "font-family: PMingLiU; text-align: center; vertical-align: middle";
            this.tbpShowAll.Text = "@pShowAll";
            this.tbpShowAll.Top = 1.458001F;
            this.tbpShowAll.Width = 2.217F;
            // 
            // txtDate
            // 
            this.txtDate.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtDate.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtDate.Height = 0.4309999F;
            this.txtDate.HyperLink = null;
            this.txtDate.Left = 0.014F;
            this.txtDate.Name = "txtDate";
            this.txtDate.Style = "background-color: #C4BD97; font-family: PMingLiU; font-size: 9pt; font-weight: bo" +
    "ld; vertical-align: bottom; ddo-char-set: 136";
            this.txtDate.Text = "日期";
            this.txtDate.Top = 2.728F;
            this.txtDate.Width = 1F;
            // 
            // txtRefNo
            // 
            this.txtRefNo.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtRefNo.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtRefNo.Height = 0.4309999F;
            this.txtRefNo.HyperLink = null;
            this.txtRefNo.Left = 1.389001F;
            this.txtRefNo.Name = "txtRefNo";
            this.txtRefNo.Style = "background-color: #C4BD97; font-family: PMingLiU; font-size: 9pt; font-weight: bo" +
    "ld; vertical-align: bottom; ddo-char-set: 136";
            this.txtRefNo.Text = "單號";
            this.txtRefNo.Top = 2.728F;
            this.txtRefNo.Width = 0.7400001F;
            // 
            // label9
            // 
            this.label9.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label9.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label9.Height = 0.4309999F;
            this.label9.HyperLink = null;
            this.label9.Left = 1.014001F;
            this.label9.Name = "label9";
            this.label9.Style = "background-color: #C4BD97; font-family: PMingLiU; font-size: 9pt; font-weight: bo" +
    "ld; ddo-char-set: 136";
            this.label9.Text = "";
            this.label9.Top = 2.728F;
            this.label9.Width = 0.375F;
            // 
            // txtBorrower
            // 
            this.txtBorrower.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtBorrower.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtBorrower.Height = 0.4309999F;
            this.txtBorrower.HyperLink = null;
            this.txtBorrower.Left = 2.129001F;
            this.txtBorrower.Name = "txtBorrower";
            this.txtBorrower.Style = "background-color: #C4BD97; font-family: PMingLiU; font-size: 9pt; font-weight: bo" +
    "ld; vertical-align: bottom; ddo-char-set: 136";
            this.txtBorrower.Text = "借款人";
            this.txtBorrower.Top = 2.728F;
            this.txtBorrower.Width = 0.6899995F;
            // 
            // txtDueDate
            // 
            this.txtDueDate.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtDueDate.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtDueDate.Height = 0.431F;
            this.txtDueDate.HyperLink = null;
            this.txtDueDate.Left = 2.819F;
            this.txtDueDate.Name = "txtDueDate";
            this.txtDueDate.Style = "background-color: #C4BD97; font-family: PMingLiU; font-size: 9pt; font-weight: bo" +
    "ld; vertical-align: bottom; ddo-char-set: 136";
            this.txtDueDate.Text = "到期日";
            this.txtDueDate.Top = 2.728001F;
            this.txtDueDate.Width = 0.6209998F;
            // 
            // txtMarkerAmount
            // 
            this.txtMarkerAmount.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtMarkerAmount.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtMarkerAmount.Height = 0.4310001F;
            this.txtMarkerAmount.HyperLink = null;
            this.txtMarkerAmount.Left = 4.827F;
            this.txtMarkerAmount.Name = "txtMarkerAmount";
            this.txtMarkerAmount.Style = "background-color: #C4BD97; font-family: PMingLiU; font-size: 9pt; font-weight: bo" +
    "ld; text-align: right; vertical-align: bottom; ddo-char-set: 136";
            this.txtMarkerAmount.Text = "借貸額";
            this.txtMarkerAmount.Top = 2.728001F;
            this.txtMarkerAmount.Width = 0.6250005F;
            // 
            // txtOutstanding
            // 
            this.txtOutstanding.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtOutstanding.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtOutstanding.Height = 0.4310001F;
            this.txtOutstanding.HyperLink = null;
            this.txtOutstanding.Left = 5.452F;
            this.txtOutstanding.Name = "txtOutstanding";
            this.txtOutstanding.Style = "background-color: #C4BD97; font-family: PMingLiU; font-size: 9pt; font-weight: bo" +
    "ld; text-align: right; vertical-align: bottom; ddo-char-set: 136";
            this.txtOutstanding.Text = "未歸還額";
            this.txtOutstanding.Top = 2.728F;
            this.txtOutstanding.Width = 0.8149996F;
            // 
            // txtPrintDate
            // 
            this.txtPrintDate.Height = 0.2F;
            this.txtPrintDate.HyperLink = null;
            this.txtPrintDate.Left = 6.361F;
            this.txtPrintDate.Name = "txtPrintDate";
            this.txtPrintDate.Style = "font-family: PMingLiU; text-align: right; vertical-align: middle";
            this.txtPrintDate.Text = "列印日期: ";
            this.txtPrintDate.Top = 1.522002F;
            this.txtPrintDate.Width = 1.127F;
            // 
            // txtPage
            // 
            this.txtPage.Height = 0.2F;
            this.txtPage.HyperLink = null;
            this.txtPage.Left = 6.758999F;
            this.txtPage.Name = "txtPage";
            this.txtPage.Style = "font-family: PMingLiU; text-align: right; vertical-align: middle";
            this.txtPage.Text = "頁數: ";
            this.txtPage.Top = 1.922001F;
            this.txtPage.Width = 0.7290001F;
            // 
            // txtRemark
            // 
            this.txtRemark.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtRemark.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtRemark.Height = 0.4310001F;
            this.txtRemark.HyperLink = null;
            this.txtRemark.Left = 6.267001F;
            this.txtRemark.Name = "txtRemark";
            this.txtRemark.Padding = new DataDynamics.ActiveReports.PaddingEx(3, 0, 0, 0);
            this.txtRemark.Style = "background-color: #C4BD97; font-family: PMingLiU; font-size: 9pt; font-weight: bo" +
    "ld; vertical-align: bottom; ddo-char-set: 136";
            this.txtRemark.Text = " 備註";
            this.txtRemark.Top = 2.728F;
            this.txtRemark.Width = 2.756F;
            // 
            // txtPassedDay
            // 
            this.txtPassedDay.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtPassedDay.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtPassedDay.Height = 0.4309999F;
            this.txtPassedDay.HyperLink = null;
            this.txtPassedDay.Left = 3.44F;
            this.txtPassedDay.Name = "txtPassedDay";
            this.txtPassedDay.Style = "background-color: #C4BD97; font-family: PMingLiU; font-size: 9pt; font-weight: bo" +
    "ld; text-align: center; vertical-align: bottom; ddo-char-set: 136";
            this.txtPassedDay.Text = "已簽天數";
            this.txtPassedDay.Top = 2.728001F;
            this.txtPassedDay.Width = 0.784F;
            // 
            // txtUse10KBased
            // 
            this.txtUse10KBased.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtUse10KBased.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtUse10KBased.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtUse10KBased.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.txtUse10KBased.Height = 0.2589999F;
            this.txtUse10KBased.HyperLink = null;
            this.txtUse10KBased.Left = 7.450999F;
            this.txtUse10KBased.Name = "txtUse10KBased";
            this.txtUse10KBased.Style = "font-family: PMingLiU; font-size: 9pt; font-weight: normal; text-align: center; v" +
    "ertical-align: middle; ddo-char-set: 1";
            this.txtUse10KBased.Text = "銀碼以(萬)為單位";
            this.txtUse10KBased.Top = 2.322001F;
            this.txtUse10KBased.Width = 1.299F;
            // 
            // txtLineGrp
            // 
            this.txtLineGrp.Height = 0.22F;
            this.txtLineGrp.HyperLink = null;
            this.txtLineGrp.Left = 4.692F;
            this.txtLineGrp.Name = "txtLineGrp";
            this.txtLineGrp.Style = "font-family: PMingLiU; text-align: right; vertical-align: middle";
            this.txtLineGrp.Text = "組別: ";
            this.txtLineGrp.Top = 1.922001F;
            this.txtLineGrp.Width = 0.5F;
            // 
            // textBox3
            // 
            this.textBox3.DataField = "=param: pShowLineGrp";
            this.textBox3.Height = 0.22F;
            this.textBox3.Left = 5.187F;
            this.textBox3.Name = "textBox3";
            this.textBox3.Style = "font-family: PMingLiU; vertical-align: middle";
            this.textBox3.Text = "@pShowLineGrp";
            this.textBox3.Top = 1.922001F;
            this.textBox3.Width = 0.4470001F;
            // 
            // textBox11
            // 
            this.textBox11.DataField = "=param: pIncludeOthLineGrp";
            this.textBox11.Height = 0.22F;
            this.textBox11.Left = 5.634F;
            this.textBox11.Name = "textBox11";
            this.textBox11.Style = "font-family: PMingLiU; vertical-align: middle";
            this.textBox11.Text = "@pIncludeOthLineGrp";
            this.textBox11.Top = 1.922001F;
            this.textBox11.Width = 1.092F;
            // 
            // txtLevel
            // 
            this.txtLevel.Height = 0.22F;
            this.txtLevel.HyperLink = null;
            this.txtLevel.Left = 2.432F;
            this.txtLevel.Name = "txtLevel";
            this.txtLevel.Style = "font-family: PMingLiU; text-align: right; vertical-align: middle";
            this.txtLevel.Text = "層: ";
            this.txtLevel.Top = 1.922001F;
            this.txtLevel.Width = 0.497F;
            // 
            // textBox12
            // 
            this.textBox12.DataField = "=param: pShowLevel";
            this.textBox12.Height = 0.22F;
            this.textBox12.Left = 2.929F;
            this.textBox12.Name = "textBox12";
            this.textBox12.Style = "font-family: PMingLiU; vertical-align: middle";
            this.textBox12.Text = "@pShowLevel";
            this.textBox12.Top = 1.922001F;
            this.textBox12.Width = 1.763F;
            // 
            // txtLocation
            // 
            this.txtLocation.Height = 0.2F;
            this.txtLocation.HyperLink = null;
            this.txtLocation.Left = 0.014F;
            this.txtLocation.Name = "txtLocation";
            this.txtLocation.Style = "font-family: PMingLiU; text-align: right; vertical-align: middle";
            this.txtLocation.Text = "地區:";
            this.txtLocation.Top = 1.722001F;
            this.txtLocation.Width = 0.836F;
            // 
            // textBox13
            // 
            this.textBox13.DataField = "=param: pLocationName";
            this.textBox13.Height = 0.2F;
            this.textBox13.Left = 0.85F;
            this.textBox13.MultiLine = false;
            this.textBox13.Name = "textBox13";
            this.textBox13.Style = "font-family: PMingLiU";
            this.textBox13.Text = "@pLocationName";
            this.textBox13.Top = 1.722001F;
            this.textBox13.Width = 0.921F;
            // 
            // txtCurrCode
            // 
            this.txtCurrCode.Height = 0.2F;
            this.txtCurrCode.HyperLink = null;
            this.txtCurrCode.Left = 1.771F;
            this.txtCurrCode.Name = "txtCurrCode";
            this.txtCurrCode.Style = "font-family: PMingLiU; text-align: right; vertical-align: middle";
            this.txtCurrCode.Text = "貨幣:";
            this.txtCurrCode.Top = 1.722001F;
            this.txtCurrCode.Width = 1.158F;
            // 
            // textBox14
            // 
            this.textBox14.DataField = "=param: pCurrCode";
            this.textBox14.Height = 0.2F;
            this.textBox14.Left = 2.929F;
            this.textBox14.MultiLine = false;
            this.textBox14.Name = "textBox14";
            this.textBox14.Style = "font-family: PMingLiU";
            this.textBox14.Text = "@pCurrCode";
            this.textBox14.Top = 1.722001F;
            this.textBox14.Width = 0.921F;
            // 
            // txtPrintedSite
            // 
            this.txtPrintedSite.DataField = "=param:pPrtSiteCName";
            this.txtPrintedSite.Height = 0.2F;
            this.txtPrintedSite.Left = 7.493F;
            this.txtPrintedSite.Name = "txtPrintedSite";
            this.txtPrintedSite.Style = "font-family: PMingLiU";
            this.txtPrintedSite.Text = "@pPrtSiteCName";
            this.txtPrintedSite.Top = 1.722001F;
            this.txtPrintedSite.Width = 1.257001F;
            // 
            // txtPrtDateTime
            // 
            this.txtPrtDateTime.DataField = "=param:pPrtDateTime";
            this.txtPrtDateTime.Height = 0.2F;
            this.txtPrtDateTime.Left = 7.493F;
            this.txtPrtDateTime.Name = "txtPrtDateTime";
            this.txtPrtDateTime.Style = "font-family: PMingLiU";
            this.txtPrtDateTime.Text = "@pPrtDateTime";
            this.txtPrtDateTime.Top = 1.522002F;
            this.txtPrtDateTime.Width = 1.257F;
            // 
            // lblPrintedSite
            // 
            this.lblPrintedSite.Height = 0.2F;
            this.lblPrintedSite.HyperLink = null;
            this.lblPrintedSite.Left = 6.361F;
            this.lblPrintedSite.Name = "lblPrintedSite";
            this.lblPrintedSite.Style = "font-family: PMingLiU; text-align: right; vertical-align: middle; ddo-char-set: 1" +
    "";
            this.lblPrintedSite.Text = "列印地點: ";
            this.lblPrintedSite.Top = 1.722001F;
            this.lblPrintedSite.Width = 1.131999F;
            // 
            // lblCurrency
            // 
            this.lblCurrency.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.lblCurrency.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.lblCurrency.Height = 0.4309999F;
            this.lblCurrency.HyperLink = null;
            this.lblCurrency.Left = 4.224F;
            this.lblCurrency.Name = "lblCurrency";
            this.lblCurrency.Style = "background-color: #C4BD97; font-family: PMingLiU; font-size: 9pt; font-weight: bo" +
    "ld; text-align: center; vertical-align: bottom; ddo-char-set: 136";
            this.lblCurrency.Text = "貨幣";
            this.lblCurrency.Top = 2.728001F;
            this.lblCurrency.Width = 0.6030002F;
            // 
            // picture1
            // 
            this.picture1.Height = 0.6000001F;
            this.picture1.HyperLink = null;
            this.picture1.ImageData = ((System.IO.Stream)(resources.GetObject("picture1.ImageData")));
            this.picture1.Left = 7.140004F;
            this.picture1.Name = "picture1";
            this.picture1.SizeMode = DataDynamics.ActiveReports.SizeModes.Zoom;
            this.picture1.Top = 0.24F;
            this.picture1.Width = 1.5F;
            // 
            // txtMacau
            // 
            this.txtMacau.Height = 0.479F;
            this.txtMacau.HyperLink = null;
            this.txtMacau.Left = 0F;
            this.txtMacau.Name = "txtMacau";
            this.txtMacau.Style = "background-color: #C4BD97; color: White; font-family: 微軟正黑體; font-size: 8pt; font" +
    "-weight: bold; text-align: center; vertical-align: middle; ddo-char-set: 136";
            this.txtMacau.Text = "澳門";
            this.txtMacau.Top = 0.89F;
            this.txtMacau.Width = 0.7F;
            // 
            // txtPhilippines
            // 
            this.txtPhilippines.Height = 0.479F;
            this.txtPhilippines.HyperLink = null;
            this.txtPhilippines.Left = 0.8F;
            this.txtPhilippines.Name = "txtPhilippines";
            this.txtPhilippines.Style = "background-color: #C4BD97; color: White; font-family: 微軟正黑體; font-size: 8pt; font" +
    "-weight: bold; text-align: center; vertical-align: middle; ddo-char-set: 136";
            this.txtPhilippines.Text = "菲律賓";
            this.txtPhilippines.Top = 0.89F;
            this.txtPhilippines.Width = 0.7F;
            // 
            // txtAustralia
            // 
            this.txtAustralia.Height = 0.479F;
            this.txtAustralia.HyperLink = null;
            this.txtAustralia.Left = 1.65F;
            this.txtAustralia.Name = "txtAustralia";
            this.txtAustralia.Style = "background-color: #C4BD97; color: White; font-family: 微軟正黑體; font-size: 8pt; font" +
    "-weight: bold; text-align: center; vertical-align: middle; ddo-char-set: 136";
            this.txtAustralia.Text = "澳洲";
            this.txtAustralia.Top = 0.89F;
            this.txtAustralia.Width = 0.7149999F;
            // 
            // txtKorea
            // 
            this.txtKorea.Height = 0.479F;
            this.txtKorea.HyperLink = null;
            this.txtKorea.Left = 2.5F;
            this.txtKorea.Name = "txtKorea";
            this.txtKorea.Style = "background-color: #C4BD97; color: White; font-family: 微軟正黑體; font-size: 8pt; font" +
    "-weight: bold; text-align: center; vertical-align: middle; ddo-char-set: 136";
            this.txtKorea.Text = "韓國";
            this.txtKorea.Top = 0.89F;
            this.txtKorea.Width = 0.7F;
            // 
            // label8
            // 
            this.label8.Height = 0.479F;
            this.label8.HyperLink = null;
            this.label8.Left = 0.7F;
            this.label8.Name = "label8";
            this.label8.Style = "background-color: #C4BD97; color: White; font-family: PMingLiU; font-size: 10pt; " +
    "font-weight: bold; text-align: center; vertical-align: middle; ddo-char-set: 0";
            this.label8.Text = "。";
            this.label8.Top = 0.89F;
            this.label8.Width = 0.1F;
            // 
            // label7
            // 
            this.label7.Height = 0.479F;
            this.label7.HyperLink = null;
            this.label7.Left = 1.5F;
            this.label7.Name = "label7";
            this.label7.Style = "background-color: #C4BD97; color: White; font-family: PMingLiU; font-size: 10pt; " +
    "font-weight: bold; text-align: center; vertical-align: middle; ddo-char-set: 0";
            this.label7.Text = "。";
            this.label7.Top = 0.89F;
            this.label7.Width = 0.1499999F;
            // 
            // label11
            // 
            this.label11.Height = 0.479F;
            this.label11.HyperLink = null;
            this.label11.Left = 2.365F;
            this.label11.Name = "label11";
            this.label11.Style = "background-color: #C4BD97; color: White; font-family: PMingLiU; font-size: 10pt; " +
    "font-weight: bold; text-align: center; vertical-align: middle; ddo-char-set: 0";
            this.label11.Text = "。";
            this.label11.Top = 0.89F;
            this.label11.Width = 0.135F;
            // 
            // textBox18
            // 
            this.textBox18.Height = 0.15F;
            this.textBox18.Left = 6.330005F;
            this.textBox18.MultiLine = false;
            this.textBox18.Name = "textBox18";
            this.textBox18.Style = "font-family: PMingLiU; text-align: left; vertical-align: middle";
            this.textBox18.Text = "簡體中文";
            this.textBox18.Top = 0.3940001F;
            this.textBox18.Visible = false;
            this.textBox18.Width = 0.8F;
            // 
            // textBox19
            // 
            this.textBox19.Height = 0.15F;
            this.textBox19.Left = 6.330005F;
            this.textBox19.MultiLine = false;
            this.textBox19.Name = "textBox19";
            this.textBox19.Style = "font-family: PMingLiU; text-align: left; vertical-align: middle";
            this.textBox19.Text = "English";
            this.textBox19.Top = 0.544F;
            this.textBox19.Visible = false;
            this.textBox19.Width = 0.8F;
            // 
            // textBox20
            // 
            this.textBox20.Height = 0.15F;
            this.textBox20.Left = 6.330005F;
            this.textBox20.MultiLine = false;
            this.textBox20.Name = "textBox20";
            this.textBox20.Style = "font-family: PMingLiU; text-align: left; vertical-align: middle";
            this.textBox20.Text = "韓文";
            this.textBox20.Top = 0.6940001F;
            this.textBox20.Visible = false;
            this.textBox20.Width = 0.8F;
            // 
            // textBox16
            // 
            this.textBox16.Height = 0.15F;
            this.textBox16.Left = 6.330005F;
            this.textBox16.MultiLine = false;
            this.textBox16.Name = "textBox16";
            this.textBox16.Style = "font-family: PMingLiU; text-align: left; vertical-align: middle";
            this.textBox16.Text = "繁體中文";
            this.textBox16.Top = 0.2400001F;
            this.textBox16.Visible = false;
            this.textBox16.Width = 0.8F;
            // 
            // textBox21
            // 
            this.textBox21.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox21.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox21.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox21.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox21.Height = 0.14F;
            this.textBox21.Left = 6.132005F;
            this.textBox21.MultiLine = false;
            this.textBox21.Name = "textBox21";
            this.textBox21.Style = "font-family: 微軟正黑體; font-size: 8.25pt; text-align: center; vertical-align: middle" +
    "; ddo-char-set: 136";
            this.textBox21.Text = null;
            this.textBox21.Top = 0.7180001F;
            this.textBox21.Visible = false;
            this.textBox21.Width = 0.14F;
            // 
            // textBox22
            // 
            this.textBox22.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox22.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox22.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox22.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox22.Height = 0.14F;
            this.textBox22.Left = 6.132005F;
            this.textBox22.MultiLine = false;
            this.textBox22.Name = "textBox22";
            this.textBox22.Style = "font-family: 微軟正黑體; font-size: 8.25pt; text-align: center; vertical-align: middle" +
    "; ddo-char-set: 136";
            this.textBox22.Text = null;
            this.textBox22.Top = 0.56F;
            this.textBox22.Visible = false;
            this.textBox22.Width = 0.14F;
            // 
            // textBox23
            // 
            this.textBox23.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox23.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox23.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox23.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox23.Height = 0.14F;
            this.textBox23.Left = 6.132005F;
            this.textBox23.MultiLine = false;
            this.textBox23.Name = "textBox23";
            this.textBox23.Style = "font-family: 微軟正黑體; font-size: 8.25pt; text-align: center; vertical-align: middle" +
    "; ddo-char-set: 136";
            this.textBox23.Text = null;
            this.textBox23.Top = 0.4000001F;
            this.textBox23.Visible = false;
            this.textBox23.Width = 0.14F;
            // 
            // tbTick1
            // 
            this.tbTick1.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbTick1.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbTick1.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbTick1.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbTick1.Height = 0.14F;
            this.tbTick1.Left = 6.132005F;
            this.tbTick1.MultiLine = false;
            this.tbTick1.Name = "tbTick1";
            this.tbTick1.Style = "font-family: 微軟正黑體; font-size: 8.25pt; text-align: center; vertical-align: middle" +
    "; ddo-char-set: 136";
            this.tbTick1.Text = "✓";
            this.tbTick1.Top = 0.2400001F;
            this.tbTick1.Visible = false;
            this.tbTick1.Width = 0.14F;
            // 
            // label1
            // 
            this.label1.DataField = "= param:pCompGroupName";
            this.label1.Height = 0.6F;
            this.label1.Left = 2.5F;
            this.label1.Name = "label1";
            this.label1.Style = "color: #494529; font-family: PMingLiU; font-size: 16pt; font-weight: bold; text-a" +
    "lign: left; vertical-align: middle";
            this.label1.Text = "[@pCompGroupName]";
            this.label1.Top = 0.24F;
            this.label1.Width = 3.632F;
            // 
            // txtUnitedStates
            // 
            this.txtUnitedStates.Height = 0.479F;
            this.txtUnitedStates.HyperLink = null;
            this.txtUnitedStates.Left = 3.342F;
            this.txtUnitedStates.Name = "txtUnitedStates";
            this.txtUnitedStates.Style = "background-color: #C4BD97; color: White; font-family: 微軟正黑體; font-size: 8pt; font" +
    "-weight: bold; text-align: center; vertical-align: middle; ddo-char-set: 136";
            this.txtUnitedStates.Text = "美國";
            this.txtUnitedStates.Top = 0.89F;
            this.txtUnitedStates.Width = 0.7F;
            // 
            // txtItaly
            // 
            this.txtItaly.Height = 0.479F;
            this.txtItaly.HyperLink = null;
            this.txtItaly.Left = 4.156F;
            this.txtItaly.Name = "txtItaly";
            this.txtItaly.Style = "background-color: #C4BD97; color: White; font-family: 微軟正黑體; font-size: 8pt; font" +
    "-weight: bold; text-align: center; vertical-align: middle; ddo-char-set: 136";
            this.txtItaly.Text = "意大利";
            this.txtItaly.Top = 0.89F;
            this.txtItaly.Width = 0.7F;
            // 
            // txtCambodia
            // 
            this.txtCambodia.Height = 0.479F;
            this.txtCambodia.HyperLink = null;
            this.txtCambodia.Left = 4.991F;
            this.txtCambodia.Name = "txtCambodia";
            this.txtCambodia.Style = "background-color: #C4BD97; color: White; font-family: 微軟正黑體; font-size: 8pt; font" +
    "-weight: bold; text-align: center; vertical-align: middle; ddo-char-set: 136";
            this.txtCambodia.Text = "柬埔寨";
            this.txtCambodia.Top = 0.89F;
            this.txtCambodia.Width = 0.7F;
            // 
            // txtMalaysia
            // 
            this.txtMalaysia.Height = 0.479F;
            this.txtMalaysia.HyperLink = null;
            this.txtMalaysia.Left = 5.826F;
            this.txtMalaysia.Name = "txtMalaysia";
            this.txtMalaysia.Style = "background-color: #C4BD97; color: White; font-family: 微軟正黑體; font-size: 8pt; font" +
    "-weight: bold; text-align: center; vertical-align: middle; ddo-char-set: 136";
            this.txtMalaysia.Text = "馬來西亞";
            this.txtMalaysia.Top = 0.89F;
            this.txtMalaysia.Width = 0.7F;
            // 
            // txtVietnam
            // 
            this.txtVietnam.Height = 0.479F;
            this.txtVietnam.HyperLink = null;
            this.txtVietnam.Left = 6.661F;
            this.txtVietnam.Name = "txtVietnam";
            this.txtVietnam.Style = "background-color: #C4BD97; color: White; font-family: 微軟正黑體; font-size: 8pt; font" +
    "-weight: bold; text-align: center; vertical-align: middle; ddo-char-set: 136";
            this.txtVietnam.Text = "越南";
            this.txtVietnam.Top = 0.89F;
            this.txtVietnam.Width = 0.7F;
            // 
            // txtSingapore
            // 
            this.txtSingapore.Height = 0.479F;
            this.txtSingapore.HyperLink = null;
            this.txtSingapore.Left = 7.488F;
            this.txtSingapore.Name = "txtSingapore";
            this.txtSingapore.Style = "background-color: #C4BD97; color: White; font-family: 微軟正黑體; font-size: 8pt; font" +
    "-weight: bold; text-align: center; vertical-align: middle; ddo-char-set: 136";
            this.txtSingapore.Text = "新加坡";
            this.txtSingapore.Top = 0.89F;
            this.txtSingapore.Width = 0.7F;
            // 
            // txtCzechRepublic
            // 
            this.txtCzechRepublic.Height = 0.479F;
            this.txtCzechRepublic.HyperLink = null;
            this.txtCzechRepublic.Left = 8.323F;
            this.txtCzechRepublic.Name = "txtCzechRepublic";
            this.txtCzechRepublic.Style = "background-color: #C4BD97; color: White; font-family: 微軟正黑體; font-size: 8pt; font" +
    "-weight: bold; text-align: center; vertical-align: middle; ddo-char-set: 136";
            this.txtCzechRepublic.Text = "捷克";
            this.txtCzechRepublic.Top = 0.89F;
            this.txtCzechRepublic.Width = 0.7F;
            // 
            // label2
            // 
            this.label2.Height = 0.479F;
            this.label2.HyperLink = null;
            this.label2.Left = 4.856F;
            this.label2.Name = "label2";
            this.label2.Style = "background-color: #C4BD97; color: White; font-family: PMingLiU; font-size: 10pt; " +
    "font-weight: bold; text-align: center; vertical-align: middle; ddo-char-set: 0";
            this.label2.Text = "。";
            this.label2.Top = 0.89F;
            this.label2.Width = 0.135F;
            // 
            // label3
            // 
            this.label3.Height = 0.479F;
            this.label3.HyperLink = null;
            this.label3.Left = 4.023F;
            this.label3.Name = "label3";
            this.label3.Style = "background-color: #C4BD97; color: White; font-family: PMingLiU; font-size: 10pt; " +
    "font-weight: bold; text-align: center; vertical-align: middle; ddo-char-set: 0";
            this.label3.Text = "。";
            this.label3.Top = 0.89F;
            this.label3.Width = 0.1499999F;
            // 
            // label4
            // 
            this.label4.Height = 0.479F;
            this.label4.HyperLink = null;
            this.label4.Left = 3.2F;
            this.label4.Name = "label4";
            this.label4.Style = "background-color: #C4BD97; color: White; font-family: PMingLiU; font-size: 10pt; " +
    "font-weight: bold; text-align: center; vertical-align: middle; ddo-char-set: 0";
            this.label4.Text = "。";
            this.label4.Top = 0.89F;
            this.label4.Width = 0.1419999F;
            // 
            // label5
            // 
            this.label5.Height = 0.479F;
            this.label5.HyperLink = null;
            this.label5.Left = 7.358F;
            this.label5.Name = "label5";
            this.label5.Style = "background-color: #C4BD97; color: White; font-family: PMingLiU; font-size: 10pt; " +
    "font-weight: bold; text-align: center; vertical-align: middle; ddo-char-set: 0";
            this.label5.Text = "。";
            this.label5.Top = 0.89F;
            this.label5.Width = 0.135F;
            // 
            // label6
            // 
            this.label6.Height = 0.479F;
            this.label6.HyperLink = null;
            this.label6.Left = 8.188001F;
            this.label6.Name = "label6";
            this.label6.Style = "background-color: #C4BD97; color: White; font-family: PMingLiU; font-size: 10pt; " +
    "font-weight: bold; text-align: center; vertical-align: middle; ddo-char-set: 0";
            this.label6.Text = "。";
            this.label6.Top = 0.89F;
            this.label6.Width = 0.135F;
            // 
            // label10
            // 
            this.label10.Height = 0.479F;
            this.label10.HyperLink = null;
            this.label10.Left = 5.691F;
            this.label10.Name = "label10";
            this.label10.Style = "background-color: #C4BD97; color: White; font-family: PMingLiU; font-size: 10pt; " +
    "font-weight: bold; text-align: center; vertical-align: middle; ddo-char-set: 0";
            this.label10.Text = "。";
            this.label10.Top = 0.89F;
            this.label10.Width = 0.135F;
            // 
            // label12
            // 
            this.label12.Height = 0.479F;
            this.label12.HyperLink = null;
            this.label12.Left = 6.526F;
            this.label12.Name = "label12";
            this.label12.Style = "background-color: #C4BD97; color: White; font-family: PMingLiU; font-size: 10pt; " +
    "font-weight: bold; text-align: center; vertical-align: middle; ddo-char-set: 0";
            this.label12.Text = "。";
            this.label12.Top = 0.89F;
            this.label12.Width = 0.135F;
            // 
            // detail
            // 
            this.detail.ColumnSpacing = 0F;
            this.detail.Controls.AddRange(new DataDynamics.ActiveReports.ARControl[] {
            this.wCurDateTime,
            this.wCName,
            this.wRefNo,
            this.textBox1,
            this.textBox2,
            this.textBox4,
            this.textBox5,
            this.subRpt,
            this.wAgentCodeIn,
            this.wRemark,
            this.line1,
            this.line2,
            this.line3,
            this.line4,
            this.line5,
            this.line6,
            this.line7,
            this.line8,
            this.line9,
            this.line10,
            this.line11,
            this.line12,
            this.wPassDays,
            this.wPenaltyRate,
            this.wCurrCode});
            this.detail.Height = 0.4291667F;
            this.detail.KeepTogether = true;
            this.detail.Name = "detail";
            this.detail.Format += new System.EventHandler(this.detail_Format);
            // 
            // wCurDateTime
            // 
            this.wCurDateTime.DataField = "wCurDateTime";
            this.wCurDateTime.Height = 0.2F;
            this.wCurDateTime.Left = 0F;
            this.wCurDateTime.Name = "wCurDateTime";
            this.wCurDateTime.OutputFormat = "yy-MM-dd HH:mm";
            this.wCurDateTime.Padding = new DataDynamics.ActiveReports.PaddingEx(0, 0, 1, 0);
            this.wCurDateTime.Style = "font-family: PMingLiU; font-size: 9pt; text-align: right; vertical-align: middle;" +
    " ddo-char-set: 0";
            this.wCurDateTime.Text = "wCurDateTime";
            this.wCurDateTime.Top = 0F;
            this.wCurDateTime.Width = 1F;
            // 
            // wCName
            // 
            this.wCName.DataField = "wCageCName_TT";
            this.wCName.Height = 0.2F;
            this.wCName.Left = 1F;
            this.wCName.Name = "wCName";
            this.wCName.OutputFormat = "({0})";
            this.wCName.Style = "font-family: PMingLiU; font-size: 9pt; vertical-align: middle; ddo-char-set: 0";
            this.wCName.Text = "wCName";
            this.wCName.Top = 0F;
            this.wCName.Width = 0.3750001F;
            // 
            // wRefNo
            // 
            this.wRefNo.DataField = "wRefNo";
            this.wRefNo.Height = 0.2F;
            this.wRefNo.Left = 1.375F;
            this.wRefNo.Name = "wRefNo";
            this.wRefNo.OutputFormat = "";
            this.wRefNo.Style = "font-family: PMingLiU; font-size: 9pt; vertical-align: middle; ddo-char-set: 0";
            this.wRefNo.Text = "wRefNo";
            this.wRefNo.Top = 0F;
            this.wRefNo.Width = 0.7399999F;
            // 
            // textBox1
            // 
            this.textBox1.DataField = "wBorrower";
            this.textBox1.Height = 0.2F;
            this.textBox1.Left = 2.115F;
            this.textBox1.Name = "textBox1";
            this.textBox1.OutputFormat = "";
            this.textBox1.Style = "font-family: PMingLiU; font-size: 9pt; vertical-align: middle; ddo-char-set: 0";
            this.textBox1.Text = "wBorrower";
            this.textBox1.Top = 0F;
            this.textBox1.Width = 0.7040002F;
            // 
            // textBox2
            // 
            this.textBox2.DataField = "wDueDate";
            this.textBox2.Height = 0.2F;
            this.textBox2.Left = 2.819F;
            this.textBox2.Name = "textBox2";
            this.textBox2.OutputFormat = "yy-MM-dd";
            this.textBox2.Style = "font-family: PMingLiU; font-size: 9pt; vertical-align: middle; ddo-char-set: 0";
            this.textBox2.Text = "wDueDate";
            this.textBox2.Top = 0F;
            this.textBox2.Width = 0.6209998F;
            // 
            // textBox4
            // 
            this.textBox4.DataField = "wAmount";
            this.textBox4.Height = 0.2F;
            this.textBox4.Left = 4.827F;
            this.textBox4.Name = "textBox4";
            this.textBox4.OutputFormat = "#,##0.####";
            this.textBox4.Style = "font-family: PMingLiU; font-size: 9pt; text-align: right; vertical-align: middle;" +
    " ddo-char-set: 0";
            this.textBox4.Text = "wAmount";
            this.textBox4.Top = 0F;
            this.textBox4.Width = 0.6250005F;
            // 
            // textBox5
            // 
            this.textBox5.DataField = "wOutstanding";
            this.textBox5.Height = 0.2F;
            this.textBox5.Left = 5.452F;
            this.textBox5.Name = "textBox5";
            this.textBox5.OutputFormat = "#,##0.####";
            this.textBox5.Style = "font-family: PMingLiU; font-size: 9pt; text-align: right; vertical-align: middle;" +
    " ddo-char-set: 0";
            this.textBox5.Text = "wOutstanding";
            this.textBox5.Top = 0F;
            this.textBox5.Width = 0.8009996F;
            // 
            // subRpt
            // 
            this.subRpt.CloseBorder = false;
            this.subRpt.Height = 0.98F;
            this.subRpt.Left = 3.505F;
            this.subRpt.Name = "subRpt";
            this.subRpt.Report = null;
            this.subRpt.ReportName = "subReport1";
            this.subRpt.Top = 0.22F;
            this.subRpt.Width = 3.823F;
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
            // wRemark
            // 
            this.wRemark.DataField = "wRemark";
            this.wRemark.Height = 0.2F;
            this.wRemark.Left = 6.253F;
            this.wRemark.Name = "wRemark";
            this.wRemark.OutputFormat = "";
            this.wRemark.Padding = new DataDynamics.ActiveReports.PaddingEx(3, 0, 0, 0);
            this.wRemark.Style = "font-family: PMingLiU; font-size: 9pt; vertical-align: middle; ddo-char-set: 0";
            this.wRemark.Text = "wRemark";
            this.wRemark.Top = 0F;
            this.wRemark.Width = 2.770001F;
            // 
            // line1
            // 
            this.line1.Height = 0F;
            this.line1.Left = 0.042F;
            this.line1.LineColor = System.Drawing.Color.White;
            this.line1.LineWeight = 1F;
            this.line1.Name = "line1";
            this.line1.Top = 0F;
            this.line1.Width = 8.846F;
            this.line1.X1 = 0.042F;
            this.line1.X2 = 8.888F;
            this.line1.Y1 = 0F;
            this.line1.Y2 = 0F;
            // 
            // line2
            // 
            this.line2.AnchorBottom = true;
            this.line2.Height = 0.2F;
            this.line2.Left = 0F;
            this.line2.LineColor = System.Drawing.Color.White;
            this.line2.LineWeight = 1F;
            this.line2.Name = "line2";
            this.line2.Top = 0F;
            this.line2.Width = 0F;
            this.line2.X1 = 0F;
            this.line2.X2 = 0F;
            this.line2.Y1 = 0F;
            this.line2.Y2 = 0.2F;
            // 
            // line3
            // 
            this.line3.AnchorBottom = true;
            this.line3.Height = 0.2F;
            this.line3.Left = 1F;
            this.line3.LineColor = System.Drawing.Color.White;
            this.line3.LineWeight = 1F;
            this.line3.Name = "line3";
            this.line3.Top = 0F;
            this.line3.Width = 0F;
            this.line3.X1 = 1F;
            this.line3.X2 = 1F;
            this.line3.Y1 = 0F;
            this.line3.Y2 = 0.2F;
            // 
            // line4
            // 
            this.line4.AnchorBottom = true;
            this.line4.Height = 0.2F;
            this.line4.Left = 1.375F;
            this.line4.LineColor = System.Drawing.Color.White;
            this.line4.LineWeight = 1F;
            this.line4.Name = "line4";
            this.line4.Top = 0F;
            this.line4.Width = 0F;
            this.line4.X1 = 1.375F;
            this.line4.X2 = 1.375F;
            this.line4.Y1 = 0F;
            this.line4.Y2 = 0.2F;
            // 
            // line5
            // 
            this.line5.AnchorBottom = true;
            this.line5.Height = 0.2F;
            this.line5.Left = 2.115F;
            this.line5.LineColor = System.Drawing.Color.White;
            this.line5.LineWeight = 1F;
            this.line5.Name = "line5";
            this.line5.Top = 0F;
            this.line5.Width = 0F;
            this.line5.X1 = 2.115F;
            this.line5.X2 = 2.115F;
            this.line5.Y1 = 0F;
            this.line5.Y2 = 0.2F;
            // 
            // line6
            // 
            this.line6.AnchorBottom = true;
            this.line6.Height = 0.2F;
            this.line6.Left = 3.175F;
            this.line6.LineColor = System.Drawing.Color.White;
            this.line6.LineWeight = 1F;
            this.line6.Name = "line6";
            this.line6.Top = 0F;
            this.line6.Visible = false;
            this.line6.Width = 0F;
            this.line6.X1 = 3.175F;
            this.line6.X2 = 3.175F;
            this.line6.Y1 = 0F;
            this.line6.Y2 = 0.2F;
            // 
            // line7
            // 
            this.line7.AnchorBottom = true;
            this.line7.Height = 0.2F;
            this.line7.Left = 4.013F;
            this.line7.LineColor = System.Drawing.Color.White;
            this.line7.LineWeight = 1F;
            this.line7.Name = "line7";
            this.line7.Top = 0F;
            this.line7.Width = 0F;
            this.line7.X1 = 4.013F;
            this.line7.X2 = 4.013F;
            this.line7.Y1 = 0F;
            this.line7.Y2 = 0.2F;
            // 
            // line8
            // 
            this.line8.AnchorBottom = true;
            this.line8.Height = 0.2F;
            this.line8.Left = 4.155998F;
            this.line8.LineColor = System.Drawing.Color.White;
            this.line8.LineWeight = 1F;
            this.line8.Name = "line8";
            this.line8.Top = 0F;
            this.line8.Width = 0F;
            this.line8.X1 = 4.155998F;
            this.line8.X2 = 4.155998F;
            this.line8.Y1 = 0F;
            this.line8.Y2 = 0.2F;
            // 
            // line9
            // 
            this.line9.AnchorBottom = true;
            this.line9.Height = 0.2F;
            this.line9.Left = 4.022999F;
            this.line9.LineColor = System.Drawing.Color.White;
            this.line9.LineWeight = 1F;
            this.line9.Name = "line9";
            this.line9.Top = 0F;
            this.line9.Width = 0F;
            this.line9.X1 = 4.022999F;
            this.line9.X2 = 4.022999F;
            this.line9.Y1 = 0F;
            this.line9.Y2 = 0.2F;
            // 
            // line10
            // 
            this.line10.AnchorBottom = true;
            this.line10.Height = 0.2F;
            this.line10.Left = 4.065F;
            this.line10.LineColor = System.Drawing.Color.White;
            this.line10.LineWeight = 1F;
            this.line10.Name = "line10";
            this.line10.Top = 0F;
            this.line10.Width = 0F;
            this.line10.X1 = 4.065F;
            this.line10.X2 = 4.065F;
            this.line10.Y1 = 0F;
            this.line10.Y2 = 0.2F;
            // 
            // line11
            // 
            this.line11.AnchorBottom = true;
            this.line11.Height = 0.2F;
            this.line11.Left = 6.470999F;
            this.line11.LineColor = System.Drawing.Color.White;
            this.line11.LineWeight = 1F;
            this.line11.Name = "line11";
            this.line11.Top = 0F;
            this.line11.Visible = false;
            this.line11.Width = 0F;
            this.line11.X1 = 6.470999F;
            this.line11.X2 = 6.470999F;
            this.line11.Y1 = 0F;
            this.line11.Y2 = 0.2F;
            // 
            // line12
            // 
            this.line12.AnchorBottom = true;
            this.line12.Height = 0.2F;
            this.line12.Left = 9.605F;
            this.line12.LineColor = System.Drawing.Color.White;
            this.line12.LineWeight = 1F;
            this.line12.Name = "line12";
            this.line12.Top = 0.02F;
            this.line12.Width = 0F;
            this.line12.X1 = 9.605F;
            this.line12.X2 = 9.605F;
            this.line12.Y1 = 0.02F;
            this.line12.Y2 = 0.22F;
            // 
            // wPassDays
            // 
            this.wPassDays.DataField = "wPassDays";
            this.wPassDays.Height = 0.2F;
            this.wPassDays.Left = 3.44F;
            this.wPassDays.Name = "wPassDays";
            this.wPassDays.OutputFormat = "";
            this.wPassDays.Style = "font-family: PMingLiU; font-size: 9pt; text-align: center; vertical-align: middle" +
    "; ddo-char-set: 0";
            this.wPassDays.Text = "wPassDays";
            this.wPassDays.Top = 0F;
            this.wPassDays.Width = 0.7840004F;
            // 
            // wPenaltyRate
            // 
            this.wPenaltyRate.DataField = "wPenaltyRate";
            this.wPenaltyRate.Height = 0.2F;
            this.wPenaltyRate.Left = 2.929F;
            this.wPenaltyRate.Name = "wPenaltyRate";
            this.wPenaltyRate.OutputFormat = "#.##";
            this.wPenaltyRate.Style = "vertical-align: middle";
            this.wPenaltyRate.Text = "wPenaltyRate";
            this.wPenaltyRate.Top = 0.22F;
            this.wPenaltyRate.Visible = false;
            this.wPenaltyRate.Width = 0.5110004F;
            // 
            // wCurrCode
            // 
            this.wCurrCode.DataField = "wCurrCode_LANG";
            this.wCurrCode.Height = 0.2F;
            this.wCurrCode.Left = 4.224F;
            this.wCurrCode.Name = "wCurrCode";
            this.wCurrCode.OutputFormat = "";
            this.wCurrCode.Style = "font-family: PMingLiU; font-size: 9pt; text-align: center; vertical-align: middle" +
    "; ddo-char-set: 0";
            this.wCurrCode.Text = "wCurrCode";
            this.wCurrCode.Top = 0F;
            this.wCurrCode.Width = 0.6030002F;
            // 
            // pageFooter
            // 
            this.pageFooter.Height = 0F;
            this.pageFooter.Name = "pageFooter";
            // 
            // groupHeader1
            // 
            this.groupHeader1.Controls.AddRange(new DataDynamics.ActiveReports.ARControl[] {
            this.txtAccount,
            this.textBox6});
            this.groupHeader1.DataField = "wAgentCode";
            this.groupHeader1.Height = 0.2F;
            this.groupHeader1.Name = "groupHeader1";
            // 
            // txtAccount
            // 
            this.txtAccount.Height = 0.2F;
            this.txtAccount.HyperLink = null;
            this.txtAccount.Left = 0F;
            this.txtAccount.Name = "txtAccount";
            this.txtAccount.Style = "background-color: White; font-family: PMingLiU; text-align: left";
            this.txtAccount.Text = "戶口:";
            this.txtAccount.Top = -5.960464E-08F;
            this.txtAccount.Width = 0.615F;
            // 
            // textBox6
            // 
            this.textBox6.DataField = "wAgentCode";
            this.textBox6.Height = 0.2F;
            this.textBox6.Left = 0.647F;
            this.textBox6.Name = "textBox6";
            this.textBox6.Style = "background-color: White; font-family: PMingLiU";
            this.textBox6.Text = "CodeAndName";
            this.textBox6.Top = 0F;
            this.textBox6.Width = 3.577F;
            // 
            // wTranGroup
            // 
            this.wTranGroup.DataField = "wTranGroup";
            this.wTranGroup.Height = 0.2F;
            this.wTranGroup.Left = 1F;
            this.wTranGroup.Name = "wTranGroup";
            this.wTranGroup.OutputFormat = "";
            this.wTranGroup.Style = "background-color: White; font-family: PMingLiU";
            this.wTranGroup.Text = "wTranGroup";
            this.wTranGroup.Top = 0F;
            this.wTranGroup.Width = 7.429001F;
            // 
            // groupFooter1
            // 
            this.groupFooter1.CanGrow = false;
            this.groupFooter1.Controls.AddRange(new DataDynamics.ActiveReports.ARControl[] {
            this.label19,
            this.wAgentSum,
            this.textBox10,
            this.textBox8});
            this.groupFooter1.Height = 0.44F;
            this.groupFooter1.Name = "groupFooter1";
            this.groupFooter1.Format += new System.EventHandler(this.groupFooter1_Format);
            // 
            // label19
            // 
            this.label19.Border.TopColor = System.Drawing.Color.LightGray;
            this.label19.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label19.Height = 0.44F;
            this.label19.HyperLink = null;
            this.label19.Left = 3.18F;
            this.label19.Name = "label19";
            this.label19.Style = "background-color: #EEECE1; font-family: PMingLiU; font-size: 9pt; font-weight: bo" +
    "ld; text-align: right";
            this.label19.Text = "";
            this.label19.Top = 0F;
            this.label19.Width = 5.708001F;
            // 
            // wAgentSum
            // 
            this.wAgentSum.Border.TopColor = System.Drawing.Color.LightGray;
            this.wAgentSum.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.wAgentSum.DataField = "wAgentCode";
            this.wAgentSum.Height = 0.44F;
            this.wAgentSum.HyperLink = null;
            this.wAgentSum.Left = 2.455F;
            this.wAgentSum.Name = "wAgentSum";
            this.wAgentSum.Style = "background-color: #EEECE1; font-family: PMingLiU; font-size: 9pt; font-weight: bo" +
    "ld; text-align: right";
            this.wAgentSum.Text = "總額:";
            this.wAgentSum.Top = 0F;
            this.wAgentSum.Width = 1.978001F;
            // 
            // textBox10
            // 
            this.textBox10.Border.TopColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.textBox10.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox10.DataField = "wOutstanding";
            this.textBox10.Height = 0.44F;
            this.textBox10.Left = 5.452F;
            this.textBox10.Name = "textBox10";
            this.textBox10.OutputFormat = "#,##0.####";
            this.textBox10.Style = "background-color: #EEECE1; font-family: PMingLiU; font-size: 9pt; font-weight: bo" +
    "ld; text-align: right";
            this.textBox10.SummaryGroup = "groupHeader1";
            this.textBox10.SummaryRunning = DataDynamics.ActiveReports.SummaryRunning.Group;
            this.textBox10.SummaryType = DataDynamics.ActiveReports.SummaryType.SubTotal;
            this.textBox10.Text = "wOutstanding";
            this.textBox10.Top = 0F;
            this.textBox10.Width = 0.8009996F;
            // 
            // textBox8
            // 
            this.textBox8.Border.TopColor = System.Drawing.Color.LightGray;
            this.textBox8.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox8.DataField = "wAmount";
            this.textBox8.Height = 0.44F;
            this.textBox8.Left = 4.433F;
            this.textBox8.Name = "textBox8";
            this.textBox8.OutputFormat = "#,##0.####";
            this.textBox8.Style = "background-color: #EEECE1; font-family: PMingLiU; font-size: 9pt; font-weight: bo" +
    "ld; text-align: right";
            this.textBox8.SummaryGroup = "groupHeader1";
            this.textBox8.SummaryRunning = DataDynamics.ActiveReports.SummaryRunning.Group;
            this.textBox8.SummaryType = DataDynamics.ActiveReports.SummaryType.SubTotal;
            this.textBox8.Text = "wAmount";
            this.textBox8.Top = 0F;
            this.textBox8.Width = 1.019001F;
            // 
            // wTranTypeInSum
            // 
            this.wTranTypeInSum.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.ExtraThickSolid;
            this.wTranTypeInSum.DataField = "wTranType";
            this.wTranTypeInSum.Height = 0.21F;
            this.wTranTypeInSum.HyperLink = null;
            this.wTranTypeInSum.Left = 2.455F;
            this.wTranTypeInSum.Name = "wTranTypeInSum";
            this.wTranTypeInSum.Style = "background-color: #EEECE1; font-family: PMingLiU; font-size: 9pt; font-weight: bo" +
    "ld; text-align: right";
            this.wTranTypeInSum.Text = "@pTranType";
            this.wTranTypeInSum.Top = 0F;
            this.wTranTypeInSum.Width = 1.978001F;
            // 
            // groupHeader2
            // 
            this.groupHeader2.Controls.AddRange(new DataDynamics.ActiveReports.ARControl[] {
            this.wTranGroup});
            this.groupHeader2.DataField = "wTranGroup";
            this.groupHeader2.Height = 0.2083333F;
            this.groupHeader2.Name = "groupHeader2";
            this.groupHeader2.Format += new System.EventHandler(this.groupHeader2_Format);
            // 
            // groupFooter2
            // 
            this.groupFooter2.Controls.AddRange(new DataDynamics.ActiveReports.ARControl[] {
            this.label17,
            this.wTranTypeInSum,
            this.textBox9,
            this.textBox7});
            this.groupFooter2.Height = 0.21F;
            this.groupFooter2.Name = "groupFooter2";
            this.groupFooter2.Format += new System.EventHandler(this.groupFooter2_Format);
            // 
            // label17
            // 
            this.label17.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.ExtraThickSolid;
            this.label17.Height = 0.21F;
            this.label17.HyperLink = null;
            this.label17.Left = 3.18F;
            this.label17.Name = "label17";
            this.label17.Style = "background-color: #EEECE1; font-family: PMingLiU; font-size: 9pt; font-weight: bo" +
    "ld; text-align: right";
            this.label17.Text = "";
            this.label17.Top = 0F;
            this.label17.Width = 5.708001F;
            // 
            // textBox9
            // 
            this.textBox9.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.ExtraThickSolid;
            this.textBox9.DataField = "wOutstanding";
            this.textBox9.Height = 0.21F;
            this.textBox9.Left = 5.452F;
            this.textBox9.Name = "textBox9";
            this.textBox9.OutputFormat = "#,##0.####";
            this.textBox9.Style = "background-color: #EEECE1; font-family: PMingLiU; font-size: 9pt; font-weight: bo" +
    "ld; text-align: right";
            this.textBox9.SummaryGroup = "groupHeader2";
            this.textBox9.SummaryRunning = DataDynamics.ActiveReports.SummaryRunning.Group;
            this.textBox9.SummaryType = DataDynamics.ActiveReports.SummaryType.SubTotal;
            this.textBox9.Text = "wOutstanding";
            this.textBox9.Top = 0F;
            this.textBox9.Width = 0.8009996F;
            // 
            // textBox7
            // 
            this.textBox7.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.ExtraThickSolid;
            this.textBox7.DataField = "wAmount";
            this.textBox7.Height = 0.21F;
            this.textBox7.Left = 4.433F;
            this.textBox7.Name = "textBox7";
            this.textBox7.OutputFormat = "#,##0.####";
            this.textBox7.Style = "background-color: #EEECE1; font-family: PMingLiU; font-size: 9pt; font-weight: bo" +
    "ld; text-align: right";
            this.textBox7.SummaryGroup = "groupHeader2";
            this.textBox7.SummaryRunning = DataDynamics.ActiveReports.SummaryRunning.Group;
            this.textBox7.SummaryType = DataDynamics.ActiveReports.SummaryType.SubTotal;
            this.textBox7.Text = "wAmount";
            this.textBox7.Top = 0F;
            this.textBox7.Width = 1.019001F;
            // 
            // subReportSummary
            // 
            this.subReportSummary.CloseBorder = false;
            this.subReportSummary.Height = 0.645F;
            this.subReportSummary.Left = 3.44F;
            this.subReportSummary.Name = "subReportSummary";
            this.subReportSummary.Report = null;
            this.subReportSummary.ReportName = "subReportSummary";
            this.subReportSummary.Top = 0.151F;
            this.subReportSummary.Width = 3.156F;
            // 
            // reportHeader1
            // 
            this.reportHeader1.Height = 0F;
            this.reportHeader1.Name = "reportHeader1";
            // 
            // reportFooter1
            // 
            this.reportFooter1.Controls.AddRange(new DataDynamics.ActiveReports.ARControl[] {
            this.subReportSummary});
            this.reportFooter1.Height = 0.978F;
            this.reportFooter1.KeepTogether = true;
            this.reportFooter1.Name = "reportFooter1";
            this.reportFooter1.Format += new System.EventHandler(this.reportFooter1_Format);
            // 
            // AtRptMarker
            // 
            this.PageSettings.PaperHeight = 11F;
            this.PageSettings.PaperWidth = 8.5F;
            this.PrintWidth = 9.045F;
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
            "l; font-size: 10pt; color: Black", "Normal"));
            this.StyleSheet.Add(new DDCssLib.StyleSheetRule("font-size: 16pt; font-weight: bold", "Heading1", "Normal"));
            this.StyleSheet.Add(new DDCssLib.StyleSheetRule("font-family: Times New Roman; font-size: 14pt; font-weight: bold; font-style: ita" +
            "lic", "Heading2", "Normal"));
            this.StyleSheet.Add(new DDCssLib.StyleSheetRule("font-size: 13pt; font-weight: bold", "Heading3", "Normal"));
            this.ReportStart += new System.EventHandler(this.AtRptMarker_ReportStart);
            ((System.ComponentModel.ISupportInitialize)(this.txtCutOffDate)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtAgentCodeIns)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtCompany)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.reportInfo1)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.reportInfo2)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.pSettleDate)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.pAgentCodeIns)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbpComp)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbpShowAll)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtDate)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtRefNo)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label9)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtBorrower)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtDueDate)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtMarkerAmount)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtOutstanding)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtPrintDate)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtPage)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtRemark)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtPassedDay)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtUse10KBased)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtLineGrp)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox3)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox11)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtLevel)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox12)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtLocation)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox13)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtCurrCode)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox14)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtPrintedSite)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtPrtDateTime)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.lblPrintedSite)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.lblCurrency)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.picture1)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtMacau)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtPhilippines)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtAustralia)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtKorea)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label8)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label7)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label11)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox18)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox19)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox20)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox16)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox21)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox22)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox23)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbTick1)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label1)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtUnitedStates)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtItaly)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtCambodia)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtMalaysia)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtVietnam)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtSingapore)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtCzechRepublic)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label2)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label3)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label4)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label5)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label6)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label10)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label12)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wCurDateTime)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wCName)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wRefNo)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox1)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox2)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox4)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox5)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wAgentCodeIn)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wRemark)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wPassDays)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wPenaltyRate)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wCurrCode)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtAccount)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox6)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wTranGroup)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label19)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wAgentSum)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox10)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox8)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wTranTypeInSum)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label17)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox9)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox7)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this)).EndInit();

        }
        #endregion

        private DataDynamics.ActiveReports.GroupHeader groupHeader1;
        private DataDynamics.ActiveReports.GroupFooter groupFooter1;
        private DataDynamics.ActiveReports.Label txtDate;
        private DataDynamics.ActiveReports.Label txtRefNo;
        private DataDynamics.ActiveReports.Label label9;
        private DataDynamics.ActiveReports.Label txtBorrower;
        private DataDynamics.ActiveReports.Label txtDueDate;
        private DataDynamics.ActiveReports.Label txtMarkerAmount;
        private DataDynamics.ActiveReports.Label txtOutstanding;
        private DataDynamics.ActiveReports.Label txtAccount;
        private DataDynamics.ActiveReports.TextBox wCurDateTime;
        private DataDynamics.ActiveReports.TextBox wTranGroup;
        private DataDynamics.ActiveReports.TextBox wCName;
        private DataDynamics.ActiveReports.TextBox wRefNo;
        private DataDynamics.ActiveReports.TextBox textBox1;
        private DataDynamics.ActiveReports.TextBox textBox2;
        private DataDynamics.ActiveReports.TextBox textBox4;
        private DataDynamics.ActiveReports.TextBox textBox5;
        private DataDynamics.ActiveReports.Label wTranTypeInSum;
        private DataDynamics.ActiveReports.Label wAgentSum;
        private DataDynamics.ActiveReports.TextBox textBox8;
        private DataDynamics.ActiveReports.GroupHeader groupHeader2;
        private DataDynamics.ActiveReports.GroupFooter groupFooter2;
        private DataDynamics.ActiveReports.TextBox textBox7;
        private DataDynamics.ActiveReports.Label label17;
        private DataDynamics.ActiveReports.Label label19;
        private DataDynamics.ActiveReports.Label wAgentCodeIn;
        private DataDynamics.ActiveReports.SubReport subReportSummary;
        private DataDynamics.ActiveReports.ReportHeader reportHeader1;
        private DataDynamics.ActiveReports.ReportFooter reportFooter1;
        private DataDynamics.ActiveReports.TextBox textBox9;
        private DataDynamics.ActiveReports.TextBox textBox10;
        private DataDynamics.ActiveReports.Label txtRemark;
        private DataDynamics.ActiveReports.TextBox wRemark;
        private DataDynamics.ActiveReports.Line line1;
        private DataDynamics.ActiveReports.Line line2;
        private DataDynamics.ActiveReports.Line line3;
        private DataDynamics.ActiveReports.Line line4;
        private DataDynamics.ActiveReports.Line line5;
        private DataDynamics.ActiveReports.Line line6;
        private DataDynamics.ActiveReports.Line line7;
        private DataDynamics.ActiveReports.Line line8;
        private DataDynamics.ActiveReports.Line line9;
        private DataDynamics.ActiveReports.Line line10;
        private DataDynamics.ActiveReports.Line line11;
        private DataDynamics.ActiveReports.Line line12;
        private DataDynamics.ActiveReports.Label txtPassedDay;
        private DataDynamics.ActiveReports.TextBox wPassDays;
        private DataDynamics.ActiveReports.TextBox wPenaltyRate;
        private DataDynamics.ActiveReports.TextBox textBox6;
        private DataDynamics.ActiveReports.SubReport subRpt;
        private DataDynamics.ActiveReports.TextBox wCurrCode;
        private DataDynamics.ActiveReports.Label lblCurrency;
        private DataDynamics.ActiveReports.Label txtCutOffDate;
        private DataDynamics.ActiveReports.Label txtAgentCodeIns;
        private DataDynamics.ActiveReports.Label txtCompany;
        private DataDynamics.ActiveReports.ReportInfo reportInfo1;
        private DataDynamics.ActiveReports.ReportInfo reportInfo2;
        private DataDynamics.ActiveReports.TextBox pSettleDate;
        private DataDynamics.ActiveReports.TextBox pAgentCodeIns;
        private DataDynamics.ActiveReports.TextBox tbpComp;
        private DataDynamics.ActiveReports.TextBox tbpShowAll;
        private DataDynamics.ActiveReports.Label txtPrintDate;
        private DataDynamics.ActiveReports.Label txtPage;
        private DataDynamics.ActiveReports.Label txtUse10KBased;
        private DataDynamics.ActiveReports.Label txtLineGrp;
        private DataDynamics.ActiveReports.TextBox textBox3;
        private DataDynamics.ActiveReports.TextBox textBox11;
        private DataDynamics.ActiveReports.Label txtLevel;
        private DataDynamics.ActiveReports.TextBox textBox12;
        private DataDynamics.ActiveReports.Label txtLocation;
        private DataDynamics.ActiveReports.TextBox textBox13;
        private DataDynamics.ActiveReports.Label txtCurrCode;
        private DataDynamics.ActiveReports.TextBox textBox14;
        private DataDynamics.ActiveReports.TextBox txtPrintedSite;
        private DataDynamics.ActiveReports.TextBox txtPrtDateTime;
        private DataDynamics.ActiveReports.Label lblPrintedSite;
        private DataDynamics.ActiveReports.Picture picture1;
        private DataDynamics.ActiveReports.Label txtPhilippines;
        private DataDynamics.ActiveReports.Label txtAustralia;
        private DataDynamics.ActiveReports.Label txtKorea;
        private DataDynamics.ActiveReports.Label label8;
        private DataDynamics.ActiveReports.Label label7;
        private DataDynamics.ActiveReports.Label label11;
        private DataDynamics.ActiveReports.TextBox textBox18;
        private DataDynamics.ActiveReports.TextBox textBox19;
        private DataDynamics.ActiveReports.TextBox textBox20;
        private DataDynamics.ActiveReports.TextBox textBox16;
        private DataDynamics.ActiveReports.TextBox textBox21;
        private DataDynamics.ActiveReports.TextBox textBox22;
        private DataDynamics.ActiveReports.TextBox textBox23;
        private DataDynamics.ActiveReports.TextBox tbTick1;
        private DataDynamics.ActiveReports.TextBox label1;
        private DataDynamics.ActiveReports.Label txtMacau;
        private DataDynamics.ActiveReports.Label txtUnitedStates;
        private DataDynamics.ActiveReports.Label txtItaly;
        private DataDynamics.ActiveReports.Label txtCambodia;
        private DataDynamics.ActiveReports.Label txtMalaysia;
        private DataDynamics.ActiveReports.Label txtVietnam;
        private DataDynamics.ActiveReports.Label txtSingapore;
        private DataDynamics.ActiveReports.Label txtCzechRepublic;
        private DataDynamics.ActiveReports.Label label2;
        private DataDynamics.ActiveReports.Label label3;
        private DataDynamics.ActiveReports.Label label4;
        private DataDynamics.ActiveReports.Label label5;
        private DataDynamics.ActiveReports.Label label6;
        private DataDynamics.ActiveReports.Label label10;
        private DataDynamics.ActiveReports.Label label12;
    }
}
