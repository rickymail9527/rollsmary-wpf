using System;
using DataDynamics.ActiveReports.Document;

namespace RollsMary.Data.ReportTemplate.ActiveReport {
    /// <summary>
    /// Summary description for AtRptRolling1.
    /// </summary>
    public partial class AtRptRolling1 : DataDynamics.ActiveReports.ActiveReport
    {

        public AtRptRolling1()
        {
            //
            // Required for Windows Form Designer support
            //
            InitializeComponent();

            this.Document.Printer.PrinterName = "";
            this.PageSettings.Orientation = PageOrientation.Landscape;
            this.PageSettings.PaperKind = System.Drawing.Printing.PaperKind.A4;
            float _left = float.Parse("0.1");
            float _top = float.Parse("0.1");
            float _right = float.Parse("0.2");
            float _bottom = float.Parse("0.2");
            this.PageSettings.Margins = new Margins(_left, _top, _right, _bottom);
        }

        private void detail_Format(object sender, EventArgs e)
        {
           // wTotRollAmt.Text  = ()wTotRollAmt.Text
        }
    }
}
