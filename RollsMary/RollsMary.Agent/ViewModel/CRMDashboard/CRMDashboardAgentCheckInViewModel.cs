using GalaSoft.MvvmLight.Command;
using RollsMary.Agent.AgentService;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Agent.ViewModel.CRMDashboard {
    public class CRMDashboardAgentCheckInViewModel : RollsMary.Agent.ViewModel.UserControls.UcPopUpControlViewModel {
        public override void Cleanup() {
            if (__UcAgentLabelMDViewModel != null) {
                __UcAgentLabelMDViewModel.Cleanup();
            }
            if (_LastWinLoss_UcPagerVM != null) {
                _LastWinLoss_UcPagerVM.Cleanup();
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CRMDashboardAgentCheckInViewModel>(TypeKey);
        }

        #region private properties


        private AuthorizedModel __Authorized = null;

        private Service.IAgentRepository __repository;
        private ModelBase __checkActionCodeParam;
        private int __curAgentPhotoIndex = 0;


        #endregion private properties


        public CRMDashboardAgentCheckInViewModel(Service.IAgentRepository pRepository) {
            __repository = pRepository;

            ShowAgentCheckInPanel_Command = new RelayCommand<object>((param) => Check_Detail(param as string));
            //PopPageCommand = new RelayCommand<object>((param) => Pop_Page(param));

        }

        #region commands

        public RelayCommand<object> ShowAgentCheckInPanel_Command { get; private set; }

        private ICommand _ShowLastWinLossFilterCommand;

        public ICommand ShowLastWinLossFilterCommand {
            get {
                if (_ShowLastWinLossFilterCommand == null) {
                    _ShowLastWinLossFilterCommand = new RelayCommand(() => OnShowLastWinLossFilterCommand());
                }
                return _ShowLastWinLossFilterCommand;
            }
        }

        private ICommand _SearchLastWinLossByFilterCommand;

        public ICommand SearchLastWinLossByFilterCommand {
            get {
                if (_SearchLastWinLossByFilterCommand == null) {
                    _SearchLastWinLossByFilterCommand = new RelayCommand(() => OnSearchLastWinLossByFilterCommand());
                }
                return _SearchLastWinLossByFilterCommand;
            }
        }
        #endregion commands

        #region getters and setters
        private SearchPanelV2ViewModel __spvmV2;
        public SearchPanelV2ViewModel SearchPanelV2VM {
            get {
                if (__spvmV2 == null) {
                    __spvmV2 = new SearchPanelV2ViewModel("GetCustWinLossTranList_MDD");
                }
                return __spvmV2;
            }
        }

        private UcPagerViewModel _LastWinLoss_UcPagerVM;

        public UcPagerViewModel LastWinLoss_UcPagerVM {
            get {
                if (_LastWinLoss_UcPagerVM == null) {
                    _LastWinLoss_UcPagerVM = new UcPagerViewModel();
                    _LastWinLoss_UcPagerVM.UseNewStyle = true;
                    _LastWinLoss_UcPagerVM.PropertyChanged += _LastWinLoss_UcPagerVM_PropertyChanged;
                }
                return _LastWinLoss_UcPagerVM;
            }
        }

        private UcAgentLabelMDViewModel __UcAgentLabelMDViewModel;
        public UcAgentLabelMDViewModel UcAgentLabelMDViewModel {
            get {
                if (__UcAgentLabelMDViewModel == null) {
                    __UcAgentLabelMDViewModel = new UcAgentLabelMDViewModel();
                    __UcAgentLabelMDViewModel.wFunctionCd = ViewModelCode.CRMDASH_AGENTCHECKIN;
                }
                return __UcAgentLabelMDViewModel;
            }
        }


        private bool __IsShowLastestWinLoss = false;
        public bool IsShowLastestWinLoss { get { return __IsShowLastestWinLoss; } set { Set(() => IsShowLastestWinLoss, ref __IsShowLastestWinLoss, value); } }

        private bool __IsShowCheckInData = false;
        public bool IsShowCheckInData { get { return __IsShowCheckInData; } set { Set(() => IsShowCheckInData, ref __IsShowCheckInData, value); } }

        private bool __IsShowAccountData = false;
        public bool IsShowAccountData { get { return __IsShowAccountData; } set { Set(() => IsShowAccountData, ref __IsShowAccountData, value); } }

        private string __custWinLossPeriodType = "ALL";
        public string CustWinLossPeriodType { get { return __custWinLossPeriodType; } set { __custWinLossPeriodType = value; /*Load_CustWinLossTran();*/ _LastWinLoss_UcPagerVM.PageNum = 1; } }

        private string __custWinLossChipType = "";
        public string CustWinLossChipType { get { return __custWinLossChipType; } set { __custWinLossChipType = value; /*Load_CustWinLossTran();*/ _LastWinLoss_UcPagerVM.PageNum = 1; } }

        private string __custWinLossPlayType = "";
        public string CustWinLossPlayType { get { return __custWinLossPlayType; } set { __custWinLossPlayType = value; /*Load_CustWinLossTran();*/ _LastWinLoss_UcPagerVM.PageNum = 1; } }

        private bool __IsShowLastWinLossFilter = false;
        public bool IsShowLastWinLossFilter { get { return __IsShowLastWinLossFilter; } set { Set(() => IsShowLastWinLossFilter, ref __IsShowLastWinLossFilter, value); } }

        //<!--最近輸贏數 LastestWinLoss-->
        private ObservableCollection<GetCustWinLossTranList_MDDResult> __custWinLossTranDataList = new ObservableCollection<GetCustWinLossTranList_MDDResult>();
        public ObservableCollection<GetCustWinLossTranList_MDDResult> CustWinLossTranDataList {
            get { return __custWinLossTranDataList; }
            private set {
                Set(() => CustWinLossTranDataList, ref __custWinLossTranDataList, value);
            }
        }

        private string __wTotalWinLoss;
        public string wTotalWinLoss { get { return __wTotalWinLoss; } set { Set(() => wTotalWinLoss, ref __wTotalWinLoss, value); } }

        private string __AgentCodeIn;
        public string AgentCodeIn { get { return __AgentCodeIn; } set { Set(() => AgentCodeIn, ref __AgentCodeIn, value); } }

        private bool __IsLastestWinLossBusy;
        public bool IsLastestWinLossBusy { get { return __IsLastestWinLossBusy; } set { Set(() => IsLastestWinLossBusy, ref __IsLastestWinLossBusy, value); } }

        private bool __IsCheckInBusy;
        public bool IsCheckInBusy { get { return __IsCheckInBusy; } set { Set(() => IsCheckInBusy, ref __IsCheckInBusy, value); } }

        private bool __IsAccountDataBusy;
        public bool IsAccountDataBusy { get { return __IsAccountDataBusy; } set { Set(() => IsAccountDataBusy, ref __IsAccountDataBusy, value); } }

        //private SUNCRM_GetAgentLastActivityResult __agentActivity;
        //public SUNCRM_GetAgentLastActivityResult AgentActivity { get { return __agentActivity; } set { Set(() => AgentActivity, ref __agentActivity, value); } }

        //private GetCRMAgentCheckInResult __CRMCheckInResult;
        //public GetCRMAgentCheckInResult CRMCheckInResult { get { return __CRMCheckInResult; } set { Set(() => CRMCheckInResult, ref __CRMCheckInResult, value); } }

        private CheckInInfo __CheckInInfoList;
        public CheckInInfo CheckInInfoList { get { return __CheckInInfoList; } set { Set(() => CheckInInfoList, ref __CheckInInfoList, value); } }
        #endregion

        #region public functions
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CRMDASH_AGENTCHECKIN;

        }



        //public void LoadCRMDashboardAgentIdentity(GetAgentSummaryRt pGetAgentSummaryRt) {

        //    GetAgentSummaryRt = pGetAgentSummaryRt;





        //}

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            //switch (pFunctionCd) {
            //    case ViewModelCode.AGENTLST:
            //        CreatePage(typeof(AgentDtlView).Module.Name, typeof(AgentDtlView).FullName, "AGENTDTL", pParam, pParam.bActionType);
            //        break;

            //    case ViewModelCode.AGENTREMARKHISLST:
            //        CreatePage(typeof(AgentRemarkHisDtlView).Module.Name, typeof(AgentRemarkHisDtlView).FullName, "AGENTREMARKHISDTL", pParam, pParam.bActionType);
            //        break;
            //    case ViewModelCode.UCPHOTOENLARGE:
            //        if (pActionType == "DELETE") {
            //            DeleteAgentDoc(pParam.bData);
            //        } else if (pActionType == "EXPORT")
            //            DownLoadAgentDoc(pParam.bData);
            //        break;

            //    case ViewModelCode.POPUPUPLOADFILE:
            //        if (pActionType == "DELETE") {
            //            DeleteAgentDoc(pParam.bData);
            //        } else if (pActionType == "EXPORT") {
            //            DownLoadAgentDoc(pParam.bData);
            //        } else {
            //            CreatePopup("RollsMary.Base.dll", "RollsMary.Base.View.Popup.PopupUploadFileView", ViewModelCode.POPUPUPLOADFILE, pParam, true, pParam.bActionType, true, false);
            //        }
            //        break;
            //}
        }




        public override void Pop_Page(object pValue) {
            base.Pop_Page(pValue);

            //switch (UcPopUpControlObject.pPage) {
            //    case "PopGetExpTranByAgentCage_Int":

            //        this.UcPopUpControlObject.pObject = UcMCardDateVM.wYearMth;
            //        PopUp_page(UcPopUpControlObject);

            //}


        }

        private void Check_Detail(string DetailTitle) {


            switch (DetailTitle) {

                case "SHOWLASTESTWINLOSS":
                    IsShowLastestWinLoss = true;
                    if (IsShowLastestWinLoss) {
                        _LastWinLoss_UcPagerVM.PageNum = 1;
                    }

                    break;

                case "SHOWAGENTCHECKIN":
                    IsShowCheckInData = true;
                    //Load_CheckInData();
                    break;

                case "SHOWACCOUNTDATA":
                    IsShowAccountData = true;
                    //Load_AccountData();
                    break;




            }

            ResetShowDetail(DetailTitle);
        }

        private void ResetShowDetail(string DetailTitle) {
            IsShowLastestWinLoss = DetailTitle == "SHOWLASTESTWINLOSS" ? IsShowLastestWinLoss : false;
            IsShowCheckInData = DetailTitle == "SHOWAGENTCHECKIN" ? IsShowCheckInData : false;
            IsShowAccountData = DetailTitle == "SHOWACCOUNTDATA" ? IsShowAccountData : false;
        }

        public async void LoadData() {

            if (!string.IsNullOrEmpty(AgentCodeIn)) {
                IsCheckInBusy = true;

                CheckInInfo _info = new CheckInInfo();
                this.CheckInInfoList = new CheckInInfo();
                try {

                    GetAgentSummary_CheckInDetailRp _rp = await __repository.GetAgentSummary_CheckInDetail(new GetByAgentCodeIn() {
                        pAgentCodeIn = AgentCodeIn,
                        bIsOffline = LoginInfo.wIsOffline
                    });

                    if (_rp.msg == "OK") {

                        _info.wActivePeriodInDays = (_rp.wLst.wActivePeriodInDays ?? 0).ToString() + Lang.txtday;
                        _info.wAvgCheckinStayInDays = (_rp.wLst.wAvgCheckinStayInDays ?? 0).ToString() + Lang.txtday;
                        _info.wRecentTranTime = _rp.wLst.wLastTranDt == null ? "" : (_rp.wLst.wLastTranDt.Value.ToString(ConstantString.STR_DATEMINUTE) + " " + _rp.wLst.wLastTranAction_Title);
                        _info.wCheckInTimeYear = (_rp.wLst.wCheckinTimesLastYear ?? 0).ToString() + Lang.txtTimes + " | " + (_rp.wLst.wCheckinTimesAll ?? 0).ToString() + Lang.txtTimes;
                        _info.wCheckInInfo = _rp.wLst.wCheckInInfo;  //Lang.txtMthCheckIn + CRMCheckInResult.wCheckInInfo + Lang.txtTimes;
                        _info.wAvgCheckinAmountHKD = ((_rp.wLst.wAvgCheckinAmountHKD ?? 0) / 10000).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT) + Lang.tenk;
                        _info.wRecentCheckInTime = _rp.wLst.wLastCheckinDt == null ? "" : _rp.wLst.wLastCheckinDt.Value.ToString(ConstantString.STR_DATEMINUTE);
                        _info.wMthRolling = ((_rp.wLst.wRollingHKDThisMonth ?? 0) / 10000).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT) + Lang.tenk;
                        _info.wRollingYear = ((_rp.wLst.wRollingHKDLastYear ?? 0) / 10000).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT) + Lang.tenk + " | " + ((_rp.wLst.wRollingHKDAll ?? 0) / 10000).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT) + Lang.tenk;
                        _info.wPredictNextCheckIn = (_rp.wLst.wNextCheckInDay ?? 0).ToString() + Lang.txtday;
                        _info.wCheckinCnt = _rp.wLst.wCheckinTimesLastYear + Lang.txtTimes + " | " + _rp.wLst.wCheckinTimesAll + Lang.txtTimes;
                        _info.wLastCheckInDays = (_rp.wLst.wLastCheckinDays ?? 0).ToString() + Lang.txtday;
                        _info.wCurMthRollingKeyAmt = ((_rp.wLst.wRollingKeyHKDThisMonth ?? 0) / 10000).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT) + Lang.tenk;
                        _info.wWinLossYear = ((_rp.wLst.wWinLossHKDLastYear ?? 0) / 10000).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT) + Lang.tenk + " | " + ((_rp.wLst.wWinLossHKDAll ?? 0) / 10000).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT) + Lang.tenk;
                        _info.wAvgCheckInPeriod = (_rp.wLst.wAvgCheckinStayInDays ?? 0).ToString() + Lang.txtday;
                        _info.wCRMCompCnt = _rp.wLst.wCRMCompTimes + Lang.txtTimes + " | " + ((_rp.wLst.wCRMCompAmtHKD ?? 0) / 10000).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT) + Lang.tenk;
                        //_info.wCheckInType = "0" + Lang.txtTimes + "()" + " | " + "0" + Lang.txtTimes + "()";
                        _info.wDWTimes = (_rp.wLst.wDWTimesLastYear ?? 0) + Lang.txtTimes;
                        _info.wMthWinLoss = ((_rp.wLst.wWinLossHKDThisMonth ?? 0) / 10000).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT) + Lang.tenk;
                        if (_rp.wLst.wWinLossHKDThisMonth < 0) { _info.wMthWinLossColor = "#278c59"; } else if (_rp.wLst.wWinLossHKDThisMonth > 0) { _info.wMthWinLossColor = "#d1150e"; } else { _info.wMthWinLossColor = "#525a66"; }

                        this.CheckInInfoList = _info;

                    }

                    Load_AgentTypeRatio(AgentCodeIn);


                } catch (Exception ex) {
                    ShowMessage(DialogType.Error, ex.Message);
                } finally {
                    IsCheckInBusy = false;
                }

            }
        }

        private async void Load_AgentTypeRatio(string wAgentCodeIn) {
            GetAgentTypeRatioRp _agentTypeRatioRp = await __repository.GetAgentTypeRatioAsync(new GetAgentTypeRatioRt() {
                pAgentCodeIn = wAgentCodeIn//,
                //pEndYear = LoginInfo.wYearMth.Substring(0, 4),
                //pEndMonth = LoginInfo.wYearMth.Substring(4, 2),
                //pNumOfMonth = 3
            });
            if (_agentTypeRatioRp.wLst != null) {
                ObservableCollection<GetAgentTypeRatioResult> AgentTypeRatioList = new ObservableCollection<GetAgentTypeRatioResult>(_agentTypeRatioRp.wLst);
                int wAgentCount, wGamblersCount;
                wAgentCount = wGamblersCount = 0;
                decimal wAgentCapital, wGamblersCapital;
                wAgentCapital = wGamblersCapital = decimal.Zero;
                if (AgentTypeRatioList.Any()) {
                    wAgentCount = AgentTypeRatioList.Sum(s => s.wAgentCount) ?? 0;
                    wAgentCapital = AgentTypeRatioList.Sum(s => s.wAgentCapital) ?? 0;
                    wGamblersCount = AgentTypeRatioList.Sum(s => s.wGamblersCount) ?? 0;
                    wGamblersCapital = AgentTypeRatioList.Sum(s => s.wGamblersCapital) ?? 0;
                }

                string rtn = "";
                decimal wAgentCountRatio = decimal.Zero;
                decimal wGamblersCountRatio = decimal.Zero;
                decimal wAgentCapitalRatio = decimal.Zero;
                decimal wGamblersCapitalRatio = decimal.Zero;

                if (wAgentCount + wGamblersCount > 0) {
                    wAgentCountRatio = (int)(((decimal)wAgentCount / (decimal)(wAgentCount + wGamblersCount)) * 100);
                    wGamblersCountRatio = (100 - wAgentCountRatio);
                }
                if (wAgentCapital + wGamblersCapital > 0) {
                    wAgentCapitalRatio = (int)((wAgentCapital / (wAgentCapital + wGamblersCapital)) * 100);
                    wGamblersCapitalRatio = (100 - wAgentCapitalRatio);
                }
                rtn = "[" + Lang.Agent_txtGameType + "] :" + Lang.txtShortFormPlayer + wGamblersCountRatio + "% |" + wAgentCountRatio + "%" + Lang.txtShortFormAgent;
                rtn += " [" + Lang.Agent_txtCapitalType + "] :" + Lang.txtShortFormPlayer + wGamblersCapitalRatio + "% |" + wAgentCapitalRatio + "%" + Lang.txtShortFormAgent;

                CheckInInfoList.wCheckInType = rtn;
                RaisePropertyChanged("CheckInInfoList");
            }
        }

        //private async void Load_CheckInData() {
        //    //IsCheckInBusy = true;
        //    var rtn = await __repository.GetCRMAgentCheckInAsync(new GetCRMAgentCheckInRt() {
        //        pAgentCodeIn = AgentCodeIn
        //    });
        //    if (rtn.msg == "OK") {
        //        CRMCheckInResult = rtn.wResult;
        //    }
        //    //IsCheckInBusy = false;
        //}

        //private async void Load_AccountData() {
        //    //IsAccountDataBusy = true;
        //    SUNCRM_GetAgentLastActivityRp _GetAgentLastActivityRp = await __repository.SUNCRM_GetAgentLastActivityAsync(new GetAgentCRMDashboardByKeyRt() {
        //        pAgentCodeIn = AgentCodeIn
        //    });
        //    if (_GetAgentLastActivityRp.msg == "OK") {
        //        AgentActivity = _GetAgentLastActivityRp.wLst.FirstOrDefault();
        //    }
        //    //IsAccountDataBusy = false;
        //}

        private void OnShowLastWinLossFilterCommand() {

            IsShowLastWinLossFilter = !IsShowLastWinLossFilter;
        }

        private void OnSearchLastWinLossByFilterCommand() {
            LastWinLoss_UcPagerVM.PageNum = 1;

        }

        private async void Load_CustWinLossTran() {
            try {
                //if (AgentSummaryData == null)
                //  return;

                DateTime? _startDate = DateTime.Today;
                if (CustWinLossPeriodType == "ALL") {
                    _startDate = null;
                } else if (CustWinLossPeriodType == "WEEK" || string.IsNullOrEmpty(CustWinLossPeriodType)) {
                    _startDate = DateTime.Today.AddDays(-7).Date;
                } else if (CustWinLossPeriodType == "MONTH") {
                    _startDate = DateTime.Today.AddMonths(-1).Date;
                } else if (CustWinLossPeriodType == "YEAR") {
                    _startDate = DateTime.Today.AddYears(-1).Date;
                } else {
                    _startDate = null;
                }
                IsLastestWinLossBusy = true;
                GetCustWinLossTranList_MDDRp _custWinLossTranRp = await __repository.GetCustWinLossTranList_MDD(new GetCustWinLossTranList_MDDRt() {
                    pAgentCodeIn = AgentCodeIn,
                    pStartDate = _startDate,
                    pEndDate = null,
                    pPlayType = CustWinLossPlayType,
                    pChipType = CustWinLossChipType,
                    pConditionXML = SearchPanelV2VM.GetSearchXML(),
                    pLineGrp = Share.Global.LoginInfo.wLineGrp,
                    bSort = _LastWinLoss_UcPagerVM.SortParam,
                    bPageNum = _LastWinLoss_UcPagerVM.PageNum,
                    bPageSize = _LastWinLoss_UcPagerVM.PageSize,
                    bIsOffline = LoginInfo.wIsOffline
                });

                if (_custWinLossTranRp != null && _custWinLossTranRp.wLst != null && _custWinLossTranRp.wLst.Count() > 0) {
                    _LastWinLoss_UcPagerVM.RecordCount = _custWinLossTranRp.wLst.Select(s => s.wCnt).FirstOrDefault() ?? 0;
                } else {
                    _LastWinLoss_UcPagerVM.RecordCount = 0;
                }

                CustWinLossTranDataList = new ObservableCollection<GetCustWinLossTranList_MDDResult>(_custWinLossTranRp.wLst);
                wTotalWinLoss = Func.GetValueByBase(CustWinLossTranDataList.Sum(e => e.wWinLossHKD) ?? 0).ToString(ConstantString.STR_AMT_FORMAT) + Lang.global_txtTenk;
            } finally {
                IsLastestWinLossBusy = false;
            }
        }

        private void _LastWinLoss_UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    Load_CustWinLossTran();
                    break;
            }
        }



        #endregion
    }
    public class CheckInInfo {

        public string wActivePeriodInDays { get; set; }
        public string wAvgCheckinStayInDays { get; set; }
        public string wRecentTranTime { get; set; }
        public string wCurMthCustWinLossAmt { get; set; }
        public string wCheckInTimeYear { get; set; }
        public string wCheckInInfo { get; set; }
        public string wAvgCheckinAmountHKD { get; set; }
        public string wRecentCheckInTime { get; set; }
        public string wMthRolling { get; set; }
        public string wRollingYear { get; set; }
        public string wPredictNextCheckIn { get; set; }
        public string wCheckinCnt { get; set; }
        public string wLastCheckInDays { get; set; }
        public string wCurMthRollingKeyAmt { get; set; }
        public string wWinLossYear { get; set; }
        public string wAvgCheckInPeriod { get; set; }
        public string wCRMCompCnt { get; set; }
        public string wCheckInType { get; set; }
        public string wDWTimes { get; set; }
        public string wMthWinLoss { get; set; }

        public string wMthWinLossColor { get; set; }


    }
}
