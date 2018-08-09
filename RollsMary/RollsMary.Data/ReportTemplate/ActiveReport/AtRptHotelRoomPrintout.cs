using System.Collections.Generic;
using DataDynamics.ActiveReports.Document;
using RollsMary.Data.DataContext.ReportContext;

namespace RollsMary.Data.ReportTemplate.ActiveReport {
    /// <summary>
    /// Summary description for AtRptHotelRoomPrintout.
    /// </summary>
    public partial class AtRptHotelRoomPrintout : DataDynamics.ActiveReports.ActiveReport {
        //*wcf start
        private List<GetHotelRoomDetailsByRowIdResult> __SubDataList;

        public AtRptHotelRoomPrintout() {
            //
            // Required for Windows Form Designer support
            //
            InitializeComponent();
            this.Document.Printer.PrinterName = "";
            this.PageSettings.Orientation = PageOrientation.Portrait;
            this.PageSettings.PaperKind = System.Drawing.Printing.PaperKind.A4;
            this.PageSettings.Margins = new Margins(0, 0, 0, 0);
        }

        public void SetParam(List<GetHotelRoomDetailsByRowIdResult> _SubDatalst) {
            __SubDataList = _SubDatalst;
        }
         //*//* wcf end*/
    }
}
