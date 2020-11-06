using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Drawing;
using System.Linq;
using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share.Global.Constants;


namespace RollsMary.Data.Infos.Report {


    public class ExRptMDBusiness : BaseExcelReport, IExcelReport {

        public ExRptMDBusiness(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public class L_to_P {

            public string L { get; set; }
            public string M { get; set; }
            public string N { get; set; }
            public string O { get; set; }
            public string P { get; set; }

        }

        public byte[] ExportExcelReport() {

            long pTeamRID = 0;

            pIsCurMarketRate = __valCollect["pIsCurMarketRate"];


            string isMask = StaticSysInfo.mSysTable.Where(a => a.wItemCode == "MDREPORT_MASK_AGENTNAME").Select(a => a.wValue).FirstOrDefault();
            string _templatePath = __currDirectory + "ExcelTemplate\\RptMDBusiness.xlsx";
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();
            if (__valCollect["pTeamRID"] is string) long.TryParse(__valCollect["pTeamRID"].ToString(), out pTeamRID);


            try {
                ReportInfo _info = new ReportInfo();
                List<GetRptMDBusinessInfoResult> LstMDInfo = _info.GetRptMDBusinessInfoResult(pIsCurMarketRate, pTeamRID, pYearMth, pLineGrp);
                List<GetRptMDBusinessAmtResult> LstMDAmt = _info.GetRptMDBusinessAmtResult();
                bool _IsCurMarketRate = pIsCurMarketRate == "N" ? false : true;

                var YearMth = (
                                    from p in LstMDAmt
                                    select p.wYearMth
                                ).Distinct().ToList();

                __excel = ExcelFile.Load(_templatePath);
                if (__excel.Worksheets.Count >= 3) {

                    for (int SheetNo = 0; SheetNo < 3; SheetNo++) {
                        //SheetNo : 0=股東, 1=代理, 2=玩家
                        int _curRow = 3;
                        ExcelWorksheet _ws = __excel.Worksheets[SheetNo];
                        List<GetRptMDBusinessInfoResult> curLstMDInfo = LstMDInfo.Where(x => x.wReportType.Equals(SheetNo)).ToList();

                        int _StartColumn = 0;
                        int _MaxRollingColumn = 0;
                        int _YearMonthCount = 0;

                        _StartColumn = getDateColNum(SheetNo)[0];
                        _MaxRollingColumn = getDateColNum(SheetNo)[1];
                        //Apply rolling date
                        for (int curCol = 0; curCol < _MaxRollingColumn; curCol++) {
                            _YearMonthCount = _YearMonthCount == YearMth.Count() ? 0 : _YearMonthCount;
                            _ws.Rows[1].Cells[_StartColumn].Value = YearMth[_YearMonthCount].ToString();
                            _StartColumn++;
                            _YearMonthCount++;
                        }

                        setDateColStyle(getDateColNum(SheetNo)[0], getDateColNum(SheetNo)[1], 1, _ws);


                        for (int j = 0; j < curLstMDInfo.Count; j++) {
                            string _curAgentCodeIn = curLstMDInfo[j].wAgentCodeIn;

                            _ws.Rows[_curRow].Cells["A"].Value = formatMarketRate((decimal)curLstMDInfo[j].wMDAdjust);
                            _ws.Rows[_curRow].Cells["B"].Value = curLstMDInfo[j].wAgentCode_Display;
                            _ws.Rows[_curRow].Cells["C"].Value = curLstMDInfo[j].wAgentCode;
                            _ws.Rows[_curRow].Cells["D"].Value = curLstMDInfo[j].wAgentCode_Old;
                            _ws.Rows[_curRow].Cells["E"].Value =isMask == "Y" ? "***" : curLstMDInfo[j].wCName;
                            _ws.Rows[_curRow].Cells["F"].Value = curLstMDInfo[j].wProvince;
                            _ws.Rows[_curRow].Cells["G"].Value = curLstMDInfo[j].wCreateDate;
                            _ws.Rows[_curRow].Cells["H"].Value = curLstMDInfo[j].wFirstCreditDate;
                            _ws.Rows[_curRow].Cells["I"].Value = curLstMDInfo[j].wFinalCreditDate == "" ? "-"
                                      : Convert.ToDateTime(curLstMDInfo[j].wFinalCreditDate).ToString(ConstantString.STR_DATE_DAY_MONTH_YEAR);
                            _ws.Rows[_curRow].Cells["J"].Value = curLstMDInfo[j].wFinalInDays == 0 ? "-" : curLstMDInfo[j].wFinalInDays.ToString();
                            _ws.Rows[_curRow].Cells["K"].Value = formatAmount((decimal)curLstMDInfo[j].wCredit_SUM, false, false, 1);

                            decimal wMDAdjust = (decimal)curLstMDInfo[j].wMDAdjust / 100;
                            decimal wCaptialAmt = (decimal)curLstMDInfo[j].wCapitalAmt;
                            decimal wMthInterestAmt = (decimal)curLstMDInfo[j].wMthInterestAmt;
                            string wMDTeam = curLstMDInfo[j].wMDTeam;
                            string wMDAssist = curLstMDInfo[j].wMDAssist;
                            string wAgentType = curLstMDInfo[j].wAgentType;
                            string wMarketLevelType = curLstMDInfo[j].wMarketLevelType;

                            L_to_P L_to_P = new L_to_P();
                            if (SheetNo == 0) {
                                L_to_P = setL_to_P(formatAmount(wCaptialAmt, false, false, 1) == "0" ? "" : formatAmount(wCaptialAmt, false, false, 1),
                                    formatAmount(wMthInterestAmt, false, false, 1), wMDTeam, wMDAssist, wAgentType);
                            } else if (SheetNo == 1) {
                                L_to_P = setL_to_P(formatAmount(wMthInterestAmt, false, false, 1), wMDTeam, wMDAssist, wAgentType, "");
                            } else {
                                L_to_P = setL_to_P(formatAmount(wMthInterestAmt, false, false, 1), wMDTeam, wMDAssist,
                                                        wMarketLevelType, wAgentType);
                            }

                            _ws.Rows[_curRow].Cells["L"].Value = L_to_P.L;
                            _ws.Rows[_curRow].Cells["M"].Value = L_to_P.M;
                            _ws.Rows[_curRow].Cells["N"].Value = L_to_P.N;
                            _ws.Rows[_curRow].Cells["O"].Value = L_to_P.O;
                            _ws.Rows[_curRow].Cells["P"].Value = L_to_P.P;

                            _StartColumn = getDateColNum(SheetNo)[0];
                            _MaxRollingColumn = getDateColNum(SheetNo)[1];

                            for (int curCol = 0; curCol < _MaxRollingColumn; curCol++) {
                                _YearMonthCount = _YearMonthCount == YearMth.Count() ? 0 : _YearMonthCount;
                                string curYearMth = YearMth[_YearMonthCount].ToString();
                                decimal wcurMDRate = 100;

                                if (_IsCurMarketRate) {
                                    if (curCol == 0) {
                                        wcurMDRate = wMDAdjust;
                                    } else {
                                        var tmpRate = LstMDAmt.Where(x => x.wAgentCodeIn.Equals(_curAgentCodeIn)
                                                        && x.wYearMth.Equals(curYearMth)
                                                        && x.wAmtType.Equals("MD_Rate")
                                                        ).FirstOrDefault();

                                        wcurMDRate = tmpRate == null ? 100 : tmpRate.wRollingAmt ?? 100;
                                    }
                                }

                                decimal wRollingAmt = (decimal)LstMDAmt.Where(x => x.wAgentCodeIn.Equals(_curAgentCodeIn)
                                                && x.wYearMth.Equals(curYearMth)
                                                && (x.wAmtType.Equals("Roll_M") || x.wAmtType.Equals("Roll_M_F"))
                                                ).Sum(x => x.wRollingAmt ?? 0);


                                if (curCol == 0) {
                                    decimal wMRateMth = 0;
                                    if (wRollingAmt > 0 && (wCaptialAmt + wMthInterestAmt) > 0) {
                                        wMRateMth = wRollingAmt / (wCaptialAmt + wMthInterestAmt);
                                    }
                                    _ws.Rows[_curRow].Cells[_StartColumn - 1].Value = wMRateMth;
                                }


                                if (curCol < 4) {
                                    //M轉碼(萬)
                                    _ws.Rows[_curRow].Cells[_StartColumn].Value =
                                       formatAmount(wRollingAmt, true, _IsCurMarketRate, wcurMDRate);

                                } else if (curCol < 8) {
                                    //現金轉碼(萬)
                                    _ws.Rows[_curRow].Cells[_StartColumn].Value =
                                        formatAmount(LstMDAmt.Where(x => x.wAgentCodeIn.Equals(_curAgentCodeIn)
                                                        && x.wYearMth.Equals(curYearMth)
                                                        && x.wAmtType.Equals("Roll_Cash")
                                                        ).Sum(x => x.wRollingAmt ?? 0), true, _IsCurMarketRate, wcurMDRate);
                                } else if (curCol < 12) {
                                    //人民幣轉碼(萬)
                                    _ws.Rows[_curRow].Cells[_StartColumn].Value =
                                        formatAmount(LstMDAmt.Where(x => x.wAgentCodeIn.Equals(_curAgentCodeIn)
                                                        && x.wYearMth.Equals(curYearMth)
                                                        && x.wAmtType.Equals("Roll_CNY")
                                                        ).Sum(x => x.wRollingAmt ?? 0), true, _IsCurMarketRate, wcurMDRate);
                                } else if (curCol < 16) {
                                    //營運轉碼(萬)
                                    _ws.Rows[_curRow].Cells[_StartColumn].Value =
                                        formatAmount(LstMDAmt.Where(x => x.wAgentCodeIn.Equals(_curAgentCodeIn)
                                                        && x.wYearMth.Equals(curYearMth)
                                                        && x.wAmtType.Equals("Roll_Y")
                                                        ).Sum(x => x.wRollingAmt ?? 0), true, _IsCurMarketRate, wcurMDRate);
                                } else if (curCol < 20) {
                                    //入場平均本金(萬)
                                    _ws.Rows[_curRow].Cells[_StartColumn].Value =
                                        formatAmount(LstMDAmt.Where(x => x.wAgentCodeIn.Equals(_curAgentCodeIn)
                                                        && x.wYearMth.Equals(curYearMth)
                                                        && x.wAmtType.Equals("In_Amt")
                                                        ).Sum(x => x.wRollingAmt ?? 0), true, _IsCurMarketRate, wcurMDRate);
                                } else if (curCol < 24) {
                                    //入場次數
                                    _ws.Rows[_curRow].Cells[_StartColumn].Value =
                                        formatAmount(LstMDAmt.Where(x => x.wAgentCodeIn.Equals(_curAgentCodeIn)
                                                        && x.wYearMth.Equals(curYearMth)
                                                        && x.wAmtType.Equals("In_Count")
                                                        ).Sum(x => x.wRollingAmt ?? 0), true, _IsCurMarketRate, wcurMDRate);
                                }

                                _StartColumn++;
                                _YearMonthCount++;
                            }

                            setCellStyle(_ws, _curRow, SheetNo);
                            _curRow++;
                        }
                    }

                    return ExportExcelStream(__excel);
                }

            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }

        private string getMthText(int pMth) {
            string result = pMth.ToString();

            if (result.Length == 1) return String.Format("{0}{1}", 0, result);

            return result;
        }

        private int[] getDateColNum(int SheetNo) {
            int[] Start_Max_Col_List = new int[2];
            //[0] = start column number
            //[1] = total columns
            if (SheetNo == 0) {
                Start_Max_Col_List[0] = 17;
                Start_Max_Col_List[1] = 16;

            } else if (SheetNo == 1) {
                Start_Max_Col_List[0] = 16;
                Start_Max_Col_List[1] = 16;

            } else if (SheetNo == 2) {
                Start_Max_Col_List[0] = 17;
                Start_Max_Col_List[1] = 24;
            }
            return Start_Max_Col_List;
        }

        private L_to_P setL_to_P(string pL, string pM, string pN, string pO, string pP) {
            L_to_P L_to_P = new L_to_P();
            L_to_P.L = pL;
            L_to_P.M = pM;
            L_to_P.N = pN;
            L_to_P.O = pO;
            L_to_P.P = pP;

            return L_to_P;
        }

        private string formatMarketRate(decimal pValue) {
            return (pValue).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT) + '%';
        }

        private string formatAmount(decimal pValue, bool pisTwo, bool isMDRate, decimal MDRate) {

            if (pValue == 0) { return "0"; }

            if (isMDRate) pValue = pValue * (MDRate / 100);

            if (pisTwo) {
                return (pValue / 10000).ToString(ConstantString.STR_AMT_FORMAT_TWO);
            }

            return (pValue / 10000).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
        }

        private void setDateColStyle(int pStartCol, int pTotalCol, int pCurrRow, ExcelWorksheet pWS) {
            CellStyle _style1 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Left
            };
            _style1.Font = new ExcelFont {
                Name = "新細明體",
                Weight = ExcelFont.NormalWeight,
                Color = Color.Black,
                Size = 240
            };
            pWS.Cells.GetSubrangeAbsolute(pCurrRow, pStartCol, pCurrRow,
                        pStartCol + pTotalCol).Style = _style1;
        }

        private void setCellStyle(ExcelWorksheet pWS, int pCurRow, int pSheetNo) {
            CellStyle _style1 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Left
            };
            _style1.Font = new ExcelFont {
                Name = "微軟正黑體",
                Weight = ExcelFont.NormalWeight,
                Size = 240,
                Color = Color.Black
            };

            CellStyle _style2 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Left
            };
            _style2.Font = new ExcelFont {
                Name = "新細明體",
                Weight = ExcelFont.NormalWeight,
                Size = 240,
                Color = Color.FromArgb(51, 51, 255),
            };

            CellStyle _style3 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Left
            };
            _style3.Font = new ExcelFont {
                Name = "微軟正黑體",
                Weight = ExcelFont.NormalWeight,
                Size = 240,
                Color = Color.FromArgb(0, 153, 255),
            };

            CellStyle _style4 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Left
            };
            _style4.Font = new ExcelFont {
                Name = "微軟正黑體",
                Weight = ExcelFont.NormalWeight,
                Size = 180,
                Color = Color.FromArgb(51, 51, 255),
            };

            CellStyle _style5 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Left
            };
            _style4.Font = new ExcelFont {
                Name = "微軟正黑體",
                Weight = ExcelFont.NormalWeight,
                Size = 180,
                Color = Color.FromArgb(51, 51, 255),
            };
            //戶口業績系數
            pWS.Columns["A"].Cells[pCurRow].Style = _style2;
            //戶口 to 距最後進場日數
            pWS.Cells.GetSubrangeAbsolute(pCurRow, 1, pCurRow, 9).Style = _style1;

            //集團總批額 to 集團月息
            int curCol = 10;
            if (pSheetNo == 0) {
                curCol = curCol + 2;
                pWS.Cells.GetSubrangeAbsolute(pCurRow, 10, pCurRow, curCol).Style = _style2;
            } else {
                curCol = curCol + 1;
                pWS.Cells.GetSubrangeAbsolute(pCurRow, 10, pCurRow, curCol).Style = _style2;
            }
            curCol = curCol + 1;

            //MD小組
            pWS.Columns[curCol].Cells[pCurRow].Style = _style1;
            curCol = curCol + 1;

            //MD助理
            pWS.Columns[curCol].Cells[pCurRow].Style = _style3;
            curCol = curCol + 1;

            //戶口類型, 市場星級
            if (pSheetNo == 2) {
                pWS.Cells.GetSubrangeAbsolute(pCurRow, curCol, pCurRow, curCol + 1).Style = _style1;
                curCol = curCol + 2;
            } else {
                pWS.Columns[curCol].Cells[pCurRow].Style = _style1;
                curCol = curCol + 1;
            }
            //批額M轉碼倍數
            pWS.Columns[curCol].Cells[pCurRow].Style = _style5;
            curCol = curCol + 1;

            //Rolling Amount
            pWS.Cells.GetSubrangeAbsolute(pCurRow, curCol, pCurRow, curCol + 24).Style = _style1;

        }






    }
}
