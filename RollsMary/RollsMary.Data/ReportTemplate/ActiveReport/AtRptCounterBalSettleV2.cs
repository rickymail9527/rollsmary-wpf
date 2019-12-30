using System;
using System.Collections.Generic;
using RollsMary.Data.DataContext.ReportContext;

namespace RollsMary.Data.ReportTemplate.ActiveReport {
    /// <summary>
    /// Summary description for AtRptCounterBalSettleV2.
    /// </summary>
    public partial class AtRptCounterBalSettleV2 : DataDynamics.ActiveReports.ActiveReport
    {
        private List<GetRptCounterBalV2Result> __SubBalDataList;
        private string __showType="";
        public AtRptCounterBalSettleV2()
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
            subReport1.Report = new AtRptCounterBalSettleV2_Sub();
            if (__SubBalDataList != null) {
                subReport1.Report.DataSource = __SubBalDataList;
                subReport1.Report.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pShowType", Value = __showType, PromptUser = false });
            }
        }

        private void pageHeader_Format(object sender, EventArgs e)
        {

        }

        public void SetParam(List<GetRptCounterBalV2Result> _SubDatalst, string pShowType)
        {
            __SubBalDataList = _SubDatalst;
            __showType = pShowType;
        }
    }
}
