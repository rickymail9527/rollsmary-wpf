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
    /// 簽碼戶口及上線佣金報表
    /// </summary>
    public class ExRptPokerAgentAndUpLvlAgentCommAmt : BaseExcelReport, IExcelReport {

        public ExRptPokerAgentAndUpLvlAgentCommAmt(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            try {
                List<GetRptPokerSettleCommResult> GetRptPokerSettleCommLst = new List<GetRptPokerSettleCommResult>();
                if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
                if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
                pShowSubLevel = __valCollect["pShowSubLevel"];
                pYearMth = __valCollect["pYearMth"].ToString();
                //pYearMth = "201410";
                if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();


                ReportInfo _info = new ReportInfo();
                GetCompanyResult companyResult = _info.GetCompany(pCompNo);


                GetRptPokerSettleCommLst = _info.GetRptPokerSettleComm(pYearMth, pAgentCodeIn, pShowSubLevel, pFDate, pTDate);


                decimal __UpLvlCommAmttal = 0;
                decimal __AgentCommAmttal = 0;
                decimal __UpLvlIOUCommAmttal = 0;
                decimal __UpLvlIOUCommRatetal = 0;
                decimal __UpLvlCashCommAmttal = 0;
                decimal __UpLvCashCommRatetal = 0;
                decimal __UpLvlIOUCommAmttalAll = 0;
                decimal __UpLvlCashCommAmttalAll = 0;
                decimal __UpLvlCommAmttalAll = 0;
                decimal __AgentCommAmttalAll = 0;
                decimal __CompCommAmttalAll = 0;
                string __RecStatus = string.Empty;

                CellStyle _styleA = new CellStyle {
                    Font = new ExcelFont {
                        Weight = ExcelFont.BoldWeight
                    },
                    VerticalAlignment = VerticalAlignmentStyle.Center,
                };
                _styleA.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));

                CellStyle _styleB = new CellStyle {
                    Font = new ExcelFont {
                        Weight = ExcelFont.BoldWeight
                    },
                    VerticalAlignment = VerticalAlignmentStyle.Center,
                };
                _styleB.FillPattern.SetSolid(Color.FromArgb(244, 204, 204));

                Color _ColorBlue = Color.FromArgb(0, 0, 255);
                Color _ColorRed = Color.FromArgb(255, 0, 0);
                Color _ColorGreen = Color.FromArgb(0, 255, 0);



                string _templatePath = __currDirectory + "ExcelTemplate\\RptPokerAgentAndUpLvlAgentCommAmt.xlsx";
                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _tempWS = __excel.Worksheets[0];
                int _startRow = 2;


                ExcelWorksheet _ws = __excel.Worksheets.AddCopy("簽碼戶口及上線佣金報表", _tempWS);
                __excel.Worksheets[0].Delete();

                _ws.Cells["K" + _startRow].Value = "";
                _startRow++;
                _ws.Cells["K" + _startRow].Value = __localDateTimeNow.ToString("yyyy-MM-dd hh:mm");
                _startRow++;
                //_ws.Cells["A" + _startRow].Value = Lang.global_txtLevel + ": " + (pShowSubLevel == "Y" ? Lang.txtGLAcc : Lang.global_txtStanda);

                //if (String.IsNullOrEmpty(pAgentCodeIn)) {
                //    _ws.Cells["B" + _startRow].Value = Lang.txtAll;
                //} else {
                //    GetRptAgentResult Agentinfo = _info.GetAgentByCodeIn(pAgentCodeIn).FirstOrDefault();
                //    _ws.Cells["B" + _startRow].Value = Agentinfo.wAgentCode_Display;
                //}
                _startRow++;
                // _ws.Cells["A" + _startRow].Value = Lang.txtDateTitle + ": " + Lang.txtFr + ((pFDate == null) ? Lang.txtPreliminary : pFDate.Value.ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY)) + " " + Lang.txtTo + " " + ((pTDate == null) ? "" : pTDate.Value.ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY));
                _ws.Cells["B" + _startRow].Value = Lang.txtDateTitle + ": ";
                _ws.Cells["C" + _startRow].Value = Lang.global_txtYearMth + ": " + pYearMth;
                _startRow++;//line 6

                _startRow++;



                if (GetRptPokerSettleCommLst.Count > 0) {

                    if (GetRptPokerSettleCommLst.Where(q => q.UpLvlAgentLevel == 0).Count() > 0) {
                        __CompCommAmttalAll = ((GetRptPokerSettleCommLst.Where(q => q.UpLvlAgentLevel == 0).Select(x => x.TotalCashCommAmt).Sum())
                                              + (GetRptPokerSettleCommLst.Where(q => q.UpLvlAgentLevel == 0).Select(x => x.TotalIOUCommAmt).Sum())) / 10000 ?? 0;
                    }


                    List<GetRptPokerSettleCommResult> AgentLst = GetRptPokerSettleCommLst.GroupBy(q => new { q.AgentCodeIn, q.PokerDate }).Select(g => g.First()).ToList();
                    // List<string> AgentLst = GetRptPokerSettleCommLst.Select(a => a.AgentCodeIn).Distinct().ToList();

                    foreach (GetRptPokerSettleCommResult AgentItem in AgentLst) {

                        _ws.Cells["A" + _startRow].Value = _ws.Cells["A" + 7].Value;
                        _ws.Cells["A" + _startRow].Style = _ws.Cells["A" + 7].Style;
                        _ws.Cells["B" + _startRow].Value = _ws.Cells["B" + 7].Value;
                        _ws.Cells["B" + _startRow].Style = _ws.Cells["B" + 7].Style;
                        _ws.Cells["C" + _startRow].Value = _ws.Cells["C" + 7].Value;
                        _ws.Cells["C" + _startRow].Style = _ws.Cells["C" + 7].Style;
                        _ws.Cells["D" + _startRow].Value = _ws.Cells["D" + 7].Value;
                        _ws.Cells["D" + _startRow].Style = _ws.Cells["D" + 7].Style;
                        _ws.Cells["E" + _startRow].Value = _ws.Cells["E" + 7].Value;
                        _ws.Cells["E" + _startRow].Style = _ws.Cells["E" + 7].Style;
                        _ws.Cells["F" + _startRow].Value = _ws.Cells["F" + 7].Value;
                        _ws.Cells["F" + _startRow].Style = _ws.Cells["F" + 7].Style;
                        _ws.Cells["G" + _startRow].Value = _ws.Cells["G" + 7].Value;
                        _ws.Cells["G" + _startRow].Style = _ws.Cells["G" + 7].Style;
                        _ws.Cells["H" + _startRow].Value = _ws.Cells["H" + 7].Value;
                        _ws.Cells["H" + _startRow].Style = _ws.Cells["H" + 7].Style;
                        _ws.Cells["I" + _startRow].Value = _ws.Cells["I" + 7].Value;
                        _ws.Cells["I" + _startRow].Style = _ws.Cells["I" + 7].Style;
                        _ws.Cells["J" + _startRow].Value = _ws.Cells["J" + 7].Value;
                        _ws.Cells["J" + _startRow].Style = _ws.Cells["J" + 7].Style;
                        _ws.Cells["K" + _startRow].Value = _ws.Cells["K" + 7].Value;
                        _ws.Cells["K" + _startRow].Style = _ws.Cells["K" + 7].Style;
                        _ws.Cells["L" + _startRow].Value = _ws.Cells["L" + 7].Value;
                        _ws.Cells["L" + _startRow].Style = _ws.Cells["L" + 7].Style;
                        _ws.Cells["M" + _startRow].Value = _ws.Cells["M" + 7].Value;
                        _ws.Cells["M" + _startRow].Style = _ws.Cells["M" + 7].Style;
                        _ws.Cells["N" + _startRow].Value = _ws.Cells["N" + 7].Value;
                        _ws.Cells["N" + _startRow].Style = _ws.Cells["N" + 7].Style;
                        _ws.Cells["O" + _startRow].Value = _ws.Cells["O" + 7].Value;
                        _ws.Cells["O" + _startRow].Style = _ws.Cells["O" + 7].Style;
                        _startRow++;
                        GetRptPokerSettleCommResult GetRptPokerSettleCommLstByAgentCodeIn = GetRptPokerSettleCommLst.Where(a => a.AgentCodeIn == AgentItem.AgentCodeIn && a.PokerDate == AgentItem.PokerDate).FirstOrDefault();
                        List<GetRptPokerSettleCommResult> GetRptPokerSettleCommLstFilterByAgentCodeIn = GetRptPokerSettleCommLst.Where(a => a.AgentCodeIn == AgentItem.AgentCodeIn && a.PokerDate == AgentItem.PokerDate).ToList();
                        _ws.Cells["A" + _startRow].Value = GetRptPokerSettleCommLstByAgentCodeIn.CompCName;
                        _ws.Cells["B" + _startRow].Value = ((DateTime)GetRptPokerSettleCommLstByAgentCodeIn.PokerDate).ToString("yyyy-MM-dd");
                        _ws.Cells["C" + _startRow].Value = GetRptPokerSettleCommLstByAgentCodeIn.AgentCode_Display;
                        _ws.Cells["D" + _startRow].Value = GetRptPokerSettleCommLstByAgentCodeIn.Agent_CName;
                        _ws.Cells["E" + _startRow].Value = GetRptPokerSettleCommLstByAgentCodeIn.CurrCode;
                        _ws.Cells["F" + _startRow].Value = (((GetRptPokerSettleCommLstByAgentCodeIn.TotalIOUAmt ?? 0) / 10000)).ToString(ConstantString.STR_AMT_FORMAT);
                        //  _ws.Cells["G" + _startRow].Value = (GetRptPokerSettleCommLstByAgentCodeIn.IOUCommRate ?? 0).ToString(ConstantString.STR_AMT_FORMAT);
                        //  _ws.Cells["H" + _startRow].Value = (((GetRptPokerSettleCommLstByAgentCodeIn.TotalIOUCommAmt ?? 0) / 10000)).ToString(ConstantString.STR_AMT_FORMAT);
                        _ws.Cells["I" + _startRow].Value = (((GetRptPokerSettleCommLstByAgentCodeIn.TotalCashAmt ?? 0) / 10000)).ToString(ConstantString.STR_AMT_FORMAT);
                        if (GetRptPokerSettleCommLstByAgentCodeIn.RecStatus == ' ') {
                            __RecStatus = "N/A";
                            _ws.Cells["O" + _startRow].Style.Font.Color = _ColorGreen;
                        } else if (GetRptPokerSettleCommLstByAgentCodeIn.RecStatus == 'O') {
                            __RecStatus = Lang.SettleSetNotConfirm;
                            _ws.Cells["O" + _startRow].Style.Font.Color = _ColorRed;
                        } else if (GetRptPokerSettleCommLstByAgentCodeIn.RecStatus == 'C') {
                            __RecStatus = Lang.txtShowConfirmed;
                            _ws.Cells["O" + _startRow].Style.Font.Color = _ColorBlue;
                        } else { }
                        _ws.Cells["O" + _startRow].Value = __RecStatus;
                        //  _ws.Cells["J" + _startRow].Value = (GetRptPokerSettleCommLstByAgentCodeIn.CashCommRate ?? 0).ToString(ConstantString.STR_AMT_FORMAT);
                        //  _ws.Cells["K" + _startRow].Value = (((GetRptPokerSettleCommLstByAgentCodeIn.TotalCashCommAmt ?? 0) / 10000)).ToString(ConstantString.STR_AMT_FORMAT);

                        //   _ws.Cells["H" + _startRow].Value = ((((GetRptPokerSettleCommLstByAgentCodeIn.TotalCashCommAmt ?? 0) + (GetRptPokerSettleCommLstByAgentCodeIn.TotalIOUCommAmt ?? 0)) / 10000)).ToString(ConstantString.STR_AMT_FORMAT);
                        // _ws.Cells["I" + _startRow].Value = (((GetRptPokerSettleCommLstByAgentCodeIn.IOUCommRate ?? 0) + (GetRptPokerSettleCommLstByAgentCodeIn.CashCommRate ?? 0))).ToString(ConstantString.STR_AMT_FORMAT);
                        _startRow++;
                        if (GetRptPokerSettleCommLstFilterByAgentCodeIn.Count() > 0) {
                            _ws.Cells["C" + _startRow].Value = Lang.txtAgent;
                            _ws.Cells["C" + _startRow].Style = _styleA;
                            _ws.Cells["D" + _startRow].Value = Lang.txtAgentCName;
                            _ws.Cells["D" + _startRow].Style = _styleA;
                            _ws.Cells["E" + _startRow].Value = Lang.txtPokerIOUCommRate;
                            _ws.Cells["E" + _startRow].Style = _styleA;
                            _ws.Cells["F" + _startRow].Value = Lang.txtPokerIOUComm;
                            _ws.Cells["F" + _startRow].Style = _styleA;
                            _ws.Cells["G" + _startRow].Value = Lang.txtPokerCashCommRate;
                            _ws.Cells["G" + _startRow].Style = _styleA;
                            _ws.Cells["H" + _startRow].Value = Lang.txtPokerCashComm;
                            _ws.Cells["H" + _startRow].Style = _styleA;
                            _ws.Cells["I" + _startRow].Value = Lang.txtCommAmt10k;
                            _ws.Cells["I" + _startRow].Style = _styleA;
                        } else {
                            _ws.Cells["C" + _startRow].Value = null;
                            _ws.Cells["C" + _startRow].Style = null;
                            _ws.Cells["D" + _startRow].Value = null;
                            _ws.Cells["D" + _startRow].Style = null;
                            _ws.Cells["E" + _startRow].Value = null;
                            _ws.Cells["E" + _startRow].Style = null;
                            _ws.Cells["F" + _startRow].Value = null;
                            _ws.Cells["F" + _startRow].Style = null;
                            _ws.Cells["G" + _startRow].Value = null;
                            _ws.Cells["G" + _startRow].Style = null;
                            _ws.Cells["H" + _startRow].Value = null;
                            _ws.Cells["H" + _startRow].Style = null;
                            _ws.Cells["I" + _startRow].Value = null;
                            _ws.Cells["I" + _startRow].Style = null;
                        }
                        _startRow++;
                        if (GetRptPokerSettleCommLstFilterByAgentCodeIn.Count() > 0) {
                            foreach (GetRptPokerSettleCommResult item in GetRptPokerSettleCommLstFilterByAgentCodeIn) {
                                _ws.Cells["C" + _startRow].Value = item.UpLvlAgentCode_Display;
                                _ws.Cells["D" + _startRow].Value = item.UpLvlAgent_CName;
                                _ws.Cells["E" + _startRow].Value = (((item.IOUCommRate ?? 0))).ToString(ConstantString.STR_AMT_FORMAT);
                                _ws.Cells["F" + _startRow].Value = (((item.TotalIOUCommAmt ?? 0) / 10000)).ToString(ConstantString.STR_AMT_FORMAT);
                                _ws.Cells["G" + _startRow].Value = (((item.CashCommRate ?? 0))).ToString(ConstantString.STR_AMT_FORMAT);
                                _ws.Cells["H" + _startRow].Value = (((item.TotalCashCommAmt ?? 0) / 10000)).ToString(ConstantString.STR_AMT_FORMAT);
                                _ws.Cells["I" + _startRow].Value = (((item.TotalCashCommAmt ?? 0) + (item.TotalIOUCommAmt ?? 0)) / 10000).ToString(ConstantString.STR_AMT_FORMAT);
                                __UpLvlCommAmttal = __UpLvlCommAmttal + ((item.TotalCashCommAmt ?? 0) + (item.TotalIOUCommAmt ?? 0)) / 10000;
                                __UpLvlIOUCommAmttal = __UpLvlIOUCommAmttal + (item.TotalIOUCommAmt ?? 0) / 10000;
                                __UpLvlIOUCommRatetal = __UpLvlIOUCommRatetal + (item.IOUCommRate ?? 0);
                                __UpLvlCashCommAmttal = __UpLvlCashCommAmttal + (item.TotalCashCommAmt ?? 0) / 10000; ;
                                __UpLvCashCommRatetal = __UpLvCashCommRatetal + (item.CashCommRate ?? 0);

                                _startRow++;
                            }

                        }
                        __AgentCommAmttal = ((((GetRptPokerSettleCommLstByAgentCodeIn.TotalCashCommAmt ?? 0) + (GetRptPokerSettleCommLstByAgentCodeIn.TotalIOUCommAmt ?? 0)) / 10000));
                        if (GetRptPokerSettleCommLstFilterByAgentCodeIn.Count() > 0) {
                            _ws.Cells["G" + (_startRow - GetRptPokerSettleCommLstFilterByAgentCodeIn.Count() - 2)].Value = (__UpLvlIOUCommRatetal).ToString(ConstantString.STR_AMT_FORMAT);
                            _ws.Cells["H" + (_startRow - GetRptPokerSettleCommLstFilterByAgentCodeIn.Count() - 2)].Value = (__UpLvlIOUCommAmttal).ToString(ConstantString.STR_AMT_FORMAT);
                            _ws.Cells["J" + (_startRow - GetRptPokerSettleCommLstFilterByAgentCodeIn.Count() - 2)].Value = (__UpLvCashCommRatetal).ToString(ConstantString.STR_AMT_FORMAT);
                            _ws.Cells["K" + (_startRow - GetRptPokerSettleCommLstFilterByAgentCodeIn.Count() - 2)].Value = (__UpLvlCashCommAmttal).ToString(ConstantString.STR_AMT_FORMAT);
                            _ws.Cells["M" + (_startRow - GetRptPokerSettleCommLstFilterByAgentCodeIn.Count() - 2)].Value = (__AgentCommAmttal).ToString(ConstantString.STR_AMT_FORMAT);
                            _ws.Cells["N" + (_startRow - GetRptPokerSettleCommLstFilterByAgentCodeIn.Count() - 2)].Value = (__UpLvlCommAmttal - __AgentCommAmttal).ToString(ConstantString.STR_AMT_FORMAT);
                            _ws.Cells["L" + (_startRow - GetRptPokerSettleCommLstFilterByAgentCodeIn.Count() - 2)].Value = (__UpLvlCommAmttal).ToString(ConstantString.STR_AMT_FORMAT);
                        }
                        //else {
                        //    __AgentCommAmttal = ((((GetRptPokerSettleCommLstByAgentCodeIn.TotalCashCommAmt ?? 0) + (GetRptPokerSettleCommLstByAgentCodeIn.TotalIOUCommAmt ?? 0)) / 10000));
                        //    __UpLvlCommAmttal = __AgentCommAmttal;
                        //    _ws.Cells["L" + (_startRow - 2)].Value = (__UpLvlCommAmttal).ToString(ConstantString.STR_AMT_FORMAT);
                        //    _ws.Cells["M" + (_startRow - 2)].Value = (__AgentCommAmttal).ToString(ConstantString.STR_AMT_FORMAT);
                        //    _ws.Cells["N" + (_startRow - 2)].Value = (__UpLvlCommAmttal - __AgentCommAmttal).ToString(ConstantString.STR_AMT_FORMAT);
                        //}
                        __AgentCommAmttalAll = __AgentCommAmttalAll + ((((GetRptPokerSettleCommLstByAgentCodeIn.TotalCashCommAmt ?? 0) + (GetRptPokerSettleCommLstByAgentCodeIn.TotalIOUCommAmt ?? 0)) / 10000)); ;
                        __UpLvlCommAmttalAll = __UpLvlCommAmttalAll + __UpLvlCommAmttal;
                        __UpLvlIOUCommAmttalAll = __UpLvlIOUCommAmttalAll + __UpLvlIOUCommAmttal;
                        __UpLvlCashCommAmttalAll = __UpLvlCashCommAmttalAll + __UpLvlCashCommAmttal;

                        __AgentCommAmttal = 0;
                        __UpLvlCommAmttal = 0;
                        __UpLvlIOUCommAmttal = 0;
                        __UpLvlIOUCommRatetal = 0;
                        __UpLvlCashCommAmttal = 0;
                        __UpLvCashCommRatetal = 0;

                    }
                    _startRow++;
                    _ws.Cells["J" + _startRow].Style = _styleB;
                    _ws.Cells["J" + _startRow].Value = _ws.Cells["H" + 7].Value;
                    _ws.Cells["K" + _startRow].Style = _styleB;
                    _ws.Cells["K" + _startRow].Value = _ws.Cells["K" + 7].Value;
                    _ws.Cells["L" + _startRow].Style = _styleB;
                    _ws.Cells["L" + _startRow].Value = _ws.Cells["L" + 7].Value;
                    _startRow++;
                    _ws.Cells["I" + _startRow].Value = Lang.txtSum + ":";
                    _ws.Cells["J" + _startRow].Value = (__UpLvlIOUCommAmttalAll).ToString(ConstantString.STR_AMT_FORMAT);
                    _ws.Cells["K" + _startRow].Value = (__UpLvlCashCommAmttalAll).ToString(ConstantString.STR_AMT_FORMAT);
                    _ws.Cells["L" + _startRow].Value = (__UpLvlCommAmttalAll).ToString(ConstantString.STR_AMT_FORMAT);

                    _startRow++;
                    _startRow++;
                    _ws.Cells["J" + _startRow].Style = _styleB;
                    _ws.Cells["J" + _startRow].Value = Lang.txtPokerCompTotalCommAmt;
                    _ws.Cells["K" + _startRow].Style = _styleB;
                    _ws.Cells["K" + _startRow].Value = Lang.txtPokerAgentTotalCommAmt;


                    _startRow++;
                    _ws.Cells["J" + _startRow].Value = (__CompCommAmttalAll).ToString(ConstantString.STR_AMT_FORMAT);
                    _ws.Cells["K" + _startRow].Value = (__AgentCommAmttalAll).ToString(ConstantString.STR_AMT_FORMAT);


                } else {
                    _startRow++;
                    _ws.Cells["A" + _startRow.ToString()].Value = Lang.txtMsgNoRecord;
                }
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
