using System;

namespace CRM.Data.Infos.Report.ExcelReport {
    interface IExcelReport {
        Tuple<string, byte[]> Export();
    }
}
