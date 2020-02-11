using GalaSoft.MvvmLight.Command;
using RollsMary.Others.OthersService;
using RollsMary.Others.Service;
using RollsMary.Others.View;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Others.ViewModel {
    public class MDDashboardViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            //if (_UcPagerVM != null) {
            //    _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
            //    _UcPagerVM.Cleanup();
            //}
            //if (_UcPagerVM2 != null) {
            //    _UcPagerVM2.PropertyChanged -= _UcPagerVM2_PropertyChanged;
            //    _UcPagerVM2.Cleanup();
            //}
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<MDDashboardViewModel>(TypeKey);
        }

        #region private properties
        private IOthersRepository _repository;
        #endregion

        #region Constructor
        public MDDashboardViewModel(IOthersRepository repository) {
            _repository = repository;
        }
        #endregion

        #region getters and setters
        private string _MDAgentAccountType;
        public string MDAgentAccountType {
            get { return _MDAgentAccountType; }
            set {
                Set(() => MDAgentAccountType, ref _MDAgentAccountType, value);
                Vis_CreditAgentInfo = (_MDAgentAccountType == "CREDIT_ACCOUNT");
                Vis_CashAgentInfo = !Vis_CreditAgentInfo;
                RaisePropertyChanged("RespAgentCount");
                RaisePropertyChanged("NotContactCount");
            }
        }

        private bool __Vis_CreditAgentInfo;
        public bool Vis_CreditAgentInfo { get { return __Vis_CreditAgentInfo; } set { Set(() => Vis_CreditAgentInfo, ref __Vis_CreditAgentInfo, value); } }

        private bool __Vis_CashAgentInfo;
        public bool Vis_CashAgentInfo { get { return __Vis_CashAgentInfo; } set { Set(() => Vis_CashAgentInfo, ref __Vis_CashAgentInfo, value); } }

        private string __YearMth;
        public string YearMth { get { return __YearMth; } set { Set(() => YearMth, ref __YearMth, value); } }

        public string TeamName { get { return LoginInfo.wTeamName; } set {; } }
        public string UsrID { get { return LoginInfo.wUserId; } set {; } }

        public int NotContactCount {
            get {
                if (_MDAgentAccountType == "CREDIT_ACCOUNT") {
                    if (MDCreditAgentInfoResult != null) {
                        return MDCreditAgentInfoResult.FirstOrDefault().wNotContactCount ?? 0;
                    } else {
                        return 0;
                    }
                } else {
                    if (MDCashAgentInfoResult != null) {
                        return MDCashAgentInfoResult.FirstOrDefault().wNotContactCount ?? 0;
                    } else {
                        return 0;
                    }
                }
            }
            set {; }
        }

        public int RespAgentCount {
            get {
                if (_MDAgentAccountType == "CREDIT_ACCOUNT") {
                    if (MDCreditAgentInfoResult != null) {
                        return MDCreditAgentInfoResult.FirstOrDefault().wRecordCount ?? 0;
                    } else {
                        return 0;
                    }
                } else {
                    if (MDCashAgentInfoResult != null) {
                        return MDCashAgentInfoResult.FirstOrDefault().wRecordCount ?? 0;
                    } else {
                        return 0;
                    }
                }
            }
            set {; }
        }

        private ObservableCollection<GetMDCreditAgentInfoResult> __MDCreditAgentInfoResult;
        public ObservableCollection<GetMDCreditAgentInfoResult> MDCreditAgentInfoResult { get { return __MDCreditAgentInfoResult; } set { Set(() => MDCreditAgentInfoResult, ref __MDCreditAgentInfoResult, value); } }

        private ObservableCollection<GetMDCashAgentInfoResult> __MDCashAgentInfoResult;
        public ObservableCollection<GetMDCashAgentInfoResult> MDCashAgentInfoResult { get { return __MDCashAgentInfoResult; } set { Set(() => MDCashAgentInfoResult, ref __MDCashAgentInfoResult, value); } }

        private ObservableCollection<GetMDTeamTargetInfoResult> __MDTeamTargetInfoResult;
        public ObservableCollection<GetMDTeamTargetInfoResult> MDTeamTargetInfoResult { get { return __MDTeamTargetInfoResult; } set { Set(() => MDTeamTargetInfoResult, ref __MDTeamTargetInfoResult, value); } }

        private GetMDTeamTargetInfoResult __MDTeamTargetInfo_Target;
        public GetMDTeamTargetInfoResult MDTeamTargetInfo_Target { get { return __MDTeamTargetInfo_Target; } set { Set(() => MDTeamTargetInfo_Target, ref __MDTeamTargetInfo_Target, value); } }

        private GetMDTeamTargetInfoResult __MDTeamTargetInfo_Record;
        public GetMDTeamTargetInfoResult MDTeamTargetInfo_Record { get { return __MDTeamTargetInfo_Record; } set { Set(() => MDTeamTargetInfo_Record, ref __MDTeamTargetInfo_Record, value); } }

        private GetMDTeamTargetInfoResult __MDTeamTargetInfo_Ratio;
        public GetMDTeamTargetInfoResult MDTeamTargetInfo_Ratio { get { return __MDTeamTargetInfo_Ratio; } set { Set(() => MDTeamTargetInfo_Ratio, ref __MDTeamTargetInfo_Ratio, value); } }

        //不需要分頁 20170905  Task #37040 市場部代理管理
        //private UcPagerViewModel _UcPagerVM;
        //public UcPagerViewModel UcPagerVM {
        //    get {
        //        if (_UcPagerVM == null) {
        //            _UcPagerVM = new UcPagerViewModel();
        //            _UcPagerVM.PageSize = 20;
        //            _UcPagerVM.PageNum = 1;
        //            _UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
        //        }
        //        return _UcPagerVM;
        //    }
        //}

        //不需要分頁 20170905  Task #37040 市場部代理管理
        //private UcPagerViewModel _UcPagerVM2;
        //public UcPagerViewModel UcPagerVM2 {
        //    get {
        //        if (_UcPagerVM2 == null) {
        //            _UcPagerVM2 = new UcPagerViewModel();
        //            _UcPagerVM2.PageSize = 20;
        //            _UcPagerVM2.PageNum = 1;
        //            _UcPagerVM2.PropertyChanged += _UcPagerVM2_PropertyChanged;
        //        }
        //        return _UcPagerVM2;
        //    }
        //}

        bool __isPagerLoading = false;
        #endregion

        #region Command
        //Grid Command
        private ICommand _GiftRedemptionCommand;
        public ICommand GiftRedemptionCommand {
            get {
                if (_GiftRedemptionCommand == null) {
                    _GiftRedemptionCommand = new RelayCommand<object>((param) => OnGiftRedemptionCommand(param));
                }
                return _GiftRedemptionCommand;
            }
        }

        private ICommand _PhoneContactCommand;
        public ICommand PhoneContactCommand {
            get {
                if (_PhoneContactCommand == null) {
                    _PhoneContactCommand = new RelayCommand<object>((param) => OnPhoneContactCommand(param));
                }
                return _PhoneContactCommand;
            }
        }

        private ICommand _MeetingContactCommand;
        public ICommand MeetingContactCommand {
            get {
                if (_MeetingContactCommand == null) {
                    _MeetingContactCommand = new RelayCommand<object>((param) => OnMeetingContactCommand(param));
                }
                return _MeetingContactCommand;
            }
        }
        #endregion

        #region public function
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.MDDASHBOARD;
            ModuleTitle = Lang.typeMDDASHBOARD_Core;
            TitleName = Lang.typeMDDASHBOARD_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            // Default set credit account type
            MDAgentAccountType = "CREDIT_ACCOUNT";
            YearMth = LoginInfo.wYearMth;

            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        //Command Function
        //Just override the command which you use.
        public override void Run_ResetCommand() {
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override void Run_SearchCommand() {

            //if (Vis_CreditAgentInfo) {
            LoadCreditAgentInfo();
            //_UcPagerVM.PageNum = 1;

            //} else if (Vis_CashAgentInfo) {
            LoadCashAgentInfo();
            // _UcPagerVM2.PageNum = 1;

            //}
            LoadTeamTargetInfo();

            base.Run_SearchCommand();
        }


        #endregion

        #region private Function
        private async void LoadCreditAgentInfo() {
            try {

                IsBusy = true;
                GetMDCreditAgentInfoRt _creditRt = new GetMDCreditAgentInfoRt() {
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bMainCageCodeIn = LoginInfo.wCageCodeIn,
                    pYearMth = YearMth,
                    pDeptRid = LoginInfo.wDeptRid ?? 0,
                    pTeamRid = LoginInfo.wTeamRid,
                    pUsrRid = LoginInfo.wUserRid ?? 0,
                    pIsCurMth = (LoginInfo.wYearMth == YearMth) ? 'Y' : 'N',
                    pLineGrp = LoginInfo.wLineGrp,//2017-05-17 R#30577 加上wLineGrp處理
                    //bSort = UcPagerVM.SortParam,
                    //bPageNum = UcPagerVM.PageNum,
                    //bPageSize = UcPagerVM.PageSize
                };


                GetMDCreditAgentInfoRp _creditrp = await _repository.GetMDCreditAgentInfo(_creditRt);
                if (_creditrp.msg == "OK") {
                    if (_creditrp.wRecordCount > 0) {
                        MDCreditAgentInfoResult = new ObservableCollection<GetMDCreditAgentInfoResult>(_creditrp.wLst);
                        //   _UcPagerVM.RecordCount = MDCreditAgentInfoResult.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        RaisePropertyChanged("RespAgentCount");
                        RaisePropertyChanged("NotContactCount");

                    } else {
                        //_UcPagerVM.RecordCount = 0;
                        if (MDCreditAgentInfoResult != null)
                            MDCreditAgentInfoResult.Clear();

                        //   _UcPagerVM.RecordCount = 0;
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _creditrp.msg);
                }
            } catch (Exception ex) {
                IsBusy = false;
            } finally {
                //if (__isPagerLoading) {
                //    IsBusy = false;
                //}
            }

        }

        private async void LoadCashAgentInfo() {
            try {

                GetMDCashAgentInfoRt _cashRt = new GetMDCashAgentInfoRt() {
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bMainCageCodeIn = LoginInfo.wCageCodeIn,
                    bCageCodeIn = LoginInfo.wCageCodeIn,
                    pYearMth = YearMth,
                    pDeptRid = LoginInfo.wDeptRid ?? 0,
                    pTeamRid = LoginInfo.wTeamRid,
                    pUsrRid = LoginInfo.wUserRid ?? 0,
                    pIsCurMth = (LoginInfo.wYearMth == YearMth) ? 'Y' : 'N',
                    pLineGrp = LoginInfo.wLineGrp,//2017-05-17 R#30577 加上wLineGrp處理
                    //bSort = UcPagerVM2.SortParam,
                    //bPageNum = UcPagerVM2.PageNum,
                    //bPageSize = UcPagerVM2.PageSize
                };


                GetMDCashAgentInfoRp _cashRp = await _repository.GetMDCashAgentInfo(_cashRt);
                if (_cashRp.msg == "OK") {
                    if (_cashRp.wRecordCount > 0) {
                        MDCashAgentInfoResult = new ObservableCollection<GetMDCashAgentInfoResult>(_cashRp.wLst);
                        //_UcPagerVM2.RecordCount = MDCashAgentInfoResult.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        RaisePropertyChanged("RespAgentCount");
                        RaisePropertyChanged("NotContactCount");
                    } else {
                        // _UcPagerVM2.RecordCount = 0;
                        if (MDCashAgentInfoResult != null)
                            MDCashAgentInfoResult.Clear();

                        // _UcPagerVM2.RecordCount = 0;
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _cashRp.msg);
                }
            } catch (Exception ex) {
                IsBusy = false;
            } finally {
                //if (__isPagerLoading) {
                //    IsBusy = false;
                //}
            }
        }

        private async void LoadTeamTargetInfo() {
            try {
                GetMDTeamTargetInfoRt _targetRt = new GetMDTeamTargetInfoRt() {
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bMainCageCodeIn = LoginInfo.wCageCodeIn,
                    pYearMth = LoginInfo.wYearMth,
                    pDeptRid = LoginInfo.wDeptRid ?? 0,
                    pTeamRid = LoginInfo.wTeamRid,
                    pIsCurMth = (LoginInfo.wYearMth == YearMth) ? 'Y' : 'N',
                    pLineGrp = LoginInfo.wLineGrp//2017-05-17 R#30577 加上wLineGrp處理
                };

                GetMDTeamTargetInfoRp _targetRp = await _repository.GetMDTeamTargetInfo(_targetRt);
                if (_targetRp.msg == "OK") {
                    if (_targetRp.wRecordCount > 0) {
                        MDTeamTargetInfoResult = new ObservableCollection<GetMDTeamTargetInfoResult>(_targetRp.wLst);
                        MDTeamTargetInfo_Target = MDTeamTargetInfoResult.Where(w => w.wRecordType == "TARGET").FirstOrDefault();
                        MDTeamTargetInfo_Record = MDTeamTargetInfoResult.Where(w => w.wRecordType == "RECORD").FirstOrDefault();
                        MDTeamTargetInfo_Ratio = MDTeamTargetInfoResult.Where(w => w.wRecordType == "COMPRATIO").FirstOrDefault();

                    } else {
                        //   _UcPagerVM2.RecordCount = 0;
                        if (MDCashAgentInfoResult != null)
                            MDCashAgentInfoResult.Clear();

                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _targetRp.msg);
                }
            } finally {
                IsBusy = false;
            }

        }

        private void EditData(object pRecord) {
            Check_ActionCodeProcess("EDIT", new ModelBase() { bData = pRecord, bActionType = ActionType.EDIT, bRowID = ((GetEventResult)pRecord).RowID });
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {

        }

        //void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
        //    switch (e.PropertyName) {
        //        case "PageNum":
        //        case "PageSize":
        //        case "SortParam":
        //            if (!IsBusy) {
        //                __isPagerLoading = IsBusy = true;
        //            }
        //            LoadCreditAgentInfo();
        //            break;
        //    }
        //}

        //void _UcPagerVM2_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
        //    switch (e.PropertyName) {
        //        case "PageNum":
        //        case "PageSize":
        //        case "SortParam":
        //            if (!IsBusy) {
        //                __isPagerLoading = IsBusy = true;
        //            }
        //            LoadCashAgentInfo();
        //            break;
        //    }
        //}

        private void OnGiftRedemptionCommand(object pData) {
            string _sAgentCodeIn = "";
            if (_MDAgentAccountType == "CREDIT_ACCOUNT") {
                _sAgentCodeIn = ((GetMDCreditAgentInfoResult)pData).wAgentCodeIn;
            } else {
                _sAgentCodeIn = ((GetMDCashAgentInfoResult)pData).wAgentCodeIn;
            }

            GiftTranRedemModel pParam = new GiftTranRedemModel() { wAgentCodeIn = _sAgentCodeIn, bFunctionCd = ViewModelCode.OPERATECOMPCREDIT, bActionType = ActionType.EDIT };
            CreatePopup(typeof(GiftTranRedemView).Module.Name, typeof(GiftTranRedemView).FullName, "", pParam, true, pParam.bActionType, false);
        }

        private void OnPhoneContactCommand(object pData) {
            string _sAgentCodeIn = "";
            if (_MDAgentAccountType == "CREDIT_ACCOUNT") {
                _sAgentCodeIn = ((GetMDCreditAgentInfoResult)pData).wAgentCodeIn;
            } else {
                _sAgentCodeIn = ((GetMDCashAgentInfoResult)pData).wAgentCodeIn;
            }
            CreatePopup("RollsMary.Agent.dll", "RollsMary.Agent.View.AgentContactLstView", "",
                        new ModelBase() { bAgentCodeIn = _sAgentCodeIn, bData = LoginInfo.wCompNo }, true, ActionType.NONE, false);
        }

        private void OnMeetingContactCommand(object pData) {
            string _sAgentCodeIn = "";
            if (_MDAgentAccountType == "CREDIT_ACCOUNT") {
                _sAgentCodeIn = ((GetMDCreditAgentInfoResult)pData).wAgentCodeIn;
            } else {
                _sAgentCodeIn = ((GetMDCashAgentInfoResult)pData).wAgentCodeIn;
            }
            CreatePopup("RollsMary.Agent.dll", "RollsMary.Agent.View.AgentContactLstView", "",
                        new ModelBase() { bAgentCodeIn = _sAgentCodeIn, bData = LoginInfo.wCompNo }, true, ActionType.NONE, false);
        }
        #endregion
    }
}
