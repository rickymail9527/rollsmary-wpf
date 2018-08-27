using GemBox.Spreadsheet;
using System;
using System.Collections.Specialized;
using System.Globalization;
using System.IO;
using System.Reflection;

namespace RollsMary.Data.Infos.Report {
    public class BirthdayReport : BaseExcelReport, IExcelReport {
        public BirthdayReport(NameValueCollection valeCollection) {
            __valCollect = valeCollection;
        }

        public byte[] ExportExcelReport() {
            var @params = __valCollect;
            var pRptName = @params["pRptName"];
            var pYear = int.Parse(@params["pYear"]);
            var pMonth = int.Parse(@params["pMonth"]);
            var pLangCd = @params["pLangCd"];

            return this.ExportExcelReport(pRptName, new DateTime(pYear, pMonth, 1), pLangCd);
        }

        private byte[] ExportExcelReport(string pRptName, DateTime pBirthdayMonth, string pLangCd) {
            var _xlsx = "RptBirthday.xlsx";
            var _path = Path.Combine(__currDirectory + "ExcelTemplate", _xlsx);

            if (!File.Exists(_path))
                throw new FileNotFoundException($"The template file {_xlsx} doesn't find.");

            var _rpt = this.GetType().GetMethod($"Export{pRptName}", BindingFlags.Instance | BindingFlags.NonPublic);

            return _rpt == null ? null : (byte[])_rpt.Invoke(this, new object[] { _path, pBirthdayMonth, pLangCd });
        }

        private byte[] ExportBirthdayPersonRpt(string pTemplatePath, DateTime pBirthdayMonth, string pLangCd) {
            using (var _tempMS = new MemoryStream(File.ReadAllBytes(pTemplatePath))) {
                var _tempExcel = ExcelFile.Load(_tempMS, LoadOptions.XlsxDefault);

                var _excel = new ExcelFile();
                var _ws = _excel.Worksheets.AddCopy(_tempExcel.Worksheets[0].Name, _tempExcel.Worksheets[0]);

                _ws.Rows[0].Cells["C"].ReplaceText("[PrintDateTime]", DateTime.Now.ToString("yyyy-MM-dd HH:mm"));
                _ws.Rows[1].Cells["B"].ReplaceText("[BirthdayMonth]", $"{pBirthdayMonth.Month}");

                using (var _ms = new MemoryStream()) {
                    _excel.Save(_ms, SaveOptions.XlsxDefault);

                    return _ms.ToArray();
                }
            }
        }

        private byte[] ExportBirthdayApprovalForMFMRpt(string pTemplatePath, DateTime pBirthdayMonth, string pLangCd) {
            using (var _tempMS = new MemoryStream(File.ReadAllBytes(pTemplatePath))) {
                var _tempExcel = ExcelFile.Load(_tempMS, LoadOptions.XlsxDefault);

                var _excel = new ExcelFile();
                var _ws = _excel.Worksheets.AddCopy(_tempExcel.Worksheets[1].Name, _tempExcel.Worksheets[1]);
                var _now = DateTime.Now;

                _ws.Rows[2].Cells["A"].ReplaceText("[Year]", $"{_now.Year}");
                _ws.Rows[2].Cells["A"].ReplaceText("[Month]", $"{_now.Month}");
                _ws.Rows[2].Cells["A"].ReplaceText("[Day]", $"{_now.Day}");
                _ws.Rows[2].Cells["A"].ReplaceText("[BirthdayYear]", $"{pBirthdayMonth.Year}");
                _ws.Rows[2].Cells["A"].ReplaceText("[BirthdayMonth]", $"{pBirthdayMonth.Month}");

                _ws.Rows[4].Cells["H"].ReplaceText("[RollingMonth]", $"{pBirthdayMonth.AddMonths(-4).ToString("MMM yy", CultureInfo.CreateSpecificCulture("en-GB"))} - {pBirthdayMonth.AddMonths(-2).ToString("MMM yy", CultureInfo.CreateSpecificCulture("en-GB"))}");
                _ws.Rows[23].Cells["H"].ReplaceText("[RollingMonth]", $"{pBirthdayMonth.AddMonths(-4).ToString("MMM yy", CultureInfo.CreateSpecificCulture("en-GB"))} - {pBirthdayMonth.AddMonths(-2).ToString("MMM yy", CultureInfo.CreateSpecificCulture("en-GB"))}");

                using (var _ms = new MemoryStream()) {
                    _excel.Save(_ms, SaveOptions.XlsxDefault);

                    return _ms.ToArray();
                }
            }
        }

        private byte[] ExportBirthdayRefundForMFMRpt(string pTemplatePath, DateTime pBirthdayMonth, string pLangCd) {
            using (var _tempMS = new MemoryStream(File.ReadAllBytes(pTemplatePath))) {
                var _tempExcel = ExcelFile.Load(_tempMS, LoadOptions.XlsxDefault);

                var _excel = new ExcelFile();
                var _ws = _excel.Worksheets.AddCopy(_tempExcel.Worksheets[2].Name, _tempExcel.Worksheets[2]);
                var _now = DateTime.Now;

                _ws.Rows[2].Cells["A"].ReplaceText("[Year]", $"{_now.Year}");
                _ws.Rows[2].Cells["A"].ReplaceText("[Month]", $"{_now.Month}");
                _ws.Rows[2].Cells["A"].ReplaceText("[Day]", $"{_now.Day}");
                _ws.Rows[2].Cells["A"].ReplaceText("[BirthdayYear]", $"{pBirthdayMonth.Year}");
                _ws.Rows[2].Cells["A"].ReplaceText("[BirthdayMonth]", $"{pBirthdayMonth.Month}");

                _ws.Rows[3].Cells["H"].ReplaceText("[RollingMonth]", $"{pBirthdayMonth.AddMonths(-4).ToString("MMM yy", CultureInfo.CreateSpecificCulture("en-GB"))} - {pBirthdayMonth.AddMonths(-2).ToString("MMM yy", CultureInfo.CreateSpecificCulture("en-GB"))}");

                _ws.Rows[43].Cells["A"].ReplaceText("[Month]", $"{_now.Month}");
                _ws.Rows[43].Cells["A"].ReplaceText("[Day]", $"{_now.Day}");

                using (var _ms = new MemoryStream()) {
                    _excel.Save(_ms, SaveOptions.XlsxDefault);

                    return _ms.ToArray();
                }
            }
        }

        private byte[] ExportBirthdayApprovalForMNLRpt(string pTemplatePath, DateTime pBirthdayMonth, string pLangCd) {
            using (var _tempMS = new MemoryStream(File.ReadAllBytes(pTemplatePath))) {
                var _tempExcel = ExcelFile.Load(_tempMS, LoadOptions.XlsxDefault);

                var _excel = new ExcelFile();
                var _ws = _excel.Worksheets.AddCopy(_tempExcel.Worksheets[3].Name, _tempExcel.Worksheets[3]);
                var _now = DateTime.Now;

                _ws.Rows[2].Cells["A"].ReplaceText("[Year]", $"{_now.Year}");
                _ws.Rows[2].Cells["A"].ReplaceText("[Month]", $"{_now.Month}");
                _ws.Rows[2].Cells["A"].ReplaceText("[Day]", $"{_now.Day}");
                _ws.Rows[2].Cells["A"].ReplaceText("[BirthdayYear]", $"{pBirthdayMonth.Year}");
                _ws.Rows[2].Cells["A"].ReplaceText("[BirthdayMonth]", $"{pBirthdayMonth.Month}");

                _ws.Rows[4].Cells["H"].ReplaceText("[RollingMonth]", $"{pBirthdayMonth.AddMonths(-4).ToString("MMM yy", CultureInfo.CreateSpecificCulture("en-GB"))} - {pBirthdayMonth.AddMonths(-2).ToString("MMM yy", CultureInfo.CreateSpecificCulture("en-GB"))}");

                using (var _ms = new MemoryStream()) {
                    _excel.Save(_ms, SaveOptions.XlsxDefault);

                    return _ms.ToArray();
                }
            }
        }

        private byte[] ExportBirthdayRefundForMNLRpt(string pTemplatePath, DateTime pBirthdayMonth, string pLangCd) {
            using (var _tempMS = new MemoryStream(File.ReadAllBytes(pTemplatePath))) {
                var _tempExcel = ExcelFile.Load(_tempMS, LoadOptions.XlsxDefault);

                var _excel = new ExcelFile();
                var _ws = _excel.Worksheets.AddCopy(_tempExcel.Worksheets[4].Name, _tempExcel.Worksheets[4]);
                var _now = DateTime.Now;

                _ws.Rows[2].Cells["A"].ReplaceText("[Year]", $"{_now.Year}");
                _ws.Rows[2].Cells["A"].ReplaceText("[Month]", $"{_now.Month}");
                _ws.Rows[2].Cells["A"].ReplaceText("[Day]", $"{_now.Day}");
                _ws.Rows[2].Cells["A"].ReplaceText("[BirthdayYear]", $"{pBirthdayMonth.Year}");
                _ws.Rows[2].Cells["A"].ReplaceText("[BirthdayMonth]", $"{pBirthdayMonth.Month}");

                _ws.Rows[3].Cells["H"].ReplaceText("[RollingMonth]", $"{pBirthdayMonth.AddMonths(-4).ToString("MMM yy", CultureInfo.CreateSpecificCulture("en-GB"))} - {pBirthdayMonth.AddMonths(-2).ToString("MMM yy", CultureInfo.CreateSpecificCulture("en-GB"))}");

                _ws.Rows[9].Cells["A"].ReplaceText("[Month]", $"{_now.Month}");
                _ws.Rows[9].Cells["A"].ReplaceText("[Day]", $"{_now.Day}");

                using (var _ms = new MemoryStream()) {
                    _excel.Save(_ms, SaveOptions.XlsxDefault);

                    return _ms.ToArray();
                }
            }
        }

        private byte[] ExportBirthdayApprovalForMDRpt(string pTemplatePath, DateTime pBirthdayMonth, string pLangCd) {
            using (var _tempMS = new MemoryStream(File.ReadAllBytes(pTemplatePath))) {
                var _tempExcel = ExcelFile.Load(_tempMS, LoadOptions.XlsxDefault);

                var _excel = new ExcelFile();
                var _ws = _excel.Worksheets.AddCopy(_tempExcel.Worksheets[5].Name, _tempExcel.Worksheets[5]);
                var _now = DateTime.Now;

                _ws.Rows[2].Cells["A"].ReplaceText("[Year]", $"{_now.Year}");
                _ws.Rows[2].Cells["A"].ReplaceText("[Month]", $"{_now.Month}");
                _ws.Rows[2].Cells["A"].ReplaceText("[Day]", $"{_now.Day}");
                _ws.Rows[2].Cells["A"].ReplaceText("[BirthdayYear]", $"{pBirthdayMonth.Year}");
                _ws.Rows[2].Cells["A"].ReplaceText("[BirthdayMonth]", $"{pBirthdayMonth.Month}");
                _ws.Rows[5].Cells["H"].ReplaceText("[RollingMonth]", $"{pBirthdayMonth.AddMonths(-4).ToString("MMM yy", CultureInfo.CreateSpecificCulture("en-GB"))} - {pBirthdayMonth.AddMonths(-2).ToString("MMM yy", CultureInfo.CreateSpecificCulture("en-GB"))}");

                using (var _ms = new MemoryStream()) {
                    _excel.Save(_ms, SaveOptions.XlsxDefault);

                    return _ms.ToArray();
                }
            }
        }
    }
}
