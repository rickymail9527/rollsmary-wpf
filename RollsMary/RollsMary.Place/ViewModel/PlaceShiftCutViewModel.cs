using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Place.PlaceService;
using RollsMary.Place.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading;
using System.Windows.Threading;

namespace RollsMary.Place.ViewModel {

    public class PlaceShiftCutViewModel : Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucPagerVM == null)
                __ucPagerVM.Cleanup();
            if (__spvm != null)
                __spvm.Cleanup();

            Messenger.Default.Unregister<PlaceShiftCutMessage>(this, OnPlaceShiftCutMessage);

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PlaceShiftCutViewModel>(TypeKey);
        }

        #region private properties

        private ObservableCollection<GetPlaceShiftResult> __placeShiftDataList = new ObservableCollection<GetPlaceShiftResult>();
        private IPlaceRepository __repository;

        #endregion private properties

        //Constructor
        /// <summary>
        /// Initializes a new instance of the AgentNavigateHistoryViewModel class.
        /// </summary>
        public PlaceShiftCutViewModel(IPlaceRepository pRepository) {
            __repository = pRepository;
            LoadPlaceShiftCutCommand = new RelayCommand(OnLoadPlaceShiftCutCommand);
            PlaceShiftCutCommand = new RelayCommand<object>(OnPlaceShiftCutCommand);
            CancelCommand = new RelayCommand(() => PopupClose(false));
        }

        #region commands

        public RelayCommand LoadPlaceShiftCutCommand { get; private set; }

        public RelayCommand<object> PlaceShiftCutCommand { get; private set; }

        public RelayCommand CancelCommand { get; private set; }

        #endregion commands

        #region getters and setters

        //private UcCompanyViewModel __ucCompanyVM;
        //public UcCompanyViewModel UcCompanyVM {
        //    get {
        //        //Load when using control
        //        if (__ucCompanyVM == null) {
        //            __ucCompanyVM = new UcCompanyViewModel();
        //            __ucCompanyVM.IsShowAllLocation = __ucCompanyVM.IsShowCurrCode = __ucCompanyVM.IsShowAllCompany = __ucCompanyVM.IsShowLocation = false;
        //            __ucCompanyVM.IsShowDropDownComp = true;
        //        }
        //        return __ucCompanyVM;
        //    }
        //}

        private UcPagerViewModel __ucPagerVM;

        public UcPagerViewModel UcPagerVM {
            get {
                if (__ucPagerVM == null) {
                    __ucPagerVM = new UcPagerViewModel();
                    __ucPagerVM.PropertyChanged += __ucPagerVM_PropertyChanged;
                }
                return __ucPagerVM;
            }
        }

        public ObservableCollection<GetPlaceShiftResult> PlaceShiftCutDataList {
            get { return __placeShiftDataList; }
            set {
                Set(() => PlaceShiftCutDataList, ref __placeShiftDataList, value);
            }
        }

        private string __currentShiftStr = "---";

        public string CurrentShiftStr {
            get { return __currentShiftStr; }
            set { Set(() => CurrentShiftStr, ref __currentShiftStr, value); }
        }

        private int __currentShift = 1;

        public int CurrentShift {
            get { return __currentShift; }
            set { Set(() => CurrentShift, ref __currentShift, value); }
        }

        private bool __allowShiftCut = true;

        public bool AllowShiftCut {
            get { return __allowShiftCut; }
            set { Set(() => AllowShiftCut, ref __allowShiftCut, value); }
        }

        //Search Panel Binding
        private SearchPanelViewModel __spvm;

        public SearchPanelViewModel SearchPanelVM {
            get {
                if (__spvm == null) {
                    __spvm = new SearchPanelViewModel(this.FunctionCd);
                    __spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    //戶口， 狀態
                    __spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Company, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    //_spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Date, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pDateIsShowYearMth = true, pDateIsShowDate = false, });
                    __spvm.UcCompanyVM.IsShowAllLocation = __spvm.UcCompanyVM.IsShowComp = __spvm.UcCompanyVM.IsShowCurrCode = __spvm.UcCompanyVM.IsShowLocation = __spvm.UcCompanyVM.IsShowAllCompany = false;
                    __spvm.UcCompanyVM.IsShowDropDownComp = true;
                    SetInitSearchPanel();
                }
                return __spvm;
            }
        }

        #endregion getters and setters

        #region public functions

        public override void Preload() {
            OnLoadPlaceShiftCutCommand();
            RegisterMessage();
            base.Preload();
        }

        private void RegisterMessage() {
            Messenger.Default.Register<PlaceShiftCutMessage>(this, OnPlaceShiftCutMessage);
        }

        private void OnPlaceShiftCutMessage(PlaceShiftCutMessage pMessage) {
            //OnLoadPlaceShiftCutCommand();
            __ucPagerVM.PageNum = 1;
        }

        public override void Run_Ext1Command() {
            AllowShiftCut = false;
            OnSwitchPlaceShiftCommand(base.UpdateUserRid ?? 0);
            //base.Run_Ext1Command();
        }

        public override bool Before_Ext1Command() {
            //CheckPlaceShiftRt _rt = new CheckPlaceShiftRt() { pCompNo = LoginInfo.wCompNo, pCageCodeIn = LoginInfo.wCageCodeIn, bIsOffline = LoginInfo.wIsOffline };
            //CheckPlaceShiftRp _rp = __repository.CheckPlaceShift(_rt);
            //if (LoginInfo.wUserId == "admin10")
            //    return true;
            //if (_rp.wIsCheck == false)
            //    ShowMessage(DialogType.Caution, Lang.global_msgPlaceShiftTwentyHourOnce);
            //return _rp.wIsCheck;
            return true;
        }

        public override bool Before_SearchCommand() {
            SearchStr = __spvm.GetSearchStr();

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            //OnLoadPlaceShiftCutCommand();
            __ucPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }

        public override void Set_ViewModel() {
            this.FunctionCd = ViewModelCode.PLACE_SHIFTCUT;
            var uriSource = new Uri(@"/RollsMary.Share;Component/Resources/images/icoUpload.png", UriKind.Relative);
            ImageSourceExt1 = new System.Windows.Media.Imaging.BitmapImage(uriSource);
            LabelExt1 = Lang.global_txtShiftCut;
            Ext1ActionType = "SHIFTCUT";
            base.Set_ViewModel();
        }

        //public override void Result_ActionCode(string pFunctionCd, string pActionType, object pParam, bool pResult, long pUpdateUserRid) {
        //    if (pResult == true) {
        //        AllowShiftCut = false;

        //        //if (MessageBox.Show(Lang.msgAskShiftCut, Lang.msgAskConfirm, MessageBoxButton.OKCancel) == MessageBoxResult.OK)
        //        //{
        //        OnSwitchPlaceShiftCommand(pUpdateUserRid);
        //        //}
        //        //else {
        //        //    AllowShiftCut = true;
        //        //}
        //    }

        //    base.Result_ActionCode(pFunctionCd, pActionType, pParam, pResult, pUpdateUserRid);
        //}

        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetPlaceShiftResult>(pListView);
        //}


        #endregion public functions

        #region private functions

        private async void OnSwitchPlaceShiftCommand(long pUpdateUserRid) {
            IsBusy = true;
            try {
                long _offlineTranRID = 0; // RollsMary 3.5 offline tran RID
                int _offlineTranMaxSeq = 0; // RollsMary 3.5 offline tran dtl sequence

                SetPlaceShiftRt _rt = new SetPlaceShiftRt() {
                    pCageCodeIn = LoginInfo.wCageCodeIn,
                    pCompNo = LoginInfo.wCompNo,
                    pUpdBy = pUpdateUserRid,
                    bIsOffline = LoginInfo.wIsOffline
                };

                SetPlaceShiftRp _rp = await __repository.SetPlaceShift(_rt);

                if (_rp.msg == Share.Global.Constants.ConstantString.STR_OK) {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);

                    BaseSetOfflineInfo(OFFLINE_TRAN_MAIN_TYPE.PLACEIN, OFFLINE_TRAN_METHOD.SETSHIFTCUT_PLACE, string.Empty, _rt, 'N', ref _offlineTranRID, ref _offlineTranMaxSeq, _rp.wOfflineParamUpdateXML, _rp.wOfflineRIDMappingXML);

                    GetLastPlaceShiftRp _rtnRp = __repository.GetLastPlaceShift(new GetLastPlaceShiftRt() { pCompNo = LoginInfo.wCompNo, pCageCodeIn = LoginInfo.wCageCodeIn, bIsOffline = LoginInfo.wIsOffline });
                    if (_rtnRp.wLst != null) {
                        _rp.wShiftDate = _rtnRp.wLst.FirstOrDefault().wDate;
                        if (_rp.wShiftDate != null) {
                            Messenger.Default.Send(new PlaceShiftCutMessage {
                                IsLocalChange = true,
                                CurrentCompDate = _rp.wShiftDate
                            });
                        }
                    }
                    //OnLoadPlaceShiftCutCommand();

                    //Set OfflineTran Completed
                    BaseSetOfflineTranCompleted((long)_offlineTranRID);
                }
            } finally {
                IsBusy = false;
            }

            AllowShiftCut = true;
            Run_CloseCommand(PopupResultType.Success);
        }

        private async void OnLoadPlaceShiftCutCommand() {
            IsBusy = true;
            try {
                GetPlaceShiftRp _rp = await __repository.GetPlaceShift(SearchPanelVM.UcCompanyVM.wCompNo, SearchPanelVM.UcCompanyVM.wCageCodeIn, UcPagerVM.PageSize, UcPagerVM.PageNum);

                if (_rp == null || _rp.wLst == null)
                    return;

                PlaceShiftCutDataList = new ObservableCollection<GetPlaceShiftResult>(_rp.wLst);

                UcPagerVM.RecordCount = PlaceShiftCutDataList.Select(s => s.wCnt).FirstOrDefault() ?? 0;
                System.Windows.Application.Current.Dispatcher.Invoke(DispatcherPriority.Normal, (ThreadStart)delegate () {
                    if (__spvm != null) {
                        __spvm.ShowShortSearchPanel();
                    }
                    if (LoginInfo.wCompMainNo == __spvm.UcCompanyVM.wCompNo) {
                        if (_rp.wLst.Length > 0) {
                            GetPlaceShiftResult _rec = _rp.wLst[0];
                            CurrentShiftStr = '[' + _rec.wCompCName + "]" + Environment.NewLine + Lang.global_txtShiftNo + ": " + _rec.wDate == null ? "" : ((DateTime)_rec.wDate).ToString(ConstantString.STR_DATE);
                        }
                    }
                });
            } finally {
                IsBusy = false;
            }
        }

        private void OnPlaceShiftCutCommand(object pPasswordBox) {
            if (pPasswordBox is System.Windows.Controls.PasswordBox) {
                System.Windows.Controls.PasswordBox _pb = pPasswordBox as System.Windows.Controls.PasswordBox;

                if (string.IsNullOrEmpty(_pb.Password)) {
                    ShowMessage(DialogType.Information, Lang.global_msgMissActionCode);
                    return;
                }

                base.Check_ActionCode(ActionType.SHIFTCUT.ToString(), _pb.Password, "", this.FunctionCd);
            }
        }

        private void __ucPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    OnLoadPlaceShiftCutCommand();
                    break;
            }
        }

        private void SetInitSearchPanel() {
            __spvm.UcCompanyVM.wCompNo = LoginInfo.wCompNo;
            //_spvm.UcDateVM.wYearMthText = Lang.global_txtYearMth;
            //_spvm.UcDateVM.wYearMth = LoginInfo.wYearMth;
        }

        #endregion private functions
    }
}