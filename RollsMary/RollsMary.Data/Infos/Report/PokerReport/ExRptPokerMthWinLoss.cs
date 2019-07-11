using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Data.DataContext.StaticSysContext;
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
    /// 74.什支表
    ///  Export74RptProfitAndLossReport
    /// </summary>
    public class ExRptPokerMthWinLoss : BaseExcelReport, IExcelReport {

        public ExRptPokerMthWinLoss(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            try {

                Color _WinLossAmtColor = Color.FromArgb(255, 0, 0);
                Color _backgroundColor = Color.FromArgb(255, 255, 255);
                Color _borderColor = Color.FromArgb(91, 155, 213);
                List<GetRptPokerMthWinLossResult> PokerMthWinLossLst;
                pLocation = __valCollect["pLocation"] ?? "";
                string pLocationName = __valCollect["pLocationName"] ?? "";
                pShowSubLevel = __valCollect["pShowSubLevel"];
                pYearMth = __valCollect["pYearMth"].ToString();
                if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
                if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
                if (__valCollect["pCurrCode"] is string) pCurrCode = __valCollect["pCurrCode"].ToString();
                if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);
                if (__valCollect["pCageCodeIn"] is string) pCageCodeIn = __valCollect["pCageCodeIn"].ToString();
                if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();



                ReportInfo _info = new ReportInfo();
                GetCompanyResult companyResult = _info.GetCompany(pCompNo);


                PokerMthWinLossLst = _info.GetRptPokerMthWinLoss(pAgentCodeIn, pShowSubLevel, pLocation, pYearMth, pCompNo, pCageCodeIn, pCurrCode);

                decimal WinTotal = 0;
                decimal LossTotal = 0;
                decimal WinLossAmtTotal = 0;

                string _templatePath = __currDirectory + "ExcelTemplate\\RptPokerMthWinLoss.xlsx";
                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _tempWS = __excel.Worksheets[0];
                int _startRow = 2;


                ExcelWorksheet _ws = __excel.Worksheets.AddCopy("Poker 上下數月結總表", _tempWS);
                __excel.Worksheets[0].Delete();

                _ws.Cells["E" + _startRow].Value = __compMainName;
                _startRow++;



                _ws.Cells["A" + _startRow].Value = Lang.txtArea + ": " + pLocationName;
                _ws.Cells["B" + _startRow].Value = Lang.txtCurrency + ": " + pCurrCode;
                _ws.Cells["C" + _startRow].Value = Lang.typeChipAction_NNCHIP + ": " + Lang.type_CounterChipCode_POKER;

                _ws.Cells["E" + _startRow].Value = __localDateTimeNow;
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

                _ws.Cells["A" + _startRow].Value = Lang.txtCompany + ": " + companyResult.wCName;

                _startRow++;
                _startRow++;



                if (PokerMthWinLossLst.Count > 0) {

                    List<string> CageLst = PokerMthWinLossLst.Select(a => a.CageCName).Distinct().ToList();
                    foreach (string cagename in CageLst) {

                        _ws.Cells["A" + _startRow].Value = cagename;

                        List<GetRptPokerMthWinLossResult> CagePokerMthWinLossLst = PokerMthWinLossLst.Where(a => a.CageCName == cagename).ToList();

                        foreach (GetRptPokerMthWinLossResult GetRptPokerMthWinLossitem in CagePokerMthWinLossLst) {
                            _ws.Cells["B" + _startRow].Value = GetRptPokerMthWinLossitem.AgentCode_Display;
                            _ws.Cells["C" + _startRow].Value = GetRptPokerMthWinLossitem.AgentCName;


                            if (GetRptPokerMthWinLossitem.WinLossAmt > 0) {
                                _ws.Cells["D" + _startRow].Value = ((GetRptPokerMthWinLossitem.WinLossAmt / 10000) ?? 0).ToString(ConstantString.STR_AMT_FORMAT);
                                WinTotal = WinTotal + GetRptPokerMthWinLossitem.WinLossAmt ?? 0;
                            } else {
                                _ws.Cells["D" + _startRow].Value = 0;
                            }
                            if (GetRptPokerMthWinLossitem.WinLossAmt < 0) {
                                _ws.Cells["E" + _startRow].Value = ((GetRptPokerMthWinLossitem.WinLossAmt / 10000) ?? 0).ToString(ConstantString.STR_AMT_FORMAT);
                                LossTotal = LossTotal + GetRptPokerMthWinLossitem.WinLossAmt ?? 0;
                            } else {
                                _ws.Cells["E" + _startRow].Value = 0;
                            }
                            _ws.Cells["F" + _startRow].Value = ((GetRptPokerMthWinLossitem.WinLossAmt / 10000) ?? 0).ToString(ConstantString.STR_AMT_FORMAT);
                            WinLossAmtTotal = WinLossAmtTotal + GetRptPokerMthWinLossitem.WinLossAmt ?? 0;
                            _startRow++;
                        }
                        _startRow++;

                    }




                } else {
                    _ws.Cells["A" + _startRow.ToString()].Value = Lang.txtMsgNoRecord;
                }

                _startRow++;
                _startRow++;

                _ws.Cells["C" + _startRow].Value = companyResult.wCName + Lang.wTotal + ":";
                _ws.Cells["D" + _startRow].Value = (WinTotal / 10000).ToString(ConstantString.STR_AMT_FORMAT);
                _ws.Cells["E" + _startRow].Value = (LossTotal / 10000).ToString(ConstantString.STR_AMT_FORMAT);
                _ws.Cells["F" + _startRow].Value = (WinLossAmtTotal / 10000).ToString(ConstantString.STR_AMT_FORMAT);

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