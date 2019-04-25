using System.Collections.Specialized;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 67.查詢-->轉碼查詢-->tab轉碼日/月/年數表
    ///  Export104RptBonusPointsLog
    /// </summary>
    public class ExRptROLLRPT : BaseExcelReport, IExcelReport {

        public ExRptROLLRPT(NameValueCollection valCollect) {
            __valCollect = valCollect;
        }

        public byte[] ExportExcelReport() {
            throw new System.NotImplementedException();
        }
    }
}