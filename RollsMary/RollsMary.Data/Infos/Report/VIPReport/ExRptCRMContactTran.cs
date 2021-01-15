using GemBox.Spreadsheet;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.IO;
using System.Linq;

namespace RollsMary.Data.Infos.Report.VIPReport {
    public class ExRptCRMContactTran : BaseExcelReport, IExcelReport {
        public ExRptCRMContactTran(NameValueCollection valCollect) {
            __valCollect = valCollect;
        }

        public byte[] ExportExcelReport() {
            var @params = __valCollect;

            var _filter = new List<string>();
            foreach (var key in @params.AllKeys) {
                if (!string.IsNullOrWhiteSpace(@params[key]))
                    _filter.Add($"{key}=\"{@params[key]}\"");
            }

            return this.ExportExcelReport($"<Filter {string.Join(" ", _filter)} />", @params["pLangCode"]);
        }

        private byte[] ExportExcelReport(string pXMLFilter, string pLangCd) {
            var _xlsx = "RptCRMContactTran.xlsx";
            var _path = Path.Combine(__currDirectory + "ExcelTemplate", _xlsx);

            if (!File.Exists(_path))
                throw new FileNotFoundException($"The template file {_xlsx} doesn't find.");

            return this.ExportExcelReport(_path, pXMLFilter, pLangCd);
        }

        private byte[] ExportExcelReport(string pTemplatePath, string pXMLFilter, string pLangCd) {
            var _info = new ReportInfo();
            var _lst = _info.GetRptCRMContactTran(pXMLFilter, pLangCd);

            if (_lst?.Count > 0) {
                using (var _tempMS = new MemoryStream(File.ReadAllBytes(pTemplatePath))) {
                    var _excel = ExcelFile.Load(_tempMS, LoadOptions.XlsxDefault);
                    var _ws = _excel.Worksheets[0];

                    _ws.Rows[1].Cells["C"].Value = DateTime.Now.ToString("yyyy-MM-dd HH:mm");

                    var _row = 3;

                    foreach (var item in _lst.OrderBy(item => item.wRefNo)) {
                        _row++;

                        _ws.Rows[_row].Cells["A"].Value = item.wRefNo;
                        _ws.Rows[_row].Cells["B"].Value = item.wContactTitle;
                        _ws.Rows[_row].Cells["C"].Value = item.wParticipator;
                        _ws.Rows[_row].Cells["D"].Value = item.wParticipatorID;
                        _ws.Rows[_row].Cells["E"].Value = item.wParticipatorName;
                        _ws.Rows[_row].Cells["F"].Value = item.wCategory;
                        _ws.Rows[_row].Cells["G"].Value = item.wSubCategory;
                        _ws.Rows[_row].Cells["H"].Value = item.wContactPurpose;
                        _ws.Rows[_row].Cells["I"].Value = item.wAdviceRefNo;
                        _ws.Rows[_row].Cells["J"].Value = $"{item.wCurrCode} {item.wTotalCost?.ToString("#,##0.####")}";
                        _ws.Rows[_row].Cells["K"].Value = item.wRegion;
                        _ws.Rows[_row].Cells["L"].Value = item.wAssistantDt;
                        _ws.Rows[_row].Cells["M"].Value = item.wApproverDt;
                        _ws.Rows[_row].Cells["N"].Value = item.wStaffName;
                        _ws.Rows[_row].Cells["O"].Value = item.wStaffID;
                        _ws.Rows[_row].Cells["P"].Value = item.wFromDt;
                        _ws.Rows[_row].Cells["Q"].Value = item.wToDt;
                        _ws.Rows[_row].Cells["R"].Value = item.wLocation;
                        _ws.Rows[_row].Cells["S"].Value = item.wRemark;
                        _ws.Rows[_row].Cells["T"].Value = item.wContactStatus;
                        _ws.Rows[_row].Cells["U"].Value = item.wUpdDt;
                        _ws.Rows[_row].Cells["V"].Value = item.wDept;
                        _ws.Rows[_row].Cells["W"].Value = item.wUpdBy;
                    }

                    using (var _ms = new MemoryStream()) {
                        _excel.Save(_ms, SaveOptions.XlsxDefault);

                        return _ms.ToArray();
                    }
                }
            }

            return null;
        }
    }
}
