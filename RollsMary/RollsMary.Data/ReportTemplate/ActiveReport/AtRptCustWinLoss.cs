using System;
using System.Collections.Generic;
using DataDynamics.ActiveReports.Document;
using RollsMary.Data.DataContext.ReportContext;

namespace RollsMary.Data.ReportTemplate.ActiveReport {
    /// <summary>
    /// Summary description for AtRptEntranceCounter.
    /// </summary>
    public partial class AtRptCustWinLoss : DataDynamics.ActiveReports.ActiveReport {
        //*wcf start
        List<GetRptAgWLByGreatThanAmtResult> rollRatioEnqList = new List<GetRptAgWLByGreatThanAmtResult>();
        public AtRptCustWinLoss() {
            //
            // Required for Windows Form Designer support
            //
            InitializeComponent();
            this.Document.Printer.PrinterName = "";
            this.PageSettings.Orientation = PageOrientation.Landscape;
            this.PageSettings.PaperKind = System.Drawing.Printing.PaperKind.A4;
            this.PageSettings.Margins = new Margins((float)0.15, (float)0.05, (float)0.15, (float)0.15);
        }

        public void SetParam(List<GetRptAgWLByGreatThanAmtResult> pList)
        {
            rollRatioEnqList = pList;
        }        

        private void pageFooter_Format(object sender, EventArgs e) {
            //double _total = 0;
            //foreach (spqGetAgWLByGreatThanAmtResult _r in rollRatioEnqList) {
            //    _total += (_r.rWin == null) ? 0 : (double)_r.rWin;
            //    _total += (_r.rLoss == null) ? 0 : (double)_r.rLoss;
            //}

            //wSumrWinrLoss.Text = _total.ToString("#,###.####") + Lang.global_txtTenk;
        }
         //*//* wcf end*/
    }
}
