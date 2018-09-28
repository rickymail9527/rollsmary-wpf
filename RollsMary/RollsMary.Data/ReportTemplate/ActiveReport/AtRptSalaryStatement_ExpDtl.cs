using DataDynamics.ActiveReports;
using DataDynamics.ActiveReports.Document;
using RollsMary.Data.DataContext.ReportContext;
using System;
using System.Collections.Generic;
using System.Drawing;
using System.Linq;

namespace RollsMary.Data.ReportTemplate.ActiveReport {
    /// <summary>
    /// Summary description for AtRptExpenseTran.
    /// </summary>
    public partial class AtRptSalaryStatement_ExpDtl : DataDynamics.ActiveReports.ActiveReport {
        private List<GetRptMthEndExpense2Result> __SubDataList;
        private List<GetRptLangResult> __LangList;
        private string __LangCode = "zh-TW";

        public AtRptSalaryStatement_ExpDtl() {
            //
            // Required for Windows Form Designer support
            //
            InitializeComponent();
            this.Document.Printer.PrinterName = "";
            this.PageSettings.Orientation = PageOrientation.Portrait;
            this.PageSettings.PaperKind = System.Drawing.Printing.PaperKind.A4;
            this.PageSettings.Margins = new Margins((float)0.2, (float)0.2, (float)0.2, (float)0.2);

        }

        public void SetParam(List<GetRptMthEndExpense2Result> pSubDatalst, List<GetRptLangResult> _LangList, string pLangCode) {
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

            txtTitle.Text = __LangList.Where(w => w.wFieldName == "txtTitle").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtDate.Text = __LangList.Where(w => w.wFieldName == "txtDate").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtVIPClub.Text = __LangList.Where(w => w.wFieldName == "txtVIPClub").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtCategory.Text = __LangList.Where(w => w.wFieldName == "txtCategory").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtItems.Text = __LangList.Where(w => w.wFieldName == "txtItems").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtTotal.Text = __LangList.Where(w => w.wFieldName == "txtTotal").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtExpensesConfirmation.Text = __LangList.Where(w => w.wFieldName == "txtExpensesConfirmation").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtExpensesCustName.Text = __LangList.Where(w => w.wFieldName == "txtCustName").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtInHKD.Text = __LangList.Where(w => w.wFieldName == "txtTotal").Select(s => s.wValue).FirstOrDefault() ?? "";

            lblPage.Text = __LangList.Where(w => w.wFieldName == "txtPage").Select(s => s.wValue).FirstOrDefault() ?? "";
        }

        private void reportHeader1_Format(object sender, EventArgs e) {

            //        if (__SubDataList != null) {
            //if (__SubDataList.FirstOrDefault().wLocationGrp == "mac01") {
            //	subReport1.Report = new AtRptMthEndExpenseTran_Sub2();
            //	subReport1.Report.DataSource = __SubDataList;
            //} else {
            //                label18.Visible = false;
            //	subReport1.Report = new AtRptMthEndExpenseTranForeign_Sub2();
            //	subReport1.Size = new SizeF((float)3.552, (float)1.532);
            //	subReport1.Location = new PointF((float)4.716, (float)0.474);
            //	subReport1.Report.DataSource = __SubDataList;
            //	label19.Location = new PointF((float)3.521, (float)2.697);
            //}
            //        }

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
            CheckField(wAmount);
            CheckField(wTotalAmount);
        }

        private void reportFooter1_Format(object sender, EventArgs e) {
            //if (__SubDataList.Where(q => q.wDrinkGrp != "99").Count() > 0) {
            //    subReport2.Visible = true;
            //    subReport2.Report = new AtRptMthEndExpenseTran_SubDtl2();
            //    subReport2.Report.DataSource = __SubDataList.Where(q => q.wDrinkGrp != "99").OrderBy(q => q.wEndDate).ToList();

            //} else {
            //    subReport2.Visible = false;
            //}
        }

        private void pageHeader_Format(object sender, EventArgs e) {
            tbLocationName.Text = Parameters["pLocationName"].Value;
            lblCurrCode.Text = Parameters["pCurrCode"].Value;
            if (__LangCode == "en-GB") {
                tbExpDtlHeader.Text = "Expenses details of " + Parameters["pMonth"].Value + " " + Parameters["pYear"].Value;
            } else {
                tbExpDtlHeader.Text = Parameters["pYear"].Value + Parameters["pMonth"].Value + " " +
                    (__LangList.Where(w => w.wFieldName == "txtExpDtl").Select(s => s.wValue).FirstOrDefault() ?? "消費明細");
            }
        }

        private void groupFooter1_Format(object sender, EventArgs e) {
            wTotalAmount.Text = Parameters["pAmountHKD"].Value;
        }
    }
}
