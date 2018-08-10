using DevExpress.Utils;
using DevExpress.XtraCharts;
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
using System.Drawing.Imaging;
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
            string pRequestFlag = __valCollect["pRequestFlag"];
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

                var _Task_GetAgentPreferenceAndInterestV2_Master = Task.Run(() => _info.SUNCRM_GetAgentPreferenceAndInterestV2_Master());
                var _Task_GetAgentPreferenceAndInterestV2_Details = Task.Run(() => _info.SUNCRM_GetAgentPreferenceAndInterestV2_Details(pAgentCodeIn));

                var _Task_GetRptMDComplaintNAdvice = Task.Run(() => _info.GetRptMDComplaintNAdvice(pAgentCodeIn));


                //System.Diagnostics.Debug.WriteLine("-------------------------------------Check Start DB");
                Task.WaitAll(_Task_WLInfo, _Task_Credit, _Task_AgentRelation, _Task_Credit, _Task_ALLMDDtl, /*_Task_MDDtl, _Task_MDDtl2,*/ _Task_MDLabel, _Task_ContactCount, _Task_ContactDtl, _Task_MDGift, _Task_SuggestCompAmt, _Task_MDAsset, _Task_MDLastCheckIn,
                    _Task_MDPoint, _Task_MDCreditHistory, _Task_AgentFundFlow1, _Task_AgentFundFlow2, _Task_AgentFundFlow3, _Task_AgentFundFlowTotal, _Task_AchieveChart, _Task_GetFolder, _Task_GetUsr, _Task_GetTeamFollow,
                    _Task_GetAgentPreferenceAndInterestV2_Master, _Task_GetAgentPreferenceAndInterestV2_Details, _Task_GetRptMDComplaintNAdvice);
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

                List<SUNCRM_GetAgentPreferenceAndInterestV2_MasterResult> LstGetAgentPreferenceAndInterestV2_Master = _Task_GetAgentPreferenceAndInterestV2_Master.Result;
                List<SUNCRM_GetAgentPreferenceAndInterestV2_DetailsResult> LstGetAgentPreferenceAndInterestV2_Details = _Task_GetAgentPreferenceAndInterestV2_Details.Result;

                List<List<AgentPreferenceAndInterestV2datasetModel>> LstGetAgentPreferenceAndInterestV2 = GetAgentPreferenceAndInterestV2(LstGetAgentPreferenceAndInterestV2_Master, LstGetAgentPreferenceAndInterestV2_Details);

                List<GetRptMDComplaintNAdviceResult> LsGetRptMDComplaintNAdvice = _Task_GetRptMDComplaintNAdvice.Result;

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

                    GenSection1(_PrintDate, pUpdBy, pYear, wPhoto, wBossPhoto, __excel.Worksheets["Profile"], LstMDInfo, LstAgentLabel, LstAgentRelation, LstTeamFollow);
                    __excel.Worksheets["Profile"].Name = Lang.global_txtAgentInfo;

                    GenInterest(_PrintDate, __excel.Worksheets["Interest"], LstGetAgentPreferenceAndInterestV2);
                    __excel.Worksheets["Interest"].Name = Lang.txtInterest;
                }

                if (pCreditFlag == "Y") {

                    GenSection3(_PrintDate, __excel.Worksheets["Credit"], LstMDInfo, LstMDCreditHistory);
                    __excel.Worksheets["Credit"].Name = Lang.RollSourceType_CREDIT;
                }

                if (pAssetsFlag == "Y") {

                    GenSection4(_PrintDate, DateTime.Now.AddMonths(-2), DateTime.Now.AddMonths(-1), DateTime.Now, __excel.Worksheets["CashFlow"], LstMDAsset, LstAgentFundFlow1, LstAgentFundFlow2, LstAgentFundFlow3, LstAgentFundFlowTotal);
                    __excel.Worksheets["CashFlow"].Name = Lang.txtAssetsRecord + " • " + Lang.txtCashFlow;
                }

                if (pProvideServiceFlag == "Y") {

                    GenSection2(_PrintDate, __excel.Worksheets["Contect"], LstContactCount, LstContactDtl, LstMDLastCheckIn, LstMDpoint);
                    __excel.Worksheets["Contect"].Name = Lang.typeCRMBAR_SCHEDULE_Core + " • " + Lang.txtCOMP + " • " + Lang.txtPoint;
                }

                if (pPerformanceFlag == "Y") {

                    //GenSection5(_PrintDate, pYear, DateTime.Now.AddYears(-1).Year.ToString(), _showsub, _region, __excel.Worksheets[3], LstMDDtl, LstMDDtl2);
                    GenSection5_1(_PrintDate, _showsub, _region, __excel.Worksheets["Achieve"], AllLstMDDtl);
                    __excel.Worksheets["Achieve"].Name = Lang.typeCRMDASH_AGENTACHIEVE_Core;



                    SetArchieveChart(LstAchieveChart, __excel.Worksheets["Chart"]);

                    __excel.Worksheets["Chart"].Cells["L1"].Value = _PrintDate;
                    __excel.Worksheets["Chart"].Name = Lang.txtArchiveChart;
                    //}
                    //else {
                    //    __excel.Worksheets["Sheet5"].Delete();
                    // }

                } else {
                    __excel.Worksheets["Chart"].Delete();
                }

                if (pRequestFlag == "Y") {

                    GenSectionComplainNAdvice(_PrintDate, _showsub, _region, __excel.Worksheets["Request"], LsGetRptMDComplaintNAdvice);
                    __excel.Worksheets["Request"].Name = Lang.txtComplain + " • " + Lang.txtComment + " • " + Lang.txtContect + " • " + Lang.typeCRMBAR_SCHEDULE_Core + " • " + Lang.txtCOMP + " • " + Lang.txtPoint;
                }

                // }

                SheetHeaderFooter headerFooter = new SheetHeaderFooter();

                foreach (var _sheet in __excel.Worksheets) {
                    _sheet.PrintOptions.FooterMargin = 0.2;
                    headerFooter = _sheet.HeadersFooters;

                    // "Page number" of "Number of pages"
                    headerFooter.FirstPage.Footer.RightSection.Append("Page ").Append(HeaderFooterFieldType.PageNumber).Append(" of ").Append(HeaderFooterFieldType.NumberOfPages).Append("  ");
                    headerFooter.DefaultPage.Footer = headerFooter.FirstPage.Footer;
                    headerFooter.ScaleWithDoc = false;
                }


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

            Color _GridHeaderColor_Eat = Color.FromArgb(217, 130, 201);
            Color _GridHeaderColor_Live = Color.FromArgb(229, 183, 93);
            Color _GridHeaderColor_Travel = Color.FromArgb(211, 91, 94);
            Color _GridHeaderColor_Brand = Color.FromArgb(110, 158, 58);
            Color _GridHeaderColor_Entertainment = Color.FromArgb(97, 199, 213);
            Color _GridHeaderColor_Personal = Color.FromArgb(228, 147, 148);

            _ws.Columns[0].Width = 500;

            _ws.Columns[1].Width = 3200;
            _ws.Columns[2].Width = 4800;

            _ws.Columns[3].Width = 200;
            _ws.Columns[4].Width = 4000;
            _ws.Columns[5].Width = 200;
            _ws.Columns[6].Width = 4000;
            _ws.Columns[7].Width = 200;
            _ws.Columns[8].Width = 4000;
            _ws.Columns[9].Width = 200;
            _ws.Columns[10].Width = 4000;
            _ws.Columns[11].Width = 200;
            _ws.Columns[12].Width = 3500;
            _ws.Columns[13].Width = 200;
            _ws.Columns[14].Width = 3500;
            _ws.Columns[15].Width = 200;
            _ws.Columns[16].Width = 3500;


            _ws.Cells["G1"].Value = Lang.global_txtAgentInfo;
            _ws.Cells["O1"].Value = pUpdBy + Environment.NewLine + pPrintDate;
            FormatFreeStyle(_ws, "A", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 480, HorizontalAlignmentStyle.Center,
             true, "N", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "A", 0, _TitleBackColor, _TitleBackColor, _TitleTextColor, 440, HorizontalAlignmentStyle.Center,
              false, "", true, 6, 10);
            FormatFreeStyle(_ws, "O", 0, _TitleBackColor, _TitleBackColor, _TitleTextColor, 280, HorizontalAlignmentStyle.Center, false, "", false, 14, 16);

            _ws.Cells["G1"].Row.Height = _ws.Cells["G1"].Row.Height + 800;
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
            _ws.Cells["B" + (CurrRow + 1)].Style.WrapText = true;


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
            FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 1, 2, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "E", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 4, 6);

            _ws.Cells["I" + (CurrRow + 1)].Value = Lang.txtAge;
            _ws.Cells["K" + (CurrRow + 1)].Value = LstMDInfo[0].wAge.ToString();
            FormatFreeStyle(_ws, "I", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 400, HorizontalAlignmentStyle.Right, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "K", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left);

            CurrRow += 2;


            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wAgentCreateDate;
            _ws.Cells["E" + (CurrRow + 1)].Value = (LstMDInfo[0].wCreateDate ?? DateTime.Now).ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY)
                + "(" + (DateTime.Now - LstMDInfo[0].wCreateDate.Value).TotalDays.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT) + Lang.wDay + ")";
            FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 1, 2, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "E", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 4, 8);

            CurrRow += 3;

            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtAgentCategories;
            FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 1, 2, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);

            int _labelRow = 0;

            if (LstAgentLabel.Count > 0) {
                int _labelCount = 1;

                foreach (GetRptMDLabelResult _label in LstAgentLabel) {
                    CellStyle _labelStyle = new CellStyle {
                        VerticalAlignment = VerticalAlignmentStyle.Center,
                        HorizontalAlignment = HorizontalAlignmentStyle.Center,
                    };

                    _labelStyle.FillPattern.SetPattern(FillPatternStyle.Solid, ColorTranslator.FromHtml(_label.wColorA), Color.Empty);
                    _labelStyle.Borders.SetBorders(MultipleBorders.Outside, Color.White, GemBox.Spreadsheet.LineStyle.Thin);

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
                        FormatFreeStyle(_ws, "B", CurrRow + 2, _TitleBackColor, _TitleBackColor, _TitleTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 1, 2, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);

                    } else {
                        _labelCount += 2;
                        FormatFreeStyle(_ws, "B", CurrRow + 4, _TitleBackColor, _TitleBackColor, _TitleTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 1, 2, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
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
            foreach (var item in LstTeamFollow.Where(a => a.wIsMainInCharge == 'Y')) {
                _ws.Cells["E" + (CurrRow + 1)].Value = item.wUsrCName + "  " + item.wTeamName + "  " + item.wDeptCName + " (" + Lang.txtMain + ")";
                FormatFreeStyle(_ws, "E", CurrRow, _TitleBackColor, Color.White, _ValueTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 4, 16, false,
                    VerticalAlignmentStyle.Center, UnderlineStyle.None, 440, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);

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

            CurrRow++;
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
            FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 1, 3, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
            FormatFreeStyle(_ws, "E", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 4, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
            FormatFreeStyle(_ws, "H", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 7, 11, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
            FormatFreeStyle(_ws, "M", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 12, 16, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
            if (LstMDInfo[0].wUplvlAgentLevel >= 3) {

                _ws.Cells["B" + (CurrRow + 1)].Value = LstMDInfo[0].wUplvlAgentCode_Display;
                _ws.Cells["E" + (CurrRow + 1)].Value = Share.Global.OptionLst.AgentIdentityDtlV2Lst.Options.Where(x => x.Key == LstMDInfo[0].wUplvlAgentIdentity).Select(x => x.Title).FirstOrDefault() ?? "";
                _ws.Cells["H" + (CurrRow + 1)].Value = !string.IsNullOrEmpty(LstMDInfo[0].wUplvlAgentCName) ? LstMDInfo[0].wUplvlAgentCName + " - (" + LstMDInfo[0].wUplvlAgentNickName + ")" : "";
                _ws.Cells["M" + (CurrRow + 1)].Value = !string.IsNullOrEmpty(LstMDInfo[0].wUplvlMDBossCName) ? LstMDInfo[0].wUplvlMDBossCName + " (-" + LstMDInfo[0].wUplvlMDBossNickName + ")" : "";
            }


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

            if (LstAgentRelation.Count > 0) {
                foreach (var item in LstAgentRelation) {
                    _ws.Cells["B" + (CurrRow + 1)].Value = item.wAgentCode_Display;
                    _ws.Cells["E" + (CurrRow + 1)].Value = Share.Global.OptionLst.AgentRelationTypeLst.Options.Where(x => x.Key == item.wRelation).Select(x => x.Title).FirstOrDefault() ?? "";
                    _ws.Cells["H" + (CurrRow + 1)].Value = item.wCName;
                    _ws.Cells["M" + (CurrRow + 1)].Value = !string.IsNullOrEmpty(item.wMDBossCName) ? item.wMDBossCName + " - (" + item.wMDBossNickName + ")" : "";
                    FormatFreeStyle(_ws, "A", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 1, 3, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                    FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 1, 3, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                    FormatFreeStyle(_ws, "E", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 4, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                    FormatFreeStyle(_ws, "H", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 7, 11, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                    FormatFreeStyle(_ws, "M", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 12, 16, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                    CurrRow++;
                }
            } else {
                FormatFreeStyle(_ws, "A", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 1, 3, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 1, 3, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                FormatFreeStyle(_ws, "E", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 4, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                FormatFreeStyle(_ws, "H", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 7, 11, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                FormatFreeStyle(_ws, "M", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 12, 16, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                CurrRow++;


            }


            //介紹人身份
            CurrRow++;
            int _RefererFirstRow = CurrRow;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wIntroducerCodeIn + Lang.global_txtAgent;
            _ws.Cells["E" + (CurrRow + 1)].Value = Lang.wIdentity;
            _ws.Cells["H" + (CurrRow + 1)].Value = Lang.txtAgentCName;
            _ws.Cells["M" + (CurrRow + 1)].Value = Lang.txtMDBossCName;
            FormatFreeStyle(_ws, "A", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 1, 3, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 1, 3, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "E", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 4, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "H", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 7, 11, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "M", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 12, 16, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            CurrRow++;


            if (string.IsNullOrEmpty(LstMDInfo[0].wIntroducer_Old) && string.IsNullOrEmpty(LstMDInfo[0].wIntroducer2_Old)) {
                FormatFreeStyle(_ws, "A", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 1, 3, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 1, 3, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                FormatFreeStyle(_ws, "E", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 4, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                FormatFreeStyle(_ws, "H", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 7, 11, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                FormatFreeStyle(_ws, "M", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 12, 16, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                CurrRow++;
            } else {


                if (!string.IsNullOrEmpty(LstMDInfo[0].wIntroducer_Old)) {
                    _ws.Cells["B" + (CurrRow + 1)].Value = LstMDInfo[0].wIntroducer_Old;
                    _ws.Cells["E" + (CurrRow + 1)].Value = Share.Global.OptionLst.AgentIdentityDtlV2Lst.Options.Where(x => x.Key == LstMDInfo[0].wIntroducer_Identity).Select(x => x.Title).FirstOrDefault() ?? "";
                    string name = LstMDInfo[0].wIntroducer_CName;
                    if (!string.IsNullOrEmpty(LstMDInfo[0].wIntroducer_NickName))
                        name += "(" + LstMDInfo[0].wIntroducer_NickName + ")";
                    _ws.Cells["H" + (CurrRow + 1)].Value = name;

                    string nickname = LstMDInfo[0].wIntroducer_MDBOSSCName;
                    if (!string.IsNullOrEmpty(LstMDInfo[0].wIntroducer_MDBOSSNickName))
                        nickname += "(" + LstMDInfo[0].wIntroducer_MDBOSSNickName + ")";
                    _ws.Cells["M" + (CurrRow + 1)].Value = nickname;

                    FormatFreeStyle(_ws, "A", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 1, 3, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                    FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 1, 3, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                    FormatFreeStyle(_ws, "E", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 4, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                    FormatFreeStyle(_ws, "H", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 7, 11, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                    FormatFreeStyle(_ws, "M", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 12, 16, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                    CurrRow++;
                }

                if (!string.IsNullOrEmpty(LstMDInfo[0].wIntroducer2_Old)) {
                    _ws.Cells["B" + (CurrRow + 1)].Value = LstMDInfo[0].wIntroducer2_Old;
                    _ws.Cells["E" + (CurrRow + 1)].Value = Share.Global.OptionLst.AgentIdentityDtlV2Lst.Options.Where(x => x.Key == LstMDInfo[0].wIntroducer2_Identity).Select(x => x.Title).FirstOrDefault() ?? "";
                    string name = LstMDInfo[0].wIntroducer2_CName;
                    if (!string.IsNullOrEmpty(LstMDInfo[0].wIntroducer2_NickName))
                        name += "(" + LstMDInfo[0].wIntroducer2_NickName + ")";
                    _ws.Cells["H" + (CurrRow + 1)].Value = name;

                    string nickname = LstMDInfo[0].wIntroducer2_MDBOSSCName;
                    if (!string.IsNullOrEmpty(LstMDInfo[0].wIntroducer2_MDBOSSNickName))
                        nickname += "(" + LstMDInfo[0].wIntroducer2_MDBOSSNickName + ")";
                    _ws.Cells["M" + (CurrRow + 1)].Value = nickname;

                    FormatFreeStyle(_ws, "A", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 1, 3, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                    FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 1, 3, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                    FormatFreeStyle(_ws, "E", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 4, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                    FormatFreeStyle(_ws, "H", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 7, 11, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                    FormatFreeStyle(_ws, "M", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 12, 16, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                    CurrRow++;

                }

            }

            #endregion


        }

        //interest
        private void GenInterest(string pPrintDate, ExcelWorksheet _ws, List<List<AgentPreferenceAndInterestV2datasetModel>> LstAgentPreferenceAndInterest) {
            int CurrRow = 0;
            Color _TitleBackColor = Color.FromArgb(249, 249, 249);
            Color _SubTitleColor = Color.FromArgb(204, 204, 204);
            Color _GridHeaderColor = Color.FromArgb(229, 229, 229);
            Color _TitleTextColor = Color.FromArgb(93, 88, 82);
            Color _ValueTextColor = Color.FromArgb(136, 136, 136);

            Color _GridHeaderColor_Eat = Color.FromArgb(217, 130, 201);
            Color _GridHeaderColor_Live = Color.FromArgb(229, 183, 93);
            Color _GridHeaderColor_Travel = Color.FromArgb(211, 91, 94);
            Color _GridHeaderColor_Brand = Color.FromArgb(110, 158, 58);
            Color _GridHeaderColor_Entertainment = Color.FromArgb(97, 199, 213);
            Color _GridHeaderColor_Personal = Color.FromArgb(228, 147, 148);


            //喜好
            #region 喜好
            //CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = " " + Lang.txtInterest;
            FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _TitleTextColor, 440, HorizontalAlignmentStyle.Left, false, "", true, 0, 16, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            _ws.NamedRanges.SetPrintTitles(_ws.Rows[CurrRow], 1);

            //食
            int originalRow = CurrRow + 1;
            List<RptInterestDataModel> InterestLst = new List<RptInterestDataModel>();
            List<RptInterestDataModel> _tmpLst = new List<RptInterestDataModel>();
            foreach (List<AgentPreferenceAndInterestV2datasetModel> InterestData in LstAgentPreferenceAndInterest) {
                if (InterestData[0].wCName != Lang.txtEat) continue;
                string type = InterestData[2].wCName;
                string description = InterestData[3].wCName;
                if (InterestData[3].wIsOthers == 'Y') {
                    description += "-" + InterestData[3].wValue;
                }

                RptInterestDataModel data = new RptInterestDataModel() {
                    wCode = InterestData[2].wCode,
                    wHeader = InterestData[1].wCName,
                    wType = type,
                    wDescription = description,
                    wTick = InterestData[1].wIsNegative == 'N' ? true : false
                };
                InterestLst.Add(data);
            }

            var tmp = InterestLst.GroupBy(g => new { g.wCode, g.wHeader, g.wTick, g.wType }, g => g.wDescription, (key, content) => new { k = key, content = string.Join(",", content.ToList()) }).ToList();

            foreach (var item in tmp) {
                RptInterestDataModel data = new RptInterestDataModel() {
                    wCode = item.k.wCode,
                    wHeader = item.k.wHeader,
                    wType = item.k.wType,
                    wDescription = item.content,
                    wTick = item.k.wTick
                };

                _tmpLst.Add(data);
            }

            //for (int i = 0; i < InterestLst.Count; i++) {
            //    for (int j = i + 1; j < InterestLst.Count; j++) {
            //        if (InterestLst[j].wHeader == InterestLst[i].wHeader && InterestLst[j].wCode == InterestLst[i].wCode) {
            //            InterestLst[i].wDescription += InterestLst[j].wDescription + " ";
            //            InterestLst.RemoveAt(j);
            //        }
            //    }
            //}
            InterestLst.OrderBy(a => a.wHeader);
            GenInterestData(Lang.txtEat, _ws, _tmpLst, originalRow, ref CurrRow);

            //住
            originalRow = CurrRow + 1;
            InterestLst = new List<RptInterestDataModel>();
            _tmpLst = new List<RptInterestDataModel>();
            foreach (List<AgentPreferenceAndInterestV2datasetModel> InterestData in LstAgentPreferenceAndInterest) {
                if (InterestData[0].wCName != Lang.txtLive) continue;
                string type = InterestData[2].wCName;
                string description = InterestData[3].wCName;
                if (InterestData[3].wIsOthers == 'Y') {
                    description += "-" + InterestData[3].wValue;
                }

                RptInterestDataModel data = new RptInterestDataModel() {
                    wHeader = InterestData[1].wCName,
                    wType = type,
                    wDescription = description,
                    wTick = InterestData[1].wIsNegative == 'N' ? true : false
                };
                InterestLst.Add(data);
            }
            tmp = InterestLst.GroupBy(g => new { g.wCode, g.wHeader, g.wTick, g.wType }, g => g.wDescription, (key, content) => new { k = key, content = string.Join(",", content.ToList()) }).ToList();

            foreach (var item in tmp) {
                RptInterestDataModel data = new RptInterestDataModel() {
                    wCode = item.k.wCode,
                    wHeader = item.k.wHeader,
                    wType = item.k.wType,
                    wDescription = item.content,
                    wTick = item.k.wTick
                };

                _tmpLst.Add(data);
            }
            InterestLst.OrderBy(a => a.wHeader);
            GenInterestData(Lang.txtLive, _ws, _tmpLst, originalRow, ref CurrRow);


            //行
            originalRow = CurrRow + 1;
            InterestLst = new List<RptInterestDataModel>();
            _tmpLst = new List<RptInterestDataModel>();
            foreach (List<AgentPreferenceAndInterestV2datasetModel> InterestData in LstAgentPreferenceAndInterest) {
                if (InterestData[0].wCName != Lang.txtWalk) continue;
                string type = InterestData[2].wCName;
                string description = InterestData[3].wCName;
                if (InterestData[3].wIsOthers == 'Y') {
                    description += "-" + InterestData[3].wValue;
                }

                RptInterestDataModel data = new RptInterestDataModel() {
                    wHeader = InterestData[1].wCName,
                    wType = type,
                    wDescription = description,
                    wTick = InterestData[1].wIsNegative == 'N' ? true : false
                };
                InterestLst.Add(data);
            }
            tmp = InterestLst.GroupBy(g => new { g.wCode, g.wHeader, g.wTick, g.wType }, g => g.wDescription, (key, content) => new { k = key, content = string.Join(",", content.ToList()) }).ToList();

            foreach (var item in tmp) {
                RptInterestDataModel data = new RptInterestDataModel() {
                    wCode = item.k.wCode,
                    wHeader = item.k.wHeader,
                    wType = item.k.wType,
                    wDescription = item.content,
                    wTick = item.k.wTick
                };

                _tmpLst.Add(data);
            }
            InterestLst.OrderBy(a => a.wHeader);
            GenInterestData(Lang.txtWalk, _ws, _tmpLst, originalRow, ref CurrRow);

            //購
            originalRow = CurrRow + 1;
            InterestLst = new List<RptInterestDataModel>();
            _tmpLst = new List<RptInterestDataModel>();
            foreach (List<AgentPreferenceAndInterestV2datasetModel> InterestData in LstAgentPreferenceAndInterest) {
                if (InterestData[0].wCName != Lang.txtShopping) continue;
                string type = InterestData[2].wCName;
                string description = InterestData[3].wCName;
                if (InterestData[3].wIsOthers == 'Y') {
                    description += "-" + InterestData[3].wValue;
                }

                RptInterestDataModel data = new RptInterestDataModel() {
                    wHeader = InterestData[1].wCName,
                    wType = type,
                    wDescription = description,
                    wTick = InterestData[1].wIsNegative == 'N' ? true : false
                };
                InterestLst.Add(data);
            }
            tmp = InterestLst.GroupBy(g => new { g.wCode, g.wHeader, g.wTick, g.wType }, g => g.wDescription, (key, content) => new { k = key, content = string.Join(",", content.ToList()) }).ToList();

            foreach (var item in tmp) {
                RptInterestDataModel data = new RptInterestDataModel() {
                    wCode = item.k.wCode,
                    wHeader = item.k.wHeader,
                    wType = item.k.wType,
                    wDescription = item.content,
                    wTick = item.k.wTick
                };

                _tmpLst.Add(data);
            }
            InterestLst.OrderBy(a => a.wHeader);
            GenInterestData(Lang.txtShopping, _ws, _tmpLst, originalRow, ref CurrRow);


            //樂
            originalRow = CurrRow + 1;
            InterestLst = new List<RptInterestDataModel>();
            _tmpLst = new List<RptInterestDataModel>();
            foreach (List<AgentPreferenceAndInterestV2datasetModel> InterestData in LstAgentPreferenceAndInterest) {
                if (InterestData[0].wCName != Lang.txtFun) continue;
                string type = InterestData[2].wCName;
                string description = InterestData[3].wCName;
                if (InterestData[3].wIsOthers == 'Y') {
                    description += "-" + InterestData[3].wValue;
                }

                RptInterestDataModel data = new RptInterestDataModel() {
                    wHeader = InterestData[1].wCName,
                    wType = type,
                    wDescription = description,
                    wTick = InterestData[1].wIsNegative == 'N' ? false : true
                };
                InterestLst.Add(data);
            }
            tmp = InterestLst.GroupBy(g => new { g.wCode, g.wHeader, g.wTick, g.wType }, g => g.wDescription, (key, content) => new { k = key, content = string.Join(",", content.ToList()) }).ToList();

            foreach (var item in tmp) {
                RptInterestDataModel data = new RptInterestDataModel() {
                    wCode = item.k.wCode,
                    wHeader = item.k.wHeader,
                    wType = item.k.wType,
                    wDescription = item.content,
                    wTick = item.k.wTick
                };

                _tmpLst.Add(data);
            }
            InterestLst.OrderBy(a => a.wHeader);
            GenInterestData(Lang.txtFun, _ws, _tmpLst, originalRow, ref CurrRow);


            //個人
            //originalRow = CurrRow + 1;
            //InterestLst = new List<RptInterestDataModel>();
            //foreach (List<AgentPreferenceAndInterestV2datasetModel> InterestData in LstAgentPreferenceAndInterest) {
            //    if (InterestData[0].wCName != Lang.txtPersonal) continue;
            //    string type = InterestData[2].wCName;
            //    string description = InterestData[3].wCName;
            //    if (InterestData[3].wIsOthers == 'Y') {
            //        description += "-" + InterestData[3].wValue;
            //    }

            //    RptInterestDataModel data = new RptInterestDataModel() {
            //        wHeader = InterestData[1].wCName,
            //        wType = type,
            //        wDescription = description
            //    };
            //    InterestLst.Add(data);
            //}
            //for (int i = 0; i < InterestLst.Count; i++) {
            //    for (int j = i + 1; j < InterestLst.Count; j++) {
            //        if (InterestLst[j].wHeader == InterestLst[i].wHeader && InterestLst[j].wType == InterestLst[i].wType) {
            //            InterestLst[i].wDescription += InterestLst[j].wDescription + " ";
            //            InterestLst.RemoveAt(j);
            //        }
            //    }
            //}
            //InterestLst.OrderBy(a => a.wHeader);
            //GenInterestData(Lang.txtPersonal, _ws, InterestLst, originalRow, ref CurrRow);
            #endregion


        }

        private void GenInterestData(string InterestType, ExcelWorksheet _ws, List<RptInterestDataModel> data, int originalRow, ref int CurrRow) {
            int fontsize = 500;
            Color _TitleBackColor = Color.FromArgb(249, 249, 249);
            Color _SubTitleColor = Color.FromArgb(204, 204, 204);
            Color _GridHeaderColor = Color.FromArgb(229, 229, 229);
            Color _TitleTextColor = Color.FromArgb(93, 88, 82);
            Color _ValueTextColor = Color.FromArgb(136, 136, 136);

            Color _GridHeaderColor_Eat = Color.FromArgb(217, 130, 201);
            Color _GridHeaderColor_Live = Color.FromArgb(229, 183, 93);
            Color _GridHeaderColor_Travel = Color.FromArgb(211, 91, 94);
            Color _GridHeaderColor_Brand = Color.FromArgb(110, 158, 58);
            Color _GridHeaderColor_Entertainment = Color.FromArgb(97, 199, 213);
            Color _GridHeaderColor_Personal = Color.FromArgb(228, 147, 148);

            Color _textColor = new Color();

            if (InterestType.Equals("食", StringComparison.InvariantCulture)) {
                _textColor = _GridHeaderColor_Eat;
            } else if (InterestType.Equals("住", StringComparison.InvariantCulture)) {
                _textColor = _GridHeaderColor_Live;
            } else if (InterestType.Equals("行", StringComparison.InvariantCulture)) {
                _textColor = _GridHeaderColor_Travel;
            } else if (InterestType.Equals("購", StringComparison.InvariantCulture)) {
                _textColor = _GridHeaderColor_Brand;
            } else if (InterestType.Equals("樂", StringComparison.InvariantCulture)) {
                _textColor = _GridHeaderColor_Entertainment;
            } else if (InterestType.Equals("個人", StringComparison.InvariantCulture)) {
                _textColor = _GridHeaderColor_Personal;
            }

            if (data.Count > 0) {
                bool newHeader = true;
                for (int i = 0; i < data.Count; i++) {
                    if (newHeader) {
                        CurrRow++;
                        _ws.Cells["B" + (CurrRow + 1)].Value = InterestType;
                        _ws.Cells["D" + (CurrRow + 1)].Value = data[i].wHeader;
                        AddCheckBoxImg(_ws, data[i].wTick, 2, CurrRow);
                        FormatFreeStyle(_ws, "C", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, fontsize, HorizontalAlignmentStyle.Left, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                        FormatFreeStyle(_ws, "D", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, fontsize, HorizontalAlignmentStyle.Left, false, "", true, 3, 16, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                        newHeader = false;

                    }

                    CurrRow++;

                    _ws.Cells["C" + (CurrRow + 1)].Value = data[i].wType;
                    _ws.Cells["C" + (CurrRow + 1)].Style.Indent = 2;
                    _ws.Cells["G" + (CurrRow + 1)].Value = data[i].wDescription;
                    FormatFreeStyle(_ws, "C", CurrRow, Color.White, _GridHeaderColor, _textColor, fontsize, HorizontalAlignmentStyle.Left, false, "", true, 2, 5, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                    FormatFreeStyle(_ws, "G", CurrRow, Color.White, _GridHeaderColor, _TitleTextColor, fontsize, HorizontalAlignmentStyle.Left, false, "", true, 6, 16, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin, pWrapTextheight: 2);

                    if (i + 1 < data.Count) {
                        if (data[i + 1].wHeader != data[i + 1].wHeader) {
                            newHeader = true;
                        }
                    }

                }
                FormatFreeStyle(_ws, "A", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, fontsize, HorizontalAlignmentStyle.Center, false, "", false, 1, 3, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle_MergeRow(_ws, "B", CurrRow, _textColor, _GridHeaderColor, Color.White, fontsize, HorizontalAlignmentStyle.Center, false, "", true, originalRow, CurrRow, 0, 1, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            } else {
                CurrRow++;
                _ws.Cells["B" + (CurrRow + 1)].Value = InterestType;
                FormatFreeStyle(_ws, "B", CurrRow, _textColor, _GridHeaderColor, _TitleTextColor, 400, HorizontalAlignmentStyle.Center, false, "", true, 0, 1, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);

            }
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
            _ws.Columns[1].Width = 7500;
            _ws.Columns[2].Width = 9850;
            _ws.Columns[3].Width = 5500;
            _ws.Columns[4].Width = 9500;
            _ws.Columns[5].Width = 5500;
            _ws.Columns[6].Width = 5500;
            _ws.Columns[7].Width = 5500;
            _ws.Columns[8].Width = 5000;

            //接觸歷史
            #region 接觸歷史

            _ws.Cells["D1"].Value = Lang.txtComplain + " • " + Lang.txtComment + " • " + Lang.txtContect + " • " + Lang.typeCRMBAR_SCHEDULE_Core + " • " + Lang.txtCOMP + " • " + Lang.txtPoint;
            _ws.Cells["I1"].Value = pUpdBy + Environment.NewLine + pPrintDate;

            FormatFreeStyle(_ws, "A", CurrRow, _TitleBackColor, _TitleBackColor, Color.White, 640, HorizontalAlignmentStyle.Center,
             true, "H", false, 0, 0, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, Color.White, 640, HorizontalAlignmentStyle.Center,
             false, "", true, 2, 7);
            FormatFreeStyle(_ws, "I", CurrRow, _TitleBackColor, _TitleBackColor, Color.White, 320, HorizontalAlignmentStyle.Center, IsWrapText: true, pWrapTextheight: 1);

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

            _ws.Cells["F" + (CurrRow + 1)].Value = LstContactCount.Where(x => x.wCode == "14").Select(x => x.wTitle).FirstOrDefault();
            _ws.Cells["H" + (CurrRow + 1)].Value = GetContactValue((decimal)LstContactCount.Where(x => x.wCode == "14").Select(x => x.wConactCount).FirstOrDefault(), _ContactTotal);
            FormatFreeStyle(_ws, "F", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Left,
             false, "", true, 5, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "H", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Left,
             false, "", true, 7, 8);
            _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height + 550;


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

                    _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height + 120;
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
            FormatFreeStyle(_ws, "I", CurrRow, _SubTitleColor, _SubTitleColor, _GridHeaderTextColor, 400, HorizontalAlignmentStyle.Right);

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
            _ws.Cells["H" + (CurrRow + 1)].Value = Convert.ToInt32((LstMDLastCheckIn.wTotalWinLossRolling ?? 0)).ToString() + "%";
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
            FormatFreeStyle(_ws, "I", CurrRow, _SubTitleColor, _SubTitleColor, _GridHeaderTextColor, 400, HorizontalAlignmentStyle.Right);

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
            Color _ValueTextColor = Color.FromArgb(142, 142, 142);

            _ws.Columns[0].Width = 500;
            _ws.Columns[1].Width = 7500;
            _ws.Columns[2].Width = 7500;
            _ws.Columns[3].Width = 5500;
            _ws.Columns[4].Width = 5500;
            _ws.Columns[5].Width = 5500;
            _ws.Columns[6].Width = 5500;
            _ws.Columns[7].Width = 5500;
            _ws.Columns[8].Width = 8500;


            _ws.Cells["E1"].Value = Lang.txtCreditAmtInfo;
            _ws.Cells["I1"].Value = pUpdBy + Environment.NewLine + pPrintDate;
            FormatFreeStyle(_ws, "A", CurrRow, _TitleBackColor, _TitleBackColor, Color.White, 640, HorizontalAlignmentStyle.Center,
             true, "H", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, Color.White, 640, HorizontalAlignmentStyle.Center,
             false, "", true, 4, 5, true);
            FormatFreeStyle(_ws, "I", CurrRow, _TitleBackColor, _TitleBackColor, Color.White, 320, HorizontalAlignmentStyle.Center);


            _ws.NamedRanges.SetPrintTitles(_ws.Rows[0], 1);

            //信貸概況
            #region
            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtCreditAmtInfo;
            FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500);
            FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor,
               500, HorizontalAlignmentStyle.Left, false, "", true, 1, 7, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            _ws.Cells["I" + (CurrRow + 1)].Value = Lang.txtHKD + " | " + Lang.txtUnitM + "  ";
            //FormatFreeStyle(_ws, "I", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor,
            //   400, HorizontalAlignmentStyle.Left);
            FormatFreeStyle(_ws, "I", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 400, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);


            CurrRow++;
            _ws.Cells["D" + (CurrRow + 1)].Value = Lang.txtTotalAmt1;
            _ws.Cells["F" + (CurrRow + 1)].Value = Lang.global_txtExpired;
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
            _ws.Cells["I" + (CurrRow + 1)].Value = _year + " " + Lang.year + " " + _months + " " + Lang.month + "   ";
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
            FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Center, false, "", false, 1, 7, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "D", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Center, false, "", false, 1, 7, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "F", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Center, false, "", false, 1, 7, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "H", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Center, false, "", false, 1, 7, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);

            _ws.Cells["C" + (CurrRow + 1)].Value = (LstMDCreditHistory.Select(s => s.wCreditIncreaseCnt).FirstOrDefault() ?? 0) + "(" + Lang.txtTimes + ")";
            _ws.Cells["E" + (CurrRow + 1)].Value = (LstMDCreditHistory.Select(s => s.wCreditDecreaseCnt).FirstOrDefault() ?? 0) + "(" + Lang.txtTimes + ")";
            _ws.Cells["G" + (CurrRow + 1)].Value = (LstMDCreditHistory.Select(s => s.wCreditPresetCnt).FirstOrDefault() ?? 0) + "(" + Lang.txtTimes + ")";
            _ws.Cells["I" + (CurrRow + 1)].Value = (LstMDCreditHistory.Select(s => s.wStopMCnt).FirstOrDefault() ?? 0) + "(" + Lang.txtTimes + ")";
            FormatFreeStyle(_ws, "C", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Center);
            FormatFreeStyle(_ws, "E", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Center);
            FormatFreeStyle(_ws, "G", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Center);
            FormatFreeStyle(_ws, "I", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Center);
            #endregion

            //批額歷史
            #region
            CurrRow += 3;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtIOUHistory + Lang.txtMDRecord;
            _ws.Cells["G" + (CurrRow + 1)].Value = Lang.wAgentCreateDate + " : " + LstMDCreditHistory.First().wAgentCreateDate.ToString("yyyy/MM/dd") + "  ";
            FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500);
            FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 1, 5, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "G", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500, HorizontalAlignmentStyle.Right, false, "", true, 6, 8, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);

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


                _ws.Cells["B" + (CurrRow + 1)].Value = item.wCreditStartDate.GetValueOrDefault().ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY);
                _ws.Cells["C" + (CurrRow + 1)].Value = item.wCreditEndDate == null ? " - " : item.wCreditEndDate.Value.ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY);
                _ws.Cells["D" + (CurrRow + 1)].Value = item.wCurrCName;
                _ws.Cells["E" + (CurrRow + 1)].Value = _remark;
                FormatFreeStyle(_ws, "A", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Center,
                false, "", true, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "B", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Center,
                false, "", true, 1, 1, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "C", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Center,
                false, "", true, 2, 2, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "D", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Center,
                false, "", true, 3, 3, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "E", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Left,
                false, "", true, 4, 8, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height + 300;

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
            Color _ValueTextColor = Color.FromArgb(142, 142, 142);

            _ws.Columns[0].Width = 200;
            _ws.Columns[1].Width = 7500;
            _ws.Columns[2].Width = 5700;
            _ws.Columns[3].Width = 5700;
            _ws.Columns[4].Width = 5700;
            _ws.Columns[5].Width = 5700;
            _ws.Columns[6].Width = 5700;
            _ws.Columns[7].Width = 5700;
            _ws.Columns[8].Width = 12000;


            //資產分佈
            #region
            _ws.Cells["D" + (CurrRow + 1)].Value = Lang.txtAssetsRecord + " • " + Lang.txtCashFlow;
            _ws.Cells["I" + (CurrRow + 1)].Value = pUpdBy + Environment.NewLine + pPrintDate + "  ";
            FormatFreeStyle(_ws, "A", CurrRow, _TitleBackColor, _TitleBackColor, Color.White,
               640, HorizontalAlignmentStyle.Center, true, "I", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "A", CurrRow, _TitleBackColor, _TitleBackColor, Color.White,
               640, HorizontalAlignmentStyle.Center, false, "", true, 3, 6, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "I", CurrRow, _TitleBackColor, _TitleBackColor, Color.White,
               340, HorizontalAlignmentStyle.Right);
            _ws.NamedRanges.SetPrintTitles(_ws.Rows[0], 1);

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = "  " + Lang.txtDistributionOfAssets;
            FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor,
               640, HorizontalAlignmentStyle.Left, false, "", true, 0, 7, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);

            _ws.Cells["I" + (CurrRow + 1)].Value = Lang.txtHKD + " | " + Lang.txtUnitM;
            FormatFreeStyle(_ws, "I", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 400, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);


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
                480, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700, MultipleBorders.Horizontal);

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

                _ws.Cells["B" + (CurrRow + 1)].Row.Height += 600;

                CurrRow++;
                _MDAssetrow++;
            }




            #endregion

            //資金流
            #region

            //            CurrRow += 3;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtCashFlow;
            FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 640);

            FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor,
               640, HorizontalAlignmentStyle.Left, false, "", true, 1, 7, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);

            _ws.Cells["I" + (CurrRow + 1)].Value = Lang.txtHKD + " | " + Lang.txtUnitM;
            FormatFreeStyle(_ws, "I", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 400, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);



            CurrRow++;
            FormatFreeStyle(_ws, "A", CurrRow, _GridHeaderColor, _GridHeaderColor, _SPTextColor,
               480, HorizontalAlignmentStyle.Left);
            FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _GridHeaderColor, _SPTextColor,
               480, HorizontalAlignmentStyle.Left);

            _ws.Cells["C" + (CurrRow + 1)].Value = String.Format("{0}/{1}", pMonth1.Year, pMonth1.Month.ToString("00.##"));
            _ws.Cells["E" + (CurrRow + 1)].Value = String.Format("{0}/{1}", pMonth2.Year, pMonth2.Month.ToString("00.##"));
            _ws.Cells["G" + (CurrRow + 1)].Value = String.Format("{0}/{1}", pMonth3.Year, pMonth3.Month.ToString("00.##"));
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
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.global_txtTran;
            _ws.Cells["C" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow1.wCSAmt)) + " | " + Convert.ToInt32(LstAgentFundFlow1.wCSCnt).ToString() + Lang.txtNumberOfTimesShort;
            _ws.Cells["E" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow2.wCSAmt)) + " | " + Convert.ToInt32(LstAgentFundFlow2.wCSCnt).ToString() + Lang.txtNumberOfTimesShort;
            _ws.Cells["G" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow3.wCSAmt)) + " | " + Convert.ToInt32(LstAgentFundFlow3.wCSCnt).ToString() + Lang.txtNumberOfTimesShort;
            _ws.Cells["I" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlowTotal.wCSAmt)) + " | " + Convert.ToInt32(LstAgentFundFlowTotal.wCSCnt).ToString() + Lang.txtNumberOfTimesShort;

            CurrRow++;



            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtMDWithDraw;
            _ws.Cells["C" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow1.wCRAmt)) + " | " + Convert.ToInt32(LstAgentFundFlow1.wCRCnt).ToString() + Lang.txtNumberOfTimesShort;
            _ws.Cells["E" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow2.wCRAmt)) + " | " + Convert.ToInt32(LstAgentFundFlow2.wCRCnt).ToString() + Lang.txtNumberOfTimesShort;
            _ws.Cells["G" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow3.wCRAmt)) + " | " + Convert.ToInt32(LstAgentFundFlow3.wCRCnt).ToString() + Lang.txtNumberOfTimesShort;
            _ws.Cells["I" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlowTotal.wCRAmt)) + " | " + Convert.ToInt32(LstAgentFundFlowTotal.wCRCnt).ToString() + Lang.txtNumberOfTimesShort;


            CurrRow++;




            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.ChipTranTypeB;
            _ws.Cells["C" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow1.wSTORECChipAmt));
            _ws.Cells["E" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow2.wSTORECChipAmt));
            _ws.Cells["G" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow3.wSTORECChipAmt));
            _ws.Cells["I" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlowTotal.wSTORECChipAmt));

            CurrRow++;

            _ws.Cells["B" + (CurrRow + 1)].Value = "Win C";
            _ws.Cells["C" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow1.wWINCSAmt));
            _ws.Cells["E" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow2.wWINCSAmt));
            _ws.Cells["G" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow3.wWINCSAmt));
            _ws.Cells["I" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlowTotal.wWINCSAmt));

            CurrRow++;

            _ws.Cells["B" + (CurrRow + 1)].Value = "M";
            _ws.Cells["C" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow1.wIOUAmt)) + " | " + LstAgentFundFlow1.wIOUCnt.ToString() + Lang.txtNumberOfTimesShort;
            _ws.Cells["E" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow2.wIOUAmt)) + " | " + LstAgentFundFlow2.wIOUCnt.ToString() + Lang.txtNumberOfTimesShort;
            _ws.Cells["G" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow3.wIOUAmt)) + " | " + LstAgentFundFlow3.wIOUCnt.ToString() + Lang.txtNumberOfTimesShort;
            _ws.Cells["I" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlowTotal.wIOUAmt)) + " | " + LstAgentFundFlowTotal.wIOUCnt.ToString() + Lang.txtNumberOfTimesShort;

            CurrRow++;

            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtWinCReturnM;
            _ws.Cells["C" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow1.wWINAmt)) + Environment.NewLine +
                 Convert.ToInt32(LstAgentFundFlow1.wWINCnt) + Lang.txtNumberOfTimesShort + " | " + GetPercent(LstAgentFundFlow1.wWINAmt, LstAgentFundFlow1.wRTNAmt);
            _ws.Cells["E" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow2.wWINAmt)) + Environment.NewLine +
                 Convert.ToInt32(LstAgentFundFlow2.wWINCnt) + Lang.txtNumberOfTimesShort + " | " + GetPercent(LstAgentFundFlow2.wWINAmt, LstAgentFundFlow2.wRTNAmt);
            _ws.Cells["G" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow3.wWINAmt)) + Environment.NewLine +
                 Convert.ToInt32(LstAgentFundFlow3.wWINCnt) + Lang.txtNumberOfTimesShort + " | " + GetPercent(LstAgentFundFlow3.wWINAmt, LstAgentFundFlow3.wRTNAmt);
            _ws.Cells["I" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlowTotal.wWINAmt)) + Environment.NewLine +
                 Convert.ToInt32(LstAgentFundFlowTotal.wWINCnt) + Lang.txtNumberOfTimesShort + " | " + GetPercent(LstAgentFundFlowTotal.wWINAmt, LstAgentFundFlowTotal.wRTNAmt);

            CurrRow++;


            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtStorageReturnM;
            _ws.Cells["C" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow1.wSTORECAmt)) + Environment.NewLine +
               Convert.ToInt32(LstAgentFundFlow1.wSTORECCnt) + Lang.txtNumberOfTimesShort + " | " + GetPercent(LstAgentFundFlow1.wSTORECAmt, LstAgentFundFlow1.wRTNAmt);
            _ws.Cells["E" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow2.wSTORECAmt)) + Environment.NewLine +
                 Convert.ToInt32(LstAgentFundFlow2.wSTORECCnt) + Lang.txtNumberOfTimesShort + " | " + GetPercent(LstAgentFundFlow2.wSTORECAmt, LstAgentFundFlow2.wRTNAmt);
            _ws.Cells["G" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow3.wSTORECAmt)) + Environment.NewLine +
                 Convert.ToInt32(LstAgentFundFlow3.wSTORECCnt) + Lang.txtNumberOfTimesShort + " | " + GetPercent(LstAgentFundFlow3.wSTORECAmt, LstAgentFundFlow3.wRTNAmt);
            _ws.Cells["I" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlowTotal.wSTORECAmt)) + Environment.NewLine +
                 Convert.ToInt32(LstAgentFundFlowTotal.wSTORECCnt) + Lang.txtNumberOfTimesShort + " | " + GetPercent(LstAgentFundFlowTotal.wSTORECAmt, LstAgentFundFlowTotal.wRTNAmt);


            CurrRow++;




            _ws.Cells["B" + (CurrRow + 1)].Value = "M" + Lang.global_txtTtlExpireOutstanding;
            _ws.Cells["C" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow1.wOverdueAmt)) + " | " + GetPercent(LstAgentFundFlow1.wOverdueAmt, ((LstAgentFundFlow1.wOverdueAmt) + (LstAgentFundFlow1.wNonOverdueAmt)));
            _ws.Cells["E" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow2.wOverdueAmt)) + " | " + GetPercent(LstAgentFundFlow2.wOverdueAmt, ((LstAgentFundFlow2.wOverdueAmt) + (LstAgentFundFlow2.wNonOverdueAmt)));
            _ws.Cells["G" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow3.wOverdueAmt)) + " | " + GetPercent(LstAgentFundFlow3.wOverdueAmt, ((LstAgentFundFlow3.wOverdueAmt) + (LstAgentFundFlow3.wNonOverdueAmt)));
            _ws.Cells["I" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlowTotal.wOverdueAmt)) + " | " + GetPercent(LstAgentFundFlowTotal.wOverdueAmt, ((LstAgentFundFlowTotal.wOverdueAmt) + (LstAgentFundFlowTotal.wNonOverdueAmt)));


            CurrRow++;


            _ws.Cells["B" + (CurrRow + 1)].Value = "M" + Lang.txtNonExpiredMarker;
            _ws.Cells["C" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow1.wNonOverdueAmt)) + " | " + GetPercent(LstAgentFundFlow1.wNonOverdueAmt, ((LstAgentFundFlow1.wOverdueAmt) + (LstAgentFundFlow1.wNonOverdueAmt)));
            _ws.Cells["E" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow2.wNonOverdueAmt)) + " | " + GetPercent(LstAgentFundFlow2.wNonOverdueAmt, ((LstAgentFundFlow2.wOverdueAmt) + (LstAgentFundFlow2.wNonOverdueAmt)));
            _ws.Cells["G" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow3.wNonOverdueAmt)) + " | " + GetPercent(LstAgentFundFlow3.wNonOverdueAmt, ((LstAgentFundFlow3.wOverdueAmt) + (LstAgentFundFlow3.wNonOverdueAmt)));
            _ws.Cells["I" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlowTotal.wNonOverdueAmt)) + " | " + GetPercent(LstAgentFundFlowTotal.wNonOverdueAmt, ((LstAgentFundFlowTotal.wOverdueAmt) + (LstAgentFundFlowTotal.wNonOverdueAmt)));


            CurrRow++;


            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.typeCRMDASH_AGENTCREDIT_Core;
            _ws.Cells["C" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow1.wCurTtlCreditAmt)) + " | " + Convert.ToInt32(LstAgentFundFlow1.wCreditTranCnt).ToString() + Lang.txtNumberOfTimesShort;
            _ws.Cells["E" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow2.wCurTtlCreditAmt)) + " | " + Convert.ToInt32(LstAgentFundFlow2.wCreditTranCnt) + Lang.txtNumberOfTimesShort;
            _ws.Cells["G" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow3.wCurTtlCreditAmt)) + " | " + Convert.ToInt32(LstAgentFundFlow3.wCreditTranCnt) + Lang.txtNumberOfTimesShort;
            _ws.Cells["I" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlowTotal.wCurTtlCreditAmt)) + " | " + Convert.ToInt32(LstAgentFundFlowTotal.wCreditTranCnt) + Lang.txtNumberOfTimesShort;


            CurrRow++;


            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtTmpAmt + "(" + Lang.txtMAX + ")";
            _ws.Cells["C" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow1.wCreditTranPresetAmt)) + " | " + Convert.ToInt32(LstAgentFundFlow1.wCreditTranPresetCnt).ToString() + Lang.txtNumberOfTimesShort;
            _ws.Cells["E" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow2.wCreditTranPresetAmt)) + " | " + Convert.ToInt32(LstAgentFundFlow2.wCreditTranPresetCnt).ToString() + Lang.txtNumberOfTimesShort;
            _ws.Cells["G" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow3.wCreditTranPresetAmt)) + " | " + Convert.ToInt32(LstAgentFundFlow3.wCreditTranPresetCnt).ToString() + Lang.txtNumberOfTimesShort;
            _ws.Cells["I" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlowTotal.wCreditTranPresetAmt)) + " | " + Convert.ToInt32(LstAgentFundFlowTotal.wCreditTranPresetCnt).ToString() + Lang.txtNumberOfTimesShort;


            CurrRow++;




            for (int i = _firstRow; i < CurrRow; i++) {


                FormatFreeStyle(_ws, "A", i, _GridHeaderColor, _ValueTextColor, _SPTextColor, 500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                      UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "B", i, _GridHeaderColor, _ValueTextColor, _GridHdrTextColor,
                    480, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                    UnderlineStyle.None, 700, MultipleBorders.Horizontal);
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

                if (_ws.Cells["B" + (i + 1)].Value.ToString() == Lang.txtWinCReturnM || _ws.Cells["B" + (i + 1)].Value.ToString() == Lang.txtStorageReturnM) {

                    FormatFreeStyle(_ws, "B", i, _GridHeaderColor, _ValueTextColor, _GridHdrTextColor,
                    480, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, true, VerticalAlignmentStyle.Center,
                    UnderlineStyle.None, 700, MultipleBorders.Horizontal);

                    _ws.Cells.GetSubrangeAbsolute(i, 2, i, 8).Style.WrapText = true;
                    _ws.Cells["B" + (i + 1)].Row.Height = _ws.Cells["B" + (i + 1)].Row.Height + 150;
                } else {

                    _ws.Cells["B" + (i + 1)].Row.Height = _ws.Cells["B" + (i + 1)].Row.Height + 800;

                }


            }
            #endregion



        }



        private void GenSection5_1(string pPrintDate, string pShowSubLevel, string pRegion, ExcelWorksheet _ws, List<GetRptMDWinLossMthDtlResult> AllLstMDDtl) {

            int CurrRow = 1;
            string _SubTitle = "";
            int yearCount = 0;

            List<GetRptMDWinLossMthDtl_ByYearResult> LstMDDtl = new List<GetRptMDWinLossMthDtl_ByYearResult>();

            // Get All Year
            List<string> _YearLst = AllLstMDDtl.Select(s => s.wYearMth.Substring(0, 4)).Distinct().OrderByDescending(o => o).ToList();

            Color _TitleBackColor = Color.FromArgb(52, 123, 204);
            Color _SubTitleColor = Color.FromArgb(193, 213, 235);
            Color _GridHeaderColor = Color.FromArgb(225, 239, 255);
            Color _GridHdrTextColor = Color.FromArgb(75, 70, 63);
            Color _ValueTextColor = Color.FromArgb(142, 142, 142);


            _ws.Columns[0].Width = 200;
            _ws.Columns[1].Width = 6500;
            _ws.Columns[2].Width = 8500;
            _ws.Columns[3].Width = 8500;
            _ws.Columns[4].Width = 5500;
            _ws.Columns[5].Width = 3500;
            _ws.Columns[6].Width = 5500;
            _ws.Columns[7].Width = 3500;
            _ws.Columns[8].Width = 8500;


            _ws.Cells["D1"].Value = Lang.typeCRMDASH_AGENTACHIEVE_Core;
            _ws.Cells["I1"].Value = pUpdBy + Environment.NewLine + pPrintDate;
            FormatFreeStyle(_ws, "A", 0, _TitleBackColor, _TitleBackColor, Color.White, 640, HorizontalAlignmentStyle.Center,
              true, "H");
            FormatFreeStyle(_ws, "D", 0, _TitleBackColor, _TitleBackColor, Color.White, 640, HorizontalAlignmentStyle.Center,
              false, "", true, 3, 5, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "I", 0, _TitleBackColor, _TitleBackColor, Color.White, 320, HorizontalAlignmentStyle.Center);

            _ws.NamedRanges.SetPrintTitles(_ws.Rows[0], 1);

            int reduceHeaderWidth = 50;
            yearCount = 0;
            foreach (var _year in _YearLst) {
                //資訊
                #region
                CurrRow++;
                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtInformation;
                // _ws.Cells["C" + (CurrRow + 1)].Value = "A + B + " + Lang.global_txtShortenOperation + " + " + Lang.txtCRMForeign + pShowSubLevel + pRegion;
                _ws.Cells["C" + (CurrRow + 1)].Value = Lang.txtMDWinlossData;
                _ws.Cells["I" + (CurrRow + 1)].Value = Lang.txtHKD + " | " + Lang.txtUnitM;
                _ws.Cells["I" + (CurrRow + 1)].Row.Height -= reduceHeaderWidth;

                FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500);
                FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "C", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 2, 7, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "I", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 400, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);

                LstMDDtl = AllLstMDDtl.Where(m => m.wYearMth.Contains(_year)).Select(s => s.CastWithPropertyNames<GetRptMDWinLossMthDtl_ByYearResult>()).ToList();
                CurrRow++;
                _ws.Cells["B" + (CurrRow + 1)].Value = _year;
                _ws.Cells["C" + (CurrRow + 1)].Value = Lang.txtPlaceCnt;
                _ws.Cells["D" + (CurrRow + 1)].Value = Lang.txtMaxCustCapital;
                _ws.Cells["E" + (CurrRow + 1)].Value = Lang.txtOverDue;
                _ws.Cells["F" + (CurrRow + 1)].Value = Lang.txtWinCReturnM;
                _ws.Cells["H" + (CurrRow + 1)].Value = Lang.txtCashChipCardReturnM;
                _ws.Cells["I" + (CurrRow + 1)].Row.Height -= reduceHeaderWidth;
                FormatFreeStyle(_ws, "A", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleBackColor, 500);
                FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleBackColor,
                  500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "C", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor,
                  500, HorizontalAlignmentStyle.Center, true, "E", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "F", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", true, 5, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "H", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", true, 7, 8, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                _ws.Cells["I" + (CurrRow + 1)].Row.Height -= 50;

                CurrRow++;
                for (int i = 0; i < 12; i++) {
                    CurrRow++;
                    string MthValue = String.Format("{0}{1}", i + 1, Lang.global_txtMonth);
                    string YearMth_Text = String.Format("{0}{1}", _year, GetMthText(i + 1));
                    GetMDWinDTLResult _rst = GetDtlAmountValue(LstMDDtl, "I", YearMth_Text);
                    SetDtlValueToCell(_ws, CurrRow, "I", MthValue, _rst);

                    FormatFreeStyle(_ws, "A", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _GridHdrTextColor,
                      500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                       UnderlineStyle.None, 300, MultipleBorders.Horizontal);
                    FormatFreeStyle(_ws, "B", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _GridHdrTextColor,
                      500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                       UnderlineStyle.None, 300, MultipleBorders.Horizontal);
                    FormatFreeStyle(_ws, "C", CurrRow - 1, Color.White, _ValueTextColor, _ValueTextColor,
                      500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                       UnderlineStyle.None, 300, MultipleBorders.Horizontal);
                    FormatFreeStyle(_ws, "D", CurrRow - 1, Color.White, _ValueTextColor, _ValueTextColor,
                      500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                       UnderlineStyle.None, 300, MultipleBorders.Horizontal);
                    FormatFreeStyle(_ws, "E", CurrRow - 1, Color.White, _ValueTextColor, _ValueTextColor,
                      500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                       UnderlineStyle.None, 300, MultipleBorders.Horizontal);
                    FormatFreeStyle(_ws, "F", CurrRow - 1, Color.White, _ValueTextColor, _ValueTextColor,
                    500, HorizontalAlignmentStyle.Center, false, "", true, 5, 6, false, VerticalAlignmentStyle.Center,
                       UnderlineStyle.None, 300, MultipleBorders.Horizontal);
                    FormatFreeStyle(_ws, "H", CurrRow - 1, Color.White, _ValueTextColor, _ValueTextColor,
                      500, HorizontalAlignmentStyle.Center, false, "", true, 7, 8, false, VerticalAlignmentStyle.Center,
                       UnderlineStyle.None, 300, MultipleBorders.Horizontal);

                    _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height + 480;

                }

                CurrRow++;
                SetDtlValueToCell(_ws, CurrRow, "I", Lang.global_AnnualResults, GetTotalAmount(LstMDDtl, _year.ToString(), "I"));
                FormatFreeStyle(_ws, "A", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _GridHdrTextColor,
                    500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                     UnderlineStyle.None, 300, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "B", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _GridHdrTextColor,
                    500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                     UnderlineStyle.None, 300, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "C", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _ValueTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                   UnderlineStyle.None, 300, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "D", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _ValueTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                   UnderlineStyle.None, 300, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "E", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _ValueTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                   UnderlineStyle.None, 300, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "F", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _ValueTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", true, 5, 6, false, VerticalAlignmentStyle.Center,
                     UnderlineStyle.None, 300, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "H", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _ValueTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", true, 7, 8, false, VerticalAlignmentStyle.Center,
                   UnderlineStyle.None, 300, MultipleBorders.Horizontal);

                _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height + 200;
                #endregion

                //A
                #region
                // CurrRow++;
                // _ws.HorizontalPageBreaks.Add(CurrRow);

                CurrRow++;
                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtANumber;
                _ws.Cells["C" + (CurrRow + 1)].Value = Lang.txtMDWinlossData;
                _ws.Cells["I" + (CurrRow + 1)].Value = Lang.txtHKD + " | " + Lang.txtUnitM;
                FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500, HorizontalAlignmentStyle.Center);
                FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "C", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 2, 7, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "I", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 400, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                _ws.Cells["I" + (CurrRow + 1)].Row.Height -= reduceHeaderWidth;

                yearCount = 0;
                //if (yearCount == 2) {
                //    CurrRow++;
                //    _ws.HorizontalPageBreaks.Add(CurrRow);
                //    yearCount = 0;
                //    CurrRow++;
                //    _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtANumber;
                //    _ws.Cells["C" + (CurrRow + 1)].Value = pShowSubLevel + pRegion;
                //    _ws.Cells["I" + (CurrRow + 1)].Value = Lang.txtHKD + " | " + Lang.txtUnitM; ;
                //    FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500, HorizontalAlignmentStyle.Center);
                //    FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                //    FormatFreeStyle(_ws, "C", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 2, 7, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                //    FormatFreeStyle(_ws, "I", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 320, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                //}
                LstMDDtl = AllLstMDDtl.Where(m => m.wYearMth.Contains(_year)).Select(s => s.CastWithPropertyNames<GetRptMDWinLossMthDtl_ByYearResult>()).ToList();

                CurrRow++;
                _ws.Cells["B" + (CurrRow + 1)].Value = _year.ToString();
                _ws.Cells["C" + (CurrRow + 1)].Value = Lang.txtRollingWithCash;
                _ws.Cells["D" + (CurrRow + 1)].Value = "Marker" + Lang.typeROLLINGDTL_Core;
                _ws.Cells["E" + (CurrRow + 1)].Value = Lang.txtRoll;
                _ws.Cells["G" + (CurrRow + 1)].Value = Lang.txtWinLossAmt;
                _ws.Cells["I" + (CurrRow + 1)].Value = Lang.txtWinLossRatio;
                _ws.Cells["I" + (CurrRow + 1)].Row.Height -= reduceHeaderWidth;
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
                _ws.Cells["I" + (CurrRow + 1)].Row.Height -= 50;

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

                    decimal _WinLossPercert = _rst.wRolling != 0 && _rst.wWinLoss != 0 ? ((_rst.wWinLoss / _rst.wRolling) * 100) : 0;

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


                decimal _TotalWinLossPercert = _TotalRst.wRolling != 0 && _TotalRst.wWinLoss != 0 ? ((_TotalRst.wWinLoss / _TotalRst.wRolling) * 100) : 0;

                FormatFreeStyle(_ws, "G", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _TotalRst.wWinLoss < 0 ? Color.Red : _ValueTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", true, 6, 7, false, VerticalAlignmentStyle.Center,
                   UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "I", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _TotalWinLossPercert < 0 ? Color.Red : _ValueTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                   UnderlineStyle.None, 400, MultipleBorders.Horizontal);

                _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height + 200;

                #endregion

                //B
                #region
                // CurrRow++;
                //CurrRow++;
                _ws.HorizontalPageBreaks.Add(CurrRow);

                CurrRow++;
                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtBNumber;
                // _ws.Cells["C" + (CurrRow + 1)].Value = pShowSubLevel + pRegion;
                _ws.Cells["C" + (CurrRow + 1)].Value = Lang.txtMDWinlossData;
                _ws.Cells["I" + (CurrRow + 1)].Value = Lang.txtHKD + " | " + Lang.txtUnitM; ;
                FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500, HorizontalAlignmentStyle.Center);
                FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "C", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 2, 7, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "I", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 400, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                _ws.Cells["I" + (CurrRow + 1)].Row.Height -= reduceHeaderWidth;



                yearCount = 0;
                //if (yearCount == 2) {
                //    CurrRow++;
                //    _ws.HorizontalPageBreaks.Add(CurrRow);
                //    CurrRow++;
                //    _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtBNumber;
                //    _ws.Cells["C" + (CurrRow + 1)].Value = pShowSubLevel + pRegion;
                //    _ws.Cells["I" + (CurrRow + 1)].Value = Lang.txtHKD + " | " + Lang.txtUnitM; ;
                //    FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500, HorizontalAlignmentStyle.Center);
                //    FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                //    FormatFreeStyle(_ws, "C", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 2, 7, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                //    FormatFreeStyle(_ws, "I", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 320, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);

                //    yearCount = 0;
                //}
                LstMDDtl = AllLstMDDtl.Where(m => m.wYearMth.Contains(_year)).Select(s => s.CastWithPropertyNames<GetRptMDWinLossMthDtl_ByYearResult>()).ToList();
                CurrRow++;
                _ws.Cells["B" + (CurrRow + 1)].Value = _year.ToString();
                _ws.Cells["C" + (CurrRow + 1)].Value = Lang.txtRollingWithCash;
                _ws.Cells["D" + (CurrRow + 1)].Value = "Marker" + Lang.typeROLLINGDTL_Core;
                _ws.Cells["E" + (CurrRow + 1)].Value = Lang.txtTotalRolling;
                _ws.Cells["G" + (CurrRow + 1)].Value = Lang.txtWinLossAmt;
                _ws.Cells["I" + (CurrRow + 1)].Value = Lang.txtWinLossRatio;
                _ws.Cells["I" + (CurrRow + 1)].Row.Height -= reduceHeaderWidth;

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
                _ws.Cells["I" + (CurrRow + 1)].Row.Height -= 50;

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

                    decimal _WinLossPercert = _rst.wRolling != 0 && _rst.wWinLoss != 0 ? ((_rst.wWinLoss / _rst.wRolling) * 100) : 0;

                    FormatFreeStyle(_ws, "G", CurrRow - 1, Color.White, _ValueTextColor, _rst.wWinLoss < 0 ? Color.Red : _ValueTextColor,
                      500, HorizontalAlignmentStyle.Center, false, "", true, 6, 7, false, VerticalAlignmentStyle.Center,
                       UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                    FormatFreeStyle(_ws, "I", CurrRow - 1, Color.White, _ValueTextColor, _WinLossPercert < 0 ? Color.Red : _ValueTextColor,
                      500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                       UnderlineStyle.None, 400, MultipleBorders.Horizontal);

                    _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height + 480;
                }

                CurrRow++;

                GetMDWinDTLResult _TotalRst_A = GetTotalAmount(LstMDDtl, _year.ToString(), "B");

                FormatFreeStyle(_ws, "A", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _GridHdrTextColor,
                   500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                    UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                SetDtlValueToCell(_ws, CurrRow, "B", Lang.global_AnnualResults, _TotalRst_A);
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

                decimal _TotalWinLossPercert_A = _TotalRst_A.wRolling != 0 && _TotalRst_A.wWinLoss != 0 ? ((_TotalRst_A.wWinLoss / _TotalRst_A.wRolling) * 100) : 0;

                FormatFreeStyle(_ws, "G", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _TotalRst_A.wWinLoss < 0 ? Color.Red : _ValueTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", true, 6, 7, false, VerticalAlignmentStyle.Center,
                   UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "I", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _TotalWinLossPercert_A < 0 ? Color.Red : _ValueTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                   UnderlineStyle.None, 400, MultipleBorders.Horizontal);

                _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height + 200;


                #endregion

                //營
                #region
                // CurrRow++;
                //  _ws.HorizontalPageBreaks.Add(CurrRow);

                CurrRow++;
                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtOperating;
                //_ws.Cells["C" + (CurrRow + 1)].Value = pShowSubLevel + pRegion;
                _ws.Cells["C" + (CurrRow + 1)].Value = Lang.txtMDWinlossData;
                _ws.Cells["I" + (CurrRow + 1)].Value = Lang.txtHKD + " | " + Lang.txtUnitM; ;
                FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500);
                FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "C", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 2, 7, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "I", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 400, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                _ws.Cells["I" + (CurrRow + 1)].Row.Height -= reduceHeaderWidth;

                yearCount = 0;
                //if (yearCount == 2) {
                //    CurrRow++;
                //    _ws.HorizontalPageBreaks.Add(CurrRow);
                //    CurrRow++;
                //    _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtOperating;
                //    _ws.Cells["C" + (CurrRow + 1)].Value = pShowSubLevel + pRegion;
                //    _ws.Cells["I" + (CurrRow + 1)].Value = Lang.txtHKD + " | " + Lang.txtUnitM; ;
                //    FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500);
                //    FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                //    FormatFreeStyle(_ws, "C", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 2, 7, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                //    FormatFreeStyle(_ws, "I", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 320, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);

                //    yearCount = 0;
                //}
                LstMDDtl = AllLstMDDtl.Where(m => m.wYearMth.Contains(_year)).Select(s => s.CastWithPropertyNames<GetRptMDWinLossMthDtl_ByYearResult>()).ToList();
                CurrRow++;
                _ws.Cells["B" + (CurrRow + 1)].Value = _year.ToString();
                _ws.Cells["C" + (CurrRow + 1)].Value = Lang.global_txtShowAgentSummaryCompRoll;
                _ws.Cells["F" + (CurrRow + 1)].Value = Lang.txtWinLossAmt;
                _ws.Cells["H" + (CurrRow + 1)].Value = Lang.txtWinLossRatio;
                _ws.Cells["I" + (CurrRow + 1)].Row.Height -= reduceHeaderWidth;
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
                _ws.Cells["I" + (CurrRow + 1)].Row.Height -= 50;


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


                    decimal _WinLossPercert = _rst.wRolling != 0 && _rst.wWinLoss != 0 ? ((_rst.wWinLoss / _rst.wRolling) * 100) : 0;

                    FormatFreeStyle(_ws, "F", CurrRow - 1, Color.White, _ValueTextColor, _rst.wWinLoss < 0 ? Color.Red : _ValueTextColor,
                      500, HorizontalAlignmentStyle.Center, false, "", true, 4, 6, false, VerticalAlignmentStyle.Center,
                   UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                    FormatFreeStyle(_ws, "H", CurrRow - 1, Color.White, _ValueTextColor, _WinLossPercert < 0 ? Color.Red : _ValueTextColor,
                      500, HorizontalAlignmentStyle.Center, false, "", true, 7, 8, false, VerticalAlignmentStyle.Center,
                   UnderlineStyle.None, 400, MultipleBorders.Horizontal);

                    _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height + 480;
                }

                CurrRow++;

                GetMDWinDTLResult _TotalRst_B = GetTotalAmount(LstMDDtl, _year.ToString(), "Y");
                SetDtlValueToCell(_ws, CurrRow, "Y", Lang.global_AnnualResults, _TotalRst_B);


                FormatFreeStyle(_ws, "A", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _GridHdrTextColor,
               500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "B", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _GridHdrTextColor,
                500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                 UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "C", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _ValueTextColor,
                 500, HorizontalAlignmentStyle.Center, false, "", true, 2, 3, false, VerticalAlignmentStyle.Center,
                   UnderlineStyle.None, 400, MultipleBorders.Horizontal);

                decimal _TotalWinLossPercert_B = _TotalRst_B.wRolling != 0 && _TotalRst_B.wWinLoss != 0 ? ((_TotalRst_B.wWinLoss / _TotalRst_B.wRolling) * 100) : 0;
                FormatFreeStyle(_ws, "F", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _TotalRst_B.wWinLoss < 0 ? Color.Red : _ValueTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", true, 4, 6, false, VerticalAlignmentStyle.Center,
                   UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "H", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _TotalWinLossPercert_B < 0 ? Color.Red : _ValueTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", true, 7, 8, false, VerticalAlignmentStyle.Center,
                   UnderlineStyle.None, 400, MultipleBorders.Horizontal);

                _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height + 200;


                #endregion


                //海
                #region
                // CurrRow++;
                _ws.HorizontalPageBreaks.Add(CurrRow);

                CurrRow++;
                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.global_txtForeign;
                //_ws.Cells["C" + (CurrRow + 1)].Value = pShowSubLevel + pRegion;
                _ws.Cells["C" + (CurrRow + 1)].Value = Lang.txtMDWinlossData;
                _ws.Cells["I" + (CurrRow + 1)].Value = Lang.txtHKD + " | " + Lang.txtUnitM; ;
                FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500);
                FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "C", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 2, 7, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "I", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 400, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                _ws.Cells["I" + (CurrRow + 1)].Row.Height -= reduceHeaderWidth;

                yearCount = 0;
                //if (yearCount == 2) {
                //    CurrRow++;
                //    _ws.HorizontalPageBreaks.Add(CurrRow);
                //    CurrRow++;
                //    _ws.Cells["B" + (CurrRow + 1)].Value = Lang.global_txtForeign;
                //    _ws.Cells["C" + (CurrRow + 1)].Value = pShowSubLevel + pRegion;
                //    _ws.Cells["I" + (CurrRow + 1)].Value = Lang.txtHKD + " | " + Lang.txtUnitM; ;
                //    FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500);
                //    FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                //    FormatFreeStyle(_ws, "C", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 2, 7, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                //    FormatFreeStyle(_ws, "I", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 320, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);

                //    yearCount = 0;
                //}
                LstMDDtl = AllLstMDDtl.Where(m => m.wYearMth.Contains(_year)).Select(s => s.CastWithPropertyNames<GetRptMDWinLossMthDtl_ByYearResult>()).ToList();
                CurrRow++;
                _ws.Cells["B" + (CurrRow + 1)].Value = _year.ToString();
                _ws.Cells["C" + (CurrRow + 1)].Value = Lang.global_txtShowAgentSummaryCompRoll;
                _ws.Cells["F" + (CurrRow + 1)].Value = Lang.txtWinLossAmt;
                _ws.Cells["H" + (CurrRow + 1)].Value = Lang.txtWinLossRatio;
                _ws.Cells["I" + (CurrRow + 1)].Row.Height -= reduceHeaderWidth;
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
                _ws.Cells["I" + (CurrRow + 1)].Row.Height -= 50;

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

                    decimal _WinLossPercert = _Rst.wRolling != 0 && _Rst.wWinLoss != 0 ? ((_Rst.wWinLoss / _Rst.wRolling) * 100) : 0;

                    FormatFreeStyle(_ws, "F", CurrRow - 1, Color.White, _ValueTextColor, _Rst.wWinLoss < 0 ? Color.Red : _ValueTextColor,
                      500, HorizontalAlignmentStyle.Center, false, "", true, 4, 6, false, VerticalAlignmentStyle.Center,
                   UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                    FormatFreeStyle(_ws, "H", CurrRow - 1, Color.White, _ValueTextColor, _WinLossPercert < 0 ? Color.Red : _ValueTextColor,
                      500, HorizontalAlignmentStyle.Center, false, "", true, 7, 8, false, VerticalAlignmentStyle.Center,
                   UnderlineStyle.None, 400, MultipleBorders.Horizontal);

                    _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height + 480;
                }

                CurrRow++;

                GetMDWinDTLResult _TotalRst_Foreign = GetTotalAmount(LstMDDtl, _year.ToString(), "F");
                SetDtlValueToCell(_ws, CurrRow, "F", Lang.global_AnnualResults, _TotalRst_Foreign);

                FormatFreeStyle(_ws, "A", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _GridHdrTextColor,
                500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                 UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "B", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _GridHdrTextColor,
                 500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                  UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "C", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _ValueTextColor,
                 500, HorizontalAlignmentStyle.Center, false, "", true, 2, 3, false, VerticalAlignmentStyle.Center,
                   UnderlineStyle.None, 400, MultipleBorders.Horizontal);

                decimal _TotalWinLossPercert_Foreign = _TotalRst_Foreign.wRolling != 0 && _TotalRst_Foreign.wWinLoss != 0 ? ((_TotalRst_Foreign.wWinLoss / _TotalRst_Foreign.wRolling) * 100) : 0;

                FormatFreeStyle(_ws, "F", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _TotalRst_Foreign.wWinLoss < 0 ? Color.Red : _ValueTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", true, 4, 6, false, VerticalAlignmentStyle.Center,
                   UnderlineStyle.None, 400, MultipleBorders.Horizontal);

                FormatFreeStyle(_ws, "H", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _TotalWinLossPercert_Foreign < 0 ? Color.Red : _ValueTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", true, 7, 8, false, VerticalAlignmentStyle.Center,
                   UnderlineStyle.None, 400, MultipleBorders.Horizontal);

                _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height + 50;

                _ws.HorizontalPageBreaks.Add(CurrRow);

                #endregion

                yearCount++;

            }
        }

        private void GenSectionComplainNAdvice(string pPrintDate, string pShowSubLevel, string pRegion, ExcelWorksheet _ws, List<GetRptMDComplaintNAdviceResult> LsGetRptMDComplaintNAdvice) {

            int CurrRow = 1;
            string _SubTitle = "";

            _ws.Columns[0].Width = 200;
            _ws.Columns[1].Width = 11000;
            _ws.Columns[2].Width = 4000;
            _ws.Columns[3].Width = 8500;
            _ws.Columns[4].Width = 9500;
            _ws.Columns[5].Width = 3500;
            _ws.Columns[6].Width = 2500;
            _ws.Columns[7].Width = 1500;
            _ws.Columns[8].Width = 13500;


            Color _TitleBackColor_Part2 = Color.FromArgb(218, 150, 38);
            Color _SubTitleColor_Part2 = Color.FromArgb(252, 232, 197);
            Color _SubTitleSubHeaderColor_Part2 = Color.FromArgb(255, 244, 226);

            Color _GridHeaderTextColor_Part2 = Color.FromArgb(56, 56, 56);
            Color _TitleTextColor_Part2 = Color.FromArgb(218, 150, 38);
            Color _ValueTextColor_Part2 = Color.FromArgb(136, 136, 136);

            Color _SubTitleColor = Color.FromArgb(193, 213, 235);


            _ws.Cells["D1"].Value = Lang.txtComplain + " • " + Lang.txtComment + " • " + Lang.txtContect + " • " + Lang.typeCRMBAR_SCHEDULE_Core + " • " + Lang.txtCOMP + " • " + Lang.txtPoint;
            _ws.Cells["I1"].Value = pUpdBy + Environment.NewLine + pPrintDate;
            FormatFreeStyle(_ws, "A", 0, _TitleBackColor_Part2, _TitleBackColor_Part2, Color.White, 640, HorizontalAlignmentStyle.Center, true, "H");
            FormatFreeStyle(_ws, "D", 0, _TitleBackColor_Part2, _TitleBackColor_Part2, Color.White, 640, HorizontalAlignmentStyle.Center, false, "", true, 2, 7, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "I", 0, _TitleBackColor_Part2, _TitleBackColor_Part2, Color.White, 320, HorizontalAlignmentStyle.Center);

            _ws.NamedRanges.SetPrintTitles(_ws.Rows[0], 1);

            //投訴 • 意見 • 接觸 • 行程 • 禮遇 • 積分					
            #region 投訴 • 意見 • 接觸 • 行程 • 禮遇 • 積分					
            CurrRow++;

            //投訴
            int complainCount = LsGetRptMDComplaintNAdvice.Where(a => a.wType == "COMPLAINT").Count();
            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtComplain;
            _ws.Cells["I" + (CurrRow + 1)].Value = Lang.txtTotalNum + " : " + complainCount;
            //FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor_Part2, _SubTitleColor_Part2, Color.Black, 500, HorizontalAlignmentStyle.Center, true, "H", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            //FormatFreeStyle(_ws, "I", CurrRow, _SubTitleColor_Part2, _SubTitleColor_Part2, Color.Black, 500, HorizontalAlignmentStyle.Center, false, "H", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor_Part2, _SubTitleColor_Part2, Color.Black, 500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor_Part2, _SubTitleColor_Part2, Color.Black, 500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "C", CurrRow, _SubTitleColor_Part2, _SubTitleColor_Part2, Color.Black, 500, HorizontalAlignmentStyle.Left, false, "", true, 2, 7, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "I", CurrRow, _SubTitleColor_Part2, _SubTitleColor_Part2, Color.Black, 500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);


            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wDate;
            _ws.Cells["C" + (CurrRow + 1)].Value = Lang.wIntro;
            _ws.Cells["I" + (CurrRow + 1)].Value = Lang.global_txtStatus;
            //FormatFreeStyle(_ws, "B", CurrRow, _SubTitleSubHeaderColor_Part2, _SubTitleSubHeaderColor_Part2, Color.Black, 500, HorizontalAlignmentStyle.Center, true, "H", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            //FormatFreeStyle(_ws, "C", CurrRow, _SubTitleSubHeaderColor_Part2, _SubTitleSubHeaderColor_Part2, Color.Black, 500, HorizontalAlignmentStyle.Center, false, "H", true, 2, 7, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            //FormatFreeStyle(_ws, "I", CurrRow, _SubTitleSubHeaderColor_Part2, _SubTitleSubHeaderColor_Part2, Color.Black, 500, HorizontalAlignmentStyle.Center, false, "H", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "A", CurrRow, _SubTitleSubHeaderColor_Part2, _SubTitleSubHeaderColor_Part2, Color.Black, 500, HorizontalAlignmentStyle.Center, false, "", false, 2, 7, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "B", CurrRow, _SubTitleSubHeaderColor_Part2, _SubTitleSubHeaderColor_Part2, Color.Black, 500, HorizontalAlignmentStyle.Center, false, "", false, 2, 7, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "C", CurrRow, _SubTitleSubHeaderColor_Part2, _SubTitleSubHeaderColor_Part2, Color.Black, 500, HorizontalAlignmentStyle.Center, false, "", true, 2, 7, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "I", CurrRow, _SubTitleSubHeaderColor_Part2, _SubTitleSubHeaderColor_Part2, Color.Black, 500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);


            foreach (GetRptMDComplaintNAdviceResult complainNAdvice in LsGetRptMDComplaintNAdvice.Where(a => a.wType == "COMPLAINT")) {
                CurrRow++;
                _ws.Cells["B" + (CurrRow + 1)].Value = complainNAdvice.wDate.ToString("yyyy/MM/dd");

                string content = complainNAdvice.wContent;
                //if (content.Count() > 45) {
                //    content.Insert(30, Environment.NewLine);
                //}

                _ws.Cells["C" + (CurrRow + 1)].Value = content;
                _ws.Cells["I" + (CurrRow + 1)].Value = complainNAdvice.wStatus;
                FormatFreeStyle(_ws, "A", CurrRow, Color.White, _SubTitleColor, Color.Black, 500, HorizontalAlignmentStyle.Left, true, "H", true, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "B", CurrRow, Color.White, _SubTitleColor, Color.Black, 500, HorizontalAlignmentStyle.Left, true, "H", true, 1, 1, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "C", CurrRow, Color.White, _SubTitleColor, Color.Black, 500, HorizontalAlignmentStyle.Left, false, "H", true, 2, 7, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "I", CurrRow, Color.White, _SubTitleColor, Color.Black, 500, HorizontalAlignmentStyle.Center, false, "H", true, 8, 8, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700, MultipleBorders.Horizontal);
            }


            //意見
            CurrRow++;
            int commentCount = LsGetRptMDComplaintNAdvice.Where(a => a.wType == "ADVICE").Count();
            _ws.HorizontalPageBreaks.Add(CurrRow);
            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtComment;
            _ws.Cells["I" + (CurrRow + 1)].Value = Lang.txtTotalNum + " : " + commentCount;
            //FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor_Part2, _SubTitleColor_Part2, Color.Black, 500, HorizontalAlignmentStyle.Center, true, "H", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            //FormatFreeStyle(_ws, "I", CurrRow, _SubTitleColor_Part2, _SubTitleColor_Part2, Color.Black, 500, HorizontalAlignmentStyle.Center, false, "H", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor_Part2, _SubTitleColor_Part2, Color.Black, 500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor_Part2, _SubTitleColor_Part2, Color.Black, 500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "C", CurrRow, _SubTitleColor_Part2, _SubTitleColor_Part2, Color.Black, 500, HorizontalAlignmentStyle.Left, false, "", true, 2, 7, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "I", CurrRow, _SubTitleColor_Part2, _SubTitleColor_Part2, Color.Black, 500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);


            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wDate;
            _ws.Cells["C" + (CurrRow + 1)].Value = Lang.wSubject;
            _ws.Cells["I" + (CurrRow + 1)].Value = Lang.global_txtStatus;
            //FormatFreeStyle(_ws, "B", CurrRow, _SubTitleSubHeaderColor_Part2, _SubTitleSubHeaderColor_Part2, Color.Black, 500, HorizontalAlignmentStyle.Center, true, "H", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            //FormatFreeStyle(_ws, "C", CurrRow, _SubTitleSubHeaderColor_Part2, _SubTitleSubHeaderColor_Part2, Color.Black, 500, HorizontalAlignmentStyle.Center, false, "H", true, 2, 7, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            //FormatFreeStyle(_ws, "I", CurrRow, _SubTitleSubHeaderColor_Part2, _SubTitleSubHeaderColor_Part2, Color.Black, 500, HorizontalAlignmentStyle.Center, false, "H", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);

            FormatFreeStyle(_ws, "A", CurrRow, _SubTitleSubHeaderColor_Part2, _SubTitleSubHeaderColor_Part2, Color.Black, 500, HorizontalAlignmentStyle.Center, false, "", false, 2, 7, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "B", CurrRow, _SubTitleSubHeaderColor_Part2, _SubTitleSubHeaderColor_Part2, Color.Black, 500, HorizontalAlignmentStyle.Center, false, "", false, 2, 7, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "C", CurrRow, _SubTitleSubHeaderColor_Part2, _SubTitleSubHeaderColor_Part2, Color.Black, 500, HorizontalAlignmentStyle.Center, false, "", true, 2, 7, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "I", CurrRow, _SubTitleSubHeaderColor_Part2, _SubTitleSubHeaderColor_Part2, Color.Black, 500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);


            foreach (GetRptMDComplaintNAdviceResult complainNAdvice in LsGetRptMDComplaintNAdvice.Where(a => a.wType == "ADVICE")) {
                CurrRow++;
                _ws.Cells["B" + (CurrRow + 1)].Value = complainNAdvice.wDate.ToString("yyyy/MM/dd");
                string content = complainNAdvice.wContent;
                //if (content.Count() > 30) {
                //    content.Insert(30, Environment.NewLine);
                //}
                _ws.Cells["C" + (CurrRow + 1)].Value = content;
                _ws.Cells["I" + (CurrRow + 1)].Value = complainNAdvice.wStatus;
                FormatFreeStyle(_ws, "A", CurrRow, Color.White, _SubTitleColor, Color.Black, 500, HorizontalAlignmentStyle.Left, true, "H", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "B", CurrRow, Color.White, _SubTitleColor, Color.Black, 500, HorizontalAlignmentStyle.Left, true, "H", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "C", CurrRow, Color.White, _SubTitleColor, Color.Black, 500, HorizontalAlignmentStyle.Left, false, "H", true, 2, 7, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "I", CurrRow, Color.White, _SubTitleColor, Color.Black, 500, HorizontalAlignmentStyle.Center, false, "H", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700, MultipleBorders.Horizontal);
            }

            #endregion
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
            ws.Cells[pColumn + (pRow + 1)].Style.Borders.SetBorders(pMultipleBorders, pOutsideColor, pBorderStyle);
            if (IsWrapText) ws.Rows[pRow].Height = ws.Rows[pRow].Height * pWrapTextheight;

        }

        private void FormatFreeStyle_MergeRow(ExcelWorksheet ws, string pColumn, int pRow, Color pBackColor, Color pOutsideColor,
                   Color pTextColor, int pSize, HorizontalAlignmentStyle pHorizontalAlignmentStyle = HorizontalAlignmentStyle.Center, bool IsRange = false, string pToColumn = "",
                   bool pIsMerge = false, int pFromMergeRow = 0, int pToMergeRow = 0, int pFromMergeCol = 0, int pToMergeCol = 0, bool IsWrapText = false, VerticalAlignmentStyle pVerticalAlignmentStyle = VerticalAlignmentStyle.Center,
                   UnderlineStyle pUnderlineStyle = UnderlineStyle.None, int pExcelFontWeight = ExcelFont.NormalWeight, MultipleBorders pMultipleBorders = MultipleBorders.Outside,
                   GemBox.Spreadsheet.LineStyle pBorderStyle = GemBox.Spreadsheet.LineStyle.Thin, string pFontName = "Meiryo") {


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
                    ws.Cells.GetSubrangeAbsolute(pFromMergeRow, pFromMergeCol, pToMergeRow, pToMergeCol).Merged = true;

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
            string Rolling = pGetMDWinDTLResult.wRolling == 0 ? "0" : FormatDtlAmountDisplay("Rolling", pGetMDWinDTLResult.wRolling);
            string WinLoss = pGetMDWinDTLResult.wWinLoss == 0 ? "0" : FormatDtlAmountDisplay("WinLoss", pGetMDWinDTLResult.wWinLoss);
            string WinLossPercert = pGetMDWinDTLResult.wRolling != 0 && pGetMDWinDTLResult.wWinLoss != 0 ?
                    FormatDtlAmountDisplay("WinLossPercert", (pGetMDWinDTLResult.wWinLoss / pGetMDWinDTLResult.wRolling) * 100) : "-";
            string ReturnM = pGetMDWinDTLResult.wReturnM == 0 ? "0" : FormatDtlAmountDisplay("ReturnM", pGetMDWinDTLResult.wReturnM);
            string ReturnW = pGetMDWinDTLResult.wReturnW == 0 ? "0" : FormatDtlAmountDisplay("ReturnW", pGetMDWinDTLResult.wReturnW);
            string ExpireDue = pGetMDWinDTLResult.wExpireDue == 0 ? "0" : FormatDtlAmountDisplay("ExpireDue", pGetMDWinDTLResult.wExpireDue);
            string PlaceCnt = pGetMDWinDTLResult.wPlaceCnt == 0 ? "0" : FormatDtlAmountDisplay("PlaceCnt", pGetMDWinDTLResult.wPlaceCnt); ;
            string MaxCustCapital = pGetMDWinDTLResult.wMaxCustCapital == 0 ? "0" : FormatDtlAmountDisplay("MaxCustCapital", pGetMDWinDTLResult.wMaxCustCapital); ;

            string cash = pGetMDWinDTLResult.wCash == 0 ? "0" : FormatDtlAmountDisplay("Cash", pGetMDWinDTLResult.wCash);
            string marker = pGetMDWinDTLResult.wMarker == 0 ? "0" : FormatDtlAmountDisplay("Marker", pGetMDWinDTLResult.wMarker);

            switch (pType) {
                case "I":
                    pWS.Cells["B" + pCurRow].Value = pMthColVal;
                    pWS.Cells["C" + pCurRow].Value = PlaceCnt + "次";
                    pWS.Cells["D" + pCurRow].Value = MaxCustCapital;
                    pWS.Cells["E" + pCurRow].Value = ExpireDue + "次";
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
                _rtn = (((pValue ?? 0) / (wTotalValue ?? 0)) * 100).ToString(ConstantString.STR_PERCENT_FORMAT_No_precision);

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


        private List<List<AgentPreferenceAndInterestV2datasetModel>> GetAgentPreferenceAndInterestV2(List<SUNCRM_GetAgentPreferenceAndInterestV2_MasterResult> pMasterLst, List<SUNCRM_GetAgentPreferenceAndInterestV2_DetailsResult> pDetailLst) {
            List<List<AgentPreferenceAndInterestV2datasetModel>> _datasetList = new List<List<AgentPreferenceAndInterestV2datasetModel>>();

            foreach (SUNCRM_GetAgentPreferenceAndInterestV2_DetailsResult _item in pDetailLst) {
                int _layer = 1;
                List<AgentPreferenceAndInterestV2datasetModel> _itemList = new List<AgentPreferenceAndInterestV2datasetModel>();

                _itemList.AddRange(GetAgentPreferenceAndInterestV2ItemList(pMasterLst, _item.wPreferenceCd, ref _layer));
                _itemList.Where(q => q.wCode == _item.wPreferenceCd).ToList().ForEach(q => q.wValue = _item.wValue);
                _datasetList.Add(_itemList);
            }

            return _datasetList;
        }

        private List<AgentPreferenceAndInterestV2datasetModel> GetAgentPreferenceAndInterestV2ItemList(List<SUNCRM_GetAgentPreferenceAndInterestV2_MasterResult> pMasterLst, string pPreferenceCd, ref int pLayer) {
            List<AgentPreferenceAndInterestV2datasetModel> _itemLst = new List<AgentPreferenceAndInterestV2datasetModel>();

            SUNCRM_GetAgentPreferenceAndInterestV2_MasterResult _item = pMasterLst.Where(q => q.wPreferenceCd == pPreferenceCd).FirstOrDefault();
            if (!string.IsNullOrEmpty(_item?.wParentCd)) {
                //if (_item != null && !string.IsNullOrEmpty(_item.wParentCd))
                _itemLst.AddRange(GetAgentPreferenceAndInterestV2ItemList(pMasterLst, _item.wParentCd, ref pLayer));
                pLayer += 1;
            }
            if (_item != null)
                _itemLst.Add(GetAgentPreferenceAndInterestV2Item(_item, pLayer));

            return _itemLst;
        }

        private AgentPreferenceAndInterestV2datasetModel GetAgentPreferenceAndInterestV2Item(SUNCRM_GetAgentPreferenceAndInterestV2_MasterResult pItem, int pLayer) {
            return new AgentPreferenceAndInterestV2datasetModel() {
                wLayer = pLayer,
                wCode = pItem.wPreferenceCd,
                wCName = pItem.wCName,
                wIsOthers = pItem.wIsOthers,
                wValue = "",
                wIsNegative = pItem.wIsNegative
            };
        }

        private void SetArchieveChart(List<GetRptMDWinLossInfo_AchieveChartResult> LstAchieveChart, ExcelWorksheet ws) {



            #region 地區分佈
            List<ChartSeriesModel> _chart_LocHistory = new List<ChartSeriesModel>();
            List<ChartSeriesModel> _chart2_LocHistory = new List<ChartSeriesModel>();

            //地區分佈歷史
            decimal _LocHisTotal = LstAchieveChart.Where(x => x.wGroupType == "Area").Select(x => x.wAllRollingHKD).Sum() ?? 0;

            foreach (var item in LstAchieveChart.Where(x => x.wGroupType == "Area").Select(x => x.wGroupCode).Distinct()) {

                decimal _pointValue = LstAchieveChart.Where(x => x.wGroupCode == item).Select(x => x.wAllRollingHKD).Sum() ?? 0;

                decimal _Percent = _LocHisTotal == 0 ? 0 : _pointValue / _LocHisTotal;

                _chart_LocHistory.Add(new ChartSeriesModel {

                    wColor = GetChartPieColor(item),
                    wTitle = LstAchieveChart.Where(x => x.wGroupCode == item).Select(x => x.wGroupName).FirstOrDefault(),
                    wPoint = _LocHisTotal == 0 ? 50 : _pointValue
                });

                SetAchieveValue(item, _pointValue, _Percent, ws);


                foreach (var chart2Item in LstAchieveChart.Where(x => x.wGroupType == "Area" && x.wGroupCode == item)) {
                    decimal _Percent2 = _pointValue == 0 ? 0 : (chart2Item.wAllRollingHKD ?? 0) / _pointValue;

                    _chart2_LocHistory.Add(new ChartSeriesModel {

                        wColor = GetChartPieColor(chart2Item.wGroupCode + chart2Item.wCurrCode),
                        wTitle = chart2Item.wGroupName,
                        wPoint = _LocHisTotal == 0 ? 50 : chart2Item.wAllRollingHKD ?? 0
                    });

                    SetAchieveValue(chart2Item.wGroupCode + chart2Item.wCurrCode, (chart2Item.wAllRollingHKD ?? 0), _Percent2, ws);
                }
            }

            ws.Pictures.Add(GetChartImage(GetDoughnutChart(_chart_LocHistory, _chart2_LocHistory), ImageFormat.Png), PositioningMode.FreeFloating,
              new AnchorCell(ws.Columns["B"], ws.Rows[8], 55000, 0), 350, 350,
              ExcelPictureFormat.Png);

            #endregion


            #region 地區季度
            List<ChartSeriesModel> _chart_LocSeason = new List<ChartSeriesModel>();
            List<ChartSeriesModel> _chart2_LocSeason = new List<ChartSeriesModel>();

            //地區分佈季度
            decimal _LocSeasonTotal = LstAchieveChart.Where(x => x.wGroupType == "Area").Select(x => x.wSeasonRollingHKD).Sum() ?? 0;

            foreach (var item in LstAchieveChart.Where(x => x.wGroupType == "Area").Select(x => x.wGroupCode).Distinct()) {

                decimal _pointValue = LstAchieveChart.Where(x => x.wGroupCode == item).Select(x => x.wSeasonRollingHKD).Sum() ?? 0;

                decimal _Percent = _LocSeasonTotal == 0 ? 0 : _pointValue / _LocSeasonTotal;

                _chart_LocSeason.Add(new ChartSeriesModel {

                    wColor = GetChartPieColor(item),
                    wTitle = LstAchieveChart.Where(x => x.wGroupCode == item).Select(x => x.wGroupName).FirstOrDefault(),
                    wPoint = _LocSeasonTotal == 0 ? 50 : _pointValue
                });

                SetAchieveValue(item + "_2", _pointValue, _Percent, ws);


                foreach (var chart2Item in LstAchieveChart.Where(x => x.wGroupType == "Area" && x.wGroupCode == item)) {
                    decimal _Percent2 = _pointValue == 0 ? 0 : (chart2Item.wSeasonRollingHKD ?? 0) / _pointValue;

                    _chart2_LocSeason.Add(new ChartSeriesModel {

                        wColor = GetChartPieColor(chart2Item.wGroupCode + chart2Item.wCurrCode),
                        wTitle = chart2Item.wGroupName,
                        wPoint = _LocSeasonTotal == 0 ? 50 : chart2Item.wSeasonRollingHKD ?? 0
                    });

                    SetAchieveValue(chart2Item.wGroupCode + chart2Item.wCurrCode + "_2", (chart2Item.wSeasonRollingHKD ?? 0), _Percent2, ws);
                }
            }

            ws.Pictures.Add(GetChartImage(GetDoughnutChart(_chart_LocSeason, _chart2_LocSeason), ImageFormat.Png), PositioningMode.FreeFloating,
                new AnchorCell(ws.Columns["B"], ws.Rows[28], 55000, 0), 350, 350,
                ExcelPictureFormat.Png);
            #endregion


            #region 產品分佈
            List<ChartSeriesModel> _chart_ProHistory = new List<ChartSeriesModel>();
            List<ChartSeriesModel> _chart2_ProHistory = new List<ChartSeriesModel>();

            //產品分佈歷史
            decimal _ProHisTotal = LstAchieveChart.Where(x => x.wGroupType == "Product").Select(x => x.wAllRollingHKD).Sum() ?? 0;

            foreach (var item in LstAchieveChart.Where(x => x.wGroupType == "Product").Select(x => x.wGroupCode).Distinct()) {

                decimal _pointValue = LstAchieveChart.Where(x => x.wGroupCode == item).Select(x => x.wAllRollingHKD).Sum() ?? 0;

                decimal _Percent = _ProHisTotal == 0 ? 0 : _pointValue / _ProHisTotal;

                _chart_ProHistory.Add(new ChartSeriesModel {

                    wColor = GetChartPieColor(item),
                    wTitle = LstAchieveChart.Where(x => x.wGroupCode == item).Select(x => x.wGroupName).FirstOrDefault(),
                    wPoint = _ProHisTotal == 0 ? 50 : _pointValue
                });

                SetAchieveValue(item, _pointValue, _Percent, ws);


                foreach (var chart2Item in LstAchieveChart.Where(x => x.wGroupType == "Product" && x.wGroupCode == item)) {
                    decimal _Percent2 = _pointValue == 0 ? 0 : (chart2Item.wAllRollingHKD ?? 0) / _pointValue;

                    _chart2_ProHistory.Add(new ChartSeriesModel {

                        wColor = GetChartPieColor(chart2Item.wGroupCode + chart2Item.wCurrCode),
                        wTitle = chart2Item.wGroupName,
                        wPoint = _ProHisTotal == 0 ? 50 : chart2Item.wAllRollingHKD ?? 0
                    });

                    SetAchieveValue(chart2Item.wGroupCode + chart2Item.wCurrCode, (chart2Item.wAllRollingHKD ?? 0), _Percent2, ws);
                }
            }

            ws.Pictures.Add(GetChartImage(GetDoughnutChart(_chart_ProHistory, _chart2_ProHistory), ImageFormat.Png), PositioningMode.FreeFloating,
                 new AnchorCell(ws.Columns["B"], ws.Rows[51], 55000, 0), 350, 350,
                  ExcelPictureFormat.Png);
            #endregion


            #region 產品季度
            List<ChartSeriesModel> _chart_ProSeason = new List<ChartSeriesModel>();
            List<ChartSeriesModel> _chart2_ProSeason = new List<ChartSeriesModel>();

            //地區分佈季度
            decimal _ProSeasonTotal = LstAchieveChart.Where(x => x.wGroupType == "Product").Select(x => x.wSeasonRollingHKD).Sum() ?? 0;

            foreach (var item in LstAchieveChart.Where(x => x.wGroupType == "Product").Select(x => x.wGroupCode).Distinct()) {

                decimal _pointValue = LstAchieveChart.Where(x => x.wGroupCode == item).Select(x => x.wSeasonRollingHKD).Sum() ?? 0;

                decimal _Percent = _ProSeasonTotal == 0 ? 0 : _pointValue / _ProSeasonTotal;

                _chart_ProSeason.Add(new ChartSeriesModel {

                    wColor = GetChartPieColor(item),
                    wTitle = LstAchieveChart.Where(x => x.wGroupCode == item).Select(x => x.wGroupName).FirstOrDefault(),
                    wPoint = _ProSeasonTotal == 0 ? 50 : _pointValue
                });

                SetAchieveValue(item + "_2", _pointValue, _Percent, ws);


                foreach (var chart2Item in LstAchieveChart.Where(x => x.wGroupType == "Product" && x.wGroupCode == item)) {
                    decimal _Percent2 = _pointValue == 0 ? 0 : (chart2Item.wSeasonRollingHKD ?? 0) / _pointValue;

                    _chart2_ProSeason.Add(new ChartSeriesModel {

                        wColor = GetChartPieColor(chart2Item.wGroupCode + chart2Item.wCurrCode),
                        wTitle = chart2Item.wGroupName,
                        wPoint = _ProSeasonTotal == 0 ? 50 : chart2Item.wSeasonRollingHKD ?? 0
                    });

                    SetAchieveValue(chart2Item.wGroupCode + chart2Item.wCurrCode + "_2", (chart2Item.wSeasonRollingHKD ?? 0), _Percent2, ws);
                }
            }

            ws.Pictures.Add(GetChartImage(GetDoughnutChart(_chart_ProSeason, _chart2_ProSeason), ImageFormat.Png), PositioningMode.FreeFloating,
               new AnchorCell(ws.Columns["B"], ws.Rows[71], 55000, 0), 350, 350,
               ExcelPictureFormat.Png);
            #endregion

        }

        private Color GetChartPieColor(string pCode) {
            Color _color = Color.White;
            switch (pCode) {
                case "Area_Australia":
                    _color = Color.FromArgb(110, 185, 29);
                    break;
                case "Area_AustraliaHKD":
                    _color = Color.FromArgb(56, 103, 6);
                    break;
                case "Area_AustraliaCNY":
                    _color = Color.FromArgb(180, 235, 120);
                    break;
                case "Area_Cambodia":
                    _color = Color.FromArgb(208, 2, 27);
                    break;
                case "Area_CambodiaHKD":
                    _color = Color.FromArgb(125, 17, 42);
                    break;
                case "Area_CambodiaCNY":
                    _color = Color.FromArgb(246, 115, 131);
                    break;
                case "Area_Foreign":
                    _color = Color.FromArgb(161, 144, 98);
                    break;
                case "Area_ForeignHKD":
                    _color = Color.FromArgb(125, 95, 56);
                    break;
                case "Area_ForeignCNY":
                    _color = Color.FromArgb(216, 199, 152);
                    break;
                case "Area_Korea":
                    _color = Color.FromArgb(53, 179, 194);
                    break;
                case "Area_KoreaHKD":
                    _color = Color.FromArgb(10, 121, 135);
                    break;
                case "Area_KoreaCNY":
                    _color = Color.FromArgb(134, 228, 240);
                    break;
                case "Area_Macau":
                    _color = Color.FromArgb(114, 102, 186);
                    break;
                case "Area_MacauHKD":
                    _color = Color.FromArgb(57, 58, 146);
                    break;
                case "Area_MacauCNY":
                    _color = Color.FromArgb(154, 160, 209);
                    break;
                case "Area_Philippines":
                    _color = Color.FromArgb(18, 100, 193);
                    break;
                case "Area_PhilippinesHKD":
                    _color = Color.FromArgb(9, 75, 150);
                    break;
                case "Area_PhilippinesCNY":
                    _color = Color.FromArgb(146, 197, 255);
                    break;
                case "Area_Vietnam":
                    _color = Color.FromArgb(245, 166, 35);
                    break;
                case "Area_VietnamHKD":
                    _color = Color.FromArgb(195, 118, 70);
                    break;
                case "Area_VietnamCNY":
                    _color = Color.FromArgb(254, 217, 120);
                    break;

                case "Product_Rolling_A":
                    _color = Color.FromArgb(114, 102, 186);
                    break;
                case "Product_Rolling_AHKD":
                    _color = Color.FromArgb(57, 58, 146);
                    break;
                case "Product_Rolling_ACNY":
                    _color = Color.FromArgb(154, 160, 209);
                    break;
                case "Product_Rolling_B":
                    _color = Color.FromArgb(18, 100, 193);
                    break;
                case "Product_Rolling_BHKD":
                    _color = Color.FromArgb(9, 75, 150);
                    break;
                case "Product_Rolling_BCNY":
                    _color = Color.FromArgb(146, 197, 255);
                    break;
                case "Product_Rolling_EasyBet":
                    _color = Color.FromArgb(245, 166, 35);
                    break;
                case "Product_Rolling_EasyBetHKD":
                    _color = Color.FromArgb(195, 118, 70);
                    break;
                case "Product_Rolling_EasyBetCNY":
                    _color = Color.FromArgb(254, 217, 120);
                    break;
                case "Product_Rolling_Foreign":
                    _color = Color.FromArgb(208, 2, 27);
                    break;
                case "Product_Rolling_ForeignHKD":
                    _color = Color.FromArgb(125, 17, 42);
                    break;
                case "Product_Rolling_ForeignCNY":
                    _color = Color.FromArgb(246, 115, 131);
                    break;
                case "Product_Rolling_Op":
                    _color = Color.FromArgb(110, 185, 29);
                    break;
                case "Product_Rolling_OpHKD":
                    _color = Color.FromArgb(56, 103, 6);
                    break;
                case "Product_Rolling_OpCNY":
                    _color = Color.FromArgb(180, 235, 120);
                    break;
                case "Product_Rolling_Tel":
                    _color = Color.FromArgb(161, 144, 98);
                    break;
                case "Product_Rolling_TelHKD":
                    _color = Color.FromArgb(125, 95, 56);
                    break;
                case "Product_Rolling_TelCNY":
                    _color = Color.FromArgb(216, 199, 152);
                    break;



            }

            return _color;
        }

        private void SetAchieveValue(string pCode, decimal pAmount, decimal pPercent, ExcelWorksheet ws) {
            string _amount = (pAmount / 10000).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            //string _percent = (pPercent * 100).ToString(ConstantString.STR_PERCENT_FORMAT_SHORT);
            string _percent = Convert.ToInt32((pPercent * 100)).ToString() + "%";

            switch (pCode) {
                case "Area_Australia":
                    ws.Cells["F18"].Value = _percent;
                    ws.Cells["G18"].Value = _amount;
                    break;
                case "Area_AustraliaHKD":
                    ws.Cells["F19"].Value = _percent;
                    ws.Cells["G19"].Value = _amount;
                    break;
                case "Area_AustraliaCNY":
                    ws.Cells["F20"].Value = _percent;
                    ws.Cells["G20"].Value = _amount;
                    break;
                case "Area_Cambodia":
                    ws.Cells["K14"].Value = _percent;
                    ws.Cells["L14"].Value = _amount;
                    break;
                case "Area_CambodiaHKD":
                    ws.Cells["K15"].Value = _percent;
                    ws.Cells["L15"].Value = _amount;
                    break;
                case "Area_CambodiaCNY":
                    ws.Cells["K16"].Value = _percent;
                    ws.Cells["L16"].Value = _amount;
                    break;
                case "Area_Foreign":
                    ws.Cells["K6"].Value = _percent;
                    ws.Cells["L6"].Value = _amount;
                    break;
                case "Area_ForeignHKD":
                    ws.Cells["K7"].Value = _percent;
                    ws.Cells["L7"].Value = _amount;
                    break;
                case "Area_ForeignCNY":
                    ws.Cells["K8"].Value = _percent;
                    ws.Cells["L8"].Value = _amount;
                    break;
                case "Area_Korea":
                    ws.Cells["F14"].Value = _percent;
                    ws.Cells["G14"].Value = _amount;
                    break;
                case "Area_KoreaHKD":
                    ws.Cells["F15"].Value = _percent;
                    ws.Cells["G15"].Value = _amount;
                    break;
                case "Area_KoreaCNY":
                    ws.Cells["F16"].Value = _percent;
                    ws.Cells["G16"].Value = _amount;
                    break;
                case "Area_Macau":
                    ws.Cells["F6"].Value = _percent;
                    ws.Cells["G6"].Value = _amount;
                    break;
                case "Area_MacauHKD":
                    ws.Cells["F7"].Value = _percent;
                    ws.Cells["G7"].Value = _amount;
                    break;
                case "Area_MacauCNY":
                    ws.Cells["F8"].Value = _percent;
                    ws.Cells["G8"].Value = _amount;
                    break;
                case "Area_Philippines":
                    ws.Cells["F10"].Value = _percent;
                    ws.Cells["G10"].Value = _amount;
                    break;
                case "Area_PhilippinesHKD":
                    ws.Cells["F11"].Value = _percent;
                    ws.Cells["G11"].Value = _amount;
                    break;
                case "Area_PhilippinesCNY":
                    ws.Cells["F12"].Value = _percent;
                    ws.Cells["G12"].Value = _amount;
                    break;
                case "Area_Vietnam":
                    ws.Cells["K10"].Value = _percent;
                    ws.Cells["L10"].Value = _amount;
                    break;
                case "Area_VietnamHKD":
                    ws.Cells["K11"].Value = _percent;
                    ws.Cells["L11"].Value = _amount;
                    break;
                case "Area_VietnamCNY":
                    ws.Cells["K12"].Value = _percent;
                    ws.Cells["L12"].Value = _amount;
                    break;


                case "Area_Australia_2":
                    ws.Cells["F38"].Value = _percent;
                    ws.Cells["G38"].Value = _amount;
                    break;
                case "Area_AustraliaHKD_2":
                    ws.Cells["F39"].Value = _percent;
                    ws.Cells["G39"].Value = _amount;
                    break;
                case "Area_AustraliaCNY_2":
                    ws.Cells["F40"].Value = _percent;
                    ws.Cells["G40"].Value = _amount;
                    break;
                case "Area_Cambodia_2":
                    ws.Cells["K34"].Value = _percent;
                    ws.Cells["L34"].Value = _amount;
                    break;
                case "Area_CambodiaHKD_2":
                    ws.Cells["K35"].Value = _percent;
                    ws.Cells["L35"].Value = _amount;
                    break;
                case "Area_CambodiaCNY_2":
                    ws.Cells["K36"].Value = _percent;
                    ws.Cells["L36"].Value = _amount;
                    break;
                case "Area_Foreign_2":
                    ws.Cells["K26"].Value = _percent;
                    ws.Cells["L26"].Value = _amount;
                    break;
                case "Area_ForeignHKD_2":
                    ws.Cells["K27"].Value = _percent;
                    ws.Cells["L27"].Value = _amount;
                    break;
                case "Area_ForeignCNY_2":
                    ws.Cells["K28"].Value = _percent;
                    ws.Cells["L28"].Value = _amount;
                    break;
                case "Area_Korea_2":
                    ws.Cells["F34"].Value = _percent;
                    ws.Cells["G34"].Value = _amount;
                    break;
                case "Area_KoreaHKD_2":
                    ws.Cells["F35"].Value = _percent;
                    ws.Cells["G35"].Value = _amount;
                    break;
                case "Area_KoreaCNY_2":
                    ws.Cells["F36"].Value = _percent;
                    ws.Cells["G36"].Value = _amount;
                    break;
                case "Area_Macau_2":
                    ws.Cells["F26"].Value = _percent;
                    ws.Cells["G26"].Value = _amount;
                    break;
                case "Area_MacauHKD_2":
                    ws.Cells["F27"].Value = _percent;
                    ws.Cells["G27"].Value = _amount;
                    break;
                case "Area_MacauCNY_2":
                    ws.Cells["F28"].Value = _percent;
                    ws.Cells["G28"].Value = _amount;
                    break;
                case "Area_Philippines_2":
                    ws.Cells["F30"].Value = _percent;
                    ws.Cells["G30"].Value = _amount;
                    break;
                case "Area_PhilippinesHKD_2":
                    ws.Cells["F31"].Value = _percent;
                    ws.Cells["G31"].Value = _amount;
                    break;
                case "Area_PhilippinesCNY_2":
                    ws.Cells["F32"].Value = _percent;
                    ws.Cells["G32"].Value = _amount;
                    break;
                case "Area_Vietnam_2":
                    ws.Cells["K30"].Value = _percent;
                    ws.Cells["L30"].Value = _amount;
                    break;
                case "Area_VietnamHKD_2":
                    ws.Cells["K31"].Value = _percent;
                    ws.Cells["L31"].Value = _amount;
                    break;
                case "Area_VietnamCNY_2":
                    ws.Cells["K32"].Value = _percent;
                    ws.Cells["L32"].Value = _amount;
                    break;


                case "Product_Rolling_A":
                    ws.Cells["F51"].Value = _percent;
                    ws.Cells["G51"].Value = _amount;
                    break;
                case "Product_Rolling_AHKD":
                    ws.Cells["F52"].Value = _percent;
                    ws.Cells["G52"].Value = _amount;
                    break;
                case "Product_Rolling_ACNY":
                    ws.Cells["F53"].Value = _percent;
                    ws.Cells["G53"].Value = _amount;
                    break;
                case "Product_Rolling_B":
                    ws.Cells["F55"].Value = _percent;
                    ws.Cells["G55"].Value = _amount;
                    break;
                case "Product_Rolling_BHKD":
                    ws.Cells["F56"].Value = _percent;
                    ws.Cells["G56"].Value = _amount;
                    break;
                case "Product_Rolling_BCNY":
                    ws.Cells["F57"].Value = _percent;
                    ws.Cells["G57"].Value = _amount;
                    break;
                case "Product_Rolling_EasyBet":
                    ws.Cells["K55"].Value = _percent;
                    ws.Cells["L55"].Value = _amount;
                    break;
                case "Product_Rolling_EasyBetHKD":
                    ws.Cells["K56"].Value = _percent;
                    ws.Cells["L56"].Value = _amount;
                    break;
                case "Product_Rolling_EasyBetCNY":
                    ws.Cells["K57"].Value = _percent;
                    ws.Cells["L57"].Value = _amount;
                    break;
                case "Product_Rolling_Foreign":
                    ws.Cells["K59"].Value = _percent;
                    ws.Cells["L59"].Value = _amount;
                    break;
                case "Product_Rolling_ForeignHKD":
                    ws.Cells["K60"].Value = _percent;
                    ws.Cells["L60"].Value = _amount;
                    break;
                case "Product_Rolling_ForeignCNY":
                    ws.Cells["K61"].Value = _percent;
                    ws.Cells["L61"].Value = _amount;
                    break;
                case "Product_Rolling_Op":
                    ws.Cells["F59"].Value = _percent;
                    ws.Cells["G59"].Value = _amount;
                    break;
                case "Product_Rolling_OpHKD":
                    ws.Cells["F60"].Value = _percent;
                    ws.Cells["G60"].Value = _amount;
                    break;
                case "Product_Rolling_OpCNY":
                    ws.Cells["F61"].Value = _percent;
                    ws.Cells["G61"].Value = _amount;
                    break;
                case "Product_Rolling_Tel":
                    ws.Cells["K51"].Value = _percent;
                    ws.Cells["L51"].Value = _amount;
                    break;
                case "Product_Rolling_TelHKD":
                    ws.Cells["K52"].Value = _percent;
                    ws.Cells["L52"].Value = _amount;
                    break;
                case "Product_Rolling_TelCNY":
                    ws.Cells["K53"].Value = _percent;
                    ws.Cells["L53"].Value = _amount;
                    break;

                case "Product_Rolling_A_2":
                    ws.Cells["F71"].Value = _percent;
                    ws.Cells["G71"].Value = _amount;
                    break;
                case "Product_Rolling_AHKD_2":
                    ws.Cells["F72"].Value = _percent;
                    ws.Cells["G72"].Value = _amount;
                    break;
                case "Product_Rolling_ACNY_2":
                    ws.Cells["F73"].Value = _percent;
                    ws.Cells["G73"].Value = _amount;
                    break;
                case "Product_Rolling_B_2":
                    ws.Cells["F75"].Value = _percent;
                    ws.Cells["G75"].Value = _amount;
                    break;
                case "Product_Rolling_BHKD_2":
                    ws.Cells["F76"].Value = _percent;
                    ws.Cells["G76"].Value = _amount;
                    break;
                case "Product_Rolling_BCNY_2":
                    ws.Cells["F77"].Value = _percent;
                    ws.Cells["G77"].Value = _amount;
                    break;
                case "Product_Rolling_EasyBet_2":
                    ws.Cells["K75"].Value = _percent;
                    ws.Cells["L75"].Value = _amount;
                    break;
                case "Product_Rolling_EasyBetHKD_2":
                    ws.Cells["K76"].Value = _percent;
                    ws.Cells["L76"].Value = _amount;
                    break;
                case "Product_Rolling_EasyBetCNY_2":
                    ws.Cells["K77"].Value = _percent;
                    ws.Cells["L77"].Value = _amount;
                    break;
                case "Product_Rolling_Foreign_2":
                    ws.Cells["K79"].Value = _percent;
                    ws.Cells["L79"].Value = _amount;
                    break;
                case "Product_Rolling_ForeignHKD_2":
                    ws.Cells["K80"].Value = _percent;
                    ws.Cells["L80"].Value = _amount;
                    break;
                case "Product_Rolling_ForeignCNY_2":
                    ws.Cells["K81"].Value = _percent;
                    ws.Cells["L81"].Value = _amount;
                    break;
                case "Product_Rolling_Op_2":
                    ws.Cells["F79"].Value = _percent;
                    ws.Cells["G79"].Value = _amount;
                    break;
                case "Product_Rolling_OpHKD_2":
                    ws.Cells["F80"].Value = _percent;
                    ws.Cells["G80"].Value = _amount;
                    break;
                case "Product_Rolling_OpCNY_2":
                    ws.Cells["F81"].Value = _percent;
                    ws.Cells["G81"].Value = _amount;
                    break;
                case "Product_Rolling_Tel_2":
                    ws.Cells["K71"].Value = _percent;
                    ws.Cells["L71"].Value = _amount;
                    break;
                case "Product_Rolling_TelHKD_2":
                    ws.Cells["K72"].Value = _percent;
                    ws.Cells["L72"].Value = _amount;
                    break;
                case "Product_Rolling_TelCNY_2":
                    ws.Cells["K73"].Value = _percent;
                    ws.Cells["L73"].Value = _amount;
                    break;



            }



        }

        private ChartControl GetDoughnutChart(List<ChartSeriesModel> pSeries1, List<ChartSeriesModel> pSeries2) {
            ChartControl NestedDoughnutChart = new ChartControl();

            // Create a first nested doughnut series.
            Series series1 = new Series("Series1", DevExpress.XtraCharts.ViewType.NestedDoughnut);

            // Populate the series with points.
            foreach (var item in pSeries1) {
                var _Series1item = new SeriesPoint(item.wTitle, item.wPoint);
                _Series1item.Color = item.wColor;
                series1.Points.Add(_Series1item);
            }

            // Create a second nested doughnut series.
            Series series2 = new Series("Series2", DevExpress.XtraCharts.ViewType.NestedDoughnut);

            // Populate the series with points.
            foreach (var item in pSeries2) {
                var _Series2item = new SeriesPoint(item.wTitle, item.wPoint);
                _Series2item.Color = item.wColor;
                series2.Points.Add(_Series2item);
            }


            // Add the second series to the chart.
            NestedDoughnutChart.Series.Add(series2);
            // Add the first series to the chart.
            NestedDoughnutChart.Series.Add(series1);
            NestedDoughnutChart.BackColor = Color.Transparent;
            NestedDoughnutChart.BorderOptions.Color = Color.Transparent;
            NestedDoughnutChart.Width = 400;
            NestedDoughnutChart.Height = 400;

            // Specify the hole radius percentage and inner indent of the nested doughnut.
            ((NestedDoughnutSeriesView)series2.View).InnerIndent = 5;
            ((NestedDoughnutSeriesView)series2.View).HoleRadiusPercent = 0;
            ((NestedDoughnutSeriesView)series2.View).Weight = 1;
            ((NestedDoughnutSeriesView)series1.View).InnerIndent = 5;
            ((NestedDoughnutSeriesView)series1.View).HoleRadiusPercent = 0;
            ((NestedDoughnutSeriesView)series1.View).Weight = 4;

            // Specify the legend text pattern for the first series.
            series1.LegendTextPattern = "{A}";
            series1.ShowInLegend = false;
            // Hide a legend for the second series.
            series2.ShowInLegend = false;

            // Enable a tooltip and specify the tooltip point pattern for series. 
            NestedDoughnutChart.ToolTipEnabled = DefaultBoolean.False;
            series1.ToolTipPointPattern = "{S}:{VP:##.##%}";
            series2.ToolTipPointPattern = "{S}:{VP:##.##%}";

            // Hide series labels.
            series1.LabelsVisibility = DefaultBoolean.False;
            series2.LabelsVisibility = DefaultBoolean.False;

            //SaveChartImageToFile(NestedDoughnutChart, ImageFormat.Png, __currDirectory + "\\ABCD.png");

            return NestedDoughnutChart;
        }

        private void SaveChartImageToFile(ChartControl chart, ImageFormat format, String fileName) {
            // Create an image in the specified format from the chart
            // and save it to the specified path.
            chart.ExportToImage(fileName, format);
        }

        private MemoryStream GetChartImage(ChartControl chart, ImageFormat format) {
            // Create an image.
            MemoryStream image = new MemoryStream();

            // Create an image of the chart.
            chart.ExportToImage(image, format);

            // Return the image.
            return image;
        }

        private void AddCheckBoxImg(ExcelWorksheet pWS, bool isChecked, int col, int row) {


            string _CheckBoxIMG_Checked = "Image\\MDV3_tic.png";
            string _CheckBoxIMG_Cross = "Image\\MDV3_cross.png";

            if (isChecked) {
                pWS.Pictures.Add(Path.Combine(__currDirectory, _CheckBoxIMG_Checked), PositioningMode.Move, new AnchorCell(pWS.Columns[col], pWS.Rows[row], 300000, 300000), 50, 50);
            } else {
                pWS.Pictures.Add(Path.Combine(__currDirectory, _CheckBoxIMG_Cross), PositioningMode.Move, new AnchorCell(pWS.Columns[col], pWS.Rows[row], 300000, 300000), 50, 50);
            }
        }





        public class AgentPreferenceAndInterestV2datasetModel {
            public int? wLayer { get; set; }

            public string wCode { get; set; }

            public string wCName { get; set; }

            public char? wIsOthers { get; set; }

            public string wValue { get; set; }

            public char? wIsNegative { get; set; }
        }


        public class RptInterestDataModel {
            public string wCode { get; set; }
            public string wHeader { get; set; }
            public string wType { get; set; }
            public string wDescription { get; set; }
            public bool wTick { get; set; }
        }
    }

    public class ChartSeriesModel {

        public string wTitle { get; set; }
        public Color wColor { get; set; }
        public decimal wPoint { get; set; }

    }
}
