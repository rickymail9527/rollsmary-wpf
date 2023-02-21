using GemBox.Spreadsheet;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Drawing;
using System.Drawing.Imaging;
using System.Globalization;
using System.IO;
using System.Linq;
using System.Reflection;
using System.Text.RegularExpressions;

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
            var pDeptFollow = @params["pDeptFollow"];
            var pLangCd = @params["pLangCd"];

            return this.ExportExcelReport(pRptName, new DateTime(pYear, pMonth, 1), pDeptFollow, pLangCd);
        }

        private byte[] ExportExcelReport(string pRptName, DateTime pBirthdayMonth, string pDeptFollow, string pLangCd) {
            var _xlsx = "RptBirthday.xlsx";
            var _path = Path.Combine(__currDirectory + "ExcelTemplate", _xlsx);

            if (!File.Exists(_path))
                throw new FileNotFoundException($"The template file {_xlsx} doesn't find.");

            var _rpt = this.GetType().GetMethod($"Export{pRptName}", BindingFlags.Instance | BindingFlags.NonPublic);

            return _rpt == null ? null : (byte[])_rpt.Invoke(this, new object[] { _path, pBirthdayMonth, pDeptFollow, pLangCd });
        }

        private byte[] ExportBirthdayMDPersonRpt(string pTemplatePath, DateTime pBirthdayMonth, string pDeptFollow, string pLangCd) {
            return this.ExportBirthdayPersonRpt(pTemplatePath, pBirthdayMonth, "MD", pLangCd);
        }

        private byte[] ExportBirthdayVIPPersonRpt(string pTemplatePath, DateTime pBirthdayMonth, string pDeptFollow, string pLangCd) {
            return this.ExportBirthdayPersonRpt(pTemplatePath, pBirthdayMonth, "VIP", pLangCd);
        }

        private byte[] ExportBirthdayPersonRpt(string pTemplatePath, DateTime pBirthdayMonth, string pDeptFollow, string pLangCd) {
            using (var _tempMS = new MemoryStream(File.ReadAllBytes(pTemplatePath))) {
                var _tempExcel = ExcelFile.Load(_tempMS, LoadOptions.XlsxDefault);

                var _excel = new ExcelFile();
                var _ws = _excel.Worksheets.AddCopy(_tempExcel.Worksheets[0].Name, _tempExcel.Worksheets[0]);

                _ws.Rows[0].Cells["C"].ReplaceText("[PrintDateTime]", DateTime.Now.ToString("yyyy-MM-dd HH:mm"));
                _ws.Rows[1].Cells["B"].ReplaceText("[BirthdayMonth]", $"{pBirthdayMonth.Month}");

                var _info = new VIP.VIPInfo();
                var _msg = string.Empty;
                var _lst = _info.GetRptBirthday(new RequestModels.VIP.GetRptBirthdayRt { pXMLFilter = $"<Filter pBirthday=\"{pBirthdayMonth.ToString("yyyy-MM-dd")}\" pDeptFollow=\"{pDeptFollow}\"/>", pLangCd = pLangCd }, ref _msg);
                if (_msg != "OK")
                    throw new Exception(_msg);
                else {
                    if (_lst?.Count > 0) {

                        var _row = 2;
                        var _decimalFormat = "#,##0.##";

                        // 農曆轉為新歷
                        foreach (var item in _lst.Where(item => item.wIsChineseCalendar == "Y")) {
                            DateTime? _dt = Share.CRM.Utils.ChineseCalendar.GetSolarDate(item.wYear, item.wMonth, item.wDay, item.wIsLeapMonth == 'Y');
                            if (_dt.HasValue) {
                                item.wYear = _dt.Value.Year;
                                item.wMonth = _dt.Value.Month;
                                item.wDay = _dt.Value.Day;
                            }
                        }

                        foreach (var item in _lst.OrderBy(item => item.wYear).ThenBy(item => item.wMonth).ThenBy(item => item.wDay)) {
                            _row++;

                            _ws.Rows[_row].Cells["A"].Value = item.wMFMFollowTeam;
                            _ws.Rows[_row].Cells["B"].Value = item.wMFMFollowUser;
                            _ws.Rows[_row].Cells["C"].Value = item.wMNLFollowTeam;
                            _ws.Rows[_row].Cells["D"].Value = item.wMNLFollowUser;
                            _ws.Rows[_row].Cells["E"].Value = item.wAgentCode_Display;
                            _ws.Rows[_row].Cells["F"].Value = item.wPersonName;
                            _ws.Rows[_row].Cells["G"].Value = item.wAgentAuthIdentity;
                            _ws.Rows[_row].Cells["H"].Value = item.wPersonIdentity;
                            _ws.Rows[_row].Cells["I"].Value = item.wAgentIdentity;
                            _ws.Rows[_row].Cells["J"].Value = item.wBirthDate == DateTime.MinValue ? null : item.wBirthDate.ToString("yyyy-MM-dd"); // 生日日期
                            _ws.Rows[_row].Cells["K"].Value = string.Format("{0:D4}-{1:D2}-{2:D2}", item.wYear, item.wMonth, item.wDay); // 慶生日期
                            _ws.Rows[_row].Cells["L"].Value = item.wAge;
                            _ws.Rows[_row].Cells["M"].Value = item.wRollingAvgAmt?.ToString(_decimalFormat);
                            _ws.Rows[_row].Cells["N"].Value = item.wCreditAmt?.ToString(_decimalFormat);
                            _ws.Rows[_row].Cells["O"].Value = item.wBudgetAmt?.ToString(_decimalFormat);
                            _ws.Rows[_row].Cells["P"].Value = item.wBudgetRatio?.ToString("0.##%");
                            _ws.Rows[_row].Cells["Q"].Value = item.wCostAmt?.ToString(_decimalFormat);
                            _ws.Rows[_row].Cells["R"].Value = item.wIsRefusedContact;
                            _ws.Rows[_row].Cells["S"].Value = item.wCalendarType;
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

        private byte[] ExportBirthdayApprovalForMFMRpt(string pTemplatePath, DateTime pBirthdayMonth, string pDeptFollow, string pLangCd) {
            using (var _tempMS = new MemoryStream(File.ReadAllBytes(pTemplatePath))) {
                var _tempExcel = ExcelFile.Load(_tempMS, LoadOptions.XlsxDefault);

                var _excel = new ExcelFile();
                var _ws = _excel.Worksheets.AddCopy(_tempExcel.Worksheets[1].Name, _tempExcel.Worksheets[1]);
                var _img_ws = _excel.Worksheets.AddCopy(_tempExcel.Worksheets[6].Name, _tempExcel.Worksheets[6]);
                var _now = DateTime.Now;

                _ws.Rows[2].Cells["A"].ReplaceText("[Year]", $"{_now.Year}");
                _ws.Rows[2].Cells["A"].ReplaceText("[Month]", $"{_now.Month}");
                _ws.Rows[2].Cells["A"].ReplaceText("[Day]", $"{_now.Day}");
                _ws.Rows[2].Cells["A"].ReplaceText("[BirthdayYear]", $"{pBirthdayMonth.Year}");
                _ws.Rows[2].Cells["A"].ReplaceText("[BirthdayMonth]", $"{pBirthdayMonth.Month}");

                _ws.Rows[4].Cells["H"].ReplaceText("[RollingMonth]", $"{pBirthdayMonth.AddMonths(-4).ToString("MMM yy", CultureInfo.CreateSpecificCulture("en-GB"))} - {pBirthdayMonth.AddMonths(-2).ToString("MMM yy", CultureInfo.CreateSpecificCulture("en-GB"))}");
                _ws.Rows[9].Cells["H"].ReplaceText("[RollingMonth]", $"{pBirthdayMonth.AddMonths(-4).ToString("MMM yy", CultureInfo.CreateSpecificCulture("en-GB"))} - {pBirthdayMonth.AddMonths(-2).ToString("MMM yy", CultureInfo.CreateSpecificCulture("en-GB"))}");

                var _info = new VIP.VIPInfo();
                var _msg = string.Empty;
                var _lst = _info.GetRptBirthdayApproval(new RequestModels.VIP.GetRptBirthdayApprovalRt { pXMLFilter = $"<Filter pBirthday=\"{pBirthdayMonth.ToString("yyyy-MM-dd")}\" pDeptFollow=\"VIP\" pRegion=\"MFM\"/>", pLangCd = pLangCd }, ref _msg);
                if (_msg != "OK")
                    throw new Exception(_msg);
                else {
                    if (_lst?.Count > 0) {
                        var _row = 4;
                        var _decimalFormat = "#,##0.##";
                        var _sortNo = 0;

                        // 農曆轉為新歷
                        foreach (var item in _lst.Where(item => item.wIsChineseCalendar == "Y")) {
                            DateTime? _dt = Share.CRM.Utils.ChineseCalendar.GetSolarDate(item.wYear, item.wMonth, item.wDay, item.wIsLeapMonth == 'Y');
                            if (_dt.HasValue) {
                                item.wYear = _dt.Value.Year;
                                item.wMonth = _dt.Value.Month;
                                item.wDay = _dt.Value.Day;
                            }
                        }

                        // 股東
                        foreach (var item in _lst.Where(item => item.wIsShare == "Y").OrderByDescending(item => item.wRollingAvgAmt)) {
                            item.wSortNo = _sortNo++;

                            _row++;

                            // insert兩行模板
                            _ws.Rows.InsertCopy(_row, _ws.Rows[_row]);
                            _ws.Rows.InsertCopy(_row + 1, _ws.Rows[_row + 2]);

                            // 合併首列兩行單元格
                            _ws.Cells.GetSubrangeAbsolute(_row, 0, _row + 1, 0).Merged = true;
                            // 戶口號碼
                            _ws.Rows[_row].Cells["A"].Value = item.wAgentCode_Display;
                            // 姓名
                            _ws.Rows[_row].Cells["B"].Value = $"{item.wPersonIdentity}：{item.wPersonName}";
                            // 身份類別
                            _ws.Rows[_row].Cells["C"].Value = item.wAgentIdentity;
                            // 生日日期
                            _ws.Rows[_row].Cells["D"].Value = item.wDay;
                            // 年齡
                            _ws.Rows[_row].Cells["E"].Value = item.wAge;
                            // 性別
                            _ws.Rows[_row].Cells["F"].Value = item.wGender;
                            // 生日資訊來源
                            _ws.Rows[_row].Cells["G"].Value = item.wBirthdaySource;
                            // 平均轉碼
                            _ws.Rows[_row].Cells["H"].Value = ConvertToChinese(item.wRollingAvgAmt.GetValueOrDefault());
                            // 欠M數
                            _ws.Rows[_row].Cells["I"].Value = item.wCreditAmt.GetValueOrDefault().ToString(_decimalFormat);
                            // 生日預算
                            _ws.Rows[_row].Cells["J"].Value = item.wBudgetAmt.GetValueOrDefault().ToString(_decimalFormat);
                            // 計劃選購之禮物
                            _ws.Rows[_row].Cells["K"].Value = item.wGiftDescription;
                            // 禮物價值
                            _ws.Rows[_row].Cells["L"].Value = $"{item.wCostCurrency} {item.wCostAmt.GetValueOrDefault().ToString(_decimalFormat)}";

                            _row++;

                            var _text = _ws.Rows[_row].Cells["B"].Value.ToString();
                            _text = _text.Replace("[PersonIdentity]", Regex.Replace(item.wPersonIdentity, "VIP|MD", ""));
                            _text = _text.Replace("[BudgetRatio]", item.wBudgetRatio.GetValueOrDefault().ToString("#0.##%"));
                            _text = _text.Replace("[BudgetAmt]", $"{item.wBudgetCurrency} {item.wBudgetAmt.GetValueOrDefault().ToString(_decimalFormat)}");
                            if (item.wBudgetRatio.GetValueOrDefault() >= 1)
                                _text = _text.Remove(_text.IndexOf("["), _text.IndexOf("]") - _text.IndexOf("[") + 1);
                            else
                                _text = _text.Replace("[", "").Replace("]", "");

                            _ws.Rows[_row].Cells["B"].Value = _text;
                        }

                        // 清掉模板多餘行文字
                        _row += 2;
                        _ws.Rows[_row].Cells["B"].Value = string.Empty;

                        _row += 3;

                        // 非股東之過億客戶
                        foreach (var item in _lst.Where(item => item.wIsShare == "N").OrderByDescending(item => item.wRollingAvgAmt)) {
                            item.wSortNo = _sortNo++;

                            _row++;

                            // insert兩行模板
                            _ws.Rows.InsertCopy(_row, _ws.Rows[_row]);
                            _ws.Rows.InsertCopy(_row + 1, _ws.Rows[_row + 2]);

                            // 合併首列兩行單元格
                            _ws.Cells.GetSubrangeAbsolute(_row, 0, _row + 1, 0).Merged = true;
                            // 戶口號碼
                            _ws.Rows[_row].Cells["A"].Value = item.wAgentCode_Display;
                            // 姓名
                            _ws.Rows[_row].Cells["B"].Value = $"{item.wPersonIdentity}：{item.wPersonName}";
                            // 身份類別
                            _ws.Rows[_row].Cells["C"].Value = item.wAgentIdentity;
                            // 生日日期
                            _ws.Rows[_row].Cells["D"].Value = item.wDay;
                            // 年齡
                            _ws.Rows[_row].Cells["E"].Value = item.wAge;
                            // 性別
                            _ws.Rows[_row].Cells["F"].Value = item.wGender;
                            // 生日資訊來源
                            _ws.Rows[_row].Cells["G"].Value = item.wBirthdaySource;
                            // 平均轉碼
                            _ws.Rows[_row].Cells["H"].Value = ConvertToChinese(item.wRollingAvgAmt.GetValueOrDefault());
                            // 欠M數
                            _ws.Rows[_row].Cells["I"].Value = item.wCreditAmt.GetValueOrDefault().ToString(_decimalFormat);
                            // 生日預算
                            _ws.Rows[_row].Cells["J"].Value = item.wBudgetAmt.GetValueOrDefault().ToString(_decimalFormat);
                            // 計劃選購之禮物
                            _ws.Rows[_row].Cells["K"].Value = item.wGiftDescription;
                            // 禮物價值
                            _ws.Rows[_row].Cells["L"].Value = $"{item.wCostCurrency} {item.wCostAmt.GetValueOrDefault().ToString(_decimalFormat)}";

                            _row++;

                            var _text = _ws.Rows[_row].Cells["B"].Value.ToString();
                            _text = _text.Replace("[PersonIdentity]", Regex.Replace(item.wPersonIdentity, "VIP|MD", ""));
                            _text = _text.Replace("[BudgetRatio]", item.wBudgetRatio.GetValueOrDefault().ToString("#0.##%"));
                            _text = _text.Replace("[BudgetAmt]", $"{item.wBudgetCurrency} {item.wBudgetAmt.GetValueOrDefault().ToString(_decimalFormat)}");
                            if (item.wBudgetRatio.GetValueOrDefault() >= 1)
                                _text = _text.Remove(_text.IndexOf("["), _text.IndexOf("]") - _text.IndexOf("[") + 1);
                            else
                                _text = _text.Replace("[", "").Replace("]", "");

                            _ws.Rows[_row].Cells["B"].Value = _text;
                        }

                        // 清掉模板多餘行文字
                        _row += 2;
                        _ws.Rows[_row].Cells["B"].Value = string.Empty;

                        // 圖片
                        this.ExportBirthdayGiftImageRpt(_img_ws, _lst);

                        using (var _ms = new MemoryStream()) {
                            _excel.Save(_ms, SaveOptions.XlsxDefault);

                            return _ms.ToArray();
                        }
                    }
                }

                return null;
            }
        }

        private byte[] ExportBirthdayRefundForMFMRpt(string pTemplatePath, DateTime pBirthdayMonth, string pDeptFollow, string pLangCd) {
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

        private byte[] ExportBirthdayApprovalForMNLRpt(string pTemplatePath, DateTime pBirthdayMonth, string pDeptFollow, string pLangCd) {
            using (var _tempMS = new MemoryStream(File.ReadAllBytes(pTemplatePath))) {
                var _tempExcel = ExcelFile.Load(_tempMS, LoadOptions.XlsxDefault);

                var _excel = new ExcelFile();
                var _ws = _excel.Worksheets.AddCopy(_tempExcel.Worksheets[3].Name, _tempExcel.Worksheets[3]);
                var _img_ws = _excel.Worksheets.AddCopy(_tempExcel.Worksheets[6].Name, _tempExcel.Worksheets[6]);
                var _now = DateTime.Now;

                _ws.Rows[2].Cells["A"].ReplaceText("[Year]", $"{_now.Year}");
                _ws.Rows[2].Cells["A"].ReplaceText("[Month]", $"{_now.Month}");
                _ws.Rows[2].Cells["A"].ReplaceText("[Day]", $"{_now.Day}");
                _ws.Rows[2].Cells["A"].ReplaceText("[BirthdayYear]", $"{pBirthdayMonth.Year}");
                _ws.Rows[2].Cells["A"].ReplaceText("[BirthdayMonth]", $"{pBirthdayMonth.Month}");

                _ws.Rows[4].Cells["H"].ReplaceText("[RollingMonth]", $"{pBirthdayMonth.AddMonths(-4).ToString("MMM yy", CultureInfo.CreateSpecificCulture("en-GB"))} - {pBirthdayMonth.AddMonths(-2).ToString("MMM yy", CultureInfo.CreateSpecificCulture("en-GB"))}");

                var _info = new VIP.VIPInfo();
                var _msg = string.Empty;
                var _lst = _info.GetRptBirthdayApproval(new RequestModels.VIP.GetRptBirthdayApprovalRt { pXMLFilter = $"<Filter pBirthday=\"{pBirthdayMonth.ToString("yyyy-MM-dd")}\" pDeptFollow=\"VIP\" pRegion=\"MNL\"/>", pLangCd = pLangCd }, ref _msg);
                if (_msg != "OK")
                    throw new Exception(_msg);
                else {
                    if (_lst?.Count > 0) {
                        var _row = 4;
                        var _decimalFormat = "#,##0.##";
                        var _sortNo = 0;

                        // 農曆轉為新歷
                        foreach (var item in _lst.Where(item => item.wIsChineseCalendar == "Y")) {
                            DateTime? _dt = Share.CRM.Utils.ChineseCalendar.GetSolarDate(item.wYear, item.wMonth, item.wDay, item.wIsLeapMonth == 'Y');
                            if (_dt.HasValue) {
                                item.wYear = _dt.Value.Year;
                                item.wMonth = _dt.Value.Month;
                                item.wDay = _dt.Value.Day;
                            }
                        }

                        // 股東
                        foreach (var item in _lst.OrderByDescending(item => item.wRollingAvgAmt)) {
                            item.wSortNo = _sortNo++;

                            _row++;

                            // insert兩行模板
                            _ws.Rows.InsertCopy(_row, _ws.Rows[_row]);
                            _ws.Rows.InsertCopy(_row + 1, _ws.Rows[_row + 2]);

                            // 合併首列兩行單元格
                            _ws.Cells.GetSubrangeAbsolute(_row, 0, _row + 1, 0).Merged = true;
                            // 戶口號碼
                            _ws.Rows[_row].Cells["A"].Value = item.wAgentCode_Display;
                            // 姓名
                            _ws.Rows[_row].Cells["B"].Value = $"{item.wPersonIdentity}：{item.wPersonName}";
                            // 身份類別
                            _ws.Rows[_row].Cells["C"].Value = item.wAgentIdentity;
                            // 生日日期
                            _ws.Rows[_row].Cells["D"].Value = item.wDay;
                            // 年齡
                            _ws.Rows[_row].Cells["E"].Value = item.wAge;
                            // 性別
                            _ws.Rows[_row].Cells["F"].Value = item.wGender;
                            // 生日資訊來源
                            _ws.Rows[_row].Cells["G"].Value = item.wBirthdaySource;
                            // 平均轉碼
                            _ws.Rows[_row].Cells["H"].Value = ConvertToChinese(item.wRollingAvgAmt.GetValueOrDefault());
                            // 欠M數
                            _ws.Rows[_row].Cells["I"].Value = item.wCreditAmt.GetValueOrDefault().ToString(_decimalFormat);
                            // 生日預算
                            _ws.Rows[_row].Cells["J"].Value = item.wBudgetAmt.GetValueOrDefault().ToString(_decimalFormat);
                            // 計劃選購之禮物
                            _ws.Rows[_row].Cells["K"].Value = item.wGiftDescription;
                            // 禮物價值
                            _ws.Rows[_row].Cells["L"].Value = $"{item.wCostCurrency} {item.wCostAmt.GetValueOrDefault().ToString(_decimalFormat)}";

                            _row++;

                            var _text = _ws.Rows[_row].Cells["B"].Value.ToString();
                            _text = _text.Replace("[PersonIdentity]", Regex.Replace(item.wPersonIdentity, "VIP|MD", ""));
                            _text = _text.Replace("[BudgetRatio]", item.wBudgetRatio.GetValueOrDefault().ToString("#0.##%"));
                            _text = _text.Replace("[BudgetAmt]", $"{item.wBudgetCurrency} {item.wBudgetAmt.GetValueOrDefault().ToString(_decimalFormat)}");
                            if (item.wBudgetRatio.GetValueOrDefault() >= 1)
                                _text = _text.Remove(_text.IndexOf("["), _text.IndexOf("]") - _text.IndexOf("[") + 1);
                            else
                                _text = _text.Replace("[", "").Replace("]", "");

                            _ws.Rows[_row].Cells["B"].Value = _text;
                        }

                        // 清掉模板多餘行文字
                        _row += 2;
                        _ws.Rows[_row].Cells["B"].Value = string.Empty;

                        // 圖片
                        this.ExportBirthdayGiftImageRpt(_img_ws, _lst);

                        using (var _ms = new MemoryStream()) {
                            _excel.Save(_ms, SaveOptions.XlsxDefault);

                            return _ms.ToArray();
                        }
                    }
                }

                return null;
            }
        }

        private byte[] ExportBirthdayRefundForMNLRpt(string pTemplatePath, DateTime pBirthdayMonth, string pDeptFollow, string pLangCd) {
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

        private byte[] ExportBirthdayApprovalForMDRpt(string pTemplatePath, DateTime pBirthdayMonth, string pDeptFollow, string pLangCd) {
            using (var _tempMS = new MemoryStream(File.ReadAllBytes(pTemplatePath))) {
                var _tempExcel = ExcelFile.Load(_tempMS, LoadOptions.XlsxDefault);

                var _excel = new ExcelFile();
                var _ws = _excel.Worksheets.AddCopy(_tempExcel.Worksheets[5].Name, _tempExcel.Worksheets[5]);
                var _img_ws = _excel.Worksheets.AddCopy(_tempExcel.Worksheets[6].Name, _tempExcel.Worksheets[6]);
                var _now = DateTime.Now;

                _ws.Rows[2].Cells["A"].ReplaceText("[Year]", $"{_now.Year}");
                _ws.Rows[2].Cells["A"].ReplaceText("[Month]", $"{_now.Month}");
                _ws.Rows[2].Cells["A"].ReplaceText("[Day]", $"{_now.Day}");
                _ws.Rows[2].Cells["A"].ReplaceText("[BirthdayYear]", $"{pBirthdayMonth.Year}");
                _ws.Rows[2].Cells["A"].ReplaceText("[BirthdayMonth]", $"{pBirthdayMonth.Month}");

                _ws.Rows[5].Cells["H"].ReplaceText("[RollingMonth]", $"{pBirthdayMonth.AddMonths(-4).ToString("MMM yy", CultureInfo.CreateSpecificCulture("en-GB"))} - {pBirthdayMonth.AddMonths(-2).ToString("MMM yy", CultureInfo.CreateSpecificCulture("en-GB"))}");

                var _info = new VIP.VIPInfo();
                var _msg = string.Empty;
                var _lst = _info.GetRptBirthdayApproval(new RequestModels.VIP.GetRptBirthdayApprovalRt { pXMLFilter = $"<Filter pBirthday=\"{pBirthdayMonth.ToString("yyyy-MM-dd")}\" pDeptFollow=\"MD\" pIsMDStar=\"Y\"/>", pLangCd = pLangCd }, ref _msg);
                if (_msg != "OK")
                    throw new Exception(_msg);
                else {
                    if (_lst?.Count > 0) {
                        var _row = 4;
                        var _decimalFormat = "#,##0.##";
                        var _sortNo = 0;

                        // 農曆轉為新歷
                        foreach (var item in _lst.Where(item => item.wIsChineseCalendar == "Y")) {
                            DateTime? _dt = Share.CRM.Utils.ChineseCalendar.GetSolarDate(item.wYear, item.wMonth, item.wDay, item.wIsLeapMonth == 'Y');
                            if (_dt.HasValue) {
                                item.wYear = _dt.Value.Year;
                                item.wMonth = _dt.Value.Month;
                                item.wDay = _dt.Value.Day;
                            }
                        }

                        // 股東
                        foreach (var item in _lst.OrderByDescending(item => item.wRollingAvgAmt)) {
                            item.wSortNo = _sortNo++;

                            _row++;

                            // insert兩行模板
                            _ws.Rows.InsertCopy(_row, _ws.Rows[_row]);
                            _ws.Rows.InsertCopy(_row + 1, _ws.Rows[_row + 2]);

                            // 合併首列兩行單元格
                            _ws.Cells.GetSubrangeAbsolute(_row, 0, _row + 1, 0).Merged = true;
                            // 戶口號碼
                            _ws.Rows[_row].Cells["A"].Value = item.wAgentCode_Display;
                            // 姓名
                            _ws.Rows[_row].Cells["B"].Value = $"{item.wPersonIdentity}：{item.wPersonName}";
                            // 身份類別
                            _ws.Rows[_row].Cells["C"].Value = item.wAgentIdentity;
                            // 生日日期
                            _ws.Rows[_row].Cells["D"].Value = item.wDay;
                            // 年齡
                            _ws.Rows[_row].Cells["E"].Value = item.wAge;
                            // 性別
                            _ws.Rows[_row].Cells["F"].Value = item.wGender;
                            // 生日資訊來源
                            _ws.Rows[_row].Cells["G"].Value = item.wBirthdaySource;
                            // 平均轉碼
                            _ws.Rows[_row].Cells["H"].Value = ConvertToChinese(item.wRollingAvgAmt.GetValueOrDefault());
                            // 欠M數
                            _ws.Rows[_row].Cells["I"].Value = item.wCreditAmt.GetValueOrDefault().ToString(_decimalFormat);
                            // 生日預算
                            _ws.Rows[_row].Cells["J"].Value = item.wBudgetAmt.GetValueOrDefault().ToString(_decimalFormat);
                            // 計劃選購之禮物
                            _ws.Rows[_row].Cells["K"].Value = item.wGiftDescription;
                            // 禮物價值
                            _ws.Rows[_row].Cells["L"].Value = $"{item.wCostCurrency} {item.wCostAmt.GetValueOrDefault().ToString(_decimalFormat)}";

                            _row++;

                            var _text = _ws.Rows[_row].Cells["B"].Value.ToString();
                            _text = _text.Replace("[PersonIdentity]", Regex.Replace(item.wPersonIdentity, "VIP|MD", ""));
                            _text = _text.Replace("[BudgetRatio]", item.wBudgetRatio.GetValueOrDefault().ToString("#0.##%"));
                            _text = _text.Replace("[BudgetAmt]", $"{item.wBudgetCurrency} {item.wBudgetAmt.GetValueOrDefault().ToString(_decimalFormat)}");
                            if (item.wBudgetRatio.GetValueOrDefault() >= 1)
                                _text = _text.Remove(_text.IndexOf("["), _text.IndexOf("]") - _text.IndexOf("[") + 1);
                            else
                                _text = _text.Replace("[", "").Replace("]", "");

                            _ws.Rows[_row].Cells["B"].Value = _text;
                        }

                        // 清掉模板多餘行文字
                        _row += 2;
                        _ws.Rows[_row].Cells["B"].Value = string.Empty;

                        // 圖片
                        this.ExportBirthdayGiftImageRpt(_img_ws, _lst);

                        using (var _ms = new MemoryStream()) {
                            _excel.Save(_ms, SaveOptions.XlsxDefault);

                            return _ms.ToArray();
                        }
                    }
                }

                return null;
            }
        }

        private void ExportBirthdayGiftImageRpt(ExcelWorksheet _ws, IEnumerable<DataContext.VIPContext.GetRptBirthdayApprovalResult> _lst) {
            var _row = 2;
            var _column = 0;
            var _rowHeight = 33;
            var _columnWidth = 97;
            var _format = _ws.Rows[_row].Cells[0].Value.ToString();

            _ws.Rows[_row].Cells[0].Value = null;

            // _圖片轉換成png，否則excel出不來
            var _png = new Func<byte[], MemoryStream>(buffer => {
                using (var _bgBitmap = new Bitmap(new MemoryStream(buffer))) {
                    var _ms = new MemoryStream();
                    _bgBitmap.Save(_ms, ImageFormat.Png);

                    return _ms;
                }
            });

            foreach (var group in _lst.OrderBy(item => item.wSortNo).GroupBy(item => item.wSortNo / 2)) {
                for (int i = 0; i < 2; i++) {
                    _ws.Cells.GetSubrangeAbsolute(_row, _column, _row + 7, _column + 2).Merged = true;

                    _column += 3;

                    _ws.Cells.GetSubrangeAbsolute(_row, _column, _row + 7, _column + 3).Merged = true;

                    _column += 4;
                }

                _column = 0;

                foreach (var item in group.OrderBy(item => item.wSortNo)) {
                    if (item.wGiftImage?.Length > 0)
                        _ws.Pictures.Add(_png(item.wGiftImage.ToArray()), ExcelPictureFormat.Png, new AnchorCell(_ws.Columns[_column], _ws.Rows[_row], true), _columnWidth * 3, _rowHeight * 8, LengthUnit.Pixel);

                    _column += 3;

                    var text = _format.Replace("[wAgentCode_Display]", item.wAgentCode_Display);
                    text = text.Replace("[wPersonIdentity]", item.wPersonIdentity);
                    text = text.Replace("[wPersonName]", item.wPersonName);
                    text = text.Replace("[wGiftDescription]", item.wGiftDescription);
                    text = text.Replace("[wCostAmt]", $"{ item.wCostCurrency} {item.wCostAmt.GetValueOrDefault().ToString("#,##0.##")}");
                    text = text.Replace("[wGiftReason]", item.wGiftReason);
                    text = text.Replace("[wGiftRemark]", item.wGiftRemark);

                    _ws.Rows[_row].Cells[_column].Value = text;
                    _ws.Rows[_row].Cells[_column].Style.VerticalAlignment = VerticalAlignmentStyle.Top;

                    _column += 4;
                }

                _row += 8;
                _column = 0;
            }

            for (int i = 0; i < _row; i++)
                _ws.Rows[i].SetHeight(_rowHeight, LengthUnit.Pixel);

            for (int i = 0; i < 14; i++)
                _ws.Columns[i].SetWidth(_columnWidth, LengthUnit.Pixel);
        }

        private string ConvertToChinese(decimal number) {
            var s = number.ToString("#L#E#D#C#K#E#D#C#J#E#D#C#I#E#D#C#H#E#D#C#G#E#D#C#F#E#D#C#.0B0A");
            var d = Regex.Replace(s, @"((?<=-|^)[^1-9]*)|((?'z'0)[0A-E]*((?=[1-9])|(?'-z'(?=[F-L\.]|$))))|((?'b'[F-L])(?'z'0)[0A-L]*((?=[1-9])|(?'-z'(?=[\.]|$))))", "${b}${z}");
            var r = Regex.Replace(d, ".", m => "负元空零壹贰叁肆伍陆柒捌玖空空空空空空空分角拾佰仟萬億兆京垓秭穰"[m.Value[0] - '-'].ToString());
            return r;
        }
    }
}
