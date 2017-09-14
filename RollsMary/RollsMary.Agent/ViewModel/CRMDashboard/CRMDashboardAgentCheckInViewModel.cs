using GalaSoft.MvvmLight.Command;
using RollsMary.Agent.AgentService;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;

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
        #endregion commands

        #region getters and setters

        private UcPagerViewModel _LastWinLoss_UcPagerVM;

        public UcPagerViewModel LastWinLoss_UcPagerVM {
            get {
                if (_LastWinLoss_UcPagerVM == null) {
                    _LastWinLoss_UcPagerVM = new UcPagerViewModel();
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

        private string __custWinLossPeriodType = "";
        public string CustWinLossPeriodType { get { return __custWinLossPeriodType; } set { __custWinLossPeriodType = value; /*Load_CustWinLossTran();*/ _LastWinLoss_UcPagerVM.PageNum = 1; } }

        private string __custWinLossChipType = "";
        public string CustWinLossChipType { get { return __custWinLossChipType; } set { __custWinLossChipType = value; /*Load_CustWinLossTran();*/ _LastWinLoss_UcPagerVM.PageNum = 1; } }

        private string __custWinLossPlayType = "";
        public string CustWinLossPlayType { get { return __custWinLossPlayType; } set { __custWinLossPlayType = value; /*Load_CustWinLossTran();*/ _LastWinLoss_UcPagerVM.PageNum = 1; } }

        //<!--最近輸贏數 LastestWinLoss-->
        private ObservableCollection<GetCustWinLossTranListResult> __custWinLossTranDataList = new ObservableCollection<GetCustWinLossTranListResult>();
        public ObservableCollection<GetCustWinLossTranListResult> CustWinLossTranDataList {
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

        private Base.BaseService.SUNCRM_GetAgentLastActivityResult __agentActivity;
        public Base.BaseService.SUNCRM_GetAgentLastActivityResult AgentActivity { get { return __agentActivity; } set { Set(() => AgentActivity, ref __agentActivity, value); } }

        private GetCRMAgentCheckInResult __CRMCheckInResult;
        public GetCRMAgentCheckInResult CRMCheckInResult { get { return __CRMCheckInResult; } set { Set(() => CRMCheckInResult, ref __CRMCheckInResult, value); } }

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
                    Load_CheckInData();
                    break;

                case "SHOWACCOUNTDATA":
                    IsShowAccountData = true;
                    Load_AccountData();
                    break;




            }

            ResetShowDetail(DetailTitle);
        }

        private void ResetShowDetail(string DetailTitle) {
            IsShowLastestWinLoss = DetailTitle == "SHOWLASTESTWINLOSS" ? IsShowLastestWinLoss : false;
            IsShowCheckInData = DetailTitle == "SHOWAGENTCHECKIN" ? IsShowCheckInData : false;
            IsShowAccountData = DetailTitle == "SHOWACCOUNTDATA" ? IsShowAccountData : false;
        }

        private async void Load_CheckInData() {
            IsCheckInBusy = true;
            var rtn = await __repository.GetCRMAgentCheckInAsync(new GetCRMAgentCheckInRt() {
                pAgentCodeIn = AgentCodeIn
            });
            if (rtn.msg == "OK") {
                CRMCheckInResult = rtn.wResult;
            }
            IsCheckInBusy = false;
        }

        private async void Load_AccountData() {
            IsAccountDataBusy = true;
            Base.BaseService.GetAgentLastActivityRp _GetAgentLastActivityRp = await new Base.Service.BaseRepository().GetAgentLastActivityAsync(new Base.BaseService.GetAgentCRMBarByKeyRt() {
                AgentCodeIn = AgentCodeIn
            });
            if (_GetAgentLastActivityRp.msg == "OK") {
                AgentActivity = _GetAgentLastActivityRp.wData.FirstOrDefault();
            }
            IsAccountDataBusy = false;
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
                GetCustWinLossTranListRp _custWinLossTranRp = await __repository.GetCustWinLossTranList(new GetCustWinLossTranListRt() {
                    pAgentCodeIn = AgentCodeIn,
                    pStartDate = _startDate,
                    pEndDate = null,
                    pPlayType = CustWinLossPlayType,
                    pChipType = CustWinLossChipType,
                    pLineGrp = Share.Global.LoginInfo.wLineGrp,
                    bSort = _LastWinLoss_UcPagerVM.SortParam,
                    bPageNum = _LastWinLoss_UcPagerVM.PageNum,
                    bPageSize = _LastWinLoss_UcPagerVM.PageSize
                });

                if (_custWinLossTranRp != null && _custWinLossTranRp.wLst != null && _custWinLossTranRp.wLst.Count() > 0) {
                    _LastWinLoss_UcPagerVM.RecordCount = _custWinLossTranRp.wLst.Select(s => s.wCnt).FirstOrDefault() ?? 0;
                } else {
                    _LastWinLoss_UcPagerVM.RecordCount = 0;
                }

                CustWinLossTranDataList = new ObservableCollection<GetCustWinLossTranListResult>(_custWinLossTranRp.wLst);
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
}
