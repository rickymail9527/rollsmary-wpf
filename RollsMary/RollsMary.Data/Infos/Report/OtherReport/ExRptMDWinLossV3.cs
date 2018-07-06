using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share.Global;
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
        private bool _PrintPDF = true;
        private bool _PrintImage = true;
        private decimal? _pCompAmount = 0;
        private decimal? _pThisMthCompAmount = 0;

        public ExRptMDWinLossV3(NameValueCollection valCollect, String ReturnType) {
            __valCollect = valCollect;
            _PrintPDF = (ReturnType == "PDF");
            _PrintImage = (ReturnType == "JPG");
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
            public decimal wReturnW { get; set; }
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
            //pYear = __valCollect["pYear"];


            string _templatePath = __currDirectory + "ExcelTemplate\\RptMDWinLossFormV3.xlsx";
            pYear = DateTime.Now.Year.ToString();
            pMonth = DateTime.Now.Month.ToString();
            //pYear = "2015";
            //pMonth = "10";
            if (pMonth.Length == 1) pMonth = "0" + pMonth;
            //int EndYear = DateTime.Now.Year;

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
                var _Task_MDDtl = Task.Run(() => _info.GetRptMDWinLossMthDtl_ByYear(pAgentCodeIn, pShowSubLevel, pLocation, pYear).ToList());
                //var _Task_CreditPreset = Task.Run(() => _info.GetAgentCreditPreset_AgentCodeIn(pAgentCodeIn).ToList());
                var _Task_MDLabel = Task.Run(() => _info.GetRptMDLabel(pAgentCodeIn).ToList());
                var _Task_ContactCount = Task.Run(() => _info.GetAgentContactCount(pAgentCodeIn, "zh-tw").ToList());
                var _Task_ContactDtl = Task.Run(() => _info.GetAgentContactDtl(pAgentCodeIn, 5, "zh-tw").ToList());
                var _Task_MDGift = Task.Run(() => _info.GetRptMDGift(pAgentCodeIn).ToList());
                var _Task_SuggestCompAmt = Task.Run(() => _info.GetSuggestCompAmount(pAgentCodeIn, pYear + DateTime.Now.Month.ToString(), ref _pCompAmount, ref _pThisMthCompAmount));
                var _Task_AgentMthBal = Task.Run(() => _info.GetMDWinLossAgentMthBal(pYear, pAgentCodeIn, "").ToList());
                var _Task_MDAsset = Task.Run(() => _info.GetMDAssetByCurrCode(pAgentCodeIn, pYear, pMonth).ToList());
                var _Task_MDLastCheckIn = Task.Run(() => _info.GetMDLastCheckInInfo(pAgentCodeIn).ToList());
                var _Task_MDPoint = Task.Run(() => _info.GetAgentPointExp_V2(pYear + pMonth, pAgentCodeIn, LoginInfo.wLineGrp).ToList());
                var _Task_MDCreditHistory = Task.Run(() => _info.GetMDCreditHistory(pYear + pMonth, pAgentCodeIn).ToList());
                //System.Diagnostics.Debug.WriteLine("-------------------------------------Jacky Check Start DB");
                Task.WaitAll(_Task_WLInfo, _Task_Credit, _Task_AgentRelation, _Task_MDDtl, _Task_MDLabel, _Task_ContactCount, _Task_ContactDtl, _Task_MDGift);
                //System.Diagnostics.Debug.WriteLine("-------------------------------------Jacky Check END DB");

                List<GetRptMDWinLossInfoV2Result> LstMDInfo = _Task_WLInfo.Result;
                List<GetAgentRelationResult> LstAgentRelation = _Task_AgentRelation.Result;
                List<GetAgentCredit_AgentCodeIn_V2Result> LstAgentCredit = _Task_Credit.Result;
                List<GetRptMDWinLossMthDtl_ByYearResult> LstMDDtl = _Task_MDDtl.Result;
                //List<GetAgentCreditPreset_AgentCodeInResult> LstAgentCreditPreset = _Task_CreditPreset.Result;
                List<GetRptMDLabelResult> LstAgentLabel = _Task_MDLabel.Result;
                List<GetAgentContactCountResult> LstContactCount = _Task_ContactCount.Result;
                List<GetAgentContactDtlResult> LstContactDtl = _Task_ContactDtl.Result;
                List<GetRptMDGiftResult> LstGiftDtl = _Task_MDGift.Result;
                List<GetMDWinLossAgentMthBalResult> LstAgentMthBal = _Task_AgentMthBal.Result;
                List<GetMDAssetByCurrCodeResult> LstMDAsset = _Task_MDAsset.Result;
                GetMDLastCheckInInfoResult LstMDLastCheckIn = _Task_MDLastCheckIn.Result.FirstOrDefault();
                List<GetAgentPointExp_V2Result> LstMDpoint = _Task_MDPoint.Result;
                List<GetMDCreditHistoryResult> LstMDCreditHistory = _Task_MDCreditHistory.Result;

                //System.Diagnostics.Debug.WriteLine("-------------------------------------Jacky Check Start PHOTO");
                MemoryStream wPhoto = getPhoto(Convert.ToInt64(pAgentCodeIn), FileCategory.AGENT.ToString(), FileType.ID.ToString(), 20, 1);
                MemoryStream wBossPhoto = null;
                if (!string.IsNullOrEmpty(LstMDInfo[0].wMDBossCodeIn)) {
                    wBossPhoto = getPhoto(Convert.ToInt64(LstMDInfo[0].wMDBossCodeIn), FileCategory.AGENT.ToString(), FileType.PHOTO.ToString(), 20, 1);
                }

                int _excelSheet = 0;

                ExcelWorksheet _ws = __excel.Worksheets[_excelSheet];

                GenMDSheet(pYear, LstMDInfo, LstMDDtl, LstAgentRelation, LstAgentCredit, LstAgentLabel, LstContactCount, LstContactDtl, LstGiftDtl,
                    LstAgentMthBal, LstMDAsset, LstMDLastCheckIn, LstMDpoint, LstMDCreditHistory, wPhoto, wBossPhoto, _ws);

                // }
                //System.Diagnostics.Debug.WriteLine("-------------------------------------Jacky Check END");
                if (_PrintPDF || _PrintImage) {
                    var printOptions = _ws.PrintOptions;
                    printOptions.HorizontalCentered = true;
                    printOptions.VerticalCentered = false;
                    printOptions.FitToPage = true;
                    printOptions.LeftMargin = 0;
                    printOptions.RightMargin = 0;
                    printOptions.TopMargin = 0;
                    printOptions.BottomMargin = 0;
                    printOptions.PaperType = PaperType.A4;
                    printOptions.UseStartPageNumber = false;

                    if (_PrintPDF)
                        return ExportPDF(__excel);
                    else

                        return ExportImage(__excel);
                } else {
                    //ExportImage(__excel);
                    return ExportExcelStream(__excel);
                }
            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }
            return __streamArr;
        }

        private void GenMDSheet(string pYear, List<GetRptMDWinLossInfoV2Result> LstMDInfo, List<GetRptMDWinLossMthDtl_ByYearResult> LstMDDtl, List<GetAgentRelationResult> LstAgentRelation, List<GetAgentCredit_AgentCodeIn_V2Result> LstAgentCredit,
            List<GetRptMDLabelResult> LstAgentLabel, List<GetAgentContactCountResult> LstContactCount,
            List<GetAgentContactDtlResult> LstContactDtl, List<GetRptMDGiftResult> LstGiftDtl, List<GetMDWinLossAgentMthBalResult> LstAgentMthBal, List<GetMDAssetByCurrCodeResult> LstMDAsset, GetMDLastCheckInInfoResult LstMDLastCheckIn,
            List<GetAgentPointExp_V2Result> LstMDpoint, List<GetMDCreditHistoryResult> LstMDCreditHistory, MemoryStream wPhoto, MemoryStream wBossPhoto, ExcelWorksheet _ws) {
            //Default Width
            _ws.Columns[0].Width = 5500;
            _ws.Columns[1].Width = 6500;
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

            if (pShowSubLevel == "N") _ws.Cells["B1"].Value = "[" + Lang.txtMDWinlossData_NoSubLv + "]";
            if (pLocation == "")
                _ws.Cells["D1"].Value = "[" + Lang.txtAllRegion + "]";
            else
                _ws.Cells["D1"].Value = "[" + Share.Utils.GetLangByKey("txt" + pLocation) + "]";



            //戶口
            #region
            _ws.Cells["B2"].Value = LstMDInfo[0].wAgentCode_Old.ToString() + " " + LstMDInfo[0].wCName.ToString() + " (" + LstMDInfo[0].wNickName.ToString() + ")";
            _ws.Cells["G2"].Value = LstMDInfo[0].wAgentType;
            _ws.Cells["D3"].Value = LstMDInfo[0].wProvince;
            _ws.Cells["D4"].Value = (LstMDInfo[0].wBirthDate ?? DateTime.Now).ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY);
            _ws.Cells["D5"].Value = LstMDInfo[0].wAge.ToString();
            _ws.Cells["D6"].Value = (LstMDInfo[0].wCreateDate ?? DateTime.Now).ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY);

            var totalDays = (DateTime.Now - LstMDInfo[0].wCreateDate.Value).TotalDays;
            var totalYears = Math.Truncate(totalDays / 365);
            var totalMonths = Math.Truncate((totalDays % 365) / 30);
            var remainingDays = Math.Truncate((totalDays % 365) % 30);

            _ws.Cells["D7"].Value = totalYears.ToString() + Lang.year + totalMonths.ToString() + Lang.month + remainingDays.ToString() + Lang.txtSunday;
            _ws.Cells["D8"].Value = LstMDInfo[0].wTeamFollow.ToString();
            _ws.Cells["D9"].Value = LstMDInfo[0].wSex == 'M' ? Lang.txtSexOptM : Lang.txtSexOptF;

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
            #endregion

            //幕後老闆資料
            #region
            if (wBossPhoto != null)
                _ws.Pictures.Add(wBossPhoto, PositioningMode.FreeFloating,
                new AnchorCell(_ws.Columns["F"], _ws.Rows[13], 100000, 50000), 270, 229,
                ExcelPictureFormat.Jpeg);
            if (!string.IsNullOrEmpty(LstMDInfo[0].wMDBossCodeIn)) {

                _ws.Cells["D14"].Value = LstMDInfo[0].wMDBossName + " (" + LstMDInfo[0].wMDBossNickName + ")";

                _ws.Cells["D15"].Value = LstMDInfo[0].wMDBossProvince;

                _ws.Cells["D16"].Value = (LstMDInfo[0].wMDBossBirthDate ?? DateTime.Now).ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY);

                _ws.Cells["D17"].Value = LstMDInfo[0].wMDBossAge;

                _ws.Cells["D18"].Value = LstMDInfo[0].wMDBossSex == 'M' ? Lang.txtSexOptM : Lang.txtSexOptF;
            }
            #endregion

            //上線戶口
            #region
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
            #endregion

            //接觸歷史
            #region 接觸歷史

            CurrRow++;
            if (!_PrintImage) {
                _ws.HorizontalPageBreaks.Add(CurrRow);
            }

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtContactHistory;
            FormatFreeStyle(_ws, "B", CurrRow, Color.FromArgb(219, 68, 55), Color.FromArgb(219, 68, 55), Color.White,
               600, HorizontalAlignmentStyle.Left, false, "", true, 1, 7);
            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = LstContactCount.Where(x => x.wCode == "03").Select(x => x.wTitle).FirstOrDefault();
            _ws.Cells["C" + (CurrRow + 1)].Value = LstContactCount.Where(x => x.wCode == "05").Select(x => x.wTitle).FirstOrDefault();
            _ws.Cells["H" + (CurrRow + 1)].Value = Lang.txtTotalDinnerCount;
            FormatContactTitle(_ws, CurrRow);
            CurrRow++;
            decimal _ContactTotal = (decimal)LstContactCount.Where(x => (x.wCode == "03" || x.wCode == "05")).Select(x => x.wConactCount).Sum();
            _ws.Cells["B" + (CurrRow + 1)].Value = GetContactValue((decimal)LstContactCount.Where(x => x.wCode == "03").Select(x => x.wConactCount).FirstOrDefault(), _ContactTotal);
            _ws.Cells["C" + (CurrRow + 1)].Value = GetContactValue((decimal)LstContactCount.Where(x => x.wCode == "05").Select(x => x.wConactCount).FirstOrDefault(), _ContactTotal);
            _ws.Cells["H" + (CurrRow + 1)].Value = _ContactTotal;
            FormatContactValue(_ws, CurrRow);
            CurrRow += 2;
            _ws.Cells["B" + (CurrRow + 1)].Value = LstContactCount.Where(x => x.wCode == "02").Select(x => x.wTitle).FirstOrDefault();
            _ws.Cells["C" + (CurrRow + 1)].Value = LstContactCount.Where(x => x.wCode == "09").Select(x => x.wTitle).FirstOrDefault();
            _ws.Cells["D" + (CurrRow + 1)].Value = LstContactCount.Where(x => x.wCode == "10").Select(x => x.wTitle).FirstOrDefault();
            _ws.Cells["E" + (CurrRow + 1)].Value = LstContactCount.Where(x => x.wCode == "11").Select(x => x.wTitle).FirstOrDefault();
            _ws.Cells["F" + (CurrRow + 1)].Value = LstContactCount.Where(x => x.wCode == "12").Select(x => x.wTitle).FirstOrDefault();
            _ws.Cells["H" + (CurrRow + 1)].Value = Lang.txtTotalHospitalityCount;
            FormatContactTitle(_ws, CurrRow);
            CurrRow++;
            _ContactTotal = (decimal)LstContactCount.Where(x => (x.wCode == "02" || x.wCode == "09" || x.wCode == "10" || x.wCode == "11" || x.wCode == "12")).Select(x => x.wConactCount).Sum();
            _ws.Cells["B" + (CurrRow + 1)].Value = GetContactValue((decimal)LstContactCount.Where(x => x.wCode == "02").Select(x => x.wConactCount).FirstOrDefault(), _ContactTotal);
            _ws.Cells["C" + (CurrRow + 1)].Value = GetContactValue((decimal)LstContactCount.Where(x => x.wCode == "09").Select(x => x.wConactCount).FirstOrDefault(), _ContactTotal);
            _ws.Cells["D" + (CurrRow + 1)].Value = GetContactValue((decimal)LstContactCount.Where(x => x.wCode == "10").Select(x => x.wConactCount).FirstOrDefault(), _ContactTotal);
            _ws.Cells["E" + (CurrRow + 1)].Value = GetContactValue((decimal)LstContactCount.Where(x => x.wCode == "11").Select(x => x.wConactCount).FirstOrDefault(), _ContactTotal);
            _ws.Cells["F" + (CurrRow + 1)].Value = GetContactValue((decimal)LstContactCount.Where(x => x.wCode == "12").Select(x => x.wConactCount).FirstOrDefault(), _ContactTotal);
            _ws.Cells["H" + (CurrRow + 1)].Value = _ContactTotal;
            FormatContactValue(_ws, CurrRow);
            CurrRow += 2;
            _ws.Cells["B" + (CurrRow + 1)].Value = LstContactCount.Where(x => x.wCode == "03").Select(x => x.wTitle).FirstOrDefault();
            _ws.Cells["C" + (CurrRow + 1)].Value = LstContactCount.Where(x => x.wCode == "06").Select(x => x.wTitle).FirstOrDefault();
            _ws.Cells["D" + (CurrRow + 1)].Value = LstContactCount.Where(x => x.wCode == "01").Select(x => x.wTitle).FirstOrDefault();
            _ws.Cells["E" + (CurrRow + 1)].Value = LstContactCount.Where(x => x.wCode == "07").Select(x => x.wTitle).FirstOrDefault();
            _ws.Cells["F" + (CurrRow + 1)].Value = LstContactCount.Where(x => x.wCode == "08").Select(x => x.wTitle).FirstOrDefault();
            _ws.Cells["H" + (CurrRow + 1)].Value = Lang.txtTotalMeeting;
            FormatContactTitle(_ws, CurrRow);
            CurrRow++;
            _ContactTotal = (decimal)LstContactCount.Where(x => (x.wCode == "03" || x.wCode == "06" || x.wCode == "01" || x.wCode == "07" || x.wCode == "08")).Select(x => x.wConactCount).Sum();
            _ws.Cells["B" + (CurrRow + 1)].Value = GetContactValue((decimal)LstContactCount.Where(x => x.wCode == "03").Select(x => x.wConactCount).FirstOrDefault(), _ContactTotal);
            _ws.Cells["C" + (CurrRow + 1)].Value = GetContactValue((decimal)LstContactCount.Where(x => x.wCode == "06").Select(x => x.wConactCount).FirstOrDefault(), _ContactTotal);
            _ws.Cells["D" + (CurrRow + 1)].Value = GetContactValue((decimal)LstContactCount.Where(x => x.wCode == "01").Select(x => x.wConactCount).FirstOrDefault(), _ContactTotal);
            _ws.Cells["E" + (CurrRow + 1)].Value = GetContactValue((decimal)LstContactCount.Where(x => x.wCode == "07").Select(x => x.wConactCount).FirstOrDefault(), _ContactTotal);
            _ws.Cells["F" + (CurrRow + 1)].Value = GetContactValue((decimal)LstContactCount.Where(x => x.wCode == "08").Select(x => x.wConactCount).FirstOrDefault(), _ContactTotal);
            _ws.Cells["H" + (CurrRow + 1)].Value = _ContactTotal;
            FormatContactValue(_ws, CurrRow);
            CurrRow += 2;
            _ws.Cells["H" + (CurrRow + 1)].Value = Lang.txtTotalContact;
            FormatContactTitle(_ws, CurrRow);
            CurrRow++;
            _ws.Cells["H" + (CurrRow + 1)].Value = LstContactCount.Select(x => x.wConactCount).Sum();
            FormatContactValue(_ws, CurrRow);

            #endregion

            //最後五次接觸
            #region
            CurrRow += 2;
            int _contactDtlFirstRow = CurrRow;

            _ws.Cells["B" + RelativeCurrRow].Value = Lang.txtContactDate;
            _ws.Cells["C" + RelativeCurrRow].Value = Lang.global_txtType;
            _ws.Cells["D" + RelativeCurrRow].Value = Lang.wContactTypeName;
            _ws.Cells["H" + RelativeCurrRow].Value = Lang.txtOwner;
            //_ws.Cells["E" + RelativeCurrRow].Value = Lang.wContent;
            FormatContactHistoryTitle(_ws, CurrRow);
            if (LstContactDtl.Count > 0) {
                foreach (GetAgentContactDtlResult c in LstContactDtl) {
                    CurrRow++;
                    _ws.Cells["B" + RelativeCurrRow].Value = c.wContentDate.ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY);
                    _ws.Cells["C" + RelativeCurrRow].Value = c.wType;
                    _ws.Cells["D" + RelativeCurrRow].Value = c.wContactTypeName;
                    _ws.Cells["H" + RelativeCurrRow].Value = c.wFollowCName;
                    //_ws.Cells["E" + RelativeCurrRow].Value = c.wContent;
                    FormatContactHistoryDtl(_ws, CurrRow);
                }
            }
            #endregion

            //積分餘額
            #region 積分餘額
            CurrRow += 2;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtPointBalance;
            FormatFreeStyle(_ws, "B", CurrRow, Color.FromArgb(1, 82, 163), Color.FromArgb(1, 82, 163), Color.White,
               600, HorizontalAlignmentStyle.Left, false, "", true, 1, 6);
            _ws.Cells["H" + (CurrRow + 1)].Value = Lang.txtTotalScore;
            FormatFreeStyle(_ws, "H", CurrRow, Color.FromArgb(1, 82, 163), Color.FromArgb(1, 82, 163), Color.White,
               320, HorizontalAlignmentStyle.Right);

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtHKD;
            _ws.Cells["C" + (CurrRow + 1)].Value = Lang.txtCNY;
            _ws.Cells["D" + (CurrRow + 1)].Value = Lang.txtPHP;
            _ws.Cells["E" + (CurrRow + 1)].Value = Lang.txtTWD;
            _ws.Cells["F" + (CurrRow + 1)].Value = Lang.txtAUD;
            _ws.Cells["G" + (CurrRow + 1)].Value = Lang.type_CounterChipCode_KRW;
            _ws.Cells["H" + (CurrRow + 1)].Value = Lang.txtUSD;
            FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, Color.FromArgb(128, 128, 128),
                320, HorizontalAlignmentStyle.Center, true, "H");

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = (LstMDpoint.Where(x => x.wType == "SHARE_POINT_REMAIN" && x.wCurrCode == "HKD").Sum(x => x.wAmount_Share) ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            _ws.Cells["C" + (CurrRow + 1)].Value = (LstMDpoint.Where(x => x.wType == "SHARE_POINT_REMAIN" && x.wCurrCode == "CNY").Sum(x => x.wAmount_Share) ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            _ws.Cells["D" + (CurrRow + 1)].Value = (LstMDpoint.Where(x => x.wType == "SHARE_POINT_REMAIN" && x.wCurrCode == "PHP").Sum(x => x.wAmount_Share) ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            _ws.Cells["E" + (CurrRow + 1)].Value = (LstMDpoint.Where(x => x.wType == "SHARE_POINT_REMAIN" && x.wCurrCode == "TWD").Sum(x => x.wAmount_Share) ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            _ws.Cells["F" + (CurrRow + 1)].Value = (LstMDpoint.Where(x => x.wType == "SHARE_POINT_REMAIN" && x.wCurrCode == "AUD").Sum(x => x.wAmount_Share) ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            _ws.Cells["G" + (CurrRow + 1)].Value = (LstMDpoint.Where(x => x.wType == "SHARE_POINT_REMAIN" && x.wCurrCode == "KRW").Sum(x => x.wAmount_Share) ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            _ws.Cells["H" + (CurrRow + 1)].Value = (LstMDpoint.Where(x => x.wType == "SHARE_POINT_REMAIN" && x.wCurrCode == "USD").Sum(x => x.wAmount_Share) ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            FormatContactPointDtl(_ws, CurrRow, Color.FromArgb(3, 50, 148), true);

            CurrRow += 2;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtNonSharePoint;
            FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, Color.FromArgb(128, 128, 128),
                600, HorizontalAlignmentStyle.Left, false, "");
            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = (LstMDpoint.Where(x => x.wType == "NON_SHARE_REMAIN" && x.wCurrCode == "HKD").Sum(x => x.wAmount_Share) ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            _ws.Cells["C" + (CurrRow + 1)].Value = (LstMDpoint.Where(x => x.wType == "NON_SHARE_REMAIN" && x.wCurrCode == "CNY").Sum(x => x.wAmount_Share) ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            _ws.Cells["D" + (CurrRow + 1)].Value = (LstMDpoint.Where(x => x.wType == "NON_SHARE_REMAIN" && x.wCurrCode == "PHP").Sum(x => x.wAmount_Share) ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            _ws.Cells["E" + (CurrRow + 1)].Value = (LstMDpoint.Where(x => x.wType == "NON_SHARE_REMAIN" && x.wCurrCode == "TWD").Sum(x => x.wAmount_Share) ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            _ws.Cells["F" + (CurrRow + 1)].Value = (LstMDpoint.Where(x => x.wType == "NON_SHARE_REMAIN" && x.wCurrCode == "AUD").Sum(x => x.wAmount_Share) ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            _ws.Cells["G" + (CurrRow + 1)].Value = (LstMDpoint.Where(x => x.wType == "NON_SHARE_REMAIN" && x.wCurrCode == "KRW").Sum(x => x.wAmount_Share) ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            _ws.Cells["H" + (CurrRow + 1)].Value = (LstMDpoint.Where(x => x.wType == "NON_SHARE_REMAIN" && x.wCurrCode == "USD").Sum(x => x.wAmount_Share) ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            FormatContactPointDtl(_ws, CurrRow, Color.FromArgb(148, 138, 84), false);

            //前行程資訊
            CurrRow += 2;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtLastTravelInfo;
            _ws.Cells["D" + (CurrRow + 1)].Value = Lang.txtHKD + " | " + Lang.txtUnitM;
            _ws.Cells["F" + (CurrRow + 1)].Value = Lang.txtAvalGitAmount;
            _ws.Cells["H" + (CurrRow + 1)].Value = Lang.txtHKD + " | " + Lang.txtUnitD;
            FormatTravelGiftTitle(_ws, CurrRow);

            CurrRow++;
            int _TravelGiftFirstRow = CurrRow;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtMthCheckIn;
            _ws.Cells["C" + (CurrRow + 1)].Value = Lang.global_txtNumber + (LstMDLastCheckIn.wRollCount ?? 0).ToString() + Lang.Agent_txtGameType;

            _ws.Cells["F" + (CurrRow + 1)].Value = Lang.txtCurrentMonth;
            _ws.Cells["G" + (CurrRow + 1)].Value = "($" + (_pThisMthCompAmount ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT) + ")";

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtLastCheckInDistance;
            _ws.Cells["C" + (CurrRow + 1)].Value = (LstMDLastCheckIn.wDaysAfterLastCheckIn ?? 0).ToString() + Lang.txtday;

            _ws.Cells["F" + (CurrRow + 1)].Value = Lang.txtHistoryCount;
            _ws.Cells["G" + (CurrRow + 1)].Value = "$" + (_pCompAmount ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtLastWorkingDay;
            _ws.Cells["C" + (CurrRow + 1)].Value = LstMDLastCheckIn.wDaysAfterLastCheckInDate.Value.ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY);

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtHighestCaptial;
            _ws.Cells["C" + (CurrRow + 1)].Value = ((LstMDLastCheckIn.wMaxRollingKey ?? 0) / 10000).ToString(ConstantString.STR_TWO_FORMAT) + Lang.global_txt10k;

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtHistoryWinloss;

            if (LstMDLastCheckIn.wTotalWinLoss < 0)
                LstMDLastCheckIn.wTotalWinLoss = LstMDLastCheckIn.wTotalWinLoss * -1;

            _ws.Cells["C" + (CurrRow + 1)].Value = ((LstMDLastCheckIn.wTotalWinLoss ?? 0) / 10000).ToString(ConstantString.STR_TWO_FORMAT) + Lang.global_txt10k;

            _ws.Cells["D" + (CurrRow + 1)].Value = Lang.txtCustLoss;

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtHistoryRolling;
            _ws.Cells["C" + (CurrRow + 1)].Value = ((LstMDLastCheckIn.wTotalRolling ?? 0) / 10000).ToString(ConstantString.STR_TWO_FORMAT) + Lang.global_txt10k;

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtTotalWinlossRatio;
            _ws.Cells["C" + (CurrRow + 1)].Value = (LstMDLastCheckIn.wTotalWinLossRolling ?? 0).ToString(ConstantString.STR_PERCENT_FORMAT_SHORT);


            FormatTravelGiftDtl(_ws, _TravelGiftFirstRow, CurrRow);

            //禮遇記錄
            CurrRow += 2;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtGiftRecord;
            FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, Color.FromArgb(15, 157, 88),
                 600, HorizontalAlignmentStyle.Left, false, "");

            _ws.Cells["C" + (CurrRow + 1)].Value = Lang.txtCRMCost;
            _ws.Cells["D" + (CurrRow + 1)].Value = Lang.wTaskSheetTypeCode + " - " + Lang.txtQuerySubTaskType;
            _ws.Cells["E" + (CurrRow + 1)].Value = Lang.wRecipient;
            _ws.Cells["F" + (CurrRow + 1)].Value = Lang.wRemark;
            _ws.Cells["H" + (CurrRow + 1)].Value = Lang.txtHKD + " | " + Lang.txtUnitD;
            FormatFreeStyle(_ws, "C", CurrRow, Color.White, Color.White, Color.FromArgb(128, 128, 128),
                320, HorizontalAlignmentStyle.Center, true, "H");

            CurrRow++;
            if (LstGiftDtl.Count > 0) {
                foreach (var item in LstGiftDtl) {
                    _ws.Cells["B" + (CurrRow + 1)].Value = item.wDate.Value.ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY);
                    _ws.Cells["C" + (CurrRow + 1)].Value = "$" + item.wCost.Value.ToString(ConstantString.STR_AMT_FORMAT);
                    _ws.Cells["D" + (CurrRow + 1)].Value = item.wType + "-" + item.wSubType;
                    _ws.Cells["E" + (CurrRow + 1)].Value = item.wRecipient;
                    _ws.Cells["F" + (CurrRow + 1)].Value = item.wRemark;

                    FormatFreeStyle(_ws, "B", CurrRow, Color.FromArgb(242, 242, 242), Color.White, Color.FromArgb(0, 0, 0),
                       320, HorizontalAlignmentStyle.Left, true, "E");
                    FormatFreeStyle(_ws, "F", CurrRow, Color.FromArgb(242, 242, 242), Color.White, Color.FromArgb(0, 0, 0),
                       320, HorizontalAlignmentStyle.Left, false, "", true, 5, 7);
                    CurrRow++;

                }
            } else {
                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtNoGiftRecord;
            }

            #endregion

            //批額歷史
            #region

            CurrRow++;
            if (!_PrintImage) {
                _ws.HorizontalPageBreaks.Add(CurrRow);
            }

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtIOUHistory;
            FormatFreeStyle(_ws, "B", CurrRow, Color.FromArgb(255, 0, 102), Color.White, Color.White,
               600, HorizontalAlignmentStyle.Left, false, "", true, 1, 6);

            _ws.Cells["H" + (CurrRow + 1)].Value = Lang.txtHKD + " | " + Lang.txtUnitM;
            FormatFreeStyle(_ws, "H", CurrRow, Color.FromArgb(255, 0, 102), Color.White, Color.White,
               320, HorizontalAlignmentStyle.Right);

            CurrRow++;
            int _year = (LstMDCreditHistory.FirstOrDefault().wPeriod_Mth ?? 0) / 12;
            int _months = 0;
            if (_year > 0)
                _months = (LstMDCreditHistory.FirstOrDefault().wPeriod_Mth ?? 0) - (_year * 12);


            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtIOUYears + " | " + _year + " " + Lang.year + " " + _months + " " + Lang.month;
            FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, Color.FromArgb(0, 112, 192),
               400, HorizontalAlignmentStyle.Left, false, "", true, 1, 2);

            _ws.Cells["E" + (CurrRow + 1)].Value = Lang.txtAddAmt + " " + LstMDCreditHistory.FirstOrDefault().wCreditIncreaseCnt + Lang.txtTimes;
            _ws.Cells["F" + (CurrRow + 1)].Value = Lang.txtDecreaseAmt + " " + LstMDCreditHistory.FirstOrDefault().wCreditDecreaseCnt + Lang.txtTimes;
            _ws.Cells["G" + (CurrRow + 1)].Value = Lang.txtTempIOU + " " + LstMDCreditHistory.FirstOrDefault().wCreditPresetCnt + Lang.txtTimes;
            _ws.Cells["H" + (CurrRow + 1)].Value = Lang.CreditTypeStopM + " " + LstMDCreditHistory.FirstOrDefault().wStopMCnt + Lang.txtTimes;
            FormatFreeStyle(_ws, "E", CurrRow, Color.FromArgb(255, 0, 102), Color.White, Color.White,
               360, HorizontalAlignmentStyle.Left, true, "H");
            FormatFreeStyle(_ws, "G", CurrRow, Color.FromArgb(255, 0, 102), Color.White, Color.FromArgb(255, 255, 204),
               360, HorizontalAlignmentStyle.Left);

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtStart;
            _ws.Cells["C" + (CurrRow + 1)].Value = Lang.txtFollowEnd;
            _ws.Cells["D" + (CurrRow + 1)].Value = Lang.wCurrCode;
            _ws.Cells["E" + (CurrRow + 1)].Value = Lang.wTelbCreditType + "/" + Lang.wAmount;
            FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, Color.FromArgb(128, 128, 128),
               320, HorizontalAlignmentStyle.Center, true, "H");

            foreach (var item in LstMDCreditHistory) {
                CurrRow++;
                string _remark = "";
                Color _backColor = CurrRow % 2 == 0 ? Color.White : Color.FromArgb(242, 242, 242);
                Color _DateColor = item.wIsFirst == "N" ? Color.FromArgb(89, 89, 89) : Color.FromArgb(0, 112, 192);

                if (item.wURemark == "CIOU") _backColor = Color.FromArgb(255, 255, 204);

                //批額
                if ((item.wCreditAmtHKD ?? 0) > 0)
                    _remark = Lang.RollSourceType_CREDIT + " " + ((item.wCreditAmtHKD ?? 0) / 10000).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);

                //U可簽額
                if ((item.wCreditCapitalAmtHKD ?? 0) > 0) {
                    if (_remark != "") _remark = _remark + " | ";
                    _remark = _remark +
                        item.wURemark == "CIOU" ? Lang.txtMDCIOU + " " + ((item.wCreditCapitalAmtHKD ?? 0) / 10000).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT)
                                                : Lang.RollSourceType_CREDIT + " " + ((item.wCreditCapitalAmtHKD ?? 0) / 10000).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                }

                //股本 
                if ((item.wCapitalAmtHKD ?? 0) > 0) {
                    if (_remark != "") _remark = _remark + " | ";
                    _remark = _remark + Lang.global_txtIOUTran_SO + " " + ((item.wCapitalAmtHKD ?? 0) / 10000).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                }

                //海外股本
                if ((item.wForeignCapitalAmtHKD ?? 0) > 0) {
                    if (_remark != "") _remark = _remark + " | ";
                    _remark = _remark + Lang.txtCapitalTranC + " " + ((item.wForeignCapitalAmtHKD ?? 0) / 10000).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                }

                //娛樂場額 
                if ((item.wMasterCasinoCreditAmtHKD ?? 0) > 0) {
                    if (_remark != "") _remark = _remark + " | ";
                    _remark = _remark + Lang.txtCasinoCreditAmt + " " + ((item.wMasterCasinoCreditAmtHKD ?? 0) / 10000).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                }

                //月息 
                if ((item.wMthInterestAmtHKD ?? 0) > 0) {
                    if (_remark != "") _remark = _remark + " | ";
                    _remark = _remark + Lang.wMthInterest + " " + ((item.wMthInterestAmtHKD ?? 0) / 10000).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                }

                //臨時額
                if ((item.wCreditAmtHKD ?? 0) > 0) {
                    if (_remark != "") _remark = _remark + " | ";
                    _remark = _remark + item.wURemark == "CIOU" ? "(" + Lang.txtTemp + ") " + Lang.txtMDCIOU + " " + ((item.wCreditAmtHKD ?? 0) / 10000).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT)
                                : Lang.txtTmpAmt + " " + ((item.wCreditAmtHKD ?? 0) / 10000).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                }

                if (item.wIsFirst == "Y") _remark = _remark + " | " + Lang.txtFirst;


                _ws.Cells["B" + (CurrRow + 1)].Value = item.wCreditStartDate.ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY);
                _ws.Cells["C" + (CurrRow + 1)].Value = item.wCreditEndDate == null ? "" : item.wCreditEndDate.Value.ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY);
                _ws.Cells["D" + (CurrRow + 1)].Value = item.wCurrCName;
                _ws.Cells["E" + (CurrRow + 1)].Value = _remark;

                FormatFreeStyle(_ws, "B", CurrRow, _backColor, _backColor, _DateColor, 320, HorizontalAlignmentStyle.Left);
                FormatFreeStyle(_ws, "C", CurrRow, _backColor, _backColor, _DateColor, 320, HorizontalAlignmentStyle.Left);
                FormatFreeStyle(_ws, "D", CurrRow, _backColor, _backColor, Color.FromArgb(89, 89, 89), 320, HorizontalAlignmentStyle.Center);
                FormatFreeStyle(_ws, "E", CurrRow, _backColor, _backColor, Color.FromArgb(89, 89, 89), 320, HorizontalAlignmentStyle.Left, false, "", true, 4, 7);

            }

            #endregion

            //批額狀態
            #region
            CurrRow += 2;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtCreditAppointmentStatus;
            FormatFreeStyle(_ws, "B", CurrRow, Color.FromArgb(255, 0, 102), Color.FromArgb(255, 0, 102), Color.White,
               600, HorizontalAlignmentStyle.Left, false, "", true, 1, 2);

            _ws.Cells["D" + (CurrRow + 1)].Value = Lang.txtTotalAmt1;
            _ws.Cells["E" + (CurrRow + 1)].Value = Lang.txtIsExpired;
            _ws.Cells["F" + (CurrRow + 1)].Value = Lang.txtCRMMaxOverdueDay;
            _ws.Cells["H" + (CurrRow + 1)].Value = Lang.txtHKD + " | " + Lang.txtUnitM;
            FormatFreeStyle(_ws, "D", CurrRow, Color.FromArgb(255, 0, 102), Color.FromArgb(255, 0, 102), Color.White,
               320, HorizontalAlignmentStyle.Left, true, "H");


            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wRealOutstanding_M;
            _ws.Cells["D" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstMDInfo[0].wOutstanding_M ?? 0);
            _ws.Cells["E" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstMDInfo[0].wOutstanding_M_OD ?? 0);
            _ws.Cells["F" + (CurrRow + 1)].Value = LstMDInfo[0].wMaxDayPassed ?? 0;
            FormatFreeStyle(_ws, "B", CurrRow, Color.FromArgb(242, 242, 242), Color.FromArgb(242, 242, 242), Color.FromArgb(128, 128, 128),
               320, HorizontalAlignmentStyle.Left, false, "", true, 1, 2);
            FormatFreeStyle(_ws, "D", CurrRow, Color.FromArgb(242, 242, 242), Color.FromArgb(242, 242, 242), Color.FromArgb(89, 89, 89),
               320, HorizontalAlignmentStyle.Left, true, "H");

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wRealOutstanding_F;
            _ws.Cells["D" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstMDInfo[0].wOutstanding_F ?? 0);
            _ws.Cells["E" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstMDInfo[0].wOutstanding_F_OD ?? 0);
            _ws.Cells["F" + (CurrRow + 1)].Value = LstMDInfo[0].wMaxDayPassed_F ?? 0;
            FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, Color.FromArgb(128, 128, 128),
               320, HorizontalAlignmentStyle.Left, false, "", true, 1, 2);
            FormatFreeStyle(_ws, "D", CurrRow, Color.White, Color.White, Color.FromArgb(89, 89, 89),
               320, HorizontalAlignmentStyle.Left, true, "H");

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wRealOutstanding_Y;
            _ws.Cells["D" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstMDInfo[0].wOutstanding_Y ?? 0);
            _ws.Cells["E" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstMDInfo[0].wOutstanding_Y_OD ?? 0);
            _ws.Cells["F" + (CurrRow + 1)].Value = LstMDInfo[0].wMaxDayPassed_Y ?? 0;
            FormatFreeStyle(_ws, "B", CurrRow, Color.FromArgb(242, 242, 242), Color.FromArgb(242, 242, 242), Color.FromArgb(128, 128, 128),
               320, HorizontalAlignmentStyle.Left, false, "", true, 1, 2);
            FormatFreeStyle(_ws, "D", CurrRow, Color.FromArgb(242, 242, 242), Color.FromArgb(242, 242, 242), Color.FromArgb(89, 89, 89),
               320, HorizontalAlignmentStyle.Left, true, "H");

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wRealOutstanding_SUM + "(" + Lang.txtAcc + ")";
            _ws.Cells["D" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstMDInfo[0].wOutstanding_SUM ?? 0);
            _ws.Cells["E" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstMDInfo[0].wOutstanding_SUM_OD ?? 0);
            _ws.Cells["F" + (CurrRow + 1)].Value = LstMDInfo[0].wMaxDayPassed_AgentOnly ?? 0;
            FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, Color.FromArgb(128, 128, 128),
               320, HorizontalAlignmentStyle.Left, false, "", true, 1, 2);
            FormatFreeStyle(_ws, "D", CurrRow, Color.White, Color.White, Color.FromArgb(89, 89, 89),
               320, HorizontalAlignmentStyle.Left, true, "H");

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wRealOutstanding_SUM + "(" + Lang.txtULAcc + ")";
            _ws.Cells["D" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstMDInfo[0].wULOutstanding_SUM ?? 0);
            _ws.Cells["E" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstMDInfo[0].wULOutstanding_SUM_OD ?? 0);
            _ws.Cells["F" + (CurrRow + 1)].Value = LstMDInfo[0].wMaxDayPassed_DownOnly ?? 0;
            FormatFreeStyle(_ws, "B", CurrRow, Color.FromArgb(242, 242, 242), Color.FromArgb(242, 242, 242), Color.FromArgb(128, 128, 128),
               320, HorizontalAlignmentStyle.Left, false, "", true, 1, 2);
            FormatFreeStyle(_ws, "D", CurrRow, Color.FromArgb(242, 242, 242), Color.FromArgb(242, 242, 242), Color.FromArgb(89, 89, 89),
               320, HorizontalAlignmentStyle.Left, true, "H");

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wRealOutstanding_SUM + "(" + Lang.txtGLAcc + ")";
            _ws.Cells["D" + (CurrRow + 1)].Value = FormatAgentInfoAmount((LstMDInfo[0].wOutstanding_SUM + LstMDInfo[0].wULOutstanding_SUM) ?? 0);
            _ws.Cells["E" + (CurrRow + 1)].Value = FormatAgentInfoAmount((LstMDInfo[0].wOutstanding_SUM_OD + LstMDInfo[0].wULOutstanding_SUM_OD) ?? 0);
            _ws.Cells["F" + (CurrRow + 1)].Value = LstMDInfo[0].wMaxDayPassed_All ?? 0;
            FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, Color.FromArgb(128, 128, 128),
               320, HorizontalAlignmentStyle.Left, false, "", true, 1, 2);
            FormatFreeStyle(_ws, "D", CurrRow, Color.White, Color.White, Color.FromArgb(89, 89, 89),
               320, HorizontalAlignmentStyle.Left, true, "H");
            FormatFreeStyle(_ws, "E", CurrRow, Color.White, Color.White, Color.FromArgb(255, 0, 0),
              320, HorizontalAlignmentStyle.Left);

            //還款方案
            CurrRow += 2;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.global_txtPaymentMethod;
            FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, Color.FromArgb(255, 0, 102),
                 600, HorizontalAlignmentStyle.Left);

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = (LstMDInfo[0].wBackDate ?? DateTime.Now).ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY);
            FormatFreeStyle(_ws, "B", CurrRow, Color.FromArgb(242, 242, 242), Color.FromArgb(242, 242, 242), Color.FromArgb(89, 89, 89),
                 320, HorizontalAlignmentStyle.Left);
            _ws.Cells["C" + (CurrRow + 1)].Value = LstMDInfo[0].wSolution;
            FormatFreeStyle(_ws, "C", CurrRow, Color.FromArgb(242, 242, 242), Color.FromArgb(242, 242, 242), Color.FromArgb(89, 89, 89),
                 320, HorizontalAlignmentStyle.Left, false, "", true, 2, 7);
            #endregion

            //資產分佈
            #region

            CurrRow++;
            if (!_PrintImage) {
                _ws.HorizontalPageBreaks.Add(CurrRow);
            }

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtDistributionOfAssets;
            FormatFreeStyle(_ws, "B", CurrRow, Color.Black, Color.Black, Color.White,
               600, HorizontalAlignmentStyle.Left, false, "", true, 1, 6);

            _ws.Cells["H" + (CurrRow + 1)].Value = Lang.txtUnitM;
            FormatFreeStyle(_ws, "H", CurrRow, Color.Black, Color.Black, Color.White,
               320, HorizontalAlignmentStyle.Right);

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = pYear.ToString();
            FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, Color.FromArgb(128, 128, 128),
               400, HorizontalAlignmentStyle.Left);

            _ws.Cells["C" + (CurrRow + 1)].Value = Lang.txtTotalChipCard;
            _ws.Cells["D" + (CurrRow + 1)].Value = Lang.txtGlobalCaptial;
            FormatFreeStyle(_ws, "C", CurrRow, Color.White, Color.White, Color.FromArgb(128, 128, 128),
               320, HorizontalAlignmentStyle.Center, true, "D");

            _ws.Cells["E" + (CurrRow + 1)].Value = Lang.txtCRMTotalCredit + Environment.NewLine + "(" + Lang.txtNotIncludeTmpCredit + ")";
            FormatFreeStyle(_ws, "E", CurrRow, Color.White, Color.White, Color.FromArgb(128, 128, 128),
               320, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, true);

            _ws.Cells["F" + (CurrRow + 1)].Value = Lang.CreditTypeMonRate;
            _ws.Cells["G" + (CurrRow + 1)].Value = Lang.global_txtIOUFreeze;
            _ws.Cells["H" + (CurrRow + 1)].Value = Lang.txtTotalInterest;
            FormatFreeStyle(_ws, "F", CurrRow, Color.White, Color.White, Color.FromArgb(128, 128, 128),
               320, HorizontalAlignmentStyle.Center, true, "H");

            CurrRow++;
            //_ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtTotalRateHKD;
            int _MDAssetrow = 0;
            foreach (var item in LstMDAsset) {
                Color _backcolor = _MDAssetrow % 2 == 0 ? Color.FromArgb(242, 242, 242) : Color.White;

                _ws.Cells["B" + (CurrRow + 1)].Value = item.wCurrCode == "" ? Lang.txtTotalRateHKD : item.wCurrCName;
                _ws.Cells["C" + (CurrRow + 1)].Value = item.wIOUPenalty == 0 ? "-" : ((item.wIOUPenalty ?? 0) / 10000).ToString(ConstantString.STR_AMT_FORMAT_THREE);
                _ws.Cells["D" + (CurrRow + 1)].Value = item.wBAmount == 0 ? "-" : ((item.wBAmount ?? 0) / 10000).ToString(ConstantString.STR_AMT_FORMAT_THREE);
                _ws.Cells["E" + (CurrRow + 1)].Value = item.wCapitalAmt == 0 ? "-" : ((item.wCapitalAmt ?? 0) / 10000).ToString(ConstantString.STR_AMT_FORMAT_THREE);
                _ws.Cells["F" + (CurrRow + 1)].Value = item.wMthInterestAmt == 0 ? "-" : ((item.wMthInterestAmt ?? 0) / 10000).ToString(ConstantString.STR_AMT_FORMAT_THREE);
                _ws.Cells["G" + (CurrRow + 1)].Value = item.wHoldChipAmt == 0 ? "-" : ((item.wHoldChipAmt ?? 0) / 10000).ToString(ConstantString.STR_AMT_FORMAT_THREE);
                _ws.Cells["H" + (CurrRow + 1)].Value = item.wCreditAmt == 0 ? "-" : ((item.wCreditAmt ?? 0) / 10000).ToString(ConstantString.STR_AMT_FORMAT_THREE);


                FormatFreeStyle(_ws, "B", CurrRow, _backcolor, _backcolor, item.wCurrCode == "" ? Color.FromArgb(192, 0, 0) : Color.FromArgb(89, 89, 89),
                320, HorizontalAlignmentStyle.Center, true, "H");

                CurrRow++;
                _MDAssetrow++;
            }



            CurrRow++;
            #endregion

            //資金流
            #region
            CurrRow++;

            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtCashFlow;
            FormatFreeStyle(_ws, "B", CurrRow, Color.FromArgb(128, 128, 128), Color.FromArgb(128, 128, 128), Color.White,
               600, HorizontalAlignmentStyle.Left, false, "", true, 1, 6);

            _ws.Cells["H" + (CurrRow + 1)].Value = Lang.txtHKD + " | " + Lang.txtUnitM;
            FormatFreeStyle(_ws, "H", CurrRow, Color.FromArgb(128, 128, 128), Color.FromArgb(128, 128, 128), Color.White,
               320, HorizontalAlignmentStyle.Right);

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = pYear.ToString();
            FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, Color.FromArgb(128, 128, 128),
               400, HorizontalAlignmentStyle.Center);

            _ws.Cells["C" + (CurrRow + 1)].Value = Lang.txtChipCardBalance;
            FormatFreeStyle(_ws, "C", CurrRow, Color.White, Color.White, Color.FromArgb(128, 128, 128),
               320, HorizontalAlignmentStyle.Center, false, "", true, 2, 3);

            _ws.Cells["E" + (CurrRow + 1)].Value = Lang.txtTotalSaving + " (" + Lang.txtNumberOfTimes + ")";
            FormatFreeStyle(_ws, "E", CurrRow, Color.White, Color.White, Color.FromArgb(128, 128, 128),
               320, HorizontalAlignmentStyle.Center, false, "", true, 4, 5);

            _ws.Cells["G" + (CurrRow + 1)].Value = Lang.txtTotalGet + " (" + Lang.txtNumberOfTimes + ")";
            FormatFreeStyle(_ws, "G", CurrRow, Color.White, Color.White, Color.FromArgb(128, 128, 128),
               320, HorizontalAlignmentStyle.Center, false, "", true, 6, 7);



            for (int i = 0; i < 12; i++) {
                Color _backcolor = i % 2 == 0 ? Color.FromArgb(242, 242, 242) : Color.White;
                CurrRow++;

                int _wBalance = Convert.ToInt32(LstAgentMthBal.Where(x => x.wMonth == (i + 1)).Select(x => x.wBalance).FirstOrDefault() ?? 0);
                int _wStoreAmt = Convert.ToInt32(LstAgentMthBal.Where(x => x.wMonth == (i + 1)).Select(x => x.wStoreAmt).FirstOrDefault() ?? 0);
                int _wDrawAmt = Convert.ToInt32(LstAgentMthBal.Where(x => x.wMonth == (i + 1)).Select(x => x.wDrawAmt).FirstOrDefault() ?? 0);
                int _wStoreCnt = LstAgentMthBal.Where(x => x.wMonth == (i + 1)).Select(x => x.wStoreCnt).FirstOrDefault() ?? 0;
                int _wDrawCnt = LstAgentMthBal.Where(x => x.wMonth == (i + 1)).Select(x => x.wDrawCNT).FirstOrDefault() ?? 0;

                _ws.Cells["B" + (CurrRow + 1)].Value = (i + 1) + Lang.txtMonth;
                FormatFreeStyle(_ws, "B", CurrRow, _backcolor, _backcolor, Color.FromArgb(89, 89, 89),
               320, HorizontalAlignmentStyle.Center);

                _ws.Cells["C" + (CurrRow + 1)].Value = _wBalance != 0 ? (_wBalance / 10000).ToString() : "-";
                FormatFreeStyle(_ws, "C", CurrRow, _backcolor, _backcolor, Color.FromArgb(89, 89, 89),
               320, HorizontalAlignmentStyle.Center, false, "", true, 2, 3);

                _ws.Cells["E" + (CurrRow + 1)].Value = _wStoreAmt != 0 ? (_wStoreAmt / 10000).ToString() + " (" + _wStoreCnt.ToString() + ")" : "-";
                FormatFreeStyle(_ws, "E", CurrRow, _backcolor, _backcolor, Color.FromArgb(89, 89, 89),
               320, HorizontalAlignmentStyle.Center, false, "", true, 4, 5);

                _ws.Cells["G" + (CurrRow + 1)].Value = _wDrawAmt != 0 ? (_wDrawAmt / 10000).ToString() + " (" + _wDrawCnt.ToString() + ")" : "-";
                FormatFreeStyle(_ws, "G", CurrRow, _backcolor, _backcolor, _wDrawAmt != 0 ? Color.FromArgb(255, 0, 0) : Color.FromArgb(89, 89, 89),
               320, HorizontalAlignmentStyle.Center, false, "", true, 6, 7);

            }
            #endregion

            //資訊
            #region
            CurrRow += 2;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtInformation;
            FormatFreeStyle(_ws, "B", CurrRow, Color.FromArgb(255, 188, 0), Color.FromArgb(255, 188, 0), Color.White,
               600, HorizontalAlignmentStyle.Left, false, "", true, 1, 6);

            _ws.Cells["H" + (CurrRow + 1)].Value = Lang.txtHKD + " | " + Lang.txtUnitM;
            FormatFreeStyle(_ws, "H", CurrRow, Color.FromArgb(255, 188, 0), Color.FromArgb(255, 188, 0), Color.White,
               320, HorizontalAlignmentStyle.Right);

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = pYear.ToString();
            FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, Color.FromArgb(128, 128, 128),
               400, HorizontalAlignmentStyle.Center);

            _ws.Cells["C" + (CurrRow + 1)].Value = Lang.txtPlaceCnt;
            _ws.Cells["D" + (CurrRow + 1)].Value = Lang.txtMaxCustCapital;
            _ws.Cells["E" + (CurrRow + 1)].Value = Lang.txtOverDue;
            _ws.Cells["F" + (CurrRow + 1)].Value = Lang.txtWinCReturnM;
            _ws.Cells["G" + (CurrRow + 1)].Value = Lang.txtCashChipCardReturnM;
            FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, Color.FromArgb(128, 128, 128),
              320, HorizontalAlignmentStyle.Center, true, "H");

            CurrRow++;
            for (int i = 0; i < 12; i++) {
                CurrRow++;
                Color _rowColor = i % 2 == 0 ? Color.FromArgb(242, 242, 242) : Color.White;
                string MthValue = String.Format("{0}{1}", i + 1, Lang.global_txtMonth);
                string YearMth_Text = String.Format("{0}{1}", pYear, getMthText(i + 1));
                setDtlValueToCell(_ws, CurrRow, "I", MthValue, getDtlAmountValue(LstMDDtl, "I", YearMth_Text));

                FormatFreeStyle(_ws, "B", CurrRow - 1, _rowColor, _rowColor, Color.FromArgb(89, 89, 89),
                  320, HorizontalAlignmentStyle.Center, true, "H");
                //_ws.Rows[CurrRow - 1].OutlineLevel = 1;
            }

            CurrRow++;
            setDtlValueToCell(_ws, CurrRow, "I", Lang.txtYearGrandTotal, GetTotalAmount(LstMDDtl, pYear.ToString(), "I"));
            FormatFreeStyle(_ws, "B", CurrRow - 1, Color.FromArgb(242, 242, 242), Color.FromArgb(242, 242, 242), Color.FromArgb(89, 89, 89),
                 320, HorizontalAlignmentStyle.Center, true, "H");

            #endregion

            //A
            #region
            if (!_PrintImage) {
                CurrRow++;
                _ws.HorizontalPageBreaks.Add(CurrRow);
            }

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = "A";
            FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.FromArgb(114, 102, 186), Color.FromArgb(204, 0, 204),
               800, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
               UnderlineStyle.None, 700, MultipleBorders.Bottom);
            _ws.Cells["H" + (CurrRow + 1)].Value = Lang.txtHKD + " | " + Lang.txtUnitM;
            FormatFreeStyle(_ws, "H", CurrRow, Color.White, Color.FromArgb(114, 102, 186), Color.FromArgb(192, 0, 0),
               320, HorizontalAlignmentStyle.Right, false, "", false, 0, 0, false, VerticalAlignmentStyle.Bottom,
               UnderlineStyle.None, 700, MultipleBorders.Bottom);

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = pYear.ToString();
            FormatFreeStyle(_ws, "B", CurrRow, Color.FromArgb(114, 102, 186), Color.FromArgb(114, 102, 186), Color.White,
               400, HorizontalAlignmentStyle.Center);

            _ws.Cells["C" + (CurrRow + 1)].Value = Lang.txtRollingWithCash;
            _ws.Cells["D" + (CurrRow + 1)].Value = "Marker" + Lang.typeROLLINGDTL_Core;
            _ws.Cells["E" + (CurrRow + 1)].Value = Lang.txtTotalRolling;
            _ws.Cells["F" + (CurrRow + 1)].Value = Lang.txtWinLoss;
            _ws.Cells["G" + (CurrRow + 1)].Value = Lang.txtWinLossRatio;
            FormatFreeStyle(_ws, "C", CurrRow, Color.FromArgb(114, 102, 186), Color.FromArgb(114, 102, 186), Color.White,
              320, HorizontalAlignmentStyle.Center, true, "H");

            CurrRow++;
            for (int i = 0; i < 12; i++) {
                CurrRow++;
                Color _rowColor = i % 2 == 0 ? Color.FromArgb(228, 223, 236) : Color.White;
                string MthValue = String.Format("{0}{1}", i + 1, Lang.global_txtMonth);
                string YearMth_Text = String.Format("{0}{1}", pYear, getMthText(i + 1));
                setDtlValueToCell(_ws, CurrRow, "A", MthValue, getDtlAmountValue(LstMDDtl, "A", YearMth_Text));

                FormatFreeStyle(_ws, "B", CurrRow - 1, _rowColor, _rowColor, Color.FromArgb(89, 89, 89),
                  320, HorizontalAlignmentStyle.Center, true, "H");
            }

            CurrRow++;
            setDtlValueToCell(_ws, CurrRow, "A", Lang.txtYearGrandTotal, GetTotalAmount(LstMDDtl, pYear.ToString(), "A"));
            FormatFreeStyle(_ws, "B", CurrRow - 1, Color.FromArgb(228, 223, 236), Color.FromArgb(228, 223, 236), Color.FromArgb(204, 0, 204),
                 320, HorizontalAlignmentStyle.Center);
            FormatFreeStyle(_ws, "C", CurrRow - 1, Color.FromArgb(228, 223, 236), Color.FromArgb(228, 223, 236), Color.FromArgb(89, 89, 89),
                 320, HorizontalAlignmentStyle.Center, true, "H");
            #endregion

            //B
            #region
            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = "B";
            FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.FromArgb(83, 141, 213), Color.FromArgb(83, 141, 213),
               800, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
               UnderlineStyle.None, 700, MultipleBorders.Bottom);
            _ws.Cells["H" + (CurrRow + 1)].Value = Lang.txtHKD + " | " + Lang.txtUnitM;
            FormatFreeStyle(_ws, "H", CurrRow, Color.White, Color.FromArgb(83, 141, 213), Color.FromArgb(192, 0, 0),
               320, HorizontalAlignmentStyle.Right, false, "", false, 0, 0, false, VerticalAlignmentStyle.Bottom,
               UnderlineStyle.None, 700, MultipleBorders.Bottom);

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = pYear.ToString();
            FormatFreeStyle(_ws, "B", CurrRow, Color.FromArgb(83, 141, 213), Color.FromArgb(83, 141, 213), Color.White,
               400, HorizontalAlignmentStyle.Center);

            _ws.Cells["C" + (CurrRow + 1)].Value = Lang.txtRollingWithCash;
            _ws.Cells["D" + (CurrRow + 1)].Value = "Marker" + Lang.typeROLLINGDTL_Core;
            _ws.Cells["E" + (CurrRow + 1)].Value = Lang.txtTotalRolling;
            _ws.Cells["F" + (CurrRow + 1)].Value = Lang.txtWinLoss;
            _ws.Cells["G" + (CurrRow + 1)].Value = Lang.txtWinLossRatio;
            FormatFreeStyle(_ws, "C", CurrRow, Color.FromArgb(83, 141, 213), Color.FromArgb(83, 141, 213), Color.White,
              320, HorizontalAlignmentStyle.Center, true, "H");

            CurrRow++;
            for (int i = 0; i < 12; i++) {
                CurrRow++;
                Color _rowColor = i % 2 == 0 ? Color.FromArgb(220, 230, 241) : Color.White;
                string MthValue = String.Format("{0}{1}", i + 1, Lang.global_txtMonth);
                string YearMth_Text = String.Format("{0}{1}", pYear, getMthText(i + 1));
                setDtlValueToCell(_ws, CurrRow, "B", MthValue, getDtlAmountValue(LstMDDtl, "B", YearMth_Text));

                FormatFreeStyle(_ws, "B", CurrRow - 1, _rowColor, _rowColor, Color.FromArgb(89, 89, 89),
                  320, HorizontalAlignmentStyle.Center, true, "H");
            }

            CurrRow++;
            setDtlValueToCell(_ws, CurrRow, "B", Lang.txtYearGrandTotal, GetTotalAmount(LstMDDtl, pYear.ToString(), "B"));
            FormatFreeStyle(_ws, "B", CurrRow - 1, Color.FromArgb(220, 230, 241), Color.FromArgb(220, 230, 241), Color.FromArgb(83, 141, 213),
                 320, HorizontalAlignmentStyle.Center);
            FormatFreeStyle(_ws, "C", CurrRow - 1, Color.FromArgb(220, 230, 241), Color.FromArgb(220, 230, 241), Color.FromArgb(89, 89, 89),
                 320, HorizontalAlignmentStyle.Center, true, "H");
            #endregion

            //營
            #region
            CurrRow++;
            int _OperateFirstRow = CurrRow;
            _ws.Cells["C" + (CurrRow + 1)].Value = Lang.global_txtShortenOperation;
            _ws.Cells["E" + (CurrRow + 1)].Value = Lang.txtHKD + " | " + Lang.txtUnitM;
            FormatFreeStyle(_ws, "C", CurrRow, Color.White, Color.FromArgb(139, 195, 74), Color.FromArgb(139, 195, 74),
               800, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
               UnderlineStyle.None, 700, MultipleBorders.Bottom);
            FormatFreeStyle(_ws, "E", CurrRow, Color.White, Color.FromArgb(139, 195, 74), Color.FromArgb(192, 0, 0),
               320, HorizontalAlignmentStyle.Right, false, "", false, 0, 0, false, VerticalAlignmentStyle.Bottom,
                UnderlineStyle.None, 700, MultipleBorders.Bottom);

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = pYear.ToString();
            FormatFreeStyle(_ws, "B", CurrRow, Color.FromArgb(242, 242, 242), Color.FromArgb(242, 242, 242), Color.FromArgb(89, 89, 89),
               400, HorizontalAlignmentStyle.Center);

            _ws.Cells["C" + (CurrRow + 1)].Value = Lang.global_txtShowAgentSummaryCompRoll;
            _ws.Cells["D" + (CurrRow + 1)].Value = Lang.global_txtWinLoss;
            _ws.Cells["E" + (CurrRow + 1)].Value = Lang.txtWinLossRatio;
            FormatFreeStyle(_ws, "C", CurrRow, Color.FromArgb(139, 195, 74), Color.FromArgb(139, 195, 74), Color.White,
               320, HorizontalAlignmentStyle.Center, true, "E");

            CurrRow++;
            for (int i = 0; i < 12; i++) {
                CurrRow++;
                Color _rowMthColor = Color.FromArgb(242, 242, 242);
                Color _rowColor = i % 2 == 0 ? Color.FromArgb(235, 241, 222) : Color.White;
                string MthValue = String.Format("{0}{1}", i + 1, Lang.global_txtMonth);
                string YearMth_Text = String.Format("{0}{1}", pYear, getMthText(i + 1));
                setDtlValueToCell(_ws, CurrRow, "Y", MthValue, getDtlAmountValue(LstMDDtl, "Y", YearMth_Text));

                FormatFreeStyle(_ws, "B", CurrRow - 1, _rowMthColor, _rowMthColor, Color.FromArgb(89, 89, 89),
                  320, HorizontalAlignmentStyle.Center);
                FormatFreeStyle(_ws, "C", CurrRow - 1, _rowColor, _rowColor, Color.FromArgb(89, 89, 89),
                  320, HorizontalAlignmentStyle.Center, true, "E");
            }

            CurrRow++;
            setDtlValueToCell(_ws, CurrRow, "B", Lang.txtYearGrandTotal, GetTotalAmount(LstMDDtl, pYear.ToString(), "Y"));
            FormatFreeStyle(_ws, "B", CurrRow - 1, Color.FromArgb(242, 242, 242), Color.FromArgb(242, 242, 242), Color.FromArgb(89, 89, 89),
                 320, HorizontalAlignmentStyle.Center);
            FormatFreeStyle(_ws, "C", CurrRow - 1, Color.FromArgb(235, 241, 222), Color.FromArgb(235, 241, 222), Color.FromArgb(89, 89, 89),
                 320, HorizontalAlignmentStyle.Center, true, "E");
            #endregion

            //海
            #region
            CurrRow = _OperateFirstRow;
            _ws.Cells["F" + (CurrRow + 1)].Value = Lang.global_txtShortenForeign;
            _ws.Cells["H" + (CurrRow + 1)].Value = Lang.txtHKD + " | " + Lang.txtUnitM;
            FormatFreeStyle(_ws, "F", CurrRow, Color.White, Color.FromArgb(255, 152, 0), Color.FromArgb(255, 152, 0),
              800, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
               UnderlineStyle.None, 700, MultipleBorders.Bottom);
            FormatFreeStyle(_ws, "H", CurrRow, Color.White, Color.FromArgb(255, 152, 0), Color.FromArgb(192, 0, 0),
               320, HorizontalAlignmentStyle.Right, false, "", false, 0, 0, false, VerticalAlignmentStyle.Bottom,
               UnderlineStyle.None, 700, MultipleBorders.Bottom);

            CurrRow++;
            _ws.Cells["F" + (CurrRow + 1)].Value = Lang.global_txtShowAgentSummaryCompRoll;
            _ws.Cells["G" + (CurrRow + 1)].Value = Lang.global_txtWinLoss;
            _ws.Cells["H" + (CurrRow + 1)].Value = Lang.txtWinLossRatio;
            FormatFreeStyle(_ws, "F", CurrRow, Color.FromArgb(255, 152, 0), Color.FromArgb(255, 152, 0), Color.White,
               320, HorizontalAlignmentStyle.Center, true, "H");

            CurrRow++;
            for (int i = 0; i < 12; i++) {
                CurrRow++;
                Color _rowColor = i % 2 == 0 ? Color.FromArgb(253, 233, 217) : Color.White;
                string MthValue = String.Format("{0}{1}", i + 1, Lang.global_txtMonth);
                string YearMth_Text = String.Format("{0}{1}", pYear, getMthText(i + 1));
                setDtlValueToCell(_ws, CurrRow, "F", MthValue, getDtlAmountValue(LstMDDtl, "F", YearMth_Text));


                FormatFreeStyle(_ws, "F", CurrRow - 1, _rowColor, _rowColor, Color.FromArgb(89, 89, 89),
                  320, HorizontalAlignmentStyle.Center, true, "H");
            }

            CurrRow++;
            setDtlValueToCell(_ws, CurrRow, "F", Lang.txtYearGrandTotal, GetTotalAmount(LstMDDtl, pYear.ToString(), "F"));
            FormatFreeStyle(_ws, "B", CurrRow - 1, Color.FromArgb(242, 242, 242), Color.FromArgb(242, 242, 242), Color.FromArgb(89, 89, 89),
                 320, HorizontalAlignmentStyle.Center);
            FormatFreeStyle(_ws, "F", CurrRow - 1, Color.FromArgb(253, 233, 217), Color.FromArgb(235, 241, 222), Color.FromArgb(89, 89, 89),
                 320, HorizontalAlignmentStyle.Center, true, "H");


            #endregion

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
                Size = 320,
                Weight = ExcelFont.BoldWeight,
                Color = Color.FromArgb(89, 89, 89)
            };

            _dtlStyle.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(242, 242, 242), Color.Empty);
            _dtlStyle.Borders.SetBorders(MultipleBorders.Outside, Color.FromArgb(242, 242, 242), LineStyle.Thin);

            //標題
            CellStyle _titleStyle = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _titleStyle.Font = new ExcelFont {
                Name = "微軟正黑體",
                Size = 320,
                Weight = ExcelFont.BoldWeight,
                Color = Color.White
            };

            _titleStyle.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(149, 179, 215), Color.Empty);
            _titleStyle.Borders.SetBorders(MultipleBorders.Outside, Color.FromArgb(149, 179, 215), LineStyle.Thin);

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
                Size = 320,
                Weight = ExcelFont.BoldWeight,
                Color = Color.White
            };

            _titleStyle.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(149, 179, 215), Color.Empty);
            _titleStyle.Borders.SetBorders(MultipleBorders.Outside, Color.FromArgb(149, 179, 215), LineStyle.Thin);

            ws.Cells.GetSubrangeAbsolute(_RelateAgentFirstRow, 1, _RelateAgentFirstRow, 2).Merged = true;
            ws.Cells.GetSubrangeAbsolute(_RelateAgentFirstRow, 4, _RelateAgentFirstRow, 5).Merged = true;
            ws.Cells.GetSubrangeAbsolute(_RelateAgentFirstRow, 6, _RelateAgentFirstRow, 7).Merged = true;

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
                Size = 320,
                Weight = ExcelFont.BoldWeight,
                Color = Color.FromArgb(89, 89, 89)
            };

            if (_row % 2 == 0) {
                _dtlStyle.FillPattern.SetPattern(FillPatternStyle.Solid, Color.White, Color.Empty);

            } else {
                _dtlStyle.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(242, 242, 242), Color.Empty);
            }
            _dtlStyle.Borders.SetBorders(MultipleBorders.Outside, Color.FromArgb(242, 242, 242), LineStyle.Thin);

            //Cell Style

            ws.Cells.GetSubrangeAbsolute(_row, 1, _row, 2).Merged = true;
            ws.Cells.GetSubrangeAbsolute(_row, 4, _row, 5).Merged = true;
            ws.Cells.GetSubrangeAbsolute(_row, 6, _row, 7).Merged = true;

            ws.Cells["B" + (_row + 1)].Style = _dtlStyle;
            ws.Cells["D" + (_row + 1)].Style = _dtlStyle;
            ws.Cells["E" + (_row + 1)].Style = _dtlStyle;
            ws.Cells["G" + (_row + 1)].Style = _dtlStyle;
        }

        private void FormatContactTitle(ExcelWorksheet ws, int pRow) {

            //標題
            CellStyle _titleStyle = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _titleStyle.Font = new ExcelFont {
                Name = "微軟正黑體",
                Size = 320,
                Weight = ExcelFont.BoldWeight,
                Color = Color.FromArgb(219, 68, 55)
            };

            //_titleStyle.FillPattern.SetPattern(FillPatternStyle.Solid, pColor, Color.Empty);
            //_titleStyle.Borders.SetBorders(MultipleBorders.Outside, Color.White, LineStyle.Thin);



            //Cell Style
            ws.Cells["B" + (pRow + 1)].Style = _titleStyle;
            ws.Cells["C" + (pRow + 1)].Style = _titleStyle;
            ws.Cells["D" + (pRow + 1)].Style = _titleStyle;
            ws.Cells["E" + (pRow + 1)].Style = _titleStyle;
            ws.Cells["F" + (pRow + 1)].Style = _titleStyle;
            ws.Cells["H" + (pRow + 1)].Style = _titleStyle;

        }

        private void FormatContactValue(ExcelWorksheet ws, int pRow) {

            //標題
            CellStyle _titleStyle = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _titleStyle.Font = new ExcelFont {
                Name = "微軟正黑體",
                Size = 320,
                Weight = ExcelFont.BoldWeight,
                Color = Color.FromArgb(89, 89, 89)
            };

            _titleStyle.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(242, 242, 242), Color.Empty);
            _titleStyle.Borders.SetBorders(MultipleBorders.Outside, Color.FromArgb(242, 242, 242), LineStyle.Thin);

            //Cell Style
            ws.Cells["B" + (pRow + 1)].Style = _titleStyle;
            ws.Cells["C" + (pRow + 1)].Style = _titleStyle;
            ws.Cells["D" + (pRow + 1)].Style = _titleStyle;
            ws.Cells["E" + (pRow + 1)].Style = _titleStyle;
            ws.Cells["F" + (pRow + 1)].Style = _titleStyle;
            ws.Cells["G" + (pRow + 1)].Style = _titleStyle;
            ws.Cells["H" + (pRow + 1)].Style = _titleStyle;

        }

        private void FormatContactHistoryTitle(ExcelWorksheet ws, int pRow) {

            //標題
            CellStyle _titleStyle = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Left
            };
            _titleStyle.Font = new ExcelFont {
                Name = "微軟正黑體",
                Size = 320,
                Weight = ExcelFont.BoldWeight,
                Color = Color.FromArgb(128, 128, 128)
            };

            //_titleStyle.FillPattern.SetPattern(FillPatternStyle.Solid, pColor, Color.Empty);
            //_titleStyle.Borders.SetBorders(MultipleBorders.Outside, Color.White, LineStyle.Thin);

            ws.Cells.GetSubrangeAbsolute(pRow, 3, pRow, 6).Merged = true;

            //Cell Style
            ws.Cells["B" + (pRow + 1)].Style = _titleStyle;
            ws.Cells["C" + (pRow + 1)].Style = _titleStyle;
            ws.Cells["D" + (pRow + 1)].Style = _titleStyle;
            ws.Cells["H" + (pRow + 1)].Style = _titleStyle;

        }

        private void FormatContactHistoryDtl(ExcelWorksheet ws, int pRow) {

            //標題
            CellStyle _dtlStyle = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Left
            };
            _dtlStyle.Font = new ExcelFont {
                Name = "微軟正黑體",
                Size = 320,
                Weight = ExcelFont.BoldWeight,
                Color = Color.FromArgb(89, 89, 89)
            };

            //_titleStyle.FillPattern.SetPattern(FillPatternStyle.Solid, pColor, Color.Empty);
            //_titleStyle.Borders.SetBorders(MultipleBorders.Outside, Color.White, LineStyle.Thin);


            if (pRow % 2 == 0) {
                _dtlStyle.FillPattern.SetPattern(FillPatternStyle.Solid, Color.White, Color.Empty);

            } else {
                _dtlStyle.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(242, 242, 242), Color.Empty);
            }

            ws.Cells.GetSubrangeAbsolute(pRow, 3, pRow, 6).Merged = true;

            //Cell Style
            ws.Cells["B" + (pRow + 1)].Style = _dtlStyle;
            ws.Cells["C" + (pRow + 1)].Style = _dtlStyle;
            ws.Cells["D" + (pRow + 1)].Style = _dtlStyle;
            ws.Cells["H" + (pRow + 1)].Style = _dtlStyle;

        }

        private void FormatContactPointDtl(ExcelWorksheet ws, int pRow, Color pTextColor, bool pIsUnderLine) {

            //標題
            CellStyle _dtlStyle = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _dtlStyle.Font = new ExcelFont {
                Name = "微軟正黑體",
                Size = 320,
                Weight = ExcelFont.BoldWeight,
                Color = pTextColor,
                UnderlineStyle = pIsUnderLine ? UnderlineStyle.Single : UnderlineStyle.None
            };


            _dtlStyle.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(242, 242, 242), Color.Empty);

            //ws.Cells.GetSubrangeAbsolute(pRow, 3, pRow, 6).Merged = true;

            //Cell Style
            ws.Cells["B" + (pRow + 1)].Style = _dtlStyle;
            ws.Cells["C" + (pRow + 1)].Style = _dtlStyle;
            ws.Cells["D" + (pRow + 1)].Style = _dtlStyle;
            ws.Cells["E" + (pRow + 1)].Style = _dtlStyle;
            ws.Cells["F" + (pRow + 1)].Style = _dtlStyle;
            ws.Cells["G" + (pRow + 1)].Style = _dtlStyle;
            ws.Cells["H" + (pRow + 1)].Style = _dtlStyle;

        }

        private void FormatTravelGiftTitle(ExcelWorksheet ws, int pRow) {


            //標題
            CellStyle _titleStyle = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Left
            };
            _titleStyle.Font = new ExcelFont {
                Name = "微軟正黑體",
                Size = 600,
                Weight = ExcelFont.BoldWeight,
                Color = Color.White
            };

            _titleStyle.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(15, 157, 88), Color.Empty);
            _titleStyle.Borders.SetBorders(MultipleBorders.Outside, Color.FromArgb(15, 157, 88), LineStyle.Thin);

            CellStyle _titleStyle2 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Left
            };
            _titleStyle2.Font = new ExcelFont {
                Name = "微軟正黑體",
                Size = 320,
                Weight = ExcelFont.BoldWeight,
                Color = Color.White
            };

            _titleStyle2.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(15, 157, 88), Color.Empty);
            _titleStyle2.Borders.SetBorders(MultipleBorders.Outside, Color.FromArgb(15, 157, 88), LineStyle.Thin);

            CellStyle _titleStyle3 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Left
            };
            _titleStyle3.Font = new ExcelFont {
                Name = "微軟正黑體",
                Size = 600,
                Weight = ExcelFont.BoldWeight,
                Color = Color.White
            };

            _titleStyle3.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(139, 195, 74), Color.Empty);
            _titleStyle3.Borders.SetBorders(MultipleBorders.Outside, Color.FromArgb(139, 195, 74), LineStyle.Thin);

            CellStyle _titleStyle4 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Left
            };
            _titleStyle4.Font = new ExcelFont {
                Name = "微軟正黑體",
                Size = 320,
                Weight = ExcelFont.BoldWeight,
                Color = Color.White
            };

            _titleStyle4.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(139, 195, 74), Color.Empty);
            _titleStyle4.Borders.SetBorders(MultipleBorders.Outside, Color.FromArgb(139, 195, 74), LineStyle.Thin);

            ws.Cells.GetSubrangeAbsolute(pRow, 1, pRow, 2).Merged = true;
            ws.Cells.GetSubrangeAbsolute(pRow, 5, pRow, 6).Merged = true;


            //Cell Style
            ws.Cells["B" + (pRow + 1)].Style = _titleStyle;
            ws.Cells["D" + (pRow + 1)].Style = _titleStyle2;
            ws.Cells["F" + (pRow + 1)].Style = _titleStyle3;
            ws.Cells["H" + (pRow + 1)].Style = _titleStyle4;

        }


        private void FormatFreeStyle(ExcelWorksheet ws, string pColumn, int pRow, Color pBackColor, Color pOutsideColor,
                    Color pTextColor, int pSize, HorizontalAlignmentStyle pHorizontalAlignmentStyle = HorizontalAlignmentStyle.Center, bool IsRange = false, string pToColumn = "",
                    bool pIsMerge = false, int pFromMerge = 0, int pToMerge = 0, bool IsWrapText = false, VerticalAlignmentStyle pVerticalAlignmentStyle = VerticalAlignmentStyle.Center,
                    UnderlineStyle pUnderlineStyle = UnderlineStyle.None, int pExcelFontWeight = ExcelFont.BoldWeight, MultipleBorders pMultipleBorders = MultipleBorders.Outside,
                    LineStyle pBorderStyle = LineStyle.Thin, string pFontName = "微軟正黑體") {

            CellStyle _dtlStyle = new CellStyle {
                VerticalAlignment = pVerticalAlignmentStyle,
                HorizontalAlignment = pHorizontalAlignmentStyle
            };
            _dtlStyle.Font = new ExcelFont {
                Name = pFontName,
                Size = pSize,
                Weight = pExcelFontWeight,
                Color = pTextColor,
                UnderlineStyle = pUnderlineStyle


            };

            _dtlStyle.FillPattern.SetPattern(FillPatternStyle.Solid, pBackColor, Color.Empty);
            _dtlStyle.Borders.SetBorders(pMultipleBorders, pOutsideColor, pBorderStyle);

            if (pIsMerge)
                ws.Cells.GetSubrangeAbsolute(pRow, pFromMerge, pRow, pToMerge).Merged = true;

            //Cell Style
            if (IsRange) {

                ws.Cells.GetSubrange(pColumn + (pRow + 1), pToColumn + (pRow + 1)).Style = _dtlStyle;

            } else {

                ws.Cells[pColumn + (pRow + 1)].Style = _dtlStyle;

                if (IsWrapText)
                    ws.Cells[pColumn + (pRow + 1)].Style.WrapText = true;
            }


        }

        private void FormatTravelGiftDtl(ExcelWorksheet ws, int pRow, int pLastRow) {
            int _curRow = pRow;

            while (_curRow <= pLastRow) {

                FormatFreeStyle(ws, "B", _curRow, Color.FromArgb(242, 242, 242), Color.White, Color.FromArgb(89, 89, 89), 320, HorizontalAlignmentStyle.Left, false, "");
                FormatFreeStyle(ws, "C", _curRow, Color.FromArgb(242, 242, 242), Color.White, Color.FromArgb(0, 0, 0), 320, HorizontalAlignmentStyle.Left, false, "");
                FormatFreeStyle(ws, "D", _curRow, Color.FromArgb(242, 242, 242), Color.FromArgb(242, 242, 242), Color.FromArgb(255, 0, 0), 320, HorizontalAlignmentStyle.Left, false, "");

                _curRow++;
            }

            ws.Cells.GetSubrangeAbsolute(pRow, 6, pRow, 7).Merged = true;
            ws.Cells.GetSubrangeAbsolute((pRow + 1), 6, (pRow + 1), 7).Merged = true;

            FormatFreeStyle(ws, "F", pRow, Color.FromArgb(242, 242, 242), Color.White, Color.FromArgb(89, 89, 89), 320, HorizontalAlignmentStyle.Left, false, "");
            FormatFreeStyle(ws, "F", (pRow + 1), Color.FromArgb(242, 242, 242), Color.White, Color.FromArgb(89, 89, 89), 320, HorizontalAlignmentStyle.Left, false, "");


            FormatFreeStyle(ws, "G", pRow, Color.FromArgb(242, 242, 242), Color.FromArgb(242, 242, 242), Color.FromArgb(255, 0, 0), 320, HorizontalAlignmentStyle.Center, false, "");
            FormatFreeStyle(ws, "G", (pRow + 1), Color.FromArgb(242, 242, 242), Color.FromArgb(242, 242, 242), Color.FromArgb(0, 0, 0), 320, HorizontalAlignmentStyle.Center, false, "");



        }


        private string FormatAgentInfoAmount(decimal pValue) {
            if (pValue != 0) {
                return (pValue / 10000).ToString(ConstantString.STR_TWO_FORMAT);
            }
            return "0";
        }

        private string getMthText(int pMth) {
            string result = pMth.ToString();

            if (result.Length == 1) return String.Format("{0}{1}", 0, result);

            return result;
        }

        private void setDtlValueToCell(ExcelWorksheet pWS, int pCurRow, string pType, string pMthColVal,
                GetMDWinDTLResult pGetMDWinDTLResult) {
            string Rolling = pGetMDWinDTLResult.wRolling == 0 ? "-" : FormatDtlAmountDisplay("Rolling", pGetMDWinDTLResult.wRolling);
            string WinLoss = pGetMDWinDTLResult.wWinLoss == 0 ? "-" : FormatDtlAmountDisplay("WinLoss", pGetMDWinDTLResult.wWinLoss);
            string WinLossPercert = pGetMDWinDTLResult.wRolling != 0 && pGetMDWinDTLResult.wWinLoss != 0 ?
                    FormatDtlAmountDisplay("WinLossPercert", (pGetMDWinDTLResult.wWinLoss / pGetMDWinDTLResult.wRolling) * -100) : "-";
            string ReturnM = pGetMDWinDTLResult.wReturnM == 0 ? "-" : FormatDtlAmountDisplay("ReturnM", pGetMDWinDTLResult.wReturnM);
            string ReturnW = pGetMDWinDTLResult.wReturnW == 0 ? "-" : FormatDtlAmountDisplay("ReturnW", pGetMDWinDTLResult.wReturnW);
            string ExpireDue = pGetMDWinDTLResult.wExpireDue == 0 ? "-" : FormatDtlAmountDisplay("ExpireDue", pGetMDWinDTLResult.wExpireDue);
            string PlaceCnt = pGetMDWinDTLResult.wMaxCustCapital == 0 ? "-" : FormatDtlAmountDisplay("PlaceCnt", pGetMDWinDTLResult.wPlaceCnt); ;
            string MaxCustCapital = pGetMDWinDTLResult.wMaxCustCapital == 0 ? "-" : FormatDtlAmountDisplay("MaxCustCapital", pGetMDWinDTLResult.wMaxCustCapital); ;

            string cash = pGetMDWinDTLResult.wCash == 0 ? "-" : FormatDtlAmountDisplay("Cash", pGetMDWinDTLResult.wCash);
            string marker = pGetMDWinDTLResult.wMarker == 0 ? "-" : FormatDtlAmountDisplay("Marker", pGetMDWinDTLResult.wMarker);

            switch (pType) {
                case "I":
                    pWS.Cells["B" + pCurRow].Value = pMthColVal;
                    pWS.Cells["C" + pCurRow].Value = PlaceCnt;
                    pWS.Cells["D" + pCurRow].Value = MaxCustCapital;
                    pWS.Cells["E" + pCurRow].Value = ExpireDue;
                    pWS.Cells["F" + pCurRow].Value = ReturnW;
                    pWS.Cells["G" + pCurRow].Value = ReturnM;
                    break;
                case "A":
                    pWS.Cells["B" + pCurRow].Value = pMthColVal;
                    pWS.Cells["C" + pCurRow].Value = cash;
                    pWS.Cells["D" + pCurRow].Value = marker;
                    pWS.Cells["E" + pCurRow].Value = Rolling;
                    pWS.Cells["F" + pCurRow].Value = WinLoss;
                    pWS.Cells["G" + pCurRow].Value = WinLossPercert;
                    break;
                case "B":
                    //B Column
                    pWS.Cells["B" + pCurRow].Value = pMthColVal;
                    pWS.Cells["C" + pCurRow].Value = cash;
                    pWS.Cells["D" + pCurRow].Value = marker;
                    pWS.Cells["E" + pCurRow].Value = Rolling;
                    pWS.Cells["F" + pCurRow].Value = WinLoss;
                    pWS.Cells["G" + pCurRow].Value = WinLossPercert;
                    break;

                case "Y":
                    //Y Column
                    pWS.Cells["B" + pCurRow].Value = pMthColVal;
                    // pWS.Cells["W" + pCurRow].Value = cash;
                    //pWS.Cells["X" + pCurRow].Value = marker;
                    pWS.Cells["C" + pCurRow].Value = Rolling;
                    pWS.Cells["D" + pCurRow].Value = WinLoss;
                    pWS.Cells["E" + pCurRow].Value = WinLossPercert;
                    break;

                case "F":
                    //F Column
                    //pWS.Cells["AA" + pCurRow].Value = pMthColVal;
                    //  pWS.Cells["AD" + pCurRow].Value = cash;
                    //   pWS.Cells["AE" + pCurRow].Value = marker;
                    pWS.Cells["F" + pCurRow].Value = Rolling;
                    pWS.Cells["G" + pCurRow].Value = WinLoss;
                    pWS.Cells["H" + pCurRow].Value = WinLossPercert;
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
                    case "ReturnW":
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

        private GetMDWinDTLResult getDtlAmountValue(List<GetRptMDWinLossMthDtl_ByYearResult> pLst,
                         string pType, string pYearMth) {
            GetMDWinDTLResult result = new GetMDWinDTLResult();
            result.wRolling = 0;
            result.wWinLoss = 0;
            result.wReturnM = 0;
            result.wReturnW = 0;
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
                    result.wReturnW = Convert.ToDecimal(pLst.Where(x => x.wShowType.Equals(pType) && x.wAmountType.Equals("ReturnW")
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

        private GetMDWinDTLResult GetTotalAmount(List<GetRptMDWinLossMthDtl_ByYearResult> pLst, string pYear, string pType) {
            GetMDWinDTLResult result = new GetMDWinDTLResult();
            result.wRolling = 0;
            result.wWinLoss = 0;
            result.wReturnM = 0;
            result.wReturnW = 0;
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
                    decimal TotalReturnW = Convert.ToDecimal(pLst.Where(x => x.wShowType.Equals(pType) && x.wAmountType.Equals("ReturnW")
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
                    result.wReturnW = TotalReturnW;
                    result.wExpireDue = TotalExpireDue;
                    result.wPlaceCnt = TotalPlaceCnt;
                    result.wMaxCustCapital = TotalMaxCustCapital;
                    result.wCash = TotalCash;
                    result.wMarker = TotalMarker;
                }
            }


            return result;
        }


        private string GetContactValue(decimal wConactCount, decimal wTotalCount) {
            string _rtn;
            _rtn = string.Format("{0}({1:P0})", wConactCount, wTotalCount == 0 ? 0 : (wConactCount / wTotalCount));

            return _rtn;
        }

    }

}
