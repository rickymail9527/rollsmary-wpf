using DataDynamics.ActiveReports.Document;

namespace RollsMary.Data.ReportTemplate.ActiveReport {
    /// <summary>
    /// Summary description for AtRptDepositCond.
    /// </summary>
    public partial class AtRptDepositCond : DataDynamics.ActiveReports.ActiveReport
    {

        public AtRptDepositCond()
        {
            //
            // Required for Windows Form Designer support
            //
            InitializeComponent();
            this.Document.Printer.PrinterName = "";
            this.PageSettings.Orientation = PageOrientation.Landscape;
            this.PageSettings.PaperKind = System.Drawing.Printing.PaperKind.A4;
            float _left = float.Parse("0.43");
            float _top = float.Parse("0.43");
            float _right = float.Parse("0.2");
            float _bottom = float.Parse("0.43");
            this.PageSettings.Margins = new Margins(_left, _top, _right, _bottom);
        }
    }
}
