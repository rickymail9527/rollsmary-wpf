using GemBox.Spreadsheet;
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

namespace RollsMary.Data.Infos.Report.OtherReport {
    public class ExRptMDWinLossV3 : BaseExcelReport, IExcelReport {
        public ExRptMDWinLossV3(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public class GetDtlTableColor {
            public Color wColumnHeaderColor { get; set; }
            public Color wRowColor { get; set; }
            public Color wAnnualColor { get; set; }
            public int wStarColumn { get; set; }
            public int wEndColumn { get; set; }
        }

        public class GetMDWinDTLResult {
            public decimal wRolling { get; set; }
            public decimal wWinLoss { get; set; }
            public decimal wReturnM { get; set; }
            public decimal wExpireDue { get; set; }
            public decimal wMaxCustCapital { get; set; }
            public decimal wPlaceCnt { get; set; }
            public decimal wCash { get; set; }
            public decimal wMarker { get; set; }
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
            pLocation = __valCollect["pLocation"];

            pIncludeDecimal = __valCollect["pIncludeDecimal"];

            string _templatePath = __currDirectory + "ExcelTemplate\\RptMDWinLossFormV3.xlsx";
            int StartYear = DateTime.Now.Year;
            int EndYear = DateTime.Now.Year;

            try {
                ReportInfo _info = new ReportInfo();
                string _errMsg = string.Empty;

                //System.Diagnostics.Debug.WriteLine("-------------------------------------Jacky Check Start Load File1");
                __excel = ExcelFile.Load(_templatePath);
                //System.Diagnostics.Debug.WriteLine("-------------------------------------Jacky Check END Load File1");
                ExcelFile __excel2 = ExcelFile.Load(_templatePath);

                var _Task_WLInfo = Task.Run(() => _info.GetRptMDWinLossInfoV2(pAgentCodeIn, pShowSubLevel).ToList());
                var _Task_AgentRelation = Task.Run(() => _info.GetAgentRelation(pAgentCodeIn, 'N').ToList());
                var _Task_Credit = Task.Run(() => _info.GetAgentCreditV2(pAgentCodeIn).ToList());
                var _Task_MDDtl = Task.Run(() => _info.GetRptMDWinLossMthDtl(pAgentCodeIn, pShowSubLevel, pLocation).ToList());
                var _Task_CreditPreset = Task.Run(() => _info.GetAgentCreditPreset_AgentCodeIn(pAgentCodeIn).ToList());
                var _Task_MDLabel = Task.Run(() => _info.GetRptMDLabel(pAgentCodeIn).ToList());
                var _Task_ContactCount = Task.Run(() => _info.GetAgentContactCount(pAgentCodeIn, "zh-tw").ToList());
                var _Task_ContactDtl = Task.Run(() => _info.GetAgentContactDtl(pAgentCodeIn, 5, "zh-tw").ToList());
                //System.Diagnostics.Debug.WriteLine("-------------------------------------Jacky Check Start DB");
                Task.WaitAll(_Task_WLInfo, _Task_Credit, _Task_AgentRelation, _Task_MDDtl, _Task_CreditPreset, _Task_MDLabel, _Task_ContactCount, _Task_ContactDtl);
                //System.Diagnostics.Debug.WriteLine("-------------------------------------Jacky Check END DB");

                List<GetRptMDWinLossInfoV2Result> LstMDInfo = _Task_WLInfo.Result;
                List<GetAgentRelationResult> LstAgentRelation = _Task_AgentRelation.Result;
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

                //if (__excel.Worksheets.Count >= 2) {

                StartYear = Convert.ToDateTime(LstMDInfo[0].wCreateDate.ToString()).Year;

                // var _Task_Sheet1 = Task.Run(() => GenMDSheet(LstMDInfo, LstAgentRelation, LstAgentCredit, LstAgentCreditPreset, LstAgentLabel, LstContactCount, LstContactDtl, wPhoto, wBossPhoto, __excel.Worksheets[0]));
                // var _Task_Sheet2 = Task.Run(() => GenMDSheet2(StartYear, EndYear, LstMDDtl, __excel2.Worksheets[1]));
                //System.Diagnostics.Debug.WriteLine("-------------------------------------Jacky Check Start Sheet");
                // Task.WaitAll(_Task_Sheet1);
                //System.Diagnostics.Debug.WriteLine("-------------------------------------Jacky Check END Sheet");
                //__excel.Worksheets[1].Delete();
                // __excel.Worksheets.AddCopy(__excel2.Worksheets[1].Name, __excel2.Worksheets[1]);

                int _excelSheet = 0;

                ExcelWorksheet _ws = __excel.Worksheets[_excelSheet];

                GenMDSheet(LstMDInfo, LstAgentRelation, LstAgentCredit, LstAgentCreditPreset, LstAgentLabel, LstContactCount, LstContactDtl, wPhoto, wBossPhoto, _ws);

                // }
                //System.Diagnostics.Debug.WriteLine("-------------------------------------Jacky Check END");
                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }
            return __streamArr;
        }

        private void GenMDSheet(List<GetRptMDWinLossInfoV2Result> LstMDInfo, List<GetAgentRelationResult> LstAgentRelation, List<GetAgentCredit_AgentCodeIn_V2Result> LstAgentCredit,
            List<GetAgentCreditPreset_AgentCodeInResult> LstAgentCreditPreset, List<GetRptMDLabelResult> LstAgentLabel, List<GetAgentContactCountResult> LstContactCount,
            List<GetAgentContactDtlResult> LstContactDtl, MemoryStream wPhoto, MemoryStream wBossPhoto, ExcelWorksheet _ws) {
            //Default Width
            _ws.Columns[0].Width = 5500;
            _ws.Columns[1].Width = 5500;
            _ws.Columns[2].Width = 5500;
            _ws.Columns[3].Width = 5500;
            _ws.Columns[4].Width = 5500;
            _ws.Columns[5].Width = 5500;
            _ws.Columns[6].Width = 5500;
            _ws.Columns[7].Width = 5500;
            _ws.Columns[8].Width = 5500;
            _ws.Columns[9].Width = 5500;
            _ws.Columns[10].Width = 5500;
            _ws.Columns[11].Width = 5500;
            _ws.Columns[12].Width = 5500;

            //戶口
            _ws.Cells["B2"].Value = LstMDInfo[0].wAgentCode_Old.ToString() + " " + LstMDInfo[0].wCName.ToString() + " (" + LstMDInfo[0].wNickName.ToString() + ")";
            _ws.Cells["G2"].Value = LstMDInfo[0].wAgentType.ToString() ?? "";
            _ws.Cells["D3"].Value = LstMDInfo[0].wProvince.ToString();
            _ws.Cells["D4"].Value = (LstMDInfo[0].wBirthDate ?? DateTime.Now).ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY);
            _ws.Cells["D5"].Value = LstMDInfo[0].wAge.ToString();
            _ws.Cells["D6"].Value = (LstMDInfo[0].wCreateDate ?? DateTime.Now).ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY);

            var totalDays = (DateTime.Now - LstMDInfo[0].wCreateDate.Value).TotalDays;
            var totalYears = Math.Truncate(totalDays / 365);
            var totalMonths = Math.Truncate((totalDays % 365) / 30);
            var remainingDays = Math.Truncate((totalDays % 365) % 30);

            _ws.Cells["D7"].Value = totalYears.ToString() + Lang.year + totalMonths.ToString() + Lang.month + remainingDays.ToString() + Lang.txtSunday;
            _ws.Cells["D8"].Value = LstMDInfo[0].wTeamFollow.ToString();
            //_ws.Cells["D9"].Value = LstMDInfo[0].ToString();

            //_ws.Cells["B2"].Value = LstMDInfo[0].wAgentCode_Old.ToString();
            //_ws.Cells["B3"].Value = LstMDInfo[0].wProvince.ToString();
            //_ws.Cells["B4"].Value = (LstMDInfo[0].wBirthDate ?? DateTime.Now).ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY);
            //_ws.Cells["B5"].Value = LstMDInfo[0].wAge.ToString();
            //_ws.Cells["B6"].Value = LstMDInfo[0].wPlaceOfIssue.ToString();
            //_ws.Cells["B7"].Value = (LstMDInfo[0].wCreateDate ?? DateTime.Now).ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY);
            //_ws.Cells["B8"].Value = FormatAgentInfoAmount(LstMDInfo[0].wBAmount ?? 0);
            //_ws.Cells["B9"].Value = FormatAgentInfoAmount(LstMDInfo[0].wCredit_SUM ?? 0);
            //_ws.Cells["B10"].Value = FormatAgentInfoAmount(LstMDInfo[0].wCapitalAmt ?? 0);
            //_ws.Cells["B11"].Value = FormatAgentInfoAmount(LstMDInfo[0].wMthInterestAmt ?? 0);
            //_ws.Cells["B12"].Value = FormatAgentInfoAmount(LstMDInfo[0].wFreezeAmt ?? 0);
            //_ws.Cells["B13"].Value = FormatAgentInfoAmount(LstMDInfo[0].wIOUPenalty ?? 0);
            //_ws.Cells["B14"].Value = LstMDInfo[0].wTeamFollow.ToString();
            //_ws.Cells["B15"].Value = LstMDInfo[0].wUplvlAgentCode_Display.ToString() + " " + LstMDInfo[0].wNickName.ToString();
            //_ws.Cells["D2"].Value = LstMDInfo[0].wCName.ToString() + " (" + LstMDInfo[0].wNickName.ToString() + ")";
            //_ws.Cells["D3"].Value = LstMDInfo[0].wAgentType.ToString() ?? "";


            CurrRow = 10;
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
                        Size = 240,
                        Color = System.Drawing.ColorTranslator.FromHtml(_label.wTextColor)
                    };

                    _ws.Cells[CurrRow + _labelRow, _labelCount + 2].Value = _label.wTitle.ToString();
                    _ws.Cells[CurrRow + _labelRow, _labelCount + 2].Style = _labelStyle;

                    if (_labelCount % 4 == 0) {
                        _labelRow++;
                        _labelCount = 0;
                    }
                    _labelCount++;
                }

            }



            if (wPhoto != null)
                _ws.Pictures.Add(wPhoto, PositioningMode.FreeFloating,
                new AnchorCell(_ws.Columns["F"], _ws.Rows[2], 100000, 50000), 270, 229,
                ExcelPictureFormat.Jpeg);

            //FormatAgentInfoCell(_ws, _labelRow);

            //CurrRow += _labelRow;

            //幕後老闆資料

            // _ws.Cells["F2"].Value = !string.IsNullOrEmpty(LstMDInfo[0].wMDBossName) ? LstMDInfo[0].wMDBossName + " (" + LstMDInfo[0].wMDBossNickName + ")" : "";
            // _ws.Cells["F3"].Value = Lang.global_txtName;
            if (wBossPhoto != null)
                _ws.Pictures.Add(wBossPhoto, PositioningMode.FreeFloating,
                new AnchorCell(_ws.Columns["F"], _ws.Rows[13], 100000, 50000), 270, 229,
                ExcelPictureFormat.Jpeg);

            _ws.Cells["D14"].Value = !string.IsNullOrEmpty(LstMDInfo[0].wMDBossName) ? LstMDInfo[0].wMDBossName + " (" + LstMDInfo[0].wMDBossNickName + ")" : "";
            //_ws.Cells["F3"].Value = Lang.wNationality;
            _ws.Cells["D15"].Value = LstMDInfo[0].wMDBossProvince;
            //_ws.Cells["D16"].Value = Lang.global_txtBirthDay;
            _ws.Cells["D16"].Value = !string.IsNullOrEmpty(LstMDInfo[0].wMDBossCodeIn) ? (LstMDInfo[0].wMDBossBirthDate ?? DateTime.Now).ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY) : "";
            //_ws.Cells["F5"].Value = Lang.txtAge;
            _ws.Cells["D17"].Value = LstMDInfo[0].wMDBossAge;
            //_ws.Cells["D17"].Value = LstMDInfo[0].wMDBossAge;

            //FormatAgentMDBOSSCell(_ws);

            //上線戶口
            CurrRow = 19;
            int _UplvlAgentFirstRow = CurrRow;
            _ws.Cells["B" + RelativeCurrRow].Value = Lang.wUpLineAgent;
            _ws.Cells["D" + RelativeCurrRow].Value = Lang.global_txtAgentIdentity;
            _ws.Cells["E" + RelativeCurrRow].Value = Lang.txtAgentCName;
            _ws.Cells["G" + RelativeCurrRow].Value = Lang.txtMDBossCName;
            CurrRow++;

            _ws.Cells["B" + RelativeCurrRow].Value = LstMDInfo[0].wUplvlAgentCode_Display;
            _ws.Cells["D" + RelativeCurrRow].Value = Share.Global.OptionLst.AgentIdentityDtlV2Lst.Options.Where(x => x.Key == LstMDInfo[0].wUplvlAgentIdentity).Select(x => x.Title).FirstOrDefault() ?? "";
            _ws.Cells["E" + RelativeCurrRow].Value = !string.IsNullOrEmpty(LstMDInfo[0].wUplvlAgentCName) ? LstMDInfo[0].wUplvlAgentCName + " - (" + LstMDInfo[0].wUplvlAgentNickName + ")" : "";
            _ws.Cells["G" + RelativeCurrRow].Value = !string.IsNullOrEmpty(LstMDInfo[0].wUplvlMDBossCName) ? LstMDInfo[0].wUplvlMDBossCName + " (-" + LstMDInfo[0].wUplvlMDBossNickName + ")" : "";

            FormatUpLvlAgent(_ws, _UplvlAgentFirstRow);

            //關聯戶口
            //LstAgentRelation
            CurrRow += 2;
            int _AgentRelationFirstRow = CurrRow;
            _ws.Cells["B" + RelativeCurrRow].Value = Lang.txtRelateAgentAccount;
            _ws.Cells["D" + RelativeCurrRow].Value = Lang.txtType;
            _ws.Cells["E" + RelativeCurrRow].Value = Lang.txtAgentCName;
            _ws.Cells["G" + RelativeCurrRow].Value = Lang.txtMDBossCName;
            FormatRelatedAgentHead(_ws, _AgentRelationFirstRow);
            CurrRow++;

            foreach (var item in LstAgentRelation) {
                _ws.Cells["B" + RelativeCurrRow].Value = item.wAgentCode_Display;
                _ws.Cells["D" + RelativeCurrRow].Value = Share.Global.OptionLst.AgentRelationTypeLst.Options.Where(x => x.Key == item.wRelation).Select(x => x.Title).FirstOrDefault() ?? "";
                _ws.Cells["E" + RelativeCurrRow].Value = item.wCName;
                _ws.Cells["G" + RelativeCurrRow].Value = !string.IsNullOrEmpty(item.wMDBossCName) ? item.wMDBossCName + " - (" + item.wMDBossNickName + ")" : "";
                FormatRelatedAgentDtl(_ws, CurrRow);
                CurrRow++;
            }

            return;

            //還款方案
            CurrRow += 1;
            int _solutionFirstRow = CurrRow;

            _ws.Cells["A" + RelativeCurrRow].Value = Lang.global_txtPaymentMethodDate;
            _ws.Cells["C" + RelativeCurrRow].Value = Lang.global_txtPaymentMethod;
            CurrRow++;
            _ws.Cells["A" + RelativeCurrRow].Value = (LstMDInfo[0].wBackDate ?? DateTime.Now).ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY);
            _ws.Cells["C" + RelativeCurrRow].Value = LstMDInfo[0].wSolution;
            CurrRow += 7;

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

            _ws.Cells["A" + RelativeCurrRow].Value = Lang.txtLastFiveContactDate;
            _ws.Cells["B" + RelativeCurrRow].Value = Lang.global_txtType;
            _ws.Cells["C" + RelativeCurrRow].Value = Lang.wContactTypeName;
            _ws.Cells["D" + RelativeCurrRow].Value = Lang.txtOwner;
            _ws.Cells["E" + RelativeCurrRow].Value = Lang.wContent;

            if (LstContactDtl.Count > 0) {
                foreach (GetAgentContactDtlResult c in LstContactDtl) {
                    CurrRow++;
                    _ws.Cells["A" + RelativeCurrRow].Value = c.wContentDate.ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY);
                    _ws.Cells["B" + RelativeCurrRow].Value = c.wType;
                    _ws.Cells["C" + RelativeCurrRow].Value = c.wContactTypeName;
                    _ws.Cells["D" + RelativeCurrRow].Value = c.wFollowCName;
                    _ws.Cells["E" + RelativeCurrRow].Value = c.wContent;
                }
            }

            FormatContactDtl(_ws, _contactDtlFirstRow);
            //批額歷史
            CurrRow += 2;
            int _creditFirstRow = CurrRow;

            _ws.Cells["A" + RelativeCurrRow].Value = Lang.wCreditDate;
            _ws.Cells["B" + RelativeCurrRow].Value = Lang.wCurrCode;
            _ws.Cells["C" + RelativeCurrRow].Value = Lang.wCreditAmt_10k;
            _ws.Cells["E" + RelativeCurrRow].Value = Lang.txtShowUCredit_Share;
            _ws.Cells["F" + RelativeCurrRow].Value = Lang.wCapitalAmt;
            _ws.Cells["G" + RelativeCurrRow].Value = Lang.wForeignCapitalAmt;
            _ws.Cells["H" + RelativeCurrRow].Value = Lang.wMthInterestAmt;
            _ws.Cells["I" + RelativeCurrRow].Value = Lang.txtMasterCasinoCreditAmt;
            _ws.Cells["J" + RelativeCurrRow].Value = Lang.txtCashLoanAmt;

            //Get First Credit Tran Date of each CurrCode
            List<GetAgentCredit_AgentCodeIn_V2Result> _firstCreditLst = LstAgentCredit.GroupBy(g => new { g.wCurrCode }).Select(g => g.LastOrDefault())
                                                                                        .Select(s => new GetAgentCredit_AgentCodeIn_V2Result() { RowID = s.RowID, wCurrCode = s.wCurrCode }).ToList();

            foreach (GetAgentCredit_AgentCodeIn_V2Result c in LstAgentCredit) {
                CurrRow++;
                _ws.Cells["A" + RelativeCurrRow].Value = (c.wUpdDt ?? (DateTime)c.wSetAmtDate).ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY);
                _ws.Cells["B" + RelativeCurrRow].Value = Utils.GetLangByKey(string.Concat("type_CounterChipCode_", c.wCurrCode.ToString()));
                _ws.Cells["C" + RelativeCurrRow].Value = FormatAgentCredit(c.wCreditAmt ?? 0);
                _ws.Cells["D" + RelativeCurrRow].Value = Utils.GetLangByKey(string.Concat("wURemarkOpt", c.wURemark.ToString()));
                _ws.Cells["E" + RelativeCurrRow].Value = FormatAgentCredit(c.wCreditCapitalAmt ?? 0);
                _ws.Cells["F" + RelativeCurrRow].Value = FormatAgentCredit(c.wCapitalAmt ?? 0);
                _ws.Cells["G" + RelativeCurrRow].Value = FormatAgentCredit(c.wForeignCapitalAmt ?? 0);
                _ws.Cells["H" + RelativeCurrRow].Value = FormatAgentCredit(c.wMthInterestAmt ?? 0);
                _ws.Cells["I" + RelativeCurrRow].Value = FormatAgentCredit(c.wMasterCasinoCreditAmt ?? 0);
                _ws.Cells["J" + RelativeCurrRow].Value = FormatAgentCredit(c.wCashLoanAmt ?? 0);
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
            _ws.Cells["D" + RelativeCurrRow].Value = Lang.wOverdue;

            CurrRow++;
            _ws.Cells["A" + RelativeCurrRow].Value = Lang.wRealOutstanding_M;
            _ws.Cells["C" + RelativeCurrRow].Value = FormatAgentInfoAmount(LstMDInfo[0].wOutstanding_M ?? 0);
            _ws.Cells["D" + RelativeCurrRow].Value = FormatAgentInfoAmount(LstMDInfo[0].wOutstanding_M_OD ?? 0);

            CurrRow++;
            _ws.Cells["A" + RelativeCurrRow].Value = Lang.wRealOutstanding_F;
            _ws.Cells["C" + RelativeCurrRow].Value = FormatAgentInfoAmount(LstMDInfo[0].wOutstanding_F ?? 0);
            _ws.Cells["D" + RelativeCurrRow].Value = FormatAgentInfoAmount(LstMDInfo[0].wOutstanding_F_OD ?? 0);

            CurrRow++;
            _ws.Cells["A" + RelativeCurrRow].Value = Lang.wRealOutstanding_Y;
            _ws.Cells["C" + RelativeCurrRow].Value = FormatAgentInfoAmount(LstMDInfo[0].wOutstanding_Y ?? 0);
            _ws.Cells["D" + RelativeCurrRow].Value = FormatAgentInfoAmount(LstMDInfo[0].wOutstanding_Y_OD ?? 0);

            CurrRow++;
            _ws.Cells["A" + RelativeCurrRow].Value = Lang.wRealOutstanding_SUM + "(" + Lang.txtAcc + ")";
            _ws.Cells["C" + RelativeCurrRow].Value = FormatAgentInfoAmount(LstMDInfo[0].wOutstanding_SUM ?? 0);
            _ws.Cells["D" + RelativeCurrRow].Value = FormatAgentInfoAmount(LstMDInfo[0].wOutstanding_SUM_OD ?? 0);

            CurrRow++;
            _ws.Cells["A" + RelativeCurrRow].Value = Lang.wRealOutstanding_SUM + "(" + Lang.txtULAcc + ")";
            _ws.Cells["C" + RelativeCurrRow].Value = FormatAgentInfoAmount(LstMDInfo[0].wULOutstanding_SUM ?? 0);
            _ws.Cells["D" + RelativeCurrRow].Value = FormatAgentInfoAmount(LstMDInfo[0].wULOutstanding_SUM_OD ?? 0);

            CurrRow++;
            _ws.Cells["A" + RelativeCurrRow].Value = Lang.wRealOutstanding_SUM + "(" + Lang.txtULAcc + ")";
            _ws.Cells["C" + RelativeCurrRow].Value = FormatAgentInfoAmount((LstMDInfo[0].wOutstanding_SUM + LstMDInfo[0].wULOutstanding_SUM) ?? 0);
            _ws.Cells["D" + RelativeCurrRow].Value = FormatAgentInfoAmount((LstMDInfo[0].wOutstanding_SUM_OD + LstMDInfo[0].wULOutstanding_SUM_OD) ?? 0);

            FormatCreditSummaryCell(_ws, _creditSummaryRow);
        }

        private void FormatAgentInfoCell(ExcelWorksheet ws, int _labelRow) {
            //Value
            CellStyle _dtlStyle1 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _dtlStyle1.Font = new ExcelFont {
                Name = "微軟正黑體",
                Size = 240,
                Weight = ExcelFont.BoldWeight,
            };

            _dtlStyle1.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(234, 234, 234), Color.Empty);
            _dtlStyle1.Borders.SetBorders(MultipleBorders.Outside, Color.White, LineStyle.Thin);

            //Label
            CellStyle _dtlStyle2 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _dtlStyle2.Font = new ExcelFont {
                Name = "微軟正黑體",
                Size = 240,
                Weight = ExcelFont.BoldWeight
            };

            _dtlStyle2.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(217, 217, 217), Color.Empty);
            _dtlStyle2.Borders.SetBorders(MultipleBorders.Outside, Color.White, LineStyle.Thin);

            //標題
            CellStyle _titleStyle = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _titleStyle.Font = new ExcelFont {
                Name = "微軟正黑體",
                Size = 280,
                Weight = ExcelFont.BoldWeight,
                Color = Color.White
            };

            _titleStyle.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(112, 48, 160), Color.Empty);
            _titleStyle.Borders.SetBorders(MultipleBorders.Outside, Color.White, LineStyle.Thin);

            //Merge Cell (B,C) (D,E)
            for (int i = 1; i < CurrRow; i++) {
                ws.Cells.GetSubrangeAbsolute(i, 1, i, 2).Merged = true;
                ws.Cells.GetSubrangeAbsolute(i, 3, i, 4).Merged = true;
            }

            //Cell Style
            ws.Cells["A2"].Style = _titleStyle;
            ws.Cells["B2"].Style = _titleStyle;
            ws.Cells["D2"].Style = _titleStyle;
            for (int i = 3; i <= CurrRow; i++) {
                ws.Cells["A" + i].Style = _dtlStyle2;
                ws.Cells["C" + i].Style = _dtlStyle1;
                ws.Cells["E" + i].Style = _dtlStyle1;
            }
            for (int i = CurrRow; i <= CurrRow + _labelRow; i++) {
                ws.Cells["A" + (i + 1)].Style = _dtlStyle2;
            }
        }

        private void FormatAgentMDBOSSCell(ExcelWorksheet ws) {
            //Label
            CellStyle _dtlStyle1 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _dtlStyle1.Font = new ExcelFont {
                Name = "微軟正黑體",
                Size = 240,
                Weight = ExcelFont.BoldWeight,
            };

            _dtlStyle1.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(217, 217, 217), Color.Empty);
            _dtlStyle1.Borders.SetBorders(MultipleBorders.Outside, Color.White, LineStyle.Thin);

            //Value
            CellStyle _dtlStyle2 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _dtlStyle2.Font = new ExcelFont {
                Name = "微軟正黑體",
                Size = 240,
                Weight = ExcelFont.BoldWeight
            };

            _dtlStyle2.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(234, 234, 234), Color.Empty);
            _dtlStyle2.Borders.SetBorders(MultipleBorders.Outside, Color.White, LineStyle.Thin);

            //標題
            CellStyle _titleStyle = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _titleStyle.Font = new ExcelFont {
                Name = "微軟正黑體",
                Size = 280,
                Weight = ExcelFont.BoldWeight,
                Color = Color.White
            };

            _titleStyle.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(149, 55, 52), Color.Empty);
            _titleStyle.Borders.SetBorders(MultipleBorders.Outside, Color.White, LineStyle.Thin);

            //Header Merge
            ws.Cells.GetSubrangeAbsolute(1, 6, 1, 8).Merged = true;

            //Merge Detail Cell
            for (int i = 2; i <= 12; i++) {
                ws.Cells.GetSubrangeAbsolute(i, 7, i, 8).Merged = true;
            }

            //Cell Style
            ws.Cells["F2"].Style = _titleStyle;
            ws.Cells["G2"].Style = _titleStyle;
            ws.Cells["H2"].Style = _titleStyle;
            ws.Cells["I2"].Style = _titleStyle;

            for (int i = 3; i <= 13; i++) {
                ws.Cells["F" + i].Style = _dtlStyle1;
                ws.Cells["G" + i].Style = _dtlStyle2;
                ws.Cells["H" + i].Style = _dtlStyle2;
            }
        }

        private void FormatUpLvlAgent(ExcelWorksheet ws, int _UplvlAgentFirstRow) {
            int _UplvlAgentRelateiveFirstRow = _UplvlAgentFirstRow + 1;

            //內容
            CellStyle _dtlStyle = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _dtlStyle.Font = new ExcelFont {
                Name = "微軟正黑體",
                Size = 240,
                Weight = ExcelFont.BoldWeight,
                Color = Color.FromArgb(89, 89, 89)
            };

            _dtlStyle.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(242, 242, 242), Color.Empty);
            _dtlStyle.Borders.SetBorders(MultipleBorders.Outside, Color.White, LineStyle.Thin);

            //標題
            CellStyle _titleStyle = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _titleStyle.Font = new ExcelFont {
                Name = "微軟正黑體",
                Size = 280,
                Weight = ExcelFont.BoldWeight,
                Color = Color.White
            };

            _titleStyle.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(84, 141, 212), Color.Empty);
            _titleStyle.Borders.SetBorders(MultipleBorders.Outside, Color.White, LineStyle.Thin);

            ws.Cells.GetSubrangeAbsolute(_UplvlAgentFirstRow, 1, _UplvlAgentFirstRow, 2).Merged = true;
            ws.Cells.GetSubrangeAbsolute(_UplvlAgentFirstRow, 4, _UplvlAgentFirstRow, 5).Merged = true;
            ws.Cells.GetSubrangeAbsolute(_UplvlAgentFirstRow, 6, _UplvlAgentFirstRow, 7).Merged = true;

            ws.Cells.GetSubrangeAbsolute(_UplvlAgentFirstRow + 1, 1, _UplvlAgentFirstRow + 1, 2).Merged = true;
            ws.Cells.GetSubrangeAbsolute(_UplvlAgentFirstRow + 1, 4, _UplvlAgentFirstRow + 1, 5).Merged = true;
            ws.Cells.GetSubrangeAbsolute(_UplvlAgentFirstRow + 1, 6, _UplvlAgentFirstRow + 1, 7).Merged = true;

            //Cell Style
            ws.Cells["B" + _UplvlAgentRelateiveFirstRow].Style = _titleStyle;
            ws.Cells["B" + (_UplvlAgentRelateiveFirstRow + 1)].Style = _dtlStyle;
            ws.Cells["D" + _UplvlAgentRelateiveFirstRow].Style = _titleStyle;
            ws.Cells["D" + (_UplvlAgentRelateiveFirstRow + 1)].Style = _dtlStyle;
            ws.Cells["E" + _UplvlAgentRelateiveFirstRow].Style = _titleStyle;
            ws.Cells["E" + (_UplvlAgentRelateiveFirstRow + 1)].Style = _dtlStyle;
            ws.Cells["G" + _UplvlAgentRelateiveFirstRow].Style = _titleStyle;
            ws.Cells["G" + (_UplvlAgentRelateiveFirstRow + 1)].Style = _dtlStyle;
        }

        private void FormatRelatedAgentHead(ExcelWorksheet ws, int _RelateAgentFirstRow) {
            int _RelateAgentRelateiveFirstRow = _RelateAgentFirstRow + 1;

            //標題
            CellStyle _titleStyle = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _titleStyle.Font = new ExcelFont {
                Name = "微軟正黑體",
                Size = 280,
                Weight = ExcelFont.BoldWeight,
                Color = Color.White
            };

            _titleStyle.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(84, 141, 212), Color.Empty);
            _titleStyle.Borders.SetBorders(MultipleBorders.Outside, Color.White, LineStyle.Thin);

            ws.Cells.GetSubrangeAbsolute(_RelateAgentRelateiveFirstRow, 1, _RelateAgentRelateiveFirstRow, 2).Merged = true;
            ws.Cells.GetSubrangeAbsolute(_RelateAgentRelateiveFirstRow, 4, _RelateAgentRelateiveFirstRow, 5).Merged = true;
            ws.Cells.GetSubrangeAbsolute(_RelateAgentRelateiveFirstRow, 6, _RelateAgentRelateiveFirstRow, 7).Merged = true;

            //Cell Style
            ws.Cells["B" + _RelateAgentRelateiveFirstRow].Style = _titleStyle;

            ws.Cells["D" + _RelateAgentRelateiveFirstRow].Style = _titleStyle;

            ws.Cells["E" + _RelateAgentRelateiveFirstRow].Style = _titleStyle;

            ws.Cells["G" + _RelateAgentRelateiveFirstRow].Style = _titleStyle;

        }

        private void FormatRelatedAgentDtl(ExcelWorksheet ws, int _row) {


            //內容
            CellStyle _dtlStyle = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _dtlStyle.Font = new ExcelFont {
                Name = "微軟正黑體",
                Size = 240,
                Weight = ExcelFont.BoldWeight
            };

            _dtlStyle.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(234, 234, 234), Color.Empty);
            _dtlStyle.Borders.SetBorders(MultipleBorders.Outside, Color.White, LineStyle.Thin);

            //Cell Style

            ws.Cells.GetSubrangeAbsolute(_row + 1, 1, _row + 1, 2).Merged = true;
            ws.Cells.GetSubrangeAbsolute(_row + 1, 4, _row + 1, 5).Merged = true;
            ws.Cells.GetSubrangeAbsolute(_row + 1, 6, _row + 1, 7).Merged = true;


            ws.Cells["B" + (_row + 1)].Style = _dtlStyle;

            ws.Cells["D" + (_row + 1)].Style = _dtlStyle;

            ws.Cells["E" + (_row + 1)].Style = _dtlStyle;

            ws.Cells["G" + (_row + 1)].Style = _dtlStyle;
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
                Size = 240,
                Weight = ExcelFont.BoldWeight
            };

            _dtlStyle.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(234, 234, 234), Color.Empty);
            _dtlStyle.Borders.SetBorders(MultipleBorders.Outside, Color.White, LineStyle.Thin);
            _dtlStyle.WrapText = true;//R#45072(OP#13615 MD殺數報表新版本 fix bug) 20180306

            //標題
            CellStyle _titleStyle = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _titleStyle.Font = new ExcelFont {
                Name = "微軟正黑體",
                Size = 280,
                Weight = ExcelFont.BoldWeight,
                Color = Color.White
            };

            _titleStyle.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(218, 150, 148), Color.Empty);
            _titleStyle.Borders.SetBorders(MultipleBorders.Outside, Color.White, LineStyle.Thin);

            //Merge Cell
            ws.Cells.GetSubrangeAbsolute(_solutionFirstRow, 0, _solutionFirstRow, 1).Merged = true;
            ws.Cells.GetSubrangeAbsolute(_solutionFirstRow, 2, _solutionFirstRow, 9).Merged = true;
            ws.Cells.GetSubrangeAbsolute((_solutionFirstRow + 1), 0, CurrRow, 1).Merged = true;
            ws.Cells.GetSubrangeAbsolute((_solutionFirstRow + 1), 2, CurrRow, 9).Merged = true;

            //Cell Style
            ws.Cells["A" + _solutionRelateiveFirstRow].Style = _titleStyle;
            ws.Cells["A" + (_solutionRelateiveFirstRow + 1)].Style = _dtlStyle;
            ws.Cells["C" + _solutionRelateiveFirstRow].Style = _titleStyle;
            ws.Cells["C" + (_solutionRelateiveFirstRow + 1)].Style = _dtlStyle;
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
                Size = 240,
                Weight = ExcelFont.BoldWeight
            };

            _dtlStyle.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(234, 234, 234), Color.Empty);
            _dtlStyle.Borders.SetBorders(MultipleBorders.Outside, Color.White, LineStyle.Thin);

            //標題
            CellStyle _titleStyle = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _titleStyle.Font = new ExcelFont {
                Name = "微軟正黑體",
                Size = 280,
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
            ws.Cells["H" + _contactSummaryRelateiveFirstRow].Style = _titleStyle;
            ws.Cells["I" + _contactSummaryRelateiveFirstRow].Style = _titleStyle;
            ws.Cells["J" + _contactSummaryRelateiveFirstRow].Style = _titleStyle;
            ws.Cells["K" + _contactSummaryRelateiveFirstRow].Style = _titleStyle;
            ws.Cells["L" + _contactSummaryRelateiveFirstRow].Style = _titleStyle;
            ws.Cells["M" + _contactSummaryRelateiveFirstRow].Style = _titleStyle;

            //R#45072(OP#13615 MD殺數報表新版本 fix bug) 20180306
            ws.Cells["F" + _contactSummaryRelateiveFirstRow].Style = _titleStyle;
            ws.Cells["G" + _contactSummaryRelateiveFirstRow].Style = _titleStyle;
            ws.Cells["H" + _contactSummaryRelateiveFirstRow].Style = _titleStyle;
            ws.Cells["I" + _contactSummaryRelateiveFirstRow].Style = _titleStyle;


            //Detail Cell Style
            ws.Cells["A" + RelativeCurrRow].Style = _dtlStyle;
            ws.Cells["B" + RelativeCurrRow].Style = _dtlStyle;
            ws.Cells["C" + RelativeCurrRow].Style = _dtlStyle;
            ws.Cells["D" + RelativeCurrRow].Style = _dtlStyle;
            ws.Cells["E" + RelativeCurrRow].Style = _dtlStyle;
            ws.Cells["F" + RelativeCurrRow].Style = _dtlStyle;
            ws.Cells["G" + RelativeCurrRow].Style = _dtlStyle;
            ws.Cells["H" + RelativeCurrRow].Style = _dtlStyle;
            ws.Cells["I" + RelativeCurrRow].Style = _dtlStyle;
            ws.Cells["J" + RelativeCurrRow].Style = _dtlStyle;
            ws.Cells["K" + RelativeCurrRow].Style = _dtlStyle;
            ws.Cells["L" + RelativeCurrRow].Style = _dtlStyle;
            ws.Cells["M" + RelativeCurrRow].Style = _dtlStyle;
        }

        private void FormatContactDtl(ExcelWorksheet ws, int _contactDtlFirstRow) {
            int _contactDtlFirstRelateiveRow = _contactDtlFirstRow + 1;

            //Detail
            CellStyle _dtlStyle1 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _dtlStyle1.Font = new ExcelFont {
                Name = "微軟正黑體",
                Size = 240,
                Weight = ExcelFont.BoldWeight
            };

            _dtlStyle1.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(234, 234, 234), Color.Empty);
            _dtlStyle1.Borders.SetBorders(MultipleBorders.Outside, Color.White, LineStyle.Thin);

            //標題
            CellStyle _titleStyle = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _titleStyle.Font = new ExcelFont {
                Name = "微軟正黑體",
                Size = 280,
                Weight = ExcelFont.BoldWeight,
                Color = Color.White
            };

            _titleStyle.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(83, 141, 213), Color.Empty);
            _titleStyle.Borders.SetBorders(MultipleBorders.Outside, Color.White, LineStyle.Thin);

            //Merge Cell
            for (int i = _contactDtlFirstRow; i <= CurrRow; i++) {
                ws.Cells.GetSubrangeAbsolute(i, 4, i, 9).Merged = true;
            }

            //Cell Style
            ws.Cells["A" + _contactDtlFirstRelateiveRow].Style = _titleStyle;
            ws.Cells["B" + _contactDtlFirstRelateiveRow].Style = _titleStyle;
            ws.Cells["C" + _contactDtlFirstRelateiveRow].Style = _titleStyle;
            ws.Cells["D" + _contactDtlFirstRelateiveRow].Style = _titleStyle;
            ws.Cells["E" + _contactDtlFirstRelateiveRow].Style = _titleStyle;
            for (int i = _contactDtlFirstRelateiveRow + 1; i <= RelativeCurrRow; i++) {
                ws.Cells["A" + i].Style = _dtlStyle1;
                ws.Cells["B" + i].Style = _dtlStyle1;
                ws.Cells["C" + i].Style = _dtlStyle1;
                ws.Cells["D" + i].Style = _dtlStyle1;
                ws.Cells["E" + i].Style = _dtlStyle1;
            }
        }

        private void FormatAgentCreditCell(ExcelWorksheet ws, int _creditFirstRow) {
            int _creditFirstRelateiveRow = _creditFirstRow + 1;

            //Dtl
            CellStyle _dtlStyle1 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _dtlStyle1.Font = new ExcelFont {
                Name = "微軟正黑體",
                Size = 240,
                Weight = ExcelFont.BoldWeight,
            };

            _dtlStyle1.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(234, 234, 234), Color.Empty);
            _dtlStyle1.Borders.SetBorders(MultipleBorders.Outside, Color.White, LineStyle.Thin);

            //標題
            CellStyle _titleStyle = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _titleStyle.Font = new ExcelFont {
                Name = "微軟正黑體",
                Size = 280,
                Weight = ExcelFont.BoldWeight,
                Color = Color.White
            };

            _titleStyle.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(75, 172, 198), Color.Empty);
            _titleStyle.Borders.SetBorders(MultipleBorders.Outside, Color.White, LineStyle.Thin);

            //Cell Style
            ws.Cells["A" + _creditFirstRelateiveRow].Style = _titleStyle;
            ws.Cells["B" + _creditFirstRelateiveRow].Style = _titleStyle;
            ws.Cells["C" + _creditFirstRelateiveRow].Style = _titleStyle;
            ws.Cells["D" + _creditFirstRelateiveRow].Style = _titleStyle;
            ws.Cells["E" + _creditFirstRelateiveRow].Style = _titleStyle;
            ws.Cells["F" + _creditFirstRelateiveRow].Style = _titleStyle;
            ws.Cells["G" + _creditFirstRelateiveRow].Style = _titleStyle;
            ws.Cells["H" + _creditFirstRelateiveRow].Style = _titleStyle;
            ws.Cells["I" + _creditFirstRelateiveRow].Style = _titleStyle;
            ws.Cells["J" + _creditFirstRelateiveRow].Style = _titleStyle;
            for (int i = _creditFirstRelateiveRow + 1; i <= RelativeCurrRow; i++) {
                ws.Cells["A" + i].Style = _dtlStyle1;
                ws.Cells["B" + i].Style = _dtlStyle1;
                ws.Cells["C" + i].Style = _dtlStyle1;
                ws.Cells["D" + i].Style = _dtlStyle1;
                ws.Cells["E" + i].Style = _dtlStyle1;
                ws.Cells["F" + i].Style = _dtlStyle1;
                ws.Cells["G" + i].Style = _dtlStyle1;
                ws.Cells["H" + i].Style = _dtlStyle1;
                ws.Cells["I" + i].Style = _dtlStyle1;
                ws.Cells["J" + i].Style = _dtlStyle1;
            }
        }

        private void FormatAgentCreditPresetCell(ExcelWorksheet ws, int _creditPresetFirstRow) {
            int _creditPresetFirstRelateiveRow = _creditPresetFirstRow + 1;

            //Detail
            CellStyle _dtlStyle1 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _dtlStyle1.Font = new ExcelFont {
                Name = "微軟正黑體",
                Size = 240,
                Weight = ExcelFont.BoldWeight
            };

            _dtlStyle1.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(234, 234, 234), Color.Empty);
            _dtlStyle1.Borders.SetBorders(MultipleBorders.Outside, Color.White, LineStyle.Thin);

            //標題
            CellStyle _titleStyle = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _titleStyle.Font = new ExcelFont {
                Name = "微軟正黑體",
                Size = 280,
                Weight = ExcelFont.BoldWeight,
                Color = Color.White
            };

            _titleStyle.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(247, 150, 70), Color.Empty);
            _titleStyle.Borders.SetBorders(MultipleBorders.Outside, Color.White, LineStyle.Thin);

            //Cell Style
            ws.Cells["A" + _creditPresetFirstRelateiveRow].Style = _titleStyle;
            ws.Cells["B" + _creditPresetFirstRelateiveRow].Style = _titleStyle;
            ws.Cells["C" + _creditPresetFirstRelateiveRow].Style = _titleStyle;
            ws.Cells["D" + _creditPresetFirstRelateiveRow].Style = _titleStyle;
            ws.Cells["E" + _creditPresetFirstRelateiveRow].Style = _titleStyle;
            ws.Cells["F" + _creditPresetFirstRelateiveRow].Style = _titleStyle;
            for (int i = _creditPresetFirstRelateiveRow + 1; i <= RelativeCurrRow; i++) {
                ws.Cells["A" + i].Style = _dtlStyle1;
                ws.Cells["B" + i].Style = _dtlStyle1;
                ws.Cells["C" + i].Style = _dtlStyle1;
                ws.Cells["D" + i].Style = _dtlStyle1;
                ws.Cells["E" + i].Style = _dtlStyle1;
                ws.Cells["F" + i].Style = _dtlStyle1;
            }
        }

        private void FormatCreditSummaryCell(ExcelWorksheet ws, int _creditSummaryFirstRow) {
            int _creditSummaryFirstRelateiveRow = _creditSummaryFirstRow + 1;

            //Label
            CellStyle _dtlStyle1 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _dtlStyle1.Font = new ExcelFont {
                Name = "微軟正黑體",
                Size = 240,
                Weight = ExcelFont.BoldWeight
            };

            _dtlStyle1.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(217, 217, 217), Color.Empty);
            _dtlStyle1.Borders.SetBorders(MultipleBorders.Outside, Color.White, LineStyle.Thin);

            //Dtl
            CellStyle _dtlStyle2 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _dtlStyle2.Font = new ExcelFont {
                Name = "微軟正黑體",
                Size = 240,
                Weight = ExcelFont.BoldWeight
            };

            _dtlStyle2.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(234, 234, 234), Color.Empty);
            _dtlStyle2.Borders.SetBorders(MultipleBorders.Outside, Color.White, LineStyle.Thin);

            //標題
            CellStyle _titleStyle = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _titleStyle.Font = new ExcelFont {
                Name = "微軟正黑體",
                Size = 280,
                Weight = ExcelFont.BoldWeight,
                Color = Color.White
            };

            _titleStyle.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(155, 187, 89), Color.Empty);
            _titleStyle.Borders.SetBorders(MultipleBorders.Outside, Color.White, LineStyle.Thin);

            //Merge Cell
            for (int i = _creditSummaryFirstRow; i <= CurrRow; i++) {
                ws.Cells.GetSubrangeAbsolute(i, 0, i, 1).Merged = true;
            }

            //Cell Style
            ws.Cells["A" + _creditSummaryFirstRelateiveRow].Style = _titleStyle;
            ws.Cells["C" + _creditSummaryFirstRelateiveRow].Style = _titleStyle;
            ws.Cells["D" + _creditSummaryFirstRelateiveRow].Style = _titleStyle;
            for (int i = _creditSummaryFirstRelateiveRow + 1; i <= RelativeCurrRow; i++) {
                ws.Cells["A" + i].Style = _dtlStyle1;
                ws.Cells["C" + i].Style = _dtlStyle2;
                ws.Cells["D" + i].Style = _dtlStyle2;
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

        #region Sheet 2

        private void GenMDSheet2(int StartYear, int EndYear, List<GetRptMDWinLossMthDtlResult> LstMDDtl, ExcelWorksheet _ws) {
            _ws.Name = Lang.txtMDWinlossData;


            _ws.Cells["B2"].Value = "Info";
            _ws.Cells["D3"].Value = "(" + __valCollect["pLocationName"] + "區數據)";
            _ws.Cells["H2"].Value = "A";
            _ws.Cells["I3"].Value = "<" + Lang.txtMDWinlossData + ">";
            _ws.Cells["O2"].Value = "B";
            _ws.Cells["P3"].Value = "<" + Lang.txtMDWinlossData + ">";
            _ws.Cells["V2"].Value = Lang.global_txtShortenOperation;
            _ws.Cells["W3"].Value = "<" + Lang.txtMDWinlossData + ">";
            _ws.Cells["AA2"].Value = Lang.global_txtShortenForeign;
            _ws.Cells["AB3"].Value = "<" + Lang.txtMDWinlossData + ">";
            SetSheet2TitleStyle(_ws);

            //Column Name
            string col_Cash = Lang.txtCash;
            string col_Marker = Lang.txtEngMarker;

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
                setDtlColumn(_ws, CurDtlRow, "I", EndYear.ToString(), col_PlaceCnt, col_MaxCustCapital, col_OverDue, col_RetuenM, "");
                //A Column
                setDtlColumn(_ws, CurDtlRow, "A", EndYear.ToString(), col_Cash, col_Marker, col_ROLLING, col_WinLoss, col_WinLossPercertage);
                //B Column
                setDtlColumn(_ws, CurDtlRow, "B", EndYear.ToString(), col_Cash, col_Marker, col_ROLLING, col_WinLoss, col_WinLossPercertage);
                //Y Column
                setDtlColumn(_ws, CurDtlRow, "Y", EndYear.ToString(), col_Cash, col_Marker, col_ROLLING, col_WinLoss, col_WinLossPercertage);
                //F Column
                setDtlColumn(_ws, CurDtlRow, "F", EndYear.ToString(), col_Cash, col_Marker, col_ROLLING, col_WinLoss, col_WinLossPercertage);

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
            ws.Columns["N"].Width = 500;
            ws.Columns["U"].Width = 500;
            ws.Columns["Z"].Width = 500;



            ws.Cells.GetSubrangeAbsolute(1, 1, 2, 1).Merged = true;

            ws.Cells.GetSubrangeAbsolute(1, 7, 2, 7).Merged = true;
            ws.Cells.GetSubrangeAbsolute(2, 8, 2, 10).Merged = true;

            ws.Cells.GetSubrangeAbsolute(1, 14, 2, 14).Merged = true;
            ws.Cells.GetSubrangeAbsolute(2, 15, 2, 17).Merged = true;

            ws.Cells.GetSubrangeAbsolute(1, 21, 2, 21).Merged = true;
            ws.Cells.GetSubrangeAbsolute(2, 22, 2, 24).Merged = true;

            ws.Cells.GetSubrangeAbsolute(1, 26, 2, 26).Merged = true;
            ws.Cells.GetSubrangeAbsolute(2, 27, 2, 29).Merged = true;


            ws.Cells["B2"].Style = _style1;
            _style2.Font.Color = Color.FromArgb(204, 0, 204);
            ws.Cells["D3"].Style = _style3;
            ws.Cells["H2"].Style = _style2;
            ws.Cells["I3"].Style = _style3;
            _style2.Font.Color = Color.FromArgb(0, 112, 192);
            ws.Cells["O2"].Style = _style2;
            ws.Cells["P3"].Style = _style3;
            _style2.Font.Color = Color.FromArgb(0, 176, 80);
            ws.Cells["V2"].Style = _style2;
            ws.Cells["W3"].Style = _style3;
            _style2.Font.Color = Color.FromArgb(151, 71, 6);
            ws.Cells["AA2"].Style = _style2;
            ws.Cells["AB3"].Style = _style3;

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
                    GetDtlTableColor.wEndColumn = 12;
                    break;
                case "B":
                    GetDtlTableColor.wColumnHeaderColor = Color.FromArgb(79, 129, 189);
                    GetDtlTableColor.wRowColor = Color.FromArgb(220, 230, 241);
                    GetDtlTableColor.wAnnualColor = Color.FromArgb(0, 112, 192);
                    GetDtlTableColor.wStarColumn = 14;
                    GetDtlTableColor.wEndColumn = 19;
                    break;
                case "Y":
                    GetDtlTableColor.wColumnHeaderColor = Color.FromArgb(155, 187, 89);
                    GetDtlTableColor.wRowColor = Color.FromArgb(235, 241, 222);
                    GetDtlTableColor.wAnnualColor = Color.FromArgb(0, 176, 80);
                    GetDtlTableColor.wStarColumn = 21;
                    GetDtlTableColor.wEndColumn = 24;
                    break;
                case "F":
                    GetDtlTableColor.wColumnHeaderColor = Color.FromArgb(247, 150, 70);
                    GetDtlTableColor.wRowColor = Color.FromArgb(253, 233, 217);
                    GetDtlTableColor.wAnnualColor = Color.FromArgb(151, 71, 6);
                    GetDtlTableColor.wStarColumn = 26;
                    GetDtlTableColor.wEndColumn = 29;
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

        private void setDtlColumn(ExcelWorksheet pWS, int pCurRow, string pType, string pValue1,
            string pValue2, string pValue3, string pValue4, string pValue5 = "", string pValue6 = "") {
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
                    pWS.Cells["L" + pCurRow].Value = pValue5;
                    pWS.Cells["M" + pCurRow].Value = pValue6;

                    break;
                case "B":
                    //B Column
                    pWS.Cells["O" + pCurRow].Value = pValue1;
                    pWS.Cells["P" + pCurRow].Value = pValue2;
                    pWS.Cells["Q" + pCurRow].Value = pValue3;
                    pWS.Cells["R" + pCurRow].Value = pValue4;
                    pWS.Cells["S" + pCurRow].Value = pValue5;
                    pWS.Cells["T" + pCurRow].Value = pValue6;
                    break;

                case "Y":
                    //Y Column
                    pWS.Cells["V" + pCurRow].Value = pValue1;
                    //  pWS.Cells["W" + pCurRow].Value = pValue2;
                    //  pWS.Cells["X" + pCurRow].Value = pValue3;
                    pWS.Cells["W" + pCurRow].Value = pValue4;
                    pWS.Cells["X" + pCurRow].Value = pValue5;
                    pWS.Cells["Y" + pCurRow].Value = pValue6;
                    break;

                case "F":
                    //F Column
                    pWS.Cells["AA" + pCurRow].Value = pValue1;
                    //  pWS.Cells["AD" + pCurRow].Value = pValue2;
                    //  pWS.Cells["AE" + pCurRow].Value = pValue3;
                    pWS.Cells["AB" + pCurRow].Value = pValue4;
                    pWS.Cells["AC" + pCurRow].Value = pValue5;
                    pWS.Cells["AD" + pCurRow].Value = pValue6;
                    break;

                default:
                    break;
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

            string cash = FormatDtlAmountDisplay("Cash", pGetMDWinDTLResult.wCash);
            string marker = FormatDtlAmountDisplay("Marker", pGetMDWinDTLResult.wMarker);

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
                    pWS.Cells["I" + pCurRow].Value = cash;
                    pWS.Cells["J" + pCurRow].Value = marker;
                    pWS.Cells["K" + pCurRow].Value = Rolling;
                    pWS.Cells["L" + pCurRow].Value = WinLoss;
                    pWS.Cells["M" + pCurRow].Value = WinLossPercert;
                    break;
                case "B":
                    //B Column
                    pWS.Cells["O" + pCurRow].Value = pMthColVal;
                    pWS.Cells["P" + pCurRow].Value = cash;
                    pWS.Cells["Q" + pCurRow].Value = marker;
                    pWS.Cells["R" + pCurRow].Value = Rolling;
                    pWS.Cells["S" + pCurRow].Value = WinLoss;
                    pWS.Cells["T" + pCurRow].Value = WinLossPercert;
                    break;

                case "Y":
                    //Y Column
                    pWS.Cells["V" + pCurRow].Value = pMthColVal;
                    // pWS.Cells["W" + pCurRow].Value = cash;
                    //pWS.Cells["X" + pCurRow].Value = marker;
                    pWS.Cells["W" + pCurRow].Value = Rolling;
                    pWS.Cells["X" + pCurRow].Value = WinLoss;
                    pWS.Cells["Y" + pCurRow].Value = WinLossPercert;
                    break;

                case "F":
                    //F Column
                    pWS.Cells["AA" + pCurRow].Value = pMthColVal;
                    //  pWS.Cells["AD" + pCurRow].Value = cash;
                    //   pWS.Cells["AE" + pCurRow].Value = marker;
                    pWS.Cells["AB" + pCurRow].Value = Rolling;
                    pWS.Cells["AC" + pCurRow].Value = WinLoss;
                    pWS.Cells["AD" + pCurRow].Value = WinLossPercert;
                    break;

                default:
                    break;
            }
        }

        private string FormatDtlAmountDisplay(string pAmountType, decimal pValue) {
            if (pValue != 0) {
                switch (pAmountType) {
                    case "WinLoss":
                    case "ReturnM":
                    case "Cash":
                    case "Marker":
                        if (pIncludeDecimal == "Y")
                            return (pValue / 10000).ToString(ConstantString.STR_AMT_FORMAT_THREE);
                        else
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
                    case "Rolling":
                        return (pValue / 10000).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                        break;

                }
            }

            return "0";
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
            result.wCash = 0;
            result.wMarker = 0;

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
                    result.wCash = Convert.ToDecimal(pLst.Where(x => x.wShowType.Equals(pType) && x.wAmountType.Equals("Cash")
                                       && x.wYearMth.Equals(pYearMth)).FirstOrDefault()?.wValue ?? 0);
                    result.wMarker = Convert.ToDecimal(pLst.Where(x => x.wShowType.Equals(pType) && x.wAmountType.Equals("Marker")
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
            result.wMarker = 0;
            result.wCash = 0;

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

                    decimal TotalCash = Convert.ToDecimal(pLst.Where(x => x.wShowType.Equals(pType) && x.wAmountType.Equals("Cash")
                               && x.wYearMth.Substring(0, 4).Equals(pYear.ToString())).Sum(x => x.wValue));
                    decimal TotalMarker = Convert.ToDecimal(pLst.Where(x => x.wShowType.Equals(pType) && x.wAmountType.Equals("Marker")
                               && x.wYearMth.Substring(0, 4).Equals(pYear.ToString())).Sum(x => x.wValue));

                    result.wRolling = TotalRolling;
                    result.wWinLoss = TotalWinLoss;
                    result.wReturnM = TotalReturnM;
                    result.wExpireDue = TotalExpireDue;
                    result.wPlaceCnt = TotalPlaceCnt;
                    result.wMaxCustCapital = TotalMaxCustCapital;
                    result.wCash = TotalCash;
                    result.wMarker = TotalMarker;
                }
            }


            return result;
        }
        #endregion
    }

}
