using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.StaticSysContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 太陽城Poker銀頭報表
    ///  ExRptRptPokerCounterBal
    /// </summary>
    public class ExRptRptPokerCounterBal : BaseExcelReport, IExcelReport {

        public ExRptRptPokerCounterBal(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            try {
                DateTime? pShiftDate = null;


                DataContext.SUNERP.ReportContext.GetRptPokerCounterBalResult PokerCounterBalResult = new DataContext.SUNERP.ReportContext.GetRptPokerCounterBalResult();
                List<DataContext.SUNERP.ReportContext.GetRptPokerAgentRollInfoResult> PokerAgentRollInfoLst = new List<DataContext.SUNERP.ReportContext.GetRptPokerAgentRollInfoResult>();
                pLocation = __valCollect["pLocation"] ?? "";
                string pLocationName = __valCollect["pLocationName"] ?? "";
                if (__valCollect["pShiftDate"] is string) pShiftDate = Utils.StringToDateTime(__valCollect["pShiftDate"].ToString());
                if (__valCollect["pSelectShift"] is string) pShift = __valCollect["pSelectShift"].ToString();
                if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);
                if (__valCollect["pCageCodeIn"] is string) pCageCodeIn = __valCollect["pCageCodeIn"].ToString();

                ReportInfo _info = new ReportInfo();
                GetCompanyResult companyResult = _info.GetCompany(pCompNo);


                PokerCounterBalResult = _info.GetRptPokerCounterBal("GET", pCompNo, pCageCodeIn, pShiftDate, pShift);
                PokerAgentRollInfoLst = _info.GetRptPokerAgentRollInfo(pCompNo, pCageCodeIn, pShiftDate, pShift);


                decimal? __rNNChip_BF = PokerCounterBalResult.rNNChip_BF;  //上更余碼  /10000
                decimal? __rNNChipMth_BF = PokerCounterBalResult.rNNChipMth_BF;  //上月余碼
                decimal? __rNNChip_Buy = PokerCounterBalResult.rNNChip_Buy;  //本更買碼
                decimal? __rNNChip_Cur = PokerCounterBalResult.rNNChip_Cur; //本更余碼
                decimal? __rRollingBalAmt = PokerCounterBalResult.rRollingBalAmt; //出碼對比
                decimal? __rMthBuyChipTot = PokerCounterBalResult.rMthBuyChipTot;//本月買碼數
                decimal? __rMthRollingTot = PokerCounterBalResult.rMthRollingTot;//本月出碼數
                decimal? __rRollingDaily = PokerCounterBalResult.rRollingDaily;//本日出碼數 
                decimal? __rRollingShift = PokerCounterBalResult.rRollingShift;//本更出碼數



                string _templatePath = __currDirectory + "ExcelTemplate\\RptPokerCounterBarInfo.xlsx";
                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _tempWS = __excel.Worksheets[0];
                int _startRow = 1;


                ExcelWorksheet _ws = __excel.Worksheets.AddCopy("太陽城Poker銀頭報表", _tempWS);
                __excel.Worksheets[0].Delete();


                _startRow++;



                _ws.Cells["A" + _startRow].Value = Lang.txtCompany + ": " + companyResult.wCName;
                _ws.Cells["E" + _startRow].Value = companyResult.wCName;

                _startRow++;

                _ws.Cells["A" + _startRow].Value = Lang.txtPokerShift + ": " + pShift;
                _ws.Cells["E" + _startRow].Value = __localDateTimeNow.ToString("yyyy-MM-dd hh:mm");
                _startRow++;
                _ws.Cells["A" + _startRow].Value = Lang.txtDateTitle + ": " + ((DateTime)pShiftDate).ToString("yyyy-MM-dd");
                _startRow++;
                _startRow++;
                _startRow++;
                _startRow++;
                _ws.Cells["B" + _startRow].Value = ((__rNNChip_BF) ?? 0).ToString(ConstantString.STR_AMT_FORMAT_FOUR);
                _ws.Cells["D" + _startRow].Value = ((__rMthBuyChipTot) ?? 0).ToString(ConstantString.STR_AMT_FORMAT_FOUR);
                _startRow++;
                _ws.Cells["B" + _startRow].Value = ((__rNNChipMth_BF) ?? 0).ToString(ConstantString.STR_AMT_FORMAT_FOUR);
                _ws.Cells["D" + _startRow].Value = ((__rMthRollingTot) ?? 0).ToString(ConstantString.STR_AMT_FORMAT_FOUR);
                _startRow++;
                _ws.Cells["B" + _startRow].Value = ((__rNNChip_Buy) ?? 0).ToString(ConstantString.STR_AMT_FORMAT_FOUR);
                _ws.Cells["D" + _startRow].Value = ((__rRollingDaily) ?? 0).ToString(ConstantString.STR_AMT_FORMAT_FOUR);
                _startRow++;
                _ws.Cells["B" + _startRow].Value = ((__rNNChip_Cur) ?? 0).ToString(ConstantString.STR_AMT_FORMAT_FOUR);
                _ws.Cells["D" + _startRow].Value = ((__rRollingShift) ?? 0).ToString(ConstantString.STR_AMT_FORMAT_FOUR);
                _startRow++;
                _ws.Cells["B" + _startRow].Value = ((__rRollingBalAmt) ?? 0).ToString(ConstantString.STR_AMT_FORMAT_FOUR);



                _startRow++;
                _startRow++;
                _startRow++;
                _startRow++;

                if (PokerAgentRollInfoLst.Count > 0) {

                    foreach (DataContext.SUNERP.ReportContext.GetRptPokerAgentRollInfoResult item in PokerAgentRollInfoLst) {
                        _ws.Cells["A" + _startRow].Value = item.rAgentCode_Display;
                        _ws.Cells["B" + _startRow].Value = item.rAgentCode_Display;
                        _ws.Cells["C" + _startRow].Value = ((DateTime)(item.LastRollTime)).ToString("yyyy-MM-dd hh:mm:ss");
                        _ws.Cells["D" + _startRow].Value = item.CName;
                        _ws.Cells["E" + _startRow].Value = ((item.SumRollTot / 10000 ?? 0)).ToString(ConstantString.STR_AMT_FORMAT_FOUR);
                        _startRow++;
                    }
                } else {
                    _ws.Cells["A" + _startRow.ToString()].Value = Lang.txtMsgNoRecord;
                }

                _startRow++;
                _startRow++;

                return ExportExcelStream(__excel);

                //  * end wcf*/
            } catch (Exception ex) {
                // Response.Write(ex.Message);
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }

    }
}
