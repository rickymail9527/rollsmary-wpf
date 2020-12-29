using DataDynamics.ActiveReports;
using DataDynamics.ActiveReports.Document;
using RollsMary.Data.DataContext.ReportContext;
using System;
using System.Collections.Generic;
using System.Drawing;
using System.Linq;

namespace RollsMary.Data.ReportTemplate.ActiveReport {
    /// <summary>
    /// Summary description for AtRptSalarySummaryLocalComplex.
    /// </summary>
    public partial class AtRptSalaryStatement_CommAll_ExtraComm : DataDynamics.ActiveReports.ActiveReport {
        private List<GetRptLangResult> __LangList;
        private string __LangCode = "zh-TW";

        public AtRptSalaryStatement_CommAll_ExtraComm() {
            //
            // Required for Windows Form Designer support
            //

            InitializeComponent();
            this.Document.Printer.PrinterName = "";
            this.PageSettings.Orientation = PageOrientation.Landscape;
            this.PageSettings.PaperKind = System.Drawing.Printing.PaperKind.A4;
            this.PageSettings.Margins = new Margins((float)0.2, (float)0.2, (float)0.2, (float)0.2);


        }

        public void SetParam(List<GetRptLangResult> _LangList, string pLangCode) {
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

            //Change OutputFormat by LangCode 
            ChangeOutputFormat(wAgentAll_RollOrg);
            ChangeOutputFormat(wDnAgentAll_RollOrg);
            ChangeOutputFormat(wAllAgent_RollOrg);
            ChangeOutputFormat(wTotAgentC_RollOrg);
            ChangeOutputFormat(wTotAgentS_RollOrg);
            ChangeOutputFormat(wTotAllAgent_RollOrg);
            ChangeOutputFormat(wTotalAgentAll_RollOrgHKD);
            ChangeOutputFormat(wTotalDnAgentAll_RollOrgHKD);
            ChangeOutputFormat(wTotalAllAgent_RollOrgHKD);

            BindingLangList();
        }

        private void ChangeOutputFormat(TextBox txb) {
            if (txb == null || txb.Text == null) return;
            if (__LangCode == "en-GB") {
                txb.OutputFormat = "#,##0(TenK);-#,##0(TenK)";
            } else if (__LangCode == "ko-KR") {
                txb.OutputFormat = "#,##0(만);-#,##0(만)";
            } else if (__LangCode == "ja-JP") {
                txb.OutputFormat = "#,##0(万);-#,##0(万)";
            } else if (__LangCode == "th-TH") {
                txb.OutputFormat = "#,##0(หมื่น);-#,##0(หมื่น)";
            }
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
            txtRolling.Text = __LangList.Where(w => w.wFieldName == "txtRolling").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtCommission.Text = __LangList.Where(w => w.wFieldName == "txtCommission").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtValueInOrgCurr_1.Text = __LangList.Where(w => w.wFieldName == "txtValueInOrgCurr").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtValueInOrgCurr_2.Text = __LangList.Where(w => w.wFieldName == "txtValueInOrgCurr").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtThisAccount_1.Text = __LangList.Where(w => w.wFieldName == "txtThisAccount").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtThisAccount_2.Text = __LangList.Where(w => w.wFieldName == "txtThisAccount").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtSubAgent_1.Text = __LangList.Where(w => w.wFieldName == "txtSubAgent").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtSubAgent_2.Text = __LangList.Where(w => w.wFieldName == "txtSubAgent").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtTotalValueInOrgCurr_1.Text = __LangList.Where(w => w.wFieldName == "txtTotalValueInOrgCurr").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtTotalValueInOrgCurr_2.Text = __LangList.Where(w => w.wFieldName == "txtTotalValueInOrgCurr").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtTotalValueIn10KHKD_1.Text = __LangList.Where(w => w.wFieldName == "txtTotalValueIn10KHKD").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtTotalValueIn10KHKD_2.Text = __LangList.Where(w => w.wFieldName == "txtTotalValueIn10KHKD").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtAllLocationIn10KHKD_1.Text = __LangList.Where(w => w.wFieldName == "txtAllLocationIn10KHKD").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtAllLocationIn10KHKD_2.Text = __LangList.Where(w => w.wFieldName == "txtAllLocationIn10KHKD").Select(s => s.wValue).FirstOrDefault() ?? "";
        }

        private void detail_Format(object sender, EventArgs e) {
            CheckField(wDnAgentAll_RollOrg);
            CheckField(wAgentAll_RollOrg);

            CheckField(wAllAgent_RollOrg);
            CheckField(wAgentAll_CommOrg);
            CheckField(wAllAgent_CommOrg);
            CheckField(wDnAgentAll_CommOrg);

            CheckField(wAgentAll_CommSettle);
            CheckField(wAllAgent_CommSettle);
            CheckField(wDnAgentAll_CommSettle);

            CheckField(wAgentAll_ExtraComm);
            CheckField(wAgentAll_ExtraCommBF);
            CheckField(wAgentAll_ExtraComm_CurHold);
            CheckField(wAgentAll_ExtraComm_CurExpire);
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
            if (string.IsNullOrEmpty(_text) || _text == "(TenK)" || _text == "萬" || _text == "$" || _text == "0萬" || _text == "0$") {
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

        }

        private void reportHeader1_Format(object sender, EventArgs e) {

        }

        private void groupHeader2_Format(object sender, EventArgs e) {
            if (txtLocationType.Text == "Macau")
                txtLocationType.Text = __LangList.Where(w => w.wFieldName == "txtLocationTypeMacau").Select(s => s.wValue).FirstOrDefault() ?? "";
            else
                txtLocationType.Text = __LangList.Where(w => w.wFieldName == "txtLocationTypeOverseas").Select(s => s.wValue).FirstOrDefault() ?? "";

            if (txtLocationType_2.Text == "Macau")
                txtLocationType_2.Text = __LangList.Where(w => w.wFieldName == "txtLocationTypeMacau").Select(s => s.wValue).FirstOrDefault() ?? "";
            else
                txtLocationType_2.Text = __LangList.Where(w => w.wFieldName == "txtLocationTypeOverseas").Select(s => s.wValue).FirstOrDefault() ?? "";


        }
    }
}
