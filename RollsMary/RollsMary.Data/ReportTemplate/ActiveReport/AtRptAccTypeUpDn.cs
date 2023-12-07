using DataDynamics.ActiveReports.Document;

namespace RollsMary.Data.ReportTemplate.ActiveReport {
    /// <summary>
    /// Summary description for AtRptAccTypeUpDn.
    /// </summary>
    public partial class AtRptAccTypeUpDn : DataDynamics.ActiveReports.ActiveReport
    {

        public AtRptAccTypeUpDn()
        {
            //
            // Required for Windows Form Designer support
            //
            InitializeComponent();

            this.Document.Printer.PrinterName = "";
            this.PageSettings.Orientation = PageOrientation.Portrait;
            this.PageSettings.PaperKind = System.Drawing.Printing.PaperKind.A4;
            //float _left = float.Parse("0.43");
            //float _top = float.Parse("0.43");
            //float _right = float.Parse("0.2");
            //float _bottom = float.Parse("0.43");
            //this.PageSettings.Margins = new Margins(_left, _top, _right, _bottom);
        }
    }
}
