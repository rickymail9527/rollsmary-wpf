using System;
using System.Linq;
using System.Drawing;
using System.Collections;
using System.Collections.Generic;
using System.ComponentModel;
using DataDynamics.ActiveReports;
using DataDynamics.ActiveReports.Document;
using RollsMary.Data.DataContext.ReportContext;

namespace RollsMary.Data.ReportTemplate.ActiveReport
{
    /// <summary>
    /// Summary description for AtRptExpenseBF_Sum.
    /// </summary>
    public partial class AtRptSalaryStatement_BFExpDtl : DataDynamics.ActiveReports.ActiveReport {
        //private List<GetExpenseBF_SumResult> __SubDataList;
        //private List<GetRptLangResult> __LangLst;
        private Dictionary<string, string> __LangDict;
        private string __LangCode = "HKG";
        public AtRptSalaryStatement_BFExpDtl() {
            //
            // Required for Windows Form Designer support
            //
            InitializeComponent();
            this.Document.Printer.PrinterName = "";
            //this.PageSettings.Orientation = PageOrientation.Portrait;
            this.PageSettings.PaperKind = System.Drawing.Printing.PaperKind.A4;
            this.PageSettings.Margins = new Margins((float)0.05, 0, (float)0.05, 0);
        }
        public void SetParam(Dictionary<string, string> _LangDict, string _LangCode) {
            // __LangLst = _LangLst;
            __LangDict = _LangDict;
            __LangCode = _LangCode;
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
            //switch (wTranTypeInSum.Text)
            //{
            //    case "SO":
            //        wTranTypeInSum.Text = "股本總額:";
            //        break;
            //    case "IO":
            //        wTranTypeInSum.Text = "IOU總額:";
            //        break;
            //    default:
            //        wTranTypeInSum.Text = "公司U總額:";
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

            //List<spqGetExpenseBF_SumResult> _lst = __SubDataList.ToList();
            //if (_lst.Count() == 0)
            //{
            //    subRpt.Visible = false;
            //    subRpt.Height = 0;
            //    detail.Height = (float)0.2;
            //}
            //else
            //{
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
            //subReportSummary.Report = new AtRptMarker_Summary();
            //var query = (from t in __SubDataList
            //             group t by new {t.wTranType, t.wTranGroup, t.wCurrCode }
            //                 into grp
            //                 select new
            //                 {
            //                     grp.Key.wTranType,
            //                     grp.Key.wTranGroup,
            //                     grp.Key.wCurrCode,
            //                     wTotalAmount = grp.Sum(t => t.wAmount),
            //                     wTotalOutstanding = grp.Sum(t => t.wOutstanding),
            //                 }).OrderBy(q => q.wTranType).OrderBy(q => q.wCurrCode).ToList();
            //subReportSummary.Report.DataSource = query;
            //tbTotBalAmt.Text = GetRptTranslatedCode(__LangCode, "txtTotBalAmt", tbTotBalAmt.Text, "rExpenseBFDownLineSum") + ":";
            tbTotBalAmt.Text = __LangDict["txtTotBalAmt"] + ":";
        }
        private void groupFooter1_Format(object sender, EventArgs e) {
            // wAgentSum.Text = wAgentSum.Text + "總額:";
        }
        private void pageHeader_Format(object sender, EventArgs e) {
            /*
            lblTitle.Text = GetRptTranslatedCode(__LangCode, "txtTitle", lblTitle.Text, "rExpenseBFDownLineSum");
            lblWarning.Text = GetRptTranslatedCode(__LangCode, "txtWarning", lblWarning.Text, "rExpenseBFDownLineSum");
            lblUplvlAgentCode.Text = GetRptTranslatedCode(__LangCode, "txtUpLvlAgentCode", lblUplvlAgentCode.Text, "rExpenseBFDownLineSum") + ":";
            lblUplvlAgentCName.Text = GetRptTranslatedCode(__LangCode, "txtUpLvlAgentCName", lblUplvlAgentCName.Text, "rExpenseBFDownLineSum") + ":";
            lblYearMth.Text = GetRptTranslatedCode(__LangCode, "txtYearMth", lblYearMth.Text, "rExpenseBFDownLineSum") + ":";
            lblPrtDate.Text = GetRptTranslatedCode(__LangCode, "txtPrintDate", lblPrtDate.Text) + ":";
            lblPrintedSite.Text = GetRptTranslatedCode(__LangCode, "txtPrintLocation", lblPrintedSite.Text) + ":";
            lblPage.Text = GetRptTranslatedCode(__LangCode, "txtPageNo", lblPage.Text) + ":";
            lblAgentCode.Text = GetRptTranslatedCode(__LangCode, "txtAgentCode", lblAgentCode.Text, "rExpenseBFDownLineSum");
            lblAgentName.Text = GetRptTranslatedCode(__LangCode, "txtAgentName", lblAgentName.Text, "rExpenseBFDownLineSum");
            lblCurrCode.Text = GetRptTranslatedCode(__LangCode, "txtCurrCode", lblCurrCode.Text, "rExpenseBFDownLineSum");
            lblInAmt.Text = GetRptTranslatedCode(__LangCode, "txtInAmt", lblInAmt.Text, "rExpenseBFDownLineSum");
            lblTotSetAmt.Text = GetRptTranslatedCode(__LangCode, "txtTotSetAmt", lblTotSetAmt.Text, "rExpenseBFDownLineSum");
            lblCurBalAmt.Text = GetRptTranslatedCode(__LangCode, "txtCurBalAmt", lblCurBalAmt.Text, "rExpenseBFDownLineSum");
            lblBalAmt.Text = GetRptTranslatedCode(__LangCode, "txtBalAmt", lblBalAmt.Text, "rExpenseBFDownLineSum");
            lblExpYearMth.Text = GetRptTranslatedCode(__LangCode, "txtExpYearMth", lblExpYearMth.Text, "rExpenseBFDownLineSum");
            */
            lblTitle.Text = __LangDict["txtTitle"];
            lblWarning.Text = __LangDict["txtWarning"];
            lblYearMth.Text = __LangDict["txtYearMth"] + ":";
            lblPrtDate.Text = __LangDict["txtPrtDate"] + ":";
            lblPrintedSite.Text = __LangDict["txtPrintedSite"] + ":";
            lblPage.Text = __LangDict["txtPage"] + ":";
            lblAgentCode.Text = __LangDict["txtAgentCode"];
            lblAgentName.Text = __LangDict["txtAgentName"];
            lblCurrCode.Text = __LangDict["txtCurrCode"];
            lblInAmt.Text = __LangDict["txtInAmt"];
            lblTotSetAmt.Text = __LangDict["txtTotSetAmt"];
            lblCurBalAmt.Text = __LangDict["txtCurBalAmt"];
            lblBalAmt.Text = __LangDict["txtBalAmt"];
            lblExpYearMth.Text = __LangDict["txtExpYearMth"];
        }

        /*
        private string GetRptTranslatedCode(string pLang, string pFieldName, string pDefaultValue, string pType = "GLOBAL") {
            string _rtn = string.Empty;
            _rtn = pDefaultValue;
            if (__LangLst.Count() > 0) {
                if (__LangLst.Where(q => pLang == q.wLang && pFieldName == q.wFieldName && pType == q.wType).Any()) {
                    _rtn = __LangLst.Where(q => pLang == q.wLang && pFieldName == q.wFieldName && pType == q.wType).FirstOrDefault().wValue;
                } else if (__LangLst.Where(q => pLang == q.wLang && pFieldName == q.wFieldName && q.wType == "GLOBAL").Any()) {
                    _rtn = __LangLst.Where(q => pLang == q.wLang && pFieldName == q.wFieldName && q.wType == "GLOBAL").FirstOrDefault().wValue;
                }
            }
            // prevent : char in the db, add in coding
            if (!string.IsNullOrEmpty(_rtn)) {
                _rtn = _rtn.TrimEnd(':', ' ', '：');
            }
            return _rtn;
        }
        */
    }
}
