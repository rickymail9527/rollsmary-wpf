using System;

namespace RollsMary.Data.ReportTemplate.ActiveReport {
    /// <summary>
    /// Summary description for AtRptHotelRoomReserved.
    /// </summary>
    public partial class AtRptHotelRoomReserved : DataDynamics.ActiveReports.ActiveReport
    {

        public AtRptHotelRoomReserved()
        {
            //
            // Required for Windows Form Designer support
            //
            InitializeComponent();
            this.Document.Printer.PrinterName = "";
        }

        private int __RowCount = 1;
        private void detail_Format(object sender, EventArgs e)
        {
            tbRowId.Text = __RowCount.ToString();
            __RowCount++;
        }
    }
}
