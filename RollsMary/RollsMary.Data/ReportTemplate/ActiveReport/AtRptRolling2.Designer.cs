using RollsMary.Share.Global.Constants;
namespace RollsMary.Data.ReportTemplate.ActiveReport
{
    /// <summary>
    /// Summary description for AtRptRolling2.
    /// </summary>
    partial class AtRptRolling2
    {
        private DataDynamics.ActiveReports.PageHeader pageHeader;
        private DataDynamics.ActiveReports.Detail detail;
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
            this.lblTitle = new DataDynamics.ActiveReports.Label();
            this.tbDate = new DataDynamics.ActiveReports.TextBox();
            this.tbCompany = new DataDynamics.ActiveReports.TextBox();
            this.pDate = new DataDynamics.ActiveReports.TextBox();
            this.pCompanies = new DataDynamics.ActiveReports.TextBox();
            this.lblPrintDate = new DataDynamics.ActiveReports.Label();
            this.lblPage = new DataDynamics.ActiveReports.Label();
            this.reportInfo2 = new DataDynamics.ActiveReports.ReportInfo();
            this.reportInfo1 = new DataDynamics.ActiveReports.ReportInfo();
            this.lblDate = new DataDynamics.ActiveReports.Label();
            this.tbAgent = new DataDynamics.ActiveReports.TextBox();
            this.pAgent = new DataDynamics.ActiveReports.TextBox();
            this.lblCapital = new DataDynamics.ActiveReports.Label();
            this.lblCIOU = new DataDynamics.ActiveReports.Label();
            this.lblIOU = new DataDynamics.ActiveReports.Label();
            this.lblTotal = new DataDynamics.ActiveReports.Label();
            this.lblCash = new DataDynamics.ActiveReports.Label();
            this.lblRemark = new DataDynamics.ActiveReports.Label();
            this.lblCardCode = new DataDynamics.ActiveReports.Label();
            this.line81 = new DataDynamics.ActiveReports.Line();
            this.crossSectionLine1 = new DataDynamics.ActiveReports.CrossSectionLine();
            this.txtPrtDateTime = new DataDynamics.ActiveReports.TextBox();
            this.txtPrintedSite = new DataDynamics.ActiveReports.TextBox();
            this.lblPrintedSite = new DataDynamics.ActiveReports.Label();
            this.tbTypeGrp = new DataDynamics.ActiveReports.TextBox();
            this.textBox13 = new DataDynamics.ActiveReports.TextBox();
            this.lblChipCode = new DataDynamics.ActiveReports.Label();
            this.textBox14 = new DataDynamics.ActiveReports.TextBox();
            this.lblCurrCode = new DataDynamics.ActiveReports.Label();
            this.textBox15 = new DataDynamics.ActiveReports.TextBox();
            this.tbChipType = new DataDynamics.ActiveReports.TextBox();
            this.textBox17 = new DataDynamics.ActiveReports.TextBox();
            this.tbPlayType = new DataDynamics.ActiveReports.TextBox();
            this.textBox19 = new DataDynamics.ActiveReports.TextBox();
            this.lblMIOU = new DataDynamics.ActiveReports.Label();
            this.lblShowType = new DataDynamics.ActiveReports.Label();
            this.detail = new DataDynamics.ActiveReports.Detail();
            this.wSumRoll = new DataDynamics.ActiveReports.TextBox();
            this.textBox4 = new DataDynamics.ActiveReports.TextBox();
            this.textBox5 = new DataDynamics.ActiveReports.TextBox();
            this.textBox6 = new DataDynamics.ActiveReports.TextBox();
            this.textBox10 = new DataDynamics.ActiveReports.TextBox();
            this.line37 = new DataDynamics.ActiveReports.Line();
            this.textBox12 = new DataDynamics.ActiveReports.TextBox();
            this.wSetType = new DataDynamics.ActiveReports.TextBox();
            this.line18 = new DataDynamics.ActiveReports.Line();
            this.line19 = new DataDynamics.ActiveReports.Line();
            this.line20 = new DataDynamics.ActiveReports.Line();
            this.line22 = new DataDynamics.ActiveReports.Line();
            this.line23 = new DataDynamics.ActiveReports.Line();
            this.line24 = new DataDynamics.ActiveReports.Line();
            this.line25 = new DataDynamics.ActiveReports.Line();
            this.line26 = new DataDynamics.ActiveReports.Line();
            this.line84 = new DataDynamics.ActiveReports.Line();
            this.textBox1 = new DataDynamics.ActiveReports.TextBox();
            this.line28 = new DataDynamics.ActiveReports.Line();
            this.wRemark = new DataDynamics.ActiveReports.TextBox();
            this.wShowType = new DataDynamics.ActiveReports.TextBox();
            this.line41 = new DataDynamics.ActiveReports.Line();
            this.wDate = new DataDynamics.ActiveReports.TextBox();
            this.pageFooter = new DataDynamics.ActiveReports.PageFooter();
            this.groupHeader1 = new DataDynamics.ActiveReports.GroupHeader();
            this.wCardCode = new DataDynamics.ActiveReports.TextBox();
            this.line72 = new DataDynamics.ActiveReports.Line();
            this.line73 = new DataDynamics.ActiveReports.Line();
            this.line74 = new DataDynamics.ActiveReports.Line();
            this.line75 = new DataDynamics.ActiveReports.Line();
            this.line76 = new DataDynamics.ActiveReports.Line();
            this.line77 = new DataDynamics.ActiveReports.Line();
            this.line78 = new DataDynamics.ActiveReports.Line();
            this.line82 = new DataDynamics.ActiveReports.Line();
            this.groupFooter1 = new DataDynamics.ActiveReports.GroupFooter();
            this.wSumAgentCashRollC = new DataDynamics.ActiveReports.TextBox();
            this.wSumAgentIOURoll = new DataDynamics.ActiveReports.TextBox();
            this.wSumAgentCIOURoll = new DataDynamics.ActiveReports.TextBox();
            this.line8 = new DataDynamics.ActiveReports.Line();
            this.wSumAgentCashRollS = new DataDynamics.ActiveReports.TextBox();
            this.lblSubTotal_Agent = new DataDynamics.ActiveReports.Label();
            this.pSumAgent = new DataDynamics.ActiveReports.TextBox();
            this.line42 = new DataDynamics.ActiveReports.Line();
            this.line43 = new DataDynamics.ActiveReports.Line();
            this.line44 = new DataDynamics.ActiveReports.Line();
            this.line45 = new DataDynamics.ActiveReports.Line();
            this.line46 = new DataDynamics.ActiveReports.Line();
            this.line47 = new DataDynamics.ActiveReports.Line();
            this.line87 = new DataDynamics.ActiveReports.Line();
            this.line5 = new DataDynamics.ActiveReports.Line();
            this.textBox16 = new DataDynamics.ActiveReports.TextBox();
            this.line17 = new DataDynamics.ActiveReports.Line();
            this.line39 = new DataDynamics.ActiveReports.Line();
            this.groupHeader2 = new DataDynamics.ActiveReports.GroupHeader();
            this.line4 = new DataDynamics.ActiveReports.Line();
            this.line21 = new DataDynamics.ActiveReports.Line();
            this.line79 = new DataDynamics.ActiveReports.Line();
            this.line2 = new DataDynamics.ActiveReports.Line();
            this.line6 = new DataDynamics.ActiveReports.Line();
            this.line9 = new DataDynamics.ActiveReports.Line();
            this.line10 = new DataDynamics.ActiveReports.Line();
            this.line11 = new DataDynamics.ActiveReports.Line();
            this.line12 = new DataDynamics.ActiveReports.Line();
            this.line13 = new DataDynamics.ActiveReports.Line();
            this.line14 = new DataDynamics.ActiveReports.Line();
            this.line83 = new DataDynamics.ActiveReports.Line();
            this.groupFooter2 = new DataDynamics.ActiveReports.GroupFooter();
            this.wSumCardCashRollC = new DataDynamics.ActiveReports.TextBox();
            this.wSumCardCIOURoll = new DataDynamics.ActiveReports.TextBox();
            this.wSumCardIOURoll = new DataDynamics.ActiveReports.TextBox();
            this.wSumCardCashRollS = new DataDynamics.ActiveReports.TextBox();
            this.lblSubTotal_Card = new DataDynamics.ActiveReports.Label();
            this.line7 = new DataDynamics.ActiveReports.Line();
            this.pSumCard = new DataDynamics.ActiveReports.TextBox();
            this.line29 = new DataDynamics.ActiveReports.Line();
            this.line31 = new DataDynamics.ActiveReports.Line();
            this.line32 = new DataDynamics.ActiveReports.Line();
            this.line33 = new DataDynamics.ActiveReports.Line();
            this.line34 = new DataDynamics.ActiveReports.Line();
            this.line36 = new DataDynamics.ActiveReports.Line();
            this.line38 = new DataDynamics.ActiveReports.Line();
            this.line86 = new DataDynamics.ActiveReports.Line();
            this.textBox2 = new DataDynamics.ActiveReports.TextBox();
            this.textBox11 = new DataDynamics.ActiveReports.TextBox();
            this.line16 = new DataDynamics.ActiveReports.Line();
            this.line35 = new DataDynamics.ActiveReports.Line();
            this.reportHeader1 = new DataDynamics.ActiveReports.ReportHeader();
            this.reportFooter1 = new DataDynamics.ActiveReports.ReportFooter();
            this.wSumTotalCIOURoll = new DataDynamics.ActiveReports.TextBox();
            this.textBox18 = new DataDynamics.ActiveReports.TextBox();
            this.wSumTotalIOURoll = new DataDynamics.ActiveReports.TextBox();
            this.wSumTotalCashRollC = new DataDynamics.ActiveReports.TextBox();
            this.wSumTotalCashRollS = new DataDynamics.ActiveReports.TextBox();
            this.lblGrandTotal = new DataDynamics.ActiveReports.Label();
            this.pSumTotal = new DataDynamics.ActiveReports.TextBox();
            this.line50 = new DataDynamics.ActiveReports.Line();
            this.line51 = new DataDynamics.ActiveReports.Line();
            this.line52 = new DataDynamics.ActiveReports.Line();
            this.line53 = new DataDynamics.ActiveReports.Line();
            this.line54 = new DataDynamics.ActiveReports.Line();
            this.line55 = new DataDynamics.ActiveReports.Line();
            this.line56 = new DataDynamics.ActiveReports.Line();
            this.line57 = new DataDynamics.ActiveReports.Line();
            this.line58 = new DataDynamics.ActiveReports.Line();
            this.line27 = new DataDynamics.ActiveReports.Line();
            this.line40 = new DataDynamics.ActiveReports.Line();
            this.groupHeader3 = new DataDynamics.ActiveReports.GroupHeader();
            this.line15 = new DataDynamics.ActiveReports.Line();
            this.line3 = new DataDynamics.ActiveReports.Line();
            this.groupFooter3 = new DataDynamics.ActiveReports.GroupFooter();
            this.lblSubTotal_Daily = new DataDynamics.ActiveReports.Label();
            this.textBox7 = new DataDynamics.ActiveReports.TextBox();
            this.textBox8 = new DataDynamics.ActiveReports.TextBox();
            this.textBox9 = new DataDynamics.ActiveReports.TextBox();
            this.wSumCashRoll = new DataDynamics.ActiveReports.TextBox();
            this.line61 = new DataDynamics.ActiveReports.Line();
            this.pSumDay = new DataDynamics.ActiveReports.TextBox();
            this.line63 = new DataDynamics.ActiveReports.Line();
            this.line64 = new DataDynamics.ActiveReports.Line();
            this.line65 = new DataDynamics.ActiveReports.Line();
            this.line66 = new DataDynamics.ActiveReports.Line();
            this.line67 = new DataDynamics.ActiveReports.Line();
            this.line68 = new DataDynamics.ActiveReports.Line();
            this.line69 = new DataDynamics.ActiveReports.Line();
            this.line85 = new DataDynamics.ActiveReports.Line();
            this.line1 = new DataDynamics.ActiveReports.Line();
            this.textBox3 = new DataDynamics.ActiveReports.TextBox();
            this.line30 = new DataDynamics.ActiveReports.Line();
            this.label1 = new DataDynamics.ActiveReports.Label();
            ((System.ComponentModel.ISupportInitialize)(this.lblTitle)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbDate)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbCompany)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.pDate)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.pCompanies)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.lblPrintDate)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.lblPage)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.reportInfo2)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.reportInfo1)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.lblDate)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbAgent)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.pAgent)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.lblCapital)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.lblCIOU)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.lblIOU)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.lblTotal)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.lblCash)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.lblRemark)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.lblCardCode)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtPrtDateTime)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtPrintedSite)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.lblPrintedSite)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbTypeGrp)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox13)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.lblChipCode)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox14)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.lblCurrCode)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox15)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbChipType)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox17)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbPlayType)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox19)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.lblMIOU)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.lblShowType)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wSumRoll)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox4)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox5)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox6)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox10)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox12)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wSetType)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox1)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wRemark)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wShowType)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wDate)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wCardCode)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wSumAgentCashRollC)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wSumAgentIOURoll)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wSumAgentCIOURoll)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wSumAgentCashRollS)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.lblSubTotal_Agent)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.pSumAgent)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox16)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wSumCardCashRollC)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wSumCardCIOURoll)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wSumCardIOURoll)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wSumCardCashRollS)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.lblSubTotal_Card)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.pSumCard)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox2)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox11)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wSumTotalCIOURoll)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox18)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wSumTotalIOURoll)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wSumTotalCashRollC)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wSumTotalCashRollS)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.lblGrandTotal)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.pSumTotal)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.lblSubTotal_Daily)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox7)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox8)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox9)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wSumCashRoll)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.pSumDay)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox3)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label1)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this)).BeginInit();
            // 
            // pageHeader
            // 
            this.pageHeader.Controls.AddRange(new DataDynamics.ActiveReports.ARControl[] {
            this.lblTitle,
            this.tbDate,
            this.tbCompany,
            this.pDate,
            this.pCompanies,
            this.lblPrintDate,
            this.lblPage,
            this.reportInfo2,
            this.reportInfo1,
            this.lblDate,
            this.tbAgent,
            this.pAgent,
            this.lblCapital,
            this.lblCIOU,
            this.lblIOU,
            this.lblTotal,
            this.lblCash,
            this.lblRemark,
            this.lblCardCode,
            this.line81,
            this.crossSectionLine1,
            this.txtPrtDateTime,
            this.txtPrintedSite,
            this.lblPrintedSite,
            this.tbTypeGrp,
            this.textBox13,
            this.lblChipCode,
            this.textBox14,
            this.lblCurrCode,
            this.textBox15,
            this.tbChipType,
            this.textBox17,
            this.tbPlayType,
            this.textBox19,
            this.lblMIOU,
            this.lblShowType,
            this.label1});
            this.pageHeader.Height = 2.217417F;
            this.pageHeader.Name = "pageHeader";
            this.pageHeader.Format += new System.EventHandler(this.pageHeader_Format);
            // 
            // lblTitle
            // 
            this.lblTitle.DataField = "=param:pCompGroupName";
            this.lblTitle.Height = 0.304F;
            this.lblTitle.HyperLink = null;
            this.lblTitle.Left = 0.01799989F;
            this.lblTitle.Name = "lblTitle";
            this.lblTitle.Style = "font-family: PMingLiU; font-size: 16pt; font-weight: bold; text-align: center";
            this.lblTitle.Text = "[@pCompGroupName]";
            this.lblTitle.Top = 0.016F;
            this.lblTitle.Width = 8.863001F;
            // 
            // tbDate
            // 
            this.tbDate.Height = 0.2F;
            this.tbDate.Left = 0.003F;
            this.tbDate.Name = "tbDate";
            this.tbDate.Style = "font-family: PMingLiU; text-align: right";
            this.tbDate.Text = "日期:";
            this.tbDate.Top = 0.71F;
            this.tbDate.Width = 0.652F;
            // 
            // tbCompany
            // 
            this.tbCompany.Height = 0.2F;
            this.tbCompany.Left = 0.003F;
            this.tbCompany.Name = "tbCompany";
            this.tbCompany.Style = "font-family: PMingLiU; text-align: right";
            this.tbCompany.Text = "公司:";
            this.tbCompany.Top = 1.509F;
            this.tbCompany.Width = 0.652F;
            // 
            // pDate
            // 
            this.pDate.DataField = "=param:pDate";
            this.pDate.Height = 0.2F;
            this.pDate.Left = 0.655F;
            this.pDate.Name = "pDate";
            this.pDate.OutputFormat = "yyyy-MM-dd";
            this.pDate.Style = "font-family: PMingLiU; vertical-align: middle";
            this.pDate.Text = "@pDate";
            this.pDate.Top = 0.71F;
            this.pDate.Width = 2.088F;
            // 
            // pCompanies
            // 
            this.pCompanies.DataField = "=param:pCompanies";
            this.pCompanies.Height = 0.2F;
            this.pCompanies.Left = 0.655F;
            this.pCompanies.Name = "pCompanies";
            this.pCompanies.Style = "font-family: PMingLiU";
            this.pCompanies.Text = "@pCompanies";
            this.pCompanies.Top = 1.509F;
            this.pCompanies.Width = 5.938F;
            // 
            // lblPrintDate
            // 
            this.lblPrintDate.Height = 0.2F;
            this.lblPrintDate.HyperLink = null;
            this.lblPrintDate.Left = 6.593F;
            this.lblPrintDate.Name = "lblPrintDate";
            this.lblPrintDate.Style = "font-family: PMingLiU; text-align: right; vertical-align: middle";
            this.lblPrintDate.Text = "列印日期: ";
            this.lblPrintDate.Top = 0.7090001F;
            this.lblPrintDate.Width = 1.033999F;
            // 
            // lblPage
            // 
            this.lblPage.Height = 0.2F;
            this.lblPage.HyperLink = null;
            this.lblPage.Left = 6.593F;
            this.lblPage.Name = "lblPage";
            this.lblPage.Style = "font-family: PMingLiU; text-align: right; vertical-align: middle";
            this.lblPage.Text = "頁數: ";
            this.lblPage.Top = 1.109F;
            this.lblPage.Width = 1.034F;
            // 
            // reportInfo2
            // 
            this.reportInfo2.FormatString = "{RunDateTime:yyyy-MM-dd HH:mm}";
            this.reportInfo2.Height = 0.2F;
            this.reportInfo2.Left = 4.508F;
            this.reportInfo2.MultiLine = false;
            this.reportInfo2.Name = "reportInfo2";
            this.reportInfo2.Style = "font-family: PMingLiU; text-align: right; vertical-align: middle";
            this.reportInfo2.Top = 0.7090001F;
            this.reportInfo2.Visible = false;
            this.reportInfo2.Width = 1.228F;
            // 
            // reportInfo1
            // 
            this.reportInfo1.FormatString = "{PageNumber} / {PageCount}";
            this.reportInfo1.Height = 0.2F;
            this.reportInfo1.Left = 7.627F;
            this.reportInfo1.MultiLine = false;
            this.reportInfo1.Name = "reportInfo1";
            this.reportInfo1.Style = "font-family: PMingLiU; text-align: right; vertical-align: middle";
            this.reportInfo1.Top = 1.112F;
            this.reportInfo1.Width = 1.254001F;
            // 
            // lblDate
            // 
            this.lblDate.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.lblDate.Height = 0.38F;
            this.lblDate.HyperLink = null;
            this.lblDate.Left = 0.603F;
            this.lblDate.Name = "lblDate";
            this.lblDate.Style = "font-family: PMingLiU; vertical-align: bottom";
            this.lblDate.Text = "日期";
            this.lblDate.Top = 1.829F;
            this.lblDate.Width = 1.501001F;
            // 
            // tbAgent
            // 
            this.tbAgent.Height = 0.2F;
            this.tbAgent.Left = 0.003F;
            this.tbAgent.Name = "tbAgent";
            this.tbAgent.Style = "font-family: PMingLiU; text-align: right";
            this.tbAgent.Text = "代理:";
            this.tbAgent.Top = 0.9119999F;
            this.tbAgent.Width = 0.652F;
            // 
            // pAgent
            // 
            this.pAgent.DataField = "=param:pAgent";
            this.pAgent.Height = 0.1995F;
            this.pAgent.Left = 0.655F;
            this.pAgent.Name = "pAgent";
            this.pAgent.Style = "font-family: PMingLiU";
            this.pAgent.Text = "@pAgent";
            this.pAgent.Top = 0.9099998F;
            this.pAgent.Width = 2.524F;
            // 
            // lblCapital
            // 
            this.lblCapital.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.lblCapital.Height = 0.38F;
            this.lblCapital.HyperLink = null;
            this.lblCapital.Left = 3.005002F;
            this.lblCapital.Name = "lblCapital";
            this.lblCapital.Style = "font-family: PMingLiU; text-align: right; vertical-align: bottom";
            this.lblCapital.Text = "股本(萬)";
            this.lblCapital.Top = 1.829F;
            this.lblCapital.Width = 0.9F;
            // 
            // lblCIOU
            // 
            this.lblCIOU.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.lblCIOU.Height = 0.38F;
            this.lblCIOU.HyperLink = null;
            this.lblCIOU.Left = 4.805F;
            this.lblCIOU.Name = "lblCIOU";
            this.lblCIOU.Style = "font-family: PMingLiU; text-align: right; vertical-align: bottom";
            this.lblCIOU.Text = "公司U(萬) ";
            this.lblCIOU.Top = 1.829F;
            this.lblCIOU.Width = 0.9F;
            // 
            // lblIOU
            // 
            this.lblIOU.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.lblIOU.Height = 0.38F;
            this.lblIOU.HyperLink = null;
            this.lblIOU.Left = 3.905F;
            this.lblIOU.Name = "lblIOU";
            this.lblIOU.Style = "font-family: PMingLiU; text-align: right; vertical-align: bottom";
            this.lblIOU.Text = "IOU(萬)";
            this.lblIOU.Top = 1.829F;
            this.lblIOU.Width = 0.9F;
            // 
            // lblTotal
            // 
            this.lblTotal.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.lblTotal.Height = 0.38F;
            this.lblTotal.HyperLink = null;
            this.lblTotal.Left = 6.617F;
            this.lblTotal.Name = "lblTotal";
            this.lblTotal.Style = "font-family: PMingLiU; text-align: right; vertical-align: bottom";
            this.lblTotal.Text = "總計(萬) ";
            this.lblTotal.Top = 1.829F;
            this.lblTotal.Width = 0.9F;
            // 
            // lblCash
            // 
            this.lblCash.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.lblCash.Height = 0.38F;
            this.lblCash.HyperLink = null;
            this.lblCash.Left = 2.105F;
            this.lblCash.Name = "lblCash";
            this.lblCash.Style = "font-family: PMingLiU; text-align: right; vertical-align: bottom";
            this.lblCash.Text = "現金(萬)";
            this.lblCash.Top = 1.829F;
            this.lblCash.Width = 0.9F;
            // 
            // lblRemark
            // 
            this.lblRemark.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.lblRemark.Height = 0.38F;
            this.lblRemark.HyperLink = null;
            this.lblRemark.Left = 8.427F;
            this.lblRemark.Name = "lblRemark";
            this.lblRemark.Style = "font-family: PMingLiU; text-align: left; vertical-align: bottom";
            this.lblRemark.Text = "備註";
            this.lblRemark.Top = 1.829F;
            this.lblRemark.Width = 1.547001F;
            // 
            // lblCardCode
            // 
            this.lblCardCode.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.lblCardCode.Height = 0.38F;
            this.lblCardCode.HyperLink = null;
            this.lblCardCode.Left = 0.01800095F;
            this.lblCardCode.Name = "lblCardCode";
            this.lblCardCode.Style = "font-family: PMingLiU; vertical-align: bottom";
            this.lblCardCode.Text = "卡類";
            this.lblCardCode.Top = 1.829F;
            this.lblCardCode.Width = 0.585F;
            // 
            // line81
            // 
            this.line81.AnchorBottom = true;
            this.line81.Height = 0.2F;
            this.line81.Left = 0F;
            this.line81.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line81.LineWeight = 1F;
            this.line81.Name = "line81";
            this.line81.Top = 1.028F;
            this.line81.Width = 0F;
            this.line81.X1 = 0F;
            this.line81.X2 = 0F;
            this.line81.Y1 = 1.028F;
            this.line81.Y2 = 1.228F;
            // 
            // crossSectionLine1
            // 
            this.crossSectionLine1.Bottom = 0.08000016F;
            this.crossSectionLine1.Left = 9.965F;
            this.crossSectionLine1.LineColor = System.Drawing.Color.LightGray;
            this.crossSectionLine1.LineWeight = 1F;
            this.crossSectionLine1.Name = "crossSectionLine1";
            this.crossSectionLine1.Top = 1.119F;
            // 
            // txtPrtDateTime
            // 
            this.txtPrtDateTime.DataField = "=param:pPrtDateTime";
            this.txtPrtDateTime.Height = 0.2F;
            this.txtPrtDateTime.Left = 7.627F;
            this.txtPrtDateTime.Name = "txtPrtDateTime";
            this.txtPrtDateTime.Style = "font-family: PMingLiU";
            this.txtPrtDateTime.Text = "@pPrtDateTime";
            this.txtPrtDateTime.Top = 0.7090001F;
            this.txtPrtDateTime.Width = 1.257F;
            // 
            // txtPrintedSite
            // 
            this.txtPrintedSite.DataField = "=param:pPrtSiteCName";
            this.txtPrintedSite.Height = 0.2F;
            this.txtPrintedSite.Left = 7.627F;
            this.txtPrintedSite.Name = "txtPrintedSite";
            this.txtPrintedSite.Style = "font-family: PMingLiU";
            this.txtPrintedSite.Text = "@pPrtSiteCName";
            this.txtPrintedSite.Top = 0.909F;
            this.txtPrintedSite.Width = 1.257001F;
            // 
            // lblPrintedSite
            // 
            this.lblPrintedSite.Height = 0.2F;
            this.lblPrintedSite.HyperLink = null;
            this.lblPrintedSite.Left = 6.593F;
            this.lblPrintedSite.Name = "lblPrintedSite";
            this.lblPrintedSite.Style = "font-family: PMingLiU; text-align: right; vertical-align: middle; ddo-char-set: 1" +
    "";
            this.lblPrintedSite.Text = "列印地點: ";
            this.lblPrintedSite.Top = 0.909F;
            this.lblPrintedSite.Width = 1.034F;
            // 
            // tbTypeGrp
            // 
            this.tbTypeGrp.Height = 0.2F;
            this.tbTypeGrp.Left = 3.179F;
            this.tbTypeGrp.Name = "tbTypeGrp";
            this.tbTypeGrp.Style = "font-family: PMingLiU; text-align: right";
            this.tbTypeGrp.Text = "類別(團): ";
            this.tbTypeGrp.Top = 0.9119999F;
            this.tbTypeGrp.Width = 1.329001F;
            // 
            // textBox13
            // 
            this.textBox13.DataField = "=param:pShowTourDesc";
            this.textBox13.Height = 0.1995F;
            this.textBox13.Left = 4.508F;
            this.textBox13.Name = "textBox13";
            this.textBox13.Style = "font-family: PMingLiU";
            this.textBox13.Text = "@pShowTourDesc";
            this.textBox13.Top = 0.909F;
            this.textBox13.Width = 2.085001F;
            // 
            // lblChipCode
            // 
            this.lblChipCode.Height = 0.2F;
            this.lblChipCode.HyperLink = null;
            this.lblChipCode.Left = 0.003F;
            this.lblChipCode.Name = "lblChipCode";
            this.lblChipCode.Style = "font-family: PMingLiU; text-align: right; vertical-align: middle";
            this.lblChipCode.Text = "籌碼:";
            this.lblChipCode.Top = 1.112F;
            this.lblChipCode.Width = 0.652F;
            // 
            // textBox14
            // 
            this.textBox14.DataField = "=param:pChipCode";
            this.textBox14.Height = 0.2F;
            this.textBox14.Left = 0.655F;
            this.textBox14.MultiLine = false;
            this.textBox14.Name = "textBox14";
            this.textBox14.Style = "font-family: PMingLiU";
            this.textBox14.Text = "@pChipCode";
            this.textBox14.Top = 1.116F;
            this.textBox14.Width = 0.792F;
            // 
            // lblCurrCode
            // 
            this.lblCurrCode.Height = 0.2F;
            this.lblCurrCode.HyperLink = null;
            this.lblCurrCode.Left = 0.003F;
            this.lblCurrCode.Name = "lblCurrCode";
            this.lblCurrCode.Style = "font-family: PMingLiU; text-align: right; vertical-align: middle";
            this.lblCurrCode.Text = "貨幣:";
            this.lblCurrCode.Top = 1.309F;
            this.lblCurrCode.Width = 0.652F;
            // 
            // textBox15
            // 
            this.textBox15.DataField = "=param:pCurrCode";
            this.textBox15.Height = 0.2F;
            this.textBox15.Left = 0.655F;
            this.textBox15.MultiLine = false;
            this.textBox15.Name = "textBox15";
            this.textBox15.Style = "font-family: PMingLiU";
            this.textBox15.Text = "@pCurrCode";
            this.textBox15.Top = 1.309F;
            this.textBox15.Width = 0.792F;
            // 
            // tbChipType
            // 
            this.tbChipType.Height = 0.2F;
            this.tbChipType.Left = 3.179F;
            this.tbChipType.Name = "tbChipType";
            this.tbChipType.Style = "font-family: PMingLiU; text-align: right";
            this.tbChipType.Text = "數類: ";
            this.tbChipType.Top = 1.116F;
            this.tbChipType.Width = 1.329001F;
            // 
            // textBox17
            // 
            this.textBox17.DataField = "=param:pChipType";
            this.textBox17.Height = 0.1995F;
            this.textBox17.Left = 4.508F;
            this.textBox17.Name = "textBox17";
            this.textBox17.Style = "font-family: PMingLiU";
            this.textBox17.Text = "@pChipType";
            this.textBox17.Top = 1.113F;
            this.textBox17.Width = 2.085001F;
            // 
            // tbPlayType
            // 
            this.tbPlayType.Height = 0.2F;
            this.tbPlayType.Left = 3.179F;
            this.tbPlayType.Name = "tbPlayType";
            this.tbPlayType.Style = "font-family: PMingLiU; text-align: right";
            this.tbPlayType.Text = "投注方法: ";
            this.tbPlayType.Top = 1.309F;
            this.tbPlayType.Width = 1.329001F;
            // 
            // textBox19
            // 
            this.textBox19.DataField = "=param:pPlayType";
            this.textBox19.Height = 0.1995F;
            this.textBox19.Left = 4.508F;
            this.textBox19.Name = "textBox19";
            this.textBox19.Style = "font-family: PMingLiU";
            this.textBox19.Text = "@pPlayType";
            this.textBox19.Top = 1.306F;
            this.textBox19.Width = 2.085F;
            // 
            // lblMIOU
            // 
            this.lblMIOU.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.lblMIOU.Height = 0.38F;
            this.lblMIOU.HyperLink = null;
            this.lblMIOU.Left = 5.708F;
            this.lblMIOU.Name = "lblMIOU";
            this.lblMIOU.Style = "font-family: PMingLiU; text-align: right; vertical-align: bottom";
            this.lblMIOU.Text = "月息(萬) ";
            this.lblMIOU.Top = 1.829F;
            this.lblMIOU.Width = 0.9F;
            // 
            // lblShowType
            // 
            this.lblShowType.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.lblShowType.Height = 0.38F;
            this.lblShowType.HyperLink = null;
            this.lblShowType.Left = 7.517F;
            this.lblShowType.Name = "lblShowType";
            this.lblShowType.Style = "font-family: PMingLiU; text-align: right; vertical-align: bottom";
            this.lblShowType.Text = "數類";
            this.lblShowType.Top = 1.829F;
            this.lblShowType.Width = 0.9F;
            // 
            // detail
            // 
            this.detail.ColumnSpacing = 0F;
            this.detail.Controls.AddRange(new DataDynamics.ActiveReports.ARControl[] {
            this.wSumRoll,
            this.textBox4,
            this.textBox5,
            this.textBox6,
            this.textBox10,
            this.line37,
            this.textBox12,
            this.wSetType,
            this.line18,
            this.line19,
            this.line20,
            this.line22,
            this.line23,
            this.line24,
            this.line25,
            this.line26,
            this.line84,
            this.textBox1,
            this.line28,
            this.wRemark,
            this.wShowType,
            this.line41});
            this.detail.Height = 0.2F;
            this.detail.KeepTogether = true;
            this.detail.Name = "detail";
            this.detail.Format += new System.EventHandler(this.detail_Format);
            // 
            // wSumRoll
            // 
            this.wSumRoll.DataField = "wSumRoll";
            this.wSumRoll.Height = 0.2F;
            this.wSumRoll.Left = 6.617F;
            this.wSumRoll.Name = "wSumRoll";
            this.wSumRoll.OutputFormat = "#,##0.####";
            this.wSumRoll.Style = "font-family: PMingLiU; text-align: right";
            this.wSumRoll.Text = "wSumRoll";
            this.wSumRoll.Top = 0F;
            this.wSumRoll.Width = 0.9F;
            // 
            // textBox4
            // 
            this.textBox4.DataField = "wCashRollC";
            this.textBox4.Height = 0.2F;
            this.textBox4.Left = 2.108F;
            this.textBox4.Name = "textBox4";
            this.textBox4.OutputFormat = "#,##0.####";
            this.textBox4.Style = "font-family: PMingLiU; text-align: right";
            this.textBox4.Text = "wCashRollC";
            this.textBox4.Top = 0F;
            this.textBox4.Width = 0.8999999F;
            // 
            // textBox5
            // 
            this.textBox5.DataField = "wIOURoll";
            this.textBox5.Height = 0.2F;
            this.textBox5.Left = 3.908F;
            this.textBox5.Name = "textBox5";
            this.textBox5.OutputFormat = "#,##0.####";
            this.textBox5.Style = "font-family: PMingLiU; text-align: right";
            this.textBox5.Text = "wIOURoll";
            this.textBox5.Top = 0F;
            this.textBox5.Width = 0.8999996F;
            // 
            // textBox6
            // 
            this.textBox6.DataField = "wCIOURoll";
            this.textBox6.Height = 0.2F;
            this.textBox6.Left = 4.808F;
            this.textBox6.Name = "textBox6";
            this.textBox6.OutputFormat = "#,##0.####";
            this.textBox6.Style = "font-family: PMingLiU; text-align: right";
            this.textBox6.Text = "wCIOURoll";
            this.textBox6.Top = 0F;
            this.textBox6.Width = 0.9000001F;
            // 
            // textBox10
            // 
            this.textBox10.DataField = "wCashRollS";
            this.textBox10.Height = 0.2F;
            this.textBox10.Left = 3.008F;
            this.textBox10.Name = "textBox10";
            this.textBox10.OutputFormat = "#,##0.####";
            this.textBox10.Style = "font-family: PMingLiU; text-align: right";
            this.textBox10.Text = "wCashRollS";
            this.textBox10.Top = 0F;
            this.textBox10.Width = 0.9000001F;
            // 
            // line37
            // 
            this.line37.AnchorBottom = true;
            this.line37.Height = 0F;
            this.line37.Left = 0.01099998F;
            this.line37.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line37.LineWeight = 1F;
            this.line37.Name = "line37";
            this.line37.Top = 0.2F;
            this.line37.Width = 9.954F;
            this.line37.X1 = 0.01099998F;
            this.line37.X2 = 9.965F;
            this.line37.Y1 = 0.2F;
            this.line37.Y2 = 0.2F;
            // 
            // textBox12
            // 
            this.textBox12.DataField = "wDateRatio";
            this.textBox12.Height = 0.2F;
            this.textBox12.Left = 0.603F;
            this.textBox12.Name = "textBox12";
            this.textBox12.OutputFormat = "HH:mm";
            this.textBox12.Style = "font-family: PMingLiU; text-align: right";
            this.textBox12.Text = "wdateRatio";
            this.textBox12.Top = 0F;
            this.textBox12.Width = 0.9849999F;
            // 
            // wSetType
            // 
            this.wSetType.DataField = "wSetType";
            this.wSetType.Height = 0.2F;
            this.wSetType.Left = 1.588F;
            this.wSetType.Name = "wSetType";
            this.wSetType.OutputFormat = "";
            this.wSetType.Style = "font-family: PMingLiU; text-align: right";
            this.wSetType.Text = "wSetType";
            this.wSetType.Top = 0F;
            this.wSetType.Width = 0.5200002F;
            // 
            // line18
            // 
            this.line18.AnchorBottom = true;
            this.line18.Height = 0.2F;
            this.line18.Left = 1.588F;
            this.line18.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line18.LineWeight = 1F;
            this.line18.Name = "line18";
            this.line18.Top = 0F;
            this.line18.Width = 0F;
            this.line18.X1 = 1.588F;
            this.line18.X2 = 1.588F;
            this.line18.Y1 = 0F;
            this.line18.Y2 = 0.2F;
            // 
            // line19
            // 
            this.line19.AnchorBottom = true;
            this.line19.Height = 0.2F;
            this.line19.Left = 2.108F;
            this.line19.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line19.LineWeight = 1F;
            this.line19.Name = "line19";
            this.line19.Top = 0F;
            this.line19.Width = 0F;
            this.line19.X1 = 2.108F;
            this.line19.X2 = 2.108F;
            this.line19.Y1 = 0F;
            this.line19.Y2 = 0.2F;
            // 
            // line20
            // 
            this.line20.AnchorBottom = true;
            this.line20.Height = 0.2F;
            this.line20.Left = 3.008F;
            this.line20.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line20.LineWeight = 1F;
            this.line20.Name = "line20";
            this.line20.Top = 0F;
            this.line20.Width = 0F;
            this.line20.X1 = 3.008F;
            this.line20.X2 = 3.008F;
            this.line20.Y1 = 0F;
            this.line20.Y2 = 0.2F;
            // 
            // line22
            // 
            this.line22.AnchorBottom = true;
            this.line22.Height = 0.2F;
            this.line22.Left = 3.908F;
            this.line22.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line22.LineWeight = 1F;
            this.line22.Name = "line22";
            this.line22.Top = 0F;
            this.line22.Width = 0F;
            this.line22.X1 = 3.908F;
            this.line22.X2 = 3.908F;
            this.line22.Y1 = 0F;
            this.line22.Y2 = 0.2F;
            // 
            // line23
            // 
            this.line23.AnchorBottom = true;
            this.line23.Height = 0.2F;
            this.line23.Left = 4.808F;
            this.line23.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line23.LineWeight = 1F;
            this.line23.Name = "line23";
            this.line23.Top = 0F;
            this.line23.Width = 0F;
            this.line23.X1 = 4.808F;
            this.line23.X2 = 4.808F;
            this.line23.Y1 = 0F;
            this.line23.Y2 = 0.2F;
            // 
            // line24
            // 
            this.line24.AnchorBottom = true;
            this.line24.Height = 0.2F;
            this.line24.Left = 5.704F;
            this.line24.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line24.LineWeight = 1F;
            this.line24.Name = "line24";
            this.line24.Top = 0F;
            this.line24.Width = 0F;
            this.line24.X1 = 5.704F;
            this.line24.X2 = 5.704F;
            this.line24.Y1 = 0F;
            this.line24.Y2 = 0.2F;
            // 
            // line25
            // 
            this.line25.AnchorBottom = true;
            this.line25.Height = 0.2F;
            this.line25.Left = 6.607F;
            this.line25.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line25.LineWeight = 1F;
            this.line25.Name = "line25";
            this.line25.Top = 0F;
            this.line25.Width = 0F;
            this.line25.X1 = 6.607F;
            this.line25.X2 = 6.607F;
            this.line25.Y1 = 0F;
            this.line25.Y2 = 0.2F;
            // 
            // line26
            // 
            this.line26.AnchorBottom = true;
            this.line26.Height = 0.2F;
            this.line26.Left = 7.517F;
            this.line26.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line26.LineWeight = 1F;
            this.line26.Name = "line26";
            this.line26.Top = 0F;
            this.line26.Width = 0F;
            this.line26.X1 = 7.517F;
            this.line26.X2 = 7.517F;
            this.line26.Y1 = 0F;
            this.line26.Y2 = 0.2F;
            // 
            // line84
            // 
            this.line84.AnchorBottom = true;
            this.line84.Height = 0.2F;
            this.line84.Left = 0F;
            this.line84.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line84.LineWeight = 1F;
            this.line84.Name = "line84";
            this.line84.Top = 0F;
            this.line84.Width = 0F;
            this.line84.X1 = 0F;
            this.line84.X2 = 0F;
            this.line84.Y1 = 0F;
            this.line84.Y2 = 0.2F;
            // 
            // textBox1
            // 
            this.textBox1.DataField = "wMIOURoll";
            this.textBox1.Height = 0.2F;
            this.textBox1.Left = 5.717F;
            this.textBox1.Name = "textBox1";
            this.textBox1.OutputFormat = "#,##0.####";
            this.textBox1.Style = "font-family: PMingLiU; text-align: right";
            this.textBox1.Text = "wMIOURoll";
            this.textBox1.Top = 0F;
            this.textBox1.Width = 0.8889998F;
            // 
            // line28
            // 
            this.line28.AnchorBottom = true;
            this.line28.Height = 0.2F;
            this.line28.Left = 0F;
            this.line28.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line28.LineWeight = 1F;
            this.line28.Name = "line28";
            this.line28.Top = 0F;
            this.line28.Width = 0F;
            this.line28.X1 = 0F;
            this.line28.X2 = 0F;
            this.line28.Y1 = 0F;
            this.line28.Y2 = 0.2F;
            // 
            // wRemark
            // 
            this.wRemark.DataField = "wRemark";
            this.wRemark.Height = 0.2F;
            this.wRemark.Left = 8.427F;
            this.wRemark.Name = "wRemark";
            this.wRemark.OutputFormat = "";
            this.wRemark.Style = "font-family: PMingLiU; text-align: left";
            this.wRemark.Text = "wRemark";
            this.wRemark.Top = 0F;
            this.wRemark.Width = 1.527998F;
            // 
            // wShowType
            // 
            this.wShowType.DataField = "wShowType";
            this.wShowType.Height = 0.2F;
            this.wShowType.Left = 7.518F;
            this.wShowType.Name = "wShowType";
            this.wShowType.OutputFormat = "#,##0.####";
            this.wShowType.Style = "font-family: PMingLiU; text-align: right";
            this.wShowType.Text = "wShowType";
            this.wShowType.Top = 0F;
            this.wShowType.Width = 0.9F;
            // 
            // line41
            // 
            this.line41.AnchorBottom = true;
            this.line41.Height = 0.2F;
            this.line41.Left = 8.417001F;
            this.line41.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line41.LineWeight = 1F;
            this.line41.Name = "line41";
            this.line41.Top = 0F;
            this.line41.Width = 0F;
            this.line41.X1 = 8.417001F;
            this.line41.X2 = 8.417001F;
            this.line41.Y1 = 0F;
            this.line41.Y2 = 0.2F;
            // 
            // wDate
            // 
            this.wDate.DataField = "wDate";
            this.wDate.Height = 0.2F;
            this.wDate.Left = 0.596F;
            this.wDate.Name = "wDate";
            this.wDate.OutputFormat = "yyyy-MM-dd";
            this.wDate.Style = "font-family: PMingLiU; text-align: center";
            this.wDate.Text = "wDate";
            this.wDate.Top = 0F;
            this.wDate.Width = 0.992F;
            // 
            // pageFooter
            // 
            this.pageFooter.Height = 0F;
            this.pageFooter.Name = "pageFooter";
            // 
            // groupHeader1
            // 
            this.groupHeader1.DataField = "wAgentCode";
            this.groupHeader1.Height = 0F;
            this.groupHeader1.Name = "groupHeader1";
            this.groupHeader1.Format += new System.EventHandler(this.groupHeader1_Format);
            // 
            // wCardCode
            // 
            this.wCardCode.DataField = "wCardCode";
            this.wCardCode.Height = 0.2F;
            this.wCardCode.Left = 0F;
            this.wCardCode.Name = "wCardCode";
            this.wCardCode.OutputFormat = "";
            this.wCardCode.Style = "font-family: PMingLiU; text-align: left";
            this.wCardCode.Text = "wCardCode";
            this.wCardCode.Top = 0F;
            this.wCardCode.Width = 1.588F;
            // 
            // line72
            // 
            this.line72.AnchorBottom = true;
            this.line72.Height = 0.2F;
            this.line72.Left = 1.588F;
            this.line72.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line72.LineWeight = 1F;
            this.line72.Name = "line72";
            this.line72.Top = 0F;
            this.line72.Width = 0F;
            this.line72.X1 = 1.588F;
            this.line72.X2 = 1.588F;
            this.line72.Y1 = 0F;
            this.line72.Y2 = 0.2F;
            // 
            // line73
            // 
            this.line73.AnchorBottom = true;
            this.line73.Height = 0.2F;
            this.line73.Left = 2.108F;
            this.line73.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line73.LineWeight = 1F;
            this.line73.Name = "line73";
            this.line73.Top = 0F;
            this.line73.Width = 0F;
            this.line73.X1 = 2.108F;
            this.line73.X2 = 2.108F;
            this.line73.Y1 = 0F;
            this.line73.Y2 = 0.2F;
            // 
            // line74
            // 
            this.line74.AnchorBottom = true;
            this.line74.Height = 0.2F;
            this.line74.Left = 3.008F;
            this.line74.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line74.LineWeight = 1F;
            this.line74.Name = "line74";
            this.line74.Top = 0F;
            this.line74.Width = 0F;
            this.line74.X1 = 3.008F;
            this.line74.X2 = 3.008F;
            this.line74.Y1 = 0F;
            this.line74.Y2 = 0.2F;
            // 
            // line75
            // 
            this.line75.AnchorBottom = true;
            this.line75.Height = 0.2F;
            this.line75.Left = 3.908F;
            this.line75.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line75.LineWeight = 1F;
            this.line75.Name = "line75";
            this.line75.Top = 0F;
            this.line75.Width = 0F;
            this.line75.X1 = 3.908F;
            this.line75.X2 = 3.908F;
            this.line75.Y1 = 0F;
            this.line75.Y2 = 0.2F;
            // 
            // line76
            // 
            this.line76.AnchorBottom = true;
            this.line76.Height = 0.2F;
            this.line76.Left = 4.808F;
            this.line76.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line76.LineWeight = 1F;
            this.line76.Name = "line76";
            this.line76.Top = 0F;
            this.line76.Width = 0F;
            this.line76.X1 = 4.808F;
            this.line76.X2 = 4.808F;
            this.line76.Y1 = 0F;
            this.line76.Y2 = 0.2F;
            // 
            // line77
            // 
            this.line77.AnchorBottom = true;
            this.line77.Height = 0.2F;
            this.line77.Left = 5.708F;
            this.line77.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line77.LineWeight = 1F;
            this.line77.Name = "line77";
            this.line77.Top = 0F;
            this.line77.Width = 0F;
            this.line77.X1 = 5.708F;
            this.line77.X2 = 5.708F;
            this.line77.Y1 = 0F;
            this.line77.Y2 = 0.2F;
            // 
            // line78
            // 
            this.line78.AnchorBottom = true;
            this.line78.Height = 0.2F;
            this.line78.Left = 6.607F;
            this.line78.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line78.LineWeight = 1F;
            this.line78.Name = "line78";
            this.line78.Top = 0F;
            this.line78.Width = 0F;
            this.line78.X1 = 6.607F;
            this.line78.X2 = 6.607F;
            this.line78.Y1 = 0F;
            this.line78.Y2 = 0.2F;
            // 
            // line82
            // 
            this.line82.AnchorBottom = true;
            this.line82.Height = 0.2F;
            this.line82.Left = 0F;
            this.line82.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line82.LineWeight = 1F;
            this.line82.Name = "line82";
            this.line82.Top = 0F;
            this.line82.Width = 0F;
            this.line82.X1 = 0F;
            this.line82.X2 = 0F;
            this.line82.Y1 = 0F;
            this.line82.Y2 = 0.2F;
            // 
            // groupFooter1
            // 
            this.groupFooter1.Controls.AddRange(new DataDynamics.ActiveReports.ARControl[] {
            this.wSumAgentCashRollC,
            this.wSumAgentIOURoll,
            this.wSumAgentCIOURoll,
            this.line8,
            this.wSumAgentCashRollS,
            this.lblSubTotal_Agent,
            this.pSumAgent,
            this.line42,
            this.line43,
            this.line44,
            this.line45,
            this.line46,
            this.line47,
            this.line87,
            this.line5,
            this.textBox16,
            this.line17,
            this.line39});
            this.groupFooter1.Height = 0.2F;
            this.groupFooter1.Name = "groupFooter1";
            this.groupFooter1.Format += new System.EventHandler(this.groupFooter1_Format);
            // 
            // wSumAgentCashRollC
            // 
            this.wSumAgentCashRollC.DataField = "wCashRollC";
            this.wSumAgentCashRollC.Height = 0.2F;
            this.wSumAgentCashRollC.Left = 2.108F;
            this.wSumAgentCashRollC.Name = "wSumAgentCashRollC";
            this.wSumAgentCashRollC.OutputFormat = "#,##0.####";
            this.wSumAgentCashRollC.Style = "font-family: PMingLiU; text-align: right";
            this.wSumAgentCashRollC.SummaryGroup = "groupHeader1";
            this.wSumAgentCashRollC.SummaryRunning = DataDynamics.ActiveReports.SummaryRunning.Group;
            this.wSumAgentCashRollC.SummaryType = DataDynamics.ActiveReports.SummaryType.SubTotal;
            this.wSumAgentCashRollC.Text = "Sum(wCashRoll)";
            this.wSumAgentCashRollC.Top = 0F;
            this.wSumAgentCashRollC.Width = 0.8999999F;
            // 
            // wSumAgentIOURoll
            // 
            this.wSumAgentIOURoll.DataField = "wIOURoll";
            this.wSumAgentIOURoll.Height = 0.2F;
            this.wSumAgentIOURoll.Left = 3.908F;
            this.wSumAgentIOURoll.Name = "wSumAgentIOURoll";
            this.wSumAgentIOURoll.OutputFormat = "#,##0.####";
            this.wSumAgentIOURoll.Style = "font-family: PMingLiU; text-align: right";
            this.wSumAgentIOURoll.SummaryGroup = "groupHeader1";
            this.wSumAgentIOURoll.SummaryRunning = DataDynamics.ActiveReports.SummaryRunning.Group;
            this.wSumAgentIOURoll.SummaryType = DataDynamics.ActiveReports.SummaryType.SubTotal;
            this.wSumAgentIOURoll.Text = "Sum(wIOURoll)";
            this.wSumAgentIOURoll.Top = 0F;
            this.wSumAgentIOURoll.Width = 0.8999996F;
            // 
            // wSumAgentCIOURoll
            // 
            this.wSumAgentCIOURoll.DataField = "wCIOURoll";
            this.wSumAgentCIOURoll.Height = 0.2F;
            this.wSumAgentCIOURoll.Left = 4.804F;
            this.wSumAgentCIOURoll.Name = "wSumAgentCIOURoll";
            this.wSumAgentCIOURoll.OutputFormat = "#,##0.####";
            this.wSumAgentCIOURoll.Style = "font-family: PMingLiU; text-align: right";
            this.wSumAgentCIOURoll.SummaryGroup = "groupHeader1";
            this.wSumAgentCIOURoll.SummaryRunning = DataDynamics.ActiveReports.SummaryRunning.Group;
            this.wSumAgentCIOURoll.SummaryType = DataDynamics.ActiveReports.SummaryType.SubTotal;
            this.wSumAgentCIOURoll.Text = "Sum(wCIOURoll)";
            this.wSumAgentCIOURoll.Top = 0F;
            this.wSumAgentCIOURoll.Width = 0.9000001F;
            // 
            // line8
            // 
            this.line8.AnchorBottom = true;
            this.line8.Height = 0F;
            this.line8.Left = 0.01099998F;
            this.line8.LineColor = System.Drawing.Color.LightGray;
            this.line8.LineWeight = 1F;
            this.line8.Name = "line8";
            this.line8.Top = 0.2F;
            this.line8.Width = 10.029F;
            this.line8.X1 = 0.01099998F;
            this.line8.X2 = 10.04F;
            this.line8.Y1 = 0.2F;
            this.line8.Y2 = 0.2F;
            // 
            // wSumAgentCashRollS
            // 
            this.wSumAgentCashRollS.DataField = "wCashRollS";
            this.wSumAgentCashRollS.Height = 0.2F;
            this.wSumAgentCashRollS.Left = 3.004F;
            this.wSumAgentCashRollS.Name = "wSumAgentCashRollS";
            this.wSumAgentCashRollS.OutputFormat = "#,##0.####";
            this.wSumAgentCashRollS.Style = "font-family: PMingLiU; text-align: right";
            this.wSumAgentCashRollS.SummaryGroup = "groupHeader1";
            this.wSumAgentCashRollS.SummaryRunning = DataDynamics.ActiveReports.SummaryRunning.Group;
            this.wSumAgentCashRollS.SummaryType = DataDynamics.ActiveReports.SummaryType.SubTotal;
            this.wSumAgentCashRollS.Text = "Sum(wCashRollS)";
            this.wSumAgentCashRollS.Top = 0F;
            this.wSumAgentCashRollS.Width = 0.9000001F;
            // 
            // lblSubTotal_Agent
            // 
            this.lblSubTotal_Agent.Height = 0.2F;
            this.lblSubTotal_Agent.HyperLink = null;
            this.lblSubTotal_Agent.Left = 0.603F;
            this.lblSubTotal_Agent.Name = "lblSubTotal_Agent";
            this.lblSubTotal_Agent.Style = "font-family: PMingLiU; text-align: right";
            this.lblSubTotal_Agent.Text = "代理總計:";
            this.lblSubTotal_Agent.Top = 0F;
            this.lblSubTotal_Agent.Width = 0.985F;
            // 
            // pSumAgent
            // 
            this.pSumAgent.DataField = "wSumRoll";
            this.pSumAgent.Height = 0.2F;
            this.pSumAgent.Left = 6.617F;
            this.pSumAgent.Name = "pSumAgent";
            this.pSumAgent.OutputFormat = "#,##0.####";
            this.pSumAgent.Style = "font-family: PMingLiU; text-align: right";
            this.pSumAgent.SummaryGroup = "groupHeader1";
            this.pSumAgent.SummaryRunning = DataDynamics.ActiveReports.SummaryRunning.Group;
            this.pSumAgent.SummaryType = DataDynamics.ActiveReports.SummaryType.SubTotal;
            this.pSumAgent.Text = "pSumAgent";
            this.pSumAgent.Top = 0F;
            this.pSumAgent.Width = 0.9000001F;
            // 
            // line42
            // 
            this.line42.AnchorBottom = true;
            this.line42.Height = 0.2F;
            this.line42.Left = 2.108F;
            this.line42.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line42.LineWeight = 1F;
            this.line42.Name = "line42";
            this.line42.Top = 0F;
            this.line42.Width = 0F;
            this.line42.X1 = 2.108F;
            this.line42.X2 = 2.108F;
            this.line42.Y1 = 0F;
            this.line42.Y2 = 0.2F;
            // 
            // line43
            // 
            this.line43.AnchorBottom = true;
            this.line43.Height = 0.2F;
            this.line43.Left = 3.008F;
            this.line43.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line43.LineWeight = 1F;
            this.line43.Name = "line43";
            this.line43.Top = 0F;
            this.line43.Width = 0F;
            this.line43.X1 = 3.008F;
            this.line43.X2 = 3.008F;
            this.line43.Y1 = 0F;
            this.line43.Y2 = 0.2F;
            // 
            // line44
            // 
            this.line44.AnchorBottom = true;
            this.line44.Height = 0.2F;
            this.line44.Left = 3.904F;
            this.line44.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line44.LineWeight = 1F;
            this.line44.Name = "line44";
            this.line44.Top = 0F;
            this.line44.Width = 0F;
            this.line44.X1 = 3.904F;
            this.line44.X2 = 3.904F;
            this.line44.Y1 = 0F;
            this.line44.Y2 = 0.2F;
            // 
            // line45
            // 
            this.line45.AnchorBottom = true;
            this.line45.Height = 0.2F;
            this.line45.Left = 4.808F;
            this.line45.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line45.LineWeight = 1F;
            this.line45.Name = "line45";
            this.line45.Top = 0F;
            this.line45.Width = 0F;
            this.line45.X1 = 4.808F;
            this.line45.X2 = 4.808F;
            this.line45.Y1 = 0F;
            this.line45.Y2 = 0.2F;
            // 
            // line46
            // 
            this.line46.AnchorBottom = true;
            this.line46.Height = 0.2F;
            this.line46.Left = 5.708F;
            this.line46.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line46.LineWeight = 1F;
            this.line46.Name = "line46";
            this.line46.Top = 0F;
            this.line46.Width = 0F;
            this.line46.X1 = 5.708F;
            this.line46.X2 = 5.708F;
            this.line46.Y1 = 0F;
            this.line46.Y2 = 0.2F;
            // 
            // line47
            // 
            this.line47.AnchorBottom = true;
            this.line47.Height = 0.2F;
            this.line47.Left = 6.606F;
            this.line47.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line47.LineWeight = 1F;
            this.line47.Name = "line47";
            this.line47.Top = 0F;
            this.line47.Width = 0F;
            this.line47.X1 = 6.606F;
            this.line47.X2 = 6.606F;
            this.line47.Y1 = 0F;
            this.line47.Y2 = 0.2F;
            // 
            // line87
            // 
            this.line87.AnchorBottom = true;
            this.line87.Height = 0.2F;
            this.line87.Left = 0F;
            this.line87.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line87.LineWeight = 1F;
            this.line87.Name = "line87";
            this.line87.Top = 0F;
            this.line87.Width = 0F;
            this.line87.X1 = 0F;
            this.line87.X2 = 0F;
            this.line87.Y1 = 0F;
            this.line87.Y2 = 0.2F;
            // 
            // line5
            // 
            this.line5.AnchorBottom = true;
            this.line5.Height = 0.2F;
            this.line5.Left = 1.588F;
            this.line5.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line5.LineWeight = 1F;
            this.line5.Name = "line5";
            this.line5.Top = 0F;
            this.line5.Width = 0F;
            this.line5.X1 = 1.588F;
            this.line5.X2 = 1.588F;
            this.line5.Y1 = 0F;
            this.line5.Y2 = 0.2F;
            // 
            // textBox16
            // 
            this.textBox16.DataField = "wMIOURoll";
            this.textBox16.Height = 0.2F;
            this.textBox16.Left = 5.707F;
            this.textBox16.Name = "textBox16";
            this.textBox16.OutputFormat = "#,##0.####";
            this.textBox16.Style = "font-family: PMingLiU; text-align: right";
            this.textBox16.SummaryGroup = "groupHeader1";
            this.textBox16.SummaryRunning = DataDynamics.ActiveReports.SummaryRunning.Group;
            this.textBox16.SummaryType = DataDynamics.ActiveReports.SummaryType.SubTotal;
            this.textBox16.Text = "Sum(wMIOURoll)";
            this.textBox16.Top = 0F;
            this.textBox16.Width = 0.8860005F;
            // 
            // line17
            // 
            this.line17.AnchorBottom = true;
            this.line17.Height = 0.2F;
            this.line17.Left = 7.517F;
            this.line17.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line17.LineWeight = 1F;
            this.line17.Name = "line17";
            this.line17.Top = 0F;
            this.line17.Width = 0F;
            this.line17.X1 = 7.517F;
            this.line17.X2 = 7.517F;
            this.line17.Y1 = 0F;
            this.line17.Y2 = 0.2F;
            // 
            // line39
            // 
            this.line39.AnchorBottom = true;
            this.line39.Height = 0.2F;
            this.line39.Left = 8.417001F;
            this.line39.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line39.LineWeight = 1F;
            this.line39.Name = "line39";
            this.line39.Top = 0F;
            this.line39.Width = 0F;
            this.line39.X1 = 8.417001F;
            this.line39.X2 = 8.417001F;
            this.line39.Y1 = 0F;
            this.line39.Y2 = 0.2F;
            // 
            // groupHeader2
            // 
            this.groupHeader2.Controls.AddRange(new DataDynamics.ActiveReports.ARControl[] {
            this.line4,
            this.line21,
            this.wCardCode,
            this.line72,
            this.line73,
            this.line74,
            this.line75,
            this.line76,
            this.line77,
            this.line78,
            this.line79,
            this.line82,
            this.line2});
            this.groupHeader2.DataField = "wCardCode";
            this.groupHeader2.Height = 0.2F;
            this.groupHeader2.Name = "groupHeader2";
            this.groupHeader2.Format += new System.EventHandler(this.groupHeader2_Format);
            // 
            // line4
            // 
            this.line4.AnchorBottom = true;
            this.line4.Height = 0F;
            this.line4.Left = 0F;
            this.line4.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line4.LineWeight = 1F;
            this.line4.Name = "line4";
            this.line4.Top = 0.2F;
            this.line4.Width = 9.965F;
            this.line4.X1 = 0F;
            this.line4.X2 = 9.965F;
            this.line4.Y1 = 0.2F;
            this.line4.Y2 = 0.2F;
            // 
            // line21
            // 
            this.line21.AnchorBottom = true;
            this.line21.Height = 0.2F;
            this.line21.Left = 0F;
            this.line21.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line21.LineWeight = 1F;
            this.line21.Name = "line21";
            this.line21.Top = 0F;
            this.line21.Width = 0F;
            this.line21.X1 = 0F;
            this.line21.X2 = 0F;
            this.line21.Y1 = 0F;
            this.line21.Y2 = 0.2F;
            // 
            // line79
            // 
            this.line79.AnchorBottom = true;
            this.line79.Height = 0.2F;
            this.line79.Left = 7.517F;
            this.line79.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line79.LineWeight = 1F;
            this.line79.Name = "line79";
            this.line79.Top = 0.01F;
            this.line79.Width = 0F;
            this.line79.X1 = 7.517F;
            this.line79.X2 = 7.517F;
            this.line79.Y1 = 0.01F;
            this.line79.Y2 = 0.21F;
            // 
            // line2
            // 
            this.line2.AnchorBottom = true;
            this.line2.Height = 0.2F;
            this.line2.Left = 8.417001F;
            this.line2.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line2.LineWeight = 1F;
            this.line2.Name = "line2";
            this.line2.Top = -1.862645E-09F;
            this.line2.Width = 0F;
            this.line2.X1 = 8.417001F;
            this.line2.X2 = 8.417001F;
            this.line2.Y1 = -1.862645E-09F;
            this.line2.Y2 = 0.2F;
            // 
            // line6
            // 
            this.line6.AnchorBottom = true;
            this.line6.Height = 0.2F;
            this.line6.Left = 1.588F;
            this.line6.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line6.LineWeight = 1F;
            this.line6.Name = "line6";
            this.line6.Top = 0F;
            this.line6.Width = 0F;
            this.line6.X1 = 1.588F;
            this.line6.X2 = 1.588F;
            this.line6.Y1 = 0F;
            this.line6.Y2 = 0.2F;
            // 
            // line9
            // 
            this.line9.AnchorBottom = true;
            this.line9.Height = 0.2F;
            this.line9.Left = 2.108F;
            this.line9.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line9.LineWeight = 1F;
            this.line9.Name = "line9";
            this.line9.Top = 0F;
            this.line9.Width = 0F;
            this.line9.X1 = 2.108F;
            this.line9.X2 = 2.108F;
            this.line9.Y1 = 0F;
            this.line9.Y2 = 0.2F;
            // 
            // line10
            // 
            this.line10.AnchorBottom = true;
            this.line10.Height = 0.2F;
            this.line10.Left = 3.008F;
            this.line10.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line10.LineWeight = 1F;
            this.line10.Name = "line10";
            this.line10.Top = 0F;
            this.line10.Width = 0F;
            this.line10.X1 = 3.008F;
            this.line10.X2 = 3.008F;
            this.line10.Y1 = 0F;
            this.line10.Y2 = 0.2F;
            // 
            // line11
            // 
            this.line11.AnchorBottom = true;
            this.line11.Height = 0.2F;
            this.line11.Left = 3.908F;
            this.line11.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line11.LineWeight = 1F;
            this.line11.Name = "line11";
            this.line11.Top = 0F;
            this.line11.Width = 0F;
            this.line11.X1 = 3.908F;
            this.line11.X2 = 3.908F;
            this.line11.Y1 = 0F;
            this.line11.Y2 = 0.2F;
            // 
            // line12
            // 
            this.line12.AnchorBottom = true;
            this.line12.Height = 0.2F;
            this.line12.Left = 4.808F;
            this.line12.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line12.LineWeight = 1F;
            this.line12.Name = "line12";
            this.line12.Top = 0F;
            this.line12.Width = 0F;
            this.line12.X1 = 4.808F;
            this.line12.X2 = 4.808F;
            this.line12.Y1 = 0F;
            this.line12.Y2 = 0.2F;
            // 
            // line13
            // 
            this.line13.AnchorBottom = true;
            this.line13.Height = 0.2F;
            this.line13.Left = 5.704F;
            this.line13.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line13.LineWeight = 1F;
            this.line13.Name = "line13";
            this.line13.Top = 0F;
            this.line13.Width = 0F;
            this.line13.X1 = 5.704F;
            this.line13.X2 = 5.704F;
            this.line13.Y1 = 0F;
            this.line13.Y2 = 0.2F;
            // 
            // line14
            // 
            this.line14.AnchorBottom = true;
            this.line14.Height = 0.2F;
            this.line14.Left = 6.607F;
            this.line14.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line14.LineWeight = 1F;
            this.line14.Name = "line14";
            this.line14.Top = 0F;
            this.line14.Width = 0F;
            this.line14.X1 = 6.607F;
            this.line14.X2 = 6.607F;
            this.line14.Y1 = 0F;
            this.line14.Y2 = 0.2F;
            // 
            // line83
            // 
            this.line83.AnchorBottom = true;
            this.line83.Height = 0.2F;
            this.line83.Left = 0F;
            this.line83.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line83.LineWeight = 1F;
            this.line83.Name = "line83";
            this.line83.Top = 0F;
            this.line83.Width = 0F;
            this.line83.X1 = 0F;
            this.line83.X2 = 0F;
            this.line83.Y1 = 0F;
            this.line83.Y2 = 0.2F;
            // 
            // groupFooter2
            // 
            this.groupFooter2.Controls.AddRange(new DataDynamics.ActiveReports.ARControl[] {
            this.wSumCardCashRollC,
            this.wSumCardCIOURoll,
            this.wSumCardIOURoll,
            this.wSumCardCashRollS,
            this.lblSubTotal_Card,
            this.line7,
            this.pSumCard,
            this.line29,
            this.line31,
            this.line32,
            this.line33,
            this.line34,
            this.line36,
            this.line38,
            this.line86,
            this.textBox2,
            this.textBox11,
            this.line16,
            this.line35});
            this.groupFooter2.Height = 0.2104166F;
            this.groupFooter2.Name = "groupFooter2";
            this.groupFooter2.Format += new System.EventHandler(this.groupFooter2_Format);
            // 
            // wSumCardCashRollC
            // 
            this.wSumCardCashRollC.DataField = "wCashRollC";
            this.wSumCardCashRollC.Height = 0.2F;
            this.wSumCardCashRollC.Left = 2.104F;
            this.wSumCardCashRollC.Name = "wSumCardCashRollC";
            this.wSumCardCashRollC.OutputFormat = "#,##0.####";
            this.wSumCardCashRollC.Style = "font-family: PMingLiU; text-align: right";
            this.wSumCardCashRollC.SummaryGroup = "groupHeader2";
            this.wSumCardCashRollC.SummaryRunning = DataDynamics.ActiveReports.SummaryRunning.Group;
            this.wSumCardCashRollC.SummaryType = DataDynamics.ActiveReports.SummaryType.SubTotal;
            this.wSumCardCashRollC.Text = "Sum(wCashRoll)";
            this.wSumCardCashRollC.Top = 0F;
            this.wSumCardCashRollC.Width = 0.9F;
            // 
            // wSumCardCIOURoll
            // 
            this.wSumCardCIOURoll.DataField = "wCIOURoll";
            this.wSumCardCIOURoll.Height = 0.2F;
            this.wSumCardCIOURoll.Left = 4.804F;
            this.wSumCardCIOURoll.Name = "wSumCardCIOURoll";
            this.wSumCardCIOURoll.OutputFormat = "#,##0.####";
            this.wSumCardCIOURoll.Style = "font-family: PMingLiU; text-align: right";
            this.wSumCardCIOURoll.SummaryGroup = "groupHeader2";
            this.wSumCardCIOURoll.SummaryRunning = DataDynamics.ActiveReports.SummaryRunning.Group;
            this.wSumCardCIOURoll.SummaryType = DataDynamics.ActiveReports.SummaryType.SubTotal;
            this.wSumCardCIOURoll.Text = "Sum(wCIOURoll)";
            this.wSumCardCIOURoll.Top = 0F;
            this.wSumCardCIOURoll.Width = 0.9F;
            // 
            // wSumCardIOURoll
            // 
            this.wSumCardIOURoll.DataField = "wIOURoll";
            this.wSumCardIOURoll.Height = 0.2F;
            this.wSumCardIOURoll.Left = 3.904001F;
            this.wSumCardIOURoll.Name = "wSumCardIOURoll";
            this.wSumCardIOURoll.OutputFormat = "#,##0.####";
            this.wSumCardIOURoll.Style = "font-family: PMingLiU; text-align: right";
            this.wSumCardIOURoll.SummaryGroup = "groupHeader2";
            this.wSumCardIOURoll.SummaryRunning = DataDynamics.ActiveReports.SummaryRunning.Group;
            this.wSumCardIOURoll.SummaryType = DataDynamics.ActiveReports.SummaryType.SubTotal;
            this.wSumCardIOURoll.Text = "Sum(wIOURoll)";
            this.wSumCardIOURoll.Top = 0F;
            this.wSumCardIOURoll.Width = 0.9F;
            // 
            // wSumCardCashRollS
            // 
            this.wSumCardCashRollS.DataField = "wCashRollS";
            this.wSumCardCashRollS.Height = 0.2F;
            this.wSumCardCashRollS.Left = 3.004F;
            this.wSumCardCashRollS.Name = "wSumCardCashRollS";
            this.wSumCardCashRollS.OutputFormat = "#,##0.####";
            this.wSumCardCashRollS.Style = "font-family: PMingLiU; text-align: right";
            this.wSumCardCashRollS.SummaryGroup = "groupHeader2";
            this.wSumCardCashRollS.SummaryRunning = DataDynamics.ActiveReports.SummaryRunning.Group;
            this.wSumCardCashRollS.SummaryType = DataDynamics.ActiveReports.SummaryType.SubTotal;
            this.wSumCardCashRollS.Text = "Sum(wCashRollS)";
            this.wSumCardCashRollS.Top = 0F;
            this.wSumCardCashRollS.Width = 0.9F;
            // 
            // lblSubTotal_Card
            // 
            this.lblSubTotal_Card.Height = 0.2F;
            this.lblSubTotal_Card.HyperLink = null;
            this.lblSubTotal_Card.Left = 0.603F;
            this.lblSubTotal_Card.Name = "lblSubTotal_Card";
            this.lblSubTotal_Card.Style = "font-family: PMingLiU; text-align: right";
            this.lblSubTotal_Card.Text = "卡類總計:";
            this.lblSubTotal_Card.Top = 0F;
            this.lblSubTotal_Card.Width = 0.985F;
            // 
            // line7
            // 
            this.line7.AnchorBottom = true;
            this.line7.Height = 0F;
            this.line7.Left = 0.01099998F;
            this.line7.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line7.LineWeight = 1F;
            this.line7.Name = "line7";
            this.line7.Top = 0.2F;
            this.line7.Width = 9.954F;
            this.line7.X1 = 0.01099998F;
            this.line7.X2 = 9.965F;
            this.line7.Y1 = 0.2F;
            this.line7.Y2 = 0.2F;
            // 
            // pSumCard
            // 
            this.pSumCard.DataField = "wSumRoll";
            this.pSumCard.Height = 0.2F;
            this.pSumCard.Left = 6.617F;
            this.pSumCard.Name = "pSumCard";
            this.pSumCard.OutputFormat = "#,##0.####";
            this.pSumCard.Style = "font-family: PMingLiU; text-align: right";
            this.pSumCard.SummaryGroup = "groupHeader2";
            this.pSumCard.SummaryRunning = DataDynamics.ActiveReports.SummaryRunning.Group;
            this.pSumCard.SummaryType = DataDynamics.ActiveReports.SummaryType.SubTotal;
            this.pSumCard.Text = "pSumCard";
            this.pSumCard.Top = 0F;
            this.pSumCard.Width = 0.9000001F;
            // 
            // line29
            // 
            this.line29.AnchorBottom = true;
            this.line29.Height = 0.2F;
            this.line29.Left = 1.588F;
            this.line29.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line29.LineWeight = 1F;
            this.line29.Name = "line29";
            this.line29.Top = 0F;
            this.line29.Width = 0F;
            this.line29.X1 = 1.588F;
            this.line29.X2 = 1.588F;
            this.line29.Y1 = 0F;
            this.line29.Y2 = 0.2F;
            // 
            // line31
            // 
            this.line31.AnchorBottom = true;
            this.line31.Height = 0.2F;
            this.line31.Left = 2.108F;
            this.line31.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line31.LineWeight = 1F;
            this.line31.Name = "line31";
            this.line31.Top = 0F;
            this.line31.Width = 0F;
            this.line31.X1 = 2.108F;
            this.line31.X2 = 2.108F;
            this.line31.Y1 = 0F;
            this.line31.Y2 = 0.2F;
            // 
            // line32
            // 
            this.line32.AnchorBottom = true;
            this.line32.Height = 0.2F;
            this.line32.Left = 3.008F;
            this.line32.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line32.LineWeight = 1F;
            this.line32.Name = "line32";
            this.line32.Top = 0F;
            this.line32.Width = 0F;
            this.line32.X1 = 3.008F;
            this.line32.X2 = 3.008F;
            this.line32.Y1 = 0F;
            this.line32.Y2 = 0.2F;
            // 
            // line33
            // 
            this.line33.AnchorBottom = true;
            this.line33.Height = 0.2F;
            this.line33.Left = 3.908F;
            this.line33.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line33.LineWeight = 1F;
            this.line33.Name = "line33";
            this.line33.Top = 0F;
            this.line33.Width = 0F;
            this.line33.X1 = 3.908F;
            this.line33.X2 = 3.908F;
            this.line33.Y1 = 0F;
            this.line33.Y2 = 0.2F;
            // 
            // line34
            // 
            this.line34.AnchorBottom = true;
            this.line34.Height = 0.2F;
            this.line34.Left = 4.808F;
            this.line34.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line34.LineWeight = 1F;
            this.line34.Name = "line34";
            this.line34.Top = 0F;
            this.line34.Width = 0F;
            this.line34.X1 = 4.808F;
            this.line34.X2 = 4.808F;
            this.line34.Y1 = 0F;
            this.line34.Y2 = 0.2F;
            // 
            // line36
            // 
            this.line36.AnchorBottom = true;
            this.line36.Height = 0.2F;
            this.line36.Left = 5.704F;
            this.line36.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line36.LineWeight = 1F;
            this.line36.Name = "line36";
            this.line36.Top = 0F;
            this.line36.Width = 0F;
            this.line36.X1 = 5.704F;
            this.line36.X2 = 5.704F;
            this.line36.Y1 = 0F;
            this.line36.Y2 = 0.2F;
            // 
            // line38
            // 
            this.line38.AnchorBottom = true;
            this.line38.Height = 0.2F;
            this.line38.Left = 6.607F;
            this.line38.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line38.LineWeight = 1F;
            this.line38.Name = "line38";
            this.line38.Top = 0F;
            this.line38.Width = 0F;
            this.line38.X1 = 6.607F;
            this.line38.X2 = 6.607F;
            this.line38.Y1 = 0F;
            this.line38.Y2 = 0.2F;
            // 
            // line86
            // 
            this.line86.AnchorBottom = true;
            this.line86.Height = 0.2F;
            this.line86.Left = 0F;
            this.line86.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line86.LineWeight = 1F;
            this.line86.Name = "line86";
            this.line86.Top = 0F;
            this.line86.Width = 0F;
            this.line86.X1 = 0F;
            this.line86.X2 = 0F;
            this.line86.Y1 = 0F;
            this.line86.Y2 = 0.2F;
            // 
            // textBox2
            // 
            this.textBox2.DataField = "wCIOURoll";
            this.textBox2.Height = 0.2F;
            this.textBox2.Left = 0.083F;
            this.textBox2.Name = "textBox2";
            this.textBox2.OutputFormat = "#,##0.####";
            this.textBox2.Style = "font-family: PMingLiU; text-align: right";
            this.textBox2.SummaryGroup = "groupHeader2";
            this.textBox2.SummaryRunning = DataDynamics.ActiveReports.SummaryRunning.Group;
            this.textBox2.SummaryType = DataDynamics.ActiveReports.SummaryType.SubTotal;
            this.textBox2.Text = "Sum(wCIOURoll)";
            this.textBox2.Top = 0F;
            this.textBox2.Visible = false;
            this.textBox2.Width = 0.327F;
            // 
            // textBox11
            // 
            this.textBox11.DataField = "wMIOURoll";
            this.textBox11.Height = 0.2F;
            this.textBox11.Left = 5.717F;
            this.textBox11.Name = "textBox11";
            this.textBox11.OutputFormat = "#,##0.####";
            this.textBox11.Style = "font-family: PMingLiU; text-align: right";
            this.textBox11.SummaryGroup = "groupHeader2";
            this.textBox11.SummaryRunning = DataDynamics.ActiveReports.SummaryRunning.Group;
            this.textBox11.SummaryType = DataDynamics.ActiveReports.SummaryType.SubTotal;
            this.textBox11.Text = "Sum(wMIOURoll)";
            this.textBox11.Top = 0F;
            this.textBox11.Width = 0.8760003F;
            // 
            // line16
            // 
            this.line16.AnchorBottom = true;
            this.line16.Height = 0.2F;
            this.line16.Left = 7.517F;
            this.line16.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line16.LineWeight = 1F;
            this.line16.Name = "line16";
            this.line16.Top = 0F;
            this.line16.Width = 0F;
            this.line16.X1 = 7.517F;
            this.line16.X2 = 7.517F;
            this.line16.Y1 = 0F;
            this.line16.Y2 = 0.2F;
            // 
            // line35
            // 
            this.line35.AnchorBottom = true;
            this.line35.Height = 0.2F;
            this.line35.Left = 8.417001F;
            this.line35.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line35.LineWeight = 1F;
            this.line35.Name = "line35";
            this.line35.Top = 0F;
            this.line35.Width = 0F;
            this.line35.X1 = 8.417001F;
            this.line35.X2 = 8.417001F;
            this.line35.Y1 = 0F;
            this.line35.Y2 = 0.2F;
            // 
            // reportHeader1
            // 
            this.reportHeader1.Height = 0F;
            this.reportHeader1.Name = "reportHeader1";
            // 
            // reportFooter1
            // 
            this.reportFooter1.Controls.AddRange(new DataDynamics.ActiveReports.ARControl[] {
            this.wSumTotalCIOURoll,
            this.textBox18,
            this.wSumTotalIOURoll,
            this.wSumTotalCashRollC,
            this.wSumTotalCashRollS,
            this.lblGrandTotal,
            this.pSumTotal,
            this.line50,
            this.line51,
            this.line52,
            this.line53,
            this.line54,
            this.line55,
            this.line56,
            this.line57,
            this.line58,
            this.line27,
            this.line40});
            this.reportFooter1.Height = 0.2F;
            this.reportFooter1.Name = "reportFooter1";
            this.reportFooter1.Format += new System.EventHandler(this.reportFooter1_Format);
            // 
            // wSumTotalCIOURoll
            // 
            this.wSumTotalCIOURoll.Border.BottomColor = System.Drawing.Color.LightGray;
            this.wSumTotalCIOURoll.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.wSumTotalCIOURoll.Border.LeftColor = System.Drawing.Color.LightGray;
            this.wSumTotalCIOURoll.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.wSumTotalCIOURoll.Border.RightColor = System.Drawing.Color.LightGray;
            this.wSumTotalCIOURoll.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.wSumTotalCIOURoll.DataField = "wCIOURoll";
            this.wSumTotalCIOURoll.Height = 0.2F;
            this.wSumTotalCIOURoll.Left = 4.804F;
            this.wSumTotalCIOURoll.Name = "wSumTotalCIOURoll";
            this.wSumTotalCIOURoll.OutputFormat = "#,##0.####";
            this.wSumTotalCIOURoll.Style = "font-family: PMingLiU; text-align: right";
            this.wSumTotalCIOURoll.SummaryRunning = DataDynamics.ActiveReports.SummaryRunning.All;
            this.wSumTotalCIOURoll.SummaryType = DataDynamics.ActiveReports.SummaryType.GrandTotal;
            this.wSumTotalCIOURoll.Text = "Sum(wCIOURoll)";
            this.wSumTotalCIOURoll.Top = 0F;
            this.wSumTotalCIOURoll.Width = 0.9F;
            // 
            // textBox18
            // 
            this.textBox18.Border.BottomColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.textBox18.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox18.Border.LeftColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.textBox18.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox18.Border.RightColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.textBox18.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox18.DataField = "wMIOURoll";
            this.textBox18.Height = 0.2F;
            this.textBox18.Left = 5.707F;
            this.textBox18.Name = "textBox18";
            this.textBox18.OutputFormat = "#,##0.####";
            this.textBox18.Style = "font-family: PMingLiU; text-align: right";
            this.textBox18.SummaryRunning = DataDynamics.ActiveReports.SummaryRunning.All;
            this.textBox18.SummaryType = DataDynamics.ActiveReports.SummaryType.GrandTotal;
            this.textBox18.Text = "Sum(wMIOURoll)";
            this.textBox18.Top = 0F;
            this.textBox18.Width = 0.8860005F;
            // 
            // wSumTotalIOURoll
            // 
            this.wSumTotalIOURoll.Border.BottomColor = System.Drawing.Color.LightGray;
            this.wSumTotalIOURoll.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.wSumTotalIOURoll.Border.LeftColor = System.Drawing.Color.LightGray;
            this.wSumTotalIOURoll.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.wSumTotalIOURoll.Border.RightColor = System.Drawing.Color.LightGray;
            this.wSumTotalIOURoll.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.wSumTotalIOURoll.DataField = "wIOURoll";
            this.wSumTotalIOURoll.Height = 0.2F;
            this.wSumTotalIOURoll.Left = 3.908F;
            this.wSumTotalIOURoll.Name = "wSumTotalIOURoll";
            this.wSumTotalIOURoll.OutputFormat = "#,##0.####";
            this.wSumTotalIOURoll.Style = "font-family: PMingLiU; text-align: right";
            this.wSumTotalIOURoll.SummaryRunning = DataDynamics.ActiveReports.SummaryRunning.All;
            this.wSumTotalIOURoll.SummaryType = DataDynamics.ActiveReports.SummaryType.GrandTotal;
            this.wSumTotalIOURoll.Text = "Sum(wIOURoll)";
            this.wSumTotalIOURoll.Top = 0F;
            this.wSumTotalIOURoll.Width = 0.9F;
            // 
            // wSumTotalCashRollC
            // 
            this.wSumTotalCashRollC.Border.BottomColor = System.Drawing.Color.LightGray;
            this.wSumTotalCashRollC.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.wSumTotalCashRollC.Border.LeftColor = System.Drawing.Color.LightGray;
            this.wSumTotalCashRollC.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.wSumTotalCashRollC.Border.RightColor = System.Drawing.Color.LightGray;
            this.wSumTotalCashRollC.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.wSumTotalCashRollC.DataField = "wCashRollC";
            this.wSumTotalCashRollC.Height = 0.2F;
            this.wSumTotalCashRollC.Left = 2.108F;
            this.wSumTotalCashRollC.Name = "wSumTotalCashRollC";
            this.wSumTotalCashRollC.OutputFormat = "#,##0.####";
            this.wSumTotalCashRollC.Style = "font-family: PMingLiU; text-align: right";
            this.wSumTotalCashRollC.SummaryRunning = DataDynamics.ActiveReports.SummaryRunning.All;
            this.wSumTotalCashRollC.SummaryType = DataDynamics.ActiveReports.SummaryType.GrandTotal;
            this.wSumTotalCashRollC.Text = "Sum(wCashRoll)";
            this.wSumTotalCashRollC.Top = 0F;
            this.wSumTotalCashRollC.Width = 0.9000001F;
            // 
            // wSumTotalCashRollS
            // 
            this.wSumTotalCashRollS.Border.BottomColor = System.Drawing.Color.LightGray;
            this.wSumTotalCashRollS.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.wSumTotalCashRollS.Border.LeftColor = System.Drawing.Color.LightGray;
            this.wSumTotalCashRollS.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.wSumTotalCashRollS.Border.RightColor = System.Drawing.Color.LightGray;
            this.wSumTotalCashRollS.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.wSumTotalCashRollS.DataField = "wCashRollS";
            this.wSumTotalCashRollS.Height = 0.2F;
            this.wSumTotalCashRollS.Left = 3.004F;
            this.wSumTotalCashRollS.Name = "wSumTotalCashRollS";
            this.wSumTotalCashRollS.OutputFormat = "#,##0.####";
            this.wSumTotalCashRollS.Style = "font-family: PMingLiU; text-align: right";
            this.wSumTotalCashRollS.SummaryRunning = DataDynamics.ActiveReports.SummaryRunning.All;
            this.wSumTotalCashRollS.SummaryType = DataDynamics.ActiveReports.SummaryType.GrandTotal;
            this.wSumTotalCashRollS.Text = "Sum(wCashRollS)";
            this.wSumTotalCashRollS.Top = 0F;
            this.wSumTotalCashRollS.Width = 0.9F;
            // 
            // lblGrandTotal
            // 
            this.lblGrandTotal.Height = 0.2F;
            this.lblGrandTotal.HyperLink = null;
            this.lblGrandTotal.Left = 0.596F;
            this.lblGrandTotal.Name = "lblGrandTotal";
            this.lblGrandTotal.Style = "font-family: PMingLiU; text-align: right";
            this.lblGrandTotal.Text = "總計:";
            this.lblGrandTotal.Top = 0F;
            this.lblGrandTotal.Width = 0.992F;
            // 
            // pSumTotal
            // 
            this.pSumTotal.DataField = "wSumRoll";
            this.pSumTotal.Height = 0.2F;
            this.pSumTotal.Left = 6.617F;
            this.pSumTotal.Name = "pSumTotal";
            this.pSumTotal.OutputFormat = "#,##0.####";
            this.pSumTotal.Style = "font-family: PMingLiU; text-align: right";
            this.pSumTotal.SummaryRunning = DataDynamics.ActiveReports.SummaryRunning.All;
            this.pSumTotal.SummaryType = DataDynamics.ActiveReports.SummaryType.GrandTotal;
            this.pSumTotal.Text = "pSumTotal";
            this.pSumTotal.Top = 0F;
            this.pSumTotal.Width = 0.9000001F;
            // 
            // line50
            // 
            this.line50.AnchorBottom = true;
            this.line50.Height = 0.2F;
            this.line50.Left = 0F;
            this.line50.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line50.LineWeight = 1F;
            this.line50.Name = "line50";
            this.line50.Top = 0F;
            this.line50.Width = 0F;
            this.line50.X1 = 0F;
            this.line50.X2 = 0F;
            this.line50.Y1 = 0F;
            this.line50.Y2 = 0.2F;
            // 
            // line51
            // 
            this.line51.AnchorBottom = true;
            this.line51.Height = 0.2F;
            this.line51.Left = 1.588F;
            this.line51.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line51.LineWeight = 1F;
            this.line51.Name = "line51";
            this.line51.Top = 0F;
            this.line51.Width = 0F;
            this.line51.X1 = 1.588F;
            this.line51.X2 = 1.588F;
            this.line51.Y1 = 0F;
            this.line51.Y2 = 0.2F;
            // 
            // line52
            // 
            this.line52.AnchorBottom = true;
            this.line52.Height = 0.0125F;
            this.line52.Left = 0F;
            this.line52.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line52.LineWeight = 1F;
            this.line52.Name = "line52";
            this.line52.Top = 0.1875F;
            this.line52.Width = 9.965F;
            this.line52.X1 = 0F;
            this.line52.X2 = 9.965F;
            this.line52.Y1 = 0.1875F;
            this.line52.Y2 = 0.2F;
            // 
            // line53
            // 
            this.line53.AnchorBottom = true;
            this.line53.Height = 0.2F;
            this.line53.Left = 2.104F;
            this.line53.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line53.LineWeight = 1F;
            this.line53.Name = "line53";
            this.line53.Top = 0F;
            this.line53.Width = 0F;
            this.line53.X1 = 2.104F;
            this.line53.X2 = 2.104F;
            this.line53.Y1 = 0F;
            this.line53.Y2 = 0.2F;
            // 
            // line54
            // 
            this.line54.AnchorBottom = true;
            this.line54.Height = 0.2F;
            this.line54.Left = 3.004F;
            this.line54.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line54.LineWeight = 1F;
            this.line54.Name = "line54";
            this.line54.Top = 0F;
            this.line54.Width = 0F;
            this.line54.X1 = 3.004F;
            this.line54.X2 = 3.004F;
            this.line54.Y1 = 0F;
            this.line54.Y2 = 0.2F;
            // 
            // line55
            // 
            this.line55.AnchorBottom = true;
            this.line55.Height = 0.2F;
            this.line55.Left = 3.904F;
            this.line55.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line55.LineWeight = 1F;
            this.line55.Name = "line55";
            this.line55.Top = 0F;
            this.line55.Width = 0F;
            this.line55.X1 = 3.904F;
            this.line55.X2 = 3.904F;
            this.line55.Y1 = 0F;
            this.line55.Y2 = 0.2F;
            // 
            // line56
            // 
            this.line56.AnchorBottom = true;
            this.line56.Height = 0.2F;
            this.line56.Left = 4.808F;
            this.line56.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line56.LineWeight = 1F;
            this.line56.Name = "line56";
            this.line56.Top = 0F;
            this.line56.Width = 0F;
            this.line56.X1 = 4.808F;
            this.line56.X2 = 4.808F;
            this.line56.Y1 = 0F;
            this.line56.Y2 = 0.2F;
            // 
            // line57
            // 
            this.line57.AnchorBottom = true;
            this.line57.Height = 0.2F;
            this.line57.Left = 5.704F;
            this.line57.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line57.LineWeight = 1F;
            this.line57.Name = "line57";
            this.line57.Top = 0F;
            this.line57.Width = 0F;
            this.line57.X1 = 5.704F;
            this.line57.X2 = 5.704F;
            this.line57.Y1 = 0F;
            this.line57.Y2 = 0.2F;
            // 
            // line58
            // 
            this.line58.AnchorBottom = true;
            this.line58.Height = 0.2F;
            this.line58.Left = 6.607F;
            this.line58.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line58.LineWeight = 1F;
            this.line58.Name = "line58";
            this.line58.Top = 0F;
            this.line58.Width = 0F;
            this.line58.X1 = 6.607F;
            this.line58.X2 = 6.607F;
            this.line58.Y1 = 0F;
            this.line58.Y2 = 0.2F;
            // 
            // line27
            // 
            this.line27.AnchorBottom = true;
            this.line27.Height = 0.2F;
            this.line27.Left = 7.517F;
            this.line27.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line27.LineWeight = 1F;
            this.line27.Name = "line27";
            this.line27.Top = 0F;
            this.line27.Width = 0F;
            this.line27.X1 = 7.517F;
            this.line27.X2 = 7.517F;
            this.line27.Y1 = 0F;
            this.line27.Y2 = 0.2F;
            // 
            // line40
            // 
            this.line40.AnchorBottom = true;
            this.line40.Height = 0.2F;
            this.line40.Left = 8.417001F;
            this.line40.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line40.LineWeight = 1F;
            this.line40.Name = "line40";
            this.line40.Top = 0F;
            this.line40.Width = 0F;
            this.line40.X1 = 8.417001F;
            this.line40.X2 = 8.417001F;
            this.line40.Y1 = 0F;
            this.line40.Y2 = 0.2F;
            // 
            // groupHeader3
            // 
            this.groupHeader3.Controls.AddRange(new DataDynamics.ActiveReports.ARControl[] {
            this.wDate,
            this.line6,
            this.line9,
            this.line10,
            this.line11,
            this.line12,
            this.line13,
            this.line14,
            this.line15,
            this.line83,
            this.line3});
            this.groupHeader3.DataField = "wDate";
            this.groupHeader3.Height = 0.2104167F;
            this.groupHeader3.Name = "groupHeader3";
            // 
            // line15
            // 
            this.line15.AnchorBottom = true;
            this.line15.Height = 0.2F;
            this.line15.Left = 7.517F;
            this.line15.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line15.LineWeight = 1F;
            this.line15.Name = "line15";
            this.line15.Top = 0F;
            this.line15.Width = 0F;
            this.line15.X1 = 7.517F;
            this.line15.X2 = 7.517F;
            this.line15.Y1 = 0F;
            this.line15.Y2 = 0.2F;
            // 
            // line3
            // 
            this.line3.AnchorBottom = true;
            this.line3.Height = 0.2F;
            this.line3.Left = 8.417001F;
            this.line3.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line3.LineWeight = 1F;
            this.line3.Name = "line3";
            this.line3.Top = 0F;
            this.line3.Width = 0F;
            this.line3.X1 = 8.417001F;
            this.line3.X2 = 8.417001F;
            this.line3.Y1 = 0F;
            this.line3.Y2 = 0.2F;
            // 
            // groupFooter3
            // 
            this.groupFooter3.Controls.AddRange(new DataDynamics.ActiveReports.ARControl[] {
            this.lblSubTotal_Daily,
            this.textBox7,
            this.textBox8,
            this.textBox9,
            this.wSumCashRoll,
            this.line61,
            this.pSumDay,
            this.line63,
            this.line64,
            this.line65,
            this.line66,
            this.line67,
            this.line68,
            this.line69,
            this.line85,
            this.line1,
            this.textBox3,
            this.line30});
            this.groupFooter3.Height = 0.2020833F;
            this.groupFooter3.Name = "groupFooter3";
            this.groupFooter3.Format += new System.EventHandler(this.groupFooter3_Format);
            // 
            // lblSubTotal_Daily
            // 
            this.lblSubTotal_Daily.Height = 0.2F;
            this.lblSubTotal_Daily.HyperLink = null;
            this.lblSubTotal_Daily.Left = 0.6030001F;
            this.lblSubTotal_Daily.Name = "lblSubTotal_Daily";
            this.lblSubTotal_Daily.Style = "font-family: PMingLiU; text-align: right";
            this.lblSubTotal_Daily.Text = "日總計:";
            this.lblSubTotal_Daily.Top = 0F;
            this.lblSubTotal_Daily.Width = 0.985F;
            // 
            // textBox7
            // 
            this.textBox7.DataField = "wCIOURoll";
            this.textBox7.Height = 0.2F;
            this.textBox7.Left = 4.804F;
            this.textBox7.Name = "textBox7";
            this.textBox7.OutputFormat = "#,##0.####";
            this.textBox7.Style = "font-family: PMingLiU; text-align: right";
            this.textBox7.SummaryGroup = "groupHeader3";
            this.textBox7.SummaryRunning = DataDynamics.ActiveReports.SummaryRunning.Group;
            this.textBox7.SummaryType = DataDynamics.ActiveReports.SummaryType.SubTotal;
            this.textBox7.Text = "Sum(wCIOURoll)";
            this.textBox7.Top = 0F;
            this.textBox7.Width = 0.9F;
            // 
            // textBox8
            // 
            this.textBox8.DataField = "wIOURoll";
            this.textBox8.Height = 0.2F;
            this.textBox8.Left = 3.904001F;
            this.textBox8.Name = "textBox8";
            this.textBox8.OutputFormat = "#,##0.####";
            this.textBox8.Style = "font-family: PMingLiU; text-align: right";
            this.textBox8.SummaryGroup = "groupHeader3";
            this.textBox8.SummaryRunning = DataDynamics.ActiveReports.SummaryRunning.Group;
            this.textBox8.SummaryType = DataDynamics.ActiveReports.SummaryType.SubTotal;
            this.textBox8.Text = "Sum(wIOURoll)";
            this.textBox8.Top = 0F;
            this.textBox8.Width = 0.9F;
            // 
            // textBox9
            // 
            this.textBox9.DataField = "wCashRollS";
            this.textBox9.Height = 0.2F;
            this.textBox9.Left = 3.004F;
            this.textBox9.Name = "textBox9";
            this.textBox9.OutputFormat = "#,##0.####";
            this.textBox9.Style = "font-family: PMingLiU; text-align: right";
            this.textBox9.SummaryGroup = "groupHeader3";
            this.textBox9.SummaryRunning = DataDynamics.ActiveReports.SummaryRunning.Group;
            this.textBox9.SummaryType = DataDynamics.ActiveReports.SummaryType.SubTotal;
            this.textBox9.Text = "Sum(wCashRollS)";
            this.textBox9.Top = 0F;
            this.textBox9.Width = 0.9F;
            // 
            // wSumCashRoll
            // 
            this.wSumCashRoll.DataField = "wCashRollC";
            this.wSumCashRoll.Height = 0.2F;
            this.wSumCashRoll.Left = 2.104F;
            this.wSumCashRoll.Name = "wSumCashRoll";
            this.wSumCashRoll.OutputFormat = "#,##0.####";
            this.wSumCashRoll.Style = "font-family: PMingLiU; text-align: right";
            this.wSumCashRoll.SummaryGroup = "groupHeader3";
            this.wSumCashRoll.SummaryRunning = DataDynamics.ActiveReports.SummaryRunning.Group;
            this.wSumCashRoll.SummaryType = DataDynamics.ActiveReports.SummaryType.SubTotal;
            this.wSumCashRoll.Text = "Sum(wCashRoll)";
            this.wSumCashRoll.Top = 0F;
            this.wSumCashRoll.Width = 0.9F;
            // 
            // line61
            // 
            this.line61.AnchorBottom = true;
            this.line61.Height = 0F;
            this.line61.Left = 0.01099998F;
            this.line61.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line61.LineWeight = 1F;
            this.line61.Name = "line61";
            this.line61.Top = 0.2F;
            this.line61.Width = 9.954F;
            this.line61.X1 = 0.01099998F;
            this.line61.X2 = 9.965F;
            this.line61.Y1 = 0.2F;
            this.line61.Y2 = 0.2F;
            // 
            // pSumDay
            // 
            this.pSumDay.DataField = "wSumRoll";
            this.pSumDay.Height = 0.2F;
            this.pSumDay.Left = 6.617F;
            this.pSumDay.Name = "pSumDay";
            this.pSumDay.OutputFormat = "#,##0.####";
            this.pSumDay.Style = "font-family: PMingLiU; text-align: right";
            this.pSumDay.SummaryGroup = "groupHeader3";
            this.pSumDay.SummaryRunning = DataDynamics.ActiveReports.SummaryRunning.Group;
            this.pSumDay.SummaryType = DataDynamics.ActiveReports.SummaryType.SubTotal;
            this.pSumDay.Text = "pSumDay";
            this.pSumDay.Top = 0F;
            this.pSumDay.Width = 0.9F;
            // 
            // line63
            // 
            this.line63.AnchorBottom = true;
            this.line63.Height = 0.2F;
            this.line63.Left = 1.588F;
            this.line63.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line63.LineWeight = 1F;
            this.line63.Name = "line63";
            this.line63.Top = 0F;
            this.line63.Width = 0F;
            this.line63.X1 = 1.588F;
            this.line63.X2 = 1.588F;
            this.line63.Y1 = 0F;
            this.line63.Y2 = 0.2F;
            // 
            // line64
            // 
            this.line64.AnchorBottom = true;
            this.line64.Height = 0.2F;
            this.line64.Left = 2.108F;
            this.line64.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line64.LineWeight = 1F;
            this.line64.Name = "line64";
            this.line64.Top = 0F;
            this.line64.Width = 0F;
            this.line64.X1 = 2.108F;
            this.line64.X2 = 2.108F;
            this.line64.Y1 = 0F;
            this.line64.Y2 = 0.2F;
            // 
            // line65
            // 
            this.line65.AnchorBottom = true;
            this.line65.Height = 0.2F;
            this.line65.Left = 3.008F;
            this.line65.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line65.LineWeight = 1F;
            this.line65.Name = "line65";
            this.line65.Top = 0F;
            this.line65.Width = 0F;
            this.line65.X1 = 3.008F;
            this.line65.X2 = 3.008F;
            this.line65.Y1 = 0F;
            this.line65.Y2 = 0.2F;
            // 
            // line66
            // 
            this.line66.AnchorBottom = true;
            this.line66.Height = 0.2F;
            this.line66.Left = 3.908F;
            this.line66.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line66.LineWeight = 1F;
            this.line66.Name = "line66";
            this.line66.Top = 0F;
            this.line66.Width = 0F;
            this.line66.X1 = 3.908F;
            this.line66.X2 = 3.908F;
            this.line66.Y1 = 0F;
            this.line66.Y2 = 0.2F;
            // 
            // line67
            // 
            this.line67.AnchorBottom = true;
            this.line67.Height = 0.2F;
            this.line67.Left = 4.808F;
            this.line67.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line67.LineWeight = 1F;
            this.line67.Name = "line67";
            this.line67.Top = 0F;
            this.line67.Width = 0F;
            this.line67.X1 = 4.808F;
            this.line67.X2 = 4.808F;
            this.line67.Y1 = 0F;
            this.line67.Y2 = 0.2F;
            // 
            // line68
            // 
            this.line68.AnchorBottom = true;
            this.line68.Height = 0.2F;
            this.line68.Left = 5.704F;
            this.line68.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line68.LineWeight = 1F;
            this.line68.Name = "line68";
            this.line68.Top = 0.005F;
            this.line68.Width = 0F;
            this.line68.X1 = 5.704F;
            this.line68.X2 = 5.704F;
            this.line68.Y1 = 0.005F;
            this.line68.Y2 = 0.205F;
            // 
            // line69
            // 
            this.line69.AnchorBottom = true;
            this.line69.Height = 0.2F;
            this.line69.Left = 6.607F;
            this.line69.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line69.LineWeight = 1F;
            this.line69.Name = "line69";
            this.line69.Top = 0F;
            this.line69.Width = 0F;
            this.line69.X1 = 6.607F;
            this.line69.X2 = 6.607F;
            this.line69.Y1 = 0F;
            this.line69.Y2 = 0.2F;
            // 
            // line85
            // 
            this.line85.AnchorBottom = true;
            this.line85.Height = 0.2F;
            this.line85.Left = 0F;
            this.line85.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line85.LineWeight = 1F;
            this.line85.Name = "line85";
            this.line85.Top = 0F;
            this.line85.Width = 0F;
            this.line85.X1 = 0F;
            this.line85.X2 = 0F;
            this.line85.Y1 = 0F;
            this.line85.Y2 = 0.2F;
            // 
            // line1
            // 
            this.line1.AnchorBottom = true;
            this.line1.Height = 0.2F;
            this.line1.Left = 7.517F;
            this.line1.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line1.LineWeight = 1F;
            this.line1.Name = "line1";
            this.line1.Top = 0.005000001F;
            this.line1.Width = 0F;
            this.line1.X1 = 7.517F;
            this.line1.X2 = 7.517F;
            this.line1.Y1 = 0.005000001F;
            this.line1.Y2 = 0.205F;
            // 
            // textBox3
            // 
            this.textBox3.DataField = "wMIOURoll";
            this.textBox3.Height = 0.2F;
            this.textBox3.Left = 5.717F;
            this.textBox3.Name = "textBox3";
            this.textBox3.OutputFormat = "#,##0.####";
            this.textBox3.Style = "font-family: PMingLiU; text-align: right";
            this.textBox3.SummaryGroup = "groupHeader3";
            this.textBox3.SummaryRunning = DataDynamics.ActiveReports.SummaryRunning.Group;
            this.textBox3.SummaryType = DataDynamics.ActiveReports.SummaryType.SubTotal;
            this.textBox3.Text = "Sum(wMIOURoll)";
            this.textBox3.Top = 0F;
            this.textBox3.Width = 0.9000001F;
            // 
            // line30
            // 
            this.line30.AnchorBottom = true;
            this.line30.Height = 0.2F;
            this.line30.Left = 8.417001F;
            this.line30.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line30.LineWeight = 1F;
            this.line30.Name = "line30";
            this.line30.Top = 0F;
            this.line30.Width = 0F;
            this.line30.X1 = 8.417001F;
            this.line30.X2 = 8.417001F;
            this.line30.Y1 = 0F;
            this.line30.Y2 = 0.2F;
            // 
            // label1
            // 
            this.label1.DataField = "=param:pInterCompany";
            this.label1.Height = 0.242F;
            this.label1.HyperLink = null;
            this.label1.Left = 0.018F;
            this.label1.Name = "label1";
            this.label1.Style = "font-family: PMingLiU; font-size: 14pt; font-weight: bold; text-align: center";
            this.label1.Text = "[@pInterCompany]";
            this.label1.Top = 0.32F;
            this.label1.Width = 8.863F;
            // 
            // AtRptRolling2
            // 
            this.PageSettings.PaperHeight = 11F;
            this.PageSettings.PaperWidth = 8.5F;
            this.PrintWidth = 9.965001F;
            this.Sections.Add(this.reportHeader1);
            this.Sections.Add(this.pageHeader);
            this.Sections.Add(this.groupHeader1);
            this.Sections.Add(this.groupHeader2);
            this.Sections.Add(this.groupHeader3);
            this.Sections.Add(this.detail);
            this.Sections.Add(this.groupFooter3);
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
            this.ReportStart += new System.EventHandler(this.AtRptRolling2_ReportStart);
            ((System.ComponentModel.ISupportInitialize)(this.lblTitle)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbDate)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbCompany)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.pDate)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.pCompanies)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.lblPrintDate)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.lblPage)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.reportInfo2)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.reportInfo1)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.lblDate)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbAgent)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.pAgent)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.lblCapital)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.lblCIOU)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.lblIOU)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.lblTotal)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.lblCash)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.lblRemark)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.lblCardCode)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtPrtDateTime)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtPrintedSite)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.lblPrintedSite)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbTypeGrp)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox13)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.lblChipCode)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox14)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.lblCurrCode)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox15)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbChipType)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox17)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbPlayType)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox19)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.lblMIOU)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.lblShowType)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wSumRoll)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox4)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox5)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox6)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox10)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox12)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wSetType)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox1)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wRemark)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wShowType)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wDate)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wCardCode)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wSumAgentCashRollC)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wSumAgentIOURoll)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wSumAgentCIOURoll)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wSumAgentCashRollS)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.lblSubTotal_Agent)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.pSumAgent)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox16)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wSumCardCashRollC)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wSumCardCIOURoll)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wSumCardIOURoll)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wSumCardCashRollS)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.lblSubTotal_Card)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.pSumCard)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox2)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox11)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wSumTotalCIOURoll)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox18)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wSumTotalIOURoll)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wSumTotalCashRollC)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wSumTotalCashRollS)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.lblGrandTotal)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.pSumTotal)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.lblSubTotal_Daily)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox7)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox8)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox9)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wSumCashRoll)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.pSumDay)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox3)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label1)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this)).EndInit();

        }
        #endregion

        private DataDynamics.ActiveReports.Label lblTitle;
        private DataDynamics.ActiveReports.TextBox tbDate;
        private DataDynamics.ActiveReports.TextBox tbCompany;
        private DataDynamics.ActiveReports.TextBox pDate;
        private DataDynamics.ActiveReports.TextBox pCompanies;
        private DataDynamics.ActiveReports.Label lblPrintDate;
        private DataDynamics.ActiveReports.Label lblPage;
        private DataDynamics.ActiveReports.ReportInfo reportInfo2;
        private DataDynamics.ActiveReports.ReportInfo reportInfo1;
        private DataDynamics.ActiveReports.GroupHeader groupHeader1;
        private DataDynamics.ActiveReports.GroupFooter groupFooter1;
        private DataDynamics.ActiveReports.Label lblCash;
        private DataDynamics.ActiveReports.Label lblIOU;
        private DataDynamics.ActiveReports.Label lblCIOU;
        private DataDynamics.ActiveReports.TextBox textBox4;
        private DataDynamics.ActiveReports.TextBox textBox5;
        private DataDynamics.ActiveReports.TextBox textBox6;
        private DataDynamics.ActiveReports.TextBox wDate;
        private DataDynamics.ActiveReports.TextBox wSumAgentCashRollC;
        private DataDynamics.ActiveReports.TextBox wSumAgentIOURoll;
        private DataDynamics.ActiveReports.TextBox wSumAgentCIOURoll;
        private DataDynamics.ActiveReports.Line line8;
        private DataDynamics.ActiveReports.TextBox textBox10;
        private DataDynamics.ActiveReports.Label lblCapital;
        private DataDynamics.ActiveReports.TextBox wSumAgentCashRollS;
        private DataDynamics.ActiveReports.Line line37;
        private DataDynamics.ActiveReports.Label lblDate;
        private DataDynamics.ActiveReports.GroupHeader groupHeader2;
        private DataDynamics.ActiveReports.GroupFooter groupFooter2;
        private DataDynamics.ActiveReports.Label lblSubTotal_Card;
        private DataDynamics.ActiveReports.TextBox textBox12;
        private DataDynamics.ActiveReports.Line line4;
        private DataDynamics.ActiveReports.TextBox wSumCardCashRollC;
        private DataDynamics.ActiveReports.TextBox wSumCardCIOURoll;
        private DataDynamics.ActiveReports.TextBox wSumCardIOURoll;
        private DataDynamics.ActiveReports.TextBox wSumCardCashRollS;
        private DataDynamics.ActiveReports.ReportHeader reportHeader1;
        private DataDynamics.ActiveReports.ReportFooter reportFooter1;
        private DataDynamics.ActiveReports.TextBox wSumTotalIOURoll;
        private DataDynamics.ActiveReports.TextBox wSumTotalCashRollC;
        private DataDynamics.ActiveReports.TextBox wSumTotalCashRollS;
        private DataDynamics.ActiveReports.TextBox wSumTotalCIOURoll;
        private DataDynamics.ActiveReports.Label lblSubTotal_Agent;
        private DataDynamics.ActiveReports.Line line7;
        private DataDynamics.ActiveReports.Label lblGrandTotal;
        private DataDynamics.ActiveReports.TextBox tbAgent;
        private DataDynamics.ActiveReports.TextBox pAgent;
        private DataDynamics.ActiveReports.TextBox wSumRoll;
        private DataDynamics.ActiveReports.Label lblTotal;
        private DataDynamics.ActiveReports.TextBox pSumCard;
        private DataDynamics.ActiveReports.TextBox pSumAgent;
        private DataDynamics.ActiveReports.TextBox pSumTotal;
        private DataDynamics.ActiveReports.Line line21;
        private DataDynamics.ActiveReports.Label lblRemark;
        private DataDynamics.ActiveReports.TextBox wSetType;
        private DataDynamics.ActiveReports.Line line18;
        private DataDynamics.ActiveReports.Line line19;
        private DataDynamics.ActiveReports.Line line20;
        private DataDynamics.ActiveReports.Line line22;
        private DataDynamics.ActiveReports.Line line23;
        private DataDynamics.ActiveReports.Line line24;
        private DataDynamics.ActiveReports.Line line25;
        private DataDynamics.ActiveReports.Line line42;
        private DataDynamics.ActiveReports.Line line43;
        private DataDynamics.ActiveReports.Line line44;
        private DataDynamics.ActiveReports.Line line45;
        private DataDynamics.ActiveReports.Line line46;
        private DataDynamics.ActiveReports.Line line47;
        private DataDynamics.ActiveReports.Line line6;
        private DataDynamics.ActiveReports.Line line9;
        private DataDynamics.ActiveReports.Line line10;
        private DataDynamics.ActiveReports.Line line11;
        private DataDynamics.ActiveReports.Line line12;
        private DataDynamics.ActiveReports.Line line13;
        private DataDynamics.ActiveReports.Line line14;
        private DataDynamics.ActiveReports.Line line29;
        private DataDynamics.ActiveReports.Line line31;
        private DataDynamics.ActiveReports.Line line32;
        private DataDynamics.ActiveReports.Line line33;
        private DataDynamics.ActiveReports.Line line34;
        private DataDynamics.ActiveReports.Line line36;
        private DataDynamics.ActiveReports.Line line38;
        private DataDynamics.ActiveReports.Line line50;
        private DataDynamics.ActiveReports.Line line51;
        private DataDynamics.ActiveReports.Line line52;
        private DataDynamics.ActiveReports.Line line53;
        private DataDynamics.ActiveReports.Line line54;
        private DataDynamics.ActiveReports.Line line55;
        private DataDynamics.ActiveReports.Line line56;
        private DataDynamics.ActiveReports.Line line58;
        private DataDynamics.ActiveReports.Label lblCardCode;
        private DataDynamics.ActiveReports.GroupHeader groupHeader3;
        private DataDynamics.ActiveReports.GroupFooter groupFooter3;
        private DataDynamics.ActiveReports.Label lblSubTotal_Daily;
        private DataDynamics.ActiveReports.TextBox textBox7;
        private DataDynamics.ActiveReports.TextBox textBox8;
        private DataDynamics.ActiveReports.TextBox textBox9;
        private DataDynamics.ActiveReports.TextBox wSumCashRoll;
        private DataDynamics.ActiveReports.Line line61;
        private DataDynamics.ActiveReports.TextBox pSumDay;
        private DataDynamics.ActiveReports.Line line63;
        private DataDynamics.ActiveReports.Line line64;
        private DataDynamics.ActiveReports.Line line65;
        private DataDynamics.ActiveReports.Line line66;
        private DataDynamics.ActiveReports.Line line67;
        private DataDynamics.ActiveReports.Line line68;
        private DataDynamics.ActiveReports.Line line69;
        private DataDynamics.ActiveReports.TextBox wCardCode;
        private DataDynamics.ActiveReports.Line line72;
        private DataDynamics.ActiveReports.Line line73;
        private DataDynamics.ActiveReports.Line line74;
        private DataDynamics.ActiveReports.Line line75;
        private DataDynamics.ActiveReports.Line line76;
        private DataDynamics.ActiveReports.Line line77;
        private DataDynamics.ActiveReports.Line line78;
        private DataDynamics.ActiveReports.Line line81;
        private DataDynamics.ActiveReports.Line line84;
        private DataDynamics.ActiveReports.Line line82;
        private DataDynamics.ActiveReports.Line line87;
        private DataDynamics.ActiveReports.Line line83;
        private DataDynamics.ActiveReports.Line line86;
        private DataDynamics.ActiveReports.Line line85;
        private DataDynamics.ActiveReports.Line line5;
        private DataDynamics.ActiveReports.TextBox wRemark;
        private DataDynamics.ActiveReports.Line line26;
        private DataDynamics.ActiveReports.Line line79;
        private DataDynamics.ActiveReports.Line line15;
        private DataDynamics.ActiveReports.CrossSectionLine crossSectionLine1;
        private DataDynamics.ActiveReports.TextBox txtPrtDateTime;
        private DataDynamics.ActiveReports.TextBox txtPrintedSite;
        private DataDynamics.ActiveReports.Label lblPrintedSite;
        private DataDynamics.ActiveReports.TextBox tbTypeGrp;
        private DataDynamics.ActiveReports.TextBox textBox13;
        private DataDynamics.ActiveReports.Label lblChipCode;
        private DataDynamics.ActiveReports.TextBox textBox14;
        private DataDynamics.ActiveReports.Label lblCurrCode;
        private DataDynamics.ActiveReports.TextBox textBox15;
        private DataDynamics.ActiveReports.TextBox tbChipType;
        private DataDynamics.ActiveReports.TextBox textBox17;
        private DataDynamics.ActiveReports.TextBox tbPlayType;
        private DataDynamics.ActiveReports.TextBox textBox19;
        private DataDynamics.ActiveReports.Label lblMIOU;
        private DataDynamics.ActiveReports.TextBox textBox1;
        private DataDynamics.ActiveReports.TextBox textBox16;
        private DataDynamics.ActiveReports.TextBox textBox2;
        private DataDynamics.ActiveReports.TextBox textBox11;
        private DataDynamics.ActiveReports.TextBox textBox18;
        private DataDynamics.ActiveReports.Line line1;
        private DataDynamics.ActiveReports.TextBox textBox3;
        private DataDynamics.ActiveReports.Line line17;
        private DataDynamics.ActiveReports.Line line16;
        private DataDynamics.ActiveReports.Line line27;
        private DataDynamics.ActiveReports.Line line57;
        private DataDynamics.ActiveReports.Line line28;
        private DataDynamics.ActiveReports.Label lblShowType;
        private DataDynamics.ActiveReports.TextBox wShowType;
        private DataDynamics.ActiveReports.Line line39;
        private DataDynamics.ActiveReports.Line line2;
        private DataDynamics.ActiveReports.Line line35;
        private DataDynamics.ActiveReports.Line line40;
        private DataDynamics.ActiveReports.Line line3;
        private DataDynamics.ActiveReports.Line line30;
        private DataDynamics.ActiveReports.Line line41;
        private DataDynamics.ActiveReports.Label label1;
    }
}
