namespace RollsMary.Data.ReportTemplate.ActiveReport {
    /// <summary>
    /// Summary description for AtRptMarker_Return.
    /// </summary>
    public partial class AtRptMarker_Return : DataDynamics.ActiveReports.ActiveReport
    {

        public AtRptMarker_Return()
        {
            //
            // Required for Windows Form Designer support
            //
            InitializeComponent();
            this.Document.Printer.PrinterName = "";
        }
    }
}
