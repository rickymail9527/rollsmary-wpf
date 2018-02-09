using System;
using System.Collections.Generic;
using DataDynamics.ActiveReports.Document;
using RollsMary.Data.DataContext.ReportContext;

namespace RollsMary.Data.ReportTemplate.ActiveReport {
    /// <summary>
    /// Summary description for AtRptChipTran3.
    /// </summary>
    public partial class AtRptChipTran3 : DataDynamics.ActiveReports.ActiveReport {
        private List<GetRptChipTranSumResult> __SubDataList;
        public AtRptChipTran3() {
            //
            // Required for Windows Form Designer support
            //
            InitializeComponent();
            this.Document.Printer.PrinterName = "";
            this.PageSettings.Orientation = PageOrientation.Portrait;
            this.PageSettings.PaperKind = System.Drawing.Printing.PaperKind.A4;
            float _left = float.Parse("0.4");
            float _top = float.Parse("0.43");
            float _right = float.Parse("0.2");
            float _bottom = float.Parse("0.43");
            this.PageSettings.Margins = new Margins(_left, _top, _right, _bottom);
        }

        public void SetParam(List<GetRptChipTranSumResult> _SubDatalst)
        {
            __SubDataList = _SubDatalst;            
        }

        private void detail_Format(object sender, EventArgs e) {

        }

        private void pageFooter_Format(object sender, EventArgs e) {
            //double _sumValue = 0;
            //List<spqGetRptChipTranSumResult> _sumLst = __SubDataList.ToList();

            //foreach (spqGetRptChipTranSumResult _r in _sumLst) {
            //    _sumValue += ((_r.wTranAmt == null) ? (double)0 : (double)_r.wTranAmt);
            //}

            //pSumValue.Text = _sumValue.ToString("0.0000");
        }
    }
}
