using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Drawing;
using System.Linq;

namespace RollsMary.Data.Infos.Report.Store {

    /// <summary>
    ///  26.月息單管理 OR 凍結存款單Entry->報表
    ///  Export26CapitalTranReport
    /// </summary>
    public class ExRptCapitalTranReport : BaseExcelReport, IExcelReport {

        public ExRptCapitalTranReport(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            string pLocation = "";
            string pLocationName = "";
            string pIsInternal = "N";
            string pIsInternalUse = "N";
            bool pShowUsrId = true;
            string pIsSysTran = "";
            string pDept = "";

            if (__valCollect["pAgentCName"] is string) pAgentCName = __valCollect["pAgentCName"].ToString();
            if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);
            if (__valCollect["pCageCodeIn"] is string) pCageCodeIn = __valCollect["pCAgeCodeIn"].ToString();
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
            if (__valCollect["pType"] is string) pType = __valCollect["pType"].ToString();
            if (__valCollect["pTranType"] is string) pTranType = __valCollect["pTranType"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pStatus"] is string) pStatus = __valCollect["pStatus"].ToString();
            if (__valCollect["pRefNo"] is string) pRefNo = __valCollect["pRefNo"].ToString();
            if (__valCollect["pLocation"] is string) pLocation = __valCollect["pLocation"].ToString();
            if (__valCollect["pLocationName"] is string) pLocationName = __valCollect["pLocationName"].ToString();
            if (__valCollect["pLocationGrp"] is string) pLocationGrp = __valCollect["pLocationGrp"].ToString();
            if (__valCollect["pIsInternal"] is string) pIsInternal = __valCollect["pIsInternal"].ToString();
            if (__valCollect["pIsInternalUse"] is string) pIsInternalUse = __valCollect["pIsInternalUse"].ToString();
            if (__valCollect["pShowUsrId"] is string) pShowUsrId = __valCollect["pShowUsrId"].ToString() == "Y" ? true : false;
            if (__valCollect["pIncludeInactiveAccount"] is string) pIncludeInactiveAccount = __valCollect["pIncludeInactiveAccount"].ToString();
            if (__valCollect["pDept"] is string) pDept = __valCollect["pDept"].ToString();
            //if (__valCollect["pIssueInterestDay"] is string) int.TryParse(__valCollect["pIssueInterestDay"].ToString(), out pIssueInterestDay);

            string _templatePath = __currDirectory + "ExcelTemplate\\RptCapitalTranTemp.xlsx";// Server.MapPath("~/ExcelTemplate/RptCapitalTranTemp.xlsx");
            ReportInfo _info = new ReportInfo();
            try {
                if (pCompNo == 0)
                    pCompaniesStr = Lang.global_txtAll;
                else {
                    string _companiesStr = _info.GetRptFnCompaniesStr(String.Empty, String.Empty, pCompNo, StatusType.ALL);
                    if (_companiesStr != null) {
                        pCompaniesStr = _companiesStr;
                    }
                }

                List<GetRptChipCapitalTranByTypeResult> _lstMain = _info.GetChipCapitalTranByType(pAgentCodeIn, pTranType, pType, pLineGrp, pFDate, pTDate, pCompNo, pCageCodeIn, pAgentCName, "", pStatus, "CH", 0, pLocation, pLocationGrp, pIsInternal, "", pIsInternalUse, pIsSysTran, pIncludeInactiveAccount, pDept);

                if (!__isMacauTime && _lstMain.Count() > 0) {
                    foreach (GetRptChipCapitalTranByTypeResult _rec in _lstMain) {
                        if (_rec.wCurDateTime != null) {
                            _rec.wCurDateTime = ((DateTime)_rec.wCurDateTime).AddHours(-8).AddHours(__timeZoneDiff);
                            ((DateTime)_rec.wCurDateTime).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.wCurDateTime)) ? 1 : 0);
                        }
                        if (_rec.wOrgDate != null) {
                            _rec.wOrgDate = ((DateTime)_rec.wOrgDate).AddHours(-8).AddHours(__timeZoneDiff);
                            ((DateTime)_rec.wOrgDate).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.wOrgDate)) ? 1 : 0);
                        }
                    }
                    if (pFDate != null) {
                        pFDate = ((DateTime)pFDate).AddHours(-8).AddHours(__timeZoneDiff);
                        ((DateTime)pFDate).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)pFDate)) ? 1 : 0);
                    }
                    if (pTDate != null) {
                        pTDate = ((DateTime)pTDate).AddHours(-8).AddHours(__timeZoneDiff);
                        ((DateTime)pTDate).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)pTDate)) ? 1 : 0);
                    }
                }

                if (pRefNo != "") {
                    _lstMain = _lstMain.Where(q => q.wRefNo == pRefNo).ToList();
                }
                //List<vwCapitalTran> _lst = new List<vwCapitalTran>();
                //IQueryable<vwCapitalTran> _qlst = __wcf.GetVwCapitalTranByTypeByFilter(pTranType, pType, pLineGrp, pFDate, pTDate, pCompNo, pIssueInterestDay);
                //_qlst = _qlst.OrderByDescending(q => q.wCurDateTime);
                //if (!String.IsNullOrEmpty(pAgentCName))
                //    _qlst = _qlst.Where(q => q.wAgentCName == pAgentCName);
                //if (pStatus != "") {
                //    _qlst = _qlst.Where(w => w.wStatus == pStatus);
                //}

                //_lst = _qlst.ToList();
                //if (!String.IsNullOrEmpty(pAgentCodeIn)) {
                //    // SHD_MODE --------------------------------------------------------------------------
                //    var _agent = __wcf.GetMAgentByCodeIn(pAgentCodeIn);
                //    List<fnGetLevelListWithFilter_Result> _SHDagentCodeInLst = new List<fnGetLevelListWithFilter_Result>();
                //    _SHDagentCodeInLst.Add(new fnGetLevelListWithFilter_Result() { wAgentCodeIn = pAgentCodeIn });
                //    if (_agent.Any()) {
                //        if (_agent.FirstOrDefault().wAgentLevel == "1" && _agent.FirstOrDefault().wType == "AGENT") {
                //            DateTime _toDate = pTDate.Value.Date;
                //            string _yearMth = __wcf.GetMSettlePeriod().Where(q => _toDate >= q.wStartDate && _toDate <= q.wEndDate).Max(q => q.wYear + q.wMonth) ?? __localDateTimeNow.ToString("yyyyMM");
                //            _SHDagentCodeInLst.AddRange(__wcf.GetLevelListWithFilter(null, _yearMth, "N", "N", "", pAgentCodeIn, 0, "Y").ToList());
                //        }
                //    }
                //    _lst = _lst.Where(q => _SHDagentCodeInLst.Select(r => r.wAgentCodeIn).Contains(q.wAgentCodeIn)).ToList();
                //    //------------------------------------------------------------------------------------
                //    //_lst = _lst.Where(q => q.wAgentCodeIn == pAgentCodeIn);
                //}

                ////foreach (vwChipTran _r in _lst)
                ////{
                ////    _r.wTranType = (_r.wTranType == "CS") ? "存入" : "提取";
                ////    _r.wCashChip /= 10000;
                ////    _r.wTotSetAmt_Cash /= 10000;
                ////}
                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];
                //月息單報表
                _ws.Cells["A1"].Value = __compGroupName + (pType == "M" ? Lang.typeCAPITALTRANTMP_Report : Lang.typeCAPITALTRANH_Report);
                _ws.Cells["A1"].Value += ("(" + pCompaniesStr + ")");
                _ws.Cells["B3"].Value = pAgentCName;// +((pAgentCodeIn != "") ? ("(" + pAgentCodeIn + ")") : "");
                if (_ws.Cells["B3"].Value.ToString() == "")
                    _ws.Cells["B3"].Value = Lang.global_txtAll;
                _ws.Cells["M3"].Value = __compMainName;
                _ws.Cells["M4"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                _ws.Cells["B4"].Value = Lang.txtFr + " " + ((pFDate == null) ? Lang.txtPreliminary : pFDate.Value.ToString(ConstantString.STR_DATEMINUTE)) + " " + Lang.global_txtTo + " " + ((pTDate == null) ? Lang.txtLatest : pTDate.Value.ToString(ConstantString.STR_DATEMINUTE));
                _ws.Cells["B2"].Value = pLocationName;

                if (_lstMain.Count == 0) {
                    _ws.Cells["A6"].Value = Lang.txtMsgNoRecord;
                }

                var _Currlst = from q in _lstMain
                               group q.wCurrCode
                               by new { q.wCurrCode };

                int _CurWorksheets = 0;

                //loop for add sheets
                foreach (var _Curr in _Currlst) {
                    _ws = __excel.Worksheets[0];
                    if (_CurWorksheets > 0) {
                        _ws = __excel.Worksheets.AddCopy(string.IsNullOrWhiteSpace(_Curr.Key.wCurrCode) ? "NIL" : _Curr.Key.wCurrCode, _ws);
                    } else {
                        _ws.Name = string.IsNullOrWhiteSpace(_Curr.Key.wCurrCode) ? "NIL" : _Curr.Key.wCurrCode;
                    }

                    _ws.Cells["E2"].Value = _Curr.Key.wCurrCode;// __wcf.GetCurrCode(pLocation);

                    _CurWorksheets++;
                }

                //reset sheet
                _CurWorksheets = 0;
                foreach (var _Curr in _Currlst) {
                    _ws = __excel.Worksheets[_CurWorksheets];

                    List<GetRptChipCapitalTranByTypeResult> _lst = _lstMain.Where(q => q.wCurrCode == _Curr.Key.wCurrCode).ToList();

                    int _startRow = 6;

                    if (_lst.Count() > 0) {
                        int _rowNum = _startRow;
                        string _rowNumStr = _rowNum.ToString();
                        char[] _ALChars = "I".ToCharArray();

                        foreach (var item in _lst) {
                            _ws.Cells["A" + _rowNumStr].Value = item.wCurDateTime.ToString(ConstantString.STR_DATEMINUTE);
                            _ws.Cells["B" + _rowNumStr].Value = item.wOrgDate.ToString(ConstantString.STR_DATE);
                            _ws.Cells["C" + _rowNumStr].Value = item.wRefNo;
                            //_ws.Cells["D" + _rowNumStr].Value = item.wCompCName;
                            _ws.Cells["D" + _rowNumStr].Value = item.wCageCName;
                            _ws.Cells["E" + _rowNumStr].Value = item.wAgentCode_Display;
                            _ws.Cells["F" + _rowNumStr].Value = item.wAgentCName;
                            _ws.Cells["G" + _rowNumStr].Value = item.wDepositor;
                            //     _ws.Cells["H" + _rowNumStr].Value = item.wTranTypeDesc;
                            //temp remark, 等待sp更新
                            _ws.Cells["H" + _rowNumStr].Value = item.wTranType == "CS" ? Lang.typeChipTran_CS : Lang.typeChipTran_CR;

                            _ws.Cells["I" + _rowNumStr].Value = (item.wCashChip_Num / 10000) * ((item.wTranType == "CS") ? 1 : -1);
                            _ws.Cells["J" + _rowNumStr].Value = item.wRate;
                            _ws.Cells["K" + _rowNumStr].Value = item.wDayIssueInterest;
                            _ws.Cells["L" + _rowNumStr].Value = item.wRemark;
                            _ws.Cells["M" + _rowNumStr].Value = item.wSysRemark;
                            _ws.Cells["N" + _rowNumStr].Value = item.wDate.ToString(ConstantString.STR_DATE);
                            _ws.Cells["O" + _rowNumStr].Value = pShowUsrId ? item.wUsrId : item.wUserName;
                            _ws.Cells["P" + _rowNumStr].Value = item.wDeptCName;

                            foreach (char _c in _ALChars) {
                                _ws.Cells[_c + _rowNumStr].Style.NumberFormat = "#,##0.0###;#,##0.0###";
                                _ws.Cells[_c + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                            }

                            _rowNum++;
                            _rowNumStr = _rowNum.ToString();
                        }

                        int _endRow = _rowNum;
                        if (_endRow > 0) {
                            CellRange crr = _ws.Rows[_endRow - 1].Cells;
                            crr["H"].Value = Lang.txtSum + ":";
                            foreach (char _c in _ALChars) {
                                crr[_c.ToString()].Formula = String.Format("=SUM(" + _c + "{0}:" + _c + "{1})", _startRow, _endRow - 1);
                                //crr[_c.ToString()].Style.NumberFormat = "#,##0.0###;#,##0.0###";
                                crr[_c.ToString()].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                            }
                            char[] _ALCharsAll = "HI".ToCharArray();
                            foreach (char _c in _ALCharsAll) {
                                crr[_c.ToString()].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                            }
                        }
                    }
                    _CurWorksheets++;
                }
                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);// SysUtil.WriteEvtLog("error", "ExcelExport-ExportAtRptChipTran excel", ex);
            }

            return __streamArr;
        }
    }
}
