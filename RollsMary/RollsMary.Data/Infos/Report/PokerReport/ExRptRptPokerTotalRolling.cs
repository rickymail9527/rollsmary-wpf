using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Data.DataContext.StaticSysContext;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Drawing;
using System.Linq;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 74.什支表
    ///  Export74RptProfitAndLossReport
    /// </summary>
    public class ExRptRptPokerTotalRolling : BaseExcelReport, IExcelReport {

        public ExRptRptPokerTotalRolling(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            try {

                Color _WinLossAmtColor = Color.FromArgb(255, 0, 0);
                Color _backgroundColor = Color.FromArgb(255, 255, 255);
                Color _borderColor = Color.FromArgb(91, 155, 213);
                List<GetRptPokerAgentTotalRollingResult> PokerAgentTotalRollingLst = new List<GetRptPokerAgentTotalRollingResult>();
                pLocation = __valCollect["pLocation"] ?? "";
                string pLocationName = __valCollect["pLocationName"] ?? "";
                pShowSubLevel = __valCollect["pShowSubLevel"];
                pYearMth = __valCollect["pYearMth"].ToString();
                if (__valCollect["pCurrCode"] is string) pCurrCode = __valCollect["pCurrCode"].ToString();
                if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);
                if (__valCollect["pCageCodeIn"] is string) pCageCodeIn = __valCollect["pCageCodeIn"].ToString();
                if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();

                ReportInfo _info = new ReportInfo();
                GetCompanyResult companyResult = _info.GetCompany(pCompNo);


                PokerAgentTotalRollingLst = _info.GetRptPokerAgentTotalRolling(pAgentCodeIn, pShowSubLevel, pLocation, pYearMth, pCompNo, pCageCodeIn, pCurrCode);

                decimal __CashRollingtal = 0;
                decimal __PokerMarkertal = 0;
                decimal __TotalAmt = 0;
                decimal __CommAmttal = 0;
                decimal __RealChipAmttal = 0;

                string _templatePath = __currDirectory + "ExcelTemplate\\RptPokerTotalRolling.xlsx";
                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _tempWS = __excel.Worksheets[0];
                int _startRow = 2;


                ExcelWorksheet _ws = __excel.Worksheets.AddCopy("Poker 出碼總數表", _tempWS);
                __excel.Worksheets[0].Delete();

                _ws.Cells["E" + _startRow].Value = companyResult.wCName;
                _startRow++;
                _ws.Cells["E" + _startRow].Value = __localDateTimeNow.ToString("yyyy-MM-dd hh:mm");
                _startRow++;
                _startRow++;
                _ws.Cells["A" + _startRow].Value = Lang.txtArea + ": " + pLocationName;
                _ws.Cells["B" + _startRow].Value = Lang.txtCurrency + ": " + pCurrCode;
                _ws.Cells["C" + _startRow].Value = Lang.typeChipAction_NNCHIP + ": " + Lang.type_CounterChipCode_POKER;
                _startRow++;
                _ws.Cells["A" + _startRow].Value = Lang.global_txtLevel + ": " + (pShowSubLevel == "Y" ? Lang.txtGLAcc : Lang.global_txtStanda);
                _ws.Cells["B" + _startRow].Value = Lang.global_txtYearMth + ": " + pYearMth;
                _startRow++;



                if (String.IsNullOrEmpty(pAgentCodeIn)) {
                    _ws.Cells["A" + _startRow].Value = Lang.mAgent + ": " + Lang.txtAll;
                } else {
                    GetRptAgentResult Agentinfo = _info.GetAgentByCodeIn(pAgentCodeIn).FirstOrDefault();
                    _ws.Cells["A" + _startRow].Value = Lang.mAgent + ": " + Agentinfo.wAgentCode_Display;
                }
                _startRow++;
                _startRow++;

                _ws.Cells["A" + _startRow].Value = Lang.txtCompany + ": " + companyResult.wCName;

                _startRow++;
                _startRow++;
                _startRow++;


                if (PokerAgentTotalRollingLst.Count > 0) {

                    List<string> CageLst = PokerAgentTotalRollingLst.Select(a => a.CageCName).Distinct().ToList();
                    foreach (string cagename in CageLst) {

                        _ws.Cells["A" + _startRow].Value = cagename;

                        List<GetRptPokerAgentTotalRollingResult> PokerAgentTotalRollingLstByCage = PokerAgentTotalRollingLst.Where(a => a.CageCName == cagename).ToList();

                        foreach (GetRptPokerAgentTotalRollingResult item in PokerAgentTotalRollingLstByCage) {
                            _ws.Cells["B" + _startRow].Value = item.AgentCode_Display;
                            _ws.Cells["C" + _startRow].Value = item.AgentCName;



                            _ws.Cells["D" + _startRow].Value = (((item.CashRolling ?? 0) / 10000)).ToString(ConstantString.STR_AMT_FORMAT);
                            __CashRollingtal = __CashRollingtal + item.CashRolling ?? 0;

                            _ws.Cells["E" + _startRow].Value = (((item.PokerMarker ?? 0) / 10000)).ToString(ConstantString.STR_AMT_FORMAT);
                            __PokerMarkertal = __PokerMarkertal + item.PokerMarker ?? 0;

                            _ws.Cells["F" + _startRow].Value = (((item.CashRolling ?? 0) / 10000) + ((item.PokerMarker ?? 0) / 10000)).ToString(ConstantString.STR_AMT_FORMAT);
                            __TotalAmt = __CashRollingtal + __PokerMarkertal;

                            _ws.Cells["G" + _startRow].Value = ((item.CommAmt ?? 0) / 10000).ToString(ConstantString.STR_AMT_FORMAT);
                            __CommAmttal = (__CommAmttal + item.CommAmt) ?? 0;

                            _ws.Cells["H" + _startRow].Value = (((item.CashRolling ?? 0) / 10000) + ((item.PokerMarker ?? 0) / 10000) - ((item.CommAmt ?? 0) / 10000)).ToString(ConstantString.STR_AMT_FORMAT);
                            __RealChipAmttal = __RealChipAmttal + ((item.CashRolling ?? 0) / 10000) + ((item.PokerMarker ?? 0) / 10000) - ((item.CommAmt ?? 0) / 10000);
                            _startRow++;
                        }
                        //_startRow++;
                        _ws.Cells["C" + _startRow].Value = companyResult.wCName + Lang.wTotal + ":";
                        _ws.Cells["D" + _startRow].Value = (__CashRollingtal / 10000).ToString(ConstantString.STR_AMT_FORMAT);
                        _ws.Cells["E" + _startRow].Value = (__PokerMarkertal / 10000).ToString(ConstantString.STR_AMT_FORMAT);
                        _ws.Cells["F" + _startRow].Value = (__TotalAmt / 10000).ToString(ConstantString.STR_AMT_FORMAT);
                        _ws.Cells["G" + _startRow].Value = (__CommAmttal / 10000).ToString(ConstantString.STR_AMT_FORMAT);
                        _ws.Cells["H" + _startRow].Value = (__RealChipAmttal / 10000).ToString(ConstantString.STR_AMT_FORMAT);
                    }




                } else {
                    _ws.Cells["A" + _startRow.ToString()].Value = Lang.txtMsgNoRecord;
                }

                //_startRow++;
                //_startRow++;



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
