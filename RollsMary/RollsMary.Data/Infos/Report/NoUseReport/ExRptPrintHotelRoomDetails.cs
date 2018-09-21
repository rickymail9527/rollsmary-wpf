using System.Collections.Specialized;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 70. Hotel Room Printout
    ///  PrintHotelRoomDetails(pIsReturnStream);
    /// </summary>
    public class ExRptPrintHotelRoomDetails : BaseExcelReport, IExcelReport {

        public ExRptPrintHotelRoomDetails(NameValueCollection valCollect) {
            __valCollect = valCollect;
        }

        public byte[] ExportExcelReport() {
            throw new System.NotImplementedException();
        }
    }
}