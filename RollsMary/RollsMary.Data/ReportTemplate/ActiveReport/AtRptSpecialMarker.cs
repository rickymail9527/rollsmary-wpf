using DataDynamics.ActiveReports.Document;
using RollsMary.Data.DataContext.ReportContext;
using System;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Data.ReportTemplate.ActiveReport {
    /// <summary>
    /// Summary description for AtRptSpecialMarker.
    /// </summary>
    public partial class AtRptSpecialMarker : DataDynamics.ActiveReports.ActiveReport {
        private List<GetRptSpecialMarkerResult> __SubDataList;
        private Dictionary<string, string> __LangDict;
        private string __LangCode;
        private bool __pShowUsrId;

        public AtRptSpecialMarker() {
            //
            // Required for Windows Form Designer support
            //
            InitializeComponent();
            this.Document.Printer.PrinterName = "";
            this.PageSettings.Orientation = PageOrientation.Portrait;
            this.PageSettings.PaperKind = System.Drawing.Printing.PaperKind.A4;
            this.PageSettings.Margins = new Margins((float)0.05, 0, (float)0.05, 0);
        }
        public void SetOpParam(List<GetRptSpecialMarkerResult> _SubDatalst, Dictionary<string, string> _LangLst, string _LangCode,bool _pShowUsrId) {
            __SubDataList = _SubDatalst;
            __LangDict = _LangLst;
            __LangCode = _LangCode;
            __pShowUsrId = _pShowUsrId;
        }

        private void groupHeader2_Format(object sender, EventArgs e) {
            //switch (wTranGroup.Text)
            //{
            //    case "SO":
            //        wTranGroup.Text = "股本";
            //        break;
            //    case "IO":
            //        wTranGroup.Text = "IOU";
            //        break;
            //    default:
            //        wTranGroup.Text = "公司U";
            //        break;
            //}

            //wAgentCodeAndName.Text = String.Format("{0} ({1})", this.Fields["wAgentCode"].Value.ToString(), this.Fields["wAgentCName"].Value.ToString());
        }

        private void groupFooter2_Format(object sender, EventArgs e) {
            /*
            switch (wTranTypeInSum.Text)
            {
                case "SO":
                    wTranTypeInSum.Text = "股本總額:";
                    break;
                case "IO":
                    wTranTypeInSum.Text = "IOU總額:";
                    break;
                case "TSO":
                    wTranTypeInSum.Text = "暫存總額:";
                    break;
                case "CWO":
                    wTranTypeInSum.Text = "客人未取總額:";
                    break;
                default:
                    wTranTypeInSum.Text = "公司U總額:";
                    break;
            }*/
            switch (wTranTypeInSum.Text) {
                case "SO":
                    //wTranTypeInSum.Text = "股本總額:";
                    wTranTypeInSum.Text = __LangCode == "ENG" ? __LangDict["txtIOUTranType_S"] + " " + __LangDict["txtTotAmount"] + ":" : __LangDict["txtIOUTranType_S"] + __LangDict["txtTotAmount"] + ":";
                    break;
                case "IO":
                    //wTranTypeInSum.Text = "IOU總額:";
                    wTranTypeInSum.Text = __LangCode == "ENG" ? "IOU " + __LangDict["txtTotAmount"] + ":" : "IOU" + __LangDict["txtTotAmount"] + ":";
                    break;
                default:
                    //wTranTypeInSum.Text = "公司U總額:";
                    wTranTypeInSum.Text = __LangCode == "ENG" ? __LangDict["txtIOUTranType_CI"] + " " + __LangDict["txtTotAmount"] + ":" : __LangDict["txtIOUTranType_CI"] + __LangDict["txtTotAmount"] + ":";
                    break;
            }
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

            List<GetRptSpecialMarkerResult> _lst = __SubDataList.Where(q =>
                (q.wTranType == "SR" || q.wTranType == "IR" || q.wTranType == "CIR") &&
                q.wAgentCodeIn == wAgentCodeIn.Text && q.wRefNo == wRefNo.Text).ToList();
            if (_lst.Count() == 0) {
                subRpt.Visible = false;
                subRpt.Height = 0;
                detail.Height = (float)0.2;
            } else {
                subRpt.Visible = true;
                subRpt.Height = (float)0.19;
                detail.Height = (float)0.39;
                subRpt.Report = new AtRptSpecialMarker_Return();
                subRpt.Report.DataSource = _lst;
                line7.Visible = false;
                line8.Visible = false;
                line9.Visible = false;
                line10.Visible = false;
            }

        }

        private void groupFooter3_Format(object sender, EventArgs e) {

        }

        private void reportFooter1_Format(object sender, EventArgs e) {
            subReportSummary.Report = new AtRptSpecialMarker_Summary();
            var query = (from t in __SubDataList
                         group t by new { t.wTranType, t.wTranGroup, t.wCurrCode }
                             into grp
                         select new {
                             grp.Key.wTranType,
                             grp.Key.wTranGroup,
                             grp.Key.wCurrCode,
                             wTotalAmount = grp.Sum(t => t.wAmount),
                             wTotaldue = grp.Sum(t => t.wOutstanding),
                         }).OrderBy(q => q.wTranType).OrderBy(q => q.wCurrCode).ToList();
            subReportSummary.Report.DataSource = query;
        }

        private void pageHeader_Format(object sender, EventArgs e) {
            txtMacau.Text = __LangDict["txtMacau"];
            txtPhilippines.Text = __LangDict["txtPhilippines"];
            txtAustralia.Text = __LangDict["txtAustralia"];
            txtKorea.Text = __LangDict["txtKorea"];
            txtUnitedStates.Text = __LangDict["txtUnitedStates"];
            txtItaly.Text = __LangDict["txtItaly"];
            txtCambodia.Text = __LangDict["txtCambodia"];
            txtMalaysia.Text = __LangDict["txtMalaysia"];
            txtVietnam.Text = __LangDict["txtVietnam"];
            txtSingapore.Text = __LangDict["txtSingapore"];
            txtCzechRepublic.Text = __LangDict["txtCzechRepublic"];
            txtCutOffDate.Text = __LangDict["txtCutOffDate"] + ":";
            txtPrintDate.Text = __LangDict["txtPrintDate"] + ":";
            lblPrintedSite.Text = __LangDict["txtPrintLocation"] + ":";
            txtLocation.Text = __LangDict["txtLocation"] + ":";
            txtAgentCodeIns.Text = __LangDict["txtAccount"] + ":";
            txtCurrCode.Text = __LangDict["txtCurrCode"] + ":";
            txtLevel.Text = __LangDict["txtLevel"] + ":";
            txtLineGrp.Text = __LangDict["txtLineGrp"] + ":";
            txtPage.Text = __LangDict["txtPage"] + ":";
            txtCompany.Text = __LangDict["txtCompany"] + ":";
            txtUse10KBased.Text = __LangDict["txtUse10KBased"];
            txtDate.Text = __LangDict["txtDate"];
            txtRefNo.Text = __LangDict["txtRefNo"];
            txtBorrower.Text = __LangDict["txtBorrower"];
            txtDueDate.Text = __LangDict["txtDueDate"];
            txtPassedDay.Text = __LangDict["txtPassedDay"];
            txtMarkerAmount.Text = __LangDict["txtAmount"];
            txtOutstanding.Text = __LangDict["txtOutstanding"];
            txtRemark.Text = __LangDict["txtRemark"];
            //txtUpdBy.Text = __LangDict["txtUpdBy"];
            txtAccount.Text = __LangDict["txtAccount"] + ":";
            lblCurrency.Text = __LangDict["txtCurrCode"];
        }

        private void groupFooter1_Format(object sender, EventArgs e) {
            //wAgentSum.Text = wAgentSum.Text + "總額:";
            wAgentSum.Text = wAgentSum.Text + __LangDict["txtTotAmount"] + ":";
        }
    }
}
