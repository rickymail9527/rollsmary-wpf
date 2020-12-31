using System.Collections.Specialized;

namespace RollsMary.Data.Infos.Report {
    /// <summary>
    /// 88.ExportRptMthEndAdjustReportForMembership();
    ///
    /// </summary>

    public class ExRptMthEndAdjustReportForMembership : BaseExcelReport, IExcelReport {

        public ExRptMthEndAdjustReportForMembership(NameValueCollection valCollect) {
            __valCollect = valCollect;
        }

        public byte[] ExportExcelReport() {
            throw new System.NotImplementedException();
        }
    }
}