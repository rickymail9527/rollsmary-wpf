using DataDynamics.ActiveReports;
using DataDynamics.ActiveReports.Document;
using RollsMary.Data.DataContext.ReportContext;
using System;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Data.ReportTemplate.ActiveReport {
    /// <summary>
    /// Summary description for AtRptMarker.
    /// </summary>
    public partial class AtRptSalaryStatement_UE_MarkerDtl : DataDynamics.ActiveReports.ActiveReport {
        private List<GetRptMarker_ReportResult> __SubDataList;
        private List<GetRptLangResult> __MarkerDtlSubLangList;
        private List<GetRptLangResult> __LangList;
        private string __YearMth;
        private string __LangCode = "zh-TW";

        public AtRptSalaryStatement_UE_MarkerDtl() {
            //
            // Required for Windows Form Designer support
            //
            InitializeComponent();
            this.Document.Printer.PrinterName = "";
            this.PageSettings.Orientation = PageOrientation.Portrait;
            this.PageSettings.PaperKind = System.Drawing.Printing.PaperKind.A4;
            this.PageSettings.Margins = new Margins((float)0.2, (float)0.2, (float)0.2, (float)0.2);
        }

        public void SetParam(List<GetRptMarker_ReportResult> _SubDatalst, List<GetRptLangResult> _LangList, string pLangCode, List<GetRptLangResult> _MarkerDtlSubLangList, string pYearMth) {
            __SubDataList = _SubDatalst;
            __LangList = _LangList;
            __LangCode = pLangCode;
            __MarkerDtlSubLangList = _MarkerDtlSubLangList;
            __YearMth = pYearMth;

            //if (pLangCode == "en-US") {
            //	tbTranditionalChinese.Text = "";
            //	tbEnglish.Text = "✓";

            //	tbLocationName.DataField = "wLocationEName";
            //}

            //if (pLangCode == "en-GB") {
            //    tbTranditionalChinese.Text = "";
            //    tbEnglish.Text = "✓";
            //    tbLocationName.DataField = "wLocationEName";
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
            ChangeOutputFormat(wPenalty);
            ChangeOutputFormat(wAmount);
            ChangeOutputFormat(wOutstanding);
            ChangeOutputFormat(wTotIOURateDiff);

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

            txtTitle.Text = __LangList.Where(w => w.wFieldName == "txtTitle").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtDate.Text = __LangList.Where(w => w.wFieldName == "txtDate").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtAgentName.Text = __LangList.Where(w => w.wFieldName == "txtAgentName").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtOrderNumber.Text = __LangList.Where(w => w.wFieldName == "txtOrderNumber").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtArea.Text = __LangList.Where(w => w.wFieldName == "txtArea").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtClub.Text = __LangList.Where(w => w.wFieldName == "txtClub").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtBorrower.Text = __LangList.Where(w => w.wFieldName == "txtBorrower").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtExpirationDate.Text = __LangList.Where(w => w.wFieldName == "txtExpirationDate").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtDays.Text = __LangList.Where(w => w.wFieldName == "txtDays").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtCurrency.Text = __LangList.Where(w => w.wFieldName == "txtCurrency").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtInterest.Text = __LangList.Where(w => w.wFieldName == "txtInterest").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtLoanAmount.Text = __LangList.Where(w => w.wFieldName == "txtLoanAmount").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtAmountNotYetReturn.Text = __LangList.Where(w => w.wFieldName == "txtAmountNotYetReturn").Select(s => s.wValue).FirstOrDefault() ?? "";
            //txtLoanBalance.Text = __LangList.Where(w => w.wFieldName == "txtLoanBalance").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtTotIOURateDiff.Text = __LangList.Where(w => w.wFieldName == "txtTotIOURateDiff").Select(s => s.wValue).FirstOrDefault() ?? "";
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

        private void groupHeader2_Format(object sender, EventArgs e) {
            //switch (wTranGroup.Text) {
            //    case "SO":
            //        wTranGroup.Text = __LangDict["txtIOUTranType_S"];
            //        break;
            //    case "IO":
            //        wTranGroup.Text = __LangDict["txtTranGroupI"];
            //        break;
            //    default:
            //        wTranGroup.Text = __LangDict["txtTranGroupCI"];
            //        break;
            //}

            //wAgentCodeAndName.Text = String.Format("{0} ({1})", this.Fields["wAgentCode"].Value.ToString(), this.Fields["wAgentCName"].Value.ToString());
        }

        private void groupFooter2_Format(object sender, EventArgs e) {
            //switch (wTranTypeInSum.Text) {
            //    case "SO":
            //        //wTranTypeInSum.Text = "股本總額:";
            //        wTranTypeInSum.Text = __LangCode == "ENG" ? __LangDict["txtIOUTranType_S"] + " " + __LangDict["txtTotAmount"] + ":" : __LangDict["txtIOUTranType_S"] + __LangDict["txtTotAmount"] + ":";
            //        break;
            //    case "IO":
            //        //wTranTypeInSum.Text = "IOU總額:";
            //        wTranTypeInSum.Text = __LangCode == "ENG" ? "IOU " + __LangDict["txtTotAmount"] + ":" : "IOU" + __LangDict["txtTotAmount"] + ":";
            //        break;
            //    default:
            //        //wTranTypeInSum.Text = "公司U總額:";
            //        wTranTypeInSum.Text = __LangCode == "ENG" ? __LangDict["txtIOUTranType_CI"] + " " + __LangDict["txtTotAmount"] + ":" : __LangDict["txtIOUTranType_CI"] + __LangDict["txtTotAmount"] + ":";
            //        break;
            //}
        }

        //private int r_count;
        private void detail_Format(object sender, EventArgs e) {
            //if (r_count % 2 == 0)
            //{
            //    this.detail.BackColor = System.Drawing.Color.Transparent;
            //}
            //else
            //{
            //    this.detail.BackColor = System.Drawing.Color.LightGray;
            //}
            //r_count++;

            //List<GetRptMarker_ReportResult> _lst = __SubDataList.Where(q =>
            //    (q.wTranType == "SR" || q.wTranType == "IR" || q.wTranType == "CIR") &&
            //    q.wAgentCodeIn == wAgentCodeIn.Text && q.wRefNo == wRefNo.Text && q.wCurrCode == wCurrCode.Text).ToList();
            //if (_lst.Count() == 0) {
            //    subRpt.Visible = false;
            //    subRpt.Height = 0;
            //    detail.Height = (float)0.2;
            //} else {
            //    subRpt.Visible = true;
            //    subRpt.Height = (float)0.19;
            //    detail.Height = (float)0.39;
            //    subRpt.Report = new AtRptMarker_Return();
            //    subRpt.Report.DataSource = _lst;
            //    line7.Visible = false;
            //    line8.Visible = false;
            //    line9.Visible = false;
            //    line10.Visible = false;
            //}

        }

        private void groupFooter3_Format(object sender, EventArgs e) {

        }

        private void reportFooter1_Format(object sender, EventArgs e) {
            //subReportSummary.Report = new AtRptMarker_Summary(__LangDict["txtAll"]);
            //var query = (from t in __SubDataList
            //             group t by new { t.wTranType, t.wTranGroup, t.wCurrCode }
            //                 into grp
            //             select new {
            //                 grp.Key.wTranType,
            //                 grp.Key.wTranGroup,
            //                 grp.Key.wCurrCode,
            //                 wTotalAmount = grp.Sum(t => t.wAmount),
            //                 wTotalOutstanding = grp.Sum(t => t.wOutstanding),
            //             }).OrderBy(q => q.wTranType).OrderBy(q => q.wCurrCode).ToList();
            // subReportSummary.Report.DataSource = query;
        }

        private void pageHeader_Format(object sender, EventArgs e) {
            //txtCutOffDate.Text = __LangDict["txtCutOffDate"] + ":";
            //txtPrintDate.Text = __LangDict["txtPrintDate"] + ":";
            //lblPrintedSite.Text = __LangDict["txtPrintLocation"] + ":";
            //txtLocation.Text = __LangDict["txtLocation"] + ":";
            //txtAgentCodeIns.Text = __LangDict["txtAccount"] + ":";
            //txtCurrCode.Text = __LangDict["txtCurrCode"] + ":";
            //txtLevel.Text = __LangDict["txtLevel"] + ":";
            //txtLineGrp.Text = __LangDict["txtLineGrp"] + ":";
            //txtPage.Text = __LangDict["txtPage"] + ":";
            //txtCompany.Text = __LangDict["txtCompany"] + ":";
            //txtUse10KBased.Text = __LangDict["txtUse10KBased"];
            //txtDate.Text = __LangDict["txtDate"];
            //txtRefNo.Text = __LangDict["txtRefNo"];
            //txtBorrower.Text = __LangDict["txtBorrower"];
            //txtDueDate.Text = __LangDict["txtDueDate"];
            //txtPassedDay.Text = __LangDict["txtPassedDay"];
            //txtMarkerAmount.Text = __LangDict["txtAmount"];
            //txtOutstanding.Text = __LangDict["txtOutstanding"];
            //txtRemark.Text = __LangDict["txtRemark"];
            //txtUpdBy.Text = __LangDict["txtUpdBy"];
            //txtAccount.Text = __LangDict["txtAccount"] + ":";
            //lblCurrency.Text = __LangDict["txtCurrCode"];
        }

        private void groupFooter1_Format(object sender, EventArgs e) {
            //wAgentSum.Text = wAgentSum.Text + __LangDict["txtTotAmount"] + ":";
        }

        private void AtRptMarker_ReportStart(object sender, EventArgs e) {

        }

        private void reportHeader1_Format(object sender, EventArgs e) {
            var _subDataList = __SubDataList
                .GroupBy(l => l.wCurrCode)
                .Select(cl => new {
                    wLocalCurrency = ((__LangCode == "en-GB") ? cl.First().wCurrCodeEName : cl.First().wCurrCodeCName) + " - (" + cl.First().wCurrCode + ")",
                    wAmount = cl.Sum(c => c.wAmount) ?? 0,
                    wPenalty = cl.Sum(c => c.wPenalty) ?? 0,
                    wOutstanding = cl.Sum(c => c.wOutstanding) ?? 0
                }).ToList();
            AtRptSalaryStatement_MarkerDtl_Sub _markerDtlSubList = new AtRptSalaryStatement_MarkerDtl_Sub();
            //this.subReport1.Report = _markerDtlSubList;
            _markerDtlSubList.SetParam(__MarkerDtlSubLangList, __YearMth, __LangCode);
            // this.subReport1.Report.DataSource = _subDataList;
        }

        private void groupHeader1_Format(object sender, EventArgs e) {

        }
    }
}
