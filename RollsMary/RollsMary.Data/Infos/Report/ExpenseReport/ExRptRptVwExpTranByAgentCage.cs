using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Drawing;
using System.Linq;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 38. 查數易 -> 消費 -> 報表
    /// Export38RptVwExpTranByAgentCage
    /// </summary>
    public class ExRptRptVwExpTranByAgentCage : BaseExcelReport, IExcelReport {

        public ExRptRptVwExpTranByAgentCage(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            string pAgentCodeIn = "";
            string pLineGrp = "";

            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pCompNo"] is string) if (!Int32.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo)) pCompNo = -1;
            if (__valCollect["bCageCodeIn"] is string) bCageCodeIn = __valCollect["bCageCodeIn"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            //if (__valCollect["pCompNo"] is string) if (!Int32.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo)) pCompNo = -1;
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();
            try {
                //*wcf start
                ReportInfo _info = new ReportInfo();
                __showReturn = pShowReturn;
                List<GetExpTranByAgentCageResult> _BFExpList = new List<GetExpTranByAgentCageResult>();
                try {
                    _BFExpList = _info.GetVwExpTranByAgentCage(pAgentCodeIn, bCageCodeIn, "", "", "", pYearMth, pLineGrp).ToList<GetExpTranByAgentCageResult>();
                } catch (Exception) {
                    // SysUtil.WriteEvtLog("error", "ExcelReport-rVwExpTranByAgentCage pCompaniesStr", ex);
                }

                Dictionary<string, List<GetExpTranByAgentCageResult>> _dict = new Dictionary<string, List<GetExpTranByAgentCageResult>>();

                _BFExpList = _BFExpList.OrderByDescending(od => od.wDate).ToList<GetExpTranByAgentCageResult>();
                if (_BFExpList.Count() > 0) {
                    string _curCode = "";
                    foreach (GetExpTranByAgentCageResult _rec in _BFExpList) {
                        if (!__isMacauTime) {
                            if (_rec.wCurDateTime != null) {
                                _rec.wCurDateTime = ((DateTime)_rec.wCurDateTime).AddHours(-8).AddHours(__timeZoneDiff);
                                ((DateTime)_rec.wCurDateTime).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.wCurDateTime)) ? 1 : 0);
                            }
                        }
                        _curCode = string.IsNullOrWhiteSpace(_rec.wCurCode) ? "" : _rec.wCurCode;
                        if (_dict.ContainsKey(_curCode)) {
                            _dict[_curCode].Add(_rec);
                        } else {
                            _dict.Add(_curCode, new List<GetExpTranByAgentCageResult>() { _rec });
                        }
                    }
                }
                string _templateSettlePath = __currDirectory + "ExcelTemplate\\RptExpenseTran.xlsx";

                __excel.LoadXlsx(_templateSettlePath, XlsxOptions.None);
                ExcelWorksheet _tempWS = __excel.Worksheets[0];
                //消費記錄報表
                _tempWS.Cells["A1"].Value = __compGroupName + Lang.txtRptExpenseTran;
                _tempWS.Cells["B2"].Value = pCompaniesStr;
                _tempWS.Cells["M2"].Value = Lang.txtPrintDate + ": " + __localDateTimeNow.ToString("yyyy-MM-dd HH:mm ");
                _tempWS.Cells["M3"].Value = Lang.txtPrintLocation + ": " + __compMainName;
                int _startRow = 5;

                foreach (KeyValuePair<string, List<GetExpTranByAgentCageResult>> _itemLst in _dict) {
                    //if (_BFExpList.Count() > 0) {
                    ExcelWorksheet _ws = __excel.Worksheets.AddCopy(string.IsNullOrWhiteSpace(_itemLst.Key) ? "NIL" : _itemLst.Key, _tempWS);
                    int _rowNum = _startRow;
                    string _rowNumStr = _rowNum.ToString();

                    List<GetExpTranByAgentCageResult> _lst = _itemLst.Value;
                    //int _i = 0;
                    foreach (var item in _lst) {
                        //_i++;
                        _ws.Cells["A" + _rowNumStr].Value = Convert.ToDateTime(item.wDate).ToString(ConstantString.STR_DATE);
                        _ws.Cells["B" + _rowNumStr].Value = Convert.ToDateTime(item.wCurDateTime).ToString("MM/dd HH:mm");
                        //_ws.Cells["C" + _rowNumStr].Value = item.wCompCName;
                        _ws.Cells["C" + _rowNumStr].Value = item.wCageCName;
                        _ws.Cells["D" + _rowNumStr].Value = item.wAgentCode;
                        _ws.Cells["E" + _rowNumStr].Value = item.wAgentCName;
                        _ws.Cells["F" + _rowNumStr].Value = item.wCustName;
                        _ws.Cells["G" + _rowNumStr].Value = item.wVoucherNo;
                        _ws.Cells["H" + _rowNumStr].Value = item.wExpDesc;
                        _ws.Cells["I" + _rowNumStr].Value = item.wCName;
                        _ws.Cells["J" + _rowNumStr].Value = item.wUnit;
                        _ws.Cells["J" + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                        _ws.Cells["K" + _rowNumStr].Value = item.wOrgExpDesc;
                        _ws.Cells["K" + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;

                        _ws.Cells["L" + _rowNumStr].Value = item.wAmountActual_CRM;//(item.wAmount == null) ? 0.ToString("#,##0.##") : ((int)item.wAmount).ToString("#,##0.##");
                        _ws.Cells["L" + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                        _ws.Cells["L" + _rowNumStr].Style.NumberFormat = "#,###.0;-#,###.0";

                        _ws.Cells["M" + _rowNumStr].Value = item.wAmount;//(item.wAmount == null) ? 0.ToString("#,##0.##") : ((int)item.wAmount).ToString("#,##0.##");
                        _ws.Cells["M" + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                        _ws.Cells["M" + _rowNumStr].Style.NumberFormat = "#,###.0;-#,###.0";

                        _ws.Cells["N" + _rowNumStr].Value = item.wCurCode;
                        _ws.Cells["O" + _rowNumStr].Value = item.wAmountHKD;//2018-02-24 R#44410,OP#14782 [BTM API]AgentCard加消費貨幣和金額參數 (Branch:TeamB-MemberShip)

                        _ws.Cells["P" + _rowNumStr].Value = (item.wVoucherDt == null) ? "" : ((DateTime)item.wVoucherDt).ToString(ConstantString.STR_DATE);
                        _ws.Cells["Q" + _rowNumStr].Value = item.wRoomNo;
                        _ws.Cells["R" + _rowNumStr].Value = item.wRemark;
                        _ws.Cells["R" + _rowNumStr].Style.WrapText = true;
                        _ws.Cells["S" + _rowNumStr].Value = item.wExtUpdBy;
                        _ws.Cells["T" + _rowNumStr].Value = item.wUpdCName;

                        char[] _ALChars = "ABCDEFGHIJKLMNO".ToCharArray();
                        foreach (char _c in _ALChars) {
                            _ws.Cells[_c + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        }

                        _rowNum++;
                        _rowNumStr = _rowNum.ToString();
                    }

                    _ws.Cells["F2"].Value = "(" + pYearMth + ")";

                    int _endRow = _startRow + _lst.Count();
                    if (_endRow > 0) {
                        CellRange crr = _ws.Rows[_endRow - 1].Cells;
                        crr["L"].Value = DbLang.wAmtSum + ":";
                        _ws.Cells["E2"].Formula = crr["M"].Formula = String.Format("=SUM(M{0}:M{1})", _startRow, _endRow - 1);
                        _ws.Cells["E2"].Style.NumberFormat = crr["M"].Style.NumberFormat = "#,###.0;-#,###.0";
                    }
                }

                if (_BFExpList.Count == 0) {
                    _tempWS.Cells["A" + _startRow.ToString()].Value = Lang.txtMsgNoRecord;
                } else {
                    __excel.Worksheets[0].Delete();
                }

                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                //   Response.Write(ex.Message);
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }
    }
}