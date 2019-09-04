using DataDynamics.ActiveReports;
using DataDynamics.ActiveReports.Chart;
using DataDynamics.ActiveReports.Chart.Graphics;
using DataDynamics.ActiveReports.Document;
using RollsMary.Data.DataContext.ReportContext;
using System;
using System.Collections.Generic;
using System.Drawing;
using System.Globalization;
using System.Linq;

namespace RollsMary.Data.ReportTemplate.ActiveReport {
    /// <summary>
    /// Summary description for AtRptSalarySummary_V2.
    /// </summary>
    public partial class AtRptSalaryStatement_UE_Summary_ExtraComm: DataDynamics.ActiveReports.ActiveReport {
        //*wcf start
        private List<GetSettleTranSummary_ReportResult> __DataList;
        private List<GetSettleTranDtl_ReportResult> __SubRollDataList;
        private List<GetSettleTranSumLastSixMth_ReportResult> __LastSixMthList;
        private List<GetSettleTranDtlCount_ReportResult> __RollAgentCountList;
        private List<GetBFPointSummary_ReportResult> __BFPointSummaryList;
        private List<GetMthEndAgentRanking_ReportResult> __MthEndAgentRankingList;
        private List<GetRptLangResult> __LangList;
        private List<GetRptLangResult> __PointLangList;
        private List<GetRptLangResult> __RollLangList;
        private string __LangCode = "zh-TW";


        public AtRptSalaryStatement_UE_Summary_ExtraComm() {
            //
            // Required for Windows Form Designer support
            //

            InitializeComponent();
            this.Document.Printer.PrinterName = "";
            this.PageSettings.Orientation = PageOrientation.Portrait;
            this.PageSettings.PaperKind = System.Drawing.Printing.PaperKind.A4;
            this.PageSettings.Margins = new Margins((float)0.2, (float)0.2, (float)0.2, (float)0.2);
        }

        public void SetParam(List<GetSettleTranSummary_ReportResult> _datalst, List<GetSettleTranDtl_ReportResult> _rollSubList,
                             List<GetSettleTranSumLastSixMth_ReportResult> _lastSixMthList, List<GetSettleTranDtlCount_ReportResult> _RollAgentCountList,
                             List<GetBFPointSummary_ReportResult> _BFPointSummaryList, List<GetMthEndAgentRanking_ReportResult> _MthEndAgentRanking,
                             List<GetRptLangResult> _LangList, string pLangCode,
                             List<GetRptLangResult> _PointLangList, List<GetRptLangResult> _RollLangList) {
            __DataList = _datalst;
            __SubRollDataList = _rollSubList;
            __LastSixMthList = _lastSixMthList;
            __RollAgentCountList = _RollAgentCountList;
            __BFPointSummaryList = _BFPointSummaryList;
            __MthEndAgentRankingList = _MthEndAgentRanking;
            __LangList = _LangList;
            __PointLangList = _PointLangList;
            __RollLangList = _RollLangList;
            __LangCode = pLangCode;

            //if (pLangCode == "en-GB") {
            //    tbTranditionalChinese.Text = "";
            //    tbEnglish.Text = "✓";
            //} else if (pLangCode == "ko-KR") {
            //    tbTranditionalChinese.Text = "";
            //    tbKorean.Text = "✓";
            //} else if (pLangCode == "ja-JP") {
            //    tbTranditionalChinese.Text = "";
            //    tbJapanese.Text = "✓";
            //} else if (pLangCode == "th-TH") {
            //    tbTranditionalChinese.Text = "";
            //    tbThailand.Text = "✓";
            //}

            //Change OutputFormat by LangCode 
            //ChangeOutputFormat(tbPaidAmount);
            //ChangeOutputFormat(tbPointRemain);

            BindingLangList();
        }

        private void BindingLangList() {
            //txtTranditionalChinese.Text = __LangList.Where(w => w.wFieldName == "txtTranditionalChinese").Select(s => s.wValue).FirstOrDefault() ?? "";
            //txtSimplifiedChinese.Text = __LangList.Where(w => w.wFieldName == "txtSimplifiedChinese").Select(s => s.wValue).FirstOrDefault() ?? "";
            //txtEnglish.Text = __LangList.Where(w => w.wFieldName == "txtEnglish").Select(s => s.wValue).FirstOrDefault() ?? "";
            //txtKorean.Text = __LangList.Where(w => w.wFieldName == "txtKorean").Select(s => s.wValue).FirstOrDefault() ?? "";
            //txtJapanese.Text = __LangList.Where(w => w.wFieldName == "txtJapanese").Select(s => s.wValue).FirstOrDefault() ?? "";
            //txtThailand.Text = __LangList.Where(w => w.wFieldName == "txtThailand").Select(s => s.wValue).FirstOrDefault() ?? "";

            //txtMacau.Text = __LangList.Where(w => w.wFieldName == "txtMacau").Select(s => s.wValue).FirstOrDefault() ?? "";
            //txtPhilippines.Text = __LangList.Where(w => w.wFieldName == "txtPhilippines").Select(s => s.wValue).FirstOrDefault() ?? "";
            //txtAustralia.Text = __LangList.Where(w => w.wFieldName == "txtAustralia").Select(s => s.wValue).FirstOrDefault() ?? "";
            //txtKorea.Text = __LangList.Where(w => w.wFieldName == "txtKorea").Select(s => s.wValue).FirstOrDefault() ?? "";
            //txtUnitedStates.Text = __LangList.Where(w => w.wFieldName == "txtUnitedStates").Select(s => s.wValue).FirstOrDefault() ?? "";
            //txtItaly.Text = __LangList.Where(w => w.wFieldName == "txtItaly").Select(s => s.wValue).FirstOrDefault() ?? "";
            //txtCambodia.Text = __LangList.Where(w => w.wFieldName == "txtCambodia").Select(s => s.wValue).FirstOrDefault() ?? "";
            //txtMalaysia.Text = __LangList.Where(w => w.wFieldName == "txtMalaysia").Select(s => s.wValue).FirstOrDefault() ?? "";
            //txtVietnam.Text = __LangList.Where(w => w.wFieldName == "txtVietnam").Select(s => s.wValue).FirstOrDefault() ?? "";
            //txtSingapore.Text = __LangList.Where(w => w.wFieldName == "txtSingapore").Select(s => s.wValue).FirstOrDefault() ?? "";
            //txtCzechRepublic.Text = __LangList.Where(w => w.wFieldName == "txtCzechRepublic").Select(s => s.wValue).FirstOrDefault() ?? "";

            txtTitle.Text = __LangList.Where(w => w.wFieldName == "txtTitle").Select(s => s.wValue).FirstOrDefault() ?? txtTitle.Text;
            txtCommission.Text = __LangList.Where(w => w.wFieldName == "txtCommission").Select(s => s.wValue).FirstOrDefault() ?? txtCommission.Text;
            txtDeductMarkerInterest.Text = __LangList.Where(w => w.wFieldName == "txtDeductMarkerInterest").Select(s => s.wValue).FirstOrDefault() ?? txtDeductMarkerInterest.Text;
            txtActualreceivablesAmt.Text = __LangList.Where(w => w.wFieldName == "txtActualreceivablesAmt").Select(s => s.wValue).FirstOrDefault() ?? txtActualreceivablesAmt.Text;
            //txtBalanceOfPointOrExp.Text = __LangList.Where(w => w.wFieldName == "txtBalanceOfPointOrExp").Select(s => s.wValue).FirstOrDefault() ?? "";
            //txtReceiveOrPayInHKD.Text = __LangList.Where(w => w.wFieldName == "txtReceiveOrPayInHKD").Select(s => s.wValue).FirstOrDefault() ?? "";
            //txtValueInOrgCurr_1.Text = __LangList.Where(w => w.wFieldName == "txtValueInOrgCurr").Select(s => s.wValue).FirstOrDefault() ?? "";
            //txtValueInOrgCurr_2.Text = __LangList.Where(w => w.wFieldName == "txtValueInOrgCurr").Select(s => s.wValue).FirstOrDefault() ?? "";
            //txtValueInOrgCurr_3.Text = __LangList.Where(w => w.wFieldName == "txtValueInOrgCurr").Select(s => s.wValue).FirstOrDefault() ?? "";
            //txtTotalValueInHKD_1.Text = __LangList.Where(w => w.wFieldName == "txtTotalValueInHKD").Select(s => s.wValue).FirstOrDefault() ?? "";
            //txtTotalValueInHKD_2.Text = __LangList.Where(w => w.wFieldName == "txtTotalValueInHKD").Select(s => s.wValue).FirstOrDefault() ?? "";
            //txtTotalValueInHKD_3.Text = __LangList.Where(w => w.wFieldName == "txtTotalValueInHKD").Select(s => s.wValue).FirstOrDefault() ?? "";
            //  txtCommissionStar.Text = __LangList.Where(w => w.wFieldName == "txtCommissionStar").Select(s => s.wValue).FirstOrDefault() ?? "";
            //   txtPointsBalanceStar.Text = __LangList.Where(w => w.wFieldName == "txtPointsBalanceStar").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtStarRefOne.Text = __LangList.Where(w => w.wFieldName == "txtStarRefOne").Select(s => s.wValue).FirstOrDefault() ?? txtStarRefOne.Text;
            //txtStarRefTwo.Text = __LangList.Where(w => w.wFieldName == "txtStarRefTwo").Select(s => s.wValue).FirstOrDefault() ?? "";
            //  txtStarRefThree.Text = __LangList.Where(w => w.wFieldName == "txtStarRefThree").Select(s => s.wValue).FirstOrDefault() ?? "";
        }

        private void ChangeOutputFormat(TextBox txb) {
            if (txb == null || txb.Text == null) return;
            if (__LangCode == "en-GB") {
                txb.OutputFormat = "#,##0(TenK);-#,##0(TenK)";
            } else if (__LangCode == "ko-KR") {
                txb.OutputFormat = "#,##0(만);-#,##0(만)";
            } else if (__LangCode == "jp-JP") {
                txb.OutputFormat = "#,##0(万);-#,##0(万)";
            } else if (__LangCode == "th-TH") {
                txb.OutputFormat = "#,##0(หมื่น);-#,##0(หมื่น)";
            }


        }

        private void detail_Format(object sender, EventArgs e) {
            //2019-08-13  轉碼綁定數據 
            tbRoll_HKD.Value = __DataList.Where(w => w.wDataType == "Roll" && w.wCurrCode == "HKD").Select(s => s.wAmount ?? 0).FirstOrDefault();
            tbRoll_CNY.Value = __DataList.Where(w => w.wDataType == "Roll" && w.wCurrCode == "CNY").Select(s => s.wAmount ?? 0).FirstOrDefault();
            tbRoll_PHP.Value = __DataList.Where(w => w.wDataType == "Roll" && w.wCurrCode == "PHP").Select(s => s.wAmount ?? 0).FirstOrDefault();
            tbRoll_TWD.Value = __DataList.Where(w => w.wDataType == "Roll" && w.wCurrCode == "TWD").Select(s => s.wAmount ?? 0).FirstOrDefault();

            tbComm_HKD.Value = __DataList.Where(w => w.wDataType == "COMM" && w.wCurrCode == "HKD").Select(s => s.wAmount ?? 0).FirstOrDefault();
            tbComm_CNY.Value = __DataList.Where(w => w.wDataType == "COMM" && w.wCurrCode == "CNY").Select(s => s.wAmount ?? 0).FirstOrDefault();
            tbComm_PHP.Value = __DataList.Where(w => w.wDataType == "COMM" && w.wCurrCode == "PHP").Select(s => s.wAmount ?? 0).FirstOrDefault();
            //tbComm_AUD.Value = __DataList.Where(w => w.wDataType == "COMM" && w.wCurrCode == "AUD").Select(s => s.wAmount ?? 0).FirstOrDefault();
            //tbComm_KRW.Value = __DataList.Where(w => w.wDataType == "COMM" && w.wCurrCode == "KRW").Select(s => s.wAmount ?? 0).FirstOrDefault();
            tbComm_TWD.Value = __DataList.Where(w => w.wDataType == "COMM" && w.wCurrCode == "TWD").Select(s => s.wAmount ?? 0).FirstOrDefault();
            // tbComm_USD.Value = __DataList.Where(w => w.wDataType == "COMM" && w.wCurrCode == "USD").Select(s => s.wAmount ?? 0).FirstOrDefault();

            //2018-10-25 OP#22639, 優化糧單特批佣金顯示
            tbEXTRACOMM_ALL_TOTAL_HKD.Value = __DataList.Where(w => w.wDataType == "EXTRACOMM_ALL_TOTAL" && w.wCurrCode == "HKD").Select(s => s.wAmount ?? 0).FirstOrDefault();
            tbEXTRACOMM_ALL_TOTAL_CNY.Value = __DataList.Where(w => w.wDataType == "EXTRACOMM_ALL_TOTAL" && w.wCurrCode == "CNY").Select(s => s.wAmount ?? 0).FirstOrDefault();
            tbEXTRACOMM_ALL_TOTAL_PHP.Value = __DataList.Where(w => w.wDataType == "EXTRACOMM_ALL_TOTAL" && w.wCurrCode == "PHP").Select(s => s.wAmount ?? 0).FirstOrDefault();
           // tbEXTRACOMM_ALL_TOTAL_AUD.Value = __DataList.Where(w => w.wDataType == "EXTRACOMM_ALL_TOTAL" && w.wCurrCode == "AUD").Select(s => s.wAmount ?? 0).FirstOrDefault();
           // tbEXTRACOMM_ALL_TOTAL_KRW.Value = __DataList.Where(w => w.wDataType == "EXTRACOMM_ALL_TOTAL" && w.wCurrCode == "KRW").Select(s => s.wAmount ?? 0).FirstOrDefault();
            tbEXTRACOMM_ALL_TOTAL_TWD.Value = __DataList.Where(w => w.wDataType == "EXTRACOMM_ALL_TOTAL" && w.wCurrCode == "TWD").Select(s => s.wAmount ?? 0).FirstOrDefault();
           // tbEXTRACOMM_ALL_TOTAL_USD.Value = __DataList.Where(w => w.wDataType == "EXTRACOMM_ALL_TOTAL" && w.wCurrCode == "USD").Select(s => s.wAmount ?? 0).FirstOrDefault();

            tbEXTRACOMM_CUR_HOLD_HKD.Value = __DataList.Where(w => w.wDataType == "EXTRACOMM_CUR_HOLD" && w.wCurrCode == "HKD").Select(s => s.wAmount ?? 0).FirstOrDefault();
            tbEXTRACOMM_CUR_HOLD_CNY.Value = __DataList.Where(w => w.wDataType == "EXTRACOMM_CUR_HOLD" && w.wCurrCode == "CNY").Select(s => s.wAmount ?? 0).FirstOrDefault();
            tbEXTRACOMM_CUR_HOLD_PHP.Value = __DataList.Where(w => w.wDataType == "EXTRACOMM_CUR_HOLD" && w.wCurrCode == "PHP").Select(s => s.wAmount ?? 0).FirstOrDefault();
            //tbEXTRACOMM_CUR_HOLD_AUD.Value = __DataList.Where(w => w.wDataType == "EXTRACOMM_CUR_HOLD" && w.wCurrCode == "AUD").Select(s => s.wAmount ?? 0).FirstOrDefault();
           // tbEXTRACOMM_CUR_HOLD_KRW.Value = __DataList.Where(w => w.wDataType == "EXTRACOMM_CUR_HOLD" && w.wCurrCode == "KRW").Select(s => s.wAmount ?? 0).FirstOrDefault();
           // tbEXTRACOMM_CUR_HOLD_TWD.Value = __DataList.Where(w => w.wDataType == "EXTRACOMM_CUR_HOLD" && w.wCurrCode == "TWD").Select(s => s.wAmount ?? 0).FirstOrDefault();
           // tbEXTRACOMM_CUR_HOLD_USD.Value = __DataList.Where(w => w.wDataType == "EXTRACOMM_CUR_HOLD" && w.wCurrCode == "USD").Select(s => s.wAmount ?? 0).FirstOrDefault();

            tbEXTRACOMM_EXPIRE_HKD.Value = __DataList.Where(w => w.wDataType == "EXTRACOMM_EXPIRE" && w.wCurrCode == "HKD").Select(s => s.wAmount ?? 0).FirstOrDefault();
            tbEXTRACOMM_EXPIRE_CNY.Value = __DataList.Where(w => w.wDataType == "EXTRACOMM_EXPIRE" && w.wCurrCode == "CNY").Select(s => s.wAmount ?? 0).FirstOrDefault();
            tbEXTRACOMM_EXPIRE_PHP.Value = __DataList.Where(w => w.wDataType == "EXTRACOMM_EXPIRE" && w.wCurrCode == "PHP").Select(s => s.wAmount ?? 0).FirstOrDefault();
           // tbEXTRACOMM_EXPIRE_AUD.Value = __DataList.Where(w => w.wDataType == "EXTRACOMM_EXPIRE" && w.wCurrCode == "AUD").Select(s => s.wAmount ?? 0).FirstOrDefault();
           //  tbEXTRACOMM_EXPIRE_KRW.Value = __DataList.Where(w => w.wDataType == "EXTRACOMM_EXPIRE" && w.wCurrCode == "KRW").Select(s => s.wAmount ?? 0).FirstOrDefault();
            tbEXTRACOMM_EXPIRE_TWD.Value = __DataList.Where(w => w.wDataType == "EXTRACOMM_EXPIRE" && w.wCurrCode == "TWD").Select(s => s.wAmount ?? 0).FirstOrDefault();
           // tbEXTRACOMM_EXPIRE_USD.Value = __DataList.Where(w => w.wDataType == "EXTRACOMM_EXPIRE" && w.wCurrCode == "USD").Select(s => s.wAmount ?? 0).FirstOrDefault();

            tbEXTRACOMM_COMM_HKD.Value = __DataList.Where(w => w.wDataType == "EXTRACOMM_COMM" && w.wCurrCode == "HKD").Select(s => s.wAmount ?? 0).FirstOrDefault();
            tbEXTRACOMM_COMM_CNY.Value = __DataList.Where(w => w.wDataType == "EXTRACOMM_COMM" && w.wCurrCode == "CNY").Select(s => s.wAmount ?? 0).FirstOrDefault();
            tbEXTRACOMM_COMM_PHP.Value = __DataList.Where(w => w.wDataType == "EXTRACOMM_COMM" && w.wCurrCode == "PHP").Select(s => s.wAmount ?? 0).FirstOrDefault();
            //tbEXTRACOMM_COMM_AUD.Value = __DataList.Where(w => w.wDataType == "EXTRACOMM_COMM" && w.wCurrCode == "AUD").Select(s => s.wAmount ?? 0).FirstOrDefault();
           // tbEXTRACOMM_COMM_KRW.Value = __DataList.Where(w => w.wDataType == "EXTRACOMM_COMM" && w.wCurrCode == "KRW").Select(s => s.wAmount ?? 0).FirstOrDefault();
            tbEXTRACOMM_COMM_TWD.Value = __DataList.Where(w => w.wDataType == "EXTRACOMM_COMM" && w.wCurrCode == "TWD").Select(s => s.wAmount ?? 0).FirstOrDefault();
            //tbEXTRACOMM_COMM_USD.Value = __DataList.Where(w => w.wDataType == "EXTRACOMM_COMM" && w.wCurrCode == "USD").Select(s => s.wAmount ?? 0).FirstOrDefault();

            //if (__DataList.Where(w => w.wDataType == "DrinkToCash" && w.wAmount > 0).Any()) {
            //if (__LangCode == "en-GB") {
            //    txtRolling.Text = "Point to Cash this month";
            //} else {
            //    txtRolling.Text = "本月應收積分折現";
            //}
            //tbPaidCommTotalToHKD.Text = "+";
            //tbExp_HKD.Value = __DataList.Where(w => w.wDataType == "DrinkToCash" && w.wCurrCode == "HKD").Select(s => s.wAmount ?? 0).FirstOrDefault();
            //tbExp_CNY.Value = __DataList.Where(w => w.wDataType == "DrinkToCash" && w.wCurrCode == "CNY").Select(s => s.wAmount ?? 0).FirstOrDefault();
            //tbExp_PHP.Value = __DataList.Where(w => w.wDataType == "DrinkToCash" && w.wCurrCode == "PHP").Select(s => s.wAmount ?? 0).FirstOrDefault();
            // tbExp_AUD.Value = __DataList.Where(w => w.wDataType == "DrinkToCash" && w.wCurrCode == "AUD").Select(s => s.wAmount ?? 0).FirstOrDefault();
            // tbExp_KRW.Value = __DataList.Where(w => w.wDataType == "DrinkToCash" && w.wCurrCode == "KRW").Select(s => s.wAmount ?? 0).FirstOrDefault();
            //tbExp_TWD.Value = __DataList.Where(w => w.wDataType == "DrinkToCash" && w.wCurrCode == "TWD").Select(s => s.wAmount ?? 0).FirstOrDefault();
            //  tbExp_USD.Value = __DataList.Where(w => w.wDataType == "DrinkToCash" && w.wCurrCode == "USD").Select(s => s.wAmount ?? 0).FirstOrDefault();
            //} else {
            //if (__LangCode == "en-GB") {
            //    txtRolling.Text = "Expenses Payable this month";
            //} else if (__LangCode == "ko-KR") {
            //    txtRolling.Text = "금월 미지급 소비";
            //} else if (__LangCode == "ja-JP") {
            //    txtRolling.Text = "今月の未払消費";
            //} else if (__LangCode == "th-TH") {
            //    txtRolling.Text = "จำนวนเงินที่ต้องชำระเดือนนี้";

            //} else {
            //    txtRolling.Text = "本月應付消費";
            //}

            //tbPaidCommTotalToHKD.Text = "-";
            //tbExp_HKD.Value = __DataList.Where(w => w.wDataType == "EXP" && w.wCurrCode == "HKD").Select(s => s.wAmount ?? 0).FirstOrDefault();
            //tbExp_CNY.Value = __DataList.Where(w => w.wDataType == "EXP" && w.wCurrCode == "CNY").Select(s => s.wAmount ?? 0).FirstOrDefault();
            //tbExp_PHP.Value = __DataList.Where(w => w.wDataType == "EXP" && w.wCurrCode == "PHP").Select(s => s.wAmount ?? 0).FirstOrDefault();
            // tbExp_AUD.Value = __DataList.Where(w => w.wDataType == "EXP" && w.wCurrCode == "AUD").Select(s => s.wAmount ?? 0).FirstOrDefault();
            //  tbExp_KRW.Value = __DataList.Where(w => w.wDataType == "EXP" && w.wCurrCode == "KRW").Select(s => s.wAmount ?? 0).FirstOrDefault();
            //tbExp_TWD.Value = __DataList.Where(w => w.wDataType == "EXP" && w.wCurrCode == "TWD").Select(s => s.wAmount ?? 0).FirstOrDefault();
            //  tbExp_USD.Value = __DataList.Where(w => w.wDataType == "EXP" && w.wCurrCode == "USD").Select(s => s.wAmount ?? 0).FirstOrDefault();
            //}

            tbPenalty_HKD.Value = __DataList.Where(w => w.wDataType == "PENALTY" && w.wCurrCode == "HKD").Select(s => s.wAmount ?? 0).FirstOrDefault();
            tbPenalty_CNY.Value = __DataList.Where(w => w.wDataType == "PENALTY" && w.wCurrCode == "CNY").Select(s => s.wAmount ?? 0).FirstOrDefault();
            tbPenalty_PHP.Value = __DataList.Where(w => w.wDataType == "PENALTY" && w.wCurrCode == "PHP").Select(s => s.wAmount ?? 0).FirstOrDefault();
            //  tbPenalty_AUD.Value = __DataList.Where(w => w.wDataType == "PENALTY" && w.wCurrCode == "AUD").Select(s => s.wAmount ?? 0).FirstOrDefault();
            // tbPenalty_KRW.Value = __DataList.Where(w => w.wDataType == "PENALTY" && w.wCurrCode == "KRW").Select(s => s.wAmount ?? 0).FirstOrDefault();
            tbPenalty_TWD.Value = __DataList.Where(w => w.wDataType == "PENALTY" && w.wCurrCode == "TWD").Select(s => s.wAmount ?? 0).FirstOrDefault();
            // tbPenalty_USD.Value = __DataList.Where(w => w.wDataType == "PENALTY" && w.wCurrCode == "USD").Select(s => s.wAmount ?? 0).FirstOrDefault();

            tbPaidComm_HKD.Value = __DataList.Where(w => w.wDataType == "PAIDCOMM" && w.wCurrCode == "HKD").Select(s => s.wAmount ?? 0).FirstOrDefault();
            tbPaidComm_CNY.Value = __DataList.Where(w => w.wDataType == "PAIDCOMM" && w.wCurrCode == "CNY").Select(s => s.wAmount ?? 0).FirstOrDefault();
            tbPaidComm_PHP.Value = __DataList.Where(w => w.wDataType == "PAIDCOMM" && w.wCurrCode == "PHP").Select(s => s.wAmount ?? 0).FirstOrDefault();
            // tbPaidComm_AUD.Value = __DataList.Where(w => w.wDataType == "PAIDCOMM" && w.wCurrCode == "AUD").Select(s => s.wAmount ?? 0).FirstOrDefault();
            // tbPaidComm_KRW.Value = __DataList.Where(w => w.wDataType == "PAIDCOMM" && w.wCurrCode == "KRW").Select(s => s.wAmount ?? 0).FirstOrDefault();
            tbPaidComm_TWD.Value = __DataList.Where(w => w.wDataType == "PAIDCOMM" && w.wCurrCode == "TWD").Select(s => s.wAmount ?? 0).FirstOrDefault();
            // tbPaidComm_USD.Value = __DataList.Where(w => w.wDataType == "PAIDCOMM" && w.wCurrCode == "USD").Select(s => s.wAmount ?? 0).FirstOrDefault();

            //   tbTotalCommHKD.Value = __DataList.Where(w => w.wDataType == "COMM").Sum(s => s.wAmountHKD ?? 0);
            //if (__DataList.Where(w => w.wDataType == "DrinkToCash" && w.wAmount > 0).Any()) {
            //    tbTotalExpHKD.Value = __DataList.Where(w => w.wDataType == "DrinkToCash").Sum(s => s.wAmountHKD ?? 0);
            //} else {
            //    tbTotalExpHKD.Value = __DataList.Where(w => w.wDataType == "EXP").Sum(s => s.wAmountHKD ?? 0);
            //}

            //tbTotalPenaltyHKD.Value = __DataList.Where(w => w.wDataType == "PENALTY").Sum(s => s.wAmountHKD ?? 0);
            //tbTotalPaidCommHKD.Value = __DataList.Where(w => w.wDataType == "PAIDCOMM").Sum(s => s.wAmountHKD ?? 0);

            // tbPaidAmount.Value = (__DataList.Where(w => w.wDataType == "PAIDCOMM").Sum(s => s.wAmountHKD ?? 0)) / 10000;
            //  tbPointRemain.Value = (__DataList.Where(w => w.wDataType == "DRINKREMAIN").Sum(s => s.wAmountHKD ?? 0)) / 10000;
            //2019-08-15 實出佣金
            tbPaidCommTotalToHKD.Value = "$" + (__DataList.Where(w => w.wDataType == "PAIDCOMM" && w.wCurrCode == "HKD").Select(s => s.wAmount ?? 0).FirstOrDefault()
                                                + __DataList.Where(w => w.wDataType == "PAIDCOMM" && w.wCurrCode == "CNY").Select(s => s.wAmount ?? 0).FirstOrDefault()
                                                + __DataList.Where(w => w.wDataType == "PAIDCOMM" && w.wCurrCode == "PHP").Select(s => s.wAmount ?? 0).FirstOrDefault()
                                                + __DataList.Where(w => w.wDataType == "PAIDCOMM" && w.wCurrCode == "TWD").Select(s => s.wAmount ?? 0).FirstOrDefault()
                                                );
            //Sub report 01
            int _rollAgentCount = 0;
            _rollAgentCount = __RollAgentCountList.FirstOrDefault().wRollCount ?? 0;


            var _rptSalaryStatement_CommAll_DataList = __SubRollDataList
                                    .GroupBy(g => new { g.wCurrCode })
                                    .Select(cl => new {
                                        wCurrCode = cl.First().wCurrCode,
                                        wAgentAll_RollOrg = (cl.Sum(c => c.wAgentAll_RollOrg) ?? 0) / 10000,
                                        wAgentAll_RollOrgHKD = (cl.Sum(c => c.wAgentAll_RollOrgHKD) ?? 0) / 10000,
                                        wDnAgentAll_RollOrg = (cl.Sum(c => c.wDnAgentAll_RollOrg) ?? 0) / 10000,
                                        wDnAgentAll_RollOrgHKD = (cl.Sum(c => c.wDnAgentAll_RollOrgHKD) ?? 0) / 10000,
                                        wAllAgent_RollOrg = (cl.Sum(c => c.wAllAgent_RollOrg) ?? 0) / 10000,
                                        wAllAgent_RollOrgHKD = (cl.Sum(c => c.wAllAgent_RollOrgHKD) ?? 0) / 10000,
                                        wAgentAll_CommOrg = (cl.Sum(c => c.wAgentAll_CommOrg) ?? 0) / 10000,
                                        wAgentAll_CommOrgHKD = (cl.Sum(c => c.wAgentAll_CommOrgHKD) ?? 0) / 10000,
                                        wDnAgentAll_CommOrg = (cl.Sum(c => c.wDnAgentAll_CommOrg) ?? 0) / 10000,
                                        wDnAgentAll_CommOrgHKD = (cl.Sum(c => c.wDnAgentAll_CommOrgHKD) ?? 0) / 10000,
                                        wAllAgent_CommOrg = (cl.Sum(c => c.wAllAgent_CommOrg) ?? 0) / 10000,
                                        wAllAgent_CommOrgHKD = (cl.Sum(c => c.wAllAgent_CommOrgHKD) ?? 0) / 10000
                                    }).ToList();

            AtRptSalaryStatement_Summary_RollSub _subReport_Roll = new AtRptSalaryStatement_Summary_RollSub();

            //this.subReport1.Report = _subReport_Roll;
            //this.subReport1.Report.Parameters.Add(new Parameter() { Key = "pRollAgentCount", Value = _rollAgentCount.ToString(), PromptUser = false });

            _subReport_Roll.SetParam(__RollLangList, __LangCode);
            // this.subReport1.Report.DataSource = _rptSalaryStatement_CommAll_DataList;
            //Sub report 01

            //Sub report 02
            AtRptSalaryStatement_Summary_PointSub _subReport_Point = new AtRptSalaryStatement_Summary_PointSub();
            //  this.srBFPointSummary.Report = _subReport_Point;
            _subReport_Point.SetParam(__PointLangList, __LangCode);
            //  this.srBFPointSummary.Report.DataSource = __BFPointSummaryList;

            //Sub report 02

            var _rptSalaryStatement_Location_DataList = __SubRollDataList
                                .GroupBy(g => new { g.wLocationGrp })
                                .Select(cl => new {
                                    wLocationGrp = cl.First().wLocationGrp,
                                    wAllAgent_RollOrg = (cl.Sum(c => c.wAllAgent_RollOrg) ?? 0) / 10000

                                }).ToList();
            ////chartControl1
            //  Series _Series = this.chartControl1.Series["Series1"];

            string _tmpStr = "";
            if (_rptSalaryStatement_Location_DataList.Count > 0) {
                bool _sumPhpAmount = false;
                foreach (var item in _rptSalaryStatement_Location_DataList) {
                    if (item.wLocationGrp == "mac01") {
                        //_Series.Points.AddXY("澳門", (double)item.wAllAgent_RollOrg);
                        DoubleArray arrData = new DoubleArray(item.wAllAgent_RollOrg.ToString());
                        DataPoint _dp = new DataPoint();
                        if (__LangCode == "en-GB")
                            _tmpStr = "Macau";
                        else if (__LangCode == "ko-KR")
                            _tmpStr = "마카오";
                        else if (__LangCode == "ja-JP")
                            _tmpStr = "マカオ";
                        else if (__LangCode == "th-TH")
                            _tmpStr = "มาเก๊า";
                        else
                            _tmpStr = "澳門";

                        _dp.XValue = _tmpStr;
                        //_dp.XValue = (__LangCode == "en-US") ? "Macau" : "澳門";
                        _dp.YValues = arrData;
                        _dp.Backdrop = new Backdrop { Color = Color.FromArgb(255, 255, 204, 155) };
                        //_Series.Points.Add(_dp);
                    } else if ((item.wLocationGrp == "philip01" || item.wLocationGrp == "philip02") && !_sumPhpAmount) {
                        _sumPhpAmount = true;
                        decimal _amount = 0;
                        _amount = _rptSalaryStatement_Location_DataList.Where(w => w.wLocationGrp == "philip01" || w.wLocationGrp == "philip02").Sum(s => s.wAllAgent_RollOrg);
                        //_Series.Points.AddXY("菲律賓", (double)_amount);
                        DoubleArray arrData = new DoubleArray(_amount.ToString());
                        DataPoint _dp = new DataPoint();
                        if (__LangCode == "en-GB")
                            _tmpStr = "Philippines";
                        else if (__LangCode == "ko-KR")
                            _tmpStr = "필리핀";
                        else if (__LangCode == "ja-JP")
                            _tmpStr = "フィリピン";
                        else if (__LangCode == "th-TH")
                            _tmpStr = "ฟิลิปปินส์";
                        else
                            _tmpStr = "菲律賓";

                        _dp.XValue = _tmpStr;
                        //_dp.XValue = (__LangCode == "en-US") ? "Philippines" : "菲律賓";
                        _dp.YValues = arrData;
                        _dp.Backdrop = new Backdrop { Color = Color.FromArgb(255, 204, 88, 85) };
                        //_Series.Points.Add(_dp);
                    } else if (item.wLocationGrp == "aust01") {
                        //_Series.Points.AddXY("澳洲", (double)item.wAllAgent_RollOrg);
                        DoubleArray arrData = new DoubleArray(item.wAllAgent_RollOrg.ToString());
                        DataPoint _dp = new DataPoint();
                        if (__LangCode == "en-GB")
                            _tmpStr = "Australia";
                        else if (__LangCode == "ko-KR")
                            _tmpStr = "호주";
                        else if (__LangCode == "ja-JP")
                            _tmpStr = "オーストラリア";
                        else if (__LangCode == "th-TH")
                            _tmpStr = "ออสเตรเลีย";
                        else
                            _tmpStr = "澳洲";

                        _dp.XValue = _tmpStr;
                        //_dp.XValue = (__LangCode == "en-US") ? "Australia" : "澳洲";
                        _dp.YValues = arrData;
                        _dp.Backdrop = new Backdrop { Color = Color.FromArgb(255, 129, 158, 67) };
                        //  _Series.Points.Add(_dp);
                        //_Series.Backdrop.Color = System.Drawing.Color.FromArgb(255, 129, 158, 67);
                    } else if (item.wLocationGrp == "kor01") {
                        //_Series.Points.AddXY("韓國", (double)item.wAllAgent_RollOrg);
                        DoubleArray arrData = new DoubleArray(item.wAllAgent_RollOrg.ToString());
                        DataPoint _dp = new DataPoint();
                        if (__LangCode == "en-GB")
                            _tmpStr = "Korea";
                        else if (__LangCode == "ko-KR")
                            _tmpStr = "한국";
                        else if (__LangCode == "ja-JP")
                            _tmpStr = "韓国";
                        else if (__LangCode == "th-TH")
                            _tmpStr = "เกาหลี";
                        else
                            _tmpStr = "韓國";

                        _dp.XValue = _tmpStr;
                        //_dp.XValue = (__LangCode == "en-US") ? "Korea" : "韓國";
                        _dp.YValues = arrData;
                        _dp.Backdrop = new Backdrop { Color = Color.FromArgb(255, 209, 201, 162) };
                        // _Series.Points.Add(_dp);
                        //_Series.Backdrop.Color = System.Drawing.Color.FromArgb(255, 209, 201, 162);
                    }
                }
            }

            //for (int i = 0; i < _Series.Points.Count; i++) {
            //    Marker m = new Marker();
            //    m.Style = MarkerStyle.Pyramid;
            //    m.Backdrop = new Backdrop(BackdropStyle.Transparent, Color.White, Color.Black, GradientType.Vertical, HatchStyle.DottedGrid, null, PicturePutStyle.Stretched);
            //    m.Line = new DataDynamics.ActiveReports.Chart.Graphics.Line(Color.White);
            //    string format = _Series.Points[i].XValue.ToString().Replace(" ", "\n") + "\n" + "{Pct:#}%";
            //    m.Label = new LabelInfo(
            //        new DataDynamics.ActiveReports.Chart.Graphics.Line(Color.Transparent, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None),
            //        new Backdrop(BackdropStyle.Transparent, Color.White, Color.Black, GradientType.Vertical, HatchStyle.DottedGrid, null, PicturePutStyle.Stretched),
            //        new FontInfo(Color.Black, new Font("微軟正黑體", ((__LangCode == "en-GB") ? 8 : 10))),
            //        format,
            //        Alignment.Bottom);
            //    m.LabelDistanceFactor = 0.5F;
            //    _Series.Points[i].Marker = m;
            //}

            List<GetSettleTranSumLastSixMth_ReportResult> _roll = __LastSixMthList.Where(w => w.wDataType == "ROLLING").OrderBy(o => o.wYearMth).ToList();
            //ccRolling
            //if (__LangCode == "en-GB") {
            //    this.ccRolling.ChartAreas[0].Axes["AxisY"].Title = "Rolling ($100 million)";
            //    this.ccCommission.ChartAreas[0].Axes["AxisY"].Title = "Commission ($10 thousand)";
            //    this.ccExpense.ChartAreas[0].Axes["AxisY"].Title = "Expenses ($10 thousand)";
            //} else if (__LangCode == "ko-KR") {
            //    this.ccRolling.ChartAreas[0].Axes["AxisY"].Title = "롤링($억)";
            //    this.ccCommission.ChartAreas[0].Axes["AxisY"].Title = "커미션($만)";
            //    this.ccExpense.ChartAreas[0].Axes["AxisY"].Title = "소비($만)";
            //} else if (__LangCode == "ja-JP") {
            //    this.ccRolling.ChartAreas[0].Axes["AxisY"].Title = "ローリングチップ($億)";
            //    this.ccCommission.ChartAreas[0].Axes["AxisY"].Title = "マージンコミッション($万)";
            //    this.ccExpense.ChartAreas[0].Axes["AxisY"].Title = "消費($万)";
            //} else if (__LangCode == "th-TH") {
            //    this.ccRolling.ChartAreas[0].Axes["AxisY"].Title = "ชิปเปลี่ยน($ร้อยล้าน)";
            //    this.ccCommission.ChartAreas[0].Axes["AxisY"].Title = "คอมมิชชั่น($หมื่น)";
            //    this.ccExpense.ChartAreas[0].Axes["AxisY"].Title = "ใช้จ่าย($หมื่น)";
            //}

            //Series _series_rolling = this.ccRolling.Series["Series1"];
            //_series_rolling.Backdrop.Color = Color.FromArgb(255, 179, 173, 138);
            foreach (var item in _roll) {
                string _xValue = "";
                if (__LangCode == "en-GB" || __LangCode == "th-TH") {
                    string _fullMonthName = new DateTime(2016, Int32.Parse(item.wYearMth.Substring(4, 2)), 1).ToString("MMMM", CultureInfo.InvariantCulture);
                    _xValue = _fullMonthName + " " + item.wYearMth.Substring(0, 4);
                } else if (__LangCode == "ko-KR") {
                    _xValue = item.wYearMth.Substring(2, 2) + "년" + item.wYearMth.Substring(4, 2) + "월";
                } else {
                    _xValue = item.wYearMth.Substring(2, 2) + "年" + item.wYearMth.Substring(4, 2) + "月";
                }


                //_series_rolling.Points.AddXY(_xValue, (double)item.wAmount);
            }
            List<GetSettleTranSumLastSixMth_ReportResult> _comm = __LastSixMthList.Where(w => w.wDataType == "COMMISSION").OrderBy(o => o.wYearMth).ToList();
            //ccCommission
            //Series _series_comm = this.ccCommission.Series["Series1"];
            //_series_comm.Backdrop.Color = Color.FromArgb(255, 240, 184, 137);
            foreach (var item in _comm) {
                string _xValue = "";
                if (__LangCode == "en-GB" || __LangCode == "th-TH") {
                    string _fullMonthName = new DateTime(2016, Int32.Parse(item.wYearMth.Substring(4, 2)), 1).ToString("MMMM", CultureInfo.InvariantCulture);
                    _xValue = _fullMonthName + " " + item.wYearMth.Substring(0, 4);
                } else if (__LangCode == "ko-KR") {
                    _xValue = item.wYearMth.Substring(2, 2) + "년" + item.wYearMth.Substring(4, 2) + "월";
                } else {
                    _xValue = item.wYearMth.Substring(2, 2) + "年" + item.wYearMth.Substring(4, 2) + "月";
                }

                // _series_comm.Points.AddXY(_xValue, (double)item.wAmount);
            }
            List<GetSettleTranSumLastSixMth_ReportResult> _exp = __LastSixMthList.Where(w => w.wDataType == "EXPENSE").OrderBy(o => o.wYearMth).ToList();
            //ccExpense
            //Series _series_exp = this.ccExpense.Series["Series1"];
            //_series_exp.Backdrop.Color = Color.FromArgb(255, 126, 154, 68);
            foreach (var item in _exp) {
                string _xValue = "";
                if (__LangCode == "en-GB" || __LangCode == "th-TH") {
                    string _fullMonthName = new DateTime(2016, Int32.Parse(item.wYearMth.Substring(4, 2)), 1).ToString("MMMM", CultureInfo.InvariantCulture);
                    _xValue = _fullMonthName + " " + item.wYearMth.Substring(0, 4);
                } else if (__LangCode == "ko-KR") {
                    _xValue = item.wYearMth.Substring(2, 2) + "년" + item.wYearMth.Substring(4, 2) + "월";
                } else {
                    _xValue = item.wYearMth.Substring(2, 2) + "年" + item.wYearMth.Substring(4, 2) + "月";
                }

                // _series_exp.Points.AddXY(_xValue, (double)item.wAmount);
            }

            //if (__MthEndAgentRankingList.Any()) {
            //    if (__MthEndAgentRankingList.FirstOrDefault().wPercentage > 0) {
            //        ptUp.Visible = true;
            //    } else {
            //        ptDown.Visible = true;
            //    }
            //    txtPercentage.Text = Math.Abs(__MthEndAgentRankingList.FirstOrDefault().wPercentage ?? 0).ToString("#,###");
            //    txtRank.Text = __MthEndAgentRankingList.FirstOrDefault().wRollingRank.ToString();
            //} else {
            //    txtPercentage.Text = "-";
            //    txtRank.Text = "-";
            //}

            //if (__LangCode == "en-GB") {
            //    lblPastMthCompare.Text = "Comparing to the performance of this account of last month";
            //    lblRank.Text = "The performance of this account ranks in the Group";
            //    lblNumber.Text = "No.";
            //    lblRankUnit.Text = "";
            //} else if (__LangCode == "ko-KR") {
            //    lblPastMthCompare.Text = "전월 대비 본 계정 실적";
            //    lblRank.Text = "본 계정의 그룹 실적 순";
            //    lblNumber.Text = "위";
            //    lblRankUnit.Text = "위";
            //} else if (__LangCode == "ja-JP") {
            //    lblPastMthCompare.Text = "今月の全ライン総ローリング数";
            //    lblRank.Text = "原通貨当アカウント";
            //    lblNumber.Text = "下位";
            //    lblRankUnit.Text = "";
            //} else if (__LangCode == "th-TH") {
            //    lblPastMthCompare.Text = "ผลงานลูกค้านี้เทียบกับเดือนก่อน";
            //    lblRank.Text = "ผลงานลูกค้านี้ในกรุ๊ปอยู่ลำดับที่";
            //    lblNumber.Text = " ";
            //    lblRankUnit.Text = "";
            //} else {
            //    lblPastMthCompare.Text = "對比上月本戶業績";
            //    lblRank.Text = "本戶於集團業績排名";
            //    lblNumber.Text = "第";
            //    lblRankUnit.Text = "位";
            //}

        }

        private void reportFooter1_Format(object sender, EventArgs e) {
            //if (__LangCode == "en-GB")
            //    txtAppMsg.Text = "Download Suncity APP to check the latest account message";
            //else if (__LangCode == "ja-JP")
            //    txtAppMsg.Text = "Suncity APPをダウンロードして最新アカウント情報を閲覧";
            //else if (__LangCode == "ko-KR")
            //    txtAppMsg.Text = "선시티APPS다운로드로  본 계정의 최신정보를 확인하세요";
            //else if (__LangCode == "th-TH")
            //    txtAppMsg.Text = "ดาวน์โหลด APP จากซันซิตี้เพื่อตรวจข้อมูลบัญชีล่าสุด";
            //else
            //    txtAppMsg.Text = "下載太陽城APPS 查詢最新帳戶信息";

        }

        private void CheckField(TextBox txb) {
            if (txb == null || txb.Text == null) return;
            string _text = txb.Text.ToString().Trim();
            if (string.IsNullOrEmpty(_text) || _text == "萬" || _text == "$" || _text == "0萬" || _text == "0$") {
                txb.Text = string.Empty;
            } else {
                if (_text.Contains("-")) {
                    txb.ForeColor = Color.Red;
                } else {
                    txb.ForeColor = Color.Black;
                }
            }
        }
        //*//* wcf end*/

        private void pageHeader_Format(object sender, EventArgs e) {

            //txtTitleName.Text = GetRptTranslatedCode(__LangCode, "txtTitleName", "", txtTitleName.Text);
            //txtNo.Text = GetRptTranslatedCode(__LangCode, "txtNo", ":", txtNo.Text);
            //txtFullName.Text = GetRptTranslatedCode(__LangCode, "txtFullName", ":", txtFullName.Text);
            //lblPrintedSite.Text = GetRptTranslatedCode(__LangCode, "txtPrintLocation", ":", lblPrintedSite.Text);
            //lblClubName.Text = GetRptTranslatedCode(__LangCode, "txtClubName", ":", lblClubName.Text);
            //lblUpdBy.Text = GetRptTranslatedCode(__LangCode, "txtUpdBy", ":", lblUpdBy.Text);
            //lblPrintDate.Text = GetRptTranslatedCode(__LangCode, "txtPrintDate", ":", lblPrintDate.Text);
            //txtC_Roll.Text = GetRptTranslatedCode(__LangCode, "txtRollC", "", txtC_Roll.Text);
            //txtC_Comm.Text = GetRptTranslatedCode(__LangCode, "txtC_Comm", "", txtC_Comm.Text);
            //txtS_Roll.Text = GetRptTranslatedCode(__LangCode, "txtRollS", "", txtS_Roll.Text);
            //txtS_Comm.Text = GetRptTranslatedCode(__LangCode, "txtS_Comm", "", txtS_Comm.Text);
            //txtI_Roll.Text = GetRptTranslatedCode(__LangCode, "txtRollI", "", txtI_Roll.Text);
            //txtI_Comm.Text = GetRptTranslatedCode(__LangCode, "txtI_Comm", "", txtI_Comm.Text);
            //txtDn_Roll.Text = GetRptTranslatedCode(__LangCode, "txtRollDn", "", txtDn_Roll.Text);
            //txtDn_Comm.Text = GetRptTranslatedCode(__LangCode, "txtDiffIncome", "", txtDn_Comm.Text);
            //txtCurTotDrink.Text = GetRptTranslatedCode(__LangCode, "txtAvailDrink", "", txtCurTotDrink.Text);
            //txtBFDrink.Text = GetRptTranslatedCode(__LangCode, "txtBFDrink", "", txtBFDrink.Text);
            //txtCurTotExp.Text = GetRptTranslatedCode(__LangCode, "txtExpense", "", txtCurTotExp.Text);
            //txtCurTotExp_Card.Text = GetRptTranslatedCode(__LangCode, "txtCardExpense", "", txtCurTotExp_Card.Text);
            //txtDrinkTotRemain.Text = GetRptTranslatedCode(__LangCode, "txtDrinkBal", "", txtDrinkTotRemain.Text);
            //lblTotal.Text = GetRptTranslatedCode(__LangCode, "txtTotal", "", lblTotal.Text);
            //txtAgentRolling.Text = GetRptTranslatedCode(__LangCode, "txtAgentTotalRolling", ":", txtAgentRolling.Text);
            //txtShareAllRolling.Text = GetRptTranslatedCode(__LangCode, "txtLineTotalRolling", txtShareAllRolling.Text);
            //lblBFExp.Text = GetRptTranslatedCode(__LangCode, "txtAccExp", ":", lblBFExp.Text);
            //lblBFPenalty.Text = GetRptTranslatedCode(__LangCode, "txtAccOverdueInterest", ":", lblBFPenalty.Text);
            //lblBFExpDeduct.Text = GetRptTranslatedCode(__LangCode, "txtCommDeductExp", ":", lblBFExpDeduct.Text);
            //lblPenaltyDeduct.Text = GetRptTranslatedCode(__LangCode, "txtCommDeductExpireInt", ":", lblPenaltyDeduct.Text);
            //txtExpRemain.Text = GetRptTranslatedCode(__LangCode, "txtAccDrinkOverUse", ":", txtExpRemain.Text);
            //lblDrinkToCash.Text = GetRptTranslatedCode(__LangCode, "txtDrinkToCash", ":", lblDrinkToCash.Text);
            //txtBalance.Text = GetRptTranslatedCode(__LangCode, "txtBalance", ":", txtBalance.Text);
            //txtBal.Text = GetRptTranslatedCode(__LangCode, "txtBalance", ":", txtBal.Text);
            //txtCustomerSignature.Text = GetRptTranslatedCode(__LangCode, "txtCustomerSignature", ":", txtCustomerSignature.Text);
            //lblTotComm.Text = GetRptTranslatedCode(__LangCode, "txtReceivable", "", lblTotComm.Text);
            //lblSymbolPaid.Text = GetRptTranslatedCode(__LangCode, "txtPayable", "", lblSymbolPaid.Text);
            //txtMacauDrinkTransfer.Text = GetRptTranslatedCode(__LangCode, "txtMacauDrinkTransfer", "", txtMacauDrinkTransfer.Text);
        }

        private void reportHeader1_Format(object sender, EventArgs e) {

            //txtTitleName.Text = GetRptTranslatedCode(__LangCode, "txtTitleName", "", txtTitleName.Text, "rSalarySummary");

            //if (__LangCode.ToString() == "zh-TW" || __LangCode.ToString() == "ja-JP" || __LangCode.ToString() == "ko-KR") {
            //    txtTitleName.Text = txtTitleName.Text.Replace("<wYear>", __YearMth.Substring(0, 4));
            //    txtTitleName.Text = txtTitleName.Text.Replace("<wMonth>", __YearMth.Substring(4, 2));
            //}
            //else {
            //    DateTime _sDate = DateTime.ParseExact(__YearMth.Substring(0, 4) + "-" + __YearMth.Substring(4, 2) + "-01", ConstantString.STR_DATE,
            //                   System.Globalization.CultureInfo.InvariantCulture);
            //    string _sYearMth = _sDate.ToString("MMMM, yyyy", System.Globalization.CultureInfo.CreateSpecificCulture("en-US"));
            //    txtTitleName.Text = txtTitleName.Text.Replace("<MMM-YYYY>", _sYearMth);
            //}
        }
    }
}
