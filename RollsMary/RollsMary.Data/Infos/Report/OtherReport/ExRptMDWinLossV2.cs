using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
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

namespace RollsMary.Data.Infos.Report.OtherReport {
    public class ExRptMDWinLossV2 : BaseExcelReport, IExcelReport {
        public ExRptMDWinLossV2(NameValueCollection valCollect) {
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

        private int __currRow;
        public int CurrRow {
            get { return __currRow; }
            set { __currRow = value; }
        }

        public int RelativeCurrRow {
            get { return CurrRow + 1; }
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

            string _templatePath = __currDirectory + "ExcelTemplate\\RptMDWinLossFormV2.xlsx";
            int StartYear = DateTime.Now.Year;
            int EndYear = DateTime.Now.Year;

            try {
                ReportInfo _info = new ReportInfo();
                string _errMsg = string.Empty;

                //System.Diagnostics.Debug.WriteLine("-------------------------------------Jacky Check Start Load File1");
                __excel = ExcelFile.Load(_templatePath);
                //System.Diagnostics.Debug.WriteLine("-------------------------------------Jacky Check END Load File1");


                var _Task_WLInfo = Task.Run(() => _info.GetRptMDWinLossInfoV2(pAgentCodeIn, pShowSubLevel).ToList());
                var _Task_Credit = Task.Run(() => _info.GetAgentCreditV2(pAgentCodeIn).ToList());
                var _Task_MDDtl = Task.Run(() => _info.GetRptMDWinLossMthDtl(pAgentCodeIn, pShowSubLevel).ToList());
                var _Task_CreditPreset = Task.Run(() => _info.GetAgentCreditPreset_AgentCodeIn(pAgentCodeIn).ToList());
                var _Task_MDLabel = Task.Run(() => _info.GetRptMDLabel(pAgentCodeIn).ToList());
                var _Task_ContactCount = Task.Run(() => _info.GetAgentContactCount(pAgentCodeIn, "zh-tw").ToList());
                var _Task_ContactDtl = Task.Run(() => _info.GetAgentContactDtl(pAgentCodeIn, 5).ToList());
                //System.Diagnostics.Debug.WriteLine("-------------------------------------Jacky Check Start DB");
                Task.WaitAll(_Task_WLInfo, _Task_Credit, _Task_MDDtl);
                //System.Diagnostics.Debug.WriteLine("-------------------------------------Jacky Check END DB");

                List<GetRptMDWinLossInfoV2Result> LstMDInfo = _Task_WLInfo.Result;
                List<GetAgentCredit_AgentCodeIn_V2Result> LstAgentCredit = _Task_Credit.Result;
                List<GetRptMDWinLossMthDtlResult> LstMDDtl = _Task_MDDtl.Result;
                List<GetAgentCreditPreset_AgentCodeInResult> LstAgentCreditPreset = _Task_CreditPreset.Result;
                List<GetRptMDLabelResult> LstAgentLabel = _Task_MDLabel.Result;
                List<GetAgentContactCountResult> LstContactCount = _Task_ContactCount.Result;
                List<GetAgentContactDtlResult> LstContactDtl = _Task_ContactDtl.Result;

                //System.Diagnostics.Debug.WriteLine("-------------------------------------Jacky Check Start PHOTO");
                MemoryStream wPhoto = getPhoto(Convert.ToInt64(pAgentCodeIn), FileCategory.AGENT.ToString(), FileType.ID.ToString(), 20, 1);
                MemoryStream wBossPhoto = null;
                if (!string.IsNullOrEmpty(LstMDInfo[0].wMDBossCodeIn)) {
                    wBossPhoto = getPhoto(Convert.ToInt64(LstMDInfo[0].wMDBossCodeIn), FileCategory.AGENT.ToString(), FileType.PHOTO.ToString(), 20, 1);
                }

                //System.Diagnostics.Debug.WriteLine("-------------------------------------Jacky Check END PHOTO");
                StartYear = Convert.ToDateTime(LstMDInfo[0].wCreateDate.ToString()).Year;


                GenMDSheet(LstMDInfo, LstAgentCredit, LstMDDtl, LstAgentCreditPreset, LstAgentLabel, LstContactCount, LstContactDtl, wPhoto, wBossPhoto, StartYear, EndYear, __excel.Worksheets[0]);
                //System.Diagnostics.Debug.WriteLine("-------------------------------------Jacky Check END");
                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }
            return __streamArr;
        }

        private void GenMDSheet(List<GetRptMDWinLossInfoV2Result> LstMDInfo, List<GetAgentCredit_AgentCodeIn_V2Result> LstAgentCredit, List<GetRptMDWinLossMthDtlResult> LstMDDtl,
            List<GetAgentCreditPreset_AgentCodeInResult> LstAgentCreditPreset, List<GetRptMDLabelResult> LstAgentLabel, List<GetAgentContactCountResult> LstContactCount,
            List<GetAgentContactDtlResult> LstContactDtl, MemoryStream wPhoto, MemoryStream wBossPhoto, int StartYear, int EndYear, ExcelWorksheet _ws) {
            //Default Width
            _ws.Columns[0].Width = 5500;
            _ws.Columns[1].Width = 5500;
            _ws.Columns[2].Width = 5500;
            _ws.Columns[3].Width = 5500;
            _ws.Columns[4].Width = 5500;
            _ws.Columns[5].Width = 5500;
            _ws.Columns[6].Width = 5500;

            //戶口
            _ws.Cells["A1"].Value = Lang.typeAGENT_Core;
            _ws.Cells["A2"].Value = Lang.txtNationBornFrom;
            _ws.Cells["A3"].Value = Lang.global_txtBirthDay;
            _ws.Cells["A4"].Value = Lang.txtAge;
            _ws.Cells["A5"].Value = Lang.txtIDIssuedCountry2;
            _ws.Cells["A6"].Value = Lang.wAgentCreateDate;
            _ws.Cells["A7"].Value = Lang.global_txtChipTranTypeB;
            _ws.Cells["A8"].Value = Lang.txtCRMTotalCredit;
            _ws.Cells["A9"].Value = Lang.global_txtIOUTran_SO;
            _ws.Cells["A10"].Value = Lang.wMthInterest;
            _ws.Cells["A11"].Value = Lang.txtIOUFreeze;
            _ws.Cells["A12"].Value = Lang.txtTotalInterestM;
            _ws.Cells["A13"].Value = Lang.txtMDFollow;
            _ws.Cells["A14"].Value = Lang.wUpLineAgent;
            _ws.Cells["E14"].Value = Lang.wUpLineAgentName;
            _ws.Cells["A15"].Value = Lang.txtAgentCategories;

            _ws.Cells["C1"].Value = LstMDInfo[0].wAgentCode_Old.ToString();
            _ws.Cells["C2"].Value = LstMDInfo[0].wProvince.ToString();
            _ws.Cells["C3"].Value = (LstMDInfo[0].wBirthDate ?? DateTime.Now).ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY);
            _ws.Cells["C4"].Value = LstMDInfo[0].wAge.ToString();
            _ws.Cells["C5"].Value = LstMDInfo[0].wPlaceOfIssue.ToString();
            _ws.Cells["C6"].Value = (LstMDInfo[0].wCreateDate ?? DateTime.Now).ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY);
            _ws.Cells["C7"].Value = FormatAgentInfoAmount(LstMDInfo[0].wBAmount ?? 0);
            _ws.Cells["C8"].Value = FormatAgentInfoAmount(LstMDInfo[0].wCredit_SUM ?? 0);
            _ws.Cells["C9"].Value = FormatAgentInfoAmount(LstMDInfo[0].wCapitalAmt ?? 0);
            _ws.Cells["C10"].Value = FormatAgentInfoAmount(LstMDInfo[0].wMthInterestAmt ?? 0);
            _ws.Cells["C11"].Value = FormatAgentInfoAmount(LstMDInfo[0].wFreezeAmt ?? 0);
            _ws.Cells["C12"].Value = FormatAgentInfoAmount(LstMDInfo[0].wIOUPenalty ?? 0);
            _ws.Cells["C13"].Value = LstMDInfo[0].wTeamFollow.ToString();
            _ws.Cells["C14"].Value = LstMDInfo[0].wUplvlAgentCode_Display.ToString();
            _ws.Cells["E1"].Value = LstMDInfo[0].wCName.ToString();
            _ws.Cells["E2"].Value = LstMDInfo[0].wAgentType.ToString();
            _ws.Cells["F14"].Value = LstMDInfo[0].wUplvlAgentCName.ToString();

            CurrRow = 14;
            int _labelRow = 0;

            if (LstAgentLabel.Count > 0) {
                int _labelCount = 1;

                foreach (GetRptMDLabelResult _label in LstAgentLabel) {
                    CellStyle _labelStyle = new CellStyle {
                        VerticalAlignment = VerticalAlignmentStyle.Center,
                        HorizontalAlignment = HorizontalAlignmentStyle.Center,
                    };

                    _labelStyle.FillPattern.SetPattern(FillPatternStyle.Solid, ColorTranslator.FromHtml(_label.wColorA), Color.Empty);
                    _labelStyle.Borders.SetBorders(MultipleBorders.Outside, Color.White, LineStyle.Thin);

                    _labelStyle.Font = new ExcelFont {
                        Name = "微軟正黑體",
                        Weight = ExcelFont.BoldWeight,
                        Size = 360,
                        Color = System.Drawing.ColorTranslator.FromHtml(_label.wTextColor)
                    };

                    _ws.Cells[CurrRow + _labelRow, _labelCount + 1].Value = _label.wTitle.ToString();
                    _ws.Cells[CurrRow + _labelRow, _labelCount + 1].Style = _labelStyle;

                    if (_labelCount % 5 == 0) {
                        _labelRow++;
                        _labelCount = 0;
                    }
                    _labelCount++;
                }

                //Fill Empty Cell
                if (_labelCount != 1) {
                    for (int i = _labelCount; i <= 5; i++) {
                        //淺紫
                        CellStyle _dtlStyle1 = new CellStyle {
                            VerticalAlignment = VerticalAlignmentStyle.Center,
                            HorizontalAlignment = HorizontalAlignmentStyle.Center
                        };
                        _dtlStyle1.Font = new ExcelFont {
                            Name = "微軟正黑體",
                            Size = 360,
                            Weight = ExcelFont.BoldWeight,
                            Color = Color.FromArgb(153, 51, 0)
                        };

                        _dtlStyle1.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(204, 192, 218), Color.Empty);
                        _dtlStyle1.Borders.SetBorders(MultipleBorders.Outside, Color.White, LineStyle.Thin);
                        _ws.Cells[CurrRow + _labelRow, i + 1].Style = _dtlStyle1;
                    }
                }
            }

            if (wPhoto != null)
                _ws.Pictures.Add(wPhoto, PositioningMode.FreeFloating,
                new AnchorCell(_ws.Columns["E"], _ws.Rows[1], 100000, 50000), 430, 240,
                ExcelPictureFormat.Jpeg);

            FormatAgentInfoCell(_ws, _labelRow);

            CurrRow += _labelRow;

            //幕後老闆資料
            CurrRow += 2;
            int _MDBossFirstRow = CurrRow;

            _ws.Cells["A" + RelativeCurrRow].Value = Lang.txt_RptMDBossInfo;
            CurrRow++;
            _ws.Cells["A" + RelativeCurrRow].Value = Lang.global_txtName;
            _ws.Cells["C" + RelativeCurrRow].Value = LstMDInfo[0].wMDBossName;

            if (wBossPhoto != null)
                _ws.Pictures.Add(wBossPhoto, PositioningMode.FreeFloating,
                new AnchorCell(_ws.Columns["E"], _ws.Rows[RelativeCurrRow], 100000, 50000), 430, 180,
                ExcelPictureFormat.Jpeg);
            CurrRow++;
            _ws.Cells["A" + RelativeCurrRow].Value = Lang.global_txtBirthDay;
            _ws.Cells["C" + RelativeCurrRow].Value = (LstMDInfo[0].wMDBossBirthDate ?? DateTime.Now).ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY);
            CurrRow++;
            _ws.Cells["A" + RelativeCurrRow].Value = Lang.txtAge;
            _ws.Cells["C" + RelativeCurrRow].Value = LstMDInfo[0].wMDBossAge;

            //Add Rows For Photo space
            CurrRow += 6;

            FormatAgentMDBOSSCell(_ws, _MDBossFirstRow);

            //還款方案
            CurrRow += 2;
            int _solutionFirstRow = CurrRow;

            _ws.Cells["A" + RelativeCurrRow].Value = Lang.wDate;
            _ws.Cells["C" + RelativeCurrRow].Value = Lang.global_txtPaymentMethod;
            CurrRow++;
            _ws.Cells["A" + RelativeCurrRow].Value = (LstMDInfo[0].wBackDate ?? DateTime.Now).ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY);
            _ws.Cells["C" + RelativeCurrRow].Value = LstMDInfo[0].wSolution;

            FormatAgentSolution(_ws, _solutionFirstRow);

            //接觸總計
            CurrRow += 2;
            int _contactSummaryFirstRow = CurrRow;
            int _contactCol = 1;
            int _totalContactCount = LstContactCount.Sum(c => (int)c.wConactCount);

            _ws.Cells["A" + RelativeCurrRow].Value = Lang.txtCRMContactCnt;
            _ws.Cells["A" + (RelativeCurrRow + 1)].Value = _totalContactCount;

            foreach (GetAgentContactCountResult c in LstContactCount) {
                _ws.Cells[CurrRow, _contactCol].Value = c.wTitle;
                _ws.Cells[CurrRow + 1, _contactCol].Value = string.Format("{0}({1:P0})", c.wConactCount, _totalContactCount == 0 ? 0 : ((decimal)c.wConactCount / _totalContactCount));
                _contactCol++;
            }

            CurrRow += 1; //Add back CurrRow

            FormatContactCount(_ws, _contactSummaryFirstRow);

            //最後五次接觸
            CurrRow += 2;
            int _contactDtlFirstRow = CurrRow;

            _ws.Cells["A" + RelativeCurrRow].Value = Lang.txtContactDate;
            _ws.Cells["B" + RelativeCurrRow].Value = Lang.wContactTypeName;
            _ws.Cells["C" + RelativeCurrRow].Value = Lang.wContent;
            _ws.Cells["G" + RelativeCurrRow].Value = Lang.txtOwner;

            if (LstContactDtl.Count > 0) {
                foreach (GetAgentContactDtlResult c in LstContactDtl) {
                    CurrRow++;
                    _ws.Cells["A" + RelativeCurrRow].Value = c.wContentDate.ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY); ;
                    _ws.Cells["B" + RelativeCurrRow].Value = c.wContactTypeName;
                    _ws.Cells["C" + RelativeCurrRow].Value = c.wContent;
                    _ws.Cells["G" + RelativeCurrRow].Value = c.wFollowCName;
                }
            }

            FormatContactDtl(_ws, _contactDtlFirstRow);
            //批額歷史
            CurrRow += 2;
            int _creditFirstRow = CurrRow;

            _ws.Cells["A" + RelativeCurrRow].Value = Lang.wCreditDate;
            _ws.Cells["B" + RelativeCurrRow].Value = Lang.wCurrCode;
            _ws.Cells["C" + RelativeCurrRow].Value = Lang.wCurrCode;

            //Get First Credit Tran Date of each CurrCode
            List<GetAgentCredit_AgentCodeIn_V2Result> _firstCreditLst = LstAgentCredit.GroupBy(g => new { g.wCurrCode }).Select(g => g.LastOrDefault())
                                                                                        .Select(s => new GetAgentCredit_AgentCodeIn_V2Result() { RowID = s.RowID, wCurrCode = s.wCurrCode }).ToList();

            foreach (GetAgentCredit_AgentCodeIn_V2Result c in LstAgentCredit) {
                CurrRow++;
                _ws.Cells["A" + RelativeCurrRow].Value = (c.wUpdDt ?? (DateTime)c.wSetAmtDate).ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY);
                _ws.Cells["B" + RelativeCurrRow].Value = c.wCurrCode;
                string _dtl = string.Empty;
                _dtl = c.wCreditAmt != 0 ? _dtl += string.Format("{0}:{1} | ", Lang.wCreditAmt_10k, FormatAgentCredit((decimal)c.wCreditAmt)) : _dtl;
                _dtl = c.wCreditCapitalAmt != 0 ? _dtl += string.Format("{0}:{1} | ", Lang.txtShowUCredit_Share, FormatAgentCredit((decimal)c.wCreditCapitalAmt)) : _dtl;
                _dtl = c.wCapitalAmt != 0 ? _dtl += string.Format("{0}:{1} | ", Lang.wCapitalAmt, FormatAgentCredit((decimal)c.wCapitalAmt)) : _dtl;
                _dtl = c.wForeignCapitalAmt != 0 ? _dtl += string.Format("{0}:{1} | ", Lang.wForeignCapitalAmt, FormatAgentCredit((decimal)c.wForeignCapitalAmt)) : _dtl;
                _dtl = c.wMthInterestAmt != 0 ? _dtl += string.Format("{0}:{1} | ", Lang.wMthInterestAmt, FormatAgentCredit((decimal)c.wMthInterestAmt)) : _dtl;
                _dtl = c.wMasterCasinoCreditAmt != 0 ? _dtl += string.Format("{0}:{1} | ", Lang.txtMasterCasinoCreditAmt, FormatAgentCredit((decimal)c.wMasterCasinoCreditAmt)) : _dtl;
                _dtl = c.wCashLoanAmt != 0 ? _dtl += string.Format("{0}:{1} | ", Lang.txtCashLoanAmt, FormatAgentCredit((decimal)c.wCashLoanAmt)) : _dtl;

                if (_firstCreditLst.Any(f => f.RowID == c.RowID))
                    _dtl += string.Format("{0} | ", Lang.txtFirst);

                if (!string.IsNullOrEmpty(_dtl))
                    _ws.Cells["C" + RelativeCurrRow].Value = _dtl.Remove(_dtl.LastIndexOf("|"));
            }

            FormatAgentCreditCell(_ws, _creditFirstRow);

            //臨時批額
            CurrRow += 2;
            int _creditPresetFirstRow = CurrRow;

            _ws.Cells["A" + RelativeCurrRow].Value = Lang.SMS_CREDIT_PRESET;
            _ws.Cells["B" + RelativeCurrRow].Value = Lang.wCurrCode;
            _ws.Cells["C" + RelativeCurrRow].Value = Lang.txtStartdate;
            _ws.Cells["D" + RelativeCurrRow].Value = Lang.txtEnddate;
            _ws.Cells["E" + RelativeCurrRow].Value = Lang.txtType;
            _ws.Cells["F" + RelativeCurrRow].Value = Lang.global_txtAmount10k;

            if (LstAgentCreditPreset.Count > 0) {
                int _pcount = 1;

                foreach (GetAgentCreditPreset_AgentCodeInResult p in LstAgentCreditPreset) {
                    CurrRow++;
                    _pcount++;

                    _ws.Cells["A" + RelativeCurrRow].Value = _pcount;
                    _ws.Cells["B" + RelativeCurrRow].Value = p.wCurrCode;
                    _ws.Cells["C" + RelativeCurrRow].Value = (p.wCreditStartDate ?? DateTime.Now).ToString(ConstantString.STR_DATE_DAY_MONTH_YEAR);
                    _ws.Cells["D" + RelativeCurrRow].Value = (p.wCreditEndDate ?? DateTime.Now).ToString(ConstantString.STR_DATE_DAY_MONTH_YEAR);
                    _ws.Cells["E" + RelativeCurrRow].Value = p.wRemark;
                    _ws.Cells["F" + RelativeCurrRow].Value = FormatAgentCredit(p.wCreditCapitalAmt ?? 0);
                }
            }

            FormatAgentCreditPresetCell(_ws, _creditPresetFirstRow);

            //總已簽額, 已簽M(萬), 已簽海外(萬), 已簽營運(萬) & (未過期)
            CurrRow += 2;
            int _creditSummaryRow = CurrRow;

            _ws.Cells["C" + RelativeCurrRow].Value = Lang.global_txtTotalAmount;
            _ws.Cells["F" + RelativeCurrRow].Value = Lang.wOverdue;

            CurrRow++;
            _ws.Cells["A" + RelativeCurrRow].Value = Lang.wRealOutstanding_M;
            _ws.Cells["C" + RelativeCurrRow].Value = FormatAgentInfoAmount(LstMDInfo[0].wOutstanding_M ?? 0);
            _ws.Cells["F" + RelativeCurrRow].Value = FormatAgentInfoAmount(LstMDInfo[0].wOutstanding_M_OD ?? 0);

            CurrRow++;
            _ws.Cells["A" + RelativeCurrRow].Value = Lang.wRealOutstanding_F;
            _ws.Cells["C" + RelativeCurrRow].Value = FormatAgentInfoAmount(LstMDInfo[0].wOutstanding_F ?? 0);
            _ws.Cells["F" + RelativeCurrRow].Value = FormatAgentInfoAmount(LstMDInfo[0].wOutstanding_F_OD ?? 0);

            CurrRow++;
            _ws.Cells["A" + RelativeCurrRow].Value = Lang.wRealOutstanding_Y;
            _ws.Cells["C" + RelativeCurrRow].Value = FormatAgentInfoAmount(LstMDInfo[0].wOutstanding_Y ?? 0);
            _ws.Cells["F" + RelativeCurrRow].Value = FormatAgentInfoAmount(LstMDInfo[0].wOutstanding_Y_OD ?? 0);

            CurrRow++;
            _ws.Cells["A" + RelativeCurrRow].Value = Lang.wRealOutstanding_SUM + "(" + Lang.txtAcc + ")";
            _ws.Cells["C" + RelativeCurrRow].Value = FormatAgentInfoAmount(LstMDInfo[0].wOutstanding_SUM ?? 0);
            _ws.Cells["F" + RelativeCurrRow].Value = FormatAgentInfoAmount(LstMDInfo[0].wOutstanding_SUM_OD ?? 0);

            CurrRow++;
            _ws.Cells["A" + RelativeCurrRow].Value = Lang.wRealOutstanding_SUM + "(" + Lang.txtULAcc + ")";
            _ws.Cells["C" + RelativeCurrRow].Value = FormatAgentInfoAmount(LstMDInfo[0].wULOutstanding_SUM ?? 0);
            _ws.Cells["F" + RelativeCurrRow].Value = FormatAgentInfoAmount(LstMDInfo[0].wULOutstanding_SUM_OD ?? 0);

            CurrRow++;
            _ws.Cells["A" + RelativeCurrRow].Value = Lang.wRealOutstanding_SUM + "(" + Lang.txtULAcc + ")";
            _ws.Cells["C" + RelativeCurrRow].Value = FormatAgentInfoAmount((LstMDInfo[0].wOutstanding_SUM + LstMDInfo[0].wULOutstanding_SUM) ?? 0);
            _ws.Cells["F" + RelativeCurrRow].Value = FormatAgentInfoAmount((LstMDInfo[0].wOutstanding_SUM_OD + LstMDInfo[0].wULOutstanding_SUM_OD) ?? 0);

            FormatCreditSummaryCell(_ws, _creditSummaryRow);

            //WinLossDtl
            while (EndYear >= StartYear) {
                CurrRow += 2;

                //Header
                _ws.Cells["A" + RelativeCurrRow].Value = EndYear.ToString();
                CurrRow++;
                //Info
                _ws.Cells["B" + RelativeCurrRow].Value = "Info";
                CurrRow++;
                _ws.Cells["B" + RelativeCurrRow].Value = Lang.txtPlaceCnt;
                _ws.Cells["C" + RelativeCurrRow].Value = Lang.txtMaxCustCapital;
                _ws.Cells["E" + RelativeCurrRow].Value = Lang.txtOverDue;
                _ws.Cells["F" + RelativeCurrRow].Value = Lang.global_CashReturnM;
                for (int i = 0; i < 12; i++) {
                    CurrRow++;
                    bool isWhiteBack = i == 0 || i % 2 == 0 ? false : true;
                    string MthValue = String.Format("{0}{1}", i + 1, Lang.global_txtMonth);
                    string YearMth_Text = String.Format("{0}{1}", EndYear, getMthText(i + 1));
                    setDtlValueToCell(_ws, RelativeCurrRow, "I", MthValue, getDtlAmountValue(LstMDDtl, "I", YearMth_Text));
                    setDtlValueCellStyle(_ws, "I", 0, 6);
                }
                CurrRow++;
                setDtlValueToCell(_ws, RelativeCurrRow, "I", Lang.global_AnnualResults, GetTotalAmount(LstMDDtl, EndYear.ToString(), "I"));
                setDtlValueCellHeaderStyle(_ws, "I");
                //A & B
                CurrRow++;
                _ws.Cells["B" + RelativeCurrRow].Value = Lang.txtANumber;
                _ws.Cells["E" + RelativeCurrRow].Value = Lang.txtBNumber;
                CurrRow++;
                _ws.Cells["B" + RelativeCurrRow].Value = Lang.typeROLLING_Core;
                _ws.Cells["C" + RelativeCurrRow].Value = Lang.global_txtWinLoss;
                _ws.Cells["D" + RelativeCurrRow].Value = Lang.global_WinLossPercertage;
                _ws.Cells["E" + RelativeCurrRow].Value = Lang.typeROLLING_Core;
                _ws.Cells["F" + RelativeCurrRow].Value = Lang.global_txtWinLoss;
                _ws.Cells["G" + RelativeCurrRow].Value = Lang.global_WinLossPercertage;
                for (int i = 0; i < 12; i++) {
                    CurrRow++;
                    string MthValue = String.Format("{0}{1}", i + 1, Lang.global_txtMonth);
                    string YearMth_Text = String.Format("{0}{1}", EndYear, getMthText(i + 1));
                    setDtlValueToCell(_ws, RelativeCurrRow, "A", MthValue, getDtlAmountValue(LstMDDtl, "A", YearMth_Text));
                    setDtlValueToCell(_ws, RelativeCurrRow, "B", MthValue, getDtlAmountValue(LstMDDtl, "B", YearMth_Text));
                    setDtlValueCellStyle(_ws, "A", 0, 3);
                    setDtlValueCellStyle(_ws, "B", 4, 6);
                }
                CurrRow++;
                setDtlValueToCell(_ws, RelativeCurrRow, "A", Lang.global_AnnualResults, GetTotalAmount(LstMDDtl, EndYear.ToString(), "A"));
                setDtlValueToCell(_ws, RelativeCurrRow, "B", Lang.global_AnnualResults, GetTotalAmount(LstMDDtl, EndYear.ToString(), "B"));
                setDtlValueCellHeaderStyle(_ws, "A");
                setDtlValueCellHeaderStyle(_ws, "B");
                //O & F
                CurrRow++;
                _ws.Cells["B" + RelativeCurrRow].Value = Lang.txtOperating;
                _ws.Cells["E" + RelativeCurrRow].Value = Lang.typeFOREIGN_Core;
                CurrRow++;
                _ws.Cells["B" + RelativeCurrRow].Value = Lang.typeROLLING_Core;
                _ws.Cells["C" + RelativeCurrRow].Value = Lang.global_txtWinLoss;
                _ws.Cells["D" + RelativeCurrRow].Value = Lang.global_WinLossPercertage;
                _ws.Cells["E" + RelativeCurrRow].Value = Lang.typeROLLING_Core;
                _ws.Cells["F" + RelativeCurrRow].Value = Lang.global_txtWinLoss;
                _ws.Cells["G" + RelativeCurrRow].Value = Lang.global_WinLossPercertage;
                for (int i = 0; i < 12; i++) {
                    CurrRow++;
                    string MthValue = String.Format("{0}{1}", i + 1, Lang.global_txtMonth);
                    string YearMth_Text = String.Format("{0}{1}", EndYear, getMthText(i + 1));
                    setDtlValueToCell(_ws, RelativeCurrRow, "F", MthValue, getDtlAmountValue(LstMDDtl, "F", YearMth_Text));
                    setDtlValueToCell(_ws, RelativeCurrRow, "Y", MthValue, getDtlAmountValue(LstMDDtl, "Y", YearMth_Text));
                    setDtlValueCellStyle(_ws, "F", 0, 3);
                    setDtlValueCellStyle(_ws, "Y", 4, 6);
                }
                CurrRow++;
                setDtlValueToCell(_ws, RelativeCurrRow, "F", Lang.global_AnnualResults, GetTotalAmount(LstMDDtl, EndYear.ToString(), "F"));
                setDtlValueToCell(_ws, RelativeCurrRow, "Y", Lang.global_AnnualResults, GetTotalAmount(LstMDDtl, EndYear.ToString(), "Y"));
                setDtlValueCellHeaderStyle(_ws, "F");
                setDtlValueCellHeaderStyle(_ws, "Y");
                EndYear--;
            }
        }

        private void FormatAgentInfoCell(ExcelWorksheet ws, int _labelRow) {
            //淺紫
            CellStyle _dtlStyle1 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _dtlStyle1.Font = new ExcelFont {
                Name = "微軟正黑體",
                Size = 360,
                Weight = ExcelFont.BoldWeight,
                Color = Color.FromArgb(153, 51, 0)
            };

            _dtlStyle1.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(204, 192, 218), Color.Empty);
            _dtlStyle1.Borders.SetBorders(MultipleBorders.Outside, Color.White, LineStyle.Thin);

            //深紫
            CellStyle _dtlStyle2 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _dtlStyle2.Font = new ExcelFont {
                Name = "微軟正黑體",
                Size = 360,
                Weight = ExcelFont.BoldWeight,
                Color = Color.FromArgb(153, 51, 0)
            };

            _dtlStyle2.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(177, 160, 199), Color.Empty);
            _dtlStyle2.Borders.SetBorders(MultipleBorders.Outside, Color.White, LineStyle.Thin);

            //標題
            CellStyle _titleStyle = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _titleStyle.Font = new ExcelFont {
                Name = "微軟正黑體",
                Size = 440,
                Weight = ExcelFont.BoldWeight,
                Color = Color.White
            };

            _titleStyle.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(96, 73, 122), Color.Empty);
            _titleStyle.Borders.SetBorders(MultipleBorders.Outside, Color.White, LineStyle.Thin);

            //Merge Cell (A,B)
            for (int i = 0; i <= CurrRow + _labelRow; i++) {
                ws.Cells.GetSubrangeAbsolute(i, 0, i, 1).Merged = true;
            }
            //Merge Cell (C,D)
            for (int i = 0; i < CurrRow; i++) {
                ws.Cells.GetSubrangeAbsolute(i, 2, i, 3).Merged = true;
            }
            //Merge Cell (E,F,G)
            //Speical case for 上線名稱
            ws.Cells.GetSubrangeAbsolute(CurrRow - 1, 5, CurrRow - 1, 6).Merged = true;

            for (int i = 0; i < CurrRow - 1; i++) {
                ws.Cells.GetSubrangeAbsolute(i, 4, i, 6).Merged = true;
            }

            //Cell Style
            ws.Cells["A1"].Style = _titleStyle;
            ws.Cells["C1"].Style = _titleStyle;
            ws.Cells["E1"].Style = _titleStyle;
            for (int i = 2; i <= CurrRow; i++) {
                ws.Cells["A" + i].Style = i % 2 == 0 ? _dtlStyle1 : _dtlStyle2;
                ws.Cells["C" + i].Style = i % 2 == 0 ? _dtlStyle1 : _dtlStyle2;
                ws.Cells["E" + i].Style = i % 2 == 0 ? _dtlStyle1 : _dtlStyle2;
            }
            for (int i = CurrRow; i <= CurrRow + _labelRow; i++) {
                ws.Cells["A" + (i + 1)].Style = _dtlStyle1;
            }

            //Speical case for 上線名稱
            ws.Cells["F" + CurrRow].Style = _dtlStyle1;
        }

        private void FormatAgentMDBOSSCell(ExcelWorksheet ws, int _MDBossFirstRow) {
            int _MDBossFirstRelateiveRow = _MDBossFirstRow + 1;

            //淺藍
            CellStyle _dtlStyle1 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _dtlStyle1.Font = new ExcelFont {
                Name = "微軟正黑體",
                Size = 360,
                Weight = ExcelFont.BoldWeight,
                Color = Color.FromArgb(153, 51, 0)
            };

            _dtlStyle1.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(220, 230, 241), Color.Empty);
            _dtlStyle1.Borders.SetBorders(MultipleBorders.Outside, Color.White, LineStyle.Thin);

            //深藍
            CellStyle _dtlStyle2 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _dtlStyle2.Font = new ExcelFont {
                Name = "微軟正黑體",
                Size = 360,
                Weight = ExcelFont.BoldWeight,
                Color = Color.FromArgb(153, 51, 0)
            };

            _dtlStyle2.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(184, 204, 228), Color.Empty);
            _dtlStyle2.Borders.SetBorders(MultipleBorders.Outside, Color.White, LineStyle.Thin);

            //標題
            CellStyle _titleStyle = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _titleStyle.Font = new ExcelFont {
                Name = "微軟正黑體",
                Size = 440,
                Weight = ExcelFont.BoldWeight,
                Color = Color.White
            };

            _titleStyle.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(49, 134, 155), Color.Empty);
            _titleStyle.Borders.SetBorders(MultipleBorders.Outside, Color.White, LineStyle.Thin);

            //Header Merge
            ws.Cells.GetSubrangeAbsolute(_MDBossFirstRow, 0, _MDBossFirstRow, 6).Merged = true;

            //Merge Detail Cell
            for (int i = _MDBossFirstRow + 1; i <= CurrRow; i++) {
                ws.Cells.GetSubrangeAbsolute(i, 0, i, 1).Merged = true;
                ws.Cells.GetSubrangeAbsolute(i, 2, i, 3).Merged = true;
                ws.Cells.GetSubrangeAbsolute(i, 4, i, 6).Merged = true;
            }

            //Cell Style
            ws.Cells["A" + _MDBossFirstRelateiveRow].Style = _titleStyle;
            for (int i = _MDBossFirstRelateiveRow + 1; i <= RelativeCurrRow; i++) {
                ws.Cells["A" + i].Style = i % 2 == 0 ? _dtlStyle1 : _dtlStyle2;
                ws.Cells["C" + i].Style = i % 2 == 0 ? _dtlStyle1 : _dtlStyle2;
                ws.Cells["E" + i].Style = i % 2 == 0 ? _dtlStyle1 : _dtlStyle2;
            }
        }

        private void FormatAgentSolution(ExcelWorksheet ws, int _solutionFirstRow) {
            int _solutionRelateiveFirstRow = _solutionFirstRow + 1;

            //內容
            CellStyle _dtlStyle = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _dtlStyle.Font = new ExcelFont {
                Name = "微軟正黑體",
                Size = 360,
                Weight = ExcelFont.BoldWeight,
                Color = Color.FromArgb(153, 51, 0)
            };

            _dtlStyle.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(242, 220, 219), Color.Empty);
            _dtlStyle.Borders.SetBorders(MultipleBorders.Outside, Color.White, LineStyle.Thin);

            //標題
            CellStyle _titleStyle = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _titleStyle.Font = new ExcelFont {
                Name = "微軟正黑體",
                Size = 440,
                Weight = ExcelFont.BoldWeight,
                Color = Color.White
            };

            _titleStyle.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(218, 150, 148), Color.Empty);
            _titleStyle.Borders.SetBorders(MultipleBorders.Outside, Color.White, LineStyle.Thin);

            //Merge Cell
            for (int i = _solutionFirstRow; i <= CurrRow; i++) {
                ws.Cells.GetSubrangeAbsolute(i, 0, i, 1).Merged = true;
                ws.Cells.GetSubrangeAbsolute(i, 2, i, 6).Merged = true;
            }

            //Cell Style
            ws.Cells["A" + _solutionRelateiveFirstRow].Style = _titleStyle;
            ws.Cells["A" + RelativeCurrRow].Style = _dtlStyle;
            ws.Cells["C" + _solutionRelateiveFirstRow].Style = _titleStyle;
            ws.Cells["C" + RelativeCurrRow].Style = _dtlStyle;
        }

        private void FormatContactCount(ExcelWorksheet ws, int _contactSummaryFirstRow) {
            int _contactSummaryRelateiveFirstRow = _contactSummaryFirstRow + 1;

            //內容
            CellStyle _dtlStyle = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _dtlStyle.Font = new ExcelFont {
                Name = "微軟正黑體",
                Size = 360,
                Weight = ExcelFont.BoldWeight,
                Color = Color.FromArgb(153, 51, 0)
            };

            _dtlStyle.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(228, 223, 236), Color.Empty);
            _dtlStyle.Borders.SetBorders(MultipleBorders.Outside, Color.White, LineStyle.Thin);

            //標題
            CellStyle _titleStyle = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _titleStyle.Font = new ExcelFont {
                Name = "微軟正黑體",
                Size = 440,
                Weight = ExcelFont.BoldWeight,
                Color = Color.White
            };

            _titleStyle.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(177, 160, 199), Color.Empty);
            _titleStyle.Borders.SetBorders(MultipleBorders.Outside, Color.White, LineStyle.Thin);

            //HeaderCell Style
            ws.Cells["A" + _contactSummaryRelateiveFirstRow].Style = _titleStyle;
            ws.Cells["B" + _contactSummaryRelateiveFirstRow].Style = _titleStyle;
            ws.Cells["C" + _contactSummaryRelateiveFirstRow].Style = _titleStyle;
            ws.Cells["D" + _contactSummaryRelateiveFirstRow].Style = _titleStyle;
            ws.Cells["E" + _contactSummaryRelateiveFirstRow].Style = _titleStyle;
            ws.Cells["F" + _contactSummaryRelateiveFirstRow].Style = _titleStyle;
            ws.Cells["G" + _contactSummaryRelateiveFirstRow].Style = _titleStyle;

            //Detail Cell Style
            ws.Cells["A" + RelativeCurrRow].Style = _dtlStyle;
            ws.Cells["B" + RelativeCurrRow].Style = _dtlStyle;
            ws.Cells["C" + RelativeCurrRow].Style = _dtlStyle;
            ws.Cells["D" + RelativeCurrRow].Style = _dtlStyle;
            ws.Cells["E" + RelativeCurrRow].Style = _dtlStyle;
            ws.Cells["F" + RelativeCurrRow].Style = _dtlStyle;
            ws.Cells["G" + RelativeCurrRow].Style = _dtlStyle;
        }

        private void FormatContactDtl(ExcelWorksheet ws, int _contactDtlFirstRow) {
            int _contactDtlFirstRelateiveRow = _contactDtlFirstRow + 1;

            //淺藍
            CellStyle _dtlStyle1 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _dtlStyle1.Font = new ExcelFont {
                Name = "微軟正黑體",
                Size = 360,
                Weight = ExcelFont.BoldWeight,
                Color = Color.FromArgb(153, 51, 0)
            };

            _dtlStyle1.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(197, 217, 241), Color.Empty);
            _dtlStyle1.Borders.SetBorders(MultipleBorders.Outside, Color.White, LineStyle.Thin);

            //深藍
            CellStyle _dtlStyle2 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _dtlStyle2.Font = new ExcelFont {
                Name = "微軟正黑體",
                Size = 360,
                Weight = ExcelFont.BoldWeight,
                Color = Color.FromArgb(153, 51, 0)
            };

            _dtlStyle2.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(141, 180, 226), Color.Empty);
            _dtlStyle2.Borders.SetBorders(MultipleBorders.Outside, Color.White, LineStyle.Thin);

            //標題
            CellStyle _titleStyle = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _titleStyle.Font = new ExcelFont {
                Name = "微軟正黑體",
                Size = 440,
                Weight = ExcelFont.BoldWeight,
                Color = Color.White
            };

            _titleStyle.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(83, 141, 213), Color.Empty);
            _titleStyle.Borders.SetBorders(MultipleBorders.Outside, Color.White, LineStyle.Thin);

            //Merge Cell
            for (int i = _contactDtlFirstRow; i <= CurrRow; i++) {
                ws.Cells.GetSubrangeAbsolute(i, 2, i, 5).Merged = true;
            }

            //Cell Style
            ws.Cells["A" + _contactDtlFirstRelateiveRow].Style = _titleStyle;
            ws.Cells["B" + _contactDtlFirstRelateiveRow].Style = _titleStyle;
            ws.Cells["C" + _contactDtlFirstRelateiveRow].Style = _titleStyle;
            ws.Cells["G" + _contactDtlFirstRelateiveRow].Style = _titleStyle;
            for (int i = _contactDtlFirstRelateiveRow + 1; i <= RelativeCurrRow; i++) {
                ws.Cells["A" + i].Style = i % 2 == 0 ? _dtlStyle1 : _dtlStyle2;
                ws.Cells["B" + i].Style = i % 2 == 0 ? _dtlStyle1 : _dtlStyle2;
                ws.Cells["C" + i].Style = i % 2 == 0 ? _dtlStyle1 : _dtlStyle2;
                ws.Cells["G" + i].Style = i % 2 == 0 ? _dtlStyle1 : _dtlStyle2;
            }
        }

        private void FormatAgentCreditCell(ExcelWorksheet ws, int _creditFirstRow) {
            int _creditFirstRelateiveRow = _creditFirstRow + 1;

            //淺藍
            CellStyle _dtlStyle1 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _dtlStyle1.Font = new ExcelFont {
                Name = "微軟正黑體",
                Size = 360,
                Weight = ExcelFont.BoldWeight,
                Color = Color.FromArgb(153, 51, 0)
            };

            _dtlStyle1.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(220, 230, 241), Color.Empty);
            _dtlStyle1.Borders.SetBorders(MultipleBorders.Outside, Color.White, LineStyle.Thin);

            //深藍
            CellStyle _dtlStyle2 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _dtlStyle2.Font = new ExcelFont {
                Name = "微軟正黑體",
                Size = 360,
                Weight = ExcelFont.BoldWeight,
                Color = Color.FromArgb(153, 51, 0)
            };

            _dtlStyle2.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(184, 204, 228), Color.Empty);
            _dtlStyle2.Borders.SetBorders(MultipleBorders.Outside, Color.White, LineStyle.Thin);

            //標題
            CellStyle _titleStyle = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _titleStyle.Font = new ExcelFont {
                Name = "微軟正黑體",
                Size = 440,
                Weight = ExcelFont.BoldWeight,
                Color = Color.White
            };

            _titleStyle.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(31, 73, 125), Color.Empty);
            _titleStyle.Borders.SetBorders(MultipleBorders.Outside, Color.White, LineStyle.Thin);

            //Merge Cell
            for (int i = _creditFirstRow; i <= CurrRow; i++) {
                ws.Cells.GetSubrangeAbsolute(i, 2, i, 6).Merged = true;
            }

            //Cell Style
            ws.Cells["A" + _creditFirstRelateiveRow].Style = _titleStyle;
            ws.Cells["B" + _creditFirstRelateiveRow].Style = _titleStyle;
            ws.Cells["C" + _creditFirstRelateiveRow].Style = _titleStyle;
            for (int i = _creditFirstRelateiveRow + 1; i <= RelativeCurrRow; i++) {
                ws.Cells["A" + i].Style = i % 2 == 0 ? _dtlStyle1 : _dtlStyle2;
                ws.Cells["B" + i].Style = i % 2 == 0 ? _dtlStyle1 : _dtlStyle2;
                ws.Cells["C" + i].Style = i % 2 == 0 ? _dtlStyle1 : _dtlStyle2;
                ws.Cells["C" + i].Style.HorizontalAlignment = HorizontalAlignmentStyle.Left;
            }
        }

        private void FormatAgentCreditPresetCell(ExcelWorksheet ws, int _creditPresetFirstRow) {
            int _creditPresetFirstRelateiveRow = _creditPresetFirstRow + 1;

            //淺橙
            CellStyle _dtlStyle1 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _dtlStyle1.Font = new ExcelFont {
                Name = "微軟正黑體",
                Size = 360,
                Weight = ExcelFont.BoldWeight,
                Color = Color.FromArgb(153, 51, 0)
            };

            _dtlStyle1.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(253, 233, 217), Color.Empty);
            _dtlStyle1.Borders.SetBorders(MultipleBorders.Outside, Color.White, LineStyle.Thin);

            //深橙
            CellStyle _dtlStyle2 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _dtlStyle2.Font = new ExcelFont {
                Name = "微軟正黑體",
                Size = 360,
                Weight = ExcelFont.BoldWeight,
                Color = Color.FromArgb(153, 51, 0)
            };

            _dtlStyle2.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(252, 213, 180), Color.Empty);
            _dtlStyle2.Borders.SetBorders(MultipleBorders.Outside, Color.White, LineStyle.Thin);

            //標題
            CellStyle _titleStyle = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _titleStyle.Font = new ExcelFont {
                Name = "微軟正黑體",
                Size = 440,
                Weight = ExcelFont.BoldWeight,
                Color = Color.White
            };

            _titleStyle.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(226, 107, 10), Color.Empty);
            _titleStyle.Borders.SetBorders(MultipleBorders.Outside, Color.White, LineStyle.Thin);

            //Merge Cell
            for (int i = _creditPresetFirstRow; i <= CurrRow; i++) {
                ws.Cells.GetSubrangeAbsolute(i, 5, i, 6).Merged = true;
            }

            //Cell Style
            ws.Cells["A" + _creditPresetFirstRelateiveRow].Style = _titleStyle;
            ws.Cells["B" + _creditPresetFirstRelateiveRow].Style = _titleStyle;
            ws.Cells["C" + _creditPresetFirstRelateiveRow].Style = _titleStyle;
            ws.Cells["D" + _creditPresetFirstRelateiveRow].Style = _titleStyle;
            ws.Cells["E" + _creditPresetFirstRelateiveRow].Style = _titleStyle;
            ws.Cells["F" + _creditPresetFirstRelateiveRow].Style = _titleStyle;
            for (int i = _creditPresetFirstRelateiveRow + 1; i <= RelativeCurrRow; i++) {
                ws.Cells["A" + i].Style = i % 2 == 0 ? _dtlStyle1 : _dtlStyle2;
                ws.Cells["B" + i].Style = i % 2 == 0 ? _dtlStyle1 : _dtlStyle2;
                ws.Cells["C" + i].Style = i % 2 == 0 ? _dtlStyle1 : _dtlStyle2;
                ws.Cells["D" + i].Style = i % 2 == 0 ? _dtlStyle1 : _dtlStyle2;
                ws.Cells["E" + i].Style = i % 2 == 0 ? _dtlStyle1 : _dtlStyle2;
                ws.Cells["F" + i].Style = i % 2 == 0 ? _dtlStyle1 : _dtlStyle2;
            }
        }

        private void FormatCreditSummaryCell(ExcelWorksheet ws, int _creditSummaryFirstRow) {
            int _creditSummaryFirstRelateiveRow = _creditSummaryFirstRow + 1;

            //淺橙
            CellStyle _dtlStyle1 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _dtlStyle1.Font = new ExcelFont {
                Name = "微軟正黑體",
                Size = 360,
                Weight = ExcelFont.BoldWeight,
                Color = Color.FromArgb(153, 51, 0)
            };

            _dtlStyle1.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(235, 241, 222), Color.Empty);
            _dtlStyle1.Borders.SetBorders(MultipleBorders.Outside, Color.White, LineStyle.Thin);

            //深橙
            CellStyle _dtlStyle2 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _dtlStyle2.Font = new ExcelFont {
                Name = "微軟正黑體",
                Size = 360,
                Weight = ExcelFont.BoldWeight,
                Color = Color.FromArgb(153, 51, 0)
            };

            _dtlStyle2.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(216, 228, 188), Color.Empty);
            _dtlStyle2.Borders.SetBorders(MultipleBorders.Outside, Color.White, LineStyle.Thin);

            //標題
            CellStyle _titleStyle = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _titleStyle.Font = new ExcelFont {
                Name = "微軟正黑體",
                Size = 440,
                Weight = ExcelFont.BoldWeight,
                Color = Color.White
            };

            _titleStyle.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(118, 147, 60), Color.Empty);
            _titleStyle.Borders.SetBorders(MultipleBorders.Outside, Color.White, LineStyle.Thin);

            //Merge Cell
            for (int i = _creditSummaryFirstRow; i <= CurrRow; i++) {
                ws.Cells.GetSubrangeAbsolute(i, 0, i, 1).Merged = true;
                ws.Cells.GetSubrangeAbsolute(i, 2, i, 4).Merged = true;
                ws.Cells.GetSubrangeAbsolute(i, 5, i, 6).Merged = true;
            }

            //Cell Style
            ws.Cells["A" + _creditSummaryFirstRelateiveRow].Style = _titleStyle;
            ws.Cells["B" + _creditSummaryFirstRelateiveRow].Style = _titleStyle;
            ws.Cells["C" + _creditSummaryFirstRelateiveRow].Style = _titleStyle;
            ws.Cells["D" + _creditSummaryFirstRelateiveRow].Style = _titleStyle;
            ws.Cells["E" + _creditSummaryFirstRelateiveRow].Style = _titleStyle;
            ws.Cells["F" + _creditSummaryFirstRelateiveRow].Style = _titleStyle;
            for (int i = _creditSummaryFirstRelateiveRow + 1; i <= RelativeCurrRow; i++) {
                ws.Cells["A" + i].Style = i % 2 == 0 ? _dtlStyle1 : _dtlStyle2;
                ws.Cells["C" + i].Style = i % 2 == 0 ? _dtlStyle1 : _dtlStyle2;
                ws.Cells["F" + i].Style = i % 2 == 0 ? _dtlStyle1 : _dtlStyle2;
            }
        }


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

        private string getMthText(int pMth) {
            string result = pMth.ToString();

            if (result.Length == 1) return String.Format("{0}{1}", 0, result);

            return result;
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
                    pWS.Cells["A" + pCurRow].Value = pMthColVal;
                    pWS.Cells["B" + pCurRow].Value = PlaceCnt;
                    pWS.Cells["C" + pCurRow].Value = MaxCustCapital;
                    pWS.Cells["E" + pCurRow].Value = ExpireDue;
                    pWS.Cells["F" + pCurRow].Value = ReturnM;
                    break;
                case "A":
                    pWS.Cells["A" + pCurRow].Value = pMthColVal;
                    pWS.Cells["B" + pCurRow].Value = Rolling;
                    pWS.Cells["C" + pCurRow].Value = WinLoss;
                    pWS.Cells["D" + pCurRow].Value = WinLossPercert;
                    break;
                case "B":
                    //B Column
                    pWS.Cells["E" + pCurRow].Value = Rolling;
                    pWS.Cells["F" + pCurRow].Value = WinLoss;
                    pWS.Cells["G" + pCurRow].Value = WinLossPercert;
                    break;

                case "Y":
                    //Y Column
                    pWS.Cells["A" + pCurRow].Value = pMthColVal;
                    pWS.Cells["B" + pCurRow].Value = Rolling;
                    pWS.Cells["C" + pCurRow].Value = WinLoss;
                    pWS.Cells["D" + pCurRow].Value = WinLossPercert;
                    break;

                case "F":
                    //F Column
                    pWS.Cells["E" + pCurRow].Value = Rolling;
                    pWS.Cells["F" + pCurRow].Value = WinLoss;
                    pWS.Cells["G" + pCurRow].Value = WinLossPercert;
                    break;

                default:
                    break;
            }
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

            return "-";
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

        private void setDtlValueCellStyle(ExcelWorksheet ws, string wType, int StartCol, int EndCol) {
            if (StartCol == 0) {
                //標題
                CellStyle _titleStyle = new CellStyle {
                    VerticalAlignment = VerticalAlignmentStyle.Center,
                    HorizontalAlignment = HorizontalAlignmentStyle.Center
                };
                _titleStyle.Font = new ExcelFont {
                    Name = "微軟正黑體",
                    Size = 360,
                    Weight = ExcelFont.BoldWeight,
                    Color = Color.White
                };
                _titleStyle.FillPattern.SetPattern(FillPatternStyle.Solid, Color.Black, Color.Empty);
                _titleStyle.Borders.SetBorders(MultipleBorders.Outside, Color.White, LineStyle.Thin);

                ws.Cells["A" + RelativeCurrRow].Style = _titleStyle;

                StartCol++;
            }

            CellStyle _dtlStyle = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _dtlStyle.Font = new ExcelFont {
                Name = "微軟正黑體",
                Size = 360,
                Weight = ExcelFont.BoldWeight,
            };

            _dtlStyle.Borders.SetBorders(MultipleBorders.Outside, Color.White, LineStyle.Thin);

            switch (wType) {
                case "I":
                    _dtlStyle.FillPattern.SetPattern(FillPatternStyle.Solid,
                        CurrRow % 2 == 0 ? Color.FromArgb(218, 238, 243) : Color.FromArgb(183, 222, 232), Color.Empty);
                    ws.Cells.GetSubrangeAbsolute(CurrRow, 2, CurrRow, 3).Merged = true;
                    ws.Cells.GetSubrangeAbsolute(CurrRow, 5, CurrRow, 6).Merged = true;
                    break;
                case "A":
                    _dtlStyle.FillPattern.SetPattern(FillPatternStyle.Solid,
                   CurrRow % 2 == 0 ? Color.FromArgb(228, 223, 236) : Color.FromArgb(204, 192, 218), Color.Empty);
                    break;
                case "B":
                    _dtlStyle.FillPattern.SetPattern(FillPatternStyle.Solid,
                        CurrRow % 2 == 0 ? Color.FromArgb(220, 230, 241) : Color.FromArgb(184, 204, 228), Color.Empty);
                    break;
                case "Y":
                    _dtlStyle.FillPattern.SetPattern(FillPatternStyle.Solid,
                        CurrRow % 2 == 0 ? Color.FromArgb(235, 241, 222) : Color.FromArgb(216, 228, 188), Color.Empty);
                    break;
                case "F":
                    _dtlStyle.FillPattern.SetPattern(FillPatternStyle.Solid,
                        CurrRow % 2 == 0 ? Color.FromArgb(253, 233, 217) : Color.FromArgb(252, 213, 180), Color.Empty);
                    break;
            }

            switch (wType) {
                case "A":
                case "Y":
                    ws.Cells["B" + RelativeCurrRow].Style = _dtlStyle;
                    ws.Cells["C" + RelativeCurrRow].Style = _dtlStyle;
                    ws.Cells["D" + RelativeCurrRow].Style = _dtlStyle;
                    break;
                case "B":
                case "F":
                    ws.Cells["E" + RelativeCurrRow].Style = _dtlStyle;
                    ws.Cells["F" + RelativeCurrRow].Style = _dtlStyle;
                    ws.Cells["G" + RelativeCurrRow].Style = _dtlStyle;
                    break;
                case "I":
                    ws.Cells["B" + RelativeCurrRow].Style = _dtlStyle;
                    ws.Cells["C" + RelativeCurrRow].Style = _dtlStyle;
                    ws.Cells["E" + RelativeCurrRow].Style = _dtlStyle;
                    ws.Cells["F" + RelativeCurrRow].Style = _dtlStyle;
                    break;
            }

            //Value Color
            for (int i = StartCol; i <= EndCol; i++) {
                if (ws.Cells[CurrRow, i].Value != null && ws.Cells[CurrRow, i].Value.ToString() != "-") {
                    if (Convert.ToDecimal(ws.Cells[CurrRow, i].Value.ToString().Replace("%", "")) < 0) {
                        ws.Cells[CurrRow, i].Style.Font.Color = Color.Red;
                    }
                } else ws.Cells[CurrRow, i].Style.Font.Color = Color.Black;
            }
        }

        private void setDtlValueCellHeaderStyle(ExcelWorksheet ws, string wType) {
            int _colRelativeHeader = RelativeCurrRow - 13;
            int _colHeader = _colRelativeHeader - 1;

            //Year & Month
            CellStyle _titleStyle = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _titleStyle.Font = new ExcelFont {
                Name = "微軟正黑體",
                Size = 440,
                Weight = ExcelFont.BoldWeight,
                Color = Color.White
            };
            _titleStyle.FillPattern.SetPattern(FillPatternStyle.Solid, Color.Black, Color.Empty);
            _titleStyle.Borders.SetBorders(MultipleBorders.Outside, Color.White, LineStyle.Thin);

            CellStyle _headerStyle = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _headerStyle.Font = new ExcelFont {
                Name = "微軟正黑體",
                Size = 360,
                Weight = ExcelFont.BoldWeight,
                Color = Color.White
            };
            _headerStyle.Borders.SetBorders(MultipleBorders.Outside, Color.White, LineStyle.Thin);

            switch (wType) {
                case "I":
                    _headerStyle.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(75, 172, 198), Color.Empty);
                    ws.Cells.GetSubrangeAbsolute(_colHeader - 1, 1, _colHeader - 1, 6).Merged = true;
                    ws.Cells.GetSubrangeAbsolute(_colHeader, 2, _colHeader, 3).Merged = true;
                    ws.Cells.GetSubrangeAbsolute(_colHeader, 5, _colHeader, 6).Merged = true;
                    ws.Cells.GetSubrangeAbsolute(CurrRow, 2, CurrRow, 3).Merged = true;
                    ws.Cells.GetSubrangeAbsolute(CurrRow, 5, CurrRow, 6).Merged = true;
                    break;
                case "A":
                    _headerStyle.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(128, 100, 162), Color.Empty);
                    ws.Cells.GetSubrangeAbsolute(_colHeader - 1, 1, _colHeader - 1, 3).Merged = true;
                    break;
                case "B":
                    _headerStyle.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(79, 129, 189), Color.Empty);
                    ws.Cells.GetSubrangeAbsolute(_colHeader - 1, 4, _colHeader - 1, 6).Merged = true;
                    break;
                case "Y":
                    _headerStyle.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(155, 187, 89), Color.Empty);
                    ws.Cells.GetSubrangeAbsolute(_colHeader - 1, 1, _colHeader - 1, 3).Merged = true;
                    break;
                case "F":
                    _headerStyle.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(247, 150, 70), Color.Empty);
                    ws.Cells.GetSubrangeAbsolute(_colHeader - 1, 4, _colHeader - 1, 6).Merged = true;
                    break;
            }

            switch (wType) {
                case "A":
                case "Y":
                    ws.Cells["B" + RelativeCurrRow].Style = _headerStyle;
                    ws.Cells["C" + RelativeCurrRow].Style = _headerStyle;
                    ws.Cells["D" + RelativeCurrRow].Style = _headerStyle;
                    ws.Cells["B" + _colRelativeHeader].Style = _headerStyle;
                    ws.Cells["C" + _colRelativeHeader].Style = _headerStyle;
                    ws.Cells["D" + _colRelativeHeader].Style = _headerStyle;
                    ws.Cells["B" + (_colRelativeHeader - 1)].Style = _headerStyle;
                    break;
                case "B":
                case "F":
                    ws.Cells["E" + RelativeCurrRow].Style = _headerStyle;
                    ws.Cells["F" + RelativeCurrRow].Style = _headerStyle;
                    ws.Cells["G" + RelativeCurrRow].Style = _headerStyle;
                    ws.Cells["E" + _colRelativeHeader].Style = _headerStyle;
                    ws.Cells["F" + _colRelativeHeader].Style = _headerStyle;
                    ws.Cells["G" + _colRelativeHeader].Style = _headerStyle;
                    ws.Cells["E" + (_colRelativeHeader - 1)].Style = _headerStyle;
                    break;
                case "I":
                    ws.Cells["B" + RelativeCurrRow].Style = _headerStyle;
                    ws.Cells["C" + RelativeCurrRow].Style = _headerStyle;
                    ws.Cells["E" + RelativeCurrRow].Style = _headerStyle;
                    ws.Cells["F" + RelativeCurrRow].Style = _headerStyle;
                    ws.Cells["B" + _colRelativeHeader].Style = _headerStyle;
                    ws.Cells["C" + _colRelativeHeader].Style = _headerStyle;
                    ws.Cells["E" + _colRelativeHeader].Style = _headerStyle;
                    ws.Cells["F" + _colRelativeHeader].Style = _headerStyle;
                    ws.Cells["B" + (_colRelativeHeader - 1)].Style = _headerStyle;
                    break;
            }

            ws.Cells["A" + RelativeCurrRow].Style = _titleStyle;
            ws.Cells["A" + _colRelativeHeader].Style = _titleStyle;
            ws.Cells["A" + (_colRelativeHeader - 1)].Style = _titleStyle;

            if (wType == "I") {
                ws.Cells.GetSubrangeAbsolute(_colHeader - 2, 0, _colHeader - 2, 6).Merged = true;
                ws.Cells["A" + (_colRelativeHeader - 2)].Style = _titleStyle;
            }

            for (int i = 1; i <= 6; i++) {
                if (ws.Cells[CurrRow, i].Value != null && ws.Cells[CurrRow, i].Value.ToString() != "-") {
                    if (Convert.ToDecimal(ws.Cells[CurrRow, i].Value.ToString().Replace("%", "")) < 0) {
                        ws.Cells[CurrRow, i].Style.Font.Color = Color.Red;
                    }
                } else ws.Cells[CurrRow, i].Style.Font.Color = Color.Black;
            }
        }
    }

}