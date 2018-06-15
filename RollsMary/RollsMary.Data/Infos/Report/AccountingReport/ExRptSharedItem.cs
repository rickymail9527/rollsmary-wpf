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
                    _ws.Cells["A2"].Style.Font.Size = 12 * 20;
                    _ws.Cells["A3"].Value = Lang.txtArea + " :" + _info.GetRptFnLocationGrpCName(pLocationGrp); ;
                    _ws.Cells["A3"].Style.Font.Size = 12 * 20;
                    _ws.Cells["F2"].Value = Lang.txtPrintDate + " :" + __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                    _ws.Cells["F2"].Style.Font.Size = 12 * 20;
                    _ws.Cells["F3"].Value = Lang.txtRptPrintLocation + " :" + __compMainName;
                    _ws.Cells["F3"].Style.Font.Size = 12 * 20;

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
                    int _startMerged = 0;
                    int _endMerged = 0;
                    int _maxColLength = 0;


                    //集團員工薪金 data source
                    List<GetAccountingMiscResult> _lstSalary = _info.GetRptAccountingMisc(pLocationGrp, "STAFF_SALARY", pYearMth, 'A');
                    List<GetAccountingAdditionalCompLstResult> _lstAddCompSalary = _info.GetRptAccountingAdditionalCompLst('A', "STAFF_SALARY", "ZH-tw", 1, 999);
                    //集團承担 消費袋,太旅盈/虧數,UO數,補佣數,包佣數 data source
                    List<GetAccountingMiscResult> _lstMisc = _info.GetRptAccountingMisc(pLocationGrp, "MISC", pYearMth, 'A');
                    List<GetAccountingAdditionalCompLstResult> _lstAddCompMisc = _info.GetRptAccountingAdditionalCompLst('A', "Misc", "ZH-tw", 1, 999);
                    //CNY轉碼數
                    List<GetRptAccountingLineGrpRollingByRatioResult> _lstRatio = _info.GetRptAccountingLineGrpRollingByRatio(pLocationGrp);
                    _lstRatio = _lstRatio.OrderBy(x => x.wSortSeq).ToList();
                    //total CNY轉碼數(萬)
                    var _totalRollingAmt = _lstRatio.Select(x => x.wRollingCNYRatio).Sum();

                    #region Set List

                    #endregion

                    #region PHP
                    //PHP
                    var _lstPHP = new List<LstResult>();
                    var _lstSortSeq = 0;
                    var _lstMiscPHP = _lstMisc.Where(x => x.wCurrCode == "PHP").ToList();
                    var _lstAddCompMiscPHP = _lstAddCompMisc.Where(x => x.wCurrCode == "PHP" && x.wType == "PAID_BY_COMP" && x.wLocationGrp == pLocationGrp).ToList();

                    //集團員工薪金
                    var _groupStaffSalaryPHP = _lstSalary.Where(x => x.wAccountingMiscItemType == "SALARY_PHP" && x.wCurrCode == "PHP").Join(_lstAddCompSalary.Where(x => x.wCurrCode == "PHP" && x.wLocationGrp == pLocationGrp), a => new { a.wCompNo, a.wCurrCode }, b => new { b.wCompNo, b.wCurrCode }, (a, b) => new { a.wAmt, b.wType }).Where(x => x.wType == "COMP_STAFF").Select(x => x.wAmt).Sum();
                    _lstPHP.Add(new LstResult { ColName = "集團員工薪金", Type = "_groupStaffSalaryPHP", Amt = _groupStaffSalaryPHP, SortSeq = _lstSortSeq });
                    _lstSortSeq++;

                    //消費袋
                    var _expenseBagPHP = _lstMiscPHP.Where(x => x.wAccountingMiscItemCd == "EXPCARD_MANILA_MACAU" || x.wAccountingMiscItemCd == "EXPCARD2" || x.wAccountingMiscItemCd == "COMPBAG" || x.wAccountingMiscItemCd == "STAFFBAG" || x.wAccountingMiscItemCd == "BFROOMTICKEXP").Join(_lstAddCompMiscPHP, a => new { a.wCompNo, a.wCurrCode }, b => new { b.wCompNo, b.wCurrCode }, (a, b) => new { a.wAmt, b.wType }).Select(x => x.wAmt).Sum();
                    _lstPHP.Add(new LstResult { ColName = "消費袋", Type = "_expenseBagPHP", Amt = _expenseBagPHP, SortSeq = _lstSortSeq });
                    _lstSortSeq++;

                    //太旅盈/虧數
                    var _travelProfitOrLossPHP = _lstMiscPHP.Where(x => x.wAccountingMiscItemCd == "TRAVELPROFIT").Join(_lstAddCompMiscPHP, a => new { a.wCompNo, a.wCurrCode }, b => new { b.wCompNo, b.wCurrCode }, (a, b) => new { a.wAmt, b.wType }).Select(x => x.wAmt).Sum();
                    _lstPHP.Add(new LstResult { ColName = "集團承担太旅盈/虧數", Type = "_travelProfitOrLossPHP", Amt = _travelProfitOrLossPHP, SortSeq = _lstSortSeq });
                    _lstSortSeq++;

                    //UO數
                    var _uoPHP = _lstMiscPHP.Where(x => x.wAccountingMiscItemCd == "UO").Join(_lstAddCompMiscPHP, a => new { a.wCompNo, a.wCurrCode }, b => new { b.wCompNo, b.wCurrCode }, (a, b) => new { a.wAmt, b.wType }).Select(x => x.wAmt).Sum();
                    _lstPHP.Add(new LstResult { ColName = "集團承担UO數", Type = "_uoPHP", Amt = _uoPHP, SortSeq = _lstSortSeq });
                    _lstSortSeq++;

                    //補佣數
                    var _commadjPHP = _lstMiscPHP.Where(x => x.wAccountingMiscItemCd == "COMMADJ").Join(_lstAddCompMiscPHP, a => new { a.wCompNo, a.wCurrCode }, b => new { b.wCompNo, b.wCurrCode }, (a, b) => new { a.wAmt, b.wType }).Select(x => x.wAmt).Sum();
                    _lstPHP.Add(new LstResult { ColName = "集團承担補佣數", Type = "_commadjPHP", Amt = _commadjPHP, SortSeq = _lstSortSeq });
                    _lstSortSeq++;

                    //過期M *asking the data source
                    _lstPHP.Add(new LstResult { ColName = "過期M", Type = "_expiredM", Amt = 0, SortSeq = _lstSortSeq });
                    _lstSortSeq++;

                    //包佣數
                    var _commissionPHP = _lstMiscPHP.Where(x => x.wAccountingMiscItemCd == "COMMISSION").Join(_lstAddCompMiscPHP, a => new { a.wCompNo, a.wCurrCode }, b => new { b.wCompNo, b.wCurrCode }, (a, b) => new { a.wAmt, b.wType }).Select(x => x.wAmt).Sum();
                    _lstPHP.Add(new LstResult { ColName = "包佣數", Type = "_commissionPHP", Amt = _commissionPHP, SortSeq = _lstSortSeq });
                    _lstSortSeq++;

                    //lst result
                    foreach (var lstPHP in _lstPHP.OrderBy(x => x.SortSeq)) {
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        _currentCol++;
                        var tempRow = _currentRow;
                        _ws.Cells[_currentRow, _currentCol].Value = lstPHP.ColName;
                        _ws.Cells[_currentRow, _currentCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(217,217,217), Color.FromArgb(217, 217, 217));

                        _ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                        _ws.Cells[_currentRow, _currentCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        tempRow++;
                        _ws.Cells[tempRow, _currentCol].Value = lstPHP.Amt;
                        _ws.Cells[tempRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        _ws.Cells[tempRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                        _ws.Cells[tempRow, _currentCol].Style.NumberFormat = "#,##0_ ;[Red]-#,##0 ";


                        tempRow++;
                        _startMerged = tempRow;
                        foreach (var lstRation in _lstRatio) {
                            _ws.Cells[tempRow, _currentCol].Value = lstPHP.Amt * (lstRation.wRollingCNYRatio / _totalRollingAmt);
                            _ws.Cells[tempRow, _currentCol].Style.NumberFormat = "#,##0_ ;[Red]-#,##0 ";
                            _ws.Cells[tempRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                            tempRow++;
                            _ws.Cells[tempRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                            _endMerged = tempRow;
                            tempRow++;
                        }
                    }
                    // CNY rolling
                    _ws.Cells[_currentRow, _currentCol + 4].Value = "CNY轉碼數(萬)A100 % +B50 % ";
                    _currentRow++;
                   //_currentRow++;
                    foreach (var item in _lstRatio) {
                        _ws.Cells[_currentRow, _currentCol + 2].Value = item.wCompName;
                        _ws.Cells[_currentRow, _currentCol + 3].Value = item.wRollingCNYRatio / _totalRollingAmt;
                      
                        _ws.Cells[_currentRow, _currentCol + 3].Style.NumberFormat = "0.00%";
                        _ws.Cells[_currentRow, _currentCol + 4].Value = item.wRollingCNYRatio;
                        _ws.Cells[_currentRow, _currentCol + 4].Style.NumberFormat = "#,##0_ ;[Red]-#,##0 ";
                        _currentRow++;
                        _currentRow++;
                    }
                    _ws.Cells[_currentRow - 2, _currentCol + 4].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                    _ws.Cells[_currentRow - 1, _currentCol + 4].Value = _totalRollingAmt;
                    _ws.Cells[_currentRow - 1, _currentCol + 4].Style.NumberFormat = "#,##0_ ;[Red]-#,##0 ";
                    _currentRow++;
                    //get max col len
                    _maxColLength = _currentCol + 4;

                    CellRange _mergedPHP = _ws.Cells.GetSubrange("A" + _startMerged, "A" + _endMerged);
                    _mergedPHP.Merged = true;
                    _ws.Cells["A" + _startMerged].Value = "PHP";
                    _ws.Cells["A" + _startMerged].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                    _ws.Cells["A" + _startMerged].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                    _ws.Cells["A" + _startMerged].Style.VerticalAlignment = VerticalAlignmentStyle.Center;
                    _ws.Cells["A" + _startMerged].Style.Font.Weight = ExcelFont.BoldWeight;
                    //*** _currentRow += _lstRatio.Count() * 2;

                    _currentCol = _startCurrentCol;
                    // delete no need border 
                     _ws.Rows[_currentRow - 1].Delete();
                    //_currentRow++;

                    #endregion




                    #region HKD
                    //HKD
                    var _lstHKD = new List<LstResult>();
                    _lstSortSeq = 0;
                    var _lstMiscHKD = _lstMisc.Where(x => x.wCurrCode == "HKD").ToList();
                    var _lstAddCompMiscHKD = _lstAddCompMisc.Where(x => x.wCurrCode == "HKD" && x.wType == "PAID_BY_COMP" && x.wLocationGrp == pLocationGrp).ToList();

                    //集團員工薪金
                    var _groupStaffSalaryHKD = _lstSalary.Where(x => x.wAccountingMiscItemType == "SALARY_HKD" && x.wCurrCode == "HKD").Join(_lstAddCompSalary.Where(x => x.wCurrCode == "HKD" && x.wLocationGrp == pLocationGrp), a => new { a.wCompNo, a.wCurrCode }, b => new { b.wCompNo, b.wCurrCode }, (a, b) => new { a.wAmt, b.wType }).Where(x => x.wType == "COMP_LINDA").Select(x => x.wAmt).Sum();
                    _lstHKD.Add(new LstResult { ColName = "集團員工薪金", Type = "_groupStaffSalaryHKD", Amt = _groupStaffSalaryHKD, SortSeq = _lstSortSeq });
                    _lstSortSeq++;

                    //消費袋
                    var _expenseBagHKD = _lstMiscHKD.Where(x => x.wAccountingMiscItemCd == "EXPCARD_MANILA_MACAU" || x.wAccountingMiscItemCd == "EXPCARD2" || x.wAccountingMiscItemCd == "COMPBAG" || x.wAccountingMiscItemCd == "STAFFBAG" || x.wAccountingMiscItemCd == "BFROOMTICKEXP").Join(_lstAddCompMiscHKD, a => new { a.wCompNo, a.wCurrCode }, b => new { b.wCompNo, b.wCurrCode }, (a, b) => new { a.wAmt, b.wType }).Select(x => x.wAmt).Sum();
                    _lstHKD.Add(new LstResult { ColName = "消費袋", Type = "_expenseBagHKD", Amt = _expenseBagHKD, SortSeq = _lstSortSeq });
                    _lstSortSeq++;

                    //太旅盈/虧數
                    var _travelProfitOrLossHKD = _lstMiscHKD.Where(x => x.wAccountingMiscItemCd == "TRAVELPROFIT").Join(_lstAddCompMiscHKD, a => new { a.wCompNo, a.wCurrCode }, b => new { b.wCompNo, b.wCurrCode }, (a, b) => new { a.wAmt, b.wType }).Select(x => x.wAmt).Sum();
                    _lstHKD.Add(new LstResult { ColName = "集團承担太旅盈/虧數", Type = "_travelProfitOrLossHKD", Amt = _travelProfitOrLossHKD, SortSeq = _lstSortSeq });
                    _lstSortSeq++;

                    //UO數
                    var _uoHKD = _lstMiscHKD.Where(x => x.wAccountingMiscItemCd == "UO").Join(_lstAddCompMiscHKD, a => new { a.wCompNo, a.wCurrCode }, b => new { b.wCompNo, b.wCurrCode }, (a, b) => new { a.wAmt, b.wType }).Select(x => x.wAmt).Sum();
                    _lstHKD.Add(new LstResult { ColName = "集團承担UO數", Type = "_uoHKD", Amt = _uoHKD, SortSeq = _lstSortSeq });
                    _lstSortSeq++;

                    //補佣數
                    var _commadjHKD = _lstMiscHKD.Where(x => x.wAccountingMiscItemCd == "COMMADJ").Join(_lstAddCompMiscHKD, a => new { a.wCompNo, a.wCurrCode }, b => new { b.wCompNo, b.wCurrCode }, (a, b) => new { a.wAmt, b.wType }).Select(x => x.wAmt).Sum();
                    _lstHKD.Add(new LstResult { ColName = "集團承担補佣數", Type = "_commadjHKD", Amt = _commadjHKD, SortSeq = _lstSortSeq });
                    _lstSortSeq++;

                    //過期M 
                    _lstHKD.Add(new LstResult { ColName = "過期M", Type = "_expiredM", Amt = 0, SortSeq = _lstSortSeq });
                    _lstSortSeq++;

                    //包佣數
                    var _commissionHKD = _lstMiscHKD.Where(x => x.wAccountingMiscItemCd == "COMMISSION").Join(_lstAddCompMiscHKD, a => new { a.wCompNo, a.wCurrCode }, b => new { b.wCompNo, b.wCurrCode }, (a, b) => new { a.wAmt, b.wType }).Select(x => x.wAmt).Sum();
                    _lstHKD.Add(new LstResult { ColName = "包佣數", Type = "_commissionHKD", Amt = _commissionHKD, SortSeq = _lstSortSeq });
                    _lstSortSeq++;

                    //lst result
                    foreach (var lstHKD in _lstHKD.OrderBy(x => x.SortSeq)) {
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        _currentCol++;
                        var tempRow = _currentRow;
                        _ws.Cells[_currentRow, _currentCol].Value = lstHKD.ColName;
                        _ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                        _ws.Cells[_currentRow, _currentCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(217, 217, 217), Color.FromArgb(217, 217, 217));
                        tempRow++;
                        _ws.Cells[tempRow, _currentCol].Value = lstHKD.Amt;
                        _ws.Cells[tempRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                        _ws.Cells[tempRow, _currentCol].Style.NumberFormat = "#,##0_ ;[Red]-#,##0 ";
                        _ws.Cells[tempRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        tempRow++;
                        _startMerged = tempRow;
                        foreach (var lstRation in _lstRatio) {
                            _ws.Cells[tempRow, _currentCol].Value = lstHKD.Amt * (lstRation.wRollingCNYRatio / _totalRollingAmt);
                            _ws.Cells[tempRow, _currentCol].Style.NumberFormat = "#,##0_ ;[Red]-#,##0 ";
                            _ws.Cells[tempRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                            tempRow++;
                            _ws.Cells[tempRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                            _endMerged = tempRow;
                            tempRow++;
                        }
                    }
                    CellRange _mergedHKD = _ws.Cells.GetSubrange("A" + _startMerged, "A" + _endMerged);
                    _mergedHKD.Merged = true;
                    _ws.Cells["A" + _startMerged].Value = "HKD";
                    _ws.Cells["A" + _startMerged].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                    _ws.Cells["A" + _startMerged].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                    _ws.Cells["A" + _startMerged].Style.VerticalAlignment = VerticalAlignmentStyle.Center;
                    _ws.Cells["A" + _startMerged].Style.Font.Weight = ExcelFont.BoldWeight;
                    _currentRow += _lstRatio.Count() * 2;
                    _currentCol = _startCurrentCol;
                    _currentRow++;
                    // delete no need border 
                    _ws.Rows[_currentRow].Delete();
                    _currentRow++;
                    #endregion

                    #region CNY
                    //CNY
                    var _lstCNY = new List<LstResult>();
                    _lstSortSeq = 0;
                    var _lstMiscCNY = _lstMisc.Where(x => x.wCurrCode == "CNY").ToList();
                    var _lstAddCompMiscCNY = _lstAddCompMisc.Where(x => x.wCurrCode == "CNY" && x.wType == "PAID_BY_COMP" && x.wLocationGrp == pLocationGrp).ToList();

                    //集團(linda)薪金
                    var _groupStaffSalaryCNY = _lstSalary.Where(x => x.wAccountingMiscItemType == "SALARY_CNY" && x.wCurrCode == "CNY").Join(_lstAddCompSalary.Where(x => x.wCurrCode == "CNY" && x.wLocationGrp == pLocationGrp), a => new { a.wCompNo, a.wCurrCode }, b => new { b.wCompNo, b.wCurrCode }, (a, b) => new { a.wAmt, b.wType }).Where(x => x.wType == "COMP_STAFF").Select(x => x.wAmt).Sum();
                    _lstCNY.Add(new LstResult { ColName = "集團員工薪金", Type = "_groupStaffSalaryCNY", Amt = _groupStaffSalaryCNY, SortSeq = _lstSortSeq });
                    _lstSortSeq++;

                    //消費袋
                    var _expenseBagCNY = _lstMiscCNY.Where(x => x.wAccountingMiscItemCd == "EXPCARD_MANILA_MACAU" || x.wAccountingMiscItemCd == "EXPCARD2" || x.wAccountingMiscItemCd == "COMPBAG" || x.wAccountingMiscItemCd == "STAFFBAG" || x.wAccountingMiscItemCd == "BFROOMTICKEXP").Join(_lstAddCompMiscCNY, a => new { a.wCompNo, a.wCurrCode }, b => new { b.wCompNo, b.wCurrCode }, (a, b) => new { a.wAmt, b.wType }).Select(x => x.wAmt).Sum();
                    _lstCNY.Add(new LstResult { ColName = "消費袋", Type = "_expenseBagCNY", Amt = _expenseBagCNY, SortSeq = _lstSortSeq });
                    _lstSortSeq++;

                    //太旅盈/虧數
                    var _travelProfitOrLossCNY = _lstMiscCNY.Where(x => x.wAccountingMiscItemCd == "TRAVELPROFIT").Join(_lstAddCompMiscCNY, a => new { a.wCompNo, a.wCurrCode }, b => new { b.wCompNo, b.wCurrCode }, (a, b) => new { a.wAmt, b.wType }).Select(x => x.wAmt).Sum();
                    _lstCNY.Add(new LstResult { ColName = "集團承担太旅盈/虧數", Type = "_travelProfitOrLossCNY", Amt = _travelProfitOrLossCNY, SortSeq = _lstSortSeq });
                    _lstSortSeq++;

                    //UO數
                    var _uoCNY = _lstMiscCNY.Where(x => x.wAccountingMiscItemCd == "UO").Join(_lstAddCompMiscCNY, a => new { a.wCompNo, a.wCurrCode }, b => new { b.wCompNo, b.wCurrCode }, (a, b) => new { a.wAmt, b.wType }).Select(x => x.wAmt).Sum();
                    _lstCNY.Add(new LstResult { ColName = "集團承担UO數", Type = "_uoCNY", Amt = _uoCNY, SortSeq = _lstSortSeq });
                    _lstSortSeq++;

                    //補佣數
                    var _commadjCNY = _lstMiscCNY.Where(x => x.wAccountingMiscItemCd == "COMMADJ").Join(_lstAddCompMiscCNY, a => new { a.wCompNo, a.wCurrCode }, b => new { b.wCompNo, b.wCurrCode }, (a, b) => new { a.wAmt, b.wType }).Select(x => x.wAmt).Sum();
                    _lstCNY.Add(new LstResult { ColName = "集團承担補佣數", Type = "_commadjCNY", Amt = _commadjCNY, SortSeq = _lstSortSeq });
                    _lstSortSeq++;

                    //過期M 
                    _lstCNY.Add(new LstResult { ColName = "過期M", Type = "_expiredM", Amt = 0, SortSeq = _lstSortSeq });
                    _lstSortSeq++;

                    //包佣數
                    var _commissionCNY = _lstMiscCNY.Where(x => x.wAccountingMiscItemCd == "COMMISSION").Join(_lstAddCompMiscCNY, a => new { a.wCompNo, a.wCurrCode }, b => new { b.wCompNo, b.wCurrCode }, (a, b) => new { a.wAmt, b.wType }).Select(x => x.wAmt).Sum();
                    _lstCNY.Add(new LstResult { ColName = "包佣數", Type = "_commissionCNY", Amt = _commissionCNY, SortSeq = _lstSortSeq });
                    _lstSortSeq++;

                    //lst result
                    foreach (var lstCNY in _lstCNY.OrderBy(x => x.SortSeq)) {
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        _currentCol++;
                        var tempRow = _currentRow;
                        _ws.Cells[_currentRow, _currentCol].Value = lstCNY.ColName;
                        _ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                        _ws.Cells[_currentRow, _currentCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(217, 217, 217), Color.FromArgb(217, 217, 217));
                        tempRow++;
                        _ws.Cells[tempRow, _currentCol].Value = lstCNY.Amt;
                        _ws.Cells[tempRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                        _ws.Cells[tempRow, _currentCol].Style.NumberFormat = "#,##0_ ;[Red]-#,##0 ";
                        _ws.Cells[tempRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        tempRow++;
                        _startMerged = tempRow;
                        foreach (var lstRation in _lstRatio) {
                            _ws.Cells[tempRow, _currentCol].Value = lstCNY.Amt * (lstRation.wRollingCNYRatio / _totalRollingAmt);
                            _ws.Cells[tempRow, _currentCol].Style.NumberFormat = "#,##0_ ;[Red]-#,##0 ";
                            _ws.Cells[tempRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                            tempRow++;
                            _ws.Cells[tempRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                            _endMerged = tempRow;
                            tempRow++;
                        }

                    }

                   
                    CellRange _mergedCNY = _ws.Cells.GetSubrange("A" + _startMerged, "A" + _endMerged);
                    _mergedCNY.Merged = true;
                    _ws.Cells["A" + _startMerged].Value = "CNY";
                    _ws.Cells["A" + _startMerged].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                    _ws.Cells["A" + _startMerged].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                    _ws.Cells["A" + _startMerged].Style.VerticalAlignment = VerticalAlignmentStyle.Center;
                    _ws.Cells["A" + _startMerged].Style.Font.Weight = ExcelFont.BoldWeight;
                    _currentRow += _lstRatio.Count() * 2;
                    _currentCol = _startCurrentCol;
                    _currentRow++;
                    // delete no need border 
                    _ws.Rows[_currentRow].Delete();
                    #endregion

                    //set format
                    for (int i = 1; i <= _maxColLength; i++) {
                        //_ws.Columns[i].AutoFit();
                        _ws.Columns[i].Width = 25 * 256;
                        _ws.Columns[i].Style.Font.Size = 12 * 20;
                    }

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

    class LstResult {
        public string ColName { get; set; }
        public string Type { get; set; }
        public decimal Amt { get; set; }
        public int SortSeq { get; set; }
    }
}
