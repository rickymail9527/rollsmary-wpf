using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Drawing;
using System.Linq;
using GemBox.Spreadsheet;
using RollsMary.Share.Resources;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 5.SuggestTranStatistic
    /// Export5RptSuggestTranStatistic
    /// </summary>
    public class ExRptSuggestTranStatistic : BaseExcelReport, IExcelReport {

        public ExRptSuggestTranStatistic(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            string pFromYearMth = String.Empty;
            string pToYearMth = String.Empty;
            string pFromYear = String.Empty;
            string pFromMth = String.Empty;
            string pToYear = String.Empty;
            string pToMth = String.Empty;
            string pType = String.Empty;
            string pLineGrp = String.Empty;
            int pCompNo = 0;
            if (__valCollect["pFromYearMth"] is string) pFromYearMth = __valCollect["pFromYearMth"].ToString();
            if (__valCollect["pToYearMth"] is string) pToYearMth = __valCollect["pToYearMth"].ToString();           
            if (__valCollect["pType"] is string) pType = __valCollect["pType"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pCompNo"] is string) if (!Int32.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo)) pCompNo = -1;
            if (!string.IsNullOrWhiteSpace(pFromYearMth)) {
                pFromYear = pFromYearMth.Substring(0, 4);
                pFromMth = pFromYearMth.Substring(4, 2);
            }
            if (!string.IsNullOrWhiteSpace(pToYearMth)) {
                pToYear = pToYearMth.Substring(0, 4);
                pToMth = pToYearMth.Substring(4, 2);
            }
            try {
                var rpt = new ReportInfo();
                List<GetRptSuggestTranStatisticsResult> _data = rpt.GetRptSuggestTranStatistics(pFromYear, pFromMth, pToYear, pToMth, pType, pLineGrp);

                string _templatePath = __currDirectory + "ExcelTemplate\\RptCustFavourite.xlsx";// Server.MapPath("~/ExcelTemplate/RptCustFavourite.xlsx");
                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];

                //Today's Date + Company
                string _pCompaniesStr = "";
                if (pCompNo == 0)
                    _pCompaniesStr = Lang.typeCompAll.ToString();
                else {
                    try {
                        _pCompaniesStr = rpt.GetRptFnCompaniesStr(String.Empty, String.Empty, pCompNo, StatusType.ALL);
                    }
                    catch (Exception ex) {
                        //SysUtil.WriteEvtLog("error", "Excel Report rSuggestTranStatic pCompaniesStr", ex);
                        AcsUtils.WriteEvtLog("Excel Report rSuggestTranStatic pCompaniesStr", ex);
                    }
                }
                _ws.Cells["B2"].Value = _pCompaniesStr;
                _ws.Cells["B3"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                _ws.Cells["D3"].Value = Lang.txtPrintLocation + ": " + __compMainName;

                if (_data.Count > 0) {
                    char[] _ALChars = "ABCDEFGHIJKLMNOPQRSTUVWXYZ".ToCharArray();
                    //get columns
                    DateTime _startDate = new DateTime(Convert.ToInt32(pFromYear), Convert.ToInt32(pFromMth), 1);
                    DateTime _endDate = new DateTime(Convert.ToInt32(pToYear), Convert.ToInt32(pToMth), 1);
                    //num of months = num of columns
                    int _numofMths = ((_endDate.Month - _startDate.Month) + 12 * (_endDate.Year - _startDate.Year));
                    //title
                    _ws.Cells["A1"].Value = __compGroupName + Lang.txtRSuggestTranStatistic;
                    if (_numofMths >= 3) {
                        CellRange _cr = _ws.Cells.GetSubrange("A1", GetLetterColumnStr(_numofMths + 1) + "1");
                        _cr.Merged = true;
                        _cr.Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                    }
                    //title header
                    _ws.Cells["A4"].Value = pType == "COMP" ? DbLang.wComp : (pType == "DEPT" ? Lang.wDept : Lang.txtStaff);
                    _ws.Cells["A4"].Style.HorizontalAlignment = HorizontalAlignmentStyle.Left;
                    _ws.Cells["A4"].SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                    _ws.Cells["A4"].Style.FillPattern.SetSolid(Color.LightGray);
                    //YearMth Headers
                    List<string> _header = new List<string>();
                    for (int i = 0; i < _numofMths + 1; i++) {
                        _header.Add(_startDate.AddMonths(i).Year.ToString() + _startDate.AddMonths(i).Month.ToString("00"));
                    }
                    //Grouped Record
                    List<GetRptSuggestTranStatisticsResult> _grplst = _data.GroupBy(p => new { p.wCName }).OrderBy(p => p.Key.wCName).Select(p => p.First()).ToList();
                    //First Column
                    List<string> _CName = _grplst.Select(p => p.wCName).ToList();

                    //Start Print out headers and first column
                    string _startX = "B";
                    int _startY = 4;
                    int _charStartIndex = Array.BinarySearch(_ALChars, _startX[0]);
                    //date headers
                    for (int i = 0; i < _header.Count; i++) {
                        _ws.Cells[GetLetterColumnStr(i + _charStartIndex).ToString() + (_startY).ToString()].Value = _header[i].Insert(4, "-");
                        _ws.Cells[GetLetterColumnStr(i + _charStartIndex).ToString() + (_startY).ToString()].SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        _ws.Cells[GetLetterColumnStr(i + _charStartIndex).ToString() + (_startY).ToString()].Style.FillPattern.SetSolid(Color.LightGray);
                    }
                    //first column
                    _startX = "A";
                    _startY = 5;
                    for (int i = 0; i < _CName.Count; i++) {
                        _ws.Cells[_startX + (_startY + i).ToString()].Value = _CName[i];
                        _ws.Cells[_startX + (_startY + i).ToString()].Style.HorizontalAlignment = HorizontalAlignmentStyle.Left;
                        _ws.Cells[_startX + (_startY + i).ToString()].SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                    }
                    //Data
                    _startX = "B";
                    _startY = 5;
                    string _datastartX = _startX;
                    int _datastartY = _startY;
                    _charStartIndex = Array.BinarySearch(_ALChars, _startX[0]);
                    int _rowNum = 0;
                    foreach (GetRptSuggestTranStatisticsResult _rec in _grplst)
                    {
                        //find all matched records with the same name
                        List<GetRptSuggestTranStatisticsResult> _matchRec = _data.Where(p => p.wCName.Equals(_rec.wCName)).OrderBy(p => p.wYearMth).ToList();
                        for (int i = 0, c = 0; i < _header.Count; i++) {
                            //if match record, put value, else put null
                            if (_header[i].Equals(_matchRec[c].wYearMth)) {
                                _ws.Cells[GetLetterColumnStr(i + _charStartIndex) + (_rowNum + _startY).ToString()].Value = _matchRec[c].wCount.Value;
                                _ws.Cells[GetLetterColumnStr(i + _charStartIndex) + (_rowNum + _startY).ToString()].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                                if (_matchRec.Count - 1 > c)
                                    c++;
                            }
                            else {
                                _ws.Cells[GetLetterColumnStr(i + _charStartIndex) + (_rowNum + _startY).ToString()].Value = null;
                                _ws.Cells[GetLetterColumnStr(i + _charStartIndex) + (_rowNum + _startY).ToString()].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                            }
                            _ws.Cells[GetLetterColumnStr(i + _charStartIndex) + (_rowNum + _startY).ToString()].SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        }
                        _rowNum++;
                    }
                    //Total
                    _rowNum = _rowNum + _datastartY;
                    _ws.Cells["A" + (_rowNum).ToString()].Value = Lang.txtTotalNum + " :";
                    _ws.Cells["A" + (_rowNum).ToString()].Style.FillPattern.SetSolid(Color.LightGray);
                    _startX = "B";
                    _startY = _rowNum;
                    _charStartIndex = Array.BinarySearch(_ALChars, _startX[0]);
                    //Apply sum Formula
                    for (int i = 0; i < _header.Count; i++) {
                        _ws.Cells[GetLetterColumnStr(i + _charStartIndex) + (_startY).ToString()].Formula = String.Format("=SUM({0}{1}:{0}{2})", GetLetterColumnStr(i + _charStartIndex), _datastartY.ToString(), (_rowNum - 1).ToString());
                        _ws.Cells[GetLetterColumnStr(i + _charStartIndex) + (_startY).ToString()].Style.FillPattern.SetSolid(Color.LightGray);
                    }

                    //auto fit
                    int _columnCount = _ws.CalculateMaxUsedColumns();
                    for (int i = 0; i < _columnCount; i++)
                        _ws.Columns[i].AutoFit(1, _ws.Rows[1], _ws.Rows[_ws.Rows.Count - 1]);
                }
                else {
                    _ws.Cells["A4"].Value = Lang.txtMsgNoRecord;
                }

                return ExportExcelStream(__excel);
            }
            catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }

        private string GetLetterColumnStr(int index) {
            //input index will return the column, 0-25 -> A-Z, 26-51 -> AA-AZ.....
            //currently will only work on max of 2 alpha letter column
            string _str = String.Empty;
            char[] _ALChars = "ABCDEFGHIJKLMNOPQRSTUVWXYZ".ToCharArray();
            int _quotient = index / _ALChars.Length;
            int _reminder = index % _ALChars.Length;
            if (_quotient == 0 && index <= (_ALChars.Length - 1)) return _ALChars[index].ToString();

            _str = (_ALChars[_quotient - 1].ToString() + _ALChars[_reminder].ToString());
            return _str;
        }
    }
}