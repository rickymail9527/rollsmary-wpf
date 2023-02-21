using System;
using System.Collections.Generic;
using System.Drawing;
using System.Linq;
using DataDynamics.ActiveReports;
using DataDynamics.ActiveReports.Document;
using RollsMary.Data.DataContext.ReportContext;

namespace RollsMary.Data.ReportTemplate.ActiveReport {
    /// <summary>
    /// Summary description for AtRptSalary_Complex.
    /// </summary>
    public partial class AtRptSalaryStatement_PointExpDtl : DataDynamics.ActiveReports.ActiveReport {
        //private List<GetMthEndRpt_ComplexResult> __SubDataList;
        private List<GetSettleTranDtlSumPointExpDtl_ReportResult> __SubDataList;
        private List<GetSettleTranDtlSumDeduct_ReportResult> __deductLst;
        private List<GetRptLangResult> __LangList;
        private string __LangCode = "zh-TW";
        private string __YearMth = "";


        public AtRptSalaryStatement_PointExpDtl() {
            //
            // Required for Windows Form Designer support
            //

            InitializeComponent();
            this.Document.Printer.PrinterName = "";
            this.PageSettings.Orientation = PageOrientation.Portrait;
            this.PageSettings.PaperKind = System.Drawing.Printing.PaperKind.A4;
            this.PageSettings.Margins = new Margins((float)0.2, (float)0.2, (float)0.2, (float)0.2);
        }

        public void SetParam(List<GetSettleTranDtlSumPointExpDtl_ReportResult> _SubDatalst, List<GetSettleTranDtlSumDeduct_ReportResult> _deductLst, string _YearMth, List<GetRptLangResult> _LangList, string pLangCode) {
            __SubDataList = _SubDatalst;
            __deductLst = _deductLst;
            __YearMth = _YearMth;
            __LangList = _LangList;
            __LangCode = pLangCode;

            if (pLangCode == "en-GB") {
                tbTranditionalChinese.Text = "";
                tbEnglish.Text = "✓";
            } else if (pLangCode == "ko-KR") {
                tbTranditionalChinese.Text = "";
                tbKorean.Text = "✓";
            } else if (pLangCode == "ja-JP") {
                tbTranditionalChinese.Text = "";
                tbJapanese.Text = "✓";
            } else if (pLangCode == "th-TH") {
                tbTranditionalChinese.Text = "";
                tbThailand.Text = "✓";
            }
            BindingLangList();
        }

        private void BindingLangList() {
            txtTranditionalChinese.Text = __LangList.Where(w => w.wFieldName == "txtTranditionalChinese").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtSimplifiedChinese.Text = __LangList.Where(w => w.wFieldName == "txtSimplifiedChinese").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtEnglish.Text = __LangList.Where(w => w.wFieldName == "txtEnglish").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtKorean.Text = __LangList.Where(w => w.wFieldName == "txtKorean").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtJapanese.Text = __LangList.Where(w => w.wFieldName == "txtJapanese").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtThailand.Text = __LangList.Where(w => w.wFieldName == "txtThailand").Select(s => s.wValue).FirstOrDefault() ?? "";

            txtMacau.Text = __LangList.Where(w => w.wFieldName == "txtMacau").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtPhilippines.Text = __LangList.Where(w => w.wFieldName == "txtPhilippines").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtAustralia.Text = __LangList.Where(w => w.wFieldName == "txtAustralia").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtKorea.Text = __LangList.Where(w => w.wFieldName == "txtKorea").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtUnitedStates.Text = __LangList.Where(w => w.wFieldName == "txtUnitedStates").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtItaly.Text = __LangList.Where(w => w.wFieldName == "txtItaly").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtCambodia.Text = __LangList.Where(w => w.wFieldName == "txtCambodia").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtMalaysia.Text = __LangList.Where(w => w.wFieldName == "txtMalaysia").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtVietnam.Text = __LangList.Where(w => w.wFieldName == "txtVietnam").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtSingapore.Text = __LangList.Where(w => w.wFieldName == "txtSingapore").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtCzechRepublic.Text = __LangList.Where(w => w.wFieldName == "txtCzechRepublic").Select(s => s.wValue).FirstOrDefault() ?? "";

            txtTitle.Text = __LangList.Where(w => w.wFieldName == "txtTitle").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtMacau_1.Text = __LangList.Where(w => w.wFieldName == "txtMacau").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtPhilippines_1.Text = __LangList.Where(w => w.wFieldName == "txtPhilippines").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtAustralia_1.Text = __LangList.Where(w => w.wFieldName == "txtAustralia").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtKorea_1.Text = __LangList.Where(w => w.wFieldName == "txtKorea").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtVietnam_1.Text = __LangList.Where(w => w.wFieldName == "txtVietnam").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtCambodia_1.Text = __LangList.Where(w => w.wFieldName == "txtCambodia").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtGiftPoints.Text = __LangList.Where(w => w.wFieldName == "txtGiftPoints").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtBFTelbPoints.Text = __LangList.Where(w => w.wFieldName == "txtBFTelbPoints").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtMonthlyInterestPoints.Text = __LangList.Where(w => w.wFieldName == "txtMonthlyInterestPoints").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtCurTelbPoints.Text = __LangList.Where(w => w.wFieldName == "txtCurTelbPoints").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtAccumulatedPoints.Text = __LangList.Where(w => w.wFieldName == "txtAccumulatedPoints").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtPointsOfTheMonth.Text = __LangList.Where(w => w.wFieldName == "txtPointsOfTheMonth").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtTotalPoints.Text = __LangList.Where(w => w.wFieldName == "txtTotalPoints").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtAccumulatedAmountOwed.Text = __LangList.Where(w => w.wFieldName == "txtAccumulatedAmountOwed").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtExpenses.Text = __LangList.Where(w => w.wFieldName == "txtExpenses").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtCardExpenses.Text = (__LangList.Where(w => w.wFieldName == "txtCardExpenses").Select(s => s.wValue).FirstOrDefault() ?? "") + "¹";
            txtTotalExpenses.Text = (__LangList.Where(w => w.wFieldName == "txtTotalExpenses").Select(s => s.wValue).FirstOrDefault() ?? "");
            txtPointBalance.Text = __LangList.Where(w => w.wFieldName == "txtPointBalance").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtCurrentBalance.Text = __LangList.Where(w => w.wFieldName == "txtCurrentBalance").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtRuleOne.Text = __LangList.Where(w => w.wFieldName == "txtRuleOne").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtRuleTwo.Text = __LangList.Where(w => w.wFieldName == "txtRuleTwo").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtRuleThree.Text = __LangList.Where(w => w.wFieldName == "txtRuleThree").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtUniversal.Text = __LangList.Where(w => w.wFieldName == "txtUniversal").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtUniversal2.Text = __LangList.Where(w => w.wFieldName == "txtUniversal").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtUniversalWynn.Text = __LangList.Where(w => w.wFieldName == "txtUniversalWynn").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtUniversalWynn2.Text = __LangList.Where(w => w.wFieldName == "txtUniversalWynn").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtNotUniversal.Text = __LangList.Where(w => w.wFieldName == "txtNotUniversalWynn").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtBFCardExp.Text = __LangList.Where(w => w.wFieldName == "txtBFCardExp").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtIncludeCardExp.Text = __LangList.Where(w => w.wFieldName == "txtIncludeCardExp").Select(s => s.wValue).FirstOrDefault() ?? "";
        }

        private void detail_Format(object sender, EventArgs e) {
            //CheckField(tbHKDShareDtl_M);
            //CheckField(tbCNYShareDtl_M);
            //CheckField(tbHKDNonShareDtl_M);
            //CheckField(tbCNYNonShareDtl_M);
            //CheckField(tbPHPDtl_P);
            //CheckField(tbHKDDtl_P);
            //CheckField(tbCNYDtl_P);
            //CheckField(tbAUDDtl_A);
            //CheckField(tbHKDDtl_A);
            //CheckField(tbCNYDtl_A);
            //CheckField(tbKRWDtl_K);
            //CheckField(tbCNYDtl_K);
        }

        private void reportFooter1_Format(object sender, EventArgs e) {
            if (__LangCode == "en-GB")
                txtAppMsg.Text = "Download Suncity APP to check the latest account message";
            else if (__LangCode == "ja-JP")
                txtAppMsg.Text = "Suncity APPをダウンロードして最新アカウント情報を閲覧";
            else if (__LangCode == "ko-KR")
                txtAppMsg.Text = "선시티APPS다운로드로  본 계정의 최신정보를 확인하세요";
            else if (__LangCode == "th-TH")
                txtAppMsg.Text = "ดาวน์โหลด APP จากซันซิตี้เพื่อตรวจข้อมูลบัญชีล่าสุด";
            else
                txtAppMsg.Text = "下載太陽城APPS 查詢最新帳戶信息";
        }

        private void CheckField(TextBox txb) {
            if (txb == null || txb.Text == null) return;
            string _text = txb.Text.ToString().Trim();
            if (string.IsNullOrEmpty(_text) || _text == "(TenK)" || _text == "萬" || _text == "$" || _text == "0萬" || _text == "0$" || _text == "0") {
                txb.Text = string.Empty;
            } else {
                if (_text.Contains("-")) {
                    txb.ForeColor = Color.Red;
                } else {
                    txb.ForeColor = Color.Black;
                }
            }
        }

        private void pageHeader_Format(object sender, EventArgs e) {
            if (__SubDataList.Count() > 0) {
                List<GetSettleTranDtlSumPointExpDtl_ReportResult> _rtn;
                //贈送積分
                //_rtn = __SubDataList.Where(q => q.wProcessType == "BONUS_POINT").ToList();
                //if (_rtn.Count() > 0) {
                //    txtBonusHKD.Value = _rtn.FirstOrDefault().wHKD;
                //    txtBonusHKDNonShare.Value = _rtn.FirstOrDefault().wHKD_NonShare;
                //    txtBonusPHP.Value = _rtn.FirstOrDefault().wPHP;
                //    txtBonusAUD.Value = _rtn.FirstOrDefault().wAUD;
                //    txtBonusKRW.Value = _rtn.FirstOrDefault().wKRW;
                //}

                //前累電投積分
                _rtn = __SubDataList.Where(q => q.wProcessType == "BF_TELB_POINT").ToList();
                if (_rtn.Count() > 0) {
                    txtBFTelbDrinkHKD_M.Value = _rtn.FirstOrDefault().wMacau_HKD_Share;
                    txtBFTelbDrinkWynnHKD_M.Value = _rtn.FirstOrDefault().wMacau_HKD_WynnShare;
                    txtBFTelbDrinkCNY_M.Value = _rtn.FirstOrDefault().wMacau_CNY_Share;
                    txtBFTelbDrinkWynnCNY_M.Value = _rtn.FirstOrDefault().wMacau_CNY_WynnShare;

                    txtBFTelbDrinkHKDNonShare_M.Value = _rtn.FirstOrDefault().wMacau_HKD_NonShare;
                    txtBFTelbDrinkCNYNonShare_M.Value = _rtn.FirstOrDefault().wMacau_CNY_NonShare;

                    txtBFTelbDrinkPHP_P.Value = _rtn.FirstOrDefault().wPhilips_PHP;
                    txtBFTelbDrinkHKD_P.Value = _rtn.FirstOrDefault().wPhilips_HKD;
                    txtBFTelbDrinkCNY_P.Value = _rtn.FirstOrDefault().wPhilips_CNY;
                    txtBFTelbDrinkTWD_P.Value = _rtn.FirstOrDefault().wPhilips_TWD;

                    txtBFTelbDrinkAUD_A.Value = _rtn.FirstOrDefault().wAust_AUD;
                    txtBFTelbDrinkHKD_A.Value = _rtn.FirstOrDefault().wAust_HKD;
                    txtBFTelbDrinkCNY_A.Value = _rtn.FirstOrDefault().wAust_CNY;

                    txtBFTelbDrinkKRW_K.Value = _rtn.FirstOrDefault().wKorea_KRW;
                    txtBFTelbDrinkCNY_K.Value = _rtn.FirstOrDefault().wKorea_CNY;

                    txtBFTelbDrinkHKD_V.Value = _rtn.FirstOrDefault().wVietnam_HKD;
                    txtBFTelbDrinkCNY_V.Value = _rtn.FirstOrDefault().wVietnam_CNY;
                    txtBFTelbDrinkUSD_V.Value = _rtn.FirstOrDefault().wVietnam_USD;

                    txtBFTelbDrinkHKD_C.Value = _rtn.FirstOrDefault().wCambodia_HKD;
                    txtBFTelbDrinkCNY_C.Value = _rtn.FirstOrDefault().wCambodia_CNY;
                    txtBFTelbDrinkUSD_C.Value = _rtn.FirstOrDefault().wCambodia_USD;
                }
                //月息積分
                _rtn = __SubDataList.Where(q => q.wProcessType == "MTHINT_POINT").ToList();
                if (_rtn.Count() > 0) {
                    txtMthIntDrinkHKD_M.Value = _rtn.FirstOrDefault().wMacau_HKD_Share;
                    txtMthIntDrinkWynnHKD_M.Value = _rtn.FirstOrDefault().wMacau_HKD_WynnShare;
                    txtMthIntDrinkCNY_M.Value = _rtn.FirstOrDefault().wMacau_CNY_Share;
                    txtMthIntDrinkWynnCNY_M.Value = _rtn.FirstOrDefault().wMacau_CNY_WynnShare;

                    txtMthIntDrinkHKDNonShare_M.Value = _rtn.FirstOrDefault().wMacau_HKD_NonShare;
                    txtMthIntDrinkCNYNonShare_M.Value = _rtn.FirstOrDefault().wMacau_CNY_NonShare;

                    txtMthIntDrinkPHP_P.Value = _rtn.FirstOrDefault().wPhilips_PHP;
                    txtMthIntDrinkHKD_P.Value = _rtn.FirstOrDefault().wPhilips_HKD;
                    txtMthIntDrinkCNY_P.Value = _rtn.FirstOrDefault().wPhilips_CNY;
                    txtMthIntDrinkTWD_P.Value = _rtn.FirstOrDefault().wPhilips_TWD;

                    txtMthIntDrinkAUD_A.Value = _rtn.FirstOrDefault().wAust_AUD;
                    txtMthIntDrinkHKD_A.Value = _rtn.FirstOrDefault().wAust_HKD;
                    txtMthIntDrinkCNY_A.Value = _rtn.FirstOrDefault().wAust_CNY;

                    txtMthIntDrinkKRW_K.Value = _rtn.FirstOrDefault().wKorea_KRW;
                    txtMthIntDrinkCNY_K.Value = _rtn.FirstOrDefault().wKorea_CNY;

                    txtMthIntDrinkHKD_V.Value = _rtn.FirstOrDefault().wVietnam_HKD;
                    txtMthIntDrinkCNY_V.Value = _rtn.FirstOrDefault().wVietnam_CNY;
                    txtMthIntDrinkUSD_V.Value = _rtn.FirstOrDefault().wVietnam_USD;

                    txtMthIntDrinkHKD_C.Value = _rtn.FirstOrDefault().wCambodia_HKD;
                    txtMthIntDrinkCNY_C.Value = _rtn.FirstOrDefault().wCambodia_CNY;
                    txtMthIntDrinkUSD_C.Value = _rtn.FirstOrDefault().wCambodia_USD;
                }
                //本月電投積分
                _rtn = __SubDataList.Where(q => q.wProcessType == "CUR_TELB_POINT").ToList();
                if (_rtn.Count() > 0) {
                    txtCurTelbDrinkHKD_M.Value = _rtn.FirstOrDefault().wMacau_HKD_Share;
                    txtCurTelbDrinkWynnHKD_M.Value = _rtn.FirstOrDefault().wMacau_HKD_WynnShare;
                    txtCurTelbDrinkCNY_M.Value = _rtn.FirstOrDefault().wMacau_CNY_Share;
                    txtCurTelbDrinkWynnCNY_M.Value = _rtn.FirstOrDefault().wMacau_CNY_WynnShare;

                    txtCurTelbDrinkHKDNonShare_M.Value = _rtn.FirstOrDefault().wMacau_HKD_NonShare;
                    txtCurTelbDrinkCNYNonShare_M.Value = _rtn.FirstOrDefault().wMacau_CNY_NonShare;

                    txtCurTelbDrinkPHP_P.Value = _rtn.FirstOrDefault().wPhilips_PHP;
                    txtCurTelbDrinkHKD_P.Value = _rtn.FirstOrDefault().wPhilips_HKD;
                    txtCurTelbDrinkCNY_P.Value = _rtn.FirstOrDefault().wPhilips_CNY;
                    txtCurTelbDrinkTWD_P.Value = _rtn.FirstOrDefault().wPhilips_TWD;

                    txtCurTelbDrinkAUD_A.Value = _rtn.FirstOrDefault().wAust_AUD;
                    txtCurTelbDrinkHKD_A.Value = _rtn.FirstOrDefault().wAust_HKD;
                    txtCurTelbDrinkCNY_A.Value = _rtn.FirstOrDefault().wAust_CNY;

                    txtCurTelbDrinkKRW_K.Value = _rtn.FirstOrDefault().wKorea_KRW;
                    txtCurTelbDrinkCNY_K.Value = _rtn.FirstOrDefault().wKorea_CNY;

                    txtCurTelbDrinkHKD_V.Value = _rtn.FirstOrDefault().wVietnam_HKD;
                    txtCurTelbDrinkCNY_V.Value = _rtn.FirstOrDefault().wVietnam_CNY;
                    txtCurTelbDrinkUSD_V.Value = _rtn.FirstOrDefault().wVietnam_USD;

                    txtCurTelbDrinkHKD_C.Value = _rtn.FirstOrDefault().wCambodia_HKD;
                    txtCurTelbDrinkCNY_C.Value = _rtn.FirstOrDefault().wCambodia_CNY;
                    txtCurTelbDrinkUSD_C.Value = _rtn.FirstOrDefault().wCambodia_USD;
                }

                //本月額外積分
                _rtn = __SubDataList.Where(q => q.wProcessType == "CUR_MTB_POINT").ToList();
                if (_rtn.Count() > 0) {
                    txtCurMTBDrinkHKD_M.Value = _rtn.FirstOrDefault().wMacau_HKD_Share;
                    txtCurMTBDrinkWynnHKD_M.Value = _rtn.FirstOrDefault().wMacau_HKD_WynnShare;
                    txtCurMTBDrinkCNY_M.Value = _rtn.FirstOrDefault().wMacau_CNY_Share;
                    txtCurMTBDrinkWynnCNY_M.Value = _rtn.FirstOrDefault().wMacau_CNY_WynnShare;

                    txtCurMTBDrinkHKDNonShare_M.Value = _rtn.FirstOrDefault().wMacau_HKD_NonShare;
                    txtCurMTBDrinkCNYNonShare_M.Value = _rtn.FirstOrDefault().wMacau_CNY_NonShare;

                    txtCurMTBDrinkPHP_P.Value = _rtn.FirstOrDefault().wPhilips_PHP;
                    txtCurMTBDrinkHKD_P.Value = _rtn.FirstOrDefault().wPhilips_HKD;
                    txtCurMTBDrinkCNY_P.Value = _rtn.FirstOrDefault().wPhilips_CNY;
                    txtCurMTBDrinkTWD_P.Value = _rtn.FirstOrDefault().wPhilips_TWD;

                    txtCurMTBDrinkAUD_A.Value = _rtn.FirstOrDefault().wAust_AUD;
                    txtCurMTBDrinkHKD_A.Value = _rtn.FirstOrDefault().wAust_HKD;
                    txtCurMTBDrinkCNY_A.Value = _rtn.FirstOrDefault().wAust_CNY;

                    txtCurMTBDrinkKRW_K.Value = _rtn.FirstOrDefault().wKorea_KRW;
                    txtCurMTBDrinkCNY_K.Value = _rtn.FirstOrDefault().wKorea_CNY;

                    txtCurMTBDrinkHKD_V.Value = _rtn.FirstOrDefault().wVietnam_HKD;
                    txtCurMTBDrinkCNY_V.Value = _rtn.FirstOrDefault().wVietnam_CNY;
                    txtCurMTBDrinkUSD_V.Value = _rtn.FirstOrDefault().wVietnam_USD;

                    txtCurMTBDrinkHKD_C.Value = _rtn.FirstOrDefault().wCambodia_HKD;
                    txtCurMTBDrinkCNY_C.Value = _rtn.FirstOrDefault().wCambodia_CNY;
                    txtCurMTBDrinkUSD_C.Value = _rtn.FirstOrDefault().wCambodia_USD;
                }

                //前累積分
                _rtn = __SubDataList.Where(q => q.wProcessType == "BF_POINT").ToList();
                if (_rtn.Count() > 0) {
                    txtBFDrinkHKD_M.Value = _rtn.FirstOrDefault().wMacau_HKD_Share;
                    txtBFDrinkWynnHKD_M.Value = _rtn.FirstOrDefault().wMacau_HKD_WynnShare;
                    txtBFDrinkCNY_M.Value = _rtn.FirstOrDefault().wMacau_CNY_Share;
                    txtBFDrinkWynnCNY_M.Value = _rtn.FirstOrDefault().wMacau_CNY_WynnShare;

                    txtBFDrinkHKDNonShare_M.Value = _rtn.FirstOrDefault().wMacau_HKD_NonShare;
                    txtBFDrinkCNYNonShare_M.Value = _rtn.FirstOrDefault().wMacau_CNY_NonShare;

                    txtBFDrinkPHP_P.Value = _rtn.FirstOrDefault().wPhilips_PHP;
                    txtBFDrinkHKD_P.Value = _rtn.FirstOrDefault().wPhilips_HKD;
                    txtBFDrinkCNY_P.Value = _rtn.FirstOrDefault().wPhilips_CNY;
                    txtBFDrinkTWD_P.Value = _rtn.FirstOrDefault().wPhilips_TWD;

                    txtBFDrinkAUD_A.Value = _rtn.FirstOrDefault().wAust_AUD;
                    txtBFDrinkHKD_A.Value = _rtn.FirstOrDefault().wAust_HKD;
                    txtBFDrinkCNY_A.Value = _rtn.FirstOrDefault().wAust_CNY;

                    txtBFDrinkKRW_K.Value = _rtn.FirstOrDefault().wKorea_KRW;
                    txtBFDrinkCNY_K.Value = _rtn.FirstOrDefault().wKorea_CNY;

                    txtBFDrinkHKD_V.Value = _rtn.FirstOrDefault().wVietnam_HKD;
                    txtBFDrinkCNY_V.Value = _rtn.FirstOrDefault().wVietnam_CNY;
                    txtBFDrinkUSD_V.Value = _rtn.FirstOrDefault().wVietnam_USD;

                    txtBFDrinkHKD_C.Value = _rtn.FirstOrDefault().wCambodia_HKD;
                    txtBFDrinkCNY_C.Value = _rtn.FirstOrDefault().wCambodia_CNY;
                    txtBFDrinkUSD_C.Value = _rtn.FirstOrDefault().wCambodia_USD;
                }

                //前累額外積分
                _rtn = __SubDataList.Where(q => q.wProcessType == "BF_MTB_POINT").ToList();
                if (_rtn.Count() > 0) {
                    txtBFMTBDrinkHKD_M.Value = _rtn.FirstOrDefault().wMacau_HKD_Share;
                    txtBFMTBDrinkWynnHKD_M.Value = _rtn.FirstOrDefault().wMacau_HKD_WynnShare;
                    txtBFMTBDrinkCNY_M.Value = _rtn.FirstOrDefault().wMacau_CNY_Share;
                    txtBFMTBDrinkWynnCNY_M.Value = _rtn.FirstOrDefault().wMacau_CNY_WynnShare;

                    txtBFMTBDrinkHKDNonShare_M.Value = _rtn.FirstOrDefault().wMacau_HKD_NonShare;
                    txtBFMTBDrinkCNYNonShare_M.Value = _rtn.FirstOrDefault().wMacau_CNY_NonShare;

                    txtBFMTBDrinkPHP_P.Value = _rtn.FirstOrDefault().wPhilips_PHP;
                    txtBFMTBDrinkHKD_P.Value = _rtn.FirstOrDefault().wPhilips_HKD;
                    txtBFMTBDrinkCNY_P.Value = _rtn.FirstOrDefault().wPhilips_CNY;
                    txtBFMTBDrinkTWD_P.Value = _rtn.FirstOrDefault().wPhilips_TWD;

                    txtBFMTBDrinkAUD_A.Value = _rtn.FirstOrDefault().wAust_AUD;
                    txtBFMTBDrinkHKD_A.Value = _rtn.FirstOrDefault().wAust_HKD;
                    txtBFMTBDrinkCNY_A.Value = _rtn.FirstOrDefault().wAust_CNY;

                    txtBFMTBDrinkKRW_K.Value = _rtn.FirstOrDefault().wKorea_KRW;
                    txtBFMTBDrinkCNY_K.Value = _rtn.FirstOrDefault().wKorea_CNY;

                    txtBFMTBDrinkHKD_V.Value = _rtn.FirstOrDefault().wVietnam_HKD;
                    txtBFMTBDrinkCNY_V.Value = _rtn.FirstOrDefault().wVietnam_CNY;
                    txtBFMTBDrinkUSD_V.Value = _rtn.FirstOrDefault().wVietnam_USD;

                    txtBFMTBDrinkHKD_C.Value = _rtn.FirstOrDefault().wCambodia_HKD;
                    txtBFMTBDrinkCNY_C.Value = _rtn.FirstOrDefault().wCambodia_CNY;
                    txtBFMTBDrinkUSD_C.Value = _rtn.FirstOrDefault().wCambodia_USD;
                }
                //本月積分
                _rtn = __SubDataList.Where(q => q.wProcessType == "CURRENT_POINT").ToList();
                if (_rtn.Count() > 0) {
                    txtCurTotDrinkHKD_M.Value = _rtn.FirstOrDefault().wMacau_HKD_Share;
                    txtCurTotDrinkWynnHKD_M.Value = _rtn.FirstOrDefault().wMacau_HKD_WynnShare;
                    txtCurTotDrinkCNY_M.Value = _rtn.FirstOrDefault().wMacau_CNY_Share;
                    txtCurTotDrinkWynnCNY_M.Value = _rtn.FirstOrDefault().wMacau_CNY_WynnShare;

                    txtCurTotDrinkHKDNonShare_M.Value = _rtn.FirstOrDefault().wMacau_HKD_NonShare;
                    txtCurTotDrinkCNYNonShare_M.Value = _rtn.FirstOrDefault().wMacau_CNY_NonShare;

                    txtCurTotDrinkPHP_P.Value = _rtn.FirstOrDefault().wPhilips_PHP;
                    txtCurTotDrinkHKD_P.Value = _rtn.FirstOrDefault().wPhilips_HKD;
                    txtCurTotDrinkCNY_P.Value = _rtn.FirstOrDefault().wPhilips_CNY;
                    txtCurTotDrinkTWD_P.Value = _rtn.FirstOrDefault().wPhilips_TWD;

                    txtCurTotDrinkAUD_A.Value = _rtn.FirstOrDefault().wAust_AUD;
                    txtCurTotDrinkHKD_A.Value = _rtn.FirstOrDefault().wAust_HKD;
                    txtCurTotDrinkCNY_A.Value = _rtn.FirstOrDefault().wAust_CNY;

                    txtCurTotDrinkKRW_K.Value = _rtn.FirstOrDefault().wKorea_KRW;
                    txtCurTotDrinkCNY_K.Value = _rtn.FirstOrDefault().wKorea_CNY;

                    txtCurTotDrinkHKD_V.Value = _rtn.FirstOrDefault().wVietnam_HKD;
                    txtCurTotDrinkCNY_V.Value = _rtn.FirstOrDefault().wVietnam_CNY;
                    txtCurTotDrinkUSD_V.Value = _rtn.FirstOrDefault().wVietnam_USD;

                    txtCurTotDrinkHKD_C.Value = _rtn.FirstOrDefault().wCambodia_HKD;
                    txtCurTotDrinkCNY_C.Value = _rtn.FirstOrDefault().wCambodia_CNY;
                    txtCurTotDrinkUSD_C.Value = _rtn.FirstOrDefault().wCambodia_USD;
                }
                //積分總計
                _rtn = __SubDataList.Where(q => q.wDataType == "Sub_Total_Point").ToList();
                if (_rtn.Count() > 0) {
                    txtTotalPointHKD_M.Value = _rtn.FirstOrDefault().wMacau_HKD_Share;
                    txtTotalPointWynnHKD_M.Value = _rtn.FirstOrDefault().wMacau_HKD_WynnShare;
                    txtTotalPointCNY_M.Value = _rtn.FirstOrDefault().wMacau_CNY_Share;
                    txtTotalPointWynnCNY_M.Value = _rtn.FirstOrDefault().wMacau_CNY_WynnShare;

                    txtTotalPointHKDNonShare_M.Value = _rtn.FirstOrDefault().wMacau_HKD_NonShare;
                    txtTotalPointCNYNonShare_M.Value = _rtn.FirstOrDefault().wMacau_CNY_NonShare;

                    txtTotalPointPHP_P.Value = _rtn.FirstOrDefault().wPhilips_PHP;
                    txtTotalPointHKD_P.Value = _rtn.FirstOrDefault().wPhilips_HKD;
                    txtTotalPointCNY_P.Value = _rtn.FirstOrDefault().wPhilips_CNY;
                    txtTotalPointTWD_P.Value = _rtn.FirstOrDefault().wPhilips_TWD;

                    txtTotalPointAUD_A.Value = _rtn.FirstOrDefault().wAust_AUD;
                    txtTotalPointHKD_A.Value = _rtn.FirstOrDefault().wAust_HKD;
                    txtTotalPointCNY_A.Value = _rtn.FirstOrDefault().wAust_CNY;

                    txtTotalPointKRW_K.Value = _rtn.FirstOrDefault().wKorea_KRW;
                    txtTotalPointCNY_K.Value = _rtn.FirstOrDefault().wKorea_CNY;

                    txtTotalPointHKD_V.Value = _rtn.FirstOrDefault().wVietnam_HKD;
                    txtTotalPointCNY_V.Value = _rtn.FirstOrDefault().wVietnam_CNY;
                    txtTotalPointUSD_V.Value = _rtn.FirstOrDefault().wVietnam_USD;

                    txtTotalPointHKD_C.Value = _rtn.FirstOrDefault().wCambodia_HKD;
                    txtTotalPointCNY_C.Value = _rtn.FirstOrDefault().wCambodia_CNY;
                    txtTotalPointUSD_C.Value = _rtn.FirstOrDefault().wCambodia_USD;
                }

                //前累欠費
                _rtn = __SubDataList.Where(q => q.wProcessType == "BF_EXP").ToList();
                if (_rtn.Count() > 0) {
                    txtBFExpHKD_M.Value = _rtn.FirstOrDefault().wMacau_HKD_Share;
                    txtBFExpWynnHKD_M.Value = _rtn.FirstOrDefault().wMacau_HKD_WynnShare;
                    txtBFExpCNY_M.Value = _rtn.FirstOrDefault().wMacau_CNY_Share;
                    txtBFExpWynnCNY_M.Value = _rtn.FirstOrDefault().wMacau_CNY_WynnShare;

                    txtBFExpHKDNonShare_M.Value = _rtn.FirstOrDefault().wMacau_HKD_NonShare;
                    txtBFExpCNYNonShare_M.Value = _rtn.FirstOrDefault().wMacau_CNY_NonShare;

                    txtBFExpPHP_P.Value = _rtn.FirstOrDefault().wPhilips_PHP;
                    txtBFExpHKD_P.Value = _rtn.FirstOrDefault().wPhilips_HKD;
                    txtBFExpCNY_P.Value = _rtn.FirstOrDefault().wPhilips_CNY;
                    txtBFExpTWD_P.Value = _rtn.FirstOrDefault().wPhilips_TWD;

                    txtBFExpAUD_A.Value = _rtn.FirstOrDefault().wAust_AUD;
                    txtBFExpHKD_A.Value = _rtn.FirstOrDefault().wAust_HKD;
                    txtBFExpCNY_A.Value = _rtn.FirstOrDefault().wAust_CNY;

                    txtBFExpKRW_K.Value = _rtn.FirstOrDefault().wKorea_KRW;
                    txtBFExpCNY_K.Value = _rtn.FirstOrDefault().wKorea_CNY;

                    txtBFExpHKD_V.Value = _rtn.FirstOrDefault().wVietnam_HKD;
                    txtBFExpCNY_V.Value = _rtn.FirstOrDefault().wVietnam_CNY;
                    txtBFExpUSD_V.Value = _rtn.FirstOrDefault().wVietnam_USD;

                    txtBFExpHKD_C.Value = _rtn.FirstOrDefault().wCambodia_HKD;
                    txtBFExpCNY_C.Value = _rtn.FirstOrDefault().wCambodia_CNY;
                    txtBFExpUSD_C.Value = _rtn.FirstOrDefault().wCambodia_USD;
                }
                //前累卡欠費
                _rtn = __SubDataList.Where(q => q.wProcessType == "BF_EXP_CARD").ToList();
                if (_rtn.Count() > 0) {
                    txtBFExp_CardHKD_M.Value = _rtn.FirstOrDefault().wMacau_HKD_Share;
                    txtBFExp_CardWynnHKD_M.Value = _rtn.FirstOrDefault().wMacau_HKD_WynnShare;
                    txtBFExp_CardCNY_M.Value = _rtn.FirstOrDefault().wMacau_CNY_Share;
                    txtBFExp_CardWynnCNY_M.Value = _rtn.FirstOrDefault().wMacau_CNY_WynnShare;


                    txtBFExp_CardHKDNonShare_M.Value = _rtn.FirstOrDefault().wMacau_HKD_NonShare;
                    txtBFExp_CardCNYNonShare_M.Value = _rtn.FirstOrDefault().wMacau_CNY_NonShare;

                    txtBFExp_CardPHP_P.Value = _rtn.FirstOrDefault().wPhilips_PHP;
                    txtBFExp_CardHKD_P.Value = _rtn.FirstOrDefault().wPhilips_HKD;
                    txtBFExp_CardCNY_P.Value = _rtn.FirstOrDefault().wPhilips_CNY;
                    txtBFExp_CardTWD_P.Value = _rtn.FirstOrDefault().wPhilips_TWD;

                    txtBFExp_CardAUD_A.Value = _rtn.FirstOrDefault().wAust_AUD;
                    txtBFExp_CardHKD_A.Value = _rtn.FirstOrDefault().wAust_HKD;
                    txtBFExp_CardCNY_A.Value = _rtn.FirstOrDefault().wAust_CNY;

                    txtBFExp_CardKRW_K.Value = _rtn.FirstOrDefault().wKorea_KRW;
                    txtBFExp_CardCNY_K.Value = _rtn.FirstOrDefault().wKorea_CNY;

                    txtBFExp_CardHKD_V.Value = _rtn.FirstOrDefault().wVietnam_HKD;
                    txtBFExp_CardCNY_V.Value = _rtn.FirstOrDefault().wVietnam_CNY;
                    txtBFExp_CardUSD_V.Value = _rtn.FirstOrDefault().wVietnam_USD;

                    txtBFExp_CardHKD_C.Value = _rtn.FirstOrDefault().wCambodia_HKD;
                    txtBFExp_CardCNY_C.Value = _rtn.FirstOrDefault().wCambodia_CNY;
                    txtBFExp_CardUSD_C.Value = _rtn.FirstOrDefault().wCambodia_USD;
                }
                //消費
                _rtn = __SubDataList.Where(q => q.wProcessType == "CUR_EXP").ToList();
                if (_rtn.Count() > 0) {
                    txtCurTotExpHKD_M.Value = _rtn.FirstOrDefault().wMacau_HKD_Share;
                    txtCurTotExpWynnHKD_M.Value = _rtn.FirstOrDefault().wMacau_HKD_WynnShare;
                    txtCurTotExpCNY_M.Value = _rtn.FirstOrDefault().wMacau_CNY_Share;
                    txtCurTotExpWynnCNY_M.Value = _rtn.FirstOrDefault().wMacau_CNY_WynnShare;

                    txtCurTotExpHKDNonShare_M.Value = _rtn.FirstOrDefault().wMacau_HKD_NonShare;
                    txtCurTotExpCNYNonShare_M.Value = _rtn.FirstOrDefault().wMacau_CNY_NonShare;

                    txtCurTotExpPHP_P.Value = _rtn.FirstOrDefault().wPhilips_PHP;
                    txtCurTotExpHKD_P.Value = _rtn.FirstOrDefault().wPhilips_HKD;
                    txtCurTotExpCNY_P.Value = _rtn.FirstOrDefault().wPhilips_CNY;
                    txtCurTotExpTWD_P.Value = _rtn.FirstOrDefault().wPhilips_TWD;

                    txtCurTotExpAUD_A.Value = _rtn.FirstOrDefault().wAust_AUD;
                    txtCurTotExpHKD_A.Value = _rtn.FirstOrDefault().wAust_HKD;
                    txtCurTotExpCNY_A.Value = _rtn.FirstOrDefault().wAust_CNY;

                    txtCurTotExpKRW_K.Value = _rtn.FirstOrDefault().wKorea_KRW;
                    txtCurTotExpCNY_K.Value = _rtn.FirstOrDefault().wKorea_CNY;

                    txtCurTotExpHKD_V.Value = _rtn.FirstOrDefault().wVietnam_HKD;
                    txtCurTotExpCNY_V.Value = _rtn.FirstOrDefault().wVietnam_CNY;
                    txtCurTotExpUSD_V.Value = _rtn.FirstOrDefault().wVietnam_USD;

                    txtCurTotExpHKD_C.Value = _rtn.FirstOrDefault().wCambodia_HKD;
                    txtCurTotExpCNY_C.Value = _rtn.FirstOrDefault().wCambodia_CNY;
                    txtCurTotExpUSD_C.Value = _rtn.FirstOrDefault().wCambodia_USD;
                }
                //卡消費
                _rtn = __SubDataList.Where(q => q.wProcessType == "CUR_EXP_CARD").ToList();
                if (_rtn.Count() > 0) {
                    txtCurTotExp_CardHKD_M.Value = _rtn.FirstOrDefault().wMacau_HKD_Share;
                    txtCurTotExp_CardWynnHKD_M.Value = _rtn.FirstOrDefault().wMacau_HKD_WynnShare;
                    txtCurTotExp_CardCNY_M.Value = _rtn.FirstOrDefault().wMacau_CNY_Share;
                    txtCurTotExp_CardWynnCNY_M.Value = _rtn.FirstOrDefault().wMacau_CNY_WynnShare;


                    txtCurTotExp_CardHKDNonShare_M.Value = _rtn.FirstOrDefault().wMacau_HKD_NonShare;
                    txtCurTotExp_CardCNYNonShare_M.Value = _rtn.FirstOrDefault().wMacau_CNY_NonShare;

                    txtCurTotExp_CardPHP_P.Value = _rtn.FirstOrDefault().wPhilips_PHP;
                    txtCurTotExp_CardHKD_P.Value = _rtn.FirstOrDefault().wPhilips_HKD;
                    txtCurTotExp_CardCNY_P.Value = _rtn.FirstOrDefault().wPhilips_CNY;
                    txtCurTotExp_CardTWD_P.Value = _rtn.FirstOrDefault().wPhilips_TWD;

                    txtCurTotExp_CardAUD_A.Value = _rtn.FirstOrDefault().wAust_AUD;
                    txtCurTotExp_CardHKD_A.Value = _rtn.FirstOrDefault().wAust_HKD;
                    txtCurTotExp_CardCNY_A.Value = _rtn.FirstOrDefault().wAust_CNY;

                    txtCurTotExp_CardKRW_K.Value = _rtn.FirstOrDefault().wKorea_KRW;
                    txtCurTotExp_CardCNY_K.Value = _rtn.FirstOrDefault().wKorea_CNY;

                    txtCurTotExp_CardHKD_V.Value = _rtn.FirstOrDefault().wVietnam_HKD;
                    txtCurTotExp_CardCNY_V.Value = _rtn.FirstOrDefault().wVietnam_CNY;
                    txtCurTotExp_CardUSD_V.Value = _rtn.FirstOrDefault().wVietnam_USD;

                    txtCurTotExp_CardHKD_C.Value = _rtn.FirstOrDefault().wCambodia_HKD;
                    txtCurTotExp_CardCNY_C.Value = _rtn.FirstOrDefault().wCambodia_CNY;
                    txtCurTotExp_CardUSD_C.Value = _rtn.FirstOrDefault().wCambodia_USD;
                }
                //支付積分(B)
                _rtn = __SubDataList.Where(q => q.wProcessType == "BPOINT_EXP").ToList();
                if (_rtn.Count() > 0) {
                    txtCurTotBPoint_HKD_M.Value = _rtn.FirstOrDefault().wMacau_HKD_Share;
                    txtCurTotBPointWynn_HKD_M.Value = _rtn.FirstOrDefault().wMacau_HKD_WynnShare;
                    txtCurTotBPoint_CNY_M.Value = _rtn.FirstOrDefault().wMacau_CNY_Share;
                    txtCurTotBPointWynn_CNY_M.Value = _rtn.FirstOrDefault().wMacau_CNY_WynnShare;

                    txtCurTotBPoint_HKDNonShare_M.Value = _rtn.FirstOrDefault().wMacau_HKD_NonShare;
                    txtCurTotBPoint_CNYNonShare_M.Value = _rtn.FirstOrDefault().wMacau_CNY_NonShare;

                    txtCurTotBPoint_PHP_P.Value = _rtn.FirstOrDefault().wPhilips_PHP;
                    txtCurTotBPoint_HKD_P.Value = _rtn.FirstOrDefault().wPhilips_HKD;
                    txtCurTotBPoint_CNY_P.Value = _rtn.FirstOrDefault().wPhilips_CNY;
                    txtCurTotBPoint_TWD_P.Value = _rtn.FirstOrDefault().wPhilips_TWD;

                    txtCurTotBPoint_AUD_A.Value = _rtn.FirstOrDefault().wAust_AUD;
                    txtCurTotBPoint_HKD_A.Value = _rtn.FirstOrDefault().wAust_HKD;
                    txtCurTotBPoint_CNY_A.Value = _rtn.FirstOrDefault().wAust_CNY;

                    txtCurTotBPoint_KRW_K.Value = _rtn.FirstOrDefault().wKorea_KRW;
                    txtCurTotBPoint_CNY_K.Value = _rtn.FirstOrDefault().wKorea_CNY;

                    txtCurTotBPoint_HKD_V.Value = _rtn.FirstOrDefault().wVietnam_HKD;
                    txtCurTotBPoint_CNY_V.Value = _rtn.FirstOrDefault().wVietnam_CNY;
                    txtCurTotBPoint_USD_V.Value = _rtn.FirstOrDefault().wVietnam_USD;

                    txtCurTotBPoint_HKD_C.Value = _rtn.FirstOrDefault().wCambodia_HKD;
                    txtCurTotBPoint_CNY_C.Value = _rtn.FirstOrDefault().wCambodia_CNY;
                    txtCurTotBPoint_USD_C.Value = _rtn.FirstOrDefault().wCambodia_USD;
                } else {
                    txtBPointExp.Value =
                    txtCurTotBPoint_HKD_M.Value =
                    txtCurTotBPointWynn_HKD_M.Value =
                    txtCurTotBPoint_CNY_M.Value =
                    txtCurTotBPointWynn_CNY_M.Value =
                    txtCurTotBPoint_HKDNonShare_M.Value =
                    txtCurTotBPoint_CNYNonShare_M.Value =
                    txtCurTotBPoint_PHP_P.Value =
                    txtCurTotBPoint_HKD_P.Value =
                    txtCurTotBPoint_CNY_P.Value =
                    txtCurTotBPoint_AUD_A.Value =
                    txtCurTotBPoint_HKD_A.Value =
                    txtCurTotBPoint_CNY_A.Value =
                    txtCurTotBPoint_KRW_K.Value =
                    txtCurTotBPoint_CNY_K.Value =
                    txtCurTotBPoint_HKD_V.Value =
                    txtCurTotBPoint_CNY_V.Value =
                    txtCurTotBPoint_USD_V.Value =
                    txtCurTotBPoint_HKD_C.Value =
                    txtCurTotBPoint_CNY_C.Value =
                    txtCurTotBPoint_USD_C.Value = "";
                }
                //消費總計
                _rtn = __SubDataList.Where(q => q.wDataType == "Sub_Total_Exp").ToList();
                if (_rtn.Count() > 0) {
                    txtTotalExpHKD_M.Value = _rtn.FirstOrDefault().wMacau_HKD_Share;
                    txtTotalExpWynnHKD_M.Value = _rtn.FirstOrDefault().wMacau_HKD_WynnShare;
                    txtTotalExpCNY_M.Value = _rtn.FirstOrDefault().wMacau_CNY_Share;
                    txtTotalExpWynnCNY_M.Value = _rtn.FirstOrDefault().wMacau_CNY_WynnShare;

                    txtTotalExpHKDNonShare_M.Value = _rtn.FirstOrDefault().wMacau_HKD_NonShare;
                    txtTotalExpCNYNonShare_M.Value = _rtn.FirstOrDefault().wMacau_CNY_NonShare;

                    txtTotalExpPHP_P.Value = _rtn.FirstOrDefault().wPhilips_PHP;
                    txtTotalExpHKD_P.Value = _rtn.FirstOrDefault().wPhilips_HKD;
                    txtTotalExpCNY_P.Value = _rtn.FirstOrDefault().wPhilips_CNY;
                    txtTotalExpTWD_P.Value = _rtn.FirstOrDefault().wPhilips_TWD;

                    txtTotalExpAUD_A.Value = _rtn.FirstOrDefault().wAust_AUD;
                    txtTotalExpHKD_A.Value = _rtn.FirstOrDefault().wAust_HKD;
                    txtTotalExpCNY_A.Value = _rtn.FirstOrDefault().wAust_CNY;

                    txtTotalExpKRW_K.Value = _rtn.FirstOrDefault().wKorea_KRW;
                    txtTotalExpCNY_K.Value = _rtn.FirstOrDefault().wKorea_CNY;

                    txtTotalExpHKD_V.Value = _rtn.FirstOrDefault().wVietnam_HKD;
                    txtTotalExpCNY_V.Value = _rtn.FirstOrDefault().wVietnam_CNY;
                    txtTotalExpUSD_V.Value = _rtn.FirstOrDefault().wVietnam_USD;

                    txtTotalExpHKD_C.Value = _rtn.FirstOrDefault().wCambodia_HKD;
                    txtTotalExpCNY_C.Value = _rtn.FirstOrDefault().wCambodia_CNY;
                    txtTotalExpUSD_C.Value = _rtn.FirstOrDefault().wCambodia_USD;
                }
                //積分結餘/(超額)
                _rtn = __SubDataList.Where(q => q.wDataType == "GrandTotal").ToList();
                if (_rtn.Count() > 0) {
                    txtGrandTotalPointExpHKD_M.Value = _rtn.FirstOrDefault().wMacau_HKD_Share;
                    txtGrandTotalPointExpWynnHKD_M.Value = _rtn.FirstOrDefault().wMacau_HKD_WynnShare;
                    txtGrandTotalPointExpCNY_M.Value = _rtn.FirstOrDefault().wMacau_CNY_Share;
                    txtGrandTotalPointExpWynnCNY_M.Value = _rtn.FirstOrDefault().wMacau_CNY_WynnShare;

                    txtGrandTotalPointExpHKDNonShare_M.Value = _rtn.FirstOrDefault().wMacau_HKD_NonShare;
                    txtGrandTotalPointExpCNYNonShare_M.Value = _rtn.FirstOrDefault().wMacau_CNY_NonShare;

                    txtGrandTotalPointExpPHP_P.Value = _rtn.FirstOrDefault().wPhilips_PHP;
                    txtGrandTotalPointExpHKD_P.Value = _rtn.FirstOrDefault().wPhilips_HKD;
                    txtGrandTotalPointExpCNY_P.Value = _rtn.FirstOrDefault().wPhilips_CNY;
                    txtGrandTotalPointExpTWD_P.Value = _rtn.FirstOrDefault().wPhilips_TWD;

                    txtGrandTotalPointExpAUD_A.Value = _rtn.FirstOrDefault().wAust_AUD;
                    txtGrandTotalPointExpHKD_A.Value = _rtn.FirstOrDefault().wAust_HKD;
                    txtGrandTotalPointExpCNY_A.Value = _rtn.FirstOrDefault().wAust_CNY;

                    txtGrandTotalPointExpKRW_K.Value = _rtn.FirstOrDefault().wKorea_KRW;
                    txtGrandTotalPointExpCNY_K.Value = _rtn.FirstOrDefault().wKorea_CNY;

                    txtGrandTotalPointExpHKD_V.Value = _rtn.FirstOrDefault().wVietnam_HKD;
                    txtGrandTotalPointExpCNY_V.Value = _rtn.FirstOrDefault().wVietnam_CNY;
                    txtGrandTotalPointExpUSD_V.Value = _rtn.FirstOrDefault().wVietnam_USD;

                    txtGrandTotalPointExpHKD_C.Value = _rtn.FirstOrDefault().wCambodia_HKD;
                    txtGrandTotalPointExpCNY_C.Value = _rtn.FirstOrDefault().wCambodia_CNY;
                    txtGrandTotalPointExpUSD_C.Value = _rtn.FirstOrDefault().wCambodia_USD;
                }

                ////超額消費
                //_rtn = __SubDataList.Where(q => q.wProcessType == "EXP_REMAIN").ToList();
                //if (_rtn.Count() > 0) {
                //    txtExpRemainHKD_M.Value = _rtn.FirstOrDefault().wMacau_HKD_Share;
                //    txtExpRemainCNY_M.Value = _rtn.FirstOrDefault().wMacau_CNY_Share;

                //    txtExpRemainHKDNonShare_M.Value = _rtn.FirstOrDefault().wMacau_HKD_NonShare;
                //    txtExpRemainCNYNonShare_M.Value = _rtn.FirstOrDefault().wMacau_CNY_NonShare;

                //    txtExpRemainPHP_P.Value = _rtn.FirstOrDefault().wPhilips_PHP;
                //    txtExpRemainHKD_P.Value = _rtn.FirstOrDefault().wPhilips_HKD;
                //    txtExpRemainCNY_P.Value = _rtn.FirstOrDefault().wPhilips_CNY;

                //    txtExpRemainAUD_A.Value = _rtn.FirstOrDefault().wAust_AUD;
                //    txtExpRemainHKD_A.Value = _rtn.FirstOrDefault().wAust_HKD;
                //    txtExpRemainCNY_A.Value = _rtn.FirstOrDefault().wAust_CNY;

                //    txtExpRemainKRW_K.Value = _rtn.FirstOrDefault().wKorea_KRW;
                //    txtExpRemainCNY_K.Value = _rtn.FirstOrDefault().wKorea_CNY;
                //}
                ////積分結餘
                //_rtn = __SubDataList.Where(q => q.wProcessType == "POINT_REMAIN").ToList();
                //if (_rtn.Count() > 0) {
                //    txtDrinkRemainHKD_M.Value = _rtn.FirstOrDefault().wMacau_HKD_Share;
                //    txtDrinkRemainCNY_M.Value = _rtn.FirstOrDefault().wMacau_CNY_Share;

                //    txtDrinkRemainHKDNonShare_M.Value = _rtn.FirstOrDefault().wMacau_HKD_NonShare;
                //    txtDrinkRemainCNYNonShare_M.Value = _rtn.FirstOrDefault().wMacau_CNY_NonShare;

                //    txtDrinkRemainPHP_P.Value = _rtn.FirstOrDefault().wPhilips_PHP;
                //    txtDrinkRemainHKD_P.Value = _rtn.FirstOrDefault().wPhilips_HKD;
                //    txtDrinkRemainCNY_P.Value = _rtn.FirstOrDefault().wPhilips_CNY;

                //    txtDrinkRemainAUD_A.Value = _rtn.FirstOrDefault().wAust_AUD;
                //    txtDrinkRemainHKD_A.Value = _rtn.FirstOrDefault().wAust_HKD;
                //    txtDrinkRemainCNY_A.Value = _rtn.FirstOrDefault().wAust_CNY;

                //    txtDrinkRemainKRW_K.Value = _rtn.FirstOrDefault().wKorea_KRW;
                //    txtDrinkRemainCNY_K.Value = _rtn.FirstOrDefault().wKorea_CNY;
                //}
                /*
                _rtn = __SubDataList.Where(q => q.wType == "HPoint").ToList();
                if (_rtn.Count() > 0) {
                    txtHPointHKD.Value = _rtn.FirstOrDefault().wHKD;
                    txtHPointPHP.Value = _rtn.FirstOrDefault().wPHP;
                    txtHPointAUD.Value = _rtn.FirstOrDefault().wAUD;
                    txtHPointKRW.Value = _rtn.FirstOrDefault().wKRW;
                }
                _rtn = __SubDataList.Where(q => q.wType == "HComm").ToList();
                if (_rtn.Count() > 0) {
                    txtHCommHKD.Value = _rtn.FirstOrDefault().wHKD;
                    txtHCommPHP.Value = _rtn.FirstOrDefault().wPHP;
                    txtHCommAUD.Value = _rtn.FirstOrDefault().wAUD;
                    txtHCommKRW.Value = _rtn.FirstOrDefault().wKRW;
                }
                 */
                /*
                // 積分結餘
                txtDrinkBalHKD.Value = Convert.ToDouble(txtDrinkRemainHKD.Value ?? 0) + Convert.ToDouble(txtHPointHKD.Value ?? 0) - Convert.ToDouble(txtExpRemainHKD.Value ?? 0);
                txtDrinkBalHKDNonShare.Value = Convert.ToDouble(txtDrinkRemainHKDNonShare.Value ?? 0) - Convert.ToDouble(txtExpRemainHKDNonShare.Value ?? 0);
                txtDrinkBalPHP.Value = Convert.ToDouble(txtDrinkRemainPHP.Value ?? 0) + Convert.ToDouble(txtHPointPHP.Value ?? 0) - Convert.ToDouble(txtExpRemainPHP.Value ?? 0);
                txtDrinkBalAUD.Value = Convert.ToDouble(txtDrinkRemainAUD.Value ?? 0) + Convert.ToDouble(txtHPointAUD.Value ?? 0) - Convert.ToDouble(txtExpRemainAUD.Value ?? 0);
                txtDrinkBalKRW.Value = Convert.ToDouble(txtDrinkRemainKRW.Value ?? 0) + Convert.ToDouble(txtHPointKRW.Value ?? 0) - Convert.ToDouble(txtExpRemainKRW.Value ?? 0);
                
                */
                /*
                _rtn = __SubDataList.Where(q => q.wType == "DrinkBal").ToList();
                if (_rtn.Count() > 0) {
                    txtDrinkBalHKD.Value = _rtn.FirstOrDefault().wHKD;
                    txtDrinkBalHKDNonShare.Value = _rtn.FirstOrDefault().wHKD_NonShare;
                    txtDrinkBalPHP.Value = _rtn.FirstOrDefault().wPHP;
                    txtDrinkBalAUD.Value = _rtn.FirstOrDefault().wAUD;
                    txtDrinkBalKRW.Value = _rtn.FirstOrDefault().wKRW;
                }
                _rtn = __SubDataList.Where(q => q.wType == "Penalty").ToList();
                if (_rtn.Count() > 0) {
                    txtPenaltyHKD.Value = _rtn.FirstOrDefault().wHKD;
                    txtPenaltyCNY.Value = _rtn.FirstOrDefault().wCNY;
                    txtPenaltyPHP.Value = _rtn.FirstOrDefault().wPHP;
                    txtPenaltyAUD.Value = _rtn.FirstOrDefault().wAUD;
                    txtPenaltyKRW.Value = _rtn.FirstOrDefault().wKRW;
                }
                _rtn = __SubDataList.Where(q => q.wType == "PenaltyDeduct").ToList();
                if (_rtn.Count() > 0) {
                    txtPenaltyDeductHKD.Value = _rtn.FirstOrDefault().wHKD;
                 //   txtPenaltyDeductCNY.Value = _rtn.FirstOrDefault().wCNY;
                    txtPenaltyDeductPHP.Value = _rtn.FirstOrDefault().wPHP;
                    txtPenaltyDeductAUD.Value = _rtn.FirstOrDefault().wAUD;
                    txtPenaltyDeductKRW.Value = _rtn.FirstOrDefault().wKRW;
                }
                _rtn = __SubDataList.Where(q => q.wType == "FxDiff").ToList();
                if (_rtn.Count() > 0) {
                    txtCommPaidHKD.Value = _rtn.FirstOrDefault().wHKD;
                    txtFxDiffCNY.Value = _rtn.FirstOrDefault().wCNY;
                    txtFxDiffPHP.Value = _rtn.FirstOrDefault().wPHP;
                    txtFxDiffAUD.Value = _rtn.FirstOrDefault().wAUD;
                    txtFxDiffKRW.Value = _rtn.FirstOrDefault().wKRW;
                }
                _rtn = __SubDataList.Where(q => q.wType == "DrinkToCash").ToList();
                if (_rtn.Count() > 0) {
                    txtDrinkToCashHKD.Value = _rtn.FirstOrDefault().wHKD;
                //    txtDrinkToCashCNY.Value = _rtn.FirstOrDefault().wCNY;
                    txtDrinkToCashPHP.Value = _rtn.FirstOrDefault().wPHP;
                    txtDrinkToCashAUD.Value = _rtn.FirstOrDefault().wAUD;
                    txtDrinkToCashKRW.Value = _rtn.FirstOrDefault().wKRW;
                }
                _rtn = __SubDataList.Where(q => q.wType == "CommPaid").ToList();
                if (_rtn.Count() > 0) {
                    txtCommPaidHKD.Value = _rtn.FirstOrDefault().wHKD;
               //     txtCommPaidCNY.Value = _rtn.FirstOrDefault().wCNY;
                    txtCommPaidPHP.Value = _rtn.FirstOrDefault().wPHP;
                    txtCommPaidAUD.Value = _rtn.FirstOrDefault().wAUD;
                    txtCommPaidKRW.Value = _rtn.FirstOrDefault().wKRW;
                }
                */

                DataDynamics.ActiveReports.ControlCollection c = new ControlCollection(pageHeader);
                c = (sender as DataDynamics.ActiveReports.Section).Controls;
                foreach (ARControl ctl in c) {
                    if (ctl.Name.Contains("txt") &&
                        (ctl.Name.Contains("HKD") || ctl.Name.Contains("CNY") ||
                            ctl.Name.Contains("PHP") || ctl.Name.Contains("AUD") || ctl.Name.Contains("KRW") || ctl.Name.Contains("TWD") || ctl.Name.Contains("USD"))) {
                        DataDynamics.ActiveReports.TextBox t = (DataDynamics.ActiveReports.TextBox)ctl;
                        CheckField(t);
                    }
                }

            }

        }
        private void reportHeader1_Format(object sender, EventArgs e) {

        }

        private void groupFooter1_Format(object sender, EventArgs e) {
            txtGrandTotalHKD_M.Value = Convert.ToDecimal((txtGrandTotalPointExpHKD_M.Value ?? 0)) + __deductLst.Where((w => (w.wDataType == "COMM") || w.wDataType == "POINT_DrinkToCash" || w.wDataType == "POINT_PointExpire")).Sum(s => s.wMacau_HKD_Share ?? 0);
            txtGrandTotalWynnHKD_M.Value = Convert.ToDecimal((txtGrandTotalPointExpWynnHKD_M.Value ?? 0)) + __deductLst.Where((w => (w.wDataType == "COMM") || w.wDataType == "POINT_DrinkToCash" || w.wDataType == "POINT_PointExpire")).Sum(s => s.wMacau_HKD_WynnShare ?? 0);
            txtGrandTotalCNY_M.Value = Convert.ToDecimal((txtGrandTotalPointExpCNY_M.Value ?? 0)) + __deductLst.Where(w => (w.wDataType == "COMM") || w.wDataType == "POINT_DrinkToCash" || w.wDataType == "POINT_PointExpire").Sum(s => s.wMacau_CNY_Share ?? 0);
            txtGrandTotalWynnCNY_M.Value = Convert.ToDecimal((txtGrandTotalPointExpWynnCNY_M.Value ?? 0)) + __deductLst.Where(w => (w.wDataType == "COMM") || w.wDataType == "POINT_DrinkToCash" || w.wDataType == "POINT_PointExpire").Sum(s => s.wMacau_CNY_WynnShare ?? 0);

            txtGrandTotalHKDNonShare_M.Value = Convert.ToDecimal((txtGrandTotalPointExpHKDNonShare_M.Value ?? 0)) + __deductLst.Where(w => (w.wDataType == "COMM") || w.wDataType == "POINT_DrinkToCash" || w.wDataType == "POINT_PointExpire").Sum(s => s.wMacau_HKD_NonShare ?? 0);
            txtGrandTotalCNYNonShare_M.Value = Convert.ToDecimal((txtGrandTotalPointExpCNYNonShare_M.Value ?? 0)) + __deductLst.Where(w => (w.wDataType == "COMM") || w.wDataType == "POINT_DrinkToCash" || w.wDataType == "POINT_PointExpire").Sum(s => s.wMacau_CNY_NonShare ?? 0);

            txtGrandTotalPHP_P.Value = Convert.ToDecimal((txtGrandTotalPointExpPHP_P.Value ?? 0)) + __deductLst.Where(w => (w.wDataType == "COMM") || w.wDataType == "POINT_DrinkToCash" || w.wDataType == "POINT_PointExpire").Sum(s => s.wPhilips_PHP ?? 0);
            txtGrandTotalHKD_P.Value = Convert.ToDecimal((txtGrandTotalPointExpHKD_P.Value ?? 0)) + __deductLst.Where(w => (w.wDataType == "COMM") || w.wDataType == "POINT_DrinkToCash" || w.wDataType == "POINT_PointExpire").Sum(s => s.wPhilips_HKD ?? 0);
            txtGrandTotalCNY_P.Value = Convert.ToDecimal((txtGrandTotalPointExpCNY_P.Value ?? 0)) + __deductLst.Where(w => (w.wDataType == "COMM") || w.wDataType == "POINT_DrinkToCash" || w.wDataType == "POINT_PointExpire").Sum(s => s.wPhilips_CNY ?? 0);
            txtGrandTotalTWD_P.Value = Convert.ToDecimal((txtGrandTotalPointExpTWD_P.Value ?? 0)) + __deductLst.Where(w => (w.wDataType == "COMM") || w.wDataType == "POINT_DrinkToCash" || w.wDataType == "POINT_PointExpire").Sum(s => s.wPhilips_TWD ?? 0);

            txtGrandTotalAUD_A.Value = Convert.ToDecimal((txtGrandTotalPointExpAUD_A.Value ?? 0)) + __deductLst.Where(w => (w.wDataType == "COMM") || w.wDataType == "POINT_DrinkToCash" || w.wDataType == "POINT_PointExpire").Sum(s => s.wAust_AUD ?? 0);
            txtGrandTotalHKD_A.Value = Convert.ToDecimal((txtGrandTotalPointExpHKD_A.Value ?? 0)) + __deductLst.Where(w => (w.wDataType == "COMM") || w.wDataType == "POINT_DrinkToCash" || w.wDataType == "POINT_PointExpire").Sum(s => s.wAust_HKD ?? 0);
            txtGrandTotalCNY_A.Value = Convert.ToDecimal((txtGrandTotalPointExpCNY_A.Value ?? 0)) + __deductLst.Where(w => (w.wDataType == "COMM") || w.wDataType == "POINT_DrinkToCash" || w.wDataType == "POINT_PointExpire").Sum(s => s.wAust_CNY ?? 0);

            txtGrandTotalKRW_K.Value = Convert.ToDecimal((txtGrandTotalPointExpKRW_K.Value ?? 0)) + __deductLst.Where(w => (w.wDataType == "COMM") || w.wDataType == "POINT_DrinkToCash" || w.wDataType == "POINT_PointExpire").Sum(s => s.wKorea_KRW ?? 0);
            txtGrandTotalCNY_K.Value = Convert.ToDecimal((txtGrandTotalPointExpCNY_K.Value ?? 0)) + __deductLst.Where(w => (w.wDataType == "COMM") || w.wDataType == "POINT_DrinkToCash" || w.wDataType == "POINT_PointExpire").Sum(s => s.wKorea_CNY ?? 0);

            txtGrandTotalHKD_V.Value = Convert.ToDecimal((txtGrandTotalPointExpHKD_V.Value ?? 0)) + __deductLst.Where(w => (w.wDataType == "COMM") || w.wDataType == "POINT_DrinkToCash" || w.wDataType == "POINT_PointExpire").Sum(s => s.wVietnam_HKD ?? 0);
            txtGrandTotalCNY_V.Value = Convert.ToDecimal((txtGrandTotalPointExpCNY_V.Value ?? 0)) + __deductLst.Where(w => (w.wDataType == "COMM") || w.wDataType == "POINT_DrinkToCash" || w.wDataType == "POINT_PointExpire").Sum(s => s.wVietnam_CNY ?? 0);
            txtGrandTotalCNY_V.Value = Convert.ToDecimal((txtGrandTotalPointExpUSD_V.Value ?? 0)) + __deductLst.Where(w => (w.wDataType == "COMM") || w.wDataType == "POINT_DrinkToCash" || w.wDataType == "POINT_PointExpire").Sum(s => s.wVietnam_USD ?? 0);

            txtGrandTotalHKD_C.Value = Convert.ToDecimal((txtGrandTotalPointExpHKD_C.Value ?? 0)) + __deductLst.Where(w => (w.wDataType == "COMM") || w.wDataType == "POINT_DrinkToCash" || w.wDataType == "POINT_PointExpire").Sum(s => s.wCambodia_HKD ?? 0);
            txtGrandTotalCNY_C.Value = Convert.ToDecimal((txtGrandTotalPointExpCNY_C.Value ?? 0)) + __deductLst.Where(w => (w.wDataType == "COMM") || w.wDataType == "POINT_DrinkToCash" || w.wDataType == "POINT_PointExpire").Sum(s => s.wCambodia_CNY ?? 0);
            txtGrandTotalUSD_C.Value = Convert.ToDecimal((txtGrandTotalPointExpUSD_C.Value ?? 0)) + __deductLst.Where(w => (w.wDataType == "COMM") || w.wDataType == "POINT_DrinkToCash" || w.wDataType == "POINT_PointExpire").Sum(s => s.wCambodia_USD ?? 0);

            CheckField(txtGrandTotalPointExpHKD_M);
            CheckField(txtGrandTotalPointExpWynnHKD_M);
            CheckField(txtGrandTotalPointExpCNY_M);
            CheckField(txtGrandTotalPointExpWynnCNY_M);
            CheckField(txtGrandTotalPointExpHKDNonShare_M);
            CheckField(txtGrandTotalPointExpCNYNonShare_M);
            CheckField(txtGrandTotalPointExpPHP_P);
            CheckField(txtGrandTotalPointExpHKD_P);
            CheckField(txtGrandTotalPointExpCNY_P);
            CheckField(txtGrandTotalPointExpTWD_P);
            CheckField(txtGrandTotalPointExpAUD_A);
            CheckField(txtGrandTotalPointExpHKD_A);
            CheckField(txtGrandTotalPointExpCNY_A);
            CheckField(txtGrandTotalPointExpKRW_K);
            CheckField(txtGrandTotalPointExpCNY_K);
            CheckField(txtGrandTotalPointExpHKD_V);
            CheckField(txtGrandTotalPointExpCNY_V);
            CheckField(txtGrandTotalPointExpUSD_V);
            CheckField(txtGrandTotalPointExpHKD_C);
            CheckField(txtGrandTotalPointExpCNY_C);
            CheckField(txtGrandTotalPointExpUSD_C);
        }

        private void groupHeader1_Format(object sender, EventArgs e) {
            //Sub report 01
            AtRptSalaryStatement_PointExpDtl_PointSub _subReport_point = new AtRptSalaryStatement_PointExpDtl_PointSub();

            this.subReport1.Report = _subReport_point;

            _subReport_point.SetParam(__LangCode, __LangList);
            this.subReport1.Report.DataSource = __deductLst.Where(w => w.wDataType == "POINT").ToList();
            //Sub report 01
        }

        private void groupFooter2_Format(object sender, EventArgs e) {
            //Sub report 02
            AtRptSalaryStatement_PointExpDtl_CommSub _subReport_Comm = new AtRptSalaryStatement_PointExpDtl_CommSub();

            this.subReport2.Report = _subReport_Comm;

            _subReport_Comm.SetParam(__LangCode, __LangList);
            this.subReport2.Report.DataSource = __deductLst.Where(w => w.wDataType == "COMM" || w.wDataType == "POINT_DrinkToCash" || w.wDataType == "POINT_PointExpire").ToList();
            //Sub report 02

            CheckField(txtGrandTotalHKD_M);
            CheckField(txtGrandTotalWynnHKD_M);
            CheckField(txtGrandTotalCNY_M);
            CheckField(txtGrandTotalWynnCNY_M);

            CheckField(txtGrandTotalHKDNonShare_M);
            CheckField(txtGrandTotalCNYNonShare_M);

            CheckField(txtGrandTotalPHP_P);
            CheckField(txtGrandTotalHKD_P);
            CheckField(txtGrandTotalCNY_P);
            CheckField(txtGrandTotalTWD_P);
            CheckField(txtGrandTotalAUD_A);
            CheckField(txtGrandTotalHKD_A);
            CheckField(txtGrandTotalCNY_A);
            CheckField(txtGrandTotalKRW_K);
            CheckField(txtGrandTotalCNY_K);
            CheckField(txtGrandTotalHKD_V);
            CheckField(txtGrandTotalCNY_V);
            CheckField(txtGrandTotalUSD_V);
            CheckField(txtGrandTotalHKD_C);
            CheckField(txtGrandTotalCNY_C);
            CheckField(txtGrandTotalUSD_C);
        }
    }
}
