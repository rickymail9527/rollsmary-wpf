using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Drawing;
using System.Linq;
using GemBox.Spreadsheet;
using RollsMary.Share.Resources;
//using RollsMary.Data.DataContext.ReportAccountContext;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global;

namespace RollsMary.Data.Infos.Report {
    /// <summary>
    /// 會計總表
    /// RptAccountingSummary
    /// </summary>
    public class ExRptAccountingSummary : BaseExcelReport, IExcelReport {

        public ExRptAccountingSummary(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public class GetAccountingSummaryResult {
            public DateTime wDate { get; set; }
            public bool wIsForeign { get; set; }
            public string wCompCName { get; set; }
            public int wCompNo { get; set; }
            public decimal wRollingAmt { get; set; }    //轉碼數
            public decimal wWinLossAmt { get; set; }       //殺數
            public int wNumOfVisitors { get; set; }     //館次
        }

        //public class GetTargetRollingResult {
        //    public string wYearMth { get; set; }
        //    public int wCompNo { get; set; }
        //    public bool wIsForeign { get; set; }
        //    public decimal wTargetAmt { get; set; }
        //}

        public byte[] ExportExcelReport() {


            if (__valCollect["pDate"] is string) {
                pDate = Convert.ToDateTime(__valCollect["pDate"]);
                pYearMth = pDate.ToString(ConstantString.STR_DATE_YEARMTH);
            }



            string _templatePath = __currDirectory + "ExcelTemplate\\RptAccountingSummary.xlsx";

            try {

                ReportInfo _info = new ReportInfo();
                ReportAccountInfo _infoAccount = new ReportAccountInfo();
                List<GetTargetRollingResult> LstTarget = _info.GetTargetRolling(pYearMth).OrderBy(x => x.wCompNo).ToList();
                List<GetTargetRollingResult> LstLastMthTarget = _info.GetTargetRolling(pDate.AddMonths(-1).ToString(ConstantString.STR_DATE_YEARMTH)).OrderBy(x => x.wCompNo).ToList();
                List<GetRptAccountingSummaryMonthAmtResult> LstMonth = _info.GetRptAccountingSummaryMonthAmt(pDate, pYearMth, pCurrCode).OrderBy(x => x.wCompNo).ToList();
                List<GetRptAccountingSummaryMonthAmtResult> LstLastMonth = _info.GetRptAccountingSummaryMonthAmt(pDate.AddMonths(-1), pDate.ToString(ConstantString.STR_DATE_YEARMTH), pCurrCode).OrderBy(x => x.wCompNo).ToList();
                List<GetRptAccountingSummaryDailyAmtResult> LstDaily = _info.GetRptAccountingSummaryDailyAmt(pDate, pYearMth, pCurrCode).Where(x => x.wIsDisplay == "Y").OrderBy(x => x.wCompNo).ThenBy(x => x.wDate).ToList();

                if (LstTarget.Count == 0 || LstLastMthTarget.Count == 0 || LstMonth.Count == 0 || LstLastMonth.Count == 0 || LstDaily.Count == 0)
                {
                    //AcsUtils.IsOutputMessageOK();
                    return new byte[0];
                }

                DateTime FirstDate = new DateTime(pDate.Year, pDate.Month, 1);
                DateTime LastMthFinalDate = FirstDate.AddDays(-1);
                
                List<GetRptAccountingSummaryMonthAmtResult> MacLst = new List<GetRptAccountingSummaryMonthAmtResult>();
                List<GetRptAccountingSummaryMonthAmtResult> MacLastMthLst = new List<GetRptAccountingSummaryMonthAmtResult>();
                List<GetRptAccountingSummaryMonthAmtResult> ForeLst = new List<GetRptAccountingSummaryMonthAmtResult>();
                List<GetRptAccountingSummaryMonthAmtResult> ForeLastMthLst = new List<GetRptAccountingSummaryMonthAmtResult>();

                MacLst = LstMonth.Where(x => x.wIsForeign.Equals("N")).ToList();
                MacLastMthLst = LstLastMonth.Where(x => x.wIsForeign.Equals("N")).ToList();
                ForeLst = LstMonth.Where(x => x.wIsForeign.Equals("Y")).ToList();
                ForeLastMthLst = LstLastMonth.Where(x => x.wIsForeign.Equals("Y")).ToList();

                __excel = ExcelFile.Load(_templatePath);
                if (__excel.Worksheets.Count >= 2) {
                    #region First Page "累計排名"
                    
                    ExcelWorksheet _ws = __excel.Worksheets[0];

                    
                    // Highest Record
                    //_ws.Cells["D2"].Value = LstDaily.Max(x => x.wRollingAmt) / 10000;
                    //_ws.Cells["E2"].Value = LstDaily.OrderByDescending(x => x.wRollingAmt).FirstOrDefault().wDate.ToString("yy年MM月dd日");
                    //_ws.Cells["D3"].Value = LstDaily.Max(x => x.wWinLossAmt) / 10000;
                    //_ws.Cells["E3"].Value = LstDaily.OrderByDescending(x => x.wWinLossAmt).FirstOrDefault().wDate.ToString("yy年MM月dd日");
                    _ws.Cells["E6"].Value = pDate.ToString("yy年MM月dd日");
                    _ws.Cells["D8"].Value = String.Concat("本月累計 (截至：", pDate.ToString("yyyy"), "年", pDate.ToString("MM") + "月", pDate.ToString("dd"), "日)");

                    int _startRow = 10;
                    int _currRow = _startRow;
                    int _SubcurrRow = _startRow;
                    
                    if (LstDaily != null && !LstDaily.Count.Equals(0) && LstMonth != null && !LstMonth.Count.Equals(0)) {
                        //Macau
                        for (int i = 0; i <MacLst.Count(); i++) {
                            InitPage1CellFormat(_ws, _currRow);

                            _ws.Cells["B" + _currRow].Value = MacLst.Where(x => x.wRollingAmt > MacLst[i].wRollingAmt || x.wRollingAmt.Equals(MacLst[i].wRollingAmt) && x.wCompNo < MacLst[i].wCompNo).Count() + 1;
                            _ws.Cells["C" + _currRow].Value = MacLst[i].wCompCName;
                            _ws.Cells["D" + _currRow].Value = MacLst[i].wRollingAmt;
                            _ws.Cells["E" + _currRow].Value =
                                !MacLastMthLst.Any(x => x.wCompNo == MacLst[i].wCompNo) ||                                      //場館上月沒有轉碼數
                                MacLastMthLst.Where(x => x.wCompNo == MacLst[i].wCompNo).FirstOrDefault().wRollingAmt == 0 ? "N/A" : //場館上月轉碼數為0
                               (((MacLst[i].wRollingAmt - MacLastMthLst.Where(x => x.wCompNo == MacLst[i].wCompNo).FirstOrDefault().wRollingAmt) / MacLastMthLst.Where(x => x.wCompNo == MacLst[i].wCompNo).FirstOrDefault().wRollingAmt) * 100 ?? 0).ToString(ConstantString.STR_AMT_FORMAT_SHORT) + "%";

                            _ws.Cells["F" + _currRow].Value = MacLst[i].wWinLossAmt;
                            _ws.Cells["G" + _currRow].Value = MacLst[i].wRollingAmt == 0 ? "N/A" :
                                (((MacLst[i].wWinLossAmt / MacLst[i].wRollingAmt) * 100) ?? 0).ToString(ConstantString.STR_AMT_FORMAT_SHORT) + "%";
                            _ws.Cells["H" + _currRow].Value = MacLastMthLst.Where(x => x.wCompNo == MacLst[i].wCompNo).Sum(x => x.wRollingAmt ?? 0).ToString(ConstantString.STR_AMT_FORMAT_SHORT);;
                            var Target = LstTarget.Where(x => x.wCompNo == MacLst[i].wCompNo).FirstOrDefault();
                            var LastMthTarget = LstLastMthTarget.Where(x => x.wCompNo == MacLst[i].wCompNo).FirstOrDefault();
                            _ws.Cells["I" + _currRow].Value = Target != null ? Target.wTargetAmt : 0;
                            _ws.Cells["J" + _currRow].Value = LastMthTarget != null ? LastMthTarget.wTargetAmt : 0;
                            _currRow++;
                        }

                        InitPage1CellFormat(_ws, _currRow++);

                        //Macau SubTotal
                        InitPage1CellFormat(_ws, _currRow);
                        InitPage1SubTotalFormat(_ws, _currRow);

                        _ws.Cells["B" + _currRow].Value = 0;
                        _ws.Cells["C" + _currRow].Value = String.Format("{0} - {1}", Lang.wMacauJunket, Lang.txtTotal);
                        _ws.Cells["D" + _currRow].Value = MacLst.Sum(x => x.wRollingAmt);
                        _ws.Cells["E" + _currRow].Value = MacLastMthLst.Sum(x => x.wRollingAmt) == 0 ? "N/A" : ((((MacLst.Sum(x => x.wRollingAmt) / MacLastMthLst.Sum(x => x.wRollingAmt)) - 1) * 100) ?? 0).ToString(ConstantString.STR_AMT_FORMAT_SHORT) + "%";
                        _ws.Cells["F" + _currRow].Value = MacLst.Sum(x => x.wWinLossAmt);
                        _ws.Cells["G" + _currRow].Value = MacLst.Sum(x => x.wRollingAmt) == 0 ? "N/A" : ((((MacLst.Sum(x => x.wWinLossAmt) / MacLst.Sum(x => x.wRollingAmt))) * 100) ?? 0).ToString(ConstantString.STR_AMT_FORMAT_SHORT) + "%";
                        _ws.Cells["H" + _currRow].Value = MacLastMthLst.Sum(x => x.wRollingAmt);
                        _ws.Cells["I" + _currRow].Value = LstTarget.Where(x => x.wIsForeign.Equals("N")).Sum(x => x.wTargetAmt);
                        _ws.Cells["J" + _currRow].Value = LstLastMthTarget.Where(x => x.wIsForeign.Equals("N")).Sum(x => x.wTargetAmt);//LstLastMonth.Where(x => !x.wIsForeign.Equals("Y")).Sum(x => x.wRollingAmt ?? 0).ToString(ConstantString.STR_AMT_FORMAT_SHORT);
                        _currRow++;


                        //Foreign
                        InitPage1CellFormat(_ws, _currRow);
                        _ws.Cells["B" + _currRow].Value = Lang.global_txtForeign + Lang.txtRank;
                        _ws.Cells["B" + _currRow].Style.Font = new ExcelFont { Color = Color.Black, Weight = ExcelFont.BoldWeight, Name = "微軟正黑體" };
                        _ws.Cells["B" + _currRow].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                        _currRow++;

                        for (int i = 0; i < ForeLst.Count(); i++) {
                            InitPage1CellFormat(_ws, _currRow);

                            _ws.Cells["B" + _currRow].Value = ForeLst.Where(x => x.wRollingAmt > ForeLst[i].wRollingAmt || x.wRollingAmt.Equals(ForeLst[i].wRollingAmt) && x.wCompNo < ForeLst[i].wCompNo).Count() + 1;
                            _ws.Cells["C" + _currRow].Value = ForeLst[i].wCompCName;
                            _ws.Cells["D" + _currRow].Value = ForeLst[i].wRollingAmt;
                            _ws.Cells["E" + _currRow].Value =
                                (!ForeLastMthLst.Any(x => x.wCompNo == ForeLst[i].wCompNo) ||
                                ForeLastMthLst.Where(x => x.wCompNo == ForeLst[i].wCompNo).FirstOrDefault().wRollingAmt == 0) ? "N/A" :
                                // ((((ForeLst[i].wRollingAmt / (MacLastMthLst[i].wRollingAmt + new Random(_currRow).Next() - new Random(_currRow * 2).Next())) - 1) * 100) ?? 0).ToString(ConstantString.STR_AMT_FORMAT_SHORT) + "%";
                                (((ForeLst[i].wRollingAmt - ForeLastMthLst.Where(x => x.wCompNo == ForeLst[i].wCompNo).FirstOrDefault().wRollingAmt) / ForeLastMthLst.Where(x => x.wCompNo == ForeLst[i].wCompNo).FirstOrDefault().wRollingAmt) * 100 ?? 0).ToString(ConstantString.STR_AMT_FORMAT_SHORT) + "%";

                            _ws.Cells["F" + _currRow].Value = ForeLst[i].wWinLossAmt;
                            _ws.Cells["G" + _currRow].Value = ForeLst[i].wRollingAmt == 0 ? "N/A" : 
                                (((ForeLst[i].wWinLossAmt / ForeLst[i].wRollingAmt) * 100) ?? 0).ToString(ConstantString.STR_AMT_FORMAT_SHORT) + "%";
                            _ws.Cells["H" + _currRow].Value = ForeLastMthLst[i].wRollingAmt;
                            var Target = LstTarget.Where(x => x.wCompNo == ForeLst[i].wCompNo).FirstOrDefault();
                            var LastMthTarget = LstLastMthTarget.Where(x => x.wCompNo == ForeLst[i].wCompNo).FirstOrDefault();
                            _ws.Cells["I" + _currRow].Value = Target != null ? Target.wTargetAmt : 0;
                            _ws.Cells["J" + _currRow].Value = LastMthTarget != null ? LastMthTarget.wTargetAmt : 0;

                            _currRow++;
                        }

                        InitPage1CellFormat(_ws, _currRow++);
                        InitPage1CellFormat(_ws, _currRow++);
                        InitPage1CellFormat(_ws, _currRow++);

                        //Foreign SubTotal
                        InitPage1CellFormat(_ws, _currRow);
                        InitPage1SubTotalFormat(_ws, _currRow);

                        _ws.Cells["B" + _currRow].Value = 0;
                        _ws.Cells["C" + _currRow].Value = String.Format("{0} - {1}", Lang.wForeignJunket, Lang.txtTotal);
                        _ws.Cells["D" + _currRow].Value = ForeLst.Sum(x => x.wRollingAmt);
                        _ws.Cells["E" + _currRow].Value = ForeLastMthLst.Sum(x => x.wRollingAmt) == 0 ? "N/A" : ((((ForeLst.Sum(x => x.wRollingAmt) / ForeLastMthLst.Sum(x => x.wRollingAmt)) - 1) * 100) ?? 0).ToString(ConstantString.STR_AMT_FORMAT_SHORT) + "%";
                        _ws.Cells["F" + _currRow].Value = ForeLst.Sum(x => x.wWinLossAmt);
                        _ws.Cells["G" + _currRow].Value = ForeLst.Sum(x => x.wRollingAmt) == 0 ? "N/A" : ((((ForeLst.Sum(x => x.wWinLossAmt) / ForeLst.Sum(x => x.wRollingAmt))) * 100) ?? 0).ToString(ConstantString.STR_AMT_FORMAT_SHORT) + "%";
                        _ws.Cells["H" + _currRow].Value = ForeLastMthLst.Sum(x => x.wRollingAmt);
                        _ws.Cells["I" + _currRow].Value = LstTarget.Where(x => x.wIsForeign.Equals("Y")).Sum(x => x.wTargetAmt);
                        _ws.Cells["J" + _currRow].Value = LstLastMthTarget.Where(x => x.wIsForeign.Equals("Y")).Sum(x => x.wTargetAmt);//LstLastMonth.Where(x => x.wIsForeign.Equals("Y")).Sum(x => x.wRollingAmt ?? 0).ToString(ConstantString.STR_AMT_FORMAT_SHORT);
                        _currRow++;
                        InitPage1CellFormat(_ws, _currRow++);

                        //Total
                        InitPage1CellFormat(_ws, _currRow);
                        InitPage1TotalFormat(_ws, _currRow);
                        _ws.Cells["B" + _currRow].Value = 99;
                        _ws.Cells["C" + _currRow].Value = String.Format("{0} - {1}", Lang.global_txtCompanyGroup, Lang.txtTotal);
                        _ws.Cells["D" + _currRow].Value = LstMonth.Sum(x => x.wRollingAmt);
                        _ws.Cells["E" + _currRow].Value = LstLastMonth.Sum(x => x.wRollingAmt) == 0 ? "N/A" : ((((LstMonth.Sum(x => x.wRollingAmt) / LstLastMonth.Sum(x => x.wRollingAmt)) - 1) * 100) ?? 0).ToString(ConstantString.STR_AMT_FORMAT_SHORT) + "%";
                        _ws.Cells["F" + _currRow].Value = LstMonth.Sum(x => x.wWinLossAmt);
                        _ws.Cells["G" + _currRow].Value = LstMonth.Sum(x => x.wRollingAmt) == 0 ? "N/A" : ((((LstMonth.Sum(x => x.wWinLossAmt) / LstMonth.Sum(x => x.wRollingAmt))) * 100) ?? 0).ToString(ConstantString.STR_AMT_FORMAT_SHORT) + "%";
                        _ws.Cells["H" + _currRow].Value = LstLastMonth.Sum(x => x.wRollingAmt);
                        _ws.Cells["I" + _currRow].Value = LstTarget.Sum(x => x.wTargetAmt);
                        _ws.Cells["J" + _currRow].Value = LstLastMthTarget.Sum(x => x.wTargetAmt);  //LstLastMonth.Sum(x => x.wRollingAmt ?? 0).ToString(ConstantString.STR_AMT_FORMAT_SHORT);
                        InitPage1EOTFormat(_ws, ++_currRow);

                        //Give Reminder in the right hand side if it breaks the records. 
                        //Rolling Record: L9 to L12
                        //WinLoss Record: L15 to L19
                        //NumOfVisitors: L...
                    }
                    
                    #endregion
                    #region Second Page "轉碼及殺數明細"

                    _ws = __excel.Worksheets[1];
                    #region Table1
                    _ws.Cells["C3"].Value = Lang.txtPlace;
                    _ws.Cells["D3"].Value = Lang.txtSelectedDate + Lang.txtRoll;
                    _ws.Cells["E3"].Value = Lang.txtCurrentMonth + "\n" + Lang.txtAccumulate + Lang.txtRoll;
                    //_ws.Cells["D2"].Value = Lst.Where(x => x.wRollingAmt > 0).Max(x => x.wDate).Day;
                    _ws.Cells["D2"].Value = pDate.Day;
                    _ws.Cells["D2"].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                    _ws.Cells["E1"].Value = pDate.ToString(ConstantString.STR_DATE_YEARMTH);
                    //DateTime _tmpDate = pDate.AddDays(-pDate.Day);
                    DateTime _tmpDate = LastMthFinalDate;
                    _ws.Cells["F1"].Value = _tmpDate.ToString(ConstantString.STR_DATE_DAY_MONTH_YEAR);
                    _ws.Cells["F2"].Value = "0";
                    _ws.Cells["H2"].Value = "1";
                    _tmpDate = _tmpDate.AddDays(1);
                    _ws.Cells["G1"].Value = _tmpDate.ToString(ConstantString.STR_DATE_DAY_MONTH_YEAR);                 
                    LoadDateColumnName(0, _tmpDate, _ws);
                    CellStyle _style1 = new CellStyle { HorizontalAlignment = HorizontalAlignmentStyle.Center, VerticalAlignment = VerticalAlignmentStyle.Center, Font = new ExcelFont { Name = "Cambria" } };
                    _style1.FillPattern.SetSolid(Color.FromArgb(255, 255, 204));
                    _ws.Columns[6 + pDate.Day].Cells[2].Style = _style1;
                    CellStyle _style2 = new CellStyle { VerticalAlignment = VerticalAlignmentStyle.Center };
                    _style2.FillPattern.SetSolid(Color.FromArgb(220, 230, 241));
                    _currRow = 4;
                    for (int i = 0; i < LstMonth.Count; i++) {
                        InitPage2Table1CellFormat(_ws, _currRow, _tmpDate);
                        bool _hasCurDateAmount = hasDailyAmount(pDate, LstMonth[i].wCompNo, LstDaily);
                        bool _hasFirstDateAmount = hasDailyAmount(_tmpDate, LstMonth[i].wCompNo, LstDaily);
                        bool _hasLastMthFinalDateAmount = hasDailyAmount(LastMthFinalDate, LstMonth[i].wCompNo, LstDaily);
                        decimal? FirstDateAmount = _hasFirstDateAmount ? LstDaily.Where(x => x.wDate.Equals(FirstDate) && x.wCompNo.Equals(LstMonth[i].wCompNo)).FirstOrDefault().wRollingAmt : 0;
                        decimal? LastMthFinalDateAmount = _hasLastMthFinalDateAmount ? LstDaily.Where(x => x.wDate.Equals(LastMthFinalDate) && x.wCompNo.Equals(LstMonth[i].wCompNo)).FirstOrDefault().wRollingAmt : 0;

                        _ws.Cells["A" + _currRow].Value = (LstMonth[i].wIsForeign.Equals("Y")) ? Lang.global_txtForeign : Lang.txtMacau;
                        _ws.Cells["B" + _currRow].Value = String.Format("{0} - {1}", LstMonth[i].wCompNo, LstMonth[i].wCompCName);
                        _ws.Cells["C" + _currRow].Value = LstMonth[i].wCompCName;
                        _ws.Cells["D" + _currRow].Value = _hasCurDateAmount ? (LstDaily.Where(x => x.wDate.Equals(pDate) && x.wCompNo.Equals(LstMonth[i].wCompNo)).FirstOrDefault().wRollingAmt ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT) : "-";
                        _ws.Cells["E" + _currRow].Value = LstMonth[i].wRollingAmt > 0 ? (LstMonth[i].wRollingAmt ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT): "-";
                        _ws.Cells["F" + _currRow].Value = _hasLastMthFinalDateAmount ? (LastMthFinalDateAmount ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT) : "-";
                        _ws.Cells["G" + _currRow].Value = _hasFirstDateAmount ? (FirstDateAmount ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT) : "-";
                        _ws.Cells["H" + _currRow].Value = _hasFirstDateAmount || _hasLastMthFinalDateAmount ? (FirstDateAmount + LastMthFinalDateAmount ?? 0 ).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT) : "-";
                        List<GetRptAccountingSummaryDailyAmtResult> _tmpLstDaily = LstDaily.Where(x => x.wCompNo.Equals(LstMonth[i].wCompNo)).OrderBy(x => x.wDate).ToList();
                        for (int j = 0; j < DateTime.DaysInMonth(_tmpDate.Year, _tmpDate.Month)-1; j++) {
                            DateTime _curDate = DateTime.Parse(_ws.Columns[8 + j].Cells[0].Value.ToString());
                            bool _hasAmount = hasDailyAmount(_curDate, LstMonth[i].wCompNo, LstDaily);
                            string _wRollingAmt = _hasAmount ? (LstDaily.Where(p => p.wDate == _curDate && p.wCompNo == LstMonth[i].wCompNo).FirstOrDefault().wRollingAmt ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT) : "-";
                            _ws.Columns[8 + j].Cells[_currRow - 1].Value = _wRollingAmt == "0" ? "-" : _wRollingAmt;
                        }
                        _currRow++;
                    }
                    //Total
                    InitPage2Table1CellFormat(_ws, _currRow++,_tmpDate);
                    InitPage2Table1CellFormat(_ws, _currRow++, _tmpDate);
                    InitPage2Table1SubTotalFormat(_ws, _currRow, _tmpDate);
                    decimal FirstDateSum = LstDaily.Where(x => x.wDate.Equals(FirstDate)).Sum(x => x.wRollingAmt ?? 0);
                    decimal LastMthFinalDateSum = LstDaily.Where(x => x.wDate.Equals(LastMthFinalDate)).Sum(x => x.wRollingAmt ?? 0);
                    _ws.Cells["C" + _currRow].Value = Lang.global_txtCompanyGroup + Lang.txtTotal;
                    _ws.Cells["D" + _currRow].Value = (LstDaily.Where(x => x.wDate.Equals(pDate)).Sum(x => x.wRollingAmt) ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                    _ws.Cells["E" + _currRow].Value = (LstMonth.Sum(x=> x.wRollingAmt ?? 0)).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                    _ws.Cells["F" + _currRow].Value = LastMthFinalDateSum.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                    _ws.Cells["G" + _currRow].Value = FirstDateSum.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                    _ws.Cells["H" + _currRow].Value = (FirstDateSum + LastMthFinalDateSum).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);

                    for (int j = 0; j < DateTime.DaysInMonth(_tmpDate.Year, _tmpDate.Month)-1; j++) {
                        DateTime _curDate = DateTime.Parse(_ws.Columns[8 + j].Cells[0].Value.ToString());
                        string Total = (LstDaily.Where(p => p.wDate == _curDate).Sum(x => x.wRollingAmt) ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                        if (Total == "0")
                        {
                            Total = "-";
                        }
                        else
                        {
                            //Column no. start from 2 
                            _ws.Cells[1, 8 + j].Value = (j + 2).ToString();
                        }
                        _ws.Columns[8 + j].Cells[_currRow - 1].Value = Total;
                    }
                    _currRow += 2;
                    //Sub Total
                    decimal MacFirstDateSum = LstDaily.Where(x => x.wDate.Equals(FirstDate) && x.wIsForeign.Equals("N")).Sum(x => x.wRollingAmt ?? 0);
                    decimal MacLastMthFinalDateSum = LstDaily.Where(x => x.wDate.Equals(LastMthFinalDate) && x.wIsForeign.Equals("N")).Sum(x => x.wRollingAmt ?? 0);
                    decimal ForeFirstDateSum = LstDaily.Where(x => x.wDate.Equals(FirstDate) && x.wIsForeign.Equals("Y")).Sum(x => x.wRollingAmt ?? 0);
                    decimal ForeLastMthFinalDateSum = LstDaily.Where(x => x.wDate.Equals(LastMthFinalDate) && x.wIsForeign.Equals("Y")).Sum(x => x.wRollingAmt ?? 0);
                    _ws.Cells["A" + _currRow].Value = "Validation";
                    _ws.Cells["B" + _currRow].Value = Lang.txtMacau;
                    _ws.Cells["C" + _currRow].Value = Lang.global_txtRollingAmt;
                    _ws.Cells["D" + _currRow].Value = LstDaily.Where(x => x.wDate.Equals(pDate) && x.wIsForeign.Equals("N")).Sum(x => x.wRollingAmt ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                    _ws.Cells["E" + _currRow].Value = LstMonth.Where(x => x.wIsForeign.Equals("N")).Sum(x => x.wRollingAmt ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                    _ws.Cells["F" + _currRow].Value = MacLastMthFinalDateSum.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                    _ws.Cells["G" + _currRow].Value = MacFirstDateSum.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                    _ws.Cells["H" + _currRow].Value = (MacFirstDateSum + MacLastMthFinalDateSum).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);

                    for (int i = 0; i < DateTime.DaysInMonth(_tmpDate.Year, _tmpDate.Month)-1; i++) {
                        DateTime _curDate = DateTime.Parse(_ws.Columns[8 + i].Cells[0].Value.ToString());
                        _ws.Columns[8 + i].Cells[_currRow - 1].Value = LstDaily.Where(x => x.wDate.Equals(_curDate) && x.wIsForeign.Equals("N")).Sum(x => x.wRollingAmt ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                    }

                    InitPage2Validation(_ws, _currRow, _tmpDate);
                    _currRow++;
                    _ws.Cells["A" + _currRow].Value = "Validation";
                    _ws.Cells["B" + _currRow].Value = Lang.txtForeign;
                    _ws.Cells["C" + _currRow].Value = Lang.global_txtRollingAmt;
                    _ws.Cells["D" + _currRow].Value = LstDaily.Where(x => x.wDate.Equals(pDate) && x.wIsForeign.Equals("Y")).Sum(x => x.wRollingAmt ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                    _ws.Cells["E" + _currRow].Value = LstMonth.Where(x => x.wIsForeign.Equals("Y")).Sum(x => x.wRollingAmt ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                    _ws.Cells["F" + _currRow].Value = ForeLastMthFinalDateSum.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                    _ws.Cells["G" + _currRow].Value = ForeFirstDateSum.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                    _ws.Cells["H" + _currRow].Value = (ForeFirstDateSum + ForeLastMthFinalDateSum).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                    for (int i = 0; i < DateTime.DaysInMonth(_tmpDate.Year, _tmpDate.Month)-1; i++) {
                        DateTime _curDate = DateTime.Parse(_ws.Columns[8 + i].Cells[0].Value.ToString());
                        _ws.Columns[8 + i].Cells[_currRow - 1].Value = LstDaily.Where(x => x.wDate.Equals(_curDate) && x.wIsForeign.Equals("Y")).Sum(x => x.wRollingAmt ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                    }
                    InitPage2Validation(_ws, _currRow, _tmpDate);
                    _currRow++;
                    //_ws.Cells["A" + _currRow].Value = "Validation";
                    //for (int i = 0; i < 35; i++) {
                       
                    //    _ws.Columns[3 + i].Cells[_currRow - 1].Value = (GetDecimalValFromExcel(_ws, _currRow - 5, 3 + i) - GetDecimalValFromExcel(_ws, _currRow - 2, 3 + i) - GetDecimalValFromExcel(_ws, _currRow - 3, 3 + i)).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                    //}
                    //InitPage2Validation(_ws, _currRow);
                    //_currRow++;

                    InitPage2Table1EOTFormat(_ws, _currRow);
                    List<GetNumOfCustomersResult> _result = _info.GetNumOfCustomers(pYearMth);
                    var curCustNum = _result.Where(x => x.wDate.Equals(pDate)).FirstOrDefault();
                    var FirstCustNum = _result.Where(x => x.wDate.Equals(FirstDate)).FirstOrDefault();
                    var LastFinalCustNum = _result.Where(x => x.wDate.Equals(LastMthFinalDate)).FirstOrDefault();
                    _ws.Cells["D" + _currRow].Value = (curCustNum == null ? 0 : curCustNum.wTotalCust ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                    _ws.Cells["F" + _currRow].Value = (FirstCustNum == null ? 0 : FirstCustNum.wTotalCust ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                    _ws.Cells["G" + _currRow].Value = (LastFinalCustNum == null ? 0 : LastFinalCustNum.wTotalCust ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                    for (int i = 0; i < DateTime.DaysInMonth(_tmpDate.Year, _tmpDate.Month)-1; i++) {
                        //Put Values
                        //if (_ws.Columns[7 + i].Cells[1].Value != null)
                        //{
                            var item = _result.Where(x => x.wDate.Equals(new DateTime(pDate.Year, pDate.Month, 1 + i))).FirstOrDefault();
                            _ws.Columns[7 + i].Cells[_currRow - 1].Value = (item == null ? 0 : item.wTotalCust ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                        //}
                    }
                    
                    _currRow += 3;
                    #endregion


                    #region Table2
                    InitPage2Table2Header(_ws, _currRow, _tmpDate);
                    //Header Values
                    _ws.Cells["C" + _currRow].Value = Lang.txtPlace;
                    _ws.Cells["D" + _currRow].Value = Lang.txtSelectedDate + Lang.txtWinLossAmt;
                    _ws.Cells["E" + _currRow].Value = Lang.txtCurrentMonth + "\n" + Lang.txtAccumulate + Lang.txtWinLossAmt;
                    _ws.Cells["F" + _currRow.ToString()].Value = _tmpDate.AddDays(-1).ToString(ConstantString.STR_DATE_DAY_MONTH_YEAR);
                    _ws.Cells["G"+ _currRow.ToString()].Value = _tmpDate.ToString(ConstantString.STR_DATE_DAY_MONTH_YEAR);
                    int _ColRowIndex = _currRow - 1;
                    LoadDateColumnName(_ColRowIndex, _tmpDate, _ws);
                    _currRow++;
                    
                    for (int i = 0; i < LstMonth.Count; i++) {
                        //_ws.Cells.GetSubrangeAbsolute(3 + i, 5, 3 + i, 37).Style = _style2;
                        bool _hasCurDateAmount = hasDailyAmount(pDate, LstMonth[i].wCompNo, LstDaily);
                        bool _hasFirstDateAmount = hasDailyAmount(FirstDate, LstMonth[i].wCompNo, LstDaily);
                        bool _hasLastMthFinalDateAmount = hasDailyAmount(LastMthFinalDate, LstMonth[i].wCompNo, LstDaily);
                        decimal? FirstDateAmt = _hasFirstDateAmount ? LstDaily.Where(x => x.wDate.Equals(FirstDate) && x.wCompNo.Equals(LstMonth[i].wCompNo)).FirstOrDefault().wWinLossAmt : 0;
                        decimal? LastMthFinalDateAmt = _hasLastMthFinalDateAmount ? LstDaily.Where(x => x.wDate.Equals(LastMthFinalDate) && x.wCompNo.Equals(LstMonth[i].wCompNo)).FirstOrDefault().wWinLossAmt : 0;

                        _ws.Cells["A" + _currRow].Value = (LstMonth[i].wIsForeign.Equals("Y")) ? Lang.global_txtForeign : Lang.txtMacau;
                        _ws.Cells["B" + _currRow].Value = String.Format("{0} - {1}", LstMonth[i].wCompNo, LstMonth[i].wCompCName);
                        _ws.Cells["C" + _currRow].Value = LstMonth[i].wCompCName;
                        _ws.Cells["D" + _currRow].Value = _hasCurDateAmount ? (LstDaily.Where(x => x.wDate.Equals(pDate) && x.wCompNo.Equals(LstMonth[i].wCompNo)).FirstOrDefault().wWinLossAmt ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT): "0"; 
                        _ws.Cells["E" + _currRow].Value = (LstDaily.Where(x => x.wCompNo.Equals(LstMonth[i].wCompNo)).Sum(x => x.wWinLossAmt) ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                        _ws.Cells["F" + _currRow].Value = (LastMthFinalDateAmt ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                        _ws.Cells["G" + _currRow].Value = (FirstDateAmt ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                        _ws.Cells["H" + _currRow].Value = (FirstDateAmt + LastMthFinalDateAmt ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                        for (int j = 0; j < DateTime.DaysInMonth(_tmpDate.Year, _tmpDate.Month)-1; j++) {
                            DateTime _curDate = DateTime.Parse(_ws.Columns[8 + j].Cells[_ColRowIndex].Value.ToString());
                            bool _hasAmount = hasDailyAmount(_curDate, LstMonth[i].wCompNo, LstDaily);
                            _ws.Columns[8 + j].Cells[_currRow - 1].Value = _hasAmount ? (LstDaily.Where(x => x.wDate == _curDate && x.wCompNo == LstMonth[i].wCompNo).FirstOrDefault().wWinLossAmt ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT) : "0";
                        }
                        InitPage2Table2CellFormat(_ws, _currRow++, _tmpDate);
                    }

                    InitPage2Table2CellFormat(_ws, _currRow++, _tmpDate);
                    InitPage2Table2CellFormat(_ws, _currRow++, _tmpDate);
                    InitPage2Table2SubTotal(_ws, _currRow, _tmpDate);
                    decimal FirstDateKillAmt = LstDaily.Where(x => x.wDate.Equals(FirstDate)).Sum(x => x.wWinLossAmt) ?? 0;
                    decimal LastMthFinalDateKillAmt = LstDaily.Where(x => x.wDate.Equals(LastMthFinalDate)).Sum(x => x.wWinLossAmt) ?? 0;

                    _ws.Cells["C" + _currRow].Value = Lang.global_txtCompanyGroup + Lang.txtTotal;
                    _ws.Cells["D" + _currRow].Value = (LstDaily.Where(x => x.wDate.Equals(pDate)).Sum(x => x.wWinLossAmt) ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                    _ws.Cells["E" + _currRow].Value = (LstMonth.Sum(x => x.wWinLossAmt) ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                    _ws.Cells["F" + _currRow].Value = LastMthFinalDateKillAmt.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                    _ws.Cells["G" + _currRow].Value = FirstDateKillAmt.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                    _ws.Cells["H" + _currRow].Value = (FirstDateKillAmt + LastMthFinalDateKillAmt).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                    for (int i = 0; i < DateTime.DaysInMonth(_tmpDate.Year, _tmpDate.Month)-1; i++) {

                        DateTime _curDate = DateTime.Parse(_ws.Columns[8 + i].Cells[0].Value.ToString());
                        _ws.Columns[8 + i].Cells[_currRow - 1].Value = LstDaily.Where(x => x.wDate.Equals(_curDate)).Sum(x => x.wWinLossAmt ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                    }

                    InitPage2Table2SubTotal(_ws, _currRow, _tmpDate);
                    //Values for subTotal
                    _currRow += 2;
                    decimal MacFirstDateKillAmt = LstDaily.Where(x => x.wDate.Equals(FirstDate) && x.wIsForeign.Equals("N")).Sum(x => x.wWinLossAmt ?? 0);
                    decimal MacLastMthFinalKillAmt = LstDaily.Where(x => x.wDate.Equals(LastMthFinalDate) && x.wIsForeign.Equals("N")).Sum(x => x.wWinLossAmt ?? 0);
                    decimal ForeFirstDateKillAmt = LstDaily.Where(x => x.wDate.Equals(FirstDate) && x.wIsForeign.Equals("Y")).Sum(x => x.wWinLossAmt ?? 0);
                    decimal ForeLastMthFinalKillAmt = LstDaily.Where(x => x.wDate.Equals(LastMthFinalDate) && x.wIsForeign.Equals("Y")).Sum(x => x.wWinLossAmt ?? 0);

                    _ws.Cells["A" + _currRow].Value = "Validation";
                    _ws.Cells["B" + _currRow].Value = Lang.txtMacau;
                    _ws.Cells["C" + _currRow].Value = Lang.txtWinLoss;
                    _ws.Cells["D" + _currRow].Value = LstDaily.Where(x => x.wDate.Equals(pDate) && x.wIsForeign.Equals("N")).Sum(x => x.wWinLossAmt ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                    _ws.Cells["E" + _currRow].Value = LstMonth.Where(x => x.wIsForeign.Equals("N")).Sum(x => x.wWinLossAmt ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                    _ws.Cells["F" + _currRow].Value = MacLastMthFinalKillAmt.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                    _ws.Cells["G" + _currRow].Value = MacFirstDateKillAmt.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                    _ws.Cells["H" + _currRow].Value = (MacFirstDateKillAmt + MacLastMthFinalKillAmt).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT); 
                    for (int i = 0; i < DateTime.DaysInMonth(_tmpDate.Year, _tmpDate.Month)-1; i++)
                    {
                        DateTime _curDate = DateTime.Parse(_ws.Columns[8 + i].Cells[0].Value.ToString());
                        _ws.Columns[8 + i].Cells[_currRow - 1].Value = LstDaily.Where(x => x.wDate.Equals(_curDate) && x.wIsForeign.Equals("N")).Sum(x => x.wWinLossAmt ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                    }
                    InitPage2Validation(_ws, _currRow++, _tmpDate);
                    _ws.Cells["A" + _currRow].Value = "Validation";
                    _ws.Cells["B" + _currRow].Value = Lang.txtForeign;
                    _ws.Cells["C" + _currRow].Value = Lang.txtWinLoss;
                    _ws.Cells["D" + _currRow].Value = LstDaily.Where(x => x.wDate.Equals(pDate) && x.wIsForeign.Equals("Y")).Sum(x => x.wWinLossAmt ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                    _ws.Cells["E" + _currRow].Value = LstMonth.Where(x => x.wIsForeign.Equals("Y")).Sum(x => x.wWinLossAmt ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                    _ws.Cells["F" + _currRow].Value = ForeLastMthFinalKillAmt.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                    _ws.Cells["G" + _currRow].Value = ForeFirstDateKillAmt.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                    _ws.Cells["H" + _currRow].Value = (ForeFirstDateKillAmt + ForeLastMthFinalKillAmt).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                    for (int i = 0; i < DateTime.DaysInMonth(_tmpDate.Year, _tmpDate.Month)-1; i++) {
                        
                        DateTime _curDate = DateTime.Parse(_ws.Columns[8 + i].Cells[0].Value.ToString());
                        _ws.Columns[8 + i].Cells[_currRow - 1].Value = LstDaily.Where(x => x.wDate.Equals(_curDate) && x.wIsForeign.Equals("Y")).Sum(x => x.wWinLossAmt ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                    }
                    InitPage2Validation(_ws, _currRow++, _tmpDate);
                    //_ws.Cells["A" + _currRow].Value = "Validation";
                    //for (int i = 0; i < 35; i++)
                    //{
                    //    _ws.Columns[3 + i].Cells[_currRow - 1].Value = (GetDecimalValFromExcel(_ws, _currRow - 5, 3 + i) - GetDecimalValFromExcel(_ws, _currRow - 2, 3 + i) - GetDecimalValFromExcel(_ws, _currRow - 3, 3 + i)).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                    //}
                    //InitPage2Validation(_ws, _currRow++);
                    #endregion
                    #endregion
                } else {
                    string _msg = "ExRptAccountingSummary - The Excel Template do not have enough worksheets.";
                    AcsUtils.ExcelRptLogAndThrowException(_msg, new Exception(_msg));
                }

                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }

        #region Page 1 Main Table
        private int SubrangeLastColumn = 37;
        public void InitPage1CellFormat(ExcelWorksheet ws, int currRow) {
            CellStyle _style = new CellStyle();
            _style.FillPattern.SetSolid(Color.FromArgb(238, 236, 225));

            ws.Cells.GetSubrangeAbsolute(currRow - 1, 1, currRow - 1, 9).Style = _style;
            ws.Cells["B" + currRow].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Double);
            ws.Cells["C" + currRow].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Medium);
            ws.Cells["G" + currRow].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Medium);
            ws.Cells["H" + currRow].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Medium);
            ws.Cells["I" + currRow].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Medium);
            ws.Cells["J" + currRow].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Double);

            ws.Cells["C" + currRow].Style.Font = new ExcelFont { Color = Color.Black, Weight = ExcelFont.BoldWeight, Name = "微軟正黑體" };
            ws.Cells["C" + currRow].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
            ws.Cells["D" + currRow].Style.NumberFormat = ConstantString.STR_AMT_FORMAT_PART_NOPOINT;
            ws.Cells["E" + currRow].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
            ws.Cells["F" + currRow].Style.NumberFormat = ConstantString.STR_AMT_FORMAT_PART_NOPOINT;
            ws.Cells["G" + currRow].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
            ws.Cells["H" + currRow].Style.NumberFormat = ConstantString.STR_AMT_FORMAT_PART_NOPOINT;
            ws.Cells["I" + currRow].Style.NumberFormat = ConstantString.STR_AMT_FORMAT_PART_NOPOINT;
            ws.Cells["J" + currRow].Style.NumberFormat = ConstantString.STR_AMT_FORMAT_PART_NOPOINT;

        }

        public void InitPage1SubTotalFormat(ExcelWorksheet ws, int currRow) {
            ws.Cells["D" + currRow].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
            ws.Cells["E" + currRow].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
            ws.Cells["F" + currRow].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
            ws.Cells["G" + currRow].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
            ws.Cells["H" + currRow].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
            ws.Cells["I" + currRow].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
            ws.Cells["J" + currRow].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
            ws.Cells["E" + currRow].Style.Font.Weight = ExcelFont.BoldWeight;
        }

        public void InitPage1TotalFormat(ExcelWorksheet ws, int currRow) {
            InitPage1SubTotalFormat(ws, currRow);
            ws.Rows[currRow].Style.Font.Weight = ExcelFont.BoldWeight;
        }

        public void InitPage1EOTFormat(ExcelWorksheet ws, int currRow) {
            CellStyle style = new CellStyle();
            style.FillPattern.SetSolid(Color.FromArgb(238, 236, 225));

            ws.Cells.GetSubrangeAbsolute(currRow - 1, 1, currRow - 1, 9).Style = style;
            ws.Cells["B" + currRow].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Double);
            ws.Cells["J" + currRow].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Double);
            ws.Cells["D" + currRow].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Double);
            ws.Cells["E" + currRow].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Double);
            ws.Cells["F" + currRow].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Double);
            ws.Cells["G" + currRow].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Double);
            ws.Cells["H" + currRow].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Double);
            ws.Cells["I" + currRow].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Double);
            ws.Cells["J" + currRow].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Double);

            ws.Cells["B" + currRow].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Double);
            ws.Cells["C" + currRow].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Double);
            ws.Cells["D" + currRow].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Double);
            ws.Cells["E" + currRow].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Double);
            ws.Cells["F" + currRow].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Double);
            ws.Cells["G" + currRow].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Double);
            ws.Cells["H" + currRow].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Double);
            ws.Cells["I" + currRow].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Double);
            ws.Cells["J" + currRow].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Double);
        }
        #endregion

        #region Page 2 Validation
        public void InitPage2Validation(ExcelWorksheet ws, int currRow, DateTime ptmpdate) {
            //Column A & B & C
            CellStyle _style = new CellStyle { VerticalAlignment = VerticalAlignmentStyle.Center };
            _style.Font = new ExcelFont { Name = "微軟正黑體", Size = 200, Color = Color.Black };
            ws.Cells["A" + currRow].Style = _style;
            ws.Cells["B" + currRow].Style = _style;
            ws.Cells["C" + currRow].Style = _style;

            //Column D
            CellStyle _styleRed = new CellStyle {
                Font = new ExcelFont {
                    Name = "Cambria",
                    Size = 200,
                    Color = Color.Red
                },
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            if (GetDecimalValFromExcel(ws, currRow - 1, 3) < 0) {
                //ws.Columns[3].Cells[currRow - 1].Value = String.Format("({0})", Math.Abs(GetDecimalValFromExcel(ws, currRow - 1, 3)).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT));
                ws.Columns[3].Cells[currRow - 1].Style = _styleRed;
            }

            //Column E
            CellStyle _styleRed1 = new CellStyle {
                Font = new ExcelFont {
                    Name = "Cambria",
                    Size = 200,
                    Color = Color.Red
                },
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            if (GetDecimalValFromExcel(ws, currRow - 1, 4) < 0) {
                //ws.Columns[4].Cells[currRow - 1].Value = String.Format("({0})", Math.Abs(GetDecimalValFromExcel(ws, currRow - 1, 4)).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT));
                ws.Columns[4].Cells[currRow - 1].Style = _styleRed1;
            }

            //Other
            CellStyle _styleRed2 = new CellStyle {
                Font = new ExcelFont {
                    Name = "Cambria",
                    Size = 200,
                    Color = Color.Red
                },
                VerticalAlignment = VerticalAlignmentStyle.Center
            };
            //for (int i = 0; i < 33; i++) {
            for (int i = 0; i < DateTime.DaysInMonth(ptmpdate.Year, ptmpdate.Month) + 2; i++) {
                if (GetDecimalValFromExcel(ws, currRow - 1, 5 + i) < 0) {
                   // ws.Columns[5 + i].Cells[currRow - 1].Value = String.Format("({0})", Math.Abs(GetDecimalValFromExcel(ws, currRow - 1, 5 + i)).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT));
                    ws.Columns[5 + i].Cells[currRow - 1].Style = _styleRed2;
                }
            }

            //Other
            CellStyle _style1 = new CellStyle { VerticalAlignment = VerticalAlignmentStyle.Center };
            _style1.Font = new ExcelFont { Name = "Cambria", Size = 200, Color = Color.Black };
            //for (int i = 0; i < 35; i++)
            for (int i = 0; i < DateTime.DaysInMonth(ptmpdate.Year, ptmpdate.Month) + 3; i++) {
                if (!ws.Columns[3 + i].Cells[currRow - 1].Value.ToString().Contains("-"))
                    ws.Columns[3 + i].Cells[currRow - 1].Style = _style1;
            }
        }
        #endregion

        #region Page 2 Table 1
        public void InitPage2Table1CellFormat(ExcelWorksheet ws, int currRow, DateTime ptmpDate) {
            //Selected Date Column
            CellStyle _style = new CellStyle { VerticalAlignment = VerticalAlignmentStyle.Center };
            _style.FillPattern.SetSolid(Color.FromArgb(255, 255, 204));
            _style.Font = new ExcelFont { Name = "Cambria", Size = 200 };
            _style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Dotted);
            ws.Cells.GetSubrangeAbsolute(currRow - 1, 6 + pDate.Day, currRow - 1, 6 + pDate.Day).Style = _style;

            //Column A & B
            CellStyle _style1 = new CellStyle { VerticalAlignment = VerticalAlignmentStyle.Center };
            _style1.Font = new ExcelFont { Name = "微軟正黑體", Size = 200 };
            ws.Cells["A" + currRow].Style = _style1;
            ws.Cells["B" + currRow].Style = _style1;

            //Column C
            CellStyle _style2 = new CellStyle { VerticalAlignment = VerticalAlignmentStyle.Center, HorizontalAlignment = HorizontalAlignmentStyle.Right };
            _style2.FillPattern.SetSolid(Color.FromArgb(219, 229, 241));
            _style2.Font = new ExcelFont { Name = "微軟正黑體", Size = 200, Weight = ExcelFont.BoldWeight };
            _style2.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Dotted);
            ws.Cells["C" + currRow].Style = _style2;

            //Column D
            CellStyle _style3 = new CellStyle { VerticalAlignment = VerticalAlignmentStyle.Center };
            _style3.FillPattern.SetSolid(Color.FromArgb(184, 204, 228));
            _style3.Font = new ExcelFont { Name = "Cambria", Size = 200 };
            _style3.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Dotted);
            ws.Cells["D" + currRow].Style = _style3;

            //Column E
            CellStyle _style4 = new CellStyle { VerticalAlignment = VerticalAlignmentStyle.Center };
            _style4.FillPattern.SetSolid(Color.FromArgb(184, 204, 228));
            _style4.Font = new ExcelFont { Name = "Cambria", Size = 200 };
            _style4.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
            ws.Cells["E" + currRow].Style = _style4;

            //Other
            CellStyle _style5 = new CellStyle { VerticalAlignment = VerticalAlignmentStyle.Center };
            _style5.FillPattern.SetSolid(Color.FromArgb(220, 230, 241));
            _style5.Font = new ExcelFont { Name = "Cambria", Size = 200 };
            _style5.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Dotted);
            ws.Cells.GetSubrangeAbsolute(currRow - 1, 5, currRow - 1, 5 + pDate.Day).Style = _style5;
            //ws.Cells.GetSubrangeAbsolute(currRow - 1, 7 + pDate.Day, currRow - 1, 37).Style = _style5;
            if (7 + pDate.Day <= SubrangeLastColumn)
                ws.Cells.GetSubrangeAbsolute(currRow - 1, 7 + pDate.Day, currRow - 1, SubrangeLastColumn).Style = _style5;
            
            if (currRow.Equals(4)) {
                _style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Medium);
                _style2.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Medium);
                _style3.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Medium);
                _style5.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Medium);
            }

            ws.Cells["F" + currRow].Style.Font.Color = Color.FromArgb(128, 128, 128);
            ws.Cells["G" + currRow].Style.Font.Color = Color.FromArgb(128, 128, 128);
            ws.Cells["F" + currRow].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
            ws.Cells["G" + currRow].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
            ws.Columns[6 + pDate.Day].Cells[2].SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Medium);
            //for (int i = 0; i < 35; i++) {
            for (int i = 0; i < DateTime.DaysInMonth(ptmpDate.Year, ptmpDate.Month) + 1; i++) {
                ws.Columns[3 + i].Cells[currRow].Style.NumberFormat = ConstantString.STR_AMT_FORMAT_PART_NOPOINT;
            }

        }
        public void InitPage2Table1SubTotalFormat(ExcelWorksheet ws, int currRow, DateTime ptmpdate) {
            InitPage2Table1CellFormat(ws, currRow, ptmpdate);
            CellStyle _style = new CellStyle { VerticalAlignment = VerticalAlignmentStyle.Center, };
            _style.FillPattern.SetSolid(Color.FromArgb(255, 255, 204));
            _style.Font = new ExcelFont { Name = "Cambria", Size = 200, Weight = ExcelFont.BoldWeight };
            _style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
            _style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Double);
            _style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Dotted);
            CellStyle _style1 = new CellStyle { VerticalAlignment = VerticalAlignmentStyle.Center };
            _style1.Font = new ExcelFont { Name = "微軟正黑體", Size = 200, Weight = ExcelFont.BoldWeight };
            CellStyle _style2 = new CellStyle { VerticalAlignment = VerticalAlignmentStyle.Center };
            _style2.FillPattern.SetSolid(Color.FromArgb(219, 229, 241));
            _style2.Font = new ExcelFont { Name = "微軟正黑體", Size = 200, Weight = ExcelFont.BoldWeight };
            _style2.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
            _style2.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Double);
            _style2.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Dotted);

            CellStyle _style3 = new CellStyle { VerticalAlignment = VerticalAlignmentStyle.Center };
            _style3.FillPattern.SetSolid(Color.FromArgb(184, 204, 228));
            _style3.Font = new ExcelFont { Name = "Cambria", Size = 200, Weight = ExcelFont.BoldWeight };
            _style3.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
            _style3.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Double);
            _style3.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Dotted);

            CellStyle _style4 = new CellStyle { VerticalAlignment = VerticalAlignmentStyle.Center };
            _style4.FillPattern.SetSolid(Color.FromArgb(184, 204, 228));
            _style4.Font = new ExcelFont { Name = "Cambria", Size = 200, Weight = ExcelFont.BoldWeight };
            _style4.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
            _style4.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
            _style4.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Double);
            CellStyle _style5 = new CellStyle { VerticalAlignment = VerticalAlignmentStyle.Center };
            _style5.FillPattern.SetSolid(Color.FromArgb(220, 230, 241));
            _style5.Font = new ExcelFont { Name = "Cambria", Size = 200, Weight = ExcelFont.BoldWeight }; ;
            _style5.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
            _style5.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Double);
            _style5.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Dotted);

            ws.Cells["A" + currRow].Style = _style1;
            ws.Cells["B" + currRow].Style = _style1;
            ws.Cells["C" + currRow].Style = _style2;
            ws.Cells["C" + currRow].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
            ws.Cells["D" + currRow].Style = _style3;
            ws.Cells["E" + currRow].Style = _style4;
            ws.Cells.GetSubrangeAbsolute(currRow - 1, 5, currRow - 1, 5 + pDate.Day).Style = _style5;
            ws.Cells.GetSubrangeAbsolute(currRow - 1, 6 + pDate.Day, currRow - 1, 6 + pDate.Day).Style = _style;
            //ws.Cells.GetSubrangeAbsolute(currRow - 1, 7 + pDate.Day, currRow - 1, 37).Style = _style5;
            if(7 + pDate.Day <= SubrangeLastColumn)
            ws.Cells.GetSubrangeAbsolute(currRow - 1, 7 + pDate.Day, currRow - 1, SubrangeLastColumn).Style = _style5;
           

            ws.Cells["F" + currRow].Style.Font.Color = Color.FromArgb(128, 128, 128);
            ws.Cells["G" + currRow].Style.Font.Color = Color.FromArgb(128, 128, 128);
            ws.Cells["F" + currRow].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
            ws.Cells["G" + currRow].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
            for (int i = 0; i < 35; i++) {
                ws.Columns[3 + i].Cells[currRow].Style.NumberFormat = ConstantString.STR_AMT_FORMAT_PART_NOPOINT;
            }

            //for (int i = 0; i < 33; i++)
            //{
            //    if (GetDecimalValFromExcel(ws, currRow - 1, 5 + i) < 0)
            //    {
            //        //ws.Columns[5 + i].Cells[currRow - 1].Value = String.Format("({0})", Math.Abs(GetDecimalValFromExcel(ws, currRow - 1, 5 + i)).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT));
            //       
            //        ws.Columns[5 + i].Cells[currRow - 1].Style = _styleRed2;
            //    }
            //}
        }
        public void InitPage2Table1EOTFormat(ExcelWorksheet ws, int currRow) {
            CellStyle _style = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                Font = new ExcelFont {
                    Weight = ExcelFont.BoldWeight,
                    Size = 200,
                    Name = "微軟正黑體"
                }
            };
            _style.FillPattern.SetSolid(Color.FromArgb(204, 192, 218));
            _style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
            _style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Double);
            CellStyle _style1 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                Font = new ExcelFont {
                    Weight = ExcelFont.BoldWeight,
                    Size = 200,
                    Name = "Cambria"
                }
            };
            _style1.FillPattern.SetSolid(Color.FromArgb(204, 192, 218));
            _style1.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
            _style1.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Double);

            ws.Cells["C" + currRow].Style = _style;
            ws.Cells["D" + currRow].Style = _style1;
            //ws.Cells.GetSubrangeAbsolute(currRow - 1, 5, currRow - 1, 37).Style = _style1;
            //if (7 + pDate.Day <= SubrangeLastColumn)
                ws.Cells.GetSubrangeAbsolute(currRow - 1, 5, currRow - 1, SubrangeLastColumn).Style = _style1;
            
        }
        public decimal GetDecimalValFromExcel(ExcelWorksheet ws, int row, int col) {
            if (ws.Columns[col].Cells[row].Value == null || ws.Columns[col].Cells[row].Value.ToString() == "-") return 0;
            return Convert.ToDecimal(ws.Columns[col].Cells[row].Value.ToString());
        }
        #endregion

        #region Page 2 Table 2
        public void InitPage2Table2Header(ExcelWorksheet ws, int currRow, DateTime ptmpDate) {
            //Column C
            CellStyle _style = new CellStyle {
                Font = new ExcelFont {
                    Name = "微軟正黑體",
                    Size = 200,
                    Weight = ExcelFont.BoldWeight,
                    Color = Color.Black
                },
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Right
            };
            _style.FillPattern.SetSolid(Color.FromArgb(235, 241, 222));
            _style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Dotted);
            _style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Medium);
            ws.Cells["C" + currRow].Style = _style;

            //Column D
            CellStyle _style1 = new CellStyle {
                Font = new ExcelFont {
                    Name = "微軟正黑體",
                    Size = 200,
                    Weight = ExcelFont.BoldWeight,
                    Color = Color.Black
                },
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _style1.FillPattern.SetSolid(Color.FromArgb(216, 228, 188));
            _style1.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Dotted);
            _style1.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Medium);
            ws.Cells["D" + currRow].Style = _style1;

            //Column E
            CellStyle _style2 = new CellStyle {
                Font = new ExcelFont {
                    Name = "微軟正黑體",
                    Size = 200,
                    Weight = ExcelFont.BoldWeight,
                    Color = Color.Black
                },
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _style2.FillPattern.SetSolid(Color.FromArgb(216, 228, 188));
            _style2.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
            _style2.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Medium);
            ws.Cells["E" + currRow].Style = _style2;

            //Column F & G
            CellStyle _style3 = new CellStyle {
                Font = new ExcelFont {
                    Name = "Cambria",
                    Size = 200,
                    Color = Color.FromArgb(128, 128, 128)
                },
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _style3.FillPattern.SetSolid(Color.FromArgb(235, 241, 222));
            _style3.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
            _style3.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Medium);
            ws.Cells["F" + currRow].Style = _style3;
            ws.Cells["G" + currRow].Style = _style3;

            //Other
            CellStyle _style4 = new CellStyle {
                Font = new ExcelFont {
                    Name = "Cambria",
                    Size = 200,
                    Color = Color.Black
                },
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _style4.FillPattern.SetSolid(Color.FromArgb(235, 241, 222));
            _style4.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
            _style4.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Medium);
            for (int i = 0; i < DateTime.DaysInMonth(ptmpDate.Year, ptmpDate.Month); i++)
                ws.Columns[7 + i].Cells[currRow - 1].Style = _style4;
        }
        public void InitPage2Table2CellFormat(ExcelWorksheet ws, int currRow, DateTime ptmpDate) {
            //Column A & B
            CellStyle _style = new CellStyle {
                Font = new ExcelFont {
                    Size = 200,
                    Name = "微軟正黑體",
                    Color = Color.Black
                },
                VerticalAlignment = VerticalAlignmentStyle.Center
            };
            ws.Cells["A" + currRow].Style = _style;
            ws.Cells["B" + currRow].Style = _style;

            //Column C
            CellStyle _style1 = new CellStyle {
                Font = new ExcelFont {
                    Name = "微軟正黑體",
                    Size = 200,
                    Weight = ExcelFont.BoldWeight,
                    Color = Color.Black
                },
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Right
            };
            _style1.FillPattern.SetSolid(Color.FromArgb(235, 241, 222));
            _style1.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Dotted);
            ws.Cells["C" + currRow].Style = _style1;


            //Column D
            CellStyle _styleRed = new CellStyle {
                Font = new ExcelFont {
                    Name = "Cambria",
                    Size = 200,
                    Color = Color.Red,
                    //Weight = ExcelFont.BoldWeight
                    Weight = ExcelFont.NormalWeight
                },
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Right
            };
            _styleRed.FillPattern.SetSolid(Color.FromArgb(216, 228, 188));
            _styleRed.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Dotted);
            if (GetDecimalValFromExcel(ws, currRow - 1, 3) < 0) {
                //ws.Columns[3].Cells[currRow - 1].Value = String.Format("({0})", Math.Abs(GetDecimalValFromExcel(ws, currRow - 1, 3)).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT));
                //ws.Columns[3].Cells[currRow - 1].Value = String.Format("{0}", GetDecimalValFromExcel(ws, currRow - 1, 3).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT));
                ws.Columns[3].Cells[currRow - 1].Style = _styleRed;
            }

            //Column E
            CellStyle _styleRed1 = new CellStyle {
                Font = new ExcelFont {
                    Name = "Cambria",
                    Size = 200,
                    Color = Color.Red,
                    //Weight = ExcelFont.BoldWeight
                    Weight = ExcelFont.NormalWeight
                },
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Right
            };
            _styleRed1.FillPattern.SetSolid(Color.FromArgb(216, 228, 188));
            _styleRed1.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
            if (GetDecimalValFromExcel(ws, currRow - 1, 4) < 0) {
                //ws.Columns[4].Cells[currRow - 1].Value = String.Format("({0})", Math.Abs(GetDecimalValFromExcel(ws, currRow - 1, 4)).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT));
                ws.Columns[4].Cells[currRow - 1].Style = _styleRed1;
            }

            //Other
            CellStyle _styleRed2 = new CellStyle {
                Font = new ExcelFont {
                    Name = "Cambria",
                    Size = 200,
                    Color = Color.Red
                },
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Right
            };
            _styleRed2.FillPattern.SetSolid(Color.FromArgb(235, 241, 222));
            _styleRed2.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
            //for (int i = 0; i < 33; i++) {
            for (int i = 0; i < DateTime.DaysInMonth(ptmpDate.Year, ptmpDate.Month) + 3; i++) {
                if (GetDecimalValFromExcel(ws, currRow - 1, 5 + i) < 0) {
                    //ws.Columns[5 + i].Cells[currRow - 1].Value = String.Format("({0})", Math.Abs(GetDecimalValFromExcel(ws, currRow - 1, 5 + i)).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT));
                 
                    ws.Columns[5 + i].Cells[currRow - 1].Style = _styleRed2;
                }
            }

            //------check number > 0
            //Column D

            if (ws.Cells["D" + currRow].Value == null || !ws.Cells["D" + currRow].Value.ToString().Contains("-")) {
                CellStyle _style2 = new CellStyle {
                    Font = new ExcelFont {
                        Name = "Cambria",
                        Size = 200,
                        Weight = ExcelFont.NormalWeight,
                        Color = Color.Black
                    },
                    VerticalAlignment = VerticalAlignmentStyle.Center,
                    HorizontalAlignment = HorizontalAlignmentStyle.Right
                };
                _style2.FillPattern.SetSolid(Color.FromArgb(216, 228, 188));
                _style2.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Dotted);
                ws.Cells["D" + currRow].Style = _style2;
            }
            //Column E
            if (ws.Cells["E" + currRow].Value == null || !ws.Cells["E" + currRow].Value.ToString().Contains("-")) {
                CellStyle _style3 = new CellStyle {
                    Font = new ExcelFont {
                        Name = "Cambria",
                        Size = 200,
                        Weight = ExcelFont.NormalWeight,
                        Color = Color.Black
                    },
                    VerticalAlignment = VerticalAlignmentStyle.Center,
                    HorizontalAlignment = HorizontalAlignmentStyle.Right
                };
                _style3.FillPattern.SetSolid(Color.FromArgb(216, 228, 188));
                _style3.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                ws.Cells["E" + currRow].Style = _style3;
            }

            //Column F & G
            CellStyle _style4 = new CellStyle {
                Font = new ExcelFont {
                    Name = "Cambria",
                    Size = 200,
                    Color = Color.FromArgb(128, 128, 128)
                },
                VerticalAlignment = VerticalAlignmentStyle.Center
            };
            _style4.FillPattern.SetSolid(Color.FromArgb(235, 241, 222));
            _style4.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
            if (ws.Cells["F" + currRow].Value == null || !ws.Cells["F" + currRow].Value.ToString().Contains("-"))
                ws.Cells["F" + currRow].Style = _style4;
            if (ws.Cells["G" + currRow].Value == null || !ws.Cells["G" + currRow].Value.ToString().Contains("-"))
                ws.Cells["G" + currRow].Style = _style4;

            //Other
            CellStyle _style5 = new CellStyle {
                Font = new ExcelFont {
                    Name = "Cambria",
                    Size = 200,
                    Color = Color.Black
                },
                VerticalAlignment = VerticalAlignmentStyle.Center
            };
            _style5.FillPattern.SetSolid(Color.FromArgb(235, 241, 222));
            _style5.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
            for (int i = 0; i < DateTime.DaysInMonth(ptmpDate.Year, ptmpDate.Month); i++) {
                if (ws.Columns[7 + i].Cells[currRow - 1].Value == null || !ws.Columns[7 + i].Cells[currRow - 1].Value.ToString().Contains("-"))
                    ws.Columns[7 + i].Cells[currRow - 1].Style = _style5;
            }
        }
        public void InitPage2Table2SubTotal(ExcelWorksheet ws, int currRow, DateTime ptmpDate) {
            //Column C
            CellStyle _style = new CellStyle {
                Font = new ExcelFont {
                    Size = 200,
                    Name = "微軟正黑體",
                    Weight = ExcelFont.BoldWeight,
                    Color = Color.Black
                },
                HorizontalAlignment = HorizontalAlignmentStyle.Right,
                VerticalAlignment = VerticalAlignmentStyle.Center
            };
            _style.FillPattern.SetSolid(Color.FromArgb(235, 241, 222));
            _style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
            _style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Dotted);
            _style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Double);
            ws.Cells["C" + currRow].Style = _style;



            //Column D
            CellStyle _styleRed = new CellStyle {
                Font = new ExcelFont {
                    Name = "Cambria",
                    Size = 200,
                    Color = Color.Red,
                    Weight = ExcelFont.BoldWeight
                },
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _styleRed.FillPattern.SetSolid(Color.FromArgb(216, 228, 188));
            _styleRed.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
            _styleRed.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Dotted);
            _styleRed.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Double);
            if (GetDecimalValFromExcel(ws, currRow - 1, 3) < 0) {
               // ws.Columns[3].Cells[currRow - 1].Value = String.Format("({0})", Math.Abs(GetDecimalValFromExcel(ws, currRow - 1, 3)).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT));
                ws.Columns[3].Cells[currRow - 1].Style = _styleRed;
            }

            //Column E
            CellStyle _styleRed1 = new CellStyle {
                Font = new ExcelFont {
                    Name = "Cambria",
                    Size = 200,
                    Color = Color.Red,
                    Weight = ExcelFont.BoldWeight
                },
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Right
            };
            _styleRed1.FillPattern.SetSolid(Color.FromArgb(216, 228, 188));
            _styleRed1.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
            _styleRed1.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
            _styleRed1.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Double);
            if (GetDecimalValFromExcel(ws, currRow - 1, 4) < 0) {
                //ws.Columns[4].Cells[currRow - 1].Value = String.Format("({0})", Math.Abs(GetDecimalValFromExcel(ws, currRow - 1, 4)).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT));
                ws.Columns[4].Cells[currRow - 1].Style = _styleRed1;
            }

            //Other
            CellStyle _styleRed2 = new CellStyle {
                Font = new ExcelFont {
                    Name = "Cambria",
                    Size = 200,
                    Color = Color.Red,
                    Weight = ExcelFont.BoldWeight
                },
                VerticalAlignment = VerticalAlignmentStyle.Center
            };
            _styleRed2.FillPattern.SetSolid(Color.FromArgb(235, 241, 222));
            _styleRed2.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
            _styleRed2.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
            _styleRed2.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Double);
            //for (int i = 0; i < 33; i++) {
            for (int i = 0; i < DateTime.DaysInMonth(ptmpDate.Year, ptmpDate.Month)+1; i++) { 
                if (GetDecimalValFromExcel(ws, currRow - 1, 5 + i) < 0) {
                    //ws.Columns[5 + i].Cells[currRow - 1].Value = String.Format("({0})", Math.Abs(GetDecimalValFromExcel(ws, currRow - 1, 5 + i)).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT));
                    ws.Columns[5 + i].Cells[currRow - 1].Style = _styleRed2;
                }
            }


            if (ws.Cells["D" + currRow].Value == null || !ws.Cells["D" + currRow].Value.ToString().Contains("-")) {
                //Column D 
                CellStyle _style1 = new CellStyle {
                    Font = new ExcelFont {
                        Size = 200,
                        Color = Color.Black,
                        Weight = ExcelFont.BoldWeight,
                        //Weight = ExcelFont.NormalWeight,
                        Name = "Cambria"
                    },
                    VerticalAlignment = VerticalAlignmentStyle.Center
                };
                _style1.FillPattern.SetSolid(Color.FromArgb(216, 228, 188));
                _style1.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                _style1.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Dotted);
                _style1.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Double);
                ws.Cells["D" + currRow].Style = _style1;
            }


            if (ws.Cells["E" + currRow].Value == null || !ws.Cells["E" + currRow].Value.ToString().Contains("-")) {
                //Column E
                CellStyle _style2 = new CellStyle {
                    Font = new ExcelFont {
                        Size = 200,
                        Color = Color.Black,
                        Weight = ExcelFont.BoldWeight,
                        //Weight = ExcelFont.NormalWeight,
                        Name = "Cambria"
                    },
                    VerticalAlignment = VerticalAlignmentStyle.Center
                };
                _style2.FillPattern.SetSolid(Color.FromArgb(216, 228, 188));
                _style2.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                _style2.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                _style2.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Double);
                ws.Cells["E" + currRow].Style = _style2;
            }
            //Column F & G
            CellStyle _style3 = new CellStyle {
                Font = new ExcelFont {
                    Size = 200,
                    Color = Color.FromArgb(128, 128, 128),
                    Weight = ExcelFont.BoldWeight,
                    //Weight = ExcelFont.NormalWeight,
                    Name = "Cambria"
                },
                VerticalAlignment = VerticalAlignmentStyle.Center
            };
            _style3.FillPattern.SetSolid(Color.FromArgb(235, 241, 222));
            _style3.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
            _style3.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
            _style3.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Double);
            if (ws.Cells["F" + currRow].Value == null || !ws.Cells["F" + currRow].Value.ToString().Contains("-"))
                ws.Cells["F" + currRow].Style = _style3;
            if (ws.Cells["G" + currRow].Value == null || !ws.Cells["G" + currRow].Value.ToString().Contains("-"))
                ws.Cells["G" + currRow].Style = _style3;

            //Other
            CellStyle _style4 = new CellStyle {
                Font = new ExcelFont {
                    Name = "Cambria",
                    Size = 200,
                    Color = Color.Black,
                    Weight = ExcelFont.BoldWeight
                    //Weight = ExcelFont.NormalWeight
                },
                VerticalAlignment = VerticalAlignmentStyle.Center
            };
            _style4.FillPattern.SetSolid(Color.FromArgb(235, 241, 222));
            _style4.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
            _style4.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
            _style4.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Double);
            for (int i = 0; i < DateTime.DaysInMonth(ptmpDate.Year, ptmpDate.Month); i++)
                if (ws.Columns[7 + i].Cells[currRow - 1].Value == null || !ws.Columns[7 + i].Cells[currRow - 1].Value.ToString().Contains("-"))
                    ws.Columns[7 + i].Cells[currRow - 1].Style = _style4;
        }

        #endregion

        protected void LoadDateColumnName(int pRowIndex, DateTime ptmpDate, ExcelWorksheet _pws)
        {
            int DayCount = DateTime.DaysInMonth(ptmpDate.Year, ptmpDate.Month);

            for (int i = 0; i < DayCount; i++)
            {
                ptmpDate = ptmpDate.AddDays(1);
                if (ptmpDate < (pDate.AddDays(1 - pDate.Day).AddMonths(1)))
                    _pws.Columns[8 + i].Cells[pRowIndex].Value = ptmpDate.ToString(ConstantString.STR_DATE);
            }
        }

        protected bool hasDailyAmount(DateTime pDate, int? pCompNo, List<GetRptAccountingSummaryDailyAmtResult>  pLstDaily)
        {
            return pLstDaily.Where(p => p.wDate == pDate && p.wCompNo == pCompNo).Count() > 0 ? true : false;
        }

        //protected Color getColor(string pValue)
        //{
        //    decimal number;
        //    if (decimal.TryParse(pValue, out number))
        //    {
        //        if (number < 0) return Color.Red;
        //    }

        //    return Color.Black;
        //}
    }
}
