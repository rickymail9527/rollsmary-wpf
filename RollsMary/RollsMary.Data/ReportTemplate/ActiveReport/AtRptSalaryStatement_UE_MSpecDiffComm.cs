using DataDynamics.ActiveReports;
using DataDynamics.ActiveReports.Document;
using RollsMary.Data.DataContext.ReportContext;
using System;
using System.Collections.Generic;
using System.Drawing;

namespace RollsMary.Data.ReportTemplate.ActiveReport {

    public partial class AtRptSalaryStatement_UE_MSpecDiffComm : DataDynamics.ActiveReports.ActiveReport {
        private List<GetRptLangResult> __LangList;
        private string __LangCode = "zh-TW";

        public AtRptSalaryStatement_UE_MSpecDiffComm() {
            //
            // Required for Windows Form Designer support
            //
            InitializeComponent();
            this.Document.Printer.PrinterName = "";
            this.PageSettings.Orientation = PageOrientation.Portrait;
            this.PageSettings.PaperKind = System.Drawing.Printing.PaperKind.A4;
            float _left = float.Parse("0.2");
            float _top = float.Parse("0.2");
            float _right = float.Parse("0.2");
            float _bottom = float.Parse("0.2");
            this.PageSettings.Margins = new Margins(_left, _top, _right, _bottom);

        }
        public void SetParam(List<GetRptLangResult> _LangList, string pLangCode) {
            __LangList = _LangList;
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
            ChangeOutputFormat(wRolling);
            ChangeOutputFormat(wMarkerAmt);
            ChangeOutputFormat(wSpecialComm);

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

            //txtTitle.Text = __LangList.Where(w => w.wFieldName == "txtTitle").Select(s => s.wValue).FirstOrDefault() ?? "";
            //txtCurDateTime.Text = __LangList.Where(w => w.wFieldName == "txtVIPClub").Select(s => s.wValue).FirstOrDefault() ?? "";
            //txtAgentCode_Display.Text = __LangList.Where(w => w.wFieldName == "txtDate").Select(s => s.wValue).FirstOrDefault() ?? "";
            //txtRolling.Text = __LangList.Where(w => w.wFieldName == "txtNumber").Select(s => s.wValue).FirstOrDefault() ?? "";
            //txtRefNo.Text = __LangList.Where(w => w.wFieldName == "txtRolling").Select(s => s.wValue).FirstOrDefault() ?? "";
            //txtLocationCName.Text = __LangList.Where(w => w.wFieldName == "txtPercentageOwn").Select(s => s.wValue).FirstOrDefault() ?? "";
            //txtCageCName.Text = __LangList.Where(w => w.wFieldName == "txtFreePercentageOwn").Select(s => s.wValue).FirstOrDefault() ?? "";
            //txtBorrower.Text = __LangList.Where(w => w.wFieldName == "txtCommissionRate").Select(s => s.wValue).FirstOrDefault() ?? "";
            //txtLoanAmt.Text = __LangList.Where(w => w.wFieldName == "txtCommission").Select(s => s.wValue).FirstOrDefault() ?? "";
        }

        private void ChangeOutputFormat(TextBox txb) {
            if (txb == null || txb.Text == null) return;
            if (__LangCode == "en-GB") {
                txb.OutputFormat = "#,##0.####(TenK);-#,##0.####(TenK)";
            } else if (__LangCode == "ko-KR") {
                txb.OutputFormat = "#,##0.####(만);-#,##0.####(만)";
            } else if (__LangCode == "ja-JP") {
                txb.OutputFormat = "#,##0.####(万);-#,##0.####(万)";
            } else if (__LangCode == "th-TH") {
                txb.OutputFormat = "#,##0.####(หมื่น);-#,##0.####(หมื่น)";
            }
        }

        private void groupHeader1_Format(object sender, EventArgs e) {
            if (wRecType.Text == "CUR_COMM") {
                wRecType.Text = "本月應得";
            } else if (wRecType.Text == "EXPIRE_COMM") {
                wRecType.Text = "本月扣減";
            } else if (wRecType.Text == "HOLD_COMM") {
                wRecType.Text = "本月保留";
            } else if (wRecType.Text == "LAST_HOLD_COMM") {
                wRecType.Text = "上月保留";
            } else if (wRecType.Text == "BF_COMM") {
                wRecType.Text = "上月應得";
            } else if (wRecType.Text == "BF_EXPIRE_COMM") {
                wRecType.Text = "上月扣減";
            }
        }

        private void detail_Format(object sender, EventArgs e) {
            CheckField(wRolling);
            CheckField(wMarkerAmt);
            CheckField(wSpecialComm);
        }

        private void reportFooter1_Format(object sender, EventArgs e) {
        }

        private void pageHeader_Format(object sender, EventArgs e) {
        }

        private void groupFooter1_Format(object sender, EventArgs e) {

        }

        private void CheckField(TextBox txb) {
            if (txb == null || txb.Text == null) return;
            string _text = txb.Text.ToString().Trim();
            if (string.IsNullOrEmpty(_text) || _text == "(TenK)" || _text == "萬" || _text == "$" || _text == "0萬" || _text == "0$") {
                txb.Text = string.Empty;
            } else {
                if (_text.Contains("-"))
                    txb.ForeColor = Color.Red;
                else
                    txb.ForeColor = Color.Black;

            }
        }

        private void reportHeader1_Format(object sender, EventArgs e) {

        }
    }
}
