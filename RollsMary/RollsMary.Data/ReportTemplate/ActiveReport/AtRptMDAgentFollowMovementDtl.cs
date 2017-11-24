using System;
using System.Collections.Generic;
using DataDynamics.ActiveReports.Document;
using RollsMary.Data.DataContext.ReportContext;

namespace RollsMary.Data.ReportTemplate.ActiveReport {
    /// <summary>
    /// Summary description for AtRptMDAgentFollow.
    /// </summary>
    public partial class AtRptMDAgentFollowMovementDtl : DataDynamics.ActiveReports.ActiveReport {
        private List<GetRptChipTranDtlResult> __SubDataList;
        private Dictionary<string, string> __langDict = new Dictionary<string, string>();
        public AtRptMDAgentFollowMovementDtl() {
            //
            // Required for Windows Form Designer support
            //
            InitializeComponent();

            this.Document.Printer.PrinterName = "";
            this.PageSettings.Orientation = PageOrientation.Portrait;
            this.PageSettings.PaperKind = System.Drawing.Printing.PaperKind.A4;
            this.PageSettings.Margins = new Margins((float)0.05, (float)0.05, (float)0.05, (float)0.05);
        }

        public void SetParam(List<GetRptChipTranDtlResult> _SubDatalst, Dictionary<string, string> _langDict)
        {
            __SubDataList = _SubDatalst;
            __langDict = _langDict;
        }

        private void pageHeader_Format(object sender, EventArgs e) {
        }

        private void detail_Format(object sender, EventArgs e) {
        }

        private void pageFooter_Format(object sender, EventArgs e) {

        }

        private void groupFooter1_Format(object sender, EventArgs e) {
        }

    }
}
