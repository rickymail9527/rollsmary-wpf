namespace RollsMary.Data.ReportTemplate.ActiveReport {
    /// <summary>
    /// Summary description for AtRptMarker_Return.
    /// </summary>
    public partial class AtRptSpecialMarker_Summary : DataDynamics.ActiveReports.ActiveReport
    {

        public AtRptSpecialMarker_Summary()
        {
            //
            // Required for Windows Form Designer support
            //
            InitializeComponent();
            this.Document.Printer.PrinterName = "";
        }
    }
}
