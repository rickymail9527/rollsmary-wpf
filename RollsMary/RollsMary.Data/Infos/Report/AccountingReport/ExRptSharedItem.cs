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
    public class ExRptSharedItem : BaseExcelReport, IExcelReport {
        public ExRptSharedItem(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {

            //int _tenThousand = 10000;

            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();
            if (__valCollect["pLocationGrp"] is string) pLocationGrp = __valCollect["pLocationGrp"].ToString();
            //string _locationGrpCName = "";

            string _templatePath = __currDirectory + "ExcelTemplate\\RptAccountingSharedItem.xlsx";
            __excel = ExcelFile.Load(_templatePath);
            ExcelWorksheet _ws = __excel.Worksheets[0];

            try {


                ReportInfo _info = new ReportInfo();
                if (pLocationGrp == "mac01") {
                    #region 各項攤分 澳門 old version
                    //if (string.IsNullOrEmpty(pLocationGrp)) {
                    //    _locationGrpCName = Lang.global_txtAll;
                    //}
                    //else {
                    //    _locationGrpCName = _info.GetRptFnLocationGrpCName(pLocationGrp);
                    //}

                    //List<GetRptAccountingSharedItemResult> Lst = new List<GetRptAccountingSharedItemResult>();

                    //Lst = _info.GetRptAccountingSharedItem(pYearMth, pLocationGrp);




                    ////Set report info 
                    //_ws.Cells["A1"].Value = Lang.typeRACCOUNTINGSHAREDITEM_Report;
                    //_ws.Cells["B2"].Value += pYearMth;
                    //_ws.Cells["B3"].Value += _locationGrpCName;
                    //_ws.Cells["J2"].Value += __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                    //_ws.Cells["J3"].Value = __compMainName;

                    ////Set start row
                    //int _startRow = 7;

                    ////Init data 
                    //var _uo = Lst.Where(x => x.wType == 1 && x.wItemCd == "UO").Select(x => x.wAmt.Value).FirstOrDefault();
                    /////var _uo = Lst.Where(x => x.wType == 1 && x.wItemCd == "UO").Select(x => x.wAmt.Value).FirstOrDefault() ?? 0M;
                    //var _starMoonTravel = Lst.Where(x => x.wType == 1 && x.wItemCd == "STARMOONTRAVEL").Select(x => x.wAmt.Value).FirstOrDefault();
                    //var _energyTravel = Lst.Where(x => x.wType == 1 && x.wItemCd == "ENERGYTRAVEL").Select(x => x.wAmt.Value).FirstOrDefault();
                    //var _newMacTravel = Lst.Where(x => x.wType == 1 && x.wItemCd == "NEWMACTRAVEL").Select(x => x.wAmt.Value).FirstOrDefault();
                    //var _citsTravel = Lst.Where(x => x.wType == 1 && x.wItemCd == "CITSTRAVEL").Select(x => x.wAmt.Value).FirstOrDefault();
                    //var _houMeiTravel = Lst.Where(x => x.wType == 1 && x.wItemCd == "HOUMEITRAVEL").Select(x => x.wAmt.Value).FirstOrDefault();
                    //var _eglTravel = Lst.Where(x => x.wType == 1 && x.wItemCd == "EGLTRAVEL").Select(x => x.wAmt.Value).FirstOrDefault();
                    //var _consumerBag = Lst.Where(x => x.wType == 1 && x.wItemCd == "CONSUMERBAG").Select(x => x.wAmt.Value).FirstOrDefault();
                    //var _expiredM = Lst.Where(x => x.wType == 1 && x.wItemCd == "EXPIREDM").Select(x => x.wAmt.Value).FirstOrDefault();
                    //var _group_Business_Dev_Wage = Lst.Where(x => x.wType == 1 && x.wItemCd == "GROUP_BUSINESS_DEV_WAGE").Select(x => x.wAmt.Value).FirstOrDefault();
                    //var _travelProfit = Lst.Where(x => x.wType == 1 && x.wItemCd == "TRAVELPROFIT").Select(x => x.wAmt.Value).FirstOrDefault();
                    //var _commAdj = Lst.Where(x => x.wType == 1 && x.wItemCd == "COMMADJ").Select(x => x.wAmt.Value).FirstOrDefault();
                    //var _expCard = Lst.Where(x => x.wType == 1 && x.wItemCd == "EXPCARD").Select(x => x.wAmt.Value).FirstOrDefault();
                    //var _bfRoomExp = Lst.Where(x => x.wType == 1 && x.wItemCd == "BFROOMEXP").Select(x => x.wAmt.Value).FirstOrDefault();

                    //decimal _cage_Expdiscount = Lst.Where(x => x.wType == 2 && x.wItemCd == "CAGE_EXPDISCOUNT").Select(x => x.wAmt.Value).FirstOrDefault();
                    //decimal _rollingPlayValue = Lst.Where(x => x.wType == 3).Sum(x => x.wAmt.Value);


                    //if (Lst != null && !Lst.Count.Equals(0)) {
                    //    List<GetRptAccountingSharedItemResult> _dataLst = Lst.Where(x => x.wType.Value == 3).OrderBy(x => x.wSeqNo).ToList();

                    //    _ws.Cells["S" + 5].Value = _cage_Expdiscount;

                    //    _ws.Cells["A" + 6].Value = _uo;
                    //    _ws.Cells["B" + 6].Value = _starMoonTravel;
                    //    _ws.Cells["C" + 6].Value = _energyTravel;
                    //    _ws.Cells["D" + 6].Value = _newMacTravel;
                    //    _ws.Cells["E" + 6].Value = _citsTravel;
                    //    _ws.Cells["F" + 6].Value = _houMeiTravel;
                    //    _ws.Cells["G" + 6].Value = _eglTravel;
                    //    _ws.Cells["H" + 6].Value = _consumerBag;
                    //    _ws.Cells["I" + 6].Value = _expiredM;
                    //    _ws.Cells["J" + 6].Value = _group_Business_Dev_Wage;
                    //    _ws.Cells["K" + 6].Value = _travelProfit;
                    //    _ws.Cells["L" + 6].Value = _commAdj;
                    //    _ws.Cells["M" + 6].Value = _expCard;
                    //    _ws.Cells["N" + 6].Value = _bfRoomExp;

                    //    foreach (GetRptAccountingSharedItemResult rowVal in _dataLst) {
                    //        var percentage = rowVal.wAmt / _rollingPlayValue;

                    //        _ws.Cells["A" + _startRow].Value = _uo * percentage;
                    //        _ws.Cells["B" + _startRow].Value = _starMoonTravel * percentage;
                    //        _ws.Cells["C" + _startRow].Value = _energyTravel * percentage;
                    //        _ws.Cells["D" + _startRow].Value = _newMacTravel * percentage;
                    //        _ws.Cells["E" + _startRow].Value = _citsTravel * percentage;
                    //        _ws.Cells["F" + _startRow].Value = _houMeiTravel * percentage;
                    //        _ws.Cells["G" + _startRow].Value = _eglTravel * percentage;
                    //        _ws.Cells["H" + _startRow].Value = _consumerBag * percentage;
                    //        _ws.Cells["I" + _startRow].Value = _expiredM * percentage;
                    //        _ws.Cells["J" + _startRow].Value = _group_Business_Dev_Wage * percentage;
                    //        _ws.Cells["K" + _startRow].Value = _travelProfit * percentage;
                    //        _ws.Cells["L" + _startRow].Value = _commAdj * percentage;
                    //        _ws.Cells["M" + _startRow].Value = _expCard * percentage;
                    //        _ws.Cells["N" + _startRow].Value = _bfRoomExp * percentage;
                    //        _ws.Cells["O" + _startRow].Value = _info.GetCompany(Int32.Parse(rowVal.wItemCd)).wCName;
                    //        _ws.Cells["P" + _startRow].Value = percentage;
                    //        // Method GetThousand(Value) not value/1000 is value/10000
                    //        //_ws.Cells["Q" + _startRow].Value = GetThousand(rowVal.wAmt.Value);
                    //        _ws.Cells["Q" + _startRow].Value = rowVal.wAmt.Value / 10000;

                    //        _ws.Cells["S" + _startRow].Value = _cage_Expdiscount * percentage;
                    //        _startRow++;
                    //        _startRow++;
                    //    }
                    //    // Method GetThousand(Value) not value/1000 is value/10000
                    //    //_ws.Cells["R" + _startRow].Value = GetThousand(rctValue);
                    //    _ws.Cells["R" + _startRow].Value = _rollingPlayValue / 10000;
                    //    _ws.Cells["R" + _startRow].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(255, 255, 153), Color.FromArgb(255, 255, 153));
                    //    _ws.Cells["S" + _startRow].Value = "此數用作計分配各館之總R數";



                    //}
                    //else {
                    //    _ws.Cells["A" + 5].Value = Lang.txtMsgNoRecord;
                    //}
                    #endregion

                    #region 各項攤分 澳門
                    List<GetAccountingMiscResult> _lstMisc = _info.GetRptAccountingMisc(pLocationGrp, "MISC", pYearMth, 'A');
                    List<GetAccountingAdditionalCompLstResult> _lstAddCompMisc = _info.GetRptAccountingAdditionalCompLst('A', "MISC", "ZH-tw", 1, 999);
                    _lstMisc = _lstMisc.Where(x => x.wCurrCode == "HKD").ToList();
                    _lstAddCompMisc = _lstAddCompMisc.Where(x => x.wCurrCode == "HKD" && x.wLocationGrp == pLocationGrp).ToList();

                    List<GetAccountingMiscResult> _lstSalary = _info.GetRptAccountingMisc(pLocationGrp, "STAFF_SALARY", pYearMth, 'A');
                    List<GetAccountingAdditionalCompLstResult> _lstAddCompSalary = _info.GetRptAccountingAdditionalCompLst('A', "STAFF_SALARY", "ZH-tw", 1, 999);
                    _lstSalary = _lstSalary.Where(x => x.wCurrCode == "HKD").ToList();
                    _lstAddCompSalary = _lstAddCompSalary.Where(x => x.wCurrCode == "HKD" && x.wLocationGrp == pLocationGrp).ToList();

                    List<GetAccountingMiscResult> _lstExpense = _info.GetRptAccountingMisc(pLocationGrp, "EXPENSE", pYearMth, 'A');
                    _lstExpense = _lstExpense.Where(x => x.wCurrCode == "HKD").ToList();

                    List<GetRptAccountingCompRollingAHKDResult> _lstRolling = _info.GetRptAccountingCompRollingAHKD(pYearMth, pLocationGrp);

                    //_ws.Clear();
                    //info
                    _ws.Cells["A1"].Value = Lang.typeRACCOUNTINGSHAREDITEM_Report;
                    _ws.Cells["A1"].Style.Font.Size = 22 * 20;
                    _ws.Cells["A1"].Style.Font.Weight = ExcelFont.BoldWeight;
                    _ws.Cells["A1"].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                    _ws.Cells["A2"].Value = Lang.txtAccountingPeriod + " :" + pYearMth;
                    _ws.Cells["A2"].Style.HorizontalAlignment = HorizontalAlignmentStyle.Left;
                    _ws.Cells["A3"].Value = Lang.txtArea + " :" + _info.GetRptFnLocationGrpCName(pLocationGrp); ;
                    _ws.Cells["A3"].Style.HorizontalAlignment = HorizontalAlignmentStyle.Left;
                    _ws.Cells["I2"].Value = Lang.txtPrintDate + " :" + __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                    _ws.Cells["I2"].Style.HorizontalAlignment = HorizontalAlignmentStyle.Left;
                    _ws.Cells["I3"].Value = Lang.txtRptPrintLocation + " :" + __compMainName;
                    _ws.Cells["I3"].Style.HorizontalAlignment = HorizontalAlignmentStyle.Left;

                    //CellRange _mergedTitle = _ws.Cells.GetSubrange("A1", "N1");
                    //_mergedTitle.Merged = true;

                    //CellRange _mergedPeriod = _ws.Cells.GetSubrange("A2", "F2");
                    //_mergedPeriod.Merged = true;

                    //CellRange _mergedLocation = _ws.Cells.GetSubrange("A3", "F3");
                    //_mergedLocation.Merged = true;

                    //CellRange _mergedPrintDate = _ws.Cells.GetSubrange("I2", "N2");
                    //_mergedPrintDate.Merged = true;

                    //CellRange _mergedPrintLocation = _ws.Cells.GetSubrange("I3", "N3");
                    //_mergedPrintLocation.Merged = true;

                    int _startCurrentRow = 5;
                    int _startCurrentCol = 0;
                    int _currentRow = _startCurrentRow;
                    int _currentCol = _startCurrentCol;

                    //total rolling
                    var _totalRollingAmt = _lstRolling.Select(x => x.wRollingAPlayHKD).Sum() ?? 0;

                    //業務, 海外, 中央及熱線uo 數
                    var _uoLst = _lstMisc.Where(x => x.wAccountingMiscItemCd == "UO").ToList();
                    var _uo = _uoLst.Join(_lstAddCompMisc, a => new { a.wCompNo, a.wLocationGrp }, b => new { b.wCompNo, b.wLocationGrp }, (a, b) => new { a.wAmt, b.wType }).Where(x => x.wType == "MISC_DEVDEPT_OVERSEA_CENTRE" || x.wType == "MISC_HOTLINE" || x.wType == "DIFFERENCE").Select(x => x.wAmt).Sum() + _uoLst.Where(x => x.wCompNo == 95).Select(x => x.wAmt).Sum();

                    _ws.Cells[_currentRow, _currentCol].Value = _uo;
                    _currentRow++;

                    _ws.Cells[_currentRow, _currentCol].Value = _uo;
                    foreach (var item in _lstRolling.OrderBy(x => x.wSortSeq)) {
                        _ws.Cells[_currentRow, _currentCol].Value = _uo * (item.wRollingAPlayHKD / _totalRollingAmt);
                        _currentRow++;
                        _currentRow++;
                    }
                    _currentRow = _startCurrentRow;
                    _currentCol++;

                    //業務, 海外, 中央及熱線星悅數
                    var _starMoonTravelLst = _lstMisc.Where(x => x.wAccountingMiscItemCd == "STARMOONTRAVEL").ToList();
                    var _starMoonTravel = _starMoonTravelLst.Join(_lstAddCompMisc, a => new { a.wCompNo, a.wLocationGrp }, b => new { b.wCompNo, b.wLocationGrp }, (a, b) => new { a.wAmt, b.wType }).Where(x => x.wType == "MISC_DEVDEPT_OVERSEA_CENTRE" || x.wType == "MISC_HOTLINE" || x.wType == "DIFFERENCE").Select(x => x.wAmt).Sum() + _starMoonTravelLst.Where(x => x.wCompNo == 95).Select(x => x.wAmt).Sum();

                    _ws.Cells[_currentRow, _currentCol].Value = _starMoonTravel;
                    _currentRow++;

                    _ws.Cells[_currentRow, _currentCol].Value = _starMoonTravel;
                    foreach (var item in _lstRolling.OrderBy(x => x.wSortSeq)) {
                        _ws.Cells[_currentRow, _currentCol].Value = _starMoonTravel * (item.wRollingAPlayHKD / _totalRollingAmt);
                        _currentRow++;
                        _currentRow++;
                    }
                    _currentRow = _startCurrentRow;
                    _currentCol++;

                    //業務, 海外, 中央及熱線活力數
                    var _energyTravelLst = _lstMisc.Where(x => x.wAccountingMiscItemCd == "ENERGYTRAVEL").ToList();
                    var _energyTravel = _energyTravelLst.Join(_lstAddCompMisc, a => new { a.wCompNo, a.wLocationGrp }, b => new { b.wCompNo, b.wLocationGrp }, (a, b) => new { a.wAmt, b.wType }).Where(x => x.wType == "MISC_DEVDEPT_OVERSEA_CENTRE" || x.wType == "MISC_HOTLINE" || x.wType == "DIFFERENCE").Select(x => x.wAmt).Sum() + _energyTravelLst.Where(x => x.wCompNo == 95).Select(x => x.wAmt).Sum();

                    _ws.Cells[_currentRow, _currentCol].Value = _energyTravel;
                    _currentRow++;

                    _ws.Cells[_currentRow, _currentCol].Value = _energyTravel;
                    foreach (var item in _lstRolling.OrderBy(x => x.wSortSeq)) {
                        _ws.Cells[_currentRow, _currentCol].Value = _energyTravel * (item.wRollingAPlayHKD / _totalRollingAmt);
                        _currentRow++;
                        _currentRow++;
                    }
                    _currentRow = _startCurrentRow;
                    _currentCol++;

                    //業務, 海外, 中央及熱線新澳遊數
                    var _newMacTravelLst = _lstMisc.Where(x => x.wAccountingMiscItemCd == "NEWMACTRAVEL").ToList();
                    var _newMacTravel = _newMacTravelLst.Join(_lstAddCompMisc, a => new { a.wCompNo, a.wLocationGrp }, b => new { b.wCompNo, b.wLocationGrp }, (a, b) => new { a.wAmt, b.wType }).Where(x => x.wType == "MISC_DEVDEPT_OVERSEA_CENTRE" || x.wType == "MISC_HOTLINE" || x.wType == "DIFFERENCE").Select(x => x.wAmt).Sum() + _newMacTravelLst.Where(x => x.wCompNo == 95).Select(x => x.wAmt).Sum();

                    _ws.Cells[_currentRow, _currentCol].Value = _newMacTravel;
                    _currentRow++;

                    _ws.Cells[_currentRow, _currentCol].Value = _newMacTravel;
                    foreach (var item in _lstRolling.OrderBy(x => x.wSortSeq)) {
                        _ws.Cells[_currentRow, _currentCol].Value = _newMacTravel * (item.wRollingAPlayHKD / _totalRollingAmt);
                        _currentRow++;
                        _currentRow++;
                    }
                    _currentRow = _startCurrentRow;
                    _currentCol++;

                    //業務, 海外, 中央及熱線中國國際數
                    var _citsTravelLst = _lstMisc.Where(x => x.wAccountingMiscItemCd == "CITSTRAVEL").ToList();
                    var _citsTravel = _citsTravelLst.Join(_lstAddCompMisc, a => new { a.wCompNo, a.wLocationGrp }, b => new { b.wCompNo, b.wLocationGrp }, (a, b) => new { a.wAmt, b.wType }).Where(x => x.wType == "MISC_DEVDEPT_OVERSEA_CENTRE" || x.wType == "MISC_HOTLINE" || x.wType == "DIFFERENCE").Select(x => x.wAmt).Sum() + _citsTravelLst.Where(x => x.wCompNo == 95).Select(x => x.wAmt).Sum();

                    _ws.Cells[_currentRow, _currentCol].Value = _citsTravel;
                    _currentRow++;

                    _ws.Cells[_currentRow, _currentCol].Value = _citsTravel;
                    foreach (var item in _lstRolling.OrderBy(x => x.wSortSeq)) {
                        _ws.Cells[_currentRow, _currentCol].Value = _citsTravel * (item.wRollingAPlayHKD / _totalRollingAmt);
                        _currentRow++;
                        _currentRow++;
                    }
                    _currentRow = _startCurrentRow;
                    _currentCol++;

                    //業務, 海外, 中央及熱線好美數
                    var _houMeiTravelLst = _lstMisc.Where(x => x.wAccountingMiscItemCd == "HOUMEITRAVEL").ToList();
                    var _houMeiTravel = _houMeiTravelLst.Join(_lstAddCompMisc, a => new { a.wCompNo, a.wLocationGrp }, b => new { b.wCompNo, b.wLocationGrp }, (a, b) => new { a.wAmt, b.wType }).Where(x => x.wType == "MISC_DEVDEPT_OVERSEA_CENTRE" || x.wType == "MISC_HOTLINE" || x.wType == "DIFFERENCE").Select(x => x.wAmt).Sum() + _houMeiTravelLst.Where(x => x.wCompNo == 95).Select(x => x.wAmt).Sum();

                    _ws.Cells[_currentRow, _currentCol].Value = _houMeiTravel;
                    _currentRow++;

                    _ws.Cells[_currentRow, _currentCol].Value = _houMeiTravel;
                    foreach (var item in _lstRolling.OrderBy(x => x.wSortSeq)) {
                        _ws.Cells[_currentRow, _currentCol].Value = _houMeiTravel * (item.wRollingAPlayHKD / _totalRollingAmt);
                        _currentRow++;
                        _currentRow++;
                    }
                    _currentRow = _startCurrentRow;
                    _currentCol++;

                    //業務, 海外, 中央及熱線東瀛遊數
                    var _eglTravelLst = _lstMisc.Where(x => x.wAccountingMiscItemCd == "EGLTRAVEL").ToList();
                    var _eglTravel = _eglTravelLst.Join(_lstAddCompMisc, a => new { a.wCompNo, a.wLocationGrp }, b => new { b.wCompNo, b.wLocationGrp }, (a, b) => new { a.wAmt, b.wType }).Where(x => x.wType == "MISC_DEVDEPT_OVERSEA_CENTRE" || x.wType == "MISC_HOTLINE" || x.wType == "DIFFERENCE").Select(x => x.wAmt).Sum() + _eglTravelLst.Where(x => x.wCompNo == 95).Select(x => x.wAmt).Sum();

                    _ws.Cells[_currentRow, _currentCol].Value = _eglTravel;
                    _currentRow++;

                    _ws.Cells[_currentRow, _currentCol].Value = _eglTravel;
                    foreach (var item in _lstRolling.OrderBy(x => x.wSortSeq)) {
                        _ws.Cells[_currentRow, _currentCol].Value = _eglTravel * (item.wRollingAPlayHKD / _totalRollingAmt);
                        _currentRow++;
                        _currentRow++;
                    }
                    _currentRow = _startCurrentRow;
                    _currentCol++;

                    //消費袋
                    //  var _consumerBagLst = _lstMisc.Where(x => x.wAccountingMiscItemCd == "EXPENSEBAG").ToList();
                    // var _consumerBag = _consumerBagLst.Join(_lstAddComp, a => new { a.wCompNo, a.wLocationGrp }, b => new { b.wCompNo, b.wLocationGrp }, (a, b) => new { a.wAmt, b.wType }).Where(x => x.wType == "EXPENSEBAG").Select(x => x.wAmt).Sum() + _consumerBagLst.Where(x => x.wCompNo == 0).Select(x => x.wAmt).Sum();
                    var _consumerBag = _lstMisc.Where(x => x.wAccountingMiscItemType == "EXPENSEBAG" && x.wCompNo == 0).Select(x => x.wAmt).Sum();

                    _ws.Cells[_currentRow, _currentCol].Value = _consumerBag;
                    _currentRow++;

                    _ws.Cells[_currentRow, _currentCol].Value = _consumerBag;
                    foreach (var item in _lstRolling.OrderBy(x => x.wSortSeq)) {
                        _ws.Cells[_currentRow, _currentCol].Value = _consumerBag * (item.wRollingAPlayHKD / _totalRollingAmt);
                        _currentRow++;
                        _currentRow++;
                    }
                    _currentRow = _startCurrentRow;
                    _currentCol++;

                    //過期M
                    var _expiredM = _lstMisc.Where(x => x.wAccountingMiscItemType == "IOU" && x.wCompNo == 0).Select(x => x.wAmt).Sum();

                    _ws.Cells[_currentRow, _currentCol].Value = _expiredM;
                    _currentRow++;

                    _ws.Cells[_currentRow, _currentCol].Value = _expiredM;
                    foreach (var item in _lstRolling.OrderBy(x => x.wSortSeq)) {
                        _ws.Cells[_currentRow, _currentCol].Value = _expiredM * (item.wRollingAPlayHKD / _totalRollingAmt);
                        _currentRow++;
                        _currentRow++;
                    }
                    _currentRow = _startCurrentRow;
                    _currentCol++;

                    //集團, 中土及業務發展人工
                    var _group_Business_Dev_Wage = _lstSalary.Join(_lstAddCompSalary, a => new { a.wCompNo, a.wLocationGrp }, b => new { b.wCompNo, b.wLocationGrp }, (a, b) => new { a.wAmt, b.wType }).Where(x => x.wType == "OTHER_STAFF_SALARY" || x.wType == "THIRD_PARTY_STAFF_SALARY" || x.wType == "INTERNAL_DEPT_STAFF_SALARY").Select(x => x.wAmt).Sum();

                    _ws.Cells[_currentRow, _currentCol].Value = _group_Business_Dev_Wage;
                    _currentRow++;

                    _ws.Cells[_currentRow, _currentCol].Value = _group_Business_Dev_Wage;
                    foreach (var item in _lstRolling.OrderBy(x => x.wSortSeq)) {
                        _ws.Cells[_currentRow, _currentCol].Value = _group_Business_Dev_Wage * (item.wRollingAPlayHKD / _totalRollingAmt);
                        _currentRow++;
                        _currentRow++;
                    }
                    _currentRow = _startCurrentRow;
                    _currentCol++;

                    //集團旅遊收益
                    var _travelProfit = _lstMisc.Where(x => x.wAccountingMiscItemCd == "TRAVELPROFIT" && x.wCompNo == 95).Select(x => x.wAmt).Sum();

                    _ws.Cells[_currentRow, _currentCol].Value = _travelProfit;
                    _currentRow++;

                    _ws.Cells[_currentRow, _currentCol].Value = _travelProfit;
                    foreach (var item in _lstRolling.OrderBy(x => x.wSortSeq)) {
                        _ws.Cells[_currentRow, _currentCol].Value = _travelProfit * (item.wRollingAPlayHKD / _totalRollingAmt);
                        _currentRow++;
                        _currentRow++;
                    }
                    _currentRow = _startCurrentRow;
                    _currentCol++;


                    //中央賬房代補佣數
                    var _commAdj = _lstMisc.Where(x => x.wAccountingMiscItemCd == "COMMADJ" && x.wCompNo == 95).Select(x => x.wAmt).Sum();

                    _ws.Cells[_currentRow, _currentCol].Value = _commAdj;
                    _currentRow++;

                    _ws.Cells[_currentRow, _currentCol].Value = _commAdj;
                    foreach (var item in _lstRolling.OrderBy(x => x.wSortSeq)) {
                        _ws.Cells[_currentRow, _currentCol].Value = _commAdj * (item.wRollingAPlayHKD / _totalRollingAmt);
                        _currentRow++;
                        _currentRow++;
                    }
                    _currentRow = _startCurrentRow;
                    _currentCol++;

                    //中央賬房代收食額數
                    var _expCard = _lstMisc.Where(x => x.wAccountingMiscItemCd == "EXPCARD" && x.wCompNo == 95).Select(x => x.wAmt).Sum();

                    _ws.Cells[_currentRow, _currentCol].Value = _expCard;
                    _currentRow++;

                    _ws.Cells[_currentRow, _currentCol].Value = _expCard;
                    foreach (var item in _lstRolling.OrderBy(x => x.wSortSeq)) {
                        _ws.Cells[_currentRow, _currentCol].Value = _expCard * (item.wRollingAPlayHKD / _totalRollingAmt);
                        _currentRow++;
                        _currentRow++;
                    }
                    _currentRow = _startCurrentRow;
                    _currentCol++;

                    //中央賬房代收飛房數
                    var _bfRoomExp = _lstMisc.Where(x => (x.wAccountingMiscItemCd == "EXPCARD1" || x.wAccountingMiscItemCd == "EXPCARD2" || x.wAccountingMiscItemCd == "BFROOMEXP") && x.wCompNo == 95).Select(x => x.wAmt).Sum();

                    _ws.Cells[_currentRow, _currentCol].Value = _bfRoomExp;
                    _currentRow++;

                    _ws.Cells[_currentRow, _currentCol].Value = _bfRoomExp;
                    foreach (var item in _lstRolling.OrderBy(x => x.wSortSeq)) {
                        _ws.Cells[_currentRow, _currentCol].Value = _bfRoomExp * (item.wRollingAPlayHKD / _totalRollingAmt);
                        _currentRow++;
                        _currentRow++;
                    }
                    _currentRow = _startCurrentRow;
                    _currentCol++;

                    // comp name
                    _currentRow++;
                    foreach (var item in _lstRolling.OrderBy(x => x.wSortSeq)) {
                        _ws.Cells[_currentRow, _currentCol].Value = item.wShortName;
                        _currentRow++;
                        _currentRow++;
                    }
                    _currentRow = _startCurrentRow;
                    _currentCol++;

                    // comp %
                    _currentRow++;
                    foreach (var item in _lstRolling.OrderBy(x => x.wSortSeq)) {
                        _ws.Cells[_currentRow, _currentCol].Value = item.wRollingAPlayHKD / _totalRollingAmt;
                        _currentRow++;
                        _currentRow++;
                    }
                    _currentRow = _startCurrentRow;
                    _currentCol++;

                    // comp rolling amount
                    _currentRow++;
                    foreach (var item in _lstRolling.OrderBy(x => x.wSortSeq)) {
                        _ws.Cells[_currentRow, _currentCol].Value = item.wRollingAPlayHKD / 10000;
                        _currentRow++;
                        _currentRow++;
                    }
                    _currentRow = _startCurrentRow;
                    _currentCol++;

                    // comp rolling total
                    _currentRow++;
                    foreach (var item in _lstRolling.OrderBy(x => x.wSortSeq)) {

                        _currentRow++;
                        _currentRow++;
                    }
                    _ws.Cells[_currentRow, _currentCol].Value = _totalRollingAmt / 10000;
                    _ws.Cells[_currentRow, _currentCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(255, 255, 153), Color.FromArgb(255, 255, 153));
                    _currentRow = _startCurrentRow;
                    _currentCol++;

                    //賬房包佣+消費折現沉殿數
                    var _CageExpDiscount = _lstExpense.Where(x => x.wAccountingMiscItemCd == "CAGE_EXPDISCOUNT" && x.wCompNo == 0).Select(x => x.wAmt).Sum();

                    _ws.Cells["S5"].Value = _CageExpDiscount;
                    _currentRow++;

                    _ws.Cells[_currentRow, _currentCol].Value = _CageExpDiscount;
                    foreach (var item in _lstRolling.OrderBy(x => x.wSortSeq)) {
                        _ws.Cells[_currentRow, _currentCol].Value = _CageExpDiscount * (item.wRollingAPlayHKD / _totalRollingAmt);
                        _currentRow++;
                        _currentRow++;
                    }
                    _ws.Cells[_currentRow, _currentCol].Value = "此數用作計分配各館之總R數";
                    _currentRow = _startCurrentRow;
                    _currentCol++;
                    #endregion


                }
                else if (pLocationGrp == "philip02") {
                    // Waiting for data sources/flow 
                    #region 各項攤分 馬尼拉
                    _ws.Clear();
                    //info
                    _ws.Cells["A1"].Value = Lang.typeRACCOUNTINGSHAREDITEM_Report;
                    _ws.Cells["A1"].Style.Font.Size = 22 * 20;
                    _ws.Cells["A1"].Style.Font.Weight = ExcelFont.BoldWeight;
                    _ws.Cells["A1"].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                    _ws.Cells["A2"].Value = Lang.txtAccountingPeriod + " :" + pYearMth;
                    _ws.Cells["A3"].Value = Lang.txtArea + " :" + _info.GetRptFnLocationGrpCName(pLocationGrp); ;
                    _ws.Cells["F2"].Value = Lang.txtPrintDate + " :" + __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                    _ws.Cells["F3"].Value = Lang.txtRptPrintLocation + " :" + __compMainName;

                    CellRange _mergedTitle = _ws.Cells.GetSubrange("A1", "H1");
                    _mergedTitle.Merged = true;

                    CellRange _mergedPeriod = _ws.Cells.GetSubrange("A2", "C2");
                    _mergedPeriod.Merged = true;

                    CellRange _mergedLocation = _ws.Cells.GetSubrange("A3", "C3");
                    _mergedLocation.Merged = true;

                    CellRange _mergedPrintDate = _ws.Cells.GetSubrange("F2", "H2");
                    _mergedPrintDate.Merged = true;

                    CellRange _mergedPrintLocation = _ws.Cells.GetSubrange("F3", "H3");
                    _mergedPrintLocation.Merged = true;

                    int _startCurrentRow = 4;
                    int _startCurrentCol = 0;
                    //int _maxCurrentCol = 0;
                    int _currentRow = _startCurrentRow;
                    int _currentCol = _startCurrentCol;
                    //集團員工薪金 data source
                    List<GetAccountingMiscResult> _lstSalary = _info.GetRptAccountingMisc(pLocationGrp, "STAFF_SALARY", pYearMth, 'A');
                    List<GetAccountingAdditionalCompLstResult> _lstAddCompSalary = _info.GetRptAccountingAdditionalCompLst('A', "STAFF_SALARY", "ZH-tw", 1, 999);
                    //集團承担 消費袋,太旅盈/虧數,UO數,補佣數,包佣數 data source
                    List<GetAccountingMiscResult> _lstMisc = _info.GetRptAccountingMisc(pLocationGrp, "MISC", pYearMth, 'A');
                    List<GetAccountingAdditionalCompLstResult> _lstAddCompMisc = _info.GetRptAccountingAdditionalCompLst('A', "Misc", "ZH-tw", 1, 999);


                    #region PHP
                    //PHP
                    var _lstMiscPHP = _lstMisc.Where(x => x.wCurrCode == "PHP").ToList();
                    var _lstAddCompMiscPHP = _lstAddCompMisc.Where(x => x.wCurrCode == "PHP" && x.wType == "PAID_BY_COMP" && x.wLocationGrp == pLocationGrp).ToList();

                    //集團員工薪金
                    var _compStaffSalaryPHP = _lstSalary.Where(x => x.wAccountingMiscItemType == "SALARY_PHP" && x.wCurrCode == "PHP").Join(_lstAddCompSalary.Where(x => x.wCurrCode == "PHP" && x.wLocationGrp == pLocationGrp), a => new { a.wCompNo, a.wCurrCode }, b => new { b.wCompNo, b.wCurrCode }, (a, b) => new { a.wAmt, b.wType }).Where(x => x.wType == "COMP_STAFF").Select(x => x.wAmt).Sum();
                    //消費袋
                    var _expenseBagPHP = _lstMiscPHP.Where(x => x.wAccountingMiscItemCd == "EXPCARD_MANILA_MACAU" || x.wAccountingMiscItemCd == "EXPCARD2" || x.wAccountingMiscItemCd == "COMPBAG" || x.wAccountingMiscItemCd == "STAFFBAG" || x.wAccountingMiscItemCd == "BFROOMTICKEXP").Join(_lstAddCompMiscPHP, a => new { a.wCompNo, a.wCurrCode }, b => new { b.wCompNo, b.wCurrCode }, (a, b) => new { a.wAmt, b.wType }).Select(x => x.wAmt).Sum();
                    //太旅盈/虧數
                    var _travelProfitOrLossPHP = _lstMiscPHP.Where(x => x.wAccountingMiscItemCd == "TRAVELPROFIT").Join(_lstAddCompMiscPHP, a => new { a.wCompNo, a.wCurrCode }, b => new { b.wCompNo, b.wCurrCode }, (a, b) => new { a.wAmt, b.wType }).Select(x => x.wAmt).Sum();
                    //UO數
                    var _uoPHP = _lstMiscPHP.Where(x => x.wAccountingMiscItemCd == "UO").Join(_lstAddCompMiscPHP, a => new { a.wCompNo, a.wCurrCode }, b => new { b.wCompNo, b.wCurrCode }, (a, b) => new { a.wAmt, b.wType }).Select(x => x.wAmt).Sum();
                    //補佣數
                    var _commadjPHP = _lstMiscPHP.Where(x => x.wAccountingMiscItemCd == "COMMADJ").Join(_lstAddCompMiscPHP, a => new { a.wCompNo, a.wCurrCode }, b => new { b.wCompNo, b.wCurrCode }, (a, b) => new { a.wAmt, b.wType }).Select(x => x.wAmt).Sum();
                    //過期M 
                    //補佣數
                    var _commissionPHP = _lstMiscPHP.Where(x => x.wAccountingMiscItemCd == "COMMISSION").Join(_lstAddCompMiscPHP, a => new { a.wCompNo, a.wCurrCode }, b => new { b.wCompNo, b.wCurrCode }, (a, b) => new { a.wAmt, b.wType }).Select(x => x.wAmt).Sum();

                    _ws.Cells[_currentRow, _currentCol].Value = _compStaffSalaryPHP;
                    _ws.Cells[_currentRow, _currentCol + 1].Value = _expenseBagPHP;
                    _ws.Cells[_currentRow, _currentCol + 2].Value = _travelProfitOrLossPHP;
                    _ws.Cells[_currentRow, _currentCol + 3].Value = _uoPHP;
                    _ws.Cells[_currentRow, _currentCol + 4].Value = _commadjPHP;
                    _ws.Cells[_currentRow, _currentCol + 5].Value = _commissionPHP;

                    _currentRow++;
                    _currentRow++;
                    #endregion

                    #region HKD
                    //HKD
                    var _lstMiscHKD = _lstMisc.Where(x => x.wCurrCode == "HKD").ToList();
                    var _lstAddCompMiscHKD = _lstAddCompMisc.Where(x => x.wCurrCode == "HKD" && x.wType == "PAID_BY_COMP" && x.wLocationGrp == pLocationGrp).ToList();

                    //集團員工薪金
                    var _compStaffSalaryHKD = _lstSalary.Where(x => x.wAccountingMiscItemType == "SALARY_HKD" && x.wCurrCode == "HKD").Join(_lstAddCompSalary.Where(x => x.wCurrCode == "HKD" && x.wLocationGrp == pLocationGrp), a => new { a.wCompNo, a.wCurrCode }, b => new { b.wCompNo, b.wCurrCode }, (a, b) => new { a.wAmt, b.wType }).Where(x => x.wType == "COMP_LINDA").Select(x => x.wAmt).Sum();
                    //消費袋
                    var _expenseBagHKD = _lstMiscHKD.Where(x => x.wAccountingMiscItemCd == "EXPCARD_MANILA_MACAU" || x.wAccountingMiscItemCd == "EXPCARD2" || x.wAccountingMiscItemCd == "COMPBAG" || x.wAccountingMiscItemCd == "STAFFBAG" || x.wAccountingMiscItemCd == "BFROOMTICKEXP").Join(_lstAddCompMiscHKD, a => new { a.wCompNo, a.wCurrCode }, b => new { b.wCompNo, b.wCurrCode }, (a, b) => new { a.wAmt, b.wType }).Select(x => x.wAmt).Sum();
                    //太旅盈/虧數
                    var _travelProfitOrLossHKD = _lstMiscHKD.Where(x => x.wAccountingMiscItemCd == "TRAVELPROFIT").Join(_lstAddCompMiscHKD, a => new { a.wCompNo, a.wCurrCode }, b => new { b.wCompNo, b.wCurrCode }, (a, b) => new { a.wAmt, b.wType }).Select(x => x.wAmt).Sum();
                    //UO數
                    var _uoHKD = _lstMiscHKD.Where(x => x.wAccountingMiscItemCd == "UO").Join(_lstAddCompMiscHKD, a => new { a.wCompNo, a.wCurrCode }, b => new { b.wCompNo, b.wCurrCode }, (a, b) => new { a.wAmt, b.wType }).Select(x => x.wAmt).Sum();
                    //補佣數
                    var _commadjHKD = _lstMiscHKD.Where(x => x.wAccountingMiscItemCd == "COMMADJ").Join(_lstAddCompMiscHKD, a => new { a.wCompNo, a.wCurrCode }, b => new { b.wCompNo, b.wCurrCode }, (a, b) => new { a.wAmt, b.wType }).Select(x => x.wAmt).Sum();
                    //過期M 
                    //補佣數
                    var _commissionHKD = _lstMiscHKD.Where(x => x.wAccountingMiscItemCd == "COMMISSION").Join(_lstAddCompMiscHKD, a => new { a.wCompNo, a.wCurrCode }, b => new { b.wCompNo, b.wCurrCode }, (a, b) => new { a.wAmt, b.wType }).Select(x => x.wAmt).Sum();

                    _ws.Cells[_currentRow, _currentCol].Value = _compStaffSalaryHKD;
                    _ws.Cells[_currentRow, _currentCol + 1].Value = _expenseBagHKD;
                    _ws.Cells[_currentRow, _currentCol + 2].Value = _travelProfitOrLossHKD;
                    _ws.Cells[_currentRow, _currentCol + 3].Value = _uoHKD;
                    _ws.Cells[_currentRow, _currentCol + 4].Value = _commadjHKD;
                    _ws.Cells[_currentRow, _currentCol + 5].Value = _commissionHKD;

                    _currentRow++;
                    _currentRow++;
                    #endregion

                    #region CNY
                    //CNY
                    var _lstMiscCNY = _lstMisc.Where(x => x.wCurrCode == "CNY").ToList();
                    var _lstAddCompMiscCNY = _lstAddCompMisc.Where(x => x.wCurrCode == "CNY" && x.wType == "PAID_BY_COMP" && x.wLocationGrp == pLocationGrp).ToList();

                    //集團(linda)薪金
                    var _compStaffSalaryCNY = _lstSalary.Where(x => x.wAccountingMiscItemType == "SALARY_CNY" && x.wCurrCode == "CNY").Join(_lstAddCompSalary.Where(x => x.wCurrCode == "CNY" && x.wLocationGrp == pLocationGrp), a => new { a.wCompNo, a.wCurrCode }, b => new { b.wCompNo, b.wCurrCode }, (a, b) => new { a.wAmt, b.wType }).Where(x => x.wType == "COMP_STAFF").Select(x => x.wAmt).Sum();
                    //消費袋
                    var _expenseBagCNY = _lstMiscCNY.Where(x => x.wAccountingMiscItemCd == "EXPCARD_MANILA_MACAU" || x.wAccountingMiscItemCd == "EXPCARD2" || x.wAccountingMiscItemCd == "COMPBAG" || x.wAccountingMiscItemCd == "STAFFBAG" || x.wAccountingMiscItemCd == "BFROOMTICKEXP").Join(_lstAddCompMiscCNY, a => new { a.wCompNo, a.wCurrCode }, b => new { b.wCompNo, b.wCurrCode }, (a, b) => new { a.wAmt, b.wType }).Select(x => x.wAmt).Sum();
                    //太旅盈/虧數
                    var _travelProfitOrLossCNY = _lstMiscCNY.Where(x => x.wAccountingMiscItemCd == "TRAVELPROFIT").Join(_lstAddCompMiscCNY, a => new { a.wCompNo, a.wCurrCode }, b => new { b.wCompNo, b.wCurrCode }, (a, b) => new { a.wAmt, b.wType }).Select(x => x.wAmt).Sum();
                    //UO數
                    var _uoCNY = _lstMiscCNY.Where(x => x.wAccountingMiscItemCd == "UO").Join(_lstAddCompMiscCNY, a => new { a.wCompNo, a.wCurrCode }, b => new { b.wCompNo, b.wCurrCode }, (a, b) => new { a.wAmt, b.wType }).Select(x => x.wAmt).Sum();
                    //補佣數
                    var _commadjCNY = _lstMiscCNY.Where(x => x.wAccountingMiscItemCd == "COMMADJ").Join(_lstAddCompMiscCNY, a => new { a.wCompNo, a.wCurrCode }, b => new { b.wCompNo, b.wCurrCode }, (a, b) => new { a.wAmt, b.wType }).Select(x => x.wAmt).Sum();
                    //過期M 
                    //補佣數
                    var _commissionCNY = _lstMiscCNY.Where(x => x.wAccountingMiscItemCd == "COMMISSION").Join(_lstAddCompMiscCNY, a => new { a.wCompNo, a.wCurrCode }, b => new { b.wCompNo, b.wCurrCode }, (a, b) => new { a.wAmt, b.wType }).Select(x => x.wAmt).Sum();

                    _ws.Cells[_currentRow, _currentCol].Value = _compStaffSalaryCNY;
                    _ws.Cells[_currentRow, _currentCol + 1].Value = _expenseBagCNY;
                    _ws.Cells[_currentRow, _currentCol + 2].Value = _travelProfitOrLossCNY;
                    _ws.Cells[_currentRow, _currentCol + 3].Value = _uoCNY;
                    _ws.Cells[_currentRow, _currentCol + 4].Value = _commadjCNY;
                    _ws.Cells[_currentRow, _currentCol + 5].Value = _commissionCNY;

                    _currentRow++;
                    _currentRow++;
                    #endregion

                    #endregion

                }


                return ExportExcelStream(__excel);
            }
            catch (Exception ex) {
                //Response.Write(ex.Message);
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }
    }
}
