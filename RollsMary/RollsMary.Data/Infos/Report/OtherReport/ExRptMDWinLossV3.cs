using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share;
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
using System.Windows;
using System.Windows.Interop;
using System.Windows.Media.Imaging;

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

        private MemoryStream GetPhoto(long pRefID, string pCatgory, string pType, int? pPageSize, int? pPageNum) {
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

            string pIncludeSubAgentFlag = __valCollect["pIncludeSubAgentFlag"];
            string pProfileFlag = __valCollect["pProfileFlag"];
            string pProvideServiceFlag = __valCollect["pProvideServiceFlag"];
            string pCreditFlag = __valCollect["pCreditFlag"];
            string pAssetsFlag = __valCollect["pAssetsFlag"];
            string pPerformanceFlag = __valCollect["pPerformanceFlag"];
            string pUsrRid = __valCollect["pUsrRid"];

            long _tempid = 0;
            long _usrRid = Int64.TryParse(pUsrRid, out _tempid) ? Convert.ToInt64(pUsrRid) : 0;

            string _templatePath = __currDirectory + "ExcelTemplate\\RptMDWinLossFormV3.xlsx";
            pYear = DateTime.Now.Year.ToString();
            pMonth = DateTime.Now.Month.ToString();
            if (pMonth.Length == 1) pMonth = "0" + pMonth;

            string pYearMonth2 = DateTime.Now.AddMonths(-1).Year + ((DateTime.Now.AddMonths(-1).Month.ToString().Length == 1) ? "0" + DateTime.Now.AddMonths(-1).Month.ToString() : DateTime.Now.AddMonths(-1).Month.ToString());
            string pYearMonth3 = DateTime.Now.AddMonths(-2).Year + ((DateTime.Now.AddMonths(-2).Month.ToString().Length == 1) ? "0" + DateTime.Now.AddMonths(-2).Month.ToString() : DateTime.Now.AddMonths(-2).Month.ToString());


            try {
                ReportInfo _info = new ReportInfo();
                string _errMsg = string.Empty;

                //System.Diagnostics.Debug.WriteLine("-------------------------------------Check Start Load File1");
                __excel = ExcelFile.Load(_templatePath);
                //System.Diagnostics.Debug.WriteLine("-------------------------------------Check END Load File1");


                var _Task_WLInfo = Task.Run(() => _info.GetRptMDWinLossInfoV2(pAgentCodeIn, pShowSubLevel).ToList());
                var _Task_AgentRelation = Task.Run(() => _info.GetAgentRelation(pAgentCodeIn, 'N').ToList());
                var _Task_Credit = Task.Run(() => _info.GetAgentCreditV2(pAgentCodeIn).ToList());
                var _Task_ALLMDDtl = Task.Run(() => _info.GetRptMDWinLossMthDtl(pAgentCodeIn, pShowSubLevel, pLocation).ToList());
                //var _Task_MDDtl = Task.Run(() => _info.GetRptMDWinLossMthDtl_ByYear(pAgentCodeIn, pShowSubLevel, pLocation, pYear).ToList());
                //var _Task_MDDtl2 = Task.Run(() => _info.GetRptMDWinLossMthDtl_ByYear(pAgentCodeIn, pShowSubLevel, pLocation, DateTime.Now.AddYears(-1).Year.ToString()).ToList());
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
                var _Task_AchieveChart = Task.Run(() => _info.GetRptMDWinLossInfo_AchieveChart(pAgentCodeIn, pYear + pMonth, pShowSubLevel));
                var _Task_GetFolder = Task.Run(() => _info.GetSysTable_ByItemCode("TEMP_CHART_REPORT_FOLDER"));
                var _Task_GetUsr = Task.Run(() => _info.GetUsr_ByRowID(_usrRid));
                var _Task_GetTeamFollow = Task.Run(() => _info.GetFollowTeamMember_ByAgentCodeIn(pAgentCodeIn, ""));

                //System.Diagnostics.Debug.WriteLine("-------------------------------------Check Start DB");
                Task.WaitAll(_Task_WLInfo, _Task_Credit, _Task_AgentRelation, _Task_Credit, _Task_ALLMDDtl, /*_Task_MDDtl, _Task_MDDtl2,*/ _Task_MDLabel, _Task_ContactCount, _Task_ContactDtl, _Task_MDGift, _Task_SuggestCompAmt, _Task_MDAsset, _Task_MDLastCheckIn,
                    _Task_MDPoint, _Task_MDCreditHistory, _Task_AgentFundFlow1, _Task_AgentFundFlow2, _Task_AgentFundFlow3, _Task_AgentFundFlowTotal, _Task_AchieveChart, _Task_GetFolder, _Task_GetUsr, _Task_GetTeamFollow);
                //System.Diagnostics.Debug.WriteLine("-------------------------------------Check END DB");


                List<GetRptMDWinLossInfoV2Result> LstMDInfo = _Task_WLInfo.Result;
                List<GetAgentRelationResult> LstAgentRelation = _Task_AgentRelation.Result;
                List<GetAgentCredit_AgentCodeIn_V2Result> LstAgentCredit = _Task_Credit.Result;
                List<GetRptMDWinLossMthDtlResult> AllLstMDDtl = _Task_ALLMDDtl.Result;
                //List<GetRptMDWinLossMthDtl_ByYearResult> LstMDDtl = _Task_MDDtl.Result;
                //List<GetRptMDWinLossMthDtl_ByYearResult> LstMDDtl2 = _Task_MDDtl2.Result;
                List<GetRptMDLabelResult> LstAgentLabel = _Task_MDLabel.Result;
                List<GetAgentContactCountResult> LstContactCount = _Task_ContactCount.Result;
                List<GetAgentContactDtlResult> LstContactDtl = _Task_ContactDtl.Result;
                List<GetRptMDGiftResult> LstGiftDtl = _Task_MDGift.Result;
                List<GetMDAssetByCurrCodeResult> LstMDAsset = _Task_MDAsset.Result;
                GetMDLastCheckInInfoResult LstMDLastCheckIn = _Task_MDLastCheckIn.Result.FirstOrDefault();
                List<GetAgentPointExp_V2Result> LstMDpoint = _Task_MDPoint.Result;
                List<GetMDCreditHistoryResult> LstMDCreditHistory = _Task_MDCreditHistory.Result;
                SUNCRM_GetAgentFundFlowSummaryResult LstAgentFundFlow1 = _Task_AgentFundFlow1.Result.FirstOrDefault();
                SUNCRM_GetAgentFundFlowSummaryResult LstAgentFundFlow2 = _Task_AgentFundFlow2.Result.FirstOrDefault();
                SUNCRM_GetAgentFundFlowSummaryResult LstAgentFundFlow3 = _Task_AgentFundFlow3.Result.FirstOrDefault();
                SUNCRM_GetAgentFundFlowSummaryResult LstAgentFundFlowTotal = _Task_AgentFundFlowTotal.Result.FirstOrDefault();
                List<GetRptMDWinLossInfo_AchieveChartResult> LstAchieveChart = _Task_AchieveChart.Result;
                List<GetSysTable_ByItemCodeResult> LstFolder = _Task_GetFolder.Result;
                List<GetUsr_ByRowIDResult> LstUsr = _Task_GetUsr.Result;
                List<GetFollowTeamMember_ByAgentCodeInResult> LstTeamFollow = _Task_GetTeamFollow.Result;

                //System.Diagnostics.Debug.WriteLine("-------------------------------------Jacky Check Start PHOTO");
                MemoryStream wPhoto = GetPhoto(Convert.ToInt64(pAgentCodeIn), FileCategory.AGENT.ToString(), FileType.PHOTO.ToString(), 20, 1);
                MemoryStream wBossPhoto = null;
                if (!string.IsNullOrEmpty(LstMDInfo[0].wMDBossCodeIn)) {
                    wBossPhoto = GetPhoto(Convert.ToInt64(LstMDInfo[0].wMDBossCodeIn), FileCategory.AGENT.ToString(), FileType.PHOTO.ToString(), 20, 1);
                }

                string _PrintDate = DateTime.Now.ToString("yyyy/MM/dd HH:mm");
                if (LstUsr.Count > 0) _PrintDate = LstUsr.Select(x => x.wCName).FirstOrDefault() + Environment.NewLine + _PrintDate;
                string _showsub = "";
                string _region = "";
                if (pShowSubLevel == "Y") _showsub = " | " + Lang.txtMDWinlossData;
                if (pLocation == "")
                    _region = " | " + Lang.txtAllRegion;
                else
                    _region = " | " + Share.Utils.GetLangByKey("txt" + pLocation);

                if (pProfileFlag == "Y") {
                    __excel.Worksheets["Sheet1"].Name = Lang.global_txtAgentInfo;
                    GenSection1(_PrintDate, pUpdBy, pYear, wPhoto, wBossPhoto, __excel.Worksheets[0], LstMDInfo, LstAgentLabel, LstAgentRelation, LstTeamFollow);
                }

                if (pCreditFlag == "Y") {
                    __excel.Worksheets["Sheet2"].Name = Lang.RollSourceType_CREDIT;
                    GenSection3(_PrintDate, __excel.Worksheets[1], LstMDInfo, LstMDCreditHistory);
                }

                if (pAssetsFlag == "Y") {
                    __excel.Worksheets["Sheet3"].Name = Lang.txtAssetsRecord + " • " + Lang.txtCashFlow;
                    GenSection4(_PrintDate, DateTime.Now.AddMonths(-2), DateTime.Now.AddMonths(-1), DateTime.Now, __excel.Worksheets[2], LstMDAsset, LstAgentFundFlow1, LstAgentFundFlow2, LstAgentFundFlow3, LstAgentFundFlowTotal);
                }

                if (pProvideServiceFlag == "Y") {
                    __excel.Worksheets["Sheet6"].Name = Lang.txtContect + " • " + Lang.typeCRMBAR_SCHEDULE_Core + " • " + Lang.txtCOMP + " • " + Lang.txtPoint;
                    GenSection2(_PrintDate, __excel.Worksheets[5], LstContactCount, LstContactDtl, LstMDLastCheckIn, LstMDpoint);
                }

                if (pPerformanceFlag == "Y") {
                    __excel.Worksheets["Sheet4"].Name = Lang.typeCRMDASH_AGENTACHIEVE_Core;
                    //GenSection5(_PrintDate, pYear, DateTime.Now.AddYears(-1).Year.ToString(), _showsub, _region, __excel.Worksheets[3], LstMDDtl, LstMDDtl2);
                    GenSection5(_PrintDate, _showsub, _region, __excel.Worksheets[3], AllLstMDDtl);


                    //if (!_PrintPDF) {
                    __excel.Worksheets["Sheet5"].Columns[0].Width = 5500;
                    __excel.Worksheets["Sheet5"].Columns[1].Width = 6500;
                    __excel.Worksheets["Sheet5"].Columns[2].Width = 5500;
                    __excel.Worksheets["Sheet5"].Columns[3].Width = 5500;
                    __excel.Worksheets["Sheet5"].Columns[4].Width = 5500;
                    __excel.Worksheets["Sheet5"].Columns[5].Width = 5500;
                    __excel.Worksheets["Sheet5"].Columns[6].Width = 5500;
                    __excel.Worksheets["Sheet5"].Columns[7].Width = 5500;
                    GetPieChart(LstAchieveChart, __excel.Worksheets["ChartData"]);
                    __excel.Worksheets["Sheet5"].Cells["H1"].Value = _PrintDate;
                    __excel.Worksheets["Sheet5"].Name = Lang.txtArchiveChart;
                    //}
                    //else {
                    //    __excel.Worksheets["Sheet5"].Delete();
                    // }

                } else {
                    __excel.Worksheets["Sheet5"].Delete();
                }

                // }


                // GenSection2(_PrintDate, __excel.Worksheets[0], LstContactCount, LstContactDtl, LstMDLastCheckIn, LstMDpoint);
                //System.Diagnostics.Debug.WriteLine("------------------------------------- Check END");

                //SetPieChart();

                if (_PrintPDF || _PrintImage) {


                    if (_PrintPDF)

                        return ExportPDF(__excel);
                    //return ExportPDF_ExcelChart(__excel, LstFolder.Select(x => x.wValue).FirstOrDefault());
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


        private MemoryStream CropImage(BitmapImage pPhoto, double pMaxHeight, double pMaxWidth, ref double pRtnHeight, ref double pRtnWidth) {


            BitmapSource bitmapSource;

            using (MemoryStream outStream = new MemoryStream()) {
                BitmapEncoder enc = new BmpBitmapEncoder();
                enc.Frames.Add(BitmapFrame.Create(pPhoto));
                enc.Save(outStream);


                System.Drawing.Bitmap bitmap = new System.Drawing.Bitmap(new MemoryStream(Utils.ResampleJPG2(outStream.ToArray(), pMaxHeight, pMaxWidth)));


                int height = 320;
                int width = 280;
                Bitmap bmpCrop = bitmap.Clone(new Rectangle(0, 0, (bitmap.Width > width ? width : bitmap.Width), (bitmap.Height > height ? height : bitmap.Height)), bitmap.PixelFormat);

                pRtnHeight = (bitmap.Height > height ? height : bitmap.Height);
                pRtnWidth = (bitmap.Width > width ? width : bitmap.Width);

                bitmapSource = Imaging.CreateBitmapSourceFromHBitmap(
                         bmpCrop.GetHbitmap(),
                         IntPtr.Zero,
                         Int32Rect.Empty,
                         BitmapSizeOptions.FromEmptyOptions());

                JpegBitmapEncoder encoder = new JpegBitmapEncoder();
                MemoryStream memoryStream = new MemoryStream();
                BitmapImage bImg = new BitmapImage();

                encoder.Frames.Add(BitmapFrame.Create(bitmapSource));
                encoder.Save(memoryStream);

                //memoryStream.Position = 0;
                //bImg.BeginInit();
                //bImg.StreamSource = memoryStream;
                //bImg.EndInit();

                // memoryStream.Close();

                return memoryStream;

            }


        }
        private void GenSection1(string pPrintDate, string pUser, string pYear, MemoryStream wPhoto, MemoryStream wBossPhoto, ExcelWorksheet _ws, List<GetRptMDWinLossInfoV2Result> LstMDInfo,
           List<GetRptMDLabelResult> LstAgentLabel, List<GetAgentRelationResult> LstAgentRelation, List<GetFollowTeamMember_ByAgentCodeInResult> LstTeamFollow) {
            int CurrRow = 0;
            Color _TitleBackColor = Color.FromArgb(249, 249, 249);
            Color _SubTitleColor = Color.FromArgb(204, 204, 204);
            Color _GridHeaderColor = Color.FromArgb(229, 229, 229);
            Color _TitleTextColor = Color.FromArgb(93, 88, 82);
            Color _ValueTextColor = Color.FromArgb(136, 136, 136);

            _ws.Columns[0].Width = 500;
            _ws.Columns[1].Width = 4000;
            _ws.Columns[2].Width = 3700;
            _ws.Columns[3].Width = 200;
            _ws.Columns[4].Width = 3500;
            _ws.Columns[5].Width = 200;
            _ws.Columns[6].Width = 3500;
            _ws.Columns[7].Width = 200;
            _ws.Columns[8].Width = 3500;
            _ws.Columns[9].Width = 200;
            _ws.Columns[10].Width = 3500;
            _ws.Columns[11].Width = 200;
            _ws.Columns[12].Width = 3500;
            _ws.Columns[13].Width = 200;
            _ws.Columns[14].Width = 3500;
            _ws.Columns[15].Width = 200;
            _ws.Columns[16].Width = 3500;


            _ws.Cells["G1"].Value = Lang.global_txtAgentInfo;
            _ws.Cells["O1"].Value = pUpdBy + Environment.NewLine + pPrintDate;
            FormatFreeStyle(_ws, "A", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 480, HorizontalAlignmentStyle.Center,
             true, "N", false, 0, 0, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "A", 0, _TitleBackColor, _TitleBackColor, _TitleTextColor, 440, HorizontalAlignmentStyle.Center,
              false, "", true, 6, 10);
            FormatFreeStyle(_ws, "O", 0, _TitleBackColor, _TitleBackColor, _TitleTextColor, 280, HorizontalAlignmentStyle.Center, false, "", true, 14, 16);

            _ws.NamedRanges.SetPrintTitles(_ws.Rows[0], 1);

            //戶口
            #region
            _ws.Cells["B3"].Value = " " + Lang.txtBasicInfo;
            FormatFreeStyle(_ws, "A", 2, _SubTitleColor, _SubTitleColor, _TitleTextColor, 440, HorizontalAlignmentStyle.Left,
            false, "", true, 0, 16, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);


            _ws.Cells["B6"].Value = LstMDInfo[0].wAgentCode_Old.ToString() + " " + LstMDInfo[0].wCName.ToString() + " (" + LstMDInfo[0].wNickName.ToString() + ")";
            FormatFreeStyle(_ws, "B", 5, _TitleBackColor, _TitleBackColor, _TitleTextColor, 480, HorizontalAlignmentStyle.Left,
              false, "", true, 1, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);

            //_ws.Cells["F3"].Value = AgentGamblersOptLst.Options.Where(x => x.Key == LstMDInfo[0].wAgentType).Select(x => x.Title).FirstOrDefault();

            _ws.Cells["I6"].Value = Share.Global.OptionLst.AgentIdentityDtlV2Lst.Options.Where(x => x.Key == LstMDInfo[0].wAgentIdentity).Select(x => x.Title).FirstOrDefault() ?? "";
            FormatFreeStyle(_ws, "I", 5, Color.FromArgb(218, 130, 202), Color.FromArgb(218, 130, 202), Color.White, 400, HorizontalAlignmentStyle.Center, false, "", true, 8, 10);

            CurrRow = 7;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtRegionTitle + Environment.NewLine + "(" + Lang.txtNationText + "/" + Lang.txtProvince_County_City + ")";
            _ws.Cells["E" + (CurrRow + 1)].Value = LstMDInfo[0].wProvince;
            FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 1, 2, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "E", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 4, 6, true);

            _ws.Cells["I" + (CurrRow + 1)].Value = Lang.wLangCd;
            _ws.Cells["K" + (CurrRow + 1)].Value = LstMDInfo[0].wLang1;
            FormatFreeStyle(_ws, "I", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 400, HorizontalAlignmentStyle.Right, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "K", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left);

            CurrRow += 2;

            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtAccount_Type;
            _ws.Cells["E" + (CurrRow + 1)].Value = Share.Global.OptionLst.AgentAccountTypeLst.Options.Where(x => x.Key == LstMDInfo[0].wAgentLevel).Select(x => x.Title).FirstOrDefault() ?? "";
            FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 1, 2, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "E", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 4, 6);

            _ws.Cells["I" + (CurrRow + 1)].Value = Lang.wGender;
            _ws.Cells["K" + (CurrRow + 1)].Value = LstMDInfo[0].wSex == 'M' ? Lang.txtSexOptM : Lang.txtSexOptF;
            FormatFreeStyle(_ws, "I", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 400, HorizontalAlignmentStyle.Right, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "K", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left);


            CurrRow += 2;

            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.global_txtBirthDay;
            _ws.Cells["E" + (CurrRow + 1)].Value = (LstMDInfo[0].wBirthDate ?? DateTime.Now).ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY);
            FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 400, HorizontalAlignmentStyle.Right, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "E", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 4, 6);

            _ws.Cells["I" + (CurrRow + 1)].Value = Lang.txtAge;
            _ws.Cells["K" + (CurrRow + 1)].Value = LstMDInfo[0].wAge.ToString();
            FormatFreeStyle(_ws, "I", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 400, HorizontalAlignmentStyle.Right, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "K", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left);

            CurrRow += 2;

            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wAgentCreateDate;
            _ws.Cells["E" + (CurrRow + 1)].Value = (LstMDInfo[0].wCreateDate ?? DateTime.Now).ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY)
                + "(" + (DateTime.Now - LstMDInfo[0].wCreateDate.Value).TotalDays.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT) + Lang.wDay + ")";
            FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 400, HorizontalAlignmentStyle.Left, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "E", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 4, 8);

            CurrRow += 3;

            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtAgentCategories;
            FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 400, HorizontalAlignmentStyle.Left, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);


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
                        Name = "PingFangTC-Semibold",
                        Weight = ExcelFont.BoldWeight,
                        Size = 340,
                        Color = System.Drawing.ColorTranslator.FromHtml(_label.wTextColor)
                    };

                    _ws.Cells[CurrRow + _labelRow, _labelCount + 3].Value = _label.wTitle.ToString();
                    _ws.Cells[CurrRow + _labelRow, _labelCount + 3].Style = _labelStyle;

                    if (_labelCount % 7 == 0) {
                        _labelRow += 2;
                        _labelCount = 1;
                    } else {
                        _labelCount += 2;
                    }
                }

                CurrRow = CurrRow + _labelRow + 1;

            }



            var _image = new BitmapImage();
            var _imageBoss = new BitmapImage();

            double _imageSizeRate = 0;
            double _imageResizeWidth = 0;
            double _imageResizeHeight = 0;

            double _imageBossSizeRate = 0;
            double _imageBossResizeWidth = 0;
            double _imageBossResizeHeight = 0;



            if (wPhoto != null) {
                _image.BeginInit();
                _image.StreamSource = wPhoto;
                _image.EndInit();

                _imageSizeRate = 320 / _image.Width;
                _imageResizeWidth = _image.Width * _imageSizeRate;
                _imageResizeHeight = _image.Height * _imageSizeRate;

                //_image.StreamSource = ;

            }


            if (wBossPhoto != null) {
                _imageBoss.BeginInit();
                _imageBoss.StreamSource = wBossPhoto;
                _imageBoss.EndInit();

                _imageBossSizeRate = 320 / _imageBoss.Width;
                _imageBossResizeWidth = _imageBoss.Width * _imageBossSizeRate;
                _imageBossResizeHeight = _imageBoss.Height * _imageBossSizeRate;
            }

            double _ImageWidth = 0;
            double _ImageHeight = 0;

            if (wPhoto != null) {
                MemoryStream _imageMem = CropImage(_image, _imageResizeHeight, _imageResizeWidth, ref _ImageHeight, ref _ImageWidth);

                _ws.Pictures.Add(_imageMem, PositioningMode.FreeFloating,
                    new AnchorCell(_ws.Columns["M"], _ws.Rows[3], 100000, 0), (int)_ImageWidth, (int)_ImageHeight,
                    ExcelPictureFormat.Jpeg);
            }


            CurrRow++;
            int _agentRow = 1;
            bool _isAgentBreak = false;
            bool _isBreak = false;

            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtFollower + "/" + Lang.txtAgentFollowTeam;
            FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 1, 2, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            foreach (var item in LstTeamFollow) {
                _ws.Cells["E" + (CurrRow + 1)].Value = item.wUsrCName + "  " + item.wTeamName + "  " + item.wDeptCName;
                FormatFreeStyle(_ws, "E", CurrRow, _TitleBackColor, Color.White, _ValueTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 4, 16, false,
                    VerticalAlignmentStyle.Center, UnderlineStyle.None, 440, MultipleBorders.None, LineStyle.None);

                _ws.Cells["E" + (CurrRow + 1)].Row.Height = _ws.Cells["E" + (CurrRow + 1)].Row.Height + 250;

                CurrRow++;
                _agentRow++;
                if (_agentRow > 5 && !_isAgentBreak && !string.IsNullOrEmpty(LstMDInfo[0].wMDBossCodeIn)) {
                    _isAgentBreak = true;
                    _ws.HorizontalPageBreaks.Add(CurrRow);
                } else if (_agentRow > 15 && !_isBreak) {
                    _ws.HorizontalPageBreaks.Add(CurrRow);
                    _isBreak = true;
                }

            }
            #endregion

            //幕後老闆資料
            #region

            if (!string.IsNullOrEmpty(LstMDInfo[0].wMDBossCodeIn)) {
                CurrRow++;

                _ws.Cells["B" + (CurrRow + 1)].Value = " " + Lang.txt_RptMDBossInfo;
                FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _TitleTextColor, 440, HorizontalAlignmentStyle.Left, false, "", true, 0, 16, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);


                CurrRow += 3;
                if (wBossPhoto != null) {

                    double _ImageBossWidth = 0;
                    double _ImageBossHeight = 0;


                    MemoryStream _imageBossMem = CropImage(_imageBoss, _imageBossResizeHeight, _imageBossResizeWidth, ref _ImageBossHeight, ref _ImageBossWidth);

                    _ws.Pictures.Add(_imageBossMem, PositioningMode.FreeFloating,
                        new AnchorCell(_ws.Columns["M"], _ws.Rows[CurrRow], 100000, 0), (int)_ImageBossWidth, (int)_ImageBossHeight,
                        ExcelPictureFormat.Jpeg);

                }



                _ws.Cells["B" + (CurrRow + 1)].Value = LstMDInfo[0].wMDBossName + "(" + LstMDInfo[0].wMDBossNickName + ")";
                FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 480, HorizontalAlignmentStyle.Left, false, "", true, 1, 4, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);

                CurrRow += 3;
                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtRegionTitle + "(" + Lang.txtNationText + "/" + Lang.txtProvince_County_City + ")";
                _ws.Cells["E" + (CurrRow + 1)].Value = LstMDInfo[0].wMDBossProvince;

                FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 1, 2, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "E", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 4, 6);

                _ws.Cells["I" + (CurrRow + 1)].Value = Lang.wGender;
                _ws.Cells["K" + (CurrRow + 1)].Value = LstMDInfo[0].wMDBossSex == 'M' ? Lang.txtSexOptM : Lang.txtSexOptF;
                FormatFreeStyle(_ws, "I", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 400, HorizontalAlignmentStyle.Right, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "K", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left);

                CurrRow += 3;
                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wBirthDate;
                _ws.Cells["E" + (CurrRow + 1)].Value = (LstMDInfo[0].wMDBossBirthDate ?? DateTime.Now).ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY);
                FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 1, 2, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "E", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 4, 6);

                _ws.Cells["I" + (CurrRow + 1)].Value = Lang.txtAge;
                _ws.Cells["K" + (CurrRow + 1)].Value = LstMDInfo[0].wMDBossAge;
                FormatFreeStyle(_ws, "I", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 400, HorizontalAlignmentStyle.Right, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "K", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left);
                CurrRow += 15;

                if (!_isAgentBreak)
                    _ws.HorizontalPageBreaks.Add(CurrRow);
            }


            #endregion

            //上線戶口
            #region

            _ws.Cells["B" + (CurrRow + 1)].Value = " " + Lang.txtRelateAgent;
            FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _TitleTextColor, 440, HorizontalAlignmentStyle.Left, false, "", true, 0, 16, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wUpLineAgent;
            _ws.Cells["E" + (CurrRow + 1)].Value = Lang.global_txtAgentIdentity;
            _ws.Cells["H" + (CurrRow + 1)].Value = Lang.txtAgentCName;
            _ws.Cells["M" + (CurrRow + 1)].Value = Lang.txtMDBossCName;
            FormatFreeStyle(_ws, "A", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 1, 3, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 1, 3, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "E", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 4, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "H", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 7, 11, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "M", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 12, 16, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = LstMDInfo[0].wUplvlAgentCode_Display;
            _ws.Cells["E" + (CurrRow + 1)].Value = Share.Global.OptionLst.AgentIdentityDtlV2Lst.Options.Where(x => x.Key == LstMDInfo[0].wUplvlAgentIdentity).Select(x => x.Title).FirstOrDefault() ?? "";
            _ws.Cells["H" + (CurrRow + 1)].Value = !string.IsNullOrEmpty(LstMDInfo[0].wUplvlAgentCName) ? LstMDInfo[0].wUplvlAgentCName + " - (" + LstMDInfo[0].wUplvlAgentNickName + ")" : "";
            _ws.Cells["M" + (CurrRow + 1)].Value = !string.IsNullOrEmpty(LstMDInfo[0].wUplvlMDBossCName) ? LstMDInfo[0].wUplvlMDBossCName + " (-" + LstMDInfo[0].wUplvlMDBossNickName + ")" : "";
            FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 1, 3, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, LineStyle.Thin);
            FormatFreeStyle(_ws, "E", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 4, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, LineStyle.Thin);
            FormatFreeStyle(_ws, "H", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 7, 11, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, LineStyle.Thin);
            FormatFreeStyle(_ws, "M", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 12, 16, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, LineStyle.Thin);

            //關聯戶口
            CurrRow++;
            int _AgentRelationFirstRow = CurrRow;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtRelateAgentAccount;
            _ws.Cells["E" + (CurrRow + 1)].Value = Lang.txtType;
            _ws.Cells["H" + (CurrRow + 1)].Value = Lang.txtAgentCName;
            _ws.Cells["M" + (CurrRow + 1)].Value = Lang.txtMDBossCName;
            FormatFreeStyle(_ws, "A", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 1, 3, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 1, 3, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "E", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 4, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "H", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 7, 11, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "M", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 12, 16, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);


            CurrRow++;
            foreach (var item in LstAgentRelation) {
                _ws.Cells["B" + (CurrRow + 1)].Value = item.wAgentCode_Display;
                _ws.Cells["E" + (CurrRow + 1)].Value = Share.Global.OptionLst.AgentRelationTypeLst.Options.Where(x => x.Key == item.wRelation).Select(x => x.Title).FirstOrDefault() ?? "";
                _ws.Cells["H" + (CurrRow + 1)].Value = item.wCName;
                _ws.Cells["M" + (CurrRow + 1)].Value = !string.IsNullOrEmpty(item.wMDBossCName) ? item.wMDBossCName + " - (" + item.wMDBossNickName + ")" : "";
                FormatFreeStyle(_ws, "A", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 1, 3, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, LineStyle.Thin);
                FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 1, 3, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, LineStyle.Thin);
                FormatFreeStyle(_ws, "E", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 4, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, LineStyle.Thin);
                FormatFreeStyle(_ws, "H", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 7, 11, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, LineStyle.Thin);
                FormatFreeStyle(_ws, "M", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 12, 16, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, LineStyle.Thin);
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

            _ws.Columns[0].Width = 500;
            _ws.Columns[1].Width = 6500;
            _ws.Columns[2].Width = 5500;
            _ws.Columns[3].Width = 5500;
            _ws.Columns[4].Width = 5500;
            _ws.Columns[5].Width = 5500;
            _ws.Columns[6].Width = 5500;
            _ws.Columns[7].Width = 5500;
            _ws.Columns[8].Width = 6500;

            //接觸歷史
            #region 接觸歷史

            _ws.Cells["D1"].Value = Lang.txtContect + " • " + Lang.typeCRMBAR_SCHEDULE_Core + " • " + Lang.txtCOMP + " • " + Lang.txtPoint;
            _ws.Cells["I1"].Value = pUpdBy + Environment.NewLine + pPrintDate;

            FormatFreeStyle(_ws, "A", CurrRow, _TitleBackColor, _TitleBackColor, Color.White, 640, HorizontalAlignmentStyle.Center,
             true, "H", false, 0, 0, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, Color.White, 640, HorizontalAlignmentStyle.Center,
             false, "", true, 3, 6);
            FormatFreeStyle(_ws, "I", CurrRow, _TitleBackColor, _TitleBackColor, Color.White, 320, HorizontalAlignmentStyle.Center);

            _ws.NamedRanges.SetPrintTitles(_ws.Rows[0], 1);

            CurrRow++;
            _ContactTotal = (decimal)LstContactCount.Where(x => (x.wCode == "04" || x.wCode == "05")).Select(x => x.wConactCount).Sum();
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtDinner;
            _ws.Cells["H" + (CurrRow + 1)].Value = Lang.txtTotalNum;
            _ws.Cells["I" + (CurrRow + 1)].Value = _ContactTotal.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _GridHeaderTextColor, 500, HorizontalAlignmentStyle.Left,
             true, "I", false, 0, 0, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = LstContactCount.Where(x => x.wCode == "04").Select(x => x.wTitle).FirstOrDefault();
            _ws.Cells["D" + (CurrRow + 1)].Value = GetContactValue((decimal)LstContactCount.Where(x => x.wCode == "04").Select(x => x.wConactCount).FirstOrDefault(), _ContactTotal);
            FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Left,
             false, "", true, 1, 2, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "D", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Left,
             false, "", true, 3, 4);

            _ws.Cells["F" + (CurrRow + 1)].Value = LstContactCount.Where(x => x.wCode == "05").Select(x => x.wTitle).FirstOrDefault();
            _ws.Cells["H" + (CurrRow + 1)].Value = GetContactValue((decimal)LstContactCount.Where(x => x.wCode == "05").Select(x => x.wConactCount).FirstOrDefault(), _ContactTotal);
            FormatFreeStyle(_ws, "F", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Left,
             false, "", true, 5, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "H", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Left,
             false, "", true, 7, 8);

            CurrRow += 3;
            _ContactTotal = (decimal)LstContactCount.Where(x => (x.wCode == "02" || x.wCode == "09" || x.wCode == "10" || x.wCode == "11" || x.wCode == "12")).Select(x => x.wConactCount).Sum();
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtEntertain;
            _ws.Cells["H" + (CurrRow + 1)].Value = Lang.txtTotalNum;
            _ws.Cells["I" + (CurrRow + 1)].Value = _ContactTotal.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _GridHeaderTextColor, 500, HorizontalAlignmentStyle.Left,
             true, "I", false, 0, 0, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);


            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = LstContactCount.Where(x => x.wCode == "02").Select(x => x.wTitle).FirstOrDefault();
            _ws.Cells["D" + (CurrRow + 1)].Value = GetContactValue((decimal)LstContactCount.Where(x => x.wCode == "02").Select(x => x.wConactCount).FirstOrDefault(), _ContactTotal);
            FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Left,
             false, "", true, 1, 2, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "D", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Left,
             false, "", true, 3, 4);

            _ws.Cells["F" + (CurrRow + 1)].Value = LstContactCount.Where(x => x.wCode == "09").Select(x => x.wTitle).FirstOrDefault();
            _ws.Cells["H" + (CurrRow + 1)].Value = GetContactValue((decimal)LstContactCount.Where(x => x.wCode == "09").Select(x => x.wConactCount).FirstOrDefault(), _ContactTotal);
            FormatFreeStyle(_ws, "F", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Left,
             false, "", true, 5, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "H", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Left,
             false, "", true, 7, 8);

            _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height + 550;


            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = LstContactCount.Where(x => x.wCode == "10").Select(x => x.wTitle).FirstOrDefault();
            _ws.Cells["D" + (CurrRow + 1)].Value = GetContactValue((decimal)LstContactCount.Where(x => x.wCode == "10").Select(x => x.wConactCount).FirstOrDefault(), _ContactTotal);
            FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Left,
             false, "", true, 1, 2, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "D", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Left,
             false, "", true, 3, 4);

            _ws.Cells["F" + (CurrRow + 1)].Value = LstContactCount.Where(x => x.wCode == "11").Select(x => x.wTitle).FirstOrDefault();
            _ws.Cells["H" + (CurrRow + 1)].Value = GetContactValue((decimal)LstContactCount.Where(x => x.wCode == "11").Select(x => x.wConactCount).FirstOrDefault(), _ContactTotal);
            FormatFreeStyle(_ws, "F", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Left,
             false, "", true, 5, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "H", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Left,
             false, "", true, 7, 8);

            _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height + 550;

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = LstContactCount.Where(x => x.wCode == "12").Select(x => x.wTitle).FirstOrDefault();
            _ws.Cells["D" + (CurrRow + 1)].Value = GetContactValue((decimal)LstContactCount.Where(x => x.wCode == "12").Select(x => x.wConactCount).FirstOrDefault(), _ContactTotal);
            FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Left,
             false, "", true, 1, 2, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "D", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Left,
             false, "", true, 3, 4);



            CurrRow += 3;
            _ContactTotal = (decimal)LstContactCount.Where(x => (x.wCode == "03" || x.wCode == "06" || x.wCode == "01" || x.wCode == "07" || x.wCode == "08")).Select(x => x.wConactCount).Sum();
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtDateMeet;
            _ws.Cells["H" + (CurrRow + 1)].Value = Lang.txtTotalNum;
            _ws.Cells["I" + (CurrRow + 1)].Value = _ContactTotal.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _GridHeaderTextColor, 500, HorizontalAlignmentStyle.Left,
             true, "I", false, 0, 0, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height + 550;

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = LstContactCount.Where(x => x.wCode == "03").Select(x => x.wTitle).FirstOrDefault();
            _ws.Cells["D" + (CurrRow + 1)].Value = GetContactValue((decimal)LstContactCount.Where(x => x.wCode == "03").Select(x => x.wConactCount).FirstOrDefault(), _ContactTotal);
            FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Left,
             false, "", true, 1, 2, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "D", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Left,
             false, "", true, 3, 4);

            _ws.Cells["F" + (CurrRow + 1)].Value = LstContactCount.Where(x => x.wCode == "06").Select(x => x.wTitle).FirstOrDefault();
            _ws.Cells["H" + (CurrRow + 1)].Value = GetContactValue((decimal)LstContactCount.Where(x => x.wCode == "06").Select(x => x.wConactCount).FirstOrDefault(), _ContactTotal);
            FormatFreeStyle(_ws, "F", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Left,
             false, "", true, 5, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "H", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Left,
             false, "", true, 7, 8);
            _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height + 550;

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = LstContactCount.Where(x => x.wCode == "01").Select(x => x.wTitle).FirstOrDefault();
            _ws.Cells["D" + (CurrRow + 1)].Value = GetContactValue((decimal)LstContactCount.Where(x => x.wCode == "01").Select(x => x.wConactCount).FirstOrDefault(), _ContactTotal);
            FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Left,
             false, "", true, 1, 2, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "D", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Left,
             false, "", true, 3, 4);

            _ws.Cells["F" + (CurrRow + 1)].Value = LstContactCount.Where(x => x.wCode == "07").Select(x => x.wTitle).FirstOrDefault();
            _ws.Cells["H" + (CurrRow + 1)].Value = GetContactValue((decimal)LstContactCount.Where(x => x.wCode == "07").Select(x => x.wConactCount).FirstOrDefault(), _ContactTotal);
            FormatFreeStyle(_ws, "F", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Left,
             false, "", true, 5, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "H", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Left,
             false, "", true, 7, 8);
            _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height + 550;

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = LstContactCount.Where(x => x.wCode == "08").Select(x => x.wTitle).FirstOrDefault();
            _ws.Cells["D" + (CurrRow + 1)].Value = GetContactValue((decimal)LstContactCount.Where(x => x.wCode == "08").Select(x => x.wConactCount).FirstOrDefault(), _ContactTotal);
            FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Left,
             false, "", true, 1, 2, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "D", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Left,
             false, "", true, 3, 4);

            #endregion

            //接觸record
            #region
            CurrRow += 3;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtContactDate;
            _ws.Cells["C" + (CurrRow + 1)].Value = Lang.global_txtType;
            _ws.Cells["E" + (CurrRow + 1)].Value = Lang.wContactTypeName;
            _ws.Cells["H" + (CurrRow + 1)].Value = Lang.txtOwner;

            FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _GridHeaderTextColor, 500);
            FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor, _SubTitleColor, _GridHeaderTextColor, 500, HorizontalAlignmentStyle.Left,
            false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "C", CurrRow, _SubTitleColor, _SubTitleColor, _GridHeaderTextColor, 500, HorizontalAlignmentStyle.Left,
            false, "", true, 2, 3, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "E", CurrRow, _SubTitleColor, _SubTitleColor, _GridHeaderTextColor, 500, HorizontalAlignmentStyle.Left,
            false, "", true, 4, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "H", CurrRow, _SubTitleColor, _SubTitleColor, _GridHeaderTextColor, 500, HorizontalAlignmentStyle.Left,
            false, "", true, 7, 8, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);

            if (LstContactDtl.Count > 0) {
                foreach (GetAgentContactDtlResult c in LstContactDtl) {
                    CurrRow++;
                    _ws.Cells["B" + (CurrRow + 1)].Value = c.wContentDate.ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY);
                    _ws.Cells["C" + (CurrRow + 1)].Value = c.wType;
                    _ws.Cells["E" + (CurrRow + 1)].Value = c.wContactTypeName;
                    _ws.Cells["H" + (CurrRow + 1)].Value = c.wFollowCName;

                    FormatFreeStyle(_ws, "A", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Left,
                    false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal);
                    FormatFreeStyle(_ws, "B", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Left,
                   false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal);
                    FormatFreeStyle(_ws, "C", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Left,
                    false, "", true, 2, 3, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal);

                    FormatFreeStyle(_ws, "E", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Left,
                    false, "", true, 4, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal);

                    FormatFreeStyle(_ws, "H", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Left,
                    false, "", true, 7, 8, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal);
                }
            }
            CurrRow++;
            _ws.HorizontalPageBreaks.Add(CurrRow);


            #endregion

            //前行程資訊
            #region

            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtLastTravelInfo;
            _ws.Cells["I" + (CurrRow + 1)].Value = Lang.txtHKD + " | " + Lang.txtUnitM + "  ";
            FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _GridHeaderTextColor, 500);
            FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor, _SubTitleColor, _GridHeaderTextColor, 500, HorizontalAlignmentStyle.Left,
             false, "", true, 1, 7, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "I", CurrRow, _SubTitleColor, _SubTitleColor, _GridHeaderTextColor, 320, HorizontalAlignmentStyle.Right);

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtMthCheckIn;
            _ws.Cells["D" + (CurrRow + 1)].Value = Lang.global_txtNumber + (LstMDLastCheckIn.wRollCount ?? 0).ToString() + Lang.Agent_txtGameType;
            FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Left,
             false, "", true, 1, 2, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "D", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Left,
             false, "", true, 3, 4);

            bool _lose = false;
            if (LstMDLastCheckIn.wTotalWinLoss < 0) {
                LstMDLastCheckIn.wTotalWinLoss = LstMDLastCheckIn.wTotalWinLoss * -1;
                _lose = true;
            }

            _ws.Cells["F" + (CurrRow + 1)].Value = Lang.txtHistoryWinloss;
            _ws.Cells["H" + (CurrRow + 1)].Value = ((LstMDLastCheckIn.wTotalWinLoss ?? 0) / 10000).ToString(ConstantString.STR_TWO_FORMAT) + Lang.global_txt10k;
            if (_lose) _ws.Cells["H" + (CurrRow + 1)].Value = _ws.Cells["H" + (CurrRow + 1)].Value + " " + Lang.txtCustLoss;
            FormatFreeStyle(_ws, "F", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Left,
             false, "", true, 5, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "H", CurrRow, Color.White, Color.White, _lose ? Color.Red : _ValueTextColor, 500, HorizontalAlignmentStyle.Left,
             false, "", true, 7, 8);
            _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height + 550;

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtLastCheckInDistance;
            _ws.Cells["D" + (CurrRow + 1)].Value = (LstMDLastCheckIn.wDaysAfterLastCheckIn ?? 0).ToString() + Lang.txtday;
            FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Left,
             false, "", true, 1, 2, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "D", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Left,
             false, "", true, 3, 4);

            _ws.Cells["F" + (CurrRow + 1)].Value = Lang.txtHistoryRolling;
            _ws.Cells["H" + (CurrRow + 1)].Value = ((LstMDLastCheckIn.wTotalRolling ?? 0) / 10000).ToString(ConstantString.STR_TWO_FORMAT) + Lang.global_txt10k;
            FormatFreeStyle(_ws, "F", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Left,
             false, "", true, 5, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "H", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Left,
             false, "", true, 7, 8);
            _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height + 550;

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtLastWorkingDay;
            _ws.Cells["D" + (CurrRow + 1)].Value = LstMDLastCheckIn.wDaysAfterLastCheckInDate == null ? "" : LstMDLastCheckIn.wDaysAfterLastCheckInDate.Value.ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY);
            FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Left,
             false, "", true, 1, 2, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "D", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Left,
             false, "", true, 3, 4);

            _ws.Cells["F" + (CurrRow + 1)].Value = Lang.txtTotalWinlossRatio;
            _ws.Cells["H" + (CurrRow + 1)].Value = (LstMDLastCheckIn.wTotalWinLossRolling ?? 0).ToString(ConstantString.STR_PERCENT_FORMAT_SHORT);
            FormatFreeStyle(_ws, "F", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Left,
             false, "", true, 5, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "H", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Left,
             false, "", true, 7, 8);
            _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height + 550;

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtHighestCaptial;
            _ws.Cells["D" + (CurrRow + 1)].Value = ((LstMDLastCheckIn.wMaxRollingKey ?? 0) / 10000).ToString(ConstantString.STR_TWO_FORMAT) + Lang.global_txt10k;
            FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Left,
             false, "", true, 1, 2, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "D", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Left,
             false, "", true, 3, 4);



            #endregion

            //可禮遇金額
            #region
            CurrRow += 3;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtAvalGitAmount;
            _ws.Cells["I" + (CurrRow + 1)].Value = Lang.txtHKD + " | " + Lang.txtUnitD + "  ";
            FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _GridHeaderTextColor, 500);
            FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor, _SubTitleColor, _GridHeaderTextColor, 500, HorizontalAlignmentStyle.Left,
             false, "", true, 1, 7, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "I", CurrRow, _SubTitleColor, _SubTitleColor, _GridHeaderTextColor, 320, HorizontalAlignmentStyle.Right);

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtCurrentMonth;
            _ws.Cells["D" + (CurrRow + 1)].Value = (_pThisMthCompAmount ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Left,
             false, "", true, 1, 2, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "D", CurrRow, Color.White, Color.White, (_pThisMthCompAmount ?? 0) < 0 ? Color.Red : _ValueTextColor, 500, HorizontalAlignmentStyle.Left,
             false, "", true, 3, 4);

            _ws.Cells["F" + (CurrRow + 1)].Value = Lang.txtHistoryCount;
            _ws.Cells["H" + (CurrRow + 1)].Value = (_pCompAmount ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            FormatFreeStyle(_ws, "F", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Left,
             false, "", true, 5, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "H", CurrRow, Color.White, Color.White, (_pCompAmount ?? 0) < 0 ? Color.Red : _ValueTextColor, 500, HorizontalAlignmentStyle.Left,
             false, "", true, 7, 8);
            #endregion

            //積分餘額
            #region 積分餘額
            CurrRow += 3;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtPointBalance;
            FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _GridHeaderTextColor, 500, HorizontalAlignmentStyle.Left,
             true, "I", false, 0, 0, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtHKD;
            _ws.Cells["C" + (CurrRow + 1)].Value = (LstMDpoint.Where(x => x.wType == "SHARE_POINT_REMAIN" && x.wCurrCode == "HKD").Sum(x => x.wAmount_Share) ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Left, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "C", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 2, 3);

            _ws.Cells["E" + (CurrRow + 1)].Value = Lang.txtCNY;
            _ws.Cells["F" + (CurrRow + 1)].Value = (LstMDpoint.Where(x => x.wType == "SHARE_POINT_REMAIN" && x.wCurrCode == "CNY").Sum(x => x.wAmount_Share) ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            FormatFreeStyle(_ws, "E", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Left, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "F", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 5, 6);

            _ws.Cells["H" + (CurrRow + 1)].Value = Lang.txtAUD;
            _ws.Cells["I" + (CurrRow + 1)].Value = (LstMDpoint.Where(x => x.wType == "SHARE_POINT_REMAIN" && x.wCurrCode == "AUD").Sum(x => x.wAmount_Share) ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            FormatFreeStyle(_ws, "H", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Left, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "I", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Left);
            _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height + 550;

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtPHP;
            _ws.Cells["C" + (CurrRow + 1)].Value = (LstMDpoint.Where(x => x.wType == "SHARE_POINT_REMAIN" && x.wCurrCode == "PHP").Sum(x => x.wAmount_Share) ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Left, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "C", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 2, 3);

            _ws.Cells["E" + (CurrRow + 1)].Value = Lang.txtTWD;
            _ws.Cells["F" + (CurrRow + 1)].Value = (LstMDpoint.Where(x => x.wType == "SHARE_POINT_REMAIN" && x.wCurrCode == "TWD").Sum(x => x.wAmount_Share) ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            FormatFreeStyle(_ws, "E", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Left, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "F", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 5, 6);

            _ws.Cells["H" + (CurrRow + 1)].Value = Lang.txtUSD;
            _ws.Cells["I" + (CurrRow + 1)].Value = (LstMDpoint.Where(x => x.wType == "SHARE_POINT_REMAIN" && x.wCurrCode == "USD").Sum(x => x.wAmount_Share) ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            FormatFreeStyle(_ws, "H", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Left, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "I", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Left);
            _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height + 550;

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.type_CounterChipCode_KRW;
            _ws.Cells["C" + (CurrRow + 1)].Value = (LstMDpoint.Where(x => x.wType == "SHARE_POINT_REMAIN" && x.wCurrCode == "KRW").Sum(x => x.wAmount_Share) ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Left, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "C", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 2, 3);

            //積分餘額 non-share
            CurrRow += 2;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wDrinkNonShare + Lang.txtOutstandAmt;
            FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _GridHeaderTextColor, 500, HorizontalAlignmentStyle.Left,
             false, "", false, 0, 0, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);

            FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor, _SubTitleColor, _GridHeaderTextColor, 500, HorizontalAlignmentStyle.Left,
            false, "I", true, 1, 8, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtHKD;
            _ws.Cells["C" + (CurrRow + 1)].Value = (LstMDpoint.Where(x => x.wType == "NON_SHARE_REMAIN" && x.wCurrCode == "HKD").Sum(x => x.wAmount_Share) ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Left, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "C", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 2, 3);

            _ws.Cells["E" + (CurrRow + 1)].Value = Lang.txtCNY;
            _ws.Cells["F" + (CurrRow + 1)].Value = (LstMDpoint.Where(x => x.wType == "NON_SHARE_REMAIN" && x.wCurrCode == "CNY").Sum(x => x.wAmount_Share) ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            FormatFreeStyle(_ws, "E", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Left, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "F", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 5, 6);

            _ws.Cells["H" + (CurrRow + 1)].Value = Lang.txtAUD;
            _ws.Cells["I" + (CurrRow + 1)].Value = (LstMDpoint.Where(x => x.wType == "NON_SHARE_REMAIN" && x.wCurrCode == "AUD").Sum(x => x.wAmount_Share) ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            FormatFreeStyle(_ws, "H", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Left, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "I", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Left);
            _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height + 550;

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtPHP;
            _ws.Cells["C" + (CurrRow + 1)].Value = (LstMDpoint.Where(x => x.wType == "NON_SHARE_REMAIN" && x.wCurrCode == "PHP").Sum(x => x.wAmount_Share) ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Left, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "C", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 2, 3);

            _ws.Cells["E" + (CurrRow + 1)].Value = Lang.txtTWD;
            _ws.Cells["F" + (CurrRow + 1)].Value = (LstMDpoint.Where(x => x.wType == "NON_SHARE_REMAIN" && x.wCurrCode == "TWD").Sum(x => x.wAmount_Share) ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            FormatFreeStyle(_ws, "E", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Left, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "F", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 5, 6);

            _ws.Cells["H" + (CurrRow + 1)].Value = Lang.txtUSD;
            _ws.Cells["I" + (CurrRow + 1)].Value = (LstMDpoint.Where(x => x.wType == "NON_SHARE_REMAIN" && x.wCurrCode == "USD").Sum(x => x.wAmount_Share) ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            FormatFreeStyle(_ws, "H", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Left, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "I", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Left);
            _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height + 550;

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.type_CounterChipCode_KRW;
            _ws.Cells["C" + (CurrRow + 1)].Value = (LstMDpoint.Where(x => x.wType == "NON_SHARE_REMAIN" && x.wCurrCode == "KRW").Sum(x => x.wAmount_Share) ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Left, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "C", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 2, 3);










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

            _ws.Columns[0].Width = 500;
            _ws.Columns[1].Width = 6500;
            _ws.Columns[2].Width = 5500;
            _ws.Columns[3].Width = 5500;
            _ws.Columns[4].Width = 5500;
            _ws.Columns[5].Width = 5500;
            _ws.Columns[6].Width = 5500;
            _ws.Columns[7].Width = 5500;
            _ws.Columns[8].Width = 6800;


            _ws.Cells["E1"].Value = Lang.RollSourceType_CREDIT;
            _ws.Cells["I1"].Value = pUpdBy + Environment.NewLine + pPrintDate;
            FormatFreeStyle(_ws, "A", CurrRow, _TitleBackColor, _TitleBackColor, Color.White, 640, HorizontalAlignmentStyle.Center,
             true, "H", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, Color.White, 640, HorizontalAlignmentStyle.Center,
             false, "", true, 4, 5, true);
            FormatFreeStyle(_ws, "I", CurrRow, _TitleBackColor, _TitleBackColor, Color.White, 320, HorizontalAlignmentStyle.Center);

            _ws.NamedRanges.SetPrintTitles(_ws.Rows[0], 1);

            //批額狀態
            #region
            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtCreditAppointmentStatus;
            FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500);
            FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor,
               500, HorizontalAlignmentStyle.Left, false, "", true, 1, 7, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            _ws.Cells["I" + (CurrRow + 1)].Value = Lang.txtHKD + " | " + Lang.txtUnitM + "  ";
            FormatFreeStyle(_ws, "I", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor,
               320, HorizontalAlignmentStyle.Left);

            CurrRow++;
            _ws.Cells["D" + (CurrRow + 1)].Value = Lang.txtTotalAmt1;
            _ws.Cells["F" + (CurrRow + 1)].Value = Lang.txtIsExpired;
            _ws.Cells["H" + (CurrRow + 1)].Value = Lang.txtCRMMaxOverdueDay;
            FormatFreeStyle(_ws, "A", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor, 500);
            FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor, 500, HorizontalAlignmentStyle.Center,
             false, "", true, 1, 2, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "D", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor, 500, HorizontalAlignmentStyle.Center,
             false, "", true, 3, 4, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "F", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor, 500, HorizontalAlignmentStyle.Center,
             false, "", true, 5, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "H", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor, 500, HorizontalAlignmentStyle.Center,
             false, "", true, 7, 8, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);


            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wRealOutstanding_M;
            _ws.Cells["D" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstMDInfo[0].wOutstanding_M ?? 0);
            _ws.Cells["F" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstMDInfo[0].wOutstanding_M_OD ?? 0);
            _ws.Cells["H" + (CurrRow + 1)].Value = LstMDInfo[0].wMaxDayPassed ?? 0;
            FormatFreeStyle(_ws, "A", CurrRow, _GridHeaderColor, _ValueTextColor, _GridHdrTextColor, 500);
            FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _ValueTextColor, _GridHdrTextColor, 500, HorizontalAlignmentStyle.Left,
             false, "", true, 1, 2, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700, MultipleBorders.Horizontal);
            FormatFreeStyle(_ws, "D", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Center,
             false, "", true, 3, 4, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);
            FormatFreeStyle(_ws, "F", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Center,
             false, "", true, 5, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);
            FormatFreeStyle(_ws, "H", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Center,
             false, "", true, 7, 8, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);
            _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height + 500;

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wRealOutstanding_F;
            _ws.Cells["D" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstMDInfo[0].wOutstanding_F ?? 0);
            _ws.Cells["F" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstMDInfo[0].wOutstanding_F_OD ?? 0);
            _ws.Cells["H" + (CurrRow + 1)].Value = LstMDInfo[0].wMaxDayPassed_F ?? 0;
            FormatFreeStyle(_ws, "A", CurrRow, _GridHeaderColor, _ValueTextColor, _GridHdrTextColor, 500);
            FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _ValueTextColor, _GridHdrTextColor, 500, HorizontalAlignmentStyle.Left,
             false, "", true, 1, 2, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700, MultipleBorders.Horizontal);
            FormatFreeStyle(_ws, "D", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Center,
             false, "", true, 3, 4, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);
            FormatFreeStyle(_ws, "F", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Center,
             false, "", true, 5, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);
            FormatFreeStyle(_ws, "H", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Center,
             false, "", true, 7, 8, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);
            _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height + 500;

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wRealOutstanding_Y;
            _ws.Cells["D" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstMDInfo[0].wOutstanding_Y ?? 0);
            _ws.Cells["F" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstMDInfo[0].wOutstanding_Y_OD ?? 0);
            _ws.Cells["H" + (CurrRow + 1)].Value = LstMDInfo[0].wMaxDayPassed_Y ?? 0;
            FormatFreeStyle(_ws, "A", CurrRow, _GridHeaderColor, _ValueTextColor, _GridHdrTextColor, 500);
            FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _ValueTextColor, _GridHdrTextColor, 500, HorizontalAlignmentStyle.Left,
             false, "", true, 1, 2, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700, MultipleBorders.Horizontal);
            FormatFreeStyle(_ws, "D", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Center,
             false, "", true, 3, 4, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);
            FormatFreeStyle(_ws, "F", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Center,
             false, "", true, 5, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);
            FormatFreeStyle(_ws, "H", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Center,
             false, "", true, 7, 8, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);
            _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height + 500;

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wRealOutstanding_SUM + "(" + Lang.txtAcc + ")";
            _ws.Cells["D" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstMDInfo[0].wOutstanding_SUM ?? 0);
            _ws.Cells["F" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstMDInfo[0].wOutstanding_SUM_OD ?? 0);
            _ws.Cells["H" + (CurrRow + 1)].Value = LstMDInfo[0].wMaxDayPassed_AgentOnly ?? 0;
            FormatFreeStyle(_ws, "A", CurrRow, _GridHeaderColor, _ValueTextColor, _GridHdrTextColor, 500);
            FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _ValueTextColor, _GridHdrTextColor, 500, HorizontalAlignmentStyle.Left,
             false, "", true, 1, 2, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700, MultipleBorders.Horizontal);
            FormatFreeStyle(_ws, "D", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Center,
             false, "", true, 3, 4, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);
            FormatFreeStyle(_ws, "F", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Center,
             false, "", true, 5, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);
            FormatFreeStyle(_ws, "H", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Center,
             false, "", true, 7, 8, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);
            _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height + 500;

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wRealOutstanding_SUM + "(" + Lang.txtULAcc + ")";
            _ws.Cells["D" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstMDInfo[0].wULOutstanding_SUM ?? 0);
            _ws.Cells["F" + (CurrRow + 1)].Value = FormatAgentInfoAmount(LstMDInfo[0].wULOutstanding_SUM_OD ?? 0);
            _ws.Cells["H" + (CurrRow + 1)].Value = LstMDInfo[0].wMaxDayPassed_DownOnly ?? 0;
            FormatFreeStyle(_ws, "A", CurrRow, _GridHeaderColor, _ValueTextColor, _GridHdrTextColor, 500);
            FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _ValueTextColor, _GridHdrTextColor, 500, HorizontalAlignmentStyle.Left,
             false, "", true, 1, 2, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700, MultipleBorders.Horizontal);
            FormatFreeStyle(_ws, "D", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Center,
             false, "", true, 3, 4, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);
            FormatFreeStyle(_ws, "F", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Center,
             false, "", true, 5, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);
            FormatFreeStyle(_ws, "H", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Center,
             false, "", true, 7, 8, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);
            _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height + 500;

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wRealOutstanding_SUM + "(" + Lang.txtGLAcc + ")";
            _ws.Cells["D" + (CurrRow + 1)].Value = FormatAgentInfoAmount((LstMDInfo[0].wOutstanding_SUM + LstMDInfo[0].wULOutstanding_SUM) ?? 0);
            _ws.Cells["F" + (CurrRow + 1)].Value = FormatAgentInfoAmount((LstMDInfo[0].wOutstanding_SUM_OD + LstMDInfo[0].wULOutstanding_SUM_OD) ?? 0);
            _ws.Cells["H" + (CurrRow + 1)].Value = LstMDInfo[0].wMaxDayPassed_All ?? 0;
            FormatFreeStyle(_ws, "A", CurrRow, _GridHeaderColor, _ValueTextColor, _GridHdrTextColor, 500);
            FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _ValueTextColor, _GridHdrTextColor, 500, HorizontalAlignmentStyle.Left,
             false, "", true, 1, 2, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700, MultipleBorders.Horizontal);
            FormatFreeStyle(_ws, "D", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Center,
             false, "", true, 3, 4, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);
            FormatFreeStyle(_ws, "F", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Center,
             false, "", true, 5, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);
            FormatFreeStyle(_ws, "H", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Center,
             false, "", true, 7, 8, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);
            #endregion

            //還款方案
            #region
            CurrRow += 3;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.global_txtPaymentMethod;
            FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500);
            FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor,
              500, HorizontalAlignmentStyle.Left, false, "", true, 1, 8, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);


            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtDateOption;
            _ws.Cells["C" + (CurrRow + 1)].Value = Lang.global_txtPaymentMethod;
            FormatFreeStyle(_ws, "A", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor, 500);
            FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor, 500, HorizontalAlignmentStyle.Left, false, "", false, 0, 0, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "C", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 2, 8, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = (LstMDInfo[0].wBackDate ?? DateTime.Now).ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY);
            FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Left);
            _ws.Cells["C" + (CurrRow + 1)].Value = LstMDInfo[0].wSolution;
            FormatFreeStyle(_ws, "C", CurrRow, Color.White, Color.White, _ValueTextColor,
                 500, HorizontalAlignmentStyle.Left, false, "", true, 2, 7);
            #endregion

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
            _ws.Cells["I" + (CurrRow + 1)].Value = _year + " " + Lang.year + " " + _months + " " + Lang.month + " ";
            FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500);
            FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor,
               500, HorizontalAlignmentStyle.Left, false, "", true, 1, 7, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "I", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor,
              500, HorizontalAlignmentStyle.Right, false, "", false, 1, 7, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtAddAmt;
            _ws.Cells["D" + (CurrRow + 1)].Value = Lang.txtDecreaseAmt;
            _ws.Cells["F" + (CurrRow + 1)].Value = Lang.txtTempIOU;
            _ws.Cells["H" + (CurrRow + 1)].Value = Lang.CreditTypeStopM;
            FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Right, false, "", false, 1, 7, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "D", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Right, false, "", false, 1, 7, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "F", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Right, false, "", false, 1, 7, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "H", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Right, false, "", false, 1, 7, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);

            _ws.Cells["C" + (CurrRow + 1)].Value = (LstMDCreditHistory.Select(s => s.wCreditIncreaseCnt).FirstOrDefault() ?? 0) + "(" + Lang.txtTimes + ")";
            _ws.Cells["E" + (CurrRow + 1)].Value = (LstMDCreditHistory.Select(s => s.wCreditDecreaseCnt).FirstOrDefault() ?? 0) + "(" + Lang.txtTimes + ")";
            _ws.Cells["G" + (CurrRow + 1)].Value = (LstMDCreditHistory.Select(s => s.wCreditPresetCnt).FirstOrDefault() ?? 0) + "(" + Lang.txtTimes + ")";
            _ws.Cells["I" + (CurrRow + 1)].Value = (LstMDCreditHistory.Select(s => s.wStopMCnt).FirstOrDefault() ?? 0) + "(" + Lang.txtTimes + ")";
            FormatFreeStyle(_ws, "C", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Right);
            FormatFreeStyle(_ws, "E", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Right);
            FormatFreeStyle(_ws, "G", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Right);
            FormatFreeStyle(_ws, "I", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Right);
            #endregion

            //批額歷史
            #region
            CurrRow += 3;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtIOUHistory + Lang.txtMDRecord;
            FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500);
            FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 1, 8, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtStartdate;
            _ws.Cells["C" + (CurrRow + 1)].Value = Lang.txtEnddate;
            _ws.Cells["D" + (CurrRow + 1)].Value = Lang.wCurrCode;
            _ws.Cells["E" + (CurrRow + 1)].Value = Lang.wTelbCreditType + "/" + Lang.wAmount;
            FormatFreeStyle(_ws, "A", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor, 500);
            FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor, 500, HorizontalAlignmentStyle.Center, true, "D", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "E", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 4, 8, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);


            foreach (var item in LstMDCreditHistory) {
                CurrRow++;
                string _remark = "";
                //Color _backColor = CurrRow % 2 == 0 ? Color.White : Color.FromArgb(242, 242, 242);
                //Color _DateColor = item.wIsFirst == "N" ? Color.FromArgb(89, 89, 89) : Color.FromArgb(0, 112, 192);

                // if (item.wURemark == "CIOU") _backColor = Color.FromArgb(255, 255, 204);

                //信貸額
                if ((item.wCreditAmtHKD ?? 0) > 0)
                    _remark = Lang.txtCredit + " " + ((item.wCreditAmtHKD ?? 0) / 10000).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                //U可簽額
                if ((item.wCreditCapitalAmtHKD ?? 0) > 0) {
                    if (_remark != "") _remark = _remark + " | ";
                    _remark = _remark +
                        item.wURemark == "CIOU" ? Lang.txtMDCIOU + " " + ((item.wCreditCapitalAmtHKD ?? 0) / 10000).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT)
                                                : _remark + Lang.global_txtCreditAmtU + " " + ((item.wCreditCapitalAmtHKD ?? 0) / 10000).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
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
                if ((item.wCreditCapitalPresetAmtHKD ?? 0) > 0) {
                    if (_remark != "") _remark = _remark + " | ";
                    _remark = _remark + item.wURemark == "CIOU" ? "(" + Lang.txtTemp + ") " + Lang.txtMDCIOU + " " + ((item.wCreditCapitalPresetAmtHKD ?? 0) / 10000).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT)
                                : _remark + Lang.txtTmpAmt + " " + ((item.wCreditCapitalPresetAmtHKD ?? 0) / 10000).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                }

                if (item.wIsFirst == "Y") _remark = _remark + " | " + Lang.txtFirst;


                _ws.Cells["B" + (CurrRow + 1)].Value = item.wCreditStartDate.ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY);
                _ws.Cells["C" + (CurrRow + 1)].Value = item.wCreditEndDate == null ? " - " : item.wCreditEndDate.Value.ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY);
                _ws.Cells["D" + (CurrRow + 1)].Value = item.wCurrCName;
                _ws.Cells["E" + (CurrRow + 1)].Value = _remark;
                FormatFreeStyle(_ws, "A", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Center,
                false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "B", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Center,
                false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "C", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Center,
                false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "D", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Center,
                false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "E", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Left,
                false, "", true, 4, 8, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height + 480;

            }
            #endregion
            #region
            CurrRow += 3;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtIOUHistory + Lang.txtMDRecord;
            FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 460);
            FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 460, HorizontalAlignmentStyle.Left, false, "", true, 1, 8, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtStartdate;
            _ws.Cells["C" + (CurrRow + 1)].Value = Lang.txtEnddate;
            _ws.Cells["D" + (CurrRow + 1)].Value = Lang.wCurrCode;
            _ws.Cells["E" + (CurrRow + 1)].Value = Lang.wTelbCreditType + "/" + Lang.wAmount;
            FormatFreeStyle(_ws, "A", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor, 460);
            FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor, 460, HorizontalAlignmentStyle.Center, true, "D", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "E", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor, 460, HorizontalAlignmentStyle.Left, false, "", true, 4, 8, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);


            foreach (var item in LstMDCreditHistory) {
                CurrRow++;
                string _remark = "";
                //Color _backColor = CurrRow % 2 == 0 ? Color.White : Color.FromArgb(242, 242, 242);
                //Color _DateColor = item.wIsFirst == "N" ? Color.FromArgb(89, 89, 89) : Color.FromArgb(0, 112, 192);

                // if (item.wURemark == "CIOU") _backColor = Color.FromArgb(255, 255, 204);

                //信貸額
                if ((item.wCreditAmtHKD ?? 0) > 0)
                    _remark = Lang.txtCredit + " " + ((item.wCreditAmtHKD ?? 0) / 10000).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                //U可簽額
                if ((item.wCreditCapitalAmtHKD ?? 0) > 0) {
                    if (_remark != "") _remark = _remark + " | ";
                    _remark = _remark +
                        item.wURemark == "CIOU" ? Lang.txtMDCIOU + " " + ((item.wCreditCapitalAmtHKD ?? 0) / 10000).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT)
                                                : _remark + Lang.global_txtCreditAmtU + " " + ((item.wCreditCapitalAmtHKD ?? 0) / 10000).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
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
                if ((item.wCreditCapitalPresetAmtHKD ?? 0) > 0) {
                    if (_remark != "") _remark = _remark + " | ";
                    _remark = _remark + item.wURemark == "CIOU" ? "(" + Lang.txtTemp + ") " + Lang.txtMDCIOU + " " + ((item.wCreditCapitalPresetAmtHKD ?? 0) / 10000).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT)
                                : _remark + Lang.txtTmpAmt + " " + ((item.wCreditCapitalPresetAmtHKD ?? 0) / 10000).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                }

                if (item.wIsFirst == "Y") _remark = _remark + " | " + Lang.txtFirst;


                _ws.Cells["B" + (CurrRow + 1)].Value = item.wCreditStartDate.ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY);
                _ws.Cells["C" + (CurrRow + 1)].Value = item.wCreditEndDate == null ? " - " : item.wCreditEndDate.Value.ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY);
                _ws.Cells["D" + (CurrRow + 1)].Value = item.wCurrCName;
                _ws.Cells["E" + (CurrRow + 1)].Value = _remark;
                FormatFreeStyle(_ws, "A", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 460, HorizontalAlignmentStyle.Center,
                false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "B", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 460, HorizontalAlignmentStyle.Center,
                false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "C", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 460, HorizontalAlignmentStyle.Center,
                false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "D", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 460, HorizontalAlignmentStyle.Center,
                false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "E", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 460, HorizontalAlignmentStyle.Left,
                false, "", true, 4, 8, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height + 480;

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

            _ws.Columns[0].Width = 200;
            _ws.Columns[1].Width = 7500;
            _ws.Columns[2].Width = 5650;
            _ws.Columns[3].Width = 5650;
            _ws.Columns[4].Width = 5650;
            _ws.Columns[5].Width = 5650;
            _ws.Columns[6].Width = 5650;
            _ws.Columns[7].Width = 5650;
            _ws.Columns[8].Width = 10000;


            //資產分佈
            #region
            _ws.Cells["D" + (CurrRow + 1)].Value = Lang.txtAssetsRecord + " • " + Lang.txtCashFlow;
            _ws.Cells["I" + (CurrRow + 1)].Value = pUpdBy + Environment.NewLine + pPrintDate;
            FormatFreeStyle(_ws, "A", CurrRow, _TitleBackColor, _TitleBackColor, Color.White,
               640, HorizontalAlignmentStyle.Center, true, "I", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "A", CurrRow, _TitleBackColor, _TitleBackColor, Color.White,
               640, HorizontalAlignmentStyle.Center, false, "", true, 3, 6, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "I", CurrRow, _TitleBackColor, _TitleBackColor, Color.White,
               320, HorizontalAlignmentStyle.Center);

            _ws.NamedRanges.SetPrintTitles(_ws.Rows[0], 1);

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = "  " + Lang.txtDistributionOfAssets;
            FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor,
               640, HorizontalAlignmentStyle.Left, false, "", true, 0, 7, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);

            _ws.Cells["I" + (CurrRow + 1)].Value = Lang.txtHKD + " | " + Lang.txtUnitM;
            FormatFreeStyle(_ws, "I", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor,
               400, HorizontalAlignmentStyle.Center);

            CurrRow++;
            FormatFreeStyle(_ws, "A", CurrRow, _GridHeaderColor, _GridHeaderColor, _SPTextColor, 500);

            _ws.Cells["B" + (CurrRow + 1)].Value = pYear.ToString() + Lang.txtYear;
            FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _GridHeaderColor, _SPTextColor,
               480, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);

            _ws.Cells["C" + (CurrRow + 1)].Value = Lang.txtTotalChipCard;
            FormatFreeStyle(_ws, "C", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor,
               480, HorizontalAlignmentStyle.Center, false, "", true, 2, 3, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);

            _ws.Cells["E" + (CurrRow + 1)].Value = Lang.txtGlobalCaptial;
            FormatFreeStyle(_ws, "E", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor,
               480, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);

            _ws.Cells["F" + (CurrRow + 1)].Value = Lang.txtCRMTotalCredit + Environment.NewLine + " (" + Lang.txtNotIncludeTmpCredit + ")";
            FormatFreeStyle(_ws, "F", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor, 380, HorizontalAlignmentStyle.Center,
                false, "", false, 0, 0, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);

            _ws.Cells["G" + (CurrRow + 1)].Value = Lang.CreditTypeMonRate;
            _ws.Cells["H" + (CurrRow + 1)].Value = Lang.global_txtIOUFreeze;
            _ws.Cells["I" + (CurrRow + 1)].Value = Lang.txtTotalInterest;
            FormatFreeStyle(_ws, "G", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor,
               480, HorizontalAlignmentStyle.Center, true, "I", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);

            CurrRow++;
            //_ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtTotalRateHKD;
            int _MDAssetrow = 0;
            foreach (var item in LstMDAsset) {
                //Color _backcolor = _MDAssetrow % 2 == 0 ? Color.FromArgb(242, 242, 242) : Color.White;

                _ws.Cells["B" + (CurrRow + 1)].Value = item.wCurrCode == "" ? Lang.txtTotalRateHKD : item.wCurrCName;
                _ws.Cells["C" + (CurrRow + 1)].Value = item.wBAmount == 0 ? "-" : FormatDtlAmountDisplay("Cash", (item.wBAmount ?? 0));
                _ws.Cells["E" + (CurrRow + 1)].Value = item.wCapitalAmt == 0 ? "-" : FormatDtlAmountDisplay("Cash", (item.wCapitalAmt ?? 0));
                _ws.Cells["F" + (CurrRow + 1)].Value = item.wCreditAmt == 0 ? "-" : FormatDtlAmountDisplay("Cash", (item.wCreditAmt ?? 0));
                _ws.Cells["G" + (CurrRow + 1)].Value = item.wMthInterestAmt == 0 ? "-" : FormatDtlAmountDisplay("Cash", (item.wMthInterestAmt ?? 0));
                _ws.Cells["H" + (CurrRow + 1)].Value = item.wHoldChipAmt == 0 ? "-" : FormatDtlAmountDisplay("Cash", (item.wHoldChipAmt ?? 0));
                _ws.Cells["I" + (CurrRow + 1)].Value = item.wIOUPenalty == 0 ? "-" : FormatDtlAmountDisplay("Cash", (item.wIOUPenalty ?? 0));

                //FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _ValueTextColor, _GridHdrTextColor,
                //500, HorizontalAlignmentStyle.Center);
                FormatFreeStyle(_ws, "A", CurrRow, _GridHeaderColor, _ValueTextColor, _ValueTextColor,
                480, HorizontalAlignmentStyle.Left, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700, MultipleBorders.Horizontal);

                FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _ValueTextColor, _GridHdrTextColor,
                480, HorizontalAlignmentStyle.Left, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700, MultipleBorders.Horizontal);

                FormatFreeStyle(_ws, "C", CurrRow, Color.White, _ValueTextColor, _ValueTextColor,
                480, HorizontalAlignmentStyle.Center, false, "", true, 2, 3, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);

                FormatFreeStyle(_ws, "E", CurrRow, Color.White, _ValueTextColor, _ValueTextColor,
                480, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);

                FormatFreeStyle(_ws, "F", CurrRow, Color.White, _ValueTextColor, _ValueTextColor,
                480, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);

                FormatFreeStyle(_ws, "G", CurrRow, Color.White, _ValueTextColor, _ValueTextColor,
                480, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);

                FormatFreeStyle(_ws, "H", CurrRow, Color.White, _ValueTextColor, _ValueTextColor,
                480, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);

                FormatFreeStyle(_ws, "I", CurrRow, Color.White, _ValueTextColor, _ValueTextColor,
                480, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);

                CurrRow++;
                _MDAssetrow++;
            }




            #endregion

            //資金流
            #region

            CurrRow += 3;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtCashFlow;
            FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 640);
            FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor,
               640, HorizontalAlignmentStyle.Left, false, "", true, 1, 7, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);

            _ws.Cells["I" + (CurrRow + 1)].Value = Lang.txtHKD + " | " + Lang.txtUnitM;
            FormatFreeStyle(_ws, "I", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor,
               400, HorizontalAlignmentStyle.Center);


            CurrRow++;
            FormatFreeStyle(_ws, "A", CurrRow, _GridHeaderColor, _GridHeaderColor, _SPTextColor,
               480, HorizontalAlignmentStyle.Left);
            FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _GridHeaderColor, _SPTextColor,
               480, HorizontalAlignmentStyle.Left);

            _ws.Cells["C" + (CurrRow + 1)].Value = String.Format("{0}-{1}", pMonth1.Year, pMonth1.Month);
            _ws.Cells["E" + (CurrRow + 1)].Value = String.Format("{0}-{1}", pMonth2.Year, pMonth2.Month);
            _ws.Cells["G" + (CurrRow + 1)].Value = String.Format("{0}-{1}", pMonth3.Year, pMonth3.Month);
            _ws.Cells["I" + (CurrRow + 1)].Value = Lang.txtHistoryCount;
            FormatFreeStyle(_ws, "C", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor,
               480, HorizontalAlignmentStyle.Center, false, "", true, 2, 3, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "E", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor,
               480, HorizontalAlignmentStyle.Center, false, "", true, 4, 5, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "G", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor,
               480, HorizontalAlignmentStyle.Center, false, "", true, 6, 7, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "I", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor,
               480, HorizontalAlignmentStyle.Center, false, "", false, 8, 9, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);


            CurrRow++;
            int _firstRow = CurrRow;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtChipCnt;
            _ws.Cells["C" + (CurrRow + 1)].Value = LstAgentFundFlow1.wChipCnt;
            _ws.Cells["E" + (CurrRow + 1)].Value = LstAgentFundFlow2.wChipCnt;
            _ws.Cells["G" + (CurrRow + 1)].Value = LstAgentFundFlow3.wChipCnt;
            _ws.Cells["I" + (CurrRow + 1)].Value = LstAgentFundFlowTotal.wChipCnt;
            // _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height + 200;

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtCSAmt;
            _ws.Cells["C" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow1.wCSAmt ?? 0));
            _ws.Cells["E" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow2.wCSAmt ?? 0));
            _ws.Cells["G" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow3.wCSAmt ?? 0));
            _ws.Cells["I" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlowTotal.wCSAmt ?? 0));
            //_ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height + 100;

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wCRAmt;
            _ws.Cells["C" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow1.wCRAmt ?? 0));
            _ws.Cells["E" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow2.wCRAmt ?? 0));
            _ws.Cells["G" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow3.wCRAmt ?? 0));
            _ws.Cells["I" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlowTotal.wCRAmt ?? 0));
            // _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height + 100;

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wTtlChip;
            _ws.Cells["C" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow1.wTtlChip ?? 0));
            _ws.Cells["E" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow2.wTtlChip ?? 0));
            _ws.Cells["G" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow3.wTtlChip ?? 0));
            _ws.Cells["I" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlowTotal.wTtlChip ?? 0));
            _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height + 100;

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wWINCSAmt;
            _ws.Cells["C" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow1.wWINCSAmt ?? 0));
            _ws.Cells["E" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow2.wWINCSAmt ?? 0));
            _ws.Cells["G" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow3.wWINCSAmt ?? 0));
            _ws.Cells["I" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlowTotal.wWINCSAmt ?? 0));

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wIOUCnt;
            _ws.Cells["C" + (CurrRow + 1)].Value = LstAgentFundFlow1.wIOUCnt;
            _ws.Cells["E" + (CurrRow + 1)].Value = LstAgentFundFlow2.wIOUCnt;
            _ws.Cells["G" + (CurrRow + 1)].Value = LstAgentFundFlow3.wIOUCnt;
            _ws.Cells["I" + (CurrRow + 1)].Value = LstAgentFundFlowTotal.wIOUCnt;
            _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height + 100;

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wIOUAmtM;
            _ws.Cells["C" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow1.wIOUAmt ?? 0));
            _ws.Cells["E" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow2.wIOUAmt ?? 0));
            _ws.Cells["G" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow3.wIOUAmt ?? 0));
            _ws.Cells["I" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlowTotal.wIOUAmt ?? 0));

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wRTNCnt;
            _ws.Cells["C" + (CurrRow + 1)].Value = LstAgentFundFlow1.wRTNCnt;
            _ws.Cells["E" + (CurrRow + 1)].Value = LstAgentFundFlow2.wRTNCnt;
            _ws.Cells["G" + (CurrRow + 1)].Value = LstAgentFundFlow3.wRTNCnt;
            _ws.Cells["I" + (CurrRow + 1)].Value = LstAgentFundFlowTotal.wRTNCnt;
            // _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height + 200;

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
            _ws.Cells["C" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow1.wRTNAmt ?? 0));
            _ws.Cells["E" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow2.wRTNAmt ?? 0));
            _ws.Cells["G" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow3.wRTNAmt ?? 0));
            _ws.Cells["I" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlowTotal.wRTNAmt ?? 0));

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wWINAmt;
            _ws.Cells["C" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow1.wWINAmt ?? 0))
                + " (" + GetPercent(LstAgentFundFlow1.wWINAmt, LstAgentFundFlow1.wRTNAmt) + ")";
            _ws.Cells["E" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow2.wWINAmt ?? 0))
                + " (" + GetPercent(LstAgentFundFlow2.wWINAmt, LstAgentFundFlow2.wRTNAmt) + ")";
            _ws.Cells["G" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow3.wWINAmt ?? 0))
                + " (" + GetPercent(LstAgentFundFlow3.wWINAmt, LstAgentFundFlow3.wRTNAmt) + ")";
            _ws.Cells["I" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlowTotal.wWINAmt ?? 0))
                + " (" + GetPercent(LstAgentFundFlowTotal.wWINAmt, LstAgentFundFlowTotal.wRTNAmt) + ")";

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wSTORECAmt;
            _ws.Cells["C" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow1.wSTORECAmt ?? 0))
                 + " (" + GetPercent(LstAgentFundFlow1.wSTORECAmt, LstAgentFundFlow1.wRTNAmt) + ")";
            _ws.Cells["E" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow2.wSTORECAmt ?? 0))
                + " (" + GetPercent(LstAgentFundFlow2.wSTORECAmt, LstAgentFundFlow2.wRTNAmt) + ")";
            _ws.Cells["G" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow3.wSTORECAmt ?? 0))
                + " (" + GetPercent(LstAgentFundFlow3.wSTORECAmt, LstAgentFundFlow3.wRTNAmt) + ")";
            _ws.Cells["I" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlowTotal.wSTORECAmt ?? 0))
                + " (" + GetPercent(LstAgentFundFlowTotal.wSTORECAmt, LstAgentFundFlowTotal.wRTNAmt) + ")";

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wOverdueAmt;
            _ws.Cells["C" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow1.wOverdueAmt ?? 0))
                + " (" + GetPercent(LstAgentFundFlow1.wOverdueAmt, ((LstAgentFundFlow1.wOverdueAmt ?? 0) + (LstAgentFundFlow1.wNonOverdueAmt ?? 0))) + ")";
            _ws.Cells["E" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow2.wOverdueAmt ?? 0))
                + " (" + GetPercent(LstAgentFundFlow2.wOverdueAmt, ((LstAgentFundFlow2.wOverdueAmt ?? 0) + (LstAgentFundFlow2.wNonOverdueAmt ?? 0))) + ")";
            _ws.Cells["G" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow3.wOverdueAmt ?? 0))
                + " (" + GetPercent(LstAgentFundFlow3.wOverdueAmt, ((LstAgentFundFlow3.wOverdueAmt ?? 0) + (LstAgentFundFlow3.wNonOverdueAmt ?? 0))) + ")";
            _ws.Cells["I" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlowTotal.wOverdueAmt ?? 0))
                + " (" + GetPercent(LstAgentFundFlowTotal.wOverdueAmt, ((LstAgentFundFlowTotal.wOverdueAmt ?? 0) + (LstAgentFundFlowTotal.wNonOverdueAmt ?? 0))) + ")";
            _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height + 150;

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wNonOverdueAmt;
            _ws.Cells["C" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow1.wNonOverdueAmt ?? 0))
                + " (" + GetPercent(LstAgentFundFlow1.wNonOverdueAmt, ((LstAgentFundFlow1.wOverdueAmt ?? 0) + (LstAgentFundFlow1.wNonOverdueAmt ?? 0))) + ")";
            _ws.Cells["E" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow2.wNonOverdueAmt ?? 0))
                + " (" + GetPercent(LstAgentFundFlow2.wNonOverdueAmt, ((LstAgentFundFlow2.wOverdueAmt ?? 0) + (LstAgentFundFlow2.wNonOverdueAmt ?? 0))) + ")";
            _ws.Cells["G" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow3.wNonOverdueAmt ?? 0))
                + " (" + GetPercent(LstAgentFundFlow3.wNonOverdueAmt, ((LstAgentFundFlow3.wOverdueAmt ?? 0) + (LstAgentFundFlow3.wNonOverdueAmt ?? 0))) + ")";
            _ws.Cells["I" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlowTotal.wNonOverdueAmt ?? 0))
                + " (" + GetPercent(LstAgentFundFlowTotal.wNonOverdueAmt, ((LstAgentFundFlowTotal.wOverdueAmt ?? 0) + (LstAgentFundFlowTotal.wNonOverdueAmt ?? 0))) + ")";
            _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height + 150;


            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wCreditTranCnt;
            _ws.Cells["C" + (CurrRow + 1)].Value = Convert.ToInt32(LstAgentFundFlow1.wCreditTranCnt) + Lang.txtNumberOfTimesShort;
            _ws.Cells["E" + (CurrRow + 1)].Value = Convert.ToInt32(LstAgentFundFlow2.wCreditTranCnt) + Lang.txtNumberOfTimesShort;
            _ws.Cells["G" + (CurrRow + 1)].Value = Convert.ToInt32(LstAgentFundFlow3.wCreditTranCnt) + Lang.txtNumberOfTimesShort;
            _ws.Cells["I" + (CurrRow + 1)].Value = Convert.ToInt32(LstAgentFundFlowTotal.wCreditTranCnt) + Lang.txtNumberOfTimesShort;
            _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height + 150;

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wTtlCreditAmtDiff;
            _ws.Cells["C" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow1.wTtlCreditAmtDiff ?? 0));
            _ws.Cells["E" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow2.wTtlCreditAmtDiff ?? 0));
            _ws.Cells["G" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow3.wTtlCreditAmtDiff ?? 0));
            _ws.Cells["I" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlowTotal.wTtlCreditAmtDiff ?? 0));
            //  _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height + 200;

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wCurTtlCreditAmt;
            _ws.Cells["C" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow1.wCurTtlCreditAmt ?? 0));
            _ws.Cells["E" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow2.wCurTtlCreditAmt ?? 0));
            _ws.Cells["G" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow3.wCurTtlCreditAmt ?? 0));
            _ws.Cells["I" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlowTotal.wCurTtlCreditAmt ?? 0));
            _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height + 150;

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wCreditTranPresetTtlAmt;
            _ws.Cells["C" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow1.wCreditTranPresetTtlAmt ?? 0));
            _ws.Cells["E" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow2.wCreditTranPresetTtlAmt ?? 0));
            _ws.Cells["G" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow3.wCreditTranPresetTtlAmt ?? 0));
            _ws.Cells["I" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlowTotal.wCreditTranPresetTtlAmt ?? 0));
            _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height + 150;

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wCreditTranPresetAmt;
            _ws.Cells["C" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow1.wCreditTranPresetAmt ?? 0));
            _ws.Cells["E" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow2.wCreditTranPresetAmt ?? 0));
            _ws.Cells["G" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow3.wCreditTranPresetAmt ?? 0));
            _ws.Cells["I" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlowTotal.wCreditTranPresetAmt ?? 0));
            _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height + 150;

            for (int i = _firstRow; i <= CurrRow; i++) {
                if (_ws.Cells["B" + (i + 1)].Value.ToString() == Lang.wSTORECAmt || _ws.Cells["B" + (i + 1)].Value.ToString() == Lang.wWINAmt) {
                    FormatFreeStyle(_ws, "A", i, _GridHeaderColor, _ValueTextColor, _SPTextColor, 500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                       UnderlineStyle.None, 400, MultipleBorders.Horizontal);

                    FormatFreeStyle(_ws, "B", i, _GridHeaderColor, _ValueTextColor, _SPTextColor,
                   480, HorizontalAlignmentStyle.Right, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                   UnderlineStyle.None, 700, MultipleBorders.Horizontal);

                } else {

                    FormatFreeStyle(_ws, "A", i, _GridHeaderColor, _ValueTextColor, _SPTextColor, 500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                       UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                    FormatFreeStyle(_ws, "B", i, _GridHeaderColor, _ValueTextColor, _GridHdrTextColor,
                   500, HorizontalAlignmentStyle.Left, false, "", false, 0, 0, true, VerticalAlignmentStyle.Center,
                   UnderlineStyle.None, 700, MultipleBorders.Horizontal);
                }

                FormatFreeStyle(_ws, "C", i, Color.White, _ValueTextColor, _ValueTextColor,
               480, HorizontalAlignmentStyle.Center, false, "", true, 2, 3, false, VerticalAlignmentStyle.Center,
               UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "E", i, Color.White, _ValueTextColor, _ValueTextColor,
               480, HorizontalAlignmentStyle.Center, false, "", true, 4, 5, false, VerticalAlignmentStyle.Center,
               UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "G", i, Color.White, _ValueTextColor, _ValueTextColor,
               480, HorizontalAlignmentStyle.Center, false, "", true, 6, 7, false, VerticalAlignmentStyle.Center,
               UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "I", i, Color.White, _ValueTextColor, _ValueTextColor,
               480, HorizontalAlignmentStyle.Center, false, "", false, 8, 9, false, VerticalAlignmentStyle.Center,
               UnderlineStyle.None, 400, MultipleBorders.Horizontal);


            }
            #endregion



        }



        private void GenSection5(string pPrintDate, string pShowSubLevel, string pRegion, ExcelWorksheet _ws, List<GetRptMDWinLossMthDtlResult> AllLstMDDtl) {
            int CurrRow = 0;
            string _SubTitle = "";
            int yearCount = 0;

            List<GetRptMDWinLossMthDtl_ByYearResult> LstMDDtl = new List<GetRptMDWinLossMthDtl_ByYearResult>();

            // Get All Year
            List<string> _YearLst = AllLstMDDtl.Select(s => s.wYearMth.Substring(0, 4)).Distinct().OrderByDescending(o => o).ToList();

            Color _TitleBackColor = Color.FromArgb(52, 123, 204);
            Color _SubTitleColor = Color.FromArgb(193, 213, 235);
            Color _GridHeaderColor = Color.FromArgb(225, 239, 255);
            Color _GridHdrTextColor = Color.FromArgb(75, 70, 63);
            Color _ValueTextColor = Color.FromArgb(168, 168, 168);
            _ws.Columns[0].Width = 200;
            _ws.Columns[1].Width = 6500;

            _ws.Columns[2].Width = 8500;

            _ws.Columns[3].Width = 8500;

            _ws.Columns[4].Width = 5500;
            _ws.Columns[5].Width = 3500;

            _ws.Columns[6].Width = 5500;
            _ws.Columns[7].Width = 3500;

            _ws.Columns[8].Width = 6500;


            _ws.Cells["E1"].Value = Lang.typeCRMDASH_AGENTACHIEVE_Core;
            _ws.Cells["I1"].Value = pUpdBy + Environment.NewLine + pPrintDate;
            FormatFreeStyle(_ws, "A", 0, _TitleBackColor, _TitleBackColor, Color.White, 640, HorizontalAlignmentStyle.Center,
              true, "H");
            FormatFreeStyle(_ws, "E", 0, _TitleBackColor, _TitleBackColor, Color.White, 640, HorizontalAlignmentStyle.Center,
              false, "", true, 4, 5, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "I", 0, _TitleBackColor, _TitleBackColor, Color.White, 320, HorizontalAlignmentStyle.Right);

            _ws.NamedRanges.SetPrintTitles(_ws.Rows[0], 1);

            //資訊
            #region
            CurrRow += 2;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtInformation;
            _ws.Cells["C" + (CurrRow + 1)].Value = "A + B + " + Lang.global_txtShortenOperation + " + " + Lang.txtCRMForeign + pShowSubLevel + pRegion;
            _ws.Cells["I" + (CurrRow + 1)].Value = Lang.txtHKD + " | " + Lang.txtUnitM; ;
            FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500);
            FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "C", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 2, 7, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "I", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 320, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);

            yearCount = 0;
            foreach (var _year in _YearLst) {
                if (yearCount == 2) {
                    CurrRow++;
                    _ws.HorizontalPageBreaks.Add(CurrRow);
                    CurrRow++;
                    _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtInformation;
                    _ws.Cells["C" + (CurrRow + 1)].Value = "A + B + " + Lang.global_txtShortenOperation + " + " + Lang.txtCRMForeign + pShowSubLevel + pRegion;
                    _ws.Cells["I" + (CurrRow + 1)].Value = Lang.txtHKD + " | " + Lang.txtUnitM; ;
                    FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500);
                    FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                    FormatFreeStyle(_ws, "C", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 2, 7, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                    FormatFreeStyle(_ws, "I", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 320, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);

                    yearCount = 0;

                }
                LstMDDtl = AllLstMDDtl.Where(m => m.wYearMth.Contains(_year)).Select(s => s.CastWithPropertyNames<GetRptMDWinLossMthDtl_ByYearResult>()).ToList();
                CurrRow++;
                _ws.Cells["B" + (CurrRow + 1)].Value = _year;
                _ws.Cells["C" + (CurrRow + 1)].Value = Lang.txtPlaceCnt;
                _ws.Cells["D" + (CurrRow + 1)].Value = Lang.txtMaxCustCapital;
                _ws.Cells["E" + (CurrRow + 1)].Value = Lang.txtOverDue;
                _ws.Cells["F" + (CurrRow + 1)].Value = Lang.txtWinCReturnM;
                _ws.Cells["H" + (CurrRow + 1)].Value = Lang.txtCashChipCardReturnM;
                FormatFreeStyle(_ws, "A", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleBackColor, 500);
                FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleBackColor,
                  500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "C", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor,
                  500, HorizontalAlignmentStyle.Center, true, "E", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "F", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", true, 5, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "H", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", true, 7, 8, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);


                CurrRow++;
                for (int i = 0; i < 12; i++) {
                    CurrRow++;
                    string MthValue = String.Format("{0}{1}", i + 1, Lang.global_txtMonth);
                    string YearMth_Text = String.Format("{0}{1}", _year, GetMthText(i + 1));
                    GetMDWinDTLResult _rst = GetDtlAmountValue(LstMDDtl, "I", YearMth_Text);
                    SetDtlValueToCell(_ws, CurrRow, "I", MthValue, _rst);

                    FormatFreeStyle(_ws, "A", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _GridHdrTextColor,
                      500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                       UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                    FormatFreeStyle(_ws, "B", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _GridHdrTextColor,
                      500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                       UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                    FormatFreeStyle(_ws, "C", CurrRow - 1, Color.White, _ValueTextColor, _ValueTextColor,
                      500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                       UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                    FormatFreeStyle(_ws, "D", CurrRow - 1, Color.White, _ValueTextColor, _ValueTextColor,
                      500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                       UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                    FormatFreeStyle(_ws, "E", CurrRow - 1, Color.White, _ValueTextColor, _ValueTextColor,
                      500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                       UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                    FormatFreeStyle(_ws, "F", CurrRow - 1, Color.White, _ValueTextColor, _ValueTextColor,
                    500, HorizontalAlignmentStyle.Center, false, "", true, 5, 6, false, VerticalAlignmentStyle.Center,
                       UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                    FormatFreeStyle(_ws, "H", CurrRow - 1, Color.White, _ValueTextColor, _ValueTextColor,
                      500, HorizontalAlignmentStyle.Center, false, "", true, 7, 8, false, VerticalAlignmentStyle.Center,
                       UnderlineStyle.None, 400, MultipleBorders.Horizontal);

                    _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height + 480;

                }

                CurrRow++;
                SetDtlValueToCell(_ws, CurrRow, "I", Lang.global_AnnualResults, GetTotalAmount(LstMDDtl, _year.ToString(), "I"));
                FormatFreeStyle(_ws, "A", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _GridHdrTextColor,
                    500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                     UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "B", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _GridHdrTextColor,
                    500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                     UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "C", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _ValueTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                   UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "D", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _ValueTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                   UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "E", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _ValueTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                   UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "F", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _ValueTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", true, 5, 6, false, VerticalAlignmentStyle.Center,
                     UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "H", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _ValueTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", true, 7, 8, false, VerticalAlignmentStyle.Center,
                   UnderlineStyle.None, 400, MultipleBorders.Horizontal);

                _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height + 480;

                yearCount++;
            }

            #endregion


            //A
            #region
            CurrRow++;
            _ws.HorizontalPageBreaks.Add(CurrRow);

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtANumber;
            _ws.Cells["C" + (CurrRow + 1)].Value = pShowSubLevel + pRegion;
            _ws.Cells["I" + (CurrRow + 1)].Value = Lang.txtHKD + " | " + Lang.txtUnitM; ;
            FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500, HorizontalAlignmentStyle.Center);
            FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "C", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 2, 7, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "I", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 320, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);

            yearCount = 0;
            foreach (var _year in _YearLst) {
                if (yearCount == 2) {
                    CurrRow++;
                    _ws.HorizontalPageBreaks.Add(CurrRow);
                    yearCount = 0;
                    CurrRow++;
                    _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtANumber;
                    _ws.Cells["C" + (CurrRow + 1)].Value = pShowSubLevel + pRegion;
                    _ws.Cells["I" + (CurrRow + 1)].Value = Lang.txtHKD + " | " + Lang.txtUnitM; ;
                    FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500, HorizontalAlignmentStyle.Center);
                    FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                    FormatFreeStyle(_ws, "C", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 2, 7, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                    FormatFreeStyle(_ws, "I", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 320, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                }
                LstMDDtl = AllLstMDDtl.Where(m => m.wYearMth.Contains(_year)).Select(s => s.CastWithPropertyNames<GetRptMDWinLossMthDtl_ByYearResult>()).ToList();

                CurrRow++;
                _ws.Cells["B" + (CurrRow + 1)].Value = _year.ToString();
                _ws.Cells["C" + (CurrRow + 1)].Value = Lang.txtRollingWithCash;
                _ws.Cells["D" + (CurrRow + 1)].Value = "Marker" + Lang.typeROLLINGDTL_Core;
                _ws.Cells["E" + (CurrRow + 1)].Value = Lang.txtRoll;
                _ws.Cells["G" + (CurrRow + 1)].Value = Lang.global_txtWinLoss;
                _ws.Cells["I" + (CurrRow + 1)].Value = Lang.global_WinLossPercertage;
                FormatFreeStyle(_ws, "A", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleBackColor,
                                  500);
                FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleBackColor,
                  500, HorizontalAlignmentStyle.Center, true, "D", false, 0, 0, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "C", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor,
                  500, HorizontalAlignmentStyle.Center, true, "D", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "E", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", true, 4, 5, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "G", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", true, 6, 7, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "I", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);

                CurrRow++;
                for (int i = 0; i < 12; i++) {
                    CurrRow++;

                    string MthValue = String.Format("{0}{1}", i + 1, Lang.global_txtMonth);
                    string YearMth_Text = String.Format("{0}{1}", _year, GetMthText(i + 1));
                    GetMDWinDTLResult _rst = GetDtlAmountValue(LstMDDtl, "A", YearMth_Text);
                    SetDtlValueToCell(_ws, CurrRow, "A", MthValue, _rst);
                    FormatFreeStyle(_ws, "A", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _GridHdrTextColor, 500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                       UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                    FormatFreeStyle(_ws, "B", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _GridHdrTextColor,
                      500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                       UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                    FormatFreeStyle(_ws, "C", CurrRow - 1, Color.White, _ValueTextColor, _ValueTextColor,
                      500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                       UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                    FormatFreeStyle(_ws, "D", CurrRow - 1, Color.White, _ValueTextColor, _ValueTextColor,
                     500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                      UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                    FormatFreeStyle(_ws, "E", CurrRow - 1, Color.White, _ValueTextColor, _ValueTextColor,
                500, HorizontalAlignmentStyle.Center, false, "", true, 4, 5, false, VerticalAlignmentStyle.Center,
                       UnderlineStyle.None, 400, MultipleBorders.Horizontal);


                    FormatFreeStyle(_ws, "G", CurrRow - 1, Color.White, _ValueTextColor, _rst.wWinLoss < 0 ? Color.Red : _ValueTextColor,
                      500, HorizontalAlignmentStyle.Center, false, "", true, 6, 7, false, VerticalAlignmentStyle.Center,
                       UnderlineStyle.None, 400, MultipleBorders.Horizontal);

                    decimal _WinLossPercert = _rst.wRolling != 0 && _rst.wWinLoss != 0 ? ((_rst.wWinLoss / _rst.wRolling) * -100) : 0;

                    FormatFreeStyle(_ws, "I", CurrRow - 1, Color.White, _ValueTextColor, _WinLossPercert < 0 ? Color.Red : _ValueTextColor,
                      500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                       UnderlineStyle.None, 400, MultipleBorders.Horizontal);

                    _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height + 480;
                }

                CurrRow++;


                GetMDWinDTLResult _TotalRst = GetTotalAmount(LstMDDtl, _year.ToString(), "A");
                SetDtlValueToCell(_ws, CurrRow, "A", Lang.global_AnnualResults, _TotalRst);
                FormatFreeStyle(_ws, "A", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _GridHdrTextColor,
                   500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                    UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "B", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _GridHdrTextColor,
                   500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                    UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "C", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _ValueTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                   UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "D", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _ValueTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                   UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "E", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _ValueTextColor,
               500, HorizontalAlignmentStyle.Center, false, "", true, 4, 5, false, VerticalAlignmentStyle.Center,
                      UnderlineStyle.None, 400, MultipleBorders.Horizontal);


                decimal _TotalWinLossPercert = _TotalRst.wRolling != 0 && _TotalRst.wWinLoss != 0 ? ((_TotalRst.wWinLoss / _TotalRst.wRolling) * -100) : 0;

                FormatFreeStyle(_ws, "G", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _TotalRst.wWinLoss < 0 ? Color.Red : _ValueTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", true, 6, 7, false, VerticalAlignmentStyle.Center,
                   UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "I", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _TotalWinLossPercert < 0 ? Color.Red : _ValueTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                   UnderlineStyle.None, 400, MultipleBorders.Horizontal);

                _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height + 480;

                yearCount++;
            }

            #endregion

            //B
            #region
            CurrRow++;
            _ws.HorizontalPageBreaks.Add(CurrRow);

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtBNumber;
            _ws.Cells["C" + (CurrRow + 1)].Value = pShowSubLevel + pRegion;
            _ws.Cells["I" + (CurrRow + 1)].Value = Lang.txtHKD + " | " + Lang.txtUnitM; ;
            FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500, HorizontalAlignmentStyle.Center);
            FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "C", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 2, 7, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "I", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 320, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);

            yearCount = 0;
            foreach (var _year in _YearLst) {
                if (yearCount == 2) {
                    CurrRow++;
                    _ws.HorizontalPageBreaks.Add(CurrRow);
                    CurrRow++;
                    _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtBNumber;
                    _ws.Cells["C" + (CurrRow + 1)].Value = pShowSubLevel + pRegion;
                    _ws.Cells["I" + (CurrRow + 1)].Value = Lang.txtHKD + " | " + Lang.txtUnitM; ;
                    FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500, HorizontalAlignmentStyle.Center);
                    FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                    FormatFreeStyle(_ws, "C", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 2, 7, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                    FormatFreeStyle(_ws, "I", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 320, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);

                    yearCount = 0;
                }
                LstMDDtl = AllLstMDDtl.Where(m => m.wYearMth.Contains(_year)).Select(s => s.CastWithPropertyNames<GetRptMDWinLossMthDtl_ByYearResult>()).ToList();
                CurrRow++;
                _ws.Cells["B" + (CurrRow + 1)].Value = _year.ToString();
                _ws.Cells["C" + (CurrRow + 1)].Value = Lang.txtRollingWithCash;
                _ws.Cells["D" + (CurrRow + 1)].Value = "Marker" + Lang.typeROLLINGDTL_Core;
                _ws.Cells["E" + (CurrRow + 1)].Value = Lang.txtTotalRolling;
                _ws.Cells["G" + (CurrRow + 1)].Value = Lang.txtWinLoss;
                _ws.Cells["I" + (CurrRow + 1)].Value = Lang.txtWinLossRatio;

                FormatFreeStyle(_ws, "A", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleBackColor,
                  500);
                FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleBackColor,
                  500, HorizontalAlignmentStyle.Center, true, "D", false, 0, 0, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "C", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor,
                  500, HorizontalAlignmentStyle.Center, true, "D", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "E", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", true, 4, 5, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "G", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", true, 6, 7, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "I", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);

                CurrRow++;
                for (int i = 0; i < 12; i++) {
                    CurrRow++;

                    string MthValue = String.Format("{0}{1}", i + 1, Lang.global_txtMonth);
                    string YearMth_Text = String.Format("{0}{1}", _year, GetMthText(i + 1));

                    GetMDWinDTLResult _rst = GetDtlAmountValue(LstMDDtl, "B", YearMth_Text);
                    SetDtlValueToCell(_ws, CurrRow, "B", MthValue, _rst);


                    FormatFreeStyle(_ws, "A", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _GridHdrTextColor, 500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                       UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                    FormatFreeStyle(_ws, "B", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _GridHdrTextColor,
                      500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                       UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                    FormatFreeStyle(_ws, "C", CurrRow - 1, Color.White, _ValueTextColor, _ValueTextColor,
                      500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                       UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                    FormatFreeStyle(_ws, "D", CurrRow - 1, Color.White, _ValueTextColor, _ValueTextColor,
                     500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                      UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                    FormatFreeStyle(_ws, "E", CurrRow - 1, Color.White, _ValueTextColor, _ValueTextColor,
                500, HorizontalAlignmentStyle.Center, false, "", true, 4, 5, false, VerticalAlignmentStyle.Center,
                       UnderlineStyle.None, 400, MultipleBorders.Horizontal);

                    decimal _WinLossPercert = _rst.wRolling != 0 && _rst.wWinLoss != 0 ? ((_rst.wWinLoss / _rst.wRolling) * -100) : 0;

                    FormatFreeStyle(_ws, "G", CurrRow - 1, Color.White, _ValueTextColor, _rst.wWinLoss < 0 ? Color.Red : _ValueTextColor,
                      500, HorizontalAlignmentStyle.Center, false, "", true, 6, 7, false, VerticalAlignmentStyle.Center,
                       UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                    FormatFreeStyle(_ws, "I", CurrRow - 1, Color.White, _ValueTextColor, _WinLossPercert < 0 ? Color.Red : _ValueTextColor,
                      500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                       UnderlineStyle.None, 400, MultipleBorders.Horizontal);

                    _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height + 480;
                }

                GetMDWinDTLResult _TotalRst = GetTotalAmount(LstMDDtl, _year.ToString(), "B");

                SetDtlValueToCell(_ws, CurrRow, "B", Lang.global_AnnualResults, _TotalRst);
                FormatFreeStyle(_ws, "B", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _GridHdrTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                   UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "C", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _ValueTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                   UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "D", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _ValueTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                   UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "E", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _ValueTextColor,
               500, HorizontalAlignmentStyle.Center, false, "", true, 4, 5, false, VerticalAlignmentStyle.Center,
                      UnderlineStyle.None, 400, MultipleBorders.Horizontal);

                decimal _TotalWinLossPercert = _TotalRst.wRolling != 0 && _TotalRst.wWinLoss != 0 ? ((_TotalRst.wWinLoss / _TotalRst.wRolling) * -100) : 0;

                FormatFreeStyle(_ws, "G", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _TotalRst.wWinLoss < 0 ? Color.Red : _ValueTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", true, 6, 7, false, VerticalAlignmentStyle.Center,
                   UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "I", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _TotalWinLossPercert < 0 ? Color.Red : _ValueTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                   UnderlineStyle.None, 400, MultipleBorders.Horizontal);

                _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height + 480;


                yearCount++;
            }

            #endregion

            //營
            #region
            CurrRow++;
            _ws.HorizontalPageBreaks.Add(CurrRow);

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtOperating;
            _ws.Cells["C" + (CurrRow + 1)].Value = pShowSubLevel + pRegion;
            _ws.Cells["I" + (CurrRow + 1)].Value = Lang.txtHKD + " | " + Lang.txtUnitM; ;
            FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500);
            FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "C", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 2, 7, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "I", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 320, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);

            yearCount = 0;
            foreach (var _year in _YearLst) {
                if (yearCount == 2) {
                    CurrRow++;
                    _ws.HorizontalPageBreaks.Add(CurrRow);
                    CurrRow++;
                    _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtOperating;
                    _ws.Cells["C" + (CurrRow + 1)].Value = pShowSubLevel + pRegion;
                    _ws.Cells["I" + (CurrRow + 1)].Value = Lang.txtHKD + " | " + Lang.txtUnitM; ;
                    FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500);
                    FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                    FormatFreeStyle(_ws, "C", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 2, 7, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                    FormatFreeStyle(_ws, "I", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 320, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);

                    yearCount = 0;
                }
                LstMDDtl = AllLstMDDtl.Where(m => m.wYearMth.Contains(_year)).Select(s => s.CastWithPropertyNames<GetRptMDWinLossMthDtl_ByYearResult>()).ToList();
                CurrRow++;
                _ws.Cells["B" + (CurrRow + 1)].Value = _year.ToString();
                _ws.Cells["C" + (CurrRow + 1)].Value = Lang.global_txtShowAgentSummaryCompRoll;
                _ws.Cells["F" + (CurrRow + 1)].Value = Lang.global_txtWinLoss;
                _ws.Cells["H" + (CurrRow + 1)].Value = Lang.txtWinLossRatio;
                FormatFreeStyle(_ws, "A", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleBackColor,
                 500, HorizontalAlignmentStyle.Center, false, "", false, 2, 4, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleBackColor,
                  500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "C", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", true, 2, 3, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "F", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", true, 4, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "H", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", true, 7, 8, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);


                CurrRow++;
                for (int i = 0; i < 12; i++) {
                    CurrRow++;
                    Color _rowMthColor = Color.FromArgb(242, 242, 242);
                    Color _rowColor = i % 2 == 0 ? Color.FromArgb(235, 241, 222) : Color.White;
                    string MthValue = String.Format("{0}{1}", i + 1, Lang.global_txtMonth);
                    string YearMth_Text = String.Format("{0}{1}", _year, GetMthText(i + 1));

                    GetMDWinDTLResult _rst = GetDtlAmountValue(LstMDDtl, "Y", YearMth_Text);
                    SetDtlValueToCell(_ws, CurrRow, "Y", MthValue, _rst);

                    FormatFreeStyle(_ws, "A", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _GridHdrTextColor,
                     500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                      UnderlineStyle.None, 400, MultipleBorders.Horizontal);

                    FormatFreeStyle(_ws, "B", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _GridHdrTextColor,
                500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                 UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                    FormatFreeStyle(_ws, "C", CurrRow - 1, Color.White, _ValueTextColor, _ValueTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", true, 2, 3, false, VerticalAlignmentStyle.Center,
                   UnderlineStyle.None, 400, MultipleBorders.Horizontal);


                    decimal _WinLossPercert = _rst.wRolling != 0 && _rst.wWinLoss != 0 ? ((_rst.wWinLoss / _rst.wRolling) * -100) : 0;

                    FormatFreeStyle(_ws, "F", CurrRow - 1, Color.White, _ValueTextColor, _rst.wWinLoss < 0 ? Color.Red : _ValueTextColor,
                      500, HorizontalAlignmentStyle.Center, false, "", true, 4, 6, false, VerticalAlignmentStyle.Center,
                   UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                    FormatFreeStyle(_ws, "H", CurrRow - 1, Color.White, _ValueTextColor, _WinLossPercert < 0 ? Color.Red : _ValueTextColor,
                      500, HorizontalAlignmentStyle.Center, false, "", true, 7, 8, false, VerticalAlignmentStyle.Center,
                   UnderlineStyle.None, 400, MultipleBorders.Horizontal);

                    _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height + 480;
                }

                CurrRow++;
                GetMDWinDTLResult _TotalRst = GetTotalAmount(LstMDDtl, _year.ToString(), "Y");
                SetDtlValueToCell(_ws, CurrRow, "Y", Lang.global_AnnualResults, _TotalRst);


                FormatFreeStyle(_ws, "A", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _GridHdrTextColor,
               500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "B", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _GridHdrTextColor,
                500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                 UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "C", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _ValueTextColor,
                 500, HorizontalAlignmentStyle.Center, false, "", true, 2, 3, false, VerticalAlignmentStyle.Center,
                   UnderlineStyle.None, 400, MultipleBorders.Horizontal);

                decimal _TotalWinLossPercert = _TotalRst.wRolling != 0 && _TotalRst.wWinLoss != 0 ? ((_TotalRst.wWinLoss / _TotalRst.wRolling) * -100) : 0;
                FormatFreeStyle(_ws, "F", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _TotalRst.wWinLoss < 0 ? Color.Red : _ValueTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", true, 4, 6, false, VerticalAlignmentStyle.Center,
                   UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "H", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _TotalWinLossPercert < 0 ? Color.Red : _ValueTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", true, 7, 8, false, VerticalAlignmentStyle.Center,
                   UnderlineStyle.None, 400, MultipleBorders.Horizontal);

                _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height + 480;

                yearCount++;
            }

            #endregion


            //海
            #region
            CurrRow++;
            _ws.HorizontalPageBreaks.Add(CurrRow);

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.global_txtForeign;
            _ws.Cells["C" + (CurrRow + 1)].Value = pShowSubLevel + pRegion;
            _ws.Cells["I" + (CurrRow + 1)].Value = Lang.txtHKD + " | " + Lang.txtUnitM; ;
            FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500);
            FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "C", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 2, 7, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "I", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 320, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);

            yearCount = 0;
            foreach (var _year in _YearLst) {
                if (yearCount == 2) {
                    CurrRow++;
                    _ws.HorizontalPageBreaks.Add(CurrRow);
                    CurrRow++;
                    _ws.Cells["B" + (CurrRow + 1)].Value = Lang.global_txtForeign;
                    _ws.Cells["C" + (CurrRow + 1)].Value = pShowSubLevel + pRegion;
                    _ws.Cells["I" + (CurrRow + 1)].Value = Lang.txtHKD + " | " + Lang.txtUnitM; ;
                    FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500);
                    FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                    FormatFreeStyle(_ws, "C", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 2, 7, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                    FormatFreeStyle(_ws, "I", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 320, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);

                    yearCount = 0;
                }
                LstMDDtl = AllLstMDDtl.Where(m => m.wYearMth.Contains(_year)).Select(s => s.CastWithPropertyNames<GetRptMDWinLossMthDtl_ByYearResult>()).ToList();
                CurrRow++;
                _ws.Cells["B" + (CurrRow + 1)].Value = _year.ToString();
                _ws.Cells["C" + (CurrRow + 1)].Value = Lang.global_txtShowAgentSummaryCompRoll;
                _ws.Cells["F" + (CurrRow + 1)].Value = Lang.global_txtWinLoss;
                _ws.Cells["H" + (CurrRow + 1)].Value = Lang.txtWinLossRatio;
                FormatFreeStyle(_ws, "A", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleBackColor,
                500, HorizontalAlignmentStyle.Center, false, "", false, 2, 4, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleBackColor,
                  500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "C", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", true, 2, 3, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "F", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", true, 4, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "H", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", true, 7, 8, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);


                CurrRow++;
                for (int i = 0; i < 12; i++) {
                    CurrRow++;
                    Color _rowMthColor = Color.FromArgb(242, 242, 242);
                    Color _rowColor = i % 2 == 0 ? Color.FromArgb(235, 241, 222) : Color.White;
                    string MthValue = String.Format("{0}{1}", i + 1, Lang.global_txtMonth);
                    string YearMth_Text = String.Format("{0}{1}", _year, GetMthText(i + 1));

                    GetMDWinDTLResult _Rst = GetDtlAmountValue(LstMDDtl, "F", YearMth_Text);
                    SetDtlValueToCell(_ws, CurrRow, "F", MthValue, _Rst);

                    FormatFreeStyle(_ws, "A", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _GridHdrTextColor,
                500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                 UnderlineStyle.None, 400, MultipleBorders.Horizontal);

                    FormatFreeStyle(_ws, "B", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _GridHdrTextColor,
                500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                 UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                    FormatFreeStyle(_ws, "C", CurrRow - 1, Color.White, _ValueTextColor, _ValueTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", true, 2, 3, false, VerticalAlignmentStyle.Center,
                   UnderlineStyle.None, 400, MultipleBorders.Horizontal);

                    decimal _WinLossPercert = _Rst.wRolling != 0 && _Rst.wWinLoss != 0 ? ((_Rst.wWinLoss / _Rst.wRolling) * -100) : 0;

                    FormatFreeStyle(_ws, "F", CurrRow - 1, Color.White, _ValueTextColor, _Rst.wWinLoss < 0 ? Color.Red : _ValueTextColor,
                      500, HorizontalAlignmentStyle.Center, false, "", true, 4, 6, false, VerticalAlignmentStyle.Center,
                   UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                    FormatFreeStyle(_ws, "H", CurrRow - 1, Color.White, _ValueTextColor, _WinLossPercert < 0 ? Color.Red : _ValueTextColor,
                      500, HorizontalAlignmentStyle.Center, false, "", true, 7, 8, false, VerticalAlignmentStyle.Center,
                   UnderlineStyle.None, 400, MultipleBorders.Horizontal);

                    _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height + 480;
                }

                CurrRow++;
                GetMDWinDTLResult _TotalRst = GetTotalAmount(LstMDDtl, _year.ToString(), "F");
                SetDtlValueToCell(_ws, CurrRow, "F", Lang.global_AnnualResults, _TotalRst);

                FormatFreeStyle(_ws, "A", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _GridHdrTextColor,
                500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                 UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "B", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _GridHdrTextColor,
                 500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                  UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "C", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _ValueTextColor,
                 500, HorizontalAlignmentStyle.Center, false, "", true, 2, 3, false, VerticalAlignmentStyle.Center,
                   UnderlineStyle.None, 400, MultipleBorders.Horizontal);

                decimal _TotalWinLossPercert = _TotalRst.wRolling != 0 && _TotalRst.wWinLoss != 0 ? ((_TotalRst.wWinLoss / _TotalRst.wRolling) * -100) : 0;

                FormatFreeStyle(_ws, "F", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _TotalRst.wWinLoss < 0 ? Color.Red : _ValueTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", true, 4, 6, false, VerticalAlignmentStyle.Center,
                   UnderlineStyle.None, 400, MultipleBorders.Horizontal);

                FormatFreeStyle(_ws, "H", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _TotalWinLossPercert < 0 ? Color.Red : _ValueTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", true, 7, 8, false, VerticalAlignmentStyle.Center,
                   UnderlineStyle.None, 400, MultipleBorders.Horizontal);

                _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height + 480;

                yearCount++;
            }

            #endregion



        }



        private void FormatFreeStyle(ExcelWorksheet ws, string pColumn, int pRow, Color pBackColor, Color pOutsideColor,
                    Color pTextColor, int pSize, HorizontalAlignmentStyle pHorizontalAlignmentStyle = HorizontalAlignmentStyle.Center, bool IsRange = false, string pToColumn = "",
                    bool pIsMerge = false, int pFromMerge = 0, int pToMerge = 0, bool IsWrapText = false, VerticalAlignmentStyle pVerticalAlignmentStyle = VerticalAlignmentStyle.Center,
                    UnderlineStyle pUnderlineStyle = UnderlineStyle.None, int pExcelFontWeight = ExcelFont.NormalWeight, MultipleBorders pMultipleBorders = MultipleBorders.Outside,
                    LineStyle pBorderStyle = LineStyle.Thin, string pFontName = "PingFangTC-Semibold") {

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
            ws.Cells[pColumn + (pRow + 1)].Style.Borders.SetBorders(pMultipleBorders, pOutsideColor, pBorderStyle);
            if (IsWrapText) ws.Rows[pRow].Height = ws.Rows[pRow].Height * 4;

        }

        private string FormatAgentInfoAmount(decimal pValue) {
            if (pValue != 0) {
                return (pValue / 10000).ToString(ConstantString.STR_TWO_FORMAT);
            }
            return "0";
        }

        private string GetMthText(int pMth) {
            string result = pMth.ToString();

            if (result.Length == 1) return String.Format("{0}{1}", 0, result);

            return result;
        }

        private void SetDtlValueToCell(ExcelWorksheet pWS, int pCurRow, string pType, string pMthColVal,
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
                    pWS.Cells["H" + pCurRow].Value = ReturnM;
                    break;
                case "A":
                    pWS.Cells["B" + pCurRow].Value = pMthColVal;
                    pWS.Cells["C" + pCurRow].Value = cash;
                    pWS.Cells["D" + pCurRow].Value = marker;
                    pWS.Cells["E" + pCurRow].Value = Rolling;
                    pWS.Cells["G" + pCurRow].Value = WinLoss;
                    pWS.Cells["I" + pCurRow].Value = WinLossPercert;
                    break;
                case "B":
                    //B Column
                    pWS.Cells["B" + pCurRow].Value = pMthColVal;
                    pWS.Cells["C" + pCurRow].Value = cash;
                    pWS.Cells["D" + pCurRow].Value = marker;
                    pWS.Cells["E" + pCurRow].Value = Rolling;
                    pWS.Cells["G" + pCurRow].Value = WinLoss;
                    pWS.Cells["I" + pCurRow].Value = WinLossPercert;
                    break;

                case "Y":
                    //Y Column
                    pWS.Cells["B" + pCurRow].Value = pMthColVal;
                    // pWS.Cells["W" + pCurRow].Value = cash;
                    //pWS.Cells["X" + pCurRow].Value = marker;
                    pWS.Cells["C" + pCurRow].Value = Rolling;
                    pWS.Cells["F" + pCurRow].Value = WinLoss;
                    pWS.Cells["H" + pCurRow].Value = WinLossPercert;
                    break;

                case "F":
                    //F Column
                    //pWS.Cells["AA" + pCurRow].Value = pMthColVal;
                    //  pWS.Cells["AD" + pCurRow].Value = cash;
                    //   pWS.Cells["AE" + pCurRow].Value = marker;
                    pWS.Cells["B" + pCurRow].Value = pMthColVal;
                    pWS.Cells["C" + pCurRow].Value = Rolling;
                    pWS.Cells["F" + pCurRow].Value = WinLoss;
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

        private GetMDWinDTLResult GetDtlAmountValue(List<GetRptMDWinLossMthDtl_ByYearResult> pLst,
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
                _rtn = (((pValue ?? 0) / (wTotalValue ?? 0)) * 100).ToString(ConstantString.STR_PERCENT_FORMAT_SHORT);

            return _rtn;
        }

        private void GetPieChart(List<GetRptMDWinLossInfo_AchieveChartResult> pLst, ExcelWorksheet _ws) {
            int _ColNum = 1;

            decimal? _total = pLst.Where(x => x.wGroupType == "Area").Sum(x => x.wAllRollingHKD);
            decimal? _totalCur = pLst.Where(x => x.wGroupType == "Area").Sum(x => x.wCurMthRollingHKD);

            foreach (var item in pLst.Where(x => x.wGroupType == "Area")) {

                _ws.Rows[0].Cells[_ColNum].Value = GetPieChartLabel(item.wGroupName, item.wAllRollingHKD, _total);
                if (_total > 0)
                    _ws.Rows[1].Cells[_ColNum].Value = item.wAllRollingHKD;
                _ws.Rows[2].Cells[_ColNum].Value = GetPieChartLabel(item.wGroupName, item.wCurMthRollingHKD, _totalCur);
                if (_totalCur > 0)
                    _ws.Rows[3].Cells[_ColNum].Value = item.wCurMthRollingHKD;
                _ColNum++;
            }


            _ColNum = 1;
            _total = pLst.Where(x => x.wGroupType == "Product").Sum(x => x.wAllRollingHKD);
            _totalCur = pLst.Where(x => x.wGroupType == "Product").Sum(x => x.wCurMthRollingHKD);
            foreach (var item in pLst.Where(x => x.wGroupType == "Product")) {

                _ws.Rows[4].Cells[_ColNum].Value = GetPieChartLabel(item.wGroupName, item.wAllRollingHKD, _total);
                if (_total > 0)
                    _ws.Rows[5].Cells[_ColNum].Value = item.wAllRollingHKD;
                _ws.Rows[6].Cells[_ColNum].Value = GetPieChartLabel(item.wGroupName, item.wCurMthRollingHKD, _totalCur);
                if (_totalCur > 0)
                    _ws.Rows[7].Cells[_ColNum].Value = item.wCurMthRollingHKD;
                _ColNum++;
            }

            _ColNum = 1;
            _total = pLst.Where(x => x.wGroupType == "AreaMacauProduct").Sum(x => x.wAllRollingHKD);
            _totalCur = pLst.Where(x => x.wGroupType == "AreaMacauProduct").Sum(x => x.wCurMthRollingHKD);
            foreach (var item in pLst.Where(x => x.wGroupType == "AreaMacauProduct")) {

                _ws.Rows[8].Cells[_ColNum].Value = GetPieChartLabel(item.wGroupName, item.wAllRollingHKD, _total);
                if (_total > 0)
                    _ws.Rows[9].Cells[_ColNum].Value = item.wAllRollingHKD;
                _ws.Rows[10].Cells[_ColNum].Value = GetPieChartLabel(item.wGroupName, item.wCurMthRollingHKD, _totalCur);
                if (_totalCur > 0)
                    _ws.Rows[11].Cells[_ColNum].Value = item.wCurMthRollingHKD;
                _ColNum++;
            }

            _ColNum = 1;
            _total = pLst.Where(x => x.wGroupType == "AreaManilaProduct").Sum(x => x.wAllRollingHKD);
            _totalCur = pLst.Where(x => x.wGroupType == "AreaManilaProduct").Sum(x => x.wCurMthRollingHKD);
            foreach (var item in pLst.Where(x => x.wGroupType == "AreaManilaProduct")) {

                _ws.Rows[12].Cells[_ColNum].Value = GetPieChartLabel(item.wGroupName, item.wAllRollingHKD, _total);
                if (_total > 0)
                    _ws.Rows[13].Cells[_ColNum].Value = item.wAllRollingHKD;
                _ws.Rows[14].Cells[_ColNum].Value = GetPieChartLabel(item.wGroupName, item.wCurMthRollingHKD, _totalCur);
                if (_totalCur > 0)
                    _ws.Rows[15].Cells[_ColNum].Value = item.wCurMthRollingHKD;
                _ColNum++;
            }

            _ColNum = 1;
            _total = pLst.Where(x => x.wGroupType == "AreaOversea").Sum(x => x.wAllRollingHKD);
            _totalCur = pLst.Where(x => x.wGroupType == "AreaOversea").Sum(x => x.wCurMthRollingHKD);
            foreach (var item in pLst.Where(x => x.wGroupType == "AreaOversea")) {

                _ws.Rows[16].Cells[_ColNum].Value = GetPieChartLabel(item.wGroupName, item.wAllRollingHKD, _total);
                if (_total > 0)
                    _ws.Rows[17].Cells[_ColNum].Value = item.wAllRollingHKD;
                _ws.Rows[18].Cells[_ColNum].Value = GetPieChartLabel(item.wGroupName, item.wCurMthRollingHKD, _totalCur);
                if (_totalCur > 0)
                    _ws.Rows[19].Cells[_ColNum].Value = item.wCurMthRollingHKD;
                _ColNum++;
            }

            _ColNum = 1;
            _total = pLst.Where(x => x.wGroupType == "AreaOverseaProduct").Sum(x => x.wAllRollingHKD);
            _totalCur = pLst.Where(x => x.wGroupType == "AreaOverseaProduct").Sum(x => x.wCurMthRollingHKD);
            foreach (var item in pLst.Where(x => x.wGroupType == "AreaOverseaProduct")) {

                _ws.Rows[20].Cells[_ColNum].Value = GetPieChartLabel(item.wGroupName, item.wAllRollingHKD, _total);
                if (_total > 0)
                    _ws.Rows[21].Cells[_ColNum].Value = item.wAllRollingHKD;
                _ws.Rows[22].Cells[_ColNum].Value = GetPieChartLabel(item.wGroupName, item.wCurMthRollingHKD, _totalCur);
                if (_totalCur > 0)
                    _ws.Rows[23].Cells[_ColNum].Value = item.wCurMthRollingHKD;
                _ColNum++;
            }

        }

        private string GetPieChartLabel(string pGroupName, decimal? pValue, decimal? pTotalValue) {
            string _rtn = "";

            _rtn = pGroupName + " "
                + (pTotalValue > 0 && pValue > 0 ? ((pValue ?? 0) / (pTotalValue ?? 0) * 100).ToString(ConstantString.STR_PERCENT_FORMAT_SHORT) : "0%")
                + Environment.NewLine
                + ((pValue ?? 0) / 10000).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT)
                + "(" + Lang.global_txt10k + ")";

            return _rtn;

        }





    }

}
