using GemBox.Spreadsheet;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Specialized;
using System.Drawing;
using System.Linq;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 34.消費管理->報表
    ///  Export34RptExpenseTran
    /// </summary>
    public class ExRptExpenseTranReport : BaseExcelReport, IExcelReport {

        public ExRptExpenseTranReport(NameValueCollection valCollect) {
            __valCollect = valCollect;
        }

        public byte[] ExportExcelReport() {
            string pAgentCode = "";
            string pVoucherNo = "";
            string pRoomNo = "";
            string pExpSite = "";
            string pExpCategory = "";
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pCompNo"] is string) if (!Int32.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo)) pCompNo = -1;
            //if (__valCollect["bCageCodeIn"] is string) bCageCodeIn = __valCollect["bCageCodeIn"].ToString();
            if (__valCollect["pCageCodeIn"] is string) pCageCodeIn = __valCollect["pCageCodeIn"].ToString();
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();
            if (__valCollect["pExpCode"] is string) pExpCode = __valCollect["pExpCode"].ToString();
            if (__valCollect["pExpCategory"] is string) pExpCategory = __valCollect["pExpCategory"].ToString();
            if (__valCollect["pPrtGrp"] is string) pPrtGrp = __valCollect["pPrtGrp"].ToString();
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());//DateTime.TryParse(__valCollect["pFDate"].ToString(), out pFDate);
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());//DateTime.TryParse(__valCollect["pTDate"].ToString(), out pTDate);
            if (__valCollect["pVoucherNo"] is string) pVoucherNo = __valCollect["pVoucherNo"].ToString();
            if (__valCollect["pRoomNo"] is string) pRoomNo = __valCollect["pRoomNo"].ToString();
            if (__valCollect["pExpSite"] is string) pExpSite = __valCollect["pExpSite"].ToString();
            if (__valCollect["pKioskType"] is string) pKioskType = __valCollect["pKioskType"].ToString();
            if (__valCollect["pLocationGrp"] is string) pLocationGrp = __valCollect["pLocationGrp"].ToString();
            //wcf start
            var _info = new ReportInfo();
            __showReturn = pShowReturn;
            var _expList = _info.GetVwExpTranAgentCodeInByFilter(pLineGrp, pCompNo, pCageCodeIn, pAgentCodeIn,
                                                pExpCode, pExpCategory, pPrtGrp, pFDate, pTDate, pVoucherNo, pRoomNo, "", pExpSite)
                                                .Where(q => pLocationGrp == "" || q.wCompLocationGrp == pLocationGrp)
                                                .OrderBy(o => o.wAgentCode).ThenByDescending(od => od.wDate).ThenByDescending(od => od.wCurDateTime);
            if (!__isMacauTime && _expList.Count() > 0) {
                foreach (var _rec in _expList) {
                    if (_rec.wCurDateTime != null) {
                        _rec.wCurDateTime = ((DateTime)_rec.wCurDateTime).AddHours(-8).AddHours(__timeZoneDiff);
                        ((DateTime)_rec.wCurDateTime).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.wCurDateTime)) ? 1 : 0);
                    }
                }
            }
            if (pCompNo == 0)
                pCompaniesStr = Lang.typeCompAll.ToString();
            else {
                try {
                    //if (__wcf.GetMCompany().Where(q => q.wCompNo == pCompNo).Count() >= 0)
                    //    pCompaniesStr = __wcf.GetMCompany().Where(q => q.wCompNo == pCompNo).FirstOrDefault().wCName;
                    string _pCompaniesStr = _info.GetRptFnCompaniesStr(String.Empty, String.Empty, pCompNo, StatusType.ALL);
                    if (_pCompaniesStr != null) {
                        pCompaniesStr = _pCompaniesStr;
                    }
                } catch (Exception ex) {
                    //SysUtil.WriteEvtLog("error", "ActiveReport-rExpenseTranReport pCompaniesStr", ex);
                    AcsUtils.WriteEvtLog(ex.Message, ex);
                }
            }

            string _expSiteDesc = "";
            string _currentAgent = "";
            if (pExpSite == "ALL") {
                _expSiteDesc = Lang.global_txtAll;
            } else {
                _expSiteDesc = "";
                //if (__wcf.GetMLookUp().Where(q => q.wType == "EXPSITE" && q.wCode == pExpSite).Any())
                //    _expSiteDesc = __wcf.GetMLookUp().Where(q => q.wType == "EXPSITE" && q.wCode == pExpSite).FirstOrDefault().wTitle;
                var lookUp = _info.GetRptLookUpList(string.Empty, "EXPSITE", pExpSite, "").FirstOrDefault();
                if (lookUp != null) {
                    _expSiteDesc = lookUp.wTitle;
                }
            }

            string _templateSettlePath = __currDirectory + "ExcelTemplate\\RptExpenseTran.xlsx";// Server.MapPath("~/ExcelTemplate/RptExpenseTran.xlsx");
            __excel.LoadXlsx(_templateSettlePath, XlsxOptions.None);
            ExcelWorksheet _ws = __excel.Worksheets[0];
            //消費記錄報表
            _ws.Cells["A1"].Value = __compGroupName + Lang.txtRptExpenseTran;
            _ws.Cells["B2"].Value = pCompaniesStr;
            _ws.Cells["M3"].Value = Lang.txtPrintDate + ": " + __localDateTimeNow.ToString("yyyy-MM-dd HH:mm ");
            _ws.Cells["M2"].Value = Lang.txtPrintLocation + ": " + __compMainName;
            _ws.Cells["F2"].Value = "(" + ((pFDate == null) ? "" : ((DateTime)pFDate).ToString(ConstantString.STR_DATE)) + " " + Lang.global_txtTo + " " + ((pTDate == null) ? "" : ((DateTime)pTDate).ToString(ConstantString.STR_DATE)) + ")";
            _ws.Cells["R2"].Value = (pLineGrp != "") ? Lang.txtLineGrp + ": " + pLineGrp : "";
            _ws.Cells["B3"].Value = _expSiteDesc;
            int _startRow = 5;

            if (_expList.Count() > 0) {
                int _rowNum = _startRow;
                string _rowNumStr = _rowNum.ToString();
                decimal _agentExpTotal = 0;
                _currentAgent = _expList.FirstOrDefault().wAgentCodeIn;

                int _i = 0;
                foreach (var item in _expList) {
                    _i++;
                    if (_currentAgent == item.wAgentCodeIn) {
                        _agentExpTotal = _agentExpTotal + (item.wAmount ?? 0);
                    } else {
                        //_ws.Cells["M" + (_rowNum - 1).ToString()].Style.NumberFormat = "#,###.0;-#,###.0";
                        //_ws.Cells["M" + (_rowNum - 1).ToString()].Value = _agentExpTotal;
                        _ws.Cells["T" + (_rowNum - 1).ToString()].Style.NumberFormat = "#,###.0;-#,###.0";
                        _ws.Cells["T" + (_rowNum - 1).ToString()].Value = _agentExpTotal;
                        _agentExpTotal = (item.wAmount ?? 0);
                        _currentAgent = item.wAgentCodeIn;
                    }
                    _ws.Cells["A" + _rowNumStr].Value = Convert.ToDateTime(item.wDate).ToString(ConstantString.STR_DATE);
                    _ws.Cells["B" + _rowNumStr].Value = Convert.ToDateTime(item.wInvoiceDateTime_CRM).ToString("MM/dd HH:mm");
                    //_ws.Cells["C" + _rowNumStr].Value = item.wCompCName;
                    _ws.Cells["C" + _rowNumStr].Value = item.wCageCName;
                    //_ws.Cells["D" + _rowNumStr].Value = item.wAgentCode;
                    _ws.Cells["D" + _rowNumStr].Value = item.wAgentCode_Display;
                    _ws.Cells["E" + _rowNumStr].Value = item.wAgentCName;
                    _ws.Cells["F" + _rowNumStr].Value = item.wCustName;
                    _ws.Cells["G" + _rowNumStr].Value = item.wVoucherNo;
                    _ws.Cells["H" + _rowNumStr].Value = item.wExpDesc;
                    //_ws.Cells["I" + _rowNumStr].Value = item.wCName;
                    _ws.Cells["I" + _rowNumStr].Value = (Share.Global.OptionLst.ExpCategoryOptLst.OptionsAll_ENG.Where(x => x.Key == item.wExpCategory).Any()) ?
                                                            Share.Global.OptionLst.ExpCategoryOptLst.OptionsAll_ENG.Where(x => x.Key == item.wExpCategory).FirstOrDefault().Title : item.wExpCategory;

                    //_ws.Cells["F" + _rowNumStr].Value = item.wExpDesc;
                    //_ws.Cells["G" + _rowNumStr].Value = item.wUnit;
                    //_ws.Cells["G" + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                    //_ws.Cells["H" + _rowNumStr].Value = item.wAmount;//(item.wAmount == null) ? 0.ToString("#,##0.##") : ((int)item.wAmount).ToString("#,##0.##");
                    //_ws.Cells["H" + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                    //_ws.Cells["H" + _rowNumStr].Style.NumberFormat = "#,###.0;-#,###.0";
                    //_ws.Cells["I" + _rowNumStr].Value = (item.wVoucherDt == null) ? "" : ((DateTime)item.wVoucherDt).ToString(ConstantString.STR_DATE);
                    //_ws.Cells["J" + _rowNumStr].Value = item.wRoomNo;
                    //_ws.Cells["K" + _rowNumStr].Value = item.wRemark;
                    //_ws.Cells["K" + _rowNumStr].Style.WrapText = true;
                    //_ws.Cells["L" + _rowNumStr].Value = item.wUpdCName;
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
                    //OP#35370 消費管理報表刪除折算港幣欄位
                    //_ws.Cells["O" + _rowNumStr].Value = item.wAmount * (item.wFxRateHKD ?? 1);

                    _ws.Cells["O" + _rowNumStr].Value = (item.wVoucherDt == null) ? "" : ((DateTime)item.wVoucherDt).ToString(ConstantString.STR_DATE);
                    _ws.Cells["P" + _rowNumStr].Value = item.wRoomNo;
                    _ws.Cells["Q" + _rowNumStr].Value = item.wRemark;
                    _ws.Cells["Q" + _rowNumStr].Style.WrapText = true;
                    _ws.Cells["R" + _rowNumStr].Value = item.wExtUpdBy;
                    _ws.Cells["S" + _rowNumStr].Value = item.wUpdCName;

                    char[] _ALChars = "ABCDEFGHIJKLMNOPQRST".ToCharArray();
                    foreach (char _c in _ALChars) {
                        _ws.Cells[_c + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                    }

                    _rowNum++;
                    _rowNumStr = _rowNum.ToString();
                }
                //_ws.Cells["M" + (_rowNum - 1).ToString()].Style.NumberFormat = "#,###.0;-#,###.0";
                //_ws.Cells["M" + (_rowNum - 1).ToString()].Value = _agentExpTotal;
                _ws.Cells["T" + (_rowNum - 1).ToString()].Style.NumberFormat = "#,###.0;-#,###.0";
                _ws.Cells["T" + (_rowNum - 1).ToString()].Value = _agentExpTotal;

                //
                int _endRow = _startRow + _expList.Count();
                if (_endRow > 0) {
                    CellRange crr = _ws.Rows[_endRow - 1].Cells;
                    //crr["G"].Value = Lang.txtSum+":";
                    crr["L"].Value = Lang.txtSum + ":";
                    _ws.Cells["E2"].Formula = crr["L"].Formula = String.Format("=SUM(M{0}:M{1})", _startRow, _endRow - 1);
                    _ws.Cells["E2"].Style.NumberFormat = crr["L"].Style.NumberFormat = "#,###.0;-#,###.0";
                }
                string _rowNumKioskStr = _endRow.ToString();

                //var _totalVar = from record in _expList
                //                group record by record.wCompCName into _tbl
                //                select new {
                //                    wCompName = _tbl.Key,
                //                    wTotal = _tbl.Sum(s => s.wAmount * (s.wFxRateHKD ?? 1))
                //                };
                var _totalVar = from record in _expList
                                group record by record.wCageCName into _tbl
                                select new {
                                    wCageCName = _tbl.Key,
                                    wTotal = _tbl.Sum(s => s.wAmount * (s.wFxRateHKD ?? 1))
                                };
                _totalVar = _totalVar.ToList();

                _rowNum = _endRow + 2;
                _rowNumStr = _rowNum.ToString();

                _ws.Cells["D" + _rowNumStr].Value = Lang.txtCompanySum;

                decimal _kioskTotal = 0;
                foreach (var _v in _totalVar) {
                    _rowNum++;
                    _rowNumStr = _rowNum.ToString();

                    //_ws.Cells["C" + _rowNumStr].Value = _v.wCompName;
                    _ws.Cells["C" + _rowNumStr].Value = _v.wCageCName;
                    _ws.Cells["C" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                    _ws.Cells["D" + _rowNumStr].Value = _v.wTotal;
                    _ws.Cells["D" + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                    _ws.Cells["D" + _rowNumStr].Style.NumberFormat = "#,###.0;-#,###.0";
                    _ws.Cells["D" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);

                    if (pKioskType == "Y") {
                        _kioskTotal += _v.wTotal.Value;
                    }
                }
                if (pKioskType == "Y") {
                    _ws.Cells["M" + _rowNumKioskStr].Value = _kioskTotal;
                    _ws.Cells["E2"].Value = _kioskTotal;
                }
            } else {
                _ws.Cells["A" + _startRow.ToString()].Value = Lang.txtMsgNoRecord;
            }

            if (pKioskType == "Y")
                return ExportPDF(__excel);
            else {
                return ExportExcelStream(__excel);
            }
            //end wcf*/
            return __streamArr;
        }
    }
}