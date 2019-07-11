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

    /// <summary>
    /// // 15.(營運, 海外)借貸現況列表
    /// Export15RptSpecialMarkerLstReport
    /// </summary>
    public class ExRptSpecialMarkerLstReport : BaseExcelReport, IExcelReport {

        public string _pType = "";
        public ExRptSpecialMarkerLstReport(NameValueCollection valCollect, string pType) {
            __valCollect = valCollect;
            _pType = pType;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            string pShowSubLevel = "";
            string pShowOverDueOnly = "";
            string pLocation = "";
            string pLocationName = "";
            string pShowByCurrCode = "N";
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pCompanies"] is string) pSelectedCompany = __valCollect["pCompanies"].ToString();
            if (__valCollect["pCages"] is string) pCages = __valCollect["pCages"].ToString();
            if (__valCollect["pShowSubLevel"] is string) pShowSubLevel = __valCollect["pShowSubLevel"].ToString();
            if (__valCollect["pRefNo"] is string) pRefNo = __valCollect["pRefNo"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pShowOverDueOnly"] is string) pShowOverDueOnly = __valCollect["pShowOverDueOnly"].ToString();
            if (__valCollect["pSettleDate"] is string) DateTime.TryParse(__valCollect["pSettleDate"].ToString(), out pSettleDate);
            if (__valCollect["pShowLineGrp"] is string) pShowLineGrp = __valCollect["pShowLineGrp"].ToString();
            if (__valCollect["pIncludeOthLineGrp"] is string) pIncludeOthLineGrp = __valCollect["pIncludeOthLineGrp"].ToString();
            if (__valCollect["pLocation"] is string) pLocation = __valCollect["pLocation"].ToString();
            if (__valCollect["pLocationName"] is string) pLocationName = __valCollect["pLocationName"].ToString();
            if (__valCollect["pLangCode"] is string) pLangCode = __valCollect["pLangCode"].ToString();
            if (__valCollect["pShowByCurrCode"] is string) pShowByCurrCode = __valCollect["pShowByCurrCode"].ToString();
            if (__valCollect["pIncludeNonSettle"] is string) pIncludeNonSettle = __valCollect["pIncludeNonSettle"].ToString();
            if (__valCollect["pIncludeInactiveAccount"] is string) pIncludeInactiveAccount = __valCollect["pIncludeInactiveAccount"].ToString();

            try {
                string _templatePath = __currDirectory + "ExcelTemplate\\RptSpecialMarkerLst.xlsx";
                //decimal _comp_IouPenaltyRate = 0;

                // Get Company IOU Penalty Rate
                //if (_wcf.GetMSysTable().Where(q => q.wItemCode == "COMP_IOUPENALTYRATE").Any())
                //{
                //    _comp_IouPenaltyRate =_wcf.GetMSysTable().Where(q => q.wItemCode == "COMP_IOUPENALTYRATE").FirstOrDefault().wValue ;
                //}

                //
                //*wcf start
                ReportInfo _info = new ReportInfo();
                List<GetRptSpecialMarkerLstResult> _lst = _info.GetSpecialMarkerList(pAgentCodeIn, pSelectedCompany, pCages, pRefNo, pShowSubLevel, pLineGrp, pShowOverDueOnly,
                                                                      pSettleDate, pShowLineGrp, pIncludeOthLineGrp, _pType, pLangCode, pShowByCurrCode, pIncludeNonSettle, pIncludeInactiveAccount).Where(x => x.wOutstanding != 0).ToList();
                if (!__isMacauTime && _lst.Count() > 0) {
                    foreach (GetRptSpecialMarkerLstResult _rec in _lst) {
                        if (_rec.wLoanDateTime != null) {
                            _rec.wLoanDateTime = ((DateTime)_rec.wLoanDateTime).AddHours(-8).AddHours(__timeZoneDiff);
                            ((DateTime)_rec.wLoanDateTime).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.wLoanDateTime)) ? 1 : 0);
                        }
                        if (_rec.wCheckOutDateTime != null) {
                            _rec.wCheckOutDateTime = ((DateTime)_rec.wCheckOutDateTime).AddHours(-8).AddHours(__timeZoneDiff);
                            ((DateTime)_rec.wCheckOutDateTime).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.wCheckOutDateTime)) ? 1 : 0);
                        }
                    }
                }

                //_lst = _lst.OrderBy(p=> p.wAgentCode).ToList();

                //List<string> agentCodes = (from p in _lst
                //                           select p.wAgentCode).Distinct().ToList();

                List<string> currCodes = (from p in _lst
                                          select p.wCurrCode).Distinct().ToList();


                __excel = ExcelFile.Load(_templatePath);

                if (pShowByCurrCode == "Y") {
                    for (int i = 0; i < currCodes.Count; i++) {
                        ExcelWorksheet _ws = __excel.Worksheets[i];
                        SetWorkSheet(_ws, _lst.Where(x => x.wCurrCode.Equals(currCodes[i])).ToList(), currCodes[i], pLocationName, pShowOverDueOnly);
                    }
                } else {
                    ExcelWorksheet _ws = __excel.Worksheets[0];
                    SetWorkSheet(_ws, _lst, "HKD", pLocationName, pShowOverDueOnly);
                }
                //if (_pType == "C")
                //    _ws.Cells["A1"].Value = __compGroupName + Lang.txtRptSpecialMarkerLst_C;

                //if (_pType == "Y") {
                //    _ws.Cells["A1"].Value = __compGroupName + Lang.txtRptSpecialMarkerLst_Y;
                //    _ws.Cells["B5"].Value = Lang.txtSPIOURefNo;
                //}

                //if (_pType == "F")
                //    _ws.Cells["A1"].Value = __compGroupName + Lang.txtRptSpecialMarkerLst_F;

                //_ws.Cells["E2"].Value = _info.GetCurrencyCode(pLocation);
                //_ws.Cells["B2"].Value = pLocationName;
                //_ws.Cells["B3"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                //_ws.Cells["B4"].Value = (pShowOverDueOnly == "Y") ? Lang.global_optMarker_M : Lang.txtAll;
                //_ws.Cells["E4"].Value = __compMainName;
                //int startRow = 6;

                //if (_lst.Count() > 0) {
                //    foreach (var agentCode in agentCodes) {
                //        DateTime startTime = __localDateTimeNow;
                //        var items = _lst.Where(q => q.wAgentCode == agentCode).OrderByDescending(p => p.wCurDateTime);

                //        foreach (var item in items) {
                //            TimeSpan span = __localDateTimeNow - startTime;
                //            string _rowId = startRow.ToString();
                //            //_ws.Cells["A" + _rowId].Value = item.wCName;
                //            _ws.Cells["A" + _rowId].Value = item.wCageCName;
                //            if (_pType == "Y") {
                //                //_ws.Cells["B" + _rowId].Value = item.wShareCode;
                //                _ws.Cells["B" + _rowId].Value = item.wOperateRefNo;
                //            }
                //            _ws.Cells["C" + _rowId].Value = item.wAgentCode_Display;
                //            _ws.Cells["D" + _rowId].Value = item.wAgentCName;
                //            _ws.Cells["E" + _rowId].Value = item.wBorrower;
                //            _ws.Cells["F" + _rowId].Value = item.wLoanDateTime.Value.ToString("yy-MM-dd");
                //            _ws.Cells["G" + _rowId].Value = item.wCheckOutDateTime.HasValue ? item.wCheckOutDateTime.Value.ToString("yy-MM-dd") : "";
                //            _ws.Cells["H" + _rowId].Value = item.wRefNo;
                //            _ws.Cells["I" + _rowId].Value = item.wOutstanding / 10000;
                //            if (item.wType == "F") {
                //                _ws.Cells["J" + _rowId].Value = item.wSiteCName ?? "";
                //            } else {
                //                _ws.Cells["J" + _rowId].Value = item.wBetLocation;
                //            }
                //            _ws.Cells["K" + _rowId].Value = item.wParentAgent;
                //            _ws.Cells["L" + _rowId].Value = item.wTranTypeDesc;
                //            _ws.Cells["M" + _rowId].Value = item.wRemark;
                //            _ws.Cells["N" + _rowId].Value = item.wPassDays;
                //            _ws.Cells["O" + _rowId].Value = item.wCreditDay;
                //            _ws.Cells["P" + _rowId].Value = item.wOverDueDays;
                //            _ws.Cells.GetSubrangeRelative(startRow - 1, 0, 16, 1).SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                //            for (int i = 0; i < 16; i++) {
                //                ExcelCell _cell = _ws.Cells[startRow - 1, i];
                //                _cell.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                //            }
                //            startRow++;
                //        }

                //        // Total of each agent
                //        _ws.Cells.GetSubrangeRelative(startRow - 1, 0, 16, 1).SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                //        for (int i = 0; i < 16; i++) {
                //            ExcelCell _cell = _ws.Cells[startRow - 1, i];
                //            _cell.Style.FillPattern.SetSolid(Color.LightGray);
                //            _cell.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                //        }

                //        var agentTotal = items.Sum(p => p.wOutstanding) / 10000;
                //        _ws.Cells["H" + startRow.ToString()].Value = Lang.txtSubTotal;
                //        _ws.Cells["I" + startRow.ToString()].Value = ((int)agentTotal).ToString() + Lang.global_txtTenk;
                //        startRow++;

                //        // IOU Penalty (10 厘)
                //        //if (pShowOverDueOnly == "Y" && pLineGrp == "" && _comp_IouPenaltyRate != 0)
                //        //{
                //        //    _ws.Cells.GetSubrangeRelative(startRow - 1, 0, 14, 1).SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                //        //    for (int i = 0; i < 14; i++)
                //        //    {
                //        //        ExcelCell _cell = _ws.Cells[startRow - 1, i];
                //        //        _cell.Style.FillPattern.SetSolid(Color.LightGray);
                //        //        _cell.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                //        //    }

                //        //    CellRange _cr;
                //        //    decimal _cutOffPenalty = Math.Round((agentTotal * _comp_IouPenaltyRate),0);
                //        //    _cr = _ws.Cells.GetSubrange("F" + startRow, "G" + startRow);
                //        //    _cr.Merged = true;
                //        //    _cr.Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                //        //    _cr.Style.Font.Size = 9 * 20;
                //        //    _ws.Cells["G" + startRow.ToString()].Value = "截數日罰息 (10厘) :";
                //        //    _ws.Cells["H" + startRow.ToString()].Value = _cutOffPenalty.ToString();
                //        //    startRow++;
                //        //}
                //    }
                //    var Total = _lst.Sum(p => p.wOutstanding) / 10000;
                //    string paddingStr = "***";
                //    _ws.Cells["A" + startRow.ToString()].Value = paddingStr;
                //    _ws.Cells["B" + startRow.ToString()].Value = paddingStr;
                //    _ws.Cells["C" + startRow.ToString()].Value = paddingStr;
                //    _ws.Cells["D" + startRow.ToString()].Value = paddingStr;
                //    _ws.Cells["E" + startRow.ToString()].Value = paddingStr;
                //    _ws.Cells["F" + startRow.ToString()].Value = paddingStr;
                //    _ws.Cells["G" + startRow.ToString()].Value = paddingStr;
                //    _ws.Cells["H" + startRow.ToString()].Value = Lang.txtTotal;
                //    _ws.Cells["I" + startRow.ToString()].Value = Lang.txtAltogether + ((int)Total).ToString() + Lang.global_txtTenk;
                //    _ws.Cells.GetSubrangeRelative(startRow - 1, 0, 16, 1).SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                //    for (int i = 0; i < 16; i++) {
                //        ExcelCell _cell = _ws.Cells[startRow - 1, i];
                //        _cell.Style.FillPattern.SetSolid(Color.LightGray);
                //        _cell.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                //    }

                //    //Hide column for non-F report
                //    if (_pType != "F")
                //        _ws.Cells["J4"].Value = Lang.txtSite;
                //    //    _ws.Columns["I"].Hidden = true;

                //    if (_pType == "C") {
                //        _ws.Columns["F"].Delete();
                //    }
                //} else {
                //    _ws.Cells["A" + startRow.ToString()].Value = Lang.txtMsgNoRecord;
                //}

                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }


        private ExcelWorksheet SetWorkSheet(ExcelWorksheet pWS, List<GetRptSpecialMarkerLstResult> pLst, string pCurrCode, string pLocationName, string pShowOverDueOnly) {

            pWS.Name = pCurrCode;

            List<string> agentCodes = (from p in pLst
                                       select p.wAgentCode).Distinct().ToList();

            if (_pType == "C")
                pWS.Cells["A1"].Value = __compGroupName + Lang.txtRptSpecialMarkerLst_C;

            if (_pType == "Y") {
                pWS.Cells["A1"].Value = __compGroupName + Lang.txtRptSpecialMarkerLst_Y;
                pWS.Cells["B5"].Value = Lang.txtSPIOURefNo;
            }

            if (_pType == "F")
                pWS.Cells["A1"].Value = __compGroupName + Lang.txtRptSpecialMarkerLst_F;

            pWS.Cells["E2"].Value = pCurrCode;
            pWS.Cells["B2"].Value = pLocationName;
            pWS.Cells["B3"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
            pWS.Cells["B4"].Value = (pShowOverDueOnly == "Y") ? Lang.global_optMarker_M : Lang.txtAll;
            pWS.Cells["E4"].Value = __compMainName;
            int startRow = 6;

            HeaderCellFormat(pWS);


            if (pLst.Count() > 0) {
                foreach (var agentCode in agentCodes) {
                    DateTime startTime = __localDateTimeNow;
                    var items = pLst.Where(q => q.wAgentCode == agentCode).OrderByDescending(p => p.wCurDateTime);

                    foreach (var item in items) {
                        TimeSpan span = __localDateTimeNow - startTime;
                        string _rowId = startRow.ToString();
                        pWS.Cells["A" + _rowId].Value = item.wCageCName;
                        if (_pType == "Y") {
                            pWS.Cells["B" + _rowId].Value = item.wOperateRefNo;
                        }
                        pWS.Cells["C" + _rowId].Value = item.wAgentCode_Display;
                        pWS.Cells["D" + _rowId].Value = item.wAgentCName;
                        pWS.Cells["E" + _rowId].Value = item.wBorrower;
                        pWS.Cells["F" + _rowId].Value = item.wLoanDateTime.Value.ToString("yy-MM-dd");
                        pWS.Cells["G" + _rowId].Value = item.wCheckOutDateTime.HasValue ? item.wCheckOutDateTime.Value.ToString("yy-MM-dd") : "";
                        pWS.Cells["H" + _rowId].Value = item.wRefNo;
                        pWS.Cells["I" + _rowId].Value = item.wOutstanding / 10000;
                        if (item.wType == "F") {
                            pWS.Cells["J" + _rowId].Value = item.wSiteCName ?? "";
                        } else {
                            pWS.Cells["J" + _rowId].Value = item.wBetLocation;
                        }
                        pWS.Cells["K" + _rowId].Value = item.wParentAgent;
                        pWS.Cells["L" + _rowId].Value = item.wTranTypeDesc;
                        pWS.Cells["M" + _rowId].Value = item.wRemark;
                        pWS.Cells["N" + _rowId].Value = item.wPassDays;
                        pWS.Cells["O" + _rowId].Value = item.wCreditDay;
                        pWS.Cells["P" + _rowId].Value = item.wOverDueDays;
                        pWS.Cells.GetSubrangeRelative(startRow - 1, 0, 16, 1).SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        for (int i = 0; i < 16; i++) {
                            ExcelCell _cell = pWS.Cells[startRow - 1, i];
                            _cell.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                        }

                        DetailCellFormat(pWS, startRow - 1);
                        startRow++;
                    }

                    // Total of each agent
                    TotalCellFormat(pWS, startRow - 1);
                    var agentTotal = items.Sum(p => p.wOutstanding) / 10000;
                    pWS.Cells["H" + startRow.ToString()].Value = Lang.txtSubTotal;
                    pWS.Cells["I" + startRow.ToString()].Value = ((int)agentTotal).ToString() + Lang.global_txtTenk;
                    startRow++;

                }
                var Total = pLst.Sum(p => p.wOutstanding) / 10000;
                string paddingStr = "***";
                pWS.Cells["A" + startRow.ToString()].Value = paddingStr;
                pWS.Cells["B" + startRow.ToString()].Value = paddingStr;
                pWS.Cells["C" + startRow.ToString()].Value = paddingStr;
                pWS.Cells["D" + startRow.ToString()].Value = paddingStr;
                pWS.Cells["E" + startRow.ToString()].Value = paddingStr;
                pWS.Cells["F" + startRow.ToString()].Value = paddingStr;
                pWS.Cells["G" + startRow.ToString()].Value = paddingStr;
                pWS.Cells["H" + startRow.ToString()].Value = Lang.txtTotal;
                pWS.Cells["I" + startRow.ToString()].Value = Lang.txtAltogether + ((int)Total).ToString() + Lang.global_txtTenk;

                TotalCellFormat(pWS, startRow - 1);

                //Hide column for non-F report
                if (_pType != "F")
                    pWS.Cells["J4"].Value = Lang.txtSite;
                //    _ws.Columns["I"].Hidden = true;

                if (_pType == "C") {
                    pWS.Columns["F"].Delete();
                }
            } else {
                pWS.Cells["A" + startRow.ToString()].Value = Lang.txtMsgNoRecord;
            }

            pWS.Panes = new WorksheetPanes(PanesState.Frozen, 15, 5, "P6", PanePosition.BottomRight);

            return pWS;

        }

        private void HeaderCellFormat(ExcelWorksheet pWS) {

            #region Style
            //title Style
            CellStyle _style1 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Top,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _style1.Font = new ExcelFont {
                Name = "新細明體",
                Size = 320
            };

            //value Style
            CellStyle _style2 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Top,
                HorizontalAlignment = HorizontalAlignmentStyle.Right
            };
            _style2.Font = new ExcelFont {
                Name = "宋体",
                Size = 180
            };

            //Style 3
            CellStyle _style3 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Top,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _style3.Font = new ExcelFont {
                Name = "宋体",
                Size = 180
            };
            //Column Style
            CellStyle _style4 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Bottom,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _style4.Font = new ExcelFont {
                Name = "新細明體",
                Size = 180
            };
            _style4.FillPattern.SetSolid(Color.LightGray);
            _style4.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);

            #endregion

            pWS.Cells["A2"].Value = Lang.txtArea + ":";
            pWS.Cells["A3"].Value = Lang.wDate + ":";
            pWS.Cells["A4"].Value = Lang.wType + ":";
            pWS.Cells["D2"].Value = Lang.wCurrCode + ":";
            pWS.Cells["D4"].Value = Lang.txtRptPrintLocation + ":";
            //Column Name
            pWS.Cells["A5"].Value = Lang.txtRptPrintLocation;
            pWS.Cells["C5"].Value = Lang.txtAgentNum;
            pWS.Cells["D5"].Value = Lang.txtAgentCName;
            pWS.Cells["E5"].Value = Lang.global_txtBorrower;
            pWS.Cells["F5"].Value = Lang.txtIOUTime;
            pWS.Cells["G5"].Value = Lang.txtSettlementTime;
            pWS.Cells["H5"].Value = Lang.wVoucherNo;
            pWS.Cells["I5"].Value = Lang.txtOutstandingAmt;
            pWS.Cells["J5"].Value = Lang.wCountry;
            pWS.Cells["K5"].Value = Lang.global_txtUpperAgent;
            pWS.Cells["L5"].Value = Lang.global_txtTypeCode;
            pWS.Cells["M5"].Value = Lang.wRemark;
            pWS.Cells["N5"].Value = Lang.txtRollingPeriod_DAY;
            pWS.Cells["O5"].Value = Lang.wExpirePeriod;
            pWS.Cells["P5"].Value = Lang.global_txtTtlExpireOutstanding;

            pWS.Cells.GetSubrangeAbsolute(0, 0, 0, 15).Merged = true;
            pWS.Cells["A1"].Style = _style1;
            pWS.Cells.GetSubrangeAbsolute(1, 0, 3, 8).Style = _style2;
            pWS.Cells["J4"].Style = _style3;
            pWS.Cells.GetSubrangeAbsolute(4, 0, 4, 15).Style = _style4;


            pWS.Columns[1].AutoFit(1, pWS.Rows[2], pWS.Rows[2]);


        }

        private void DetailCellFormat(ExcelWorksheet pWS, int pRowNum) {
            #region Style

            CellStyle _style1 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Bottom,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _style1.Font = new ExcelFont {
                Name = "新細明體",
                Size = 180
            };
            _style1.WrapText = true;
            _style1.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);

            //Remark style
            CellStyle _style2 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Bottom,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _style2.Font = new ExcelFont {
                Name = "新細明體",
                Size = 180
            };
            _style2.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);


            pWS.Cells.GetSubrangeAbsolute(pRowNum, 0, pRowNum, 11).Style = _style1;
            pWS.Cells[pRowNum, 12].Style = _style2;
            pWS.Cells.GetSubrangeAbsolute(pRowNum, 13, pRowNum, 15).Style = _style1;
            #endregion
        }

        private void TotalCellFormat(ExcelWorksheet pWS, int pRowNum) {
            //Column Style
            CellStyle _style4 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Bottom,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _style4.Font = new ExcelFont {
                Name = "宋体",
                Size = 180
            };
            _style4.FillPattern.SetSolid(Color.LightGray);
            _style4.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);

            pWS.Cells.GetSubrangeAbsolute(pRowNum, 0, pRowNum, 15).Style = _style4;
        }
    }
}
