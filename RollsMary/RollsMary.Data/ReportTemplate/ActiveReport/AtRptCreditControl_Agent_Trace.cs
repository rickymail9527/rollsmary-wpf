using System;
using System.Collections.Generic;
using DataDynamics.ActiveReports.Document;

namespace RollsMary.Data.ReportTemplate.ActiveReport {
    /// <summary>
    /// Summary description for AtRptCounterBal.
    /// </summary>
    public partial class AtRptCreditControl_Agent_Trace : DataDynamics.ActiveReports.ActiveReport
    {
        private List<DataDynamics.ActiveReports.ActiveReport> subRptList;
        private List<object> dataSources;
        //private List<object> subRptList;
        public AtRptCreditControl_Agent_Trace(List<DataDynamics.ActiveReports.ActiveReport> subRptList, List<object> dataSources)
        {
            //
            // Required for Windows Form Designer support
            //
            InitializeComponent();
            this.Document.Printer.PrinterName = "";
            this.PageSettings.Orientation = PageOrientation.Portrait;
            this.PageSettings.PaperKind = System.Drawing.Printing.PaperKind.A4;
            float _left = float.Parse("0.2");
            float _top = float.Parse("0.1");
            float _right = float.Parse("0.2");
            float _bottom = float.Parse("0.2");
            this.PageSettings.Margins = new Margins(_left, _top, _right, _bottom);
            this.subRptList = subRptList;
            this.dataSources = dataSources;
        }
        private int index = 0;

        private void detail_Format(object sender, EventArgs e) {
            this.subReport.Report = subRptList[index];
            this.subReport.Report.DataSource = dataSources[index];
            index++;
        }

         //*//* wcf end*/
    }
}
