using System.Collections.Specialized;

namespace RollsMary.Data.Infos.Report {
    /// <summary>
    /// 86.MthEndAdjustReportForIT
    /// </summary>

    public class ExRptMthEndAdjustReportForIT : BaseExcelReport, IExcelReport {

        public ExRptMthEndAdjustReportForIT(NameValueCollection valCollect) {
            __valCollect = valCollect;
        }

        public byte[] ExportExcelReport() {
            throw new System.NotImplementedException();
        }
    }
}