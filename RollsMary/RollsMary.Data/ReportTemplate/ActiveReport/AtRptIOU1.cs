using System;
using System.Collections.Generic;
using System.Linq;
using DataDynamics.ActiveReports.Document;
using RollsMary.Data.DataContext.ReportContext;

namespace RollsMary.Data.ReportTemplate.ActiveReport {
    /// <summary>
    /// Summary description for AtRptIOU1.
    /// </summary>
    public partial class AtRptIOU1 : DataDynamics.ActiveReports.ActiveReport
    {

        private List<GetRptIOUTranResult> __SubDataList;

        public AtRptIOU1()
        {
            //
            // Required for Windows Form Designer support
            //
            InitializeComponent();
            this.Document.Printer.PrinterName = "";
            this.PageSettings.Orientation = PageOrientation.Portrait;
            this.PageSettings.PaperKind = System.Drawing.Printing.PaperKind.A4;
            float _left = float.Parse("0.43");
            float _top = float.Parse("0.43");
            float _right = float.Parse("0.2");
            float _bottom = float.Parse("0.43");
            this.PageSettings.Margins = new Margins(_left, _top, _right, _bottom);
        }
        public void SetParam(List<GetRptIOUTranResult> _SubDatalst)
        {
            __SubDataList = _SubDatalst;
            subReport1.Report = new AtRptIOU1_Sub();
            __SubDataList.ForEach(item =>
            {
                item.rBefAmt = item.rBefAmt / 10000;
                item.rCrdAmt = item.rCrdAmt / 10000;
                item.rDebAmt = item.rDebAmt / 10000;
                item.rAmount = item.rAmount / 10000;
                item.rAftAmt = item.rAftAmt / 10000;
            });
        }

        private void detail_Format(object sender, EventArgs e)
        {
            subReport1.Report = new AtRptIOU1_Sub();
            subReport1.Report.DataSource = __SubDataList.Where(x => x.rAgentCode == this.Fields["rAgentCode"].Value.ToString()).OrderBy(c=>c.rDate).ToList();
        }
    }
}
