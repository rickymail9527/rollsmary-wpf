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
    public class ExRptSupportComp : BaseExcelReport, IExcelReport {
        public ExRptSupportComp(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            string pLocationGrp = "";
            string pGroup = "";
            string pYearMth = "";
            char pStatus = 'A';

            if (__valCollect["pLocationGrp"] is string) pLocationGrp = __valCollect["pLocationGrp"].ToString();
            if (__valCollect["pGroup"] is string) pGroup = __valCollect["pGroup"].ToString();
            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();

            string _templatePath = __currDirectory + "ExcelTemplate\\RptAccountingSupportComp.xlsx";

            try {

                ReportInfo _info = new ReportInfo();

                List<GetAccountingIncomeResult> Lst = new List<GetAccountingIncomeResult>();

                Lst = _info.GetRptAccountingIncome(pLocationGrp, pGroup, pYearMth, pStatus);
                Lst = _info.GetRptAccountingIncome(pLocationGrp, pGroup, pYearMth, pStatus);

                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];

                if (Lst != null && !Lst.Count.Equals(0)) {

                    //Set report info 
                    _ws.Cells["A1"].Value = Lang.typeRACCOUNTINGSUPPORTCOMP_Report;
                    _ws.Cells["B2"].Value = pYearMth;
                    _ws.Cells["B3"].Value = _info.GetRptFnLocationGrpCName(pLocationGrp);
                    _ws.Cells["J2"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                    _ws.Cells["J3"].Value = __compMainName;

                    // start row col 支持次數(賬房)
                    int _FreqStartRow = 7;
                    int _FreqStartCol = 1;
                    // start row col 支援場館 水錢
                    int _TipsStartRow = 10;
                    int _TipsStartCol = 1;
                    // start row col 支援場館 刷咭
                    int _CardStartRow = 16;
                    int _CardStartCol = 1;

                    #region 賬房
                    //set 賬房 col and row color and border 
                    for (int i = 0; i < 4; i++) {
                        _ws.Cells[4, i].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(230, 184, 183), Color.FromArgb(230, 184, 183));
                        _ws.Cells[4, i].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        _ws.Cells[5, i].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);

                        _ws.Cells[4, i].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Medium);
                        _ws.Cells[5, i].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Medium);
                    }
                    _ws.Cells["A5"].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Medium);
                    _ws.Cells["A6"].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Medium);

                    _ws.Cells["D5"].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Medium);
                    _ws.Cells["D6"].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Medium);

                    _ws.Cells["D6"].Style.Font.Weight = ExcelFont.BoldWeight;



                    List<GetAccountingIncomeResult> _tipsWaterFreqLst = Lst.Where(x => x.wAccountingIncomeItemType == "TIPS_WATER_FREQ").OrderBy(x => x.wSortSeq).ToList();

                    //賬房 有支援次數
                    var _totalSupFreq = _tipsWaterFreqLst.Sum(x => x.wAmt);
                    //var _totalSupFreq = _tipsWaterFreqLst.Sum(x => x.wAmt)??0;


                    //賬房 無支援次數
                    decimal _totalNoneSupFreq = 0;
                    if (Lst.Any(x => x.wAccountingIncomeItemType == "TIPS_WATER")) {
                        _totalNoneSupFreq = Lst.Where(x => x.wAccountingIncomeItemType == "TIPS_WATER").Select(x => x.wAmt).FirstOrDefault();
                    }

                    #region Temp
                    //total comp count   //
                    var tTotalComp = Lst.Where(x => x.wAccountingIncomeItemType == "TIPS_WATER_FREQ").Count();
                    //集團水錢每份
                    decimal tEachCompTipsAmt = 7710;
                    _ws.Cells["B25"].Value = tEachCompTipsAmt;
                    _ws.Cells["L25"].Value = tEachCompTipsAmt;

                    //賬房中央及海外隊(水錢)份數
                    decimal tCentralAndOverseaTipsTotal = 134.26M;
                    _ws.Cells["B27"].Value = tCentralAndOverseaTipsTotal;
                    _ws.Cells["G27"].Value = tCentralAndOverseaTipsTotal;

                    //集團刷咭每份
                    decimal tPerCompCardAmt = 238;
                    _ws.Cells["G25"].Value = tPerCompCardAmt;
                    _ws.Cells["Q25"].Value = tPerCompCardAmt;

                    //貴賓廳海外隊	
                    decimal tOverseaVipTotal = 9;
                    _ws.Cells["L27"].Value = tOverseaVipTotal;
                    _ws.Cells["Q27"].Value = tOverseaVipTotal;


                    //在各館抽取之(水錢)總銀碼
                    decimal tTakeTipsAmtTotal = Math.Round(tEachCompTipsAmt * tCentralAndOverseaTipsTotal, 0);
                    _ws.Cells["B29"].Value = tTakeTipsAmtTotal;

                    //每1次支援水錢
                    decimal tEachTipsAmt = tTakeTipsAmtTotal / (_totalSupFreq + _totalNoneSupFreq);
                    _ws.Cells["B33"].Value = tEachTipsAmt;

                    //在各館抽取之(刷咭)總銀碼
                    decimal tCompTakeCardAmtTotal = tPerCompCardAmt * tCentralAndOverseaTipsTotal;
                    _ws.Cells["G29"].Value = tCompTakeCardAmtTotal;

                    //刷咭總支援次數
                    decimal tCradSupportAmtTotal = _totalSupFreq;
                    _ws.Cells["G30"].Value = tCradSupportAmtTotal;

                    //每1次支援刷咭
                    decimal tEachSupportCardAmt = tCompTakeCardAmtTotal / tCradSupportAmtTotal;
                    _ws.Cells["G33"].Value = tEachSupportCardAmt;

                    //各館必須承擔之總(水錢)
                    decimal tCompTipsPayTotal = _totalNoneSupFreq * tEachTipsAmt;
                    _ws.Cells["B30"].Value = tCompTipsPayTotal;
                    _ws.Cells["d30"].Value = tCompTipsPayTotal / tTotalComp;

                    //各館按支援次數承擔之總(水錢)
                    decimal tCompSupportTipsTotal = tEachTipsAmt * _totalSupFreq;
                    _ws.Cells["B31"].Value = tCompSupportTipsTotal;


                    //在各館抽取之(水錢)總銀碼 (海外)
                    decimal tOverseaTakeTipsAmtTotal = tEachCompTipsAmt * tOverseaVipTotal;
                    _ws.Cells["L29"].Value = tOverseaTakeTipsAmtTotal;

                    //各館必須承擔之每份水錢 (海外)
                    decimal tEachOverseaCompPayTipsAmt = tOverseaTakeTipsAmtTotal / tTotalComp;
                    _ws.Cells["L31"].Value = tEachOverseaCompPayTipsAmt;

                    //在各館抽取之(刷咭)總銀碼
                    decimal tOverseaCompTakeCardAmtTotal = tPerCompCardAmt * tOverseaVipTotal;
                    _ws.Cells["Q29"].Value = tOverseaCompTakeCardAmtTotal;

                    //各館必須承擔之每份刷咭
                    decimal tOverseaEachCompPayCardAmt = tOverseaCompTakeCardAmtTotal / tTotalComp;
                    _ws.Cells["Q31"].Value = tOverseaEachCompPayCardAmt;


                    #endregion

                    // set _tipsWaterFreq to 賬房(有支援次數)
                    _ws.Cells[5, 1].Value = _totalSupFreq;
                    _ws.Cells[5, 2].Value = _totalNoneSupFreq;
                    _ws.Cells[5, 3].Value = _totalSupFreq + _totalNoneSupFreq;
                    #endregion

                    #region 支援場館 次數
                    //cell style
                    _ws.Cells[_FreqStartRow, _FreqStartCol - 1].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(252, 213, 180), Color.FromArgb(252, 213, 180));
                    _ws.Cells[_FreqStartRow, _FreqStartCol - 1].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                    _ws.Cells[_FreqStartRow, _FreqStartCol - 1].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Medium);
                    _ws.Cells[_FreqStartRow, _FreqStartCol - 1].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Medium);
                    _ws.Cells[_FreqStartRow + 1, _FreqStartCol - 1].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Medium);
                    _ws.Cells[_FreqStartRow + 1, _FreqStartCol - 1].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Medium);

                    // loop 支持次數(賬房)
                    foreach (GetAccountingIncomeResult _tipsWaterFreq in _tipsWaterFreqLst) {
                        //cell style
                        _ws.Cells[_FreqStartRow, _FreqStartCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(252, 213, 180), Color.FromArgb(252, 213, 180));
                        _ws.Cells[_FreqStartRow, _FreqStartCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        _ws.Cells[_FreqStartRow + 1, _FreqStartCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        _ws.Cells[_FreqStartRow, _FreqStartCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Medium);
                        _ws.Cells[_FreqStartRow + 1, _FreqStartCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Medium);

                        //value
                        _ws.Cells[_FreqStartRow, _FreqStartCol].Value = _tipsWaterFreq.wCompName;
                        _ws.Cells[_FreqStartRow + 1, _FreqStartCol].Value = _tipsWaterFreq.wAmt;
                        _FreqStartCol++;
                    }
                    //cell style
                    _ws.Cells[_FreqStartRow, _FreqStartCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(252, 213, 180), Color.FromArgb(252, 213, 180));
                    _ws.Cells[_FreqStartRow, _FreqStartCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                    _ws.Cells[_FreqStartRow, _FreqStartCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Medium);
                    _ws.Cells[_FreqStartRow, _FreqStartCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Medium);
                    _ws.Cells[_FreqStartRow, _FreqStartCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Medium);
                    _ws.Cells[_FreqStartRow + 1, _FreqStartCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Medium);
                    _ws.Cells[_FreqStartRow + 1, _FreqStartCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Medium);
                    _ws.Cells[_FreqStartRow + 1, _FreqStartCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Medium);

                    //sum 
                    _ws.Cells[_FreqStartRow, _FreqStartCol].Value = "支援總次數";
                    _ws.Cells[_FreqStartRow, _FreqStartCol].Style.Font.Weight = ExcelFont.BoldWeight;
                    _ws.Cells[_FreqStartRow + 1, _FreqStartCol].Value = _totalSupFreq;
                    _ws.Cells[_FreqStartRow + 1, _FreqStartCol].Style.Font.Weight = ExcelFont.BoldWeight;
                    #endregion

                    #region 支援場館 水錢
                    decimal _sumTipsBasicAmt = 0;
                    decimal _sumTipsSupportAmt = 0;
                    decimal _sumTipsVipAmt = 0;
                    decimal _sumTipsTotalAmt = 0;

                    //cell style
                    _ws.Cells[_TipsStartRow, _TipsStartCol - 1].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(228, 223, 236), Color.FromArgb(228, 223, 236));
                    _ws.Cells[_TipsStartRow + 4, _TipsStartCol - 1].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(204, 153, 255), Color.FromArgb(204, 153, 255));
                    _ws.Cells[_TipsStartRow, _TipsStartCol - 1].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                    _ws.Cells[_TipsStartRow + 1, _TipsStartCol - 1].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                    _ws.Cells[_TipsStartRow + 2, _TipsStartCol - 1].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                    _ws.Cells[_TipsStartRow + 3, _TipsStartCol - 1].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                    _ws.Cells[_TipsStartRow + 4, _TipsStartCol - 1].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);

                    _ws.Cells[_TipsStartRow, _TipsStartCol - 1].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Medium);
                    _ws.Cells[_TipsStartRow, _TipsStartCol - 1].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Medium);
                    _ws.Cells[_TipsStartRow + 1, _TipsStartCol - 1].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Medium);
                    _ws.Cells[_TipsStartRow + 2, _TipsStartCol - 1].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Medium);
                    _ws.Cells[_TipsStartRow + 3, _TipsStartCol - 1].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Medium);
                    _ws.Cells[_TipsStartRow + 4, _TipsStartCol - 1].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Medium);
                    _ws.Cells[_TipsStartRow + 4, _TipsStartCol - 1].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Medium);


                    //loop 支援場館 水錢
                    foreach (GetAccountingIncomeResult _tipsWaterFreq in _tipsWaterFreqLst) {
                        //cell style
                        //_ws.Cells[_TipsStartRow, _TipsStartCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(228, 223, 236), Color.FromArgb(228, 223, 236));
                        // _ws.Cells[_TipsStartRow, _TipsStartCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        //_ws.Cells[_TipsStartRow + 1, _TipsStartCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        //_ws.Cells[_TipsStartRow, _TipsStartCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Medium);

                        //cell style
                        _ws.Cells[_TipsStartRow, _TipsStartCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(228, 223, 236), Color.FromArgb(228, 223, 236));
                        _ws.Cells[_TipsStartRow, _TipsStartCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        _ws.Cells[_TipsStartRow + 1, _TipsStartCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        _ws.Cells[_TipsStartRow + 2, _TipsStartCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        _ws.Cells[_TipsStartRow + 3, _TipsStartCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        _ws.Cells[_TipsStartRow + 4, _TipsStartCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        _ws.Cells[_TipsStartRow, _TipsStartCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Medium);
                        _ws.Cells[_TipsStartRow + 4, _TipsStartCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Medium);

                        //value
                        _ws.Cells[_TipsStartRow, _TipsStartCol].Value = _tipsWaterFreq.wCompName;
                        _ws.Cells[_TipsStartRow + 1, _TipsStartCol].Value = tCompTipsPayTotal / tTotalComp;
                        _ws.Cells[_TipsStartRow + 2, _TipsStartCol].Value = _tipsWaterFreq.wAmt * tEachTipsAmt;
                        _ws.Cells[_TipsStartRow + 3, _TipsStartCol].Value = tEachOverseaCompPayTipsAmt;
                        _ws.Cells[_TipsStartRow + 4, _TipsStartCol].Value = (tCompTipsPayTotal / tTotalComp) + (_tipsWaterFreq.wAmt * tEachTipsAmt) + tEachOverseaCompPayTipsAmt;

                        //cell style
                        _ws.Cells[_TipsStartRow + 4, _TipsStartCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(204, 153, 255), Color.FromArgb(204, 153, 255));
                        //cell style
                        //_ws.Cells[_TipsStartRow + 4, _TipsStartCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(204, 153, 255), Color.FromArgb(204, 153, 255));

                        _sumTipsBasicAmt += tCompTipsPayTotal / tTotalComp;
                        _sumTipsSupportAmt += _tipsWaterFreq.wAmt * tEachTipsAmt;
                        _sumTipsVipAmt += tEachOverseaCompPayTipsAmt;
                        _sumTipsTotalAmt += (tCompTipsPayTotal / tTotalComp) + (_tipsWaterFreq.wAmt * tEachTipsAmt) + tEachOverseaCompPayTipsAmt;

                        _TipsStartCol++;
                    }
                    //cell style
                    _ws.Cells[_TipsStartRow, _TipsStartCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(228, 223, 236), Color.FromArgb(228, 223, 236));
                    _ws.Cells[_TipsStartRow + 4, _TipsStartCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(204, 153, 255), Color.FromArgb(204, 153, 255));
                    _ws.Cells[_TipsStartRow, _TipsStartCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                    _ws.Cells[_TipsStartRow + 1, _TipsStartCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                    _ws.Cells[_TipsStartRow + 2, _TipsStartCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                    _ws.Cells[_TipsStartRow + 3, _TipsStartCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                    _ws.Cells[_TipsStartRow + 4, _TipsStartCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);

                    _ws.Cells[_TipsStartRow, _TipsStartCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Medium);
                    _ws.Cells[_TipsStartRow, _TipsStartCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Medium);
                    _ws.Cells[_TipsStartRow, _TipsStartCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Medium);
                    _ws.Cells[_TipsStartRow + 1, _TipsStartCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Medium);
                    _ws.Cells[_TipsStartRow + 1, _TipsStartCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Medium);
                    _ws.Cells[_TipsStartRow + 2, _TipsStartCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Medium);
                    _ws.Cells[_TipsStartRow + 2, _TipsStartCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Medium);
                    _ws.Cells[_TipsStartRow + 3, _TipsStartCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Medium);
                    _ws.Cells[_TipsStartRow + 3, _TipsStartCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Medium);
                    _ws.Cells[_TipsStartRow + 4, _TipsStartCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Medium);
                    _ws.Cells[_TipsStartRow + 4, _TipsStartCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Medium);
                    _ws.Cells[_TipsStartRow + 4, _TipsStartCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Medium);

                    //sum 
                    _ws.Cells[_TipsStartRow, _TipsStartCol].Value = "承擔(水錢)之總銀碼";
                    _ws.Cells[_TipsStartRow, _TipsStartCol].Style.Font.Weight = ExcelFont.BoldWeight;
                    _ws.Cells[_TipsStartRow + 1, _TipsStartCol].Value = _sumTipsBasicAmt;
                    _ws.Cells[_TipsStartRow + 1, _TipsStartCol].Style.Font.Weight = ExcelFont.BoldWeight;
                    _ws.Cells[_TipsStartRow + 2, _TipsStartCol].Value = _sumTipsSupportAmt;
                    _ws.Cells[_TipsStartRow + 2, _TipsStartCol].Style.Font.Weight = ExcelFont.BoldWeight;
                    _ws.Cells[_TipsStartRow + 3, _TipsStartCol].Value = _sumTipsVipAmt;
                    _ws.Cells[_TipsStartRow + 3, _TipsStartCol].Style.Font.Weight = ExcelFont.BoldWeight;
                    _ws.Cells[_TipsStartRow + 4, _TipsStartCol].Value = _sumTipsTotalAmt;
                    _ws.Cells[_TipsStartRow + 4, _TipsStartCol].Style.Font.Weight = ExcelFont.BoldWeight;
                    #endregion

                    #region 支援場館 刷咭
                    decimal _sumCardFreq = 0;
                    decimal _sumCardAmt = 0;
                    decimal _sumCardVipAmt = 0;
                    decimal _sumCardTotalAmt = 0;

                    int _cardRowLength = 5;

                    //cell style
                    _ws.Cells[_CardStartRow, _CardStartCol - 1].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(183, 222, 232), Color.FromArgb(183, 222, 232));
                    _ws.Cells[_CardStartRow + 4, _CardStartCol - 1].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(183, 222, 232), Color.FromArgb(183, 222, 232));
                    _ws.Cells[_CardStartRow, _CardStartCol - 1].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                    _ws.Cells[_CardStartRow + 1, _CardStartCol - 1].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                    _ws.Cells[_CardStartRow + 2, _CardStartCol - 1].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                    _ws.Cells[_CardStartRow + 3, _CardStartCol - 1].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                    _ws.Cells[_CardStartRow + 4, _CardStartCol - 1].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);

                    _ws.Cells[_CardStartRow, _CardStartCol - 1].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Medium);
                    _ws.Cells[_CardStartRow, _CardStartCol - 1].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Medium);
                    _ws.Cells[_CardStartRow + 1, _CardStartCol - 1].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Medium);
                    _ws.Cells[_CardStartRow + 2, _CardStartCol - 1].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Medium);
                    _ws.Cells[_CardStartRow + 3, _CardStartCol - 1].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Medium);
                    _ws.Cells[_CardStartRow + 4, _CardStartCol - 1].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Medium);
                    _ws.Cells[_CardStartRow + 4, _CardStartCol - 1].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Medium);


                    //loop 支援場館 刷咭
                    foreach (GetAccountingIncomeResult _tipsWaterFreq in _tipsWaterFreqLst) {
                        //cell style
                        _ws.Cells[_CardStartRow, _CardStartCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(183, 222, 232), Color.FromArgb(183, 222, 232));
                        _ws.Cells[_CardStartRow, _CardStartCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        _ws.Cells[_CardStartRow + 1, _CardStartCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        _ws.Cells[_CardStartRow + 2, _CardStartCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        _ws.Cells[_CardStartRow + 3, _CardStartCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        _ws.Cells[_CardStartRow + 4, _CardStartCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        _ws.Cells[_CardStartRow, _CardStartCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Medium);
                        _ws.Cells[_CardStartRow + 4, _CardStartCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Medium);
                        //value
                        _ws.Cells[_CardStartRow, _CardStartCol].Value = _tipsWaterFreq.wCompName;
                        _ws.Cells[_CardStartRow + 1, _CardStartCol].Value = _tipsWaterFreq.wAmt;
                        _ws.Cells[_CardStartRow + 2, _CardStartCol].Value = _tipsWaterFreq.wAmt * tEachSupportCardAmt;
                        _ws.Cells[_CardStartRow + 3, _CardStartCol].Value = tOverseaEachCompPayCardAmt;
                        _ws.Cells[_CardStartRow + 4, _CardStartCol].Value = _tipsWaterFreq.wAmt * tEachSupportCardAmt + tOverseaEachCompPayCardAmt;

                        //cell style
                        _ws.Cells[_CardStartRow + 4, _CardStartCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(183, 222, 232), Color.FromArgb(183, 222, 232));


                        _sumCardFreq += _tipsWaterFreq.wAmt;
                        _sumCardAmt += _tipsWaterFreq.wAmt * tEachSupportCardAmt;
                        _sumCardVipAmt += tOverseaEachCompPayCardAmt;
                        _sumCardTotalAmt += _tipsWaterFreq.wAmt * tEachSupportCardAmt + tOverseaEachCompPayCardAmt;

                        _CardStartCol++;
                    }
                    //cell style
                    _ws.Cells[_CardStartRow, _CardStartCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(183, 222, 232), Color.FromArgb(183, 222, 232));
                    _ws.Cells[_CardStartRow + 4, _CardStartCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(183, 222, 232), Color.FromArgb(183, 222, 232));
                    _ws.Cells[_CardStartRow, _CardStartCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                    _ws.Cells[_CardStartRow + 1, _CardStartCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                    _ws.Cells[_CardStartRow + 2, _CardStartCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                    _ws.Cells[_CardStartRow + 3, _CardStartCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                    _ws.Cells[_CardStartRow + 4, _CardStartCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);

                    _ws.Cells[_CardStartRow, _CardStartCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Medium);
                    _ws.Cells[_CardStartRow, _CardStartCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Medium);
                    _ws.Cells[_CardStartRow, _CardStartCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Medium);
                    _ws.Cells[_CardStartRow + 1, _CardStartCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Medium);
                    _ws.Cells[_CardStartRow + 1, _CardStartCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Medium);
                    _ws.Cells[_CardStartRow + 2, _CardStartCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Medium);
                    _ws.Cells[_CardStartRow + 2, _CardStartCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Medium);
                    _ws.Cells[_CardStartRow + 3, _CardStartCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Medium);
                    _ws.Cells[_CardStartRow + 3, _CardStartCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Medium);
                    _ws.Cells[_CardStartRow + 4, _CardStartCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Medium);
                    _ws.Cells[_CardStartRow + 4, _CardStartCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Medium);
                    _ws.Cells[_CardStartRow + 4, _CardStartCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Medium);

                    //sum
                    _ws.Cells[_CardStartRow, _CardStartCol].Value = "承擔(刷咭)之總銀碼";
                    _ws.Cells[_CardStartRow, _CardStartCol].Style.Font.Weight = ExcelFont.BoldWeight;
                    _ws.Cells[_CardStartRow + 1, _CardStartCol].Value = _sumCardFreq;
                    _ws.Cells[_CardStartRow + 1, _CardStartCol].Style.Font.Weight = ExcelFont.BoldWeight;
                    _ws.Cells[_CardStartRow + 2, _CardStartCol].Value = _sumCardAmt;
                    _ws.Cells[_CardStartRow + 2, _CardStartCol].Style.Font.Weight = ExcelFont.BoldWeight;
                    _ws.Cells[_CardStartRow + 3, _CardStartCol].Value = _sumCardVipAmt;
                    _ws.Cells[_CardStartRow + 3, _CardStartCol].Style.Font.Weight = ExcelFont.BoldWeight;
                    _ws.Cells[_CardStartRow + 4, _CardStartCol].Value = _sumCardTotalAmt;
                    _ws.Cells[_CardStartRow + 4, _CardStartCol].Style.Font.Weight = ExcelFont.BoldWeight;


                    //_ws.Columns["Z"].AutoFit();
                    _ws.Columns[_CardStartCol].AutoFit();
                    #endregion

                    //CellRange cr = _ws.Cells.GetSubrange("F2", "J8");
                    //cr.Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Dashed);

                }
                else {
                    _ws.Cells["A" + 5].Value = Lang.txtMsgNoRecord;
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

