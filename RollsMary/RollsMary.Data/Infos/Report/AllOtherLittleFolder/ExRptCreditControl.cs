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

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    ///65. 信用監控列表
    ///Export65RptCreditControl
    /// </summary>
    public class ExRptCreditControl : BaseExcelReport, IExcelReport {

        public ExRptCreditControl(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            string pShowSubLevel = "";
            string pAgentID = "";
            string pLogInCompName = "";
            string pBadDebt = "";
            string pFreeze = "";
            string pShowAll = "";
            string _wGrpAgentCodeIn = "";
            string _wUpAgentCodeIn = "";
            string pNotHoldCommission = "";
            int pReturnDayRemind = 0;
            string pHasPlan = "";
            string pNoPlan = "";
            string pAppointmentStatus = "";

            string pLabel = "";
            string pOnlyOverdue = "";
            string pIsBookmark = "";
            string pNotShowHoldComm = "";
            int pFailFm = 0;
            int pFailTo = 0;
            int pDisConnectFm = 0;
            int pDisConnectTo = 0;
            int pAppointmentFm = 0;
            int pAppointmentTo = 0;
            int pDayPassedFm = 0;
            int pDayPassedTo = 0;
            int pNoReturnFm = 0;
            int pNoReturnTo = 0;
            int pOutStandingPenaltyFm = 0;
            int pOutStandingPenaltyTo = 0;
            decimal pOverdueFm = decimal.Zero;
            decimal pOverdueTo = decimal.Zero;
            decimal pOverdueOrderPc = decimal.Zero;
            decimal pOverdueAmtPc = decimal.Zero;
            int pCreditExpDay = 0;
            DateTime? pAppointmentDateFm = new DateTime(1900, 1, 1);
            DateTime? pAppointmentDateTo = new DateTime(1900, 1, 1);
            DateTime? pFollowDateFm = new DateTime(1900, 1, 1);
            DateTime? pFollowDateTo = new DateTime(1900, 1, 1);
            DateTime? pSolutionExpDateFm = new DateTime(1900, 1, 1);
            DateTime? pSolutionExpDateTo = new DateTime(1900, 1, 1);

            // OP#3076
            string pContactMethod = "";
            string pResponseStatus = "";
            string pStoreNoInt = "";
            string pNonNotice = "";
            string pSmallAmount = "";
            string pIsAttention = "";
            string pCreditFull = "";
            string pFirstCreditMarkerExpire = "";
            string pOnlyInterest = "";
            string pIsGroup = "";
            string pHoldComm = "";
            string pWithoutFreezeAmt = "";
            int pDayMissingContactFm = 0;
            int pDayMissingContactTo = 0;
            int pSuccessFm = 0;
            int pSuccessTo = 0;

            string pArrearage = ""; //欠消费  2018-7-11 OP#18519, 信用監控V2及報表加顯示欠消費數

            //Old
            if (__valCollect["pDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pDate"]);
            if (__valCollect["pDate"] is string) DateTime.TryParse(__valCollect["pDate"].ToString(), out pSettleDate);
            if (__valCollect["pShowSubLevel"] is string) pShowSubLevel = __valCollect["pShowSubLevel"].ToString();
            //if (__valCollect["pShowLineGrp"] is string) pShowLineGrp = __valCollect["pShowLineGrp"].ToString();
            //if (__valCollect["pShowOverDueOnly"] is string) pShowOverDueOnly = __valCollect["pShowOverDueOnly"].ToString();
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pAgentID"] is string) pAgentID = __valCollect["pAgentID"].ToString();
            if (__valCollect["pAgentCName"] is string) pAgentCName = __valCollect["pAgentCName"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            //if (__valCollect["pAgentSubLevelCName"] is string) pAgentSubLevelCName = __valCollect["pAgentSubLevelCName"].ToString();           
            if (__valCollect["pBadDebtOnly"] is string) pBadDebt = __valCollect["pBadDebtOnly"].ToString();
            if (__valCollect["pFreezeOnly"] is string) pFreeze = __valCollect["pFreezeOnly"].ToString();
            if (__valCollect["pShowALL"] is string) pShowAll = __valCollect["pShowALL"].ToString();
            if (__valCollect["pReturnDayRemind"] is string) if (!Int32.TryParse(__valCollect["pReturnDayRemind"].ToString(), out pReturnDayRemind)) pReturnDayRemind = -1;
            if (__valCollect["pNotHoldCommission"] is string) pNotHoldCommission = __valCollect["pNotHoldCommission"].ToString();

            //New
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pShowSubLevel"] is string) pShowSubLevel = __valCollect["pShowSubLevel"].ToString();
            if (__valCollect["pLabel"] is string) pLabel = __valCollect["pLabel"].ToString();
            if (__valCollect["pOnlyOverdue"] is string) pOnlyOverdue = __valCollect["pOnlyOverdue"].ToString();
            if (__valCollect["pIsBookmark"] is string) pIsBookmark = __valCollect["pIsBookmark"].ToString();
            if (__valCollect["pNotShowHoldComm"] is string) pNotShowHoldComm = __valCollect["pNotShowHoldComm"].ToString();
            if (__valCollect["pHasPlan"] is string) pHasPlan = __valCollect["pHasPlan"].ToString();
            if (__valCollect["pNoPlan"] is string) pNoPlan = __valCollect["pNoPlan"].ToString();
            if (__valCollect["pAppointmentStatus"] is string) pAppointmentStatus = __valCollect["pAppointmentStatus"].ToString();

            if (__valCollect["pFailFm"] is string) if (!Int32.TryParse(__valCollect["pFailFm"].ToString(), out pFailFm)) pFailFm = -1;
            if (__valCollect["pFailTo"] is string) if (!Int32.TryParse(__valCollect["pFailTo"].ToString(), out pFailTo)) pFailTo = -1;
            if (__valCollect["pDisConnectFm"] is string) if (!Int32.TryParse(__valCollect["pDisConnectFm"].ToString(), out pDisConnectFm)) pDisConnectFm = -1;
            if (__valCollect["pDisConnectTo"] is string) if (!Int32.TryParse(__valCollect["pDisConnectTo"].ToString(), out pDisConnectTo)) pDisConnectTo = -1;
            if (__valCollect["pAppointmentFm"] is string) if (!Int32.TryParse(__valCollect["pAppointmentFm"].ToString(), out pAppointmentFm)) pAppointmentFm = -1;
            if (__valCollect["pAppointmentTo"] is string) if (!Int32.TryParse(__valCollect["pAppointmentTo"].ToString(), out pAppointmentTo)) pAppointmentTo = -1;
            if (__valCollect["pDayPassedFm"] is string) if (!Int32.TryParse(__valCollect["pDayPassedFm"].ToString(), out pDayPassedFm)) pDayPassedFm = 0;
            if (__valCollect["pDayPassedTo"] is string) if (!Int32.TryParse(__valCollect["pDayPassedTo"].ToString(), out pDayPassedTo)) pDayPassedTo = 0;
            if (__valCollect["pNoReturnFm"] is string) if (!Int32.TryParse(__valCollect["pNoReturnFm"].ToString(), out pNoReturnFm)) pNoReturnFm = 0;
            if (__valCollect["pNoReturnTo"] is string) if (!Int32.TryParse(__valCollect["pNoReturnTo"].ToString(), out pNoReturnTo)) pNoReturnTo = 0;
            if (__valCollect["pOutStandingPenaltyFm"] is string) if (!Int32.TryParse(__valCollect["pOutStandingPenaltyFm"].ToString(), out pOutStandingPenaltyFm)) pOutStandingPenaltyFm = 0;
            if (__valCollect["pOutStandingPenaltyTo"] is string) if (!Int32.TryParse(__valCollect["pOutStandingPenaltyTo"].ToString(), out pOutStandingPenaltyTo)) pOutStandingPenaltyTo = 0;
            if (__valCollect["pOverdueFm"] is string) if (!decimal.TryParse(__valCollect["pOverdueFm"].ToString(), out pOverdueFm)) pOverdueFm = 0;
            if (__valCollect["pOverdueTo"] is string) if (!decimal.TryParse(__valCollect["pOverdueTo"].ToString(), out pOverdueTo)) pOverdueTo = 0;
            if (__valCollect["pOverdueOrderPc"] is string) if (!decimal.TryParse(__valCollect["pOverdueOrderPc"].ToString(), out pOverdueOrderPc)) pOverdueOrderPc = 0;
            if (__valCollect["pOverdueAmtPc"] is string) if (!decimal.TryParse(__valCollect["pOverdueAmtPc"].ToString(), out pOverdueAmtPc)) pOverdueAmtPc = 0;
            if (__valCollect["pCreditExpDay"] is string) if (!Int32.TryParse(__valCollect["pCreditExpDay"].ToString(), out pCreditExpDay)) pCreditExpDay = 0;
            if (__valCollect["pAppointmentDateFm"] is string) pAppointmentDateFm = Utils.StringToDateTime(__valCollect["pAppointmentDateFm"]);
            if (__valCollect["pAppointmentDateTo"] is string) pAppointmentDateTo = Utils.StringToDateTime(__valCollect["pAppointmentDateTo"]);
            if (__valCollect["pFollowDateFm"] is string) pFollowDateFm = Utils.StringToDateTime(__valCollect["pFollowDateFm"]);
            if (__valCollect["pFollowDateTo"] is string) pFollowDateTo = Utils.StringToDateTime(__valCollect["pFollowDateTo"]);
            if (__valCollect["pSolutionExpDateFm"] is string) pSolutionExpDateFm = Utils.StringToDateTime(__valCollect["pSolutionExpDateFm"]);
            if (__valCollect["pSolutionExpDateTo"] is string) pSolutionExpDateTo = Utils.StringToDateTime(__valCollect["pSolutionExpDateTo"]);

            if (__valCollect["pContactMethod"] is string) pContactMethod = __valCollect["pContactMethod"].ToString();
            if (__valCollect["pResponseStatus"] is string) pResponseStatus = __valCollect["pResponseStatus"].ToString();
            if (__valCollect["pStoreNoInt"] is string) pStoreNoInt = __valCollect["pStoreNoInt"].ToString();
            if (__valCollect["pNonNotice"] is string) pNonNotice = __valCollect["pNonNotice"].ToString();
            if (__valCollect["pSmallAmount"] is string) pSmallAmount = __valCollect["pSmallAmount"].ToString();
            if (__valCollect["pIsAttention"] is string) pIsAttention = __valCollect["pIsAttention"].ToString();
            if (__valCollect["pCreditFull"] is string) pCreditFull = __valCollect["pCreditFull"].ToString();
            if (__valCollect["pFirstCreditMarkerExpire"] is string) pFirstCreditMarkerExpire = __valCollect["pFirstCreditMarkerExpire"].ToString();
            if (__valCollect["pOnlyInterest"] is string) pOnlyInterest = __valCollect["pOnlyInterest"].ToString();
            if (__valCollect["pIsGroup"] is string) pIsGroup = __valCollect["pIsGroup"].ToString();
            if (__valCollect["pHoldComm"] is string) pHoldComm = __valCollect["pHoldComm"].ToString();
            if (__valCollect["pWithoutFreezeAmt"] is string) pWithoutFreezeAmt = __valCollect["pWithoutFreezeAmt"].ToString();
            if (__valCollect["pDayMissingContactFm"] is string) if (!Int32.TryParse(__valCollect["pDayMissingContactFm"].ToString(), out pDayMissingContactFm)) pDayMissingContactFm = 0;
            if (__valCollect["pDayMissingContactTo"] is string) if (!Int32.TryParse(__valCollect["pDayMissingContactTo"].ToString(), out pDayMissingContactTo)) pDayMissingContactTo = 0;
            if (__valCollect["pSuccessFm"] is string) if (!Int32.TryParse(__valCollect["pSuccessFm"].ToString(), out pSuccessFm)) pSuccessFm = -1;
            if (__valCollect["pSuccessTo"] is string) if (!Int32.TryParse(__valCollect["pSuccessTo"].ToString(), out pSuccessTo)) pSuccessTo = -1;
            if (__valCollect["pArrearage"] is string) pArrearage = __valCollect["pArrearage"].ToString();   //欠消费  2018-7-11 OP#18519, 信用監控V2及報表加顯示欠消費數

            try {
                //List<mLookUp> _AllHeader = new List<mLookUp>();
                var _info = new ReportInfo();
                string _template3Path = __currDirectory + "ExcelTemplate\\RptCreditControl.xlsx";// Server.MapPath("~/ExcelTemplate/RptCreditControl.xlsx");
                //List<GetRptCreditControlResult> _spqGetCreditControlReportLstAll = _info.GetCreditControlReport(pAgentCodeIn, pFDate, pShowSubLevel, pBadDebt, pFreeze, pReturnDayRemind, pNotHoldCommission, pShowAll, pLineGrp);
                List<GetRptCreditControlV2Result> _spqGetCreditControlReportLstAll = _info.GetCreditControlReport(pAgentCodeIn, pShowSubLevel, pLabel, pOnlyOverdue, pIsBookmark, pNotShowHoldComm, pFailFm, pFailTo,
                    pDisConnectFm, pDisConnectTo, pAppointmentFm, pAppointmentTo, pDayPassedFm, pDayPassedTo, pNoReturnFm, pNoReturnTo, pOutStandingPenaltyFm, pOutStandingPenaltyTo, pOverdueFm, pOverdueTo,
                    pOverdueOrderPc, pOverdueAmtPc, pCreditExpDay, pAppointmentDateFm, pAppointmentDateTo, pFollowDateFm, pFollowDateTo, pSolutionExpDateFm, pSolutionExpDateTo, pBadDebt, pFreeze, pShowAll,
                    pHasPlan, pNoPlan, pAppointmentStatus, pFDate,
                    pContactMethod, pResponseStatus, pStoreNoInt, pNonNotice, pSmallAmount, pIsAttention, pCreditFull, pFirstCreditMarkerExpire, pOnlyInterest, pIsGroup, pHoldComm,
                    pWithoutFreezeAmt, pDayMissingContactFm, pDayMissingContactTo, pSuccessFm, pSuccessTo, pLineGrp, pArrearage);

                //List<spqGetCreditControlReportResult> _spqGetCreditControlReportLst = _spqGetCreditControlReportLstAll.GroupBy(p => new { p.wAgentCodeIn }).Select(g => g.First()).ToList();
                //_spqGetCreditControlReportLst = (from e in _spqGetCreditControlReportLst
                //                                 orderby e.wGrpAgentCodeIn, e.wAgentSort, e.wAgentCodeIn
                //                                 select e).ToList();
                List<GetRptCreditControlV2Result> _spqGetCreditControlReportLst = _spqGetCreditControlReportLstAll.GroupBy(p => new { p.wAgentCodeIn }).Select(g => g.First()).ToList();
                _spqGetCreditControlReportLst = (from e in _spqGetCreditControlReportLst
                                                 orderby e.wSort1 ascending, e.wGrpAgentCodeIn ascending, e.wUpAgentLstOverDueDay descending, e.wUpAgentCodeIn ascending, e.wLstOverDueDay descending
                                                 select e).ToList();
                int _row = 6;

                string _rowId = _row.ToString();
                __excel.LoadXlsx(_template3Path, XlsxOptions.None);
                ExcelWorksheet _ws = __excel.Worksheets[0];

                if (_spqGetCreditControlReportLstAll.Count() > 0) {
                    _ws.Cells["B" + 3].Value = pSettleDate.ToString("dd/MM/yyyy");
                    if (pAgentID != "") {
                        _ws.Cells["B" + 4].Value = pAgentID;
                    } else {
                        _ws.Cells["B" + 4].Value = Lang.txtAll;
                    }

                    _ws.Cells["T3"].Value = __localDateTimeNow.ToString("dd/MM/yyyy");
                    _ws.Cells["T4"].Value = __compMainName;

                    foreach (var item in _spqGetCreditControlReportLst) {
                        var itemAll = _spqGetCreditControlReportLstAll.Where(a => a.wAgentCodeIn == item.wAgentCodeIn);
                        if (_wUpAgentCodeIn != item.wUpAgentCodeIn) {
                            if (_wGrpAgentCodeIn != item.wGrpAgentCodeIn && _wUpAgentCodeIn == "") {
                                var _spqGroupTotalAll = _spqGetCreditControlReportLstAll.Where(a => a.wGrpAgentCodeIn == item.wGrpAgentCodeIn);
                                var _spqGroupTotal = _spqGetCreditControlReportLst.Where(a => a.wGrpAgentCodeIn == item.wGrpAgentCodeIn);
                                decimal _ttlOutStanding = (decimal)(_spqGroupTotalAll.Sum(p => p.wStdOutstandingExpire) + _spqGroupTotalAll.Sum(p => p.wStdNonOutstandingExpire) + _spqGroupTotalAll.Sum(p => p.wForeignNonOutstandingExpire) + _spqGroupTotalAll.Sum(p => p.wForeignnOutstandingExpire) + _spqGroupTotalAll.Sum(p => p.wOperationNonOutstandingExpire) + _spqGroupTotalAll.Sum(p => p.wOperationOutstandingExpire));
                                decimal _expireNOutStanding = (decimal)(_spqGroupTotalAll.Sum(p => p.wStdOutstandingExpire));
                                decimal _expireYOutStanding = (decimal)(_spqGroupTotalAll.Sum(p => p.wOperationOutstandingExpire));
                                decimal _expireFOutStanding = (decimal)(_spqGroupTotalAll.Sum(p => p.wForeignnOutstandingExpire));
                                //decimal _freezeAmt = (decimal)(_spqGroupTotal.Sum(p => p.wFreezeAmt));
                                decimal _freezeAmt = (decimal)(_spqGroupTotal.Sum(p => p.wIsFreezedAmtHKD));
                                decimal _penalty = (decimal)(_spqGroupTotal.Sum(p => p.wPenalty));
                                decimal _totCreditAmt = (decimal)(_spqGroupTotal.Sum(p => p.wTotCreditAmt));
                                CreditControlHeader(_row, item.wGrpAgentCode_Display + item.wGrpAgentCName, _ws, _totCreditAmt, _ttlOutStanding, _expireNOutStanding, _expireYOutStanding, _expireFOutStanding, _freezeAmt, _penalty);
                                _row = _row + 3;
                                _rowId = _row.ToString();
                            }

                            if (_wUpAgentCodeIn != "") {
                                var _spqSubTotal = _spqGetCreditControlReportLst.Where(a => a.wUpAgentCodeIn == _wUpAgentCodeIn && a.wGrpAgentCodeIn == _wGrpAgentCodeIn);
                                var _spqSubTotalAll = _spqGetCreditControlReportLstAll.Where(a => a.wUpAgentCodeIn == _wUpAgentCodeIn && a.wGrpAgentCodeIn == _wGrpAgentCodeIn);
                                if (_spqSubTotal.Count() > 1) {
                                    //_ws.Cells["D" + _rowId].Value = "wUpAgentCodeIn";
                                    _ws.Cells["E" + _rowId].Value = _spqSubTotalAll.Sum(p => p.wStdOutstandingExpire);
                                    _ws.Cells["F" + _rowId].Value = _spqSubTotalAll.Sum(p => p.wOperationOutstandingExpire);
                                    _ws.Cells["G" + _rowId].Value = _spqSubTotalAll.Sum(p => p.wForeignnOutstandingExpire);
                                    //_ws.Cells["H" + _rowId].Value = _spqSubTotal.Sum(p => p.wFreezeAmt);
                                    _ws.Cells["H" + _rowId].Value = _spqSubTotal.Sum(p => p.wIsFreezedAmtHKD);
                                    _ws.Cells["I" + _rowId].Value = _spqSubTotal.Sum(p => p.wPenalty);
                                    _ws.Cells["J" + _rowId].Value = _spqSubTotalAll.Sum(p => p.wStdOutstandingExpire) + _spqSubTotalAll.Sum(p =>
                                        p.wOperationOutstandingExpire) + _spqSubTotalAll.Sum(p => p.wForeignnOutstandingExpire) + _spqSubTotal.Sum(p => p.wPenalty);
                                    for (int j = 4; j <= 10; j++) {
                                        _ws.Cells[_row - 1, j].Style.FillPattern.SetSolid(Color.FromArgb(217, 217, 217));
                                    }
                                    for (int j = 0; j <= 21; j++) {
                                        ExcelFrame(_row - 1, j, _ws);
                                    }
                                    _row++;
                                }
                                _rowId = _row.ToString();

                                if (_wGrpAgentCodeIn != item.wGrpAgentCodeIn) {
                                    _row++;
                                    _rowId = _row.ToString();
                                    var _spqGroupTotal = _spqGetCreditControlReportLst.Where(a => a.wGrpAgentCodeIn == item.wGrpAgentCodeIn);
                                    var _spqGroupTotalAll = _spqGetCreditControlReportLstAll.Where(a => a.wGrpAgentCodeIn == item.wGrpAgentCodeIn);
                                    decimal _ttlOutStanding = (decimal)(_spqGroupTotalAll.Sum(p => p.wStdOutstandingExpire) + _spqGroupTotalAll.Sum(p => p.wStdNonOutstandingExpire) + _spqGroupTotalAll.Sum(p => p.wForeignNonOutstandingExpire) + _spqGroupTotalAll.Sum(p => p.wForeignnOutstandingExpire) + _spqGroupTotalAll.Sum(p => p.wOperationNonOutstandingExpire) + _spqGroupTotalAll.Sum(p => p.wOperationOutstandingExpire));
                                    decimal _expireNOutStanding = (decimal)(_spqGroupTotalAll.Sum(p => p.wStdOutstandingExpire));
                                    decimal _expireYOutStanding = (decimal)(_spqGroupTotalAll.Sum(p => p.wOperationOutstandingExpire));
                                    decimal _expireFOutStanding = (decimal)(_spqGroupTotalAll.Sum(p => p.wForeignnOutstandingExpire));
                                    //decimal _freezeAmt = (decimal)(_spqGroupTotal.Sum(p => p.wFreezeAmt));
                                    decimal _freezeAmt = (decimal)(_spqGroupTotal.Sum(p => p.wIsFreezedAmtHKD));
                                    decimal _penalty = (decimal)(_spqGroupTotal.Sum(p => p.wPenalty));
                                    decimal _totCreditAmt = (decimal)(_spqGroupTotal.Sum(p => p.wTotCreditAmt));

                                    CreditControlHeader(_row, item.wGrpAgentCode_Display + item.wGrpAgentCName, _ws, _totCreditAmt, _ttlOutStanding, _expireNOutStanding, _expireYOutStanding, _expireFOutStanding, _freezeAmt, _penalty);
                                    _row = _row + 3;
                                    _rowId = _row.ToString();
                                }
                            }
                            _ws.Cells["A" + _rowId].Value = item.wUpAgentCode_Display + item.wUpAgentCName;
                            _ws.Cells["B" + _rowId].Value = item.wTotCreditAmt;
                            //_ws.Cells["A" + _rowId].Style.FillPattern.SetSolid(Color.FromArgb(255, 255, 0));
                        }

                        _wGrpAgentCodeIn = item.wGrpAgentCodeIn;
                        _wUpAgentCodeIn = item.wUpAgentCodeIn;
                        _ws.Cells["C" + _rowId].Value = item.wCreditDate != null ? Convert.ToDateTime(item.wCreditDate).ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY) : string.Empty;
                        _ws.Cells["C" + _rowId].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                        _ws.Cells["D" + _rowId].Value = item.wAgentCode_Display;
                        if ((item.wPaymentMethod ?? "") != "") {
                            _ws.Cells["D" + _rowId].Style.Font.Weight = ExcelFont.BoldWeight;
                        }
                        _ws.Cells["E" + _rowId].Value = item.wAgentCName;
                        _ws.Cells["F" + _rowId].Value = (decimal)(itemAll.Sum(p => p.wStdOutstandingExpire + p.wStdNonOutstandingExpire + p.wForeignnOutstandingExpire + p.wForeignNonOutstandingExpire + p.wOperationOutstandingExpire + p.wOperationNonOutstandingExpire));
                        _ws.Cells["G" + _rowId].Value = (decimal)(itemAll.Sum(p => p.wStdOutstandingExpire)); //item.wStdOutstandingExpire;
                        _ws.Cells["H" + _rowId].Value = (decimal)(itemAll.Sum(p => p.wOperationOutstandingExpire));//item.wOperationOutstandingExpire;
                        _ws.Cells["I" + _rowId].Value = (decimal)(itemAll.Sum(p => p.wForeignnOutstandingExpire));//item.wForeignnOutstandingExpire;
                        //_ws.Cells["H" + _rowId].Value = item.wFreezeAmt;
                        _ws.Cells["J" + _rowId].Value = item.wIsFreezedAmtHKD;
                        _ws.Cells["K" + _rowId].Value = (decimal)(itemAll.Sum(p => p.wStdOutstandingExpire + p.wForeignnOutstandingExpire + p.wOperationOutstandingExpire));
                        _ws.Cells["L" + _rowId].Value = item.wPenalty;
                        _ws.Cells["M" + _rowId].Value = (decimal)(itemAll.Sum(p => p.wStdOutstandingExpire)) + (decimal)(itemAll.Sum(p => p.wOperationOutstandingExpire)) + (decimal)(itemAll.Sum(p => p.wForeignnOutstandingExpire)) + item.wPenalty;
                        //item.wStdOutstandingExpire + item.wOperationOutstandingExpire + item.wForeignnOutstandingExpire + item.wPenalty;
                        _ws.Cells["N" + _rowId].Value = (int)(itemAll.Max(p => p.wLstOverDueDay));//(int)(itemAll.Max(p => p.wLstOverDueDay));//item.wLstOverDueDay;
                        _ws.Cells["O" + _rowId].Value = item.wArrearageAmount;   //欠消费  2018-7-11 OP#18519, 信用監控V2及報表加顯示欠消費數
                        _ws.Cells["p" + _rowId].Value = item.wCreateDate;

                        _ws.Cells["Q" + _rowId].Value = item.wRemark;

                        _ws.Cells["R" + _rowId].Value = item.wPaymentMethod;
                        //_ws.Cells["O" + _rowId].Value = item.wPaymentRemark;
                        _ws.Cells["S" + _rowId].Value = item.wResponse;
                        _ws.Cells["T" + _rowId].Value = item.wPenaltyProblemRemark;
                        _ws.Cells["U" + _rowId].Value = item.wAssessRemark;
                        _ws.Cells["V" + _rowId].Value = item.wTmpCreditRemark;
                        _ws.Cells["W" + _rowId].Value = item.wPaymentRemark;

                        var _spqSite = _spqGetCreditControlReportLstAll.Where(a => a.wAgentCodeIn == item.wAgentCodeIn);
                        foreach (var site in _spqSite) {
                            if (!string.IsNullOrEmpty(site.wSite)) {
                                if (site.wForeignDetailOutstandingExpire != 0)
                                    _ws.Cells["X" + _rowId].Value = _ws.Cells["X" + _rowId].Value + "[" + site.wSite.Substring(0, 1) + "]" + " 過" + site.wForeignDetailOutstandingExpire.Value.ToString("#,##0.####");
                            }
                        }

                        //format cell
                        for (int j = 0; j <= 22; j++) {
                            ExcelFrame(_row - 1, j, _ws);
                        }

                        _row++;
                        _rowId = _row.ToString();
                    }

                    //
                    var _spqLastSubTotal = _spqGetCreditControlReportLst.Where(a => a.wUpAgentCodeIn == _wUpAgentCodeIn);
                    if (_spqLastSubTotal.Count() > 1) {
                        _ws.Cells["E" + _rowId].Value = _spqLastSubTotal.Sum(p => p.wStdOutstandingExpire);
                        _ws.Cells["F" + _rowId].Value = _spqLastSubTotal.Sum(p => p.wOperationOutstandingExpire);
                        _ws.Cells["G" + _rowId].Value = _spqLastSubTotal.Sum(p => p.wForeignnOutstandingExpire);
                        //_ws.Cells["H" + _rowId].Value = _spqLastSubTotal.Sum(p => p.wFreezeAmt);
                        _ws.Cells["H" + _rowId].Value = _spqLastSubTotal.Sum(p => p.wIsFreezedAmtHKD);
                        _ws.Cells["I" + _rowId].Value = _spqLastSubTotal.Sum(p => p.wPenalty);
                        _ws.Cells["J" + _rowId].Value = _spqLastSubTotal.Sum(p => p.wStdOutstandingExpire) + _spqLastSubTotal.Sum(p =>
                            p.wOperationOutstandingExpire) + _spqLastSubTotal.Sum(p => p.wForeignnOutstandingExpire) + _spqLastSubTotal.Sum(p => p.wPenalty);

                        for (int j = 1; j <= 22; j++) {
                            ExcelFrame(_row, j, _ws);
                        }
                        _row++;
                    }
                    _rowId = _row.ToString();

                    _row = _row + 2;

                    if (_spqGetCreditControlReportLst.Sum(q => q.wStdOutstandingExpire) != 0 || _spqGetCreditControlReportLst.Sum(q => q.wStdNonOutstandingExpire) != 0) {
                        _row++;
                        _rowId = _row.ToString();
                        _ws.Cells["E" + _rowId].Value = "Marker";
                        _ws.Cells["F" + _rowId].Value = _spqGetCreditControlReportLst.Sum(q => q.wStdOutstandingExpire);
                    }

                    if (_spqGetCreditControlReportLst.Sum(q => q.wOperationOutstandingExpire) != 0 || _spqGetCreditControlReportLst.Sum(q => q.wOperationNonOutstandingExpire) != 0) {
                        _row++;
                        _rowId = _row.ToString();
                        _ws.Cells["E" + _rowId].Value = Lang.global_txtCustomerGroup_OP;
                        _ws.Cells["F" + _rowId].Value = _spqGetCreditControlReportLst.Sum(q => q.wOperationOutstandingExpire);
                    }

                    var _spqTotalSite = _spqGetCreditControlReportLstAll.GroupBy(p => new { p.wSite }).Select(g => g.First()).ToList();
                    foreach (var site in _spqTotalSite) {
                        if (site.wSite != null) {
                            _row++;
                            _rowId = _row.ToString();

                            var _spqTlSite = _spqGetCreditControlReportLstAll.Where(a => a.wSite == site.wSite);
                            _ws.Cells["E" + _rowId].Value = site.wSite;
                            _ws.Cells["F" + _rowId].Value = _spqTlSite.Sum(q => q.wForeignDetailOutstandingExpire);
                        }
                    }
                    _row++;
                    _rowId = _row.ToString();
                    _ws.Cells["F" + _rowId].Value = _spqGetCreditControlReportLst.Sum(q => q.wOperationOutstandingExpire) + _spqGetCreditControlReportLst.Sum(q => q.wStdOutstandingExpire) + _spqGetCreditControlReportLst.Sum(q => q.wForeignnOutstandingExpire);
                } else {
                    _ws.Cells["A7"].Value = Lang.txtMsgNoRecord;
                }

                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }

        public ExcelWorksheet CreditControlHeader(int i, String pDisplayName, ExcelWorksheet _ws, decimal pTotCreditAmt, decimal pTtlOutStanding, decimal pExpireNOutStanding, decimal pExpireYOutStanding, decimal pExpireFOutStanding, decimal pFreezeAmt, decimal pPenalty) {
            _ws.Cells[i, 0].Value = pDisplayName;
            _ws.Cells[i, 0].Style.FillPattern.SetSolid(Color.FromArgb(255, 192, 0));
            _ws.Cells[i, 1].Value = pTotCreditAmt;
            ExcelFrame(i, 1, _ws);
            _ws.Cells[i, 2].Value = Lang.txLineTtlMarker;
            ExcelFrame(i, 2, _ws);
            _ws.Cells[i, 3].Value = pTtlOutStanding;
            ExcelFrame(i, 3, _ws);
            _ws.Cells[i, 4].Value = pExpireNOutStanding;
            ExcelFrame(i, 4, _ws);
            _ws.Cells[i, 5].Value = pExpireYOutStanding;
            ExcelFrame(i, 5, _ws);
            _ws.Cells[i, 6].Value = pExpireFOutStanding;
            ExcelFrame(i, 6, _ws);
            _ws.Cells[i, 7].Value = pFreezeAmt;
            ExcelFrame(i, 7, _ws);
            _ws.Cells[i, 8].Value = pPenalty;
            ExcelFrame(i, 8, _ws);
            _ws.Cells[i, 9].Value = pExpireNOutStanding + pExpireYOutStanding + pExpireFOutStanding - pFreezeAmt;
            ExcelFrame(i, 9, _ws);

            _ws.Cells[i, 11].Value = Lang.txtFollowRemark;
            _ws.Cells[i, 11].Style.FillPattern.SetSolid(Color.FromArgb(255, 255, 0));
            _ws.Cells.GetSubrangeAbsolute(i, 10, i, 19).Merged = true;
            ExcelFrame(i, 11, _ws);

            i = i + 1;
            _ws.Cells[i, 0].Value = Lang.txtUpperAgent + Lang.global_txtName;

            _ws.Cells[i, 1].Value = Lang.wTotalCredit;
            _ws.Cells[i, 2].Value = Lang.wCreditDate;
            _ws.Cells[i, 3].Value = Lang.typeAGENT_Core;
            _ws.Cells[i, 4].Value = Lang.global_txtName;
            _ws.Cells[i, 5].Value = Lang.txtLineMarker;
            _ws.Cells[i, 6].Value = Lang.global_txtTtlExpireOutstanding + "Marker";
            //_ws.Cells.GetSubrangeAbsolute(i, 3, i, 4).Merged = true;
            _ws.Cells[i, 7].Value = Lang.global_txtTtlExpireOutstanding + Lang.global_txtCustomerGroup_OP;
            //_ws.Cells.GetSubrangeAbsolute(i, 5, i, 6).Merged = true;
            _ws.Cells[i, 8].Value = Lang.global_txtTtlExpireOutstanding + Lang.global_txtForeign;
            //_ws.Cells.GetSubrangeAbsolute(i, 7, i, 8).Merged = true;
            _ws.Cells[i, 9].Value = Lang.txtCapitalTranF;
            _ws.Cells[i, 10].Value = Lang.txtTotalOverdueMarker;
            _ws.Cells[i, 11].Value = Lang.txtInterest;
            _ws.Cells[i, 12].Value = Lang.txtTotal;
            //_ws.Cells[i, 11].Style.FillPattern.SetSolid(Color.FromArgb(255, 192, 0));
            _ws.Cells[i, 13].Value = Lang.wLstOverDueDay;
            _ws.Cells[i, 14].Value = Lang.txtArrearage;  //欠消费  2018-7-11 OP#18519, 信用監控V2及報表加顯示欠消費數
            _ws.Cells[i, 15].Value = Lang.wDate;

            _ws.Cells[i, 16].Value = Lang.wRemark;
            //_ws.Cells[i, 13].Value = Lang..txtFollowDate;
            //_ws.Cells[i, 14].Value = Lang..wResponse;
            //_ws.Cells[i, 15].Value = Lang..wStatus;

            _ws.Cells[i, 17].Value = Lang.global_txtPaymentMethod;
            _ws.Cells[i, 18].Value = Lang.wResponse;
            _ws.Cells[i, 19].Value = Lang.wPenaltyProblemRemark;
            _ws.Cells[i, 20].Value = Lang.wAssessRemark;
            _ws.Cells[i, 21].Value = Lang.wTmpCreditRemark;

            _ws.Cells[i, 22].Value = Lang.wLabel;
            _ws.Cells[i, 22].Style.FillPattern.SetSolid(Color.FromArgb(191, 191, 191));
            ExcelFrame(i, 22, _ws);

            ExcelFrame(i, 23, _ws);
            ExcelFrame(i, 24, _ws);
            _ws.Cells[i, 24].Value = Lang.txtForeignDetail;
            _ws.Cells[i, 24].Style.FillPattern.SetSolid(Color.FromArgb(191, 191, 191));
            _ws.Cells.GetSubrangeAbsolute(i, 23, i, 25).Merged = true;
            //ExcelFrame(i, 22, _ws);

            for (int j = 0; j < 22; j++) {
                _ws.Cells[i, j].Style.FillPattern.SetSolid(Color.FromArgb(191, 191, 191));
                _ws.Cells[i, j].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                ExcelFrame(i, j, _ws);
            }
            return _ws;
        }

        public ExcelWorksheet ExcelFrame(int i, int j, ExcelWorksheet _ws) {
            _ws.Cells[i, j].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
            _ws.Cells[i, j].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
            _ws.Cells[i, j].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
            _ws.Cells[i, j].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);

            return _ws;
        }
    }
}