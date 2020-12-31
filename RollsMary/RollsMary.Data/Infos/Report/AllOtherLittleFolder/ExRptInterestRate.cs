using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Data.DataContext.StaticSysContext;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Drawing;
using System.Linq;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 7.月結派息總報表 （月結-回贈）
    /// Export7RptInterestRate
    /// </summary>
    public class ExRptInterestRate : BaseExcelReport, IExcelReport {

        public ExRptInterestRate(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            //*
            string templatePath = __currDirectory + "ExcelTemplate\\RptInterestRate.xlsx";// Server.MapPath("~/ExcelTemplate/RptInterestRate.xlsx");
            string pUserLineGrp = "";
            string pRowCageCodeIn = "";

            //pYear={1}&pMonth={2}&pConfirmUpdate={3}&pGenerateData={4}&pRowcompNo={5}&pUserLineGrp={6}&pUpdBy={7}&pAgentCodeIn={8}&pAgentLevel={9}
            if (__valCollect["pUserLineGrp"] is string) pUserLineGrp = __valCollect["pUserLineGrp"].ToString();
            if (__valCollect["pYear"] is string) pYear = __valCollect["pYear"].ToString();
            if (__valCollect["pMonth"] is string) pMonth = __valCollect["pMonth"].ToString();
            if (__valCollect["pConfirmUpdate"] is string) pConfirmUpdate = __valCollect["pConfirmUpdate"].ToString();
            if (__valCollect["pGenerateData"] is string) pGenerateData = __valCollect["pGenerateData"].ToString();
            if (__valCollect["pRowCompNo"] is string) pRowCompNo = __valCollect["pRowCompNo"].ToString();
            if (__valCollect["pUpdBy"] is string) pUpdBy = __valCollect["pUpdBy"].ToString();
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pRowCageCodeIn"] is string) pRowCageCodeIn = __valCollect["pRowCageCodeIn"].ToString();
            //if (__valCollect["pAgentLevel"] is string) int.TryParse(__valCollect["pAgentLevel"].ToString(), out pAgentLevel);

            List<CalcChipTranInterestResult> _tmplst = new List<CalcChipTranInterestResult>();
            List<CalcChipTranInterestResult> _lst = new List<CalcChipTranInterestResult>();

            int _excelSheet = 0;
            int _excelSheetCount = 0;

            __excel = ExcelFile.Load(templatePath);

            ExcelWorksheet _ws = __excel.Worksheets[0];
            int startRow = 5;
            try {
                var _info = new ReportInfo();
                List<GetCurrencyResult> _currencyName = _info.GetCurrencyList(String.Empty);
                _tmplst = _info.GetCalcChipTranInterest(pYear, pMonth, pConfirmUpdate, pGenerateData, Convert.ToInt32(pRowCompNo), pRowCageCodeIn, pUpdByInt, pAgentCodeIn, pUserLineGrp);

                if (_tmplst.Count() > 0) {
                    if (!__isMacauTime && _lst.Count() > 0) {
                        foreach (CalcChipTranInterestResult _rec in _tmplst) {
                            _rec.wUpdateDate = ((DateTime)_rec.wUpdateDate).AddHours(-8).AddHours(__timeZoneDiff);
                            ((DateTime)_rec.wUpdateDate).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.wUpdateDate)) ? 1 : 0);
                        }
                    }

                    _excelSheetCount = _tmplst.GroupBy(p => new { p.wCurrCode }).Select(g => g.First()).ToList().Count();
                    foreach (var _header in _tmplst.GroupBy(p => new { p.wCurrCode }).Select(g => g.First()).ToList()) {
                        _lst = _tmplst.Where(q => q.wCurrCode == _header.wCurrCode).ToList();
                        _lst = (from e in _lst
                                orderby e.wRowID
                                select e).ToList();
                        if (_excelSheet + 1 != _excelSheetCount) {
                            __excel.Worksheets.AddCopy(string.IsNullOrWhiteSpace(_header.wCurrCode) ? "NIL" : _header.wCurrCode, __excel.Worksheets[_excelSheet]);
                        } else {//總表
                            __excel.Worksheets.AddCopy("ALL", __excel.Worksheets[_excelSheet]);
                        }
                        _ws = __excel.Worksheets[_excelSheet];
                        _ws.Name = _currencyName.Where(q => q.wCurrCode == _header.wCurrCode).FirstOrDefault().wCName;
                        _excelSheet++;

                        _ws.Cells["B2"].Value = pYear + "/" + pMonth;
                        _ws.Cells["K2"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                        _ws.Cells["K3"].Value = __compMainName;
                        startRow = 5;
                        string _rowId = startRow.ToString();
                        foreach (var item in _lst) {
                            _rowId = startRow.ToString();
                            _ws.Cells["A" + _rowId].Value = item.wAgentCode_Display;
                            _ws.Cells["B" + _rowId].Value = item.wAgentName;
                            _ws.Cells["C" + _rowId].Value = item.wLocaionName;
                            _ws.Cells["D" + _rowId].Value = item.wCurrCode;
                            _ws.Cells["E" + _rowId].Value = item.wNormInterst;
                            _ws.Cells["F" + _rowId].Value = item.wNormInterst - item.wInterest;
                            _ws.Cells["G" + _rowId].Value = item.wInterest;
                            _ws.Cells["H" + _rowId].Value = item.wPeriod.Substring(0, 4) + "/" + item.wPeriod.Substring(4, 2);
                            _ws.Cells["I" + _rowId].Value = item.wChipIntTypeStr;
                            _ws.Cells["J" + _rowId].Value = item.wStatusStr;
                            _ws.Cells["K" + _rowId].Value = ((DateTime)item.wUpdateDate).ToString(ConstantString.STR_DATEMINUTE) == "1900-01-01 00:00" ? "" : ((DateTime)item.wUpdateDate).ToString(ConstantString.STR_DATEMINUTE);
                            startRow++;
                        }

                        for (int i = 0; i < 6; i++) {
                            _ws.Cells[startRow - 1, i].Style.FillPattern.SetSolid(Color.LightGray);
                        }

                        _ws.Cells["D" + startRow.ToString()].Value = Lang.txtTotal;
                        _ws.Cells["E" + startRow.ToString()].Value = _lst.Sum(q => q.wNormInterst);
                        _ws.Cells["F" + startRow.ToString()].Value = _lst.Sum(q => (q.wNormInterst - q.wInterest));
                        _ws.Cells["G" + startRow.ToString()].Value = _lst.Sum(q => q.wInterest);
                    }

                    //總表
                    _ws = __excel.Worksheets[_excelSheet];
                    _ws.Name = Lang.txtSummaryLst;

                    _ws.Cells["B2"].Value = pYear + "/" + pMonth;
                    _ws.Cells["K2"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                    _ws.Cells["K3"].Value = __compMainName;

                    startRow = 5;
                    string _rowNum = startRow.ToString();
                    foreach (var item in _tmplst) {
                        _rowNum = startRow.ToString();
                        _ws.Cells["A" + _rowNum].Value = item.wAgentCode_Display;
                        _ws.Cells["B" + _rowNum].Value = item.wAgentName;
                        _ws.Cells["C" + _rowNum].Value = item.wLocaionName;
                        _ws.Cells["D" + _rowNum].Value = item.wCurrCode;
                        _ws.Cells["E" + _rowNum].Value = item.wNormInterst;
                        _ws.Cells["F" + _rowNum].Value = item.wNormInterst - item.wInterest;
                        _ws.Cells["G" + _rowNum].Value = item.wInterest;
                        _ws.Cells["H" + _rowNum].Value = item.wPeriod.Substring(0, 4) + "/" + item.wPeriod.Substring(4, 2);
                        _ws.Cells["I" + _rowNum].Value = item.wChipIntTypeStr;
                        _ws.Cells["J" + _rowNum].Value = item.wStatusStr;
                        _ws.Cells["K" + _rowNum].Value = ((DateTime)item.wUpdateDate).ToString(ConstantString.STR_DATEMINUTE) == "1900-01-01 00:00" ? "" : ((DateTime)item.wUpdateDate).ToString(ConstantString.STR_DATEMINUTE);
                        startRow++;
                    }

                    //for (int i = 0; i < 6; i++) {
                    //    _ws.Cells[startRow - 1, i].Style.FillPattern.SetSolid(Color.LightGray);
                    //}

                } else {
                    _ws.Cells["A1"].Value = __compGroupName + Lang.typeINTERESTRATELSTRPT_ReportGrp;
                    _ws.Cells["B2"].Value = pYear + "/" + pMonth;
                    _ws.Cells["G2"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                    _ws.Cells["G3"].Value = __compMainName;
                    string _rowId = startRow.ToString();
                    _ws.Cells["A" + startRow.ToString()].Value = Lang.txtMsgNoRecord;
                }
                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                //Response.Write(ex.Message);
                _ws.Cells["A" + startRow.ToString()].Value = ex.Message;
                _ws.Cells["A" + startRow.ToString()].Style.HorizontalAlignment = HorizontalAlignmentStyle.Left;
                return ExportExcelStream(__excel);
            }

            return __streamArr;
            // */
        }
    }
}