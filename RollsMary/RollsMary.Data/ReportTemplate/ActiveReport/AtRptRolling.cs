namespace RollsMary.Data.ReportTemplate.ActiveReport {
    /// <summary>
    /// Summary description for AtRptRolling.
    /// </summary>
    public partial class AtRptRolling : DataDynamics.ActiveReports.ActiveReport
    {

        public AtRptRolling()
        {
            //
            // Required for Windows Form Designer support
            //
            InitializeComponent();
            this.Document.Printer.PrinterName = "";
            this.PageSettings.PaperKind = System.Drawing.Printing.PaperKind.A4;
        }
    }
}
