using DataDynamics.ActiveReports;
using DataDynamics.ActiveReports.Document;
using RollsMary.Data.DataContext.ReportContext;
using System;
using System.Collections.Generic;
using System.Drawing;
using System.Linq;

namespace RollsMary.Data.ReportTemplate.ActiveReport {
    /// <summary>
    /// Summary description for AtRptSalarySummary_V2.
    /// </summary>
    public partial class AtRptSalaryStatement_RewardsSummary : DataDynamics.ActiveReports.ActiveReport {
        //*wcf start
        private List<GetSettleTranRewardsSummary_ReportResult> __DataList;
        private List<GetRptLangResult> __LangList;
        private string __LangCode = "zh-TW";


        public AtRptSalaryStatement_RewardsSummary() {
            //
            // Required for Windows Form Designer support
            //

            InitializeComponent();
            this.Document.Printer.PrinterName = "";
            this.PageSettings.Orientation = PageOrientation.Portrait;
            this.PageSettings.PaperKind = System.Drawing.Printing.PaperKind.A4;
            this.PageSettings.Margins = new Margins((float)0.2, (float)0.2, (float)0.2, (float)0.2);
        }

        public void SetParam(List<GetSettleTranRewardsSummary_ReportResult> _datalst, List<GetRptLangResult> _LangList, string pLangCode) {
            __DataList = _datalst;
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

            //等有翻譯再加返係mRptLang
            //txtTitle.Text = __LangList.Where(w => w.wFieldName == "txtTitle").Select(s => s.wValue).FirstOrDefault() ?? "";
            //txtCommission.Text = __LangList.Where(w => w.wFieldName == "txtCommission").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtDeductMarkerInterest.Text = __LangList.Where(w => w.wFieldName == "txtDeductMarkerInterest").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtActualreceivablesAmt.Text = __LangList.Where(w => w.wFieldName == "txtActualreceivablesAmt").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtBalanceOfPointOrExp.Text = __LangList.Where(w => w.wFieldName == "txtBalanceOfPointOrExp").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtReceiveOrPayInHKD.Text = __LangList.Where(w => w.wFieldName == "txtReceiveOrPayInHKD").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtValueInOrgCurr_1.Text = __LangList.Where(w => w.wFieldName == "txtValueInOrgCurr").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtValueInOrgCurr_2.Text = __LangList.Where(w => w.wFieldName == "txtValueInOrgCurr").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtValueInOrgCurr_3.Text = __LangList.Where(w => w.wFieldName == "txtValueInOrgCurr").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtTotalValueInHKD_1.Text = __LangList.Where(w => w.wFieldName == "txtTotalValueInHKD").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtTotalValueInHKD_2.Text = __LangList.Where(w => w.wFieldName == "txtTotalValueInHKD").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtTotalValueInHKD_3.Text = __LangList.Where(w => w.wFieldName == "txtTotalValueInHKD").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtStarRefOne.Text = __LangList.Where(w => w.wFieldName == "txtStarRefOne").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtStarRefTwo.Text = __LangList.Where(w => w.wFieldName == "txtStarRefTwo").Select(s => s.wValue).FirstOrDefault() ?? "";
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
            //
            tbComm_HKD.Value = __DataList.Where(w => w.wDataType == "COMM" && w.wCurrCode == "HKD").Select(s => s.wAmount ?? 0).FirstOrDefault();
            tbComm_CNY.Value = __DataList.Where(w => w.wDataType == "COMM" && w.wCurrCode == "CNY").Select(s => s.wAmount ?? 0).FirstOrDefault();
            tbComm_PHP.Value = __DataList.Where(w => w.wDataType == "COMM" && w.wCurrCode == "PHP").Select(s => s.wAmount ?? 0).FirstOrDefault();
            tbComm_AUD.Value = __DataList.Where(w => w.wDataType == "COMM" && w.wCurrCode == "AUD").Select(s => s.wAmount ?? 0).FirstOrDefault();
            tbComm_KRW.Value = __DataList.Where(w => w.wDataType == "COMM" && w.wCurrCode == "KRW").Select(s => s.wAmount ?? 0).FirstOrDefault();
            tbComm_TWD.Value = __DataList.Where(w => w.wDataType == "COMM" && w.wCurrCode == "TWD").Select(s => s.wAmount ?? 0).FirstOrDefault();
            tbComm_USD.Value = __DataList.Where(w => w.wDataType == "COMM" && w.wCurrCode == "USD").Select(s => s.wAmount ?? 0).FirstOrDefault();

            //OP#42456,額外支出
            tbAddFee_HKD.Value = __DataList.Where(w => w.wDataType == "ADDITIONALFEE" && w.wCurrCode == "HKD").Select(s => s.wAmount ?? 0).FirstOrDefault();
            tbAddFee_CNY.Value = __DataList.Where(w => w.wDataType == "ADDITIONALFEE" && w.wCurrCode == "CNY").Select(s => s.wAmount ?? 0).FirstOrDefault();
            tbAddFee_PHP.Value = __DataList.Where(w => w.wDataType == "ADDITIONALFEE" && w.wCurrCode == "PHP").Select(s => s.wAmount ?? 0).FirstOrDefault();
            tbAddFee_AUD.Value = __DataList.Where(w => w.wDataType == "ADDITIONALFEE" && w.wCurrCode == "AUD").Select(s => s.wAmount ?? 0).FirstOrDefault();
            tbAddFee_KRW.Value = __DataList.Where(w => w.wDataType == "ADDITIONALFEE" && w.wCurrCode == "KRW").Select(s => s.wAmount ?? 0).FirstOrDefault();
            tbAddFee_TWD.Value = __DataList.Where(w => w.wDataType == "ADDITIONALFEE" && w.wCurrCode == "TWD").Select(s => s.wAmount ?? 0).FirstOrDefault();
            tbAddFee_USD.Value = __DataList.Where(w => w.wDataType == "ADDITIONALFEE" && w.wCurrCode == "USD").Select(s => s.wAmount ?? 0).FirstOrDefault();

            if (__DataList.Where(w => w.wDataType == "DrinkToCash" && w.wAmount > 0).Any()) {
                if (__LangCode == "en-GB") {
                    txtExpOrPointToCash.Text = "Point to Cash this month";
                } else {
                    txtExpOrPointToCash.Text = "本月應收積分折現";
                }
                textBox2.Text = "+";
                tbExp_HKD.Value = __DataList.Where(w => w.wDataType == "DrinkToCash" && w.wCurrCode == "HKD").Select(s => s.wAmount ?? 0).FirstOrDefault();
                tbExp_CNY.Value = __DataList.Where(w => w.wDataType == "DrinkToCash" && w.wCurrCode == "CNY").Select(s => s.wAmount ?? 0).FirstOrDefault();
                tbExp_PHP.Value = __DataList.Where(w => w.wDataType == "DrinkToCash" && w.wCurrCode == "PHP").Select(s => s.wAmount ?? 0).FirstOrDefault();
                tbExp_AUD.Value = __DataList.Where(w => w.wDataType == "DrinkToCash" && w.wCurrCode == "AUD").Select(s => s.wAmount ?? 0).FirstOrDefault();
                tbExp_KRW.Value = __DataList.Where(w => w.wDataType == "DrinkToCash" && w.wCurrCode == "KRW").Select(s => s.wAmount ?? 0).FirstOrDefault();
                tbExp_TWD.Value = __DataList.Where(w => w.wDataType == "DrinkToCash" && w.wCurrCode == "TWD").Select(s => s.wAmount ?? 0).FirstOrDefault();
                tbExp_USD.Value = __DataList.Where(w => w.wDataType == "DrinkToCash" && w.wCurrCode == "USD").Select(s => s.wAmount ?? 0).FirstOrDefault();
            } else {
                if (__LangCode == "en-GB") {
                    txtExpOrPointToCash.Text = "Expenses Payable this month";
                } else if (__LangCode == "ko-KR") {
                    txtExpOrPointToCash.Text = "금월 미지급 소비";
                } else if (__LangCode == "ja-JP") {
                    txtExpOrPointToCash.Text = "今月の未払消費";
                } else if (__LangCode == "th-TH") {
                    txtExpOrPointToCash.Text = "จำนวนเงินที่ต้องชำระเดือนนี้";

                } else {
                    txtExpOrPointToCash.Text = "本月應付消費";
                }

                textBox2.Text = "-";
                tbExp_HKD.Value = __DataList.Where(w => w.wDataType == "EXP" && w.wCurrCode == "HKD").Select(s => s.wAmount ?? 0).FirstOrDefault();
                tbExp_CNY.Value = __DataList.Where(w => w.wDataType == "EXP" && w.wCurrCode == "CNY").Select(s => s.wAmount ?? 0).FirstOrDefault();
                tbExp_PHP.Value = __DataList.Where(w => w.wDataType == "EXP" && w.wCurrCode == "PHP").Select(s => s.wAmount ?? 0).FirstOrDefault();
                tbExp_AUD.Value = __DataList.Where(w => w.wDataType == "EXP" && w.wCurrCode == "AUD").Select(s => s.wAmount ?? 0).FirstOrDefault();
                tbExp_KRW.Value = __DataList.Where(w => w.wDataType == "EXP" && w.wCurrCode == "KRW").Select(s => s.wAmount ?? 0).FirstOrDefault();
                tbExp_TWD.Value = __DataList.Where(w => w.wDataType == "EXP" && w.wCurrCode == "TWD").Select(s => s.wAmount ?? 0).FirstOrDefault();
                tbExp_USD.Value = __DataList.Where(w => w.wDataType == "EXP" && w.wCurrCode == "USD").Select(s => s.wAmount ?? 0).FirstOrDefault();
            }

            tbPenalty_HKD.Value = __DataList.Where(w => w.wDataType == "PENALTY" && w.wCurrCode == "HKD").Select(s => s.wAmount ?? 0).FirstOrDefault();
            tbPenalty_CNY.Value = __DataList.Where(w => w.wDataType == "PENALTY" && w.wCurrCode == "CNY").Select(s => s.wAmount ?? 0).FirstOrDefault();
            tbPenalty_PHP.Value = __DataList.Where(w => w.wDataType == "PENALTY" && w.wCurrCode == "PHP").Select(s => s.wAmount ?? 0).FirstOrDefault();
            tbPenalty_AUD.Value = __DataList.Where(w => w.wDataType == "PENALTY" && w.wCurrCode == "AUD").Select(s => s.wAmount ?? 0).FirstOrDefault();
            tbPenalty_KRW.Value = __DataList.Where(w => w.wDataType == "PENALTY" && w.wCurrCode == "KRW").Select(s => s.wAmount ?? 0).FirstOrDefault();
            tbPenalty_TWD.Value = __DataList.Where(w => w.wDataType == "PENALTY" && w.wCurrCode == "TWD").Select(s => s.wAmount ?? 0).FirstOrDefault();
            tbPenalty_USD.Value = __DataList.Where(w => w.wDataType == "PENALTY" && w.wCurrCode == "USD").Select(s => s.wAmount ?? 0).FirstOrDefault();

            tbPaidComm_HKD.Value = __DataList.Where(w => w.wDataType == "PAIDCOMM" && w.wCurrCode == "HKD").Select(s => s.wAmount ?? 0).FirstOrDefault();
            tbPaidComm_CNY.Value = __DataList.Where(w => w.wDataType == "PAIDCOMM" && w.wCurrCode == "CNY").Select(s => s.wAmount ?? 0).FirstOrDefault();
            tbPaidComm_PHP.Value = __DataList.Where(w => w.wDataType == "PAIDCOMM" && w.wCurrCode == "PHP").Select(s => s.wAmount ?? 0).FirstOrDefault();
            tbPaidComm_AUD.Value = __DataList.Where(w => w.wDataType == "PAIDCOMM" && w.wCurrCode == "AUD").Select(s => s.wAmount ?? 0).FirstOrDefault();
            tbPaidComm_KRW.Value = __DataList.Where(w => w.wDataType == "PAIDCOMM" && w.wCurrCode == "KRW").Select(s => s.wAmount ?? 0).FirstOrDefault();
            tbPaidComm_TWD.Value = __DataList.Where(w => w.wDataType == "PAIDCOMM" && w.wCurrCode == "TWD").Select(s => s.wAmount ?? 0).FirstOrDefault();
            tbPaidComm_USD.Value = __DataList.Where(w => w.wDataType == "PAIDCOMM" && w.wCurrCode == "USD").Select(s => s.wAmount ?? 0).FirstOrDefault();

            tbTotalCommHKD.Value = __DataList.Where(w => w.wDataType == "COMM").Sum(s => s.wAmountHKD ?? 0);

            //OP#42456,額外支出
            tbTotalAddFeeHKD.Value = __DataList.Where(w => w.wDataType == "ADDITIONALFEE").Sum(s => s.wAmountHKD ?? 0);

            if (__DataList.Where(w => w.wDataType == "DrinkToCash" && w.wAmount > 0).Any()) {
                tbTotalExpHKD.Value = __DataList.Where(w => w.wDataType == "DrinkToCash").Sum(s => s.wAmountHKD ?? 0);
            } else {
                tbTotalExpHKD.Value = __DataList.Where(w => w.wDataType == "EXP").Sum(s => s.wAmountHKD ?? 0);
            }

            tbTotalPenaltyHKD.Value = __DataList.Where(w => w.wDataType == "PENALTY").Sum(s => s.wAmountHKD ?? 0);
            tbTotalPaidCommHKD.Value = __DataList.Where(w => w.wDataType == "PAIDCOMM").Sum(s => s.wAmountHKD ?? 0);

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
    }
}
