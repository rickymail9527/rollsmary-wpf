using GemBox.Spreadsheet;
using System;
using System.Collections.Specialized;
using System.IO;

namespace CRM.Data.Infos.Report.ExcelReport {
    public abstract class ExcelReport {
        protected NameValueCollection ValueCollection { get; private set; }
        protected string currDirectory { get; private set; }

        public ExcelReport(NameValueCollection valueCollection) {
            //SpreadsheetInfo.SetLicense("E3JO-RSCT-88B0-LGZ6");3.7
            SpreadsheetInfo.SetLicense("E43Z-JVGL-CTRJ-1YHT"); //4.2


            this.ValueCollection = valueCollection;
            this.currDirectory = AppDomain.CurrentDomain.BaseDirectory;
        }

        #region ExportExcel

        protected byte[] ExportExcelStream(ExcelFile excel) {
            using (var ms = new MemoryStream()) {
                excel.SaveXlsx(ms);
                //ms.WriteTo(Response.OutputStream);
                return ms.ToArray();
            }
        }

        #endregion
    }
}
