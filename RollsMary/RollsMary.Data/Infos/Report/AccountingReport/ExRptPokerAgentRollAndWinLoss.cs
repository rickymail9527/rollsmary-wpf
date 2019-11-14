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
    ///  Poker玩家出碼及上下數報表
    ///  ExRptPokerAgentRollAndWinLoss
    /// </summary>
    public class ExRptPokerAgentRollAndWinLoss : BaseExcelReport, IExcelReport {

        public ExRptPokerAgentRollAndWinLoss(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            try {
                string _stringFormat_Dec3 = "#,##0.00;[Red](#,##0.000)";
                Color _WinLossAmtColor = Color.FromArgb(255, 0, 0);
                Color _backgroundColor = Color.FromArgb(255, 255, 255);
                Color _borderColor = Color.FromArgb(91, 155, 213);
                List<GetRptPokerAgentRollAndWinLossResult> PokerAgentRollAndWinLossLst;
                if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
                if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
                if (__valCollect["pCurrCode"] is string) pCurrCode = __valCollect["pCurrCode"].ToString();
                if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);
                if (__valCollect["pCageCodeIn"] is string) pCageCodeIn = __valCollect["pCageCodeIn"].ToString();
                if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();


                ReportInfo _info = new ReportInfo();
                GetCompanyResult companyResult = _info.GetCompany(pCompNo);
                PokerAgentRollAndWinLossLst = _info.GetRptPokerAgentRollAndWinLoss(pAgentCodeIn, pFDate ?? DateTime.Now, pTDate, pCompNo, pCageCodeIn, pCurrCode);

                decimal AmountTotal = 0;
                decimal ChipAmtTotal = 0;
                decimal WinLossAmtTotal = 0;
                decimal CommAmtTotal = 0;
                decimal CashAmtTotal = 0;
                decimal EiouAmtTotal = 0;
                decimal NocommAmtTotal = 0;
                string _templatePath = __currDirectory + "ExcelTemplate\\RptPokerAgentRollAndWinLoss.xlsx";
                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _tempWS = __excel.Worksheets[0];
                int _startRow = 2;


                ExcelWorksheet _ws = __excel.Worksheets.AddCopy("Poker 玩家出碼及上下數報表", _tempWS);
                __excel.Worksheets[0].Delete();


                if (String.IsNullOrEmpty(pAgentCodeIn)) {
                    _ws.Cells["C" + _startRow].Value = Lang.txtAll;
                } else {
                    GetRptAgentResult Agentinfo = _info.GetAgentByCodeIn(pAgentCodeIn).FirstOrDefault();
                    _ws.Cells["C" + _startRow].Value = Agentinfo.wAgentCode_Display;
                }
                _ws.Cells["F" + _startRow].Value = pCurrCode;
                _ws.Cells["H" + _startRow].Value = companyResult.wCName;
                _startRow++;

                _ws.Cells["C" + _startRow].Value = Lang.txtFr + ((pFDate == null) ? Lang.txtPreliminary : pFDate.Value.ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY)) + " " + Lang.txtTo + " " + ((pTDate == null) ? "" : pTDate.Value.ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY));
                _ws.Cells["H" + _startRow].Value = DateTime.Now.ToString(ConstantString.STR_DATEMINUTE);

                _startRow++;
                _startRow++;
                if (PokerAgentRollAndWinLossLst.Count > 0) {
                    List<string> CageLst = PokerAgentRollAndWinLossLst.Select(a => a.CageName).Distinct().ToList();
                    foreach (string CageName in CageLst) {

                        List<GetRptPokerAgentRollAndWinLossResult> CageAgentRollAndWinLossLst = PokerAgentRollAndWinLossLst.Where(a => a.CageName == CageName).ToList();
                        _ws.Cells["A" + _startRow].Value = CageName;
                        _startRow++;

                        foreach (GetRptPokerAgentRollAndWinLossResult PokerAgentRollAndWinLossItem in CageAgentRollAndWinLossLst) {

                            _ws.Cells["B" + _startRow].Value = PokerAgentRollAndWinLossItem.AgentCode_Display;
                            _ws.Cells["C" + _startRow].Value = PokerAgentRollAndWinLossItem.AgentCName;
                            _ws.Cells["D" + _startRow].Value = PokerAgentRollAndWinLossItem.StartDT;
                            _ws.Cells["E" + _startRow].Value = PokerAgentRollAndWinLossItem.EndDT;

                            _ws.Cells["F" + _startRow].Value = ((PokerAgentRollAndWinLossItem.CashAmt) / 10000).ToString(ConstantString.STR_AMT_FORMAT_FOUR);
                            CashAmtTotal += PokerAgentRollAndWinLossItem.CashAmt;

                            _ws.Cells["G" + _startRow].Value = ((PokerAgentRollAndWinLossItem.EiouAmt) / 10000).ToString(ConstantString.STR_AMT_FORMAT_FOUR);
                            EiouAmtTotal += PokerAgentRollAndWinLossItem.EiouAmt;

                            _ws.Cells["H" + _startRow].Value = ((PokerAgentRollAndWinLossItem.NocommAmt) / 10000).ToString(ConstantString.STR_AMT_FORMAT_FOUR);
                            NocommAmtTotal += PokerAgentRollAndWinLossItem.NocommAmt;

                            _ws.Cells["I" + _startRow].Value = ((PokerAgentRollAndWinLossItem.Amount ?? 0) / 10000).ToString(ConstantString.STR_AMT_FORMAT_FOUR);
                            AmountTotal = AmountTotal + PokerAgentRollAndWinLossItem.Amount ?? 0;

                            _ws.Cells["J" + _startRow].Value = ((PokerAgentRollAndWinLossItem.ChipAmt ?? 0) / 10000).ToString(ConstantString.STR_AMT_FORMAT_FOUR);
                            ChipAmtTotal = ChipAmtTotal + PokerAgentRollAndWinLossItem.ChipAmt ?? 0;

                            if (PokerAgentRollAndWinLossItem.WinLossAmt < 0) {
                                _ws.Cells["K" + _startRow].Style.Font.Color = _WinLossAmtColor;

                                _ws.Cells["K" + _startRow].Value = ((PokerAgentRollAndWinLossItem.WinLossAmt ?? 0) / 10000).ToString(ConstantString.STR_AMT_FORMAT_FOUR);

                            } else {
                                _ws.Cells["K" + _startRow].Value = ((PokerAgentRollAndWinLossItem.WinLossAmt ?? 0) / 10000).ToString(ConstantString.STR_AMT_FORMAT_FOUR);
                            }
                            WinLossAmtTotal = WinLossAmtTotal + PokerAgentRollAndWinLossItem.WinLossAmt ?? 0;




                            _ws.Cells["L" + _startRow].Value = ((PokerAgentRollAndWinLossItem.CommAmt ?? 0) / 10000).ToString(ConstantString.STR_AMT_FORMAT_FOUR);
                            CommAmtTotal = CommAmtTotal + PokerAgentRollAndWinLossItem.CommAmt ?? 0;

                            _startRow++;
                        }

                    }
                } else {
                    _ws.Cells["A" + _startRow.ToString()].Value = Lang.txtMsgNoRecord;
                }

                _startRow++;
                _startRow++;

                _ws.Cells["E" + _startRow].Value = companyResult.wCName + Lang.wTotal + ":";
                _ws.Cells["F" + _startRow].Value = (CashAmtTotal / 10000).ToString(ConstantString.STR_AMT_FORMAT_FOUR);
                _ws.Cells["G" + _startRow].Value = (EiouAmtTotal / 10000).ToString(ConstantString.STR_AMT_FORMAT_FOUR);
                _ws.Cells["H" + _startRow].Value = (NocommAmtTotal / 10000).ToString(ConstantString.STR_AMT_FORMAT_FOUR);
                _ws.Cells["I" + _startRow].Value = (AmountTotal / 10000).ToString(ConstantString.STR_AMT_FORMAT_FOUR);
                _ws.Cells["J" + _startRow].Value = (ChipAmtTotal / 10000).ToString(ConstantString.STR_AMT_FORMAT_FOUR);

                if (WinLossAmtTotal < 0) {
                    _ws.Cells["K" + _startRow].Value = (WinLossAmtTotal / 10000).ToString(ConstantString.STR_AMT_FORMAT_FOUR);
                    _ws.Cells["K" + _startRow].Style.Font.Color = _WinLossAmtColor;
                } else {
                    _ws.Cells["K" + _startRow].Value = (WinLossAmtTotal / 10000).ToString(ConstantString.STR_AMT_FORMAT_FOUR);
                }

                _ws.Cells["L" + _startRow].Value = (CommAmtTotal / 10000).ToString(ConstantString.STR_AMT_FORMAT_FOUR);

                return ExportExcelStream(__excel);

                //  * end wcf*/
            } catch (Exception ex) {
                // Response.Write(ex.Message);
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }


        private void FormatFreeStyle(ExcelWorksheet ws, string pColumn, int pRow, Color pBackColor, Color pOutsideColor,
               Color pTextColor, int pSize, HorizontalAlignmentStyle pHorizontalAlignmentStyle = HorizontalAlignmentStyle.Center, bool IsRange = false, string pToColumn = "",
               bool pIsMerge = false, int pFromMerge = 0, int pToMerge = 0, bool IsWrapText = false, VerticalAlignmentStyle pVerticalAlignmentStyle = VerticalAlignmentStyle.Center,
               UnderlineStyle pUnderlineStyle = UnderlineStyle.None, int pExcelFontWeight = ExcelFont.NormalWeight, MultipleBorders pMultipleBorders = MultipleBorders.Outside,
               GemBox.Spreadsheet.LineStyle pBorderStyle = GemBox.Spreadsheet.LineStyle.Thin, string pFontName = "Meiryo", int pWrapTextheight = 5) {

            //decimal num = 0;

            //if (decimal.TryParse(ws.Cells[pColumn + (pRow + 1)].Value.ToString(), out num)) {

            //    if (Convert.ToDecimal(ws.Cells[pColumn + (pRow + 1)].Value) < 0)
            //        pTextColor = Color.Red;

            //}

            CellStyle _dtlStyle = new CellStyle {
                VerticalAlignment = pVerticalAlignmentStyle,
                HorizontalAlignment = pHorizontalAlignmentStyle,
                WrapText = IsWrapText
            };
            _dtlStyle.Font = new ExcelFont {
                Name = pFontName,
                Size = pSize,
                Weight = pExcelFontWeight,
                Color = pTextColor,
                UnderlineStyle = pUnderlineStyle
            };

            _dtlStyle.FillPattern.SetPattern(FillPatternStyle.Solid, pBackColor, Color.Empty);
            //_dtlStyle.Borders.SetBorders(pMultipleBorders, pOutsideColor, pBorderStyle);


            //Cell Style
            if (IsRange) {
                ws.Cells.GetSubrange(pColumn + (pRow + 1), pToColumn + (pRow + 1)).Style = _dtlStyle;
            } else {
                if (pIsMerge)
                    ws.Cells.GetSubrangeAbsolute(pRow, pFromMerge, pRow, pToMerge).Merged = true;
                ws.Cells[pColumn + (pRow + 1)].Style = _dtlStyle;
            }
            //    ws.Cells[pColumn + (pRow + 1)].Style.Borders.SetBorders(MultipleBorders.None, Color., pBorderStyle);
            //   ws.Cells[pColumn + (pRow + 1)].Style.Borders.SetBorders(pMultipleBorders, pOutsideColor, pBorderStyle);
            //     ws.Cells[pColumn + (pRow + 1)].Style.Borders.SetBorders(pMultipleBorders, pOutsideColor, pBorderStyle);
            //  if (IsWrapText) ws.Rows[pRow].Height = ws.Rows[pRow].Height * pWrapTextheight;

        }
    }
}