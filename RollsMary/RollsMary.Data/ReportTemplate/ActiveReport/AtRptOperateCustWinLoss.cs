using System;
using System.Collections.Generic;
using DataDynamics.ActiveReports.Document;
using RollsMary.Share.Resources;
using RollsMary.Share;

namespace RollsMary.Data.ReportTemplate.ActiveReport {
    /// <summary>
    /// Summary description for AtRptOperateCustWinLoss.
    /// </summary>
    public partial class AtRptOperateCustWinLoss : DataDynamics.ActiveReports.ActiveReport {
        private List<DataContext.ReportContext.GetRptOperateWinLossCustResult> __SubDataList;
        private List<WS_OPDB.GetRptOperateWinLossCustResult> __info_SubDataList;
        private string _introducerInfo = "";

        public AtRptOperateCustWinLoss() {
            //
            // Required for Windows Form Designer support
            //
            InitializeComponent();
            this.Document.Printer.PrinterName = "";
            this.PageSettings.Orientation = PageOrientation.Portrait;
            this.PageSettings.PaperKind = System.Drawing.Printing.PaperKind.A4;
            this.PageSettings.Margins = new Margins((float)0.05, 0, (float)0.05, 0);
        }

        public void SetParam(List<WS_OPDB.GetRptOperateWinLossCustResult> _SubDatalst) {
            __info_SubDataList = _SubDatalst;
        }
        public void SetParam(List<DataContext.ReportContext.GetRptOperateWinLossCustResult> _SubDatalst) {
            __SubDataList = _SubDatalst;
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
            tbAgentCodeAndName.Text = String.Format("{0} ({1})", this.Fields["wIntroducerCode_Display"].Value.ToString(), this.Fields["wIntroducerCName"].Value.ToString());
            _introducerInfo = tbAgentCodeAndName.Text;
        }

        private void groupFooter2_Format(object sender, EventArgs e) {
            ftAgentCode.Text = _introducerInfo;
            //ftAgentCName.Text = this.Fields["wAgentCName"].Value.ToString() + Lang.txtSum;
            //switch (wTranTypeInSum.Text) {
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
        private int r_count;
        private void detail_Format(object sender, EventArgs e) {
            //if (r_count % 2 == 0) {
            //    this.detail.BackColor = System.Drawing.Color.Transparent;
            //}
            //else {
            //    this.detail.BackColor = System.Drawing.Color.LightGray;
            //}
            r_count++;
            wWinLossInd.Text = (Utils.StringToDecimal(this.Fields["wWinLoss"].Value) > 0) ? Lang.txtUp : Lang.txtDown;
            wWinLoss.Value = Math.Abs(Utils.StringToDecimal(this.Fields["wWinLoss"].Value));
            //            wRealWinLossInd.Text = ((decimal)this.Fields["wRealWinLossHKD"].Value > 0) ? Lang.txtUp : Lang.txtDown;
            wRealWinLossInd.Text = String.Empty;
            try {
                wEndDate.Text = DateTime.Parse(wEndDate.Text).ToString("yyyy-MM-dd");
            } catch { }
            try {
                wStartDateTime.Text = DateTime.Parse(wStartDateTime.Text).ToString("yy-MM-dd HH:mm");
            } catch { }
            //List<spqGetOperateWinLossReportResult> _lst = __SubDataList.Where(q =>
            //    (q.wTranType == "SR" || q.wTranType == "IR" || q.wTranType == "CIR") &&
            //    q.wAgentCodeIn == wAgentCodeIn.Text && q.wRefNo == wCustCName.Text).ToList();
            //if (_lst.Count() == 0) {
            //    subRpt.Visible = false;
            //    subRpt.Height = 0;
            //    detail.Height = (float)0.2;
            //}
            //else {
            //    subRpt.Visible = true;
            //    subRpt.Height = (float)0.19;
            //    detail.Height = (float)0.39;
            //    subRpt.Report = new AtRptOperateWinLoss_Return();
            //    subRpt.Report.DataSource = _lst;
            //    line7.Visible = false;
            //    line8.Visible = false;
            //    line9.Visible = false;
            //    line10.Visible = false;
            //}

        }

        private void reportFooter1_Format(object sender, EventArgs e) {
            //subReportSummary.Report = new AtRptOperateWinLoss_Summary();
            //var query = (from t in __SubDataList
            //             group t by new {t.wTranType, t.wTranGroup, t.wCurrCode }
            //                 into grp
            //                 select new
            //                 {
            //                     grp.Key.wTranType,
            //                     grp.Key.wTranGroup,
            //                     grp.Key.wCurrCode,
            //                     wTotalAmount = grp.Sum(t => t.wAmount),
            //                     wTotaldue = grp.Sum(t => t.wOutstanding),
            //                 }).OrderBy(q => q.wTranType).OrderBy(q => q.wCurrCode).ToList();
            //subReportSummary.Report.DataSource = query;
        }

        private void pageHeader_Format(object sender, EventArgs e) {

        }

        private void groupFooter1_Format(object sender, EventArgs e) {
            //lblTotal.Text = ftAgentCodeAndName.Text + Lang..wAmount + ":";
            lblTotal.Text = Lang.global_txtAll + Lang.txtSum + ":";
        }

        private void AtRptOperateWinLoss_ReportStart(object sender, EventArgs e) {

        }

        private void groupHeader1_Format(object sender, EventArgs e) {

        }
    }
}
