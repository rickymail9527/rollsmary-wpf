using System;
using System.Collections.Generic;
using DataDynamics.ActiveReports.Document;
using RollsMary.Data.DataContext.ReportContext;

namespace RollsMary.Data.ReportTemplate.ActiveReport {
    /// <summary>
    /// Summary description for AtRptTopVIPRollTree.
    /// </summary>
    public partial class AtRptTopVIPRollTree : DataDynamics.ActiveReports.ActiveReport {
        private List<GetRptTopVIPRollTreeResult> __SubDataList;

        public AtRptTopVIPRollTree() {
            //
            // Required for Windows Form Designer support
            //
            InitializeComponent();
            this.Document.Printer.PrinterName = "";
            this.PageSettings.Orientation = PageOrientation.Landscape;
            this.PageSettings.PaperKind = System.Drawing.Printing.PaperKind.A4;
            this.PageSettings.Margins = new Margins((float)0.15, (float)0.05, (float)0.15, (float)0.15);
        }

        public void SetParam(List<GetRptTopVIPRollTreeResult> _SubDatalst)
        {
            __SubDataList = _SubDatalst;
        }

        private void detail_Format(object sender, EventArgs e) {
            
        }
    }
}
