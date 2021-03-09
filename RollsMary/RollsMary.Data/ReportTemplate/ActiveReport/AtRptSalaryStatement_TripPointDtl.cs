using DataDynamics.ActiveReports;
using DataDynamics.ActiveReports.Document;
using RollsMary.Data.DataContext.ReportContext;
using System;
using System.Collections.Generic;
using System.Drawing;
using System.Linq;

namespace RollsMary.Data.ReportTemplate.ActiveReport {
    /// <summary>
    /// Summary description for AtRptSalaryStatement_TripPointDtl.
    /// </summary>
    public partial class AtRptSalaryStatement_TripPointDtl : DataDynamics.ActiveReports.ActiveReport {
        private List<GetTripPointSummary_ReportResult> __SubDataList;
        private List<GetRptLangResult> __LangList;
        private string __LangCode = "zh-TW";

        //OP#42165, [新會籍] 行程積分
        //Ref: AtRptSalarySummaryLocalComplex

        public AtRptSalaryStatement_TripPointDtl() {
            //
            // Required for Windows Form Designer support
            //
            InitializeComponent();
            this.Document.Printer.PrinterName = "";
            this.PageSettings.Orientation = PageOrientation.Portrait;
            this.PageSettings.PaperKind = System.Drawing.Printing.PaperKind.A4;
            this.PageSettings.Margins = new Margins((float)0.2, (float)0.2, (float)0.2, (float)0.2);

        }

        public void SetParam(List<GetTripPointSummary_ReportResult> pSubDatalst, List<GetRptLangResult> _LangList, string pLangCode) {
            __SubDataList = pSubDatalst;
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

            //txtPointsExpirationDate.Text = __PointLangList.Where(w => w.wFieldName == "txtPointsExpirationDate").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtCycle.Text = __LangList.Where(w => w.wFieldName == "txtCycle").Select(s => s.wValue).FirstOrDefault() ?? "";
            //txtExpirationDate.Text = __LangList.Where(w => w.wFieldName == "txtExpirationDate").Select(s => s.wValue).FirstOrDefault() ?? ""; --到期日
            txtBalance.Text = __LangList.Where(w => w.wFieldName == "txtBalance").Select(s => s.wValue).FirstOrDefault() ?? "";
            //txtUniversal.Text = __LangList.Where(w => w.wFieldName == "txtUniversal").Select(s => s.wValue).FirstOrDefault() ?? "";
            //txtNotUniversal.Text = __LangList.Where(w => w.wFieldName == "txtNotUniversal").Select(s => s.wValue).FirstOrDefault() ?? "";

            //txtTitle.Text = __LangList.Where(w => w.wFieldName == "txtTitle").Select(s => s.wValue).FirstOrDefault() ?? "";
            //txtUnLvlAgent.Text = __LangList.Where(w => w.wFieldName == "txtUnLvlAgent").Select(s => s.wValue).FirstOrDefault() ?? "";
            //txtVIPClub.Text = __LangList.Where(w => w.wFieldName == "txtVIPClub").Select(s => s.wValue).FirstOrDefault() ?? "";
            // txtBRefNo.Text = __LangList.Where(w => w.wFieldName == "txtBRefNo").Select(s => s.wValue).FirstOrDefault() ?? "";
            //txtRemark.Text = __LangList.Where(w => w.wFieldName == "txtRemark").Select(s => s.wValue).FirstOrDefault() ?? "";
            //txtCurrCode.Text = __LangList.Where(w => w.wFieldName == "txtCurrCode").Select(s => s.wValue).FirstOrDefault() ?? "";
            //txtAmt.Text = __LangList.Where(w => w.wFieldName == "txtAmt").Select(s => s.wValue).FirstOrDefault() ?? "";
            //txtInHKD.Text = __LangList.Where(w => w.wFieldName == "txtInHKD").Select(s => s.wValue).FirstOrDefault() ?? "";

            //lblPage.Text = __LangList.Where(w => w.wFieldName == "txtPage").Select(s => s.wValue).FirstOrDefault() ?? "";
        }

        private void reportHeader1_Format(object sender, EventArgs e) {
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

        private void detail_Format(object sender, EventArgs e) {
            CheckField(wCNY_TripPoint);
            CheckField(wHKD_TripPoint);
            //CheckField(wHKD_NonSharePoint);
        }

        private void reportFooter1_Format(object sender, EventArgs e) {
        }

        private void pageHeader_Format(object sender, EventArgs e) {
        }

        private void groupFooter1_Format(object sender, EventArgs e) {
        }
    }
}
