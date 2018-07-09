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
            if (pMonth.Length == 1) pMonth = "0" + pMonth;

            string pYearMonth2 = DateTime.Now.AddMonths(-1).Year + ((DateTime.Now.AddMonths(-1).Month.ToString().Length == 1) ? "0" + DateTime.Now.AddMonths(-1).Month.ToString() : DateTime.Now.AddMonths(-1).Month.ToString());
            string pYearMonth3 = DateTime.Now.AddMonths(-2).Year + ((DateTime.Now.AddMonths(-2).Month.ToString().Length == 1) ? "0" + DateTime.Now.AddMonths(-2).Month.ToString() : DateTime.Now.AddMonths(-2).Month.ToString());
            //pYear = "2015";
            //pMonth = "10";

            //int EndYear = DateTime.Now.Year;

            try {
                ReportInfo _info = new ReportInfo();
                string _errMsg = string.Empty;

                //System.Diagnostics.Debug.WriteLine("-------------------------------------Check Start Load File1");
                //__excel = ExcelFile.Load(_templatePath);
                //System.Diagnostics.Debug.WriteLine("-------------------------------------Check END Load File1");
                //ExcelFile __excel2 = ExcelFile.Load(_templatePath);
                //ExcelFile __excel3 = ExcelFile.Load(_templatePath);
                //ExcelFile __excel4 = ExcelFile.Load(_templatePath);
                //ExcelFile __excel5 = ExcelFile.Load(_templatePath);

                ExcelFile __excel2 = new ExcelFile();
                ExcelFile __excel3 = new ExcelFile();
                ExcelFile __excel4 = new ExcelFile();
                ExcelFile __excel5 = new ExcelFile();
                var _TaskExcel1 = Task.Run(() => __excel = ExcelFile.Load(_templatePath));
                var _TaskExcel2 = Task.Run(() => __excel2 = ExcelFile.Load(_templatePath));
                var _TaskExcel3 = Task.Run(() => __excel3 = ExcelFile.Load(_templatePath));
                var _TaskExcel4 = Task.Run(() => __excel4 = ExcelFile.Load(_templatePath));
                var _TaskExcel5 = Task.Run(() => __excel5 = ExcelFile.Load(_templatePath));

                Task.WaitAll(_TaskExcel1, _TaskExcel2, _TaskExcel3, _TaskExcel4, _TaskExcel5);

                var _Task_WLInfo = Task.Run(() => _info.GetRptMDWinLossInfoV2(pAgentCodeIn, pShowSubLevel).ToList());
                var _Task_AgentRelation = Task.Run(() => _info.GetAgentRelation(pAgentCodeIn, 'N').ToList());
                var _Task_Credit = Task.Run(() => _info.GetAgentCreditV2(pAgentCodeIn).ToList());
                var _Task_MDDtl = Task.Run(() => _info.GetRptMDWinLossMthDtl_ByYear(pAgentCodeIn, pShowSubLevel, pLocation, pYear).ToList());
                var _Task_MDDtl2 = Task.Run(() => _info.GetRptMDWinLossMthDtl_ByYear(pAgentCodeIn, pShowSubLevel, pLocation, DateTime.Now.AddYears(-1).Year.ToString()).ToList());
                //var _Task_CreditPreset = Task.Run(() => _info.GetAgentCreditPreset_AgentCodeIn(pAgentCodeIn).ToList());
                var _Task_MDLabel = Task.Run(() => _info.GetRptMDLabel(pAgentCodeIn).ToList());
                var _Task_ContactCount = Task.Run(() => _info.GetAgentContactCount(pAgentCodeIn, "zh-tw").ToList());
                var _Task_ContactDtl = Task.Run(() => _info.GetAgentContactDtl(pAgentCodeIn, 10, "zh-tw").ToList());
                var _Task_MDGift = Task.Run(() => _info.GetRptMDGift(pAgentCodeIn).ToList());
                var _Task_SuggestCompAmt = Task.Run(() => _info.GetSuggestCompAmount(pAgentCodeIn, pYear + DateTime.Now.Month.ToString(), ref _pCompAmount, ref _pThisMthCompAmount));
                // var _Task_AgentMthBal = Task.Run(() => _info.GetMDWinLossAgentMthBal(pYear, pAgentCodeIn, "").ToList());
                var _Task_MDAsset = Task.Run(() => _info.GetMDAssetByCurrCode(pAgentCodeIn, pYear, pMonth).ToList());
                var _Task_MDLastCheckIn = Task.Run(() => _info.GetMDLastCheckInInfo(pAgentCodeIn).ToList());
                var _Task_MDPoint = Task.Run(() => _info.GetAgentPointExp_V2(pYear + pMonth, pAgentCodeIn, LoginInfo.wLineGrp).ToList());
                var _Task_MDCreditHistory = Task.Run(() => _info.GetMDCreditHistory(pYear + pMonth, pAgentCodeIn).ToList());
                var _Task_AgentFundFlow1 = Task.Run(() => _info.SUNCRM_GetAgentFundFlowSummary(pAgentCodeIn, pYearMonth3));
                var _Task_AgentFundFlow2 = Task.Run(() => _info.SUNCRM_GetAgentFundFlowSummary(pAgentCodeIn, pYearMonth2));
                var _Task_AgentFundFlow3 = Task.Run(() => _info.SUNCRM_GetAgentFundFlowSummary(pAgentCodeIn, pYear + pMonth));
                var _Task_AgentFundFlowTotal = Task.Run(() => _info.SUNCRM_GetAgentFundFlowSummary(pAgentCodeIn, ""));

                //System.Diagnostics.Debug.WriteLine("-------------------------------------Check Start DB");
                Task.WaitAll(_Task_WLInfo, _Task_Credit, _Task_AgentRelation, _Task_Credit, _Task_MDDtl, _Task_MDDtl2, _Task_MDLabel, _Task_ContactCount, _Task_ContactDtl, _Task_MDGift, _Task_SuggestCompAmt, _Task_MDAsset, _Task_MDLastCheckIn,
                    _Task_MDPoint, _Task_MDCreditHistory, _Task_AgentFundFlow1, _Task_AgentFundFlow2, _Task_AgentFundFlow3, _Task_AgentFundFlowTotal);
                //System.Diagnostics.Debug.WriteLine("-------------------------------------Check END DB");

                List<GetRptMDWinLossInfoV2Result> LstMDInfo = _Task_WLInfo.Result;
                List<GetAgentRelationResult> LstAgentRelation = _Task_AgentRelation.Result;
                List<GetAgentCredit_AgentCodeIn_V2Result> LstAgentCredit = _Task_Credit.Result;
                List<GetRptMDWinLossMthDtl_ByYearResult> LstMDDtl = _Task_MDDtl.Result;
                List<GetRptMDWinLossMthDtl_ByYearResult> LstMDDtl2 = _Task_MDDtl2.Result;
                //List<GetAgentCreditPreset_AgentCodeInResult> LstAgentCreditPreset = _Task_CreditPreset.Result;
                List<GetRptMDLabelResult> LstAgentLabel = _Task_MDLabel.Result;
                List<GetAgentContactCountResult> LstContactCount = _Task_ContactCount.Result;
                List<GetAgentContactDtlResult> LstContactDtl = _Task_ContactDtl.Result;
                List<GetRptMDGiftResult> LstGiftDtl = _Task_MDGift.Result;
                //List<GetMDWinLossAgentMthBalResult> LstAgentMthBal = _Task_AgentMthBal.Result;
                List<GetMDAssetByCurrCodeResult> LstMDAsset = _Task_MDAsset.Result;
                GetMDLastCheckInInfoResult LstMDLastCheckIn = _Task_MDLastCheckIn.Result.FirstOrDefault();
                List<GetAgentPointExp_V2Result> LstMDpoint = _Task_MDPoint.Result;
                List<GetMDCreditHistoryResult> LstMDCreditHistory = _Task_MDCreditHistory.Result;
                SUNCRM_GetAgentFundFlowSummaryResult LstAgentFundFlow1 = _Task_AgentFundFlow1.Result.FirstOrDefault();
                SUNCRM_GetAgentFundFlowSummaryResult LstAgentFundFlow2 = _Task_AgentFundFlow2.Result.FirstOrDefault();
                SUNCRM_GetAgentFundFlowSummaryResult LstAgentFundFlow3 = _Task_AgentFundFlow3.Result.FirstOrDefault();
                SUNCRM_GetAgentFundFlowSummaryResult LstAgentFundFlowTotal = _Task_AgentFundFlowTotal.Result.FirstOrDefault();
                //System.Diagnostics.Debug.WriteLine("-------------------------------------Jacky Check Start PHOTO");
                MemoryStream wPhoto = getPhoto(Convert.ToInt64(pAgentCodeIn), FileCategory.AGENT.ToString(), FileType.ID.ToString(), 20, 1);
                MemoryStream wBossPhoto = null;
                if (!string.IsNullOrEmpty(LstMDInfo[0].wMDBossCodeIn)) {
                    wBossPhoto = getPhoto(Convert.ToInt64(LstMDInfo[0].wMDBossCodeIn), FileCategory.AGENT.ToString(), FileType.PHOTO.ToString(), 20, 1);
                }

                string _PrintDate = DateTime.Now.ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY);
                string _showsub = "";
                string _region = "";
                if (pShowSubLevel == "Y") _showsub = " | " + Lang.txtMDWinlossData;
                if (pLocation == "")
                    _region = " | " + Lang.txtAllRegion;
                else
                    _region = " | " + Share.Utils.GetLangByKey("txt" + pLocation);




                //var _Task_Sheet1 = Task.Run(() => GenSection1(pYear, LstMDInfo, LstMDDtl, LstAgentRelation, LstAgentCredit, LstAgentLabel, LstContactCount, LstContactDtl, LstGiftDtl,
                //LstAgentMthBal, LstMDAsset, LstMDLastCheckIn, LstMDpoint, LstMDCreditHistory, wPhoto, wBossPhoto, __excel.Worksheets[0]));
                var _Task_Sheet1 = Task.Run(() => GenSection1(_PrintDate, pUpdBy, pYear, wPhoto, wBossPhoto, __excel.Worksheets[0], LstMDInfo, LstAgentLabel, LstAgentRelation));
                var _Task_Sheet2 = Task.Run(() => GenSection2(_PrintDate, __excel2.Worksheets[1], LstContactCount, LstContactDtl, LstMDLastCheckIn, LstMDpoint));
                var _Task_Sheet3 = Task.Run(() => GenSection3(_PrintDate, __excel3.Worksheets[1], LstMDInfo, LstMDCreditHistory));
                var _Task_Sheet4 = Task.Run(() => GenSection4(_PrintDate, DateTime.Now.AddMonths(-2), DateTime.Now.AddMonths(-1), DateTime.Now, __excel4.Worksheets[0], LstMDAsset, LstAgentFundFlow1, LstAgentFundFlow2, LstAgentFundFlow3, LstAgentFundFlowTotal));
                var _Task_Sheet5 = Task.Run(() => GenSection5(_PrintDate, pYear, DateTime.Now.AddYears(-1).Year.ToString(), _showsub, _region, __excel5.Worksheets[0], LstMDDtl, LstMDDtl2));

                Task.WaitAll(_Task_Sheet1, _Task_Sheet2, _Task_Sheet3, _Task_Sheet4, _Task_Sheet5);
                // if (_PrintPDF) {
                //PrintSetting(__excel.Worksheets[0]);
                // PrintSetting(__excel2.Worksheets[0]);
                // PrintSetting(__excel3.Worksheets[0]);
                //PrintSetting(__excel4.Worksheets[0]);
                //PrintSetting(__excel5.Worksheets[0]);
                // }
                __excel.Worksheets[1].Delete();

                __excel.Worksheets.AddCopy("Sheet2", __excel2.Worksheets[1]);

                __excel.Worksheets.AddCopy("Sheet3", __excel3.Worksheets[1]);

                __excel.Worksheets.AddCopy("Sheet4", __excel4.Worksheets[0]);

                __excel.Worksheets.AddCopy("Sheet5", __excel5.Worksheets[0]);





                // }
                //System.Diagnostics.Debug.WriteLine("------------------------------------- Check END");
                if (_PrintPDF || _PrintImage) {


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

        private void MDSheet(string pYear, List<GetRptMDWinLossInfoV2Result> LstMDInfo, List<GetRptMDWinLossMthDtl_ByYearResult> LstMDDtl, List<GetAgentRelationResult> LstAgentRelation, List<GetAgentCredit_AgentCodeIn_V2Result> LstAgentCredit,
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
                _ws.Cells["D1"].Value = " | " + Lang.txtAllRegion;
            else
                _ws.Cells["D1"].Value = " | " + Share.Utils.GetLangByKey("txt" + pLocation);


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
               440, HorizontalAlignmentStyle.Left, false, "", true, 1, 2);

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
               440, HorizontalAlignmentStyle.Left);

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
               440, HorizontalAlignmentStyle.Center);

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
               440, HorizontalAlignmentStyle.Center);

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
            setDtlValueToCell(_ws, CurrRow, "I", Lang.global_AnnualResults, GetTotalAmount(LstMDDtl, pYear.ToString(), "I"));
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
               440, HorizontalAlignmentStyle.Center);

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
            setDtlValueToCell(_ws, CurrRow, "A", Lang.global_AnnualResults, GetTotalAmount(LstMDDtl, pYear.ToString(), "A"));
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
               440, HorizontalAlignmentStyle.Center);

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
            setDtlValueToCell(_ws, CurrRow, "B", Lang.global_AnnualResults, GetTotalAmount(LstMDDtl, pYear.ToString(), "B"));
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
               440, HorizontalAlignmentStyle.Center);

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
            setDtlValueToCell(_ws, CurrRow, "B", Lang.global_AnnualResults, GetTotalAmount(LstMDDtl, pYear.ToString(), "Y"));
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
            setDtlValueToCell(_ws, CurrRow, "F", Lang.global_AnnualResults, GetTotalAmount(LstMDDtl, pYear.ToString(), "F"));
            FormatFreeStyle(_ws, "B", CurrRow - 1, Color.FromArgb(242, 242, 242), Color.FromArgb(242, 242, 242), Color.FromArgb(89, 89, 89),
                 320, HorizontalAlignmentStyle.Center);
            FormatFreeStyle(_ws, "F", CurrRow - 1, Color.FromArgb(253, 233, 217), Color.FromArgb(235, 241, 222), Color.FromArgb(89, 89, 89),
                 320, HorizontalAlignmentStyle.Center, true, "H");


            #endregion

        }

        private void PrintSetting(ExcelWorksheet _ws) {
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
        }
        private void GenSection1(string pPrintDate, string pUser, string pYear, MemoryStream wPhoto, MemoryStream wBossPhoto, ExcelWorksheet _ws, List<GetRptMDWinLossInfoV2Result> LstMDInfo,
            List<GetRptMDLabelResult> LstAgentLabel, List<GetAgentRelationResult> LstAgentRelation) {
            int CurrRow = 0;
            Color _TitleBackColor = Color.FromArgb(249, 249, 249);
            Color _SubTitleColor = Color.FromArgb(204, 204, 204);
            Color _GridHeaderColor = Color.FromArgb(229, 229, 229);
            Color _TitleTextColor = Color.FromArgb(93, 88, 82);
            Color _ValueTextColor = Color.FromArgb(136, 136, 136);

            SetDefaultWidth(_ws);

            _ws.Cells["B1"].Value = Lang.global_txtAgentInfo;
            _ws.Cells["I1"].Value = pUpdBy + Environment.NewLine + pPrintDate;

            FormatFreeStyle(_ws, "B", 0, _TitleBackColor, _TitleBackColor, _TitleTextColor, 600, HorizontalAlignmentStyle.Center,
              false, "", true, 1, 7);
            FormatFreeStyle(_ws, "I", 0, _TitleBackColor, _TitleBackColor, _TitleTextColor, 280, HorizontalAlignmentStyle.Right);

            _ws.NamedRanges.SetPrintTitles(_ws.Rows[0], 1);

            //戶口
            #region
            _ws.Cells["B2"].Value = Lang.txtBasicInfo;
            FormatFreeStyle(_ws, "B", 1, _SubTitleColor, _SubTitleColor, _TitleTextColor, 480, HorizontalAlignmentStyle.Left,
            false, "", true, 1, 8);


            _ws.Cells["B3"].Value = LstMDInfo[0].wAgentCode_Old.ToString() + " " + LstMDInfo[0].wCName.ToString() + " (" + LstMDInfo[0].wNickName.ToString() + ")";
            FormatFreeStyle(_ws, "B", 2, _TitleBackColor, _TitleBackColor, _TitleTextColor, 600, HorizontalAlignmentStyle.Left,
              false, "", true, 1, 4);



            _ws.Cells["F3"].Value = LstMDInfo[0].wAgentType;
            FormatFreeStyle(_ws, "F", 2, Color.FromArgb(218, 130, 202), Color.FromArgb(218, 130, 202), Color.White, 440);

            _ws.Cells["B4"].Value = Lang.txtRegionTitle + "(" + Lang.txtCountry + "/" + Lang.txtProvince_County_City + ")";
            _ws.Cells["D4"].Value = LstMDInfo[0].wProvince;
            FormatFreeStyle(_ws, "B", 3, _TitleBackColor, _TitleBackColor, _TitleTextColor, 440, HorizontalAlignmentStyle.Left, false, "", true, 1, 2);
            FormatFreeStyle(_ws, "D", 3, _TitleBackColor, _TitleBackColor, _ValueTextColor, 440, HorizontalAlignmentStyle.Left, false, "", true, 3, 4);

            _ws.Cells["F4"].Value = Lang.wLangCd;
            _ws.Cells["G4"].Value = "";
            FormatFreeStyle(_ws, "F", 3, _TitleBackColor, _TitleBackColor, _TitleTextColor, 440, HorizontalAlignmentStyle.Left);
            FormatFreeStyle(_ws, "G", 3, _TitleBackColor, _TitleBackColor, _ValueTextColor, 440, HorizontalAlignmentStyle.Left);


            _ws.Cells["B5"].Value = Lang.txtAccount_Type;
            _ws.Cells["D5"].Value = Share.Global.OptionLst.AgentIdentityDtlV2Lst.Options.Where(x => x.Key == LstMDInfo[0].wAgentIdentity).Select(x => x.Title).FirstOrDefault() ?? "";
            FormatFreeStyle(_ws, "B", 4, _TitleBackColor, _TitleBackColor, _TitleTextColor, 440, HorizontalAlignmentStyle.Left, false, "", true, 1, 2);
            FormatFreeStyle(_ws, "D", 4, _TitleBackColor, _TitleBackColor, _ValueTextColor, 440, HorizontalAlignmentStyle.Left, false, "", true, 3, 4);

            _ws.Cells["F5"].Value = Lang.wGender;
            _ws.Cells["G5"].Value = LstMDInfo[0].wSex == 'M' ? Lang.txtSexOptM : Lang.txtSexOptF;
            FormatFreeStyle(_ws, "F", 4, _TitleBackColor, _TitleBackColor, _TitleTextColor, 440, HorizontalAlignmentStyle.Left);
            FormatFreeStyle(_ws, "G", 4, _TitleBackColor, _TitleBackColor, _ValueTextColor, 440, HorizontalAlignmentStyle.Left);

            _ws.Cells["B6"].Value = Lang.global_txtBirthDay;
            _ws.Cells["D6"].Value = (LstMDInfo[0].wBirthDate ?? DateTime.Now).ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY);
            FormatFreeStyle(_ws, "B", 5, _TitleBackColor, _TitleBackColor, _TitleTextColor, 440, HorizontalAlignmentStyle.Left, false, "", true, 1, 2);
            FormatFreeStyle(_ws, "D", 5, _TitleBackColor, _TitleBackColor, _ValueTextColor, 440, HorizontalAlignmentStyle.Left, false, "", true, 3, 4);

            _ws.Cells["F6"].Value = Lang.txtAge;
            _ws.Cells["G6"].Value = LstMDInfo[0].wAge.ToString();
            FormatFreeStyle(_ws, "F", 5, _TitleBackColor, _TitleBackColor, _TitleTextColor, 440, HorizontalAlignmentStyle.Left);
            FormatFreeStyle(_ws, "G", 5, _TitleBackColor, _TitleBackColor, _ValueTextColor, 440, HorizontalAlignmentStyle.Left);

            _ws.Cells["B7"].Value = Lang.wAgentCreateDate;
            _ws.Cells["D7"].Value = (LstMDInfo[0].wCreateDate ?? DateTime.Now).ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY)
                + "(" + (DateTime.Now - LstMDInfo[0].wCreateDate.Value).TotalDays.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT) + Lang.wDay + ")";
            FormatFreeStyle(_ws, "B", 6, _TitleBackColor, _TitleBackColor, _TitleTextColor, 440, HorizontalAlignmentStyle.Left, false, "", true, 1, 2);
            FormatFreeStyle(_ws, "D", 6, _TitleBackColor, _TitleBackColor, _ValueTextColor, 440, HorizontalAlignmentStyle.Left, false, "", true, 3, 4);


            _ws.Cells["B8"].Value = Lang.txtAgentCategories;
            FormatFreeStyle(_ws, "B", 7, _TitleBackColor, _TitleBackColor, _TitleTextColor, 440, HorizontalAlignmentStyle.Left, false, "", true, 1, 2);
            CurrRow = 7;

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
                        Size = 440,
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
                new AnchorCell(_ws.Columns["H"], _ws.Rows[2], 100000, 50000), _PrintPDF ? 260 : 150, _PrintPDF ? 260 : 150,
                ExcelPictureFormat.Jpeg);


            CurrRow++;
            #endregion

            //幕後老闆資料
            #region

            if (!string.IsNullOrEmpty(LstMDInfo[0].wMDBossCodeIn)) {
                CurrRow++;

                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txt_RptMDBossInfo;
                if (wBossPhoto != null)
                    _ws.Pictures.Add(wBossPhoto, PositioningMode.FreeFloating,
                    new AnchorCell(_ws.Columns["H"], _ws.Rows[CurrRow], 100000, 50000), _PrintPDF ? 260 : 150, _PrintPDF ? 260 : 150,
                    ExcelPictureFormat.Jpeg);

                CurrRow++;
                _ws.Cells["B" + (CurrRow + 1)].Value = LstMDInfo[0].wMDBossName + " (" + LstMDInfo[0].wMDBossNickName + ")";
                FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 480, HorizontalAlignmentStyle.Left, false, "", true, 1, 2);

                CurrRow++;
                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtRegionTitle + "(" + Lang.txtCountry + "/" + Lang.txtProvince_County_City + ")";
                _ws.Cells["D" + (CurrRow + 1)].Value = LstMDInfo[0].wMDBossProvince;

                FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 440, HorizontalAlignmentStyle.Left, false, "", true, 1, 2);
                FormatFreeStyle(_ws, "D", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 440, HorizontalAlignmentStyle.Left, false, "", true, 3, 4);

                _ws.Cells["F" + (CurrRow + 1)].Value = Lang.wGender;
                _ws.Cells["G" + (CurrRow + 1)].Value = LstMDInfo[0].wMDBossSex == 'M' ? Lang.txtSexOptM : Lang.txtSexOptF;
                FormatFreeStyle(_ws, "F", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 440, HorizontalAlignmentStyle.Left);
                FormatFreeStyle(_ws, "G", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 440, HorizontalAlignmentStyle.Left);

                CurrRow++;
                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wBirthDate;
                _ws.Cells["D" + (CurrRow + 1)].Value = (LstMDInfo[0].wMDBossBirthDate ?? DateTime.Now).ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY);
                FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 440, HorizontalAlignmentStyle.Left, false, "", true, 1, 2);
                FormatFreeStyle(_ws, "D", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 440, HorizontalAlignmentStyle.Left, false, "", true, 3, 4);

                _ws.Cells["F" + (CurrRow + 1)].Value = Lang.txtAge;
                _ws.Cells["G" + (CurrRow + 1)].Value = LstMDInfo[0].wMDBossAge;
                FormatFreeStyle(_ws, "F", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 440, HorizontalAlignmentStyle.Left);
                FormatFreeStyle(_ws, "G", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 440, HorizontalAlignmentStyle.Left);
            }


            #endregion

            //上線戶口
            #region
            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtRelateAgent;
            FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor, _SubTitleColor, _TitleTextColor, 440, HorizontalAlignmentStyle.Left, false, "", true, 1, 8);

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wUpLineAgent;
            _ws.Cells["D" + (CurrRow + 1)].Value = Lang.global_txtAgentIdentity;
            _ws.Cells["F" + (CurrRow + 1)].Value = Lang.txtAgentCName;
            _ws.Cells["H" + (CurrRow + 1)].Value = Lang.txtMDBossCName;
            FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 440, HorizontalAlignmentStyle.Left, false, "", true, 1, 2);
            FormatFreeStyle(_ws, "D", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 440, HorizontalAlignmentStyle.Left, false, "", true, 3, 4);
            FormatFreeStyle(_ws, "F", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 440, HorizontalAlignmentStyle.Left, false, "", true, 5, 6);
            FormatFreeStyle(_ws, "H", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 440, HorizontalAlignmentStyle.Left, false, "", true, 7, 8);

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = LstMDInfo[0].wUplvlAgentCode_Display;
            _ws.Cells["D" + (CurrRow + 1)].Value = Share.Global.OptionLst.AgentIdentityDtlV2Lst.Options.Where(x => x.Key == LstMDInfo[0].wUplvlAgentIdentity).Select(x => x.Title).FirstOrDefault() ?? "";
            _ws.Cells["F" + (CurrRow + 1)].Value = !string.IsNullOrEmpty(LstMDInfo[0].wUplvlAgentCName) ? LstMDInfo[0].wUplvlAgentCName + " - (" + LstMDInfo[0].wUplvlAgentNickName + ")" : "";
            _ws.Cells["H" + (CurrRow + 1)].Value = !string.IsNullOrEmpty(LstMDInfo[0].wUplvlMDBossCName) ? LstMDInfo[0].wUplvlMDBossCName + " (-" + LstMDInfo[0].wUplvlMDBossNickName + ")" : "";
            FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 440, HorizontalAlignmentStyle.Left, false, "", true, 1, 2);
            FormatFreeStyle(_ws, "D", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 440, HorizontalAlignmentStyle.Left, false, "", true, 3, 4);
            FormatFreeStyle(_ws, "F", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 440, HorizontalAlignmentStyle.Left, false, "", true, 5, 6);
            FormatFreeStyle(_ws, "H", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 440, HorizontalAlignmentStyle.Left, false, "", true, 7, 8);

            //關聯戶口
            CurrRow++;
            int _AgentRelationFirstRow = CurrRow;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtRelateAgentAccount;
            _ws.Cells["D" + (CurrRow + 1)].Value = Lang.txtType;
            _ws.Cells["F" + (CurrRow + 1)].Value = Lang.txtAgentCName;
            _ws.Cells["H" + (CurrRow + 1)].Value = Lang.txtMDBossCName;

            FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 440, HorizontalAlignmentStyle.Left, false, "", true, 1, 2);
            FormatFreeStyle(_ws, "D", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 440, HorizontalAlignmentStyle.Left, false, "", true, 3, 4);
            FormatFreeStyle(_ws, "F", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 440, HorizontalAlignmentStyle.Left, false, "", true, 5, 6);
            FormatFreeStyle(_ws, "H", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 440, HorizontalAlignmentStyle.Left, false, "", true, 7, 8);


            CurrRow++;
            foreach (var item in LstAgentRelation) {
                _ws.Cells["B" + (CurrRow + 1)].Value = item.wAgentCode_Display;
                _ws.Cells["D" + (CurrRow + 1)].Value = Share.Global.OptionLst.AgentRelationTypeLst.Options.Where(x => x.Key == item.wRelation).Select(x => x.Title).FirstOrDefault() ?? "";
                _ws.Cells["F" + (CurrRow + 1)].Value = item.wCName;
                _ws.Cells["H" + (CurrRow + 1)].Value = !string.IsNullOrEmpty(item.wMDBossCName) ? item.wMDBossCName + " - (" + item.wMDBossNickName + ")" : "";
                FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 440, HorizontalAlignmentStyle.Left, false, "", true, 1, 2);
                FormatFreeStyle(_ws, "D", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 440, HorizontalAlignmentStyle.Left, false, "", true, 3, 4);
                FormatFreeStyle(_ws, "F", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 440, HorizontalAlignmentStyle.Left, false, "", true, 5, 6);
                FormatFreeStyle(_ws, "H", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 440, HorizontalAlignmentStyle.Left, false, "", true, 7, 8);
                CurrRow++;
            }
            #endregion

        }
        private void GenSection2(string pPrintDate, ExcelWorksheet _ws, List<GetAgentContactCountResult> LstContactCount, List<GetAgentContactDtlResult> LstContactDtl, GetMDLastCheckInInfoResult LstMDLastCheckIn, List<GetAgentPointExp_V2Result> LstMDpoint) {
            int CurrRow = 0;
            decimal _ContactTotal = 0;
            Color _TitleBackColor = Color.FromArgb(218, 150, 38);
            Color _SubTitleColor = Color.FromArgb(252, 232, 197);
            Color _GridHeaderTextColor = Color.FromArgb(56, 56, 56);
            Color _TitleTextColor = Color.FromArgb(218, 150, 38);
            Color _ValueTextColor = Color.FromArgb(136, 136, 136);

            SetDefaultWidth(_ws);
            //接觸歷史
            #region 接觸歷史

            _ws.Cells["B1"].Value = Lang.txtContect + " • " + Lang.typeCRMBAR_SCHEDULE_Core + " • " + Lang.txtCOMP + " • " + Lang.txtPoint;
            _ws.Cells["I1"].Value = pUpdBy + Environment.NewLine + pPrintDate;
            FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, Color.White, 600, HorizontalAlignmentStyle.Center,
             false, "", true, 1, 7);
            FormatFreeStyle(_ws, "I", CurrRow, _TitleBackColor, _TitleBackColor, Color.White, 280, HorizontalAlignmentStyle.Right);

            _ws.NamedRanges.SetPrintTitles(_ws.Rows[0], 1);

            CurrRow++;
            _ContactTotal = (decimal)LstContactCount.Where(x => (x.wCode == "04" || x.wCode == "05")).Select(x => x.wConactCount).Sum();
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtDinner;
            _ws.Cells["H" + (CurrRow + 1)].Value = Lang.txtTotalNum;
            _ws.Cells["I" + (CurrRow + 1)].Value = _ContactTotal.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor, _SubTitleColor, _GridHeaderTextColor, 440, HorizontalAlignmentStyle.Left,
             true, "I");

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = LstContactCount.Where(x => x.wCode == "04").Select(x => x.wTitle).FirstOrDefault();
            _ws.Cells["D" + (CurrRow + 1)].Value = GetContactValue((decimal)LstContactCount.Where(x => x.wCode == "04").Select(x => x.wConactCount).FirstOrDefault(), _ContactTotal);
            FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, _TitleTextColor, 440, HorizontalAlignmentStyle.Left,
             false, "", true, 1, 2);
            FormatFreeStyle(_ws, "D", CurrRow, Color.White, Color.White, _ValueTextColor, 440, HorizontalAlignmentStyle.Left,
             false, "", true, 3, 4);

            _ws.Cells["F" + (CurrRow + 1)].Value = LstContactCount.Where(x => x.wCode == "05").Select(x => x.wTitle).FirstOrDefault();
            _ws.Cells["H" + (CurrRow + 1)].Value = GetContactValue((decimal)LstContactCount.Where(x => x.wCode == "05").Select(x => x.wConactCount).FirstOrDefault(), _ContactTotal);
            FormatFreeStyle(_ws, "F", CurrRow, Color.White, Color.White, _TitleTextColor, 440, HorizontalAlignmentStyle.Left,
             false, "", true, 5, 6);
            FormatFreeStyle(_ws, "H", CurrRow, Color.White, Color.White, _ValueTextColor, 440, HorizontalAlignmentStyle.Left,
             false, "", true, 7, 8);

            CurrRow += 3;
            _ContactTotal = (decimal)LstContactCount.Where(x => (x.wCode == "02" || x.wCode == "09" || x.wCode == "10" || x.wCode == "11" || x.wCode == "12")).Select(x => x.wConactCount).Sum();
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtEntertain;
            _ws.Cells["H" + (CurrRow + 1)].Value = Lang.txtTotalNum;
            _ws.Cells["I" + (CurrRow + 1)].Value = _ContactTotal.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor, _SubTitleColor, _GridHeaderTextColor, 440, HorizontalAlignmentStyle.Left,
             true, "I");

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = LstContactCount.Where(x => x.wCode == "02").Select(x => x.wTitle).FirstOrDefault();
            _ws.Cells["D" + (CurrRow + 1)].Value = GetContactValue((decimal)LstContactCount.Where(x => x.wCode == "02").Select(x => x.wConactCount).FirstOrDefault(), _ContactTotal);
            FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, _TitleTextColor, 440, HorizontalAlignmentStyle.Left,
             false, "", true, 1, 2);
            FormatFreeStyle(_ws, "D", CurrRow, Color.White, Color.White, _ValueTextColor, 440, HorizontalAlignmentStyle.Left,
             false, "", true, 3, 4);

            _ws.Cells["F" + (CurrRow + 1)].Value = LstContactCount.Where(x => x.wCode == "09").Select(x => x.wTitle).FirstOrDefault();
            _ws.Cells["H" + (CurrRow + 1)].Value = GetContactValue((decimal)LstContactCount.Where(x => x.wCode == "09").Select(x => x.wConactCount).FirstOrDefault(), _ContactTotal);
            FormatFreeStyle(_ws, "F", CurrRow, Color.White, Color.White, _TitleTextColor, 440, HorizontalAlignmentStyle.Left,
             false, "", true, 5, 6);
            FormatFreeStyle(_ws, "H", CurrRow, Color.White, Color.White, _ValueTextColor, 440, HorizontalAlignmentStyle.Left,
             false, "", true, 7, 8);


            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = LstContactCount.Where(x => x.wCode == "10").Select(x => x.wTitle).FirstOrDefault();
            _ws.Cells["D" + (CurrRow + 1)].Value = GetContactValue((decimal)LstContactCount.Where(x => x.wCode == "10").Select(x => x.wConactCount).FirstOrDefault(), _ContactTotal);
            FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, _TitleTextColor, 440, HorizontalAlignmentStyle.Left,
             false, "", true, 1, 2);
            FormatFreeStyle(_ws, "D", CurrRow, Color.White, Color.White, _ValueTextColor, 440, HorizontalAlignmentStyle.Left,
             false, "", true, 3, 4);

            _ws.Cells["F" + (CurrRow + 1)].Value = LstContactCount.Where(x => x.wCode == "11").Select(x => x.wTitle).FirstOrDefault();
            _ws.Cells["H" + (CurrRow + 1)].Value = GetContactValue((decimal)LstContactCount.Where(x => x.wCode == "11").Select(x => x.wConactCount).FirstOrDefault(), _ContactTotal);
            FormatFreeStyle(_ws, "F", CurrRow, Color.White, Color.White, _TitleTextColor, 440, HorizontalAlignmentStyle.Left,
             false, "", true, 5, 6);
            FormatFreeStyle(_ws, "H", CurrRow, Color.White, Color.White, _ValueTextColor, 440, HorizontalAlignmentStyle.Left,
             false, "", true, 7, 8);

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = LstContactCount.Where(x => x.wCode == "12").Select(x => x.wTitle).FirstOrDefault();
            _ws.Cells["D" + (CurrRow + 1)].Value = GetContactValue((decimal)LstContactCount.Where(x => x.wCode == "12").Select(x => x.wConactCount).FirstOrDefault(), _ContactTotal);
            FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, _TitleTextColor, 440, HorizontalAlignmentStyle.Left,
             false, "", true, 1, 2);
            FormatFreeStyle(_ws, "D", CurrRow, Color.White, Color.White, _ValueTextColor, 440, HorizontalAlignmentStyle.Left,
             false, "", true, 3, 4);

            CurrRow += 3;
            _ContactTotal = (decimal)LstContactCount.Where(x => (x.wCode == "03" || x.wCode == "06" || x.wCode == "01" || x.wCode == "07" || x.wCode == "08")).Select(x => x.wConactCount).Sum();
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtDateMeet;
            _ws.Cells["H" + (CurrRow + 1)].Value = Lang.txtTotalNum;
            _ws.Cells["I" + (CurrRow + 1)].Value = _ContactTotal.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor, _SubTitleColor, _GridHeaderTextColor, 440, HorizontalAlignmentStyle.Left,
             true, "I");

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = LstContactCount.Where(x => x.wCode == "03").Select(x => x.wTitle).FirstOrDefault();
            _ws.Cells["D" + (CurrRow + 1)].Value = GetContactValue((decimal)LstContactCount.Where(x => x.wCode == "03").Select(x => x.wConactCount).FirstOrDefault(), _ContactTotal);
            FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, _TitleTextColor, 440, HorizontalAlignmentStyle.Left,
             false, "", true, 1, 2);
            FormatFreeStyle(_ws, "D", CurrRow, Color.White, Color.White, _ValueTextColor, 440, HorizontalAlignmentStyle.Left,
             false, "", true, 3, 4);

            _ws.Cells["F" + (CurrRow + 1)].Value = LstContactCount.Where(x => x.wCode == "06").Select(x => x.wTitle).FirstOrDefault();
            _ws.Cells["H" + (CurrRow + 1)].Value = GetContactValue((decimal)LstContactCount.Where(x => x.wCode == "06").Select(x => x.wConactCount).FirstOrDefault(), _ContactTotal);
            FormatFreeStyle(_ws, "F", CurrRow, Color.White, Color.White, _TitleTextColor, 440, HorizontalAlignmentStyle.Left,
             false, "", true, 5, 6);
            FormatFreeStyle(_ws, "H", CurrRow, Color.White, Color.White, _ValueTextColor, 440, HorizontalAlignmentStyle.Left,
             false, "", true, 7, 8);

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = LstContactCount.Where(x => x.wCode == "01").Select(x => x.wTitle).FirstOrDefault();
            _ws.Cells["D" + (CurrRow + 1)].Value = GetContactValue((decimal)LstContactCount.Where(x => x.wCode == "01").Select(x => x.wConactCount).FirstOrDefault(), _ContactTotal);
            FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, _TitleTextColor, 440, HorizontalAlignmentStyle.Left,
             false, "", true, 1, 2);
            FormatFreeStyle(_ws, "D", CurrRow, Color.White, Color.White, _ValueTextColor, 440, HorizontalAlignmentStyle.Left,
             false, "", true, 3, 4);

            _ws.Cells["F" + (CurrRow + 1)].Value = LstContactCount.Where(x => x.wCode == "07").Select(x => x.wTitle).FirstOrDefault();
            _ws.Cells["H" + (CurrRow + 1)].Value = GetContactValue((decimal)LstContactCount.Where(x => x.wCode == "07").Select(x => x.wConactCount).FirstOrDefault(), _ContactTotal);
            FormatFreeStyle(_ws, "F", CurrRow, Color.White, Color.White, _TitleTextColor, 440, HorizontalAlignmentStyle.Left,
             false, "", true, 5, 6);
            FormatFreeStyle(_ws, "H", CurrRow, Color.White, Color.White, _ValueTextColor, 440, HorizontalAlignmentStyle.Left,
             false, "", true, 7, 8);

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = LstContactCount.Where(x => x.wCode == "08").Select(x => x.wTitle).FirstOrDefault();
            _ws.Cells["D" + (CurrRow + 1)].Value = GetContactValue((decimal)LstContactCount.Where(x => x.wCode == "08").Select(x => x.wConactCount).FirstOrDefault(), _ContactTotal);
            FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, _TitleTextColor, 440, HorizontalAlignmentStyle.Left,
             false, "", true, 1, 2);
            FormatFreeStyle(_ws, "D", CurrRow, Color.White, Color.White, _ValueTextColor, 440, HorizontalAlignmentStyle.Left,
             false, "", true, 3, 4);

            #endregion

            //接觸record
            #region
            CurrRow += 3;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtContactDate;
            _ws.Cells["C" + (CurrRow + 1)].Value = Lang.global_txtType;
            _ws.Cells["E" + (CurrRow + 1)].Value = Lang.wContactTypeName;
            _ws.Cells["H" + (CurrRow + 1)].Value = Lang.txtOwner;
            FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor, _SubTitleColor, _GridHeaderTextColor, 440);
            FormatFreeStyle(_ws, "C", CurrRow, _SubTitleColor, _SubTitleColor, _GridHeaderTextColor, 440, HorizontalAlignmentStyle.Center,
            false, "", true, 2, 3);
            FormatFreeStyle(_ws, "E", CurrRow, _SubTitleColor, _SubTitleColor, _GridHeaderTextColor, 440, HorizontalAlignmentStyle.Center,
            false, "", true, 4, 6);
            FormatFreeStyle(_ws, "H", CurrRow, _SubTitleColor, _SubTitleColor, _GridHeaderTextColor, 440, HorizontalAlignmentStyle.Center,
            false, "", true, 7, 8);

            if (LstContactDtl.Count > 0) {
                foreach (GetAgentContactDtlResult c in LstContactDtl) {
                    CurrRow++;
                    _ws.Cells["B" + (CurrRow + 1)].Value = c.wContentDate.ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY);
                    _ws.Cells["C" + (CurrRow + 1)].Value = c.wType;
                    _ws.Cells["E" + (CurrRow + 1)].Value = c.wContactTypeName;
                    _ws.Cells["H" + (CurrRow + 1)].Value = c.wFollowCName;

                    FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, _ValueTextColor, 440);
                    FormatFreeStyle(_ws, "C", CurrRow, Color.White, Color.White, _ValueTextColor, 440, HorizontalAlignmentStyle.Center,
                    false, "", true, 2, 3);
                    FormatFreeStyle(_ws, "E", CurrRow, Color.White, Color.White, _ValueTextColor, 440, HorizontalAlignmentStyle.Center,
                    false, "", true, 4, 6);
                    FormatFreeStyle(_ws, "H", CurrRow, Color.White, Color.White, _ValueTextColor, 440, HorizontalAlignmentStyle.Center,
                    false, "", true, 7, 8);
                }
            }
            #endregion

            //前行程資訊
            #region
            CurrRow += 3;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtLastTravelInfo;
            _ws.Cells["I" + (CurrRow + 1)].Value = Lang.txtHKD + " | " + Lang.txtUnitM;
            FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor, _SubTitleColor, _GridHeaderTextColor, 440, HorizontalAlignmentStyle.Left,
             false, "", true, 1, 7);
            FormatFreeStyle(_ws, "I", CurrRow, _SubTitleColor, _SubTitleColor, _GridHeaderTextColor, 320, HorizontalAlignmentStyle.Left);

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtMthCheckIn;
            _ws.Cells["D" + (CurrRow + 1)].Value = Lang.global_txtNumber + (LstMDLastCheckIn.wRollCount ?? 0).ToString() + Lang.Agent_txtGameType;
            FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, _TitleTextColor, 440, HorizontalAlignmentStyle.Left,
             false, "", true, 1, 2);
            FormatFreeStyle(_ws, "D", CurrRow, Color.White, Color.White, _ValueTextColor, 440, HorizontalAlignmentStyle.Left,
             false, "", true, 3, 4);

            bool _lose = false;
            if (LstMDLastCheckIn.wTotalWinLoss < 0) {
                LstMDLastCheckIn.wTotalWinLoss = LstMDLastCheckIn.wTotalWinLoss * -1;
                _lose = true;
            }

            _ws.Cells["F" + (CurrRow + 1)].Value = Lang.txtHistoryWinloss;
            _ws.Cells["H" + (CurrRow + 1)].Value = ((LstMDLastCheckIn.wTotalWinLoss ?? 0) / 10000).ToString(ConstantString.STR_TWO_FORMAT) + Lang.global_txt10k;
            if (_lose) _ws.Cells["H" + (CurrRow + 1)].Value = _ws.Cells["H" + (CurrRow + 1)].Value + " " + Lang.txtCustLoss;
            FormatFreeStyle(_ws, "F", CurrRow, Color.White, Color.White, _TitleTextColor, 440, HorizontalAlignmentStyle.Left,
             false, "", true, 5, 6);
            FormatFreeStyle(_ws, "H", CurrRow, Color.White, Color.White, _lose ? Color.Red : _ValueTextColor, 440, HorizontalAlignmentStyle.Left,
             false, "", true, 7, 8);

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtLastCheckInDistance;
            _ws.Cells["D" + (CurrRow + 1)].Value = (LstMDLastCheckIn.wDaysAfterLastCheckIn ?? 0).ToString() + Lang.txtday;
            FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, _TitleTextColor, 440, HorizontalAlignmentStyle.Left,
             false, "", true, 1, 2);
            FormatFreeStyle(_ws, "D", CurrRow, Color.White, Color.White, _ValueTextColor, 440, HorizontalAlignmentStyle.Left,
             false, "", true, 3, 4);

            _ws.Cells["F" + (CurrRow + 1)].Value = Lang.txtHistoryRolling;
            _ws.Cells["H" + (CurrRow + 1)].Value = ((LstMDLastCheckIn.wTotalRolling ?? 0) / 10000).ToString(ConstantString.STR_TWO_FORMAT) + Lang.global_txt10k;
            FormatFreeStyle(_ws, "F", CurrRow, Color.White, Color.White, _TitleTextColor, 440, HorizontalAlignmentStyle.Left,
             false, "", true, 5, 6);
            FormatFreeStyle(_ws, "H", CurrRow, Color.White, Color.White, _ValueTextColor, 440, HorizontalAlignmentStyle.Left,
             false, "", true, 7, 8);


            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtLastWorkingDay;
            _ws.Cells["D" + (CurrRow + 1)].Value = LstMDLastCheckIn.wDaysAfterLastCheckInDate == null ? "" : LstMDLastCheckIn.wDaysAfterLastCheckInDate.Value.ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY);
            FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, _TitleTextColor, 440, HorizontalAlignmentStyle.Left,
             false, "", true, 1, 2);
            FormatFreeStyle(_ws, "D", CurrRow, Color.White, Color.White, _ValueTextColor, 440, HorizontalAlignmentStyle.Left,
             false, "", true, 3, 4);

            _ws.Cells["F" + (CurrRow + 1)].Value = Lang.txtTotalWinlossRatio;
            _ws.Cells["H" + (CurrRow + 1)].Value = (LstMDLastCheckIn.wTotalWinLossRolling ?? 0).ToString(ConstantString.STR_PERCENT_FORMAT_SHORT);
            FormatFreeStyle(_ws, "F", CurrRow, Color.White, Color.White, _TitleTextColor, 440, HorizontalAlignmentStyle.Left,
             false, "", true, 5, 6);
            FormatFreeStyle(_ws, "H", CurrRow, Color.White, Color.White, _ValueTextColor, 440, HorizontalAlignmentStyle.Left,
             false, "", true, 7, 8);

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtHighestCaptial;
            _ws.Cells["D" + (CurrRow + 1)].Value = ((LstMDLastCheckIn.wMaxRollingKey ?? 0) / 10000).ToString(ConstantString.STR_TWO_FORMAT) + Lang.global_txt10k;
            FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, _TitleTextColor, 440, HorizontalAlignmentStyle.Left,
             false, "", true, 1, 2);
            FormatFreeStyle(_ws, "D", CurrRow, Color.White, Color.White, _ValueTextColor, 440, HorizontalAlignmentStyle.Left,
             false, "", true, 3, 4);



            #endregion

            //可禮遇金額
            #region
            CurrRow += 3;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtAvalGitAmount;
            _ws.Cells["I" + (CurrRow + 1)].Value = Lang.txtHKD + " | " + Lang.txtUnitD;
            FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor, _SubTitleColor, _GridHeaderTextColor, 440, HorizontalAlignmentStyle.Left,
             false, "", true, 1, 7);
            FormatFreeStyle(_ws, "I", CurrRow, _SubTitleColor, _SubTitleColor, _GridHeaderTextColor, 320, HorizontalAlignmentStyle.Left);

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtLastWorkingDay;
            _ws.Cells["D" + (CurrRow + 1)].Value = LstMDLastCheckIn.wDaysAfterLastCheckInDate == null ? "" : LstMDLastCheckIn.wDaysAfterLastCheckInDate.Value.ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY);
            FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, _TitleTextColor, 440, HorizontalAlignmentStyle.Left,
             false, "", true, 1, 2);
            FormatFreeStyle(_ws, "D", CurrRow, Color.White, Color.White, _ValueTextColor, 440, HorizontalAlignmentStyle.Left,
             false, "", true, 3, 4);

            _ws.Cells["F" + (CurrRow + 1)].Value = Lang.txtCurrentMonth;
            _ws.Cells["G" + (CurrRow + 1)].Value = "($" + (_pThisMthCompAmount ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT) + ")";
            FormatFreeStyle(_ws, "F", CurrRow, Color.White, Color.White, _TitleTextColor, 440, HorizontalAlignmentStyle.Left,
             false, "", true, 5, 6);
            FormatFreeStyle(_ws, "G", CurrRow, Color.White, Color.White, _ValueTextColor, 440, HorizontalAlignmentStyle.Left,
             false, "", true, 7, 8);
            #endregion

            //積分餘額
            #region 積分餘額
            CurrRow += 3;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtPointBalance;
            FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor, _SubTitleColor, _GridHeaderTextColor, 440, HorizontalAlignmentStyle.Left,
             true, "I");

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtHKD;
            _ws.Cells["C" + (CurrRow + 1)].Value = (LstMDpoint.Where(x => x.wType == "SHARE_POINT_REMAIN" && x.wCurrCode == "HKD").Sum(x => x.wAmount_Share) ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, _TitleTextColor, 440, HorizontalAlignmentStyle.Left);
            FormatFreeStyle(_ws, "C", CurrRow, Color.White, Color.White, _ValueTextColor, 440, HorizontalAlignmentStyle.Left);

            _ws.Cells["D" + (CurrRow + 1)].Value = Lang.txtCNY;
            _ws.Cells["E" + (CurrRow + 1)].Value = (LstMDpoint.Where(x => x.wType == "SHARE_POINT_REMAIN" && x.wCurrCode == "CNY").Sum(x => x.wAmount_Share) ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            FormatFreeStyle(_ws, "D", CurrRow, Color.White, Color.White, _TitleTextColor, 440, HorizontalAlignmentStyle.Left);
            FormatFreeStyle(_ws, "E", CurrRow, Color.White, Color.White, _ValueTextColor, 440, HorizontalAlignmentStyle.Left);

            _ws.Cells["F" + (CurrRow + 1)].Value = Lang.txtAUD;
            _ws.Cells["G" + (CurrRow + 1)].Value = (LstMDpoint.Where(x => x.wType == "SHARE_POINT_REMAIN" && x.wCurrCode == "AUD").Sum(x => x.wAmount_Share) ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            FormatFreeStyle(_ws, "F", CurrRow, Color.White, Color.White, _TitleTextColor, 440, HorizontalAlignmentStyle.Left);
            FormatFreeStyle(_ws, "G", CurrRow, Color.White, Color.White, _ValueTextColor, 440, HorizontalAlignmentStyle.Left);

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtPHP;
            _ws.Cells["C" + (CurrRow + 1)].Value = (LstMDpoint.Where(x => x.wType == "SHARE_POINT_REMAIN" && x.wCurrCode == "PHP").Sum(x => x.wAmount_Share) ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, _TitleTextColor, 440, HorizontalAlignmentStyle.Left);
            FormatFreeStyle(_ws, "C", CurrRow, Color.White, Color.White, _ValueTextColor, 440, HorizontalAlignmentStyle.Left);

            _ws.Cells["D" + (CurrRow + 1)].Value = Lang.txtTWD;
            _ws.Cells["E" + (CurrRow + 1)].Value = (LstMDpoint.Where(x => x.wType == "SHARE_POINT_REMAIN" && x.wCurrCode == "TWD").Sum(x => x.wAmount_Share) ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            FormatFreeStyle(_ws, "D", CurrRow, Color.White, Color.White, _TitleTextColor, 440, HorizontalAlignmentStyle.Left);
            FormatFreeStyle(_ws, "E", CurrRow, Color.White, Color.White, _ValueTextColor, 440, HorizontalAlignmentStyle.Left);

            _ws.Cells["F" + (CurrRow + 1)].Value = Lang.txtUSD;
            _ws.Cells["G" + (CurrRow + 1)].Value = (LstMDpoint.Where(x => x.wType == "SHARE_POINT_REMAIN" && x.wCurrCode == "USD").Sum(x => x.wAmount_Share) ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            FormatFreeStyle(_ws, "F", CurrRow, Color.White, Color.White, _TitleTextColor, 440, HorizontalAlignmentStyle.Left);
            FormatFreeStyle(_ws, "G", CurrRow, Color.White, Color.White, _ValueTextColor, 440, HorizontalAlignmentStyle.Left);

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.type_CounterChipCode_KRW;
            _ws.Cells["C" + (CurrRow + 1)].Value = (LstMDpoint.Where(x => x.wType == "SHARE_POINT_REMAIN" && x.wCurrCode == "KRW").Sum(x => x.wAmount_Share) ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, _TitleTextColor, 440, HorizontalAlignmentStyle.Left);
            FormatFreeStyle(_ws, "C", CurrRow, Color.White, Color.White, _ValueTextColor, 440, HorizontalAlignmentStyle.Left);

            //積分餘額 non-share
            CurrRow += 3;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wDrinkNonShare + Lang.txtOutstandAmt;
            FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor, _SubTitleColor, _GridHeaderTextColor, 440, HorizontalAlignmentStyle.Left,
             true, "I");

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtHKD;
            _ws.Cells["C" + (CurrRow + 1)].Value = (LstMDpoint.Where(x => x.wType == "NON_SHARE_REMAIN" && x.wCurrCode == "HKD").Sum(x => x.wAmount_Share) ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, _TitleTextColor, 440, HorizontalAlignmentStyle.Left);
            FormatFreeStyle(_ws, "C", CurrRow, Color.White, Color.White, _ValueTextColor, 440, HorizontalAlignmentStyle.Left);

            _ws.Cells["D" + (CurrRow + 1)].Value = Lang.txtCNY;
            _ws.Cells["E" + (CurrRow + 1)].Value = (LstMDpoint.Where(x => x.wType == "NON_SHARE_REMAIN" && x.wCurrCode == "CNY").Sum(x => x.wAmount_Share) ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            FormatFreeStyle(_ws, "D", CurrRow, Color.White, Color.White, _TitleTextColor, 440, HorizontalAlignmentStyle.Left);
            FormatFreeStyle(_ws, "E", CurrRow, Color.White, Color.White, _ValueTextColor, 440, HorizontalAlignmentStyle.Left);

            _ws.Cells["F" + (CurrRow + 1)].Value = Lang.txtAUD;
            _ws.Cells["G" + (CurrRow + 1)].Value = (LstMDpoint.Where(x => x.wType == "NON_SHARE_REMAIN" && x.wCurrCode == "AUD").Sum(x => x.wAmount_Share) ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            FormatFreeStyle(_ws, "F", CurrRow, Color.White, Color.White, _TitleTextColor, 440, HorizontalAlignmentStyle.Left);
            FormatFreeStyle(_ws, "G", CurrRow, Color.White, Color.White, _ValueTextColor, 440, HorizontalAlignmentStyle.Left);

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtPHP;
            _ws.Cells["C" + (CurrRow + 1)].Value = (LstMDpoint.Where(x => x.wType == "NON_SHARE_REMAIN" && x.wCurrCode == "PHP").Sum(x => x.wAmount_Share) ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, _TitleTextColor, 440, HorizontalAlignmentStyle.Left);
            FormatFreeStyle(_ws, "C", CurrRow, Color.White, Color.White, _ValueTextColor, 440, HorizontalAlignmentStyle.Left);

            _ws.Cells["D" + (CurrRow + 1)].Value = Lang.txtTWD;
            _ws.Cells["E" + (CurrRow + 1)].Value = (LstMDpoint.Where(x => x.wType == "NON_SHARE_REMAIN" && x.wCurrCode == "TWD").Sum(x => x.wAmount_Share) ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            FormatFreeStyle(_ws, "D", CurrRow, Color.White, Color.White, _TitleTextColor, 440, HorizontalAlignmentStyle.Left);
            FormatFreeStyle(_ws, "E", CurrRow, Color.White, Color.White, _ValueTextColor, 440, HorizontalAlignmentStyle.Left);

            _ws.Cells["F" + (CurrRow + 1)].Value = Lang.txtUSD;
            _ws.Cells["G" + (CurrRow + 1)].Value = (LstMDpoint.Where(x => x.wType == "NON_SHARE_REMAIN" && x.wCurrCode == "USD").Sum(x => x.wAmount_Share) ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            FormatFreeStyle(_ws, "F", CurrRow, Color.White, Color.White, _TitleTextColor, 440, HorizontalAlignmentStyle.Left);
            FormatFreeStyle(_ws, "G", CurrRow, Color.White, Color.White, _ValueTextColor, 440, HorizontalAlignmentStyle.Left);

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.type_CounterChipCode_KRW;
            _ws.Cells["C" + (CurrRow + 1)].Value = (LstMDpoint.Where(x => x.wType == "NON_SHARE_REMAIN" && x.wCurrCode == "KRW").Sum(x => x.wAmount_Share) ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, _TitleTextColor, 440, HorizontalAlignmentStyle.Left);
            FormatFreeStyle(_ws, "C", CurrRow, Color.White, Color.White, _ValueTextColor, 440, HorizontalAlignmentStyle.Left);










            #endregion

        }

        private void GenSection3(string pPrintDate, ExcelWorksheet _ws, List<GetRptMDWinLossInfoV2Result> LstMDInfo, List<GetMDCreditHistoryResult> LstMDCreditHistory) {
            int CurrRow = 0;
            Color _TitleBackColor = Color.FromArgb(0, 141, 117);
            Color _SubTitleColor = Color.FromArgb(155, 211, 202);
            Color _GridHeaderColor = Color.FromArgb(219, 243, 239);
            Color _GridHdrTextColor = Color.FromArgb(99, 107, 105);
            Color _TitleTextColor = Color.FromArgb(35, 157, 136);
            Color _ValueTextColor = Color.FromArgb(168, 168, 168);

            SetDefaultWidth(_ws);

            _ws.Cells["B1"].Value = Lang.RollSourceType_CREDIT;
            _ws.Cells["I1"].Value = pUpdBy + Environment.NewLine + pPrintDate;
            FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, Color.White, 600, HorizontalAlignmentStyle.Center,
             false, "", true, 1, 7);
            FormatFreeStyle(_ws, "I", CurrRow, _TitleBackColor, _TitleBackColor, Color.White, 280, HorizontalAlignmentStyle.Right);

            _ws.NamedRanges.SetPrintTitles(_ws.Rows[0], 1);

            //批額狀態
            #region
            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtCreditAppointmentStatus;
            FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor,
               440, HorizontalAlignmentStyle.Left, false, "", true, 1, 7);
            _ws.Cells["I" + (CurrRow + 1)].Value = Lang.txtHKD + " | " + Lang.txtUnitM;
            FormatFreeStyle(_ws, "I", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor,
               320, HorizontalAlignmentStyle.Left);

            CurrRow++;
            _ws.Cells["D" + (CurrRow + 1)].Value = Lang.txtTotalAmt1;
            _ws.Cells["F" + (CurrRow + 1)].Value = Lang.txtIsExpired;
            _ws.Cells["H" + (CurrRow + 1)].Value = Lang.txtCRMMaxOverdueDay;
            FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor, 440, HorizontalAlignmentStyle.Center,
             false, "", true, 1, 2);
            FormatFreeStyle(_ws, "D", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor, 440, HorizontalAlignmentStyle.Center,
             false, "", true, 3, 4);
            FormatFreeStyle(_ws, "F", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor, 440, HorizontalAlignmentStyle.Center,
             false, "", true, 5, 6);
            FormatFreeStyle(_ws, "H", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor, 440, HorizontalAlignmentStyle.Center,
             false, "", true, 7, 8);


            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wRealOutstanding_M;
            _ws.Cells["D" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstMDInfo[0].wOutstanding_M ?? 0);
            _ws.Cells["F" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstMDInfo[0].wOutstanding_M_OD ?? 0);
            _ws.Cells["H" + (CurrRow + 1)].Value = LstMDInfo[0].wMaxDayPassed ?? 0;
            FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor, 440, HorizontalAlignmentStyle.Center,
             false, "", true, 1, 2);
            FormatFreeStyle(_ws, "D", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 440, HorizontalAlignmentStyle.Center,
             false, "", true, 3, 4, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700, MultipleBorders.Horizontal);
            FormatFreeStyle(_ws, "F", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 440, HorizontalAlignmentStyle.Center,
             false, "", true, 5, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700, MultipleBorders.Horizontal);
            FormatFreeStyle(_ws, "H", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 440, HorizontalAlignmentStyle.Center,
             false, "", true, 7, 8, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700, MultipleBorders.Horizontal);

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wRealOutstanding_F;
            _ws.Cells["D" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstMDInfo[0].wOutstanding_F ?? 0);
            _ws.Cells["F" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstMDInfo[0].wOutstanding_F_OD ?? 0);
            _ws.Cells["H" + (CurrRow + 1)].Value = LstMDInfo[0].wMaxDayPassed_F ?? 0;
            FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor, 440, HorizontalAlignmentStyle.Center,
             false, "", true, 1, 2);
            FormatFreeStyle(_ws, "D", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 440, HorizontalAlignmentStyle.Center,
             false, "", true, 3, 4, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700, MultipleBorders.Horizontal);
            FormatFreeStyle(_ws, "F", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 440, HorizontalAlignmentStyle.Center,
             false, "", true, 5, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700, MultipleBorders.Horizontal);
            FormatFreeStyle(_ws, "H", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 440, HorizontalAlignmentStyle.Center,
             false, "", true, 7, 8, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700, MultipleBorders.Horizontal);


            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wRealOutstanding_Y;
            _ws.Cells["D" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstMDInfo[0].wOutstanding_Y ?? 0);
            _ws.Cells["F" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstMDInfo[0].wOutstanding_Y_OD ?? 0);
            _ws.Cells["H" + (CurrRow + 1)].Value = LstMDInfo[0].wMaxDayPassed_Y ?? 0;
            FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor, 440, HorizontalAlignmentStyle.Center,
             false, "", true, 1, 2);
            FormatFreeStyle(_ws, "D", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 440, HorizontalAlignmentStyle.Center,
             false, "", true, 3, 4, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700, MultipleBorders.Horizontal);
            FormatFreeStyle(_ws, "F", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 440, HorizontalAlignmentStyle.Center,
             false, "", true, 5, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700, MultipleBorders.Horizontal);
            FormatFreeStyle(_ws, "H", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 440, HorizontalAlignmentStyle.Center,
             false, "", true, 7, 8, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700, MultipleBorders.Horizontal);

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wRealOutstanding_SUM + "(" + Lang.txtAcc + ")";
            _ws.Cells["D" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstMDInfo[0].wOutstanding_SUM ?? 0);
            _ws.Cells["F" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstMDInfo[0].wOutstanding_SUM_OD ?? 0);
            _ws.Cells["H" + (CurrRow + 1)].Value = LstMDInfo[0].wMaxDayPassed_AgentOnly ?? 0;
            FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor, 440, HorizontalAlignmentStyle.Center,
             false, "", true, 1, 2);
            FormatFreeStyle(_ws, "D", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 440, HorizontalAlignmentStyle.Center,
             false, "", true, 3, 4, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700, MultipleBorders.Horizontal);
            FormatFreeStyle(_ws, "F", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 440, HorizontalAlignmentStyle.Center,
             false, "", true, 5, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700, MultipleBorders.Horizontal);
            FormatFreeStyle(_ws, "H", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 440, HorizontalAlignmentStyle.Center,
             false, "", true, 7, 8, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700, MultipleBorders.Horizontal);

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wRealOutstanding_SUM + "(" + Lang.txtULAcc + ")";
            _ws.Cells["D" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstMDInfo[0].wULOutstanding_SUM ?? 0);
            _ws.Cells["F" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstMDInfo[0].wULOutstanding_SUM_OD ?? 0);
            _ws.Cells["H" + (CurrRow + 1)].Value = LstMDInfo[0].wMaxDayPassed_DownOnly ?? 0;
            FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor, 440, HorizontalAlignmentStyle.Center,
             false, "", true, 1, 2);
            FormatFreeStyle(_ws, "D", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 440, HorizontalAlignmentStyle.Center,
             false, "", true, 3, 4, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700, MultipleBorders.Horizontal);
            FormatFreeStyle(_ws, "F", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 440, HorizontalAlignmentStyle.Center,
             false, "", true, 5, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700, MultipleBorders.Horizontal);
            FormatFreeStyle(_ws, "H", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 440, HorizontalAlignmentStyle.Center,
             false, "", true, 7, 8, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700, MultipleBorders.Horizontal);

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wRealOutstanding_SUM + "(" + Lang.txtGLAcc + ")";
            _ws.Cells["D" + (CurrRow + 1)].Value = FormatAgentInfoAmount((LstMDInfo[0].wOutstanding_SUM + LstMDInfo[0].wULOutstanding_SUM) ?? 0);
            _ws.Cells["F" + (CurrRow + 1)].Value = FormatAgentInfoAmount((LstMDInfo[0].wOutstanding_SUM_OD + LstMDInfo[0].wULOutstanding_SUM_OD) ?? 0);
            _ws.Cells["H" + (CurrRow + 1)].Value = LstMDInfo[0].wMaxDayPassed_All ?? 0;
            FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor, 440, HorizontalAlignmentStyle.Center,
             false, "", true, 1, 2);
            FormatFreeStyle(_ws, "D", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 440, HorizontalAlignmentStyle.Center,
             false, "", true, 3, 4, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700, MultipleBorders.Horizontal);
            FormatFreeStyle(_ws, "F", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 440, HorizontalAlignmentStyle.Center,
             false, "", true, 5, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700, MultipleBorders.Horizontal);
            FormatFreeStyle(_ws, "H", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 440, HorizontalAlignmentStyle.Center,
             false, "", true, 7, 8, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700, MultipleBorders.Horizontal);
            #endregion
            //還款方案
            #region
            CurrRow += 3;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.global_txtPaymentMethod;
            FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor,
              440, HorizontalAlignmentStyle.Left, false, "", true, 1, 8);

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtDateOption;
            _ws.Cells["C" + (CurrRow + 1)].Value = Lang.global_txtPaymentMethod;
            FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor, 440, HorizontalAlignmentStyle.Left);
            FormatFreeStyle(_ws, "C", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor, 440, HorizontalAlignmentStyle.Left, false, "", true, 2, 8);

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = (LstMDInfo[0].wBackDate ?? DateTime.Now).ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY);
            FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, _ValueTextColor, 440, HorizontalAlignmentStyle.Left);
            _ws.Cells["C" + (CurrRow + 1)].Value = LstMDInfo[0].wSolution;
            FormatFreeStyle(_ws, "C", CurrRow, Color.White, Color.White, _ValueTextColor,
                 440, HorizontalAlignmentStyle.Left, false, "", true, 2, 7);
            #endregion

            //CurrRow++;
            //_ws.HorizontalPageBreaks.Add(CurrRow);

            //批額年資
            #region
            CurrRow += 3;
            int _year = 0;
            int _months = 0;
            if (LstMDCreditHistory.Count > 0) {
                _year = (LstMDCreditHistory.FirstOrDefault().wPeriod_Mth ?? 0) / 12;

                if (_year > 0)
                    _months = (LstMDCreditHistory.FirstOrDefault().wPeriod_Mth ?? 0) - (_year * 12);
            }
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtIOUYears;
            _ws.Cells["I" + (CurrRow + 1)].Value = _year + " " + Lang.year + " " + _months + " " + Lang.month;
            FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor,
               440, HorizontalAlignmentStyle.Left, false, "", true, 1, 7);
            FormatFreeStyle(_ws, "I", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor,
              440, HorizontalAlignmentStyle.Right);

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtAddAmt;
            _ws.Cells["D" + (CurrRow + 1)].Value = Lang.txtDecreaseAmt;
            _ws.Cells["F" + (CurrRow + 1)].Value = Lang.txtTempIOU;
            _ws.Cells["H" + (CurrRow + 1)].Value = Lang.CreditTypeStopM;
            FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, _TitleTextColor, 440, HorizontalAlignmentStyle.Right);
            FormatFreeStyle(_ws, "D", CurrRow, Color.White, Color.White, _TitleTextColor, 440, HorizontalAlignmentStyle.Right);
            FormatFreeStyle(_ws, "F", CurrRow, Color.White, Color.White, _TitleTextColor, 440, HorizontalAlignmentStyle.Right);
            FormatFreeStyle(_ws, "H", CurrRow, Color.White, Color.White, _TitleTextColor, 440, HorizontalAlignmentStyle.Right);

            _ws.Cells["C" + (CurrRow + 1)].Value = (LstMDCreditHistory.Select(s => s.wCreditIncreaseCnt).FirstOrDefault() ?? 0) + "(" + Lang.txtTimes + ")";
            _ws.Cells["E" + (CurrRow + 1)].Value = (LstMDCreditHistory.Select(s => s.wCreditDecreaseCnt).FirstOrDefault() ?? 0) + "(" + Lang.txtTimes + ")";
            _ws.Cells["G" + (CurrRow + 1)].Value = (LstMDCreditHistory.Select(s => s.wCreditPresetCnt).FirstOrDefault() ?? 0) + "(" + Lang.txtTimes + ")";
            _ws.Cells["I" + (CurrRow + 1)].Value = (LstMDCreditHistory.Select(s => s.wStopMCnt).FirstOrDefault() ?? 0) + "(" + Lang.txtTimes + ")";
            FormatFreeStyle(_ws, "C", CurrRow, Color.White, Color.White, _ValueTextColor, 440, HorizontalAlignmentStyle.Right);
            FormatFreeStyle(_ws, "E", CurrRow, Color.White, Color.White, _ValueTextColor, 440, HorizontalAlignmentStyle.Right);
            FormatFreeStyle(_ws, "G", CurrRow, Color.White, Color.White, _ValueTextColor, 440, HorizontalAlignmentStyle.Right);
            FormatFreeStyle(_ws, "I", CurrRow, Color.White, Color.White, _ValueTextColor, 440, HorizontalAlignmentStyle.Right);
            #endregion
            //批額歷史
            #region
            CurrRow += 3;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtIOUHistory + Lang.txtMDRecord;
            FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 440, HorizontalAlignmentStyle.Left, false, "", true, 1, 8);

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtStartdate;
            _ws.Cells["C" + (CurrRow + 1)].Value = Lang.txtEnddate;
            _ws.Cells["D" + (CurrRow + 1)].Value = Lang.wCurrCode;
            _ws.Cells["E" + (CurrRow + 1)].Value = Lang.wTelbCreditType + "/" + Lang.wAmount;
            FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor, 440, HorizontalAlignmentStyle.Center, true, "D");
            FormatFreeStyle(_ws, "E", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor, 440, HorizontalAlignmentStyle.Left, false, "", true, 4, 8);


            foreach (var item in LstMDCreditHistory) {
                CurrRow++;
                string _remark = "";
                //Color _backColor = CurrRow % 2 == 0 ? Color.White : Color.FromArgb(242, 242, 242);
                //Color _DateColor = item.wIsFirst == "N" ? Color.FromArgb(89, 89, 89) : Color.FromArgb(0, 112, 192);

                // if (item.wURemark == "CIOU") _backColor = Color.FromArgb(255, 255, 204);

                //批額
                if ((item.wCreditAmtHKD ?? 0) > 0)
                    _remark = Lang.RollSourceType_CREDIT + " " + ((item.wCreditAmtHKD ?? 0) / 10000).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);

                //U可簽額
                if ((item.wCreditCapitalAmtHKD ?? 0) > 0) {
                    if (_remark != "") _remark = _remark + " | ";
                    _remark = _remark +
                        item.wURemark == "CIOU" ? Lang.txtMDCIOU + " " + ((item.wCreditCapitalAmtHKD ?? 0) / 10000).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT)
                                                : _remark + Lang.RollSourceType_CREDIT + " " + ((item.wCreditCapitalAmtHKD ?? 0) / 10000).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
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
                                : _remark + Lang.txtTmpAmt + " " + ((item.wCreditAmtHKD ?? 0) / 10000).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                }

                if (item.wIsFirst == "Y") _remark = _remark + " | " + Lang.txtFirst;


                _ws.Cells["B" + (CurrRow + 1)].Value = item.wCreditStartDate.ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY);
                _ws.Cells["C" + (CurrRow + 1)].Value = item.wCreditEndDate == null ? "" : item.wCreditEndDate.Value.ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY);
                _ws.Cells["D" + (CurrRow + 1)].Value = item.wCurrCName;
                _ws.Cells["E" + (CurrRow + 1)].Value = _remark;

                FormatFreeStyle(_ws, "B", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 440, HorizontalAlignmentStyle.Center,
                true, "D", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "E", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 440, HorizontalAlignmentStyle.Left,
                false, "", true, 4, 8, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700, MultipleBorders.Horizontal);


            }
            #endregion

        }

        private void GenSection4(string pPrintDate, DateTime pMonth1, DateTime pMonth2, DateTime pMonth3, ExcelWorksheet _ws, List<GetMDAssetByCurrCodeResult> LstMDAsset,
            SUNCRM_GetAgentFundFlowSummaryResult LstAgentFundFlow1, SUNCRM_GetAgentFundFlowSummaryResult LstAgentFundFlow2, SUNCRM_GetAgentFundFlowSummaryResult LstAgentFundFlow3, SUNCRM_GetAgentFundFlowSummaryResult LstAgentFundFlowTotal) {
            int CurrRow = 0;
            Color _TitleBackColor = Color.FromArgb(175, 160, 119);
            Color _SubTitleColor = Color.FromArgb(221, 212, 188);
            Color _GridHeaderColor = Color.FromArgb(244, 237, 216);
            Color _GridHdrTextColor = Color.FromArgb(73, 68, 61);
            Color _SPTextColor = Color.FromArgb(177, 163, 122);
            Color _ValueTextColor = Color.FromArgb(168, 168, 168);

            SetDefaultWidth(_ws);

            //資產分佈
            #region
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtAssetsRecord + " • " + Lang.txtCashFlow;
            _ws.Cells["J" + (CurrRow + 1)].Value = pUpdBy + Environment.NewLine + pPrintDate;
            FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, Color.White,
               600, HorizontalAlignmentStyle.Center, false, "", true, 1, 8);
            FormatFreeStyle(_ws, "J", CurrRow, _TitleBackColor, _TitleBackColor, Color.White,
               280, HorizontalAlignmentStyle.Right);

            _ws.NamedRanges.SetPrintTitles(_ws.Rows[0], 1);

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtDistributionOfAssets;
            FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor,
               600, HorizontalAlignmentStyle.Left, false, "", true, 1, 8);

            _ws.Cells["J" + (CurrRow + 1)].Value = Lang.txtHKD + " | " + Lang.txtUnitM;
            FormatFreeStyle(_ws, "J", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor,
               280, HorizontalAlignmentStyle.Left);

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = pYear.ToString() + Lang.txtYear;
            FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _GridHeaderColor, _SPTextColor,
               420, HorizontalAlignmentStyle.Left);

            _ws.Cells["C" + (CurrRow + 1)].Value = Lang.txtTotalChipCard;
            _ws.Cells["D" + (CurrRow + 1)].Value = Lang.txtGlobalCaptial;
            FormatFreeStyle(_ws, "C", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor,
               420, HorizontalAlignmentStyle.Center, true, "D");

            _ws.Cells["E" + (CurrRow + 1)].Value = Lang.txtCRMTotalCredit + Environment.NewLine + "(" + Lang.txtNotIncludeTmpCredit + ")";
            FormatFreeStyle(_ws, "E", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor, 420, HorizontalAlignmentStyle.Center,
                false, "", false, 0, 0, true);

            _ws.Cells["F" + (CurrRow + 1)].Value = Lang.CreditTypeMonRate;
            _ws.Cells["G" + (CurrRow + 1)].Value = Lang.global_txtIOUFreeze;
            _ws.Cells["H" + (CurrRow + 1)].Value = Lang.txtTotalInterest;
            FormatFreeStyle(_ws, "F", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor,
               420, HorizontalAlignmentStyle.Center, true, "J");

            CurrRow++;
            //_ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtTotalRateHKD;
            int _MDAssetrow = 0;
            foreach (var item in LstMDAsset) {
                //Color _backcolor = _MDAssetrow % 2 == 0 ? Color.FromArgb(242, 242, 242) : Color.White;

                _ws.Cells["B" + (CurrRow + 1)].Value = item.wCurrCode == "" ? Lang.txtTotalRateHKD : item.wCurrCName;
                _ws.Cells["C" + (CurrRow + 1)].Value = item.wIOUPenalty == 0 ? "-" : ((item.wIOUPenalty ?? 0) / 10000).ToString(ConstantString.STR_AMT_FORMAT_THREE);
                _ws.Cells["D" + (CurrRow + 1)].Value = item.wBAmount == 0 ? "-" : ((item.wBAmount ?? 0) / 10000).ToString(ConstantString.STR_AMT_FORMAT_THREE);
                _ws.Cells["E" + (CurrRow + 1)].Value = item.wCapitalAmt == 0 ? "-" : ((item.wCapitalAmt ?? 0) / 10000).ToString(ConstantString.STR_AMT_FORMAT_THREE);
                _ws.Cells["F" + (CurrRow + 1)].Value = item.wMthInterestAmt == 0 ? "-" : ((item.wMthInterestAmt ?? 0) / 10000).ToString(ConstantString.STR_AMT_FORMAT_THREE);
                _ws.Cells["G" + (CurrRow + 1)].Value = item.wHoldChipAmt == 0 ? "-" : ((item.wHoldChipAmt ?? 0) / 10000).ToString(ConstantString.STR_AMT_FORMAT_THREE);
                _ws.Cells["H" + (CurrRow + 1)].Value = item.wCreditAmt == 0 ? "-" : ((item.wCreditAmt ?? 0) / 10000).ToString(ConstantString.STR_AMT_FORMAT_THREE);

                FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _ValueTextColor, _GridHdrTextColor,
                420, HorizontalAlignmentStyle.Center);
                FormatFreeStyle(_ws, "B", CurrRow, Color.White, _ValueTextColor, _ValueTextColor,
                420, HorizontalAlignmentStyle.Center, true, "J", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700, MultipleBorders.Horizontal);

                CurrRow++;
                _MDAssetrow++;
            }




            #endregion

            //資金流
            #region

            CurrRow += 3;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtCashFlow;
            FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor,
               600, HorizontalAlignmentStyle.Left, false, "", true, 1, 8);

            _ws.Cells["J" + (CurrRow + 1)].Value = Lang.txtHKD + " | " + Lang.txtUnitM;
            FormatFreeStyle(_ws, "J", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor,
               280, HorizontalAlignmentStyle.Right);


            CurrRow++;

            FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _GridHeaderColor, _SPTextColor,
               440, HorizontalAlignmentStyle.Left);

            _ws.Cells["C" + (CurrRow + 1)].Value = String.Format("{0}-{1}", pMonth1.Year, pMonth1.Month);
            _ws.Cells["E" + (CurrRow + 1)].Value = String.Format("{0}-{1}", pMonth2.Year, pMonth2.Month);
            _ws.Cells["G" + (CurrRow + 1)].Value = String.Format("{0}-{1}", pMonth3.Year, pMonth3.Month);
            _ws.Cells["I" + (CurrRow + 1)].Value = Lang.txtHistoryCount;
            FormatFreeStyle(_ws, "C", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor,
               440, HorizontalAlignmentStyle.Center, false, "", true, 2, 3);
            FormatFreeStyle(_ws, "E", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor,
               440, HorizontalAlignmentStyle.Center, false, "", true, 4, 5);
            FormatFreeStyle(_ws, "G", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor,
               440, HorizontalAlignmentStyle.Center, false, "", true, 6, 7);
            FormatFreeStyle(_ws, "I", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor,
               440, HorizontalAlignmentStyle.Center, false, "", true, 8, 9);


            CurrRow++;
            int _firstRow = CurrRow;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtChipCnt;
            _ws.Cells["C" + (CurrRow + 1)].Value = LstAgentFundFlow1.wChipCnt;
            _ws.Cells["E" + (CurrRow + 1)].Value = LstAgentFundFlow2.wChipCnt;
            _ws.Cells["G" + (CurrRow + 1)].Value = LstAgentFundFlow3.wChipCnt;
            _ws.Cells["I" + (CurrRow + 1)].Value = LstAgentFundFlowTotal.wChipCnt;

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtCSAmt;
            _ws.Cells["C" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstAgentFundFlow1.wCSAmt ?? 0);
            _ws.Cells["E" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstAgentFundFlow2.wCSAmt ?? 0);
            _ws.Cells["G" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstAgentFundFlow3.wCSAmt ?? 0);
            _ws.Cells["I" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstAgentFundFlowTotal.wCSAmt ?? 0);

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wCRAmt;
            _ws.Cells["C" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstAgentFundFlow1.wCRAmt ?? 0);
            _ws.Cells["E" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstAgentFundFlow2.wCRAmt ?? 0);
            _ws.Cells["G" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstAgentFundFlow3.wCRAmt ?? 0);
            _ws.Cells["I" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstAgentFundFlowTotal.wCRAmt ?? 0);


            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wTtlChip;
            _ws.Cells["C" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstAgentFundFlow1.wTtlChip ?? 0);
            _ws.Cells["E" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstAgentFundFlow2.wTtlChip ?? 0);
            _ws.Cells["G" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstAgentFundFlow3.wTtlChip ?? 0);
            _ws.Cells["I" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstAgentFundFlowTotal.wTtlChip ?? 0);

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wWINCSAmt;
            _ws.Cells["C" + (CurrRow + 1)].Value = LstAgentFundFlow1.wWINCSAmt;
            _ws.Cells["E" + (CurrRow + 1)].Value = LstAgentFundFlow2.wWINCSAmt;
            _ws.Cells["G" + (CurrRow + 1)].Value = LstAgentFundFlow3.wWINCSAmt;
            _ws.Cells["I" + (CurrRow + 1)].Value = LstAgentFundFlowTotal.wWINCSAmt;

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wIOUCnt;
            _ws.Cells["C" + (CurrRow + 1)].Value = LstAgentFundFlow1.wIOUCnt;
            _ws.Cells["E" + (CurrRow + 1)].Value = LstAgentFundFlow2.wIOUCnt;
            _ws.Cells["G" + (CurrRow + 1)].Value = LstAgentFundFlow3.wIOUCnt;
            _ws.Cells["I" + (CurrRow + 1)].Value = LstAgentFundFlowTotal.wIOUCnt;

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wIOUAmtM;
            _ws.Cells["C" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstAgentFundFlow1.wIOUAmt ?? 0);
            _ws.Cells["E" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstAgentFundFlow2.wIOUAmt ?? 0);
            _ws.Cells["G" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstAgentFundFlow3.wIOUAmt ?? 0);
            _ws.Cells["I" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstAgentFundFlowTotal.wIOUAmt ?? 0);

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wRTNCnt;
            _ws.Cells["C" + (CurrRow + 1)].Value = LstAgentFundFlow1.wRTNCnt;
            _ws.Cells["E" + (CurrRow + 1)].Value = LstAgentFundFlow2.wRTNCnt;
            _ws.Cells["G" + (CurrRow + 1)].Value = LstAgentFundFlow3.wRTNCnt;
            _ws.Cells["I" + (CurrRow + 1)].Value = LstAgentFundFlowTotal.wRTNCnt;

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wWINAmt;
            _ws.Cells["C" + (CurrRow + 1)].Value = Convert.ToInt32(LstAgentFundFlow1.wWINCnt) + Lang.txtNumberOfTimesShort
                + " (" + GetPercent(LstAgentFundFlow1.wWINCnt, LstAgentFundFlow1.wRTNCnt) + ")";
            _ws.Cells["E" + (CurrRow + 1)].Value = Convert.ToInt32(LstAgentFundFlow2.wWINCnt) + Lang.txtNumberOfTimesShort
                + " (" + GetPercent(LstAgentFundFlow2.wWINCnt, LstAgentFundFlow2.wRTNCnt) + ")";
            _ws.Cells["G" + (CurrRow + 1)].Value = Convert.ToInt32(LstAgentFundFlow3.wWINCnt) + Lang.txtNumberOfTimesShort
                + " (" + GetPercent(LstAgentFundFlow3.wWINCnt, LstAgentFundFlow3.wRTNCnt) + ")";
            _ws.Cells["I" + (CurrRow + 1)].Value = Convert.ToInt32(LstAgentFundFlowTotal.wWINCnt) + Lang.txtNumberOfTimesShort
                + " (" + GetPercent(LstAgentFundFlowTotal.wWINCnt, LstAgentFundFlowTotal.wRTNCnt) + ")";

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wSTORECAmt;
            _ws.Cells["C" + (CurrRow + 1)].Value = Convert.ToInt32(LstAgentFundFlow1.wSTORECCnt) + Lang.txtNumberOfTimesShort
                 + " (" + GetPercent(LstAgentFundFlow1.wSTORECCnt, LstAgentFundFlow1.wRTNCnt) + ")";
            _ws.Cells["E" + (CurrRow + 1)].Value = Convert.ToInt32(LstAgentFundFlow2.wSTORECCnt) + Lang.txtNumberOfTimesShort
                + " (" + GetPercent(LstAgentFundFlow2.wSTORECCnt, LstAgentFundFlow2.wRTNCnt) + ")";
            _ws.Cells["G" + (CurrRow + 1)].Value = Convert.ToInt32(LstAgentFundFlow3.wSTORECCnt) + Lang.txtNumberOfTimesShort
                + " (" + GetPercent(LstAgentFundFlow3.wSTORECCnt, LstAgentFundFlow3.wRTNCnt) + ")";
            _ws.Cells["I" + (CurrRow + 1)].Value = Convert.ToInt32(LstAgentFundFlowTotal.wSTORECCnt) + Lang.txtNumberOfTimesShort
                + " (" + GetPercent(LstAgentFundFlowTotal.wSTORECCnt, LstAgentFundFlowTotal.wRTNCnt) + ")";

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wRTNAmt;
            _ws.Cells["C" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstAgentFundFlow1.wRTNAmt ?? 0);
            _ws.Cells["E" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstAgentFundFlow2.wRTNAmt ?? 0);
            _ws.Cells["G" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstAgentFundFlow3.wRTNAmt ?? 0);
            _ws.Cells["I" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstAgentFundFlowTotal.wRTNAmt ?? 0);

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wWINAmt;
            _ws.Cells["C" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstAgentFundFlow1.wWINAmt ?? 0)
                + " (" + GetPercent(LstAgentFundFlow1.wWINAmt, LstAgentFundFlow1.wRTNAmt) + ")";
            _ws.Cells["E" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstAgentFundFlow2.wWINAmt ?? 0)
                + " (" + GetPercent(LstAgentFundFlow2.wWINAmt, LstAgentFundFlow2.wRTNAmt) + ")";
            _ws.Cells["G" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstAgentFundFlow3.wWINAmt ?? 0)
                + " (" + GetPercent(LstAgentFundFlow3.wWINAmt, LstAgentFundFlow3.wRTNAmt) + ")";
            _ws.Cells["I" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstAgentFundFlowTotal.wWINAmt ?? 0)
                + " (" + GetPercent(LstAgentFundFlowTotal.wWINAmt, LstAgentFundFlowTotal.wRTNAmt) + ")";

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wSTORECAmt;
            _ws.Cells["C" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstAgentFundFlow1.wSTORECAmt ?? 0)
                 + " (" + GetPercent(LstAgentFundFlow1.wSTORECAmt, LstAgentFundFlow1.wRTNAmt) + ")";
            _ws.Cells["E" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstAgentFundFlow2.wSTORECAmt ?? 0)
                + " (" + GetPercent(LstAgentFundFlow2.wSTORECAmt, LstAgentFundFlow2.wRTNAmt) + ")";
            _ws.Cells["G" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstAgentFundFlow3.wSTORECAmt ?? 0)
                + " (" + GetPercent(LstAgentFundFlow3.wSTORECAmt, LstAgentFundFlow3.wRTNAmt) + ")";
            _ws.Cells["I" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstAgentFundFlowTotal.wSTORECAmt ?? 0)
                + " (" + GetPercent(LstAgentFundFlowTotal.wSTORECAmt, LstAgentFundFlowTotal.wRTNAmt) + ")";

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wOverdueAmt;
            _ws.Cells["C" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstAgentFundFlow1.wOverdueAmt ?? 0)
                + " (" + GetPercent(LstAgentFundFlow1.wOverdueAmt, ((LstAgentFundFlow1.wOverdueAmt ?? 0) + (LstAgentFundFlow2.wNonOverdueAmt ?? 0))) + ")";
            _ws.Cells["E" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstAgentFundFlow2.wOverdueAmt ?? 0)
                + " (" + GetPercent(LstAgentFundFlow2.wOverdueAmt, ((LstAgentFundFlow2.wOverdueAmt ?? 0) + (LstAgentFundFlow2.wNonOverdueAmt ?? 0))) + ")";
            _ws.Cells["G" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstAgentFundFlow3.wOverdueAmt ?? 0)
                + " (" + GetPercent(LstAgentFundFlow3.wOverdueAmt, ((LstAgentFundFlow3.wOverdueAmt ?? 0) + (LstAgentFundFlow2.wNonOverdueAmt ?? 0))) + ")";
            _ws.Cells["E" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstAgentFundFlowTotal.wOverdueAmt ?? 0)
                + " (" + GetPercent(LstAgentFundFlowTotal.wOverdueAmt, ((LstAgentFundFlowTotal.wOverdueAmt ?? 0) + (LstAgentFundFlow2.wNonOverdueAmt ?? 0))) + ")";

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wNonOverdueAmt;
            _ws.Cells["C" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstAgentFundFlow1.wNonOverdueAmt ?? 0)
                + " (" + GetPercent(LstAgentFundFlow1.wNonOverdueAmt, ((LstAgentFundFlow1.wOverdueAmt ?? 0) + (LstAgentFundFlow2.wNonOverdueAmt ?? 0))) + ")";
            _ws.Cells["E" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstAgentFundFlow2.wNonOverdueAmt ?? 0)
                + " (" + GetPercent(LstAgentFundFlow2.wNonOverdueAmt, ((LstAgentFundFlow2.wOverdueAmt ?? 0) + (LstAgentFundFlow2.wNonOverdueAmt ?? 0))) + ")";
            _ws.Cells["G" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstAgentFundFlow3.wNonOverdueAmt ?? 0)
                + " (" + GetPercent(LstAgentFundFlow3.wNonOverdueAmt, ((LstAgentFundFlow3.wOverdueAmt ?? 0) + (LstAgentFundFlow2.wNonOverdueAmt ?? 0))) + ")";
            _ws.Cells["I" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstAgentFundFlowTotal.wNonOverdueAmt ?? 0)
                + " (" + GetPercent(LstAgentFundFlowTotal.wNonOverdueAmt, ((LstAgentFundFlowTotal.wOverdueAmt ?? 0) + (LstAgentFundFlow2.wNonOverdueAmt ?? 0))) + ")";

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wCreditTranCnt;
            _ws.Cells["C" + (CurrRow + 1)].Value = Convert.ToInt32(LstAgentFundFlow1.wCreditTranCnt) + Lang.txtNumberOfTimesShort;
            _ws.Cells["E" + (CurrRow + 1)].Value = Convert.ToInt32(LstAgentFundFlow2.wCreditTranCnt) + Lang.txtNumberOfTimesShort;
            _ws.Cells["G" + (CurrRow + 1)].Value = Convert.ToInt32(LstAgentFundFlow3.wCreditTranCnt) + Lang.txtNumberOfTimesShort;
            _ws.Cells["I" + (CurrRow + 1)].Value = Convert.ToInt32(LstAgentFundFlowTotal.wCreditTranCnt) + Lang.txtNumberOfTimesShort;

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wTtlCreditAmtDiff;
            _ws.Cells["C" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstAgentFundFlow1.wTtlCreditAmtDiff ?? 0);
            _ws.Cells["E" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstAgentFundFlow2.wTtlCreditAmtDiff ?? 0);
            _ws.Cells["G" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstAgentFundFlow3.wTtlCreditAmtDiff ?? 0);
            _ws.Cells["I" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstAgentFundFlowTotal.wTtlCreditAmtDiff ?? 0);

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wCurTtlCreditAmt;
            _ws.Cells["C" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstAgentFundFlow1.wCurTtlCreditAmt ?? 0);
            _ws.Cells["E" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstAgentFundFlow2.wCurTtlCreditAmt ?? 0);
            _ws.Cells["G" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstAgentFundFlow3.wCurTtlCreditAmt ?? 0);
            _ws.Cells["I" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstAgentFundFlowTotal.wCurTtlCreditAmt ?? 0);

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wCreditTranPresetTtlAmt;
            _ws.Cells["C" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstAgentFundFlow1.wCreditTranPresetTtlAmt ?? 0);
            _ws.Cells["E" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstAgentFundFlow2.wCreditTranPresetTtlAmt ?? 0);
            _ws.Cells["G" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstAgentFundFlow3.wCreditTranPresetTtlAmt ?? 0);
            _ws.Cells["I" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstAgentFundFlowTotal.wCreditTranPresetTtlAmt ?? 0);

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wCreditTranPresetAmt;
            _ws.Cells["C" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstAgentFundFlow1.wCreditTranPresetAmt ?? 0);
            _ws.Cells["E" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstAgentFundFlow2.wCreditTranPresetAmt ?? 0);
            _ws.Cells["G" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstAgentFundFlow3.wCreditTranPresetAmt ?? 0);
            _ws.Cells["I" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstAgentFundFlowTotal.wCreditTranPresetAmt ?? 0);


            for (int i = _firstRow; i <= CurrRow; i++) {
                if (_ws.Cells["B" + (CurrRow + 1)].Value == Lang.wSTORECAmt || _ws.Cells["B" + (CurrRow + 1)].Value == Lang.wWINAmt) {
                    FormatFreeStyle(_ws, "B", i, _GridHeaderColor, _GridHdrTextColor, _SPTextColor,
                   440, HorizontalAlignmentStyle.Left, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                   UnderlineStyle.None, 700, MultipleBorders.Horizontal);

                } else {
                    FormatFreeStyle(_ws, "B", i, _GridHeaderColor, _GridHdrTextColor, _GridHdrTextColor,
                   440, HorizontalAlignmentStyle.Left, false, "", false, 0, 0, true, VerticalAlignmentStyle.Center,
                   UnderlineStyle.None, 700, MultipleBorders.Horizontal);
                }

                FormatFreeStyle(_ws, "C", i, Color.White, _GridHdrTextColor, _ValueTextColor,
               400, HorizontalAlignmentStyle.Center, false, "", true, 2, 3, false, VerticalAlignmentStyle.Center,
               UnderlineStyle.None, 700, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "E", i, Color.White, _GridHdrTextColor, _ValueTextColor,
               400, HorizontalAlignmentStyle.Center, false, "", true, 4, 5, false, VerticalAlignmentStyle.Center,
               UnderlineStyle.None, 700, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "G", i, Color.White, _GridHdrTextColor, _ValueTextColor,
               400, HorizontalAlignmentStyle.Center, false, "", true, 6, 7, false, VerticalAlignmentStyle.Center,
               UnderlineStyle.None, 700, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "I", i, Color.White, _GridHdrTextColor, _ValueTextColor,
               400, HorizontalAlignmentStyle.Center, false, "", true, 8, 9, false, VerticalAlignmentStyle.Center,
               UnderlineStyle.None, 700, MultipleBorders.Horizontal);


            }
            #endregion



        }


        private void GenSection5(string pPrintDate, string pYear, string pYear2, string pShowSubLevel, string pRegion, ExcelWorksheet _ws, List<GetRptMDWinLossMthDtl_ByYearResult> LstMDDtl, List<GetRptMDWinLossMthDtl_ByYearResult> LstMDDtl2) {
            int CurrRow = 0;
            string _SubTitle = "";
            Color _TitleBackColor = Color.FromArgb(52, 123, 204);
            Color _SubTitleColor = Color.FromArgb(193, 213, 235);
            Color _GridHeaderColor = Color.FromArgb(225, 239, 255);
            Color _GridHdrTextColor = Color.FromArgb(75, 70, 63);
            Color _ValueTextColor = Color.FromArgb(168, 168, 168);

            SetDefaultWidth(_ws);

            _ws.Cells["B1"].Value = Lang.global_txtAgentInfo;
            _ws.Cells["H1"].Value = pUpdBy + Environment.NewLine + pPrintDate;

            FormatFreeStyle(_ws, "B", 0, _TitleBackColor, _TitleBackColor, Color.White, 600, HorizontalAlignmentStyle.Center,
              false, "", true, 1, 6);
            FormatFreeStyle(_ws, "H", 0, _TitleBackColor, _TitleBackColor, Color.White, 280, HorizontalAlignmentStyle.Right);

            _ws.NamedRanges.SetPrintTitles(_ws.Rows[0], 1);

            //資訊
            #region
            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtInformation;
            _ws.Cells["C" + (CurrRow + 1)].Value = "A + B + " + Lang.global_txtShortenOperation + " + " + Lang.txtCRMForeign + pShowSubLevel + pRegion;
            _ws.Cells["H" + (CurrRow + 1)].Value = Lang.txtHKD + " | " + Lang.txtUnitM; ;
            FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 400, HorizontalAlignmentStyle.Center);
            FormatFreeStyle(_ws, "C", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 280, HorizontalAlignmentStyle.Left, false, "", true, 2, 6);
            FormatFreeStyle(_ws, "H", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 280, HorizontalAlignmentStyle.Center);

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = pYear;
            _ws.Cells["C" + (CurrRow + 1)].Value = Lang.txtPlaceCnt;
            _ws.Cells["D" + (CurrRow + 1)].Value = Lang.txtMaxCustCapital;
            _ws.Cells["E" + (CurrRow + 1)].Value = Lang.txtOverDue;
            _ws.Cells["F" + (CurrRow + 1)].Value = Lang.txtWinCReturnM;
            _ws.Cells["G" + (CurrRow + 1)].Value = Lang.txtCashChipCardReturnM;

            FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleBackColor,
              400, HorizontalAlignmentStyle.Center);
            FormatFreeStyle(_ws, "C", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor,
              400, HorizontalAlignmentStyle.Center, true, "H");

            CurrRow++;
            for (int i = 0; i < 12; i++) {
                CurrRow++;
                string MthValue = String.Format("{0}{1}", i + 1, Lang.global_txtMonth);
                string YearMth_Text = String.Format("{0}{1}", pYear, getMthText(i + 1));
                setDtlValueToCell(_ws, CurrRow, "I", MthValue, getDtlAmountValue(LstMDDtl, "I", YearMth_Text));


                FormatFreeStyle(_ws, "B", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _GridHdrTextColor,
                  400, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                   UnderlineStyle.None, 700, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "C", CurrRow - 1, Color.White, _ValueTextColor, _ValueTextColor,
                  400, HorizontalAlignmentStyle.Center, true, "H", false, 0, 0, false, VerticalAlignmentStyle.Center,
                   UnderlineStyle.None, 700, MultipleBorders.Horizontal);

            }

            CurrRow++;
            setDtlValueToCell(_ws, CurrRow, "I", Lang.global_AnnualResults, GetTotalAmount(LstMDDtl, pYear.ToString(), "I"));
            FormatFreeStyle(_ws, "B", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _GridHdrTextColor,
                400, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                 UnderlineStyle.None, 700, MultipleBorders.Horizontal);
            FormatFreeStyle(_ws, "C", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _ValueTextColor,
              400, HorizontalAlignmentStyle.Center, true, "H", false, 0, 0, false, VerticalAlignmentStyle.Center,
               UnderlineStyle.None, 700, MultipleBorders.Horizontal);

            //year2
            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = pYear2;
            _ws.Cells["C" + (CurrRow + 1)].Value = Lang.txtPlaceCnt;
            _ws.Cells["D" + (CurrRow + 1)].Value = Lang.txtMaxCustCapital;
            _ws.Cells["E" + (CurrRow + 1)].Value = Lang.txtOverDue;
            _ws.Cells["F" + (CurrRow + 1)].Value = Lang.txtWinCReturnM;
            _ws.Cells["G" + (CurrRow + 1)].Value = Lang.txtCashChipCardReturnM;

            FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleBackColor,
              400, HorizontalAlignmentStyle.Center);
            FormatFreeStyle(_ws, "C", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor,
              400, HorizontalAlignmentStyle.Center, true, "H");
            CurrRow++;
            for (int i = 0; i < 12; i++) {
                CurrRow++;
                string MthValue = String.Format("{0}{1}", i + 1, Lang.global_txtMonth);
                string YearMth_Text = String.Format("{0}{1}", pYear2, getMthText(i + 1));
                setDtlValueToCell(_ws, CurrRow, "I", MthValue, getDtlAmountValue(LstMDDtl2, "I", YearMth_Text));


                FormatFreeStyle(_ws, "B", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _GridHdrTextColor,
                  400, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                   UnderlineStyle.None, 700, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "C", CurrRow - 1, Color.White, _ValueTextColor, _ValueTextColor,
                  400, HorizontalAlignmentStyle.Center, true, "H", false, 0, 0, false, VerticalAlignmentStyle.Center,
                   UnderlineStyle.None, 700, MultipleBorders.Horizontal);

            }

            CurrRow++;
            setDtlValueToCell(_ws, CurrRow, "I", Lang.global_AnnualResults, GetTotalAmount(LstMDDtl2, pYear2, "I"));
            FormatFreeStyle(_ws, "B", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _GridHdrTextColor,
                400, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                 UnderlineStyle.None, 700, MultipleBorders.Horizontal);
            FormatFreeStyle(_ws, "C", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _ValueTextColor,
              400, HorizontalAlignmentStyle.Center, true, "H", false, 0, 0, false, VerticalAlignmentStyle.Center,
               UnderlineStyle.None, 700, MultipleBorders.Horizontal);
            #endregion


            //A
            #region
            CurrRow++;
            _ws.HorizontalPageBreaks.Add(CurrRow);

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtANumber;
            _ws.Cells["C" + (CurrRow + 1)].Value = pShowSubLevel + pRegion;
            _ws.Cells["H" + (CurrRow + 1)].Value = Lang.txtHKD + " | " + Lang.txtUnitM; ;
            FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 440, HorizontalAlignmentStyle.Center);
            FormatFreeStyle(_ws, "C", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 280, HorizontalAlignmentStyle.Left, false, "", true, 2, 6);
            FormatFreeStyle(_ws, "H", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 280, HorizontalAlignmentStyle.Center);

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = pYear.ToString();
            _ws.Cells["C" + (CurrRow + 1)].Value = Lang.txtCash;
            _ws.Cells["D" + (CurrRow + 1)].Value = "Marker";
            _ws.Cells["E" + (CurrRow + 1)].Value = Lang.txtRoll;
            _ws.Cells["F" + (CurrRow + 1)].Value = Lang.global_txtWinLoss;
            _ws.Cells["G" + (CurrRow + 1)].Value = Lang.global_WinLossPercertage;

            FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleBackColor,
              400, HorizontalAlignmentStyle.Center);
            FormatFreeStyle(_ws, "C", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor,
              400, HorizontalAlignmentStyle.Center, true, "H", false, 0, 0, true);

            CurrRow++;
            for (int i = 0; i < 12; i++) {
                CurrRow++;

                string MthValue = String.Format("{0}{1}", i + 1, Lang.global_txtMonth);
                string YearMth_Text = String.Format("{0}{1}", pYear, getMthText(i + 1));
                setDtlValueToCell(_ws, CurrRow, "A", MthValue, getDtlAmountValue(LstMDDtl, "A", YearMth_Text));

                FormatFreeStyle(_ws, "B", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _GridHdrTextColor,
                  400, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                   UnderlineStyle.None, 700, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "C", CurrRow - 1, Color.White, _ValueTextColor, _ValueTextColor,
                  400, HorizontalAlignmentStyle.Center, true, "H", false, 0, 0, false, VerticalAlignmentStyle.Center,
                   UnderlineStyle.None, 700, MultipleBorders.Horizontal);
            }

            CurrRow++;
            setDtlValueToCell(_ws, CurrRow, "A", Lang.global_AnnualResults, GetTotalAmount(LstMDDtl, pYear.ToString(), "A"));
            FormatFreeStyle(_ws, "B", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _GridHdrTextColor,
               400, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                UnderlineStyle.None, 700, MultipleBorders.Horizontal);
            FormatFreeStyle(_ws, "C", CurrRow - 1, _GridHeaderColor, _GridHeaderColor, _ValueTextColor,
              400, HorizontalAlignmentStyle.Center, true, "H", false, 0, 0, false, VerticalAlignmentStyle.Center,
               UnderlineStyle.None, 700, MultipleBorders.Horizontal);

            //year2
            CurrRow++;


            _ws.Cells["B" + (CurrRow + 1)].Value = pYear2.ToString();
            _ws.Cells["C" + (CurrRow + 1)].Value = Lang.txtCash;
            _ws.Cells["D" + (CurrRow + 1)].Value = "Marker";
            _ws.Cells["E" + (CurrRow + 1)].Value = Lang.txtRoll;
            _ws.Cells["F" + (CurrRow + 1)].Value = Lang.global_txtWinLoss;
            _ws.Cells["G" + (CurrRow + 1)].Value = Lang.global_WinLossPercertage;

            FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleBackColor,
              400, HorizontalAlignmentStyle.Center);
            FormatFreeStyle(_ws, "C", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor,
              400, HorizontalAlignmentStyle.Center, true, "H");

            CurrRow++;
            for (int i = 0; i < 12; i++) {
                CurrRow++;

                string MthValue = String.Format("{0}{1}", i + 1, Lang.global_txtMonth);
                string YearMth_Text = String.Format("{0}{1}", pYear2, getMthText(i + 1));
                setDtlValueToCell(_ws, CurrRow, "A", MthValue, getDtlAmountValue(LstMDDtl, "A", YearMth_Text));

                FormatFreeStyle(_ws, "B", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _GridHdrTextColor,
                  400, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                   UnderlineStyle.None, 700, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "C", CurrRow - 1, Color.White, _ValueTextColor, _ValueTextColor,
                  400, HorizontalAlignmentStyle.Center, true, "H", false, 0, 0, false, VerticalAlignmentStyle.Center,
                   UnderlineStyle.None, 700, MultipleBorders.Horizontal);
            }

            CurrRow++;
            setDtlValueToCell(_ws, CurrRow, "A", Lang.global_AnnualResults, GetTotalAmount(LstMDDtl, pYear2.ToString(), "A"));
            FormatFreeStyle(_ws, "B", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _GridHdrTextColor,
               400, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                UnderlineStyle.None, 700, MultipleBorders.Horizontal);
            FormatFreeStyle(_ws, "C", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _ValueTextColor,
              400, HorizontalAlignmentStyle.Center, true, "H", false, 0, 0, false, VerticalAlignmentStyle.Center,
               UnderlineStyle.None, 700, MultipleBorders.Horizontal);
            #endregion

            //B
            #region
            CurrRow++;
            _ws.HorizontalPageBreaks.Add(CurrRow);

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtBNumber;
            _ws.Cells["C" + (CurrRow + 1)].Value = pShowSubLevel + pRegion;
            _ws.Cells["H" + (CurrRow + 1)].Value = Lang.txtHKD + " | " + Lang.txtUnitM; ;
            FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 400, HorizontalAlignmentStyle.Center);
            FormatFreeStyle(_ws, "C", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 280, HorizontalAlignmentStyle.Left, false, "", true, 2, 6);
            FormatFreeStyle(_ws, "H", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 280, HorizontalAlignmentStyle.Center);

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = pYear.ToString();
            _ws.Cells["C" + (CurrRow + 1)].Value = Lang.txtRollingWithCash;
            _ws.Cells["D" + (CurrRow + 1)].Value = "Marker" + Lang.typeROLLINGDTL_Core;
            _ws.Cells["E" + (CurrRow + 1)].Value = Lang.txtTotalRolling;
            _ws.Cells["F" + (CurrRow + 1)].Value = Lang.txtWinLoss;
            _ws.Cells["G" + (CurrRow + 1)].Value = Lang.txtWinLossRatio;
            FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleBackColor,
             400, HorizontalAlignmentStyle.Center);
            FormatFreeStyle(_ws, "C", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor,
              400, HorizontalAlignmentStyle.Center, true, "H");

            CurrRow++;
            for (int i = 0; i < 12; i++) {
                CurrRow++;

                string MthValue = String.Format("{0}{1}", i + 1, Lang.global_txtMonth);
                string YearMth_Text = String.Format("{0}{1}", pYear, getMthText(i + 1));
                setDtlValueToCell(_ws, CurrRow, "B", MthValue, getDtlAmountValue(LstMDDtl, "B", YearMth_Text));

                FormatFreeStyle(_ws, "B", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _GridHdrTextColor,
                  400, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                   UnderlineStyle.None, 700, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "C", CurrRow - 1, Color.White, _ValueTextColor, _ValueTextColor,
                  400, HorizontalAlignmentStyle.Center, true, "H", false, 0, 0, false, VerticalAlignmentStyle.Center,
                   UnderlineStyle.None, 700, MultipleBorders.Horizontal);
            }

            setDtlValueToCell(_ws, CurrRow, "B", Lang.global_AnnualResults, GetTotalAmount(LstMDDtl, pYear.ToString(), "B"));
            FormatFreeStyle(_ws, "B", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _GridHdrTextColor,
               400, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                UnderlineStyle.None, 700, MultipleBorders.Horizontal);
            FormatFreeStyle(_ws, "C", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _ValueTextColor,
              400, HorizontalAlignmentStyle.Center, true, "H", false, 0, 0, false, VerticalAlignmentStyle.Center,
               UnderlineStyle.None, 700, MultipleBorders.Horizontal);


            //year2
            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = pYear2.ToString();
            _ws.Cells["C" + (CurrRow + 1)].Value = Lang.txtRollingWithCash;
            _ws.Cells["D" + (CurrRow + 1)].Value = "Marker" + Lang.typeROLLINGDTL_Core;
            _ws.Cells["E" + (CurrRow + 1)].Value = Lang.txtTotalRolling;
            _ws.Cells["F" + (CurrRow + 1)].Value = Lang.txtWinLoss;
            _ws.Cells["G" + (CurrRow + 1)].Value = Lang.txtWinLossRatio;
            FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleBackColor,
             400, HorizontalAlignmentStyle.Center);
            FormatFreeStyle(_ws, "C", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor,
              400, HorizontalAlignmentStyle.Center, true, "H");

            CurrRow++;
            for (int i = 0; i < 12; i++) {
                CurrRow++;

                string MthValue = String.Format("{0}{1}", i + 1, Lang.global_txtMonth);
                string YearMth_Text = String.Format("{0}{1}", pYear2, getMthText(i + 1));
                setDtlValueToCell(_ws, CurrRow, "B", MthValue, getDtlAmountValue(LstMDDtl, "B", YearMth_Text));

                FormatFreeStyle(_ws, "B", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _GridHdrTextColor,
                  400, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                   UnderlineStyle.None, 700, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "C", CurrRow - 1, Color.White, _ValueTextColor, _ValueTextColor,
                  400, HorizontalAlignmentStyle.Center, true, "H", false, 0, 0, false, VerticalAlignmentStyle.Center,
                   UnderlineStyle.None, 700, MultipleBorders.Horizontal);
            }

            setDtlValueToCell(_ws, CurrRow, "B", Lang.global_AnnualResults, GetTotalAmount(LstMDDtl, pYear2.ToString(), "B"));
            FormatFreeStyle(_ws, "B", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _GridHdrTextColor,
               400, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                UnderlineStyle.None, 700, MultipleBorders.Horizontal);
            FormatFreeStyle(_ws, "C", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _ValueTextColor,
              400, HorizontalAlignmentStyle.Center, true, "H", false, 0, 0, false, VerticalAlignmentStyle.Center,
               UnderlineStyle.None, 700, MultipleBorders.Horizontal);




            #endregion

            //營
            #region
            CurrRow++;
            _ws.HorizontalPageBreaks.Add(CurrRow);

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtOperating;
            _ws.Cells["C" + (CurrRow + 1)].Value = pShowSubLevel + pRegion;
            _ws.Cells["H" + (CurrRow + 1)].Value = Lang.txtHKD + " | " + Lang.txtUnitM; ;
            FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 400, HorizontalAlignmentStyle.Center);
            FormatFreeStyle(_ws, "C", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 280, HorizontalAlignmentStyle.Left, false, "", true, 2, 6);
            FormatFreeStyle(_ws, "H", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 280, HorizontalAlignmentStyle.Center);

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = pYear.ToString();
            _ws.Cells["C" + (CurrRow + 1)].Value = Lang.global_txtShowAgentSummaryCompRoll;
            _ws.Cells["F" + (CurrRow + 1)].Value = Lang.global_txtWinLoss;
            _ws.Cells["G" + (CurrRow + 1)].Value = Lang.txtWinLossRatio;

            FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleBackColor,
              400, HorizontalAlignmentStyle.Center);
            FormatFreeStyle(_ws, "C", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor,
              400, HorizontalAlignmentStyle.Center, false, "", true, 2, 3);
            FormatFreeStyle(_ws, "F", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor,
              400, HorizontalAlignmentStyle.Center, false, "", true, 4, 5);
            FormatFreeStyle(_ws, "G", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor,
              400, HorizontalAlignmentStyle.Center, false, "", true, 6, 7);


            CurrRow++;
            for (int i = 0; i < 12; i++) {
                CurrRow++;
                Color _rowMthColor = Color.FromArgb(242, 242, 242);
                Color _rowColor = i % 2 == 0 ? Color.FromArgb(235, 241, 222) : Color.White;
                string MthValue = String.Format("{0}{1}", i + 1, Lang.global_txtMonth);
                string YearMth_Text = String.Format("{0}{1}", pYear, getMthText(i + 1));
                setDtlValueToCell(_ws, CurrRow, "Y", MthValue, getDtlAmountValue(LstMDDtl, "Y", YearMth_Text));

                FormatFreeStyle(_ws, "B", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _GridHdrTextColor,
            400, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
             UnderlineStyle.None, 700, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "C", CurrRow - 1, Color.White, _ValueTextColor, _ValueTextColor,
              400, HorizontalAlignmentStyle.Center, false, "", true, 2, 3);
                FormatFreeStyle(_ws, "F", CurrRow - 1, Color.White, _ValueTextColor, _ValueTextColor,
                  400, HorizontalAlignmentStyle.Center, false, "", true, 4, 5);
                FormatFreeStyle(_ws, "G", CurrRow - 1, Color.White, _ValueTextColor, _ValueTextColor,
                  400, HorizontalAlignmentStyle.Center, false, "", true, 6, 7);
            }

            CurrRow++;
            setDtlValueToCell(_ws, CurrRow, "Y", Lang.global_AnnualResults, GetTotalAmount(LstMDDtl, pYear.ToString(), "Y"));
            FormatFreeStyle(_ws, "B", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _GridHdrTextColor,
            400, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
             UnderlineStyle.None, 700, MultipleBorders.Horizontal);
            FormatFreeStyle(_ws, "C", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _ValueTextColor,
             400, HorizontalAlignmentStyle.Center, false, "", true, 2, 3);
            FormatFreeStyle(_ws, "F", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _ValueTextColor,
              400, HorizontalAlignmentStyle.Center, false, "", true, 4, 5);
            FormatFreeStyle(_ws, "G", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _ValueTextColor,
              400, HorizontalAlignmentStyle.Center, false, "", true, 6, 7);

            //year2
            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = pYear2.ToString();
            _ws.Cells["C" + (CurrRow + 1)].Value = Lang.global_txtShowAgentSummaryCompRoll;
            _ws.Cells["F" + (CurrRow + 1)].Value = Lang.global_txtWinLoss;
            _ws.Cells["G" + (CurrRow + 1)].Value = Lang.txtWinLossRatio;

            FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleBackColor,
              400, HorizontalAlignmentStyle.Center);
            FormatFreeStyle(_ws, "C", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor,
              400, HorizontalAlignmentStyle.Center, false, "", true, 2, 3);
            FormatFreeStyle(_ws, "F", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor,
              400, HorizontalAlignmentStyle.Center, false, "", true, 4, 5);
            FormatFreeStyle(_ws, "G", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor,
              400, HorizontalAlignmentStyle.Center, false, "", true, 6, 7);


            CurrRow++;
            for (int i = 0; i < 12; i++) {
                CurrRow++;
                Color _rowMthColor = Color.FromArgb(242, 242, 242);
                Color _rowColor = i % 2 == 0 ? Color.FromArgb(235, 241, 222) : Color.White;
                string MthValue = String.Format("{0}{1}", i + 1, Lang.global_txtMonth);
                string YearMth_Text = String.Format("{0}{1}", pYear2, getMthText(i + 1));
                setDtlValueToCell(_ws, CurrRow, "Y", MthValue, getDtlAmountValue(LstMDDtl, "Y", YearMth_Text));

                FormatFreeStyle(_ws, "B", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _GridHdrTextColor,
            400, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
             UnderlineStyle.None, 700, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "C", CurrRow - 1, Color.White, _ValueTextColor, _ValueTextColor,
              400, HorizontalAlignmentStyle.Center, false, "", true, 2, 3);
                FormatFreeStyle(_ws, "F", CurrRow - 1, Color.White, _ValueTextColor, _ValueTextColor,
                  400, HorizontalAlignmentStyle.Center, false, "", true, 4, 5);
                FormatFreeStyle(_ws, "G", CurrRow - 1, Color.White, _ValueTextColor, _ValueTextColor,
                  400, HorizontalAlignmentStyle.Center, false, "", true, 6, 7);
            }

            CurrRow++;
            setDtlValueToCell(_ws, CurrRow, "Y", Lang.global_AnnualResults, GetTotalAmount(LstMDDtl, pYear2.ToString(), "Y"));
            FormatFreeStyle(_ws, "B", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _GridHdrTextColor,
            400, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
             UnderlineStyle.None, 700, MultipleBorders.Horizontal);
            FormatFreeStyle(_ws, "C", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _ValueTextColor,
             400, HorizontalAlignmentStyle.Center, false, "", true, 2, 3);
            FormatFreeStyle(_ws, "F", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _ValueTextColor,
              400, HorizontalAlignmentStyle.Center, false, "", true, 4, 5);
            FormatFreeStyle(_ws, "G", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _ValueTextColor,
              400, HorizontalAlignmentStyle.Center, false, "", true, 6, 7);

            #endregion


            //海
            #region
            CurrRow++;
            _ws.HorizontalPageBreaks.Add(CurrRow);

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.global_txtForeign;
            _ws.Cells["C" + (CurrRow + 1)].Value = pShowSubLevel + pRegion;
            _ws.Cells["H" + (CurrRow + 1)].Value = Lang.txtHKD + " | " + Lang.txtUnitM; ;
            FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 400, HorizontalAlignmentStyle.Center);
            FormatFreeStyle(_ws, "C", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 280, HorizontalAlignmentStyle.Left, false, "", true, 2, 6);
            FormatFreeStyle(_ws, "H", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 280, HorizontalAlignmentStyle.Center);

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = pYear.ToString();
            _ws.Cells["C" + (CurrRow + 1)].Value = Lang.global_txtShowAgentSummaryCompRoll;
            _ws.Cells["F" + (CurrRow + 1)].Value = Lang.global_txtWinLoss;
            _ws.Cells["G" + (CurrRow + 1)].Value = Lang.txtWinLossRatio;

            FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleBackColor,
              400, HorizontalAlignmentStyle.Center);
            FormatFreeStyle(_ws, "C", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor,
              400, HorizontalAlignmentStyle.Center, false, "", true, 2, 3);
            FormatFreeStyle(_ws, "F", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor,
              400, HorizontalAlignmentStyle.Center, false, "", true, 4, 5);
            FormatFreeStyle(_ws, "G", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor,
              400, HorizontalAlignmentStyle.Center, false, "", true, 6, 7);


            CurrRow++;
            for (int i = 0; i < 12; i++) {
                CurrRow++;
                Color _rowMthColor = Color.FromArgb(242, 242, 242);
                Color _rowColor = i % 2 == 0 ? Color.FromArgb(235, 241, 222) : Color.White;
                string MthValue = String.Format("{0}{1}", i + 1, Lang.global_txtMonth);
                string YearMth_Text = String.Format("{0}{1}", pYear, getMthText(i + 1));
                setDtlValueToCell(_ws, CurrRow, "F", MthValue, getDtlAmountValue(LstMDDtl, "F", YearMth_Text));

                FormatFreeStyle(_ws, "B", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _GridHdrTextColor,
            400, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
             UnderlineStyle.None, 700, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "C", CurrRow - 1, Color.White, _ValueTextColor, _ValueTextColor,
              400, HorizontalAlignmentStyle.Center, false, "", true, 2, 3);
                FormatFreeStyle(_ws, "F", CurrRow - 1, Color.White, _ValueTextColor, _ValueTextColor,
                  400, HorizontalAlignmentStyle.Center, false, "", true, 4, 5);
                FormatFreeStyle(_ws, "G", CurrRow - 1, Color.White, _ValueTextColor, _ValueTextColor,
                  400, HorizontalAlignmentStyle.Center, false, "", true, 6, 7);
            }

            CurrRow++;
            setDtlValueToCell(_ws, CurrRow, "F", Lang.global_AnnualResults, GetTotalAmount(LstMDDtl, pYear.ToString(), "Y"));
            FormatFreeStyle(_ws, "B", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _GridHdrTextColor,
            400, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
             UnderlineStyle.None, 700, MultipleBorders.Horizontal);
            FormatFreeStyle(_ws, "C", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _ValueTextColor,
             400, HorizontalAlignmentStyle.Center, false, "", true, 2, 3);
            FormatFreeStyle(_ws, "F", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _ValueTextColor,
              400, HorizontalAlignmentStyle.Center, false, "", true, 4, 5);
            FormatFreeStyle(_ws, "G", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _ValueTextColor,
              400, HorizontalAlignmentStyle.Center, false, "", true, 6, 7);

            //year2
            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = pYear2.ToString();
            _ws.Cells["C" + (CurrRow + 1)].Value = Lang.global_txtShowAgentSummaryCompRoll;
            _ws.Cells["F" + (CurrRow + 1)].Value = Lang.global_txtWinLoss;
            _ws.Cells["G" + (CurrRow + 1)].Value = Lang.txtWinLossRatio;

            FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleBackColor,
              400, HorizontalAlignmentStyle.Center);
            FormatFreeStyle(_ws, "C", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor,
              400, HorizontalAlignmentStyle.Center, false, "", true, 2, 3);
            FormatFreeStyle(_ws, "F", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor,
              400, HorizontalAlignmentStyle.Center, false, "", true, 4, 5);
            FormatFreeStyle(_ws, "G", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor,
              400, HorizontalAlignmentStyle.Center, false, "", true, 6, 7);


            CurrRow++;
            for (int i = 0; i < 12; i++) {
                CurrRow++;
                Color _rowMthColor = Color.FromArgb(242, 242, 242);
                Color _rowColor = i % 2 == 0 ? Color.FromArgb(235, 241, 222) : Color.White;
                string MthValue = String.Format("{0}{1}", i + 1, Lang.global_txtMonth);
                string YearMth_Text = String.Format("{0}{1}", pYear2, getMthText(i + 1));
                setDtlValueToCell(_ws, CurrRow, "F", MthValue, getDtlAmountValue(LstMDDtl, "F", YearMth_Text));

                FormatFreeStyle(_ws, "B", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _GridHdrTextColor,
            400, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
             UnderlineStyle.None, 700, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "C", CurrRow - 1, Color.White, _ValueTextColor, _ValueTextColor,
              400, HorizontalAlignmentStyle.Center, false, "", true, 2, 3);
                FormatFreeStyle(_ws, "F", CurrRow - 1, Color.White, _ValueTextColor, _ValueTextColor,
                  400, HorizontalAlignmentStyle.Center, false, "", true, 4, 5);
                FormatFreeStyle(_ws, "G", CurrRow - 1, Color.White, _ValueTextColor, _ValueTextColor,
                  400, HorizontalAlignmentStyle.Center, false, "", true, 6, 7);
            }

            CurrRow++;
            setDtlValueToCell(_ws, CurrRow, "F", Lang.global_AnnualResults, GetTotalAmount(LstMDDtl, pYear2.ToString(), "Y"));
            FormatFreeStyle(_ws, "B", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _GridHdrTextColor,
            400, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
             UnderlineStyle.None, 700, MultipleBorders.Horizontal);
            FormatFreeStyle(_ws, "C", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _ValueTextColor,
             400, HorizontalAlignmentStyle.Center, false, "", true, 2, 3);
            FormatFreeStyle(_ws, "F", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _ValueTextColor,
              400, HorizontalAlignmentStyle.Center - 1, false, "", true, 4, 5);
            FormatFreeStyle(_ws, "G", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _ValueTextColor,
              400, HorizontalAlignmentStyle.Center - 1, false, "", true, 6, 7);

            #endregion



        }


        private void SetDefaultWidth(ExcelWorksheet _ws) {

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
                    pWS.Cells["F" + pCurRow].Value = WinLoss;
                    pWS.Cells["G" + pCurRow].Value = WinLossPercert;
                    break;

                case "F":
                    //F Column
                    //pWS.Cells["AA" + pCurRow].Value = pMthColVal;
                    //  pWS.Cells["AD" + pCurRow].Value = cash;
                    //   pWS.Cells["AE" + pCurRow].Value = marker;
                    pWS.Cells["B" + pCurRow].Value = pMthColVal;
                    pWS.Cells["C" + pCurRow].Value = Rolling;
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
            _rtn = string.Format("{0} ({1:P0})", wConactCount, wTotalCount == 0 ? 0 : (wConactCount / wTotalCount));

            return _rtn;
        }

        private string GetPercent(decimal? pValue, decimal? wTotalValue) {
            string _rtn = "0%";

            if ((wTotalValue ?? 0) > 0)
                _rtn = ((pValue ?? 0) / (wTotalValue ?? 0)).ToString(ConstantString.STR_PERCENT_FORMAT_SHORT);

            return _rtn;
        }

    }

}
