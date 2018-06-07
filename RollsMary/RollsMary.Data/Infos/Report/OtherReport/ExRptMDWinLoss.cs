using GemBox.Spreadsheet;
//using RollsMary.Data.DataContext.ReportAccountContext;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Data.Linq;
using System.Drawing;
using System.IO;
using System.Linq;
using System.Threading.Tasks;

namespace RollsMary.Data.Infos.Report {
    public class ExRptMDWinLoss : BaseExcelReport, IExcelReport {
        public ExRptMDWinLoss(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public class GetMDWinDTLResult {
            public decimal wRolling { get; set; }
            public decimal wWinLoss { get; set; }
            public decimal wReturnM { get; set; }
            public decimal wExpireDue { get; set; }
            public decimal wMaxCustCapital { get; set; }
            public decimal wPlaceCnt { get; set; }

        }

        public class GetDtlTableColor {
            public Color wColumnHeaderColor { get; set; }
            public Color wRowColor { get; set; }
            public Color wAnnualColor { get; set; }
            public int wStarColumn { get; set; }
            public int wEndColumn { get; set; }
        }


        private MemoryStream getPhoto(long pRefID, string pCatgory, string pType, int? pPageSize, int? pPageNum) {
            ReportInfo _info = new ReportInfo();
            List<byte[]> wByteFileLst;
            byte[] wBytePhoto;
            List<GetDocumentByCategoryTypeResult> LstDCTR = _info.GetDocumentByCategoryType(pRefID, pCatgory, pType, pPageSize, pPageNum);

            wByteFileLst = new System.Collections.Generic.List<byte[]>();
            if (LstDCTR.Count() > 0) {
                foreach (GetDocumentByCategoryTypeResult wResult in LstDCTR) {
                    Binary bin = wResult.wFileData;
                    wByteFileLst.Add(bin.ToArray());
                }

                wBytePhoto = wByteFileLst[0];

                return new MemoryStream(wBytePhoto);
            }

            return null;
        }

        public byte[] ExportExcelReport() {
            pAgentCodeIn = __valCollect["pAgentCodeIn"];
            pShowSubLevel = __valCollect["pShowSubLevel"];
            pLineGrp = __valCollect["pLineGrp"]; //LoginInfo.wLineGrp;

            string _templatePath = __currDirectory + "ExcelTemplate\\RptMDWinLossForm.xlsx";
            int StartYear = DateTime.Now.Year;
            int EndYear = DateTime.Now.Year;

            try {
                ReportInfo _info = new ReportInfo();

                //System.Diagnostics.Debug.WriteLine("-------------------------------------Jacky Check Start Load File1");
                __excel = ExcelFile.Load(_templatePath);
                //System.Diagnostics.Debug.WriteLine("-------------------------------------Jacky Check END Load File1");
                ExcelFile __excel2 = ExcelFile.Load(_templatePath);
                //System.Diagnostics.Debug.WriteLine("-------------------------------------Jacky Check END Load File2");


                var _Task_WLInfo = Task.Run(() => _info.GetRptMDWinLossInfo(pAgentCodeIn, pShowSubLevel).ToList());
                var _Task_Credit = Task.Run(() => _info.GetAgentCredit_AgentCodeIn(pAgentCodeIn, pLineGrp, "MD").ToList());
                var _Task_MDDtl = Task.Run(() => _info.GetRptMDWinLossMthDtl(pAgentCodeIn, pShowSubLevel, "").ToList());
                //System.Diagnostics.Debug.WriteLine("-------------------------------------Jacky Check Start DB");
                Task.WaitAll(_Task_WLInfo, _Task_Credit, _Task_MDDtl);
                //System.Diagnostics.Debug.WriteLine("-------------------------------------Jacky Check END DB");

                List<GetRptMDWinLossInfoResult> LstMDInfo = _Task_WLInfo.Result;
                List<GetAgentCredit_AgentCodeInResult> LstAgentCredit = _Task_Credit.Result;
                List<GetRptMDWinLossMthDtlResult> LstMDDtl = _Task_MDDtl.Result;


                //System.Diagnostics.Debug.WriteLine("-------------------------------------Jacky Check Start PHOTO");
                MemoryStream wPhoto = getPhoto(Convert.ToInt64(pAgentCodeIn), FileCategory.AGENT.ToString(), FileType.ID.ToString(), 20, 1);
                MemoryStream wBossPhoto = null;
                if (!string.IsNullOrEmpty(LstMDInfo[0].wMDBossCodeIn)) {
                    wBossPhoto = getPhoto(Convert.ToInt64(LstMDInfo[0].wMDBossCodeIn), FileCategory.AGENT.ToString(), FileType.PHOTO.ToString(), 20, 1);
                }

                //System.Diagnostics.Debug.WriteLine("-------------------------------------Jacky Check END PHOTO");



                if (__excel.Worksheets.Count >= 2) {

                    StartYear = Convert.ToDateTime(LstMDInfo[0].wCreateDate.ToString()).Year;


                    var _Task_Sheet1 = Task.Run(() => GenMDSheet1(LstMDInfo, LstAgentCredit, wPhoto, wBossPhoto, __excel.Worksheets[0]));
                    var _Task_Sheet2 = Task.Run(() => GenMDSheet2(StartYear, EndYear, LstMDDtl, __excel2.Worksheets[1]));
                    //System.Diagnostics.Debug.WriteLine("-------------------------------------Jacky Check Start Sheet");
                    Task.WaitAll(_Task_Sheet1, _Task_Sheet2);
                    //System.Diagnostics.Debug.WriteLine("-------------------------------------Jacky Check END Sheet");
                    __excel.Worksheets[1].Delete();
                    __excel.Worksheets.AddCopy(__excel2.Worksheets[1].Name, __excel2.Worksheets[1]);

                }
                //System.Diagnostics.Debug.WriteLine("-------------------------------------Jacky Check END");
                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }
            return __streamArr;
        }
        /// <summary>
        /// Sheet1 戶口
        /// </summary>
        /// <param name="LstMDInfo"></param>
        /// <param name="LstAgentCredit"></param>
        /// <param name="wPhoto"></param>
        /// <param name="wBossPhoto"></param>
        /// <returns></returns>
        private void GenMDSheet1(List<GetRptMDWinLossInfoResult> LstMDInfo, List<GetAgentCredit_AgentCodeInResult> LstAgentCredit, MemoryStream wPhoto, MemoryStream wBossPhoto, ExcelWorksheet _ws) {

            _ws.Name = Lang.wAccount;

            _ws.Rows[13].Height = 500;
            _ws.Columns[2].Width = 3000;
            _ws.Columns[4].Width = 3200;
            _ws.Columns[6].Width = 3000;
            _ws.Columns[7].Width = 5000;
            _ws.Columns[8].Width = 3100;
            _ws.Columns[10].Width = 3100;
            _ws.Columns[11].Width = 3600;
            _ws.Columns[12].Width = 3000;


            //Agent Info 
            _ws.Cells["C2"].Value = Lang.typeAGENT_Core;
            _ws.Cells["C3"].Value = Lang.txtNationBornFrom;
            _ws.Cells["C4"].Value = Lang.global_txtBirthDay;
            _ws.Cells["C5"].Value = Lang.txtAge;
            _ws.Cells["C6"].Value = Lang.txtIDIssuedCountry2;
            _ws.Cells["C7"].Value = Lang.wAgentCreateDate;
            _ws.Cells["C8"].Value = Lang.global_txtChipTranTypeB;
            _ws.Cells["C9"].Value = Lang.txtCRMTotalCredit;
            _ws.Cells["C10"].Value = Lang.global_txtIOUTran_SO;
            _ws.Cells["C11"].Value = Lang.wMthInterest;
            _ws.Cells["C12"].Value = Lang.txtIOUFreeze;
            _ws.Cells["C13"].Value = Lang.txtTotalInterestM;
            _ws.Cells["C14"].Value = Lang.txtMDFollow;
            _ws.Cells["M2"].Value = Lang.global_txtPaymentMethod;
            _ws.Cells["D16"].Value = Lang.txtCreditHistoryNew;

            _ws.Cells["C17"].Value = Lang.wCreditDate;
            _ws.Cells["D17"].Value = Lang.wCurrCode;
            _ws.Cells["E17"].Value = Lang.wCreditAmt_10k;
            _ws.Cells["G17"].Value = Lang.txtShowUCredit_Share;
            _ws.Cells["H17"].Value = Lang.wCapitalAmt;
            _ws.Cells["I17"].Value = Lang.wForeignCapitalAmt;
            _ws.Cells["J17"].Value = Lang.wMthInterestAmt;
            _ws.Cells["K17"].Value = Lang.txtMasterCasinoCreditAmt;
            _ws.Cells["L17"].Value = Lang.txtCashLoanAmt;

            _ws.Cells["F2"].Value = LstMDInfo[0].wAgentCode_Old.ToString();
            _ws.Cells["H2"].Value = LstMDInfo[0].wCName.ToString();
            _ws.Cells["F3"].Value = LstMDInfo[0].wProvince.ToString();
            _ws.Cells["H3"].Value = LstMDInfo[0].wAgentType.ToString();
            _ws.Cells["F4"].Value = (LstMDInfo[0].wBirthDate ?? DateTime.Now).ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY);
            _ws.Cells["F5"].Value = LstMDInfo[0].wAge.ToString();
            _ws.Cells["F6"].Value = LstMDInfo[0].wPlaceOfIssue.ToString();
            _ws.Cells["F7"].Value = (LstMDInfo[0].wCreateDate ?? DateTime.Now).ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY);
            _ws.Cells["F8"].Value = FormatAgentInfoAmount(LstMDInfo[0].wBAmount ?? 0);
            _ws.Cells["F9"].Value = FormatAgentInfoAmount(LstMDInfo[0].wCredit_SUM ?? 0);
            _ws.Cells["F10"].Value = FormatAgentInfoAmount(LstMDInfo[0].wCapitalAmt ?? 0);
            _ws.Cells["F11"].Value = FormatAgentInfoAmount(LstMDInfo[0].wMthInterestAmt ?? 0);
            _ws.Cells["F12"].Value = FormatAgentInfoAmount(LstMDInfo[0].wFreezeAmt ?? 0);
            _ws.Cells["F13"].Value = FormatAgentInfoAmount(LstMDInfo[0].wIOUPenalty ?? 0);
            _ws.Cells["F14"].Value = LstMDInfo[0].wTeamFollow.ToString();
            _ws.Cells["N2"].Value = (LstMDInfo[0].wBackDate ?? DateTime.Now).ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY);
            _ws.Cells["M3"].Value = LstMDInfo[0].wSolution;
            _ws.Cells["I2"].Value = Lang.txtBoss;
            if (wPhoto != null)
                _ws.Pictures.Add(wPhoto, PositioningMode.FreeFloating,
                new AnchorCell(_ws.Columns["G"], _ws.Rows[3], 100000, 50000), 200, 230,
                ExcelPictureFormat.Jpeg);
            if (LstMDInfo[0].wMDBossCodeIn != null) {
                _ws.Cells["J2"].Value = LstMDInfo[0].wMDBossName.ToString();
                if (wBossPhoto != null)
                    _ws.Pictures.Add(wBossPhoto, PositioningMode.FreeFloating,
                    new AnchorCell(_ws.Columns["I"], _ws.Rows[2], 500000, 50000), 220, 250,
                    ExcelPictureFormat.Jpeg);
            }
            FormatAgentInfoCell(_ws);
            //批額歷史新>舊
            int _currRow = 18;

            for (int i = 0; i < LstAgentCredit.Count(); i++) {
                _ws.Cells["C" + _currRow].Value = (LstAgentCredit[i].wUpdDt ?? LstAgentCredit[i].wSetAmtDate).ToString("yyyy/M/d");
                _ws.Cells["D" + _currRow].Value = Utils.GetLangByKey(string.Concat("type_CounterChipCode_", LstAgentCredit[i].wCurrCode.ToString()));
                _ws.Cells["E" + _currRow].Value = FormatAgentCredit(LstAgentCredit[i].wCreditAmt);
                _ws.Cells["F" + _currRow].Value = Utils.GetLangByKey(string.Concat("wURemarkOpt", LstAgentCredit[i].wURemark.ToString()));
                _ws.Cells["G" + _currRow].Value = FormatAgentCredit(LstAgentCredit[i].wCreditCapitalAmt);
                _ws.Cells["H" + _currRow].Value = FormatAgentCredit(LstAgentCredit[i].wCapitalAmt);
                _ws.Cells["I" + _currRow].Value = FormatAgentCredit(LstAgentCredit[i].wForeignCapitalAmt);
                _ws.Cells["J" + _currRow].Value = FormatAgentCredit(LstAgentCredit[i].wMthInterestAmt);
                _ws.Cells["K" + _currRow].Value = FormatAgentCredit(LstAgentCredit[i].wMasterCasinoCreditAmt);
                _ws.Cells["L" + _currRow].Value = FormatAgentCredit(LstAgentCredit[i].wCashLoanAmt);

                FormatAgentCreditCell(_ws, _currRow, i);
                _ws.Rows[_currRow - 1].OutlineLevel = 1;
                _currRow++;
            }
            _ws.Rows[_currRow - 1].Collapsed = true;

            //總已簽額, 已簽M(萬), 已簽海外(萬), 已簽營運(萬) & (未過期)
            _currRow++;
            MergeOutStandingCellByRow(_ws, _currRow);
            _ws.Cells["F" + _currRow].Value = Lang.wSumAmount;
            _ws.Cells["H" + _currRow].Value = Lang.global_txtNotExpired;
            FormalOutstandingHeaderCell(_ws, _currRow);
            _currRow++;
            _currRow = setReadOutStanding(_ws, _currRow, Lang.wRealOutstanding_M, LstMDInfo[0].wOutstanding_M ?? 0, LstMDInfo[0].wOutstanding_M_N ?? 0);
            _currRow = setReadOutStanding(_ws, _currRow, Lang.wRealOutstanding_F, LstMDInfo[0].wOutstanding_F ?? 0, LstMDInfo[0].wOutstanding_F_N ?? 0);
            _currRow = setReadOutStanding(_ws, _currRow, Lang.wRealOutstanding_Y, LstMDInfo[0].wOutstanding_Y ?? 0, LstMDInfo[0].wOutstanding_Y_N ?? 0);
            //_currRow = setReadOutStanding(_ws, _currRow, Lang.wRealOutstanding_SUM, LstMDInfo[0].wOutstanding_SUM ?? 0, LstMDInfo[0].wOutstanding_SUM_N ?? 0);
            _currRow = setReadOutStanding(_ws, _currRow, Lang.wRealOutstanding_SUM + "(" + Lang.txtAcc + ")", LstMDInfo[0].wOutstanding_SUM ?? 0, LstMDInfo[0].wOutstanding_SUM_N ?? 0);
            _currRow = setReadOutStanding(_ws, _currRow, Lang.wRealOutstanding_SUM + "(" + Lang.txtULAcc + ")", LstMDInfo[0].wULOutstanding_SUM ?? 0, LstMDInfo[0].wULOutstanding_SUM_N ?? 0);
            _currRow = setReadOutStanding(_ws, _currRow, Lang.wRealOutstanding_SUM + "(" + Lang.txtAcc + "+" + Lang.txtGLAcc + ")",
                (LstMDInfo[0].wOutstanding_SUM + LstMDInfo[0].wULOutstanding_SUM) ?? 0, (LstMDInfo[0].wOutstanding_SUM_N + LstMDInfo[0].wULOutstanding_SUM_N) ?? 0);

            _ws.Panes = new WorksheetPanes(PanesState.Frozen, 6, 14, "G15", PanePosition.BottomRight);

        }

        /// <summary>
        /// Sheet2 本戶連下線數據
        /// </summary>
        /// <param name="StartYear"></param>
        /// <param name="EndYear"></param>
        /// <param name="LstMDDtl"></param>
        /// <returns></returns>
        private void GenMDSheet2(int StartYear, int EndYear, List<GetRptMDWinLossMthDtlResult> LstMDDtl, ExcelWorksheet _ws) {
            _ws.Name = Lang.txtMDWinlossData;


            _ws.Cells["B2"].Value = "Info";
            _ws.Cells["H2"].Value = "A";
            _ws.Cells["I3"].Value = "<" + Lang.txtMDWinlossData + ">";
            _ws.Cells["M2"].Value = "B";
            _ws.Cells["N3"].Value = "<" + Lang.txtMDWinlossData + ">";
            _ws.Cells["R2"].Value = Lang.global_txtShortenOperation;
            _ws.Cells["S3"].Value = "<" + Lang.txtMDWinlossData + ">";
            _ws.Cells["W2"].Value = Lang.global_txtShortenForeign;
            _ws.Cells["X3"].Value = "<" + Lang.txtMDWinlossData + ">";
            SetSheet2TitleStyle(_ws);

            //Column Name
            string col_ROLLING = Lang.typeROLLING_Core;
            string col_WinLoss = Lang.global_txtWinLoss;
            string col_WinLossPercertage = Lang.global_WinLossPercertage;
            string col_RetuenM = Lang.global_CashReturnM;
            string col_OverDue = Lang.txtOverDue;
            string col_PlaceCnt = Lang.txtPlaceCnt;
            string col_MaxCustCapital = Lang.txtMaxCustCapital;

            int CurDtlRow = 4;
            while (EndYear >= StartYear) {
                //I Column
                setDtlColumn(_ws, CurDtlRow, "I", EndYear.ToString(), col_PlaceCnt, col_MaxCustCapital,
                  col_OverDue, col_RetuenM, "");
                //A Column
                setDtlColumn(_ws, CurDtlRow, "A", EndYear.ToString(), col_ROLLING, col_WinLoss,
                    col_WinLossPercertage, "", "");
                //B Column
                setDtlColumn(_ws, CurDtlRow, "B", EndYear.ToString(), col_ROLLING, col_WinLoss,
                    col_WinLossPercertage, "", "");
                //Y Column
                setDtlColumn(_ws, CurDtlRow, "Y", EndYear.ToString(), col_ROLLING, col_WinLoss,
                    col_WinLossPercertage, "", "");
                //F Column
                setDtlColumn(_ws, CurDtlRow, "F", EndYear.ToString(), col_ROLLING, col_WinLoss,
                    col_WinLossPercertage, "", "");

                SetDtlTableColumnHeaderStyle(_ws, CurDtlRow);

                CurDtlRow++;

                for (int i = 0; i < 12; i++) {
                    bool isWhiteBack = i == 0 || i % 2 == 0 ? false : true;
                    string MthValue = String.Format("{0}{1}", i + 1, Lang.global_txtMonth);
                    string YearMth_Text = String.Format("{0}{1}", EndYear, getMthText(i + 1));
                    setDtlValueToCell(_ws, CurDtlRow, "I", MthValue, getDtlAmountValue(LstMDDtl, "I", YearMth_Text));
                    setDtlValueToCell(_ws, CurDtlRow, "A", MthValue, getDtlAmountValue(LstMDDtl, "A", YearMth_Text));
                    setDtlValueToCell(_ws, CurDtlRow, "B", MthValue, getDtlAmountValue(LstMDDtl, "B", YearMth_Text));
                    setDtlValueToCell(_ws, CurDtlRow, "F", MthValue, getDtlAmountValue(LstMDDtl, "F", YearMth_Text));
                    setDtlValueToCell(_ws, CurDtlRow, "Y", MthValue, getDtlAmountValue(LstMDDtl, "Y", YearMth_Text));
                    SetDtlTableRowCellStyle(_ws, CurDtlRow, "I", isWhiteBack, false);
                    SetDtlTableRowCellStyle(_ws, CurDtlRow, "A", isWhiteBack, false);
                    SetDtlTableRowCellStyle(_ws, CurDtlRow, "B", isWhiteBack, false);
                    SetDtlTableRowCellStyle(_ws, CurDtlRow, "F", isWhiteBack, false);
                    SetDtlTableRowCellStyle(_ws, CurDtlRow, "Y", isWhiteBack, false);
                    _ws.Rows[CurDtlRow - 1].OutlineLevel = 1;
                    CurDtlRow++;
                }

                setDtlValueToCell(_ws, CurDtlRow, "I", Lang.global_AnnualResults, GetTotalAmount(LstMDDtl, EndYear.ToString(), "I"));
                setDtlValueToCell(_ws, CurDtlRow, "A", Lang.global_AnnualResults, GetTotalAmount(LstMDDtl, EndYear.ToString(), "A"));
                setDtlValueToCell(_ws, CurDtlRow, "B", Lang.global_AnnualResults, GetTotalAmount(LstMDDtl, EndYear.ToString(), "B"));
                setDtlValueToCell(_ws, CurDtlRow, "F", Lang.global_AnnualResults, GetTotalAmount(LstMDDtl, EndYear.ToString(), "F"));
                setDtlValueToCell(_ws, CurDtlRow, "Y", Lang.global_AnnualResults, GetTotalAmount(LstMDDtl, EndYear.ToString(), "Y"));
                SetDtlTableRowCellStyle(_ws, CurDtlRow, "I", false, true);
                SetDtlTableRowCellStyle(_ws, CurDtlRow, "A", false, true);
                SetDtlTableRowCellStyle(_ws, CurDtlRow, "B", false, true);
                SetDtlTableRowCellStyle(_ws, CurDtlRow, "F", false, true);
                SetDtlTableRowCellStyle(_ws, CurDtlRow, "Y", false, true);

                CurDtlRow = CurDtlRow + 2;
                EndYear--;
            }



        }

        private string getMthText(int pMth) {
            string result = pMth.ToString();

            if (result.Length == 1) return String.Format("{0}{1}", 0, result);

            return result;
        }

        private void setDtlValueToCell(ExcelWorksheet pWS, int pCurRow, string pType, string pMthColVal,
                GetMDWinDTLResult pGetMDWinDTLResult) {
            string Rolling = FormatDtlAmountDisplay("Rolling", pGetMDWinDTLResult.wRolling);
            string WinLoss = FormatDtlAmountDisplay("WinLoss", pGetMDWinDTLResult.wWinLoss);
            string WinLossPercert = pGetMDWinDTLResult.wRolling != 0 && pGetMDWinDTLResult.wWinLoss != 0 ?
                    FormatDtlAmountDisplay("WinLossPercert", (pGetMDWinDTLResult.wWinLoss / pGetMDWinDTLResult.wRolling) * -100) : "-";
            string ReturnM = FormatDtlAmountDisplay("ReturnM", pGetMDWinDTLResult.wReturnM);
            string ExpireDue = FormatDtlAmountDisplay("ExpireDue", pGetMDWinDTLResult.wExpireDue);
            string PlaceCnt = FormatDtlAmountDisplay("PlaceCnt", pGetMDWinDTLResult.wPlaceCnt); ;
            string MaxCustCapital = FormatDtlAmountDisplay("MaxCustCapital", pGetMDWinDTLResult.wMaxCustCapital); ;

            switch (pType) {
                case "I":
                    pWS.Cells["B" + pCurRow].Value = pMthColVal;
                    pWS.Cells["C" + pCurRow].Value = PlaceCnt;
                    pWS.Cells["D" + pCurRow].Value = MaxCustCapital;
                    pWS.Cells["E" + pCurRow].Value = ExpireDue;
                    pWS.Cells["F" + pCurRow].Value = ReturnM;
                    break;
                case "A":
                    pWS.Cells["H" + pCurRow].Value = pMthColVal;
                    pWS.Cells["I" + pCurRow].Value = Rolling;
                    pWS.Cells["J" + pCurRow].Value = WinLoss;
                    pWS.Cells["K" + pCurRow].Value = WinLossPercert;
                    //pWS.Cells["L" + pCurRow].Value = ReturnM;
                    //pWS.Cells["M" + pCurRow].Value = ExpireDue;
                    break;
                case "B":
                    //B Column
                    pWS.Cells["M" + pCurRow].Value = pMthColVal;
                    pWS.Cells["N" + pCurRow].Value = Rolling;
                    pWS.Cells["O" + pCurRow].Value = WinLoss;
                    pWS.Cells["P" + pCurRow].Value = WinLossPercert;
                    break;

                case "Y":
                    //Y Column
                    pWS.Cells["R" + pCurRow].Value = pMthColVal;
                    pWS.Cells["S" + pCurRow].Value = Rolling;
                    pWS.Cells["T" + pCurRow].Value = WinLoss;
                    pWS.Cells["U" + pCurRow].Value = WinLossPercert;
                    break;

                case "F":
                    //F Column
                    pWS.Cells["W" + pCurRow].Value = pMthColVal;
                    pWS.Cells["X" + pCurRow].Value = Rolling;
                    pWS.Cells["Y" + pCurRow].Value = WinLoss;
                    pWS.Cells["Z" + pCurRow].Value = WinLossPercert;
                    break;

                default:
                    break;
            }
        }

        private void setDtlColumn(ExcelWorksheet pWS, int pCurRow, string pType, string pValue1,
            string pValue2, string pValue3, string pValue4, string pValue5, string pValue6) {
            switch (pType) {
                case "I":
                    //I Column
                    pWS.Cells["B" + pCurRow].Value = pValue1;
                    pWS.Cells["C" + pCurRow].Value = pValue2;
                    pWS.Cells["D" + pCurRow].Value = pValue3;
                    pWS.Cells["E" + pCurRow].Value = pValue4;
                    pWS.Cells["F" + pCurRow].Value = pValue5;
                    break;
                case "A":
                    //A Column
                    pWS.Cells["H" + pCurRow].Value = pValue1;
                    pWS.Cells["I" + pCurRow].Value = pValue2;
                    pWS.Cells["J" + pCurRow].Value = pValue3;
                    pWS.Cells["K" + pCurRow].Value = pValue4;

                    break;
                case "B":
                    //B Column
                    pWS.Cells["M" + pCurRow].Value = pValue1;
                    pWS.Cells["N" + pCurRow].Value = pValue2;
                    pWS.Cells["O" + pCurRow].Value = pValue3;
                    pWS.Cells["P" + pCurRow].Value = pValue4;
                    break;

                case "Y":
                    //Y Column
                    pWS.Cells["R" + pCurRow].Value = pValue1;
                    pWS.Cells["S" + pCurRow].Value = pValue2;
                    pWS.Cells["T" + pCurRow].Value = pValue3;
                    pWS.Cells["U" + pCurRow].Value = pValue4;
                    break;

                case "F":
                    //F Column
                    pWS.Cells["W" + pCurRow].Value = pValue1;
                    pWS.Cells["X" + pCurRow].Value = pValue2;
                    pWS.Cells["Y" + pCurRow].Value = pValue3;
                    pWS.Cells["Z" + pCurRow].Value = pValue4;
                    break;

                default:
                    break;
            }
        }

        private GetMDWinDTLResult getDtlAmountValue(List<GetRptMDWinLossMthDtlResult> pLst,
                         string pType, string pYearMth) {
            GetMDWinDTLResult result = new GetMDWinDTLResult();
            result.wRolling = 0;
            result.wWinLoss = 0;
            result.wReturnM = 0;
            result.wExpireDue = 0;
            result.wMaxCustCapital = 0;
            result.wPlaceCnt = 0;

            if (pLst.Count() > 0) {
                var Lst = pLst.Where(x => x.wShowType.Equals(pType) && x.wYearMth.Equals(pYearMth)).FirstOrDefault();

                if (Lst != null) {
                    result.wRolling = Convert.ToDecimal(pLst.Where(x => x.wShowType.Equals(pType) && x.wAmountType.Equals("Rolling")
                                        && x.wYearMth.Equals(pYearMth)).FirstOrDefault()?.wValue ?? 0);
                    result.wWinLoss = Convert.ToDecimal(pLst.Where(x => x.wShowType.Equals(pType) && x.wAmountType.Equals("WinLoss")
                                        && x.wYearMth.Equals(pYearMth)).FirstOrDefault()?.wValue ?? 0);
                    result.wReturnM = Convert.ToDecimal(pLst.Where(x => x.wShowType.Equals(pType) && x.wAmountType.Equals("ReturnM")
                                        && x.wYearMth.Equals(pYearMth)).FirstOrDefault()?.wValue ?? 0);
                    result.wExpireDue = Convert.ToDecimal(pLst.Where(x => x.wShowType.Equals(pType) && x.wAmountType.Equals("ExpireDue")
                                        && x.wYearMth.Equals(pYearMth)).FirstOrDefault()?.wValue ?? 0);
                    result.wMaxCustCapital = Convert.ToDecimal(pLst.Where(x => x.wShowType.Equals(pType) && x.wAmountType.Equals("MaxCustCapital")
                                        && x.wYearMth.Equals(pYearMth)).FirstOrDefault()?.wValue ?? 0);
                    result.wPlaceCnt = Convert.ToDecimal(pLst.Where(x => x.wShowType.Equals(pType) && x.wAmountType.Equals("PlaceCnt")
                                        && x.wYearMth.Equals(pYearMth)).FirstOrDefault()?.wValue ?? 0);
                }
            }

            return result;
        }

        private GetMDWinDTLResult GetTotalAmount(List<GetRptMDWinLossMthDtlResult> pLst, string pYear, string pType) {
            GetMDWinDTLResult result = new GetMDWinDTLResult();
            result.wRolling = 0;
            result.wWinLoss = 0;
            result.wReturnM = 0;
            result.wExpireDue = 0;
            result.wPlaceCnt = 0;
            result.wMaxCustCapital = 0;

            if (pLst.Count() > 0) {
                var Lst = pLst.Where(x => x.wShowType.Equals(pType)
                            && x.wYearMth.Substring(0, 4).Equals(pYear.ToString())).FirstOrDefault();
                if (Lst != null) {
                    decimal TotalRolling = Convert.ToDecimal(pLst.Where(x => x.wShowType.Equals(pType) && x.wAmountType.Equals("Rolling")
                                && x.wYearMth.Substring(0, 4).Equals(pYear.ToString())).Sum(x => x.wValue));
                    decimal TotalWinLoss = Convert.ToDecimal(pLst.Where(x => x.wShowType.Equals(pType) && x.wAmountType.Equals("WinLoss")
                                && x.wYearMth.Substring(0, 4).Equals(pYear.ToString())).Sum(x => x.wValue));
                    decimal TotalReturnM = Convert.ToDecimal(pLst.Where(x => x.wShowType.Equals(pType) && x.wAmountType.Equals("ReturnM")
                                && x.wYearMth.Substring(0, 4).Equals(pYear.ToString())).Sum(x => x.wValue));
                    decimal TotalExpireDue = Convert.ToDecimal(pLst.Where(x => x.wShowType.Equals(pType) && x.wAmountType.Equals("ExpireDue")
                                && x.wYearMth.Substring(0, 4).Equals(pYear.ToString())).Sum(x => x.wValue));
                    decimal TotalPlaceCnt = Convert.ToDecimal(pLst.Where(x => x.wShowType.Equals(pType) && x.wAmountType.Equals("PlaceCnt")
                                && x.wYearMth.Substring(0, 4).Equals(pYear.ToString())).Sum(x => x.wValue));
                    //decimal TotalMaxCustCapital = Convert.ToDecimal(pLst.Where(x => x.wShowType.Equals(pType) && x.wAmountType.Equals("MaxCustCapital")
                    //            && x.wYearMth.Substring(0, 4).Equals(pYear.ToString())).Sum(x => x.wValue));
                    decimal TotalMaxCustCapital = Convert.ToDecimal(pLst.Where(x => x.wShowType.Equals(pType) && x.wAmountType.Equals("MaxCustCapital")
                                && x.wYearMth.Substring(0, 4).Equals(pYear.ToString())).Max(x => x.wValue));

                    result.wRolling = TotalRolling;
                    result.wWinLoss = TotalWinLoss;
                    result.wReturnM = TotalReturnM;
                    result.wExpireDue = TotalExpireDue;
                    result.wPlaceCnt = TotalPlaceCnt;
                    result.wMaxCustCapital = TotalMaxCustCapital;
                }
            }


            return result;
        }

        private string FormatDtlAmountDisplay(string pAmountType, decimal pValue) {
            if (pValue != 0) {
                switch (pAmountType) {
                    case "Rolling":
                    case "WinLoss":
                    case "ReturnM":
                        return (pValue / 10000).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                        break;
                    case "PlaceCnt":
                    case "ExpireDue":
                        return pValue.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                        break;
                    case "MaxCustCapital":
                        return (pValue / 10000).ToString(ConstantString.STR_AMT_FORMAT_ONE);
                        break;
                    case "WinLossPercert":
                        return pValue.ToString(ConstantString.STR_AMT_FORMAT_ONE) + "%";
                        break;

                }
            }

            return "0";
        }

        private void MergeOutStandingCellByRow(ExcelWorksheet pWS, int pCurRow) {
            pWS.Cells.GetSubrangeAbsolute(pCurRow - 1, 3, pCurRow - 1, 4).Merged = true;
            pWS.Cells.GetSubrangeAbsolute(pCurRow - 1, 5, pCurRow - 1, 6).Merged = true;
            pWS.Cells.GetSubrangeAbsolute(pCurRow - 1, 7, pCurRow - 1, 8).Merged = true;
        }

        private int setReadOutStanding(ExcelWorksheet pWS, int pCurRow, string pLabel, decimal pValue, decimal pValue_N) {
            MergeOutStandingCellByRow(pWS, pCurRow);
            pWS.Cells["D" + pCurRow].Value = pLabel;
            pWS.Cells["F" + pCurRow].Value = FormatRealOutstanding(pValue);
            pWS.Cells["H" + pCurRow].Value = FormatRealOutstanding(pValue_N);
            FormalOutstandingCell(pWS, pCurRow);
            return pCurRow + 1;
        }

        #region Format AgentInfo Amount Display
        private string FormatAgentInfoAmount(decimal pValue) {
            if (pValue != 0) {
                return (pValue / 10000).ToString(ConstantString.STR_TWO_FORMAT);
            }
            return "0";
        }
        private string FormatAgentCredit(decimal pValue) {
            if (pValue != 0) {
                return (pValue / 10000).ToString(ConstantString.STR_AMT_FORMAT_SHORT);
            }
            return "0";
        }
        private string FormatRealOutstanding(decimal pValue) {
            if (pValue != 0) {
                return pValue == 0 ? "-" : (pValue / 10000).ToString(ConstantString.STR_AMT_FORMAT_SHORT);
            }
            return "0";
        }
        #endregion

        #region Format Excel Cell (Sheet 1) 
        private void FormatAgentInfoCell(ExcelWorksheet ws) {
            CellStyle _style1 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };

            _style1.FillPattern.SetSolid(Color.FromArgb(217, 217, 217));

            _style1.Font = new ExcelFont {
                Name = "微軟正黑體",
                Color = Color.FromArgb(51, 51, 255),
                Size = 240,
                Weight = ExcelFont.BoldWeight
            };

            CellStyle _style2 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _style2.FillPattern.SetSolid(Color.FromArgb(217, 217, 217));
            _style2.Font = new ExcelFont {
                Name = "微軟正黑體",
                Color = Color.Black,
                Size = 240,
                Weight = ExcelFont.BoldWeight
            };

            CellStyle _style3 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _style3.FillPattern.SetSolid(Color.FromArgb(112, 48, 160));
            _style3.Font = new ExcelFont {
                Name = "微軟正黑體",
                Color = Color.FromArgb(255, 255, 102),
                Size = 360,
                Weight = ExcelFont.BoldWeight,

            };

            CellStyle _style4 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _style4.Font = new ExcelFont {
                Name = "微軟正黑體",
                Color = Color.Black,
                Size = 240,
                Weight = ExcelFont.BoldWeight,

            };

            CellStyle _style5 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _style5.FillPattern.SetSolid(Color.FromArgb(149, 55, 52));
            _style5.Font = new ExcelFont {
                Name = "微軟正黑體",
                Color = Color.White,
                Size = 360,
                Weight = ExcelFont.BoldWeight,

            };

            CellStyle _style6 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _style6.FillPattern.SetSolid(Color.FromArgb(217, 217, 217));
            _style6.Font = new ExcelFont {
                Name = "微軟正黑體",
                Color = Color.Black,
                Size = 240,
                Weight = ExcelFont.BoldWeight,

            };

            CellStyle _style7 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Left
            };
            _style7.Font = new ExcelFont {
                Name = "微軟正黑體",
                Color = Color.FromArgb(51, 51, 255),
                Size = 320,
                Weight = ExcelFont.BoldWeight,

            };

            CellStyle _style8 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Left
            };

            _style8.Font = new ExcelFont {
                Name = "微軟正黑體",
                Color = Color.FromArgb(151, 72, 6),
                Size = 320,
                Weight = ExcelFont.BoldWeight,

            };

            CellStyle _style9 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Top,
                HorizontalAlignment = HorizontalAlignmentStyle.Left
            };
            _style9.FillPattern.SetSolid(Color.FromArgb(217, 217, 217));
            _style9.Font = new ExcelFont {
                Name = "微軟正黑體",
                Color = Color.FromArgb(51, 51, 255),
                Size = 320,
                Weight = ExcelFont.BoldWeight,

            };

            CellStyle _style10 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Top,
                HorizontalAlignment = HorizontalAlignmentStyle.Left
            };
            _style10.Font = new ExcelFont {
                Name = "微軟正黑體",
                Color = Color.FromArgb(51, 51, 255),
                Size = 240,
                Weight = ExcelFont.BoldWeight,

            };

            CellStyle _style11 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Top,
                HorizontalAlignment = HorizontalAlignmentStyle.Left
            };
            _style11.FillPattern.SetSolid(Color.FromArgb(217, 217, 217));
            _style11.Font = new ExcelFont {
                Name = "微軟正黑體",
                Color = Color.Black,
                Size = 240,
                Weight = ExcelFont.BoldWeight,

            };

            CellStyle _style12 = new CellStyle();
            _style12.FillPattern.SetSolid(Color.FromArgb(217, 217, 217));
            //ws.Cells.GetSubrangeAbsolute(2, 4, 13, 10).Style.FillPattern.PatternBackgroundColor = Color.FromArgb(217, 217, 217);

            ws.Cells.GetSubrangeAbsolute(1, 2, 1, 3).Merged = true;
            ws.Cells.GetSubrangeAbsolute(1, 4, 1, 5).Merged = true;
            ws.Cells.GetSubrangeAbsolute(1, 6, 1, 7).Merged = true;
            ws.Cells.GetSubrangeAbsolute(1, 9, 1, 10).Merged = true;
            ws.Cells.GetSubrangeAbsolute(1, 13, 1, 20).Merged = true;
            ws.Cells.GetSubrangeAbsolute(2, 12, 12, 20).Merged = true;

            for (int i = 2; i < 14; i++) {
                ws.Cells.GetSubrangeAbsolute(i, 2, i, 3).Merged = true;
                ws.Cells.GetSubrangeAbsolute(i, 4, i, 5).Merged = true;
            }

            ws.Cells.GetSubrangeAbsolute(2, 6, 2, 7).Merged = true;
            ws.Cells.GetSubrangeAbsolute(15, 3, 15, 4).Merged = true;

            ws.Cells.GetSubrangeAbsolute(1, 2, 1, 7).Style = _style3;
            ws.Cells.GetSubrangeAbsolute(2, 2, 13, 2).Style = _style4;
            ws.Cells.GetSubrangeAbsolute(3, 4, 7, 4).Style = _style6;

            ws.Cells["I2"].Style = _style5;
            ws.Cells["J2"].Style = _style5;
            ws.Cells["F3"].Style = _style1;
            ws.Cells["H3"].Style = _style1;
            ws.Cells["M2"].Style = _style7;
            ws.Cells["N2"].Style = _style8;
            ws.Cells["M3"].Style = _style9;
            ws.Cells["D16"].Style = _style10;
            ws.Cells["F9"].Style = ws.Cells["F6"].Value.ToString() == "0" ? _style2 : _style1;
            ws.Cells["F10"].Style = ws.Cells["F7"].Value.ToString() == "0" ? _style2 : _style1;
            ws.Cells["F11"].Style = ws.Cells["F8"].Value.ToString() == "0" ? _style2 : _style1;
            ws.Cells["F12"].Style = ws.Cells["F9"].Value.ToString() == "0" ? _style2 : _style1;
            ws.Cells["F13"].Style = ws.Cells["F10"].Value.ToString() == "0" ? _style2 : _style1;
            ws.Cells["F14"].Style = ws.Cells["F11"].Value.ToString() == "0" ? _style2 : _style1;
            ws.Cells.GetSubrangeAbsolute(16, 2, 16, 11).Style = _style11;
            ws.Cells.GetSubrangeAbsolute(2, 8, 2, 10).Style = _style12;
            ws.Cells.GetSubrangeAbsolute(3, 6, 13, 10).Style = _style12;






        }
        private void FormatAgentCreditCell(ExcelWorksheet ws, int currRow, int count) {
            CellStyle _style1 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Left
            };
            _style1.Font = new ExcelFont {
                Name = "微軟正黑體",
                Size = 240
            };

            CellStyle _style2 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Left
            };
            _style2.FillPattern.SetSolid(Color.FromArgb(234, 234, 234));
            _style2.Font = new ExcelFont {
                Name = "微軟正黑體",
                Size = 240
            };

            CellStyle _style3 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Left
            };
            _style3.Font = new ExcelFont {
                Name = "微軟正黑體",
                Size = 240,
                Color = Color.FromArgb(151, 71, 6)

            };
            ws.Columns["C"].Cells[currRow - 1].Style = _style3;
            ws.Cells.GetSubrangeAbsolute(currRow - 1, 3, currRow - 1, 11).Style = count % 2 != 0 && count != 0 ? _style1 : _style2;
        }

        private void FormalOutstandingHeaderCell(ExcelWorksheet ws, int currRow) {
            CellStyle _style1 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _style1.Font = new ExcelFont {
                Name = "微軟正黑體",
                Weight = ExcelFont.NormalWeight,
                Size = 240
            };

            _style1.FillPattern.SetSolid(Color.FromArgb(234, 234, 234));

            ws.Columns["F"].Cells[currRow - 1].Style = _style1;
            ws.Columns["H"].Cells[currRow - 1].Style = _style1;
        }

        private void FormalOutstandingCell(ExcelWorksheet ws, int currRow) {
            CellStyle _style1 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Left
            };
            _style1.Font = new ExcelFont {
                Name = "微軟正黑體",
                Weight = ExcelFont.BoldWeight,
                Size = 240
            };

            CellStyle _style2 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _style2.FillPattern.SetSolid(Color.FromArgb(217, 217, 217));

            if (ws.Columns["F"].Cells[currRow - 1].Value.ToString() == "-") {
                _style2.Font = new ExcelFont {
                    Name = "微軟正黑體",
                    Weight = ExcelFont.BoldWeight,
                    Size = 240
                };
            } else {
                _style2.Font = new ExcelFont {
                    Name = "微軟正黑體",
                    Color = Color.FromArgb(51, 51, 255),
                    Weight = ExcelFont.BoldWeight,
                    Size = 240
                };
            }

            CellStyle _style3 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _style3.Font = new ExcelFont {
                Name = "微軟正黑體",
                Weight = ExcelFont.BoldWeight,
                Size = 240
            };

            ws.Columns["D"].Cells[currRow - 1].Style = _style1;
            ws.Columns["F"].Cells[currRow - 1].Style = _style2;
            ws.Columns["H"].Cells[currRow - 1].Style = _style3;

        }
        #endregion

        #region Format Excel Cell (Sheet 2) 

        private void SetSheet2TitleStyle(ExcelWorksheet ws) {

            CellStyle _style1 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Bottom,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _style1.Font = new ExcelFont {
                Name = "微軟正黑體",
                Size = 400,
                Weight = ExcelFont.BoldWeight,
                Color = Color.Black

            };

            CellStyle _style2 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Top,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _style2.Font = new ExcelFont {
                Name = "微軟正黑體",
                Size = 640,
                Weight = ExcelFont.BoldWeight

            };

            CellStyle _style3 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Top,
                HorizontalAlignment = HorizontalAlignmentStyle.Left
            };

            _style3.Font = new ExcelFont {
                Name = "微軟正黑體",
                Size = 320,
                Weight = ExcelFont.BoldWeight,
                Color = Color.FromArgb(112, 48, 160)
            };

            ws.Columns["G"].Width = 500;
            ws.Columns["L"].Width = 500;
            ws.Columns["Q"].Width = 500;
            ws.Columns["V"].Width = 500;

            ws.Cells.GetSubrangeAbsolute(1, 1, 2, 1).Merged = true;
            ws.Cells.GetSubrangeAbsolute(1, 7, 2, 7).Merged = true;
            ws.Cells.GetSubrangeAbsolute(2, 8, 2, 10).Merged = true;
            ws.Cells.GetSubrangeAbsolute(1, 12, 2, 12).Merged = true;
            ws.Cells.GetSubrangeAbsolute(2, 13, 2, 15).Merged = true;
            ws.Cells.GetSubrangeAbsolute(1, 17, 2, 17).Merged = true;
            ws.Cells.GetSubrangeAbsolute(2, 18, 2, 20).Merged = true;
            ws.Cells.GetSubrangeAbsolute(1, 22, 2, 22).Merged = true;
            ws.Cells.GetSubrangeAbsolute(2, 23, 2, 25).Merged = true;




            ws.Cells["B2"].Style = _style1;
            _style2.Font.Color = Color.FromArgb(204, 0, 204);
            ws.Cells["H2"].Style = _style2;
            ws.Cells["I3"].Style = _style3;
            _style2.Font.Color = Color.FromArgb(0, 112, 192);
            ws.Cells["M2"].Style = _style2;
            ws.Cells["N3"].Style = _style3;
            _style2.Font.Color = Color.FromArgb(0, 176, 80);
            ws.Cells["R2"].Style = _style2;
            ws.Cells["S3"].Style = _style3;
            _style2.Font.Color = Color.FromArgb(151, 71, 6);
            ws.Cells["W2"].Style = _style2;
            ws.Cells["X3"].Style = _style3;

        }
        private GetDtlTableColor GetDtlTableColorByType(string pType) {
            GetDtlTableColor GetDtlTableColor = new GetDtlTableColor();
            switch (pType) {
                case "I":
                    GetDtlTableColor.wColumnHeaderColor = Color.Black;
                    GetDtlTableColor.wRowColor = Color.FromArgb(238, 236, 225);
                    GetDtlTableColor.wAnnualColor = Color.Black;
                    GetDtlTableColor.wStarColumn = 1;
                    GetDtlTableColor.wEndColumn = 5;
                    break;
                case "A":
                    GetDtlTableColor.wColumnHeaderColor = Color.FromArgb(128, 100, 162);
                    GetDtlTableColor.wRowColor = Color.FromArgb(228, 223, 236);
                    GetDtlTableColor.wAnnualColor = Color.FromArgb(204, 0, 204);
                    GetDtlTableColor.wStarColumn = 7;
                    GetDtlTableColor.wEndColumn = 10;
                    break;
                case "B":
                    GetDtlTableColor.wColumnHeaderColor = Color.FromArgb(79, 129, 189);
                    GetDtlTableColor.wRowColor = Color.FromArgb(220, 230, 241);
                    GetDtlTableColor.wAnnualColor = Color.FromArgb(0, 112, 192);
                    GetDtlTableColor.wStarColumn = 12;
                    GetDtlTableColor.wEndColumn = 15;
                    break;
                case "Y":
                    GetDtlTableColor.wColumnHeaderColor = Color.FromArgb(155, 187, 89);
                    GetDtlTableColor.wRowColor = Color.FromArgb(235, 241, 222);
                    GetDtlTableColor.wAnnualColor = Color.FromArgb(0, 176, 80);
                    GetDtlTableColor.wStarColumn = 17;
                    GetDtlTableColor.wEndColumn = 20;
                    break;
                case "F":
                    GetDtlTableColor.wColumnHeaderColor = Color.FromArgb(247, 150, 70);
                    GetDtlTableColor.wRowColor = Color.FromArgb(253, 233, 217);
                    GetDtlTableColor.wAnnualColor = Color.FromArgb(151, 71, 6);
                    GetDtlTableColor.wStarColumn = 22;
                    GetDtlTableColor.wEndColumn = 25;
                    break;
            }
            return GetDtlTableColor;


        }

        private void SetDtlTableColumnHeaderStyle(ExcelWorksheet ws, int currRow) {
            //GetDtlTableColor GetDtlTableColor = GetDtlTableColorByType(pType);
            CellStyle _style1 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Left
            };
            _style1.Font = new ExcelFont {
                Name = "微軟正黑體",
                Weight = ExcelFont.BoldWeight,
                Size = 240,
                Color = Color.White,
            };
            ApplyDtlTableColumnStyle(ws, currRow, GetDtlTableColorByType("I"), _style1);
            ApplyDtlTableColumnStyle(ws, currRow, GetDtlTableColorByType("A"), _style1);
            ApplyDtlTableColumnStyle(ws, currRow, GetDtlTableColorByType("B"), _style1);
            ApplyDtlTableColumnStyle(ws, currRow, GetDtlTableColorByType("Y"), _style1);
            ApplyDtlTableColumnStyle(ws, currRow, GetDtlTableColorByType("F"), _style1);

        }

        private void ApplyDtlTableColumnStyle(ExcelWorksheet ws, int currRow, GetDtlTableColor pGetDtlTableColor, CellStyle pCellStyle) {

            pCellStyle.FillPattern.SetSolid(pGetDtlTableColor.wColumnHeaderColor);
            ws.Cells.GetSubrangeAbsolute(currRow - 1, pGetDtlTableColor.wStarColumn, currRow - 1,
                        pGetDtlTableColor.wEndColumn).Style = pCellStyle;
        }

        private void SetDtlTableRowCellStyle(ExcelWorksheet ws, int currRow, string wType,
                    bool pIsWhiteBack, bool pIsBoldWeight) {
            GetDtlTableColor GetDtlTableColor = GetDtlTableColorByType(wType);
            Color BackColor = pIsWhiteBack ? Color.White : GetDtlTableColor.wRowColor;
            Color TextColor = Color.Black;
            HorizontalAlignmentStyle _HorizontalAlignmentStyle = HorizontalAlignmentStyle.Right;

            decimal number;

            for (int i = GetDtlTableColor.wStarColumn; i <= GetDtlTableColor.wEndColumn; i++) {

                if (i == GetDtlTableColor.wStarColumn) {
                    _HorizontalAlignmentStyle = HorizontalAlignmentStyle.Left;

                    if (ws.Columns[i].Cells[currRow - 1].Value.ToString() == Lang.global_AnnualResults)
                        TextColor = GetDtlTableColor.wAnnualColor;
                } else if (decimal.TryParse(ws.Columns[i].Cells[currRow - 1].Value.ToString().Replace("%", ""), out number)) {
                    _HorizontalAlignmentStyle = HorizontalAlignmentStyle.Right;

                    if (Convert.ToDecimal(ws.Columns[i].Cells[currRow - 1].Value.ToString().Replace("%", "")) < 0) {
                        TextColor = Color.Red;
                    } else TextColor = Color.Black;

                } else {
                    TextColor = Color.Black;
                }

                CellStyle _style1 = new CellStyle {
                    VerticalAlignment = VerticalAlignmentStyle.Center,
                    HorizontalAlignment = _HorizontalAlignmentStyle
                };
                _style1.Font = new ExcelFont {
                    Name = "微軟正黑體",
                    Size = 240,
                    Color = TextColor,
                    Weight = pIsBoldWeight ? ExcelFont.BoldWeight : ExcelFont.NormalWeight

                };

                _style1.FillPattern.SetSolid(BackColor);

                ws.Columns[i].Cells[currRow - 1].Style = _style1;
                if (i == GetDtlTableColor.wEndColumn) {
                    ws.Columns[i].Width = 3500;
                } else {
                    ws.Columns[i].AutoFit();
                }
            }

        }

        private void ApplyDtlTableRowCeStyle(ExcelWorksheet ws, int currRow, GetDtlTableColor pGetDtlTableColor,
                CellStyle pCellStyle, bool pIsWhiteBack) {

            pCellStyle.FillPattern.SetSolid(pGetDtlTableColor.wColumnHeaderColor);
            ws.Cells.GetSubrangeAbsolute(currRow - 1, pGetDtlTableColor.wStarColumn, currRow - 1,
                        pGetDtlTableColor.wEndColumn).Style = pCellStyle;
        }
        #endregion
    }
}
