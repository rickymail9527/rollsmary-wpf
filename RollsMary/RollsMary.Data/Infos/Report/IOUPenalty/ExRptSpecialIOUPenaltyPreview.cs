using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Drawing;
using System.Linq;
using GemBox.Spreadsheet;
using RollsMary.Share.Resources;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Data.DataContext.StaticSysContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 46. M息現況報表 (預視此月份罰息) 海外及營運
    ///Export46RptSpecialIOUPenaltyPreview
    /// </summary>
    public class ExRptSpecialIOUPenaltyPreview : BaseExcelReport, IExcelReport {

        public ExRptSpecialIOUPenaltyPreview(NameValueCollection valCollect) {            
            __valCollect = valCollect;
            InitParam();
        }

        public byte[] ExportExcelReport() {
            //int pCompMainNo = -1;
            string pAgentName = "";
            string pPreview = "Y";
            string pShowDisable = "Y";
            string pShowRemainPenalty = "Y";
            string pPenaltyType = "";
            DateTime? pGenerateDate = null;
            string pMainCageCodeIn = "";
            //if (__valCollect["pCompMainNo"] is string) if (!Int32.TryParse(__valCollect["pCompMainNo"].ToString(), out pCompMainNo)) pCompMainNo = -1;
            if (__valCollect["pCompNo"] is string) if (!Int32.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo)) pCompNo = -1;
            if (__valCollect["pMainCageCodeIn"] is string) pMainCageCodeIn = __valCollect["pMainCageCodeIn"].ToString();
            if (__valCollect["pCageCodeIn"] is string) pCageCodeIn = __valCollect["pCageCodeIn"].ToString();
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pGenerateDate"] is string) pGenerateDate = Utils.StringToDateTime(__valCollect["pGenerateDate"].ToString());
            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pShowDisable"] is string) pShowDisable = __valCollect["pShowDisable"].ToString();
            if (__valCollect["pShowRemainPenalty"] is string) pShowRemainPenalty = __valCollect["pShowRemainPenalty"].ToString();
            if (__valCollect["pShowLineGrp"] is string) pShowLineGrp = __valCollect["pShowLineGrp"].ToString();
            if (__valCollect["pPreview"] is string) pPreview = __valCollect["pPreview"].ToString();
            if (__valCollect["pUpdBy"] is string) pUpdBy = __valCollect["pUpdBy"].ToString();
            if (__valCollect["pPenaltyType"] is string) pPenaltyType = __valCollect["pPenaltyType"].ToString();

            string _templatePath = __currDirectory + "ExcelTemplate\\RptIOUPenaltyPreview.xlsx"; //   Server.MapPath("~/ExcelTemplate/RptIOUPenaltyPreview.xlsx");

            try {
                //*wcf start
                var rpt = new ReportInfo();
                List<GetSpecialIOUPenalty_DtlResult> _lst = new List<GetSpecialIOUPenalty_DtlResult>();
                List<GetSpecialIOUPenalty_DtlResult> _tmplst = new List<GetSpecialIOUPenalty_DtlResult>();
                //List<mLookUp> _countryName = __wcf.GetMLookUp().Where(q => q.wType == "COUNTRY").ToList();
                List<GetRptLookUpResult> _countryName = rpt.GetRptLookUpList("", "COUNTRY", "", "");

                string _year = pYearMth.Substring(0, 4);
                string _month = pYearMth.Substring(4, 2);
                Int64 _pUpdBy = 0;
                Int64.TryParse(pUpdBy, out _pUpdBy);
                _tmplst = rpt.GetSpecialIOUPenalty_Dtl(pCompMainNo, pCompNo, pMainCageCodeIn, pCageCodeIn, pAgentCodeIn, "", pGenerateDate, pYearMth, null, null, pLineGrp, pShowDisable, pShowRemainPenalty,
                                              pShowLineGrp, pPreview, _pUpdBy, pPenaltyType);

                __excel = ExcelFile.Load(_templatePath);

                int _excelSheet = 0;
                int _excelSheetCount = 0;

                if (_tmplst.Count > 0) {
                    _excelSheetCount = _tmplst.GroupBy(p => new { p.wCompLocation }).Select(g => g.First()).ToList().Count();
                    foreach (var _header in _tmplst.GroupBy(p => new { p.wCompLocation }).Select(g => g.First()).ToList()) {
                        _lst = _tmplst.Where(q => q.wCompLocation == _header.wCompLocation).ToList();
                        _lst = (from e in _lst
                                orderby e.wAgentCode, e.wRefNo, ((e.wRtnDate_Dtl.HasValue) ? __localDateTimeNow : e.wRtnDate_Dtl)
                                select e).ToList();
                        if (_excelSheet + 1 != _excelSheetCount) {
                            __excel.Worksheets.AddCopy(string.IsNullOrWhiteSpace(_header.wCompLocation) ? "NIL" : _header.wCompLocation, __excel.Worksheets[_excelSheet]);
                        }
                        ExcelWorksheet _ws = __excel.Worksheets[_excelSheet];
                        _ws.Name = _countryName.Where(q => q.wCode == _header.wCompLocation).FirstOrDefault().wTitle;
                        _excelSheet++;

                        //M息現況報表(本月預視)
                        _ws.Cells["A1"].Value = __compGroupName + (pPenaltyType == "F" ? Lang.global_txtForeign : (pPenaltyType == "Y" ? Lang.txtOperating : Lang.global_txtSpecialIOULoan)) + Lang.txtRptIOUPenaltyPreview;
                        _ws.Cells["A1"].Value += Lang.typeRIOUPENALTYSTARPT_Report + " (" + Lang.txtPreMOfTM + ")";
                        _ws.Cells["C2"].Value = (pAgentCode != "") ? (pAgentName + "(" + pAgentCode + ")") : Lang.global_txtAll;
                        _ws.Cells["H2"].Value = pYearMth + " (" + pGenerateDate.Value.ToString(ConstantString.STR_DATE) + ")";
                        _ws.Cells["V2"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                        _ws.Cells["R2"].Value = Lang.txtPrintLocation + ": " + __compMainName;
                        int _startRowNum = 5;
                        long? _penaltyRID = null;
                        long? _iouRID = null;

                        int _rowNum = _startRowNum;
                        string _rowNumStr = _rowNum.ToString();

                        List<int> _subSumRowList = new List<int>();
                        char[] _ALChars = "NOV".ToCharArray();
                        char[] _ALCharsM = "HKQRW".ToCharArray();
                        char[] _ALCharsSum = "HKR".ToCharArray();

                        foreach (var item in _lst) {
                            // Header
                            if (_penaltyRID != item.wPenaltyRID || _iouRID != item.wIOURid) {
                                _ws.Cells["A" + _rowNumStr].Value = item.wDisPerm;
                                _ws.Cells["B" + _rowNumStr].Value = item.wDisCur;
                                _ws.Cells["C" + _rowNumStr].Value = item.wAgentCode_Display;
                                //_ws.Cells["C" + _rowNumStr].Value = item.wAgentCode;
                                _ws.Cells["D" + _rowNumStr].Value = item.wAgentName;
                                _ws.Cells["E" + _rowNumStr].Value = item.wBorrower;
                                _ws.Cells["F" + _rowNumStr].Value = item.wRefNo;
                                _ws.Cells["G" + _rowNumStr].Value = (item.wCreateDate == null) ? "" : ((DateTime)item.wCreateDate).ToString(ConstantString.STR_DATE);
                                _ws.Cells["H" + _rowNumStr].Value = item.wIOUAmount;
                                _ws.Cells["I" + _rowNumStr].Value = (item.wPenaltyStartDate == null) ? "" : ((DateTime)item.wPenaltyStartDate).ToString(ConstantString.STR_DATE);
                                _ws.Cells["J" + _rowNumStr].Value = item.wCreditDay;
                                _ws.Cells["K" + _rowNumStr].Value = item.wRemainAmt;
                                _ws.Cells["L" + _rowNumStr].Value = item.wOverDueDay;;
                                _ws.Cells["M" + _rowNumStr].Value = item.wPenaltyDays;
                                _ws.Cells["N" + _rowNumStr].Value = item.wTotPenalty;
                                _ws.Cells["O" + _rowNumStr].Value = item.wRemainPenalty;
                                _ws.Cells["P" + _rowNumStr].Value = item.wYearMth;
                                _penaltyRID = item.wPenaltyRID;
                                _iouRID = item.wIOURid;
                            }
                            // Detail
                            _ws.Cells["Q" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                            _ws.Cells["W" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                            _ws.Cells["Q" + _rowNumStr].Value = item.wBFRemain_Dtl;
                            _ws.Cells["R" + _rowNumStr].Value = item.wRtnAmt_Dtl;
                            _ws.Cells["S" + _rowNumStr].Value = (item.wRtnDate_Dtl == null) ? "" : ((DateTime)item.wRtnDate_Dtl).ToString(ConstantString.STR_DATE);
                            _ws.Cells["T" + _rowNumStr].Value = item.wPenaltyDays_Dtl;
                            _ws.Cells["U" + _rowNumStr].Value = item.wPenaltyRate_Dtl;
                            _ws.Cells["V" + _rowNumStr].Value = item.wCurPenalty_Dtl;
                            _ws.Cells["W" + _rowNumStr].Value = item.wRemainAmt_Dtl;
                            // For Filter
                            _ws.Cells["Y" + _rowNumStr].Value = item.wAgentCode_Display;
                            //_ws.Cells["Y" + _rowNumStr].Value = item.wAgentCode;
                            _ws.Cells["Z" + _rowNumStr].Value = item.wRefNo;

                            foreach (char _c in _ALChars) {
                                _ws.Cells[_c + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                                _ws.Cells[_c + _rowNumStr].Style.NumberFormat = "#,##0;-#,##0";
                            }

                            foreach (char _c in _ALCharsM) {
                                _ws.Cells[_c + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                                _ws.Cells[_c + _rowNumStr].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                            }

                            _rowNum++;
                            _rowNumStr = _rowNum.ToString();
                        }

                        CellRange crr = _ws.Rows[_rowNum - 1].Cells;

                        crr["A"].Value = Lang.txtSum + ":";
                        foreach (char _c in _ALChars) {
                            crr[_c.ToString()].Formula = String.Format("=SUM(" + _c + "{0}:" + _c + "{1})", _startRowNum, _rowNum - 1);
                            crr[_c.ToString()].Style.NumberFormat = "#,##0;-#,##0";
                            crr[_c.ToString()].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                        }

                        foreach (char _c in _ALCharsSum) {
                            crr[_c.ToString()].Formula = String.Format("=SUM(" + _c + "{0}:" + _c + "{1})", _startRowNum, _rowNum - 1);
                            crr[_c.ToString()].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                            crr[_c.ToString()].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                        }
                    }
                }
                else {
                    ExcelWorksheet _ws = __excel.Worksheets[0];
                    //M息現況報表(本月預視)
                    _ws.Cells["A1"].Value = __compGroupName + (pPenaltyType == "F" ? Lang.global_txtForeign : (pPenaltyType == "Y" ? Lang.txtOperating : Lang.global_txtSpecialIOULoan)) + Lang.txtRptIOUPenaltyPreview;
                    _ws.Cells["A1"].Value += Lang.typeRIOUPENALTYSTARPT_Report + " (" + Lang.txtPreMOfTM + ")";
                    _ws.Cells["C2"].Value = (pAgentCode != "") ? (pAgentName + "(" + pAgentCode + ")") : Lang.global_txtAll;
                    _ws.Cells["H2"].Value = pYearMth + " (" + pGenerateDate.Value.ToString(ConstantString.STR_DATE) + ")";
                    _ws.Cells["V2"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                    int _startRowNum = 5;

                    _ws.Cells["A" + _startRowNum.ToString()].Value = Lang.txtMsgNoRecord;
                }
                return ExportExcelStream(__excel);
                // end wcf*/
            }
            catch (Exception ex) {
                //  Response.Write(ex.Message);
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }
    }
}