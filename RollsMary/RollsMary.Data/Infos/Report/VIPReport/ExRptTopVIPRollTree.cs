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
    /// 51.VIP轉碼報表 (rpt link)
    ///  Export51AtRptTopVIPRollTree
    /// </summary>
    public class ExRptTopVIPRollTree : BaseExcelReport, IExcelReport {

        public ExRptTopVIPRollTree(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            string pAgentCode = String.Empty;
            int pHolder = 0;
            int pVVIP = 0;
            int pVIP = 0;
            int pGolden = 0;
            int pNormal = 0;
            string pWithHiddenPlay = "N";//OP#44929,保密玩

            if (__valCollect["pCompNo"] is string) if (!Int32.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo)) pCompNo = -1;
            if (__valCollect["pCageCodeIn"] is string) pCageCodeIn = __valCollect["pCageCodeIn"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pAgentCode"] is string) pAgentCode = __valCollect["pAgentCode"].ToString();
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pHolder"] is string) if (__valCollect["pHolder"].ToString().Equals(ConstantString.CHECKBOXVALUE_Y)) pHolder = 1;
            if (__valCollect["pVIP"] is string) if (__valCollect["pVIP"].ToString().Equals(ConstantString.CHECKBOXVALUE_Y)) pVIP = 1;
            if (__valCollect["pVVIP"] is string) if (__valCollect["pVVIP"].ToString().Equals(ConstantString.CHECKBOXVALUE_Y)) pVVIP = 1;
            if (__valCollect["pGolden"] is string) if (__valCollect["pGolden"].ToString().Equals(ConstantString.CHECKBOXVALUE_Y)) pGolden = 1;
            if (__valCollect["pNormal"] is string) if (__valCollect["pNormal"].ToString().Equals(ConstantString.CHECKBOXVALUE_Y)) pNormal = 1;
            if (__valCollect["pWithHiddenPlay"] is string) pWithHiddenPlay = __valCollect["pWithHiddenPlay"].ToString();

            string _templatePath = __currDirectory + "ExcelTemplate\\RptTopVIPRollTree.xlsx"; // Server.MapPath("~/ExcelTemplate/RptTopVIPRollTree.xlsx");
            ReportInfo _info = new ReportInfo();
            List<GetRptTopVIPRollTreeResult> _allLst = _info.GetTopVIPRollTree(pCompNo, pCageCodeIn, pLineGrp, pAgentCodeIn, pVIP, pVVIP, pHolder, pGolden, pNormal, pWithHiddenPlay);
            Dictionary<string, List<GetRptTopVIPRollTreeResult>> _dict = new Dictionary<string, List<GetRptTopVIPRollTreeResult>>();
            if (_allLst.Count() > 0) {
                string _curCode = "";
                foreach (GetRptTopVIPRollTreeResult _rec in _allLst) {
                    _curCode = string.IsNullOrWhiteSpace(_rec.wCurrCode) ? "" : _rec.wCurrCode;
                    if (_dict.ContainsKey(_curCode)) {
                        _dict[_curCode].Add(_rec);
                    } else {
                        _dict.Add(_curCode, new List<GetRptTopVIPRollTreeResult>() { _rec });
                    }
                }
            }
            //foreach (spqGetTopVIPRollTreeResult _r in _List) {
            //    string _separator = "";
            //    string _agentType = "";
            //    if (_r.wHold == 1) {
            //        _agentType += Lang.global_txtAgentTypeShare;
            //        _separator = "/";
            //    }
            //    if (_r.rVVIP == 1) {
            //        _agentType += _separator;
            //        _agentType += Lang.txtVVIP;
            //        _separator = "/";
            //    }
            //    if (_r.rVIP == 1) {
            //        _agentType += _separator;
            //        _agentType += Lang.txtVIP;
            //        _separator = "/";
            //    }
            //    _r.rAgentCodeIn = _agentType;
            //}

            try {
                string _companiesStr = _info.GetRptFnCompaniesStr(String.Empty, String.Empty, pCompNo, StatusType.ALL);
                if (_companiesStr != null) {
                    pCompaniesStr = _companiesStr;
                    // if (_info.GetMCompany().Where(q => q.wCompNo == pCompNo).Count() >= 0)
                    //pCompaniesStr = _info.GetMCompany().Where(q => q.wCompNo == q.wCompNo).First().wCName;
                }

                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _tempWS = __excel.Worksheets[0];
                //VIP轉碼報表

                _tempWS.Cells["A1"].Value = __compGroupName + Lang.typeRTOPVIPROLLTREERPT_Report;
                string pLast1MthStr, pLast2MthStr, pLast3MthStr, pLastTree1MthStr, pLastTree2MthStr, pLastTree3MthStr;
                pLast1MthStr = DateTime.UtcNow.AddHours(8).AddMonths(-1).ToString("MMM") + DateTime.UtcNow.AddHours(8).ToString("yy") + "(" + Lang.global_txtTenk + ")";
                pLast2MthStr = DateTime.UtcNow.AddHours(8).AddMonths(-2).ToString("MMM") + DateTime.UtcNow.AddHours(8).ToString("yy") + "(" + Lang.global_txtTenk + ")";
                pLast3MthStr = DateTime.UtcNow.AddHours(8).AddMonths(-3).ToString("MMM") + DateTime.UtcNow.AddHours(8).ToString("yy") + "(" + Lang.global_txtTenk + ")";
                pLastTree1MthStr = DateTime.UtcNow.AddHours(8).AddMonths(-1).ToString("MMM") + DateTime.UtcNow.AddHours(8).ToString("yy") + "(" + Lang.global_txtTenk + ")";
                pLastTree2MthStr = DateTime.UtcNow.AddHours(8).AddMonths(-2).ToString("MMM") + DateTime.UtcNow.AddHours(8).ToString("yy") + "(" + Lang.global_txtTenk + ")";
                pLastTree3MthStr = DateTime.UtcNow.AddHours(8).AddMonths(-3).ToString("MMM") + DateTime.UtcNow.AddHours(8).ToString("yy") + "(" + Lang.global_txtTenk + ")";

                _tempWS.Cells["I4"].Value = pLast1MthStr;
                _tempWS.Cells["J4"].Value = pLast2MthStr;
                _tempWS.Cells["K4"].Value = pLast3MthStr;
                _tempWS.Cells["M4"].Value = pLastTree1MthStr;
                _tempWS.Cells["N4"].Value = pLastTree2MthStr;
                _tempWS.Cells["O4"].Value = pLastTree3MthStr;

                _tempWS.Cells["B3"].Value = pCompaniesStr;
                //_ws.Cells["M3"].Value = Lang.txtPrintDate + ": " + DateTime.Now.ToString("yyyy-MM-dd HH:mm ");
                _tempWS.Cells["P2"].Value = Lang.txtPrintLocation + ": " + __compMainName;
                _tempWS.Cells["P3"].Value = Lang.txtPrintDate + ": " + __localDateTimeNow.ToString("yyyy-MM-dd HH:mm ");

                int _tempStartRow = 5;

                foreach (KeyValuePair<string, List<GetRptTopVIPRollTreeResult>> _itemLst in _dict) {
                    ExcelWorksheet _ws = __excel.Worksheets.AddCopy(string.IsNullOrWhiteSpace(_itemLst.Key) ? "NIL" : _itemLst.Key, _tempWS);
                    _ws.Cells["C3"].Value = Lang.wCurrCode + ":";
                    _ws.Cells["D3"].Value = _itemLst.Key;
                    List<GetRptTopVIPRollTreeResult> _List = _itemLst.Value;

                    int _startRow = _tempStartRow;
                    int _rowNum = _startRow;
                    string _rowNumStr = _rowNum.ToString();

                    int _i = 0;
                    foreach (var item in _List) {
                        _i++;
                        _ws.Cells["A" + _rowNumStr].Value = item.wLineGrp;
                        _ws.Cells["B" + _rowNumStr].Value = item.wCName;
                        _ws.Cells["C" + _rowNumStr].Value = item.wAgentCode_Display;
                        //_ws.Cells["C" + _rowNumStr].Value = item.wAgentCode;
                        _ws.Cells["D" + _rowNumStr].Value = item.wAccountTypeName;

                        _ws.Cells["E" + _rowNumStr].Value = item.wAgentLevel;
                        _ws.Cells["F" + _rowNumStr].Value = item.wUpLvlAgentCode;
                        _ws.Cells["G" + _rowNumStr].Value = item.wCapitalAgentCode;

                        _ws.Cells["H" + _rowNumStr].Value = item.rNowMthAgtAmt;
                        _ws.Cells["I" + _rowNumStr].Value = item.rLast1AgtAmt;
                        _ws.Cells["J" + _rowNumStr].Value = item.rLast2AgtAmt;
                        _ws.Cells["K" + _rowNumStr].Value = item.rLast3AgtAmt;
                        _ws.Cells["L" + _rowNumStr].Value = item.rNowMthTreeAmt;
                        _ws.Cells["M" + _rowNumStr].Value = item.rLast1TreeAmt;
                        _ws.Cells["N" + _rowNumStr].Value = item.rLast2TreeAmt;
                        _ws.Cells["O" + _rowNumStr].Value = item.rLast3TreeAmt;
                        //_ws.Cells["P" + _rowNumStr].Value = item.wTel;
                        //_ws.Cells["M" + _rowNumStr].Style.WrapText = true;
                        _ws.Cells["P" + _rowNumStr].Value = item.wBonusPoint;
                        _ws.Cells["Q" + _rowNumStr].Value = item.wBonusHotel;
                        _ws.Cells["R" + _rowNumStr].Value = item.wLang1;

                        char[] _ALChars = "HIJKLMNO".ToCharArray();
                        foreach (char _c in _ALChars) {
                            _ws.Cells[_c + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                            _ws.Cells[_c + _rowNumStr].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                        }

                        char[] _ALCharsALL = "ABCDEFGHIJKLMNOPQR".ToCharArray();
                        foreach (char _c in _ALCharsALL) {
                            _ws.Cells[_c + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        }

                        _rowNum++;
                        _rowNumStr = _rowNum.ToString();
                    }
                }

                if (_allLst.Count == 0) {
                    _tempWS.Cells["A" + _tempStartRow.ToString()].Value = Lang.txtMsgNoRecord;
                } else {
                    __excel.Worksheets[0].Delete();
                }

                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }
    }
}