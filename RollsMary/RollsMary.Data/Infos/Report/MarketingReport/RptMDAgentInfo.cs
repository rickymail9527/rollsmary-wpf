using System.Collections.Specialized;

namespace RollsMary.Data.Infos.Report {


    public class RptMDAgentInfo : BaseActiveReport, IActiveReport {


        private string P_InputStream;

        public RptMDAgentInfo(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();

        }

        public byte[] ExportPDFReport() {
            bool export = true;

            P_InputStream = __currDirectory;


            return new ExRptMDAgentInfo(__valCollect).ExportExcelReport();
        }





    }

    //public class PDFField {
    //    public string Key { get; set; }
    //    public string Value { get; set; }
    //    public string Type { get; set; }
    //    public List<Option> SelectOptions { get; set; }
    //}
}
