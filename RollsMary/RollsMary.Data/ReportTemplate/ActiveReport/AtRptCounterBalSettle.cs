using System;
using System.Collections.Generic;
using RollsMary.Data.DataContext.ReportContext;

namespace RollsMary.Data.ReportTemplate.ActiveReport {
    /// <summary>
    /// Summary description for AtRptCounterBalSettle.
    /// </summary>
    public partial class AtRptCounterBalSettle : DataDynamics.ActiveReports.ActiveReport
    {
        private List<GetRptCounterBalResult> __SubBalDataList;

        public AtRptCounterBalSettle()
        {
            //
            // Required for Windows Form Designer support
            //
            InitializeComponent();
            this.Document.Printer.PrinterName = "";
        }

        private void groupHeader1_Format(object sender, EventArgs e)
        {
            if (this.PageNumber > 1)
            {
                this.groupHeader1.Visible = false;
                return;
            }
            subReport1.Report = new AtRptCounterBalSettle_Sub();
            if (__SubBalDataList != null) {
                subReport1.Report.DataSource = __SubBalDataList;
            }
        }

        private void pageHeader_Format(object sender, EventArgs e)
        {

        }

        public void SetParam(List<GetRptCounterBalResult> _SubDatalst)
        {
            __SubBalDataList = _SubDatalst;
        }
    }
}
