
using System.Collections.Specialized;

namespace RollsMary.Data.Infos.Report.OtherReport {


    public class RptMDWinLossV3 : BaseActiveReport, IActiveReport {


        private string P_InputStream;

        public RptMDWinLossV3(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();

        }

        public byte[] ExportPDFReport() {
            bool export = true;

            P_InputStream = __currDirectory;

            return new ExRptMDWinLossV3(__valCollect, "PDF").ExportExcelReport();
        }





    }

    //public class PDFField {
    //    public string Key { get; set; }
    //    public string Value { get; set; }
    //    public string Type { get; set; }
    //    public List<Option> SelectOptions { get; set; }
    //}
}
