namespace RollsMary.Data.ReportTemplate.ActiveReport {
    /// <summary>
    /// Summary description for AtRptSalarySummary_V2.
    /// </summary>
    partial class AtRptSalaryStatement_Summary_For_StarEmpire {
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
            DataDynamics.ActiveReports.Chart.ChartArea chartArea1 = new DataDynamics.ActiveReports.Chart.ChartArea();
            DataDynamics.ActiveReports.Chart.Axis axis1 = new DataDynamics.ActiveReports.Chart.Axis();
            DataDynamics.ActiveReports.Chart.Axis axis2 = new DataDynamics.ActiveReports.Chart.Axis();
            DataDynamics.ActiveReports.Chart.Axis axis3 = new DataDynamics.ActiveReports.Chart.Axis();
            DataDynamics.ActiveReports.Chart.Axis axis4 = new DataDynamics.ActiveReports.Chart.Axis();
            DataDynamics.ActiveReports.Chart.Axis axis5 = new DataDynamics.ActiveReports.Chart.Axis();
            DataDynamics.ActiveReports.Chart.Legend legend1 = new DataDynamics.ActiveReports.Chart.Legend();
            DataDynamics.ActiveReports.Chart.Title title1 = new DataDynamics.ActiveReports.Chart.Title();
            DataDynamics.ActiveReports.Chart.Title title2 = new DataDynamics.ActiveReports.Chart.Title();
            DataDynamics.ActiveReports.Chart.Series series1 = new DataDynamics.ActiveReports.Chart.Series();
            DataDynamics.ActiveReports.Chart.Title title3 = new DataDynamics.ActiveReports.Chart.Title();
            DataDynamics.ActiveReports.Chart.Title title4 = new DataDynamics.ActiveReports.Chart.Title();
            this.pageHeader = new DataDynamics.ActiveReports.PageHeader();
            this.detail = new DataDynamics.ActiveReports.Detail();
            this.textBox1 = new DataDynamics.ActiveReports.TextBox();
            this.tbComm_VND = new DataDynamics.ActiveReports.TextBox();
            this.tbTotalExpHKD = new DataDynamics.ActiveReports.TextBox();
            this.txtValueInOrgCurr_1 = new DataDynamics.ActiveReports.TextBox();
            this.txtTotalValueInHKD_1 = new DataDynamics.ActiveReports.TextBox();
            this.textBox3 = new DataDynamics.ActiveReports.TextBox();
            this.tbComm_HKD = new DataDynamics.ActiveReports.TextBox();
            this.textBox6 = new DataDynamics.ActiveReports.TextBox();
            this.tbComm_USD = new DataDynamics.ActiveReports.TextBox();
            this.txtBalanceOfPointOrExp = new DataDynamics.ActiveReports.TextBox();
            this.txtReceiveOrPayInHKD = new DataDynamics.ActiveReports.TextBox();
            this.textBox17 = new DataDynamics.ActiveReports.TextBox();
            this.tbExp_HKD = new DataDynamics.ActiveReports.TextBox();
            this.textBox19 = new DataDynamics.ActiveReports.TextBox();
            this.textBox20 = new DataDynamics.ActiveReports.TextBox();
            this.tbExp_USD = new DataDynamics.ActiveReports.TextBox();
            this.tbExp_VND = new DataDynamics.ActiveReports.TextBox();
            this.txtCommission = new DataDynamics.ActiveReports.TextBox();
            this.textBox2 = new DataDynamics.ActiveReports.TextBox();
            this.textBox31 = new DataDynamics.ActiveReports.TextBox();
            this.textBox4 = new DataDynamics.ActiveReports.TextBox();
            this.textBox5 = new DataDynamics.ActiveReports.TextBox();
            this.tbTotalCommHKD = new DataDynamics.ActiveReports.TextBox();
            this.tbTotalPenaltyHKD = new DataDynamics.ActiveReports.TextBox();
            this.txtExpOrPointToCash = new DataDynamics.ActiveReports.TextBox();
            this.txtDeductMarkerInterest = new DataDynamics.ActiveReports.TextBox();
            this.line1 = new DataDynamics.ActiveReports.Line();
            this.line2 = new DataDynamics.ActiveReports.Line();
            this.line5 = new DataDynamics.ActiveReports.Line();
            this.line6 = new DataDynamics.ActiveReports.Line();
            this.line7 = new DataDynamics.ActiveReports.Line();
            this.line9 = new DataDynamics.ActiveReports.Line();
            this.line10 = new DataDynamics.ActiveReports.Line();
            this.line18 = new DataDynamics.ActiveReports.Line();
            this.line20 = new DataDynamics.ActiveReports.Line();
            this.line22 = new DataDynamics.ActiveReports.Line();
            this.line24 = new DataDynamics.ActiveReports.Line();
            this.line25 = new DataDynamics.ActiveReports.Line();
            this.line26 = new DataDynamics.ActiveReports.Line();
            this.textBox11 = new DataDynamics.ActiveReports.TextBox();
            this.line16 = new DataDynamics.ActiveReports.Line();
            this.line17 = new DataDynamics.ActiveReports.Line();
            this.line15 = new DataDynamics.ActiveReports.Line();
            this.line19 = new DataDynamics.ActiveReports.Line();
            this.line14 = new DataDynamics.ActiveReports.Line();
            this.line21 = new DataDynamics.ActiveReports.Line();
            this.line37 = new DataDynamics.ActiveReports.Line();
            this.line29 = new DataDynamics.ActiveReports.Line();
            this.tbTotalPaidCommHKD = new DataDynamics.ActiveReports.TextBox();
            this.txtValueInOrgCurr_3 = new DataDynamics.ActiveReports.TextBox();
            this.textBox48 = new DataDynamics.ActiveReports.TextBox();
            this.txtActualreceivablesAmt = new DataDynamics.ActiveReports.TextBox();
            this.line8 = new DataDynamics.ActiveReports.Line();
            this.line12 = new DataDynamics.ActiveReports.Line();
            this.line3 = new DataDynamics.ActiveReports.Line();
            this.line23 = new DataDynamics.ActiveReports.Line();
            this.line13 = new DataDynamics.ActiveReports.Line();
            this.srPointSummary = new DataDynamics.ActiveReports.SubReport();
            this.srRollingSummary = new DataDynamics.ActiveReports.SubReport();
            this.chartControl1 = new DataDynamics.ActiveReports.ChartControl();
            this.shape1 = new DataDynamics.ActiveReports.Shape();
            this.txtCommissionStar = new DataDynamics.ActiveReports.Label();
            this.tbPaidAmount = new DataDynamics.ActiveReports.TextBox();
            this.txtPointsBalanceStar = new DataDynamics.ActiveReports.Label();
            this.tbPointRemain = new DataDynamics.ActiveReports.TextBox();
            this.line4 = new DataDynamics.ActiveReports.Line();
            this.txtStarRefThree = new DataDynamics.ActiveReports.TextBox();
            this.line11 = new DataDynamics.ActiveReports.Line();
            this.tbPenaltyHKD = new DataDynamics.ActiveReports.TextBox();
            this.textBox7 = new DataDynamics.ActiveReports.TextBox();
            this.tbPenaltyUSD = new DataDynamics.ActiveReports.TextBox();
            this.tbPenaltyVND = new DataDynamics.ActiveReports.TextBox();
            this.textBox10 = new DataDynamics.ActiveReports.TextBox();
            this.line27 = new DataDynamics.ActiveReports.Line();
            this.tbPaidCommHKD = new DataDynamics.ActiveReports.TextBox();
            this.textBox9 = new DataDynamics.ActiveReports.TextBox();
            this.tbPaidCommUSD = new DataDynamics.ActiveReports.TextBox();
            this.textBox13 = new DataDynamics.ActiveReports.TextBox();
            this.tbPaidCommVND = new DataDynamics.ActiveReports.TextBox();
            this.line28 = new DataDynamics.ActiveReports.Line();
            this.line30 = new DataDynamics.ActiveReports.Line();
            this.line31 = new DataDynamics.ActiveReports.Line();
            this.pageFooter = new DataDynamics.ActiveReports.PageFooter();
            this.groupHeader1 = new DataDynamics.ActiveReports.GroupHeader();
            this.groupFooter1 = new DataDynamics.ActiveReports.GroupFooter();
            this.reportHeader1 = new DataDynamics.ActiveReports.ReportHeader();
            this.txtTitle = new DataDynamics.ActiveReports.Label();
            this.tbTranditionalChinese = new DataDynamics.ActiveReports.TextBox();
            this.txtTranditionalChinese = new DataDynamics.ActiveReports.TextBox();
            this.txtEnglish = new DataDynamics.ActiveReports.TextBox();
            this.tbEnglish = new DataDynamics.ActiveReports.TextBox();
            this.tbVietnam = new DataDynamics.ActiveReports.TextBox();
            this.txtVietnam = new DataDynamics.ActiveReports.TextBox();
            this.reportFooter1 = new DataDynamics.ActiveReports.ReportFooter();
            this.textBox8 = new DataDynamics.ActiveReports.TextBox();
            this.tbComm_CNY = new DataDynamics.ActiveReports.TextBox();
            this.textBox12 = new DataDynamics.ActiveReports.TextBox();
            this.tbExp_CNY = new DataDynamics.ActiveReports.TextBox();
            this.textBox14 = new DataDynamics.ActiveReports.TextBox();
            this.tbPenaltyCNY = new DataDynamics.ActiveReports.TextBox();
            this.textBox15 = new DataDynamics.ActiveReports.TextBox();
            this.tbPaidCommCNY = new DataDynamics.ActiveReports.TextBox();
            ((System.ComponentModel.ISupportInitialize)(this.textBox1)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbComm_VND)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbTotalExpHKD)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtValueInOrgCurr_1)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtTotalValueInHKD_1)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox3)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbComm_HKD)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox6)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbComm_USD)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtBalanceOfPointOrExp)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtReceiveOrPayInHKD)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox17)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbExp_HKD)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox19)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox20)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbExp_USD)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbExp_VND)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtCommission)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox2)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox31)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox4)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox5)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbTotalCommHKD)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbTotalPenaltyHKD)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtExpOrPointToCash)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtDeductMarkerInterest)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox11)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbTotalPaidCommHKD)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtValueInOrgCurr_3)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox48)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtActualreceivablesAmt)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.chartControl1)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtCommissionStar)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbPaidAmount)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtPointsBalanceStar)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbPointRemain)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtStarRefThree)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbPenaltyHKD)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox7)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbPenaltyUSD)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbPenaltyVND)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox10)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbPaidCommHKD)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox9)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbPaidCommUSD)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox13)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbPaidCommVND)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtTitle)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbTranditionalChinese)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtTranditionalChinese)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtEnglish)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbEnglish)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbVietnam)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtVietnam)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox8)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbComm_CNY)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox12)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbExp_CNY)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox14)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbPenaltyCNY)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox15)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbPaidCommCNY)).BeginInit();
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
            this.textBox8,
            this.tbComm_CNY,
            this.textBox1,
            this.tbComm_VND,
            this.tbTotalExpHKD,
            this.txtValueInOrgCurr_1,
            this.txtTotalValueInHKD_1,
            this.textBox3,
            this.tbComm_HKD,
            this.textBox6,
            this.tbComm_USD,
            this.txtBalanceOfPointOrExp,
            this.txtReceiveOrPayInHKD,
            this.textBox17,
            this.tbExp_HKD,
            this.textBox19,
            this.textBox20,
            this.tbExp_USD,
            this.tbExp_VND,
            this.txtCommission,
            this.textBox2,
            this.textBox31,
            this.textBox4,
            this.textBox5,
            this.tbTotalCommHKD,
            this.tbTotalPenaltyHKD,
            this.txtExpOrPointToCash,
            this.txtDeductMarkerInterest,
            this.line1,
            this.line2,
            this.line5,
            this.line6,
            this.line7,
            this.line9,
            this.line10,
            this.line18,
            this.line20,
            this.line22,
            this.line24,
            this.line25,
            this.line26,
            this.textBox11,
            this.line16,
            this.line17,
            this.line15,
            this.line19,
            this.line14,
            this.line21,
            this.line37,
            this.line29,
            this.tbTotalPaidCommHKD,
            this.txtValueInOrgCurr_3,
            this.textBox48,
            this.txtActualreceivablesAmt,
            this.line8,
            this.line12,
            this.line3,
            this.line23,
            this.line13,
            this.srPointSummary,
            this.srRollingSummary,
            this.chartControl1,
            this.shape1,
            this.txtCommissionStar,
            this.tbPaidAmount,
            this.txtPointsBalanceStar,
            this.tbPointRemain,
            this.line4,
            this.txtStarRefThree,
            this.line11,
            this.tbPenaltyHKD,
            this.textBox7,
            this.tbPenaltyUSD,
            this.tbPenaltyVND,
            this.textBox10,
            this.line27,
            this.tbPaidCommHKD,
            this.textBox9,
            this.tbPaidCommUSD,
            this.textBox13,
            this.tbPaidCommVND,
            this.line28,
            this.line30,
            this.line31,
            this.textBox12,
            this.tbExp_CNY,
            this.textBox14,
            this.tbPenaltyCNY,
            this.textBox15,
            this.tbPaidCommCNY});
            this.detail.Height = 6.706669F;
            this.detail.Name = "detail";
            this.detail.Format += new System.EventHandler(this.detail_Format);
            // 
            // textBox1
            // 
            this.textBox1.Height = 0.2F;
            this.textBox1.Left = 7.736001F;
            this.textBox1.Name = "textBox1";
            this.textBox1.Style = "font-family: 微軟正黑體; font-size: 9.75pt; text-align: center; vertical-align: bottom" +
    "; ddo-char-set: 0";
            this.textBox1.Text = "折合港幣總值*";
            this.textBox1.Top = 0.411F;
            this.textBox1.Width = 1.219F;
            // 
            // tbComm_VND
            // 
            this.tbComm_VND.Height = 0.2F;
            this.tbComm_VND.Left = 0.524F;
            this.tbComm_VND.Name = "tbComm_VND";
            this.tbComm_VND.OutputFormat = "#,##0;-#,##0";
            this.tbComm_VND.Style = "font-family: 微軟正黑體; font-size: 9.75pt; text-align: right; vertical-align: bottom;" +
    " ddo-char-set: 0";
            this.tbComm_VND.Text = null;
            this.tbComm_VND.Top = 1.066F;
            this.tbComm_VND.Width = 1.132F;
            // 
            // tbTotalExpHKD
            // 
            this.tbTotalExpHKD.Height = 0.8419999F;
            this.tbTotalExpHKD.Left = 4.535F;
            this.tbTotalExpHKD.Name = "tbTotalExpHKD";
            this.tbTotalExpHKD.OutputFormat = "$#,##0;$-#,##0";
            this.tbTotalExpHKD.Style = "background-color: White; font-family: 微軟正黑體; font-size: 15.75pt; font-weight: bol" +
    "d; text-align: center; vertical-align: middle; ddo-char-set: 0";
            this.tbTotalExpHKD.Text = "Amount";
            this.tbTotalExpHKD.Top = 0.648F;
            this.tbTotalExpHKD.Width = 1.3F;
            // 
            // txtValueInOrgCurr_1
            // 
            this.txtValueInOrgCurr_1.Height = 0.2F;
            this.txtValueInOrgCurr_1.Left = 0F;
            this.txtValueInOrgCurr_1.Name = "txtValueInOrgCurr_1";
            this.txtValueInOrgCurr_1.Style = "font-family: 微軟正黑體; font-size: 9.75pt; text-align: center; vertical-align: bottom" +
    "; ddo-char-set: 0";
            this.txtValueInOrgCurr_1.Text = "轉碼";
            this.txtValueInOrgCurr_1.Top = 0.403F;
            this.txtValueInOrgCurr_1.Width = 1.656F;
            // 
            // txtTotalValueInHKD_1
            // 
            this.txtTotalValueInHKD_1.Height = 0.232F;
            this.txtTotalValueInHKD_1.Left = 1.656F;
            this.txtTotalValueInHKD_1.Name = "txtTotalValueInHKD_1";
            this.txtTotalValueInHKD_1.Style = "background-color: White; font-family: 微軟正黑體; font-size: 9.75pt; text-align: cente" +
    "r; vertical-align: bottom; ddo-char-set: 0";
            this.txtTotalValueInHKD_1.Text = "統計";
            this.txtTotalValueInHKD_1.Top = 0.3780003F;
            this.txtTotalValueInHKD_1.Width = 1.074F;
            // 
            // textBox3
            // 
            this.textBox3.Height = 0.2F;
            this.textBox3.Left = 0F;
            this.textBox3.Name = "textBox3";
            this.textBox3.Style = "font-family: 微軟正黑體; font-size: 9.75pt; text-align: left; vertical-align: bottom; " +
    "ddo-char-set: 0";
            this.textBox3.Text = "HKD";
            this.textBox3.Top = 0.6620002F;
            this.textBox3.Width = 0.524F;
            // 
            // tbComm_HKD
            // 
            this.tbComm_HKD.Height = 0.2F;
            this.tbComm_HKD.Left = 0.524F;
            this.tbComm_HKD.Name = "tbComm_HKD";
            this.tbComm_HKD.OutputFormat = "#,##0;-#,##0";
            this.tbComm_HKD.Style = "font-family: 微軟正黑體; font-size: 9.75pt; text-align: right; vertical-align: bottom;" +
    " ddo-char-set: 0";
            this.tbComm_HKD.Text = null;
            this.tbComm_HKD.Top = 0.6620013F;
            this.tbComm_HKD.Width = 1.132F;
            // 
            // textBox6
            // 
            this.textBox6.Height = 0.2F;
            this.textBox6.Left = 1.043081E-07F;
            this.textBox6.Name = "textBox6";
            this.textBox6.Style = "font-family: 微軟正黑體; font-size: 9.75pt; text-align: left; vertical-align: bottom; " +
    "ddo-char-set: 0";
            this.textBox6.Text = "USD";
            this.textBox6.Top = 0.8620002F;
            this.textBox6.Width = 0.5239999F;
            // 
            // tbComm_USD
            // 
            this.tbComm_USD.Height = 0.2F;
            this.tbComm_USD.Left = 0.524F;
            this.tbComm_USD.Name = "tbComm_USD";
            this.tbComm_USD.OutputFormat = "#,##0;-#,##0";
            this.tbComm_USD.Style = "font-family: 微軟正黑體; font-size: 9.75pt; text-align: right; vertical-align: bottom;" +
    " ddo-char-set: 0";
            this.tbComm_USD.Text = null;
            this.tbComm_USD.Top = 0.862F;
            this.tbComm_USD.Width = 1.132F;
            // 
            // txtBalanceOfPointOrExp
            // 
            this.txtBalanceOfPointOrExp.Height = 0.2F;
            this.txtBalanceOfPointOrExp.Left = 3.333001F;
            this.txtBalanceOfPointOrExp.Name = "txtBalanceOfPointOrExp";
            this.txtBalanceOfPointOrExp.Style = "font-family: 微軟正黑體; font-size: 9.75pt; text-align: center; vertical-align: bottom" +
    "; ddo-char-set: 0";
            this.txtBalanceOfPointOrExp.Text = "積分";
            this.txtBalanceOfPointOrExp.Top = 0.4200001F;
            this.txtBalanceOfPointOrExp.Width = 1.202F;
            // 
            // txtReceiveOrPayInHKD
            // 
            this.txtReceiveOrPayInHKD.Height = 0.2F;
            this.txtReceiveOrPayInHKD.Left = 4.535002F;
            this.txtReceiveOrPayInHKD.Name = "txtReceiveOrPayInHKD";
            this.txtReceiveOrPayInHKD.Style = "background-color: White; font-family: 微軟正黑體; font-size: 9.75pt; text-align: cente" +
    "r; vertical-align: bottom; ddo-char-set: 0";
            this.txtReceiveOrPayInHKD.Text = "折合港幣應收/付*";
            this.txtReceiveOrPayInHKD.Top = 0.4200001F;
            this.txtReceiveOrPayInHKD.Width = 1.3F;
            // 
            // textBox17
            // 
            this.textBox17.Height = 0.2F;
            this.textBox17.Left = 3.333001F;
            this.textBox17.Name = "textBox17";
            this.textBox17.Style = "font-family: 微軟正黑體; font-size: 9.75pt; text-align: left; vertical-align: bottom; " +
    "ddo-char-set: 0";
            this.textBox17.Text = "HKD";
            this.textBox17.Top = 0.6619999F;
            this.textBox17.Width = 0.365F;
            // 
            // tbExp_HKD
            // 
            this.tbExp_HKD.Height = 0.2F;
            this.tbExp_HKD.Left = 3.699002F;
            this.tbExp_HKD.Name = "tbExp_HKD";
            this.tbExp_HKD.OutputFormat = "#,##0;-#,##0";
            this.tbExp_HKD.Style = "font-family: 微軟正黑體; font-size: 9.75pt; text-align: right; vertical-align: bottom;" +
    " ddo-char-set: 0";
            this.tbExp_HKD.Text = null;
            this.tbExp_HKD.Top = 0.6619999F;
            this.tbExp_HKD.Width = 0.827F;
            // 
            // textBox19
            // 
            this.textBox19.Height = 0.2F;
            this.textBox19.Left = 3.333001F;
            this.textBox19.Name = "textBox19";
            this.textBox19.Style = "font-family: 微軟正黑體; font-size: 9.75pt; text-align: left; vertical-align: bottom; " +
    "ddo-char-set: 0";
            this.textBox19.Text = "USD";
            this.textBox19.Top = 0.8619999F;
            this.textBox19.Width = 0.3659997F;
            // 
            // textBox20
            // 
            this.textBox20.Height = 0.2F;
            this.textBox20.Left = 3.333001F;
            this.textBox20.Name = "textBox20";
            this.textBox20.Style = "font-family: 微軟正黑體; font-size: 9.75pt; text-align: left; vertical-align: bottom; " +
    "ddo-char-set: 0";
            this.textBox20.Text = "VND";
            this.textBox20.Top = 1.062F;
            this.textBox20.Width = 0.3659997F;
            // 
            // tbExp_USD
            // 
            this.tbExp_USD.Height = 0.2F;
            this.tbExp_USD.Left = 3.699002F;
            this.tbExp_USD.Name = "tbExp_USD";
            this.tbExp_USD.OutputFormat = "#,##0;-#,##0";
            this.tbExp_USD.Style = "font-family: 微軟正黑體; font-size: 9.75pt; text-align: right; vertical-align: bottom;" +
    " ddo-char-set: 0";
            this.tbExp_USD.Text = null;
            this.tbExp_USD.Top = 0.8619999F;
            this.tbExp_USD.Width = 0.827F;
            // 
            // tbExp_VND
            // 
            this.tbExp_VND.Height = 0.2F;
            this.tbExp_VND.Left = 3.699002F;
            this.tbExp_VND.Name = "tbExp_VND";
            this.tbExp_VND.OutputFormat = "#,##0;-#,##0";
            this.tbExp_VND.Style = "font-family: 微軟正黑體; font-size: 9.75pt; text-align: right; vertical-align: bottom;" +
    " ddo-char-set: 0";
            this.tbExp_VND.Text = null;
            this.tbExp_VND.Top = 1.062F;
            this.tbExp_VND.Width = 0.827F;
            // 
            // txtCommission
            // 
            this.txtCommission.Height = 0.368F;
            this.txtCommission.Left = 0F;
            this.txtCommission.Name = "txtCommission";
            this.txtCommission.Style = "background-color: #FFDB4D; font-family: 微軟正黑體; font-size: 14pt; font-weight: bold" +
    "; text-align: center; vertical-align: middle; white-space: nowrap; ddo-char-set:" +
    " 1";
            this.txtCommission.Text = "佣金";
            this.txtCommission.Top = 0.01000023F;
            this.txtCommission.Width = 2.731F;
            // 
            // textBox2
            // 
            this.textBox2.Height = 1.422F;
            this.textBox2.Left = 2.777F;
            this.textBox2.Name = "textBox2";
            this.textBox2.Style = "font-size: 20.25pt; font-weight: bold; text-align: center; vertical-align: middle" +
    "; ddo-char-set: 0";
            this.textBox2.Text = "-";
            this.textBox2.Top = 0.114F;
            this.textBox2.Width = 0.4999998F;
            // 
            // textBox31
            // 
            this.textBox31.Height = 0.2F;
            this.textBox31.Left = 6.487F;
            this.textBox31.Name = "textBox31";
            this.textBox31.Style = "font-family: 微軟正黑體; font-size: 9.75pt; text-align: left; vertical-align: bottom; " +
    "ddo-char-set: 0";
            this.textBox31.Text = "HKD";
            this.textBox31.Top = 0.652F;
            this.textBox31.Width = 0.365F;
            // 
            // textBox4
            // 
            this.textBox4.Height = 1.442F;
            this.textBox4.Left = 5.887F;
            this.textBox4.Name = "textBox4";
            this.textBox4.Style = "font-size: 20.25pt; font-weight: bold; text-align: center; vertical-align: middle" +
    "; ddo-char-set: 0";
            this.textBox4.Text = "-";
            this.textBox4.Top = 0.094F;
            this.textBox4.Width = 0.5F;
            // 
            // textBox5
            // 
            this.textBox5.Height = 1.442F;
            this.textBox5.Left = 9.008F;
            this.textBox5.Name = "textBox5";
            this.textBox5.Style = "font-size: 20.25pt; font-weight: bold; text-align: center; vertical-align: middle" +
    "; ddo-char-set: 0";
            this.textBox5.Text = "=";
            this.textBox5.Top = 0.094F;
            this.textBox5.Width = 0.394001F;
            // 
            // tbTotalCommHKD
            // 
            this.tbTotalCommHKD.Height = 0.9259998F;
            this.tbTotalCommHKD.Left = 1.656F;
            this.tbTotalCommHKD.Name = "tbTotalCommHKD";
            this.tbTotalCommHKD.OutputFormat = "$#,##0;$-#,##0";
            this.tbTotalCommHKD.Style = "background-color: White; font-family: 微軟正黑體; font-size: 15.75pt; font-weight: bol" +
    "d; text-align: center; vertical-align: middle; ddo-char-set: 0";
            this.tbTotalCommHKD.Text = "Amount";
            this.tbTotalCommHKD.Top = 0.6100002F;
            this.tbTotalCommHKD.Width = 1.075F;
            // 
            // tbTotalPenaltyHKD
            // 
            this.tbTotalPenaltyHKD.Height = 0.203F;
            this.tbTotalPenaltyHKD.Left = 7.714F;
            this.tbTotalPenaltyHKD.Name = "tbTotalPenaltyHKD";
            this.tbTotalPenaltyHKD.OutputFormat = "$#,##0;$-#,##0";
            this.tbTotalPenaltyHKD.Style = "background-color: White; font-family: 微軟正黑體; font-size: 14.75pt; font-weight: bol" +
    "d; text-align: center; vertical-align: middle; ddo-char-set: 1";
            this.tbTotalPenaltyHKD.Text = "Amount";
            this.tbTotalPenaltyHKD.Top = 0.915F;
            this.tbTotalPenaltyHKD.Width = 1.277F;
            // 
            // txtExpOrPointToCash
            // 
            this.txtExpOrPointToCash.Height = 0.41F;
            this.txtExpOrPointToCash.Left = 3.333001F;
            this.txtExpOrPointToCash.Name = "txtExpOrPointToCash";
            this.txtExpOrPointToCash.Style = "background-color: #FFDB4D; font-family: 微軟正黑體; font-size: 14pt; font-weight: bold" +
    "; text-align: center; vertical-align: middle; white-space: nowrap; ddo-char-set:" +
    " 1";
            this.txtExpOrPointToCash.Text = "本月應付消費";
            this.txtExpOrPointToCash.Top = 0.009999762F;
            this.txtExpOrPointToCash.Width = 2.501999F;
            // 
            // txtDeductMarkerInterest
            // 
            this.txtDeductMarkerInterest.Height = 0.4F;
            this.txtDeductMarkerInterest.Left = 6.464001F;
            this.txtDeductMarkerInterest.Name = "txtDeductMarkerInterest";
            this.txtDeductMarkerInterest.Style = "background-color: #FFDB4D; font-family: 微軟正黑體; font-size: 14pt; font-weight: bold" +
    "; text-align: center; vertical-align: middle; white-space: nowrap; ddo-char-set:" +
    " 1";
            this.txtDeductMarkerInterest.Text = "M息扣除";
            this.txtDeductMarkerInterest.Top = 0.01000027F;
            this.txtDeductMarkerInterest.Width = 2.492002F;
            // 
            // line1
            // 
            this.line1.Height = 0F;
            this.line1.Left = 0.004999995F;
            this.line1.LineWeight = 1F;
            this.line1.Name = "line1";
            this.line1.Top = 2.30968E-07F;
            this.line1.Width = 2.73F;
            this.line1.X1 = 0.004999995F;
            this.line1.X2 = 2.735F;
            this.line1.Y1 = 2.30968E-07F;
            this.line1.Y2 = 2.30968E-07F;
            // 
            // line2
            // 
            this.line2.Height = 0F;
            this.line2.Left = 6.459001F;
            this.line2.LineWeight = 1F;
            this.line2.Name = "line2";
            this.line2.Top = 0F;
            this.line2.Width = 2.502008F;
            this.line2.X1 = 6.459001F;
            this.line2.X2 = 8.961009F;
            this.line2.Y1 = 0F;
            this.line2.Y2 = 0F;
            // 
            // line5
            // 
            this.line5.Height = 0F;
            this.line5.Left = 0F;
            this.line5.LineWeight = 1F;
            this.line5.Name = "line5";
            this.line5.Top = 0.3680002F;
            this.line5.Width = 2.731F;
            this.line5.X1 = 0F;
            this.line5.X2 = 2.731F;
            this.line5.Y1 = 0.3680002F;
            this.line5.Y2 = 0.3680002F;
            // 
            // line6
            // 
            this.line6.Height = 0F;
            this.line6.Left = 3.333001F;
            this.line6.LineWeight = 1F;
            this.line6.Name = "line6";
            this.line6.Top = 0.4099999F;
            this.line6.Width = 2.502004F;
            this.line6.X1 = 3.333001F;
            this.line6.X2 = 5.835005F;
            this.line6.Y1 = 0.4099999F;
            this.line6.Y2 = 0.4099999F;
            // 
            // line7
            // 
            this.line7.Height = 8.940697E-08F;
            this.line7.Left = 6.464001F;
            this.line7.LineWeight = 1F;
            this.line7.Name = "line7";
            this.line7.Top = 0.4100002F;
            this.line7.Width = 2.492F;
            this.line7.X1 = 6.464001F;
            this.line7.X2 = 8.956001F;
            this.line7.Y1 = 0.4100002F;
            this.line7.Y2 = 0.4100003F;
            // 
            // line9
            // 
            this.line9.Height = 0F;
            this.line9.Left = 0F;
            this.line9.LineWeight = 1F;
            this.line9.Name = "line9";
            this.line9.Top = 0.6100002F;
            this.line9.Width = 2.731F;
            this.line9.X1 = 0F;
            this.line9.X2 = 2.731F;
            this.line9.Y1 = 0.6100002F;
            this.line9.Y2 = 0.6100002F;
            // 
            // line10
            // 
            this.line10.Height = 2.384186E-07F;
            this.line10.Left = 3.333001F;
            this.line10.LineWeight = 1F;
            this.line10.Name = "line10";
            this.line10.Top = 0.6199999F;
            this.line10.Width = 2.502004F;
            this.line10.X1 = 3.333001F;
            this.line10.X2 = 5.835005F;
            this.line10.Y1 = 0.6199999F;
            this.line10.Y2 = 0.6200001F;
            // 
            // line18
            // 
            this.line18.Height = 1.262F;
            this.line18.Left = 2.73F;
            this.line18.LineWeight = 1F;
            this.line18.Name = "line18";
            this.line18.Top = 2.384186E-07F;
            this.line18.Width = 0.004999876F;
            this.line18.X1 = 2.735F;
            this.line18.X2 = 2.73F;
            this.line18.Y1 = 1.262F;
            this.line18.Y2 = 2.384186E-07F;
            // 
            // line20
            // 
            this.line20.Height = 1.526F;
            this.line20.Left = 5.835001F;
            this.line20.LineWeight = 1F;
            this.line20.Name = "line20";
            this.line20.Top = 0.009999931F;
            this.line20.Width = 1.430511E-06F;
            this.line20.X1 = 5.835001F;
            this.line20.X2 = 5.835002F;
            this.line20.Y1 = 1.536F;
            this.line20.Y2 = 0.009999931F;
            // 
            // line22
            // 
            this.line22.Height = 1.526F;
            this.line22.Left = 8.956001F;
            this.line22.LineWeight = 1F;
            this.line22.Name = "line22";
            this.line22.Top = 0.01000016F;
            this.line22.Width = 0.004999161F;
            this.line22.X1 = 8.961F;
            this.line22.X2 = 8.956001F;
            this.line22.Y1 = 1.536F;
            this.line22.Y2 = 0.01000016F;
            // 
            // line24
            // 
            this.line24.Height = 2.042F;
            this.line24.Left = 15.335F;
            this.line24.LineWeight = 1F;
            this.line24.Name = "line24";
            this.line24.Top = 4.582107E-07F;
            this.line24.Width = 0F;
            this.line24.X1 = 15.335F;
            this.line24.X2 = 15.335F;
            this.line24.Y1 = 2.042F;
            this.line24.Y2 = 4.582107E-07F;
            // 
            // line25
            // 
            this.line25.Height = 1.158F;
            this.line25.Left = 1.656F;
            this.line25.LineWeight = 1F;
            this.line25.Name = "line25";
            this.line25.Top = 0.3780004F;
            this.line25.Width = 1.192093E-07F;
            this.line25.X1 = 1.656F;
            this.line25.X2 = 1.656F;
            this.line25.Y1 = 1.536F;
            this.line25.Y2 = 0.3780004F;
            // 
            // line26
            // 
            this.line26.Height = 1.116F;
            this.line26.Left = 4.535F;
            this.line26.LineWeight = 1F;
            this.line26.Name = "line26";
            this.line26.Top = 0.4199999F;
            this.line26.Width = 1.907349E-06F;
            this.line26.X1 = 4.535F;
            this.line26.X2 = 4.535002F;
            this.line26.Y1 = 1.536F;
            this.line26.Y2 = 0.4199999F;
            // 
            // textBox11
            // 
            this.textBox11.Height = 0.2F;
            this.textBox11.Left = 0F;
            this.textBox11.Name = "textBox11";
            this.textBox11.Style = "font-family: 微軟正黑體; font-size: 9.75pt; text-align: left; vertical-align: bottom; " +
    "ddo-char-set: 0";
            this.textBox11.Text = "VND";
            this.textBox11.Top = 1.069F;
            this.textBox11.Width = 0.524F;
            // 
            // line16
            // 
            this.line16.Height = 0F;
            this.line16.Left = 0F;
            this.line16.LineWeight = 1F;
            this.line16.Name = "line16";
            this.line16.Top = 1.536F;
            this.line16.Width = 2.73F;
            this.line16.X1 = 0F;
            this.line16.X2 = 2.73F;
            this.line16.Y1 = 1.536F;
            this.line16.Y2 = 1.536F;
            // 
            // line17
            // 
            this.line17.Height = 1.442F;
            this.line17.Left = 0.004999995F;
            this.line17.LineWeight = 1F;
            this.line17.Name = "line17";
            this.line17.Top = 2.216548E-07F;
            this.line17.Width = 4.656613E-09F;
            this.line17.X1 = 0.005F;
            this.line17.X2 = 0.004999995F;
            this.line17.Y1 = 1.442F;
            this.line17.Y2 = 2.216548E-07F;
            // 
            // line15
            // 
            this.line15.Height = 0F;
            this.line15.Left = 3.333F;
            this.line15.LineWeight = 1F;
            this.line15.Name = "line15";
            this.line15.Top = 1.536F;
            this.line15.Width = 2.50201F;
            this.line15.X1 = 3.333F;
            this.line15.X2 = 5.835011F;
            this.line15.Y1 = 1.536F;
            this.line15.Y2 = 1.536F;
            // 
            // line19
            // 
            this.line19.Height = 1.536F;
            this.line19.Left = 3.326F;
            this.line19.LineWeight = 1F;
            this.line19.Name = "line19";
            this.line19.Top = 0F;
            this.line19.Width = 0.007000685F;
            this.line19.X1 = 3.326F;
            this.line19.X2 = 3.333001F;
            this.line19.Y1 = 1.536F;
            this.line19.Y2 = 0F;
            // 
            // line14
            // 
            this.line14.Height = 0F;
            this.line14.Left = 6.464F;
            this.line14.LineWeight = 1F;
            this.line14.Name = "line14";
            this.line14.Top = 1.536F;
            this.line14.Width = 2.502F;
            this.line14.X1 = 6.464F;
            this.line14.X2 = 8.966001F;
            this.line14.Y1 = 1.536F;
            this.line14.Y2 = 1.536F;
            // 
            // line21
            // 
            this.line21.Height = 1.526F;
            this.line21.Left = 6.461001F;
            this.line21.LineWeight = 1F;
            this.line21.Name = "line21";
            this.line21.Top = 0.01000016F;
            this.line21.Width = 0.002999306F;
            this.line21.X1 = 6.464F;
            this.line21.X2 = 6.461001F;
            this.line21.Y1 = 1.536F;
            this.line21.Y2 = 0.01000016F;
            // 
            // line37
            // 
            this.line37.Height = 1.536F;
            this.line37.Left = 2.73F;
            this.line37.LineWeight = 1F;
            this.line37.Name = "line37";
            this.line37.Top = 0F;
            this.line37.Width = 0.004999876F;
            this.line37.X1 = 2.73F;
            this.line37.X2 = 2.735F;
            this.line37.Y1 = 1.536F;
            this.line37.Y2 = 0F;
            // 
            // line29
            // 
            this.line29.Height = 0F;
            this.line29.Left = 3.326001F;
            this.line29.LineWeight = 1F;
            this.line29.Name = "line29";
            this.line29.Top = 0F;
            this.line29.Width = 2.518999F;
            this.line29.X1 = 3.326001F;
            this.line29.X2 = 5.845F;
            this.line29.Y1 = 0F;
            this.line29.Y2 = 0F;
            // 
            // tbTotalPaidCommHKD
            // 
            this.tbTotalPaidCommHKD.Height = 0.217F;
            this.tbTotalPaidCommHKD.Left = 10.668F;
            this.tbTotalPaidCommHKD.Name = "tbTotalPaidCommHKD";
            this.tbTotalPaidCommHKD.OutputFormat = "$#,##0;$-#,##0";
            this.tbTotalPaidCommHKD.Style = "background-color: White; font-family: 微軟正黑體; font-size: 14.75pt; font-weight: bol" +
    "d; text-align: center; vertical-align: middle; ddo-char-set: 1";
            this.tbTotalPaidCommHKD.Text = "Amount";
            this.tbTotalPaidCommHKD.Top = 0.8940001F;
            this.tbTotalPaidCommHKD.Width = 1.322999F;
            // 
            // txtValueInOrgCurr_3
            // 
            this.txtValueInOrgCurr_3.Height = 0.2F;
            this.txtValueInOrgCurr_3.Left = 10.772F;
            this.txtValueInOrgCurr_3.Name = "txtValueInOrgCurr_3";
            this.txtValueInOrgCurr_3.Style = "font-family: 微軟正黑體; font-size: 9.75pt; text-align: center; vertical-align: bottom" +
    "; ddo-char-set: 0";
            this.txtValueInOrgCurr_3.Text = "折合港幣總值*";
            this.txtValueInOrgCurr_3.Top = 0.407F;
            this.txtValueInOrgCurr_3.Width = 1.219F;
            // 
            // textBox48
            // 
            this.textBox48.Height = 0.2F;
            this.textBox48.Left = 9.605F;
            this.textBox48.Name = "textBox48";
            this.textBox48.Style = "font-family: 微軟正黑體; font-size: 9.75pt; text-align: left; vertical-align: bottom; " +
    "ddo-char-set: 0";
            this.textBox48.Text = "HKD";
            this.textBox48.Top = 0.634F;
            this.textBox48.Width = 0.365F;
            // 
            // txtActualreceivablesAmt
            // 
            this.txtActualreceivablesAmt.Height = 0.4F;
            this.txtActualreceivablesAmt.Left = 9.577001F;
            this.txtActualreceivablesAmt.Name = "txtActualreceivablesAmt";
            this.txtActualreceivablesAmt.Style = "background-color: #FFDB4D; font-family: 微軟正黑體; font-size: 13.75pt; font-weight: b" +
    "old; text-align: center; vertical-align: middle; white-space: nowrap; ddo-char-s" +
    "et: 1";
            this.txtActualreceivablesAmt.Text = "本期實收(付)";
            this.txtActualreceivablesAmt.Top = 0.007F;
            this.txtActualreceivablesAmt.Width = 2.421F;
            // 
            // line8
            // 
            this.line8.Height = 2.086163E-07F;
            this.line8.Left = 9.577001F;
            this.line8.LineWeight = 1F;
            this.line8.Name = "line8";
            this.line8.Top = 0.407F;
            this.line8.Width = 2.417999F;
            this.line8.X1 = 9.577001F;
            this.line8.X2 = 11.995F;
            this.line8.Y1 = 0.407F;
            this.line8.Y2 = 0.4070002F;
            // 
            // line12
            // 
            this.line12.Height = 0.009999931F;
            this.line12.Left = 9.577001F;
            this.line12.LineWeight = 1F;
            this.line12.Name = "line12";
            this.line12.Top = 0.5970002F;
            this.line12.Width = 2.414F;
            this.line12.X1 = 9.577001F;
            this.line12.X2 = 11.991F;
            this.line12.Y1 = 0.6070001F;
            this.line12.Y2 = 0.5970002F;
            // 
            // line3
            // 
            this.line3.Height = 1.529F;
            this.line3.Left = 11.995F;
            this.line3.LineWeight = 1F;
            this.line3.Name = "line3";
            this.line3.Top = 0.007000237F;
            this.line3.Width = 0.01000023F;
            this.line3.X1 = 12.005F;
            this.line3.X2 = 11.995F;
            this.line3.Y1 = 1.536F;
            this.line3.Y2 = 0.007000237F;
            // 
            // line23
            // 
            this.line23.Height = 1.529F;
            this.line23.Left = 9.577001F;
            this.line23.LineWeight = 1F;
            this.line23.Name = "line23";
            this.line23.Top = 0.007F;
            this.line23.Width = 0F;
            this.line23.X1 = 9.577001F;
            this.line23.X2 = 9.577001F;
            this.line23.Y1 = 1.536F;
            this.line23.Y2 = 0.007F;
            // 
            // line13
            // 
            this.line13.Height = 0F;
            this.line13.Left = 9.577001F;
            this.line13.LineWeight = 1F;
            this.line13.Name = "line13";
            this.line13.Top = 1.536F;
            this.line13.Width = 2.427999F;
            this.line13.X1 = 9.577001F;
            this.line13.X2 = 12.005F;
            this.line13.Y1 = 1.536F;
            this.line13.Y2 = 1.536F;
            // 
            // srPointSummary
            // 
            this.srPointSummary.CloseBorder = false;
            this.srPointSummary.Height = 1.597F;
            this.srPointSummary.Left = 0F;
            this.srPointSummary.Name = "srPointSummary";
            this.srPointSummary.Report = null;
            this.srPointSummary.ReportName = "PointSummary";
            this.srPointSummary.Top = 3.069F;
            this.srPointSummary.Width = 3.277F;
            // 
            // srRollingSummary
            // 
            this.srRollingSummary.CloseBorder = false;
            this.srRollingSummary.Height = 1.597F;
            this.srRollingSummary.Left = 3.592F;
            this.srRollingSummary.Name = "srRollingSummary";
            this.srRollingSummary.Report = null;
            this.srRollingSummary.ReportName = "RollingSummary";
            this.srRollingSummary.Top = 3.069F;
            this.srRollingSummary.Width = 4.756001F;
            // 
            // chartControl1
            // 
            this.chartControl1.AutoRefresh = true;
            this.chartControl1.Backdrop = new DataDynamics.ActiveReports.Chart.BackdropItem(DataDynamics.ActiveReports.Chart.Graphics.GradientType.Vertical, System.Drawing.Color.White, System.Drawing.Color.Transparent);
            chartArea1.AntiAliasMode = DataDynamics.ActiveReports.Chart.Graphics.AntiAliasMode.Graphics;
            axis1.AxisType = DataDynamics.ActiveReports.Chart.AxisType.Categorical;
            axis1.LabelFont = new DataDynamics.ActiveReports.Chart.FontInfo(System.Drawing.Color.Black, new System.Drawing.Font("Microsoft Sans Serif", 8F));
            axis1.MajorTick = new DataDynamics.ActiveReports.Chart.Tick(new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), 1D, 0F, false);
            axis1.MinorTick = new DataDynamics.ActiveReports.Chart.Tick(new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), 0D, 0F, false);
            axis1.Title = "www";
            axis1.TitleFont = new DataDynamics.ActiveReports.Chart.FontInfo(System.Drawing.Color.Black, new System.Drawing.Font("Microsoft Sans Serif", 8F));
            axis2.LabelFont = new DataDynamics.ActiveReports.Chart.FontInfo(System.Drawing.Color.Black, new System.Drawing.Font("Microsoft Sans Serif", 8F));
            axis2.LabelsGap = 0;
            axis2.LabelsVisible = false;
            axis2.Line = new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None);
            axis2.MajorTick = new DataDynamics.ActiveReports.Chart.Tick(new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), 0D, 0F, false);
            axis2.MinorTick = new DataDynamics.ActiveReports.Chart.Tick(new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), 0D, 0F, false);
            axis2.Position = 0D;
            axis2.TickOffset = 0D;
            axis2.TitleFont = new DataDynamics.ActiveReports.Chart.FontInfo(System.Drawing.Color.Black, new System.Drawing.Font("Microsoft Sans Serif", 8F));
            axis2.Visible = false;
            axis3.LabelFont = new DataDynamics.ActiveReports.Chart.FontInfo(System.Drawing.Color.Black, new System.Drawing.Font("Microsoft Sans Serif", 8F));
            axis3.MajorTick = new DataDynamics.ActiveReports.Chart.Tick(new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), 1D, 0F, true);
            axis3.MinorTick = new DataDynamics.ActiveReports.Chart.Tick(new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), 0D, 0F, false);
            axis3.Position = 0D;
            axis3.Title = "wwcw";
            axis3.TitleFont = new DataDynamics.ActiveReports.Chart.FontInfo(System.Drawing.Color.Black, new System.Drawing.Font("Microsoft Sans Serif", 8F), -90F);
            axis4.LabelFont = new DataDynamics.ActiveReports.Chart.FontInfo(System.Drawing.Color.Black, new System.Drawing.Font("Microsoft Sans Serif", 8F));
            axis4.LabelsVisible = false;
            axis4.Line = new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None);
            axis4.MajorTick = new DataDynamics.ActiveReports.Chart.Tick(new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), 0D, 0F, false);
            axis4.MinorTick = new DataDynamics.ActiveReports.Chart.Tick(new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), 0D, 0F, false);
            axis4.TitleFont = new DataDynamics.ActiveReports.Chart.FontInfo(System.Drawing.Color.Black, new System.Drawing.Font("Microsoft Sans Serif", 8F));
            axis4.Visible = false;
            axis5.LabelFont = new DataDynamics.ActiveReports.Chart.FontInfo(System.Drawing.Color.Black, new System.Drawing.Font("Microsoft Sans Serif", 8F));
            axis5.LabelsGap = 0;
            axis5.LabelsVisible = false;
            axis5.Line = new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None);
            axis5.MajorTick = new DataDynamics.ActiveReports.Chart.Tick(new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), 0D, 0F, false);
            axis5.MinorTick = new DataDynamics.ActiveReports.Chart.Tick(new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), 0D, 0F, false);
            axis5.Position = 0D;
            axis5.TickOffset = 0D;
            axis5.TitleFont = new DataDynamics.ActiveReports.Chart.FontInfo(System.Drawing.Color.Black, new System.Drawing.Font("Microsoft Sans Serif", 8F));
            axis5.Visible = false;
            chartArea1.Axes.AddRange(new DataDynamics.ActiveReports.Chart.AxisBase[] {
            axis1,
            axis2,
            axis3,
            axis4,
            axis5});
            chartArea1.Backdrop = new DataDynamics.ActiveReports.Chart.BackdropItem(DataDynamics.ActiveReports.Chart.Graphics.BackdropStyle.Transparent, System.Drawing.Color.White, System.Drawing.Color.White, DataDynamics.ActiveReports.Chart.Graphics.GradientType.Vertical, System.Drawing.Drawing2D.HatchStyle.DottedGrid, null, DataDynamics.ActiveReports.Chart.Graphics.PicturePutStyle.Stretched);
            chartArea1.Border = new DataDynamics.ActiveReports.Chart.Border(new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), 0, System.Drawing.Color.Black);
            chartArea1.Light = new DataDynamics.ActiveReports.Chart.Light(new DataDynamics.ActiveReports.Chart.Graphics.Point3d(10F, 40F, 20F), DataDynamics.ActiveReports.Chart.LightType.InfiniteDirectional, 0.3F);
            chartArea1.Name = "defaultArea";
            this.chartControl1.ChartAreas.AddRange(new DataDynamics.ActiveReports.Chart.ChartArea[] {
            chartArea1});
            this.chartControl1.ChartBorder = new DataDynamics.ActiveReports.Chart.Border(new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), 0, System.Drawing.Color.Black);
            this.chartControl1.ColorPalette = DataDynamics.ActiveReports.Chart.ColorPalette.Greens;
            this.chartControl1.Height = 4.168F;
            this.chartControl1.Left = 8.197001F;
            legend1.Alignment = DataDynamics.ActiveReports.Chart.Alignment.Right;
            legend1.Backdrop = new DataDynamics.ActiveReports.Chart.BackdropItem(System.Drawing.Color.White, ((byte)(128)));
            legend1.Border = new DataDynamics.ActiveReports.Chart.Border(new DataDynamics.ActiveReports.Chart.Graphics.Line(), 0, System.Drawing.Color.Black);
            legend1.DockArea = chartArea1;
            legend1.DockInsideArea = true;
            title1.Backdrop = new DataDynamics.ActiveReports.Chart.Graphics.Backdrop(DataDynamics.ActiveReports.Chart.Graphics.BackdropStyle.Transparent, System.Drawing.Color.White, System.Drawing.Color.White, DataDynamics.ActiveReports.Chart.Graphics.GradientType.Vertical, System.Drawing.Drawing2D.HatchStyle.DottedGrid, null, DataDynamics.ActiveReports.Chart.Graphics.PicturePutStyle.Stretched);
            title1.Border = new DataDynamics.ActiveReports.Chart.Border(new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), 0, System.Drawing.Color.Black);
            title1.DockArea = null;
            title1.Font = new DataDynamics.ActiveReports.Chart.FontInfo(System.Drawing.Color.Black, new System.Drawing.Font("Microsoft Sans Serif", 8F));
            title1.Name = "";
            title1.Text = "";
            legend1.Footer = title1;
            legend1.GridLayout = new DataDynamics.ActiveReports.Chart.GridLayout(0, 1);
            title2.Border = new DataDynamics.ActiveReports.Chart.Border(new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.White, 2), 0, System.Drawing.Color.Black);
            title2.DockArea = null;
            title2.Font = new DataDynamics.ActiveReports.Chart.FontInfo(System.Drawing.Color.Black, new System.Drawing.Font("Microsoft Sans Serif", 8F));
            title2.Name = "";
            title2.Text = "Legend";
            legend1.Header = title2;
            legend1.LabelsFont = new DataDynamics.ActiveReports.Chart.FontInfo(System.Drawing.Color.Black, new System.Drawing.Font("Microsoft Sans Serif", 10F));
            legend1.Name = "defaultLegend";
            legend1.Visible = false;
            this.chartControl1.Legends.AddRange(new DataDynamics.ActiveReports.Chart.Legend[] {
            legend1});
            this.chartControl1.Name = "chartControl1";
            series1.AxisX = axis1;
            series1.AxisY = axis3;
            series1.ChartArea = chartArea1;
            series1.ColorPalette = DataDynamics.ActiveReports.Chart.ColorPalette.Greens;
            series1.Legend = legend1;
            series1.LegendText = "";
            series1.Name = "Series1";
            series1.Properties = new DataDynamics.ActiveReports.Chart.CustomProperties(new DataDynamics.ActiveReports.Chart.KeyValuePair[] {
            new DataDynamics.ActiveReports.Chart.KeyValuePair("BorderLine", new DataDynamics.ActiveReports.Chart.Graphics.Line()),
            new DataDynamics.ActiveReports.Chart.KeyValuePair("Clockwise", true),
            new DataDynamics.ActiveReports.Chart.KeyValuePair("OutsideLabels", true),
            new DataDynamics.ActiveReports.Chart.KeyValuePair("HoleSize", 0.8F),
            new DataDynamics.ActiveReports.Chart.KeyValuePair("Marker", new DataDynamics.ActiveReports.Chart.Marker(10, DataDynamics.ActiveReports.Chart.MarkerStyle.None, new DataDynamics.ActiveReports.Chart.Graphics.Backdrop(), new DataDynamics.ActiveReports.Chart.Graphics.Line(), new DataDynamics.ActiveReports.Chart.LabelInfo(new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Black, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), new DataDynamics.ActiveReports.Chart.Graphics.Backdrop(), new DataDynamics.ActiveReports.Chart.FontInfo(), "{Pct:#}%", DataDynamics.ActiveReports.Chart.Alignment.TopLeft))),
            new DataDynamics.ActiveReports.Chart.KeyValuePair("Tooltip", new DataDynamics.ActiveReports.Chart.LabelInfo()),
            new DataDynamics.ActiveReports.Chart.KeyValuePair("Radius", 1F)});
            series1.Type = DataDynamics.ActiveReports.Chart.ChartType.Doughnut;
            series1.ValueMembersY = null;
            series1.ValueMemberX = null;
            this.chartControl1.Series.AddRange(new DataDynamics.ActiveReports.Chart.Series[] {
            series1});
            title3.Alignment = DataDynamics.ActiveReports.Chart.Alignment.Center;
            title3.Border = new DataDynamics.ActiveReports.Chart.Border(new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), 0, System.Drawing.Color.Black);
            title3.DockArea = null;
            title3.Font = new DataDynamics.ActiveReports.Chart.FontInfo(System.Drawing.Color.Black, new System.Drawing.Font("Microsoft Sans Serif", 8F));
            title3.Name = "header";
            title3.Text = "";
            title4.Border = new DataDynamics.ActiveReports.Chart.Border(new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), 0, System.Drawing.Color.Black);
            title4.DockArea = null;
            title4.Docking = DataDynamics.ActiveReports.Chart.DockType.Bottom;
            title4.Font = new DataDynamics.ActiveReports.Chart.FontInfo(System.Drawing.Color.Black, new System.Drawing.Font("Microsoft Sans Serif", 8F));
            title4.Name = "footer";
            title4.Text = "";
            this.chartControl1.Titles.AddRange(new DataDynamics.ActiveReports.Chart.Title[] {
            title3,
            title4});
            this.chartControl1.Top = 1.761F;
            this.chartControl1.UIOptions = DataDynamics.ActiveReports.Chart.UIOptions.ForceHitTesting;
            this.chartControl1.Width = 5.217999F;
            // 
            // shape1
            // 
            this.shape1.Height = 2.31F;
            this.shape1.Left = 9.619F;
            this.shape1.LineColor = System.Drawing.Color.Goldenrod;
            this.shape1.LineWeight = 30F;
            this.shape1.Name = "shape1";
            this.shape1.RoundingRadius = 9.999999F;
            this.shape1.Style = DataDynamics.ActiveReports.ShapeType.Ellipse;
            this.shape1.Top = 2.703F;
            this.shape1.Width = 2.421F;
            // 
            // txtCommissionStar
            // 
            this.txtCommissionStar.Height = 0.4180003F;
            this.txtCommissionStar.HyperLink = null;
            this.txtCommissionStar.Left = 10.131F;
            this.txtCommissionStar.Name = "txtCommissionStar";
            this.txtCommissionStar.Style = "color: Goldenrod; font-family: 微軟正黑體; font-size: 20.25pt; font-weight: bold; text" +
    "-align: center; vertical-align: middle; ddo-char-set: 136";
            this.txtCommissionStar.Text = "佣金*";
            this.txtCommissionStar.Top = 2.951002F;
            this.txtCommissionStar.Width = 1.418F;
            // 
            // tbPaidAmount
            // 
            this.tbPaidAmount.Height = 0.4619996F;
            this.tbPaidAmount.Left = 9.872001F;
            this.tbPaidAmount.Name = "tbPaidAmount";
            this.tbPaidAmount.OutputFormat = "#,##0.###萬;-#,##0.###萬;";
            this.tbPaidAmount.Style = "color: Goldenrod; font-family: 微軟正黑體; font-size: 18pt; font-weight: bold; text-al" +
    "ign: center; vertical-align: middle; ddo-char-set: 136";
            this.tbPaidAmount.Text = "Amount";
            this.tbPaidAmount.Top = 3.367003F;
            this.tbPaidAmount.Width = 1.896F;
            // 
            // txtPointsBalanceStar
            // 
            this.txtPointsBalanceStar.Height = 0.418F;
            this.txtPointsBalanceStar.HyperLink = null;
            this.txtPointsBalanceStar.Left = 10.131F;
            this.txtPointsBalanceStar.Name = "txtPointsBalanceStar";
            this.txtPointsBalanceStar.Style = "color: Goldenrod; font-family: 微軟正黑體; font-size: 20.25pt; font-weight: bold; text" +
    "-align: center; vertical-align: middle; ddo-char-set: 136";
            this.txtPointsBalanceStar.Text = "積分結餘*";
            this.txtPointsBalanceStar.Top = 4.287001F;
            this.txtPointsBalanceStar.Width = 1.418F;
            // 
            // tbPointRemain
            // 
            this.tbPointRemain.Height = 0.4619999F;
            this.tbPointRemain.Left = 9.872001F;
            this.tbPointRemain.Name = "tbPointRemain";
            this.tbPointRemain.OutputFormat = "#,##0萬;-#,##0萬";
            this.tbPointRemain.Style = "color: Goldenrod; font-family: 微軟正黑體; font-size: 18pt; font-weight: bold; text-al" +
    "ign: center; vertical-align: middle; ddo-char-set: 136";
            this.tbPointRemain.Text = "Amount";
            this.tbPointRemain.Top = 3.826001F;
            this.tbPointRemain.Width = 1.896F;
            // 
            // line4
            // 
            this.line4.Height = 0F;
            this.line4.Left = 10.249F;
            this.line4.LineColor = System.Drawing.Color.Brown;
            this.line4.LineWeight = 3F;
            this.line4.Name = "line4";
            this.line4.Top = 3.893004F;
            this.line4.Width = 1.31F;
            this.line4.X1 = 10.249F;
            this.line4.X2 = 11.559F;
            this.line4.Y1 = 3.893004F;
            this.line4.Y2 = 3.893004F;
            // 
            // txtStarRefThree
            // 
            this.txtStarRefThree.Height = 0.3180003F;
            this.txtStarRefThree.Left = 8.197001F;
            this.txtStarRefThree.Name = "txtStarRefThree";
            this.txtStarRefThree.OutputFormat = "";
            this.txtStarRefThree.Style = "font-family: 微軟正黑體; font-size: 9.75pt; font-style: italic; text-align: right; ver" +
    "tical-align: bottom; ddo-char-set: 136";
            this.txtStarRefThree.Text = "*以月結滙率折合港幣計算以供参考";
            this.txtStarRefThree.Top = 5.414001F;
            this.txtStarRefThree.Width = 5.217999F;
            // 
            // line11
            // 
            this.line11.Height = 2.086163E-07F;
            this.line11.Left = 9.577001F;
            this.line11.LineWeight = 1F;
            this.line11.Name = "line11";
            this.line11.Top = 0F;
            this.line11.Width = 2.417999F;
            this.line11.X1 = 9.577001F;
            this.line11.X2 = 11.995F;
            this.line11.Y1 = 0F;
            this.line11.Y2 = 2.086163E-07F;
            // 
            // tbPenaltyHKD
            // 
            this.tbPenaltyHKD.Height = 0.2F;
            this.tbPenaltyHKD.Left = 6.866001F;
            this.tbPenaltyHKD.Name = "tbPenaltyHKD";
            this.tbPenaltyHKD.OutputFormat = "#,##0;-#,##0";
            this.tbPenaltyHKD.Style = "font-family: 微軟正黑體; font-size: 9.75pt; text-align: right; vertical-align: bottom;" +
    " ddo-char-set: 0";
            this.tbPenaltyHKD.Text = null;
            this.tbPenaltyHKD.Top = 0.652F;
            this.tbPenaltyHKD.Width = 0.827F;
            // 
            // textBox7
            // 
            this.textBox7.Height = 0.2F;
            this.textBox7.Left = 6.487F;
            this.textBox7.Name = "textBox7";
            this.textBox7.Style = "font-family: 微軟正黑體; font-size: 9.75pt; text-align: left; vertical-align: bottom; " +
    "ddo-char-set: 0";
            this.textBox7.Text = "USD";
            this.textBox7.Top = 0.866F;
            this.textBox7.Width = 0.3659997F;
            // 
            // tbPenaltyUSD
            // 
            this.tbPenaltyUSD.Height = 0.2F;
            this.tbPenaltyUSD.Left = 6.867001F;
            this.tbPenaltyUSD.Name = "tbPenaltyUSD";
            this.tbPenaltyUSD.OutputFormat = "#,##0;-#,##0";
            this.tbPenaltyUSD.Style = "font-family: 微軟正黑體; font-size: 9.75pt; text-align: right; vertical-align: bottom;" +
    " ddo-char-set: 0";
            this.tbPenaltyUSD.Text = null;
            this.tbPenaltyUSD.Top = 0.866F;
            this.tbPenaltyUSD.Width = 0.827F;
            // 
            // tbPenaltyVND
            // 
            this.tbPenaltyVND.Height = 0.2F;
            this.tbPenaltyVND.Left = 6.866003F;
            this.tbPenaltyVND.Name = "tbPenaltyVND";
            this.tbPenaltyVND.OutputFormat = "#,##0;-#,##0";
            this.tbPenaltyVND.Style = "font-family: 微軟正黑體; font-size: 9.75pt; text-align: right; vertical-align: bottom;" +
    " ddo-char-set: 0";
            this.tbPenaltyVND.Text = null;
            this.tbPenaltyVND.Top = 1.086F;
            this.tbPenaltyVND.Width = 0.827F;
            // 
            // textBox10
            // 
            this.textBox10.Height = 0.2F;
            this.textBox10.Left = 6.486001F;
            this.textBox10.Name = "textBox10";
            this.textBox10.Style = "font-family: 微軟正黑體; font-size: 9.75pt; text-align: left; vertical-align: bottom; " +
    "ddo-char-set: 0";
            this.textBox10.Text = "VND";
            this.textBox10.Top = 1.086F;
            this.textBox10.Width = 0.3659997F;
            // 
            // line27
            // 
            this.line27.Height = 0.004000008F;
            this.line27.Left = 6.458F;
            this.line27.LineWeight = 1F;
            this.line27.Name = "line27";
            this.line27.Top = 0.611F;
            this.line27.Width = 2.497F;
            this.line27.X1 = 6.458F;
            this.line27.X2 = 8.955F;
            this.line27.Y1 = 0.611F;
            this.line27.Y2 = 0.615F;
            // 
            // tbPaidCommHKD
            // 
            this.tbPaidCommHKD.Height = 0.2F;
            this.tbPaidCommHKD.Left = 9.973001F;
            this.tbPaidCommHKD.Name = "tbPaidCommHKD";
            this.tbPaidCommHKD.OutputFormat = "#,##0;-#,##0";
            this.tbPaidCommHKD.Style = "font-family: 微軟正黑體; font-size: 9.75pt; text-align: right; vertical-align: bottom;" +
    " ddo-char-set: 0";
            this.tbPaidCommHKD.Text = null;
            this.tbPaidCommHKD.Top = 0.6309999F;
            this.tbPaidCommHKD.Width = 0.6880001F;
            // 
            // textBox9
            // 
            this.textBox9.Height = 0.2F;
            this.textBox9.Left = 9.605F;
            this.textBox9.Name = "textBox9";
            this.textBox9.Style = "font-family: 微軟正黑體; font-size: 9.75pt; text-align: left; vertical-align: bottom; " +
    "ddo-char-set: 0";
            this.textBox9.Text = "USD";
            this.textBox9.Top = 0.851F;
            this.textBox9.Width = 0.365F;
            // 
            // tbPaidCommUSD
            // 
            this.tbPaidCommUSD.Height = 0.2F;
            this.tbPaidCommUSD.Left = 9.973001F;
            this.tbPaidCommUSD.Name = "tbPaidCommUSD";
            this.tbPaidCommUSD.OutputFormat = "#,##0;-#,##0";
            this.tbPaidCommUSD.Style = "font-family: 微軟正黑體; font-size: 9.75pt; text-align: right; vertical-align: bottom;" +
    " ddo-char-set: 0";
            this.tbPaidCommUSD.Text = null;
            this.tbPaidCommUSD.Top = 0.855F;
            this.tbPaidCommUSD.Width = 0.6880001F;
            // 
            // textBox13
            // 
            this.textBox13.Height = 0.2F;
            this.textBox13.Left = 9.605F;
            this.textBox13.Name = "textBox13";
            this.textBox13.Style = "font-family: 微軟正黑體; font-size: 9.75pt; text-align: left; vertical-align: bottom; " +
    "ddo-char-set: 0";
            this.textBox13.Text = "VND";
            this.textBox13.Top = 1.075F;
            this.textBox13.Width = 0.365F;
            // 
            // tbPaidCommVND
            // 
            this.tbPaidCommVND.Height = 0.2F;
            this.tbPaidCommVND.Left = 9.973001F;
            this.tbPaidCommVND.Name = "tbPaidCommVND";
            this.tbPaidCommVND.OutputFormat = "#,##0;-#,##0";
            this.tbPaidCommVND.Style = "font-family: 微軟正黑體; font-size: 9.75pt; text-align: right; vertical-align: bottom;" +
    " ddo-char-set: 0";
            this.tbPaidCommVND.Text = null;
            this.tbPaidCommVND.Top = 1.079F;
            this.tbPaidCommVND.Width = 0.6880001F;
            // 
            // line28
            // 
            this.line28.Height = 1.12F;
            this.line28.Left = 7.736001F;
            this.line28.LineWeight = 1F;
            this.line28.Name = "line28";
            this.line28.Top = 0.4159998F;
            this.line28.Width = 1.430511E-06F;
            this.line28.X1 = 7.736001F;
            this.line28.X2 = 7.736002F;
            this.line28.Y1 = 1.536F;
            this.line28.Y2 = 0.4159998F;
            // 
            // line30
            // 
            this.line30.Height = 1.046F;
            this.line30.Left = 0F;
            this.line30.LineWeight = 1F;
            this.line30.Name = "line30";
            this.line30.Top = 0F;
            this.line30.Width = 1.907349E-06F;
            this.line30.X1 = 0F;
            this.line30.X2 = 1.907349E-06F;
            this.line30.Y1 = 1.046F;
            this.line30.Y2 = 0F;
            // 
            // line31
            // 
            this.line31.Height = 1.109F;
            this.line31.Left = 10.772F;
            this.line31.LineWeight = 1F;
            this.line31.Name = "line31";
            this.line31.Top = 0.4269998F;
            this.line31.Width = 0F;
            this.line31.X1 = 10.772F;
            this.line31.X2 = 10.772F;
            this.line31.Y1 = 1.536F;
            this.line31.Y2 = 0.4269998F;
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
            // reportHeader1
            // 
            this.reportHeader1.Controls.AddRange(new DataDynamics.ActiveReports.ARControl[] {
            this.txtTitle,
            this.tbTranditionalChinese,
            this.txtTranditionalChinese,
            this.txtEnglish,
            this.tbEnglish,
            this.tbVietnam,
            this.txtVietnam});
            this.reportHeader1.Height = 1.097361F;
            this.reportHeader1.Name = "reportHeader1";
            this.reportHeader1.Format += new System.EventHandler(this.reportHeader1_Format);
            // 
            // txtTitle
            // 
            this.txtTitle.Height = 0.8F;
            this.txtTitle.HyperLink = null;
            this.txtTitle.Left = 2.188F;
            this.txtTitle.Name = "txtTitle";
            this.txtTitle.Style = "color: #CCA300; font-family: 微軟正黑體; font-size: 20.25pt; font-weight: bold; text-a" +
    "lign: left; vertical-align: middle; ddo-char-set: 136";
            this.txtTitle.Text = "第一部分 - 賬房報表概況";
            this.txtTitle.Top = 0.02F;
            this.txtTitle.Width = 3.919F;
            // 
            // tbTranditionalChinese
            // 
            this.tbTranditionalChinese.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbTranditionalChinese.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbTranditionalChinese.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbTranditionalChinese.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbTranditionalChinese.Height = 0.19F;
            this.tbTranditionalChinese.Left = 9.522F;
            this.tbTranditionalChinese.MultiLine = false;
            this.tbTranditionalChinese.Name = "tbTranditionalChinese";
            this.tbTranditionalChinese.Style = "font-family: 微軟正黑體; font-size: 8.25pt; text-align: center; vertical-align: middle" +
    "; ddo-char-set: 136";
            this.tbTranditionalChinese.Text = "✓";
            this.tbTranditionalChinese.Top = 0.079F;
            this.tbTranditionalChinese.Width = 0.169001F;
            // 
            // txtTranditionalChinese
            // 
            this.txtTranditionalChinese.Height = 0.19F;
            this.txtTranditionalChinese.Left = 9.791F;
            this.txtTranditionalChinese.MultiLine = false;
            this.txtTranditionalChinese.Name = "txtTranditionalChinese";
            this.txtTranditionalChinese.Style = "font-family: 微軟正黑體; font-size: 9.75pt; text-align: left; vertical-align: middle; " +
    "ddo-char-set: 136";
            this.txtTranditionalChinese.Text = "中文";
            this.txtTranditionalChinese.Top = 0.079F;
            this.txtTranditionalChinese.Width = 1.542F;
            // 
            // txtEnglish
            // 
            this.txtEnglish.Height = 0.19F;
            this.txtEnglish.Left = 9.791F;
            this.txtEnglish.MultiLine = false;
            this.txtEnglish.Name = "txtEnglish";
            this.txtEnglish.Style = "font-family: 微軟正黑體; font-size: 9.75pt; text-align: left; vertical-align: middle; " +
    "ddo-char-set: 136";
            this.txtEnglish.Text = "英文";
            this.txtEnglish.Top = 0.2890002F;
            this.txtEnglish.Width = 1.542F;
            // 
            // tbEnglish
            // 
            this.tbEnglish.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbEnglish.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbEnglish.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbEnglish.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbEnglish.Height = 0.19F;
            this.tbEnglish.Left = 9.522F;
            this.tbEnglish.MultiLine = false;
            this.tbEnglish.Name = "tbEnglish";
            this.tbEnglish.Style = "font-family: 微軟正黑體; font-size: 8.25pt; text-align: center; vertical-align: middle" +
    "; ddo-char-set: 136";
            this.tbEnglish.Text = null;
            this.tbEnglish.Top = 0.2890002F;
            this.tbEnglish.Width = 0.169001F;
            // 
            // tbVietnam
            // 
            this.tbVietnam.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbVietnam.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbVietnam.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbVietnam.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbVietnam.Height = 0.19F;
            this.tbVietnam.Left = 9.522F;
            this.tbVietnam.MultiLine = false;
            this.tbVietnam.Name = "tbVietnam";
            this.tbVietnam.Style = "font-family: 微軟正黑體; font-size: 8.25pt; text-align: center; vertical-align: middle" +
    "; ddo-char-set: 136";
            this.tbVietnam.Text = null;
            this.tbVietnam.Top = 0.4990003F;
            this.tbVietnam.Width = 0.169001F;
            // 
            // txtVietnam
            // 
            this.txtVietnam.Height = 0.19F;
            this.txtVietnam.Left = 9.791F;
            this.txtVietnam.MultiLine = false;
            this.txtVietnam.Name = "txtVietnam";
            this.txtVietnam.Style = "font-family: 微軟正黑體; font-size: 9.75pt; text-align: left; vertical-align: middle; " +
    "ddo-char-set: 136";
            this.txtVietnam.Text = "越南";
            this.txtVietnam.Top = 0.4990003F;
            this.txtVietnam.Width = 1.542F;
            // 
            // reportFooter1
            // 
            this.reportFooter1.Height = 1.59225F;
            this.reportFooter1.KeepTogether = true;
            this.reportFooter1.Name = "reportFooter1";
            this.reportFooter1.Format += new System.EventHandler(this.reportFooter1_Format);
            // 
            // textBox8
            // 
            this.textBox8.Height = 0.2F;
            this.textBox8.Left = 0F;
            this.textBox8.Name = "textBox8";
            this.textBox8.Style = "font-family: 微軟正黑體; font-size: 9.75pt; text-align: left; vertical-align: bottom; " +
    "ddo-char-set: 0";
            this.textBox8.Text = "CNY";
            this.textBox8.Top = 1.271F;
            this.textBox8.Width = 0.524F;
            // 
            // tbComm_CNY
            // 
            this.tbComm_CNY.Height = 0.2F;
            this.tbComm_CNY.Left = 0.524F;
            this.tbComm_CNY.Name = "tbComm_CNY";
            this.tbComm_CNY.OutputFormat = "#,##0;-#,##0";
            this.tbComm_CNY.Style = "font-family: 微軟正黑體; font-size: 9.75pt; text-align: right; vertical-align: bottom;" +
    " ddo-char-set: 0";
            this.tbComm_CNY.Text = null;
            this.tbComm_CNY.Top = 1.268F;
            this.tbComm_CNY.Width = 1.132F;
            // 
            // textBox12
            // 
            this.textBox12.Height = 0.2F;
            this.textBox12.Left = 3.333F;
            this.textBox12.Name = "textBox12";
            this.textBox12.Style = "font-family: 微軟正黑體; font-size: 9.75pt; text-align: left; vertical-align: bottom; " +
    "ddo-char-set: 0";
            this.textBox12.Text = "CNY";
            this.textBox12.Top = 1.262F;
            this.textBox12.Width = 0.3659997F;
            // 
            // tbExp_CNY
            // 
            this.tbExp_CNY.Height = 0.2F;
            this.tbExp_CNY.Left = 3.699002F;
            this.tbExp_CNY.Name = "tbExp_CNY";
            this.tbExp_CNY.OutputFormat = "#,##0;-#,##0";
            this.tbExp_CNY.Style = "font-family: 微軟正黑體; font-size: 9.75pt; text-align: right; vertical-align: bottom;" +
    " ddo-char-set: 0";
            this.tbExp_CNY.Text = null;
            this.tbExp_CNY.Top = 1.262F;
            this.tbExp_CNY.Width = 0.827F;
            // 
            // textBox14
            // 
            this.textBox14.Height = 0.2F;
            this.textBox14.Left = 6.486001F;
            this.textBox14.Name = "textBox14";
            this.textBox14.Style = "font-family: 微軟正黑體; font-size: 9.75pt; text-align: left; vertical-align: bottom; " +
    "ddo-char-set: 0";
            this.textBox14.Text = "CNY";
            this.textBox14.Top = 1.3F;
            this.textBox14.Width = 0.3659997F;
            // 
            // tbPenaltyCNY
            // 
            this.tbPenaltyCNY.Height = 0.2F;
            this.tbPenaltyCNY.Left = 6.866002F;
            this.tbPenaltyCNY.Name = "tbPenaltyCNY";
            this.tbPenaltyCNY.OutputFormat = "#,##0;-#,##0";
            this.tbPenaltyCNY.Style = "font-family: 微軟正黑體; font-size: 9.75pt; text-align: right; vertical-align: bottom;" +
    " ddo-char-set: 0";
            this.tbPenaltyCNY.Text = null;
            this.tbPenaltyCNY.Top = 1.3F;
            this.tbPenaltyCNY.Width = 0.827F;
            // 
            // textBox15
            // 
            this.textBox15.Height = 0.2F;
            this.textBox15.Left = 9.605F;
            this.textBox15.Name = "textBox15";
            this.textBox15.Style = "font-family: 微軟正黑體; font-size: 9.75pt; text-align: left; vertical-align: bottom; " +
    "ddo-char-set: 0";
            this.textBox15.Text = "CNY";
            this.textBox15.Top = 1.293F;
            this.textBox15.Width = 0.365F;
            // 
            // tbPaidCommCNY
            // 
            this.tbPaidCommCNY.Height = 0.2F;
            this.tbPaidCommCNY.Left = 9.973001F;
            this.tbPaidCommCNY.Name = "tbPaidCommCNY";
            this.tbPaidCommCNY.OutputFormat = "#,##0;-#,##0";
            this.tbPaidCommCNY.Style = "font-family: 微軟正黑體; font-size: 9.75pt; text-align: right; vertical-align: bottom;" +
    " ddo-char-set: 0";
            this.tbPaidCommCNY.Text = null;
            this.tbPaidCommCNY.Top = 1.29F;
            this.tbPaidCommCNY.Width = 0.6880001F;
            // 
            // AtRptSalaryStatement_Summary_For_StarEmpire
            // 
            this.Culture = new System.Globalization.CultureInfo("zh-HK");
            this.PageSettings.Orientation = DataDynamics.ActiveReports.Document.PageOrientation.Landscape;
            this.PageSettings.PaperHeight = 11F;
            this.PageSettings.PaperWidth = 8.5F;
            this.PrintWidth = 13.774F;
            this.Sections.Add(this.reportHeader1);
            this.Sections.Add(this.pageHeader);
            this.Sections.Add(this.groupHeader1);
            this.Sections.Add(this.detail);
            this.Sections.Add(this.groupFooter1);
            this.Sections.Add(this.pageFooter);
            this.Sections.Add(this.reportFooter1);
            this.StyleSheet.Add(new DDCssLib.StyleSheetRule("font-family: Arial; font-style: normal; text-decoration: none; font-weight: norma" +
            "l; font-size: 10pt; color: Black; ddo-char-set: 186", "Normal"));
            this.StyleSheet.Add(new DDCssLib.StyleSheetRule("font-size: 16pt; font-weight: bold", "Heading1", "Normal"));
            this.StyleSheet.Add(new DDCssLib.StyleSheetRule("font-family: Times New Roman; font-size: 14pt; font-weight: bold; font-style: ita" +
            "lic", "Heading2", "Normal"));
            this.StyleSheet.Add(new DDCssLib.StyleSheetRule("font-size: 13pt; font-weight: bold", "Heading3", "Normal"));
            ((System.ComponentModel.ISupportInitialize)(this.textBox1)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbComm_VND)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbTotalExpHKD)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtValueInOrgCurr_1)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtTotalValueInHKD_1)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox3)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbComm_HKD)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox6)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbComm_USD)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtBalanceOfPointOrExp)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtReceiveOrPayInHKD)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox17)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbExp_HKD)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox19)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox20)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbExp_USD)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbExp_VND)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtCommission)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox2)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox31)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox4)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox5)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbTotalCommHKD)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbTotalPenaltyHKD)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtExpOrPointToCash)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtDeductMarkerInterest)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox11)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbTotalPaidCommHKD)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtValueInOrgCurr_3)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox48)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtActualreceivablesAmt)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.chartControl1)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtCommissionStar)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbPaidAmount)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtPointsBalanceStar)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbPointRemain)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtStarRefThree)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbPenaltyHKD)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox7)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbPenaltyUSD)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbPenaltyVND)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox10)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbPaidCommHKD)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox9)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbPaidCommUSD)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox13)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbPaidCommVND)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtTitle)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbTranditionalChinese)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtTranditionalChinese)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtEnglish)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbEnglish)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbVietnam)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtVietnam)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox8)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbComm_CNY)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox12)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbExp_CNY)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox14)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbPenaltyCNY)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox15)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbPaidCommCNY)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this)).EndInit();

        }
        #endregion
        private DataDynamics.ActiveReports.GroupHeader groupHeader1;
        private DataDynamics.ActiveReports.GroupFooter groupFooter1;
        private DataDynamics.ActiveReports.ReportHeader reportHeader1;
        private DataDynamics.ActiveReports.ReportFooter reportFooter1;
        private DataDynamics.ActiveReports.Label txtTitle;
        private DataDynamics.ActiveReports.TextBox tbTranditionalChinese;
        private DataDynamics.ActiveReports.TextBox txtTranditionalChinese;
        private DataDynamics.ActiveReports.TextBox txtEnglish;
        private DataDynamics.ActiveReports.TextBox tbEnglish;
        private DataDynamics.ActiveReports.TextBox tbVietnam;
        private DataDynamics.ActiveReports.TextBox txtVietnam;
        private DataDynamics.ActiveReports.TextBox tbTotalExpHKD;
        private DataDynamics.ActiveReports.TextBox txtValueInOrgCurr_1;
        private DataDynamics.ActiveReports.TextBox txtTotalValueInHKD_1;
        private DataDynamics.ActiveReports.TextBox textBox3;
        private DataDynamics.ActiveReports.TextBox tbComm_HKD;
        private DataDynamics.ActiveReports.TextBox textBox6;
        private DataDynamics.ActiveReports.TextBox tbComm_USD;
        private DataDynamics.ActiveReports.TextBox txtBalanceOfPointOrExp;
        private DataDynamics.ActiveReports.TextBox txtReceiveOrPayInHKD;
        private DataDynamics.ActiveReports.TextBox textBox17;
        private DataDynamics.ActiveReports.TextBox tbExp_HKD;
        private DataDynamics.ActiveReports.TextBox textBox19;
        private DataDynamics.ActiveReports.TextBox textBox20;
        private DataDynamics.ActiveReports.TextBox txtCommission;
        private DataDynamics.ActiveReports.TextBox textBox2;
        private DataDynamics.ActiveReports.TextBox textBox31;
        private DataDynamics.ActiveReports.TextBox textBox4;
        private DataDynamics.ActiveReports.TextBox textBox5;
        private DataDynamics.ActiveReports.TextBox tbTotalCommHKD;
        private DataDynamics.ActiveReports.TextBox tbTotalPenaltyHKD;
        private DataDynamics.ActiveReports.TextBox txtExpOrPointToCash;
        private DataDynamics.ActiveReports.TextBox txtDeductMarkerInterest;
        private DataDynamics.ActiveReports.Line line1;
        private DataDynamics.ActiveReports.Line line2;
        private DataDynamics.ActiveReports.Line line5;
        private DataDynamics.ActiveReports.Line line6;
        private DataDynamics.ActiveReports.Line line7;
        private DataDynamics.ActiveReports.Line line9;
        private DataDynamics.ActiveReports.Line line10;
        private DataDynamics.ActiveReports.Line line18;
        private DataDynamics.ActiveReports.Line line20;
        private DataDynamics.ActiveReports.Line line22;
        private DataDynamics.ActiveReports.Line line24;
        private DataDynamics.ActiveReports.Line line25;
        private DataDynamics.ActiveReports.Line line26;
        private DataDynamics.ActiveReports.TextBox textBox11;
        private DataDynamics.ActiveReports.Line line16;
        private DataDynamics.ActiveReports.Line line17;
        private DataDynamics.ActiveReports.TextBox tbExp_USD;
        private DataDynamics.ActiveReports.Line line15;
        private DataDynamics.ActiveReports.Line line19;
        private DataDynamics.ActiveReports.Line line14;
        private DataDynamics.ActiveReports.Line line21;
        private DataDynamics.ActiveReports.Line line37;
        private DataDynamics.ActiveReports.Line line29;
        private DataDynamics.ActiveReports.TextBox tbTotalPaidCommHKD;
        private DataDynamics.ActiveReports.TextBox txtValueInOrgCurr_3;
        private DataDynamics.ActiveReports.TextBox textBox48;
        private DataDynamics.ActiveReports.TextBox txtActualreceivablesAmt;
        private DataDynamics.ActiveReports.Line line8;
        private DataDynamics.ActiveReports.Line line12;
        private DataDynamics.ActiveReports.Line line3;
        private DataDynamics.ActiveReports.Line line23;
        private DataDynamics.ActiveReports.Line line13;
        private DataDynamics.ActiveReports.TextBox tbExp_VND;
        private DataDynamics.ActiveReports.TextBox tbComm_VND;
        private DataDynamics.ActiveReports.TextBox tbComm_ROLLB;
        private DataDynamics.ActiveReports.SubReport srPointSummary;
        private DataDynamics.ActiveReports.SubReport srRollingSummary;
        private DataDynamics.ActiveReports.ChartControl chartControl1;
        private DataDynamics.ActiveReports.Shape shape1;
        private DataDynamics.ActiveReports.Label txtCommissionStar;
        private DataDynamics.ActiveReports.TextBox tbPaidAmount;
        private DataDynamics.ActiveReports.Label txtPointsBalanceStar;
        private DataDynamics.ActiveReports.TextBox tbPointRemain;
        private DataDynamics.ActiveReports.Line line4;
        private DataDynamics.ActiveReports.TextBox txtStarRefThree;
        private DataDynamics.ActiveReports.Line line11;
        private DataDynamics.ActiveReports.TextBox tbPenaltyHKD;
        private DataDynamics.ActiveReports.TextBox textBox7;
        private DataDynamics.ActiveReports.TextBox tbPenaltyUSD;
        private DataDynamics.ActiveReports.TextBox tbPenaltyVND;
        private DataDynamics.ActiveReports.TextBox textBox10;
        private DataDynamics.ActiveReports.TextBox textBox1;
        private DataDynamics.ActiveReports.Line line27;
        private DataDynamics.ActiveReports.TextBox tbPaidCommHKD;
        private DataDynamics.ActiveReports.TextBox textBox9;
        private DataDynamics.ActiveReports.TextBox tbPaidCommUSD;
        private DataDynamics.ActiveReports.TextBox textBox13;
        private DataDynamics.ActiveReports.TextBox tbPaidCommVND;
        private DataDynamics.ActiveReports.Line line28;
        private DataDynamics.ActiveReports.Line line30;
        private DataDynamics.ActiveReports.Line line31;
        private DataDynamics.ActiveReports.TextBox textBox8;
        private DataDynamics.ActiveReports.TextBox tbComm_CNY;
        private DataDynamics.ActiveReports.TextBox textBox12;
        private DataDynamics.ActiveReports.TextBox tbExp_CNY;
        private DataDynamics.ActiveReports.TextBox textBox14;
        private DataDynamics.ActiveReports.TextBox tbPenaltyCNY;
        private DataDynamics.ActiveReports.TextBox textBox15;
        private DataDynamics.ActiveReports.TextBox tbPaidCommCNY;
    }
}
