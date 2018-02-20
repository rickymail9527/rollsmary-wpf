using GemBox.Spreadsheet;
using RollsMary.Data.DataContext;
using RollsMary.Data.Infos.Accounting;
using RollsMary.Data.RequestModels.Accounting;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Drawing;
using System.Linq;

namespace RollsMary.Data.Infos.Report {
    public class ExRptSupCompAllotmentCentral : BaseExcelReport, IExcelReport {
        public ExRptSupCompAllotmentCentral(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {

            string pLocationGrp = "";
            string pGroup = "";
            string pYearMth = "";

            if (__valCollect["pLocationGrp"] is string) pLocationGrp = __valCollect["pLocationGrp"].ToString();
            if (__valCollect["pGroup"] is string) pGroup = __valCollect["pGroup"].ToString();
            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();

            string _templatePath = __currDirectory + "ExcelTemplate\\RptAccountingSupCompAllotmentCentral.xlsx";

            try {

                ReportInfo _info = new ReportInfo();
                AccountingInfo _accountInfo = new AccountingInfo();

                List<GetAccountingIncomeResult> Lst = new List<GetAccountingIncomeResult>();

                var pMsg = "OK";
                Lst = _accountInfo.GetAccountingIncome(new GetAccountingIncomeRt { pLocationGrp = pLocationGrp, pGroup = pGroup, pYearMth = pYearMth, pStatus = 'A' }, ref pMsg);


                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];

                if (Lst != null && !Lst.Count.Equals(0)) {

                    //Set report info 
                    _ws.Cells["A1"].Value = Lang.typeSUPCOMPALLOTMENTCENT_Report;
                    _ws.Cells["B2"].Value = pYearMth;
                    _ws.Cells["B3"].Value = _info.GetRptFnLocationGrpCName(pLocationGrp);
                    _ws.Cells["J2"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                    _ws.Cells["J3"].Value = __compMainName;

                    _ws.Cells["E4"].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.FromArgb(0, 0, 0), LineStyle.Thin);
                    _ws.Cells["E4"].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.FromArgb(0, 0, 0), LineStyle.Thick);
                    _ws.Cells["F4"].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(77, 77, 77), Color.FromArgb(77, 77, 77));
                    _ws.Cells["G4"].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.Gray, Color.Gray);
                    _ws.Cells["A2"].Style.Font.Weight = ExcelFont.BoldWeight;

                  
                    var _tipsWaterFreqStartNCurrentRow = 7;
                    var _tipsWaterFreqStartNCurrentCol = 1;

                    List<GetAccountingIncomeResult> _tipsWaterFreqLst = Lst.Where(x => x.wAccountingIncomeItemType == "TIPS_WATER_FREQ").OrderBy(x => x.wSortSeq).ToList();

                    //賬房 有支援次數
                    var _totalSupFreq = _tipsWaterFreqLst.Sum(x => x.wAmt);


                    //賬房 無支援次數
                    decimal _totalNoneSupFreq = 0;
                    if (Lst.Any(x => x.wAccountingIncomeItemType == "TIPS_WATER")) {
                        _totalNoneSupFreq = Lst.Where(x => x.wAccountingIncomeItemType == "TIPS_WATER").Select(x => x.wAmt).FirstOrDefault();
                    }



                    // set _tipsWaterFreq to 賬房(有支援次數)
                    _ws.Cells[5, 1].Value = _totalSupFreq;
                    _ws.Cells[5, 2].Value = _totalNoneSupFreq;
                    _ws.Cells[5, 3].Value = _totalSupFreq + _totalNoneSupFreq;

                    // loop _tipsWaterFreq to 支援場館(水錢)
                    foreach (GetAccountingIncomeResult _tipsWaterFreq in _tipsWaterFreqLst) {
                        _ws.Cells[_tipsWaterFreqStartNCurrentRow, _tipsWaterFreqStartNCurrentCol].Value = _tipsWaterFreq.wCompName;
                        _ws.Cells[_tipsWaterFreqStartNCurrentRow + 1, _tipsWaterFreqStartNCurrentCol].Value = _tipsWaterFreq.wAmt;
                        _tipsWaterFreqStartNCurrentCol++;
                    }

                    // sum _tipsWaterFreq
                    _ws.Cells[_tipsWaterFreqStartNCurrentRow, _tipsWaterFreqStartNCurrentCol].Value = "支援總次數";
                    _ws.Cells[_tipsWaterFreqStartNCurrentRow + 1, _tipsWaterFreqStartNCurrentCol].Value = _totalSupFreq;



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

