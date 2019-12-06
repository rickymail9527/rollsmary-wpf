using DataDynamics.ActiveReports.Document;
using RollsMary.Data.DataContext.ReportContext;
using System;
using System.Collections.Generic;

namespace RollsMary.Data.ReportTemplate.ActiveReport {
    /// <summary>
    /// Summary description for AtRptChipTran2.
    /// </summary>
    public partial class AtRptChipTran2_WithoutLineGrp : DataDynamics.ActiveReports.ActiveReport {
        private List<GetRptChipTranDtl_WithoutLineGrpResult> __SubDataList;
        private Dictionary<string, string> __langDict = new Dictionary<string, string>();
        public AtRptChipTran2_WithoutLineGrp() {
            //
            // Required for Windows Form Designer support
            //
            InitializeComponent();

            this.Document.Printer.PrinterName = "";
            this.PageSettings.Orientation = PageOrientation.Portrait;
            this.PageSettings.PaperKind = System.Drawing.Printing.PaperKind.A4;
            this.PageSettings.Margins = new Margins((float)0.05, (float)0.05, (float)0.05, (float)0.05);
        }

        public void SetParam(List<GetRptChipTranDtl_WithoutLineGrpResult> _SubDatalst, Dictionary<string, string> _langDict) {
            __SubDataList = _SubDatalst;
            __langDict = _langDict;
            //subReport1.Report = new AtRptChipTran2_Sub();
            //__SubDataList.ForEach(item =>
            //{
            //    //item.rChipBefore = item.rChipBefore / 10000;
            //    //item.wCashChip = item.wCashChip / 10000;
            //    //item.rSumChipTot = item.rSumChipTot / 10000;
            //});
        }

        private void pageHeader_Format(object sender, EventArgs e) {
            tbArea.Text = __langDict["txtLocation"] + ":";
            tbDate.Text = __langDict["txtDate"] + ":";
            tbType.Text = __langDict["txtType"] + ":";
            tbAgent.Text = __langDict["txtAgent"] + ":";
            tbPrintDate.Text = __langDict["txtPrintDate"] + ":";
            tbPrintedSite.Text = __langDict["txtPrintLocation"] + ":";
            tbPage.Text = __langDict["txtPage"] + ":";
            tbCurrCode.Text = __langDict["txtCurrCode"] + ":";

            hDate.Text = __langDict["txtDate"];
            hTime.Text = __langDict["txtTime"];
            hComp.Text = __langDict["txtCompany"];
            hDeposit.Text = __langDict["txtDeposit"];
            hWithdraw.Text = __langDict["txtWithdraw"];
            hBalance.Text = __langDict["txtBalance"];
            hCustomer.Text = __langDict["txtCustomer"];
            // hUpdBy.Text = __langDict["txtUpdBy"];
            //hRemark.Text = __langDict["txtRemark"]; -- R#42805 OP#15760, ´æ´a?”µ±íPDFÒÆ×ß‚äÔ]™Ú  (Branch: GZ-LittleTasks) 20180119
        }

        private void detail_Format(object sender, EventArgs e) {

            InitDetailFormat();
            //pDate.Text = this.Parameters[1].Value.ToString();
            //subReport1.Report = new AtRptChipTran2_Sub();
            //subReport1.Report.DataSource = __SubDataList.Where(x => x.wAgentCode == this.Fields["wAgentCode"].Value.ToString()).ToList();
        }

        private void pageFooter_Format(object sender, EventArgs e) {

        }

        private void groupFooter1_Format(object sender, EventArgs e) {
            //double _sumValue = 0;
            //List<spqGetRptChipTranDtlResult> _sumLst = __SubDataList.Where(w => w.wRptType == "D").ToList();
            //if (__SubDataList.Where(w => w.wRptType == "B").Count() > 0) {
            //    spqGetRptChipTranDtlResult _bRow = __SubDataList.Where(w => w.wRptType == "B").First();
            //    _sumValue += (_bRow != null) ? (double)_bRow.wBalAmt : 0;
            //}
            //foreach (spqGetRptChipTranDtlResult _r in _sumLst) {
            //    _sumValue += ((_r.wCSAmt == null) ? (double)0 : (double)_r.wCSAmt);
            //    _sumValue -= ((_r.wCRAmt == null) ? (double)0 : (double)_r.wCRAmt);
            //}

            //pSumValue.Text = _sumValue.ToString("0.0###") + Lang.global_txtTenk;
        }

    }
}
