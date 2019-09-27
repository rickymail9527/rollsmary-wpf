using DevExpress.Utils;
using DevExpress.XtraCharts;
using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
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
    public class ExRptMDWinLossV4 : BaseExcelReport, IExcelReport {
        private bool _PrintPDF = true;
        private bool _PrintImage = true;
        private decimal? _pCompAmount = 0;
        private decimal? _pThisMthCompAmount = 0;

        private readonly int __agentPhotoMaxWidth = 450;
        private readonly int __agentPhotoMaxHeight = 470;

        public ExRptMDWinLossV4(NameValueCollection valCollect, String ReturnType) {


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
            pLocation = __valCollect["pLocation"] ?? "";
            pIncludeDecimal = __valCollect["pIncludeDecimal"];

            string pIncludeSubAgentFlag = __valCollect["pIncludeSubAgentFlag"];
            string pProfileFlag = __valCollect["pProfileFlag"];
            string pRequestFlag = __valCollect["pRequestFlag"];
            string pPerformanceFlag = __valCollect["pPerformanceFlag"];
            string pCheckInFlag = __valCollect["pCheckInFlag"];
            string pCreditFlag = __valCollect["pCreditFlag"];
            string pAssetsFlag = __valCollect["pAssetsFlag"];
            string pExpensesFlag = __valCollect["pExpensesFlag"];
            string pProvideServiceFlag = __valCollect["pProvideServiceFlag"];
            string pPreferenceFlag = __valCollect["pPreferenceFlag"];
            string pUsrRid = __valCollect["pUsrRid"];

            long _tempid = 0;
            long _usrRid = Int64.TryParse(pUsrRid, out _tempid) ? Convert.ToInt64(pUsrRid) : 0;

            string _templatePath = __currDirectory + "ExcelTemplate\\RptMDWinLossFormV4.xlsx";
            DateTime currentDate = DateTime.Today;
            DateTime yearMonth2 = currentDate.AddMonths(-1);
            DateTime yearMonth3 = currentDate.AddMonths(-2);
            pYear = currentDate.Year.ToString();
            pMonth = currentDate.Month.ToString();
            if (pMonth.Length == 1) pMonth = "0" + pMonth;

            pYearMth = pYear + pMonth;

            string pYearMonth2 = yearMonth2.Year + ((yearMonth2.Month.ToString().Length == 1) ? "0" + yearMonth2.Month.ToString() : yearMonth2.Month.ToString());
            string pYearMonth3 = yearMonth3.Year + ((yearMonth3.Month.ToString().Length == 1) ? "0" + yearMonth3.Month.ToString() : yearMonth3.Month.ToString());


            try {
                ReportInfo _info = new ReportInfo();
                string _errMsg = string.Empty;

                //System.Diagnostics.Debug.WriteLine("-------------------------------------Check Start Load File1");
                __excel = ExcelFile.Load(_templatePath);
                //System.Diagnostics.Debug.WriteLine("-------------------------------------Check END Load File1");

                #region Get Data From SP
                var _Task_WLInfo = Task.Run(() => _info.GetRptMDV4WinLossInfo(pAgentCodeIn, pShowSubLevel).ToList());

                var _Task_MDAcctCompInfo = Task.Run(() => _info.GetRptMDV4EAgentMDCompInfo(pAgentCodeIn).ToList());

                var _Task_GamingProduct = Task.Run(() => _info.GetRptMDV4GamingProduct(pAgentCodeIn, pShowSubLevel).ToList());

                var _Task_CountInfo = Task.Run(() => _info.GetRptMDV4UnFinishedComplaintAdviceCnt(pAgentCodeIn).ToList());
                var _Task_ProfileHistory = Task.Run(() => _info.GetRptMDV4EAgentMDOtherInfo(pAgentCodeIn).ToList());

                var _Task_CheckInInfo = Task.Run(() => _info.GetRptMDV4CheckInInfo(pAgentCodeIn).ToList());

                var _Task_LastTranLst = Task.Run(() => _info.GetRptMDV4LastTranLst(pAgentCodeIn).ToList());

                var _Task_CreditControlInfo = Task.Run(() => _info.GetRptMDV4CreditControlContact(pAgentCodeIn).ToList());
                var _Task_CreditControlLabel = Task.Run(() => _info.GetRptMDV4CreditControlContactLabel(pAgentCodeIn).ToList());

                var _Task_AgentRelation = Task.Run(() => _info.GetRptMDAgentRelation(pAgentCodeIn, 'N').ToList());
                var _Task_Credit = Task.Run(() => _info.GetAgentCreditV2(pAgentCodeIn).ToList());
                var _Task_ALLMDDtl = Task.Run(() => _info.GetRptMDV4WinLossMthDtl(pAgentCodeIn, pShowSubLevel, pLocation).ToList());
                //var _Task_MDDtl = Task.Run(() => _info.GetRptMDWinLossMthDtl_ByYear(pAgentCodeIn, pShowSubLevel, pLocation, pYear).ToList());
                //var _Task_MDDtl2 = Task.Run(() => _info.GetRptMDWinLossMthDtl_ByYear(pAgentCodeIn, pShowSubLevel, pLocation, currentDate.AddYears(-1).Year.ToString()).ToList());
                //var _Task_CreditPreset = Task.Run(() => _info.GetAgentCreditPreset_AgentCodeIn(pAgentCodeIn).ToList());
                var _Task_MDLabel = Task.Run(() => _info.GetRptMDV4Label(pAgentCodeIn).ToList());
                var _Task_ContactCount = Task.Run(() => _info.GetAgentContactCount(pAgentCodeIn, "zh-tw").ToList());
                var _Task_ContactDtl = Task.Run(() => _info.GetAgentContactDtl(pAgentCodeIn, 10, "zh-tw").ToList());
                var _Task_MDGift = Task.Run(() => _info.GetRptMDGift(pAgentCodeIn).ToList());
                var _Task_SuggestCompAmt = Task.Run(() => _info.GetSuggestCompAmount(pAgentCodeIn, pYear + currentDate.Month.ToString(), ref _pCompAmount, ref _pThisMthCompAmount));
                // var _Task_AgentMthBal = Task.Run(() => _info.GetMDWinLossAgentMthBal(pYear, pAgentCodeIn, "").ToList());
                var _Task_MDAsset = Task.Run(() => _info.GetMDAssetByCurrCodeV2(pAgentCodeIn, pYear, pMonth, pShowSubLevel).ToList());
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
                var _Task_GetRptMDV4ContactLst = Task.Run(() => _info.GetRptMDV4ContactLst(pAgentCodeIn));
                var _Task_GetRptMDV4GiftLst = Task.Run(() => _info.GetRptMDV4GiftLst(pAgentCodeIn));
                var _Task_GetRptMDV4CorpEventLst = Task.Run(() => _info.GetRptMDV4CorpEventLst(pAgentCodeIn));
                var _Task_GetRptMDV4ForeignTourLst = Task.Run(() => _info.GetRptMDV4ForeignTourLst(pAgentCodeIn));
                var _Task_GetRptMDV4UnFinishedComplaintLst = Task.Run(() => _info.GetRptMDV4UnFinishedComplaintLst(pAgentCodeIn));
                var _Task_GetRptMDV4UnFinishedComplaintFollow = Task.Run(() => _info.GetRptMDV4UnFinishedComplaintFollow(pAgentCodeIn));
                var _Task_GetRptMDV4UnFinishedAdvice = Task.Run(() => _info.GetRptMDV4UnFinishedAdviceLst(pAgentCodeIn));

                var _Task_GetAgentExpenses = Task.Run(() => _info.SUNCRM_GetAgentExpenses(pAgentCodeIn));
                var _Task_GetRptMDV4ExpCatRank = Task.Run(() => _info.GetRptMDV4ExpCatRank(pAgentCodeIn));
                var _Task_GetRptMDV4ExpRecordLst = Task.Run(() => _info.GetRptMDV4ExpRecordLst(pAgentCodeIn));

                var _Task_GetRptMDV4CreditSummary = Task.Run(() => _info.GetRptMDV4CreditSummary(pAgentCodeIn));
                var _Task_GetRptMDV4CreditHistory = Task.Run(() => _info.GetRptMDV4CreditHistory(pAgentCodeIn, pYearMth));
                var _Task_GetRptMDV4CreditDocLst = Task.Run(() => _info.GetRptMDV4CreditDocLst(pAgentCodeIn));


                //System.Diagnostics.Debug.WriteLine("-------------------------------------Check Start DB");
                Task.WaitAll(_Task_WLInfo, _Task_Credit, _Task_AgentRelation, _Task_Credit, _Task_ALLMDDtl, /*_Task_MDDtl, _Task_MDDtl2,*/ _Task_MDLabel, _Task_ContactCount, _Task_ContactDtl, _Task_MDGift, _Task_SuggestCompAmt, _Task_MDAsset, _Task_MDLastCheckIn,
                    _Task_MDPoint, _Task_MDCreditHistory, _Task_AgentFundFlow1, _Task_AgentFundFlow2, _Task_AgentFundFlow3, _Task_AgentFundFlowTotal, _Task_AchieveChart, _Task_GetFolder, _Task_GetUsr, _Task_GetTeamFollow,
                    _Task_GetAgentPreferenceAndInterestV2_Master, _Task_GetAgentPreferenceAndInterestV2_Details, _Task_GetRptMDComplaintNAdvice,
                    _Task_GetRptMDV4CreditSummary, _Task_GetRptMDV4CreditHistory, _Task_GetRptMDV4CreditDocLst);
                //System.Diagnostics.Debug.WriteLine("-------------------------------------Check END DB");


                List<GetRptMDV4WinLossInfoResult> LstMDInfo = _Task_WLInfo.Result;
                List<GetRptMDV4EAgentMDCompInfoResult> LstProfileAcctCompInfo = _Task_MDAcctCompInfo.Result;
                List<GetRptMDV4GamingProductResult> LstGamingProduct = _Task_GamingProduct.Result;
                List<GetRptMDV4UnFinishedComplaintAdviceCntResult> LstCountInfo = _Task_CountInfo.Result;
                List<GetRptMDV4EAgentMDOtherInfoResult> LstProfileHistory = _Task_ProfileHistory.Result;
                List<GetRptMDV4CheckInInfoResult> LstCheckInInfo = _Task_CheckInInfo.Result;
                List<GetRptMDV4LastTranLstResult> LstLastTran = _Task_LastTranLst.Result;

                List<GetRptMDAgentRelationResult> LstAgentRelation = _Task_AgentRelation.Result;
                List<GetAgentCredit_AgentCodeIn_V2Result> LstAgentCredit = _Task_Credit.Result;
                List<GetRptMDV4WinLossMthDtlResult> AllLstMDDtl = _Task_ALLMDDtl.Result;
                //List<GetRptMDWinLossMthDtl_ByYearResult> LstMDDtl = _Task_MDDtl.Result;
                //List<GetRptMDWinLossMthDtl_ByYearResult> LstMDDtl2 = _Task_MDDtl2.Result;
                List<GetRptMDV4LabelResult> LstAgentLabel = _Task_MDLabel.Result;
                List<GetAgentContactCountResult> LstContactCount = _Task_ContactCount.Result;
                List<GetAgentContactDtlResult> LstContactDtl = _Task_ContactDtl.Result;
                List<GetRptMDGiftResult> LstGiftDtl = _Task_MDGift.Result;

                List<GetRptMDV4CreditControlContactResult> LstCreditControlInfo = _Task_CreditControlInfo.Result;
                List<GetRptMDV4CreditControlContactLabelResult> LstCreditControlLabel = _Task_CreditControlLabel.Result;

                List<GetMDAssetByCurrCodeV2Result> LstMDAsset = _Task_MDAsset.Result;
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
                List<GetRptMDV4ContactLstResult> LsGetRptMDV4Contact = _Task_GetRptMDV4ContactLst.Result;
                List<GetRptMDV4GiftLstResult> LsGetRptMDV4Gift = _Task_GetRptMDV4GiftLst.Result;
                List<GetRptMDV4CorpEventLstResult> LsGetRptMDV4CorpEvent = _Task_GetRptMDV4CorpEventLst.Result;
                List<GetRptMDV4ForeignTourLstResult> LsGetRptMDV4ForeignTour = _Task_GetRptMDV4ForeignTourLst.Result;
                List<GetRptMDV4UnFinishedComplaintLstResult> LsGetRptMDV4UnFinishedComplaint = _Task_GetRptMDV4UnFinishedComplaintLst.Result;
                List<GetRptMDV4UnFinishedComplaintFollowResult> LsGetRptMDV4UnFinishedComplaintFollow = _Task_GetRptMDV4UnFinishedComplaintFollow.Result;
                List<GetRptMDV4UnFinishedAdviceLstResult> GetRptMDV4UnFinishedAdviceLst = _Task_GetRptMDV4UnFinishedAdvice.Result;

                List<SUNCRM_GetAgentExpensesResult> GetAgentExpensesLst = _Task_GetAgentExpenses.Result;
                List<GetRptMDV4ExpCatRankResult> GetRptMDV4ExpCatRankLst = _Task_GetRptMDV4ExpCatRank.Result;
                List<GetRptMDV4ExpRecordLstResult> GetRptMDV4ExpRecordLst = _Task_GetRptMDV4ExpRecordLst.Result;

                List<GetRptMDV4ContactLstResult> LsGetRptMDV4ContactLst = _Task_GetRptMDV4ContactLst.Result;
                List<GetRptMDV4GiftLstResult> LsGetRptMDV4GiftLst = _Task_GetRptMDV4GiftLst.Result;

                List<GetRptMDV4CreditSummaryResult> LstGetRptMDV4CreditSummary = _Task_GetRptMDV4CreditSummary.Result;
                List<GetRptMDV4CreditHistoryResult> LstGetRptMDV4CreditHistory = _Task_GetRptMDV4CreditHistory.Result;
                List<GetRptMDV4CreditDocLstResult> LstGetRptMDV4CreditDocLst = _Task_GetRptMDV4CreditDocLst.Result;
                #endregion

                //System.Diagnostics.Debug.WriteLine("-------------------------------------Jacky Check Start PHOTO");
                MemoryStream wPhoto = GetPhoto(Convert.ToInt64(pAgentCodeIn), FileCategory.AGENT.ToString(), FileType.PHOTO.ToString(), 20, 1);
                MemoryStream wBossPhoto = null;
                if (!string.IsNullOrEmpty(LstMDInfo[0].wMDBossCodeIn)) {
                    wBossPhoto = GetPhoto(Convert.ToInt64(LstMDInfo[0].wMDBossCodeIn), FileCategory.AGENT.ToString(), FileType.PHOTO.ToString(), 20, 1);
                }

                string _PrintDate = DateTime.Now.ToString(ConstantString.STR_DATEMINUTE);
                if (LstUsr.Count > 0) _PrintDate = LstUsr.Select(x => x.wCName).FirstOrDefault() + Environment.NewLine + _PrintDate;
                string _showsub = "";
                string _region = "";
                if (pShowSubLevel == "Y") _showsub = " | " + Lang.txtMDWinlossData;
                if (pLocation == "")
                    _region = " | " + Lang.txtAllRegion;
                else
                    _region = " | " + Share.Utils.GetLangByKey("txt" + pLocation);


                // 1. 身份 (Default Mandatory) / 客戶背景資料, Sheet: Profile, Profile_Acct_Comp, Profile_Product, Profile_History
                if (pProfileFlag == "Y") {

                    // GenSection1(_PrintDate, pUpdBy, pYear, wPhoto, wBossPhoto, __excel.Worksheets["Profile"], LstMDInfo, LstAgentLabel, LstAgentRelation, LstTeamFollow, LstGetAgentPreferenceAndInterestV2);
                    // __excel.Worksheets["Profile"].Name = Lang.global_txtAgentInfo;

                    Profile_All(_PrintDate, pYear, wPhoto, wBossPhoto, __excel.Worksheets["Profile"], LstMDInfo, LstAgentLabel, LstAgentRelation, LstTeamFollow, LstProfileAcctCompInfo, LstGamingProduct, LstCountInfo, LstProfileHistory);
                    __excel.Worksheets["Profile"].Name = Lang.global_txtAgentInfo;

                    /*  Profile_BasicInfo(_PrintDate, pYear, wPhoto, wBossPhoto, __excel.Worksheets["Profile"], LstMDInfo, LstAgentLabel, LstAgentRelation, LstTeamFollow);
                    __excel.Worksheets["Profile"].Name = Lang.global_txtAgentInfo;

                    Profile_Acct_Comp(_PrintDate, pYear, __excel.Worksheets["Profile_Acct_Comp"], LstMDInfo, LstAgentLabel, LstAgentRelation, LstProfileAcctCompInfo);
                      __excel.Worksheets["Profile_Acct_Comp"].Name = Lang.txtCompInfo;

                      Profile_Product(_PrintDate, pYear, __excel.Worksheets["Profile_Product"], LstGamingProduct, LstCountInfo);
                      __excel.Worksheets["Profile_Product"].Name = Lang.txtGamingProduct;

                      Profile_History(_PrintDate, pYear, __excel.Worksheets["Profile_History"], LstMDInfo, LstProfileHistory);
                      __excel.Worksheets["Profile_History"].Name = Lang.txtGamingHistory;*/
                }

                // 2. 意見/投訴, Sheet: Complaint, Request
                /*TODO*/
                if (pRequestFlag == "Y") {
                    GenComplaint_Request(_PrintDate, __excel.Worksheets["Complaint"], LsGetRptMDV4UnFinishedComplaint, LsGetRptMDV4UnFinishedComplaintFollow, GetRptMDV4UnFinishedAdviceLst);
                    __excel.Worksheets["Complaint"].Name = $"{Lang.txtComplain}•{Lang.txtComment} • {Lang.txtRequest}";

                    /*
                    GenComplaint(_PrintDate, __excel.Worksheets["Complaint"], LsGetRptMDV4UnFinishedComplaint, LsGetRptMDV4UnFinishedComplaintFollow);
                    __excel.Worksheets["Complaint"].Name = Lang.txtComplain;

                    GenAdvice(_PrintDate, __excel.Worksheets["Request"], GetRptMDV4UnFinishedAdviceLst);
                    __excel.Worksheets["Request"].Name = $"{Lang.txtComment} • {Lang.txtRequest}";
                    */
                }


                // 3. 業績+博彩項目, Sheet: Achieve, Chart, Remark: NO CHANGE, add % to Chart only
                if (pPerformanceFlag == "Y") {

                    //GenSection5(_PrintDate, pYear, DateTime.Now.AddYears(-1).Year.ToString(), _showsub, _region, __excel.Worksheets[3], LstMDDtl, LstMDDtl2);
                    GenSection5_1(_PrintDate, pShowSubLevel, _region, __excel.Worksheets["Achieve"], AllLstMDDtl);
                    __excel.Worksheets["Achieve"].Name = Lang.typeCRMDASH_AGENTACHIEVE_Core;



                    SetArchieveChart(LstAchieveChart, __excel.Worksheets["Chart"]);

                    __excel.Worksheets["Chart"].Cells["L1"].Value = _PrintDate + Environment.NewLine;

                    __excel.Worksheets["Chart"].Name = Lang.txtArchiveChart;
                    //}
                    //else {
                    //    __excel.Worksheets["Sheet5"].Delete();
                    // }

                } else {
                    __excel.Worksheets["Chart"].Delete();
                }

                // 4. 入場資訊, Sheet: Place
                if (pCheckInFlag == "Y") {
                    CheckInInfo(_PrintDate, pYear, __excel.Worksheets["Place"], LstCheckInInfo, LstLastTran, LstMDInfo);
                    __excel.Worksheets["Place"].Name = Lang.txtCheckInInfo;
                }

                // 5. 批額 + 批額歷史 + 佣金條件, Sheet: Credit, Credit_History
                if (pCreditFlag == "Y") {

                    //GenSection3(_PrintDate, __excel.Worksheets["Credit"], LstMDInfo, LstMDCreditHistory);

                    GenSectionCreditInfo(_PrintDate, __excel.Worksheets["Credit"], LstGetRptMDV4CreditSummary, LstGetRptMDV4CreditDocLst, LstGetRptMDV4CreditHistory);
                    __excel.Worksheets["Credit"].Name = Lang.RollSourceType_CREDIT;

                    GenSectionCreditHistory(_PrintDate, __excel.Worksheets["Credit_History"], LstGetRptMDV4CreditHistory);
                    __excel.Worksheets["Credit_History"].Name = Lang.txtLongtermAndPresetCreditRecord; ;
                }

                // 6. 借貸 + 資金分佈 (資金流), Sheet: IOU_CF_IOU, IOU_CF_CashFlow
                if (pAssetsFlag == "Y") {
                    if (LstCreditControlInfo.Count > 0) {
                        CreditControlInfo(_PrintDate, pYear, __excel.Worksheets["IOU_CF_IOU"], LstCreditControlInfo, LstCreditControlLabel);
                        __excel.Worksheets["IOU_CF_IOU"].Name = Lang.txtMarker;
                    }
                    GenSection4(_PrintDate, DateTime.Now.AddMonths(-2), DateTime.Now.AddMonths(-1), DateTime.Now, __excel.Worksheets["IOU_CF_CashFlow"], LstMDAsset, LstAgentFundFlow1, LstAgentFundFlow2, LstAgentFundFlow3, LstAgentFundFlowTotal);
                    __excel.Worksheets["IOU_CF_CashFlow"].Name = Lang.txtAssetsRecord + " • " + Lang.txtCashFlow;
                }

                // 7. 消費記錄, Sheet: ExpPoint_Exp, ExpPoint_Point
                /*TODO*/
                if (pExpensesFlag == "Y") {
                    GenExpPoint_Exp(_PrintDate, __excel.Worksheets["ExpPoint_Exp"], GetAgentExpensesLst, GetRptMDV4ExpCatRankLst, GetRptMDV4ExpRecordLst);
                    __excel.Worksheets["ExpPoint_Exp"].Name = Lang.txtExpenseRecord;

                    GenExpPoint_Point(_PrintDate, __excel.Worksheets["ExpPoint_Point"], LstMDpoint);
                    __excel.Worksheets["ExpPoint_Point"].Name = Lang.txtPoint;
                }

                // 8. 接觸 + 禮遇, Sheet: Contect, Gift, Remark: 可禮遇金額已有Coding, 在function GenSection2
                /*TODO*/
                if (pProvideServiceFlag == "Y") {
                    GenContact(_PrintDate, __excel.Worksheets["Contect"], LsGetRptMDV4Contact);
                    __excel.Worksheets["Contect"].Name = Lang.txtContect;
                    GenGift(_PrintDate, __excel.Worksheets["Gift"], LsGetRptMDV4Gift);
                    __excel.Worksheets["Gift"].Name = Lang.txtCOMP;
                }

                // 9. 活動(海外團 + 節目 ) + 喜好, Sheet: Act_Int_Activity, Act_Int_Interest_Agent, Act_Int_Interest_Boss, Remark: 喜好已有Coding, 在function GenSection1
                /*TODO*/
                if (pPreferenceFlag == "Y") {
                    GenActivity(_PrintDate, __excel.Worksheets["Act_Int_Activity"], LsGetRptMDV4CorpEvent, LsGetRptMDV4ForeignTour);
                    __excel.Worksheets["Act_Int_Activity"].Name = Lang.txtAbroad + " • " + Lang.wProgramme;
                    GenActInterestAgent(_PrintDate, __excel.Worksheets["Act_Int_Interest_Agent"], LstGetAgentPreferenceAndInterestV2);
                    __excel.Worksheets["Act_Int_Interest_Agent"].Name = Lang.wActivity + " • " + Lang.txtInterest + " • " + Lang.txtAuthIndentityAgent;
                }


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


                int height = __agentPhotoMaxHeight;
                int width = __agentPhotoMaxWidth;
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

        private List<RptInterestDataModel> ConvertInterestDataModel(List<List<AgentPreferenceAndInterestV2datasetModel>> LstAgentPreferenceAndInterest, string InterestType) {
            List<RptInterestDataModel> InterestLst = new List<RptInterestDataModel>();
            List<RptInterestDataModel> _tmpLst = new List<RptInterestDataModel>();

            foreach (List<AgentPreferenceAndInterestV2datasetModel> InterestData in LstAgentPreferenceAndInterest) {

                if (InterestData[0].wCName != InterestType || InterestData.Count < 3) continue;
                string type = InterestData[2].wCName;
                string description = "";
                if (InterestData.Count == 4) {
                    description = InterestData[3].wIsOthers == 'Y' ? "" : InterestData[3].wCName;
                    if (InterestData[3].wIsOthers == 'Y') {
                        description += InterestData[3].wValue;
                    }
                } else {

                    description += InterestData[2].wValue;

                }

                RptInterestDataModel data = new RptInterestDataModel() {
                    wCode = InterestData[2].wCode,
                    wHeader = InterestData[1].wCName,
                    wType = type,
                    wDescription = description,
                    wTick = InterestData[1].wIsNegative == 'Y' ? false : true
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
            _tmpLst.OrderBy(a => a.wHeader);

            return _tmpLst;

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




        private string FormatAgentInfoAmount(decimal pValue, string format = ConstantString.STR_AMT_FORMAT_PART_NOPOINT) {
            if (pValue != 0) {
                return (pValue / 10000).ToString(format);
            }
            return "0";
        }

        private string FormatCreditInfoAmt(decimal pTTlValue, decimal pOwnValue, string format = ConstantString.STR_AMT_FORMAT_PART_NOPOINT) {
            string ttl;
            string own;

            ttl = pTTlValue != 0 ? (pTTlValue / 10000).ToString(format) : "0";
            own = pOwnValue != 0 ? "(" + (pOwnValue / 10000).ToString(format) + ")" : "(0)";

            return ttl + own;
        }

        private string GetMthText(int pMth) {
            string result = pMth.ToString();

            if (result.Length == 1) return String.Format("{0}{1}", 0, result);

            return result;
        }
        private bool checkDtlValueEmpty(bool noData, string pType, GetMDWinDTLResult pGetMDWinDTLResult) {
            /*
            string Rolling = pGetMDWinDTLResult.wRolling == 0 ? "0" : FormatDtlAmountDisplay("Rolling", pGetMDWinDTLResult.wRolling);
            string WinLoss = pGetMDWinDTLResult.wWinLoss == 0 ? "0" : FormatDtlAmountDisplay("WinLoss", pGetMDWinDTLResult.wWinLoss);
            string WinLossPercert = pGetMDWinDTLResult.wRolling != 0 && pGetMDWinDTLResult.wWinLoss != 0 ?
                    FormatDtlAmountDisplay("WinLossPercert", (pGetMDWinDTLResult.wWinLoss / pGetMDWinDTLResult.wRolling) * -100) : "-";
            string ReturnM = pGetMDWinDTLResult.wReturnM == 0 ? "0" : FormatDtlAmountDisplay("ReturnM", pGetMDWinDTLResult.wReturnM);
            string ReturnW = pGetMDWinDTLResult.wReturnW == 0 ? "0" : FormatDtlAmountDisplay("ReturnW", pGetMDWinDTLResult.wReturnW);
            string ExpireDue = pGetMDWinDTLResult.wExpireDue == 0 ? "0" : FormatDtlAmountDisplay("ExpireDue", pGetMDWinDTLResult.wExpireDue);
            string PlaceCnt = pGetMDWinDTLResult.wPlaceCnt == 0 ? "0" : FormatDtlAmountDisplay("PlaceCnt", pGetMDWinDTLResult.wPlaceCnt); ;
            string MaxCustCapital = pGetMDWinDTLResult.wMaxCustCapital == 0 ? "0" : FormatDtlAmountDisplay("MaxCustCapital", pGetMDWinDTLResult.wMaxCustCapital); ;

            string cash = pGetMDWinDTLResult.wCash == 0 ? "0" : FormatDtlAmountDisplay("Cash", pGetMDWinDTLResult.wCash);
            string marker = pGetMDWinDTLResult.wMarker == 0 ? "0" : FormatDtlAmountDisplay("Marker", pGetMDWinDTLResult.wMarker);
            */
            switch (pType) {
                case "I":
                    if (pGetMDWinDTLResult.wPlaceCnt != 0 || pGetMDWinDTLResult.wMaxCustCapital != 0 || pGetMDWinDTLResult.wExpireDue != 0 || pGetMDWinDTLResult.wReturnW != 0 || pGetMDWinDTLResult.wReturnM != 0) {
                        noData = false;
                    }
                    return noData;
                case "A":
                    //
                    if (pGetMDWinDTLResult.wCash != 0 || pGetMDWinDTLResult.wMarker != 0 || pGetMDWinDTLResult.wRolling != 0 || pGetMDWinDTLResult.wWinLoss != 0 || (pGetMDWinDTLResult.wRolling != 0 && pGetMDWinDTLResult.wWinLoss != 0)) {
                        noData = false;
                    }
                    return noData;

                case "B":
                    //B Column
                    if (pGetMDWinDTLResult.wCash != 0 || pGetMDWinDTLResult.wMarker != 0 || pGetMDWinDTLResult.wRolling != 0 || pGetMDWinDTLResult.wWinLoss != 0 || (pGetMDWinDTLResult.wRolling != 0 && pGetMDWinDTLResult.wWinLoss != 0)) {
                        noData = false;
                    }
                    return noData;

                case "Y":
                    //Y Column
                    //pWS.Cells["W" + pCurRow].Value = cash;
                    //pWS.Cells["X" + pCurRow].Value = marker;
                    if (pGetMDWinDTLResult.wRolling != 0 || pGetMDWinDTLResult.wWinLoss != 0 || (pGetMDWinDTLResult.wRolling != 0 && pGetMDWinDTLResult.wWinLoss != 0)) {
                        noData = false;
                    }
                    return noData;

                case "F":
                    //F Column
                    //pWS.Cells["W" + pCurRow].Value = cash;
                    //pWS.Cells["X" + pCurRow].Value = marker;
                    if (pGetMDWinDTLResult.wRolling != 0 || pGetMDWinDTLResult.wWinLoss != 0 || (pGetMDWinDTLResult.wRolling != 0 && pGetMDWinDTLResult.wWinLoss != 0)) {
                        noData = false;
                    }
                    return noData;

            }


            return noData;
        }


        private void SetDtlValueToCell(ExcelWorksheet pWS, int pCurRow, string pType, string pMthColVal,
                GetMDWinDTLResult pGetMDWinDTLResult) {
            string Rolling = pGetMDWinDTLResult.wRolling == 0 ? "0" : FormatDtlAmountDisplay("Rolling", pGetMDWinDTLResult.wRolling);
            string WinLoss = pGetMDWinDTLResult.wWinLoss == 0 ? "0" : FormatDtlAmountDisplay("WinLoss", pGetMDWinDTLResult.wWinLoss);
            string WinLossPercert = pGetMDWinDTLResult.wRolling != 0 && pGetMDWinDTLResult.wWinLoss != 0 ?
                    FormatDtlAmountDisplay("WinLossPercert", (pGetMDWinDTLResult.wWinLoss / pGetMDWinDTLResult.wRolling) * -100) : "-";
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
                    pWS.Cells["D" + pCurRow].Value = PlaceCnt + "次";
                    pWS.Cells["E" + pCurRow].Value = MaxCustCapital;
                    pWS.Cells["F" + pCurRow].Value = ExpireDue + "次";
                    pWS.Cells["G" + pCurRow].Value = ReturnW;
                    pWS.Cells["I" + pCurRow].Value = ReturnM;
                    break;
                case "A":
                    pWS.Cells["B" + pCurRow].Value = pMthColVal;
                    pWS.Cells["D" + pCurRow].Value = cash;
                    pWS.Cells["E" + pCurRow].Value = marker;
                    pWS.Cells["F" + pCurRow].Value = Rolling;
                    pWS.Cells["H" + pCurRow].Value = WinLoss;
                    pWS.Cells["J" + pCurRow].Value = WinLossPercert;
                    break;
                case "B":
                    //B Column
                    pWS.Cells["B" + pCurRow].Value = pMthColVal;
                    pWS.Cells["D" + pCurRow].Value = cash;
                    pWS.Cells["E" + pCurRow].Value = marker;
                    pWS.Cells["F" + pCurRow].Value = Rolling;
                    pWS.Cells["H" + pCurRow].Value = WinLoss;
                    pWS.Cells["J" + pCurRow].Value = WinLossPercert;
                    break;

                case "Y":
                    //Y Column
                    pWS.Cells["B" + pCurRow].Value = pMthColVal;
                    // pWS.Cells["W" + pCurRow].Value = cash;
                    //pWS.Cells["X" + pCurRow].Value = marker;
                    pWS.Cells["D" + pCurRow].Value = Rolling;
                    pWS.Cells["G" + pCurRow].Value = WinLoss;
                    pWS.Cells["I" + pCurRow].Value = WinLossPercert;
                    break;

                case "F":
                    //F Column
                    //pWS.Cells["AA" + pCurRow].Value = pMthColVal;
                    //  pWS.Cells["AD" + pCurRow].Value = cash;
                    //   pWS.Cells["AE" + pCurRow].Value = marker;
                    pWS.Cells["B" + pCurRow].Value = pMthColVal;
                    pWS.Cells["D" + pCurRow].Value = Rolling;
                    pWS.Cells["G" + pCurRow].Value = WinLoss;
                    pWS.Cells["I" + pCurRow].Value = WinLossPercert;
                    break;

                default:
                    break;
            }
        }

        private string FormatDtlAmountDisplay(string pAmountType, decimal pValue, bool pForceUsingDecimalPlace = false, string pDecimalPlaceFormat = ConstantString.STR_AMT_FORMAT_TWO) {
            if (pValue != 0) {
                switch (pAmountType) {
                    case "WinLoss":
                    case "ReturnM":
                    case "ReturnW":
                    case "Cash":
                    case "Marker":
                        if (pForceUsingDecimalPlace)
                            return (pValue / 10000).ToString(pDecimalPlaceFormat);
                        else if (pIncludeDecimal == "Y")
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

            ws.Cells["C3"].Value = pShowSubLevel == "Y" ? Lang.txtMDWinlossData : Lang.txtMDWinlossData_NoSubLv;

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
              new AnchorCell(ws.Columns["B"], ws.Rows[8], 300000, 0), 350, 350,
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
                new AnchorCell(ws.Columns["B"], ws.Rows[28], 300000, 0), 350, 350,
                ExcelPictureFormat.Png);
            #endregion


            #region 產品分佈
            List<ChartSeriesModel> _chart_ProHistory = new List<ChartSeriesModel>();
            List<ChartSeriesModel> _chart2_ProHistory = new List<ChartSeriesModel>();

            ws.Cells["C48"].Value = pShowSubLevel == "Y" ? Lang.txtMDWinlossData : Lang.txtMDWinlossData_NoSubLv;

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
                 new AnchorCell(ws.Columns["B"], ws.Rows[51], 300000, 0), 350, 350,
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
               new AnchorCell(ws.Columns["B"], ws.Rows[71], 300000, 0), 350, 350,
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
                    ws.Cells["G18"].Value = _percent;
                    ws.Cells["H18"].Value = _amount;
                    break;
                case "Area_AustraliaHKD":
                    ws.Cells["G19"].Value = _percent;
                    ws.Cells["H19"].Value = _amount;
                    break;
                case "Area_AustraliaCNY":
                    ws.Cells["G20"].Value = _percent;
                    ws.Cells["H20"].Value = _amount;
                    break;
                case "Area_Cambodia":
                    ws.Cells["L14"].Value = _percent;
                    ws.Cells["M14"].Value = _amount;
                    break;
                case "Area_CambodiaHKD":
                    ws.Cells["L15"].Value = _percent;
                    ws.Cells["M15"].Value = _amount;
                    break;
                case "Area_CambodiaCNY":
                    ws.Cells["L16"].Value = _percent;
                    ws.Cells["M16"].Value = _amount;
                    break;
                case "Area_Foreign":
                    ws.Cells["L6"].Value = _percent;
                    ws.Cells["M6"].Value = _amount;
                    break;
                case "Area_ForeignHKD":
                    ws.Cells["L7"].Value = _percent;
                    ws.Cells["M7"].Value = _amount;
                    break;
                case "Area_ForeignCNY":
                    ws.Cells["L8"].Value = _percent;
                    ws.Cells["M8"].Value = _amount;
                    break;
                case "Area_Korea":
                    ws.Cells["G14"].Value = _percent;
                    ws.Cells["H14"].Value = _amount;
                    break;
                case "Area_KoreaHKD":
                    ws.Cells["G15"].Value = _percent;
                    ws.Cells["H15"].Value = _amount;
                    break;
                case "Area_KoreaCNY":
                    ws.Cells["G16"].Value = _percent;
                    ws.Cells["H16"].Value = _amount;
                    break;
                case "Area_Macau":
                    ws.Cells["G6"].Value = _percent;
                    ws.Cells["H6"].Value = _amount;
                    break;
                case "Area_MacauHKD":
                    ws.Cells["G7"].Value = _percent;
                    ws.Cells["H7"].Value = _amount;
                    break;
                case "Area_MacauCNY":
                    ws.Cells["G8"].Value = _percent;
                    ws.Cells["H8"].Value = _amount;
                    break;
                case "Area_Philippines":
                    ws.Cells["G10"].Value = _percent;
                    ws.Cells["H10"].Value = _amount;
                    break;
                case "Area_PhilippinesHKD":
                    ws.Cells["G11"].Value = _percent;
                    ws.Cells["H11"].Value = _amount;
                    break;
                case "Area_PhilippinesCNY":
                    ws.Cells["G12"].Value = _percent;
                    ws.Cells["H12"].Value = _amount;
                    break;
                case "Area_Vietnam":
                    ws.Cells["L10"].Value = _percent;
                    ws.Cells["M10"].Value = _amount;
                    break;
                case "Area_VietnamHKD":
                    ws.Cells["L11"].Value = _percent;
                    ws.Cells["M11"].Value = _amount;
                    break;
                case "Area_VietnamCNY":
                    ws.Cells["L12"].Value = _percent;
                    ws.Cells["M12"].Value = _amount;
                    break;


                case "Area_Australia_2":
                    ws.Cells["G38"].Value = _percent;
                    ws.Cells["H38"].Value = _amount;
                    break;
                case "Area_AustraliaHKD_2":
                    ws.Cells["G39"].Value = _percent;
                    ws.Cells["H39"].Value = _amount;
                    break;
                case "Area_AustraliaCNY_2":
                    ws.Cells["G40"].Value = _percent;
                    ws.Cells["H40"].Value = _amount;
                    break;
                case "Area_Cambodia_2":
                    ws.Cells["L34"].Value = _percent;
                    ws.Cells["M34"].Value = _amount;
                    break;
                case "Area_CambodiaHKD_2":
                    ws.Cells["L35"].Value = _percent;
                    ws.Cells["M35"].Value = _amount;
                    break;
                case "Area_CambodiaCNY_2":
                    ws.Cells["L36"].Value = _percent;
                    ws.Cells["M36"].Value = _amount;
                    break;
                case "Area_Foreign_2":
                    ws.Cells["L26"].Value = _percent;
                    ws.Cells["M26"].Value = _amount;
                    break;
                case "Area_ForeignHKD_2":
                    ws.Cells["L27"].Value = _percent;
                    ws.Cells["M27"].Value = _amount;
                    break;
                case "Area_ForeignCNY_2":
                    ws.Cells["L28"].Value = _percent;
                    ws.Cells["M28"].Value = _amount;
                    break;
                case "Area_Korea_2":
                    ws.Cells["G34"].Value = _percent;
                    ws.Cells["H34"].Value = _amount;
                    break;
                case "Area_KoreaHKD_2":
                    ws.Cells["G35"].Value = _percent;
                    ws.Cells["H35"].Value = _amount;
                    break;
                case "Area_KoreaCNY_2":
                    ws.Cells["G36"].Value = _percent;
                    ws.Cells["H36"].Value = _amount;
                    break;
                case "Area_Macau_2":
                    ws.Cells["G26"].Value = _percent;
                    ws.Cells["H26"].Value = _amount;
                    break;
                case "Area_MacauHKD_2":
                    ws.Cells["G27"].Value = _percent;
                    ws.Cells["H27"].Value = _amount;
                    break;
                case "Area_MacauCNY_2":
                    ws.Cells["G28"].Value = _percent;
                    ws.Cells["H28"].Value = _amount;
                    break;
                case "Area_Philippines_2":
                    ws.Cells["G30"].Value = _percent;
                    ws.Cells["H30"].Value = _amount;
                    break;
                case "Area_PhilippinesHKD_2":
                    ws.Cells["G31"].Value = _percent;
                    ws.Cells["H31"].Value = _amount;
                    break;
                case "Area_PhilippinesCNY_2":
                    ws.Cells["G32"].Value = _percent;
                    ws.Cells["H32"].Value = _amount;
                    break;
                case "Area_Vietnam_2":
                    ws.Cells["L30"].Value = _percent;
                    ws.Cells["M30"].Value = _amount;
                    break;
                case "Area_VietnamHKD_2":
                    ws.Cells["L31"].Value = _percent;
                    ws.Cells["M31"].Value = _amount;
                    break;
                case "Area_VietnamCNY_2":
                    ws.Cells["L32"].Value = _percent;
                    ws.Cells["M32"].Value = _amount;
                    break;


                case "Product_Rolling_A":
                    ws.Cells["G51"].Value = _percent;
                    ws.Cells["H51"].Value = _amount;
                    break;
                case "Product_Rolling_AHKD":
                    ws.Cells["G52"].Value = _percent;
                    ws.Cells["H52"].Value = _amount;
                    break;
                case "Product_Rolling_ACNY":
                    ws.Cells["G53"].Value = _percent;
                    ws.Cells["H53"].Value = _amount;
                    break;
                case "Product_Rolling_B":
                    ws.Cells["G55"].Value = _percent;
                    ws.Cells["H55"].Value = _amount;
                    break;
                case "Product_Rolling_BHKD":
                    ws.Cells["G56"].Value = _percent;
                    ws.Cells["H56"].Value = _amount;
                    break;
                case "Product_Rolling_BCNY":
                    ws.Cells["G57"].Value = _percent;
                    ws.Cells["H57"].Value = _amount;
                    break;
                case "Product_Rolling_EasyBet":
                    ws.Cells["L55"].Value = _percent;
                    ws.Cells["M55"].Value = _amount;
                    break;
                case "Product_Rolling_EasyBetHKD":
                    ws.Cells["L56"].Value = _percent;
                    ws.Cells["M56"].Value = _amount;
                    break;
                case "Product_Rolling_EasyBetCNY":
                    ws.Cells["L57"].Value = _percent;
                    ws.Cells["M57"].Value = _amount;
                    break;
                case "Product_Rolling_Foreign":
                    ws.Cells["L59"].Value = _percent;
                    ws.Cells["M59"].Value = _amount;
                    break;
                case "Product_Rolling_ForeignHKD":
                    ws.Cells["L60"].Value = _percent;
                    ws.Cells["M60"].Value = _amount;
                    break;
                case "Product_Rolling_ForeignCNY":
                    ws.Cells["L61"].Value = _percent;
                    ws.Cells["M61"].Value = _amount;
                    break;
                case "Product_Rolling_Op":
                    ws.Cells["G59"].Value = _percent;
                    ws.Cells["H59"].Value = _amount;
                    break;
                case "Product_Rolling_OpHKD":
                    ws.Cells["G60"].Value = _percent;
                    ws.Cells["H60"].Value = _amount;
                    break;
                case "Product_Rolling_OpCNY":
                    ws.Cells["G61"].Value = _percent;
                    ws.Cells["H61"].Value = _amount;
                    break;
                case "Product_Rolling_Tel":
                    ws.Cells["L51"].Value = _percent;
                    ws.Cells["M51"].Value = _amount;
                    break;
                case "Product_Rolling_TelHKD":
                    ws.Cells["L52"].Value = _percent;
                    ws.Cells["M52"].Value = _amount;
                    break;
                case "Product_Rolling_TelCNY":
                    ws.Cells["L53"].Value = _percent;
                    ws.Cells["M53"].Value = _amount;
                    break;

                case "Product_Rolling_A_2":
                    ws.Cells["G71"].Value = _percent;
                    ws.Cells["H71"].Value = _amount;
                    break;
                case "Product_Rolling_AHKD_2":
                    ws.Cells["G72"].Value = _percent;
                    ws.Cells["H72"].Value = _amount;
                    break;
                case "Product_Rolling_ACNY_2":
                    ws.Cells["G73"].Value = _percent;
                    ws.Cells["H73"].Value = _amount;
                    break;
                case "Product_Rolling_B_2":
                    ws.Cells["G75"].Value = _percent;
                    ws.Cells["H75"].Value = _amount;
                    break;
                case "Product_Rolling_BHKD_2":
                    ws.Cells["G76"].Value = _percent;
                    ws.Cells["H76"].Value = _amount;
                    break;
                case "Product_Rolling_BCNY_2":
                    ws.Cells["G77"].Value = _percent;
                    ws.Cells["H77"].Value = _amount;
                    break;
                case "Product_Rolling_EasyBet_2":
                    ws.Cells["L75"].Value = _percent;
                    ws.Cells["M75"].Value = _amount;
                    break;
                case "Product_Rolling_EasyBetHKD_2":
                    ws.Cells["L76"].Value = _percent;
                    ws.Cells["M76"].Value = _amount;
                    break;
                case "Product_Rolling_EasyBetCNY_2":
                    ws.Cells["L77"].Value = _percent;
                    ws.Cells["M77"].Value = _amount;
                    break;
                case "Product_Rolling_Foreign_2":
                    ws.Cells["L79"].Value = _percent;
                    ws.Cells["M79"].Value = _amount;
                    break;
                case "Product_Rolling_ForeignHKD_2":
                    ws.Cells["L80"].Value = _percent;
                    ws.Cells["M80"].Value = _amount;
                    break;
                case "Product_Rolling_ForeignCNY_2":
                    ws.Cells["L81"].Value = _percent;
                    ws.Cells["M81"].Value = _amount;
                    break;
                case "Product_Rolling_Op_2":
                    ws.Cells["G79"].Value = _percent;
                    ws.Cells["H79"].Value = _amount;
                    break;
                case "Product_Rolling_OpHKD_2":
                    ws.Cells["G80"].Value = _percent;
                    ws.Cells["H80"].Value = _amount;
                    break;
                case "Product_Rolling_OpCNY_2":
                    ws.Cells["G81"].Value = _percent;
                    ws.Cells["H81"].Value = _amount;
                    break;
                case "Product_Rolling_Tel_2":
                    ws.Cells["L71"].Value = _percent;
                    ws.Cells["M71"].Value = _amount;
                    break;
                case "Product_Rolling_TelHKD_2":
                    ws.Cells["L72"].Value = _percent;
                    ws.Cells["M72"].Value = _amount;
                    break;
                case "Product_Rolling_TelCNY_2":
                    ws.Cells["L73"].Value = _percent;
                    ws.Cells["M73"].Value = _amount;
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
            series1.LabelsVisibility = DefaultBoolean.True;
            series2.LabelsVisibility = DefaultBoolean.True;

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



        #region 舊Section function, 可Clone出來 rename 用

        private void GenSection1(string pPrintDate, string pUser, string pYear, MemoryStream wPhoto, MemoryStream wBossPhoto, ExcelWorksheet _ws, List<GetRptMDV4WinLossInfoResult> LstMDInfo,
           List<GetRptMDV4LabelResult> LstAgentLabel, List<GetRptMDAgentRelationResult> LstAgentRelation, List<GetFollowTeamMember_ByAgentCodeInResult> LstTeamFollow, List<List<AgentPreferenceAndInterestV2datasetModel>> LstAgentPreferenceAndInterest) {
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
            _ws.Columns[2].Width = 4000; //6 character, 7character = 4800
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
            _ws.Columns[16].Width = 4300;
            /*
            void FormatFreeStyle(ExcelWorkshee,pColumn,pRow, pBackColor, pOutsideColor,pTextColor, pSize, HorizontalAlignmentStyle.Center, IsRange, pToColumn, pIsMerge,  pFromMerge,pToMerge, IsWrapText = false, VerticalAlignmentStyle pVerticalAlignmentStyle = VerticalAlignmentStyle.Center,
                    UnderlineStyle pUnderlineStyle = UnderlineStyle.None, int pExcelFontWeight = ExcelFont.NormalWeight, MultipleBorders pMultipleBorders = MultipleBorders.Outside,
                    GemBox.Spreadsheet.LineStyle pBorderStyle = GemBox.Spreadsheet.LineStyle.Thin, string pFontName = "Meiryo", int pWrapTextheight = 5)
*/

            _ws.Cells["G1"].Value = Lang.global_txtAgentInfo;
            _ws.Cells["O1"].Value = pUpdBy + Environment.NewLine + pPrintDate;
            FormatFreeStyle(_ws, "A", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 480, HorizontalAlignmentStyle.Center,
             true, "N", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "A", 0, _TitleBackColor, _TitleBackColor, _TitleTextColor, 440, HorizontalAlignmentStyle.Center,
              false, "", true, 6, 10);
            FormatFreeStyle(_ws, "O", 0, _TitleBackColor, _TitleBackColor, _TitleTextColor, 280, HorizontalAlignmentStyle.Center,
                false, "", false, 14, 16);

            _ws.Cells["G1"].Row.Height = _ws.Cells["G1"].Row.Height + 800;
            _ws.NamedRanges.SetPrintTitles(_ws.Rows[0], 1);

            //戶口
            #region
            _ws.Cells["B3"].Value = " " + Lang.txtBasicInfo;
            FormatFreeStyle(_ws, "A", 2, _SubTitleColor, _SubTitleColor, _TitleTextColor, 440, HorizontalAlignmentStyle.Left,
            false, "", true, 0, 16, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);


            string _NickName = string.IsNullOrEmpty(LstMDInfo[0].wNickName) ? "" : "(" + LstMDInfo[0].wNickName + ")";

            _ws.Cells["B6"].Value = LstMDInfo[0].wAgentCode_Old.ToString() + " " + LstMDInfo[0].wCName.ToString() + _NickName;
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
            _ws.Cells["E" + (CurrRow + 1)].Value = (LstMDInfo[0].wBirthDate ?? DateTime.Today).ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY);
            FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 1, 2, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "E", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 4, 6);

            _ws.Cells["I" + (CurrRow + 1)].Value = Lang.txtAge;
            _ws.Cells["K" + (CurrRow + 1)].Value = LstMDInfo[0].wAge.ToString();
            FormatFreeStyle(_ws, "I", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 400, HorizontalAlignmentStyle.Right, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "K", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left);

            CurrRow += 2;


            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wAgentCreateDate;
            _ws.Cells["E" + (CurrRow + 1)].Value = (LstMDInfo[0].wCreateDate ?? DateTime.Today).ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY)
                + "(" + (DateTime.Today - LstMDInfo[0].wCreateDate.Value).TotalDays.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT) + Lang.wDay + ")";
            FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 1, 2, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "E", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 4, 8);

            CurrRow += 3;

            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtAgentCategories;
            FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 1, 2, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);

            int _labelRow = 0;

            if (LstAgentLabel.Count > 0) {
                int _labelCount = 1;

                foreach (GetRptMDV4LabelResult _label in LstAgentLabel) {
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
                        FormatFreeStyle(_ws, "B", CurrRow + _labelRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 1, 2, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);

                    } else {
                        _labelCount += 2;
                        FormatFreeStyle(_ws, "B", CurrRow + _labelRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 1, 2, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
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
                } else if (_agentRow > 10 && !_isBreak) {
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

                string MDNickName = string.IsNullOrEmpty(LstMDInfo[0].wMDBossNickName) ? "" : "(" + LstMDInfo[0].wMDBossNickName + ")";

                _ws.Cells["B" + (CurrRow + 1)].Value = LstMDInfo[0].wMDBossName + MDNickName;
                FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 480, HorizontalAlignmentStyle.Left, false, "", true, 1, 4, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);

                CurrRow += 3;
                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtRegionTitle + Environment.NewLine + "(" + Lang.txtNationText + "/" + Lang.txtProvince_County_City + ")";
                _ws.Cells["E" + (CurrRow + 1)].Value = LstMDInfo[0].wMDBossProvince;

                FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 1, 2, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "E", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 4, 6, true);
                _ws.Cells["B" + (CurrRow + 1)].Style.WrapText = true;

                _ws.Cells["I" + (CurrRow + 1)].Value = Lang.wGender;
                _ws.Cells["K" + (CurrRow + 1)].Value = LstMDInfo[0].wMDBossSex == 'M' ? Lang.txtSexOptM : Lang.txtSexOptF;
                FormatFreeStyle(_ws, "I", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 400, HorizontalAlignmentStyle.Right, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "K", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left);

                CurrRow += 3;
                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wBirthDate;
                _ws.Cells["E" + (CurrRow + 1)].Value = (LstMDInfo[0].wMDBossBirthDate ?? DateTime.Today).ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY);
                FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 1, 2, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "E", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 4, 6);

                _ws.Cells["I" + (CurrRow + 1)].Value = Lang.txtAge;
                _ws.Cells["K" + (CurrRow + 1)].Value = LstMDInfo[0].wMDBossAge;
                FormatFreeStyle(_ws, "I", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 400, HorizontalAlignmentStyle.Right, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "K", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left);
                CurrRow += 10;


                if (!_isAgentBreak)
                    _ws.HorizontalPageBreaks.Add(CurrRow);
            } else {
                CurrRow++;
                _ws.Cells["B" + (CurrRow + 1)].Value = " " + Lang.txt_RptMDBossInfo;
                FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _TitleTextColor, 440, HorizontalAlignmentStyle.Left, false, "", true, 0, 16, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                CurrRow++;
                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtNoRelativeData;
                FormatFreeStyle(_ws, "A", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 1, 16, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);

                CurrRow++;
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
            FormatFreeStyle(_ws, "A", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
            FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 1, 3, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
            FormatFreeStyle(_ws, "E", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 4, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
            FormatFreeStyle(_ws, "H", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 7, 11, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
            FormatFreeStyle(_ws, "M", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 12, 16, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
            if (LstMDInfo[0].wUplvlAgentLevel >= 3) {

                _ws.Cells["B" + (CurrRow + 1)].Value = LstMDInfo[0].wUplvlAgentCode_Display;
                _ws.Cells["E" + (CurrRow + 1)].Value = Share.Global.OptionLst.AgentIdentityDtlV2Lst.Options.Where(x => x.Key == LstMDInfo[0].wUplvlAgentIdentity).Select(x => x.Title).FirstOrDefault() ?? "";
                _ws.Cells["H" + (CurrRow + 1)].Value = !string.IsNullOrEmpty(LstMDInfo[0].wUplvlAgentCName) ? LstMDInfo[0].wUplvlAgentCName + (string.IsNullOrEmpty(LstMDInfo[0].wUplvlAgentNickName) ? "" : "(" + LstMDInfo[0].wUplvlAgentNickName + ")") : "";
                _ws.Cells["M" + (CurrRow + 1)].Value = !string.IsNullOrEmpty(LstMDInfo[0].wUplvlMDBossCName) ? LstMDInfo[0].wUplvlMDBossCName + (string.IsNullOrEmpty(LstMDInfo[0].wUplvlMDBossNickName) ? "" : "(" + LstMDInfo[0].wUplvlMDBossNickName + ")") : Lang.txtNoRelativeData;
                CurrRow++;
            } else {
                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtNoRelativeData;
                CurrRow++;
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
                    _ws.Cells["H" + (CurrRow + 1)].Value = item.wCName + (string.IsNullOrEmpty(item.wNickName) ? "" : "(" + item.wNickName + ")");
                    _ws.Cells["M" + (CurrRow + 1)].Value = !string.IsNullOrEmpty(item.wMDBossCName) ? item.wMDBossCName + (string.IsNullOrEmpty(item.wMDBossNickName) ? "" : " - (" + item.wMDBossNickName + ")") : Lang.txtNoRelativeData;

                    FormatFreeStyle(_ws, "A", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                    FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 1, 3, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                    FormatFreeStyle(_ws, "E", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 4, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                    FormatFreeStyle(_ws, "H", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 7, 11, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                    FormatFreeStyle(_ws, "M", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 12, 16, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                    CurrRow++;
                }
            } else {
                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtNoRelativeData;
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
                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtNoRelativeData;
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
                    _ws.Cells["M" + (CurrRow + 1)].Value = !string.IsNullOrEmpty(nickname) ? nickname : Lang.txtNoRelativeData;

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
                    _ws.Cells["M" + (CurrRow + 1)].Value = !string.IsNullOrEmpty(nickname) ? nickname : Lang.txtNoRelativeData;

                    FormatFreeStyle(_ws, "A", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 1, 3, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                    FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 1, 3, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                    FormatFreeStyle(_ws, "E", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 4, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                    FormatFreeStyle(_ws, "H", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 7, 11, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                    FormatFreeStyle(_ws, "M", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 12, 16, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                    CurrRow++;

                }

            }

            #endregion

            //interest
            #region 喜好 移到活動喜好

            ////_ws.Cells["G1"].Value = Lang.global_txtAgentInfo;
            ////_ws.Cells["O1"].Value = pUpdBy + Environment.NewLine + pPrintDate;
            ////FormatFreeStyle(_ws, "A", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 480, HorizontalAlignmentStyle.Center,
            //// true, "N", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            ////FormatFreeStyle(_ws, "A", 0, _TitleBackColor, _TitleBackColor, _TitleTextColor, 440, HorizontalAlignmentStyle.Center,
            ////  false, "", true, 6, 10);
            ////FormatFreeStyle(_ws, "O", 0, _TitleBackColor, _TitleBackColor, _TitleTextColor, 280, HorizontalAlignmentStyle.Center, false, "", false, 14, 16);

            ////_ws.Cells["G1"].Row.Height = _ws.Cells["G1"].Row.Height + 800;
            ////_ws.NamedRanges.SetPrintTitles(_ws.Rows[CurrRow], 1);

            //CurrRow++;
            //_ws.HorizontalPageBreaks.Add(CurrRow);
            //CurrRow++;
            //_ws.Cells["B" + (CurrRow + 1)].Value = " " + Lang.global_txtHabit; //2018-08-24 COLUMN HEADER 錯了: 喜好--->利息數,所以這個改名
            //FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _TitleTextColor, 440, HorizontalAlignmentStyle.Left, false, "", true, 0, 16, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);


            ////食
            //int originalRow = CurrRow + 1;
            //GenInterestData(Lang.txtEat, _ws, LstAgentPreferenceAndInterest, originalRow, ref CurrRow);

            ////住
            //originalRow = CurrRow + 1;
            //GenInterestData(Lang.txtLive, _ws, LstAgentPreferenceAndInterest, originalRow, ref CurrRow);


            ////行
            //originalRow = CurrRow + 1;
            //GenInterestData(Lang.txtWalk, _ws, LstAgentPreferenceAndInterest, originalRow, ref CurrRow);

            ////購
            //originalRow = CurrRow + 1;
            //GenInterestData(Lang.txtShopping, _ws, LstAgentPreferenceAndInterest, originalRow, ref CurrRow);


            ////樂
            //originalRow = CurrRow + 1;
            //GenInterestData(Lang.txtFun, _ws, LstAgentPreferenceAndInterest, originalRow, ref CurrRow);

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
            _ws.Columns[1].Width = 8500;
            _ws.Columns[2].Width = 9850;
            _ws.Columns[3].Width = 5500;
            _ws.Columns[4].Width = 9500;
            _ws.Columns[5].Width = 5500;
            _ws.Columns[6].Width = 5500;
            _ws.Columns[7].Width = 5500;
            _ws.Columns[8].Width = 8000;

            //接觸歷史
            #region 接觸歷史

            _ws.Cells["D1"].Value = Lang.txtComplain + " • " + Lang.txtComment + " • " + Lang.txtContect + " • " + Lang.typeCRMBAR_SCHEDULE_Core + " • " + Lang.txtCOMP + " • " + Lang.txtPoint;
            _ws.Cells["I1"].Value = pUpdBy + Environment.NewLine + pPrintDate;
            _ws.Cells["D1"].Value = Lang.txtComplain + " • " + Lang.txtComment + " • " + Lang.txtContect + " • " + Lang.typeCRMBAR_SCHEDULE_Core + " • " + Lang.txtCOMP + " • " + Lang.txtPoint;
            _ws.Cells["I1"].Value = pUpdBy + Environment.NewLine + pPrintDate;
            FormatFreeStyle(_ws, "A", 0, _TitleBackColor, _TitleBackColor, Color.White, 640, HorizontalAlignmentStyle.Center, true, "H");
            FormatFreeStyle(_ws, "D", 0, _TitleBackColor, _TitleBackColor, Color.White, 640, HorizontalAlignmentStyle.Center, false, "", true, 2, 7, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "I", 0, _TitleBackColor, _TitleBackColor, Color.White, 320, HorizontalAlignmentStyle.Center);



            _ws.NamedRanges.SetPrintTitles(_ws.Rows[0], 1);

            CurrRow += 3;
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

            var GrpLstContactDtl = LstContactDtl.GroupBy(g => new { g.wContentDate, g.wType, g.wContactTypeName }).
                Select(s => new { s.Key.wContentDate, s.Key.wType, s.Key.wContactTypeName, wFollowCName = string.Join(", ", s.Select(i => i.wFollowCName)) }).ToList();

            if (GrpLstContactDtl.Count > 0) {
                foreach (var c in GrpLstContactDtl) {
                    CurrRow++;
                    _ws.Cells["B" + (CurrRow + 1)].Value = c.wContentDate.ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY);
                    _ws.Cells["C" + (CurrRow + 1)].Value = c.wType;
                    _ws.Cells["E" + (CurrRow + 1)].Value = c.wContactTypeName;
                    _ws.Cells["H" + (CurrRow + 1)].Value = c.wFollowCName;

                    FormatFreeStyle(_ws, "A", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Left,
                    false, "", true, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal);
                    FormatFreeStyle(_ws, "B", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Left,
                   false, "", true, 1, 1, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal);
                    FormatFreeStyle(_ws, "C", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Left,
                    false, "", true, 2, 3, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal);

                    FormatFreeStyle(_ws, "E", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Left,
                    false, "", true, 4, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal);

                    FormatFreeStyle(_ws, "H", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Left,
                    false, "", true, 7, 8, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal);

                    _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height + 120;
                }
            }
            CurrRow += 2;
            _ws.HorizontalPageBreaks.Add(CurrRow);


            #endregion

            //前行程資訊
            #region
            CurrRow += 2;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtLastTravelInfo;
            _ws.Cells["I" + (CurrRow + 1)].Value = Lang.txtHKD + " | " + Lang.txtUnitM + "  ";
            FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _GridHeaderTextColor, 500);
            FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor, _SubTitleColor, _GridHeaderTextColor, 500, HorizontalAlignmentStyle.Left,
             false, "", true, 1, 7, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "I", CurrRow, _SubTitleColor, _SubTitleColor, _GridHeaderTextColor, 400, HorizontalAlignmentStyle.Right, false, "", false, 1, 7, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);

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
            FormatFreeStyle(_ws, "I", CurrRow, _SubTitleColor, _SubTitleColor, _GridHeaderTextColor, 400, HorizontalAlignmentStyle.Right, false, "", false, 1, 7, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);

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

        private void GenSection3(string pPrintDate, ExcelWorksheet _ws, List<GetRptMDV4WinLossInfoResult> LstMDInfo, List<GetMDCreditHistoryResult> LstMDCreditHistory) {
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


            _ws.Cells["E1"].Value = Lang.RollSourceType_CREDIT;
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
            _ws.Cells["B" + (CurrRow + 1)].Value = (LstMDInfo[0].wBackDate ?? DateTime.Today).ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY);
            FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Left);
            _ws.Cells["C" + (CurrRow + 1)].Value = LstMDInfo[0].wSolution;
            FormatFreeStyle(_ws, "C", CurrRow, Color.White, Color.White, _ValueTextColor,
                 500, HorizontalAlignmentStyle.Left, false, "", true, 2, 7, true);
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
            FormatFreeStyle(_ws, "A", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Center, false, "", false, 1, 7, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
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
            _ws.Cells["G" + (CurrRow + 1)].Value = Lang.wAgentCreateDate + " : " + (LstMDCreditHistory.Select(s => s.wAgentCreateDate.ToString("yyyy/MM/dd")).FirstOrDefault() ?? "") + "  ";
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

        private void GenSection4(string pPrintDate, DateTime pMonth1, DateTime pMonth2, DateTime pMonth3, ExcelWorksheet _ws, List<GetMDAssetByCurrCodeV2Result> LstMDAsset,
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
            _ws.Columns[3].Width = 6200;
            _ws.Columns[4].Width = 6200;
            _ws.Columns[5].Width = 6200;
            _ws.Columns[6].Width = 6200;
            _ws.Columns[7].Width = 6200;
            _ws.Columns[8].Width = 6200;
            _ws.Columns[9].Width = 7750;
            _ws.Columns[10].Width = 50;


            //資產分佈
            #region
            _ws.Cells["E" + (CurrRow + 1)].Value = Lang.txtAssetsRecord + " • " + Lang.txtCashFlow;
            _ws.Cells["I" + (CurrRow + 1)].Value = pUpdBy + "        " + Environment.NewLine + pPrintDate + "        ";
            FormatFreeStyle(_ws, "A", CurrRow, _TitleBackColor, _TitleBackColor, Color.White,
               720, HorizontalAlignmentStyle.Center, true, "K", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "A", CurrRow, _TitleBackColor, _TitleBackColor, Color.White,
               720, HorizontalAlignmentStyle.Center, false, "", true, 4, 6, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "I", CurrRow, _TitleBackColor, _TitleBackColor, Color.White,
               340, HorizontalAlignmentStyle.Right, false, "", true, 8, 9, IsWrapText: true, pWrapTextheight: 1);
            _ws.NamedRanges.SetPrintTitles(_ws.Rows[0], 1);

            _ws.Cells["B" + (CurrRow + 1)].Row.Height += 200;
            CurrRow++;
            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = "  " + Lang.txtDistributionOfAssets;
            FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor,
               680, HorizontalAlignmentStyle.Left, false, "", true, 0, 8, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);

            _ws.Cells["J" + (CurrRow + 1)].Value = Lang.txtUnitM + "     ";
            FormatFreeStyle(_ws, "J", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500, HorizontalAlignmentStyle.Right, true, "K", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);

            CurrRow++;
            CurrRow++;
            FormatFreeStyle(_ws, "A", CurrRow, _GridHeaderColor, _GridHeaderColor, _SPTextColor, 500);

            _ws.Cells["B" + (CurrRow + 1)].Value = pYear.ToString() + Lang.txtYear;
            FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _GridHeaderColor, _SPTextColor,
               480, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);

            _ws.Cells["C" + (CurrRow + 1)].Value = Lang.txtTotalChipCard;
            FormatFreeStyle(_ws, "C", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor,
               480, HorizontalAlignmentStyle.Center, false, "", true, 2, 3, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);

            _ws.Cells["E" + (CurrRow + 1)].Value = Lang.txtIOUFreeze + Environment.NewLine + "(" + Lang.global_txtCard + ")";
            FormatFreeStyle(_ws, "E", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor,
               480, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);

            _ws.Cells["F" + (CurrRow + 1)].Value = Lang.txtGlobalCaptial;
            FormatFreeStyle(_ws, "F", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor,
               480, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);

            _ws.Cells["G" + (CurrRow + 1)].Value = Lang.txtCRMTotalCredit + Environment.NewLine + " (" + Lang.txtNotIncludeTmpCredit + ")";
            FormatFreeStyle(_ws, "G", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor, 380, HorizontalAlignmentStyle.Center,
                false, "", false, 0, 0, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);

            _ws.Cells["H" + (CurrRow + 1)].Value = Lang.global_txtIOUFreeze + Environment.NewLine + "(M)";
            _ws.Cells["I" + (CurrRow + 1)].Value = Lang.CreditTypeMonRate;
            _ws.Cells["J" + (CurrRow + 1)].Value = Lang.txtTotalInterest;
            FormatFreeStyle(_ws, "H", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor,
               480, HorizontalAlignmentStyle.Center, true, "K", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);

            CurrRow++;
            //_ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtTotalRateHKD;
            int _MDAssetrow = 0;
            foreach (var item in LstMDAsset) {
                //Color _backcolor = _MDAssetrow % 2 == 0 ? Color.FromArgb(242, 242, 242) : Color.White;

                _ws.Cells["B" + (CurrRow + 1)].Value = item.wCurrCode == "" ? Lang.txtTotalRateHKD : item.wCurrCName;
                _ws.Cells["C" + (CurrRow + 1)].Value = item.wBAmount == 0 ? "-" : FormatDtlAmountDisplay("Cash", (item.wBAmount ?? 0), true);
                _ws.Cells["E" + (CurrRow + 1)].Value = item.wHoldChipAmt == 0 ? "-" : FormatDtlAmountDisplay("Cash", (item.wHoldChipAmt ?? 0));
                _ws.Cells["F" + (CurrRow + 1)].Value = item.wCapitalAmt == 0 ? "-" : FormatDtlAmountDisplay("Cash", (item.wCapitalAmt ?? 0));
                _ws.Cells["G" + (CurrRow + 1)].Value = item.wCreditAmt == 0 ? "-" : FormatDtlAmountDisplay("Cash", (item.wCreditAmt ?? 0));
                _ws.Cells["H" + (CurrRow + 1)].Value = item.wFreezeAmt == 0 ? "-" : FormatDtlAmountDisplay("Cash", (item.wFreezeAmt ?? 0));
                _ws.Cells["I" + (CurrRow + 1)].Value = item.wMthInterestAmt == 0 ? "-" : FormatDtlAmountDisplay("Cash", (item.wMthInterestAmt ?? 0));
                _ws.Cells["J" + (CurrRow + 1)].Value = item.wIOUPenalty == 0 ? "-" : FormatDtlAmountDisplay("Cash", (item.wIOUPenalty ?? 0));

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

                FormatFreeStyle(_ws, "J", CurrRow, Color.White, _ValueTextColor, _ValueTextColor,
                480, HorizontalAlignmentStyle.Center, false, "", true, 9, 10, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);

                _ws.Cells["B" + (CurrRow + 1)].Row.Height += 600;

                CurrRow++;
                _MDAssetrow++;
            }

            CurrRow++;


            #endregion

            //資金流
            #region

            //            CurrRow += 3;
            _ws.Cells["B" + (CurrRow + 1)].Value = "  " + Lang.txtCashFlow;
            // FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 640);
            FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 680, HorizontalAlignmentStyle.Left, false, "", true, 0, 7, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);

            //FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor,
            //   640, HorizontalAlignmentStyle.Left, false, "", true, 1, 7, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);

            _ws.Cells["J" + (CurrRow + 1)].Value = Lang.txtHKD + " | " + Lang.txtUnitM + "     ";
            FormatFreeStyle(_ws, "J", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500, HorizontalAlignmentStyle.Right, true, "K", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);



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
               480, HorizontalAlignmentStyle.Center, false, "", true, 8, 10, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);


            CurrRow++;
            int _firstRow = CurrRow;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.global_txtTran;
            _ws.Cells["C" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow1.wCSAmt)) + " | " + Convert.ToInt32(LstAgentFundFlow1.wCSCnt).ToString() + Lang.txtNumberOfTimesShort;
            _ws.Cells["E" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow2.wCSAmt)) + " | " + Convert.ToInt32(LstAgentFundFlow2.wCSCnt).ToString() + Lang.txtNumberOfTimesShort;
            _ws.Cells["G" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlow3.wCSAmt)) + " | " + Convert.ToInt32(LstAgentFundFlow3.wCSCnt).ToString() + Lang.txtNumberOfTimesShort;
            _ws.Cells["I" + (CurrRow + 1)].Value = FormatDtlAmountDisplay("Cash", (LstAgentFundFlowTotal.wCSAmt)) + " | " + Convert.ToInt32(LstAgentFundFlowTotal.wCSCnt).ToString() + Lang.txtNumberOfTimesShort;

            CurrRow++;



            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.MD_txtWithDraw;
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
               480, HorizontalAlignmentStyle.Center, false, "", true, 8, 10, false, VerticalAlignmentStyle.Center,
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

        private void GenSection5_1(string pPrintDate, string pShowSubLevel, string pRegion, ExcelWorksheet _ws, List<GetRptMDV4WinLossMthDtlResult> AllLstMDDtl) {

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
            //   Color _ValueTextColor = Color.FromArgb(142, 142, 142);
            Color _ValueTextColor = Color.FromArgb(75, 70, 63);


            _ws.Columns[0].Width = 200;
            _ws.Columns[1].Width = 1800;
            _ws.Columns[2].Width = 4700;
            _ws.Columns[3].Width = 8500;
            _ws.Columns[4].Width = 8500;
            _ws.Columns[5].Width = 5500;
            _ws.Columns[6].Width = 3500;
            _ws.Columns[7].Width = 5500;
            _ws.Columns[8].Width = 3500;
            _ws.Columns[9].Width = 8000;
            _ws.Columns[10].Width = 500;

            _ws.Cells["E1"].Value = Lang.typeCRMDASH_AGENTACHIEVE_Core;
            _ws.Cells["J1"].Value = pUpdBy + Environment.NewLine + pPrintDate;
            FormatFreeStyle(_ws, "A", 0, _TitleBackColor, _TitleBackColor, Color.White, 640, HorizontalAlignmentStyle.Center,
              true, "I");
            FormatFreeStyle(_ws, "E", 0, _TitleBackColor, _TitleBackColor, Color.White, 640, HorizontalAlignmentStyle.Center,
              false, "", true, 4, 6, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "J", 0, _TitleBackColor, _TitleBackColor, Color.White, 320, HorizontalAlignmentStyle.Right,
              false, "", true, 9, 10, IsWrapText: true, pWrapTextheight: 1);
            _ws.Cells["J1"].Style.Indent += 1;

            _ws.NamedRanges.SetPrintTitles(_ws.Rows[0], 1);

            int reduceHeaderWidth = 50;
            yearCount = 0;

            List<string> _removeYearLst = new List<string>();
            bool noData = true;
            GetMDWinDTLResult _MDWinDtlRst;
            string YearMthText;

            foreach (var _year in _YearLst) {
                noData = true;
                LstMDDtl = AllLstMDDtl.Where(m => m.wYearMth.Contains(_year)).Select(s => s.CastWithPropertyNames<GetRptMDWinLossMthDtl_ByYearResult>()).ToList();
                for (int i = 0; i < 12; i++) {

                    YearMthText = String.Format("{0}{1}", _year, GetMthText(i + 1));

                    _MDWinDtlRst = GetDtlAmountValue(LstMDDtl, "I", YearMthText);
                    noData = checkDtlValueEmpty(noData, "I", _MDWinDtlRst);

                    _MDWinDtlRst = GetDtlAmountValue(LstMDDtl, "A", YearMthText);
                    noData = checkDtlValueEmpty(noData, "A", _MDWinDtlRst);

                    _MDWinDtlRst = GetDtlAmountValue(LstMDDtl, "B", YearMthText);
                    noData = checkDtlValueEmpty(noData, "B", _MDWinDtlRst);

                    _MDWinDtlRst = GetDtlAmountValue(LstMDDtl, "Y", YearMthText);
                    noData = checkDtlValueEmpty(noData, "Y", _MDWinDtlRst);

                    _MDWinDtlRst = GetDtlAmountValue(LstMDDtl, "F", YearMthText);
                    noData = checkDtlValueEmpty(noData, "F", _MDWinDtlRst);

                }
                if (noData == true) {
                    CurrRow++;

                    _ws.Cells["C" + (CurrRow + 1)].Value = _year + " " + Lang.txtNoRelativeData;
                    FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 560, HorizontalAlignmentStyle.Center, false, "", true, 0, 1);
                    FormatFreeStyle(_ws, "C", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 560, HorizontalAlignmentStyle.Left, false, "", true, 2, 10, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                    _removeYearLst.Add(_year);

                    CurrRow++;
                }

            }
            if (_removeYearLst.Count > 0) {

                foreach (var _year in _removeYearLst) {
                    _YearLst.Remove(_year);
                }
                _ws.HorizontalPageBreaks.Add(CurrRow);
                CurrRow++;

            }



            foreach (var _year in _YearLst) {
                //資訊
                #region
                CurrRow++;
                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtInformation;
                // _ws.Cells["C" + (CurrRow + 1)].Value = "A + B + " + Lang.global_txtShortenOperation + " + " + Lang.txtCRMForeign + pShowSubLevel + pRegion;
                _ws.Cells["D" + (CurrRow + 1)].Value = pShowSubLevel == "Y" ? Lang.txtMDWinlossData : Lang.txtMDWinlossData_NoSubLv;
                _ws.Cells["J" + (CurrRow + 1)].Value = Lang.txtHKD + " | " + Lang.txtUnitM;
                _ws.Cells["J" + (CurrRow + 1)].Row.Height -= reduceHeaderWidth;

                FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 560);
                FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 560, HorizontalAlignmentStyle.Center, false, "", true, 1, 2, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "D", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 3, 8, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "J", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 360, HorizontalAlignmentStyle.Center, false, "", true, 9, 10, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);

                LstMDDtl = AllLstMDDtl.Where(m => m.wYearMth.Contains(_year)).Select(s => s.CastWithPropertyNames<GetRptMDWinLossMthDtl_ByYearResult>()).ToList();
                CurrRow++;
                _ws.Cells["B" + (CurrRow + 1)].Value = _year;
                _ws.Cells["D" + (CurrRow + 1)].Value = Lang.txtPlaceCnt;
                _ws.Cells["E" + (CurrRow + 1)].Value = Lang.txtMaxCustCapital;
                _ws.Cells["F" + (CurrRow + 1)].Value = Lang.txtOverDue;
                _ws.Cells["G" + (CurrRow + 1)].Value = Lang.txtWinCReturnM;
                _ws.Cells["I" + (CurrRow + 1)].Value = Lang.txtCashChipCardReturnM;
                _ws.Cells["J" + (CurrRow + 1)].Row.Height -= reduceHeaderWidth;
                FormatFreeStyle(_ws, "A", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleBackColor, 500);
                FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleBackColor,
                  500, HorizontalAlignmentStyle.Center, false, "", true, 1, 2, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "D", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor,
                  500, HorizontalAlignmentStyle.Center, true, "F", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "G", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", true, 6, 7, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "I", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", true, 8, 10, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                _ws.Cells["J" + (CurrRow + 1)].Row.Height -= 50;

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
                      500, HorizontalAlignmentStyle.Center, false, "", true, 1, 2, false, VerticalAlignmentStyle.Center,
                       UnderlineStyle.None, 300, MultipleBorders.Horizontal);
                    FormatFreeStyle(_ws, "D", CurrRow - 1, Color.White, _ValueTextColor, _ValueTextColor,
                      500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                       UnderlineStyle.None, 300, MultipleBorders.Horizontal);
                    FormatFreeStyle(_ws, "E", CurrRow - 1, Color.White, _ValueTextColor, _ValueTextColor,
                      500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                       UnderlineStyle.None, 300, MultipleBorders.Horizontal);
                    FormatFreeStyle(_ws, "F", CurrRow - 1, Color.White, _ValueTextColor, _ValueTextColor,
                      500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                       UnderlineStyle.None, 300, MultipleBorders.Horizontal);
                    FormatFreeStyle(_ws, "G", CurrRow - 1, Color.White, _ValueTextColor, _ValueTextColor,
                    500, HorizontalAlignmentStyle.Center, false, "", true, 6, 7, false, VerticalAlignmentStyle.Center,
                       UnderlineStyle.None, 300, MultipleBorders.Horizontal);
                    FormatFreeStyle(_ws, "I", CurrRow - 1, Color.White, _ValueTextColor, _ValueTextColor,
                      500, HorizontalAlignmentStyle.Center, false, "", true, 8, 10, false, VerticalAlignmentStyle.Center,
                       UnderlineStyle.None, 300, MultipleBorders.Horizontal);

                    _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height + 480;

                }

                CurrRow++;
                SetDtlValueToCell(_ws, CurrRow, "I", Lang.global_AnnualResults, GetTotalAmount(LstMDDtl, _year.ToString(), "I"));
                FormatFreeStyle(_ws, "A", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _GridHdrTextColor,
                    500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                     UnderlineStyle.None, 300, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "B", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _GridHdrTextColor,
                    500, HorizontalAlignmentStyle.Center, false, "", true, 1, 2, false, VerticalAlignmentStyle.Center,
                     UnderlineStyle.None, 300, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "D", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _ValueTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                   UnderlineStyle.None, 300, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "E", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _ValueTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                   UnderlineStyle.None, 300, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "F", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _ValueTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center,
                   UnderlineStyle.None, 300, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "G", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _ValueTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", true, 6, 7, false, VerticalAlignmentStyle.Center,
                     UnderlineStyle.None, 300, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "I", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _ValueTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", true, 8, 10, false, VerticalAlignmentStyle.Center,
                   UnderlineStyle.None, 300, MultipleBorders.Horizontal);

                _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height + 200;
                #endregion

                //A
                #region
                // CurrRow++;
                // _ws.HorizontalPageBreaks.Add(CurrRow);

                CurrRow++;
                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtANumber;
                _ws.Cells["D" + (CurrRow + 1)].Value = pShowSubLevel == "Y" ? Lang.txtMDWinlossData : Lang.txtMDWinlossData_NoSubLv;
                _ws.Cells["J" + (CurrRow + 1)].Value = Lang.txtHKD + " | " + Lang.txtUnitM;
                FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 560, HorizontalAlignmentStyle.Center);
                FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 560, HorizontalAlignmentStyle.Center, false, "", true, 1, 2, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "D", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 3, 8, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "J", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 360, HorizontalAlignmentStyle.Center, false, "", true, 9, 10, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                _ws.Cells["J" + (CurrRow + 1)].Row.Height -= reduceHeaderWidth;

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
                _ws.Cells["D" + (CurrRow + 1)].Value = Lang.txtRollingWithCash;
                _ws.Cells["E" + (CurrRow + 1)].Value = "Marker" + Lang.typeROLLINGDTL_Core;
                _ws.Cells["F" + (CurrRow + 1)].Value = Lang.txtRoll;
                _ws.Cells["H" + (CurrRow + 1)].Value = Lang.txtWinLoss_Cust;
                _ws.Cells["J" + (CurrRow + 1)].Value = Lang.txtWinLossRatio_Comp;
                _ws.Cells["J" + (CurrRow + 1)].Row.Height -= reduceHeaderWidth;
                FormatFreeStyle(_ws, "A", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleBackColor,
                                  500);
                FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleBackColor,
                  500, HorizontalAlignmentStyle.Center, false, "", true, 1, 2, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "D", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor,
                  500, HorizontalAlignmentStyle.Center, true, "E", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "F", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", true, 5, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "H", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", true, 7, 8, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "J", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", true, 9, 10, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                _ws.Cells["J" + (CurrRow + 1)].Row.Height -= 50;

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
                      500, HorizontalAlignmentStyle.Center, false, "", true, 1, 2, false, VerticalAlignmentStyle.Center,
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
                    FormatFreeStyle(_ws, "H", CurrRow - 1, Color.White, _ValueTextColor, _rst.wWinLoss < 0 ? Color.Red : _ValueTextColor,
                      500, HorizontalAlignmentStyle.Center, false, "", true, 7, 8, false, VerticalAlignmentStyle.Center,
                       UnderlineStyle.None, 400, MultipleBorders.Horizontal);

                    decimal _WinLossPercert = _rst.wRolling != 0 && _rst.wWinLoss != 0 ? ((_rst.wWinLoss / _rst.wRolling) * -100) : 0;

                    FormatFreeStyle(_ws, "J", CurrRow - 1, Color.White, _ValueTextColor, _WinLossPercert < 0 ? Color.Red : _ValueTextColor,
                      500, HorizontalAlignmentStyle.Center, false, "", true, 9, 10, false, VerticalAlignmentStyle.Center,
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
                   500, HorizontalAlignmentStyle.Center, false, "", true, 1, 2, false, VerticalAlignmentStyle.Center,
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

                decimal _TotalWinLossPercert = _TotalRst.wRolling != 0 && _TotalRst.wWinLoss != 0 ? ((_TotalRst.wWinLoss / _TotalRst.wRolling) * -100) : 0;

                FormatFreeStyle(_ws, "H", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _TotalRst.wWinLoss < 0 ? Color.Red : _ValueTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", true, 7, 8, false, VerticalAlignmentStyle.Center,
                   UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "J", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _TotalWinLossPercert < 0 ? Color.Red : _ValueTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", true, 9, 10, false, VerticalAlignmentStyle.Center,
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
                _ws.Cells["D" + (CurrRow + 1)].Value = pShowSubLevel == "Y" ? Lang.txtMDWinlossData : Lang.txtMDWinlossData_NoSubLv;
                _ws.Cells["J" + (CurrRow + 1)].Value = Lang.txtHKD + " | " + Lang.txtUnitM; ;
                FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 560, HorizontalAlignmentStyle.Center);
                FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 560, HorizontalAlignmentStyle.Center, false, "", true, 1, 2, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "D", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 3, 8, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "J", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 360, HorizontalAlignmentStyle.Center, false, "", true, 9, 10, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                _ws.Cells["J" + (CurrRow + 1)].Row.Height -= reduceHeaderWidth;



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
                _ws.Cells["D" + (CurrRow + 1)].Value = Lang.txtRollingWithCash;
                _ws.Cells["E" + (CurrRow + 1)].Value = "Marker" + Lang.typeROLLINGDTL_Core;
                _ws.Cells["F" + (CurrRow + 1)].Value = Lang.txtTotalRolling;
                _ws.Cells["H" + (CurrRow + 1)].Value = Lang.txtWinLoss_Cust;
                _ws.Cells["J" + (CurrRow + 1)].Value = Lang.txtWinLossRatio_Comp;
                _ws.Cells["J" + (CurrRow + 1)].Row.Height -= reduceHeaderWidth;

                FormatFreeStyle(_ws, "A", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleBackColor,
                  500);
                FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleBackColor,
                  500, HorizontalAlignmentStyle.Center, false, "", true, 1, 2, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "D", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor,
                  500, HorizontalAlignmentStyle.Center, true, "E", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "F", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", true, 5, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "H", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", true, 7, 8, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "J", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", true, 9, 10, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                _ws.Cells["J" + (CurrRow + 1)].Row.Height -= 50;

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
                      500, HorizontalAlignmentStyle.Center, false, "", true, 1, 2, false, VerticalAlignmentStyle.Center,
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

                    decimal _WinLossPercert = _rst.wRolling != 0 && _rst.wWinLoss != 0 ? ((_rst.wWinLoss / _rst.wRolling) * -100) : 0;

                    FormatFreeStyle(_ws, "H", CurrRow - 1, Color.White, _ValueTextColor, _rst.wWinLoss < 0 ? Color.Red : _ValueTextColor,
                      500, HorizontalAlignmentStyle.Center, false, "", true, 7, 8, false, VerticalAlignmentStyle.Center,
                       UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                    FormatFreeStyle(_ws, "J", CurrRow - 1, Color.White, _ValueTextColor, _WinLossPercert < 0 ? Color.Red : _ValueTextColor,
                      500, HorizontalAlignmentStyle.Center, false, "", true, 9, 10, false, VerticalAlignmentStyle.Center,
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
                  500, HorizontalAlignmentStyle.Center, false, "", true, 1, 2, false, VerticalAlignmentStyle.Center,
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

                decimal _TotalWinLossPercert_A = _TotalRst_A.wRolling != 0 && _TotalRst_A.wWinLoss != 0 ? ((_TotalRst_A.wWinLoss / _TotalRst_A.wRolling) * -100) : 0;

                FormatFreeStyle(_ws, "H", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _TotalRst_A.wWinLoss < 0 ? Color.Red : _ValueTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", true, 7, 8, false, VerticalAlignmentStyle.Center,
                   UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "J", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _TotalWinLossPercert_A < 0 ? Color.Red : _ValueTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", true, 9, 10, false, VerticalAlignmentStyle.Center,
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
                _ws.Cells["D" + (CurrRow + 1)].Value = pShowSubLevel == "Y" ? Lang.txtMDWinlossData : Lang.txtMDWinlossData_NoSubLv;
                _ws.Cells["J" + (CurrRow + 1)].Value = Lang.txtHKD + " | " + Lang.txtUnitM; ;
                FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 560);
                FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 560, HorizontalAlignmentStyle.Center, false, "", true, 1, 2, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "D", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 3, 8, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "J", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 360, HorizontalAlignmentStyle.Center, false, "", true, 9, 10, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                _ws.Cells["J" + (CurrRow + 1)].Row.Height -= reduceHeaderWidth;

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
                _ws.Cells["D" + (CurrRow + 1)].Value = Lang.global_txtShowAgentSummaryCompRoll;
                _ws.Cells["G" + (CurrRow + 1)].Value = Lang.txtWinLoss_Cust;
                _ws.Cells["I" + (CurrRow + 1)].Value = Lang.txtWinLossRatio_Comp;
                _ws.Cells["J" + (CurrRow + 1)].Row.Height -= reduceHeaderWidth;
                FormatFreeStyle(_ws, "A", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleBackColor,
                 500, HorizontalAlignmentStyle.Center, false, "", false, 2, 4, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleBackColor,
                  500, HorizontalAlignmentStyle.Center, false, "", true, 1, 2, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "D", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", true, 3, 4, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "G", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", true, 5, 7, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "I", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", true, 8, 10, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                _ws.Cells["J" + (CurrRow + 1)].Row.Height -= 50;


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
                500, HorizontalAlignmentStyle.Center, false, "", true, 1, 2, false, VerticalAlignmentStyle.Center,
                 UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                    FormatFreeStyle(_ws, "D", CurrRow - 1, Color.White, _ValueTextColor, _ValueTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", true, 3, 4, false, VerticalAlignmentStyle.Center,
                   UnderlineStyle.None, 400, MultipleBorders.Horizontal);


                    decimal _WinLossPercert = _rst.wRolling != 0 && _rst.wWinLoss != 0 ? ((_rst.wWinLoss / _rst.wRolling) * -100) : 0;

                    FormatFreeStyle(_ws, "G", CurrRow - 1, Color.White, _ValueTextColor, _rst.wWinLoss < 0 ? Color.Red : _ValueTextColor,
                      500, HorizontalAlignmentStyle.Center, false, "", true, 5, 7, false, VerticalAlignmentStyle.Center,
                   UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                    FormatFreeStyle(_ws, "I", CurrRow - 1, Color.White, _ValueTextColor, _WinLossPercert < 0 ? Color.Red : _ValueTextColor,
                      500, HorizontalAlignmentStyle.Center, false, "", true, 8, 9, false, VerticalAlignmentStyle.Center,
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
                500, HorizontalAlignmentStyle.Center, false, "", true, 1, 2, false, VerticalAlignmentStyle.Center,
                 UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "D", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _ValueTextColor,
                 500, HorizontalAlignmentStyle.Center, false, "", true, 3, 4, false, VerticalAlignmentStyle.Center,
                   UnderlineStyle.None, 400, MultipleBorders.Horizontal);

                decimal _TotalWinLossPercert_B = _TotalRst_B.wRolling != 0 && _TotalRst_B.wWinLoss != 0 ? ((_TotalRst_B.wWinLoss / _TotalRst_B.wRolling) * -100) : 0;
                FormatFreeStyle(_ws, "G", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _TotalRst_B.wWinLoss < 0 ? Color.Red : _ValueTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", true, 5, 7, false, VerticalAlignmentStyle.Center,
                   UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "I", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _TotalWinLossPercert_B < 0 ? Color.Red : _ValueTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", true, 8, 10, false, VerticalAlignmentStyle.Center,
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
                _ws.Cells["D" + (CurrRow + 1)].Value = pShowSubLevel == "Y" ? Lang.txtMDWinlossData : Lang.txtMDWinlossData_NoSubLv;
                _ws.Cells["J" + (CurrRow + 1)].Value = Lang.txtHKD + " | " + Lang.txtUnitM; ;
                FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 560);
                FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 560, HorizontalAlignmentStyle.Center, false, "", true, 1, 2, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "D", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 3, 8, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "J", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 360, HorizontalAlignmentStyle.Center, false, "", true, 9, 10, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                _ws.Cells["J" + (CurrRow + 1)].Row.Height -= reduceHeaderWidth;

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
                _ws.Cells["D" + (CurrRow + 1)].Value = Lang.global_txtShowAgentSummaryCompRoll;
                _ws.Cells["G" + (CurrRow + 1)].Value = Lang.txtWinLoss_Cust;
                _ws.Cells["I" + (CurrRow + 1)].Value = Lang.txtWinLossRatio_Comp;
                _ws.Cells["J" + (CurrRow + 1)].Row.Height -= reduceHeaderWidth;
                FormatFreeStyle(_ws, "A", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleBackColor,
                500, HorizontalAlignmentStyle.Center, false, "", false, 2, 4, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleBackColor,
                  500, HorizontalAlignmentStyle.Center, false, "", true, 1, 2, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "D", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", true, 3, 4, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "G", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", true, 5, 7, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "I", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHdrTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", true, 8, 10, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                _ws.Cells["J" + (CurrRow + 1)].Row.Height -= 50;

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
                500, HorizontalAlignmentStyle.Center, false, "", true, 1, 2, false, VerticalAlignmentStyle.Center,
                 UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                    FormatFreeStyle(_ws, "D", CurrRow - 1, Color.White, _ValueTextColor, _ValueTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", true, 3, 4, false, VerticalAlignmentStyle.Center,
                   UnderlineStyle.None, 400, MultipleBorders.Horizontal);

                    decimal _WinLossPercert = _Rst.wRolling != 0 && _Rst.wWinLoss != 0 ? ((_Rst.wWinLoss / _Rst.wRolling) * -100) : 0;

                    FormatFreeStyle(_ws, "G", CurrRow - 1, Color.White, _ValueTextColor, _Rst.wWinLoss < 0 ? Color.Red : _ValueTextColor,
                      500, HorizontalAlignmentStyle.Center, false, "", true, 5, 7, false, VerticalAlignmentStyle.Center,
                   UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                    FormatFreeStyle(_ws, "I", CurrRow - 1, Color.White, _ValueTextColor, _WinLossPercert < 0 ? Color.Red : _ValueTextColor,
                      500, HorizontalAlignmentStyle.Center, false, "", true, 8, 10, false, VerticalAlignmentStyle.Center,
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
                 500, HorizontalAlignmentStyle.Center, false, "", true, 1, 2, false, VerticalAlignmentStyle.Center,
                  UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "D", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _ValueTextColor,
                 500, HorizontalAlignmentStyle.Center, false, "", true, 3, 4, false, VerticalAlignmentStyle.Center,
                   UnderlineStyle.None, 400, MultipleBorders.Horizontal);

                decimal _TotalWinLossPercert_Foreign = _TotalRst_Foreign.wRolling != 0 && _TotalRst_Foreign.wWinLoss != 0 ? ((_TotalRst_Foreign.wWinLoss / _TotalRst_Foreign.wRolling) * -100) : 0;

                FormatFreeStyle(_ws, "G", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _TotalRst_Foreign.wWinLoss < 0 ? Color.Red : _ValueTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", true, 5, 7, false, VerticalAlignmentStyle.Center,
                   UnderlineStyle.None, 400, MultipleBorders.Horizontal);

                FormatFreeStyle(_ws, "I", CurrRow - 1, _GridHeaderColor, _ValueTextColor, _TotalWinLossPercert_Foreign < 0 ? Color.Red : _ValueTextColor,
                  500, HorizontalAlignmentStyle.Center, false, "", true, 8, 10, false, VerticalAlignmentStyle.Center,
                   UnderlineStyle.None, 400, MultipleBorders.Horizontal);

                _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height + 50;

                _ws.HorizontalPageBreaks.Add(CurrRow);

                #endregion

                yearCount++;

            }
        }

        private void GenInterestData(string InterestType, ExcelWorksheet _ws, List<List<AgentPreferenceAndInterestV2datasetModel>> LstAgentPreferenceAndInterest, int originalRow, ref int CurrRow) {

            List<RptInterestDataModel> data = ConvertInterestDataModel(LstAgentPreferenceAndInterest, InterestType);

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
            int rowBaseHeight = 780;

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
                        FormatFreeStyle(_ws, "C", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, fontsize, HorizontalAlignmentStyle.Left, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                        FormatFreeStyle(_ws, "D", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, fontsize, HorizontalAlignmentStyle.Left, false, "", true, 3, 17, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                        newHeader = false;

                    }

                    CurrRow++;

                    _ws.Cells["C" + (CurrRow + 1)].Value = data[i].wType;
                    _ws.Cells["C" + (CurrRow + 1)].Style.Indent += 2;
                    _ws.Cells["G" + (CurrRow + 1)].Value = data[i].wDescription;
                    // _ws.Cells["C" + (CurrRow + 1)]..AutoFit();

                    //_ws.Cells["G" + (CurrRow + 1)].Row.AutoFit();
                    FormatFreeStyle(_ws, "C", CurrRow, Color.White, _GridHeaderColor, _textColor, fontsize, HorizontalAlignmentStyle.Left, false, "", true, 2, 5, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 500, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                    FormatFreeStyle(_ws, "G", CurrRow, Color.White, _GridHeaderColor, _ValueTextColor, fontsize, HorizontalAlignmentStyle.Left, false, "", true, 6, 17, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 500, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin, pWrapTextheight: 2);

                    if (data[i].wDescription.Count() > 20)
                        _ws.Cells["C" + (CurrRow + 1)].Row.Height = rowBaseHeight * ((data[i].wDescription.Count() / 20) + 1);
                    else
                        _ws.Cells["C" + (CurrRow + 1)].Row.Height = rowBaseHeight;

                    // _ws.Rows[CurrRow].AutoFit();

                    if (i + 1 < data.Count) {
                        if (!data[i].wHeader.Equals(data[i + 1].wHeader, StringComparison.InvariantCulture)) {
                            newHeader = true;
                        }
                    }

                }
                FormatFreeStyle(_ws, "A", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, fontsize, HorizontalAlignmentStyle.Center, false, "", false, 1, 3, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 500);
                FormatFreeStyle_MergeRow(_ws, "B", CurrRow, _textColor, _GridHeaderColor, Color.White, fontsize, HorizontalAlignmentStyle.Center, false, "", true, originalRow, CurrRow, 0, 1, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);



            } else {
                CurrRow += 3;
                _ws.Cells["B" + (CurrRow + 1)].Value = InterestType;
                _ws.Cells["C" + (CurrRow + 1)].Value = Lang.txtNoRelativeData;
                // FormatFreeStyle(_ws, "B", CurrRow, _textColor, _GridHeaderColor, Color.White, 400, HorizontalAlignmentStyle.Center, false, "", true, 0, 1, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle_MergeRow(_ws, "B", CurrRow, _textColor, _GridHeaderColor, Color.White, fontsize, HorizontalAlignmentStyle.Center, false, "", true, originalRow, CurrRow, 0, 1, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 500);
                FormatFreeStyle_MergeRow(_ws, "D", CurrRow, Color.White, _GridHeaderColor, _ValueTextColor, fontsize, HorizontalAlignmentStyle.Left, false, "", true, originalRow, CurrRow, 2, 17, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 500);
                _ws.Cells["C" + (CurrRow + 1)].Row.Height = rowBaseHeight;
            }
        }

        private void GenSectionComplainNAdvice(string pPrintDate, string pShowSubLevel, string pRegion, ExcelWorksheet _ws, List<GetRptMDComplaintNAdviceResult> LsGetRptMDComplaintNAdvice) {

            int CurrRow = 1;
            string _SubTitle = "";

            //_ws.Columns[0].Width = 200;
            //_ws.Columns[1].Width = 11000;
            //_ws.Columns[2].Width = 4000;
            //_ws.Columns[3].Width = 8500;
            //_ws.Columns[4].Width = 9500;
            //_ws.Columns[5].Width = 3500;
            //_ws.Columns[6].Width = 2500;
            //_ws.Columns[7].Width = 1500;
            //_ws.Columns[8].Width = 13500;

            _ws.Columns[0].Width = 500;
            _ws.Columns[1].Width = 8500;
            _ws.Columns[2].Width = 7500;
            _ws.Columns[3].Width = 5500;
            _ws.Columns[4].Width = 5500;
            _ws.Columns[5].Width = 5500;
            _ws.Columns[6].Width = 5500;
            _ws.Columns[7].Width = 5500;
            _ws.Columns[8].Width = 8000;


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
            //CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtComplain;
            _ws.Cells["I" + (CurrRow + 1)].Value = Lang.txtTotalNum + " : " + complainCount;
            //FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor_Part2, _SubTitleColor_Part2, _ValueTextColor_Part2, 500, HorizontalAlignmentStyle.Center, true, "H", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            //FormatFreeStyle(_ws, "I", CurrRow, _SubTitleColor_Part2, _SubTitleColor_Part2, _ValueTextColor_Part2, 500, HorizontalAlignmentStyle.Center, false, "H", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor_Part2, _SubTitleColor_Part2, _GridHeaderTextColor_Part2, 500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor_Part2, _SubTitleColor_Part2, _GridHeaderTextColor_Part2, 500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "C", CurrRow, _SubTitleColor_Part2, _SubTitleColor_Part2, _GridHeaderTextColor_Part2, 500, HorizontalAlignmentStyle.Left, false, "", true, 2, 7, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "I", CurrRow, _SubTitleColor_Part2, _SubTitleColor_Part2, _GridHeaderTextColor_Part2, 500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);

            CurrRow++;

            if (complainCount == 0) {
                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtNoRelativeData;
                FormatFreeStyle(_ws, "A", CurrRow, Color.White, _ValueTextColor_Part2, _ValueTextColor_Part2, 500, HorizontalAlignmentStyle.Left, true, "H", true, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 500, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "B", CurrRow, Color.White, _ValueTextColor_Part2, _ValueTextColor_Part2, 500, HorizontalAlignmentStyle.Left, false, "H", true, 1, 7, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 500, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "I", CurrRow, Color.White, _ValueTextColor_Part2, _ValueTextColor_Part2, 500, HorizontalAlignmentStyle.Center, false, "H", true, 8, 8, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 500, MultipleBorders.Horizontal);

                _ws.Cells["B" + (CurrRow + 1)].Style.Indent = 7;
            } else {
                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wDate;
                _ws.Cells["C" + (CurrRow + 1)].Value = Lang.wIntro;
                _ws.Cells["I" + (CurrRow + 1)].Value = Lang.global_txtStatus;
                //FormatFreeStyle(_ws, "B", CurrRow, _SubTitleSubHeaderColor_Part2, _SubTitleSubHeaderColor_Part2, _ValueTextColor_Part2, 500, HorizontalAlignmentStyle.Center, true, "H", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                //FormatFreeStyle(_ws, "C", CurrRow, _SubTitleSubHeaderColor_Part2, _SubTitleSubHeaderColor_Part2, _ValueTextColor_Part2, 500, HorizontalAlignmentStyle.Center, false, "H", true, 2, 7, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                //FormatFreeStyle(_ws, "I", CurrRow, _SubTitleSubHeaderColor_Part2, _SubTitleSubHeaderColor_Part2, _ValueTextColor_Part2, 500, HorizontalAlignmentStyle.Center, false, "H", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "A", CurrRow, _SubTitleSubHeaderColor_Part2, _SubTitleSubHeaderColor_Part2, _GridHeaderTextColor_Part2, 500, HorizontalAlignmentStyle.Center, false, "", false, 2, 7, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "B", CurrRow, _SubTitleSubHeaderColor_Part2, _SubTitleSubHeaderColor_Part2, _GridHeaderTextColor_Part2, 500, HorizontalAlignmentStyle.Center, false, "", false, 2, 7, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "C", CurrRow, _SubTitleSubHeaderColor_Part2, _SubTitleSubHeaderColor_Part2, _GridHeaderTextColor_Part2, 500, HorizontalAlignmentStyle.Center, false, "", true, 2, 7, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "I", CurrRow, _SubTitleSubHeaderColor_Part2, _SubTitleSubHeaderColor_Part2, _GridHeaderTextColor_Part2, 500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);


                foreach (GetRptMDComplaintNAdviceResult complainNAdvice in LsGetRptMDComplaintNAdvice.Where(a => a.wType == "COMPLAINT")) {
                    CurrRow++;
                    _ws.Cells["B" + (CurrRow + 1)].Value = complainNAdvice.wDate.ToString("yyyy/MM/dd");

                    string content = complainNAdvice.wContent;
                    //if (content.Count() > 45) {
                    //    content.Insert(30, Environment.NewLine);
                    //}

                    _ws.Cells["C" + (CurrRow + 1)].Value = content;
                    _ws.Cells["I" + (CurrRow + 1)].Value = complainNAdvice.wStatus;
                    FormatFreeStyle(_ws, "A", CurrRow, Color.White, _ValueTextColor_Part2, _ValueTextColor_Part2, 500, HorizontalAlignmentStyle.Left, true, "H", true, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 500, MultipleBorders.Horizontal);
                    FormatFreeStyle(_ws, "B", CurrRow, Color.White, _ValueTextColor_Part2, _ValueTextColor_Part2, 500, HorizontalAlignmentStyle.Left, true, "H", true, 1, 1, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 500, MultipleBorders.Horizontal);
                    FormatFreeStyle(_ws, "C", CurrRow, Color.White, _ValueTextColor_Part2, _ValueTextColor_Part2, 500, HorizontalAlignmentStyle.Left, false, "H", true, 2, 7, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 500, MultipleBorders.Horizontal);
                    FormatFreeStyle(_ws, "I", CurrRow, Color.White, _ValueTextColor_Part2, _ValueTextColor_Part2, 500, HorizontalAlignmentStyle.Center, false, "H", true, 8, 8, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 500, MultipleBorders.Horizontal);
                }
            }


            //意見
            CurrRow++;
            int commentCount = LsGetRptMDComplaintNAdvice.Where(a => a.wType == "ADVICE").Count();
            _ws.HorizontalPageBreaks.Add(CurrRow);
            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtComment;
            _ws.Cells["I" + (CurrRow + 1)].Value = Lang.txtTotalNum + " : " + commentCount;
            //FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor_Part2, _SubTitleColor_Part2, _ValueTextColor_Part2, 500, HorizontalAlignmentStyle.Center, true, "H", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            //FormatFreeStyle(_ws, "I", CurrRow, _SubTitleColor_Part2, _SubTitleColor_Part2, _ValueTextColor_Part2, 500, HorizontalAlignmentStyle.Center, false, "H", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor_Part2, _SubTitleColor_Part2, _GridHeaderTextColor_Part2, 500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor_Part2, _SubTitleColor_Part2, _GridHeaderTextColor_Part2, 500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "C", CurrRow, _SubTitleColor_Part2, _SubTitleColor_Part2, _GridHeaderTextColor_Part2, 500, HorizontalAlignmentStyle.Left, false, "", true, 2, 7, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "I", CurrRow, _SubTitleColor_Part2, _SubTitleColor_Part2, _GridHeaderTextColor_Part2, 500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);

            CurrRow++;

            if (commentCount == 0) {
                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtNoRelativeData;
                FormatFreeStyle(_ws, "A", CurrRow, Color.White, _ValueTextColor_Part2, _ValueTextColor_Part2, 500, HorizontalAlignmentStyle.Left, true, "H", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 500, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "B", CurrRow, Color.White, _ValueTextColor_Part2, _ValueTextColor_Part2, 500, HorizontalAlignmentStyle.Left, false, "H", true, 1, 7, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 500, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "I", CurrRow, Color.White, _ValueTextColor_Part2, _ValueTextColor_Part2, 500, HorizontalAlignmentStyle.Center, false, "H", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 500, MultipleBorders.Horizontal);

                _ws.Cells["B" + (CurrRow + 1)].Style.Indent = 7;
            } else {
                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wDate;
                _ws.Cells["C" + (CurrRow + 1)].Value = Lang.wSubject;
                _ws.Cells["I" + (CurrRow + 1)].Value = Lang.global_txtStatus;
                //FormatFreeStyle(_ws, "B", CurrRow, _SubTitleSubHeaderColor_Part2, _SubTitleSubHeaderColor_Part2, _ValueTextColor_Part2, 500, HorizontalAlignmentStyle.Center, true, "H", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                //FormatFreeStyle(_ws, "C", CurrRow, _SubTitleSubHeaderColor_Part2, _SubTitleSubHeaderColor_Part2, _ValueTextColor_Part2, 500, HorizontalAlignmentStyle.Center, false, "H", true, 2, 7, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                //FormatFreeStyle(_ws, "I", CurrRow, _SubTitleSubHeaderColor_Part2, _SubTitleSubHeaderColor_Part2, _ValueTextColor_Part2, 500, HorizontalAlignmentStyle.Center, false, "H", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);

                FormatFreeStyle(_ws, "A", CurrRow, _SubTitleSubHeaderColor_Part2, _SubTitleSubHeaderColor_Part2, _GridHeaderTextColor_Part2, 500, HorizontalAlignmentStyle.Center, false, "", false, 2, 7, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "B", CurrRow, _SubTitleSubHeaderColor_Part2, _SubTitleSubHeaderColor_Part2, _GridHeaderTextColor_Part2, 500, HorizontalAlignmentStyle.Center, false, "", false, 2, 7, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "C", CurrRow, _SubTitleSubHeaderColor_Part2, _SubTitleSubHeaderColor_Part2, _GridHeaderTextColor_Part2, 500, HorizontalAlignmentStyle.Center, false, "", true, 2, 7, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "I", CurrRow, _SubTitleSubHeaderColor_Part2, _SubTitleSubHeaderColor_Part2, _GridHeaderTextColor_Part2, 500, HorizontalAlignmentStyle.Center, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);


                foreach (GetRptMDComplaintNAdviceResult complainNAdvice in LsGetRptMDComplaintNAdvice.Where(a => a.wType == "ADVICE")) {
                    CurrRow++;
                    _ws.Cells["B" + (CurrRow + 1)].Value = complainNAdvice.wDate.ToString("yyyy/MM/dd");
                    string content = complainNAdvice.wContent;
                    //if (content.Count() > 30) {
                    //    content.Insert(30, Environment.NewLine);
                    //}
                    _ws.Cells["C" + (CurrRow + 1)].Value = content;
                    _ws.Cells["I" + (CurrRow + 1)].Value = complainNAdvice.wStatus;
                    FormatFreeStyle(_ws, "A", CurrRow, Color.White, _ValueTextColor_Part2, _ValueTextColor_Part2, 500, HorizontalAlignmentStyle.Left, true, "H", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 500, MultipleBorders.Horizontal);
                    FormatFreeStyle(_ws, "B", CurrRow, Color.White, _ValueTextColor_Part2, _ValueTextColor_Part2, 500, HorizontalAlignmentStyle.Left, true, "H", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 500, MultipleBorders.Horizontal);
                    FormatFreeStyle(_ws, "C", CurrRow, Color.White, _ValueTextColor_Part2, _ValueTextColor_Part2, 500, HorizontalAlignmentStyle.Left, false, "H", true, 2, 7, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 500, MultipleBorders.Horizontal);
                    FormatFreeStyle(_ws, "I", CurrRow, Color.White, _ValueTextColor_Part2, _ValueTextColor_Part2, 500, HorizontalAlignmentStyle.Center, false, "H", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 500, MultipleBorders.Horizontal);
                }
            }

            #endregion
        }

        // 7. 消費
        private void GenExpPoint_Exp(string pPrintDate, ExcelWorksheet _ws, List<SUNCRM_GetAgentExpensesResult> pGetAgentExpensesLst, List<GetRptMDV4ExpCatRankResult> pGetRptMDV4ExpCatRankLst, List<GetRptMDV4ExpRecordLstResult> pGetRptMDV4ExpRecordLst) {
            //-------設置列寬，總寬度 = 52500------------
            _ws.Columns[0].Width = 550;
            _ws.Columns[1].Width = 950;
            _ws.Columns[2].Width = 950;
            _ws.Columns[3].Width = 850;
            _ws.Columns[30].Width = 850;
            _ws.Columns[31].Width = 950;
            _ws.Columns[32].Width = 950;
            _ws.Columns[33].Width = 550;
            for (int i = 4; i < 30; i++)
                _ws.Columns[i].Width = 1765;
            //------END 設置列寬，總寬度 = 52500----------

            var _row = 0;
            var _background = Color.FromArgb(255, 255, 255);

            var _mainTitleBackground = Color.FromArgb(100, 148, 49); // 大標題背景色 
            var _subTitleBackground = Color.FromArgb(176, 213, 137); // 小標題背景色
            var _tableHeaderBackground = Color.FromArgb(214, 238, 190); // 表格頭背景色

            var _mainTitleForeground = Color.FromArgb(255, 255, 255); // 大標題字體顏色 
            var _subTitleForeground = Color.FromArgb(73, 68, 61); // 小標題字體顏色
            var _tableTitleBackground = Color.FromArgb(73, 68, 61); // 表格頭背景色
            var _bodyTitleForground = Color.FromArgb(100, 148, 49); // 內容標題顏色
            var _bodyContentForground = Color.FromArgb(114, 114, 114);//內容顏色
            var _gapLineColor = Color.FromArgb(216, 216, 216);//分隔線顏色

            var _mainTitleHeight = 100;
            var _subTitleHeight = 90;
            var _contentHeiht = 64;
            var _barChartSize = 212;

            var _mainTitleFontSize = 640;
            var _subTitleFontSize = 600;
            var _contentFontSize = 500;

            var _eatTitle = Lang.txtEat;
            var _stayTitle = Lang.txtLive;
            var _tranTitle = Lang.txtWalk;
            var _shopTitle = Lang.txtShopping;
            var _funTitle = Lang.txtFun;

            var _eatColor = Color.FromArgb(218, 130, 202);
            var _stayColor = Color.FromArgb(230, 184, 87);
            var _tranColor = Color.FromArgb(213, 92, 92);
            var _shopColor = Color.FromArgb(109, 158, 52);
            var _funColor = Color.FromArgb(93, 199, 214);

            int expPageCount = 1;

            // 不顯示網絡線
            _ws.ViewOptions.ShowGridLines = false;

            var _printHeader = new Func<int, bool>((row) => {
                #region 大標題
                FormatFreeStyle(_ws, "A", row, _mainTitleBackground, _mainTitleBackground, _mainTitleForeground, _mainTitleFontSize, HorizontalAlignmentStyle.Center, true, "AH", pMultipleBorders: MultipleBorders.None, pBorderStyle: GemBox.Spreadsheet.LineStyle.None);
                FormatFreeStyle(_ws, "B", row, _mainTitleBackground, _mainTitleBackground, _mainTitleForeground, _mainTitleFontSize, HorizontalAlignmentStyle.Center, false, "", true, 1, 7, pMultipleBorders: MultipleBorders.None, pBorderStyle: GemBox.Spreadsheet.LineStyle.None);
                FormatFreeStyle(_ws, "AA", row, _mainTitleBackground, _mainTitleBackground, _mainTitleForeground, 320, HorizontalAlignmentStyle.Right, false, "", true, 26, 32, IsWrapText: true, pMultipleBorders: MultipleBorders.None, pBorderStyle: GemBox.Spreadsheet.LineStyle.None);
                FormatFreeStyle(_ws, "I", row, _mainTitleBackground, _mainTitleBackground, _mainTitleForeground, _mainTitleFontSize, HorizontalAlignmentStyle.Center, false, "", true, 8, 25, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 640, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
                _ws.Rows[row].Cells["I"].Value = $"{Lang.txtExpenseRecord} • {Lang.txtPoint}";
                _ws.Rows[row].Cells["AA"].Value = pUpdBy + Environment.NewLine + pPrintDate;
                //_ws.Rows[row].SetHeight(_mainTitleHeight, LengthUnit.Pixel);
                _ws.Rows[row].Cells["AB"].Style.Indent += 1;
                return true;
                #endregion
            });
            _printHeader(_row);

            // 空行
            _row++;

            #region 消費分析
            var _agentExpResult = pGetAgentExpensesLst?.FirstOrDefault();
            var _totalAmtHKD = (_agentExpResult?.wAvgExpAmtHKD ?? 0) / 10000;
            var _eatAmtHKD = (_agentExpResult.wAmountHKD_eat ?? 0) / 10000;
            var _stayAmtHKD = (_agentExpResult.wAmountHKD_stay ?? 0) / 10000;
            var _tranAmtHKD = (_agentExpResult.wAmountHKD_tran ?? 0) / 10000;
            var _shopAmtHKD = (_agentExpResult.wAmountHKD_shop ?? 0) / 10000;
            var _funAmtHKD = (_agentExpResult.wAmountHKD_entertain ?? 0) / 10000;
            // _barChart圖片
            var _barChart = new Func<int, int, decimal, decimal, Color, string, float, MemoryStream>((width, height, maximum, value, color, title, fontsize) => {
                // 通過最大值，高度值計算高度應該顯示多少
                var _valueHeigth = (int)Math.Ceiling(maximum <= 0 || value > maximum || value <= 0 ? 0 : (value / maximum) * height);

                var _ms = new MemoryStream();
                // 背景
                var _bgBitmap = new Bitmap(width, height);
                // 高度值
                var _valueBitmap = new Bitmap(width, _valueHeigth == 0 ? 1 : _valueHeigth);
                // 畫刷
                // 畫高度值
                var _g = Graphics.FromImage(_valueBitmap);
                _g.Clear(color);
                _g.Dispose();

                // 畫背景
                _g = Graphics.FromImage(_bgBitmap);
                _g.Clear(Color.FromArgb(0x7F, color.R, color.G, color.B));
                // 粘貼高度值
                if (_valueHeigth > 0)
                    _g.DrawImage(_valueBitmap, 0, height - _valueHeigth);
                // 打印Title
                _g.TextRenderingHint = System.Drawing.Text.TextRenderingHint.AntiAlias;
                _g.DrawString(title, new Font(FontFamily.GenericSerif, fontsize), Brushes.White, new Rectangle(0, 0, width, height), new StringFormat { Alignment = StringAlignment.Center, LineAlignment = StringAlignment.Center });
                _bgBitmap.Save(_ms, ImageFormat.Png);
                _g.Dispose();

                _bgBitmap.Dispose();
                _valueBitmap.Dispose();

                return _ms;
            });

            // 子Title
            _row++;
            FormatFreeStyle(_ws, "A", _row, _subTitleBackground, _subTitleBackground, _subTitleForeground, _subTitleFontSize, HorizontalAlignmentStyle.Center, true, "AH", pMultipleBorders: MultipleBorders.None, pBorderStyle: GemBox.Spreadsheet.LineStyle.None);
            FormatFreeStyle(_ws, "Y", _row, _subTitleBackground, _subTitleBackground, _subTitleForeground, _subTitleFontSize - 200, HorizontalAlignmentStyle.Right, false, "", true, 24, 32, IsWrapText: true, pMultipleBorders: MultipleBorders.None, pBorderStyle: GemBox.Spreadsheet.LineStyle.None, pExcelFontWeight: ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "C", _row, _subTitleBackground, _subTitleBackground, _subTitleForeground, _subTitleFontSize, HorizontalAlignmentStyle.Left, false, "", true, 2, 23, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 640, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
            _ws.Rows[_row].Cells["C"].Value = Lang.txtExpPoint_Exp;
            _ws.Rows[_row].Cells["Y"].Value = $"{Lang.txtHKD} | {Lang.wFlat}（{Lang.global_txt10k}）";
            _ws.Rows[_row].SetHeight(_subTitleHeight, LengthUnit.Pixel);

            // 空行
            _row++;

            // 平均消費額
            _row++;
            FormatFreeStyle(_ws, "A", _row, Color.White, Color.White, Color.White, _contentFontSize, HorizontalAlignmentStyle.Center, true, "AH", pMultipleBorders: MultipleBorders.None, pBorderStyle: GemBox.Spreadsheet.LineStyle.None);
            FormatFreeStyle(_ws, "AC", _row, Color.White, Color.White, _bodyContentForground, _contentFontSize, HorizontalAlignmentStyle.Right, false, "", true, 28, 31, IsWrapText: false, pMultipleBorders: MultipleBorders.None, pBorderStyle: GemBox.Spreadsheet.LineStyle.None);
            FormatFreeStyle(_ws, "C", _row, Color.White, Color.White, _bodyTitleForground, _contentFontSize, HorizontalAlignmentStyle.Left, false, "", true, 2, 27, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 640, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
            _ws.Rows[_row].Cells["C"].Value = $"{Lang.txtAvgExpAmt}（{Lang.txtMonthly}）";
            _ws.Rows[_row].Cells["AC"].Value = $"{_totalAmtHKD.ToString(ConstantString.STR_AMT_FORMAT_SHORT)} {Lang.global_txt10k}";

            // 空行
            _row++;

            // 食、住、行、購、樂barChart
            _row++;
            FormatFreeStyle(_ws, "A", _row, Color.White, Color.White, _bodyContentForground, _contentFontSize, HorizontalAlignmentStyle.Center, true, "AH", pMultipleBorders: MultipleBorders.None, pBorderStyle: GemBox.Spreadsheet.LineStyle.None);
            _ws.Pictures.Add(_barChart(_barChartSize, _barChartSize, _totalAmtHKD, _eatAmtHKD, _eatColor, _eatTitle, 40), ExcelPictureFormat.Png, new AnchorCell(_ws.Columns["C"], _ws.Rows[_row], true), _barChartSize, _barChartSize, LengthUnit.Pixel);
            _ws.Pictures.Add(_barChart(_barChartSize, _barChartSize, _totalAmtHKD, _stayAmtHKD, _stayColor, _stayTitle, 40), ExcelPictureFormat.Png, new AnchorCell(_ws.Columns["J"], _ws.Rows[_row], true), _barChartSize, _barChartSize, LengthUnit.Pixel);
            _ws.Pictures.Add(_barChart(_barChartSize, _barChartSize, _totalAmtHKD, _tranAmtHKD, _tranColor, _tranTitle, 40), ExcelPictureFormat.Png, new AnchorCell(_ws.Columns["P"], _ws.Rows[_row], true), _barChartSize, _barChartSize, LengthUnit.Pixel);
            _ws.Pictures.Add(_barChart(_barChartSize, _barChartSize, _totalAmtHKD, _shopAmtHKD, _shopColor, _shopTitle, 40), ExcelPictureFormat.Png, new AnchorCell(_ws.Columns["V"], _ws.Rows[_row], true), _barChartSize, _barChartSize, LengthUnit.Pixel);
            _ws.Pictures.Add(_barChart(_barChartSize, _barChartSize, _totalAmtHKD, _funAmtHKD, _funColor, _funTitle, 40), ExcelPictureFormat.Png, new AnchorCell(_ws.Columns["AB"], _ws.Rows[_row], true), _barChartSize, _barChartSize, LengthUnit.Pixel);
            _ws.Rows[_row].SetHeight(_barChartSize, LengthUnit.Pixel);

            // 食、住、行、購、樂amount
            _row++;
            FormatFreeStyle(_ws, "A", _row, Color.White, Color.White, _bodyContentForground, _contentFontSize, HorizontalAlignmentStyle.Center, true, "AH", pMultipleBorders: MultipleBorders.None, pBorderStyle: GemBox.Spreadsheet.LineStyle.None);
            FormatFreeStyle(_ws, "C", _row, Color.White, Color.White, _bodyContentForground, _contentFontSize, HorizontalAlignmentStyle.Center, false, "", true, 2, 6, pMultipleBorders: MultipleBorders.None, pBorderStyle: GemBox.Spreadsheet.LineStyle.None);
            FormatFreeStyle(_ws, "J", _row, Color.White, Color.White, _bodyContentForground, _contentFontSize, HorizontalAlignmentStyle.Center, false, "", true, 9, 12, pMultipleBorders: MultipleBorders.None, pBorderStyle: GemBox.Spreadsheet.LineStyle.None);
            FormatFreeStyle(_ws, "P", _row, Color.White, Color.White, _bodyContentForground, _contentFontSize, HorizontalAlignmentStyle.Center, false, "", true, 15, 18, pMultipleBorders: MultipleBorders.None, pBorderStyle: GemBox.Spreadsheet.LineStyle.None);
            FormatFreeStyle(_ws, "V", _row, Color.White, Color.White, _bodyContentForground, _contentFontSize, HorizontalAlignmentStyle.Center, false, "", true, 21, 24, pMultipleBorders: MultipleBorders.None, pBorderStyle: GemBox.Spreadsheet.LineStyle.None);
            FormatFreeStyle(_ws, "AB", _row, Color.White, Color.White, _bodyContentForground, _contentFontSize, HorizontalAlignmentStyle.Center, false, "", true, 27, 30, pMultipleBorders: MultipleBorders.None, pBorderStyle: GemBox.Spreadsheet.LineStyle.None);
            _ws.Rows[_row].Cells["C"].Value = $"{_eatAmtHKD.ToString(ConstantString.STR_AMT_FORMAT_SHORT)}{Lang.global_txt10k}";
            _ws.Rows[_row].Cells["J"].Value = $"{_stayAmtHKD.ToString(ConstantString.STR_AMT_FORMAT_SHORT)}{Lang.global_txt10k}";
            _ws.Rows[_row].Cells["P"].Value = $"{_tranAmtHKD.ToString(ConstantString.STR_AMT_FORMAT_SHORT)}{Lang.global_txt10k}";
            _ws.Rows[_row].Cells["V"].Value = $"{_shopAmtHKD.ToString(ConstantString.STR_AMT_FORMAT_SHORT)}{Lang.global_txt10k}";
            _ws.Rows[_row].Cells["AB"].Value = $"{_funAmtHKD.ToString(ConstantString.STR_AMT_FORMAT_SHORT)}{Lang.global_txt10k}";
            _ws.Rows[_row].SetHeight(_contentHeiht, LengthUnit.Pixel);

            // 食、住、行、購、樂percent
            _row++;
            FormatFreeStyle(_ws, "A", _row, Color.White, Color.White, _bodyContentForground, _contentFontSize - 100, HorizontalAlignmentStyle.Center, true, "AH", pMultipleBorders: MultipleBorders.None, pBorderStyle: GemBox.Spreadsheet.LineStyle.None);
            FormatFreeStyle(_ws, "C", _row, Color.White, Color.White, _bodyContentForground, _contentFontSize - 100, HorizontalAlignmentStyle.Center, false, "", true, 2, 6, pMultipleBorders: MultipleBorders.None, pBorderStyle: GemBox.Spreadsheet.LineStyle.None);
            FormatFreeStyle(_ws, "J", _row, Color.White, Color.White, _bodyContentForground, _contentFontSize - 100, HorizontalAlignmentStyle.Center, false, "", true, 9, 12, pMultipleBorders: MultipleBorders.None, pBorderStyle: GemBox.Spreadsheet.LineStyle.None);
            FormatFreeStyle(_ws, "P", _row, Color.White, Color.White, _bodyContentForground, _contentFontSize - 100, HorizontalAlignmentStyle.Center, false, "", true, 15, 18, pMultipleBorders: MultipleBorders.None, pBorderStyle: GemBox.Spreadsheet.LineStyle.None);
            FormatFreeStyle(_ws, "V", _row, Color.White, Color.White, _bodyContentForground, _contentFontSize - 100, HorizontalAlignmentStyle.Center, false, "", true, 21, 24, pMultipleBorders: MultipleBorders.None, pBorderStyle: GemBox.Spreadsheet.LineStyle.None);
            FormatFreeStyle(_ws, "AB", _row, Color.White, Color.White, _bodyContentForground, _contentFontSize - 100, HorizontalAlignmentStyle.Center, false, "", true, 27, 30, pMultipleBorders: MultipleBorders.None, pBorderStyle: GemBox.Spreadsheet.LineStyle.None);
            _ws.Rows[_row].Cells["C"].Value = $"（{(_totalAmtHKD <= 0 || _eatAmtHKD <= 0 ? 0 : _eatAmtHKD / _totalAmtHKD * 100).ToString(ConstantString.STR_AMT_FORMAT_SHORT)}%）";
            _ws.Rows[_row].Cells["J"].Value = $"（{(_totalAmtHKD <= 0 || _stayAmtHKD <= 0 ? 0 : _stayAmtHKD / _totalAmtHKD * 100).ToString(ConstantString.STR_AMT_FORMAT_SHORT)}%）";
            _ws.Rows[_row].Cells["P"].Value = $"（{(_totalAmtHKD <= 0 || _tranAmtHKD <= 0 ? 0 : _tranAmtHKD / _totalAmtHKD * 100).ToString(ConstantString.STR_AMT_FORMAT_SHORT)}%）";
            _ws.Rows[_row].Cells["V"].Value = $"（{(_totalAmtHKD <= 0 || _shopAmtHKD <= 0 ? 0 : _shopAmtHKD / _totalAmtHKD * 100).ToString(ConstantString.STR_AMT_FORMAT_SHORT)}%）";
            _ws.Rows[_row].Cells["AB"].Value = $"（{(_totalAmtHKD <= 0 || _funAmtHKD <= 0 ? 0 : _funAmtHKD / _totalAmtHKD * 100).ToString(ConstantString.STR_AMT_FORMAT_SHORT)}%）";
            #endregion

            // 空行
            _row++;
            // 消費排行TOP 10
            var _printTop10SubHeader = new Func<int, int>((row) => {
                row++;
                FormatFreeStyle(_ws, "A", row, _subTitleBackground, _subTitleBackground, _subTitleForeground, _subTitleFontSize, HorizontalAlignmentStyle.Center, true, "AH", pMultipleBorders: MultipleBorders.None, pBorderStyle: GemBox.Spreadsheet.LineStyle.None);
                FormatFreeStyle(_ws, "AA", row, _subTitleBackground, _subTitleBackground, _mainTitleForeground, 320, HorizontalAlignmentStyle.Right, false, "", true, 26, 32, IsWrapText: true, pMultipleBorders: MultipleBorders.None, pBorderStyle: GemBox.Spreadsheet.LineStyle.None);
                FormatFreeStyle(_ws, "C", row, _subTitleBackground, _subTitleBackground, _subTitleForeground, _subTitleFontSize, HorizontalAlignmentStyle.Left, false, "", true, 2, 25, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 640, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
                _ws.Rows[row].Cells["C"].Value = Lang.txtTotalExpAmt_TOP10;
                _ws.Rows[row].SetHeight(_subTitleHeight, LengthUnit.Pixel);

                row++;
                return row;
            });

            // 消費排行TOP 10（Half Year）
            var _printTop10HalfYearSubHeader = new Func<int, int>((row) => {
                row++;
                FormatFreeStyle(_ws, "A", row, _subTitleBackground, _subTitleBackground, _subTitleForeground, _subTitleFontSize, HorizontalAlignmentStyle.Center, true, "AH", pMultipleBorders: MultipleBorders.None, pBorderStyle: GemBox.Spreadsheet.LineStyle.None);
                FormatFreeStyle(_ws, "AA", row, _subTitleBackground, _subTitleBackground, _mainTitleForeground, 320, HorizontalAlignmentStyle.Right, false, "", true, 26, 32, IsWrapText: true, pMultipleBorders: MultipleBorders.None, pBorderStyle: GemBox.Spreadsheet.LineStyle.None);
                FormatFreeStyle(_ws, "C", row, _subTitleBackground, _subTitleBackground, _subTitleForeground, _subTitleFontSize, HorizontalAlignmentStyle.Left, false, "", true, 2, 25, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 640, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
                _ws.Rows[row].Cells["C"].Value = Lang.txtHalfYearExpAmt_TOP10;
                _ws.Rows[row].SetHeight(_subTitleHeight, LengthUnit.Pixel);

                row++;
                return row;
            });

            //消費記錄
            var _printExpenseRecordSubHeader = new Func<int, int>((row) => {
                row++;
                FormatFreeStyle(_ws, "A", row, _subTitleBackground, _subTitleBackground, _subTitleForeground, _subTitleFontSize, HorizontalAlignmentStyle.Center, true, "AH", pMultipleBorders: MultipleBorders.None, pBorderStyle: GemBox.Spreadsheet.LineStyle.None);
                FormatFreeStyle(_ws, "AA", row, _subTitleBackground, _subTitleBackground, _subTitleForeground, 400, HorizontalAlignmentStyle.Right, false, "", true, 26, 32, IsWrapText: false, pMultipleBorders: MultipleBorders.None, pBorderStyle: GemBox.Spreadsheet.LineStyle.None);
                FormatFreeStyle(_ws, "C", row, _subTitleBackground, _subTitleBackground, _subTitleForeground, _subTitleFontSize, HorizontalAlignmentStyle.Left, false, "", true, 2, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 640, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
                FormatFreeStyle(_ws, "H", row, _subTitleBackground, _subTitleBackground, _subTitleForeground, 400, HorizontalAlignmentStyle.Left, false, "", true, 7, 25, IsWrapText: false, pMultipleBorders: MultipleBorders.None, pBorderStyle: GemBox.Spreadsheet.LineStyle.None);

                _ws.Rows[row].Cells["C"].Value = Lang.txtExpenseRecord;
                _ws.Rows[row].Cells["H"].Value = $"（{Lang.txtNear}10{Lang.txtTimes}）";
                _ws.Rows[row].SetHeight(_subTitleHeight, LengthUnit.Pixel);

                // 表格標題
                row++;
                FormatFreeStyle(_ws, "A", row, _tableHeaderBackground, _tableHeaderBackground, _tableTitleBackground, _contentFontSize, HorizontalAlignmentStyle.Center, true, "AH", pMultipleBorders: MultipleBorders.None, pBorderStyle: GemBox.Spreadsheet.LineStyle.None);
                FormatFreeStyle(_ws, "E", row, _tableHeaderBackground, _tableHeaderBackground, _tableTitleBackground, _contentFontSize, HorizontalAlignmentStyle.Center, false, "", true, 4, 8, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 640, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
                FormatFreeStyle(_ws, "J", row, _tableHeaderBackground, _tableHeaderBackground, _tableTitleBackground, _contentFontSize, HorizontalAlignmentStyle.Left, false, "", true, 9, 26, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 640, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
                FormatFreeStyle(_ws, "AB", row, _tableHeaderBackground, _tableHeaderBackground, _tableTitleBackground, _contentFontSize, HorizontalAlignmentStyle.Center, false, "", true, 27, 32, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 640, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);

                _ws.Rows[row].Cells["E"].Value = Lang.wExpenseDate;
                _ws.Rows[row].Cells["J"].Value = Lang.wRemark;
                _ws.Rows[row].Cells["AB"].Value = Lang.wStaffReqForBooking;
                _ws.Rows[row].SetHeight(_subTitleHeight, LengthUnit.Pixel);

                row++;
                return row;
            });

            #region 消費記錄
            var _eatRow = 0;
            var _stayRow = 0;
            var _tranRow = 0;
            var _shopRow = 0;
            var _funRow = 0;
            int pageRow = 0;

            // 打印消費記錄匯總
            var _printExpSumResult = new Func<ExcelWorksheet, string, Color, int, int, IEnumerable<GetRptMDV4ExpCatRankResult>, string, string, int>((ws, title, titleColor, contentHeiht, row, expLst, expCategory, expHeader) => {
                var subRow = row;

                if (expLst != null) {
                    foreach (var item in expLst.Where(item => item.wExpCategory == expCategory).OrderBy(item => item.RN)) {
                        FormatFreeStyle(ws, "A", subRow, Color.White, Color.White, _bodyContentForground, _contentFontSize, HorizontalAlignmentStyle.Center, true, "AH", pMultipleBorders: MultipleBorders.None, pBorderStyle: GemBox.Spreadsheet.LineStyle.None);
                        FormatFreeStyle(ws, "AC", subRow, Color.White, Color.White, _bodyContentForground, _contentFontSize, HorizontalAlignmentStyle.Right, false, "", true, 28, 31, IsWrapText: false, pMultipleBorders: MultipleBorders.None, pBorderStyle: GemBox.Spreadsheet.LineStyle.None);
                        FormatFreeStyle(ws, "F", subRow, Color.White, Color.White, _bodyContentForground, _contentFontSize, HorizontalAlignmentStyle.Left, false, "", true, 5, 27, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);

                        ws.Rows[subRow].Cells["E"].Value = item.RN;
                        ws.Rows[subRow].Cells["F"].Value = item.wTitle;
                        ws.Rows[subRow].Cells["AC"].Value = $"{item.wCnt}{Lang.txtTimes}";
                        ws.Rows[subRow].SetHeight(contentHeiht, LengthUnit.Pixel);
                        pageRow++;

                        if ((expPageCount == 1 && pageRow == 18) || pageRow == 26) {
                            FormatFreeStyle_MergeRow(ws, "A", row, titleColor, titleColor, Color.White, _contentFontSize, HorizontalAlignmentStyle.Center, false, "", true, row, subRow, 0, 3, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 640, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
                            ws.Rows[row].Cells["A"].Value = title;
                            ws.Rows[row].Cells["A"].Style.Font.Weight = ExcelFont.BoldWeight;
                            subRow++;
                            _ws.HorizontalPageBreaks.Add(subRow);
                            _printHeader(subRow);
                            subRow++;
                            if (expHeader == "TOP10") {
                                subRow = _printTop10SubHeader(subRow);
                            } else {
                                subRow = _printTop10HalfYearSubHeader(subRow);
                            }
                            pageRow = 0;
                            row = subRow;
                            expPageCount++;
                        }
                        subRow++;
                    }

                    if (row != subRow)
                        subRow--;
                }

                if (!(expLst?.Where(item => item.wExpCategory == expCategory).Count() > 0)) {
                    FormatFreeStyle(ws, "E", subRow, Color.White, Color.White, _bodyContentForground, _contentFontSize, HorizontalAlignmentStyle.Left, false, "", true, 4, 31, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
                    ws.Rows[subRow].Cells["E"].Value = Lang.txtNoRelativeData;
                    ws.Rows[subRow].SetHeight(contentHeiht, LengthUnit.Pixel);
                }

                FormatFreeStyle_MergeRow(ws, "A", row, titleColor, titleColor, Color.White, _contentFontSize, HorizontalAlignmentStyle.Center, false, "", true, row, subRow, 0, 3, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 640, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
                ws.Rows[row].Cells["A"].Value = title;
                ws.Rows[row].Cells["A"].Style.Font.Weight = ExcelFont.BoldWeight;

                return subRow;
            });
            // 打印消費記錄詳細
            var _printExpDtlResult = new Func<ExcelWorksheet, string, Color, int, int, IEnumerable<GetRptMDV4ExpRecordLstResult>, string, int>((ws, title, titleColor, contentHeiht, row, expLst, expCategory) => {
                var subRow = row;

                if (expLst != null) {
                    foreach (var item in expLst.Where(item => item.wExpCategory == expCategory).OrderBy(item => item.wDate.GetValueOrDefault())) {
                        FormatFreeStyle(ws, "A", subRow, Color.White, Color.White, _bodyContentForground, _contentFontSize, HorizontalAlignmentStyle.Center, true, "AH", pMultipleBorders: MultipleBorders.None, pBorderStyle: GemBox.Spreadsheet.LineStyle.None);
                        FormatFreeStyle(ws, "E", subRow, Color.White, Color.White, _bodyContentForground, _contentFontSize, HorizontalAlignmentStyle.Center, false, "", true, 4, 8, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Bottom, GemBox.Spreadsheet.LineStyle.None);
                        FormatFreeStyle(ws, "J", subRow, Color.White, Color.White, _bodyContentForground, _contentFontSize, HorizontalAlignmentStyle.Left, false, "", true, 9, 26, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Bottom, GemBox.Spreadsheet.LineStyle.None);
                        FormatFreeStyle(ws, "AB", subRow, Color.White, Color.White, _bodyContentForground, _contentFontSize, HorizontalAlignmentStyle.Center, false, "", true, 27, 32, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Bottom, GemBox.Spreadsheet.LineStyle.None);

                        ws.Rows[subRow].Cells["E"].Value = item.wDate?.ToString("yyyy-MM-dd");
                        ws.Rows[subRow].Cells["J"].Value = item.wRemark.Trim();
                        ws.Rows[subRow].Cells["J"].Style.WrapText = true;
                        ws.Rows[subRow].Cells["AB"].Value = item.wFollowedUsr;

                        ws.Rows[subRow].AutoFit();

                        // 行高
                        var height = ws.Rows[subRow].Height / (628 * 1.4);
                        height = height < 1 ? 1 : height;
                        ws.Rows[subRow].SetHeight(contentHeiht * height, LengthUnit.Pixel);
                        pageRow = pageRow + (int)(height / (double)1) + (height / (double)1 > 1 ? 1 : 0);

                        if (pageRow > 26) {
                            ws.Rows[subRow].Cells["E"].Value = "";
                            ws.Rows[subRow].Cells["J"].Value = "";
                            ws.Rows[subRow].AutoFit();
                            ws.Rows[subRow].Hidden = true;

                            FormatFreeStyle_MergeRow(ws, "A", row, titleColor, titleColor, Color.White, _contentFontSize, HorizontalAlignmentStyle.Center, false, "", true, row, subRow, 0, 3, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 640, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
                            ws.Rows[row].Cells["A"].Value = title;
                            ws.Rows[row].Cells["A"].Style.Font.Weight = ExcelFont.BoldWeight;
                            subRow++;
                            _ws.HorizontalPageBreaks.Add(subRow);
                            _printHeader(subRow);
                            subRow++;
                            subRow = _printExpenseRecordSubHeader(subRow);

                            pageRow = 0;
                            row = subRow;
                            expPageCount++;

                            FormatFreeStyle(ws, "A", subRow, Color.White, Color.White, _bodyContentForground, _contentFontSize, HorizontalAlignmentStyle.Center, true, "AH", pMultipleBorders: MultipleBorders.None, pBorderStyle: GemBox.Spreadsheet.LineStyle.None);
                            FormatFreeStyle(ws, "E", subRow, Color.White, Color.White, _bodyContentForground, _contentFontSize, HorizontalAlignmentStyle.Center, false, "", true, 4, 8, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Bottom, GemBox.Spreadsheet.LineStyle.None);
                            FormatFreeStyle(ws, "J", subRow, Color.White, Color.White, _bodyContentForground, _contentFontSize, HorizontalAlignmentStyle.Left, false, "", true, 9, 26, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Bottom, GemBox.Spreadsheet.LineStyle.None);
                            FormatFreeStyle(ws, "AB", subRow, Color.White, Color.White, _bodyContentForground, _contentFontSize, HorizontalAlignmentStyle.Center, false, "", true, 27, 32, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Bottom, GemBox.Spreadsheet.LineStyle.None);

                            ws.Rows[subRow].Cells["E"].Value = item.wDate?.ToString("yyyy-MM-dd");
                            ws.Rows[subRow].Cells["J"].Value = item.wRemark.Trim();
                            ws.Rows[subRow].Cells["J"].Style.WrapText = true;
                            ws.Rows[subRow].Cells["AB"].Value = item.wFollowedUsr;

                            //item.wFollowedUsr
                            ws.Rows[subRow].AutoFit();

                            // 行高
                            height = ws.Rows[subRow].Height / (628 * 1.4);
                            height = height < 1 ? 1 : height;
                            ws.Rows[subRow].SetHeight(contentHeiht * height, LengthUnit.Pixel);
                            pageRow = pageRow + (int)(height / (double)1) + 1;
                        }
                        subRow++;
                    }

                    if (row != subRow)
                        subRow--;
                }

                if (!(expLst?.Where(item => item.wExpCategory == expCategory).Count() > 0)) {
                    FormatFreeStyle(ws, "E", subRow, Color.White, Color.White, _bodyContentForground, _contentFontSize, HorizontalAlignmentStyle.Left, false, "", true, 4, 31, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
                    ws.Rows[subRow].Cells["E"].Value = Lang.txtNoRelativeData;
                    ws.Rows[subRow].SetHeight(contentHeiht, LengthUnit.Pixel);
                }

                FormatFreeStyle_MergeRow(ws, "A", row, titleColor, titleColor, Color.White, _contentFontSize, HorizontalAlignmentStyle.Center, false, "", true, row, subRow, 0, 3, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 640, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
                ws.Rows[row].Cells["A"].Value = title;
                ws.Rows[row].Cells["A"].Style.Font.Weight = ExcelFont.BoldWeight;

                return subRow;
            });
            // 打印分隔線
            var _printGapLine = new Action<ExcelWorksheet, int, int, int, int, Color>((ws, fromRow, toRow, fromColumn, toColumn, color) => {
                for (int row = fromRow; row <= toRow; row++) {
                    for (int column = fromColumn; column <= toColumn; column++) {
                        ws.Rows[row].Cells[column].Style.Borders.SetBorders(MultipleBorders.Bottom, color, GemBox.Spreadsheet.LineStyle.Thin);
                    }
                }
            });

            #region 消費排行TOP 10（Total）
            var _totalLst = pGetRptMDV4ExpCatRankLst?.Where(item => item.wType == "TOTAL");

            // 子Title
            _row = _printTop10SubHeader(_row);
            pageRow = 0;

            // 食
            _eatRow = _printExpSumResult(_ws, _eatTitle, _eatColor, _contentHeiht, _row, _totalLst, "DINE", "TOP10");
            _row = _eatRow + 1;
            // 住
            _stayRow = _printExpSumResult(_ws, _stayTitle, _stayColor, _contentHeiht, _row, _totalLst, "STAY", "TOP10");
            _row = _stayRow + 1;
            // 行
            _tranRow = _printExpSumResult(_ws, _tranTitle, _tranColor, _contentHeiht, _row, _totalLst, "TRAVEL", "TOP10");
            _row = _tranRow + 1;
            // 購
            _shopRow = _printExpSumResult(_ws, _shopTitle, _shopColor, _contentHeiht, _row, _totalLst, "SHOPPING", "TOP10");
            _row = _shopRow + 1;
            // 樂
            _funRow = _printExpSumResult(_ws, _funTitle, _funColor, _contentHeiht, _row, _totalLst, "ENTERTAINMENT", "TOP10");
            _row = _funRow;

            // 分隔線
            _printGapLine(_ws, _eatRow, _eatRow, 2, 33, _gapLineColor);
            _printGapLine(_ws, _stayRow, _stayRow, 2, 33, _gapLineColor);
            _printGapLine(_ws, _tranRow, _tranRow, 2, 33, _gapLineColor);
            _printGapLine(_ws, _shopRow, _shopRow, 2, 33, _gapLineColor);
            _printGapLine(_ws, _funRow, _funRow, 2, 33, _gapLineColor);
            #endregion

            // 空行
            _row++;

            #region 消費排行TOP 10（Half Year）
            var _halfYearLst = pGetRptMDV4ExpCatRankLst?.Where(item => item.wType == "HALFYEAR");
            expPageCount++;
            pageRow = 0;
            // 子Title
            _ws.HorizontalPageBreaks.Add(_row);
            _printHeader(_row);
            _row++;
            _row = _printTop10HalfYearSubHeader(_row);

            // 食
            _eatRow = _printExpSumResult(_ws, _eatTitle, _eatColor, _contentHeiht, _row, _halfYearLst, "DINE", "HALFTOP10");
            _row = _eatRow + 1;
            // 住
            _stayRow = _printExpSumResult(_ws, _stayTitle, _stayColor, _contentHeiht, _row, _halfYearLst, "STAY", "HALFTOP10");
            _row = _stayRow + 1;
            // 行
            _tranRow = _printExpSumResult(_ws, _tranTitle, _tranColor, _contentHeiht, _row, _halfYearLst, "TRAVEL", "HALFTOP10");
            _row = _tranRow + 1;
            // 購
            _shopRow = _printExpSumResult(_ws, _shopTitle, _shopColor, _contentHeiht, _row, _halfYearLst, "SHOPPING", "HALFTOP10");
            _row = _shopRow + 1;
            // 樂
            _funRow = _printExpSumResult(_ws, _funTitle, _funColor, _contentHeiht, _row, _halfYearLst, "ENTERTAINMENT", "HALFTOP10");
            _row = _funRow;

            // 分隔線
            _printGapLine(_ws, _eatRow, _eatRow, 2, 33, _gapLineColor);
            _printGapLine(_ws, _stayRow, _stayRow, 2, 33, _gapLineColor);
            _printGapLine(_ws, _tranRow, _tranRow, 2, 33, _gapLineColor);
            _printGapLine(_ws, _shopRow, _shopRow, 2, 33, _gapLineColor);
            _printGapLine(_ws, _funRow, _funRow, 2, 33, _gapLineColor);
            #endregion

            // 空行
            _row++;

            #region 消費記錄
            // 子標題;
            _ws.HorizontalPageBreaks.Add(_row);
            _printHeader(_row);
            _row++;
            _row = _printExpenseRecordSubHeader(_row);
            pageRow = 0;

            var _beginRow = _row;
            // 食
            _row = _printExpDtlResult(_ws, _eatTitle, _eatColor, _contentHeiht, _row, pGetRptMDV4ExpRecordLst, "DINE");
            _row++;
            // 住
            _row = _printExpDtlResult(_ws, _stayTitle, _stayColor, _contentHeiht, _row, pGetRptMDV4ExpRecordLst, "STAY");
            _row++;
            // 行

            _row = _printExpDtlResult(_ws, _tranTitle, _tranColor, _contentHeiht, _row, pGetRptMDV4ExpRecordLst, "TRAVEL");
            _row++;
            // 購
            _row = _printExpDtlResult(_ws, _shopTitle, _shopColor, _contentHeiht, _row, pGetRptMDV4ExpRecordLst, "SHOPPING");
            _row++;
            // 樂
            _row = _printExpDtlResult(_ws, _funTitle, _funColor, _contentHeiht, _row, pGetRptMDV4ExpRecordLst, "ENTERTAINMENT");

            // 分隔線
            _printGapLine(_ws, _beginRow, _row, 2, 33, _gapLineColor);
            #endregion
            #endregion
        }


        // 7. 積分餘額
        private void GenExpPoint_Point(string pPrintDate, ExcelWorksheet _ws, List<GetAgentPointExp_V2Result> pGetAgentPointExpLst) {
            //-------設置列寬，總寬度 = 52500------------
            _ws.Columns[0].Width = 550;
            _ws.Columns[1].Width = 950;
            _ws.Columns[2].Width = 950;
            _ws.Columns[31].Width = 950;
            _ws.Columns[32].Width = 950;
            _ws.Columns[33].Width = 550;
            for (int i = 3; i <= 30; i++)
                _ws.Columns[i].Width = 1700;
            //------END 設置列寬，總寬度 = 52500----------

            var _row = 0;
            var _background = Color.FromArgb(255, 255, 255);

            var _mainTitleBackground = Color.FromArgb(100, 148, 49); // 大標題背景色 
            var _subTitleBackground = Color.FromArgb(176, 213, 137); // 小標題背景色

            var _mainTitleForeground = Color.FromArgb(255, 255, 255); // 大標題字體顏色 
            var _subTitleForeground = Color.FromArgb(73, 68, 61); // 小標題字體顏色
            var _bodyTitleForground = Color.FromArgb(100, 148, 49); // 內容標題顏色
            var _bodyContentForground = Color.FromArgb(114, 114, 114);//內容顏色
            var _redForeground = Color.FromArgb(255, 0, 0);// 紅色字體

            var _mainTitleHeight = 100;
            var _subTitleHeight = 100;
            var _contentHeiht = 120;

            var _mainTitleFontSize = 640;
            var _subTitleFontSize = 640;
            var _contentFontSize = 640;

            // 總餘額積分
            var _remain = "SHARE_POINT_REMAIN";
            // 永利餘額積分
            var _wyremain = "NON_SHARE_REMAIN";
            // 本月到期
            var _expire = new[] { "CUR_SHARE_REMAIN", "CUR_TELB_REMAIN", "CUR_MONTH_REMAIN" };

            // 港幣
            var _HKDTitle = $"{Lang.txtHKD}";
            var _HKDRemainAmt = pGetAgentPointExpLst.Where(item => item.wType == _remain && item.wCurrCode == "HKD").Sum(item => item.wAmount_Share ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            var _HKDExpireAmt = pGetAgentPointExpLst.Where(item => _expire.Contains(item.wType) && item.wCurrCode == "HKD").Sum(item => item.wAmount_Share ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            // 永利積分餘額 只有港幣
            var _WYHKDRemainAmt = pGetAgentPointExpLst.Where(item => item.wType == _wyremain && item.wCurrCode == "HKD").Sum(item => item.wAmount_Share ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            // 人民幣
            var _CNYTitle = Lang.txtCNY;
            var _CNYRemainAmt = pGetAgentPointExpLst.Where(item => item.wType == _remain && item.wCurrCode == "CNY").Sum(x => x.wAmount_Share ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            var _CNYExpireAmt = pGetAgentPointExpLst.Where(item => _expire.Contains(item.wType) && item.wCurrCode == "CNY").Sum(x => x.wAmount_Share ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            // 美金
            var _USDTitle = Lang.txtUSD;
            var _USDRemainAmt = pGetAgentPointExpLst.Where(item => item.wType == _remain && item.wCurrCode == "USD").Sum(x => x.wAmount_Share ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            var _USDExpireAmt = pGetAgentPointExpLst.Where(item => _expire.Contains(item.wType) && item.wCurrCode == "USD").Sum(x => x.wAmount_Share ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            // 澳元
            var _AUDTitle = Lang.txtAUD;
            var _AUDRemainAmt = pGetAgentPointExpLst.Where(item => item.wType == _remain && item.wCurrCode == "AUD").Sum(x => x.wAmount_Share ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            var _AUDExpireAmt = pGetAgentPointExpLst.Where(item => _expire.Contains(item.wType) && item.wCurrCode == "AUD").Sum(x => x.wAmount_Share ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            // 披索
            var _PHPTitle = Lang.txtPHP;
            var _PHPRemainAmt = pGetAgentPointExpLst.Where(item => item.wType == _remain && item.wCurrCode == "PHP").Sum(x => x.wAmount_Share ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            var _PHPExpireAmt = pGetAgentPointExpLst.Where(item => _expire.Contains(item.wType) && item.wCurrCode == "PHP").Sum(x => x.wAmount_Share ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            // 新台幣
            var _TWDTitle = $"{Lang.global_New}{Lang.txtTWD}";
            var _TWDRemainAmt = pGetAgentPointExpLst.Where(item => item.wType == _remain && item.wCurrCode == "TWD").Sum(x => x.wAmount_Share ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            var _TWDExpireAmt = pGetAgentPointExpLst.Where(item => _expire.Contains(item.wType) && item.wCurrCode == "TWD").Sum(x => x.wAmount_Share ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            // 韓幣
            var _KRWTitle = Lang.type_CounterChipCode_KRW;
            var _KRWRemainAmt = pGetAgentPointExpLst.Where(item => item.wType == _remain && item.wCurrCode == "KRW").Sum(x => x.wAmount_Share ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            var _KRWExpireAmt = pGetAgentPointExpLst.Where(item => _expire.Contains(item.wType) && item.wCurrCode == "KRW").Sum(x => x.wAmount_Share ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);

            _ws.ViewOptions.ShowGridLines = false;

            #region 大標題
            FormatFreeStyle(_ws, "A", _row, _mainTitleBackground, _mainTitleBackground, _mainTitleForeground, _mainTitleFontSize, HorizontalAlignmentStyle.Center, true, "AH", pMultipleBorders: MultipleBorders.None, pBorderStyle: GemBox.Spreadsheet.LineStyle.None);
            FormatFreeStyle(_ws, "B", _row, _mainTitleBackground, _mainTitleBackground, _mainTitleForeground, _mainTitleFontSize, HorizontalAlignmentStyle.Center, false, "", true, 1, 7, pMultipleBorders: MultipleBorders.None, pBorderStyle: GemBox.Spreadsheet.LineStyle.None);
            FormatFreeStyle(_ws, "AA", _row, _mainTitleBackground, _mainTitleBackground, _mainTitleForeground, 320, HorizontalAlignmentStyle.Right, false, "", true, 26, 32, IsWrapText: true, pMultipleBorders: MultipleBorders.None, pBorderStyle: GemBox.Spreadsheet.LineStyle.None);
            FormatFreeStyle(_ws, "I", _row, _mainTitleBackground, _mainTitleBackground, _mainTitleForeground, _mainTitleFontSize, HorizontalAlignmentStyle.Center, false, "", true, 8, 25, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 640, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None, pWrapTextheight: 1);
            _ws.Rows[_row].Cells["I"].Value = $"{Lang.txtExpenseRecord} • {Lang.txtPoint}";
            _ws.Rows[_row].Cells["AA"].Value = pUpdBy + Environment.NewLine + pPrintDate;
            //_ws.Rows[_row].SetHeight(_mainTitleHeight, LengthUnit.Pixel);
            _ws.Rows[_row].Cells["AB"].Style.Indent += 1;
            #endregion

            // 空行
            _row++;

            #region 積分餘額
            _row++;
            FormatFreeStyle(_ws, "A", _row, _subTitleBackground, _subTitleBackground, _subTitleForeground, _subTitleFontSize, HorizontalAlignmentStyle.Center, true, "AH", pMultipleBorders: MultipleBorders.None, pBorderStyle: GemBox.Spreadsheet.LineStyle.None);
            FormatFreeStyle(_ws, "AA", _row, _subTitleBackground, _subTitleBackground, _subTitleForeground, _subTitleFontSize - 200, HorizontalAlignmentStyle.Right, false, "", true, 26, 32, IsWrapText: false, pMultipleBorders: MultipleBorders.None, pBorderStyle: GemBox.Spreadsheet.LineStyle.None, pExcelFontWeight: ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "C", _row, _subTitleBackground, _subTitleBackground, _subTitleForeground, _subTitleFontSize, HorizontalAlignmentStyle.Left, false, "", true, 2, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 640, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
            FormatFreeStyle(_ws, "H", _row, _subTitleBackground, _subTitleBackground, _subTitleForeground, _subTitleFontSize - 200, HorizontalAlignmentStyle.Left, false, "", true, 7, 25, IsWrapText: false, pMultipleBorders: MultipleBorders.None, pBorderStyle: GemBox.Spreadsheet.LineStyle.None, pExcelFontWeight: ExcelFont.BoldWeight);
            _ws.Rows[_row].Cells["C"].Value = Lang.txtPointBalance;
            _ws.Rows[_row].Cells["H"].Value = $"{Lang.global_txtTotalAmount}（{Lang.txtThisMonthExpire}）";
            _ws.Rows[_row].Cells["AA"].Value = $"{Lang.wFlat}（{Lang.yuan}）";
            _ws.Rows[_row].SetHeight(_subTitleHeight, LengthUnit.Pixel);

            // 港幣、人民幣
            _row++;
            FormatFreeStyle(_ws, "A", _row, Color.White, Color.White, _bodyContentForground, _contentFontSize, HorizontalAlignmentStyle.Center, true, "AH", pMultipleBorders: MultipleBorders.None, pBorderStyle: GemBox.Spreadsheet.LineStyle.None);
            FormatFreeStyle(_ws, "D", _row, Color.White, Color.White, _bodyTitleForground, _contentFontSize, HorizontalAlignmentStyle.Left, false, "", true, 3, 5, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 640, MultipleBorders.Bottom, GemBox.Spreadsheet.LineStyle.None);
            FormatFreeStyle(_ws, "G", _row, Color.White, Color.White, _bodyContentForground, _contentFontSize, HorizontalAlignmentStyle.Left, false, "", true, 6, 16, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Bottom, GemBox.Spreadsheet.LineStyle.None);
            FormatFreeStyle(_ws, "R", _row, Color.White, Color.White, _bodyTitleForground, _contentFontSize, HorizontalAlignmentStyle.Left, false, "", true, 17, 19, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 640, MultipleBorders.Bottom, GemBox.Spreadsheet.LineStyle.None);
            FormatFreeStyle(_ws, "U", _row, Color.White, Color.White, _bodyContentForground, _contentFontSize, HorizontalAlignmentStyle.Left, false, "", true, 20, 30, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Bottom, GemBox.Spreadsheet.LineStyle.None);
            _ws.Rows[_row].Cells["D"].Value = _HKDTitle;
            _ws.Rows[_row].Cells["G"].Value = $"{_HKDRemainAmt}（{_HKDExpireAmt}）";
            _ws.Rows[_row].Cells["R"].Value = _CNYTitle;
            _ws.Rows[_row].Cells["U"].Value = $"{_CNYRemainAmt}（{_CNYExpireAmt}）";
            _ws.Rows[_row].SetHeight(_contentHeiht, LengthUnit.Pixel);
            // 餘額為負數，顯示紅色字體
            if (_HKDRemainAmt.StartsWith("-"))
                _ws.Rows[_row].Cells["G"].GetCharacters(0, _HKDRemainAmt.Length).Font.Color = _redForeground;
            if (_CNYRemainAmt.StartsWith("-"))
                _ws.Rows[_row].Cells["U"].GetCharacters(0, _CNYRemainAmt.Length).Font.Color = _redForeground;

            // 美金、澳元
            _row++;
            FormatFreeStyle(_ws, "A", _row, Color.White, Color.White, _bodyContentForground, _contentFontSize, HorizontalAlignmentStyle.Center, true, "AH", pMultipleBorders: MultipleBorders.None, pBorderStyle: GemBox.Spreadsheet.LineStyle.None);
            FormatFreeStyle(_ws, "D", _row, Color.White, Color.White, _bodyTitleForground, _contentFontSize, HorizontalAlignmentStyle.Left, false, "", true, 3, 5, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 640, MultipleBorders.Bottom, GemBox.Spreadsheet.LineStyle.None);
            FormatFreeStyle(_ws, "G", _row, Color.White, Color.White, _bodyContentForground, _contentFontSize, HorizontalAlignmentStyle.Left, false, "", true, 6, 16, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Bottom, GemBox.Spreadsheet.LineStyle.None);
            FormatFreeStyle(_ws, "R", _row, Color.White, Color.White, _bodyTitleForground, _contentFontSize, HorizontalAlignmentStyle.Left, false, "", true, 17, 19, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 640, MultipleBorders.Bottom, GemBox.Spreadsheet.LineStyle.None);
            FormatFreeStyle(_ws, "U", _row, Color.White, Color.White, _bodyContentForground, _contentFontSize, HorizontalAlignmentStyle.Left, false, "", true, 20, 30, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Bottom, GemBox.Spreadsheet.LineStyle.None);
            _ws.Rows[_row].Cells["D"].Value = _USDTitle;
            _ws.Rows[_row].Cells["G"].Value = $"{_USDRemainAmt}（{_USDExpireAmt}）";
            _ws.Rows[_row].Cells["R"].Value = _AUDTitle;
            _ws.Rows[_row].Cells["U"].Value = $"{_AUDRemainAmt}（{_AUDExpireAmt}）";
            _ws.Rows[_row].SetHeight(_contentHeiht, LengthUnit.Pixel);
            // 餘額為負數，顯示紅色字體
            if (_USDRemainAmt.StartsWith("-"))
                _ws.Rows[_row].Cells["G"].GetCharacters(0, _USDRemainAmt.Length).Font.Color = _redForeground;
            if (_AUDRemainAmt.StartsWith("-"))
                _ws.Rows[_row].Cells["U"].GetCharacters(0, _AUDRemainAmt.Length).Font.Color = _redForeground;

            // 披索、新台幣
            _row++;
            FormatFreeStyle(_ws, "A", _row, Color.White, Color.White, _bodyContentForground, _contentFontSize, HorizontalAlignmentStyle.Center, true, "AH", pMultipleBorders: MultipleBorders.None, pBorderStyle: GemBox.Spreadsheet.LineStyle.None);
            FormatFreeStyle(_ws, "D", _row, Color.White, Color.White, _bodyTitleForground, _contentFontSize, HorizontalAlignmentStyle.Left, false, "", true, 3, 5, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 640, MultipleBorders.Bottom, GemBox.Spreadsheet.LineStyle.None);
            FormatFreeStyle(_ws, "G", _row, Color.White, Color.White, _bodyContentForground, _contentFontSize, HorizontalAlignmentStyle.Left, false, "", true, 6, 16, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Bottom, GemBox.Spreadsheet.LineStyle.None);
            FormatFreeStyle(_ws, "R", _row, Color.White, Color.White, _bodyTitleForground, _contentFontSize, HorizontalAlignmentStyle.Left, false, "", true, 17, 19, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 640, MultipleBorders.Bottom, GemBox.Spreadsheet.LineStyle.None);
            FormatFreeStyle(_ws, "U", _row, Color.White, Color.White, _bodyContentForground, _contentFontSize, HorizontalAlignmentStyle.Left, false, "", true, 20, 30, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Bottom, GemBox.Spreadsheet.LineStyle.None);
            _ws.Rows[_row].Cells["D"].Value = _PHPTitle;
            _ws.Rows[_row].Cells["G"].Value = $"{_PHPRemainAmt}（{_PHPExpireAmt}）";
            _ws.Rows[_row].Cells["R"].Value = _TWDTitle;
            _ws.Rows[_row].Cells["U"].Value = $"{_TWDRemainAmt}（{_TWDExpireAmt}）";
            _ws.Rows[_row].SetHeight(_contentHeiht, LengthUnit.Pixel);
            // 餘額為負數，顯示紅色字體
            if (_PHPRemainAmt.StartsWith("-"))
                _ws.Rows[_row].Cells["G"].GetCharacters(0, _PHPRemainAmt.Length).Font.Color = _redForeground;
            if (_TWDRemainAmt.StartsWith("-"))
                _ws.Rows[_row].Cells["U"].GetCharacters(0, _TWDRemainAmt.Length).Font.Color = _redForeground;

            // 韓幣
            _row++;
            FormatFreeStyle(_ws, "A", _row, Color.White, Color.White, _bodyContentForground, _contentFontSize, HorizontalAlignmentStyle.Center, true, "AH", pMultipleBorders: MultipleBorders.None, pBorderStyle: GemBox.Spreadsheet.LineStyle.None);
            FormatFreeStyle(_ws, "D", _row, Color.White, Color.White, _bodyTitleForground, _contentFontSize, HorizontalAlignmentStyle.Left, false, "", true, 3, 5, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 640, MultipleBorders.Bottom, GemBox.Spreadsheet.LineStyle.None);
            FormatFreeStyle(_ws, "G", _row, Color.White, Color.White, _bodyContentForground, _contentFontSize, HorizontalAlignmentStyle.Left, false, "", true, 6, 16, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Bottom, GemBox.Spreadsheet.LineStyle.None);
            FormatFreeStyle(_ws, "R", _row, Color.White, Color.White, _bodyTitleForground, _contentFontSize, HorizontalAlignmentStyle.Left, false, "", true, 17, 19, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 640, MultipleBorders.Bottom, GemBox.Spreadsheet.LineStyle.None);
            FormatFreeStyle(_ws, "U", _row, Color.White, Color.White, _bodyContentForground, _contentFontSize, HorizontalAlignmentStyle.Left, false, "", true, 20, 30, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Bottom, GemBox.Spreadsheet.LineStyle.None);
            _ws.Rows[_row].Cells["D"].Value = _KRWTitle;
            _ws.Rows[_row].Cells["G"].Value = $"{_KRWRemainAmt}（{_KRWExpireAmt}）";
            _ws.Rows[_row].SetHeight(_contentHeiht, LengthUnit.Pixel);
            // 餘額為負數，顯示紅色字體
            if (_KRWRemainAmt.StartsWith("-"))
                _ws.Rows[_row].Cells["G"].GetCharacters(0, _KRWRemainAmt.Length).Font.Color = _redForeground;
            #endregion

            // 空行
            _row++;

            #region 永利積分餘額
            _row++;
            FormatFreeStyle(_ws, "A", _row, _subTitleBackground, _subTitleBackground, _subTitleForeground, _subTitleFontSize, HorizontalAlignmentStyle.Center, true, "AH", pMultipleBorders: MultipleBorders.None, pBorderStyle: GemBox.Spreadsheet.LineStyle.None);
            FormatFreeStyle(_ws, "AA", _row, _subTitleBackground, _subTitleBackground, _subTitleForeground, _subTitleFontSize - 200, HorizontalAlignmentStyle.Right, false, "", true, 26, 32, IsWrapText: false, pMultipleBorders: MultipleBorders.None, pBorderStyle: GemBox.Spreadsheet.LineStyle.None, pExcelFontWeight: ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "C", _row, _subTitleBackground, _subTitleBackground, _subTitleForeground, _subTitleFontSize, HorizontalAlignmentStyle.Left, false, "", true, 2, 8, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 640, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
            FormatFreeStyle(_ws, "J", _row, _subTitleBackground, _subTitleBackground, _subTitleForeground, _subTitleFontSize - 200, HorizontalAlignmentStyle.Left, false, "", true, 9, 25, IsWrapText: false, pMultipleBorders: MultipleBorders.None, pBorderStyle: GemBox.Spreadsheet.LineStyle.None, pExcelFontWeight: ExcelFont.BoldWeight);
            _ws.Rows[_row].Cells["C"].Value = Lang.txtWYPointBalance;
            _ws.Rows[_row].Cells["J"].Value = Lang.global_txtTotalAmount;
            _ws.Rows[_row].Cells["AA"].Value = $"{Lang.wFlat}（{Lang.yuan}）";
            _ws.Rows[_row].SetHeight(_subTitleHeight, LengthUnit.Pixel);

            // 港幣
            _row++;
            FormatFreeStyle(_ws, "A", _row, Color.White, Color.White, _bodyContentForground, _contentFontSize, HorizontalAlignmentStyle.Center, true, "AH", pMultipleBorders: MultipleBorders.None, pBorderStyle: GemBox.Spreadsheet.LineStyle.None);
            FormatFreeStyle(_ws, "D", _row, Color.White, Color.White, _bodyTitleForground, _contentFontSize, HorizontalAlignmentStyle.Left, false, "", true, 3, 5, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 640, MultipleBorders.Bottom, GemBox.Spreadsheet.LineStyle.None);
            FormatFreeStyle(_ws, "G", _row, Color.White, Color.White, _bodyContentForground, _contentFontSize, HorizontalAlignmentStyle.Left, false, "", true, 6, 16, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Bottom, GemBox.Spreadsheet.LineStyle.None);
            FormatFreeStyle(_ws, "R", _row, Color.White, Color.White, _bodyTitleForground, _contentFontSize, HorizontalAlignmentStyle.Left, false, "", true, 17, 19, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 640, MultipleBorders.Bottom, GemBox.Spreadsheet.LineStyle.None);
            FormatFreeStyle(_ws, "U", _row, Color.White, Color.White, _bodyContentForground, _contentFontSize, HorizontalAlignmentStyle.Left, false, "", true, 20, 30, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Bottom, GemBox.Spreadsheet.LineStyle.None);
            _ws.Rows[_row].Cells["D"].Value = _HKDTitle;
            _ws.Rows[_row].Cells["G"].Value = _WYHKDRemainAmt;
            _ws.Rows[_row].SetHeight(_contentHeiht, LengthUnit.Pixel);
            // 餘額為負數，顯示紅色字體
            if (_WYHKDRemainAmt.StartsWith("-"))
                _ws.Rows[_row].Cells["G"].GetCharacters(0, _WYHKDRemainAmt.Length).Font.Color = _redForeground;
            #endregion
        }

        //8. 接觸 + 禮遇(接觸)
        private void GenContact(string pPrintDate, ExcelWorksheet _ws, List<GetRptMDV4ContactLstResult> LsGetRptMDV4Contact) {

            int CurrRow = 1;
            int rowBaseHeight = 780;

            _ws.Columns[0].Width = 500;
            _ws.Columns[1].Width = 8500;
            _ws.Columns[2].Width = 4500;
            _ws.Columns[3].Width = 4500;
            _ws.Columns[4].Width = 4500;
            _ws.Columns[5].Width = 4500;
            _ws.Columns[6].Width = 4500;
            _ws.Columns[7].Width = 4500;
            _ws.Columns[8].Width = 16000;


            Color _TitleBackColor_Part2 = Color.FromArgb(201, 85, 135); //大標題顏色背景色
            Color _SubTitleColor_Part2 = Color.FromArgb(232, 174, 199);//次標題背景色

            Color _SubTitleSubHeaderColor_Part2 = Color.FromArgb(248, 214, 228); //列表表頭背景色

            Color _GridHeaderTextColor_Part2 = Color.FromArgb(56, 56, 56); //列表表頭字體顏色
            Color _ValueTextColor_Part2 = Color.FromArgb(136, 136, 136); //字段顏色


            _ws.Cells["D1"].Value = Lang.txtContect + " • " + Lang.txtCOMP;
            _ws.Cells["I1"].Value = pUpdBy + Environment.NewLine + pPrintDate;
            FormatFreeStyle(_ws, "A", 0, _TitleBackColor_Part2, _TitleBackColor_Part2, Color.White, 640, HorizontalAlignmentStyle.Center, true, "H");
            FormatFreeStyle(_ws, "D", 0, _TitleBackColor_Part2, _TitleBackColor_Part2, Color.White, 640, HorizontalAlignmentStyle.Center, false, "", true, 3, 7, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "I", 0, _TitleBackColor_Part2, _TitleBackColor_Part2, Color.White, 320, HorizontalAlignmentStyle.Right, IsWrapText: true, pWrapTextheight: 1);
            _ws.Cells["I1"].Style.Indent += 1;

            _ws.NamedRanges.SetPrintTitles(_ws.Rows[0], 1);

            //接觸 • 禮遇                   
            #region 接觸 • 禮遇                 
            CurrRow++;

            //MD接觸
            int mdCount = LsGetRptMDV4Contact.Where(a => a.wType == "MD").Count();
            //CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtAgentMeetUp;
            FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor_Part2, _SubTitleColor_Part2, _GridHeaderTextColor_Part2, 500, HorizontalAlignmentStyle.Left, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor_Part2, _SubTitleColor_Part2, _GridHeaderTextColor_Part2, 600, HorizontalAlignmentStyle.Left, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "C", CurrRow, _SubTitleColor_Part2, _SubTitleColor_Part2, _GridHeaderTextColor_Part2, 500, HorizontalAlignmentStyle.Left, false, "", true, 2, 7, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "I", CurrRow, _SubTitleColor_Part2, _SubTitleColor_Part2, _GridHeaderTextColor_Part2, 500, HorizontalAlignmentStyle.Left, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);

            CurrRow++;

            if (mdCount == 0) {
                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtNoRelativeData;
                FormatFreeStyle(_ws, "A", CurrRow, Color.White, _ValueTextColor_Part2, _ValueTextColor_Part2, 500, HorizontalAlignmentStyle.Left, true, "H", true, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 500, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "B", CurrRow, Color.White, _ValueTextColor_Part2, _ValueTextColor_Part2, 500, HorizontalAlignmentStyle.Left, false, "H", true, 1, 7, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 500, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "I", CurrRow, Color.White, _ValueTextColor_Part2, _ValueTextColor_Part2, 500, HorizontalAlignmentStyle.Center, false, "H", true, 8, 8, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 500, MultipleBorders.Horizontal);

                _ws.Cells["B" + (CurrRow + 1)].Style.Indent = 7;
            } else {
                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtContactDate;
                _ws.Cells["C" + (CurrRow + 1)].Value = Lang.wContactTypeName;
                _ws.Cells["I" + (CurrRow + 1)].Value = Lang.txtOwner;
                FormatFreeStyle(_ws, "A", CurrRow, _SubTitleSubHeaderColor_Part2, _SubTitleSubHeaderColor_Part2, _GridHeaderTextColor_Part2, 500, HorizontalAlignmentStyle.Left, false, "", false, 2, 7, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "B", CurrRow, _SubTitleSubHeaderColor_Part2, _SubTitleSubHeaderColor_Part2, _GridHeaderTextColor_Part2, 500, HorizontalAlignmentStyle.Left, false, "", false, 2, 7, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "C", CurrRow, _SubTitleSubHeaderColor_Part2, _SubTitleSubHeaderColor_Part2, _GridHeaderTextColor_Part2, 500, HorizontalAlignmentStyle.Left, false, "", true, 2, 7, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "I", CurrRow, _SubTitleSubHeaderColor_Part2, _SubTitleSubHeaderColor_Part2, _GridHeaderTextColor_Part2, 500, HorizontalAlignmentStyle.Left, false, "", false, 0, 0, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);

                foreach (var item in LsGetRptMDV4Contact.Where(a => a.wType == "MD")) {
                    CurrRow++;
                    _ws.Cells["B" + (CurrRow + 1)].Value = item.wContactDt.ToString("yyyy-MM-dd");
                    _ws.Cells["C" + (CurrRow + 1)].Value = item.wSubject;
                    _ws.Cells["I" + (CurrRow + 1)].Value = item.wFollowBy;
                    FormatFreeStyle(_ws, "A", CurrRow, Color.White, _ValueTextColor_Part2, _ValueTextColor_Part2, 500, HorizontalAlignmentStyle.Left, true, "H", true, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 500, MultipleBorders.Horizontal);
                    FormatFreeStyle(_ws, "B", CurrRow, Color.White, _ValueTextColor_Part2, _ValueTextColor_Part2, 500, HorizontalAlignmentStyle.Left, true, "H", true, 1, 1, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 500, MultipleBorders.Horizontal);
                    FormatFreeStyle(_ws, "C", CurrRow, Color.White, _ValueTextColor_Part2, _ValueTextColor_Part2, 500, HorizontalAlignmentStyle.Left, false, "H", true, 2, 7, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 500, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin, pWrapTextheight: 1);
                    FormatFreeStyle(_ws, "I", CurrRow, Color.White, _ValueTextColor_Part2, _ValueTextColor_Part2, 500, HorizontalAlignmentStyle.Left, false, "H", true, 8, 8, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 500, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin, pWrapTextheight: 1);

                    var maxCount = item.wSubject.Count() > item.wFollowBy.Count() ? item.wSubject.Count() : item.wFollowBy.Count();

                    if (maxCount > 20)
                        _ws.Cells["C" + (CurrRow + 1)].Row.Height = rowBaseHeight * ((maxCount / 20) + 1) > 1200 ? rowBaseHeight * ((maxCount / 20) + 1) : 1200;
                    else
                        _ws.Cells["C" + (CurrRow + 1)].Row.Height = 1200;
                }
            }


            //VIP接觸
            //CurrRow++;
            int vipCount = LsGetRptMDV4Contact.Where(a => a.wType == "VIP").Count();
            //_ws.HorizontalPageBreaks.Add(CurrRow);
            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtVIPMeetUp;
            FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor_Part2, _SubTitleColor_Part2, _GridHeaderTextColor_Part2, 500, HorizontalAlignmentStyle.Left, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor_Part2, _SubTitleColor_Part2, _GridHeaderTextColor_Part2, 600, HorizontalAlignmentStyle.Left, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "C", CurrRow, _SubTitleColor_Part2, _SubTitleColor_Part2, _GridHeaderTextColor_Part2, 500, HorizontalAlignmentStyle.Left, false, "", true, 2, 7, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "I", CurrRow, _SubTitleColor_Part2, _SubTitleColor_Part2, _GridHeaderTextColor_Part2, 500, HorizontalAlignmentStyle.Left, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);

            CurrRow++;

            if (vipCount == 0) {
                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtNoRelativeData;
                FormatFreeStyle(_ws, "A", CurrRow, Color.White, _ValueTextColor_Part2, _ValueTextColor_Part2, 500, HorizontalAlignmentStyle.Left, true, "H", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 500, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "B", CurrRow, Color.White, _ValueTextColor_Part2, _ValueTextColor_Part2, 500, HorizontalAlignmentStyle.Left, false, "H", true, 1, 7, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 500, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "I", CurrRow, Color.White, _ValueTextColor_Part2, _ValueTextColor_Part2, 500, HorizontalAlignmentStyle.Center, false, "H", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 500, MultipleBorders.Horizontal);

                _ws.Cells["B" + (CurrRow + 1)].Style.Indent = 7;
            } else {
                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtContactDate;
                _ws.Cells["C" + (CurrRow + 1)].Value = Lang.wContactTypeName;
                _ws.Cells["I" + (CurrRow + 1)].Value = Lang.txtOwner;

                FormatFreeStyle(_ws, "A", CurrRow, _SubTitleSubHeaderColor_Part2, _SubTitleSubHeaderColor_Part2, _GridHeaderTextColor_Part2, 500, HorizontalAlignmentStyle.Left, false, "", false, 2, 7, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "B", CurrRow, _SubTitleSubHeaderColor_Part2, _SubTitleSubHeaderColor_Part2, _GridHeaderTextColor_Part2, 500, HorizontalAlignmentStyle.Left, false, "", false, 2, 7, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "C", CurrRow, _SubTitleSubHeaderColor_Part2, _SubTitleSubHeaderColor_Part2, _GridHeaderTextColor_Part2, 500, HorizontalAlignmentStyle.Left, false, "", true, 2, 7, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "I", CurrRow, _SubTitleSubHeaderColor_Part2, _SubTitleSubHeaderColor_Part2, _GridHeaderTextColor_Part2, 500, HorizontalAlignmentStyle.Left, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);

                foreach (var item in LsGetRptMDV4Contact.Where(a => a.wType == "VIP")) {
                    CurrRow++;
                    _ws.Cells["B" + (CurrRow + 1)].Value = item.wContactDt.ToString("yyyy-MM-dd");
                    _ws.Cells["C" + (CurrRow + 1)].Value = item.wSubject;
                    _ws.Cells["I" + (CurrRow + 1)].Value = item.wFollowBy;
                    FormatFreeStyle(_ws, "A", CurrRow, Color.White, _ValueTextColor_Part2, _ValueTextColor_Part2, 500, HorizontalAlignmentStyle.Left, true, "H", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 500, MultipleBorders.Horizontal);
                    FormatFreeStyle(_ws, "B", CurrRow, Color.White, _ValueTextColor_Part2, _ValueTextColor_Part2, 500, HorizontalAlignmentStyle.Left, true, "H", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 500, MultipleBorders.Horizontal);
                    FormatFreeStyle(_ws, "C", CurrRow, Color.White, _ValueTextColor_Part2, _ValueTextColor_Part2, 500, HorizontalAlignmentStyle.Left, false, "H", true, 2, 7, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 500, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin, pWrapTextheight: 1);
                    FormatFreeStyle(_ws, "I", CurrRow, Color.White, _ValueTextColor_Part2, _ValueTextColor_Part2, 500, HorizontalAlignmentStyle.Left, false, "H", false, 0, 0, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 500, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin, pWrapTextheight: 1);

                    var maxCount = item.wSubject.Count() > item.wFollowBy.Count() ? item.wSubject.Count() : item.wFollowBy.Count();

                    if (maxCount > 20)
                        _ws.Cells["C" + (CurrRow + 1)].Row.Height = rowBaseHeight * ((maxCount / 20) + 1) > 1200 ? rowBaseHeight * ((maxCount / 20) + 1) : 1200;
                    else
                        _ws.Cells["C" + (CurrRow + 1)].Row.Height = 1200;
                }

            }

            #endregion
        }

        //8. 接觸 + 禮遇(禮遇)
        private void GenGift(string pPrintDate, ExcelWorksheet _ws, List<GetRptMDV4GiftLstResult> LsGetRptMDV4Gift) {

            int CurrRow = 1;
            int rowBaseHeight = 780;

            _ws.Columns[0].Width = 500;
            _ws.Columns[1].Width = 8500;
            _ws.Columns[2].Width = 5400;
            _ws.Columns[3].Width = 5400;
            _ws.Columns[4].Width = 5400;
            _ws.Columns[5].Width = 5400;
            _ws.Columns[6].Width = 5400;
            _ws.Columns[7].Width = 5400;
            _ws.Columns[8].Width = 8000;
            _ws.Columns[9].Width = 500;


            Color _TitleBackColor_Part2 = Color.FromArgb(201, 85, 135); //大標題顏色背景色 
            Color _SubTitleColor_Part2 = Color.FromArgb(232, 174, 199);//次標題背景色

            Color _SubTitleSubHeaderColor_Part2 = Color.FromArgb(248, 214, 228); //列表表頭背景色

            Color _GridHeaderTextColor_Part2 = Color.FromArgb(56, 56, 56); //列表表頭字體顏色
            Color _ValueTextColor_Part2 = Color.FromArgb(136, 136, 136); //字段值顏色
            Color _TitleTextColor = Color.FromArgb(203, 93, 140);//字段顏色
            Color _ValueTextColor = Color.FromArgb(136, 136, 136);


            _ws.Cells["C1"].Value = Lang.txtContect + " • " + Lang.txtCOMP;
            _ws.Cells["I1"].Value = pUpdBy + Environment.NewLine + pPrintDate;
            FormatFreeStyle(_ws, "A", 0, _TitleBackColor_Part2, _TitleBackColor_Part2, Color.White, 640, HorizontalAlignmentStyle.Center, false, "", true, 0, 1);
            FormatFreeStyle(_ws, "C", 0, _TitleBackColor_Part2, _TitleBackColor_Part2, Color.White, 640, HorizontalAlignmentStyle.Center, false, "", true, 2, 7, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "I", 0, _TitleBackColor_Part2, _TitleBackColor_Part2, Color.White, 320, HorizontalAlignmentStyle.Right, false, "", true, 8, 9, true, pWrapTextheight: 1);
            _ws.Cells["J1"].Style.Indent += 1;

            _ws.NamedRanges.SetPrintTitles(_ws.Rows[0], 1);

            //可禮遇金額
            #region
            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtAvalGitAmount;
            _ws.Cells["I" + (CurrRow + 1)].Value = Lang.txtHKD + " | " + Lang.txtUnitD + "  ";
            FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor_Part2, _SubTitleColor_Part2, _GridHeaderTextColor_Part2, 500);
            FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor_Part2, _SubTitleColor_Part2, _GridHeaderTextColor_Part2, 600, HorizontalAlignmentStyle.Left, false, "", true, 1, 7, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "I", CurrRow, _SubTitleColor_Part2, _SubTitleColor_Part2, _GridHeaderTextColor_Part2, 400, HorizontalAlignmentStyle.Right, false, "", false, 1, 7, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "J", CurrRow, _SubTitleColor_Part2, _SubTitleColor_Part2, _GridHeaderTextColor_Part2, 500);

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtCurrentMonth;
            _ws.Cells["D" + (CurrRow + 1)].Value = (_pThisMthCompAmount ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            FormatFreeStyle(_ws, "A", CurrRow, Color.White, Color.White, _TitleTextColor, 500);
            FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 1, 2, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "D", CurrRow, Color.White, Color.White, (_pThisMthCompAmount ?? 0) < 0 ? Color.Red : _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 3, 4);

            _ws.Cells["F" + (CurrRow + 1)].Value = Lang.txtHistoryCount;
            _ws.Cells["H" + (CurrRow + 1)].Value = (_pCompAmount ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            FormatFreeStyle(_ws, "F", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 5, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "H", CurrRow, Color.White, Color.White, (_pCompAmount ?? 0) < 0 ? Color.Red : _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 7, 9);
            #endregion

            //禮遇紀錄（最近十次）              
            #region         
            CurrRow += 3;

            int count = LsGetRptMDV4Gift.Count();
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtTenGiftRecord;
            FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor_Part2, _SubTitleColor_Part2, _GridHeaderTextColor_Part2, 500);
            FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor_Part2, _SubTitleColor_Part2, _GridHeaderTextColor_Part2, 600, HorizontalAlignmentStyle.Left, false, "", true, 1, 7, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "I", CurrRow, _SubTitleColor_Part2, _SubTitleColor_Part2, _GridHeaderTextColor_Part2, 500, HorizontalAlignmentStyle.Left, false, "", false, 1, 7, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "J", CurrRow, _SubTitleColor_Part2, _SubTitleColor_Part2, _GridHeaderTextColor_Part2, 500);

            if (count == 0) {
                CurrRow++;
                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtNoRelativeData;
                FormatFreeStyle(_ws, "A", CurrRow, Color.White, _ValueTextColor_Part2, _ValueTextColor_Part2, 500);
                FormatFreeStyle(_ws, "B", CurrRow, Color.White, _ValueTextColor_Part2, _ValueTextColor_Part2, 500, HorizontalAlignmentStyle.Left, false, "H", true, 1, 7, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 500, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "I", CurrRow, Color.White, _ValueTextColor_Part2, _ValueTextColor_Part2, 500, HorizontalAlignmentStyle.Center, false, "H", true, 8, 8, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 500, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "J", CurrRow, Color.White, _ValueTextColor_Part2, _ValueTextColor_Part2, 500, HorizontalAlignmentStyle.Left, false, "H", true, 9, 9, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 500, MultipleBorders.Horizontal);

                _ws.Cells["B" + (CurrRow + 1)].Style.Indent = 7;
            } else {
                foreach (var item in LsGetRptMDV4Gift) {
                    CurrRow += 1;
                    FormatFreeStyle(_ws, "B", CurrRow, _SubTitleSubHeaderColor_Part2, _SubTitleSubHeaderColor_Part2, _GridHeaderTextColor_Part2, 500, HorizontalAlignmentStyle.Left, false, "", true, 0, 9, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height - 1300;

                    CurrRow++;
                    _ws.Cells["B" + (CurrRow + 1)].Value = item.wDate.ToString("yyyy-MM-dd");
                    _ws.Cells["I" + (CurrRow + 1)].Value = item.wIsReceived == 'Y' ? Lang.wIsReceived : Lang.txtNotReceived;
                    FormatFreeStyle(_ws, "A", CurrRow, _SubTitleSubHeaderColor_Part2, _SubTitleSubHeaderColor_Part2, _GridHeaderTextColor_Part2, 500);
                    FormatFreeStyle(_ws, "B", CurrRow, _SubTitleSubHeaderColor_Part2, _SubTitleSubHeaderColor_Part2, _GridHeaderTextColor_Part2, 500, HorizontalAlignmentStyle.Left, false, "", true, 1, 7, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    FormatFreeStyle(_ws, "I", CurrRow, item.wIsReceived == 'Y' ? Color.FromArgb(4, 159, 233) : Color.FromArgb(169, 60, 225), _SubTitleSubHeaderColor_Part2, Color.White, 400, HorizontalAlignmentStyle.Center, false, "", false, 8, 10, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    FormatFreeStyle(_ws, "J", CurrRow, _SubTitleSubHeaderColor_Part2, _SubTitleSubHeaderColor_Part2, _GridHeaderTextColor_Part2, 500);
                    _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height - 650;

                    CurrRow += 1;
                    FormatFreeStyle(_ws, "B", CurrRow, _SubTitleSubHeaderColor_Part2, _SubTitleSubHeaderColor_Part2, _GridHeaderTextColor_Part2, 500, HorizontalAlignmentStyle.Left, false, "", true, 0, 9, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height - 1300;

                    CurrRow++;
                    _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wType;
                    _ws.Cells["C" + (CurrRow + 1)].Value = item.wType;
                    FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 1, 1, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    FormatFreeStyle(_ws, "C", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 2, 4);

                    _ws.Cells["F" + (CurrRow + 1)].Value = Lang.txtDepartment;
                    _ws.Cells["G" + (CurrRow + 1)].Value = item.wReqDeptCdCName;
                    FormatFreeStyle(_ws, "F", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 5, 5, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    FormatFreeStyle(_ws, "G", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 6, 9);
                    _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height + 550;

                    CurrRow++;
                    _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wSubType;
                    _ws.Cells["C" + (CurrRow + 1)].Value = item.wSubType;
                    FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 1, 1, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    FormatFreeStyle(_ws, "C", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 2, 4);

                    _ws.Cells["F" + (CurrRow + 1)].Value = Lang.global_txtAmount;
                    _ws.Cells["G" + (CurrRow + 1)].Value = item.wCurrCode + " " + (item.wAmount).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                    FormatFreeStyle(_ws, "F", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 5, 5, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    FormatFreeStyle(_ws, "G", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 6, 9);
                    _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height + 550;

                    CurrRow++;
                    _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtRemark;
                    _ws.Cells["C" + (CurrRow + 1)].Value = item.wRemark;
                    FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 1, 1, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    FormatFreeStyle(_ws, "C", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "H", true, 2, 9, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 500, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin, pWrapTextheight: 1);
                    if (item.wRemark.Count() > 20)
                        _ws.Cells["C" + (CurrRow + 1)].Row.Height = rowBaseHeight * ((item.wRemark.Count() / 20) + 1);
                    else
                        _ws.Cells["C" + (CurrRow + 1)].Row.Height = _ws.Cells["C" + (CurrRow + 1)].Row.Height + 550;
                }
            }
            #endregion
        }

        //海外團 + 節目
        private void GenActivity(string pPrintDate, ExcelWorksheet _ws, List<GetRptMDV4CorpEventLstResult> LsGetRptMDV4CorpEvent, List<GetRptMDV4ForeignTourLstResult> LsGetRptMDV4ForeignTour) {
            int CurrRow = 1;
            int rowBaseHeight = 780;

            _ws.Columns[0].Width = 500;
            _ws.Columns[1].Width = 8500;
            _ws.Columns[2].Width = 4500;
            _ws.Columns[3].Width = 4500;
            _ws.Columns[4].Width = 4500;
            _ws.Columns[5].Width = 4500;
            _ws.Columns[6].Width = 4500;
            _ws.Columns[7].Width = 4500;
            _ws.Columns[8].Width = 16000;


            Color _TitleBackColor_Part2 = Color.FromArgb(114, 102, 186); //大標題顏色背景色
            Color _SubTitleColor_Part2 = Color.FromArgb(182, 176, 219);//次標題背景色

            Color _SubTitleSubHeaderColor_Part2 = Color.FromArgb(234, 231, 253); //列表表頭背景色

            Color _GridHeaderTextColor_Part2 = Color.FromArgb(56, 56, 56); //列表表頭字體顏色
            Color _ValueTextColor_Part2 = Color.FromArgb(136, 136, 136); //字段顏色


            _ws.Cells["D1"].Value = Lang.wActivity + " • " + Lang.txtInterest;
            _ws.Cells["I1"].Value = pUpdBy + Environment.NewLine + pPrintDate;
            FormatFreeStyle(_ws, "A", 0, _TitleBackColor_Part2, _TitleBackColor_Part2, Color.White, 640, HorizontalAlignmentStyle.Center, false, "", true, 0, 2);
            FormatFreeStyle(_ws, "D", 0, _TitleBackColor_Part2, _TitleBackColor_Part2, Color.White, 640, HorizontalAlignmentStyle.Center, false, "", true, 3, 7, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "I", 0, _TitleBackColor_Part2, _TitleBackColor_Part2, Color.White, 320, HorizontalAlignmentStyle.Right, false, "", true, 8, 8, true, pWrapTextheight: 1);
            _ws.Cells["I1"].Style.Indent += 1;

            _ws.NamedRanges.SetPrintTitles(_ws.Rows[0], 1);

            #region                     
            CurrRow++;

            //節目
            int eventCount = LsGetRptMDV4CorpEvent.Count();
            //CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wProgramme;
            FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor_Part2, _SubTitleColor_Part2, _GridHeaderTextColor_Part2, 500, HorizontalAlignmentStyle.Left, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor_Part2, _SubTitleColor_Part2, _GridHeaderTextColor_Part2, 600, HorizontalAlignmentStyle.Left, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "C", CurrRow, _SubTitleColor_Part2, _SubTitleColor_Part2, _GridHeaderTextColor_Part2, 500, HorizontalAlignmentStyle.Left, false, "", true, 2, 7, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "I", CurrRow, _SubTitleColor_Part2, _SubTitleColor_Part2, _GridHeaderTextColor_Part2, 500, HorizontalAlignmentStyle.Left, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);

            CurrRow++;

            if (eventCount == 0) {
                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtNoRelativeData;
                FormatFreeStyle(_ws, "A", CurrRow, Color.White, _ValueTextColor_Part2, _ValueTextColor_Part2, 500, HorizontalAlignmentStyle.Left, true, "H", true, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 500, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "B", CurrRow, Color.White, _ValueTextColor_Part2, _ValueTextColor_Part2, 500, HorizontalAlignmentStyle.Left, false, "H", true, 1, 7, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 500, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "I", CurrRow, Color.White, _ValueTextColor_Part2, _ValueTextColor_Part2, 500, HorizontalAlignmentStyle.Center, false, "H", true, 8, 8, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 500, MultipleBorders.Horizontal);

                _ws.Cells["B" + (CurrRow + 1)].Style.Indent = 7;
            } else {
                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtQueryStartDt;
                _ws.Cells["C" + (CurrRow + 1)].Value = Lang.wContactTypeName;
                _ws.Cells["I" + (CurrRow + 1)].Value = Lang.wCategoryName;
                FormatFreeStyle(_ws, "A", CurrRow, _SubTitleSubHeaderColor_Part2, _SubTitleSubHeaderColor_Part2, _GridHeaderTextColor_Part2, 500, HorizontalAlignmentStyle.Left, false, "", false, 2, 7, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "B", CurrRow, _SubTitleSubHeaderColor_Part2, _SubTitleSubHeaderColor_Part2, _GridHeaderTextColor_Part2, 500, HorizontalAlignmentStyle.Left, false, "", false, 2, 7, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "C", CurrRow, _SubTitleSubHeaderColor_Part2, _SubTitleSubHeaderColor_Part2, _GridHeaderTextColor_Part2, 500, HorizontalAlignmentStyle.Left, false, "", true, 2, 7, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "I", CurrRow, _SubTitleSubHeaderColor_Part2, _SubTitleSubHeaderColor_Part2, _GridHeaderTextColor_Part2, 500, HorizontalAlignmentStyle.Left, false, "", false, 0, 0, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);

                foreach (var item in LsGetRptMDV4CorpEvent) {
                    CurrRow++;
                    _ws.Cells["B" + (CurrRow + 1)].Value = item.wStartDt.ToString("yyyy-MM-dd");
                    _ws.Cells["C" + (CurrRow + 1)].Value = item.wName;
                    _ws.Cells["I" + (CurrRow + 1)].Value = item.wCategoryCName;
                    FormatFreeStyle(_ws, "A", CurrRow, Color.White, _ValueTextColor_Part2, _ValueTextColor_Part2, 500, HorizontalAlignmentStyle.Left, true, "H", true, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 500, MultipleBorders.Horizontal);
                    FormatFreeStyle(_ws, "B", CurrRow, Color.White, _ValueTextColor_Part2, _ValueTextColor_Part2, 500, HorizontalAlignmentStyle.Left, true, "H", true, 1, 1, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 500, MultipleBorders.Horizontal);
                    FormatFreeStyle(_ws, "C", CurrRow, Color.White, _ValueTextColor_Part2, _ValueTextColor_Part2, 500, HorizontalAlignmentStyle.Left, false, "H", true, 2, 7, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 500, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin, pWrapTextheight: 1);
                    FormatFreeStyle(_ws, "I", CurrRow, Color.White, _ValueTextColor_Part2, _ValueTextColor_Part2, 500, HorizontalAlignmentStyle.Left, false, "H", true, 8, 8, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 500, MultipleBorders.Horizontal);

                    if (item.wName.Count() > 20)
                        _ws.Cells["C" + (CurrRow + 1)].Row.Height = rowBaseHeight * ((item.wName.Count() / 20) + 1) > 1200 ? rowBaseHeight * ((item.wName.Count() / 20) + 1) : 1200;
                    else
                        _ws.Cells["C" + (CurrRow + 1)].Row.Height = 1200;
                }
            }


            //海外團
            //CurrRow++;
            int vipCount = LsGetRptMDV4ForeignTour.Count();
            //_ws.HorizontalPageBreaks.Add(CurrRow);

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtAbroad;
            FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor_Part2, _SubTitleColor_Part2, _GridHeaderTextColor_Part2, 500, HorizontalAlignmentStyle.Left, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor_Part2, _SubTitleColor_Part2, _GridHeaderTextColor_Part2, 600, HorizontalAlignmentStyle.Left, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "C", CurrRow, _SubTitleColor_Part2, _SubTitleColor_Part2, _GridHeaderTextColor_Part2, 500, HorizontalAlignmentStyle.Left, false, "", true, 2, 7, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "I", CurrRow, _SubTitleColor_Part2, _SubTitleColor_Part2, _GridHeaderTextColor_Part2, 500, HorizontalAlignmentStyle.Left, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);

            CurrRow++;

            if (vipCount == 0) {
                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtNoRelativeData;
                FormatFreeStyle(_ws, "A", CurrRow, Color.White, _ValueTextColor_Part2, _ValueTextColor_Part2, 500, HorizontalAlignmentStyle.Left, true, "H", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 500, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "B", CurrRow, Color.White, _ValueTextColor_Part2, _ValueTextColor_Part2, 500, HorizontalAlignmentStyle.Left, false, "H", true, 1, 7, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 500, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "I", CurrRow, Color.White, _ValueTextColor_Part2, _ValueTextColor_Part2, 500, HorizontalAlignmentStyle.Center, false, "H", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 500, MultipleBorders.Horizontal);

                _ws.Cells["B" + (CurrRow + 1)].Style.Indent = 7;
            } else {
                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtForeignStartDate;
                _ws.Cells["C" + (CurrRow + 1)].Value = Lang.txtGameSiteName;
                _ws.Cells["I" + (CurrRow + 1)].Value = Lang.wCapital;

                FormatFreeStyle(_ws, "A", CurrRow, _SubTitleSubHeaderColor_Part2, _SubTitleSubHeaderColor_Part2, _GridHeaderTextColor_Part2, 500, HorizontalAlignmentStyle.Left, false, "", false, 2, 7, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "B", CurrRow, _SubTitleSubHeaderColor_Part2, _SubTitleSubHeaderColor_Part2, _GridHeaderTextColor_Part2, 500, HorizontalAlignmentStyle.Left, false, "", false, 2, 7, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "C", CurrRow, _SubTitleSubHeaderColor_Part2, _SubTitleSubHeaderColor_Part2, _GridHeaderTextColor_Part2, 500, HorizontalAlignmentStyle.Left, false, "", true, 2, 7, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
                FormatFreeStyle(_ws, "I", CurrRow, _SubTitleSubHeaderColor_Part2, _SubTitleSubHeaderColor_Part2, _GridHeaderTextColor_Part2, 500, HorizontalAlignmentStyle.Left, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);

                foreach (var item in LsGetRptMDV4ForeignTour) {
                    CurrRow++;
                    _ws.Cells["B" + (CurrRow + 1)].Value = item.wStartDate.ToString("yyyy-MM-dd");
                    _ws.Cells["C" + (CurrRow + 1)].Value = item.wGameSiteCName;
                    _ws.Cells["I" + (CurrRow + 1)].Value = Convert.ToInt32(item.wCapitalAmt / 10000);
                    FormatFreeStyle(_ws, "A", CurrRow, Color.White, _ValueTextColor_Part2, _ValueTextColor_Part2, 500, HorizontalAlignmentStyle.Left, true, "H", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 500, MultipleBorders.Horizontal);
                    FormatFreeStyle(_ws, "B", CurrRow, Color.White, _ValueTextColor_Part2, _ValueTextColor_Part2, 500, HorizontalAlignmentStyle.Left, true, "H", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 500, MultipleBorders.Horizontal);
                    FormatFreeStyle(_ws, "C", CurrRow, Color.White, _ValueTextColor_Part2, _ValueTextColor_Part2, 500, HorizontalAlignmentStyle.Left, false, "H", true, 2, 7, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 500, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin, pWrapTextheight: 1);
                    FormatFreeStyle(_ws, "I", CurrRow, Color.White, _ValueTextColor_Part2, _ValueTextColor_Part2, 500, HorizontalAlignmentStyle.Left, false, "H", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 500, MultipleBorders.Horizontal);

                    if (item.wGameSiteCName.Count() > 20)
                        _ws.Cells["C" + (CurrRow + 1)].Row.Height = rowBaseHeight * ((item.wGameSiteCName.Count() / 20) + 1) > 1200 ? rowBaseHeight * ((item.wGameSiteCName.Count() / 20) + 1) : 1200;
                    else
                        _ws.Cells["C" + (CurrRow + 1)].Row.Height = 1200;
                }
            }

            #endregion
        }

        //活動喜好 戶主喜好
        private void GenActInterestAgent(string pPrintDate, ExcelWorksheet _ws, List<List<AgentPreferenceAndInterestV2datasetModel>> LstAgentPreferenceAndInterest) {
            int CurrRow = 0;
            Color _TitleBackColor = Color.FromArgb(114, 102, 186);
            Color _SubTitleColor = Color.FromArgb(182, 176, 219);
            Color _GridHeaderColor = Color.FromArgb(229, 229, 229);
            Color _TitleTextColor = Color.FromArgb(93, 88, 82);
            Color _ValueTextColor = Color.FromArgb(136, 136, 136);

            Color _GridHeaderColor_Eat = Color.FromArgb(217, 130, 201);
            Color _GridHeaderColor_Live = Color.FromArgb(229, 183, 93);
            Color _GridHeaderColor_Travel = Color.FromArgb(211, 91, 94);
            Color _GridHeaderColor_Brand = Color.FromArgb(110, 158, 58);
            Color _GridHeaderColor_Entertainment = Color.FromArgb(97, 199, 213);
            Color _GridHeaderColor_Personal = Color.FromArgb(228, 147, 148);
            Color _FlagTextColor = Color.FromArgb(63, 21, 132);

            _ws.Columns[0].Width = 500;
            _ws.Columns[1].Width = 3200;
            _ws.Columns[2].Width = 4000; //6 character, 7character = 4800
            _ws.Columns[3].Width = 1200;
            _ws.Columns[4].Width = 4000;
            _ws.Columns[5].Width = 1200;
            _ws.Columns[6].Width = 4000;
            _ws.Columns[7].Width = 1200;
            _ws.Columns[8].Width = 4000;
            _ws.Columns[9].Width = 1200;
            _ws.Columns[10].Width = 4000;
            _ws.Columns[11].Width = 1200;
            _ws.Columns[12].Width = 3500;
            _ws.Columns[13].Width = 1200;
            _ws.Columns[14].Width = 3500;
            _ws.Columns[15].Width = 1200;
            _ws.Columns[16].Width = 4300;
            _ws.Columns[17].Width = 500;

            _ws.Cells["G1"].Value = Lang.wActivity + " • " + Lang.txtInterest;
            _ws.Cells["O1"].Value = pUpdBy + Environment.NewLine + pPrintDate;
            FormatFreeStyle(_ws, "A", CurrRow, _TitleBackColor, _TitleBackColor, Color.White, 640, HorizontalAlignmentStyle.Center, true, "N", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "A", 0, _TitleBackColor, _TitleBackColor, Color.White, 640, HorizontalAlignmentStyle.Center, false, "", true, 6, 10, true);
            FormatFreeStyle(_ws, "O", 0, _TitleBackColor, _TitleBackColor, Color.White, 320, HorizontalAlignmentStyle.Right, false, "", true, 14, 17, true, pWrapTextheight: 1);
            _ws.Cells["R1"].Style.Indent += 1;

            //_ws.Cells["G1"].Row.Height = _ws.Cells["G1"].Row.Height + 800;
            _ws.NamedRanges.SetPrintTitles(_ws.Rows[0], 1);

            #region 喜好

            CurrRow += 2;
            FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor, _SubTitleColor, _TitleTextColor, 440, HorizontalAlignmentStyle.Left, false, "", true, 0, 17, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            _ws.Cells["B" + (CurrRow + 1)].Row.Height = 200;

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = " " + Lang.global_txtHabit;
            _ws.Cells["O" + (CurrRow + 1)].Value = Lang.txtAuthIndentityAgent + Lang.global_txtHabit;
            FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor, _SubTitleColor, _TitleTextColor, 600, HorizontalAlignmentStyle.Left, false, "", true, 0, 13, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "O", CurrRow, _FlagTextColor, _FlagTextColor, Color.White, 440, HorizontalAlignmentStyle.Center, false, "", true, 14, 16, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "R", CurrRow, _SubTitleColor, _SubTitleColor, _TitleTextColor, 440);
            _ws.Cells["B" + (CurrRow + 1)].Row.Height = 800;

            CurrRow += 1;
            FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor, _SubTitleColor, _TitleTextColor, 440, HorizontalAlignmentStyle.Left, false, "", true, 0, 17, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            _ws.Cells["B" + (CurrRow + 1)].Row.Height = 200;

            //食
            int originalRow = CurrRow + 1;
            GenInterestData(Lang.txtEat, _ws, LstAgentPreferenceAndInterest, originalRow, ref CurrRow);

            //住
            originalRow = CurrRow + 1;
            GenInterestData(Lang.txtLive, _ws, LstAgentPreferenceAndInterest, originalRow, ref CurrRow);


            //行
            originalRow = CurrRow + 1;
            GenInterestData(Lang.txtWalk, _ws, LstAgentPreferenceAndInterest, originalRow, ref CurrRow);

            //購
            originalRow = CurrRow + 1;
            GenInterestData(Lang.txtShopping, _ws, LstAgentPreferenceAndInterest, originalRow, ref CurrRow);


            //樂
            originalRow = CurrRow + 1;
            GenInterestData(Lang.txtFun, _ws, LstAgentPreferenceAndInterest, originalRow, ref CurrRow);

            #endregion
        }

        //信貸概況 + 首次批額記錄/文件 + 批額年資
        private void GenSectionCreditInfo(string pPrintDate, ExcelWorksheet _ws, List<GetRptMDV4CreditSummaryResult> LstCreditSummary, List<GetRptMDV4CreditDocLstResult> LstCreditDoc, List<GetRptMDV4CreditHistoryResult> LstMDCreditHistory) {
            int CurrRow = 0;
            Color _TitleBackColor = Color.FromArgb(0, 141, 117);
            Color _SubTitleColor = Color.FromArgb(155, 211, 202);
            Color _GridHeaderColor = Color.FromArgb(219, 243, 239);
            Color _GridHdrTextColor = Color.FromArgb(73, 68, 61);
            Color _GridSubHdrTextColor = Color.FromArgb(43, 43, 43);
            Color _TitleTextColor = Color.FromArgb(35, 157, 136);
            Color _ValueTextColor = Color.FromArgb(142, 142, 142);

            _ws.Columns[0].Width = 500;
            _ws.Columns[1].Width = 5500;
            _ws.Columns[2].Width = 3500;
            _ws.Columns[3].Width = 3000;
            _ws.Columns[4].Width = 4000;
            _ws.Columns[5].Width = 4000;
            _ws.Columns[6].Width = 4000;
            _ws.Columns[7].Width = 4000;
            _ws.Columns[8].Width = 4000;
            _ws.Columns[9].Width = 4000;
            _ws.Columns[10].Width = 4000;
            _ws.Columns[11].Width = 4000;
            _ws.Columns[12].Width = 4500;


            _ws.Cells["G1"].Value = Lang.RollSourceType_CREDIT;
            _ws.Cells["K1"].Value = pUpdBy + Environment.NewLine + pPrintDate;
            FormatFreeStyle(_ws, "A", CurrRow, _TitleBackColor, _TitleBackColor, Color.White, 640, HorizontalAlignmentStyle.Center,
             true, "J", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, Color.White, 640, HorizontalAlignmentStyle.Center,
             false, "", true, 6, 7, true);
            FormatFreeStyle(_ws, "K", CurrRow, _TitleBackColor, _TitleBackColor, Color.White, 320, HorizontalAlignmentStyle.Right,
                false, "", true, 10, 12, true, pWrapTextheight: 1);
            _ws.Cells["K1"].Style.Indent += 1;


            _ws.NamedRanges.SetPrintTitles(_ws.Rows[0], 1);

            CurrRow++;

            //信貸概況
            #region
            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtCreditAmtInfo;
            _ws.Cells["C" + (CurrRow + 1)].Value = Lang.txtAcc + Lang.txtWithDownLv + "(" + Lang.txtAcc + ")";
            FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500);
            FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor,
               550, HorizontalAlignmentStyle.Left, false, "", false, 1, 1, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "C", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor,
               400, HorizontalAlignmentStyle.Left, false, "", true, 2, 10, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            _ws.Cells["L" + (CurrRow + 1)].Value = Lang.txtHKD + " | " + Lang.txtUnitM + "  ";
            //FormatFreeStyle(_ws, "I", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor,
            //   400, HorizontalAlignmentStyle.Left);
            FormatFreeStyle(_ws, "L", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 400, HorizontalAlignmentStyle.Right, false, "", true, 11, 12, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);


            CurrRow++;
            _ws.Cells["C" + (CurrRow + 1)].Value = Lang.txtCreditIncublePreset;
            //Lang.MDRtp_txtNotExpired;
            _ws.Cells["F" + (CurrRow + 1)].Value = Lang.MDRtp_txtNotExpired;
            _ws.Cells["I" + (CurrRow + 1)].Value = Lang.MDRpt_txtExpired;
            _ws.Cells["L" + (CurrRow + 1)].Value = Lang.txtCRMMaxOverdueDay;
            FormatFreeStyle(_ws, "A", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridSubHdrTextColor, 500);
            FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridSubHdrTextColor, 500, HorizontalAlignmentStyle.Center,
             false, "", false, 1, 1, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "C", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridSubHdrTextColor, 500, HorizontalAlignmentStyle.Center,
            false, "", true, 2, 4, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);

            FormatFreeStyle(_ws, "F", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridSubHdrTextColor, 500, HorizontalAlignmentStyle.Center,
             false, "", true, 5, 7, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "I", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridSubHdrTextColor, 500, HorizontalAlignmentStyle.Center,
             false, "", true, 8, 10, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "L", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridSubHdrTextColor, 500, HorizontalAlignmentStyle.Center,
             false, "", true, 11, 12, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);


            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.RollSourceType_CAPITAL;
            _ws.Cells["C" + (CurrRow + 1)].Value = ((LstCreditSummary[0].wForeignCapitalAmt ?? 0) / 10000 + (LstCreditSummary[0].wCapitalAmt ?? 0) / 10000).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            _ws.Cells["F" + (CurrRow + 1)].Value = FormatCreditInfoAmt(LstCreditSummary[0].wTTLOutstanding_CAP_N ?? 0, LstCreditSummary[0].wOutstanding_CAP_N ?? 0);
            _ws.Cells["I" + (CurrRow + 1)].Value = FormatCreditInfoAmt(LstCreditSummary[0].wTTLOutstanding_CAP_OD ?? 0, LstCreditSummary[0].wOutstanding_CAP_OD ?? 0);
            _ws.Cells["L" + (CurrRow + 1)].Value = LstCreditSummary[0].wMaxDayPassed_CAP ?? 0;
            FormatFreeStyle(_ws, "A", CurrRow, _GridHeaderColor, _ValueTextColor, _GridSubHdrTextColor, 500);
            FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _ValueTextColor, _GridSubHdrTextColor, 500, HorizontalAlignmentStyle.Left,
             false, "", false, 1, 1, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700, MultipleBorders.Horizontal);
            //FormatFreeStyle(_ws, "D", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Center,
            // false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);
            FormatFreeStyle(_ws, "C", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Center,
               false, "", true, 2, 4, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);

            FormatFreeStyle(_ws, "F", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Center,
             false, "", true, 5, 7, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);
            FormatFreeStyle(_ws, "I", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Center,
             false, "", true, 8, 10, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);
            FormatFreeStyle(_ws, "L", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Center,
             false, "", true, 11, 12, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);
            _ws.Cells["B" + (CurrRow + 1)].Row.Height += 800;


            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.RollSourceType_MTHINT;
            _ws.Cells["C" + (CurrRow + 1)].Value = ((LstCreditSummary[0].wMthInterestAmt ?? 0) / 10000).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            _ws.Cells["F" + (CurrRow + 1)].Value = FormatCreditInfoAmt(LstCreditSummary[0].wTTLOutstanding_MTH_N ?? 0, LstCreditSummary[0].wOutstanding_MTH_N ?? 0);
            _ws.Cells["I" + (CurrRow + 1)].Value = FormatCreditInfoAmt(LstCreditSummary[0].wTTLOutstanding_MTH_OD ?? 0, LstCreditSummary[0].wOutstanding_MTH_OD ?? 0);
            _ws.Cells["L" + (CurrRow + 1)].Value = LstCreditSummary[0].wMaxDayPassed_MTH ?? 0;
            FormatFreeStyle(_ws, "A", CurrRow, _GridHeaderColor, _ValueTextColor, _GridSubHdrTextColor, 500);
            FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _ValueTextColor, _GridSubHdrTextColor, 500, HorizontalAlignmentStyle.Left,
             false, "", false, 1, 1, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700, MultipleBorders.Horizontal);
            //FormatFreeStyle(_ws, "D", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Center,
            // false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);
            FormatFreeStyle(_ws, "C", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Center,
             false, "", true, 2, 4, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);

            FormatFreeStyle(_ws, "F", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Center,
             false, "", true, 5, 7, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);
            FormatFreeStyle(_ws, "I", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Center,
             false, "", true, 8, 10, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);
            FormatFreeStyle(_ws, "L", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Center,
             false, "", true, 11, 12, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);
            _ws.Cells["B" + (CurrRow + 1)].Row.Height += 800;

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.RollSourceType_MASTER;
            _ws.Cells["C" + (CurrRow + 1)].Value = ((LstCreditSummary[0].wMasterCasinoCreditAmt ?? 0) / 10000).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            _ws.Cells["F" + (CurrRow + 1)].Value = FormatCreditInfoAmt(LstCreditSummary[0].wTTLOutstanding_MASTER_N ?? 0, LstCreditSummary[0].wOutstanding_MASTER_N ?? 0);
            _ws.Cells["I" + (CurrRow + 1)].Value = FormatCreditInfoAmt(LstCreditSummary[0].wTTLOutstanding_MASTER_OD ?? 0, LstCreditSummary[0].wOutstanding_MASTER_OD ?? 0);
            _ws.Cells["L" + (CurrRow + 1)].Value = LstCreditSummary[0].wMaxDayPassed_MASTER ?? 0;
            FormatFreeStyle(_ws, "A", CurrRow, _GridHeaderColor, _ValueTextColor, _GridSubHdrTextColor, 500);
            FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _ValueTextColor, _GridSubHdrTextColor, 500, HorizontalAlignmentStyle.Left,
             false, "", false, 1, 1, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700, MultipleBorders.Horizontal);
            //FormatFreeStyle(_ws, "D", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Center,
            // false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);
            FormatFreeStyle(_ws, "C", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Center,
             false, "", true, 2, 4, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);

            FormatFreeStyle(_ws, "F", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Center,
             false, "", true, 5, 7, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);
            FormatFreeStyle(_ws, "I", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Center,
             false, "", true, 8, 10, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);
            FormatFreeStyle(_ws, "L", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Center,
             false, "", true, 11, 12, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);
            _ws.Cells["B" + (CurrRow + 1)].Row.Height += 800;

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtCredit;
            _ws.Cells["C" + (CurrRow + 1)].Value = ((LstCreditSummary[0].wCreditAmt ?? 0) / 10000).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            _ws.Cells["F" + (CurrRow + 1)].Value = FormatCreditInfoAmt(LstCreditSummary[0].wTTLOutstanding_CREDIT_N ?? 0, LstCreditSummary[0].wOutstanding_CREDIT_N ?? 0);
            _ws.Cells["I" + (CurrRow + 1)].Value = FormatCreditInfoAmt(LstCreditSummary[0].wTTLOutstanding_CREDIT_OD ?? 0, LstCreditSummary[0].wOutstanding_CREDIT_OD ?? 0);
            _ws.Cells["L" + (CurrRow + 1)].Value = LstCreditSummary[0].wMaxDayPassed_CREDIT ?? 0;
            FormatFreeStyle(_ws, "A", CurrRow, _GridHeaderColor, _ValueTextColor, _GridSubHdrTextColor, 500);
            FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _ValueTextColor, _GridSubHdrTextColor, 500, HorizontalAlignmentStyle.Left,
             false, "", false, 1, 1, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700, MultipleBorders.Horizontal);
            //FormatFreeStyle(_ws, "D", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Center,
            // false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);
            FormatFreeStyle(_ws, "C", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Center,
                false, "", true, 2, 4, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);

            FormatFreeStyle(_ws, "F", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Center,
             false, "", true, 5, 7, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);
            FormatFreeStyle(_ws, "I", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Center,
             false, "", true, 8, 10, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);
            FormatFreeStyle(_ws, "L", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Center,
             false, "", true, 11, 12, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);
            _ws.Cells["B" + (CurrRow + 1)].Row.Height += 800;

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.global_txtCreditAmtU;
            _ws.Cells["C" + (CurrRow + 1)].Value = ((LstCreditSummary[0].wCreditCapitalAmt ?? 0) / 10000 + (LstCreditSummary[0].wCreditPresetAmt ?? 0) / 10000).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            _ws.Cells["F" + (CurrRow + 1)].Value = FormatCreditInfoAmt(LstCreditSummary[0].wTTLOutstanding_CIO_N ?? 0, LstCreditSummary[0].wOutstanding_CIO_N ?? 0);
            _ws.Cells["I" + (CurrRow + 1)].Value = FormatCreditInfoAmt(LstCreditSummary[0].wTTLOutstanding_CIO_OD ?? 0, LstCreditSummary[0].wOutstanding_CIO_OD ?? 0);
            _ws.Cells["L" + (CurrRow + 1)].Value = LstCreditSummary[0].wMaxDayPassed_CIO ?? 0;
            FormatFreeStyle(_ws, "A", CurrRow, _GridHeaderColor, _ValueTextColor, _GridSubHdrTextColor, 500);
            FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _ValueTextColor, _GridSubHdrTextColor, 500, HorizontalAlignmentStyle.Left,
             false, "", false, 1, 1, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700, MultipleBorders.Horizontal);
            //FormatFreeStyle(_ws, "D", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Center,
            // false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);
            FormatFreeStyle(_ws, "C", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Center,
          false, "", true, 2, 4, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);

            FormatFreeStyle(_ws, "F", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Center,
             false, "", true, 5, 7, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);
            FormatFreeStyle(_ws, "I", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Center,
             false, "", true, 8, 10, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);
            FormatFreeStyle(_ws, "L", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Center,
             false, "", true, 11, 12, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);
            _ws.Cells["B" + (CurrRow + 1)].Row.Height += 800;

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.typeCashType_CH;
            _ws.Cells["C" + (CurrRow + 1)].Value = ((LstCreditSummary[0].wCashLoanAmt ?? 0) / 10000).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            _ws.Cells["F" + (CurrRow + 1)].Value = FormatCreditInfoAmt(LstCreditSummary[0].wTTLOutstanding_CH_N ?? 0, LstCreditSummary[0].wOutstanding_CH_N ?? 0);
            _ws.Cells["I" + (CurrRow + 1)].Value = FormatCreditInfoAmt(LstCreditSummary[0].wTTLOutstanding_CH_OD ?? 0, LstCreditSummary[0].wOutstanding_CH_OD ?? 0);
            _ws.Cells["L" + (CurrRow + 1)].Value = LstCreditSummary[0].wMaxDayPassed_CH ?? 0;
            FormatFreeStyle(_ws, "A", CurrRow, _GridHeaderColor, _ValueTextColor, _GridSubHdrTextColor, 500);
            FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _ValueTextColor, _GridSubHdrTextColor, 500, HorizontalAlignmentStyle.Left,
             false, "", false, 1, 1, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700, MultipleBorders.Horizontal);
            //FormatFreeStyle(_ws, "D", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Center,
            // false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);
            FormatFreeStyle(_ws, "C", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Center,
           false, "", true, 2, 4, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);

            FormatFreeStyle(_ws, "F", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Center,
             false, "", true, 5, 7, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);
            FormatFreeStyle(_ws, "I", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Center,
             false, "", true, 8, 10, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);
            FormatFreeStyle(_ws, "L", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Center,
             false, "", true, 11, 12, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);
            _ws.Cells["B" + (CurrRow + 1)].Row.Height += 800;

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.global_txtForeign;
            _ws.Cells["C" + (CurrRow + 1)].Value = ((LstCreditSummary[0].wCreditAmtForeign ?? 0) / 10000).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            _ws.Cells["F" + (CurrRow + 1)].Value = FormatCreditInfoAmt(LstCreditSummary[0].wTTLOutstanding_F_N ?? 0, LstCreditSummary[0].wOutstanding_F_N ?? 0);
            _ws.Cells["I" + (CurrRow + 1)].Value = FormatCreditInfoAmt(LstCreditSummary[0].wTTLOutstanding_F_OD ?? 0, LstCreditSummary[0].wOutstanding_F_OD ?? 0);
            _ws.Cells["L" + (CurrRow + 1)].Value = LstCreditSummary[0].wMaxDayPassed_F ?? 0;
            FormatFreeStyle(_ws, "A", CurrRow, _GridHeaderColor, _ValueTextColor, _GridSubHdrTextColor, 500);
            FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _ValueTextColor, _GridSubHdrTextColor, 500, HorizontalAlignmentStyle.Left,
             false, "", false, 1, 1, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700, MultipleBorders.Horizontal);
            //FormatFreeStyle(_ws, "D", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Center,
            // false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);
            FormatFreeStyle(_ws, "C", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Center,
       false, "", true, 2, 4, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);

            FormatFreeStyle(_ws, "F", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Center,
             false, "", true, 5, 7, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);
            FormatFreeStyle(_ws, "I", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Center,
             false, "", true, 8, 10, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);
            FormatFreeStyle(_ws, "L", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Center,
             false, "", true, 11, 12, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);
            _ws.Cells["B" + (CurrRow + 1)].Row.Height += 800;


            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.global_txtOperate;
            _ws.Cells["C" + (CurrRow + 1)].Value = ((LstCreditSummary[0].wCreditAmtYellow ?? 0) / 10000).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            _ws.Cells["F" + (CurrRow + 1)].Value = FormatCreditInfoAmt(LstCreditSummary[0].wTTLOutstanding_Y_N ?? 0, LstCreditSummary[0].wOutstanding_Y_N ?? 0);
            _ws.Cells["I" + (CurrRow + 1)].Value = FormatCreditInfoAmt(LstCreditSummary[0].wTTLOutstanding_Y_OD ?? 0, LstCreditSummary[0].wOutstanding_Y_OD ?? 0);
            _ws.Cells["L" + (CurrRow + 1)].Value = LstCreditSummary[0].wMaxDayPassed_Y ?? 0;
            FormatFreeStyle(_ws, "A", CurrRow, _GridHeaderColor, _ValueTextColor, _GridSubHdrTextColor, 500);
            FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _ValueTextColor, _GridSubHdrTextColor, 500, HorizontalAlignmentStyle.Left,
             false, "", false, 1, 1, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700, MultipleBorders.Horizontal);
            //FormatFreeStyle(_ws, "D", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Center,
            // false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);
            FormatFreeStyle(_ws, "C", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Center,
           false, "", true, 2, 4, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);

            FormatFreeStyle(_ws, "F", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Center,
             false, "", true, 5, 7, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);
            FormatFreeStyle(_ws, "I", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Center,
             false, "", true, 8, 10, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);
            FormatFreeStyle(_ws, "L", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Center,
             false, "", true, 11, 12, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);
            _ws.Cells["B" + (CurrRow + 1)].Row.Height += 800;

            CurrRow++;
            decimal total = ((LstCreditSummary[0].wForeignCapitalAmt ?? 0) / 10000
                            + (LstCreditSummary[0].wCapitalAmt ?? 0) / 10000
                            + (LstCreditSummary[0].wMthInterestAmt ?? 0) / 10000
                            + (LstCreditSummary[0].wMasterCasinoCreditAmt ?? 0) / 10000
                            + (LstCreditSummary[0].wCreditAmt ?? 0) / 10000
                            + (LstCreditSummary[0].wCreditCapitalAmt ?? 0) / 10000
                            + (LstCreditSummary[0].wCreditPresetAmt ?? 0) / 10000
                            + (LstCreditSummary[0].wCashLoanAmt ?? 0) / 10000
                            + (LstCreditSummary[0].wCreditAmtForeign ?? 0) / 10000
                            + (LstCreditSummary[0].wCreditAmtYellow ?? 0) / 10000);

            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.global_txtTotalAmount;
            _ws.Cells["C" + (CurrRow + 1)].Value = total.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            _ws.Cells["F" + (CurrRow + 1)].Value = FormatCreditInfoAmt(LstCreditSummary[0].wSumTTLOutstanding_N ?? 0, LstCreditSummary[0].wSumOutstanding_N ?? 0);
            _ws.Cells["I" + (CurrRow + 1)].Value = FormatCreditInfoAmt(LstCreditSummary[0].wSumTTLOutstanding_OD ?? 0, LstCreditSummary[0].wSumOutstanding_OD ?? 0);
            _ws.Cells["L" + (CurrRow + 1)].Value = LstCreditSummary[0].wMaxDayPassed ?? 0;
            FormatFreeStyle(_ws, "A", CurrRow, _GridHeaderColor, _ValueTextColor, _GridSubHdrTextColor, 500);
            FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _ValueTextColor, _GridSubHdrTextColor, 500, HorizontalAlignmentStyle.Left,
             false, "", false, 1, 1, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700, MultipleBorders.Horizontal);
            //FormatFreeStyle(_ws, "D", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Center,
            // false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);
            /*          FormatFreeStyle(_ws, "C", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Center,
                       false, "", true, 2, 5, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                      FormatFreeStyle(_ws, "G", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Center,
                       false, "", true, 6, 9, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                      FormatFreeStyle(_ws, "K", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Center,
                       false, "", true, 10, 12, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);
                       */
            FormatFreeStyle(_ws, "C", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Center,
           false, "", true, 2, 4, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);

            FormatFreeStyle(_ws, "F", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Center,
             false, "", true, 5, 7, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);
            FormatFreeStyle(_ws, "I", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Center,
             false, "", true, 8, 10, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);
            FormatFreeStyle(_ws, "L", CurrRow, Color.White, _ValueTextColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Center,
             false, "", true, 11, 12, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Horizontal);

            _ws.Cells["B" + (CurrRow + 1)].Row.Height += 800;
            #endregion

            //首次批額記錄/文件
            #region
            CurrRow += 3;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtfirstCreditRecordDoc;
            FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500);
            FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor,
              550, HorizontalAlignmentStyle.Left, false, "", true, 1, 12, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);


            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtType;
            _ws.Cells["E" + (CurrRow + 1)].Value = Lang.txtCRMQuantity;
            _ws.Cells["G" + (CurrRow + 1)].Value = Lang.txtRemark;
            FormatFreeStyle(_ws, "A", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridSubHdrTextColor, 500);
            FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridSubHdrTextColor, 500, HorizontalAlignmentStyle.Left,
             false, "", true, 1, 3, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "E", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridSubHdrTextColor, 500, HorizontalAlignmentStyle.Left,
             false, "", true, 4, 5, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "G", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridSubHdrTextColor, 500, HorizontalAlignmentStyle.Left,
             false, "", true, 6, 12, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);

            if (LstCreditDoc.Count > 0) {
                foreach (var doc in LstCreditDoc) {
                    CurrRow++;
                    _ws.Cells["B" + (CurrRow + 1)].Value = Share.Global.OptionLst.DocumentTypeLst.Options.Where(m => m.Key == doc.wType).Select(s => s.Title).FirstOrDefault() ?? "";
                    _ws.Cells["E" + (CurrRow + 1)].Value = doc.wCnt;
                    _ws.Cells["G" + (CurrRow + 1)].Value = doc.wDesc;
                    FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 1, 3, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400);
                    FormatFreeStyle(_ws, "E", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 4, 5, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400);
                    FormatFreeStyle(_ws, "G", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 6, 12, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400);

                }
            } else {
                CurrRow++;
                FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 1, 12, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 500, MultipleBorders.Horizontal);
                _ws.Rows[CurrRow].Cells["B"].Value = Lang.txtNoRelativeData;
                _ws.Cells["B" + (CurrRow + 1)].Row.Height += 1000;

            }

            //_ws.Cells["B" + (CurrRow + 1)].Value = (LstMDInfo[0].wBackDate ?? DateTime.Today).ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY);
            //FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Left);
            //_ws.Cells["C" + (CurrRow + 1)].Value = LstMDInfo[0].wSolution;
            //FormatFreeStyle(_ws, "C", CurrRow, Color.White, Color.White, _ValueTextColor,
            //     500, HorizontalAlignmentStyle.Left, false, "", true, 2, 7, true);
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
            _ws.Cells["L" + (CurrRow + 1)].Value = _year + " " + Lang.year + " " + _months + " " + Lang.month + "   ";
            FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500);
            FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor,
               550, HorizontalAlignmentStyle.Left, false, "", true, 1, 10, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "L", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor,
              500, HorizontalAlignmentStyle.Right, false, "", true, 11, 12, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtAddAmt + "  " + (LstMDCreditHistory.Select(s => s.wCreditIncreaseCnt).FirstOrDefault() ?? 0) + "(" + Lang.txtTimes + ")";
            _ws.Cells["E" + (CurrRow + 1)].Value = Lang.txtDecreaseAmt + "  " + (LstMDCreditHistory.Select(s => s.wCreditDecreaseCnt).FirstOrDefault() ?? 0) + "(" + Lang.txtTimes + ")";
            _ws.Cells["H" + (CurrRow + 1)].Value = Lang.txtTempIOU + "  " + (LstMDCreditHistory.Select(s => s.wCreditPresetCnt).FirstOrDefault() ?? 0) + "(" + Lang.txtTimes + ")";
            _ws.Cells["K" + (CurrRow + 1)].Value = Lang.CreditTypeStopM + "  " + (LstMDCreditHistory.Select(s => s.wStopMCnt).FirstOrDefault() ?? 0) + "(" + Lang.txtTimes + ")";
            FormatFreeStyle(_ws, "A", CurrRow, Color.White, Color.White, _ValueTextColor, 550, HorizontalAlignmentStyle.Center, false, "", false, 1, 7, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, _ValueTextColor, 550, HorizontalAlignmentStyle.Center, false, "", true, 1, 3, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "E", CurrRow, Color.White, Color.White, _ValueTextColor, 550, HorizontalAlignmentStyle.Center, false, "", true, 4, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "H", CurrRow, Color.White, Color.White, _ValueTextColor, 550, HorizontalAlignmentStyle.Center, false, "", true, 7, 9, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "K", CurrRow, Color.White, Color.White, _ValueTextColor, 550, HorizontalAlignmentStyle.Center, false, "", true, 10, 12, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);

            _ws.Cells["B" + (CurrRow + 1)].GetCharacters(0, 2).Font.Color = _TitleTextColor;
            _ws.Cells["E" + (CurrRow + 1)].GetCharacters(0, 2).Font.Color = _TitleTextColor;
            _ws.Cells["H" + (CurrRow + 1)].GetCharacters(0, 2).Font.Color = _TitleTextColor;
            _ws.Cells["K" + (CurrRow + 1)].GetCharacters(0, 2).Font.Color = _TitleTextColor;
            //_ws.Cells["B" + (CurrRow + 1)].GetCharacters(0, 2).Font.Weight = 700;
            //_ws.Cells["E" + (CurrRow + 1)].GetCharacters(0, 2).Font.Weight = 700;
            //_ws.Cells["H" + (CurrRow + 1)].GetCharacters(0, 2).Font.Weight = 700;
            //_ws.Cells["K" + (CurrRow + 1)].GetCharacters(0, 2).Font.Weight = 700;

            _ws.Cells["B" + (CurrRow + 1)].Row.Height += 1000;
            #endregion


        }

        //長期批額＋3個月臨時批額記錄 + 佣金條件／免息天期 + 消費條件
        private void GenSectionCreditHistory(string pPrintDate, ExcelWorksheet _ws, List<GetRptMDV4CreditHistoryResult> LstMDCreditHistory) {
            int CurrRow = 0;
            Color _TitleBackColor = Color.FromArgb(0, 141, 117);
            Color _SubTitleColor = Color.FromArgb(155, 211, 202);
            Color _GridHeaderColor = Color.FromArgb(219, 243, 239);
            Color _GridHdrTextColor = Color.FromArgb(73, 68, 61);
            Color _GridSubHdrTextColor = Color.FromArgb(43, 43, 43);
            Color _TitleTextColor = Color.FromArgb(35, 157, 136);
            Color _ValueTextColor = Color.FromArgb(142, 142, 142);

            _ws.Columns[0].Width = 500;
            _ws.Columns[1].Width = 7500;
            _ws.Columns[2].Width = 7500;
            _ws.Columns[3].Width = 5000;
            _ws.Columns[4].Width = 4000;
            _ws.Columns[5].Width = 4000;
            _ws.Columns[6].Width = 5500;
            _ws.Columns[7].Width = 5500;
            _ws.Columns[8].Width = 8500;


            _ws.Cells["E1"].Value = Lang.RollSourceType_CREDIT;
            _ws.Cells["I1"].Value = pUpdBy + Environment.NewLine + pPrintDate;
            FormatFreeStyle(_ws, "A", CurrRow, _TitleBackColor, _TitleBackColor, Color.White, 640, HorizontalAlignmentStyle.Center,
             true, "H", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, Color.White, 640, HorizontalAlignmentStyle.Center,
             false, "", true, 4, 5, true);
            FormatFreeStyle(_ws, "I", CurrRow, _TitleBackColor, _TitleBackColor, Color.White, 320, HorizontalAlignmentStyle.Right, IsWrapText: true, pWrapTextheight: 1);
            _ws.Cells["I1"].Style.Indent += 1;


            _ws.NamedRanges.SetPrintTitles(_ws.Rows[0], 1);

            //批額歷史
            #region
            CurrRow += 2;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtLongtermAndPresetCreditRecord;
            _ws.Cells["G" + (CurrRow + 1)].Value = Lang.wAgentCreateDate + " : " + (LstMDCreditHistory.Select(s => s.wAgentCreateDate.ToString(ConstantString.STR_DATE)).FirstOrDefault() ?? "") + "  ";
            FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 500);
            FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 1, 5, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "G", CurrRow, _SubTitleColor, _SubTitleColor, _GridHdrTextColor, 400, HorizontalAlignmentStyle.Right, false, "", true, 6, 8, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtStartdate;
            _ws.Cells["C" + (CurrRow + 1)].Value = Lang.txtEnddate;
            _ws.Cells["D" + (CurrRow + 1)].Value = Lang.wCurrCode;
            _ws.Cells["E" + (CurrRow + 1)].Value = Lang.wTelbCreditType + "/" + Lang.wAmount;
            FormatFreeStyle(_ws, "A", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridSubHdrTextColor, 500);
            FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridSubHdrTextColor, 500, HorizontalAlignmentStyle.Center, true, "D", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "E", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridSubHdrTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 4, 8, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);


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


                _ws.Cells["B" + (CurrRow + 1)].Value = item.wCreditStartDate.GetValueOrDefault().ToString(ConstantString.STR_DATE);
                _ws.Cells["C" + (CurrRow + 1)].Value = item.wCreditEndDate == null ? " - " : item.wCreditEndDate.Value.ToString(ConstantString.STR_DATE);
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

                // Color the 股本, 月息, 臨時額, 首次
                var shareIdx = _remark.IndexOf(Lang.global_txtIOUTran_SO);
                var mthIdx = _remark.IndexOf(Lang.wMthInterest);
                var firstIdx = _remark.IndexOf(Lang.txtFirst);
                var presetIdx = _remark.IndexOf("(" + Lang.txtTemp + ")");

                if (shareIdx >= 0) _ws.Cells["E" + (CurrRow + 1)].GetCharacters(shareIdx, Lang.global_txtIOUTran_SO.Length).Font.Color = Color.FromArgb(208, 2, 27);
                if (mthIdx >= 0) _ws.Cells["E" + (CurrRow + 1)].GetCharacters(mthIdx, Lang.wMthInterest.Length).Font.Color = Color.FromArgb(89, 167, -0);
                if (firstIdx >= 0) _ws.Cells["E" + (CurrRow + 1)].GetCharacters(firstIdx, Lang.txtFirst.Length).Font.Color = Color.FromArgb(52, 123, 204);
                if (presetIdx >= 0) _ws.Cells["E" + (CurrRow + 1)].GetCharacters(presetIdx, ("(" + Lang.txtTemp + ")").Length).Font.Color = Color.FromArgb(208, 2, 27);

                // Special Handling for 海外股本, coz the "股本" will be colored 
                var foreignShareIdx = _remark.IndexOf(Lang.txtCapitalTranC);
                if (foreignShareIdx >= 0) _ws.Cells["E" + (CurrRow + 1)].GetCharacters(foreignShareIdx, Lang.txtCapitalTranC.Length).Font.Color = _ValueTextColor;
            }
            #endregion


        }

        // 意見 & 需求
        private void GenAdvice(string pPrintDate, ExcelWorksheet _ws, List<GetRptMDV4UnFinishedAdviceLstResult> pGetRptMDV4UnFinishedAdviceLst) {
            //-------設置列寬，總寬度 = 52500------------
            _ws.Columns[0].Width = 550;
            _ws.Columns[1].Width = 950;
            _ws.Columns[2].Width = 950;
            _ws.Columns[31].Width = 950;
            _ws.Columns[32].Width = 950;
            _ws.Columns[33].Width = 550;
            for (int i = 3; i <= 30; i++)
                _ws.Columns[i].Width = 1700;
            //------END 設置列寬，總寬度 = 52500----------

            var _row = 0;
            var _background = Color.FromArgb(255, 255, 255);

            var _mainTitleBackground = Color.FromArgb(218, 150, 38); // 大標題背景色 
            var _subTitleBackground = Color.FromArgb(252, 232, 197); // 小標題背景色
            var _headerTitleBackground = Color.FromArgb(255, 244, 226);// 表頭背景色
            var _mainTitleForeground = Color.FromArgb(255, 255, 255); // 大標題字體顏色 
            var _subTitleForeground = Color.FromArgb(73, 68, 61); // 小標題字體顏色
            var _hearTitleForeground = Color.FromArgb(73, 68, 61); // 表頭字體顏色
            var _bodyTitleForground = Color.FromArgb(218, 150, 38); // 內容標題顏色
            var _bodyContentForground = Color.FromArgb(114, 114, 114);//內容顏色
            var _gapLineColor = Color.FromArgb(252, 232, 197); // 分隔線顏色
            Color _ValueTextColor_Part2 = Color.FromArgb(136, 136, 136); //字段值顏色

            var _mainTitleHeight = 100;
            var _subTitleHeight = 90;
            var _contentHeiht = 64;

            var _mainTitleFontSize = 640;
            var _subTitleFontSize = 600;
            var _contentFontSize = 500;

            var _commentLst = pGetRptMDV4UnFinishedAdviceLst?.Where(item => item.wTypeCName == "意見");
            var _requestLst = pGetRptMDV4UnFinishedAdviceLst?.Where(item => item.wTypeCName == "需求");

            // 打印分隔線
            var _printGapLine = new Action<ExcelWorksheet, int, int, int, int, Color>((ws, fromRow, toRow, fromColumn, toColumn, color) => {
                for (int row = fromRow; row <= toRow; row++) {
                    for (int column = fromColumn; column <= toColumn; column++) {
                        ws.Rows[row].Cells[column].Style.Borders.SetBorders(MultipleBorders.Bottom, color, GemBox.Spreadsheet.LineStyle.Thin);
                    }
                }
            });

            // 打印需求意見
            var _printAdviceResult = new Func<ExcelWorksheet, int, IEnumerable<GetRptMDV4UnFinishedAdviceLstResult>, int>((ws, row, lst) => {
                var subRow = row;

                if (lst != null) {
                    foreach (var item in lst.OrderBy(item => item.wCrtDt)) {
                        FormatFreeStyle(ws, "A", subRow, _headerTitleBackground, _headerTitleBackground, Color.White, _contentFontSize, HorizontalAlignmentStyle.Center, true, "AH", pMultipleBorders: MultipleBorders.None, pBorderStyle: GemBox.Spreadsheet.LineStyle.None);
                        ws.Rows[subRow].SetHeight(8, LengthUnit.Pixel);
                        subRow++;

                        FormatFreeStyle(ws, "A", subRow, _headerTitleBackground, _headerTitleBackground, Color.White, _contentFontSize, HorizontalAlignmentStyle.Center, true, "AH", pMultipleBorders: MultipleBorders.None, pBorderStyle: GemBox.Spreadsheet.LineStyle.None);
                        FormatFreeStyle(ws, "AC", subRow, _bodyTitleForground, _bodyTitleForground, Color.White, _contentFontSize, HorizontalAlignmentStyle.Center, false, "", true, 28, 31, IsWrapText: false, pMultipleBorders: MultipleBorders.None, pBorderStyle: GemBox.Spreadsheet.LineStyle.None);
                        FormatFreeStyle(ws, "B", subRow, _headerTitleBackground, _headerTitleBackground, _hearTitleForeground, _contentFontSize, HorizontalAlignmentStyle.Left, false, "", true, 1, 27, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 640, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
                        ws.Rows[subRow].Cells["B"].Value = $"{item.wRefNo}  {item.wCrtDt.ToString("yyyy-MM-dd HH:mm:ss")}";
                        ws.Rows[subRow].Cells["AC"].Value = $"{item.wAdviceStatusCName}";
                        ws.Rows[subRow].SetHeight(_contentHeiht, LengthUnit.Pixel);

                        subRow++;
                        FormatFreeStyle(ws, "A", subRow, _headerTitleBackground, _headerTitleBackground, Color.White, _contentFontSize, HorizontalAlignmentStyle.Center, true, "AH", pMultipleBorders: MultipleBorders.None, pBorderStyle: GemBox.Spreadsheet.LineStyle.None);
                        ws.Rows[subRow].SetHeight(8, LengthUnit.Pixel);

                        subRow++;
                        FormatFreeStyle(ws, "A", subRow, Color.White, Color.White, _bodyContentForground, _contentFontSize, HorizontalAlignmentStyle.Center, true, "AH", pMultipleBorders: MultipleBorders.None, pBorderStyle: GemBox.Spreadsheet.LineStyle.None);
                        FormatFreeStyle(ws, "B", subRow, Color.White, Color.White, _bodyTitleForground, _contentFontSize, HorizontalAlignmentStyle.Left, false, "", true, 1, 5, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 640, MultipleBorders.Bottom, GemBox.Spreadsheet.LineStyle.None);
                        FormatFreeStyle(ws, "H", subRow, Color.White, Color.White, _bodyContentForground, _contentFontSize, HorizontalAlignmentStyle.Left, false, "", true, 6, 16, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Bottom, GemBox.Spreadsheet.LineStyle.None);
                        FormatFreeStyle(ws, "R", subRow, Color.White, Color.White, _bodyTitleForground, _contentFontSize, HorizontalAlignmentStyle.Left, false, "", true, 17, 20, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 640, MultipleBorders.Bottom, GemBox.Spreadsheet.LineStyle.None);
                        FormatFreeStyle(ws, "V", subRow, Color.White, Color.White, _bodyContentForground, _contentFontSize, HorizontalAlignmentStyle.Left, false, "", true, 21, 30, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Bottom, GemBox.Spreadsheet.LineStyle.None);
                        ws.Rows[subRow].Cells["B"].Value = Lang.wCollectDeptCd;
                        ws.Rows[subRow].Cells["H"].Value = item.wReceivedDeptCdCName;
                        ws.Rows[subRow].Cells["R"].Value = Lang.wCollectBy;
                        ws.Rows[subRow].Cells["V"].Value = item.wReceivedByCName;
                        ws.Rows[subRow].SetHeight(_contentHeiht, LengthUnit.Pixel);

                        subRow++;
                        FormatFreeStyle(ws, "A", subRow, Color.White, Color.White, _bodyContentForground, _contentFontSize, HorizontalAlignmentStyle.Center, true, "AH", pMultipleBorders: MultipleBorders.None, pBorderStyle: GemBox.Spreadsheet.LineStyle.None);
                        FormatFreeStyle(ws, "B", subRow, Color.White, Color.White, _bodyTitleForground, _contentFontSize, HorizontalAlignmentStyle.Left, false, "", true, 1, 5, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 640, MultipleBorders.Bottom, GemBox.Spreadsheet.LineStyle.None);
                        FormatFreeStyle(ws, "H", subRow, Color.White, Color.White, _bodyContentForground, _contentFontSize, HorizontalAlignmentStyle.Left, false, "", true, 6, 16, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Bottom, GemBox.Spreadsheet.LineStyle.None);
                        FormatFreeStyle(ws, "R", subRow, Color.White, Color.White, _bodyTitleForground, _contentFontSize, HorizontalAlignmentStyle.Left, false, "", true, 17, 20, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 640, MultipleBorders.Bottom, GemBox.Spreadsheet.LineStyle.None);
                        FormatFreeStyle(ws, "V", subRow, Color.White, Color.White, _bodyContentForground, _contentFontSize, HorizontalAlignmentStyle.Left, false, "", true, 21, 30, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Bottom, GemBox.Spreadsheet.LineStyle.None);
                        ws.Rows[subRow].Cells["B"].Value = Lang.wParentType;
                        ws.Rows[subRow].Cells["H"].Value = item.wTypeCName;
                        ws.Rows[subRow].Cells["R"].Value = Lang.wChildType;
                        ws.Rows[subRow].Cells["V"].Value = item.wSubTypeCName;
                        ws.Rows[subRow].SetHeight(_contentHeiht, LengthUnit.Pixel);

                        subRow++;
                        FormatFreeStyle(ws, "A", subRow, Color.White, Color.White, _bodyContentForground, _contentFontSize, HorizontalAlignmentStyle.Center, true, "AH", pMultipleBorders: MultipleBorders.None, pBorderStyle: GemBox.Spreadsheet.LineStyle.None);
                        FormatFreeStyle(ws, "B", subRow, Color.White, Color.White, _bodyTitleForground, _contentFontSize, HorizontalAlignmentStyle.Left, false, "", true, 1, 5, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 640, MultipleBorders.Bottom, GemBox.Spreadsheet.LineStyle.None);
                        FormatFreeStyle(ws, "H", subRow, Color.White, Color.White, _bodyContentForground, _contentFontSize, HorizontalAlignmentStyle.Left, false, "", true, 6, 31, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Bottom, GemBox.Spreadsheet.LineStyle.None);
                        ws.Rows[subRow].Cells["B"].Value = Lang.wSubject;
                        ws.Rows[subRow].Cells["H"].Value = item.wAim?.Trim();
                        ws.Rows[subRow].AutoFit();

                        // 行高
                        var height = ws.Rows[subRow].Height / (628 * 1.4);
                        height = height < 1 ? 1 : height;
                        ws.Rows[subRow].SetHeight(_contentHeiht * height, LengthUnit.Pixel);

                        subRow++;
                        FormatFreeStyle(ws, "A", subRow, Color.White, Color.White, _bodyContentForground, _contentFontSize, HorizontalAlignmentStyle.Center, true, "AH", pMultipleBorders: MultipleBorders.None, pBorderStyle: GemBox.Spreadsheet.LineStyle.None);
                        FormatFreeStyle(ws, "B", subRow, Color.White, Color.White, _bodyTitleForground, _contentFontSize, HorizontalAlignmentStyle.Left, false, "", true, 1, 5, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 640, MultipleBorders.Bottom, GemBox.Spreadsheet.LineStyle.None);
                        FormatFreeStyle(ws, "H", subRow, Color.White, Color.White, _bodyContentForground, _contentFontSize, HorizontalAlignmentStyle.Left, false, "", true, 6, 31, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Bottom, GemBox.Spreadsheet.LineStyle.None);
                        ws.Rows[subRow].Cells["B"].Value = Lang.txtContent;
                        ws.Rows[subRow].Cells["H"].Value = item.wContent?.Trim();
                        ws.Rows[subRow].Style.WrapText = true;
                        ws.Rows[subRow].AutoFit();

                        // 行高
                        height = ws.Rows[subRow].Height / (628 * 1.4);
                        height = height < 1 ? 1 : height;
                        ws.Rows[subRow].SetHeight(_contentHeiht * height, LengthUnit.Pixel);

                        // 分隔線
                        _printGapLine(ws, subRow - 2, subRow - 2, 2, 32, _gapLineColor);
                        _printGapLine(ws, subRow - 1, subRow - 1, 2, 32, _gapLineColor);

                        subRow++;
                    }

                    if (row != subRow)
                        subRow--;
                }

                if (!(lst?.Count() > 0)) {
                    FormatFreeStyle(ws, "B", subRow, Color.White, Color.White, _ValueTextColor_Part2, _contentFontSize, HorizontalAlignmentStyle.Left, false, "", true, 1, 31, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 500, MultipleBorders.Horizontal);
                    ws.Rows[subRow].Cells["B"].Value = Lang.txtNoRelativeData;
                    ws.Rows[subRow].SetHeight(_contentHeiht, LengthUnit.Pixel);
                }

                return subRow;
            });

            _ws.ViewOptions.ShowGridLines = false;

            #region 大標題
            FormatFreeStyle(_ws, "A", _row, _mainTitleBackground, _mainTitleBackground, _mainTitleForeground, _mainTitleFontSize, HorizontalAlignmentStyle.Center, true, "AH", pMultipleBorders: MultipleBorders.None, pBorderStyle: GemBox.Spreadsheet.LineStyle.None);
            FormatFreeStyle(_ws, "B", _row, _mainTitleBackground, _mainTitleBackground, _mainTitleForeground, _mainTitleFontSize, HorizontalAlignmentStyle.Center, false, "", true, 1, 7, pMultipleBorders: MultipleBorders.None, pBorderStyle: GemBox.Spreadsheet.LineStyle.None);
            FormatFreeStyle(_ws, "AA", _row, _mainTitleBackground, _mainTitleBackground, _mainTitleForeground, 320, HorizontalAlignmentStyle.Right, false, "", true, 26, 32, IsWrapText: true, pMultipleBorders: MultipleBorders.None, pBorderStyle: GemBox.Spreadsheet.LineStyle.None);
            FormatFreeStyle(_ws, "I", _row, _mainTitleBackground, _mainTitleBackground, _mainTitleForeground, _mainTitleFontSize, HorizontalAlignmentStyle.Center, false, "", true, 8, 25, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
            _ws.Rows[_row].Cells["I"].Value = $"{Lang.txtComplain} • {Lang.txtRequest} • {Lang.txtComment}";
            _ws.Rows[_row].Cells["AA"].Value = pUpdBy + Environment.NewLine + pPrintDate;
            //_ws.Rows[_row].SetHeight(_mainTitleHeight, LengthUnit.Pixel);
            _ws.Rows[_row].Cells["AB"].Style.Indent += 1;

            _ws.NamedRanges.SetPrintTitles(_ws.Rows[0], 1);
            #endregion

            // 空行
            _row++;

            #region 意見
            _row++;
            FormatFreeStyle(_ws, "A", _row, _subTitleBackground, _subTitleBackground, _subTitleForeground, _subTitleFontSize, HorizontalAlignmentStyle.Center, true, "AH", pMultipleBorders: MultipleBorders.None, pBorderStyle: GemBox.Spreadsheet.LineStyle.None);
            FormatFreeStyle(_ws, "AC", _row, _subTitleBackground, _subTitleBackground, _subTitleForeground, _subTitleFontSize, HorizontalAlignmentStyle.Center, false, "", true, 28, 32, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 640, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
            FormatFreeStyle(_ws, "B", _row, _subTitleBackground, _subTitleBackground, _subTitleForeground, _subTitleFontSize, HorizontalAlignmentStyle.Left, false, "", true, 1, 27, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 640, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
            _ws.Rows[_row].Cells["B"].Value = Lang.txtComment;
            _ws.Rows[_row].Cells["AC"].Value = $"{Lang.txtTotalNum} {_commentLst?.Count() ?? 0}";
            _ws.Rows[_row].SetHeight(_subTitleHeight, LengthUnit.Pixel);

            _row++;
            _row = _printAdviceResult(_ws, _row, _commentLst);
            #endregion

            // 空行
            _row++;

            #region 需求
            _row++;
            FormatFreeStyle(_ws, "A", _row, _subTitleBackground, _subTitleBackground, _subTitleForeground, _subTitleFontSize, HorizontalAlignmentStyle.Center, true, "AH", pMultipleBorders: MultipleBorders.None, pBorderStyle: GemBox.Spreadsheet.LineStyle.None);
            FormatFreeStyle(_ws, "AC", _row, _subTitleBackground, _subTitleBackground, _subTitleForeground, _subTitleFontSize, HorizontalAlignmentStyle.Center, false, "", true, 28, 32, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 640, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
            FormatFreeStyle(_ws, "B", _row, _subTitleBackground, _subTitleBackground, _subTitleForeground, _subTitleFontSize, HorizontalAlignmentStyle.Left, false, "", true, 1, 27, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 640, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
            _ws.Rows[_row].Cells["B"].Value = Lang.txtRequest;
            _ws.Rows[_row].Cells["AC"].Value = $"{Lang.txtTotalNum} {_requestLst?.Count() ?? 0}";
            _ws.Rows[_row].SetHeight(_subTitleHeight, LengthUnit.Pixel);

            _row++;
            _row = _printAdviceResult(_ws, _row, _requestLst);
            #endregion
        }

        //投訴• 需求• 意見
        private void GenComplaint_Request(string pPrintDate, ExcelWorksheet _ws, List<GetRptMDV4UnFinishedComplaintLstResult> LsGetRptMDV4UnFinishedComplaint, List<GetRptMDV4UnFinishedComplaintFollowResult> LsGetRptMDV4UnFinishedComplaintFollow, List<GetRptMDV4UnFinishedAdviceLstResult> pGetRptMDV4UnFinishedAdviceLst) {
            int CurrRow = 1;
            int rowBaseHeight = 780;

            _ws.Columns[0].Width = 500;
            _ws.Columns[1].Width = 50;
            _ws.Columns[2].Width = 950;
            _ws.Columns[3].Width = 950;
            _ws.Columns[4].Width = 1700;
            _ws.Columns[5].Width = 1700;
            _ws.Columns[6].Width = 1700;
            _ws.Columns[7].Width = 1450;
            _ws.Columns[8].Width = 250;
            _ws.Columns[9].Width = 1550;
            _ws.Columns[10].Width = 150;
            _ws.Columns[11].Width = 1700;
            _ws.Columns[12].Width = 1700;
            _ws.Columns[13].Width = 1700;
            _ws.Columns[14].Width = 1700;
            _ws.Columns[15].Width = 250;
            _ws.Columns[16].Width = 1450;
            _ws.Columns[17].Width = 1700;
            _ws.Columns[18].Width = 1700;
            _ws.Columns[19].Width = 1700;
            _ws.Columns[20].Width = 650;
            _ws.Columns[21].Width = 1050;
            _ws.Columns[22].Width = 1700;
            _ws.Columns[23].Width = 1700;
            _ws.Columns[24].Width = 950;
            _ws.Columns[25].Width = 750;
            _ws.Columns[26].Width = 1700;
            _ws.Columns[27].Width = 1700;
            _ws.Columns[28].Width = 1250;
            _ws.Columns[29].Width = 450;
            _ws.Columns[30].Width = 1700;
            _ws.Columns[31].Width = 1700;
            _ws.Columns[32].Width = 1550;
            _ws.Columns[33].Width = 150;
            _ws.Columns[34].Width = 1700;
            _ws.Columns[35].Width = 1700;
            _ws.Columns[36].Width = 1700;
            _ws.Columns[37].Width = 800;
            _ws.Columns[38].Width = 950;
            _ws.Columns[39].Width = 950;
            _ws.Columns[40].Width = 50;
            _ws.Columns[41].Width = 500;



            var _mainTitleBackground = Color.FromArgb(218, 150, 38); // 大標題背景色 
            var _subTitleBackground = Color.FromArgb(252, 232, 197); // 小標題背景色
            var _headerTitleBackground = Color.FromArgb(255, 244, 226);// 表頭背景色
            var _mainTitleForeground = Color.FromArgb(255, 255, 255); // 大標題字體顏色 
            var _subTitleForeground = Color.FromArgb(73, 68, 61); // 小標題字體顏色
            var _hearTitleForeground = Color.FromArgb(73, 68, 61); // 表頭字體顏色
            var _bodyTitleForground = Color.FromArgb(218, 150, 38); // 內容標題顏色
            var _bodyContentForground = Color.FromArgb(114, 114, 114);//內容顏色
            var _gapLineColor = Color.FromArgb(252, 232, 197); // 分隔線顏色
            var _mainTitleHeight = 100;
            var _subTitleHeight = 90;
            var _contentHeiht = 64;
            var _mainTitleFontSize = 640;
            var _subTitleFontSize = 600;
            var _contentFontSize = 500;

            Color _TitleBackColor_Part2 = Color.FromArgb(218, 150, 38); //大標題顏色背景色 
            Color _SubTitleColor_Part2 = Color.FromArgb(252, 232, 197);//次標題背景色

            Color _SubTitleSubHeaderColor_Part2 = Color.FromArgb(255, 244, 226); //列表表頭背景色

            Color _GridHeaderTextColor_Part2 = Color.FromArgb(56, 56, 56); //列表表頭字體顏色
            Color _ValueTextColor_Part2 = Color.FromArgb(136, 136, 136); //字段值顏色
            Color _TitleTextColor = Color.FromArgb(218, 150, 38);//字段顏色
            Color _ValueTextColor = Color.FromArgb(136, 136, 136);


            _ws.Cells["I1"].Value = Lang.txtComplain + " • " + Lang.txtRequest + " • " + Lang.txtComment;
            _ws.Cells["AH1"].Value = pUpdBy + Environment.NewLine + pPrintDate;
            FormatFreeStyle(_ws, "A", 0, _TitleBackColor_Part2, _TitleBackColor_Part2, Color.White, 640, HorizontalAlignmentStyle.Center, false, "", true, 0, 7);
            FormatFreeStyle(_ws, "I", 0, _TitleBackColor_Part2, _TitleBackColor_Part2, Color.White, 640, HorizontalAlignmentStyle.Center, false, "", true, 8, 32, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "AH", 0, _TitleBackColor_Part2, _TitleBackColor_Part2, Color.White, 320, HorizontalAlignmentStyle.Right, false, "", true, 33, 41, true, pWrapTextheight: 1);
            _ws.Cells["AP1"].Style.Indent += 1;

            _ws.NamedRanges.SetPrintTitles(_ws.Rows[0], 1);

            //投訴              
            #region         
            CurrRow++;

            int count = LsGetRptMDV4UnFinishedComplaint.Count();
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtComplain;
            _ws.Cells["AH" + (CurrRow + 1)].Value = Lang.txtTotalNum + " " + count;
            FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor_Part2, _SubTitleColor_Part2, _GridHeaderTextColor_Part2, 500);
            FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor_Part2, _SubTitleColor_Part2, _GridHeaderTextColor_Part2, 600, HorizontalAlignmentStyle.Left, false, "", true, 1, 32, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "AH", CurrRow, _SubTitleColor_Part2, _SubTitleColor_Part2, _GridHeaderTextColor_Part2, 500, HorizontalAlignmentStyle.Right, false, "", true, 33, 40, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "AP", CurrRow, _SubTitleColor_Part2, _SubTitleColor_Part2, _GridHeaderTextColor_Part2, 500);

            if (count == 0) {
                CurrRow++;
                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtNoRelativeData;
                FormatFreeStyle(_ws, "A", CurrRow, Color.White, Color.White, _ValueTextColor_Part2, 500);
                FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, _ValueTextColor_Part2, 500, HorizontalAlignmentStyle.Left, false, "", true, 1, 32, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 500, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "AH", CurrRow, Color.White, Color.White, _ValueTextColor_Part2, 500, HorizontalAlignmentStyle.Center, false, "", true, 33, 40, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 500, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "AP", CurrRow, Color.White, Color.White, _ValueTextColor_Part2, 500, HorizontalAlignmentStyle.Left, false, "", true, 41, 41, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 500, MultipleBorders.Horizontal);

                //_ws.Cells["B" + (CurrRow + 1)].Style.Indent = 7;
            } else {
                int countComplaint = 0;
                foreach (var item in LsGetRptMDV4UnFinishedComplaint) {
                    countComplaint++;
                    if (countComplaint > 1) {
                        CurrRow += 1;
                        _ws.HorizontalPageBreaks.Add(CurrRow);
                    }
                    CurrRow += 1;
                    FormatFreeStyle(_ws, "A", CurrRow, _SubTitleSubHeaderColor_Part2, _SubTitleSubHeaderColor_Part2, _GridHeaderTextColor_Part2, 500, HorizontalAlignmentStyle.Left, true, "AP", pMultipleBorders: MultipleBorders.None, pBorderStyle: GemBox.Spreadsheet.LineStyle.None);
                    _ws.Cells["B" + (CurrRow + 1)].Row.Height = 200;

                    CurrRow++;
                    _ws.Cells["B" + (CurrRow + 1)].Value = item.wRefNo;
                    _ws.Cells["K" + (CurrRow + 1)].Value = item.wTranDt.ToString("yyyy-MM-dd HH:mm:ss");
                    _ws.Cells["AH" + (CurrRow + 1)].Value = item.wComplaintStatusCName;
                    FormatFreeStyle(_ws, "A", CurrRow, _SubTitleSubHeaderColor_Part2, _SubTitleSubHeaderColor_Part2, _GridHeaderTextColor_Part2, 500);
                    FormatFreeStyle(_ws, "B", CurrRow, _SubTitleSubHeaderColor_Part2, _SubTitleSubHeaderColor_Part2, _GridHeaderTextColor_Part2, 500, HorizontalAlignmentStyle.Left, false, "", true, 1, 9, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    FormatFreeStyle(_ws, "K", CurrRow, _SubTitleSubHeaderColor_Part2, _SubTitleSubHeaderColor_Part2, _GridHeaderTextColor_Part2, 500, HorizontalAlignmentStyle.Left, false, "", true, 10, 32, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    FormatFreeStyle(_ws, "AH", CurrRow, _TitleBackColor_Part2, _SubTitleSubHeaderColor_Part2, Color.White, 400, HorizontalAlignmentStyle.Center, false, "", true, 33, 41, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    FormatFreeStyle(_ws, "AP", CurrRow, _SubTitleSubHeaderColor_Part2, _SubTitleSubHeaderColor_Part2, _GridHeaderTextColor_Part2, 500);
                    _ws.Cells["B" + (CurrRow + 1)].Row.Height = 900;

                    CurrRow += 1;
                    FormatFreeStyle(_ws, "B", CurrRow, _SubTitleSubHeaderColor_Part2, _SubTitleSubHeaderColor_Part2, _GridHeaderTextColor_Part2, 500, HorizontalAlignmentStyle.Left, false, "", true, 0, 41, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    _ws.Cells["B" + (CurrRow + 1)].Row.Height = 200;

                    CurrRow++;
                    _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wComplainantName;
                    _ws.Cells["I" + (CurrRow + 1)].Value = item.wComplainantName;
                    FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 1, 7, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    FormatFreeStyle(_ws, "I", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 8, 20);

                    _ws.Cells["V" + (CurrRow + 1)].Value = Lang.wChannel;
                    _ws.Cells["Z" + (CurrRow + 1)].Value = item.wChannelCName;
                    FormatFreeStyle(_ws, "V", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 21, 24, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    FormatFreeStyle(_ws, "Z", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 25, 41);
                    _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height + 550;

                    CurrRow++;
                    _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wType;
                    _ws.Cells["I" + (CurrRow + 1)].Value = item.wTypeCName;
                    FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 1, 7, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    FormatFreeStyle(_ws, "I", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 8, 20);

                    _ws.Cells["V" + (CurrRow + 1)].Value = Lang.wReceivedDeptCd;
                    _ws.Cells["Z" + (CurrRow + 1)].Value = item.wReceivedDeptCdCName;
                    FormatFreeStyle(_ws, "V", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 21, 24, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    FormatFreeStyle(_ws, "Z", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 25, 41);
                    _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height + 550;

                    CurrRow++;
                    _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wReceivedLocation;
                    _ws.Cells["I" + (CurrRow + 1)].Value = item.wReceivedLocation;
                    FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 1, 7, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    FormatFreeStyle(_ws, "I", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 8, 20);

                    _ws.Cells["V" + (CurrRow + 1)].Value = Lang.wReceivedBy;
                    _ws.Cells["Z" + (CurrRow + 1)].Value = item.wReceivedByCName;
                    FormatFreeStyle(_ws, "V", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 21, 24, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    FormatFreeStyle(_ws, "Z", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 25, 41);
                    _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height + 550;

                    CurrRow++;
                    _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wComplainDeptCd;
                    _ws.Cells["I" + (CurrRow + 1)].Value = item.wComplainDeptCdCName;
                    FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 1, 7, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    FormatFreeStyle(_ws, "I", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 8, 20);

                    _ws.Cells["V" + (CurrRow + 1)].Value = Lang.wComplainCompNo;
                    _ws.Cells["Z" + (CurrRow + 1)].Value = item.wComplainCompCName;
                    FormatFreeStyle(_ws, "V", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 21, 24, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    FormatFreeStyle(_ws, "Z", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 25, 41);
                    _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height + 550;

                    CurrRow++;
                    _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wComplainLocation;
                    _ws.Cells["I" + (CurrRow + 1)].Value = item.wComplainLocation;
                    FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 1, 7, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    FormatFreeStyle(_ws, "I", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 8, 20);

                    _ws.Cells["V" + (CurrRow + 1)].Value = Lang.wComplainBy;
                    _ws.Cells["Z" + (CurrRow + 1)].Value = item.wComplainByCName;
                    FormatFreeStyle(_ws, "V", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 21, 24, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    FormatFreeStyle(_ws, "Z", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 25, 41);
                    _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height + 550;

                    CurrRow++;
                    _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wIntro;
                    _ws.Cells["I" + (CurrRow + 1)].Value = item.wIntroduction;
                    FormatFreeStyle(_ws, "B", CurrRow, Color.White, _SubTitleColor_Part2, _TitleTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 1, 7, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight, MultipleBorders.Horizontal);
                    FormatFreeStyle(_ws, "I", CurrRow, Color.White, _SubTitleColor_Part2, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "H", true, 8, 41, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 500, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin, pWrapTextheight: 1);
                    if (item.wIntroduction.Count() > 20)
                        _ws.Cells["I" + (CurrRow + 1)].Row.Height = rowBaseHeight * ((item.wIntroduction.Count() / 20) + 1);
                    else
                        _ws.Cells["I" + (CurrRow + 1)].Row.Height = _ws.Cells["I" + (CurrRow + 1)].Row.Height + 550;

                    CurrRow++;
                    _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wContent;
                    _ws.Cells["I" + (CurrRow + 1)].Value = item.wContent;
                    FormatFreeStyle(_ws, "B", CurrRow, Color.White, _SubTitleColor_Part2, _TitleTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 1, 7, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight, MultipleBorders.Horizontal);
                    FormatFreeStyle(_ws, "I", CurrRow, Color.White, _SubTitleColor_Part2, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "H", true, 8, 41, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 500, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin, pWrapTextheight: 1);
                    if (item.wContent.Count() > 20)
                        _ws.Cells["I" + (CurrRow + 1)].Row.Height = rowBaseHeight * ((item.wContent.Count() / 20) + 1);
                    else
                        _ws.Cells["I" + (CurrRow + 1)].Row.Height = _ws.Cells["I" + (CurrRow + 1)].Row.Height + 550;

                    //投訴跟進              
                    #region         
                    CurrRow++;

                    int fllowCount = LsGetRptMDV4UnFinishedComplaintFollow.Where(obj => obj.wComplaintRid == item.RowID).Count();
                    _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtComplaintFollow;
                    FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor_Part2, _SubTitleColor_Part2, _GridHeaderTextColor_Part2, 500);
                    FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor_Part2, _SubTitleColor_Part2, _GridHeaderTextColor_Part2, 600, HorizontalAlignmentStyle.Left, false, "", true, 1, 32, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight, pWrapTextheight: 4);
                    FormatFreeStyle(_ws, "AH", CurrRow, _SubTitleColor_Part2, _SubTitleColor_Part2, _GridHeaderTextColor_Part2, 500, HorizontalAlignmentStyle.Left, false, "", true, 33, 40, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    FormatFreeStyle(_ws, "AP", CurrRow, _SubTitleColor_Part2, _SubTitleColor_Part2, _GridHeaderTextColor_Part2, 500);

                    if (fllowCount == 0) {
                        CurrRow++;
                        _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtNoRelativeData;
                        FormatFreeStyle(_ws, "A", CurrRow, Color.White, _SubTitleColor_Part2, _ValueTextColor_Part2, 500);
                        FormatFreeStyle(_ws, "B", CurrRow, Color.White, _SubTitleColor_Part2, _ValueTextColor_Part2, 500, HorizontalAlignmentStyle.Left, false, "H", true, 1, 32, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 500, MultipleBorders.Horizontal);
                        FormatFreeStyle(_ws, "AH", CurrRow, Color.White, _SubTitleColor_Part2, _ValueTextColor_Part2, 500, HorizontalAlignmentStyle.Center, false, "H", true, 33, 40, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 500, MultipleBorders.Horizontal);
                        FormatFreeStyle(_ws, "AP", CurrRow, Color.White, _SubTitleColor_Part2, _ValueTextColor_Part2, 500, HorizontalAlignmentStyle.Left, false, "", true, 41, 41, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 500, MultipleBorders.Horizontal);

                        _ws.Cells["B" + (CurrRow + 1)].Style.Indent = 7;
                    } else {
                        foreach (var itemdtl in LsGetRptMDV4UnFinishedComplaintFollow.Where(obj => obj.wComplaintRid == item.RowID)) {
                            CurrRow++;
                            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtFollowList + NumberToChinese(Convert.ToInt32(itemdtl.wSeqNo));
                            _ws.Cells["I" + (CurrRow + 1)].Value = itemdtl.wTranDt.ToString("yyyy-MM-dd HH:mm:ss");
                            FormatFreeStyle(_ws, "A", CurrRow, _SubTitleSubHeaderColor_Part2, _SubTitleSubHeaderColor_Part2, _GridHeaderTextColor_Part2, 500);
                            FormatFreeStyle(_ws, "B", CurrRow, _SubTitleSubHeaderColor_Part2, _SubTitleSubHeaderColor_Part2, _GridHeaderTextColor_Part2, 500, HorizontalAlignmentStyle.Left, false, "", true, 1, 7, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                            FormatFreeStyle(_ws, "I", CurrRow, _SubTitleSubHeaderColor_Part2, _SubTitleSubHeaderColor_Part2, _GridHeaderTextColor_Part2, 500, HorizontalAlignmentStyle.Left, false, "", true, 8, 41, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                            _ws.Cells["B" + (CurrRow + 1)].Row.Height = 1300;

                            CurrRow++;
                            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtFollowTeam;
                            _ws.Cells["I" + (CurrRow + 1)].Value = itemdtl.wFollowDeptCdCName;
                            FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 1, 7, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                            FormatFreeStyle(_ws, "I", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 8, 20);

                            _ws.Cells["V" + (CurrRow + 1)].Value = Lang.txtStaffFollowLst;
                            _ws.Cells["Z" + (CurrRow + 1)].Value = itemdtl.wFollowByCName;
                            FormatFreeStyle(_ws, "V", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 21, 24, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                            FormatFreeStyle(_ws, "Z", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 25, 41);
                            _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height + 550;

                            CurrRow++;
                            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wSolveDt;
                            _ws.Cells["I" + (CurrRow + 1)].Value = itemdtl.wSolveDt?.ToString("yyyy-MM-dd HH:mm:ss");
                            FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 1, 7, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                            FormatFreeStyle(_ws, "I", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 8, 20);
                            _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height + 550;

                            string[] stringSeparators = new string[] { "\n" };

                            CurrRow++;
                            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtInvest + Environment.NewLine + Lang.wContent;
                            _ws.Cells["I" + (CurrRow + 1)].Value = itemdtl.wContent;
                            FormatFreeStyle(_ws, "B", CurrRow, Color.White, _SubTitleColor_Part2, _TitleTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 1, 7, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin, pWrapTextheight: 3);
                            FormatFreeStyle(_ws, "I", CurrRow, Color.White, _SubTitleColor_Part2, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "H", true, 8, 41, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 500, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin, pWrapTextheight: 2);
                            if ((itemdtl.wContent.Count() > 20 && (rowBaseHeight * ((itemdtl.wContent.Count() / 20) + 1)) > _ws.Cells["I" + (CurrRow + 1)].Row.Height))
                                _ws.Cells["I" + (CurrRow + 1)].Row.Height = rowBaseHeight * ((itemdtl.wContent.Count() / 20) + 1);
                            else if (itemdtl.wContent.Split(stringSeparators, StringSplitOptions.None).Count() + 1 > 2)
                                _ws.Cells["I" + (CurrRow + 1)].Row.Height = rowBaseHeight * (itemdtl.wContent.Split(stringSeparators, StringSplitOptions.None).Count() + 1);

                            CurrRow++;
                            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtSolve + Environment.NewLine + Lang.wContent;
                            _ws.Cells["I" + (CurrRow + 1)].Value = itemdtl.wSolveContent;
                            FormatFreeStyle(_ws, "B", CurrRow, Color.White, _SubTitleColor_Part2, _TitleTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 1, 7, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin, pWrapTextheight: 3);
                            FormatFreeStyle(_ws, "I", CurrRow, Color.White, _SubTitleColor_Part2, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "H", true, 8, 41, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 500, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin, pWrapTextheight: 2);
                            if (itemdtl.wSolveContent.Count() > 20 && (rowBaseHeight * ((itemdtl.wSolveContent.Count() / 20) + 1)) > _ws.Cells["C" + (CurrRow + 1)].Row.Height)
                                _ws.Cells["I" + (CurrRow + 1)].Row.Height = rowBaseHeight * ((itemdtl.wSolveContent.Count() / 20) + 1);
                            else if (itemdtl.wSolveContent.Split(stringSeparators, StringSplitOptions.None).Count() + 1 > 2)
                                _ws.Cells["I" + (CurrRow + 1)].Row.Height = rowBaseHeight * (itemdtl.wSolveContent.Split(stringSeparators, StringSplitOptions.None).Count() + 1);


                            CurrRow++;
                            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtPrepare + Environment.NewLine + Lang.wSolution;
                            _ws.Cells["I" + (CurrRow + 1)].Value = itemdtl.wPreventContent;
                            FormatFreeStyle(_ws, "B", CurrRow, Color.White, _SubTitleColor_Part2, _TitleTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 1, 7, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin, pWrapTextheight: 3);
                            FormatFreeStyle(_ws, "I", CurrRow, Color.White, _SubTitleColor_Part2, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "H", true, 8, 41, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 500, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin, pWrapTextheight: 2);
                            if (itemdtl.wPreventContent.Count() > 20 && (rowBaseHeight * ((itemdtl.wPreventContent.Count() / 20) + 1)) > _ws.Cells["C" + (CurrRow + 1)].Row.Height)
                                _ws.Cells["I" + (CurrRow + 1)].Row.Height = rowBaseHeight * ((itemdtl.wPreventContent.Count() / 20) + 1);
                            else if (itemdtl.wPreventContent.Split(stringSeparators, StringSplitOptions.None).Count() + 1 > 2)
                                _ws.Cells["I" + (CurrRow + 1)].Row.Height = rowBaseHeight * (itemdtl.wPreventContent.Split(stringSeparators, StringSplitOptions.None).Count() + 1);
                        }
                    }
                    #endregion
                }
                _ws.HorizontalPageBreaks.Add(CurrRow + 1);

            }
            #endregion




            CurrRow++;
            var _commentLst = pGetRptMDV4UnFinishedAdviceLst?.Where(item => item.wTypeCName == "意見");
            var _requestLst = pGetRptMDV4UnFinishedAdviceLst?.Where(item => item.wTypeCName == "需求");

            // 打印分隔線
            var _printGapLine = new Action<ExcelWorksheet, int, int, int, int, Color>((ws, fromRow, toRow, fromColumn, toColumn, color) => {
                for (int row = fromRow; row <= toRow; row++) {
                    for (int column = fromColumn; column <= toColumn; column++) {
                        ws.Rows[row].Cells[column].Style.Borders.SetBorders(MultipleBorders.Bottom, color, GemBox.Spreadsheet.LineStyle.Thin);
                    }
                }
            });

            // 打印需求意見
            var _printAdviceResult = new Func<ExcelWorksheet, int, IEnumerable<GetRptMDV4UnFinishedAdviceLstResult>, int>((ws, row, lst) => {
                var subRow = row;

                if (lst != null) {
                    foreach (var item in lst.OrderBy(item => item.wCrtDt)) {
                        FormatFreeStyle(ws, "A", subRow, _headerTitleBackground, _headerTitleBackground, Color.White, _contentFontSize, HorizontalAlignmentStyle.Center, true, "AO", pMultipleBorders: MultipleBorders.None, pBorderStyle: GemBox.Spreadsheet.LineStyle.None);
                        ws.Rows[subRow].SetHeight(8, LengthUnit.Pixel);
                        subRow++;

                        FormatFreeStyle(ws, "A", subRow, _headerTitleBackground, _headerTitleBackground, Color.White, _contentFontSize, HorizontalAlignmentStyle.Center, true, "AO", pMultipleBorders: MultipleBorders.None, pBorderStyle: GemBox.Spreadsheet.LineStyle.None);
                        FormatFreeStyle(ws, "AJ", subRow, _bodyTitleForground, _bodyTitleForground, Color.White, _contentFontSize, HorizontalAlignmentStyle.Center, false, "", true, 35, 38, IsWrapText: false, pMultipleBorders: MultipleBorders.None, pBorderStyle: GemBox.Spreadsheet.LineStyle.None);
                        FormatFreeStyle(ws, "C", subRow, _headerTitleBackground, _headerTitleBackground, _hearTitleForeground, _contentFontSize, HorizontalAlignmentStyle.Left, false, "", true, 2, 34, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 640, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
                        ws.Rows[subRow].Cells["C"].Value = $"{item.wRefNo}  {item.wCrtDt.ToString("yyyy-MM-dd HH:mm:ss")}";
                        ws.Rows[subRow].Cells["AJ"].Value = $"{item.wAdviceStatusCName}";
                        ws.Rows[subRow].SetHeight(_contentHeiht, LengthUnit.Pixel);

                        subRow++;
                        FormatFreeStyle(ws, "A", subRow, _headerTitleBackground, _headerTitleBackground, Color.White, _contentFontSize, HorizontalAlignmentStyle.Center, true, "AO", pMultipleBorders: MultipleBorders.None, pBorderStyle: GemBox.Spreadsheet.LineStyle.None);
                        ws.Rows[subRow].SetHeight(8, LengthUnit.Pixel);

                        subRow++;
                        FormatFreeStyle(ws, "A", subRow, Color.White, Color.White, _bodyContentForground, _contentFontSize, HorizontalAlignmentStyle.Center, true, "AO", pMultipleBorders: MultipleBorders.None, pBorderStyle: GemBox.Spreadsheet.LineStyle.None);
                        FormatFreeStyle(ws, "C", subRow, Color.White, Color.White, _bodyTitleForground, _contentFontSize, HorizontalAlignmentStyle.Left, false, "", true, 2, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 640, MultipleBorders.Bottom, GemBox.Spreadsheet.LineStyle.None);
                        FormatFreeStyle(ws, "J", subRow, Color.White, Color.White, _bodyContentForground, _contentFontSize, HorizontalAlignmentStyle.Left, false, "", true, 7, 21, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Bottom, GemBox.Spreadsheet.LineStyle.None);
                        FormatFreeStyle(ws, "W", subRow, Color.White, Color.White, _bodyTitleForground, _contentFontSize, HorizontalAlignmentStyle.Left, false, "", true, 22, 26, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 640, MultipleBorders.Bottom, GemBox.Spreadsheet.LineStyle.None);
                        FormatFreeStyle(ws, "AB", subRow, Color.White, Color.White, _bodyContentForground, _contentFontSize, HorizontalAlignmentStyle.Left, false, "", true, 27, 37, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Bottom, GemBox.Spreadsheet.LineStyle.None);
                        ws.Rows[subRow].Cells["B"].Value = Lang.wCollectDeptCd;
                        ws.Rows[subRow].Cells["J"].Value = item.wReceivedDeptCdCName;
                        ws.Rows[subRow].Cells["W"].Value = Lang.wCollectBy;
                        ws.Rows[subRow].Cells["AB"].Value = item.wReceivedByCName;
                        ws.Rows[subRow].SetHeight(_contentHeiht, LengthUnit.Pixel);

                        subRow++;
                        FormatFreeStyle(ws, "A", subRow, Color.White, Color.White, _bodyContentForground, _contentFontSize, HorizontalAlignmentStyle.Center, true, "AO", pMultipleBorders: MultipleBorders.None, pBorderStyle: GemBox.Spreadsheet.LineStyle.None);
                        FormatFreeStyle(ws, "C", subRow, Color.White, Color.White, _bodyTitleForground, _contentFontSize, HorizontalAlignmentStyle.Left, false, "", true, 2, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 640, MultipleBorders.Bottom, GemBox.Spreadsheet.LineStyle.None);
                        FormatFreeStyle(ws, "J", subRow, Color.White, Color.White, _bodyContentForground, _contentFontSize, HorizontalAlignmentStyle.Left, false, "", true, 7, 21, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Bottom, GemBox.Spreadsheet.LineStyle.None);
                        FormatFreeStyle(ws, "W", subRow, Color.White, Color.White, _bodyTitleForground, _contentFontSize, HorizontalAlignmentStyle.Left, false, "", true, 22, 26, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 640, MultipleBorders.Bottom, GemBox.Spreadsheet.LineStyle.None);
                        FormatFreeStyle(ws, "AB", subRow, Color.White, Color.White, _bodyContentForground, _contentFontSize, HorizontalAlignmentStyle.Left, false, "", true, 27, 37, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Bottom, GemBox.Spreadsheet.LineStyle.None);
                        ws.Rows[subRow].Cells["C"].Value = Lang.wParentType;
                        ws.Rows[subRow].Cells["J"].Value = item.wTypeCName;
                        ws.Rows[subRow].Cells["W"].Value = Lang.wChildType;
                        ws.Rows[subRow].Cells["AB"].Value = item.wSubTypeCName;
                        ws.Rows[subRow].SetHeight(_contentHeiht, LengthUnit.Pixel);

                        subRow++;
                        FormatFreeStyle(ws, "A", subRow, Color.White, Color.White, _bodyContentForground, _contentFontSize, HorizontalAlignmentStyle.Center, true, "AO", pMultipleBorders: MultipleBorders.None, pBorderStyle: GemBox.Spreadsheet.LineStyle.None);
                        FormatFreeStyle(ws, "C", subRow, Color.White, Color.White, _bodyTitleForground, _contentFontSize, HorizontalAlignmentStyle.Left, false, "", true, 2, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 640, MultipleBorders.Bottom, GemBox.Spreadsheet.LineStyle.None);
                        FormatFreeStyle(ws, "J", subRow, Color.White, Color.White, _bodyContentForground, _contentFontSize, HorizontalAlignmentStyle.Left, false, "", true, 7, 38, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Bottom, GemBox.Spreadsheet.LineStyle.None);
                        ws.Rows[subRow].Cells["C"].Value = Lang.wSubject;
                        ws.Rows[subRow].Cells["J"].Value = item.wAim?.Trim();
                        ws.Rows[subRow].AutoFit();

                        // 行高
                        var height = ws.Rows[subRow].Height / (628 * 1.4);
                        height = height < 1 ? 1 : height;
                        ws.Rows[subRow].SetHeight(_contentHeiht * height, LengthUnit.Pixel);

                        subRow++;
                        FormatFreeStyle(ws, "A", subRow, Color.White, Color.White, _bodyContentForground, _contentFontSize, HorizontalAlignmentStyle.Center, true, "AO", pMultipleBorders: MultipleBorders.None, pBorderStyle: GemBox.Spreadsheet.LineStyle.None);
                        FormatFreeStyle(ws, "C", subRow, Color.White, Color.White, _bodyTitleForground, _contentFontSize, HorizontalAlignmentStyle.Left, false, "", true, 2, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 640, MultipleBorders.Bottom, GemBox.Spreadsheet.LineStyle.None);
                        FormatFreeStyle(ws, "J", subRow, Color.White, Color.White, _bodyContentForground, _contentFontSize, HorizontalAlignmentStyle.Left, false, "", true, 7, 38, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 400, MultipleBorders.Bottom, GemBox.Spreadsheet.LineStyle.None);
                        ws.Rows[subRow].Cells["C"].Value = Lang.txtContent;
                        ws.Rows[subRow].Cells["J"].Value = item.wContent?.Trim();
                        ws.Rows[subRow].Style.WrapText = true;
                        ws.Rows[subRow].AutoFit();

                        // 行高
                        height = ws.Rows[subRow].Height / (628 * 1.4);
                        height = height < 1 ? 1 : height;
                        ws.Rows[subRow].SetHeight(_contentHeiht * height, LengthUnit.Pixel);

                        // 分隔線
                        _printGapLine(ws, subRow - 2, subRow - 2, 2, 32, _gapLineColor);
                        _printGapLine(ws, subRow - 1, subRow - 1, 2, 32, _gapLineColor);

                        subRow++;
                    }

                    if (row != subRow)
                        subRow--;
                }

                if (!(lst?.Count() > 0)) {
                    FormatFreeStyle(ws, "C", subRow, Color.White, Color.White, _ValueTextColor_Part2, _contentFontSize, HorizontalAlignmentStyle.Left, false, "", true, 2, 38, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 500, MultipleBorders.Horizontal);
                    ws.Rows[subRow].Cells["C"].Value = Lang.txtNoRelativeData;
                    ws.Rows[subRow].SetHeight(_contentHeiht, LengthUnit.Pixel);
                }

                return subRow;
            });

            _ws.ViewOptions.ShowGridLines = false;

            /*   #region 大標題
               FormatFreeStyle(_ws, "A", CurrRow, _mainTitleBackground, _mainTitleBackground, _mainTitleForeground, _mainTitleFontSize, HorizontalAlignmentStyle.Center, true, "AO", pMultipleBorders: MultipleBorders.None, pBorderStyle: GemBox.Spreadsheet.LineStyle.None);
               FormatFreeStyle(_ws, "C", CurrRow, _mainTitleBackground, _mainTitleBackground, _mainTitleForeground, _mainTitleFontSize, HorizontalAlignmentStyle.Center, false, "", true, 2, 10, pMultipleBorders: MultipleBorders.None, pBorderStyle: GemBox.Spreadsheet.LineStyle.None);
               FormatFreeStyle(_ws, "AI", CurrRow, _mainTitleBackground, _mainTitleBackground, _mainTitleForeground, 320, HorizontalAlignmentStyle.Right, false, "", true, 34, 39, IsWrapText: true, pMultipleBorders: MultipleBorders.None, pBorderStyle: GemBox.Spreadsheet.LineStyle.None);
               FormatFreeStyle(_ws, "L", CurrRow, _mainTitleBackground, _mainTitleBackground, _mainTitleForeground, _mainTitleFontSize, HorizontalAlignmentStyle.Center, false, "", true, 11, 33, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
               _ws.Rows[CurrRow].Cells["L"].Value = $"{Lang.txtComplain} • {Lang.txtRequest} • {Lang.txtComment}";
               _ws.Rows[CurrRow].Cells["AI"].Value = pUpdBy + Environment.NewLine + pPrintDate;
               //_ws.Rows[_row].SetHeight(_mainTitleHeight, LengthUnit.Pixel);
               _ws.Rows[CurrRow].Cells["AJ"].Style.Indent += 1;

               _ws.NamedRanges.SetPrintTitles(_ws.Rows[0], 1);

                 CurrRow++;
               #endregion*/

            // 空行


            #region 意見
            CurrRow++;


            /*  int count = LsGetRptMDV4UnFinishedComplaint.Count();
              _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtComplain;
              _ws.Cells["AH" + (CurrRow + 1)].Value = Lang.txtTotalNum + " " + count;
              FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor_Part2, _SubTitleColor_Part2, _GridHeaderTextColor_Part2, 500);
              FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor_Part2, _SubTitleColor_Part2, _GridHeaderTextColor_Part2, 600, HorizontalAlignmentStyle.Left, false, "", true, 1, 32, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
              FormatFreeStyle(_ws, "AH", CurrRow, _SubTitleColor_Part2, _SubTitleColor_Part2, _GridHeaderTextColor_Part2, 500, HorizontalAlignmentStyle.Right, false, "", true, 33, 40, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
              FormatFreeStyle(_ws, "AP", CurrRow, _SubTitleColor_Part2, _SubTitleColor_Part2, _GridHeaderTextColor_Part2, 500);


              */
            FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor_Part2, _SubTitleColor_Part2, _GridHeaderTextColor_Part2, 500, HorizontalAlignmentStyle.Center, true, "AO", pMultipleBorders: MultipleBorders.None, pBorderStyle: GemBox.Spreadsheet.LineStyle.None);
            FormatFreeStyle(_ws, "AH", CurrRow, _SubTitleColor_Part2, _SubTitleColor_Part2, _GridHeaderTextColor_Part2, 500, HorizontalAlignmentStyle.Right, false, "", true, 33, 40, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 640, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
            FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor_Part2, _SubTitleColor_Part2, _GridHeaderTextColor_Part2, 600, HorizontalAlignmentStyle.Left, false, "", true, 1, 32, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 640, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
            FormatFreeStyle(_ws, "AP", CurrRow, _SubTitleColor_Part2, _SubTitleColor_Part2, _GridHeaderTextColor_Part2, 500);
            _ws.Rows[CurrRow].Cells["B"].Value = Lang.txtComment;
            _ws.Rows[CurrRow].Cells["AH"].Value = $"{Lang.txtTotalNum} {_commentLst?.Count() ?? 0}";
            _ws.Rows[CurrRow].SetHeight(_subTitleHeight, LengthUnit.Pixel);

            CurrRow++;
            CurrRow = _printAdviceResult(_ws, CurrRow, _commentLst);
            #endregion

            // 空行
            CurrRow++;

            #region 需求
            CurrRow++;
            FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor_Part2, _SubTitleColor_Part2, _GridHeaderTextColor_Part2, 500, HorizontalAlignmentStyle.Center, true, "AO", pMultipleBorders: MultipleBorders.None, pBorderStyle: GemBox.Spreadsheet.LineStyle.None);
            FormatFreeStyle(_ws, "AH", CurrRow, _SubTitleColor_Part2, _SubTitleColor_Part2, _GridHeaderTextColor_Part2, 500, HorizontalAlignmentStyle.Right, false, "", true, 33, 40, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 640, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
            FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor_Part2, _SubTitleColor_Part2, _GridHeaderTextColor_Part2, 600, HorizontalAlignmentStyle.Left, false, "", true, 1, 32, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 640, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
            FormatFreeStyle(_ws, "AP", CurrRow, _SubTitleColor_Part2, _SubTitleColor_Part2, _GridHeaderTextColor_Part2, 500);
            _ws.Rows[CurrRow].Cells["B"].Value = Lang.txtRequest;
            _ws.Rows[CurrRow].Cells["AH"].Value = $"{Lang.txtTotalNum} {_requestLst?.Count() ?? 0}";
            _ws.Rows[CurrRow].SetHeight(_subTitleHeight, LengthUnit.Pixel);

            CurrRow++;
            CurrRow = _printAdviceResult(_ws, CurrRow, _requestLst);
            #endregion




        }


        //投訴
        private void GenComplaint(string pPrintDate, ExcelWorksheet _ws, List<GetRptMDV4UnFinishedComplaintLstResult> LsGetRptMDV4UnFinishedComplaint, List<GetRptMDV4UnFinishedComplaintFollowResult> LsGetRptMDV4UnFinishedComplaintFollow) {
            int CurrRow = 1;
            int rowBaseHeight = 780;

            _ws.Columns[0].Width = 500;
            _ws.Columns[1].Width = 8500;
            _ws.Columns[2].Width = 1800;
            _ws.Columns[3].Width = 7200;
            _ws.Columns[4].Width = 7200;
            _ws.Columns[5].Width = 5400;
            _ws.Columns[6].Width = 5400;
            _ws.Columns[7].Width = 5400;
            _ws.Columns[8].Width = 8000;
            _ws.Columns[9].Width = 500;


            Color _TitleBackColor_Part2 = Color.FromArgb(218, 150, 38); //大標題顏色背景色 
            Color _SubTitleColor_Part2 = Color.FromArgb(252, 232, 197);//次標題背景色

            Color _SubTitleSubHeaderColor_Part2 = Color.FromArgb(255, 244, 226); //列表表頭背景色

            Color _GridHeaderTextColor_Part2 = Color.FromArgb(56, 56, 56); //列表表頭字體顏色
            Color _ValueTextColor_Part2 = Color.FromArgb(136, 136, 136); //字段值顏色
            Color _TitleTextColor = Color.FromArgb(218, 150, 38);//字段顏色
            Color _ValueTextColor = Color.FromArgb(136, 136, 136);


            _ws.Cells["C1"].Value = Lang.txtComplain + " • " + Lang.txtRequest + " • " + Lang.txtComment;
            _ws.Cells["I1"].Value = pUpdBy + Environment.NewLine + pPrintDate;
            FormatFreeStyle(_ws, "A", 0, _TitleBackColor_Part2, _TitleBackColor_Part2, Color.White, 640, HorizontalAlignmentStyle.Center, false, "", true, 0, 1);
            FormatFreeStyle(_ws, "C", 0, _TitleBackColor_Part2, _TitleBackColor_Part2, Color.White, 640, HorizontalAlignmentStyle.Center, false, "", true, 2, 7, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "I", 0, _TitleBackColor_Part2, _TitleBackColor_Part2, Color.White, 320, HorizontalAlignmentStyle.Right, false, "", true, 8, 9, true, pWrapTextheight: 1);
            _ws.Cells["J1"].Style.Indent += 1;

            _ws.NamedRanges.SetPrintTitles(_ws.Rows[0], 1);

            //投訴              
            #region         
            CurrRow++;

            int count = LsGetRptMDV4UnFinishedComplaint.Count();
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtComplain;
            _ws.Cells["I" + (CurrRow + 1)].Value = Lang.txtTotalNum + " " + count;
            FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor_Part2, _SubTitleColor_Part2, _GridHeaderTextColor_Part2, 500);
            FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor_Part2, _SubTitleColor_Part2, _GridHeaderTextColor_Part2, 600, HorizontalAlignmentStyle.Left, false, "", true, 1, 7, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "I", CurrRow, _SubTitleColor_Part2, _SubTitleColor_Part2, _GridHeaderTextColor_Part2, 500, HorizontalAlignmentStyle.Right, false, "", false, 1, 7, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "J", CurrRow, _SubTitleColor_Part2, _SubTitleColor_Part2, _GridHeaderTextColor_Part2, 500);

            if (count == 0) {
                CurrRow++;
                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtNoRelativeData;
                FormatFreeStyle(_ws, "A", CurrRow, Color.White, Color.White, _ValueTextColor_Part2, 500);
                FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, _ValueTextColor_Part2, 500, HorizontalAlignmentStyle.Left, false, "", true, 1, 7, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 500, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "I", CurrRow, Color.White, Color.White, _ValueTextColor_Part2, 500, HorizontalAlignmentStyle.Center, false, "", true, 8, 8, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 500, MultipleBorders.Horizontal);
                FormatFreeStyle(_ws, "J", CurrRow, Color.White, Color.White, _ValueTextColor_Part2, 500, HorizontalAlignmentStyle.Left, false, "", true, 9, 9, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 500, MultipleBorders.Horizontal);

                //_ws.Cells["B" + (CurrRow + 1)].Style.Indent = 7;
            } else {
                int countComplaint = 0;
                foreach (var item in LsGetRptMDV4UnFinishedComplaint) {
                    countComplaint++;
                    if (countComplaint > 1) {
                        CurrRow += 1;
                        _ws.HorizontalPageBreaks.Add(CurrRow);
                    }
                    CurrRow += 1;
                    FormatFreeStyle(_ws, "A", CurrRow, _SubTitleSubHeaderColor_Part2, _SubTitleSubHeaderColor_Part2, _GridHeaderTextColor_Part2, 500, HorizontalAlignmentStyle.Left, true, "J", pMultipleBorders: MultipleBorders.None, pBorderStyle: GemBox.Spreadsheet.LineStyle.None);
                    _ws.Cells["B" + (CurrRow + 1)].Row.Height = 200;

                    CurrRow++;
                    _ws.Cells["B" + (CurrRow + 1)].Value = item.wRefNo;
                    _ws.Cells["D" + (CurrRow + 1)].Value = item.wTranDt.ToString("yyyy-MM-dd HH:mm:ss");
                    _ws.Cells["I" + (CurrRow + 1)].Value = item.wComplaintStatusCName;
                    FormatFreeStyle(_ws, "A", CurrRow, _SubTitleSubHeaderColor_Part2, _SubTitleSubHeaderColor_Part2, _GridHeaderTextColor_Part2, 500);
                    FormatFreeStyle(_ws, "B", CurrRow, _SubTitleSubHeaderColor_Part2, _SubTitleSubHeaderColor_Part2, _GridHeaderTextColor_Part2, 500, HorizontalAlignmentStyle.Left, false, "", true, 1, 2, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    FormatFreeStyle(_ws, "D", CurrRow, _SubTitleSubHeaderColor_Part2, _SubTitleSubHeaderColor_Part2, _GridHeaderTextColor_Part2, 500, HorizontalAlignmentStyle.Left, false, "", true, 3, 7, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    FormatFreeStyle(_ws, "I", CurrRow, _TitleBackColor_Part2, _SubTitleSubHeaderColor_Part2, Color.White, 400, HorizontalAlignmentStyle.Center, false, "", false, 8, 9, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    FormatFreeStyle(_ws, "J", CurrRow, _SubTitleSubHeaderColor_Part2, _SubTitleSubHeaderColor_Part2, _GridHeaderTextColor_Part2, 500);
                    _ws.Cells["B" + (CurrRow + 1)].Row.Height = 900;

                    CurrRow += 1;
                    FormatFreeStyle(_ws, "B", CurrRow, _SubTitleSubHeaderColor_Part2, _SubTitleSubHeaderColor_Part2, _GridHeaderTextColor_Part2, 500, HorizontalAlignmentStyle.Left, false, "", true, 0, 9, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    _ws.Cells["B" + (CurrRow + 1)].Row.Height = 200;

                    CurrRow++;
                    _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wComplainantName;
                    _ws.Cells["C" + (CurrRow + 1)].Value = item.wComplainantName;
                    FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 1, 1, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    FormatFreeStyle(_ws, "C", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 2, 4);

                    _ws.Cells["F" + (CurrRow + 1)].Value = Lang.wChannel;
                    _ws.Cells["G" + (CurrRow + 1)].Value = item.wChannelCName;
                    FormatFreeStyle(_ws, "F", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 5, 5, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    FormatFreeStyle(_ws, "G", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 6, 9);
                    _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height + 550;

                    CurrRow++;
                    _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wType;
                    _ws.Cells["C" + (CurrRow + 1)].Value = item.wTypeCName;
                    FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 1, 1, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    FormatFreeStyle(_ws, "C", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 2, 4);

                    _ws.Cells["F" + (CurrRow + 1)].Value = Lang.wReceivedDeptCd;
                    _ws.Cells["G" + (CurrRow + 1)].Value = item.wReceivedDeptCdCName;
                    FormatFreeStyle(_ws, "F", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 5, 5, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    FormatFreeStyle(_ws, "G", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 6, 9);
                    _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height + 550;

                    CurrRow++;
                    _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wReceivedLocation;
                    _ws.Cells["C" + (CurrRow + 1)].Value = item.wReceivedLocation;
                    FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 1, 1, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    FormatFreeStyle(_ws, "C", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 2, 4);

                    _ws.Cells["F" + (CurrRow + 1)].Value = Lang.wReceivedBy;
                    _ws.Cells["G" + (CurrRow + 1)].Value = item.wReceivedByCName;
                    FormatFreeStyle(_ws, "F", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 5, 5, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    FormatFreeStyle(_ws, "G", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 6, 9);
                    _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height + 550;

                    CurrRow++;
                    _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wComplainDeptCd;
                    _ws.Cells["C" + (CurrRow + 1)].Value = item.wComplainDeptCdCName;
                    FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 1, 1, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    FormatFreeStyle(_ws, "C", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 2, 4);

                    _ws.Cells["F" + (CurrRow + 1)].Value = Lang.wComplainCompNo;
                    _ws.Cells["G" + (CurrRow + 1)].Value = item.wComplainCompCName;
                    FormatFreeStyle(_ws, "F", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 5, 5, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    FormatFreeStyle(_ws, "G", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 6, 9);
                    _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height + 550;

                    CurrRow++;
                    _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wComplainLocation;
                    _ws.Cells["C" + (CurrRow + 1)].Value = item.wComplainLocation;
                    FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 1, 1, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    FormatFreeStyle(_ws, "C", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 2, 4);

                    _ws.Cells["F" + (CurrRow + 1)].Value = Lang.wComplainBy;
                    _ws.Cells["G" + (CurrRow + 1)].Value = item.wComplainByCName;
                    FormatFreeStyle(_ws, "F", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 5, 5, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    FormatFreeStyle(_ws, "G", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 6, 9);
                    _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height + 550;

                    CurrRow++;
                    _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wIntro;
                    _ws.Cells["C" + (CurrRow + 1)].Value = item.wIntroduction;
                    FormatFreeStyle(_ws, "B", CurrRow, Color.White, _SubTitleColor_Part2, _TitleTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 1, 1, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight, MultipleBorders.Horizontal);
                    FormatFreeStyle(_ws, "C", CurrRow, Color.White, _SubTitleColor_Part2, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "H", true, 2, 9, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 500, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin, pWrapTextheight: 1);
                    if (item.wIntroduction.Count() > 20)
                        _ws.Cells["C" + (CurrRow + 1)].Row.Height = rowBaseHeight * ((item.wIntroduction.Count() / 20) + 1);
                    else
                        _ws.Cells["C" + (CurrRow + 1)].Row.Height = _ws.Cells["C" + (CurrRow + 1)].Row.Height + 550;

                    CurrRow++;
                    _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wContent;
                    _ws.Cells["C" + (CurrRow + 1)].Value = item.wContent;
                    FormatFreeStyle(_ws, "B", CurrRow, Color.White, _SubTitleColor_Part2, _TitleTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 1, 1, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight, MultipleBorders.Horizontal);
                    FormatFreeStyle(_ws, "C", CurrRow, Color.White, _SubTitleColor_Part2, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "H", true, 2, 9, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 500, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin, pWrapTextheight: 1);
                    if (item.wContent.Count() > 20)
                        _ws.Cells["C" + (CurrRow + 1)].Row.Height = rowBaseHeight * ((item.wContent.Count() / 20) + 1);
                    else
                        _ws.Cells["C" + (CurrRow + 1)].Row.Height = _ws.Cells["C" + (CurrRow + 1)].Row.Height + 550;

                    //投訴跟進              
                    #region         
                    CurrRow++;

                    int fllowCount = LsGetRptMDV4UnFinishedComplaintFollow.Where(obj => obj.wComplaintRid == item.RowID).Count();
                    _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtComplaintFollow;
                    FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor_Part2, _SubTitleColor_Part2, _GridHeaderTextColor_Part2, 500);
                    FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor_Part2, _SubTitleColor_Part2, _GridHeaderTextColor_Part2, 600, HorizontalAlignmentStyle.Left, false, "", true, 1, 7, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight, pWrapTextheight: 4);
                    FormatFreeStyle(_ws, "I", CurrRow, _SubTitleColor_Part2, _SubTitleColor_Part2, _GridHeaderTextColor_Part2, 500, HorizontalAlignmentStyle.Left, false, "", false, 1, 7, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    FormatFreeStyle(_ws, "J", CurrRow, _SubTitleColor_Part2, _SubTitleColor_Part2, _GridHeaderTextColor_Part2, 500);

                    if (fllowCount == 0) {
                        CurrRow++;
                        _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtNoRelativeData;
                        FormatFreeStyle(_ws, "A", CurrRow, Color.White, _SubTitleColor_Part2, _ValueTextColor_Part2, 500);
                        FormatFreeStyle(_ws, "B", CurrRow, Color.White, _SubTitleColor_Part2, _ValueTextColor_Part2, 500, HorizontalAlignmentStyle.Left, false, "H", true, 1, 7, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 500, MultipleBorders.Horizontal);
                        FormatFreeStyle(_ws, "I", CurrRow, Color.White, _SubTitleColor_Part2, _ValueTextColor_Part2, 500, HorizontalAlignmentStyle.Center, false, "H", true, 8, 8, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 500, MultipleBorders.Horizontal);
                        FormatFreeStyle(_ws, "J", CurrRow, Color.White, _SubTitleColor_Part2, _ValueTextColor_Part2, 500, HorizontalAlignmentStyle.Left, false, "", true, 9, 9, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 500, MultipleBorders.Horizontal);

                        _ws.Cells["B" + (CurrRow + 1)].Style.Indent = 7;
                    } else {
                        foreach (var itemdtl in LsGetRptMDV4UnFinishedComplaintFollow.Where(obj => obj.wComplaintRid == item.RowID)) {
                            CurrRow++;
                            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtFollowList + NumberToChinese(Convert.ToInt32(itemdtl.wSeqNo));
                            _ws.Cells["C" + (CurrRow + 1)].Value = itemdtl.wTranDt.ToString("yyyy-MM-dd HH:mm:ss");
                            FormatFreeStyle(_ws, "A", CurrRow, _SubTitleSubHeaderColor_Part2, _SubTitleSubHeaderColor_Part2, _GridHeaderTextColor_Part2, 500);
                            FormatFreeStyle(_ws, "B", CurrRow, _SubTitleSubHeaderColor_Part2, _SubTitleSubHeaderColor_Part2, _GridHeaderTextColor_Part2, 500, HorizontalAlignmentStyle.Left, false, "", true, 1, 1, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                            FormatFreeStyle(_ws, "C", CurrRow, _SubTitleSubHeaderColor_Part2, _SubTitleSubHeaderColor_Part2, _GridHeaderTextColor_Part2, 500, HorizontalAlignmentStyle.Left, false, "", true, 2, 9, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                            _ws.Cells["B" + (CurrRow + 1)].Row.Height = 1300;

                            CurrRow++;
                            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtFollowTeam;
                            _ws.Cells["C" + (CurrRow + 1)].Value = itemdtl.wFollowDeptCdCName;
                            FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 1, 1, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                            FormatFreeStyle(_ws, "C", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 2, 4);

                            _ws.Cells["F" + (CurrRow + 1)].Value = Lang.txtStaffFollowLst;
                            _ws.Cells["G" + (CurrRow + 1)].Value = itemdtl.wFollowByCName;
                            FormatFreeStyle(_ws, "F", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 5, 5, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                            FormatFreeStyle(_ws, "G", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 6, 9);
                            _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height + 550;

                            CurrRow++;
                            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wSolveDt;
                            _ws.Cells["C" + (CurrRow + 1)].Value = itemdtl.wSolveDt?.ToString("yyyy-MM-dd HH:mm:ss");
                            FormatFreeStyle(_ws, "B", CurrRow, Color.White, Color.White, _TitleTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 1, 1, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                            FormatFreeStyle(_ws, "C", CurrRow, Color.White, Color.White, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 2, 4);
                            _ws.Cells["B" + (CurrRow + 1)].Row.Height = _ws.Cells["B" + (CurrRow + 1)].Row.Height + 550;

                            string[] stringSeparators = new string[] { "\n" };

                            CurrRow++;
                            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtInvest + Environment.NewLine + Lang.wContent;
                            _ws.Cells["C" + (CurrRow + 1)].Value = itemdtl.wContent;
                            FormatFreeStyle(_ws, "B", CurrRow, Color.White, _SubTitleColor_Part2, _TitleTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 1, 1, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin, pWrapTextheight: 3);
                            FormatFreeStyle(_ws, "C", CurrRow, Color.White, _SubTitleColor_Part2, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "H", true, 2, 9, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 500, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin, pWrapTextheight: 2);
                            if ((itemdtl.wContent.Count() > 20 && (rowBaseHeight * ((itemdtl.wContent.Count() / 20) + 1)) > _ws.Cells["C" + (CurrRow + 1)].Row.Height))
                                _ws.Cells["C" + (CurrRow + 1)].Row.Height = rowBaseHeight * ((itemdtl.wContent.Count() / 20) + 1);
                            else if (itemdtl.wContent.Split(stringSeparators, StringSplitOptions.None).Count() + 1 > 2)
                                _ws.Cells["C" + (CurrRow + 1)].Row.Height = rowBaseHeight * (itemdtl.wContent.Split(stringSeparators, StringSplitOptions.None).Count() + 1);

                            CurrRow++;
                            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtSolve + Environment.NewLine + Lang.wContent;
                            _ws.Cells["C" + (CurrRow + 1)].Value = itemdtl.wSolveContent;
                            FormatFreeStyle(_ws, "B", CurrRow, Color.White, _SubTitleColor_Part2, _TitleTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 1, 1, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin, pWrapTextheight: 3);
                            FormatFreeStyle(_ws, "C", CurrRow, Color.White, _SubTitleColor_Part2, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "H", true, 2, 9, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 500, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin, pWrapTextheight: 2);
                            if (itemdtl.wSolveContent.Count() > 20 && (rowBaseHeight * ((itemdtl.wSolveContent.Count() / 20) + 1)) > _ws.Cells["C" + (CurrRow + 1)].Row.Height)
                                _ws.Cells["C" + (CurrRow + 1)].Row.Height = rowBaseHeight * ((itemdtl.wSolveContent.Count() / 20) + 1);
                            else if (itemdtl.wSolveContent.Split(stringSeparators, StringSplitOptions.None).Count() + 1 > 2)
                                _ws.Cells["C" + (CurrRow + 1)].Row.Height = rowBaseHeight * (itemdtl.wSolveContent.Split(stringSeparators, StringSplitOptions.None).Count() + 1);


                            CurrRow++;
                            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtPrepare + Environment.NewLine + Lang.wSolution;
                            _ws.Cells["C" + (CurrRow + 1)].Value = itemdtl.wPreventContent;
                            FormatFreeStyle(_ws, "B", CurrRow, Color.White, _SubTitleColor_Part2, _TitleTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 1, 1, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin, pWrapTextheight: 3);
                            FormatFreeStyle(_ws, "C", CurrRow, Color.White, _SubTitleColor_Part2, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "H", true, 2, 9, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 500, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin, pWrapTextheight: 2);
                            if (itemdtl.wPreventContent.Count() > 20 && (rowBaseHeight * ((itemdtl.wPreventContent.Count() / 20) + 1)) > _ws.Cells["C" + (CurrRow + 1)].Row.Height)
                                _ws.Cells["C" + (CurrRow + 1)].Row.Height = rowBaseHeight * ((itemdtl.wPreventContent.Count() / 20) + 1);
                            else if (itemdtl.wPreventContent.Split(stringSeparators, StringSplitOptions.None).Count() + 1 > 2)
                                _ws.Cells["C" + (CurrRow + 1)].Row.Height = rowBaseHeight * (itemdtl.wPreventContent.Split(stringSeparators, StringSplitOptions.None).Count() + 1);
                        }
                    }
                    #endregion
                }
            }
            #endregion


        }

        private string NumberToChinese(int dex) {
            if (dex > 0 && dex <= 10) {
                List<string> _lst = new List<string>() { "一", "二", "三", "四", "五", "六", "七", "八", "九", "十" };
                return _lst[dex - 1];
            } else {
                return dex.ToString();
            }

        }
        #endregion



        private void Profile_All(string pPrintDate, string pYear, MemoryStream wPhoto, MemoryStream wBossPhoto, ExcelWorksheet _ws, List<GetRptMDV4WinLossInfoResult> LstMDInfo,
      List<GetRptMDV4LabelResult> LstAgentLabel, List<GetRptMDAgentRelationResult> LstAgentRelation, List<GetFollowTeamMember_ByAgentCodeInResult> LstTeamFollow, List<GetRptMDV4EAgentMDCompInfoResult> LstProfleAcctCompInfo
      , List<GetRptMDV4GamingProductResult> LstGamingProduct, List<GetRptMDV4UnFinishedComplaintAdviceCntResult> LstCountInfo, List<GetRptMDV4EAgentMDOtherInfoResult> LstProfileHistory) {
            int CurrRow = 0;
            Color _TitleBackColor = Color.FromArgb(249, 249, 249);
            Color _SubTitleColor = Color.FromArgb(204, 204, 204);
            Color _GridHeaderColor = Color.FromArgb(229, 229, 229);
            Color _TitleTextColor = Color.FromArgb(93, 88, 82);
            Color _ValueTextColor = Color.FromArgb(136, 136, 136);
            int RowHeight = 550;
            Color _SubMainTitleColor = Color.FromArgb(189, 189, 189);
            Color _GridHeaderColor_Eat = Color.FromArgb(217, 130, 201);
            Color _GridHeaderColor_Live = Color.FromArgb(229, 183, 93);
            Color _GridHeaderColor_Travel = Color.FromArgb(211, 91, 94);
            Color _GridHeaderColor_Brand = Color.FromArgb(110, 158, 58);
            Color _GridHeaderColor_Entertainment = Color.FromArgb(97, 199, 213);
            Color _GridHeaderColor_Personal = Color.FromArgb(228, 147, 148);

            int _MainTitle_RowHeight = 1425;
            int _SubMainTitle_RowHeight = 500;
            int _SubTitle_RowHeight = 500;
            int _Item_RowHeight = 500;
            int pageMaxRowHeight = 27000;


            _ws.Columns[0].Width = 654;
            _ws.Columns[1].Width = 469;
            _ws.Columns[2].Width = 2725;
            _ws.Columns[3].Width = 645;
            _ws.Columns[4].Width = 2549;
            _ws.Columns[5].Width = 638;
            _ws.Columns[6].Width = 2397;
            _ws.Columns[7].Width = 33;
            _ws.Columns[8].Width = 228;
            _ws.Columns[9].Width = 536;
            _ws.Columns[10].Width = 921;
            _ws.Columns[11].Width = 2273;
            _ws.Columns[12].Width = 638;
            _ws.Columns[13].Width = 867;
            _ws.Columns[14].Width = 261;
            _ws.Columns[15].Width = 2066;
            _ws.Columns[16].Width = 839;
            _ws.Columns[17].Width = 2330;
            _ws.Columns[18].Width = 25;
            _ws.Columns[19].Width = 236;
            _ws.Columns[20].Width = 217;
            _ws.Columns[21].Width = 185;
            _ws.Columns[22].Width = 376;
            _ws.Columns[23].Width = 2818;
            _ws.Columns[24].Width = 1639;
            _ws.Columns[25].Width = 261;
            _ws.Columns[26].Width = 899;
            _ws.Columns[27].Width = 395;
            _ws.Columns[28].Width = 638;
            _ws.Columns[29].Width = 90;
            _ws.Columns[30].Width = 3104;
            _ws.Columns[31].Width = 109;
            _ws.Columns[32].Width = 157;
            _ws.Columns[33].Width = 104;
            _ws.Columns[34].Width = 2143;
            _ws.Columns[35].Width = 681;
            _ws.Columns[36].Width = 638;
            _ws.Columns[37].Width = 928;
            _ws.Columns[38].Width = 2266;
            _ws.Columns[39].Width = 281;
            _ws.Columns[40].Width = 261;
            _ws.Columns[41].Width = 1686;
            _ws.Columns[42].Width = 966;
            _ws.Columns[43].Width = 638;
            _ws.Columns[44].Width = 1291;
            _ws.Columns[45].Width = 261;
            _ws.Columns[46].Width = 214;
            _ws.Columns[47].Width = 1428;
            _ws.Columns[48].Width = 1942;
            _ws.Columns[49].Width = 1123;
            _ws.Columns[50].Width = 129;
            _ws.Columns[51].Width = 792;



            /*
            _ws.Cells["G1"].Value = Lang.global_txtAgentInfo;
            _ws.Cells["Q1"].Value = pUpdBy + Environment.NewLine + pPrintDate;
            FormatFreeStyle(_ws, "A", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 480, HorizontalAlignmentStyle.Center,
             true, "N", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "A", 0, _TitleBackColor, _TitleBackColor, _TitleTextColor, 440, HorizontalAlignmentStyle.Center,
false, "", true, 6, 10);
            FormatFreeStyle(_ws, "Q", 0, _TitleBackColor, _TitleBackColor, _TitleTextColor, 280, HorizontalAlignmentStyle.Right, false, "", true, 14, 16, true);

            _ws.Cells["G1"].Row.Height = 800;
            _ws.NamedRanges.SetPrintTitles(_ws.Rows[0], 1);

            */
            //pUpdBy = "adminTest";

            _ws.Cells["P1"].Value = Lang.global_txtAgentInfo;
            _ws.Cells["AU1"].Value = pUpdBy + Environment.NewLine + pPrintDate;
            FormatFreeStyle(_ws, "A", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 640, HorizontalAlignmentStyle.Center,
             true, "J", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "J", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 640, HorizontalAlignmentStyle.Center,
             false, "", true, 9, 40, true);
            FormatFreeStyle(_ws, "AU", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 320, HorizontalAlignmentStyle.Right,
                false, "", true, 41, 51, true, pWrapTextheight: 1);
            _ws.Cells["AU1"].Style.Indent += 1;

            // _ws.Cells["G1"].Row.Height = _MainTitle_RowHeight;
            _ws.NamedRanges.SetPrintTitles(_ws.Rows[0], 1);


            //  _ws.Cells["A2"].Row.Height = 100;

            //戶口     
            #region
            _ws.Cells["B3"].Value = " " + Lang.txtBasicInfo;
            /*
            FormatFreeStyle(_ws, "A", 2, _SubTitleColor, _SubTitleColor, _TitleTextColor, 440, HorizontalAlignmentStyle.Left,
            false, "", true, 0, 16, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            */

            FormatFreeStyle(_ws, "A", 2, _SubTitleColor, _SubTitleColor, _TitleTextColor,
            550, HorizontalAlignmentStyle.Left, false, "", true, 0, 51, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);

            //_ws.Cells["A2"].Row.Height =_SubMainTitle_RowHeight;

            string _NickName = string.IsNullOrEmpty(LstMDInfo[0].wNickName) ? "" : "(" + LstMDInfo[0].wNickName + ")";

            _ws.Cells["B6"].Value = LstMDInfo[0].wAgentCode_Old.ToString() + " " + LstMDInfo[0].wCName.ToString() + _NickName;
            FormatFreeStyle(_ws, "B", 5, _TitleBackColor, _TitleBackColor, _TitleTextColor, 480, HorizontalAlignmentStyle.Left,
            false, "", true, 1, 17, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);

            //_ws.Cells["F3"].Value = AgentGamblersOptLst.Options.Where(x => x.Key == LstMDInfo[0].wAgentType).Select(x => x.Title).FirstOrDefault();

            _ws.Cells["U6"].Value = Share.Global.OptionLst.AgentIdentityDtlV2Lst.Options.Where(x => x.Key == LstMDInfo[0].wAgentIdentity).Select(x => x.Title).FirstOrDefault() ?? "";
            FormatFreeStyle(_ws, "U", 5, Color.FromArgb(218, 130, 202), Color.FromArgb(218, 130, 202), Color.White, 450, HorizontalAlignmentStyle.Center, false, "", true, 20, 31);

            CurrRow = 7;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtRegionTitle + Environment.NewLine + "(" + Lang.txtNationText + "/" + Lang.txtProvince_County_City + ")";
            _ws.Cells["J" + (CurrRow + 1)].Value = LstMDInfo[0].wProvince;
            FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "J", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 9, 17, true);
            _ws.Cells["B" + (CurrRow + 1)].Style.WrapText = true;


            _ws.Cells["U" + (CurrRow + 1)].Value = Lang.wLangCd;
            _ws.Cells["AA" + (CurrRow + 1)].Value = LstMDInfo[0].wLang1;
            FormatFreeStyle(_ws, "U", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Right, false, "", true, 20, 24, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "AA", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 26, 31);

            CurrRow += 2;

            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtAccount_Type;
            _ws.Cells["J" + (CurrRow + 1)].Value = Share.Global.OptionLst.AgentAccountTypeLst.Options.Where(x => x.Key == LstMDInfo[0].wAgentLevel).Select(x => x.Title).FirstOrDefault() ?? "";
            FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "J", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 9, 17);

            _ws.Cells["U" + (CurrRow + 1)].Value = Lang.wGender;
            _ws.Cells["AA" + (CurrRow + 1)].Value = LstMDInfo[0].wSex == 'M' ? Lang.txtSexOptM : Lang.txtSexOptF;
            FormatFreeStyle(_ws, "U", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Right, false, "", true, 20, 24, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "AA", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 26, 31);


            CurrRow += 2;

            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.global_txtBirthDay;
            _ws.Cells["J" + (CurrRow + 1)].Value = (LstMDInfo[0].wBirthDate ?? DateTime.Today).ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY);
            FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "J", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 9, 17);

            _ws.Cells["U" + (CurrRow + 1)].Value = Lang.txtAge;
            _ws.Cells["AA" + (CurrRow + 1)].Value = LstMDInfo[0].wAge.ToString();
            FormatFreeStyle(_ws, "U", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Right, false, "", true, 20, 24, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "AA", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 26, 31);

            CurrRow += 2;


            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wAgentCreateDate;
            _ws.Cells["J" + (CurrRow + 1)].Value = (LstMDInfo[0].wCreateDate ?? DateTime.Today).ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY)
            + "(" + (DateTime.Today - LstMDInfo[0].wCreateDate.Value).TotalDays.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT) + Lang.wDay + ")";
            FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "J", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 9, 24);

            CurrRow += 3;

            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtAgentCategories;
            FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);

            int _labelRow = 0;
            int lablecolumn = 0;
            int loopCount = 1;


            if (LstAgentLabel.Count > 0) {

                foreach (GetRptMDV4LabelResult _label in LstAgentLabel) {

                    FormatFreeStyle(_ws, "B", CurrRow + _labelRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);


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

                    switch (loopCount) {
                        case 1:
                            lablecolumn = 9;
                            FormatFreeStyle(_ws, "J", CurrRow + _labelRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 9, 13, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                            _ws.Cells[CurrRow + _labelRow, lablecolumn].Value = _label.wTitle.ToString();
                            _ws.Cells[CurrRow + _labelRow, lablecolumn].Style = _labelStyle;
                            break;
                        case 2:
                            lablecolumn = 15;
                            FormatFreeStyle(_ws, "P", CurrRow + _labelRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 15, 17, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                            _ws.Cells[CurrRow + _labelRow, lablecolumn].Value = _label.wTitle.ToString();
                            _ws.Cells[CurrRow + _labelRow, lablecolumn].Style = _labelStyle;
                            break;
                        case 3:
                            lablecolumn = 20;
                            FormatFreeStyle(_ws, "U", CurrRow + _labelRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 20, 24, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                            _ws.Cells[CurrRow + _labelRow, lablecolumn].Value = _label.wTitle.ToString();
                            _ws.Cells[CurrRow + _labelRow, lablecolumn].Style = _labelStyle;
                            break;

                        case 4:
                            lablecolumn = 26;
                            FormatFreeStyle(_ws, "AA", CurrRow + _labelRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 26, 31, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                            _ws.Cells[CurrRow + _labelRow, lablecolumn].Value = _label.wTitle.ToString();
                            _ws.Cells[CurrRow + _labelRow, lablecolumn].Style = _labelStyle;
                            loopCount = 0;
                            _labelRow += 2;
                            break;
                    }

                    loopCount += 1;

                    //     FormatFreeStyle(_ws, "B", CurrRow + _labelRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);

                    /*
                    _ws.Cells[CurrRow + _labelRow, _labelCount + 3].Value = _label.wTitle.ToString();
                    _ws.Cells[CurrRow + _labelRow, _labelCount + 3].Style = _labelStyle;

                    if (_labelCount % 7 == 0) {
                        _labelRow += 2;
                        _labelCount = 1;
                        FormatFreeStyle(_ws, "B", CurrRow + _labelRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);

                    } else {
                        _labelCount += 2;
                        FormatFreeStyle(_ws, "B", CurrRow + _labelRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                        FormatFreeStyle(_ws, "B", CurrRow + _labelRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);

                    }
                    */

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

            int _agentPhotoSectionWidth = 480;



            if (wPhoto != null) {
                _image.BeginInit();
                _image.StreamSource = wPhoto;
                _image.EndInit();

                if (_image.Width > _image.Height)
                    _imageSizeRate = __agentPhotoMaxWidth / _image.Width;
                else
                    _imageSizeRate = __agentPhotoMaxHeight / _image.Height;


                _imageResizeWidth = _image.Width * _imageSizeRate;
                _imageResizeHeight = _image.Height * _imageSizeRate;


                //_image.StreamSource = ;

            }


            if (wBossPhoto != null) {
                _imageBoss.BeginInit();
                _imageBoss.StreamSource = wBossPhoto;
                _imageBoss.EndInit();

                if (_imageBoss.Width > _imageBoss.Height)
                    _imageBossSizeRate = __agentPhotoMaxWidth / _imageBoss.Width;
                else
                    _imageBossSizeRate = __agentPhotoMaxHeight / _imageBoss.Height;

                _imageBossResizeWidth = _imageBoss.Width * _imageBossSizeRate;
                _imageBossResizeHeight = _imageBoss.Height * _imageBossSizeRate;
            }

            double _ImageWidth = 0;
            double _ImageHeight = 0;

            if (wPhoto != null) {
                MemoryStream _imageMem = CropImage(_image, _imageResizeHeight, _imageResizeWidth, ref _ImageHeight, ref _ImageWidth);

                _ws.Pictures.Add(_imageMem, ExcelPictureFormat.Jpeg, new AnchorCell(_ws.Columns["AH"], _ws.Rows[4], (_agentPhotoSectionWidth - _ImageWidth) / 2, 0, LengthUnit.Pixel), _ImageWidth, _ImageHeight, LengthUnit.Pixel);

            }



            CurrRow++;
            int _agentRow = 1;
            bool _isAgentBreak = false;
            bool _isBreak = false;

            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtFollower + "/" + Lang.txtAgentFollowTeam;
            FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            foreach (var item in LstTeamFollow.Where(a => a.wIsMainInCharge == 'Y')) {
                _ws.Cells["J" + (CurrRow + 1)].Value = item.wUsrCName + "  " + item.wTeamName + "  " + item.wDeptCName + " (" + Lang.txtMain + ")";
                FormatFreeStyle(_ws, "J", CurrRow, _TitleBackColor, Color.White, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 9, 51, false,
                    VerticalAlignmentStyle.Center, UnderlineStyle.None, 440, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);

                _ws.Cells["J" + (CurrRow + 1)].Row.Height = _ws.Cells["J" + (CurrRow + 1)].Row.Height + 250;

                CurrRow++;
                _agentRow++;
                if (_agentRow > 5 && !_isAgentBreak && !string.IsNullOrEmpty(LstMDInfo[0].wMDBossCodeIn)) {
                    _isAgentBreak = true;
                    _ws.HorizontalPageBreaks.Add(CurrRow);
                } else if (_agentRow > 10 && !_isBreak) {
                    _ws.HorizontalPageBreaks.Add(CurrRow);
                    _isBreak = true;
                }


            }


            #endregion

            //幕後老闆資料
            #region 幕後老闆資料

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = " " + Lang.txt_RptMDBossInfo;
            //FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _TitleTextColor, 440, HorizontalAlignmentStyle.Left, false, "", true, 0, 16, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);

            FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 0, 51, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);


            //_ws.Cells["A" + (CurrRow + 1)].Row.Height = _SubMainTitle_RowHeight;

            if (!string.IsNullOrEmpty(LstMDInfo[0].wMDBossCodeIn)) {

                CurrRow += 3;
                if (wBossPhoto != null) {

                    double _ImageBossWidth = 0;
                    double _ImageBossHeight = 0;


                    MemoryStream _imageBossMem = CropImage(_imageBoss, _imageBossResizeHeight, _imageBossResizeWidth, ref _ImageBossHeight, ref _ImageBossWidth);

                    _ws.Pictures.Add(_imageBossMem, ExcelPictureFormat.Jpeg, new AnchorCell(_ws.Columns["AH"], _ws.Rows[CurrRow], (_agentPhotoSectionWidth - _ImageBossWidth) / 2, 0, LengthUnit.Pixel), _ImageBossWidth, _ImageBossHeight, LengthUnit.Pixel);


                }

                string MDNickName = string.IsNullOrEmpty(LstMDInfo[0].wMDBossNickName) ? "" : "(" + LstMDInfo[0].wMDBossNickName + ")";

                _ws.Cells["B" + (CurrRow + 1)].Value = LstMDInfo[0].wMDBossName + MDNickName;
                FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 480, HorizontalAlignmentStyle.Left, false, "", true, 1, 31, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);

                CurrRow += 3;
                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtRegionTitle + Environment.NewLine + "(" + Lang.txtNationText + "/" + Lang.txtProvince_County_City + ")";
                _ws.Cells["J" + (CurrRow + 1)].Value = LstMDInfo[0].wMDBossProvince;

                FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "J", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 9, 17, true);
                _ws.Cells["B" + (CurrRow + 1)].Style.WrapText = true;

                _ws.Cells["U" + (CurrRow + 1)].Value = Lang.wGender;
                _ws.Cells["AA" + (CurrRow + 1)].Value = LstMDInfo[0].wMDBossSex == 'M' ? Lang.txtSexOptM : Lang.txtSexOptF;
                FormatFreeStyle(_ws, "U", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Right, false, "", true, 20, 24, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "AA", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 26, 31);

                CurrRow += 3;
                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wBirthDate;
                _ws.Cells["J" + (CurrRow + 1)].Value = (LstMDInfo[0].wMDBossBirthDate ?? DateTime.Today).ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY);
                FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "J", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 9, 17);

                _ws.Cells["U" + (CurrRow + 1)].Value = Lang.txtAge;
                _ws.Cells["AA" + (CurrRow + 1)].Value = LstMDInfo[0].wMDBossAge;
                FormatFreeStyle(_ws, "U", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Right, false, "", true, 20, 24, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "AA", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 26, 31);
                CurrRow += 30;


                _ws.HorizontalPageBreaks.Add(CurrRow);

                CurrRow++;
            } else {
                // CurrRow++;
                // _ws.Cells["B" + (CurrRow + 1)].Value = " " + Lang.txt_RptMDBossInfo;
                // FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _TitleTextColor, 440, HorizontalAlignmentStyle.Left, false, "", true, 0, 16, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                CurrRow++;
                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtNoRelativeData;
                FormatFreeStyle(_ws, "A", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 51, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);

                CurrRow++;
            }

            #endregion

            int currentRowHeight = 0;
            if (!string.IsNullOrEmpty(LstMDInfo[0].wMDBossCodeIn)) {
                currentRowHeight = 1575;
            } else {
                for (int i = 0; i < CurrRow; i++) {

                    currentRowHeight = currentRowHeight + _ws.Rows[i].Height;


                }
            }

            //相關戶口
            #region 相關戶口 

            //上線戶口
            #region 上線戶口
            currentRowHeight += 315;
            CurrRow++;

            _ws.Cells["B" + (CurrRow + 1)].Value = " " + Lang.txtRelateAgent;
            // FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _TitleTextColor, 440, HorizontalAlignmentStyle.Left, false, "", true, 0, 16, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);

            FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 0, 51, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            currentRowHeight += 1575;

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wUpLineAgent;
            _ws.Cells["J" + (CurrRow + 1)].Value = Lang.global_txtAgentIdentity;
            _ws.Cells["S" + (CurrRow + 1)].Value = Lang.txtAgentCName;
            _ws.Cells["AP" + (CurrRow + 1)].Value = Lang.txtMDBossCName;
            FormatFreeStyle(_ws, "A", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 1, 8, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 1, 8, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "J", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 9, 17, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "S", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 18, 40, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "AP", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 41, 51, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);

            _ws.Cells["A" + (CurrRow + 1)].Row.Height = _MainTitle_RowHeight;
            currentRowHeight += _MainTitle_RowHeight;




            CurrRow++;
            FormatFreeStyle(_ws, "A", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
            FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 1, 8, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
            FormatFreeStyle(_ws, "J", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 9, 17, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
            FormatFreeStyle(_ws, "S", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 18, 40, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
            FormatFreeStyle(_ws, "AP", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 41, 51, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);

            _ws.Cells["A" + (CurrRow + 1)].Row.Height += RowHeight;


            if (LstMDInfo[0].wUplvlAgentLevel >= 3) {

                _ws.Cells["B" + (CurrRow + 1)].Value = LstMDInfo[0].wUplvlAgentCode_Display;
                _ws.Cells["J" + (CurrRow + 1)].Value = Share.Global.OptionLst.AgentIdentityDtlV2Lst.Options.Where(x => x.Key == LstMDInfo[0].wUplvlAgentIdentity).Select(x => x.Title).FirstOrDefault() ?? "";
                _ws.Cells["S" + (CurrRow + 1)].Value = !string.IsNullOrEmpty(LstMDInfo[0].wUplvlAgentCName) ? LstMDInfo[0].wUplvlAgentCName + (string.IsNullOrEmpty(LstMDInfo[0].wUplvlAgentNickName) ? "" : "(" + LstMDInfo[0].wUplvlAgentNickName + ")") : "";
                _ws.Cells["AP" + (CurrRow + 1)].Value = !string.IsNullOrEmpty(LstMDInfo[0].wUplvlMDBossCName) ? LstMDInfo[0].wUplvlMDBossCName + (string.IsNullOrEmpty(LstMDInfo[0].wUplvlMDBossNickName) ? "" : "(" + LstMDInfo[0].wUplvlMDBossNickName + ")") : Lang.txtNoRelativeData;
                // _ws.Cells["A" + (CurrRow + 1)].Row.Height += RowHeight;
                currentRowHeight += _ws.Cells["A" + (CurrRow + 1)].Row.Height;


                CurrRow++;
            } else {
                currentRowHeight += _ws.Cells["A" + (CurrRow + 1)].Row.Height;

                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtNoRelativeData;
                CurrRow++;

            }
            #endregion




            //關聯戶口
            currentRowHeight += 315;


            #region 關聯戶口
            CurrRow++;
            int _AgentRelationFirstRow = CurrRow;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtRelateAgentAccount;
            _ws.Cells["J" + (CurrRow + 1)].Value = Lang.txtType;
            _ws.Cells["S" + (CurrRow + 1)].Value = Lang.txtAgentCName;
            _ws.Cells["AP" + (CurrRow + 1)].Value = Lang.txtMDBossCName;
            FormatFreeStyle(_ws, "A", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 1, 8, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 1, 8, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "J", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 9, 17, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "S", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 18, 40, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "AP", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 41, 51, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);

            _ws.Cells["A" + (CurrRow + 1)].Row.Height = _MainTitle_RowHeight;
            currentRowHeight += _MainTitle_RowHeight;

            CurrRow++;


            if (LstAgentRelation.Count > 0) {
                //for (int i = 0; i < 6; i++) {
                foreach (var item in LstAgentRelation) {
                    if (currentRowHeight + 865 > pageMaxRowHeight) {
                        _ws.HorizontalPageBreaks.Add(CurrRow);
                        currentRowHeight = _MainTitle_RowHeight + 1575;
                        _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtRelateAgentAccount;
                        _ws.Cells["J" + (CurrRow + 1)].Value = Lang.txtType;
                        _ws.Cells["S" + (CurrRow + 1)].Value = Lang.txtAgentCName;
                        _ws.Cells["AP" + (CurrRow + 1)].Value = Lang.txtMDBossCName;

                        FormatFreeStyle(_ws, "A", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 1, 8, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                        FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 1, 8, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                        FormatFreeStyle(_ws, "J", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 9, 17, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                        FormatFreeStyle(_ws, "S", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 18, 40, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                        FormatFreeStyle(_ws, "AP", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 41, 51, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);

                        _ws.Cells["A" + (CurrRow + 1)].Row.Height = _MainTitle_RowHeight;


                        CurrRow++;
                    }

                    _ws.Cells["A" + (CurrRow + 1)].Row.Height += RowHeight;
                    currentRowHeight += _ws.Cells["A" + (CurrRow + 1)].Row.Height;


                    _ws.Cells["B" + (CurrRow + 1)].Value = item.wAgentCode_Display;
                    _ws.Cells["J" + (CurrRow + 1)].Value = Share.Global.OptionLst.AgentRelationTypeLst.Options.Where(x => x.Key == item.wRelation).Select(x => x.Title).FirstOrDefault() ?? "";
                    _ws.Cells["S" + (CurrRow + 1)].Value = item.wCName + (string.IsNullOrEmpty(item.wNickName) ? "" : "(" + item.wNickName + ")");
                    _ws.Cells["AP" + (CurrRow + 1)].Value = !string.IsNullOrEmpty(item.wMDBossCName) ? item.wMDBossCName + (string.IsNullOrEmpty(item.wMDBossNickName) ? "" : " - (" + item.wMDBossNickName + ")") : Lang.txtNoRelativeData;


                    FormatFreeStyle(_ws, "A", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                    FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 8, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                    FormatFreeStyle(_ws, "J", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 9, 17, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                    FormatFreeStyle(_ws, "S", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 18, 40, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                    FormatFreeStyle(_ws, "AP", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Center, false, "", true, 41, 51, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                    //    FormatFreeStyle(_ws, "R", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 12, 16, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);



                    CurrRow++;
                }

            } else {
                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtNoRelativeData;
                FormatFreeStyle(_ws, "A", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 8, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 8, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                FormatFreeStyle(_ws, "J", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 9, 17, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                FormatFreeStyle(_ws, "S", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 18, 40, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                FormatFreeStyle(_ws, "AP", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Center, false, "", true, 41, 51, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                _ws.Cells["A" + (CurrRow + 1)].Row.Height += RowHeight;

                currentRowHeight += RowHeight;

                CurrRow++;


            }
            #endregion            

            //介紹人身份
            currentRowHeight += 315;

            if (currentRowHeight + _MainTitle_RowHeight + 865 + 865 > pageMaxRowHeight) {

                _ws.HorizontalPageBreaks.Add(CurrRow);
                currentRowHeight = 1575;
            }

            #region 介紹人身份

            CurrRow++;
            int _RefererFirstRow = CurrRow;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wIntroducerCodeIn + Lang.global_txtAgent;
            _ws.Cells["J" + (CurrRow + 1)].Value = Lang.wIdentity;
            _ws.Cells["S" + (CurrRow + 1)].Value = Lang.txtAgentCName;
            _ws.Cells["AP" + (CurrRow + 1)].Value = Lang.txtMDBossCName;
            FormatFreeStyle(_ws, "A", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 1, 8, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 1, 8, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "J", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 9, 17, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "S", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 18, 40, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "AP", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 41, 51, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            _ws.Cells["A" + (CurrRow + 1)].Row.Height = _MainTitle_RowHeight;
            currentRowHeight += _MainTitle_RowHeight;

            CurrRow++;


            if (string.IsNullOrEmpty(LstMDInfo[0].wIntroducer_Old) && string.IsNullOrEmpty(LstMDInfo[0].wIntroducer2_Old)) {
                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtNoRelativeData;
                FormatFreeStyle(_ws, "A", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 8, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 8, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                FormatFreeStyle(_ws, "J", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 9, 17, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                FormatFreeStyle(_ws, "S", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 18, 39, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                FormatFreeStyle(_ws, "AP", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 41, 51, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                _ws.Cells["A" + (CurrRow + 1)].Row.Height += RowHeight;
                currentRowHeight += _ws.Cells["A" + (CurrRow + 1)].Row.Height;

                CurrRow++;
            } else {
                if (!string.IsNullOrEmpty(LstMDInfo[0].wIntroducer_Old)) {
                    _ws.Cells["B" + (CurrRow + 1)].Value = LstMDInfo[0].wIntroducer_Old;
                    _ws.Cells["J" + (CurrRow + 1)].Value = Share.Global.OptionLst.AgentIdentityDtlV2Lst.Options.Where(x => x.Key == LstMDInfo[0].wIntroducer_Identity).Select(x => x.Title).FirstOrDefault() ?? "";
                    string name = LstMDInfo[0].wIntroducer_CName;
                    if (!string.IsNullOrEmpty(LstMDInfo[0].wIntroducer_NickName))
                        name += "(" + LstMDInfo[0].wIntroducer_NickName + ")";
                    _ws.Cells["S" + (CurrRow + 1)].Value = name;

                    string nickname = LstMDInfo[0].wIntroducer_MDBOSSCName;
                    if (!string.IsNullOrEmpty(LstMDInfo[0].wIntroducer_MDBOSSNickName))
                        nickname += "(" + LstMDInfo[0].wIntroducer_MDBOSSNickName + ")";
                    _ws.Cells["AP" + (CurrRow + 1)].Value = !string.IsNullOrEmpty(nickname) ? nickname : Lang.txtNoRelativeData;

                    FormatFreeStyle(_ws, "A", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 8, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                    FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 8, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                    FormatFreeStyle(_ws, "J", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 9, 17, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                    FormatFreeStyle(_ws, "S", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 18, 39, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                    FormatFreeStyle(_ws, "AP", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 41, 44, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                    _ws.Cells["A" + (CurrRow + 1)].Row.Height += RowHeight;
                    currentRowHeight += _ws.Cells["A" + (CurrRow + 1)].Row.Height;

                    CurrRow++;
                }

                if (!string.IsNullOrEmpty(LstMDInfo[0].wIntroducer2_Old)) {
                    _ws.Cells["B" + (CurrRow + 1)].Value = LstMDInfo[0].wIntroducer2_Old;
                    _ws.Cells["J" + (CurrRow + 1)].Value = Share.Global.OptionLst.AgentIdentityDtlV2Lst.Options.Where(x => x.Key == LstMDInfo[0].wIntroducer2_Identity).Select(x => x.Title).FirstOrDefault() ?? "";
                    string name = LstMDInfo[0].wIntroducer2_CName;
                    if (!string.IsNullOrEmpty(LstMDInfo[0].wIntroducer2_NickName))
                        name += "(" + LstMDInfo[0].wIntroducer2_NickName + ")";
                    _ws.Cells["S" + (CurrRow + 1)].Value = name;

                    string nickname = LstMDInfo[0].wIntroducer2_MDBOSSCName;
                    if (!string.IsNullOrEmpty(LstMDInfo[0].wIntroducer2_MDBOSSNickName))
                        nickname += "(" + LstMDInfo[0].wIntroducer2_MDBOSSNickName + ")";
                    _ws.Cells["AP" + (CurrRow + 1)].Value = !string.IsNullOrEmpty(nickname) ? nickname : Lang.txtNoRelativeData;

                    FormatFreeStyle(_ws, "A", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 8, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                    FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 8, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                    FormatFreeStyle(_ws, "J", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 9, 17, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                    FormatFreeStyle(_ws, "S", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 18, 39, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                    FormatFreeStyle(_ws, "AP", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 40, 51, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                    _ws.Cells["A" + (CurrRow + 1)].Row.Height += RowHeight;
                    currentRowHeight += _ws.Cells["A" + (CurrRow + 1)].Row.Height;

                    CurrRow++;

                }

            }
            #endregion


            #endregion

            // 公司資訊
            #region 公司資訊
            currentRowHeight += 315;

            if (currentRowHeight + _MainTitle_RowHeight + 315 + 865 > pageMaxRowHeight) {
                _ws.HorizontalPageBreaks.Add(CurrRow);
                currentRowHeight = 1575;
            }
            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = " " + Lang.txtCompInfo;
            FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 0, 51, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            _ws.Cells["A" + (CurrRow + 1)].Row.Height = _MainTitle_RowHeight;
            currentRowHeight += _MainTitle_RowHeight;

            if (LstProfleAcctCompInfo.Count > 0) {



                CurrRow += 2;
                currentRowHeight += 315;




                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtCompName;       //公司名稱
                _ws.Cells["J" + (CurrRow + 1)].Value = (!string.IsNullOrEmpty(LstProfleAcctCompInfo[0].wCompName)) ? LstProfleAcctCompInfo[0].wCompName : Lang.txtNone;
                //_ws.Cells["K" + (CurrRow + 1)].Value = Lang.txtCompRegisterNation;
                //_ws.Cells["O" + (CurrRow + 1)].Value = ""; // !string.IsNullOrEmpty(LstProfleAcctCompInfo[0].wCompNationality) ?  CRMCountryLst.Countries.Where(x => x.wCountryCode == LstProfleAcctCompInfo[0].wCompNationality).FirstOrDefault().wCName : Lang.txtNone;
                FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "J", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 9, 51);
                //FormatFreeStyle(_ws, "K", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 10, 13, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                //FormatFreeStyle(_ws, "O", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 14, 16);
                _ws.Cells["A" + (CurrRow + 1)].Row.Height += RowHeight;
                currentRowHeight += _ws.Cells["A" + (CurrRow + 1)].Row.Height;








                if (currentRowHeight + 865 > pageMaxRowHeight) {
                    CurrRow++;
                    _ws.HorizontalPageBreaks.Add(CurrRow);
                    currentRowHeight = 1575;

                    _ws.Cells["B" + (CurrRow + 1)].Value = " " + Lang.txtCompInfo;
                    FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 0, 51, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    _ws.Cells["A" + (CurrRow + 1)].Row.Height = _MainTitle_RowHeight;
                    currentRowHeight += _MainTitle_RowHeight;

                }

                CurrRow++;
                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtJobStatus;       //就業情況
                _ws.Cells["J" + (CurrRow + 1)].Value = (!string.IsNullOrEmpty(LstProfleAcctCompInfo[0].wWorkInfo)) ? EmployStatusOptLst.Options.Where(x => x.Key == LstProfleAcctCompInfo[0].wWorkInfo).FirstOrDefault().Title : Lang.txtNone;
                _ws.Cells["AA" + (CurrRow + 1)].Value = Lang.wPost;
                _ws.Cells["AP" + (CurrRow + 1)].Value = (LstProfleAcctCompInfo.Count > 0 && !string.IsNullOrEmpty(LstProfleAcctCompInfo[0].wPosition)) ? LstProfleAcctCompInfo[0].wPosition : Lang.txtNone;
                FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 8, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "J", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 9, 25);
                FormatFreeStyle(_ws, "AA", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 26, 40, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "AP", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 41, 51);
                _ws.Cells["A" + (CurrRow + 1)].Row.Height += RowHeight;
                currentRowHeight += _ws.Cells["A" + (CurrRow + 1)].Row.Height;








                if (currentRowHeight + 865 > pageMaxRowHeight) {
                    CurrRow++;
                    _ws.HorizontalPageBreaks.Add(CurrRow);
                    currentRowHeight = 1575;

                    _ws.Cells["B" + (CurrRow + 1)].Value = " " + Lang.txtCompInfo;
                    FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 0, 51, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    _ws.Cells["A" + (CurrRow + 1)].Row.Height = _MainTitle_RowHeight;
                    currentRowHeight += _MainTitle_RowHeight;

                }

                CurrRow++;
                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtListedCompany;       //上市公司
                _ws.Cells["J" + (CurrRow + 1)].Value = (LstProfleAcctCompInfo[0].wIsListed == 'Y') ? Lang.global_txtYes : Lang.global_txtNo;
                _ws.Cells["AA" + (CurrRow + 1)].Value = Lang.txtEstablishment;
                _ws.Cells["AP" + (CurrRow + 1)].Value = LstProfleAcctCompInfo[0].wEstablishment;
                FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "J", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 9, 25);
                FormatFreeStyle(_ws, "AA", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 26, 40, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "AP", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 41, 51);
                _ws.Cells["A" + (CurrRow + 1)].Row.Height += RowHeight;
                currentRowHeight += _ws.Cells["A" + (CurrRow + 1)].Row.Height;







                if (currentRowHeight + 865 > pageMaxRowHeight) {
                    CurrRow++;
                    _ws.HorizontalPageBreaks.Add(CurrRow);
                    currentRowHeight = 1575;

                    _ws.Cells["B" + (CurrRow + 1)].Value = " " + Lang.txtCompInfo;
                    FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 0, 51, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    _ws.Cells["A" + (CurrRow + 1)].Row.Height = _MainTitle_RowHeight;
                    currentRowHeight += _MainTitle_RowHeight;

                }
                CurrRow++;
                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtStockLicenseNo;       //上市編號
                _ws.Cells["J" + (CurrRow + 1)].Value = !string.IsNullOrEmpty(LstProfleAcctCompInfo[0].wListedNo) ? LstProfleAcctCompInfo[0].wListedNo : "-";
                _ws.Cells["AA" + (CurrRow + 1)].Value = Lang.txtEstablishmentYears;   //公司成立年資   

                int _year = 0;
                int.TryParse(LstProfleAcctCompInfo[0].wEstablishment, out _year);
                _year = DateTime.Today.Year - (_year <= 0 ? 0 : _year);
                _ws.Cells["AP" + (CurrRow + 1)].Value = _year;


                FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "J", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 9, 25);
                FormatFreeStyle(_ws, "AA", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 26, 40, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "AP", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 41, 51);
                _ws.Cells["A" + (CurrRow + 1)].Row.Height += RowHeight;
                currentRowHeight += _ws.Cells["A" + (CurrRow + 1)].Row.Height;







                if (currentRowHeight + 865 > pageMaxRowHeight) {
                    CurrRow++;
                    _ws.HorizontalPageBreaks.Add(CurrRow);
                    currentRowHeight = 1575;

                    _ws.Cells["B" + (CurrRow + 1)].Value = " " + Lang.txtCompInfo;
                    FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 0, 16, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    _ws.Cells["A" + (CurrRow + 1)].Row.Height = _MainTitle_RowHeight;
                    currentRowHeight += _MainTitle_RowHeight;

                }
                CurrRow++;
                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtScale;            //規模
                _ws.Cells["J" + (CurrRow + 1)].Value = (!string.IsNullOrEmpty(LstProfleAcctCompInfo[0].wCompScale)) ? (ScaleOptLst.Options.Where(x => x.Key == LstProfleAcctCompInfo[0].wCompScale).FirstOrDefault().Title) : "-";
                _ws.Cells["AA" + (CurrRow + 1)].Value = Lang.wFinancialStatus;   // 財務狀況
                _ws.Cells["AG" + (CurrRow + 1)].Value = "(" + Lang.txtFinancialValue + ")";
                _ws.Cells["AP" + (CurrRow + 1)].Value = (!string.IsNullOrEmpty(LstProfleAcctCompInfo[0].wCompAsset)) ? (TurnoverOptLst.Options.Where(x => x.Key == LstProfleAcctCompInfo[0].wCompAsset).FirstOrDefault().Title) : "-";
                FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "J", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 9, 25);
                FormatFreeStyle(_ws, "AA", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 26, 31, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "AG", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 230, HorizontalAlignmentStyle.Left, false, "", true, 32, 40, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "AP", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 41, 51);
                _ws.Cells["A" + (CurrRow + 1)].Row.Height += RowHeight;
                currentRowHeight += _ws.Cells["A" + (CurrRow + 1)].Row.Height;




                if (currentRowHeight + 865 > pageMaxRowHeight) {
                    CurrRow++;
                    _ws.HorizontalPageBreaks.Add(CurrRow);
                    currentRowHeight = 1575;

                    _ws.Cells["B" + (CurrRow + 1)].Value = " " + Lang.txtCompInfo;
                    FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 0, 51, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    _ws.Cells["A" + (CurrRow + 1)].Row.Height = _MainTitle_RowHeight;
                    currentRowHeight += _MainTitle_RowHeight;

                }
                CurrRow++;
                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.global_txtTypeCode;       // 類型
                _ws.Cells["J" + (CurrRow + 1)].Value = (!string.IsNullOrEmpty(LstProfleAcctCompInfo[0].wCompType)) ? (EnterpriseTypeOptLst.Options.Where(x => x.Key == LstProfleAcctCompInfo[0].wCompType).FirstOrDefault().Title) : "-";
                _ws.Cells["AA" + (CurrRow + 1)].Value = Lang.txtProofAssets;           // 資產證明

                _ws.Cells["AP" + (CurrRow + 1)].Value = (LstProfleAcctCompInfo[0].wHasAssetCert == 'Y') ? Lang.txtHas : Lang.txtNothing;

                FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "J", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 9, 25);
                FormatFreeStyle(_ws, "AA", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 26, 40, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "AP", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 41, 51);
                _ws.Cells["A" + (CurrRow + 1)].Row.Height += RowHeight;
                currentRowHeight += _ws.Cells["A" + (CurrRow + 1)].Row.Height;





                if (currentRowHeight + 865 > pageMaxRowHeight) {
                    CurrRow++;
                    _ws.HorizontalPageBreaks.Add(CurrRow);
                    currentRowHeight = 1575;

                    _ws.Cells["B" + (CurrRow + 1)].Value = " " + Lang.txtCompInfo;
                    FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 0, 51, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    _ws.Cells["A" + (CurrRow + 1)].Row.Height = _MainTitle_RowHeight;
                    currentRowHeight += _MainTitle_RowHeight;

                }

                CurrRow++;
                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtBusinessOperations;       //經營業務
                _ws.Cells["J" + (CurrRow + 1)].Value = (!string.IsNullOrEmpty(LstProfleAcctCompInfo[0].wBusiness)) ? BusinessOperationsOptLst.Options.Where(x => x.Key == LstProfleAcctCompInfo[0].wBusiness).FirstOrDefault().Title : "-";
                FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "J", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 9, 51);
                _ws.Cells["A" + (CurrRow + 1)].Row.Height += RowHeight;
                currentRowHeight += _ws.Cells["A" + (CurrRow + 1)].Row.Height;





                if (currentRowHeight + 865 > pageMaxRowHeight) {
                    CurrRow++;
                    _ws.HorizontalPageBreaks.Add(CurrRow);
                    currentRowHeight = 1575;

                    _ws.Cells["B" + (CurrRow + 1)].Value = " " + Lang.txtCompInfo;
                    FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 0, 51, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    _ws.Cells["A" + (CurrRow + 1)].Row.Height = _MainTitle_RowHeight;
                    currentRowHeight += _MainTitle_RowHeight;
                }

                CurrRow++;
                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtHeadquartersCompanyAddress;   //總部公司地址
                FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 51, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                _ws.Cells["A" + (CurrRow + 1)].Row.Height += RowHeight;
                currentRowHeight += _ws.Cells["A" + (CurrRow + 1)].Row.Height;





                if (currentRowHeight + 865 > pageMaxRowHeight) {
                    CurrRow++;
                    _ws.HorizontalPageBreaks.Add(CurrRow);
                    currentRowHeight = 1575;

                    _ws.Cells["B" + (CurrRow + 1)].Value = " " + Lang.txtCompInfo;
                    FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 0, 51, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    _ws.Cells["A" + (CurrRow + 1)].Row.Height = _MainTitle_RowHeight;
                    currentRowHeight += _MainTitle_RowHeight;
                }

                CurrRow++;
                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wCountry;
                _ws.Cells["J" + (CurrRow + 1)].Value = (!string.IsNullOrEmpty(LstProfleAcctCompInfo[0].wNationalityName)) ? LstProfleAcctCompInfo[0].wNationalityName : "-";
                _ws.Cells["AA" + (CurrRow + 1)].Value = Lang.txtProvince_County_City;           // 省/縣/市
                string _Province_County_City = "";

                _Province_County_City = !string.IsNullOrEmpty(LstProfleAcctCompInfo[0].wProvinceCName) ? LstProfleAcctCompInfo[0].wNationalityName : "";
                _Province_County_City += ((!string.IsNullOrEmpty(LstProfleAcctCompInfo[0].wProvinceCName) && !string.IsNullOrEmpty(LstProfleAcctCompInfo[0].wCityCName)) ? "/" : "")
                                        + (!string.IsNullOrEmpty(LstProfleAcctCompInfo[0].wCityCName) ? LstProfleAcctCompInfo[0].wCityCName : "");
                _Province_County_City += ((!string.IsNullOrEmpty(LstProfleAcctCompInfo[0].wCityCName) && !string.IsNullOrEmpty(LstProfleAcctCompInfo[0].wCountryCName)) ? "/" : "")
                                       + (!string.IsNullOrEmpty(LstProfleAcctCompInfo[0].wCountryCName) ? LstProfleAcctCompInfo[0].wCountryCName : "");

                _ws.Cells["AP" + (CurrRow + 1)].Value = !string.IsNullOrEmpty(_Province_County_City) ? _Province_County_City : "-";
                FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 6);
                FormatFreeStyle(_ws, "J", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 9, 25);
                FormatFreeStyle(_ws, "AA", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 26, 40);
                FormatFreeStyle(_ws, "AP", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 41, 51);
                _ws.Cells["A" + (CurrRow + 1)].Row.Height += RowHeight;
                currentRowHeight += _ws.Cells["A" + (CurrRow + 1)].Row.Height;






                if (currentRowHeight + 865 > pageMaxRowHeight) {
                    CurrRow++;
                    _ws.HorizontalPageBreaks.Add(CurrRow);
                    currentRowHeight = 1575;

                    _ws.Cells["B" + (CurrRow + 1)].Value = " " + Lang.txtCompInfo;
                    FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 0, 51, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    _ws.Cells["A" + (CurrRow + 1)].Row.Height = _MainTitle_RowHeight;
                    currentRowHeight += _MainTitle_RowHeight;
                }

                CurrRow++;
                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtStreetName;      // 街道名稱
                _ws.Cells["J" + (CurrRow + 1)].Value = (!string.IsNullOrEmpty(LstProfleAcctCompInfo[0].wStreetCode)) ? LstProfleAcctCompInfo[0].wStreetCode : "-";
                _ws.Cells["AA" + (CurrRow + 1)].Value = Lang.txtZipNo;           // 郵政編碼
                _ws.Cells["AP" + (CurrRow + 1)].Value = (!string.IsNullOrEmpty(LstProfleAcctCompInfo[0].wPostCode)) ? LstProfleAcctCompInfo[0].wPostCode : "-";

                FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 6);
                FormatFreeStyle(_ws, "J", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 9, 25);
                FormatFreeStyle(_ws, "AA", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 26, 40);
                FormatFreeStyle(_ws, "AP", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 41, 51);
                _ws.Cells["A" + (CurrRow + 1)].Row.Height += RowHeight;
                currentRowHeight += _ws.Cells["A" + (CurrRow + 1)].Row.Height;





                if (currentRowHeight + 865 > pageMaxRowHeight) {
                    CurrRow++;
                    _ws.HorizontalPageBreaks.Add(CurrRow);
                    currentRowHeight = 1575;

                    _ws.Cells["B" + (CurrRow + 1)].Value = " " + Lang.txtCompInfo;
                    FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 0, 51, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    _ws.Cells["A" + (CurrRow + 1)].Row.Height = _MainTitle_RowHeight;
                    currentRowHeight += _MainTitle_RowHeight;
                }
                CurrRow++;
                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtDoorNum;          // 門牌編號
                _ws.Cells["J" + (CurrRow + 1)].Value = (!string.IsNullOrEmpty(LstProfleAcctCompInfo[0].wHouse)) ? LstProfleAcctCompInfo[0].wHouse : "-";
                _ws.Cells["AA" + (CurrRow + 1)].Value = Lang.wBuilding;           // 大廈名稱
                _ws.Cells["AP" + (CurrRow + 1)].Value = (!string.IsNullOrEmpty(LstProfleAcctCompInfo[0].wBuilding)) ? LstProfleAcctCompInfo[0].wBuilding : "-";

                FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 6);
                FormatFreeStyle(_ws, "J", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 9, 25);
                FormatFreeStyle(_ws, "AA", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 26, 40);
                FormatFreeStyle(_ws, "AP", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 41, 51);
                _ws.Cells["A" + (CurrRow + 1)].Row.Height += RowHeight;
                currentRowHeight += _ws.Cells["A" + (CurrRow + 1)].Row.Height;






                if (currentRowHeight + 865 > pageMaxRowHeight) {
                    CurrRow++;
                    _ws.HorizontalPageBreaks.Add(CurrRow);
                    currentRowHeight = 1575;

                    _ws.Cells["B" + (CurrRow + 1)].Value = " " + Lang.txtCompInfo;
                    FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 0, 51, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    _ws.Cells["A" + (CurrRow + 1)].Row.Height = _MainTitle_RowHeight;
                    currentRowHeight += _MainTitle_RowHeight;
                }
                CurrRow++;
                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wFloor;               // 樓層
                _ws.Cells["J" + (CurrRow + 1)].Value = (!string.IsNullOrEmpty(LstProfleAcctCompInfo[0].wFloor)) ? LstProfleAcctCompInfo[0].wFloor : "-";
                _ws.Cells["AA" + (CurrRow + 1)].Value = Lang.txtBlockNo;           // 樓座
                _ws.Cells["AP" + (CurrRow + 1)].Value = (!string.IsNullOrEmpty(LstProfleAcctCompInfo[0].wBlock)) ? LstProfleAcctCompInfo[0].wBlock : "-";
                FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 6);
                FormatFreeStyle(_ws, "J", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 9, 25);
                FormatFreeStyle(_ws, "AA", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 26, 40);
                FormatFreeStyle(_ws, "AP", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 41, 51);
                _ws.Cells["A" + (CurrRow + 1)].Row.Height += RowHeight;
                currentRowHeight += _ws.Cells["A" + (CurrRow + 1)].Row.Height;
                CurrRow++;
            } else {

                CurrRow++;
                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtNoRelativeData;
                FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 51);
                CurrRow++;
            }

            #endregion


            if (currentRowHeight + 12440 > pageMaxRowHeight) {
                /* check Row Height  
                 * Section 博彩產品 + 投訴/需求  12440
                 */
                _ws.HorizontalPageBreaks.Add(CurrRow);
                currentRowHeight = 1575 + 12440;

            } else {
                currentRowHeight += 12440;
            }
            // 博彩產品
            #region 博彩產品

            Color _LightBox_Hdr_TextColor_On = Color.FromArgb(55, 55, 55);
            Color _LightBox_TextColor_On = Color.FromArgb(43, 43, 43);
            Color _LightBox_TextColor_Off = Color.FromArgb(216, 216, 216);
            Color _LightBox_TextColor = _LightBox_TextColor_Off;

            Color _LightBox_TitleColor_On = Color.FromArgb(160, 231, 90);
            Color _LightBox_TitleColor_Off = Color.FromArgb(239, 239, 239);
            Color _LightBox_TitleColor = _LightBox_TitleColor_Off;

            Color _LightBox_OutideColor_On = Color.FromArgb(216, 216, 216);
            Color _LightBox_OutideColor_Off = Color.FromArgb(216, 216, 216);
            Color _LightBox_OutideColor = _LightBox_OutideColor_Off;

            int _LightBox_RowNo = 0;
            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtGamingProduct;
            FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 0, 51, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            _ws.Cells["A" + (CurrRow + 1)].Row.Height = _MainTitle_RowHeight;

            CurrRow += 2;

            _ws.Cells["A" + (CurrRow + 1)].Row.Height = _ws.Cells["A" + (CurrRow + 1)].Row.Height - 100;

            //Keep Row No. for Next update
            _LightBox_RowNo = CurrRow;

            // Status
            #region Status

            string[] _typeNameLst = new string[] { "A", "B", Lang.txtShort_Telb, Lang.global_txtShortenOperation, "E" };
            string[] _typeCodeLst = new string[] { "A", "B", "T", "Y", "E" };

            // string[] _locationLst = new string[] { "macau", "philippines", "australia", "vietnam", "korea", "cambodia", "foreign" };
            int _cnt = 0;
            string _currCode = "CNY";
            int _height = 200;

            foreach (string _type in _typeNameLst) {
                CurrRow++;
                _ws.Cells["B" + (CurrRow + 1)].Value = _type;
                _ws.Cells["D" + (CurrRow + 1)].Value = _currCode;

                // Location Header
                // Macau
                if (LstGamingProduct.Count() > 0 && LstGamingProduct.Where(q => q.wType == _typeCodeLst[_cnt] && q.wLocation == "macau" && q.wHasValue == "Y").Count() > 0) {
                    _LightBox_TitleColor = _LightBox_TitleColor_On;
                    _LightBox_TextColor = _LightBox_TextColor_On;
                    _LightBox_OutideColor = _LightBox_OutideColor_On;
                } else {
                    _LightBox_TitleColor = _LightBox_TitleColor_Off;
                    _LightBox_TextColor = _LightBox_TextColor_Off;
                    _LightBox_OutideColor = _LightBox_OutideColor_Off;
                }
                FormatFreeStyle(_ws, "B", CurrRow, _LightBox_TitleColor, _LightBox_OutideColor, _LightBox_TextColor, 500, HorizontalAlignmentStyle.Center, false, "", true, 1, 2, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.None);


                if (LstGamingProduct.Count() > 0 && LstGamingProduct.Where(q => q.wType == _typeCodeLst[_cnt] && q.wLocation == "macau" && q.wHasCNY == "Y").Count() > 0) {
                    _LightBox_TitleColor = _LightBox_TitleColor_On;
                    _LightBox_TextColor = _LightBox_TextColor_On;
                    _LightBox_OutideColor = _LightBox_OutideColor_On;
                } else {
                    _LightBox_TitleColor = _LightBox_TitleColor_Off;
                    _LightBox_TextColor = _LightBox_TextColor_Off;
                    _LightBox_OutideColor = _LightBox_OutideColor_Off;
                }
                FormatFreeStyle(_ws, "D", CurrRow, _LightBox_TitleColor, _LightBox_OutideColor, _LightBox_TextColor, 450, HorizontalAlignmentStyle.Center, false, "", true, 3, 4, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Left);


                //philippines
                _ws.Cells["G" + (CurrRow + 1)].Value = _type;
                _ws.Cells["K" + (CurrRow + 1)].Value = _currCode;

                if (LstGamingProduct.Count() > 0 && LstGamingProduct.Where(q => q.wType == _typeCodeLst[_cnt] && q.wLocation == "philippines" && q.wHasValue == "Y").Count() > 0) {
                    _LightBox_TitleColor = _LightBox_TitleColor_On;
                    _LightBox_TextColor = _LightBox_TextColor_On;
                    _LightBox_OutideColor = _LightBox_OutideColor_On;
                } else {
                    _LightBox_TitleColor = _LightBox_TitleColor_Off;
                    _LightBox_TextColor = _LightBox_TextColor_Off;
                    _LightBox_OutideColor = _LightBox_OutideColor_Off;
                }
                FormatFreeStyle(_ws, "G", CurrRow, _LightBox_TitleColor, _LightBox_OutideColor, _LightBox_TextColor, 500, HorizontalAlignmentStyle.Center, false, "", true, 6, 9, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.None);
                _ws.Cells["A" + (CurrRow + 1)].Row.Height += _height;

                if (LstGamingProduct.Count() > 0 && LstGamingProduct.Where(q => q.wType == _typeCodeLst[_cnt] && q.wLocation == "philippines" && q.wHasCNY == "Y").Count() > 0) {
                    _LightBox_TitleColor = _LightBox_TitleColor_On;
                    _LightBox_TextColor = _LightBox_TextColor_On;
                    _LightBox_OutideColor = _LightBox_OutideColor_On;
                } else {
                    _LightBox_TitleColor = _LightBox_TitleColor_Off;
                    _LightBox_TextColor = _LightBox_TextColor_Off;
                    _LightBox_OutideColor = _LightBox_OutideColor_Off;
                }
                FormatFreeStyle(_ws, "K", CurrRow, _LightBox_TitleColor, _LightBox_OutideColor, _LightBox_TextColor, 450, HorizontalAlignmentStyle.Center, false, "", true, 10, 11, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Left);


                //australia
                _ws.Cells["N" + (CurrRow + 1)].Value = _type;
                _ws.Cells["Q" + (CurrRow + 1)].Value = _currCode;
                if (LstGamingProduct.Count() > 0 && LstGamingProduct.Where(q => q.wType == _typeCodeLst[_cnt] && q.wLocation == "australia" && q.wHasValue == "Y").Count() > 0) {
                    _LightBox_TitleColor = _LightBox_TitleColor_On;
                    _LightBox_TextColor = _LightBox_TextColor_On;
                    _LightBox_OutideColor = _LightBox_OutideColor_On;
                } else {
                    _LightBox_TitleColor = _LightBox_TitleColor_Off;
                    _LightBox_TextColor = _LightBox_TextColor_Off;
                    _LightBox_OutideColor = _LightBox_OutideColor_Off;
                }
                FormatFreeStyle(_ws, "N", CurrRow, _LightBox_TitleColor, _LightBox_OutideColor, _LightBox_TextColor, 500, HorizontalAlignmentStyle.Center, false, "", true, 13, 15, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.None);
                _ws.Cells["A" + (CurrRow + 1)].Row.Height += _height;

                if (LstGamingProduct.Count() > 0 && LstGamingProduct.Where(q => q.wType == _typeCodeLst[_cnt] && q.wLocation == "australia" && q.wHasCNY == "Y").Count() > 0) {
                    _LightBox_TitleColor = _LightBox_TitleColor_On;
                    _LightBox_TextColor = _LightBox_TextColor_On;
                    _LightBox_OutideColor = _LightBox_OutideColor_On;
                } else {
                    _LightBox_TitleColor = _LightBox_TitleColor_Off;
                    _LightBox_TextColor = _LightBox_TextColor_Off;
                    _LightBox_OutideColor = _LightBox_OutideColor_Off;
                }
                FormatFreeStyle(_ws, "Q", CurrRow, _LightBox_TitleColor, _LightBox_OutideColor, _LightBox_TextColor, 450, HorizontalAlignmentStyle.Center, false, "", true, 16, 18, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Left);
                _ws.Cells["A" + (CurrRow + 1)].Row.Height += _height;

                //vietnam
                _ws.Cells["W" + (CurrRow + 1)].Value = _type;
                _ws.Cells["Y" + (CurrRow + 1)].Value = _currCode;
                if (LstGamingProduct.Count() > 0 && LstGamingProduct.Where(q => q.wType == _typeCodeLst[_cnt] && q.wLocation == "vietnam" && q.wHasValue == "Y").Count() > 0) {
                    _LightBox_TitleColor = _LightBox_TitleColor_On;
                    _LightBox_TextColor = _LightBox_TextColor_On;
                    _LightBox_OutideColor = _LightBox_OutideColor_On;
                } else {
                    _LightBox_TitleColor = _LightBox_TitleColor_Off;
                    _LightBox_TextColor = _LightBox_TextColor_Off;
                    _LightBox_OutideColor = _LightBox_OutideColor_Off;
                }
                FormatFreeStyle(_ws, "W", CurrRow, _LightBox_TitleColor, _LightBox_OutideColor, _LightBox_TextColor, 500, HorizontalAlignmentStyle.Center, false, "", true, 22, 23, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.None);

                if (LstGamingProduct.Count() > 0 && LstGamingProduct.Where(q => q.wType == _typeCodeLst[_cnt] && q.wLocation == "vietnam" && q.wHasCNY == "Y").Count() > 0) {
                    _LightBox_TitleColor = _LightBox_TitleColor_On;
                    _LightBox_TextColor = _LightBox_TextColor_On;
                    _LightBox_OutideColor = _LightBox_OutideColor_On;
                } else {
                    _LightBox_TitleColor = _LightBox_TitleColor_Off;
                    _LightBox_TextColor = _LightBox_TextColor_Off;
                    _LightBox_OutideColor = _LightBox_OutideColor_Off;
                }
                FormatFreeStyle(_ws, "Y", CurrRow, _LightBox_TitleColor, _LightBox_OutideColor, _LightBox_TextColor, 450, HorizontalAlignmentStyle.Center, false, "", true, 24, 27, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Left);



                //korea
                _ws.Cells["AD" + (CurrRow + 1)].Value = _type;
                _ws.Cells["AF" + (CurrRow + 1)].Value = _currCode;
                if (LstGamingProduct.Count() > 0 && LstGamingProduct.Where(q => q.wType == _typeCodeLst[_cnt] && q.wLocation == "korea" && q.wHasValue == "Y").Count() > 0) {
                    _LightBox_TitleColor = _LightBox_TitleColor_On;
                    _LightBox_TextColor = _LightBox_TextColor_On;
                    _LightBox_OutideColor = _LightBox_OutideColor_On;
                } else {
                    _LightBox_TitleColor = _LightBox_TitleColor_Off;
                    _LightBox_TextColor = _LightBox_TextColor_Off;
                    _LightBox_OutideColor = _LightBox_OutideColor_Off;
                }
                FormatFreeStyle(_ws, "AD", CurrRow, _LightBox_TitleColor, _LightBox_OutideColor, _LightBox_TextColor, 450, HorizontalAlignmentStyle.Center, false, "", true, 29, 30, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.None);

                if (LstGamingProduct.Count() > 0 && LstGamingProduct.Where(q => q.wType == _typeCodeLst[_cnt] && q.wLocation == "korea" && q.wHasCNY == "Y").Count() > 0) {
                    _LightBox_TitleColor = _LightBox_TitleColor_On;
                    _LightBox_TextColor = _LightBox_TextColor_On;
                    _LightBox_OutideColor = _LightBox_OutideColor_On;
                } else {
                    _LightBox_TitleColor = _LightBox_TitleColor_Off;
                    _LightBox_TextColor = _LightBox_TextColor_Off;
                    _LightBox_OutideColor = _LightBox_OutideColor_Off;
                }
                FormatFreeStyle(_ws, "AF", CurrRow, _LightBox_TitleColor, _LightBox_OutideColor, _LightBox_TextColor, 450, HorizontalAlignmentStyle.Center, false, "", true, 31, 35, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Left);


                //cambodia

                _ws.Cells["AL" + (CurrRow + 1)].Value = _type;
                _ws.Cells["AN" + (CurrRow + 1)].Value = _currCode;
                if (LstGamingProduct.Count() > 0 && LstGamingProduct.Where(q => q.wType == _typeCodeLst[_cnt] && q.wLocation == "cambodia" && q.wHasValue == "Y").Count() > 0) {
                    _LightBox_TitleColor = _LightBox_TitleColor_On;
                    _LightBox_TextColor = _LightBox_TextColor_On;
                    _LightBox_OutideColor = _LightBox_OutideColor_On;
                } else {
                    _LightBox_TitleColor = _LightBox_TitleColor_Off;
                    _LightBox_TextColor = _LightBox_TextColor_Off;
                    _LightBox_OutideColor = _LightBox_OutideColor_Off;
                }
                FormatFreeStyle(_ws, "AL", CurrRow, _LightBox_TitleColor, _LightBox_OutideColor, _LightBox_TextColor, 500, HorizontalAlignmentStyle.Center, false, "", true, 37, 38, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.None);

                if (LstGamingProduct.Count() > 0 && LstGamingProduct.Where(q => q.wType == _typeCodeLst[_cnt] && q.wLocation == "cambodia" && q.wHasCNY == "Y").Count() > 0) {
                    _LightBox_TitleColor = _LightBox_TitleColor_On;
                    _LightBox_TextColor = _LightBox_TextColor_On;
                    _LightBox_OutideColor = _LightBox_OutideColor_On;
                } else {
                    _LightBox_TitleColor = _LightBox_TitleColor_Off;
                    _LightBox_TextColor = _LightBox_TextColor_Off;
                    _LightBox_OutideColor = _LightBox_OutideColor_Off;
                }
                FormatFreeStyle(_ws, "AN", CurrRow, _LightBox_TitleColor, _LightBox_OutideColor, _LightBox_TextColor, 450, HorizontalAlignmentStyle.Center, false, "", true, 39, 42, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Left);

                //foreign
                _ws.Cells["AS" + (CurrRow + 1)].Value = _type;
                _ws.Cells["AW" + (CurrRow + 1)].Value = _currCode;
                if (LstGamingProduct.Count() > 0 && LstGamingProduct.Where(q => q.wType == _typeCodeLst[_cnt] && q.wLocation == "foreign" && q.wHasValue == "Y").Count() > 0) {
                    _LightBox_TitleColor = _LightBox_TitleColor_On;
                    _LightBox_TextColor = _LightBox_TextColor_On;
                    _LightBox_OutideColor = _LightBox_OutideColor_On;
                } else {
                    _LightBox_TitleColor = _LightBox_TitleColor_Off;
                    _LightBox_TextColor = _LightBox_TextColor_Off;
                    _LightBox_OutideColor = _LightBox_OutideColor_Off;
                }
                FormatFreeStyle(_ws, "AS", CurrRow, _LightBox_TitleColor, _LightBox_OutideColor, _LightBox_TextColor, 500, HorizontalAlignmentStyle.Center, false, "", true, 44, 47, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.None);

                if (LstGamingProduct.Count() > 0 && LstGamingProduct.Where(q => q.wType == _typeCodeLst[_cnt] && q.wLocation == "foreign" && q.wHasCNY == "Y").Count() > 0) {
                    _LightBox_TitleColor = _LightBox_TitleColor_On;
                    _LightBox_TextColor = _LightBox_TextColor_On;
                    _LightBox_OutideColor = _LightBox_OutideColor_On;
                } else {
                    _LightBox_TitleColor = _LightBox_TitleColor_Off;
                    _LightBox_TextColor = _LightBox_TextColor_Off;
                    _LightBox_OutideColor = _LightBox_OutideColor_Off;
                }
                FormatFreeStyle(_ws, "AW", CurrRow, _LightBox_TitleColor, _LightBox_OutideColor, _LightBox_TextColor, 450, HorizontalAlignmentStyle.Center, false, "", true, 48, 50, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Left);

                _ws.Cells["A" + (CurrRow + 1)].Row.Height += _height;
                _cnt++;
            }

            //Update it back 

            _ws.Cells["A" + (_LightBox_RowNo + 1)].Row.Height = _ws.Cells["A" + (_LightBox_RowNo + 1)].Row.Height + 800;
            _ws.Cells["B" + (_LightBox_RowNo + 1)].Value = Lang.txtMacau;
            _ws.Cells["G" + (_LightBox_RowNo + 1)].Value = Lang.txtManila;
            _ws.Cells["N" + (_LightBox_RowNo + 1)].Value = Lang.txtAustralia;
            _ws.Cells["W" + (_LightBox_RowNo + 1)].Value = Lang.txtVietnam;
            _ws.Cells["AD" + (_LightBox_RowNo + 1)].Value = Lang.txtKorea;
            _ws.Cells["AL" + (_LightBox_RowNo + 1)].Value = Lang.txtCambodia;
            _ws.Cells["AS" + (_LightBox_RowNo + 1)].Value = Lang.txtForeignPoint;

            if (LstGamingProduct.Count() > 0 && LstGamingProduct.Where(q => q.wLocation == "macau" && (q.wHasValue == "Y" || q.wHasCNY == "Y")).Count() > 0) {
                _LightBox_TitleColor = _LightBox_TitleColor_On;
                _LightBox_TextColor = _LightBox_Hdr_TextColor_On;
                _LightBox_OutideColor = _LightBox_OutideColor_On;
            } else {
                _LightBox_TitleColor = _LightBox_TitleColor_Off;
                _LightBox_TextColor = _LightBox_TextColor_Off;
                _LightBox_OutideColor = _LightBox_OutideColor_Off;
            }
            FormatFreeStyle(_ws, "B", _LightBox_RowNo, _LightBox_TitleColor, _LightBox_OutideColor, _LightBox_TextColor, 500, HorizontalAlignmentStyle.Center, false, "", true, 1, 4, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight, MultipleBorders.Bottom);

            if (LstGamingProduct.Count() > 0 && LstGamingProduct.Where(q => q.wLocation == "philippines" && (q.wHasValue == "Y" || q.wHasCNY == "Y")).Count() > 0) {
                _LightBox_TitleColor = _LightBox_TitleColor_On;
                _LightBox_TextColor = _LightBox_Hdr_TextColor_On;
                _LightBox_OutideColor = _LightBox_OutideColor_On;
            } else {
                _LightBox_TitleColor = _LightBox_TitleColor_Off;
                _LightBox_TextColor = _LightBox_TextColor_Off;
                _LightBox_OutideColor = _LightBox_OutideColor_Off;
            }
            FormatFreeStyle(_ws, "G", _LightBox_RowNo, _LightBox_TitleColor, _LightBox_OutideColor, _LightBox_TextColor, 500, HorizontalAlignmentStyle.Center, false, "", true, 6, 11, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight, MultipleBorders.Bottom);

            if (LstGamingProduct.Count() > 0 && LstGamingProduct.Where(q => q.wLocation == "australia" && (q.wHasValue == "Y" || q.wHasCNY == "Y")).Count() > 0) {
                _LightBox_TitleColor = _LightBox_TitleColor_On;
                _LightBox_TextColor = _LightBox_Hdr_TextColor_On;
                _LightBox_OutideColor = _LightBox_OutideColor_On;
            } else {
                _LightBox_TitleColor = _LightBox_TitleColor_Off;
                _LightBox_TextColor = _LightBox_TextColor_Off;
                _LightBox_OutideColor = _LightBox_OutideColor_Off;
            }

            FormatFreeStyle(_ws, "N", _LightBox_RowNo, _LightBox_TitleColor, _LightBox_OutideColor, _LightBox_TextColor, 500, HorizontalAlignmentStyle.Center, false, "", true, 13, 18, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight, MultipleBorders.Bottom);

            if (LstGamingProduct.Count() > 0 && LstGamingProduct.Where(q => q.wLocation == "vietnam" && (q.wHasValue == "Y" || q.wHasCNY == "Y")).Count() > 0) {
                _LightBox_TitleColor = _LightBox_TitleColor_On;
                _LightBox_TextColor = _LightBox_Hdr_TextColor_On;
                _LightBox_OutideColor = _LightBox_OutideColor_On;
            } else {
                _LightBox_TitleColor = _LightBox_TitleColor_Off;
                _LightBox_TextColor = _LightBox_TextColor_Off;
                _LightBox_OutideColor = _LightBox_OutideColor_Off;
            }
            FormatFreeStyle(_ws, "W", _LightBox_RowNo, _LightBox_TitleColor, _LightBox_OutideColor, _LightBox_TextColor, 500, HorizontalAlignmentStyle.Center, false, "", true, 22, 27, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight, MultipleBorders.Bottom);

            if (LstGamingProduct.Count() > 0 && LstGamingProduct.Where(q => q.wLocation == "korea" && (q.wHasValue == "Y" || q.wHasCNY == "Y")).Count() > 0) {
                _LightBox_TitleColor = _LightBox_TitleColor_On;
                _LightBox_TextColor = _LightBox_Hdr_TextColor_On;
                _LightBox_OutideColor = _LightBox_OutideColor_On;
            } else {
                _LightBox_TitleColor = _LightBox_TitleColor_Off;
                _LightBox_TextColor = _LightBox_TextColor_Off;
                _LightBox_OutideColor = _LightBox_OutideColor_Off;
            }
            FormatFreeStyle(_ws, "AD", _LightBox_RowNo, _LightBox_TitleColor, _LightBox_OutideColor, _LightBox_TextColor, 500, HorizontalAlignmentStyle.Center, false, "", true, 29, 35, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight, MultipleBorders.Bottom);

            if (LstGamingProduct.Count() > 0 && LstGamingProduct.Where(q => q.wLocation == "cambodia" && (q.wHasValue == "Y" || q.wHasCNY == "Y")).Count() > 0) {
                _LightBox_TitleColor = _LightBox_TitleColor_On;
                _LightBox_TextColor = _LightBox_Hdr_TextColor_On;
                _LightBox_OutideColor = _LightBox_OutideColor_On;
            } else {
                _LightBox_TitleColor = _LightBox_TitleColor_Off;
                _LightBox_TextColor = _LightBox_TextColor_Off;
                _LightBox_OutideColor = _LightBox_OutideColor_Off;
            }
            FormatFreeStyle(_ws, "AL", _LightBox_RowNo, _LightBox_TitleColor, _LightBox_OutideColor, _LightBox_TextColor, 500, HorizontalAlignmentStyle.Center, false, "", true, 37, 42, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight, MultipleBorders.Bottom);

            if (LstGamingProduct.Count() > 0 && LstGamingProduct.Where(q => q.wLocation == "foreign" && (q.wHasValue == "Y" || q.wHasCNY == "Y")).Count() > 0) {
                _LightBox_TitleColor = _LightBox_TitleColor_On;
                _LightBox_TextColor = _LightBox_Hdr_TextColor_On;
                _LightBox_OutideColor = _LightBox_OutideColor_On;
            } else {
                _LightBox_TitleColor = _LightBox_TitleColor_Off;
                _LightBox_TextColor = _LightBox_TextColor_Off;
                _LightBox_OutideColor = _LightBox_OutideColor_Off;
            }
            FormatFreeStyle(_ws, "AS", _LightBox_RowNo, _LightBox_TitleColor, _LightBox_OutideColor, _LightBox_TextColor, 500, HorizontalAlignmentStyle.Center, false, "", true, 44, 50, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight, MultipleBorders.Bottom);

            //   _ws.Cells["A" + (_LightBox_RowNo + 1)].Row.Height += _height;

            #endregion

            CurrRow++;


            #endregion


            // 投訴/需求
            #region 投訴/需求
            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtComplain_Request;
            FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 0, 51, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            _ws.Cells["A" + (CurrRow + 1)].Row.Height = _MainTitle_RowHeight;

            CurrRow += 2;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtUntreatedComplaint + ":";       //未完成的投訴
            _ws.Cells["M" + (CurrRow + 1)].Value = (LstCountInfo.Count > 0) ? LstCountInfo.Where(q => q.wType == "COMPLAINT").Select(s => s.wCnt).FirstOrDefault() : 0;
            _ws.Cells["AF" + (CurrRow + 1)].Value = Lang.txtUntreatedAdvice + ":";
            _ws.Cells["AK" + (CurrRow + 1)].Value = (LstCountInfo.Count > 0) ? LstCountInfo.Where(q => q.wType == "ADVICE").Select(s => s.wCnt).FirstOrDefault() : 0;

            FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 500, HorizontalAlignmentStyle.Right, false, "", true, 1, 9, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "M", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 10, 18);
            FormatFreeStyle(_ws, "AF", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 500, HorizontalAlignmentStyle.Right, false, "", true, 19, 35, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "AK", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 36, 51);

            _ws.Cells["A" + (CurrRow + 1)].Row.Height = _MainTitle_RowHeight;
            CurrRow++;
            #endregion


            if (currentRowHeight + 1425 + 1425 + 1500 + 2075 > pageMaxRowHeight) {
                /* check Row Height  
                *  過往博彩經驗歷史Title  1425
                *  營運經驗Title 1425
                *  Column   1500
                *  fist row of record 2075
                */
                _ws.HorizontalPageBreaks.Add(CurrRow);
                currentRowHeight = 1575;

            }
            // 過往博彩經驗歷史
            #region 過往博彩經驗歷史

            CurrRow++;
            _ws.Cells["C" + (CurrRow + 1)].Value = Lang.txtGamingHistory;
            _ws.Cells["AX" + (CurrRow + 1)].Value = Lang.txtIntermediaryGamingYears + " " +
                        ((LstMDInfo.Count() > 0 && !string.IsNullOrEmpty(LstMDInfo.Select(s => s.wAgentExperience).FirstOrDefault())) ?
                                IntermediaryGamingYearsOptLst.Options.Where(q => q.Key == LstMDInfo.Select(s => s.wAgentExperience).FirstOrDefault()).Select(s => s.Title).FirstOrDefault() : ("[" + Lang.txtNoRelativeData + "]")) + " ";
            FormatFreeStyle(_ws, "A", CurrRow, _SubMainTitleColor, _SubMainTitleColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 0, 1, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "C", CurrRow, _SubMainTitleColor, _SubMainTitleColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 2, 16, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "AX", CurrRow, _SubMainTitleColor, _SubMainTitleColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Right, false, "", true, 17, 51, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            _ws.Cells["A" + (CurrRow + 1)].Row.Height = _MainTitle_RowHeight;
            currentRowHeight += _ws.Cells["A" + (CurrRow + 1)].Row.Height;
            #endregion

            //營運經驗
            #region 營運經驗

            CurrRow++;
            _ws.Cells["C" + (CurrRow + 1)].Value = Lang.txtOperateExp;
            FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", false, 0, 1, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "C", CurrRow, _SubTitleColor, _SubTitleColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 1, 51, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            _ws.Cells["A" + (CurrRow + 1)].Row.Height = _MainTitle_RowHeight;
            currentRowHeight += _ws.Cells["A" + (CurrRow + 1)].Row.Height;

            CurrRow++;
            _ws.Cells["C" + (CurrRow + 1)].Value = Lang.wTime;
            _ws.Cells["I" + (CurrRow + 1)].Value = Lang.txtCasino;
            _ws.Cells["R" + (CurrRow + 1)].Value = Lang.txtAgentNameAndCode;
            _ws.Cells["AB" + (CurrRow + 1)].Value = Lang.txtHighestOperate + Environment.NewLine + Lang.global_txtAmount10k;
            _ws.Cells["AM" + (CurrRow + 1)].Value = Lang.txtAvgOperate + Environment.NewLine + Lang.global_txtAmount10k;
            _ws.Cells["AV" + (CurrRow + 1)].Value = Lang.wCurrCode;

            FormatFreeStyle(_ws, "A", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 0, 1, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "C", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 2, 7, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "I", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 8, 16, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "R", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 17, 26, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "AB", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 27, 34, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "AM", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 35, 46, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "AV", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 47, 48, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "AX", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 49, 51, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            _ws.Cells["A" + (CurrRow + 1)].Row.Height = 1500;
            currentRowHeight += _ws.Cells["A" + (CurrRow + 1)].Row.Height;
            _ws.Cells["BB" + (CurrRow + 1)].Value = currentRowHeight;


            // Loop Data

            if (LstProfileHistory.Where(q => q.wCategory == "OPERATE").Count() > 0) {


                foreach (GetRptMDV4EAgentMDOtherInfoResult _rc in LstProfileHistory.Where(q => q.wCategory == "OPERATE").ToList().OrderBy(s => s.wSeq)) {

                    if ((currentRowHeight + 2075) > pageMaxRowHeight) {
                        CurrRow++;
                        _ws.HorizontalPageBreaks.Add(CurrRow);

                        currentRowHeight = 1575;
                        _ws.Cells["C" + (CurrRow + 1)].Value = Lang.txtOperateExp;
                        FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", false, 0, 1, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                        FormatFreeStyle(_ws, "C", CurrRow, _SubTitleColor, _SubTitleColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 1, 51, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                        _ws.Cells["A" + (CurrRow + 1)].Row.Height = _MainTitle_RowHeight;
                        currentRowHeight += _ws.Cells["A" + (CurrRow + 1)].Row.Height;


                        CurrRow++;
                        _ws.Cells["C" + (CurrRow + 1)].Value = Lang.wTime;
                        _ws.Cells["I" + (CurrRow + 1)].Value = Lang.txtCasino;
                        _ws.Cells["R" + (CurrRow + 1)].Value = Lang.txtAgentNameAndCode;
                        _ws.Cells["AB" + (CurrRow + 1)].Value = Lang.txtHighestOperate + Environment.NewLine + Lang.global_txtAmount10k;
                        _ws.Cells["AM" + (CurrRow + 1)].Value = Lang.txtAvgOperate + Environment.NewLine + Lang.global_txtAmount10k;
                        _ws.Cells["AV" + (CurrRow + 1)].Value = Lang.wCurrCode;

                        FormatFreeStyle(_ws, "A", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 0, 1, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                        FormatFreeStyle(_ws, "C", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 2, 7, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                        FormatFreeStyle(_ws, "I", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 8, 16, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                        FormatFreeStyle(_ws, "R", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 17, 26, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                        FormatFreeStyle(_ws, "AB", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 27, 34, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                        FormatFreeStyle(_ws, "AM", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 35, 46, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                        FormatFreeStyle(_ws, "AV", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 47, 48, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                        FormatFreeStyle(_ws, "AX", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 49, 51, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                        _ws.Cells["A" + (CurrRow + 1)].Row.Height = 1500;
                        currentRowHeight += _ws.Cells["A" + (CurrRow + 1)].Row.Height;

                    }

                    CurrRow++;
                    _ws.Cells["C" + (CurrRow + 1)].Value = (_rc.wStartDateTime.Value == null ? "" : _rc.wStartDateTime.Value.ToString("yyyy-MM")) + Lang.txtTo + Environment.NewLine +
                                                           (_rc.wEndDateTime.Value == null ? "" : _rc.wEndDateTime.Value.ToString("yyyy-MM"));

                    //_ws.Cells["D" + (CurrRow + 1)].Value = (!string.IsNullOrEmpty(_rc.wOtherComp) ? (SysInfo.mLookup.Where(q => q.wType == "MDCOMP" && q.wCode == _rc.wOtherComp).Select(s => s.wTitle).FirstOrDefault()) : "-");
                    _ws.Cells["I" + (CurrRow + 1)].Value = (!string.IsNullOrEmpty(_rc.wOtherCompName) ? _rc.wOtherCompName : "-");
                    _ws.Cells["R" + (CurrRow + 1)].Value = (!string.IsNullOrEmpty(_rc.wAgentCode) ? _rc.wAgentCode : "-");
                    _ws.Cells["AB" + (CurrRow + 1)].Value = FormatAgentInfoAmount(_rc.wOperateTopAmt);
                    _ws.Cells["AM" + (CurrRow + 1)].Value = FormatAgentInfoAmount(_rc.wOperateAvgAmt);
                    _ws.Cells["AV" + (CurrRow + 1)].Value = _rc.wCurrCode;

                    FormatFreeStyle(_ws, "A", CurrRow, _TitleBackColor, Color.White, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 0, 1, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 350, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
                    FormatFreeStyle(_ws, "C", CurrRow, _TitleBackColor, Color.White, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 2, 7, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 350, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
                    FormatFreeStyle(_ws, "I", CurrRow, _TitleBackColor, Color.White, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 8, 16, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 350, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
                    FormatFreeStyle(_ws, "R", CurrRow, _TitleBackColor, Color.White, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 17, 26, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 350, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
                    FormatFreeStyle(_ws, "AB", CurrRow, _TitleBackColor, Color.White, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 27, 34, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 350, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
                    FormatFreeStyle(_ws, "AM", CurrRow, _TitleBackColor, Color.White, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 35, 46, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 350, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
                    FormatFreeStyle(_ws, "AV", CurrRow, _TitleBackColor, Color.White, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 47, 48, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 350, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
                    FormatFreeStyle(_ws, "AX", CurrRow, _TitleBackColor, Color.White, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 49, 51, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 350, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);


                    _ws.Cells["A" + (CurrRow + 1)].Row.Height += 500;
                    currentRowHeight += _ws.Cells["A" + (CurrRow + 1)].Row.Height;
                    _ws.Cells["BB" + (CurrRow + 1)].Value = currentRowHeight;
                }
                CurrRow++;
                currentRowHeight += 315;
            } else {
                CurrRow++;
                _ws.Cells["C" + (CurrRow + 1)].Value = Lang.txtNoRelativeData;
                FormatFreeStyle(_ws, "C", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 51);
                currentRowHeight += _ws.Cells["A" + (CurrRow + 1)].Row.Height;
                CurrRow++;

            }
            #endregion

            if (currentRowHeight + 1425 + 1500 + 2075 > pageMaxRowHeight) {
                /*check Row Height  
                 *  其他廳轉碼Title   1425
                 *  Column   1500
                 *   fist row of record 2075
                 */
                _ws.HorizontalPageBreaks.Add(CurrRow);
                currentRowHeight = 1575;

            }

            //其他廳轉碼
            #region 其他廳轉碼

            _ws.Cells["C" + (CurrRow + 1)].Value = Lang.txtOtherCageRolling;
            FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 0, 1, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "C", CurrRow, _SubTitleColor, _SubTitleColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 2, 51, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            _ws.Cells["A" + (CurrRow + 1)].Row.Height = _MainTitle_RowHeight;
            currentRowHeight += _ws.Cells["A" + (CurrRow + 1)].Row.Height;
            _ws.Cells["BB" + (CurrRow + 1)].Value = currentRowHeight;


            CurrRow++;
            _ws.Cells["C" + (CurrRow + 1)].Value = Lang.wTime;
            _ws.Cells["L" + (CurrRow + 1)].Value = Lang.txtCasino;
            _ws.Cells["X" + (CurrRow + 1)].Value = Lang.txtAgentNameAndCode;
            _ws.Cells["AH" + (CurrRow + 1)].Value = Lang.txtYearRollingM;
            _ws.Cells["AV" + (CurrRow + 1)].Value = Lang.wCurrCode;

            FormatFreeStyle(_ws, "A", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 0, 1, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "C", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 2, 10, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "L", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 11, 22, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "X", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 23, 32, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "AH", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 33, 46, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "AV", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 47, 48, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "AX", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 49, 51, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            _ws.Cells["A" + (CurrRow + 1)].Row.Height = 1500;
            currentRowHeight += _ws.Cells["A" + (CurrRow + 1)].Row.Height;
            _ws.Cells["BB" + (CurrRow + 1)].Value = currentRowHeight;

            if (LstProfileHistory.Where(q => q.wCategory == "OTHERROLLING").Count() > 0) {

                foreach (GetRptMDV4EAgentMDOtherInfoResult _rc in LstProfileHistory.Where(q => q.wCategory == "OTHERROLLING").ToList().OrderBy(s => s.wSeq)) {

                    if ((currentRowHeight + 2075) > pageMaxRowHeight) {
                        CurrRow++;
                        _ws.HorizontalPageBreaks.Add(CurrRow);
                        currentRowHeight = 1575;

                        _ws.Cells["C" + (CurrRow + 1)].Value = Lang.txtOtherCageRolling;
                        FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 0, 1, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                        FormatFreeStyle(_ws, "C", CurrRow, _SubTitleColor, _SubTitleColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 2, 51, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                        _ws.Cells["A" + (CurrRow + 1)].Row.Height = _MainTitle_RowHeight;
                        currentRowHeight += _ws.Cells["A" + (CurrRow + 1)].Row.Height;

                        CurrRow++;
                        _ws.Cells["C" + (CurrRow + 1)].Value = Lang.wTime;
                        _ws.Cells["L" + (CurrRow + 1)].Value = Lang.txtCasino;
                        _ws.Cells["X" + (CurrRow + 1)].Value = Lang.txtAgentNameAndCode;
                        _ws.Cells["AH" + (CurrRow + 1)].Value = Lang.txtYearRollingM;
                        _ws.Cells["AV" + (CurrRow + 1)].Value = Lang.wCurrCode;

                        FormatFreeStyle(_ws, "A", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 0, 1, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                        FormatFreeStyle(_ws, "C", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 2, 10, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                        FormatFreeStyle(_ws, "L", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 11, 22, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                        FormatFreeStyle(_ws, "X", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 23, 32, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                        FormatFreeStyle(_ws, "AH", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 33, 46, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                        FormatFreeStyle(_ws, "AV", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 47, 48, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                        FormatFreeStyle(_ws, "AX", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 49, 51, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                        _ws.Cells["A" + (CurrRow + 1)].Row.Height = 1500;
                        currentRowHeight += _ws.Cells["A" + (CurrRow + 1)].Row.Height;

                    }

                    CurrRow++;
                    _ws.Cells["C" + (CurrRow + 1)].Value = (_rc.wStartDateTime.Value == null ? "" : _rc.wStartDateTime.Value.ToString("yyyy-MM")) + Lang.txtTo + Environment.NewLine +
                                                           (_rc.wEndDateTime.Value == null ? "" : _rc.wEndDateTime.Value.ToString("yyyy-MM"));

                    //_ws.Cells["E" + (CurrRow + 1)].Value = (!string.IsNullOrEmpty(_rc.wOtherComp) ? (SysInfo.mLookup.Where(q => q.wType == "MDCOMP" && q.wCode == _rc.wOtherComp).Select(s => s.wTitle).FirstOrDefault()) : "-");
                    _ws.Cells["L" + (CurrRow + 1)].Value = (!string.IsNullOrEmpty(_rc.wOtherCompName) ? _rc.wOtherCompName : "-");
                    _ws.Cells["X" + (CurrRow + 1)].Value = (!string.IsNullOrEmpty(_rc.wAgentCode) ? _rc.wAgentCode : "-");
                    _ws.Cells["AH" + (CurrRow + 1)].Value = FormatAgentInfoAmount(_rc.wRollingMonthAmt);
                    _ws.Cells["AV" + (CurrRow + 1)].Value = _rc.wCurrCode;

                    FormatFreeStyle(_ws, "A", CurrRow, _TitleBackColor, Color.White, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 0, 1, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 350, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
                    FormatFreeStyle(_ws, "C", CurrRow, _TitleBackColor, Color.White, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 2, 7, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 350, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
                    FormatFreeStyle(_ws, "L", CurrRow, _TitleBackColor, Color.White, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 8, 22, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 350, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
                    FormatFreeStyle(_ws, "X", CurrRow, _TitleBackColor, Color.White, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 23, 32, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 350, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
                    FormatFreeStyle(_ws, "AH", CurrRow, _TitleBackColor, Color.White, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 33, 46, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 350, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
                    FormatFreeStyle(_ws, "AV", CurrRow, _TitleBackColor, Color.White, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 47, 48, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 350, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
                    FormatFreeStyle(_ws, "AX", CurrRow, _TitleBackColor, Color.White, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 49, 51, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 350, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
                    _ws.Cells["A" + (CurrRow + 1)].Row.Height += 500;
                    currentRowHeight += _ws.Cells["A" + (CurrRow + 1)].Row.Height;



                }
                CurrRow++;
                currentRowHeight += 315;
            } else {
                CurrRow++;
                _ws.Cells["C" + (CurrRow + 1)].Value = Lang.txtNoRelativeData;
                FormatFreeStyle(_ws, "C", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 51);
                currentRowHeight += _ws.Cells["A" + (CurrRow + 1)].Row.Height;
                _ws.Cells["BB" + (CurrRow + 1)].Value = currentRowHeight;
                CurrRow++;
            }
            #endregion            

            if (currentRowHeight + 1425 + 1500 + 2075 > pageMaxRowHeight) {
                /*check Row Height  
             *  其他賭廳有合作Title   1425
             *  Column   1500
             *  fist row of record 2075
             */
                _ws.HorizontalPageBreaks.Add(CurrRow);
                currentRowHeight = 1575;

            }
            //其他賭廳有合作
            #region 其他賭廳有合作

            _ws.Cells["C" + (CurrRow + 1)].Value = Lang.txtOtherCageCooperate;
            FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 0, 1, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "C", CurrRow, _SubTitleColor, _SubTitleColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 2, 51, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            _ws.Cells["A" + (CurrRow + 1)].Row.Height = _MainTitle_RowHeight;
            currentRowHeight += _ws.Cells["A" + (CurrRow + 1)].Row.Height;
            _ws.Cells["BB" + (CurrRow + 1)].Value = currentRowHeight;
            CurrRow++;
            _ws.Cells["C" + (CurrRow + 1)].Value = Lang.wTime;
            _ws.Cells["L" + (CurrRow + 1)].Value = Lang.txtCasinoPartner;
            _ws.Cells["V" + (CurrRow + 1)].Value = Lang.txtCommissionSetting;
            _ws.Cells["AE" + (CurrRow + 1)].Value = Lang.txtCooperateContent;


            FormatFreeStyle(_ws, "A", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 0, 1, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "C", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 2, 10, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "L", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 11, 20, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "V", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 21, 29, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "AE", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 30, 51, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            _ws.Cells["A" + (CurrRow + 1)].Row.Height = 1500;
            currentRowHeight += _ws.Cells["A" + (CurrRow + 1)].Row.Height;
            _ws.Cells["BB" + (CurrRow + 1)].Value = currentRowHeight;

            if (LstProfileHistory.Where(q => q.wCategory == "OTHERCASINO").Count() > 0) {

                foreach (GetRptMDV4EAgentMDOtherInfoResult _rc in LstProfileHistory.Where(q => q.wCategory == "OTHERCASINO").ToList().OrderBy(s => s.wSeq)) {

                    if ((currentRowHeight + 2075) > pageMaxRowHeight) {
                        CurrRow++;
                        _ws.HorizontalPageBreaks.Add(CurrRow);
                        currentRowHeight = 1575;



                        _ws.Cells["C" + (CurrRow + 1)].Value = Lang.txtOtherCageCooperate;
                        FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 0, 1, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                        FormatFreeStyle(_ws, "C", CurrRow, _SubTitleColor, _SubTitleColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 2, 51, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                        _ws.Cells["A" + (CurrRow + 1)].Row.Height = _MainTitle_RowHeight;
                        currentRowHeight += _ws.Cells["A" + (CurrRow + 1)].Row.Height;

                        CurrRow++;
                        _ws.Cells["C" + (CurrRow + 1)].Value = Lang.wTime;
                        _ws.Cells["L" + (CurrRow + 1)].Value = Lang.txtCasinoPartner;
                        _ws.Cells["V" + (CurrRow + 1)].Value = Lang.txtCommissionSetting;
                        _ws.Cells["AE" + (CurrRow + 1)].Value = Lang.txtCooperateContent;


                        FormatFreeStyle(_ws, "A", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 0, 1, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                        FormatFreeStyle(_ws, "C", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 2, 10, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                        FormatFreeStyle(_ws, "L", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 11, 20, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                        FormatFreeStyle(_ws, "V", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 21, 29, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                        FormatFreeStyle(_ws, "AE", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 30, 51, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                        _ws.Cells["A" + (CurrRow + 1)].Row.Height = 1500;
                        currentRowHeight += _ws.Cells["A" + (CurrRow + 1)].Row.Height;
                    }
                    CurrRow++;
                    _ws.Cells["C" + (CurrRow + 1)].Value = (_rc.wStartDateTime.Value == null ? "" : _rc.wStartDateTime.Value.ToString("yyyy-MM")) + Lang.txtTo + Environment.NewLine +
                                                           (_rc.wEndDateTime.Value == null ? "" : _rc.wEndDateTime.Value.ToString("yyyy-MM"));

                    _ws.Cells["L" + (CurrRow + 1)].Value = (!string.IsNullOrEmpty(_rc.wOtherCompName) ? _rc.wOtherCompName : "-");
                    _ws.Cells["X" + (CurrRow + 1)].Value = (!string.IsNullOrEmpty(_rc.wDetailValue) ? _rc.wDetailValue : "-");
                    _ws.Cells["AE" + (CurrRow + 1)].Value = _rc.wDetailRemark;


                    FormatFreeStyle(_ws, "A", CurrRow, _TitleBackColor, Color.White, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 0, 1, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 350, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
                    FormatFreeStyle(_ws, "C", CurrRow, _TitleBackColor, Color.White, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 2, 10, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 350, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
                    FormatFreeStyle(_ws, "L", CurrRow, _TitleBackColor, Color.White, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 11, 20, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 350, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
                    FormatFreeStyle(_ws, "X", CurrRow, _TitleBackColor, Color.White, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 21, 29, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 350, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
                    FormatFreeStyle(_ws, "AE", CurrRow, _TitleBackColor, Color.White, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 30, 51, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 350, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);


                    _ws.Cells["A" + (CurrRow + 1)].Row.Height += 500;
                    currentRowHeight += _ws.Cells["A" + (CurrRow + 1)].Row.Height;



                }
                CurrRow++;
                currentRowHeight += 315;
            } else {
                CurrRow++;
                _ws.Cells["C" + (CurrRow + 1)].Value = Lang.txtNoRelativeData;
                FormatFreeStyle(_ws, "C", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 51);
                currentRowHeight += _ws.Cells["A" + (CurrRow + 1)].Row.Height;
                _ws.Cells["BB" + (CurrRow + 1)].Value = currentRowHeight;
                CurrRow++;
            }

            #endregion

            if (currentRowHeight + 1425 + 1500 + 2075 > pageMaxRowHeight) {
                /*check Row Height  
                *  賭廳有借貸額Title   1425
                *  Column  1500
                *   fist row of record 2075
                */
                _ws.HorizontalPageBreaks.Add(CurrRow);
                currentRowHeight = 1575;

            }
            //賭廳有借貸額
            #region 賭廳有借貸額

            _ws.Cells["C" + (CurrRow + 1)].Value = Lang.txtCageCredit;
            FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 0, 1, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "C", CurrRow, _SubTitleColor, _SubTitleColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 2, 51, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            _ws.Cells["A" + (CurrRow + 1)].Row.Height = _MainTitle_RowHeight;
            currentRowHeight += _ws.Cells["A" + (CurrRow + 1)].Row.Height;
            CurrRow++;
            _ws.Cells["C" + (CurrRow + 1)].Value = Lang.wTime;
            _ws.Cells["L" + (CurrRow + 1)].Value = Lang.txtCasino;
            _ws.Cells["X" + (CurrRow + 1)].Value = Lang.txtMarkerAmount10K;
            _ws.Cells["AJ" + (CurrRow + 1)].Value = Lang.txtArrears_M;
            _ws.Cells["AV" + (CurrRow + 1)].Value = Lang.wCurrCode;

            FormatFreeStyle(_ws, "A", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 0, 1, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "C", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 2, 10, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "L", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 11, 22, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "X", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 23, 32, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "AJ", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 33, 46, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "AV", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 47, 48, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "AX", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 49, 51, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            _ws.Cells["A" + (CurrRow + 1)].Row.Height = 1500;
            currentRowHeight += _ws.Cells["A" + (CurrRow + 1)].Row.Height;
            _ws.Cells["BB" + (CurrRow + 1)].Value = currentRowHeight;
            if (LstProfileHistory.Where(q => q.wCategory == "CASINOCREDIT").Count() > 0) {

                foreach (GetRptMDV4EAgentMDOtherInfoResult _rc in LstProfileHistory.Where(q => q.wCategory == "CASINOCREDIT").ToList().OrderBy(s => s.wSeq)) {

                    if ((currentRowHeight + 2075) > pageMaxRowHeight) {
                        CurrRow++;
                        _ws.HorizontalPageBreaks.Add(CurrRow);
                        currentRowHeight = 1575;

                        _ws.Cells["C" + (CurrRow + 1)].Value = Lang.txtCageCredit;
                        FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 0, 1, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                        FormatFreeStyle(_ws, "C", CurrRow, _SubTitleColor, _SubTitleColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 2, 51, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                        _ws.Cells["A" + (CurrRow + 1)].Row.Height = _MainTitle_RowHeight;

                        currentRowHeight += _ws.Cells["A" + (CurrRow + 1)].Row.Height;

                        CurrRow++;
                        _ws.Cells["C" + (CurrRow + 1)].Value = Lang.wTime;
                        _ws.Cells["L" + (CurrRow + 1)].Value = Lang.txtCasino;
                        _ws.Cells["X" + (CurrRow + 1)].Value = Lang.txtMarkerAmount10K;
                        _ws.Cells["AJ" + (CurrRow + 1)].Value = Lang.txtArrears_M;
                        _ws.Cells["AV" + (CurrRow + 1)].Value = Lang.wCurrCode;

                        FormatFreeStyle(_ws, "A", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 0, 1, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                        FormatFreeStyle(_ws, "C", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 2, 10, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                        FormatFreeStyle(_ws, "L", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 11, 22, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                        FormatFreeStyle(_ws, "X", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 23, 32, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                        FormatFreeStyle(_ws, "AJ", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 33, 46, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                        FormatFreeStyle(_ws, "AV", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 47, 48, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                        FormatFreeStyle(_ws, "AX", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 49, 51, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                        _ws.Cells["A" + (CurrRow + 1)].Row.Height = 1500;


                        currentRowHeight += _ws.Cells["A" + (CurrRow + 1)].Row.Height;
                    }
                    CurrRow++;
                    _ws.Cells["C" + (CurrRow + 1)].Value = (_rc.wStartDateTime.Value == null ? "" : _rc.wStartDateTime.Value.ToString("yyyy-MM")) + Lang.txtTo + Environment.NewLine +
                                                           (_rc.wEndDateTime.Value == null ? "" : _rc.wEndDateTime.Value.ToString("yyyy-MM"));

                    _ws.Cells["L" + (CurrRow + 1)].Value = (!string.IsNullOrEmpty(_rc.wOtherCompName) ? _rc.wOtherCompName : "-");  // (!string.IsNullOrEmpty(_rc.wOtherComp) ? (SysInfo.mLookup.Where(q => q.wType == "MDCOMP" && q.wCode == _rc.wOtherComp).Select(s => s.wTitle).FirstOrDefault()) : "-");
                    _ws.Cells["X" + (CurrRow + 1)].Value = FormatAgentInfoAmount(_rc.wCreditAmt);
                    _ws.Cells["AH" + (CurrRow + 1)].Value = FormatAgentInfoAmount(_rc.wOutstandingAmt);
                    _ws.Cells["AV" + (CurrRow + 1)].Value = _rc.wCurrCode;

                    FormatFreeStyle(_ws, "A", CurrRow, _TitleBackColor, Color.White, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 0, 1, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 350, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
                    FormatFreeStyle(_ws, "C", CurrRow, _TitleBackColor, Color.White, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 2, 10, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 350, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
                    FormatFreeStyle(_ws, "L", CurrRow, _TitleBackColor, Color.White, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 11, 22, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 350, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
                    FormatFreeStyle(_ws, "X", CurrRow, _TitleBackColor, Color.White, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 23, 32, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 350, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
                    FormatFreeStyle(_ws, "AJ", CurrRow, _TitleBackColor, Color.White, _ValueTextColor, 350, HorizontalAlignmentStyle.Left, false, "", true, 33, 46, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 350, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
                    FormatFreeStyle(_ws, "AV", CurrRow, _TitleBackColor, Color.White, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 47, 48, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 350, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
                    FormatFreeStyle(_ws, "AX", CurrRow, _TitleBackColor, Color.White, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 49, 51, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 350, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
                    _ws.Cells["A" + (CurrRow + 1)].Row.Height += 500;
                    currentRowHeight += _ws.Cells["A" + (CurrRow + 1)].Row.Height;
                    _ws.Cells["BB" + (CurrRow + 1)].Value = currentRowHeight;


                }
            } else {
                CurrRow++;
                _ws.Cells["C" + (CurrRow + 1)].Value = Lang.txtNoRelativeData;
                FormatFreeStyle(_ws, "C", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 2, 51);
                currentRowHeight += _ws.Cells["A" + (CurrRow + 1)].Row.Height;
                _ws.Cells["BB" + (CurrRow + 1)].Value = currentRowHeight;
                CurrRow++;
            }


            #endregion


            for (int i = 0; i < CurrRow; i++) {

                _ws.Cells["BA" + (i + 1)].Value = _ws.Rows[i].Height;

            }

            _ws.Columns[53].Delete();
            _ws.Columns[52].Delete();
        }

        private void Profile_BasicInfo(string pPrintDate, string pYear, MemoryStream wPhoto, MemoryStream wBossPhoto, ExcelWorksheet _ws, List<GetRptMDV4WinLossInfoResult> LstMDInfo,
    List<GetRptMDV4LabelResult> LstAgentLabel, List<GetRptMDAgentRelationResult> LstAgentRelation, List<GetFollowTeamMember_ByAgentCodeInResult> LstTeamFollow) {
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

            int _MainTitle_RowHeight = 1425;
            int _SubMainTitle_RowHeight = 500;
            int _SubTitle_RowHeight = 500;
            int _Item_RowHeight = 500;


            /*_ws.Columns[0].Width = 500;
            _ws.Columns[1].Width = 3200;
            _ws.Columns[2].Width = 4000;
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
            _ws.Columns[16].Width = 4300; */

            _ws.Columns[0].Width = 654;
            _ws.Columns[1].Width = 4188;
            _ws.Columns[2].Width = 5235;
            _ws.Columns[3].Width = 261;
            _ws.Columns[4].Width = 5235;
            _ws.Columns[5].Width = 261;
            _ws.Columns[6].Width = 5235;
            _ws.Columns[7].Width = 261;
            _ws.Columns[8].Width = 5235;
            _ws.Columns[9].Width = 261;
            _ws.Columns[10].Width = 5235;
            _ws.Columns[11].Width = 261;
            _ws.Columns[12].Width = 6937;
            _ws.Columns[13].Width = 261;
            _ws.Columns[14].Width = 4581;
            _ws.Columns[15].Width = 261;
            _ws.Columns[16].Width = 5628;



            /*
            _ws.Cells["G1"].Value = Lang.global_txtAgentInfo;
            _ws.Cells["Q1"].Value = pUpdBy + Environment.NewLine + pPrintDate;
            FormatFreeStyle(_ws, "A", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 480, HorizontalAlignmentStyle.Center,
             true, "N", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "A", 0, _TitleBackColor, _TitleBackColor, _TitleTextColor, 440, HorizontalAlignmentStyle.Center,
false, "", true, 6, 10);
            FormatFreeStyle(_ws, "Q", 0, _TitleBackColor, _TitleBackColor, _TitleTextColor, 280, HorizontalAlignmentStyle.Right, false, "", true, 14, 16, true);

            _ws.Cells["G1"].Row.Height = 800;
            _ws.NamedRanges.SetPrintTitles(_ws.Rows[0], 1);

            */
            //pUpdBy = "adminTest";

            _ws.Cells["G1"].Value = Lang.global_txtAgentInfo;
            _ws.Cells["Q1"].Value = pUpdBy + Environment.NewLine + pPrintDate;
            FormatFreeStyle(_ws, "A", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 640, HorizontalAlignmentStyle.Center,
             true, "J", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 640, HorizontalAlignmentStyle.Center,
             false, "", true, 4, 13, true);
            FormatFreeStyle(_ws, "Q", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 320, HorizontalAlignmentStyle.Right,
                false, "", true, 14, 16, true, pWrapTextheight: 1);
            _ws.Cells["Q1"].Style.Indent += 1;

            // _ws.Cells["G1"].Row.Height = _MainTitle_RowHeight;
            _ws.NamedRanges.SetPrintTitles(_ws.Rows[0], 1);


            //  _ws.Cells["A2"].Row.Height = 100;

            //戶口
            #region
            _ws.Cells["B3"].Value = " " + Lang.txtBasicInfo;
            /*
            FormatFreeStyle(_ws, "A", 2, _SubTitleColor, _SubTitleColor, _TitleTextColor, 440, HorizontalAlignmentStyle.Left,
            false, "", true, 0, 16, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            */

            FormatFreeStyle(_ws, "A", 2, _SubTitleColor, _SubTitleColor, _TitleTextColor,
           550, HorizontalAlignmentStyle.Left, false, "", true, 0, 16, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);

            //_ws.Cells["A2"].Row.Height =_SubMainTitle_RowHeight;

            string _NickName = string.IsNullOrEmpty(LstMDInfo[0].wNickName) ? "" : "(" + LstMDInfo[0].wNickName + ")";

            _ws.Cells["B6"].Value = LstMDInfo[0].wAgentCode_Old.ToString() + " " + LstMDInfo[0].wCName.ToString() + _NickName;
            FormatFreeStyle(_ws, "B", 5, _TitleBackColor, _TitleBackColor, _TitleTextColor, 480, HorizontalAlignmentStyle.Left,
              false, "", true, 1, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);

            //_ws.Cells["F3"].Value = AgentGamblersOptLst.Options.Where(x => x.Key == LstMDInfo[0].wAgentType).Select(x => x.Title).FirstOrDefault();

            _ws.Cells["I6"].Value = Share.Global.OptionLst.AgentIdentityDtlV2Lst.Options.Where(x => x.Key == LstMDInfo[0].wAgentIdentity).Select(x => x.Title).FirstOrDefault() ?? "";
            FormatFreeStyle(_ws, "I", 5, Color.FromArgb(218, 130, 202), Color.FromArgb(218, 130, 202), Color.White, 450, HorizontalAlignmentStyle.Center, false, "", true, 8, 10);

            CurrRow = 7;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtRegionTitle + Environment.NewLine + "(" + Lang.txtNationText + "/" + Lang.txtProvince_County_City + ")";
            _ws.Cells["E" + (CurrRow + 1)].Value = LstMDInfo[0].wProvince;
            FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 2, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "E", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 4, 6, true);
            _ws.Cells["B" + (CurrRow + 1)].Style.WrapText = true;


            _ws.Cells["I" + (CurrRow + 1)].Value = Lang.wLangCd;
            _ws.Cells["K" + (CurrRow + 1)].Value = LstMDInfo[0].wLang1;
            FormatFreeStyle(_ws, "I", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Right, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "K", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left);

            CurrRow += 2;

            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtAccount_Type;
            _ws.Cells["E" + (CurrRow + 1)].Value = Share.Global.OptionLst.AgentAccountTypeLst.Options.Where(x => x.Key == LstMDInfo[0].wAgentLevel).Select(x => x.Title).FirstOrDefault() ?? "";
            FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 2, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "E", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 4, 6);

            _ws.Cells["I" + (CurrRow + 1)].Value = Lang.wGender;
            _ws.Cells["K" + (CurrRow + 1)].Value = LstMDInfo[0].wSex == 'M' ? Lang.txtSexOptM : Lang.txtSexOptF;
            FormatFreeStyle(_ws, "I", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Right, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "K", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left);


            CurrRow += 2;

            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.global_txtBirthDay;
            _ws.Cells["E" + (CurrRow + 1)].Value = (LstMDInfo[0].wBirthDate ?? DateTime.Today).ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY);
            FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 2, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "E", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 4, 6);

            _ws.Cells["I" + (CurrRow + 1)].Value = Lang.txtAge;
            _ws.Cells["K" + (CurrRow + 1)].Value = LstMDInfo[0].wAge.ToString();
            FormatFreeStyle(_ws, "I", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Right, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "K", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left);

            CurrRow += 2;


            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wAgentCreateDate;
            _ws.Cells["E" + (CurrRow + 1)].Value = (LstMDInfo[0].wCreateDate ?? DateTime.Today).ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY)
                + "(" + (DateTime.Today - LstMDInfo[0].wCreateDate.Value).TotalDays.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT) + Lang.wDay + ")";
            FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 2, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "E", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 4, 8);

            CurrRow += 3;

            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtAgentCategories;
            FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 2, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);

            int _labelRow = 0;

            if (LstAgentLabel.Count > 0) {
                int _labelCount = 1;

                foreach (GetRptMDV4LabelResult _label in LstAgentLabel) {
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
                        FormatFreeStyle(_ws, "B", CurrRow + _labelRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 2, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);

                    } else {
                        _labelCount += 2;
                        FormatFreeStyle(_ws, "B", CurrRow + _labelRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 2, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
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

            int _agentPhotoSectionWidth = 480;



            if (wPhoto != null) {
                _image.BeginInit();
                _image.StreamSource = wPhoto;
                _image.EndInit();

                if (_image.Width > _image.Height)
                    _imageSizeRate = __agentPhotoMaxWidth / _image.Width;
                else
                    _imageSizeRate = __agentPhotoMaxHeight / _image.Height;


                _imageResizeWidth = _image.Width * _imageSizeRate;
                _imageResizeHeight = _image.Height * _imageSizeRate;


                //_image.StreamSource = ;

            }


            if (wBossPhoto != null) {
                _imageBoss.BeginInit();
                _imageBoss.StreamSource = wBossPhoto;
                _imageBoss.EndInit();

                if (_imageBoss.Width > _imageBoss.Height)
                    _imageBossSizeRate = __agentPhotoMaxWidth / _imageBoss.Width;
                else
                    _imageBossSizeRate = __agentPhotoMaxHeight / _imageBoss.Height;

                _imageBossResizeWidth = _imageBoss.Width * _imageBossSizeRate;
                _imageBossResizeHeight = _imageBoss.Height * _imageBossSizeRate;
            }

            double _ImageWidth = 0;
            double _ImageHeight = 0;

            if (wPhoto != null) {
                MemoryStream _imageMem = CropImage(_image, _imageResizeHeight, _imageResizeWidth, ref _ImageHeight, ref _ImageWidth);

                _ws.Pictures.Add(_imageMem, ExcelPictureFormat.Jpeg, new AnchorCell(_ws.Columns["M"], _ws.Rows[4], (_agentPhotoSectionWidth - _ImageWidth) / 2, 0, LengthUnit.Pixel), _ImageWidth, _ImageHeight, LengthUnit.Pixel);
            }


            CurrRow++;
            int _agentRow = 1;
            bool _isAgentBreak = false;
            bool _isBreak = false;

            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtFollower + "/" + Lang.txtAgentFollowTeam;
            FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 2, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            foreach (var item in LstTeamFollow.Where(a => a.wIsMainInCharge == 'Y')) {
                _ws.Cells["E" + (CurrRow + 1)].Value = item.wUsrCName + "  " + item.wTeamName + "  " + item.wDeptCName + " (" + Lang.txtMain + ")";
                FormatFreeStyle(_ws, "E", CurrRow, _TitleBackColor, Color.White, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 4, 16, false,
                    VerticalAlignmentStyle.Center, UnderlineStyle.None, 440, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);

                _ws.Cells["E" + (CurrRow + 1)].Row.Height = _ws.Cells["E" + (CurrRow + 1)].Row.Height + 250;

                CurrRow++;
                _agentRow++;
                if (_agentRow > 5 && !_isAgentBreak && !string.IsNullOrEmpty(LstMDInfo[0].wMDBossCodeIn)) {
                    _isAgentBreak = true;
                    _ws.HorizontalPageBreaks.Add(CurrRow);
                } else if (_agentRow > 10 && !_isBreak) {
                    _ws.HorizontalPageBreaks.Add(CurrRow);
                    _isBreak = true;
                }

            }
            #endregion

            //幕後老闆資料
            #region

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = " " + Lang.txt_RptMDBossInfo;
            //FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _TitleTextColor, 440, HorizontalAlignmentStyle.Left, false, "", true, 0, 16, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);

            FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 0, 16, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);


            //_ws.Cells["A" + (CurrRow + 1)].Row.Height = _SubMainTitle_RowHeight;

            if (!string.IsNullOrEmpty(LstMDInfo[0].wMDBossCodeIn)) {

                CurrRow += 3;
                if (wBossPhoto != null) {

                    double _ImageBossWidth = 0;
                    double _ImageBossHeight = 0;


                    MemoryStream _imageBossMem = CropImage(_imageBoss, _imageBossResizeHeight, _imageBossResizeWidth, ref _ImageBossHeight, ref _ImageBossWidth);

                    _ws.Pictures.Add(_imageBossMem, ExcelPictureFormat.Jpeg, new AnchorCell(_ws.Columns["M"], _ws.Rows[CurrRow], (_agentPhotoSectionWidth - _ImageBossWidth) / 2, 0, LengthUnit.Pixel), _ImageBossWidth, _ImageBossHeight, LengthUnit.Pixel);


                }

                string MDNickName = string.IsNullOrEmpty(LstMDInfo[0].wMDBossNickName) ? "" : "(" + LstMDInfo[0].wMDBossNickName + ")";

                _ws.Cells["B" + (CurrRow + 1)].Value = LstMDInfo[0].wMDBossName + MDNickName;
                FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 480, HorizontalAlignmentStyle.Left, false, "", true, 1, 10, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);

                CurrRow += 3;
                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtRegionTitle + Environment.NewLine + "(" + Lang.txtNationText + "/" + Lang.txtProvince_County_City + ")";
                _ws.Cells["E" + (CurrRow + 1)].Value = LstMDInfo[0].wMDBossProvince;

                FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 2, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "E", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 4, 6, true);
                _ws.Cells["B" + (CurrRow + 1)].Style.WrapText = true;

                _ws.Cells["I" + (CurrRow + 1)].Value = Lang.wGender;
                _ws.Cells["K" + (CurrRow + 1)].Value = LstMDInfo[0].wMDBossSex == 'M' ? Lang.txtSexOptM : Lang.txtSexOptF;
                FormatFreeStyle(_ws, "I", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Right, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "K", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left);

                CurrRow += 3;
                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wBirthDate;
                _ws.Cells["E" + (CurrRow + 1)].Value = (LstMDInfo[0].wMDBossBirthDate ?? DateTime.Today).ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY);
                FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 2, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "E", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 4, 6);

                _ws.Cells["I" + (CurrRow + 1)].Value = Lang.txtAge;
                _ws.Cells["K" + (CurrRow + 1)].Value = LstMDInfo[0].wMDBossAge;
                FormatFreeStyle(_ws, "I", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Right, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "K", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left);
                CurrRow += 10;

            } else {
                // CurrRow++;
                // _ws.Cells["B" + (CurrRow + 1)].Value = " " + Lang.txt_RptMDBossInfo;
                // FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _TitleTextColor, 440, HorizontalAlignmentStyle.Left, false, "", true, 0, 16, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                CurrRow++;
                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtNoRelativeData;
                FormatFreeStyle(_ws, "A", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 16, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);

                CurrRow++;
            }

            #endregion


        }

        private void Profile_Acct_Comp(string pPrintDate, string pYear, ExcelWorksheet _ws, List<GetRptMDV4WinLossInfoResult> LstMDInfo, List<GetRptMDV4LabelResult> LstAgentLabel, List<GetRptMDAgentRelationResult> LstAgentRelation, List<GetRptMDV4EAgentMDCompInfoResult> LstProfleAcctCompInfo) {
            int CurrRow = 0;
            int RowHeight = 550;
            int _MainTitle_RowHeight = 1425;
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

            _ws.Columns[0].Width = 686;             //A
            _ws.Columns[1].Width = 4395;            //B
            _ws.Columns[2].Width = 5494;            //C
            _ws.Columns[3].Width = 274;             //D
            _ws.Columns[4].Width = 5494;            //E
            _ws.Columns[5].Width = 274;             //F
            _ws.Columns[6].Width = 5494;            //G
            _ws.Columns[7].Width = 274;             //H
            _ws.Columns[8].Width = 4120;            //I
            _ws.Columns[9].Width = 274;             //J
            _ws.Columns[10].Width = 5769;           //K
            _ws.Columns[11].Width = 3434;           //L
            _ws.Columns[12].Width = 2060;           //M
            _ws.Columns[13].Width = 274;            //N
            _ws.Columns[14].Width = 5494;           //O
            _ws.Columns[15].Width = 274;            //P
            _ws.Columns[16].Width = 5906;           //Q 



            /* _ws.Cells["G1"].Value = Lang.global_txtAgentInfo;
             _ws.Cells["Q1"].Value = pUpdBy + Environment.NewLine + pPrintDate;
             FormatFreeStyle(_ws, "A", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 480, HorizontalAlignmentStyle.Center,
              true, "N", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
             FormatFreeStyle(_ws, "A", 0, _TitleBackColor, _TitleBackColor, _TitleTextColor, 440, HorizontalAlignmentStyle.Center,
               false, "", true, 6, 10);
             FormatFreeStyle(_ws, "Q", 0, _TitleBackColor, _TitleBackColor, _TitleTextColor, 280, HorizontalAlignmentStyle.Right, false, "", true, 14, 16,true);

             _ws.Cells["G1"].Row.Height = _ws.Cells["G1"].Row.Height + 800;*/

            _ws.Cells["G1"].Value = Lang.global_txtAgentInfo;
            _ws.Cells["Q1"].Value = pUpdBy + Environment.NewLine + pPrintDate;
            FormatFreeStyle(_ws, "A", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 640, HorizontalAlignmentStyle.Center,
             true, "J", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 640, HorizontalAlignmentStyle.Center,
             false, "", true, 3, 13, true);
            FormatFreeStyle(_ws, "Q", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 320, HorizontalAlignmentStyle.Right,
                false, "", true, 14, 16, true, pWrapTextheight: 1);
            _ws.Cells["Q1"].Style.Indent += 1;


            _ws.NamedRanges.SetPrintTitles(_ws.Rows[0], 1);

            CurrRow++;
            //上線戶口
            #region

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = " " + Lang.txtRelateAgent;
            // FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _TitleTextColor, 440, HorizontalAlignmentStyle.Left, false, "", true, 0, 16, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);

            FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 0, 16, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);


            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wUpLineAgent;
            _ws.Cells["E" + (CurrRow + 1)].Value = Lang.global_txtAgentIdentity;
            _ws.Cells["H" + (CurrRow + 1)].Value = Lang.txtAgentCName;
            _ws.Cells["M" + (CurrRow + 1)].Value = Lang.txtMDBossCName;
            FormatFreeStyle(_ws, "A", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 1, 3, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 1, 3, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "E", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 4, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "H", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 7, 11, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "M", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 12, 16, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);

            _ws.Cells["A" + (CurrRow + 1)].Row.Height = _MainTitle_RowHeight;



            CurrRow++;
            FormatFreeStyle(_ws, "A", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
            FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 1, 3, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
            FormatFreeStyle(_ws, "E", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 4, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
            FormatFreeStyle(_ws, "H", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 7, 11, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
            FormatFreeStyle(_ws, "M", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 12, 16, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);

            _ws.Cells["A" + (CurrRow + 1)].Row.Height += RowHeight;

            if (LstMDInfo[0].wUplvlAgentLevel >= 3) {

                _ws.Cells["B" + (CurrRow + 1)].Value = LstMDInfo[0].wUplvlAgentCode_Display;
                _ws.Cells["E" + (CurrRow + 1)].Value = Share.Global.OptionLst.AgentIdentityDtlV2Lst.Options.Where(x => x.Key == LstMDInfo[0].wUplvlAgentIdentity).Select(x => x.Title).FirstOrDefault() ?? "";
                _ws.Cells["H" + (CurrRow + 1)].Value = !string.IsNullOrEmpty(LstMDInfo[0].wUplvlAgentCName) ? LstMDInfo[0].wUplvlAgentCName + (string.IsNullOrEmpty(LstMDInfo[0].wUplvlAgentNickName) ? "" : "(" + LstMDInfo[0].wUplvlAgentNickName + ")") : "";
                _ws.Cells["M" + (CurrRow + 1)].Value = !string.IsNullOrEmpty(LstMDInfo[0].wUplvlMDBossCName) ? LstMDInfo[0].wUplvlMDBossCName + (string.IsNullOrEmpty(LstMDInfo[0].wUplvlMDBossNickName) ? "" : "(" + LstMDInfo[0].wUplvlMDBossNickName + ")") : Lang.txtNoRelativeData;
                // _ws.Cells["A" + (CurrRow + 1)].Row.Height += RowHeight;
                CurrRow++;
            } else {
                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtNoRelativeData;
                CurrRow++;
            }


            //關聯戶口
            CurrRow++;
            int _AgentRelationFirstRow = CurrRow;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtRelateAgentAccount;
            _ws.Cells["E" + (CurrRow + 1)].Value = Lang.txtType;
            _ws.Cells["H" + (CurrRow + 1)].Value = Lang.txtAgentCName;
            _ws.Cells["M" + (CurrRow + 1)].Value = Lang.txtMDBossCName;
            FormatFreeStyle(_ws, "A", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 1, 3, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 1, 3, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "E", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 4, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "H", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 7, 11, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "M", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 12, 16, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);

            _ws.Cells["A" + (CurrRow + 1)].Row.Height = _MainTitle_RowHeight;

            CurrRow++;

            if (LstAgentRelation.Count > 0) {
                foreach (var item in LstAgentRelation) {
                    _ws.Cells["B" + (CurrRow + 1)].Value = item.wAgentCode_Display;
                    _ws.Cells["E" + (CurrRow + 1)].Value = Share.Global.OptionLst.AgentRelationTypeLst.Options.Where(x => x.Key == item.wRelation).Select(x => x.Title).FirstOrDefault() ?? "";
                    _ws.Cells["H" + (CurrRow + 1)].Value = item.wCName + (string.IsNullOrEmpty(item.wNickName) ? "" : "(" + item.wNickName + ")");
                    _ws.Cells["M" + (CurrRow + 1)].Value = !string.IsNullOrEmpty(item.wMDBossCName) ? item.wMDBossCName + (string.IsNullOrEmpty(item.wMDBossNickName) ? "" : " - (" + item.wMDBossNickName + ")") : Lang.txtNoRelativeData;

                    FormatFreeStyle(_ws, "A", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                    FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 3, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                    FormatFreeStyle(_ws, "E", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 4, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                    FormatFreeStyle(_ws, "H", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 7, 11, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                    FormatFreeStyle(_ws, "M", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 12, 16, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);

                    _ws.Cells["A" + (CurrRow + 1)].Row.Height += RowHeight;
                    CurrRow++;
                }
            } else {
                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtNoRelativeData;
                FormatFreeStyle(_ws, "A", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 3, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 3, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                FormatFreeStyle(_ws, "E", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 4, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                FormatFreeStyle(_ws, "H", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 7, 11, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                FormatFreeStyle(_ws, "M", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 12, 16, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                _ws.Cells["A" + (CurrRow + 1)].Row.Height += RowHeight;
                CurrRow++;


            }


            //介紹人身份
            CurrRow++;
            int _RefererFirstRow = CurrRow;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wIntroducerCodeIn + Lang.global_txtAgent;
            _ws.Cells["E" + (CurrRow + 1)].Value = Lang.wIdentity;
            _ws.Cells["H" + (CurrRow + 1)].Value = Lang.txtAgentCName;
            _ws.Cells["M" + (CurrRow + 1)].Value = Lang.txtMDBossCName;
            FormatFreeStyle(_ws, "A", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 1, 3, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 1, 3, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "E", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 4, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "H", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 7, 11, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "M", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 12, 16, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            _ws.Cells["A" + (CurrRow + 1)].Row.Height = _MainTitle_RowHeight;
            CurrRow++;


            if (string.IsNullOrEmpty(LstMDInfo[0].wIntroducer_Old) && string.IsNullOrEmpty(LstMDInfo[0].wIntroducer2_Old)) {
                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtNoRelativeData;
                FormatFreeStyle(_ws, "A", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 3, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 3, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                FormatFreeStyle(_ws, "E", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 4, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                FormatFreeStyle(_ws, "H", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 7, 11, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                FormatFreeStyle(_ws, "M", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 12, 16, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                _ws.Cells["A" + (CurrRow + 1)].Row.Height += RowHeight;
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
                    _ws.Cells["M" + (CurrRow + 1)].Value = !string.IsNullOrEmpty(nickname) ? nickname : Lang.txtNoRelativeData;

                    FormatFreeStyle(_ws, "A", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 3, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                    FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 3, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                    FormatFreeStyle(_ws, "E", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 4, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                    FormatFreeStyle(_ws, "H", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 7, 11, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                    FormatFreeStyle(_ws, "M", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 12, 16, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                    _ws.Cells["A" + (CurrRow + 1)].Row.Height += RowHeight;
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
                    _ws.Cells["M" + (CurrRow + 1)].Value = !string.IsNullOrEmpty(nickname) ? nickname : Lang.txtNoRelativeData;

                    FormatFreeStyle(_ws, "A", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 3, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                    FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 3, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                    FormatFreeStyle(_ws, "E", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 4, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                    FormatFreeStyle(_ws, "H", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 7, 11, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                    FormatFreeStyle(_ws, "M", CurrRow, _TitleBackColor, _GridHeaderColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 12, 16, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Horizontal, GemBox.Spreadsheet.LineStyle.Thin);
                    _ws.Cells["A" + (CurrRow + 1)].Row.Height += RowHeight;
                    CurrRow++;

                }

            }

            #endregion

            // 公司資訊
            #region 公司資訊
            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = " " + Lang.txtCompInfo;
            FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 0, 16, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            _ws.Cells["A" + (CurrRow + 1)].Row.Height = _MainTitle_RowHeight;

            if (LstProfleAcctCompInfo.Count > 0) {
                CurrRow += 2;


                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtCompName;       //公司名稱
                _ws.Cells["E" + (CurrRow + 1)].Value = (!string.IsNullOrEmpty(LstProfleAcctCompInfo[0].wCompName)) ? LstProfleAcctCompInfo[0].wCompName : Lang.txtNone;
                //_ws.Cells["K" + (CurrRow + 1)].Value = Lang.txtCompRegisterNation;
                //_ws.Cells["O" + (CurrRow + 1)].Value = ""; // !string.IsNullOrEmpty(LstProfleAcctCompInfo[0].wCompNationality) ?  CRMCountryLst.Countries.Where(x => x.wCountryCode == LstProfleAcctCompInfo[0].wCompNationality).FirstOrDefault().wCName : Lang.txtNone;
                FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 2, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "E", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 4, 16);
                //FormatFreeStyle(_ws, "K", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 10, 13, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                //FormatFreeStyle(_ws, "O", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 14, 16);
                _ws.Cells["A" + (CurrRow + 1)].Row.Height += RowHeight;

                CurrRow++;
                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtJobStatus;       //就業情況
                _ws.Cells["E" + (CurrRow + 1)].Value = (!string.IsNullOrEmpty(LstProfleAcctCompInfo[0].wWorkInfo)) ? EmployStatusOptLst.Options.Where(x => x.Key == LstProfleAcctCompInfo[0].wWorkInfo).FirstOrDefault().Title : Lang.txtNone;
                _ws.Cells["K" + (CurrRow + 1)].Value = Lang.wPost;
                _ws.Cells["O" + (CurrRow + 1)].Value = (LstProfleAcctCompInfo.Count > 0 && !string.IsNullOrEmpty(LstProfleAcctCompInfo[0].wPosition)) ? LstProfleAcctCompInfo[0].wPosition : Lang.txtNone;
                FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 3, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "E", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 4, 9);
                FormatFreeStyle(_ws, "K", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 10, 13, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "O", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 14, 16);
                _ws.Cells["A" + (CurrRow + 1)].Row.Height += RowHeight;

                CurrRow++;
                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtListedCompany;       //上市公司
                _ws.Cells["E" + (CurrRow + 1)].Value = (LstProfleAcctCompInfo[0].wIsListed == 'Y') ? Lang.global_txtYes : Lang.global_txtNo;
                _ws.Cells["K" + (CurrRow + 1)].Value = Lang.txtEstablishment;
                _ws.Cells["O" + (CurrRow + 1)].Value = LstProfleAcctCompInfo[0].wEstablishment;
                FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 2, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "E", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 4, 9);
                FormatFreeStyle(_ws, "K", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 10, 13, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "O", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 14, 16);
                _ws.Cells["A" + (CurrRow + 1)].Row.Height += RowHeight;

                CurrRow++;
                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtStockLicenseNo;       //上市編號
                _ws.Cells["E" + (CurrRow + 1)].Value = !string.IsNullOrEmpty(LstProfleAcctCompInfo[0].wListedNo) ? LstProfleAcctCompInfo[0].wListedNo : "-";
                _ws.Cells["K" + (CurrRow + 1)].Value = Lang.txtEstablishmentYears;   //公司成立年資   

                int _year = 0;
                int.TryParse(LstProfleAcctCompInfo[0].wEstablishment, out _year);
                _year = DateTime.Today.Year - (_year <= 0 ? 0 : _year);
                _ws.Cells["O" + (CurrRow + 1)].Value = _year;


                FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 2, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "E", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 4, 9);
                FormatFreeStyle(_ws, "K", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 10, 13, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "O", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 14, 16);
                _ws.Cells["A" + (CurrRow + 1)].Row.Height += RowHeight;

                CurrRow++;
                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtScale;            //規模
                _ws.Cells["E" + (CurrRow + 1)].Value = (!string.IsNullOrEmpty(LstProfleAcctCompInfo[0].wCompScale)) ? (ScaleOptLst.Options.Where(x => x.Key == LstProfleAcctCompInfo[0].wCompScale).FirstOrDefault().Title) : "-";
                _ws.Cells["K" + (CurrRow + 1)].Value = Lang.wFinancialStatus;   // 財務狀況
                _ws.Cells["L" + (CurrRow + 1)].Value = "(" + Lang.txtFinancialValue + ")";
                _ws.Cells["O" + (CurrRow + 1)].Value = (!string.IsNullOrEmpty(LstProfleAcctCompInfo[0].wCompAsset)) ? (TurnoverOptLst.Options.Where(x => x.Key == LstProfleAcctCompInfo[0].wCompAsset).FirstOrDefault().Title) : "-";
                FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 2, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "E", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 4, 9);
                FormatFreeStyle(_ws, "K", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 10, 10, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "L", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 230, HorizontalAlignmentStyle.Left, false, "", true, 11, 13, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);

                FormatFreeStyle(_ws, "O", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 14, 16);
                _ws.Cells["A" + (CurrRow + 1)].Row.Height += RowHeight;

                CurrRow++;
                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.global_txtTypeCode;       // 類型
                _ws.Cells["E" + (CurrRow + 1)].Value = (!string.IsNullOrEmpty(LstProfleAcctCompInfo[0].wCompType)) ? (EnterpriseTypeOptLst.Options.Where(x => x.Key == LstProfleAcctCompInfo[0].wCompType).FirstOrDefault().Title) : "-";
                _ws.Cells["K" + (CurrRow + 1)].Value = Lang.txtProofAssets;           // 資產證明

                _ws.Cells["O" + (CurrRow + 1)].Value = (LstProfleAcctCompInfo[0].wHasAssetCert == 'Y') ? Lang.txtHas : Lang.txtNothing;

                FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 2, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "E", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 4, 9);
                FormatFreeStyle(_ws, "K", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 10, 13, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "O", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 14, 16);
                _ws.Cells["A" + (CurrRow + 1)].Row.Height += RowHeight;

                CurrRow++;
                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtBusinessOperations;       //經營業務
                _ws.Cells["E" + (CurrRow + 1)].Value = (!string.IsNullOrEmpty(LstProfleAcctCompInfo[0].wBusiness)) ? BusinessOperationsOptLst.Options.Where(x => x.Key == LstProfleAcctCompInfo[0].wBusiness).FirstOrDefault().Title : "-";
                FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 2, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "E", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 4, 16);
                _ws.Cells["A" + (CurrRow + 1)].Row.Height += RowHeight;

                CurrRow++;
                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtHeadquartersCompanyAddress;   //總部公司地址
                FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 16, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                _ws.Cells["A" + (CurrRow + 1)].Row.Height += RowHeight;

                CurrRow++;
                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wCountry;
                _ws.Cells["E" + (CurrRow + 1)].Value = (!string.IsNullOrEmpty(LstProfleAcctCompInfo[0].wNationalityName)) ? LstProfleAcctCompInfo[0].wNationalityName : "-";
                _ws.Cells["K" + (CurrRow + 1)].Value = Lang.txtProvince_County_City;           // 省/縣/市
                string _Province_County_City = "";

                _Province_County_City = !string.IsNullOrEmpty(LstProfleAcctCompInfo[0].wProvinceCName) ? LstProfleAcctCompInfo[0].wNationalityName : "";
                _Province_County_City += ((!string.IsNullOrEmpty(LstProfleAcctCompInfo[0].wProvinceCName) && !string.IsNullOrEmpty(LstProfleAcctCompInfo[0].wCityCName)) ? "/" : "")
                                        + (!string.IsNullOrEmpty(LstProfleAcctCompInfo[0].wCityCName) ? LstProfleAcctCompInfo[0].wCityCName : "");
                _Province_County_City += ((!string.IsNullOrEmpty(LstProfleAcctCompInfo[0].wCityCName) && !string.IsNullOrEmpty(LstProfleAcctCompInfo[0].wCountryCName)) ? "/" : "")
                                       + (!string.IsNullOrEmpty(LstProfleAcctCompInfo[0].wCountryCName) ? LstProfleAcctCompInfo[0].wCountryCName : "");

                _ws.Cells["O" + (CurrRow + 1)].Value = !string.IsNullOrEmpty(_Province_County_City) ? _Province_County_City : "-";
                FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 2);
                FormatFreeStyle(_ws, "E", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 4, 9);
                FormatFreeStyle(_ws, "K", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 10, 13);
                FormatFreeStyle(_ws, "O", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 14, 16);
                _ws.Cells["A" + (CurrRow + 1)].Row.Height += RowHeight;

                CurrRow++;
                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtStreetName;      // 街道名稱
                _ws.Cells["E" + (CurrRow + 1)].Value = (!string.IsNullOrEmpty(LstProfleAcctCompInfo[0].wStreetCode)) ? LstProfleAcctCompInfo[0].wStreetCode : "-";
                _ws.Cells["K" + (CurrRow + 1)].Value = Lang.txtZipNo;           // 郵政編碼
                _ws.Cells["O" + (CurrRow + 1)].Value = (!string.IsNullOrEmpty(LstProfleAcctCompInfo[0].wPostCode)) ? LstProfleAcctCompInfo[0].wPostCode : "-";

                FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 2);
                FormatFreeStyle(_ws, "E", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 4, 9);
                FormatFreeStyle(_ws, "K", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 10, 13);
                FormatFreeStyle(_ws, "O", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 14, 16);
                _ws.Cells["A" + (CurrRow + 1)].Row.Height += RowHeight;

                CurrRow++;
                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtDoorNum;          // 門牌編號
                _ws.Cells["E" + (CurrRow + 1)].Value = (!string.IsNullOrEmpty(LstProfleAcctCompInfo[0].wHouse)) ? LstProfleAcctCompInfo[0].wHouse : "-";
                _ws.Cells["K" + (CurrRow + 1)].Value = Lang.wBuilding;           // 大廈名稱
                _ws.Cells["O" + (CurrRow + 1)].Value = (!string.IsNullOrEmpty(LstProfleAcctCompInfo[0].wBuilding)) ? LstProfleAcctCompInfo[0].wBuilding : "-";

                FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 2);
                FormatFreeStyle(_ws, "E", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 4, 9);
                FormatFreeStyle(_ws, "K", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 10, 13);
                FormatFreeStyle(_ws, "O", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 14, 16);
                _ws.Cells["A" + (CurrRow + 1)].Row.Height += RowHeight;

                CurrRow++;
                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wFloor;               // 樓層
                _ws.Cells["E" + (CurrRow + 1)].Value = (!string.IsNullOrEmpty(LstProfleAcctCompInfo[0].wFloor)) ? LstProfleAcctCompInfo[0].wFloor : "-";
                _ws.Cells["K" + (CurrRow + 1)].Value = Lang.txtBlockNo;           // 樓座
                _ws.Cells["O" + (CurrRow + 1)].Value = (!string.IsNullOrEmpty(LstProfleAcctCompInfo[0].wBlock)) ? LstProfleAcctCompInfo[0].wBlock : "-";
                FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 2);
                FormatFreeStyle(_ws, "E", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 4, 9);
                FormatFreeStyle(_ws, "K", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 10, 13);
                FormatFreeStyle(_ws, "O", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 14, 16);
                _ws.Cells["A" + (CurrRow + 1)].Row.Height += RowHeight;

            } else {

                CurrRow++;
                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtNoRelativeData;
                FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 16);
                CurrRow++;
            }

            #endregion

        }

        private void Profile_Product(string pPrintDate, string pYear, ExcelWorksheet _ws, List<GetRptMDV4GamingProductResult> LstGamingProduct, List<GetRptMDV4UnFinishedComplaintAdviceCntResult> LstCountInfo) {
            int CurrRow = 0;
            int _MainTitle_RowHeight = 1425;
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

            _ws.Columns[0].Width = 798;           //A
            _ws.Columns[1].Width = 0;             //B
            _ws.Columns[2].Width = 0;             //C
            _ws.Columns[3].Width = 3194;          //D
            _ws.Columns[4].Width = 3194;          //E
            _ws.Columns[5].Width = 638;           //F
            _ws.Columns[6].Width = 3194;          //G
            _ws.Columns[7].Width = 3194;          //H
            _ws.Columns[8].Width = 638;           //I
            _ws.Columns[9].Width = 3194;          //J
            _ws.Columns[10].Width = 3194;          //K
            _ws.Columns[11].Width = 638;           //L
            _ws.Columns[12].Width = 3194;          //M
            _ws.Columns[13].Width = 3194;          //N
            _ws.Columns[14].Width = 638;           //O
            _ws.Columns[15].Width = 3194;          //P
            _ws.Columns[16].Width = 3194;         //Q
            _ws.Columns[17].Width = 638;          //R
            _ws.Columns[18].Width = 0;            //S
            _ws.Columns[19].Width = 3194;         //T
            _ws.Columns[20].Width = 3194;         //U
            _ws.Columns[21].Width = 0;            //V
            _ws.Columns[22].Width = 638;          //W
            _ws.Columns[23].Width = 3194;         //X
            _ws.Columns[24].Width = 3194;         //Y
            _ws.Columns[25].Width = 638;          //Z


            /*
            _ws.Cells["H1"].Value = Lang.global_txtAgentInfo;
            _ws.Cells["Y1"].Value = pUpdBy + Environment.NewLine + pPrintDate;
            FormatFreeStyle(_ws, "A", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 480, HorizontalAlignmentStyle.Center,
             true, "N", false, 0, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "H", 0, _TitleBackColor, _TitleBackColor, _TitleTextColor, 440, HorizontalAlignmentStyle.Center,
              false, "", true, 7, 16);
            FormatFreeStyle(_ws, "Y", 0, _TitleBackColor, _TitleBackColor, _TitleTextColor, 280, HorizontalAlignmentStyle.Right, false, "", true, 17, 24);
            FormatFreeStyle(_ws, "Z", 0, _TitleBackColor, _TitleBackColor, _TitleTextColor, 280, HorizontalAlignmentStyle.General, false, "", false, 25, 25);

            _ws.Cells["H1"].Row.Height = _ws.Cells["H1"].Row.Height + 800;
            */

            _ws.Cells["K1"].Value = Lang.global_txtAgentInfo;
            _ws.Cells["Q1"].Value = pUpdBy + Environment.NewLine + pPrintDate;
            FormatFreeStyle(_ws, "A", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 640, HorizontalAlignmentStyle.Center,
             true, "J", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "K", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 640, HorizontalAlignmentStyle.Center,
             false, "", true, 9, 15, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "Q", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 320, HorizontalAlignmentStyle.Right,
                false, "", true, 16, 25, true, pWrapTextheight: 1);
            _ws.Cells["Z1"].Style.Indent += 1;
            _ws.NamedRanges.SetPrintTitles(_ws.Rows[0], 1);
            CurrRow++;

            // 博彩產品
            #region

            Color _LightBox_Hdr_TextColor_On = Color.FromArgb(55, 55, 55);
            Color _LightBox_TextColor_On = Color.FromArgb(43, 43, 43);
            Color _LightBox_TextColor_Off = Color.FromArgb(216, 216, 216);
            Color _LightBox_TextColor = _LightBox_TextColor_Off;

            Color _LightBox_TitleColor_On = Color.FromArgb(160, 231, 90);
            Color _LightBox_TitleColor_Off = Color.FromArgb(239, 239, 239);
            Color _LightBox_TitleColor = _LightBox_TitleColor_Off;

            Color _LightBox_OutideColor_On = Color.FromArgb(216, 216, 216);
            Color _LightBox_OutideColor_Off = Color.FromArgb(216, 216, 216);
            Color _LightBox_OutideColor = _LightBox_OutideColor_Off;

            int _LightBox_RowNo = 0;
            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtGamingProduct;
            FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 0, 25, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            _ws.Cells["A" + (CurrRow + 1)].Row.Height = _MainTitle_RowHeight;

            CurrRow += 2;

            _ws.Cells["A" + (CurrRow + 1)].Row.Height = _ws.Cells["A" + (CurrRow + 1)].Row.Height - 100;

            //Keep Row No. for Next update
            _LightBox_RowNo = CurrRow;

            // Status
            #region Status

            string[] _typeNameLst = new string[] { "A", "B", Lang.txtShort_Telb, Lang.global_txtShortenOperation, "E" };
            string[] _typeCodeLst = new string[] { "A", "B", "T", "Y", "E" };

            // string[] _locationLst = new string[] { "macau", "philippines", "australia", "vietnam", "korea", "cambodia", "foreign" };
            int _cnt = 0;
            string _currCode = "CNY";
            int _height = 200;

            foreach (string _type in _typeNameLst) {
                CurrRow++;
                _ws.Cells["D" + (CurrRow + 1)].Value = _type;
                _ws.Cells["E" + (CurrRow + 1)].Value = _currCode;

                // Location Header
                // Macau
                if (LstGamingProduct.Count() > 0 && LstGamingProduct.Where(q => q.wType == _typeCodeLst[_cnt] && q.wLocation == "macau" && q.wHasValue == "Y").Count() > 0) {
                    _LightBox_TitleColor = _LightBox_TitleColor_On;
                    _LightBox_TextColor = _LightBox_TextColor_On;
                    _LightBox_OutideColor = _LightBox_OutideColor_On;
                } else {
                    _LightBox_TitleColor = _LightBox_TitleColor_Off;
                    _LightBox_TextColor = _LightBox_TextColor_Off;
                    _LightBox_OutideColor = _LightBox_OutideColor_Off;
                }
                FormatFreeStyle(_ws, "D", CurrRow, _LightBox_TitleColor, _LightBox_OutideColor, _LightBox_TextColor, 500, HorizontalAlignmentStyle.Center, false, "", false, 3, 3, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.None);


                if (LstGamingProduct.Count() > 0 && LstGamingProduct.Where(q => q.wType == _typeCodeLst[_cnt] && q.wLocation == "macau" && q.wHasCNY == "Y").Count() > 0) {
                    _LightBox_TitleColor = _LightBox_TitleColor_On;
                    _LightBox_TextColor = _LightBox_TextColor_On;
                    _LightBox_OutideColor = _LightBox_OutideColor_On;
                } else {
                    _LightBox_TitleColor = _LightBox_TitleColor_Off;
                    _LightBox_TextColor = _LightBox_TextColor_Off;
                    _LightBox_OutideColor = _LightBox_OutideColor_Off;
                }
                FormatFreeStyle(_ws, "E", CurrRow, _LightBox_TitleColor, _LightBox_OutideColor, _LightBox_TextColor, 450, HorizontalAlignmentStyle.Center, false, "", false, 4, 4, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Left);


                //philippines
                _ws.Cells["G" + (CurrRow + 1)].Value = _type;
                _ws.Cells["H" + (CurrRow + 1)].Value = _currCode;

                if (LstGamingProduct.Count() > 0 && LstGamingProduct.Where(q => q.wType == _typeCodeLst[_cnt] && q.wLocation == "philippines" && q.wHasValue == "Y").Count() > 0) {
                    _LightBox_TitleColor = _LightBox_TitleColor_On;
                    _LightBox_TextColor = _LightBox_TextColor_On;
                    _LightBox_OutideColor = _LightBox_OutideColor_On;
                } else {
                    _LightBox_TitleColor = _LightBox_TitleColor_Off;
                    _LightBox_TextColor = _LightBox_TextColor_Off;
                    _LightBox_OutideColor = _LightBox_OutideColor_Off;
                }
                FormatFreeStyle(_ws, "G", CurrRow, _LightBox_TitleColor, _LightBox_OutideColor, _LightBox_TextColor, 500, HorizontalAlignmentStyle.Center, false, "", false, 6, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.None);
                _ws.Cells["A" + (CurrRow + 1)].Row.Height += _height;

                if (LstGamingProduct.Count() > 0 && LstGamingProduct.Where(q => q.wType == _typeCodeLst[_cnt] && q.wLocation == "philippines" && q.wHasCNY == "Y").Count() > 0) {
                    _LightBox_TitleColor = _LightBox_TitleColor_On;
                    _LightBox_TextColor = _LightBox_TextColor_On;
                    _LightBox_OutideColor = _LightBox_OutideColor_On;
                } else {
                    _LightBox_TitleColor = _LightBox_TitleColor_Off;
                    _LightBox_TextColor = _LightBox_TextColor_Off;
                    _LightBox_OutideColor = _LightBox_OutideColor_Off;
                }
                FormatFreeStyle(_ws, "H", CurrRow, _LightBox_TitleColor, _LightBox_OutideColor, _LightBox_TextColor, 450, HorizontalAlignmentStyle.Center, false, "", false, 7, 7, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Left);


                //australia
                _ws.Cells["J" + (CurrRow + 1)].Value = _type;
                _ws.Cells["K" + (CurrRow + 1)].Value = _currCode;
                if (LstGamingProduct.Count() > 0 && LstGamingProduct.Where(q => q.wType == _typeCodeLst[_cnt] && q.wLocation == "australia" && q.wHasValue == "Y").Count() > 0) {
                    _LightBox_TitleColor = _LightBox_TitleColor_On;
                    _LightBox_TextColor = _LightBox_TextColor_On;
                    _LightBox_OutideColor = _LightBox_OutideColor_On;
                } else {
                    _LightBox_TitleColor = _LightBox_TitleColor_Off;
                    _LightBox_TextColor = _LightBox_TextColor_Off;
                    _LightBox_OutideColor = _LightBox_OutideColor_Off;
                }
                FormatFreeStyle(_ws, "J", CurrRow, _LightBox_TitleColor, _LightBox_OutideColor, _LightBox_TextColor, 500, HorizontalAlignmentStyle.Center, false, "", false, 9, 9, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.None);
                _ws.Cells["A" + (CurrRow + 1)].Row.Height += _height;

                if (LstGamingProduct.Count() > 0 && LstGamingProduct.Where(q => q.wType == _typeCodeLst[_cnt] && q.wLocation == "australia" && q.wHasCNY == "Y").Count() > 0) {
                    _LightBox_TitleColor = _LightBox_TitleColor_On;
                    _LightBox_TextColor = _LightBox_TextColor_On;
                    _LightBox_OutideColor = _LightBox_OutideColor_On;
                } else {
                    _LightBox_TitleColor = _LightBox_TitleColor_Off;
                    _LightBox_TextColor = _LightBox_TextColor_Off;
                    _LightBox_OutideColor = _LightBox_OutideColor_Off;
                }
                FormatFreeStyle(_ws, "K", CurrRow, _LightBox_TitleColor, _LightBox_OutideColor, _LightBox_TextColor, 450, HorizontalAlignmentStyle.Center, false, "", false, 10, 10, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Left);
                _ws.Cells["A" + (CurrRow + 1)].Row.Height += _height;

                //vietnam
                _ws.Cells["M" + (CurrRow + 1)].Value = _type;
                _ws.Cells["N" + (CurrRow + 1)].Value = _currCode;
                if (LstGamingProduct.Count() > 0 && LstGamingProduct.Where(q => q.wType == _typeCodeLst[_cnt] && q.wLocation == "vietnam" && q.wHasValue == "Y").Count() > 0) {
                    _LightBox_TitleColor = _LightBox_TitleColor_On;
                    _LightBox_TextColor = _LightBox_TextColor_On;
                    _LightBox_OutideColor = _LightBox_OutideColor_On;
                } else {
                    _LightBox_TitleColor = _LightBox_TitleColor_Off;
                    _LightBox_TextColor = _LightBox_TextColor_Off;
                    _LightBox_OutideColor = _LightBox_OutideColor_Off;
                }
                FormatFreeStyle(_ws, "M", CurrRow, _LightBox_TitleColor, _LightBox_OutideColor, _LightBox_TextColor, 500, HorizontalAlignmentStyle.Center, false, "", false, 12, 12, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.None);

                if (LstGamingProduct.Count() > 0 && LstGamingProduct.Where(q => q.wType == _typeCodeLst[_cnt] && q.wLocation == "vietnam" && q.wHasCNY == "Y").Count() > 0) {
                    _LightBox_TitleColor = _LightBox_TitleColor_On;
                    _LightBox_TextColor = _LightBox_TextColor_On;
                    _LightBox_OutideColor = _LightBox_OutideColor_On;
                } else {
                    _LightBox_TitleColor = _LightBox_TitleColor_Off;
                    _LightBox_TextColor = _LightBox_TextColor_Off;
                    _LightBox_OutideColor = _LightBox_OutideColor_Off;
                }
                FormatFreeStyle(_ws, "N", CurrRow, _LightBox_TitleColor, _LightBox_OutideColor, _LightBox_TextColor, 450, HorizontalAlignmentStyle.Center, false, "", false, 13, 13, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Left);



                //korea
                _ws.Cells["P" + (CurrRow + 1)].Value = _type;
                _ws.Cells["Q" + (CurrRow + 1)].Value = _currCode;
                if (LstGamingProduct.Count() > 0 && LstGamingProduct.Where(q => q.wType == _typeCodeLst[_cnt] && q.wLocation == "korea" && q.wHasValue == "Y").Count() > 0) {
                    _LightBox_TitleColor = _LightBox_TitleColor_On;
                    _LightBox_TextColor = _LightBox_TextColor_On;
                    _LightBox_OutideColor = _LightBox_OutideColor_On;
                } else {
                    _LightBox_TitleColor = _LightBox_TitleColor_Off;
                    _LightBox_TextColor = _LightBox_TextColor_Off;
                    _LightBox_OutideColor = _LightBox_OutideColor_Off;
                }
                FormatFreeStyle(_ws, "P", CurrRow, _LightBox_TitleColor, _LightBox_OutideColor, _LightBox_TextColor, 450, HorizontalAlignmentStyle.Center, false, "", false, 15, 15, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.None);

                if (LstGamingProduct.Count() > 0 && LstGamingProduct.Where(q => q.wType == _typeCodeLst[_cnt] && q.wLocation == "korea" && q.wHasCNY == "Y").Count() > 0) {
                    _LightBox_TitleColor = _LightBox_TitleColor_On;
                    _LightBox_TextColor = _LightBox_TextColor_On;
                    _LightBox_OutideColor = _LightBox_OutideColor_On;
                } else {
                    _LightBox_TitleColor = _LightBox_TitleColor_Off;
                    _LightBox_TextColor = _LightBox_TextColor_Off;
                    _LightBox_OutideColor = _LightBox_OutideColor_Off;
                }
                FormatFreeStyle(_ws, "Q", CurrRow, _LightBox_TitleColor, _LightBox_OutideColor, _LightBox_TextColor, 450, HorizontalAlignmentStyle.Center, false, "", false, 16, 16, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Left);


                //cambodia

                _ws.Cells["T" + (CurrRow + 1)].Value = _type;
                _ws.Cells["U" + (CurrRow + 1)].Value = _currCode;
                if (LstGamingProduct.Count() > 0 && LstGamingProduct.Where(q => q.wType == _typeCodeLst[_cnt] && q.wLocation == "cambodia" && q.wHasValue == "Y").Count() > 0) {
                    _LightBox_TitleColor = _LightBox_TitleColor_On;
                    _LightBox_TextColor = _LightBox_TextColor_On;
                    _LightBox_OutideColor = _LightBox_OutideColor_On;
                } else {
                    _LightBox_TitleColor = _LightBox_TitleColor_Off;
                    _LightBox_TextColor = _LightBox_TextColor_Off;
                    _LightBox_OutideColor = _LightBox_OutideColor_Off;
                }
                FormatFreeStyle(_ws, "T", CurrRow, _LightBox_TitleColor, _LightBox_OutideColor, _LightBox_TextColor, 500, HorizontalAlignmentStyle.Center, false, "", false, 19, 19, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.None);

                if (LstGamingProduct.Count() > 0 && LstGamingProduct.Where(q => q.wType == _typeCodeLst[_cnt] && q.wLocation == "cambodia" && q.wHasCNY == "Y").Count() > 0) {
                    _LightBox_TitleColor = _LightBox_TitleColor_On;
                    _LightBox_TextColor = _LightBox_TextColor_On;
                    _LightBox_OutideColor = _LightBox_OutideColor_On;
                } else {
                    _LightBox_TitleColor = _LightBox_TitleColor_Off;
                    _LightBox_TextColor = _LightBox_TextColor_Off;
                    _LightBox_OutideColor = _LightBox_OutideColor_Off;
                }
                FormatFreeStyle(_ws, "U", CurrRow, _LightBox_TitleColor, _LightBox_OutideColor, _LightBox_TextColor, 450, HorizontalAlignmentStyle.Center, false, "", false, 20, 20, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Left);

                //foreign
                _ws.Cells["X" + (CurrRow + 1)].Value = _type;
                _ws.Cells["Y" + (CurrRow + 1)].Value = _currCode;
                if (LstGamingProduct.Count() > 0 && LstGamingProduct.Where(q => q.wType == _typeCodeLst[_cnt] && q.wLocation == "foreign" && q.wHasValue == "Y").Count() > 0) {
                    _LightBox_TitleColor = _LightBox_TitleColor_On;
                    _LightBox_TextColor = _LightBox_TextColor_On;
                    _LightBox_OutideColor = _LightBox_OutideColor_On;
                } else {
                    _LightBox_TitleColor = _LightBox_TitleColor_Off;
                    _LightBox_TextColor = _LightBox_TextColor_Off;
                    _LightBox_OutideColor = _LightBox_OutideColor_Off;
                }
                FormatFreeStyle(_ws, "X", CurrRow, _LightBox_TitleColor, _LightBox_OutideColor, _LightBox_TextColor, 500, HorizontalAlignmentStyle.Center, false, "", false, 23, 23, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.None);

                if (LstGamingProduct.Count() > 0 && LstGamingProduct.Where(q => q.wType == _typeCodeLst[_cnt] && q.wLocation == "foreign" && q.wHasCNY == "Y").Count() > 0) {
                    _LightBox_TitleColor = _LightBox_TitleColor_On;
                    _LightBox_TextColor = _LightBox_TextColor_On;
                    _LightBox_OutideColor = _LightBox_OutideColor_On;
                } else {
                    _LightBox_TitleColor = _LightBox_TitleColor_Off;
                    _LightBox_TextColor = _LightBox_TextColor_Off;
                    _LightBox_OutideColor = _LightBox_OutideColor_Off;
                }
                FormatFreeStyle(_ws, "Y", CurrRow, _LightBox_TitleColor, _LightBox_OutideColor, _LightBox_TextColor, 450, HorizontalAlignmentStyle.Center, false, "", false, 24, 24, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight, MultipleBorders.Left);

                _ws.Cells["A" + (CurrRow + 1)].Row.Height += _height;
                _cnt++;
            }

            //Update it back 

            _ws.Cells["A" + (_LightBox_RowNo + 1)].Row.Height = _ws.Cells["A" + (_LightBox_RowNo + 1)].Row.Height + 800;
            _ws.Cells["D" + (_LightBox_RowNo + 1)].Value = Lang.txtMacau;
            _ws.Cells["G" + (_LightBox_RowNo + 1)].Value = Lang.txtManila;
            _ws.Cells["J" + (_LightBox_RowNo + 1)].Value = Lang.txtAustralia;
            _ws.Cells["M" + (_LightBox_RowNo + 1)].Value = Lang.txtVietnam;
            _ws.Cells["P" + (_LightBox_RowNo + 1)].Value = Lang.txtKorea;
            _ws.Cells["T" + (_LightBox_RowNo + 1)].Value = Lang.txtCambodia;
            _ws.Cells["X" + (_LightBox_RowNo + 1)].Value = Lang.txtForeignPoint;

            if (LstGamingProduct.Count() > 0 && LstGamingProduct.Where(q => q.wLocation == "macau" && (q.wHasValue == "Y" || q.wHasCNY == "Y")).Count() > 0) {
                _LightBox_TitleColor = _LightBox_TitleColor_On;
                _LightBox_TextColor = _LightBox_Hdr_TextColor_On;
                _LightBox_OutideColor = _LightBox_OutideColor_On;
            } else {
                _LightBox_TitleColor = _LightBox_TitleColor_Off;
                _LightBox_TextColor = _LightBox_TextColor_Off;
                _LightBox_OutideColor = _LightBox_OutideColor_Off;
            }
            FormatFreeStyle(_ws, "D", _LightBox_RowNo, _LightBox_TitleColor, _LightBox_OutideColor, _LightBox_TextColor, 500, HorizontalAlignmentStyle.Center, false, "", true, 3, 4, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight, MultipleBorders.Bottom);

            if (LstGamingProduct.Count() > 0 && LstGamingProduct.Where(q => q.wLocation == "philippines" && (q.wHasValue == "Y" || q.wHasCNY == "Y")).Count() > 0) {
                _LightBox_TitleColor = _LightBox_TitleColor_On;
                _LightBox_TextColor = _LightBox_Hdr_TextColor_On;
                _LightBox_OutideColor = _LightBox_OutideColor_On;
            } else {
                _LightBox_TitleColor = _LightBox_TitleColor_Off;
                _LightBox_TextColor = _LightBox_TextColor_Off;
                _LightBox_OutideColor = _LightBox_OutideColor_Off;
            }
            FormatFreeStyle(_ws, "G", _LightBox_RowNo, _LightBox_TitleColor, _LightBox_OutideColor, _LightBox_TextColor, 500, HorizontalAlignmentStyle.Center, false, "", true, 6, 7, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight, MultipleBorders.Bottom);

            if (LstGamingProduct.Count() > 0 && LstGamingProduct.Where(q => q.wLocation == "australia" && (q.wHasValue == "Y" || q.wHasCNY == "Y")).Count() > 0) {
                _LightBox_TitleColor = _LightBox_TitleColor_On;
                _LightBox_TextColor = _LightBox_Hdr_TextColor_On;
                _LightBox_OutideColor = _LightBox_OutideColor_On;
            } else {
                _LightBox_TitleColor = _LightBox_TitleColor_Off;
                _LightBox_TextColor = _LightBox_TextColor_Off;
                _LightBox_OutideColor = _LightBox_OutideColor_Off;
            }

            FormatFreeStyle(_ws, "J", _LightBox_RowNo, _LightBox_TitleColor, _LightBox_OutideColor, _LightBox_TextColor, 500, HorizontalAlignmentStyle.Center, false, "", true, 9, 10, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight, MultipleBorders.Bottom);

            if (LstGamingProduct.Count() > 0 && LstGamingProduct.Where(q => q.wLocation == "vietnam" && (q.wHasValue == "Y" || q.wHasCNY == "Y")).Count() > 0) {
                _LightBox_TitleColor = _LightBox_TitleColor_On;
                _LightBox_TextColor = _LightBox_Hdr_TextColor_On;
                _LightBox_OutideColor = _LightBox_OutideColor_On;
            } else {
                _LightBox_TitleColor = _LightBox_TitleColor_Off;
                _LightBox_TextColor = _LightBox_TextColor_Off;
                _LightBox_OutideColor = _LightBox_OutideColor_Off;
            }
            FormatFreeStyle(_ws, "M", _LightBox_RowNo, _LightBox_TitleColor, _LightBox_OutideColor, _LightBox_TextColor, 500, HorizontalAlignmentStyle.Center, false, "", true, 12, 13, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight, MultipleBorders.Bottom);

            if (LstGamingProduct.Count() > 0 && LstGamingProduct.Where(q => q.wLocation == "korea" && (q.wHasValue == "Y" || q.wHasCNY == "Y")).Count() > 0) {
                _LightBox_TitleColor = _LightBox_TitleColor_On;
                _LightBox_TextColor = _LightBox_Hdr_TextColor_On;
                _LightBox_OutideColor = _LightBox_OutideColor_On;
            } else {
                _LightBox_TitleColor = _LightBox_TitleColor_Off;
                _LightBox_TextColor = _LightBox_TextColor_Off;
                _LightBox_OutideColor = _LightBox_OutideColor_Off;
            }
            FormatFreeStyle(_ws, "P", _LightBox_RowNo, _LightBox_TitleColor, _LightBox_OutideColor, _LightBox_TextColor, 500, HorizontalAlignmentStyle.Center, false, "", true, 15, 16, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight, MultipleBorders.Bottom);

            if (LstGamingProduct.Count() > 0 && LstGamingProduct.Where(q => q.wLocation == "cambodia" && (q.wHasValue == "Y" || q.wHasCNY == "Y")).Count() > 0) {
                _LightBox_TitleColor = _LightBox_TitleColor_On;
                _LightBox_TextColor = _LightBox_Hdr_TextColor_On;
                _LightBox_OutideColor = _LightBox_OutideColor_On;
            } else {
                _LightBox_TitleColor = _LightBox_TitleColor_Off;
                _LightBox_TextColor = _LightBox_TextColor_Off;
                _LightBox_OutideColor = _LightBox_OutideColor_Off;
            }
            FormatFreeStyle(_ws, "T", _LightBox_RowNo, _LightBox_TitleColor, _LightBox_OutideColor, _LightBox_TextColor, 500, HorizontalAlignmentStyle.Center, false, "", true, 19, 20, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight, MultipleBorders.Bottom);

            if (LstGamingProduct.Count() > 0 && LstGamingProduct.Where(q => q.wLocation == "foreign" && (q.wHasValue == "Y" || q.wHasCNY == "Y")).Count() > 0) {
                _LightBox_TitleColor = _LightBox_TitleColor_On;
                _LightBox_TextColor = _LightBox_Hdr_TextColor_On;
                _LightBox_OutideColor = _LightBox_OutideColor_On;
            } else {
                _LightBox_TitleColor = _LightBox_TitleColor_Off;
                _LightBox_TextColor = _LightBox_TextColor_Off;
                _LightBox_OutideColor = _LightBox_OutideColor_Off;
            }
            FormatFreeStyle(_ws, "X", _LightBox_RowNo, _LightBox_TitleColor, _LightBox_OutideColor, _LightBox_TextColor, 500, HorizontalAlignmentStyle.Center, false, "", true, 23, 24, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight, MultipleBorders.Bottom);

            //   _ws.Cells["A" + (_LightBox_RowNo + 1)].Row.Height += _height;

            #endregion

            CurrRow++;


            #endregion

            // 投訴/需求
            #region 投訴/需求
            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtComplain_Request;
            FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 0, 25, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            _ws.Cells["A" + (CurrRow + 1)].Row.Height = _MainTitle_RowHeight;

            CurrRow += 2;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtUntreatedComplaint + ":";       //未完成的投訴
            _ws.Cells["I" + (CurrRow + 1)].Value = (LstCountInfo.Count > 0) ? LstCountInfo.Where(q => q.wType == "COMPLAINT").Select(s => s.wCnt).FirstOrDefault() : 0;
            _ws.Cells["Q" + (CurrRow + 1)].Value = Lang.txtUntreatedAdvice + ":";
            _ws.Cells["R" + (CurrRow + 1)].Value = (LstCountInfo.Count > 0) ? LstCountInfo.Where(q => q.wType == "ADVICE").Select(s => s.wCnt).FirstOrDefault() : 0;

            FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 500, HorizontalAlignmentStyle.Right, false, "", true, 1, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "I", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 7, 10);
            FormatFreeStyle(_ws, "Q", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 500, HorizontalAlignmentStyle.Right, false, "", true, 11, 16, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "R", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 17, 25);

            _ws.Cells["A" + (CurrRow + 1)].Row.Height = _MainTitle_RowHeight;

            #endregion

        }

        private void Profile_History(string pPrintDate, string pYear, ExcelWorksheet _ws, List<GetRptMDV4WinLossInfoResult> LstMDInfo, List<GetRptMDV4EAgentMDOtherInfoResult> LstProfileHistory) {
            int CurrRow = 0;
            int _MainTitle_RowHeight = 1425;
            Color _TitleBackColor = Color.FromArgb(249, 249, 249);
            Color _SubMainTitleColor = Color.FromArgb(189, 189, 189);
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

            _ws.Columns[0].Width = 1123;           //A
            _ws.Columns[1].Width = 3370;           //B
            _ws.Columns[2].Width = 5617;           //C
            _ws.Columns[3].Width = 1685;           //D
            _ws.Columns[4].Width = 7865;           //E
            _ws.Columns[5].Width = 2808;           //F
            _ws.Columns[6].Width = 561;            //G
            _ws.Columns[7].Width = 5617;           //H
            _ws.Columns[8].Width = 1123;           //I
            _ws.Columns[9].Width = 3370;           //J
            _ws.Columns[10].Width = 2247;          //K
            _ws.Columns[11].Width = 2247;          //L
            _ws.Columns[12].Width = 4494;          //M
            _ws.Columns[13].Width = 3370;          //N
            _ws.Columns[14].Width = 3370;          //O
            _ws.Columns[15].Width = 1123;          //P


            //_ws.Columns[16].Width = 40 * 50;          //Q
            //_ws.Columns[17].Width = 8 * 50;           //R
            //_ws.Columns[18].Width = 0;           //S
            //_ws.Columns[19].Width = 40 * 50;          //T
            //_ws.Columns[20].Width = 40 * 50;          //U
            //_ws.Columns[21].Width = 0;                //V
            //_ws.Columns[22].Width = 8 * 50;           //W
            //_ws.Columns[23].Width = 40 * 50;          //X
            //_ws.Columns[24].Width = 40 * 50;          //Y
            //_ws.Columns[25].Width = 8 * 50;           //Z


            /*
            _ws.Cells["E1"].Value = Lang.global_txtAgentInfo;
            _ws.Cells["P1"].Value = pUpdBy + Environment.NewLine + pPrintDate;
            FormatFreeStyle(_ws, "A", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 480, HorizontalAlignmentStyle.Center, true, "N", false, 0, 5, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "E", 0, _TitleBackColor, _TitleBackColor, _TitleTextColor, 440, HorizontalAlignmentStyle.Center, false, "", true, 4, 10);
            FormatFreeStyle(_ws, "L", 0, _TitleBackColor, _TitleBackColor, _TitleTextColor, 280, HorizontalAlignmentStyle.Right, false, "", true, 11, 15);


            _ws.Cells["H1"].Row.Height = _ws.Cells["H1"].Row.Height + 800;
            _ws.NamedRanges.SetPrintTitles(_ws.Rows[0], 1);*/

            _ws.Cells["J1"].Value = Lang.global_txtAgentInfo;
            _ws.Cells["P1"].Value = pUpdBy + Environment.NewLine + pPrintDate;
            FormatFreeStyle(_ws, "A", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 640, HorizontalAlignmentStyle.Center,
             true, "J", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "E", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 640, HorizontalAlignmentStyle.Center,
             false, "", true, 4, 10, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "P", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 320, HorizontalAlignmentStyle.Right,
                false, "", true, 11, 15, true, pWrapTextheight: 1);
            _ws.Cells["P1"].Style.Indent += 1;
            _ws.NamedRanges.SetPrintTitles(_ws.Rows[0], 1);
            CurrRow++;


            // 過往博彩經驗歷史
            #region

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtGamingHistory;
            _ws.Cells["P" + (CurrRow + 1)].Value = Lang.txtIntermediaryGamingYears + " " +
                        ((LstMDInfo.Count() > 0 && !string.IsNullOrEmpty(LstMDInfo.Select(s => s.wAgentExperience).FirstOrDefault())) ?
                                IntermediaryGamingYearsOptLst.Options.Where(q => q.Key == LstMDInfo.Select(s => s.wAgentExperience).FirstOrDefault()).Select(s => s.Title).FirstOrDefault() : ("[" + Lang.txtNoRelativeData + "]")) + " ";
            FormatFreeStyle(_ws, "A", CurrRow, _SubMainTitleColor, _SubMainTitleColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "B", CurrRow, _SubMainTitleColor, _SubMainTitleColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 1, 4, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "P", CurrRow, _SubMainTitleColor, _SubMainTitleColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Right, false, "", true, 5, 15, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            _ws.Cells["A" + (CurrRow + 1)].Row.Height = _MainTitle_RowHeight;

            #endregion


            #region 營運經驗
            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtOperateExp;
            FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor, _SubTitleColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 1, 15, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            _ws.Cells["A" + (CurrRow + 1)].Row.Height = _MainTitle_RowHeight;

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wTime;
            _ws.Cells["D" + (CurrRow + 1)].Value = Lang.txtCasino;
            _ws.Cells["F" + (CurrRow + 1)].Value = Lang.txtAgentNameAndCode;
            _ws.Cells["I" + (CurrRow + 1)].Value = Lang.txtHighestOperate + Environment.NewLine + Lang.global_txtAmount10k;
            _ws.Cells["M" + (CurrRow + 1)].Value = Lang.txtAvgOperate + Environment.NewLine + Lang.global_txtAmount10k;
            _ws.Cells["O" + (CurrRow + 1)].Value = Lang.wCurrCode;

            FormatFreeStyle(_ws, "A", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 2, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "D", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 3, 4, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "F", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 5, 7, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "I", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 8, 10, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "M", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 11, 13, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "O", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 14, 14, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "P", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 15, 15, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            _ws.Cells["A" + (CurrRow + 1)].Row.Height = 1500;

            // Loop Data

            if (LstProfileHistory.Where(q => q.wCategory == "OPERATE").Count() > 0) {

                foreach (GetRptMDV4EAgentMDOtherInfoResult _rc in LstProfileHistory.Where(q => q.wCategory == "OPERATE").ToList().OrderBy(s => s.wSeq)) {
                    CurrRow++;
                    _ws.Cells["B" + (CurrRow + 1)].Value = (_rc.wStartDateTime.Value == null ? "" : _rc.wStartDateTime.Value.ToString("yyyy-MM")) + Lang.txtTo + Environment.NewLine +
                                                           (_rc.wEndDateTime.Value == null ? "" : _rc.wEndDateTime.Value.ToString("yyyy-MM"));

                    //_ws.Cells["D" + (CurrRow + 1)].Value = (!string.IsNullOrEmpty(_rc.wOtherComp) ? (SysInfo.mLookup.Where(q => q.wType == "MDCOMP" && q.wCode == _rc.wOtherComp).Select(s => s.wTitle).FirstOrDefault()) : "-");
                    _ws.Cells["D" + (CurrRow + 1)].Value = (!string.IsNullOrEmpty(_rc.wOtherCompName) ? _rc.wOtherCompName : "-");
                    _ws.Cells["F" + (CurrRow + 1)].Value = (!string.IsNullOrEmpty(_rc.wAgentCode) ? _rc.wAgentCode : "-");
                    _ws.Cells["I" + (CurrRow + 1)].Value = FormatAgentInfoAmount(_rc.wOperateTopAmt);
                    _ws.Cells["M" + (CurrRow + 1)].Value = FormatAgentInfoAmount(_rc.wOperateAvgAmt);
                    _ws.Cells["O" + (CurrRow + 1)].Value = _rc.wCurrCode;

                    FormatFreeStyle(_ws, "A", CurrRow, _TitleBackColor, Color.White, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 350, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
                    FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, Color.White, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 2, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 350, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
                    FormatFreeStyle(_ws, "D", CurrRow, _TitleBackColor, Color.White, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 3, 4, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 350, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
                    FormatFreeStyle(_ws, "F", CurrRow, _TitleBackColor, Color.White, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 5, 7, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 350, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
                    FormatFreeStyle(_ws, "I", CurrRow, _TitleBackColor, Color.White, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 8, 10, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 350, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
                    FormatFreeStyle(_ws, "M", CurrRow, _TitleBackColor, Color.White, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 11, 13, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 350, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
                    FormatFreeStyle(_ws, "O", CurrRow, _TitleBackColor, Color.White, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 14, 14, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 350, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
                    FormatFreeStyle(_ws, "P", CurrRow, _TitleBackColor, Color.White, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 15, 15, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 350, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);


                    _ws.Cells["A" + (CurrRow + 1)].Row.Height += 500;

                }
            } else {
                CurrRow++;
                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtNoRelativeData;
                FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 15);
                CurrRow++;
            }
            #endregion


            #region 其他廳轉碼
            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtOtherCageRolling;
            FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor, _SubTitleColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 1, 15, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            _ws.Cells["A" + (CurrRow + 1)].Row.Height = _MainTitle_RowHeight;

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wTime;
            _ws.Cells["E" + (CurrRow + 1)].Value = Lang.txtCasino;
            _ws.Cells["H" + (CurrRow + 1)].Value = Lang.txtAgentNameAndCode;
            _ws.Cells["K" + (CurrRow + 1)].Value = Lang.txtYearRollingM;
            _ws.Cells["O" + (CurrRow + 1)].Value = Lang.wCurrCode;

            FormatFreeStyle(_ws, "A", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 3, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "E", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 4, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "H", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 7, 9, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "K", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 10, 13, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "O", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 14, 14, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "P", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 15, 15, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            _ws.Cells["A" + (CurrRow + 1)].Row.Height = 1500;

            if (LstProfileHistory.Where(q => q.wCategory == "OTHERROLLING").Count() > 0) {

                foreach (GetRptMDV4EAgentMDOtherInfoResult _rc in LstProfileHistory.Where(q => q.wCategory == "OTHERROLLING").ToList().OrderBy(s => s.wSeq)) {
                    CurrRow++;
                    _ws.Cells["B" + (CurrRow + 1)].Value = (_rc.wStartDateTime.Value == null ? "" : _rc.wStartDateTime.Value.ToString("yyyy-MM")) + Lang.txtTo + Environment.NewLine +
                                                           (_rc.wEndDateTime.Value == null ? "" : _rc.wEndDateTime.Value.ToString("yyyy-MM"));

                    //_ws.Cells["E" + (CurrRow + 1)].Value = (!string.IsNullOrEmpty(_rc.wOtherComp) ? (SysInfo.mLookup.Where(q => q.wType == "MDCOMP" && q.wCode == _rc.wOtherComp).Select(s => s.wTitle).FirstOrDefault()) : "-");
                    _ws.Cells["E" + (CurrRow + 1)].Value = (!string.IsNullOrEmpty(_rc.wOtherCompName) ? _rc.wOtherCompName : "-");
                    _ws.Cells["H" + (CurrRow + 1)].Value = (!string.IsNullOrEmpty(_rc.wAgentCode) ? _rc.wAgentCode : "-");
                    _ws.Cells["K" + (CurrRow + 1)].Value = FormatAgentInfoAmount(_rc.wRollingMonthAmt);
                    _ws.Cells["O" + (CurrRow + 1)].Value = _rc.wCurrCode;

                    FormatFreeStyle(_ws, "A", CurrRow, _TitleBackColor, Color.White, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 350, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
                    FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, Color.White, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 3, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 350, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
                    FormatFreeStyle(_ws, "E", CurrRow, _TitleBackColor, Color.White, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 4, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 350, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
                    FormatFreeStyle(_ws, "H", CurrRow, _TitleBackColor, Color.White, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 7, 9, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 350, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
                    FormatFreeStyle(_ws, "K", CurrRow, _TitleBackColor, Color.White, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 10, 13, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 350, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
                    FormatFreeStyle(_ws, "O", CurrRow, _TitleBackColor, Color.White, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 14, 14, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 350, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
                    FormatFreeStyle(_ws, "P", CurrRow, _TitleBackColor, Color.White, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 15, 15, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 350, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
                    _ws.Cells["A" + (CurrRow + 1)].Row.Height += 500;

                }
            } else {
                CurrRow++;
                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtNoRelativeData;
                FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 15);
                CurrRow++;
            }

            #endregion

            #region 其他賭廳有合作
            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtOtherCageCooperate;
            FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor, _SubTitleColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 1, 15, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            _ws.Cells["A" + (CurrRow + 1)].Row.Height = _MainTitle_RowHeight;

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wTime;
            _ws.Cells["E" + (CurrRow + 1)].Value = Lang.txtCasinoPartner;
            _ws.Cells["G" + (CurrRow + 1)].Value = Lang.txtCommissionSetting;
            _ws.Cells["J" + (CurrRow + 1)].Value = Lang.txtCooperateContent;


            FormatFreeStyle(_ws, "A", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 3, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "E", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 4, 5, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "G", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 6, 8, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "J", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 9, 15, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            _ws.Cells["A" + (CurrRow + 1)].Row.Height = 1500;

            if (LstProfileHistory.Where(q => q.wCategory == "OTHERCASINO").Count() > 0) {

                foreach (GetRptMDV4EAgentMDOtherInfoResult _rc in LstProfileHistory.Where(q => q.wCategory == "OTHERCASINO").ToList().OrderBy(s => s.wSeq)) {
                    CurrRow++;
                    _ws.Cells["B" + (CurrRow + 1)].Value = (_rc.wStartDateTime.Value == null ? "" : _rc.wStartDateTime.Value.ToString("yyyy-MM")) + Lang.txtTo + Environment.NewLine +
                                                           (_rc.wEndDateTime.Value == null ? "" : _rc.wEndDateTime.Value.ToString("yyyy-MM"));

                    _ws.Cells["E" + (CurrRow + 1)].Value = (!string.IsNullOrEmpty(_rc.wOtherCompName) ? _rc.wOtherCompName : "-");
                    _ws.Cells["H" + (CurrRow + 1)].Value = (!string.IsNullOrEmpty(_rc.wDetailValue) ? _rc.wDetailValue : "-");
                    _ws.Cells["J" + (CurrRow + 1)].Value = _rc.wDetailRemark;


                    FormatFreeStyle(_ws, "A", CurrRow, _TitleBackColor, Color.White, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 350, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
                    FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, Color.White, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 3, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 350, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
                    FormatFreeStyle(_ws, "E", CurrRow, _TitleBackColor, Color.White, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 4, 5, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 350, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
                    FormatFreeStyle(_ws, "G", CurrRow, _TitleBackColor, Color.White, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 6, 8, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 350, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
                    FormatFreeStyle(_ws, "J", CurrRow, _TitleBackColor, Color.White, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 9, 15, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 350, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);


                    _ws.Cells["A" + (CurrRow + 1)].Row.Height += 500;

                }
            } else {
                CurrRow++;
                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtNoRelativeData;
                FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 15);
                CurrRow++;
            }

            #endregion

            #region 賭廳有借貸額
            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtCageCredit;
            FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "B", CurrRow, _SubTitleColor, _SubTitleColor, _TitleTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 1, 15, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            _ws.Cells["A" + (CurrRow + 1)].Row.Height = _MainTitle_RowHeight;

            CurrRow++;
            _ws.Cells["B" + (CurrRow + 1)].Value = Lang.wTime;
            _ws.Cells["E" + (CurrRow + 1)].Value = Lang.txtCasino;
            _ws.Cells["H" + (CurrRow + 1)].Value = Lang.txtMarkerAmount10K;
            _ws.Cells["L" + (CurrRow + 1)].Value = Lang.txtArrears_M;
            _ws.Cells["O" + (CurrRow + 1)].Value = Lang.wCurrCode;

            FormatFreeStyle(_ws, "A", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 3, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "E", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 4, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "H", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 7, 9, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "L", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 10, 13, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "O", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 14, 14, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "P", CurrRow, _GridHeaderColor, _GridHeaderColor, _TitleTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 15, 15, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            _ws.Cells["A" + (CurrRow + 1)].Row.Height = 1500;

            if (LstProfileHistory.Where(q => q.wCategory == "CASINOCREDIT").Count() > 0) {

                foreach (GetRptMDV4EAgentMDOtherInfoResult _rc in LstProfileHistory.Where(q => q.wCategory == "CASINOCREDIT").ToList().OrderBy(s => s.wSeq)) {
                    CurrRow++;
                    _ws.Cells["B" + (CurrRow + 1)].Value = (_rc.wStartDateTime.Value == null ? "" : _rc.wStartDateTime.Value.ToString("yyyy-MM")) + Lang.txtTo + Environment.NewLine +
                                                           (_rc.wEndDateTime.Value == null ? "" : _rc.wEndDateTime.Value.ToString("yyyy-MM"));

                    _ws.Cells["E" + (CurrRow + 1)].Value = (!string.IsNullOrEmpty(_rc.wOtherCompName) ? _rc.wOtherCompName : "-");  // (!string.IsNullOrEmpty(_rc.wOtherComp) ? (SysInfo.mLookup.Where(q => q.wType == "MDCOMP" && q.wCode == _rc.wOtherComp).Select(s => s.wTitle).FirstOrDefault()) : "-");
                    _ws.Cells["H" + (CurrRow + 1)].Value = FormatAgentInfoAmount(_rc.wCreditAmt);
                    _ws.Cells["K" + (CurrRow + 1)].Value = FormatAgentInfoAmount(_rc.wOutstandingAmt);
                    _ws.Cells["O" + (CurrRow + 1)].Value = _rc.wCurrCode;

                    FormatFreeStyle(_ws, "A", CurrRow, _TitleBackColor, Color.White, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 350, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
                    FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, Color.White, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 3, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 350, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
                    FormatFreeStyle(_ws, "E", CurrRow, _TitleBackColor, Color.White, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 4, 6, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 350, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
                    FormatFreeStyle(_ws, "H", CurrRow, _TitleBackColor, Color.White, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 7, 9, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 350, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
                    FormatFreeStyle(_ws, "L", CurrRow, _TitleBackColor, Color.White, _ValueTextColor, 350, HorizontalAlignmentStyle.Left, false, "", true, 10, 13, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 350, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
                    FormatFreeStyle(_ws, "O", CurrRow, _TitleBackColor, Color.White, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 14, 14, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 350, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
                    FormatFreeStyle(_ws, "P", CurrRow, _TitleBackColor, Color.White, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 15, 15, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 350, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
                    _ws.Cells["A" + (CurrRow + 1)].Row.Height += 500;
                }
            } else {
                CurrRow++;
                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtNoRelativeData;
                FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 15);
                CurrRow++;
            }

            #endregion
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

        private void CheckInInfo(string pPrintDate, string pYear, ExcelWorksheet _ws, List<GetRptMDV4CheckInInfoResult> LstCheckInInfo, List<GetRptMDV4LastTranLstResult> LstLastTran, List<GetRptMDV4WinLossInfoResult> LstWinLossInfo) {
            int CurrRow = 0;
            int _MainTitle_RowHeight = 1425;
            Color _TitleBackColor = Color.FromArgb(138, 66, 66);
            Color _SubMainTitleColor = Color.FromArgb(206, 182, 182);
            Color _SubMainTextColor = Color.FromArgb(79, 74, 67);
            Color _SubTitleColor = Color.FromArgb(204, 204, 204);
            Color _GridHeaderColor = Color.FromArgb(228, 220, 220);
            Color _GridHeaderTextColor = Color.FromArgb(151, 151, 151);

            Color _TitleTextColor = Color.FromArgb(239, 239, 239);
            Color _ValueTextColor = Color.FromArgb(136, 136, 136);

            Color _ItemBackColor = Color.FromArgb(255, 255, 255);
            Color _ItemTextColor = Color.FromArgb(138, 66, 66);

            Color _GridHeaderColor_Eat = Color.FromArgb(217, 130, 201);
            Color _GridHeaderColor_Live = Color.FromArgb(229, 183, 93);
            Color _GridHeaderColor_Travel = Color.FromArgb(211, 91, 94);
            Color _GridHeaderColor_Brand = Color.FromArgb(110, 158, 58);
            Color _GridHeaderColor_Entertainment = Color.FromArgb(97, 199, 213);
            Color _GridHeaderColor_Personal = Color.FromArgb(228, 147, 148);

            //{ "D", "F", "H", "J" };
            _ws.Columns[0].Width = 0;             //A
            _ws.Columns[1].Width = 857;           //B
            _ws.Columns[2].Width = 8571;          //C
            _ws.Columns[3].Width = 3571 - 800;      //D
            _ws.Columns[4].Width = 285;           //E
            _ws.Columns[5].Width = 3571 - 800;      //F
            _ws.Columns[6].Width = 285;           //G
            _ws.Columns[7].Width = 3571 - 800;      //H
            _ws.Columns[8].Width = 285;           //I
            _ws.Columns[9].Width = 3571 - 800;      //J
            _ws.Columns[10].Width = 1571 + 3200;    //K
            _ws.Columns[11].Width = 2142;         //L
            _ws.Columns[12].Width = 3000;         //M
            _ws.Columns[13].Width = 2857;         //N
            _ws.Columns[14].Width = 857;          //O
            _ws.Columns[15].Width = 3071;         //P
            _ws.Columns[16].Width = 4357;         //Q
            _ws.Columns[17].Width = 5714;         //R
            _ws.Columns[18].Width = 500;          //S
            _ws.Columns[19].Width = 0;          //T

            //_ws.Columns[20].Width = 40 * 50;          //U
            //_ws.Columns[21].Width = 0;                //V
            //_ws.Columns[22].Width = 8 * 50;           //W
            //_ws.Columns[23].Width = 40 * 50;          //X
            //_ws.Columns[24].Width = 40 * 50;          //Y
            //_ws.Columns[25].Width = 8 * 50;           //Z

            /*
            _ws.Cells["E1"].Value = Lang.txtCheckInInfo;
            _ws.Cells["T1"].Value = pUpdBy + Environment.NewLine + pPrintDate;
            FormatFreeStyle(_ws, "A", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 480, HorizontalAlignmentStyle.Center, true, "N", false, 0, 3, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "E", 0, _TitleBackColor, _TitleBackColor, _TitleTextColor, 440, HorizontalAlignmentStyle.Center, false, "", true, 4, 13);
            FormatFreeStyle(_ws, "O", 0, _TitleBackColor, _TitleBackColor, _TitleTextColor, 280, HorizontalAlignmentStyle.Right, false, "", true, 14, 19);
            

            _ws.Cells["H1"].Row.Height = _ws.Cells["H1"].Row.Height + 800;
            _ws.NamedRanges.SetPrintTitles(_ws.Rows[0], 1);*/

            //pUpdBy = "testtet";

            _ws.Cells["E1"].Value = Lang.txtCheckInInfo;
            _ws.Cells["T1"].Value = pUpdBy + Environment.NewLine + pPrintDate;
            FormatFreeStyle(_ws, "A", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 640, HorizontalAlignmentStyle.Center,
             true, "J", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "E", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 640, HorizontalAlignmentStyle.Center,
             false, "", true, 4, 13, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "O", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 320, HorizontalAlignmentStyle.Right,
                false, "", true, 14, 19, true, pWrapTextheight: 1);
            _ws.Cells["P1"].Style.Indent += 1;
            _ws.NamedRanges.SetPrintTitles(_ws.Rows[0], 1);
            CurrRow++;

            // 戶口入場分析
            #region
            Color _labelTextColor = _GridHeaderTextColor;
            Color _labelBackColor = _SubMainTitleColor;

            CurrRow++;
            // _ws.Cells["A" + (CurrRow + 1)].Row.Height = 200;

            // CurrRow++;

            _ws.Cells["C" + (CurrRow + 1)].Value = Lang.txtCheckInAnalysis;
            _ws.Cells["Q" + (CurrRow + 1)].Value = Lang.txtHKD + " | " + Lang.txtUnitM;

            //FormatFreeStyle(_ws, "A", CurrRow, _SubMainTitleColor, _SubMainTitleColor, _SubMainTextColor, 400, HorizontalAlignmentStyle.Left, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "B", CurrRow, _SubMainTitleColor, _SubMainTitleColor, _SubMainTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 1, 1, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "C", CurrRow, _SubMainTitleColor, _SubMainTitleColor, _SubMainTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 2, 15, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "Q", CurrRow, _SubMainTitleColor, _SubMainTitleColor, _SubMainTextColor, 400, HorizontalAlignmentStyle.Right, false, "", true, 16, 17, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight);
            FormatFreeStyle(_ws, "S", CurrRow, _SubMainTitleColor, _SubMainTitleColor, _SubMainTextColor, 550, HorizontalAlignmentStyle.Right, false, "", true, 18, 18, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);


            _ws.Cells["A" + (CurrRow + 1)].Row.Height = _MainTitle_RowHeight;


            if (LstCheckInInfo.Count > 0) {
                GetRptMDV4CheckInInfoResult _rc = LstCheckInInfo.FirstOrDefault();


                if ((LstCheckInInfo.Count() > 0 && !string.IsNullOrEmpty(_rc.wLabel) && !string.IsNullOrEmpty(_rc.wLabelTextColor))) {
                    CurrRow++;
                    _ws.Cells["A" + (CurrRow + 1)].Row.Height = 100;

                    CurrRow++;
                    _ws.Cells["P" + (CurrRow + 1)].Value = _rc.wLabel;

                    _labelTextColor = System.Drawing.ColorTranslator.FromHtml(_rc.wLabelTextColor);
                    _labelBackColor = System.Drawing.ColorTranslator.FromHtml(_rc.wLabelBGColor);

                    FormatFreeStyle(_ws, "A", CurrRow, _ItemBackColor, _ItemBackColor, _SubMainTextColor, 500, HorizontalAlignmentStyle.Left, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    FormatFreeStyle(_ws, "B", CurrRow, _ItemBackColor, _ItemBackColor, _SubMainTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 1, 14, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    FormatFreeStyle(_ws, "P", CurrRow, _labelBackColor, _labelBackColor, _labelTextColor, 500, HorizontalAlignmentStyle.Center, false, "", true, 15, 17, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    FormatFreeStyle(_ws, "S", CurrRow, _ItemBackColor, _ItemBackColor, _SubMainTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 18, 18, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    _ws.Cells["A" + (CurrRow + 1)].Row.Height += 500;
                }

                CurrRow++;
                _ws.Cells["A" + (CurrRow + 1)].Row.Height = 100;

                //週期活躍
                CurrRow++;

                _ws.Cells["C" + (CurrRow + 1)].Value = Lang.txtActivePeriodInDays;
                _ws.Cells["D" + (CurrRow + 1)].Value = _rc.wActivePeriodInDays + Lang.txtday;
                _ws.Cells["L" + (CurrRow + 1)].Value = Lang.txtAvgCheckinStayInDays;
                _ws.Cells["O" + (CurrRow + 1)].Value = FormatAgentInfoAmount((decimal)_rc.wAvgCheckinStayInDays) + Lang.txtday;
                FormatFreeStyle(_ws, "C", CurrRow, _ItemBackColor, _ItemBackColor, _ItemTextColor, 500, HorizontalAlignmentStyle.Left, false, "", false, 0, 1, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "D", CurrRow, _ItemBackColor, _ItemBackColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 3, 10, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "L", CurrRow, _ItemBackColor, _ItemBackColor, _ItemTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 11, 13, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "O", CurrRow, _ItemBackColor, _ItemBackColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 14, 18, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                _ws.Cells["A" + (CurrRow + 1)].Row.Height += 550;

                //累積入場次數
                CurrRow++;
                _ws.Cells["C" + (CurrRow + 1)].Value = Lang.txtCheckinCnt;
                _ws.Cells["D" + (CurrRow + 1)].Value = _rc.wRollCount + Lang.txtTimes;
                _ws.Cells["L" + (CurrRow + 1)].Value = Lang.txtAvgCheckinAmountHKD;
                _ws.Cells["O" + (CurrRow + 1)].Value = FormatAgentInfoAmount((decimal)_rc.wAvgCheckinAmountHKD, ConstantString.STR_AMT_FORMAT_PART_NOPOINT) + " " + Lang.global_txt10k;
                FormatFreeStyle(_ws, "C", CurrRow, _ItemBackColor, _ItemBackColor, _ItemTextColor, 500, HorizontalAlignmentStyle.Left, false, "", false, 0, 1, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "D", CurrRow, _ItemBackColor, _ItemBackColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 3, 10, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "L", CurrRow, _ItemBackColor, _ItemBackColor, _ItemTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 11, 13, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "O", CurrRow, _ItemBackColor, _ItemBackColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 14, 18, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                _ws.Cells["A" + (CurrRow + 1)].Row.Height += 550;

                //歷史總輸贏
                CurrRow++;
                _ws.Cells["C" + (CurrRow + 1)].Value = Lang.txtHistoryWinloss;
                _ws.Cells["D" + (CurrRow + 1)].Value = (_rc.wTotalWinLoss == 0) ? "0" : (FormatAgentInfoAmount((decimal)_rc.wTotalWinLoss, ConstantString.STR_AMT_FORMAT_PART_NOPOINT) + Lang.global_txt10k + " " + (_rc.wTotalWinLoss < 0 ? Lang.txtCustLoss : Lang.txtCustWin));
                _ws.Cells["L" + (CurrRow + 1)].Value = Lang.txtTotalWinlossRatio;
                _ws.Cells["O" + (CurrRow + 1)].Value = ((decimal)_rc.wTotalWinLossRolling).ToString(ConstantString.STR_AMT_FORMAT_ONE) + Lang.txtPercentageSign;
                FormatFreeStyle(_ws, "C", CurrRow, _ItemBackColor, _ItemBackColor, _ItemTextColor, 500, HorizontalAlignmentStyle.Left, false, "", false, 0, 1, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "D", CurrRow, _ItemBackColor, _ItemBackColor, _rc.wTotalWinLoss < 0 ? Color.Red : _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 3, 10, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "L", CurrRow, _ItemBackColor, _ItemBackColor, _ItemTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 11, 13, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "O", CurrRow, _ItemBackColor, _ItemBackColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 14, 18, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                _ws.Cells["A" + (CurrRow + 1)].Row.Height += 550;

                //歷史最高本金
                CurrRow++;
                _ws.Cells["C" + (CurrRow + 1)].Value = Lang.txtHighestCaptial;
                _ws.Cells["D" + (CurrRow + 1)].Value = FormatAgentInfoAmount((decimal)_rc.wMaxRollingKey, ConstantString.STR_AMT_FORMAT_PART_NOPOINT) + Lang.global_txt10k;
                FormatFreeStyle(_ws, "C", CurrRow, _ItemBackColor, _ItemBackColor, _ItemTextColor, 500, HorizontalAlignmentStyle.Left, false, "", false, 0, 1, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "D", CurrRow, _ItemBackColor, _ItemBackColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 3, 18, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                _ws.Cells["A" + (CurrRow + 1)].Row.Height += 550;

                CurrRow++;
                _ws.Cells["A" + (CurrRow + 1)].Row.Height = 100;

            } else {
                CurrRow++;
                _ws.Cells["A" + (CurrRow + 1)].Row.Height = 100;
                CurrRow++;
                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtNoRelativeData;
                FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 1, 18);
                CurrRow++;
                _ws.Cells["A" + (CurrRow + 1)].Row.Height = 100;
                CurrRow++;
            }



            #endregion

            #region 最近交易紀錄
            CurrRow++;
            _ws.Cells["C" + (CurrRow + 1)].Value = Lang.txtLastTranLst;
            //FormatFreeStyle(_ws, "A", CurrRow, _SubTitleColor, _SubTitleColor, _GridHeaderTextColor, 400, HorizontalAlignmentStyle.Left, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "B", CurrRow, _SubMainTitleColor, _SubMainTitleColor, _SubMainTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 1, 1, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "C", CurrRow, _SubMainTitleColor, _SubMainTitleColor, _SubMainTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 2, 18, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            _ws.Cells["A" + (CurrRow + 1)].Row.Height = _MainTitle_RowHeight;

            CurrRow++;
            _ws.Cells["C" + (CurrRow + 1)].Value = Lang.txtLatest5TranLst;
            _ws.Cells["G" + (CurrRow + 1)].Value = Lang.wTranType;
            _ws.Cells["N" + (CurrRow + 1)].Value = Lang.wServiceCounter;


            //FormatFreeStyle(_ws, "A", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHeaderTextColor, 350, HorizontalAlignmentStyle.Left, false, "", true, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHeaderTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 1, 1, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "C", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHeaderTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 2, 5, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "G", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHeaderTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 6, 12, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "N", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHeaderTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 13, 18, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            _ws.Cells["A" + (CurrRow + 1)].Row.Height += 800;

            // Loop Data

            if (LstLastTran.Count() > 0) {

                foreach (GetRptMDV4LastTranLstResult _rc in LstLastTran.ToList().OrderByDescending(s => s.wCurDateTime)) {
                    CurrRow++;
                    _ws.Cells["C" + (CurrRow + 1)].Value = _rc.wCurDateTime.Value == null ? "" : _rc.wCurDateTime.Value.ToString(ConstantString.STR_DATETIME);

                    _ws.Cells["G" + (CurrRow + 1)].Value = _rc.wTranType;
                    _ws.Cells["N" + (CurrRow + 1)].Value = _rc.wCompCName;

                    FormatFreeStyle(_ws, "C", CurrRow, _ItemBackColor, _ItemBackColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 2, 5, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 300, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
                    FormatFreeStyle(_ws, "G", CurrRow, _ItemBackColor, _ItemBackColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 6, 12, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 300, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
                    FormatFreeStyle(_ws, "N", CurrRow, _ItemBackColor, _ItemBackColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 13, 18, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 300, MultipleBorders.None, GemBox.Spreadsheet.LineStyle.None);
                    _ws.Cells["A" + (CurrRow + 1)].Row.Height += 550;
                }
                CurrRow++;
                _ws.Cells["A" + (CurrRow + 1)].Row.Height = 100;

            } else {
                CurrRow++;
                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtNoRelativeData;
                FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 1, 19);
                CurrRow++;
            }
            #endregion


            // 前行程資訊
            #region
            var agentIdentity = LstWinLossInfo.Select(s => s.wAgentIdentity).FirstOrDefault();

            if (agentIdentity == "GAMBLERS" || agentIdentity == "CREDIT_GAMBLERS" || agentIdentity == "SEC_GAMBLERS") {

                _ws.Cells["A" + (CurrRow + 1)].Row.Height = 200;

                CurrRow++;

                _ws.Cells["C" + (CurrRow + 1)].Value = Lang.txtLastTravelInfo;
                _ws.Cells["Q" + (CurrRow + 1)].Value = Lang.txtHKD + " | " + Lang.txtUnitM;

                //FormatFreeStyle(_ws, "A", CurrRow, _SubMainTitleColor, _SubMainTitleColor, _SubMainTextColor, 400, HorizontalAlignmentStyle.Left, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "B", CurrRow, _SubMainTitleColor, _SubMainTitleColor, _SubMainTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 1, 1, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "C", CurrRow, _SubMainTitleColor, _SubMainTitleColor, _SubMainTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 2, 15, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "Q", CurrRow, _SubMainTitleColor, _SubMainTitleColor, _SubMainTextColor, 400, HorizontalAlignmentStyle.Right, false, "", true, 16, 17, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.NormalWeight);
                FormatFreeStyle(_ws, "S", CurrRow, _SubMainTitleColor, _SubMainTitleColor, _SubMainTextColor, 550, HorizontalAlignmentStyle.Right, false, "", true, 18, 18, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                _ws.Cells["A" + (CurrRow + 1)].Row.Height = _MainTitle_RowHeight;



                if (LstCheckInInfo.Count > 0) {
                    GetRptMDV4CheckInInfoResult _rc = LstCheckInInfo.FirstOrDefault();
                    ReportInfo _info = new ReportInfo();
                    List<GetRptMDV4BookingCatLabelResult> _labelLst = new List<GetRptMDV4BookingCatLabelResult>();
                    _labelLst = _info.GetRptMDV4BookingCatLabel(pAgentCodeIn, _rc.wTripStartDateTime ?? DateTime.Now, _rc.wTripEndDateTime ?? DateTime.Now);

                    CurrRow++;
                    FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHeaderTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 18, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    _ws.Cells["A" + (CurrRow + 1)].Row.Height = 200;

                    CurrRow++;
                    _ws.Cells["C" + (CurrRow + 1)].Value = (_rc.wTripStartDateTime != null ? _rc.wTripStartDateTime.Value.ToString(ConstantString.STR_DATE) : "") + Lang.txtTo + (_rc.wTripEndDateTime != null ? _rc.wTripEndDateTime.Value.ToString(ConstantString.STR_DATE) : "");
                    _ws.Cells["R" + (CurrRow + 1)].Value = _rc.wTripPlayType == "WALKIN" ? Lang.txtWakIn : Lang.wBooking;
                    FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHeaderTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 1, 1, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    FormatFreeStyle(_ws, "C", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHeaderTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 2, 16, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    FormatFreeStyle(_ws, "R", CurrRow, _TitleBackColor, _TitleBackColor, !string.IsNullOrEmpty(_rc.wTripPlayType) ? _TitleTextColor : _GridHeaderTextColor, 350, HorizontalAlignmentStyle.Center, false, "", true, 17, 17, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    FormatFreeStyle(_ws, "S", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHeaderTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 18, 18, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    _ws.Cells["A" + (CurrRow + 1)].Row.Height += 500;

                    CurrRow++;
                    FormatFreeStyle(_ws, "B", CurrRow, _GridHeaderColor, _GridHeaderColor, _GridHeaderTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 1, 18, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    _ws.Cells["A" + (CurrRow + 1)].Row.Height = 200;

                    CurrRow++;
                    _ws.Cells["A" + (CurrRow + 1)].Row.Height = 200;

                    //場館
                    CurrRow++;

                    _ws.Cells["C" + (CurrRow + 1)].Value = Lang.wServiceCounter;
                    _ws.Cells["D" + (CurrRow + 1)].Value = _rc.wCompCName;
                    _ws.Cells["L" + (CurrRow + 1)].Value = Lang.txtTripTotWinLoss;
                    _ws.Cells["O" + (CurrRow + 1)].Value = (_rc.wTripWinLoss == 0) ? "0" : (FormatAgentInfoAmount((decimal)_rc.wTripWinLoss, ConstantString.STR_AMT_FORMAT) + Lang.global_txt10k + " " + (_rc.wTripWinLoss < 0 ? Lang.txtCustLoss : Lang.txtCustWin));
                    FormatFreeStyle(_ws, "C", CurrRow, _ItemBackColor, _ItemBackColor, _ItemTextColor, 500, HorizontalAlignmentStyle.Left, false, "", false, 2, 2, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    FormatFreeStyle(_ws, "D", CurrRow, _ItemBackColor, _ItemBackColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 3, 10, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    FormatFreeStyle(_ws, "L", CurrRow, _ItemBackColor, _ItemBackColor, _ItemTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 11, 13, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    FormatFreeStyle(_ws, "O", CurrRow, _ItemBackColor, _ItemBackColor, _rc.wTripWinLoss < 0 ? Color.Red : _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 14, 18, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    _ws.Cells["A" + (CurrRow + 1)].Row.Height += 550;

                    //本月入場
                    CurrRow++;
                    _ws.Cells["C" + (CurrRow + 1)].Value = Lang.txtMthCheckIn;
                    _ws.Cells["D" + (CurrRow + 1)].Value = Lang.global_txtNumber + (_rc.wRollCount ?? 0) + Lang.txtTimes;
                    _ws.Cells["L" + (CurrRow + 1)].Value = Lang.txtTripTotRolling;
                    _ws.Cells["O" + (CurrRow + 1)].Value = FormatAgentInfoAmount((decimal)(_rc.wTripRolling ?? 0), ConstantString.STR_AMT_FORMAT) + " " + Lang.global_txt10k;
                    FormatFreeStyle(_ws, "C", CurrRow, _ItemBackColor, _ItemBackColor, _ItemTextColor, 500, HorizontalAlignmentStyle.Left, false, "", false, 2, 2, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    FormatFreeStyle(_ws, "D", CurrRow, _ItemBackColor, _ItemBackColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 3, 10, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    FormatFreeStyle(_ws, "L", CurrRow, _ItemBackColor, _ItemBackColor, _ItemTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 11, 13, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    FormatFreeStyle(_ws, "O", CurrRow, _ItemBackColor, _ItemBackColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 14, 18, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    _ws.Cells["A" + (CurrRow + 1)].Row.Height += 550;

                    //距離上次入場
                    CurrRow++;
                    _ws.Cells["C" + (CurrRow + 1)].Value = Lang.txtDaysAfterLastCheckIn;
                    _ws.Cells["D" + (CurrRow + 1)].Value = _rc.wDaysAfterLastCheckIn != null ? ((int)_rc.wDaysAfterLastCheckIn).ToString(ConstantString.STR_AMT_FORMAT) + Lang.txtday : Lang.txtNoCheckInRec;
                    _ws.Cells["L" + (CurrRow + 1)].Value = Lang.txtTripTotCapital;
                    _ws.Cells["O" + (CurrRow + 1)].Value = FormatAgentInfoAmount((decimal)_rc.wTripCapital, ConstantString.STR_AMT_FORMAT) + " " + Lang.global_txt10k;
                    FormatFreeStyle(_ws, "C", CurrRow, _ItemBackColor, _ItemBackColor, _ItemTextColor, 500, HorizontalAlignmentStyle.Left, false, "", false, 2, 2, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    FormatFreeStyle(_ws, "D", CurrRow, _ItemBackColor, _ItemBackColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 3, 10, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    FormatFreeStyle(_ws, "L", CurrRow, _ItemBackColor, _ItemBackColor, _ItemTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 11, 13, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    FormatFreeStyle(_ws, "O", CurrRow, _ItemBackColor, _ItemBackColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 14, 18, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    _ws.Cells["A" + (CurrRow + 1)].Row.Height += 550;


                    //最後開工日
                    CurrRow++;
                    _ws.Cells["C" + (CurrRow + 1)].Value = Lang.txtLastWorkingDay;
                    _ws.Cells["D" + (CurrRow + 1)].Value = _rc.wDaysAfterLastCheckInDate != null ? _rc.wDaysAfterLastCheckInDate.Value.ToString(ConstantString.STR_DATE) : Lang.txtNoCheckInRec;
                    _ws.Cells["L" + (CurrRow + 1)].Value = Lang.global_WinLossPercertage + "(" + Lang.txtCompany + ")";
                    _ws.Cells["O" + (CurrRow + 1)].Value = ((decimal)_rc.wTripWinLossRollingRatio).ToString(ConstantString.STR_AMT_FORMAT_ONE) + Lang.txtPercentageSign;
                    FormatFreeStyle(_ws, "C", CurrRow, _ItemBackColor, _ItemBackColor, _ItemTextColor, 500, HorizontalAlignmentStyle.Left, false, "", false, 2, 2, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    FormatFreeStyle(_ws, "D", CurrRow, _ItemBackColor, _ItemBackColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 3, 10, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    FormatFreeStyle(_ws, "L", CurrRow, _ItemBackColor, _ItemBackColor, _ItemTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 11, 13, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    FormatFreeStyle(_ws, "O", CurrRow, _ItemBackColor, _ItemBackColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 14, 18, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    _ws.Cells["A" + (CurrRow + 1)].Row.Height += 550;

                    //預約服務
                    CurrRow++;
                    _ws.Cells["C" + (CurrRow + 1)].Value = Lang.txtBookingService;
                    string[] _strCol = { "D", "F", "H", "J" };
                    int[] _valueCol = { 3, 5, 7, 9 };
                    int _cnt = 0;

                    foreach (GetRptMDV4BookingCatLabelResult _rec in _labelLst) {
                        _ws.Cells[_strCol[_cnt] + (CurrRow + 1)].Value = _rec.wExpCategory;
                        FormatFreeStyle(_ws, _strCol[_cnt], CurrRow,
                            System.Drawing.ColorTranslator.FromHtml(_rec.wBackColor), System.Drawing.ColorTranslator.FromHtml(_rec.wBackColor), System.Drawing.ColorTranslator.FromHtml(_rec.wTextColor), 600,
                            HorizontalAlignmentStyle.Center, false, "", true, _valueCol[_cnt], _valueCol[_cnt], false, VerticalAlignmentStyle.Top, UnderlineStyle.None, ExcelFont.BoldWeight);
                        _cnt++;
                    }

                    _ws.Cells["L" + (CurrRow + 1)].Value = Lang.txtLastGiftAmout;
                    _ws.Cells["O" + (CurrRow + 1)].Value = FormatAgentInfoAmount((decimal)_rc.wGiftAmount, ConstantString.STR_AMT_FORMAT) + " " + Lang.global_txt10k;
                    FormatFreeStyle(_ws, "C", CurrRow, _ItemBackColor, _ItemBackColor, _ItemTextColor, 500, HorizontalAlignmentStyle.Left, false, "", false, 2, 2, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    //FormatFreeStyle(_ws, "D", CurrRow, _ItemBackColor, _ItemBackColor, _ValueTextColor, 300, HorizontalAlignmentStyle.Left, false, "", true, 3, 10, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    FormatFreeStyle(_ws, "L", CurrRow, _ItemBackColor, _ItemBackColor, _ItemTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 11, 13, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    FormatFreeStyle(_ws, "O", CurrRow, _ItemBackColor, _ItemBackColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 14, 18, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    _ws.Cells["A" + (CurrRow + 1)].Row.Height += 600;

                    CurrRow++;
                    _ws.Cells["A" + (CurrRow + 1)].Row.Height = 100;

                    //入住酒店資訊
                    CurrRow++;
                    _ws.Cells["C" + (CurrRow + 1)].Value = Lang.txtCheckInHotelInfo;
                    _ws.Cells["D" + (CurrRow + 1)].Value = _rc.wHotelLst;
                    FormatFreeStyle(_ws, "C", CurrRow, _ItemBackColor, _ItemBackColor, _ItemTextColor, 500, HorizontalAlignmentStyle.Left, false, "", false, 2, 2, false, VerticalAlignmentStyle.Top, UnderlineStyle.None, ExcelFont.BoldWeight);
                    FormatFreeStyle(_ws, "D", CurrRow, _ItemBackColor, _ItemBackColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 3, 18, true, VerticalAlignmentStyle.Top, UnderlineStyle.None, ExcelFont.BoldWeight);

                    CurrRow++;
                    _ws.Cells["A" + (CurrRow + 1)].Row.Height = 100;

                } else {
                    CurrRow++;
                    _ws.Cells["A" + (CurrRow + 1)].Row.Height = 100;
                    CurrRow++;
                    _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtNoRelativeData;
                    FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 1, 18);
                    CurrRow++;
                    _ws.Cells["A" + (CurrRow + 1)].Row.Height = 100;
                    CurrRow++;
                }
                //botton bar
                CurrRow++;
                FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 300, HorizontalAlignmentStyle.Right, false, "", true, 0, 18);
                _ws.Cells["A" + (CurrRow + 1)].Row.Height = 300;
            }

            #endregion






        }
        private void CreditControlInfo(string pPrintDate, string pYear, ExcelWorksheet _ws, List<GetRptMDV4CreditControlContactResult> LstCreditControlInfo, List<GetRptMDV4CreditControlContactLabelResult> LstCreditControlLabel) {
            int CurrRow = 0;
            int _MainTitle_RowHeight = 1425;
            Color _TitleBackColor = Color.FromArgb(175, 160, 119);
            Color _SubMainTitleColor = Color.FromArgb(221, 212, 188);
            Color _SubMainTextColor = Color.FromArgb(79, 74, 67);
            Color _SubTitleColor = Color.FromArgb(204, 204, 204);
            Color _GridHeaderColor = Color.FromArgb(228, 220, 220);
            Color _GridHeaderTextColor = Color.FromArgb(151, 151, 151);

            Color _TitleTextColor = Color.FromArgb(255, 255, 255);
            Color _ValueTextColor = Color.FromArgb(136, 136, 136);

            Color _ItemBackColor = Color.FromArgb(255, 255, 255);
            Color _ItemTextColor = Color.FromArgb(175, 160, 119);

            Color _GridHeaderColor_Eat = Color.FromArgb(217, 130, 201);
            Color _GridHeaderColor_Live = Color.FromArgb(229, 183, 93);
            Color _GridHeaderColor_Travel = Color.FromArgb(211, 91, 94);
            Color _GridHeaderColor_Brand = Color.FromArgb(110, 158, 58);
            Color _GridHeaderColor_Entertainment = Color.FromArgb(97, 199, 213);
            Color _GridHeaderColor_Personal = Color.FromArgb(228, 147, 148);

            _ws.Columns[0].Width = 0;           //A
            _ws.Columns[1].Width = 1027 + 104;          //B
            _ws.Columns[2].Width = 4116 + 104;          //C
            _ws.Columns[3].Width = 4888 + 104;          //D
            _ws.Columns[4].Width = 5917 + 104;          //E
            _ws.Columns[5].Width = 4802 + 104;          //F
            _ws.Columns[6].Width = 1629 + 104;          //G
            _ws.Columns[7].Width = 686 + 104;           //H
            _ws.Columns[8].Width = 686 + 104;           //I
            _ws.Columns[9].Width = 1801 + 104;          //J
            _ws.Columns[10].Width = 4974 + 104;         //K
            _ws.Columns[11].Width = 686 + 104;          //L
            _ws.Columns[12].Width = 2229 + 104;         //M
            _ws.Columns[13].Width = 5231 + 104;         //N
            _ws.Columns[14].Width = 686 + 104;          //O
            _ws.Columns[15].Width = 4802 + 104;         //P
            _ws.Columns[16].Width = 2915 + 104;         //Q
            _ws.Columns[17].Width = 343 + 104;          //R
            _ws.Columns[18].Width = 686 + 104;          //S
            _ws.Columns[19].Width = 0;          //T

            //_ws.Columns[20].Width = 40 * 50;          //U
            //_ws.Columns[21].Width = 0;                //V
            //_ws.Columns[22].Width = 8 * 50;           //W
            //_ws.Columns[23].Width = 40 * 50;          //X
            //_ws.Columns[24].Width = 40 * 50;          //Y
            //_ws.Columns[25].Width = 8 * 50;           //Z

            /*
            _ws.Cells["F1"].Value = Lang.txtAssetsRecord + " • " + Lang.txtCashFlow; ;
            _ws.Cells["T1"].Value = pUpdBy + Environment.NewLine + pPrintDate;
            FormatFreeStyle(_ws, "A", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 480, HorizontalAlignmentStyle.Center, true, "N", false, 0, 4, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "F", 0, _TitleBackColor, _TitleBackColor, _TitleTextColor, 440, HorizontalAlignmentStyle.Center, false, "", true, 5, 12);
            FormatFreeStyle(_ws, "N", 0, _TitleBackColor, _TitleBackColor, _TitleTextColor, 280, HorizontalAlignmentStyle.Right, false, "", true, 13, 19);


            _ws.Cells["H1"].Row.Height = _ws.Cells["H1"].Row.Height + 800;
            _ws.NamedRanges.SetPrintTitles(_ws.Rows[0], 1);


            */
            //pUpdBy = "testtest";

            _ws.Cells["F1"].Value = Lang.txtAssetsRecord + " • " + Lang.txtCashFlow; ;
            _ws.Cells["T1"].Value = pUpdBy + Environment.NewLine + pPrintDate;
            FormatFreeStyle(_ws, "A", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 640, HorizontalAlignmentStyle.Center,
             true, "J", false, 0, 4, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "F", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 640, HorizontalAlignmentStyle.Center,
             false, "", true, 5, 12, true, VerticalAlignmentStyle.Center, UnderlineStyle.None, 700);
            FormatFreeStyle(_ws, "T", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 320, HorizontalAlignmentStyle.Right,
                false, "", true, 13, 19, true, pWrapTextheight: 1);
            _ws.Cells["P1"].Style.Indent += 1;
            _ws.NamedRanges.SetPrintTitles(_ws.Rows[0], 1);
            CurrRow++;

            // 概況
            #region          
            CurrRow++;
            // _ws.Cells["A" + (CurrRow + 1)].Row.Height = 200;

            // CurrRow++;

            _ws.Cells["C" + (CurrRow + 1)].Value = Lang.txtSituation;

            //FormatFreeStyle(_ws, "A", CurrRow, _SubMainTitleColor, _SubMainTitleColor, _SubMainTextColor, 400, HorizontalAlignmentStyle.Left, false, "", false, 0, 0, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "B", CurrRow, _SubMainTitleColor, _SubMainTitleColor, _SubMainTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 1, 1, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "C", CurrRow, _SubMainTitleColor, _SubMainTitleColor, _SubMainTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 2, 17, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            FormatFreeStyle(_ws, "S", CurrRow, _SubMainTitleColor, _SubMainTitleColor, _SubMainTextColor, 550, HorizontalAlignmentStyle.Right, false, "", true, 18, 18, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
            _ws.Cells["A" + (CurrRow + 1)].Row.Height = _MainTitle_RowHeight;

            CurrRow++;
            _ws.Cells["A" + (CurrRow + 1)].Row.Height = 200;



            if (LstCreditControlInfo.Count > 0) {
                GetRptMDV4CreditControlContactResult _rc = LstCreditControlInfo.FirstOrDefault();


                //總過期欠款
                CurrRow++;
                _ws.Cells["C" + (CurrRow + 1)].Value = Lang.wTotalOverdue;
                _ws.Cells["E" + (CurrRow + 1)].Value = FormatAgentInfoAmount((decimal)_rc.wOverdueHKD, ConstantString.STR_AMT_FORMAT_SHORT) + " " + Lang.txt10K;
                _ws.Cells["K" + (CurrRow + 1)].Value = Lang.txtMarker;
                _ws.Cells["N" + (CurrRow + 1)].Value = FormatAgentInfoAmount((decimal)_rc.wAmountHKD, ConstantString.STR_AMT_FORMAT_SHORT) + " " + Lang.txt10K;
                FormatFreeStyle(_ws, "C", CurrRow, _ItemBackColor, _ItemBackColor, _ItemTextColor, 450, HorizontalAlignmentStyle.Left, false, "", false, 2, 3, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "E", CurrRow, _ItemBackColor, _ItemBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 4, 9, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "K", CurrRow, _ItemBackColor, _ItemBackColor, _ItemTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 10, 12, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "N", CurrRow, _ItemBackColor, _ItemBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 13, 18, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                _ws.Cells["A" + (CurrRow + 1)].Row.Height += 500;

                //最長天數
                CurrRow++;
                _ws.Cells["C" + (CurrRow + 1)].Value = Lang.txtMaxCreditDay;
                _ws.Cells["E" + (CurrRow + 1)].Value = ((int)_rc.wDayPassed).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                _ws.Cells["K" + (CurrRow + 1)].Value = Lang.txtPenalty;
                _ws.Cells["N" + (CurrRow + 1)].Value = FormatAgentInfoAmount((decimal)_rc.wIOUPenaltyHKD, ConstantString.STR_AMT_FORMAT_SHORT) + " " + Lang.txt10K;
                FormatFreeStyle(_ws, "C", CurrRow, _ItemBackColor, _ItemBackColor, _ItemTextColor, 450, HorizontalAlignmentStyle.Left, false, "", false, 2, 3, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "E", CurrRow, _ItemBackColor, _ItemBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 4, 9, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "K", CurrRow, _ItemBackColor, _ItemBackColor, _ItemTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 10, 12, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "N", CurrRow, _ItemBackColor, _ItemBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 13, 18, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                _ws.Cells["A" + (CurrRow + 1)].Row.Height += 500;

                //最後聯絡日期
                CurrRow++;
                _ws.Cells["C" + (CurrRow + 1)].Value = Lang.wLatestContactDT;
                _ws.Cells["E" + (CurrRow + 1)].Value = _rc.wLatestContactDT != null ? _rc.wLatestContactDT.Value.ToString(ConstantString.STR_DATE) : "";
                _ws.Cells["K" + (CurrRow + 1)].Value = Lang.global_txtIOUFreeze;
                _ws.Cells["N" + (CurrRow + 1)].Value = FormatAgentInfoAmount((decimal)_rc.wFreezeAmtHKD, ConstantString.STR_AMT_FORMAT_SHORT) + " " + Lang.txt10K;
                FormatFreeStyle(_ws, "C", CurrRow, _ItemBackColor, _ItemBackColor, _ItemTextColor, 450, HorizontalAlignmentStyle.Left, false, "", false, 2, 3, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "E", CurrRow, _ItemBackColor, _ItemBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 4, 9, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "K", CurrRow, _ItemBackColor, _ItemBackColor, _ItemTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 10, 12, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "N", CurrRow, _ItemBackColor, _ItemBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 13, 18, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                _ws.Cells["A" + (CurrRow + 1)].Row.Height += 500;

                CurrRow++;

                FormatFreeStyle(_ws, "C", CurrRow, _ItemBackColor, _ItemTextColor, _ItemTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 2, 16, false, VerticalAlignmentStyle.Center, UnderlineStyle.Single, ExcelFont.BoldWeight, MultipleBorders.Bottom);
                _ws.Cells["A" + (CurrRow + 1)].Row.Height = 200;
                CurrRow++;

                //批額日期
                CurrRow++;
                _ws.Cells["C" + (CurrRow + 1)].Value = Lang.wCreditDate;
                _ws.Cells["E" + (CurrRow + 1)].Value = _rc.wCreditDate != null ? _rc.wCreditDate.Value.ToString(ConstantString.STR_DATE) : "";
                _ws.Cells["K" + (CurrRow + 1)].Value = Lang.wCreditExpiryDate;
                _ws.Cells["N" + (CurrRow + 1)].Value = _rc.wCreditExpiryDate != null ? _rc.wCreditExpiryDate.Value.ToString(ConstantString.STR_DATE) : "";
                FormatFreeStyle(_ws, "C", CurrRow, _ItemBackColor, _ItemBackColor, _ItemTextColor, 450, HorizontalAlignmentStyle.Left, false, "", false, 2, 3, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "E", CurrRow, _ItemBackColor, _ItemBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 4, 9, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "K", CurrRow, _ItemBackColor, _ItemBackColor, _ItemTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 10, 12, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "N", CurrRow, _ItemBackColor, _ItemBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 13, 18, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                _ws.Cells["A" + (CurrRow + 1)].Row.Height += 500;
                //_ws.Cells["A" + (CurrRow + 1)].Row.Height = _ws.Cells["A" + (CurrRow + 1)].Row.Height + 400;
                //  CurrRow++;
                //   _ws.Cells["A" + (CurrRow + 1)].Row.Height = 200;

            } else {
                CurrRow++;
                _ws.Cells["A" + (CurrRow + 1)].Row.Height = 100;
                CurrRow++;
                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtNoRelativeData;
                FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 18);
                CurrRow++;
                _ws.Cells["A" + (CurrRow + 1)].Row.Height = 100;
                CurrRow++;
            }



            #endregion


            // 還款方案
            #region
            Color _labelTextColor = _GridHeaderTextColor;
            Color _labelBackColor = _SubMainTitleColor;
            Color _appointmentBackColor = Color.FromArgb(4, 159, 233);
            Color _appointmentTextColor = Color.FromArgb(255, 255, 255);
            Color _subHeaderBackColor = Color.FromArgb(244, 237, 216);

            CurrRow++;
            if (LstCreditControlInfo.Count > 0) {
                GetRptMDV4CreditControlContactResult _rc = LstCreditControlInfo.FirstOrDefault();

                CurrRow++;
                _ws.Cells["A" + (CurrRow + 1)].Row.Height = 400;
                FormatFreeStyle(_ws, "B", CurrRow, _SubMainTitleColor, _SubMainTitleColor, _SubMainTextColor, 400, HorizontalAlignmentStyle.Left, false, "", true, 1, 18, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);

                CurrRow++;

                _ws.Cells["C" + (CurrRow + 1)].Value = Lang.global_txtPaymentMethod;
                _ws.Cells["P" + (CurrRow + 1)].Value = CreditControlStatusLst.Options.Where(q => q.Key == _rc.wStatus).Select(s => s.Title).FirstOrDefault();
                FormatFreeStyle(_ws, "B", CurrRow, _SubMainTitleColor, _SubMainTitleColor, _SubMainTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 1, 1, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "C", CurrRow, _SubMainTitleColor, _SubMainTitleColor, _SubMainTextColor, 550, HorizontalAlignmentStyle.Left, false, "", true, 2, 14, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "P", CurrRow, _appointmentBackColor, _appointmentBackColor, _appointmentTextColor, 450, HorizontalAlignmentStyle.Center, false, "", true, 15, 17, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "S", CurrRow, _SubMainTitleColor, _SubMainTitleColor, _SubMainTextColor, 550, HorizontalAlignmentStyle.Right, false, "", true, 18, 18, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                //_ws.Cells["A" + (CurrRow + 1)].Row.Height = _MainTitle_RowHeight;
                //_ws.Cells["A" + (CurrRow + 1)].Row.Height += 500;
                CurrRow++;
                FormatFreeStyle(_ws, "B", CurrRow, _SubMainTitleColor, _SubMainTitleColor, _SubMainTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 18, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                _ws.Cells["A" + (CurrRow + 1)].Row.Height = 400;

                CurrRow++;
                FormatFreeStyle(_ws, "B", CurrRow, _subHeaderBackColor, _subHeaderBackColor, _SubMainTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 18, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                _ws.Cells["A" + (CurrRow + 1)].Row.Height = 200;

                // Agent Label 
                CurrRow++;
                _ws.Cells["A" + (CurrRow + 1)].Row.Height = 100;
                _ws.Cells["C" + (CurrRow + 1)].Value = _rc.wAppointmentDate != null ? _rc.wAppointmentDate.Value.ToString(ConstantString.STR_DATE) : "-";
                if (LstCreditControlLabel.Count > 0) {
                    string[] _col = { "P", "M", "J", "F" };
                    string[] _colMergeToFill = { "R", "O", "L", "I" };
                    int[] _colNo_From = { 15, 12, 9, 5 };
                    int[] _colNo_To = { 16, 13, 10, 7 };
                    int _cnt = 0;
                    string _lastCol = "";
                    int _lastColCnt = 0;
                    FormatFreeStyle(_ws, "B", CurrRow, _subHeaderBackColor, _subHeaderBackColor, _SubMainTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 1, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    FormatFreeStyle(_ws, "C", CurrRow, _subHeaderBackColor, _subHeaderBackColor, _SubMainTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 2, 4, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    FormatFreeStyle(_ws, "S", CurrRow, _subHeaderBackColor, _subHeaderBackColor, _SubMainTextColor, 450, HorizontalAlignmentStyle.Right, false, "", true, 18, 18, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    foreach (GetRptMDV4CreditControlContactLabelResult _rec in LstCreditControlLabel.ToList()) {
                        if (_cnt > 3) {
                            CurrRow++;
                            FormatFreeStyle(_ws, "B", CurrRow, _subHeaderBackColor, _subHeaderBackColor, _SubMainTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 1, 18, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                            _ws.Cells["A" + (CurrRow + 1)].Row.Height = 200;
                            CurrRow++;
                            _cnt = 0;
                            FormatFreeStyle(_ws, "B", CurrRow, _subHeaderBackColor, _subHeaderBackColor, _SubMainTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 1, 4, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                            FormatFreeStyle(_ws, "S", CurrRow, _subHeaderBackColor, _subHeaderBackColor, _SubMainTextColor, 500, HorizontalAlignmentStyle.Right, false, "", true, 18, 18, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                            _ws.Cells["A" + (CurrRow + 1)].Row.Height = 650;
                        }
                        _ws.Cells[_col[_cnt] + (CurrRow + 1)].Value = _rec.wLabelTitle;
                        FormatFreeStyle(_ws, _col[_cnt], CurrRow, System.Drawing.ColorTranslator.FromHtml(_rec.wBackGroundColorA), System.Drawing.ColorTranslator.FromHtml(_rec.wBackGroundColorA), System.Drawing.ColorTranslator.FromHtml(_rec.wForeGroundColor), 500, HorizontalAlignmentStyle.Center, false, "", true, _colNo_From[_cnt], _colNo_To[_cnt], false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                        FormatFreeStyle(_ws, _col[_cnt], CurrRow, System.Drawing.ColorTranslator.FromHtml(_rec.wBackGroundColorA), System.Drawing.ColorTranslator.FromHtml(_rec.wBackGroundColorA), System.Drawing.ColorTranslator.FromHtml(_rec.wForeGroundColor), 500, HorizontalAlignmentStyle.Center, false, "", true, _colNo_From[_cnt], _colNo_To[_cnt], false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                        FormatFreeStyle(_ws, _colMergeToFill[_cnt], CurrRow, _subHeaderBackColor, _subHeaderBackColor, _SubMainTextColor, 550, HorizontalAlignmentStyle.Center, false, "", true, _colNo_To[_cnt] + 1, _colNo_To[_cnt] + 1, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                        _ws.Cells["B" + (CurrRow + 1)].Row.Height = 650;
                        _lastCol = _col[_cnt];
                        _lastColCnt = _cnt;
                        _cnt++;
                    }
                    if (_lastColCnt < 3) {
                        FormatFreeStyle(_ws, "F", CurrRow, _subHeaderBackColor, _subHeaderBackColor, _SubMainTextColor, 500, HorizontalAlignmentStyle.Center, false, "", true, 5, _colNo_From[_lastColCnt] - 1, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                    }
                }

                CurrRow++;
                FormatFreeStyle(_ws, "B", CurrRow, _subHeaderBackColor, _subHeaderBackColor, _SubMainTextColor, 500, HorizontalAlignmentStyle.Left, false, "", true, 1, 18, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                _ws.Cells["A" + (CurrRow + 1)].Row.Height = 200;
                ////////////////////////////////////////////////



                //聯絡方式
                CurrRow++;
                _ws.Cells["C" + (CurrRow + 1)].Value = Lang.wContactMethod;
                _ws.Cells["E" + (CurrRow + 1)].Value = CreidtControlContactsTypeLst.Options.Where(q => q.Key == _rc.wType).Select(s => s.Title).FirstOrDefault();
                _ws.Cells["K" + (CurrRow + 1)].Value = Lang.wResponseStatus;
                _ws.Cells["N" + (CurrRow + 1)].Value = CreidtControlDtlStaus.Options.Where(q => q.Key == _rc.wResponseStatus).Select(s => s.Title).FirstOrDefault();

                FormatFreeStyle(_ws, "C", CurrRow, _ItemBackColor, _ItemBackColor, _ItemTextColor, 450, HorizontalAlignmentStyle.Left, false, "", false, 2, 3, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "E", CurrRow, _ItemBackColor, _ItemBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 4, 9, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "K", CurrRow, _ItemBackColor, _ItemBackColor, _ItemTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 10, 12, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "N", CurrRow, _ItemBackColor, _ItemBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 13, 18, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                _ws.Cells["A" + (CurrRow + 1)].Row.Height += 500;

                //聯絡日期
                CurrRow++;
                _ws.Cells["C" + (CurrRow + 1)].Value = Lang.wContactDate;
                _ws.Cells["E" + (CurrRow + 1)].Value = _rc.wLatestContactDT != null ? _rc.wLatestContactDT.Value.ToString(ConstantString.STR_DATE) : "";
                _ws.Cells["K" + (CurrRow + 1)].Value = "";
                _ws.Cells["N" + (CurrRow + 1)].Value = _rc.wCannotContactDate == null ? "" : string.Format(Lang.txtBeginContactByDT, _rc.wCannotContactDate.Value.ToString(ConstantString.STR_DATE));
                FormatFreeStyle(_ws, "C", CurrRow, _ItemBackColor, _ItemBackColor, _ItemTextColor, 450, HorizontalAlignmentStyle.Left, false, "", false, 2, 3, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "E", CurrRow, _ItemBackColor, _ItemBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 4, 9, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "K", CurrRow, _ItemBackColor, _ItemBackColor, _ItemTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 10, 12, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "N", CurrRow, _ItemBackColor, _ItemBackColor, _rc.wCannotContactDate != null ? Color.Red : _ValueTextColor, 350, HorizontalAlignmentStyle.Left, false, "", true, 13, 18, false, VerticalAlignmentStyle.Top, UnderlineStyle.None, ExcelFont.BoldWeight);
                _ws.Cells["A" + (CurrRow + 1)].Row.Height += 500;

                //下次跟進日期
                CurrRow++;
                _ws.Cells["C" + (CurrRow + 1)].Value = Lang.txtNextTimeFollowDate;
                _ws.Cells["E" + (CurrRow + 1)].Value = _rc.wFollowDateTime != null ? _rc.wLatestContactDT.Value.ToString(ConstantString.STR_DATE) : "";
                _ws.Cells["K" + (CurrRow + 1)].Value = Lang.wAppointmentStatus;
                _ws.Cells["N" + (CurrRow + 1)].Value = CreditControlAppointmentStatusLst.Options.Where(q => q.Key == _rc.wAppointmentStatus).Select(s => s.Title).FirstOrDefault();
                FormatFreeStyle(_ws, "C", CurrRow, _ItemBackColor, _ItemBackColor, _ItemTextColor, 450, HorizontalAlignmentStyle.Left, false, "", false, 2, 3, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "E", CurrRow, _ItemBackColor, _ItemBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 4, 9, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "K", CurrRow, _ItemBackColor, _ItemBackColor, _ItemTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 10, 12, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "N", CurrRow, _ItemBackColor, _ItemBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 13, 18, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                _ws.Cells["A" + (CurrRow + 1)].Row.Height += 500;

                //方案到期日
                CurrRow++;
                _ws.Cells["C" + (CurrRow + 1)].Value = Lang.wSolutionExpDate;
                _ws.Cells["E" + (CurrRow + 1)].Value = _rc.wSolutionExpDate != null ? _rc.wSolutionExpDate.Value.ToString(ConstantString.STR_DATE) : "-";
                _ws.Cells["K" + (CurrRow + 1)].Value = Lang.txtAppointmentDate;
                _ws.Cells["N" + (CurrRow + 1)].Value = _rc.wAppointmentDate != null ? _rc.wAppointmentDate.Value.ToString(ConstantString.STR_DATE) : "";
                FormatFreeStyle(_ws, "C", CurrRow, _ItemBackColor, _ItemBackColor, _ItemTextColor, 450, HorizontalAlignmentStyle.Left, false, "", false, 2, 3, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "E", CurrRow, _ItemBackColor, _ItemBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 4, 9, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "K", CurrRow, _ItemBackColor, _ItemBackColor, _ItemTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 10, 12, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "N", CurrRow, _ItemBackColor, _ItemBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 13, 18, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                _ws.Cells["A" + (CurrRow + 1)].Row.Height += 500;

                //最後通報日期
                CurrRow++;
                _ws.Cells["C" + (CurrRow + 1)].Value = Lang.wLastNoticeDate;
                _ws.Cells["E" + (CurrRow + 1)].Value = _rc.wLastNoticeDate != null ? _rc.wLastNoticeDate.Value.ToString(ConstantString.STR_DATE) : "";
                _ws.Cells["K" + (CurrRow + 1)].Value = Lang.wAppointmentDay;
                _ws.Cells["N" + (CurrRow + 1)].Value = ((int)_rc.wAppointmentDay).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                FormatFreeStyle(_ws, "C", CurrRow, _ItemBackColor, _ItemBackColor, _ItemTextColor, 450, HorizontalAlignmentStyle.Left, false, "", false, 2, 3, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "E", CurrRow, _ItemBackColor, _ItemBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 4, 9, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "K", CurrRow, _ItemBackColor, _ItemBackColor, _ItemTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 10, 12, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "N", CurrRow, _ItemBackColor, _ItemBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 13, 18, false, VerticalAlignmentStyle.Center, UnderlineStyle.None, ExcelFont.BoldWeight);
                _ws.Cells["A" + (CurrRow + 1)].Row.Height += 500;

                CurrRow++;

                FormatFreeStyle(_ws, "C", CurrRow, _ItemBackColor, _ItemTextColor, _ItemTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 2, 16, false, VerticalAlignmentStyle.Center, UnderlineStyle.Single, ExcelFont.BoldWeight, MultipleBorders.Bottom);
                _ws.Cells["B" + (CurrRow + 1)].Row.Height = 200;
                CurrRow++;

                //方案
                CurrRow++;
                _ws.Cells["C" + (CurrRow + 1)].Value = Lang.wSolution;
                _ws.Cells["D" + (CurrRow + 1)].Value = _rc.wSolution;
                FormatFreeStyle(_ws, "C", CurrRow, _ItemBackColor, _ItemBackColor, _ItemTextColor, 450, HorizontalAlignmentStyle.Left, false, "", false, 2, 2, false, VerticalAlignmentStyle.Top, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "D", CurrRow, _ItemBackColor, _ItemBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 3, 18, true, VerticalAlignmentStyle.Top, UnderlineStyle.None, ExcelFont.BoldWeight);
                _ws.Rows[CurrRow].AutoFit();
                _ws.Cells["D" + (CurrRow + 1)].Row.Height = _ws.Cells["D" + (CurrRow + 1)].Row.Height + 800;



                CurrRow++;
                FormatFreeStyle(_ws, "C", CurrRow, _ItemBackColor, _ItemTextColor, _ItemTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 2, 16, false, VerticalAlignmentStyle.Center, UnderlineStyle.Single, ExcelFont.BoldWeight, MultipleBorders.Bottom);
                _ws.Cells["D" + (CurrRow + 1)].Row.Height = 250;

                CurrRow++;

                //回應
                CurrRow++;
                _ws.Cells["C" + (CurrRow + 1)].Value = Lang.wResponse;
                _ws.Cells["D" + (CurrRow + 1)].Value = _rc.wResponse;
                FormatFreeStyle(_ws, "C", CurrRow, _ItemBackColor, _ItemBackColor, _ItemTextColor, 450, HorizontalAlignmentStyle.Left, false, "", false, 2, 2, false, VerticalAlignmentStyle.Top, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "D", CurrRow, _ItemBackColor, _ItemBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 3, 18, true, VerticalAlignmentStyle.Top, UnderlineStyle.None, ExcelFont.BoldWeight);
                _ws.Rows[CurrRow].AutoFit();
                _ws.Cells["D" + (CurrRow + 1)].Row.Height = _ws.Cells["D" + (CurrRow + 1)].Row.Height + 800;

                CurrRow++;
                FormatFreeStyle(_ws, "C", CurrRow, _ItemBackColor, _ItemTextColor, _ItemTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 2, 16, false, VerticalAlignmentStyle.Center, UnderlineStyle.Single, ExcelFont.BoldWeight, MultipleBorders.Bottom);
                _ws.Cells["D" + (CurrRow + 1)].Row.Height = 250;
                _ws.Rows[CurrRow + 1].AutoFit();
                CurrRow++;

                //備註
                CurrRow++;
                _ws.Cells["C" + (CurrRow + 1)].Value = Lang.wRemark;
                _ws.Cells["D" + (CurrRow + 1)].Value = _rc.wRemark;
                FormatFreeStyle(_ws, "C", CurrRow, _ItemBackColor, _ItemBackColor, _ItemTextColor, 450, HorizontalAlignmentStyle.Left, false, "", false, 2, 2, false, VerticalAlignmentStyle.Top, UnderlineStyle.None, ExcelFont.BoldWeight);
                FormatFreeStyle(_ws, "D", CurrRow, _ItemBackColor, _ItemBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 3, 18, true, VerticalAlignmentStyle.Top, UnderlineStyle.None, ExcelFont.BoldWeight);
                _ws.Rows[CurrRow].AutoFit();
                _ws.Cells["D" + (CurrRow + 1)].Row.Height = _ws.Cells["D" + (CurrRow + 1)].Row.Height + 800;
                CurrRow++;

                //botton bar
                CurrRow++;
                FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _TitleTextColor, 300, HorizontalAlignmentStyle.Right, false, "", true, 0, 18);


            } else {
                CurrRow++;
                _ws.Cells["B" + (CurrRow + 1)].Row.Height = 100;
                CurrRow++;
                _ws.Cells["B" + (CurrRow + 1)].Value = Lang.txtNoRelativeData;
                FormatFreeStyle(_ws, "B", CurrRow, _TitleBackColor, _TitleBackColor, _ValueTextColor, 450, HorizontalAlignmentStyle.Left, false, "", true, 1, 18);
                CurrRow++;
                _ws.Cells["B" + (CurrRow + 1)].Row.Height = 100;
                CurrRow++;
            }



            #endregion

        }

    }

}
