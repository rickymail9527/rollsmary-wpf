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

        protected virtual byte[] ExportExcelStream(ExcelFile excel) {
            using (var ms = new MemoryStream()) {
                excel.SaveXlsx(ms);
                //ms.WriteTo(Response.OutputStream);
                return ms.ToArray();
            }
        }

        protected virtual byte[] ExportPdfStream(ExcelFile excel) {
            using (var ms = new MemoryStream()) {
                var ws = excel.Worksheets[0];

                ws.PrintOptions.FitToPage = true;
                ws.PrintOptions.LeftMargin = 0;
                ws.PrintOptions.TopMargin = 0;
                ws.PrintOptions.RightMargin = 0;
                ws.PrintOptions.BottomMargin = 0;
                ws.PrintOptions.HeaderMargin = 0;
                ws.PrintOptions.FooterMargin = 0;
                ws.PrintOptions.PaperType = PaperType.A4;
                ws.PrintOptions.Portrait = false;

                excel.Save(ms, new PdfSaveOptions { SelectionType = SelectionType.EntireFile });

                return ms.ToArray();
            }
        }
    }
}
