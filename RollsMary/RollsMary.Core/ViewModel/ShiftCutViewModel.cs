using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Core.CoreService;
using RollsMary.Core.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;

namespace RollsMary.Core.ViewModel {

    public class ShiftCutViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            Messenger.Default.Unregister(this);
            _spvm.Cleanup();
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ShiftCutViewModel>(TypeKey);
        }

        #region private properties

        private ObservableCollection<GetCompShiftResult> __compShiftDataList = new ObservableCollection<GetCompShiftResult>();
        private ICoreRepository __repository;

        #endregion private properties

        //Constructor
        /// <summary>
        /// Initializes a new instance of the AgentNavigateHistoryViewModel class.
        /// </summary>
        public ShiftCutViewModel(ICoreRepository pRepository) {
            __repository = pRepository;
            //LoadShiftCutCommand = new RelayCommand(OnLoadShiftCutCommand);
            //ShiftCutCommand = new RelayCommand<object>(OnShiftCutCommand);
            //CancelCommand = new RelayCommand(() => PopupClose(false));
        }

        #region commands

        //public RelayCommand LoadShiftCutCommand { get; private set; }

        //public RelayCommand<object> ShiftCutCommand { get; private set; }

        //public RelayCommand CancelCommand { get; private set; }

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

        public ObservableCollection<GetCompShiftResult> CompShiftDataList {
            get { return __compShiftDataList; }
            set {
                Set(() => CompShiftDataList, ref __compShiftDataList, value);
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
        private SearchPanelViewModel _spvm;

        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    //戶口， 狀態
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Company, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Date, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pDateIsShowYearMth = true, pDateIsShowDate = false, });
                    _spvm.UcCompanyVM.IsShowAllLocation = _spvm.UcCompanyVM.IsShowComp = _spvm.UcCompanyVM.IsShowCurrCode = _spvm.UcCompanyVM.IsShowLocation = _spvm.UcCompanyVM.IsShowAllCompany = false;
                    _spvm.UcCompanyVM.IsShowDropDownComp = true;
                    SetInitSearchPanel();
                }
                return _spvm;
            }
        }

        #endregion getters and setters

        #region public functions

        public override void Preload() {
            OnLoadShiftCutCommand();
            base.Preload();
        }

        public override void Run_Ext1Command() {
            AllowShiftCut = false;
            OnSwitchCompShiftCommand();
            base.Run_Ext1Command();
        }

        public override bool Before_SearchCommand() {

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            __ucPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }


        #endregion public functions

        public override void Set_ViewModel() {
            this.FunctionCd = ViewModelCode.COMP_SHIFTCUT;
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
        //        OnSwitchCompShiftCommand();
        //        //}
        //        //else {
        //        //    AllowShiftCut = true;
        //        //}
        //    }

        //    base.Result_ActionCode(pFunctionCd, pActionType, pParam, pResult, pUpdateUserRid);
        //}

        #region private functions

        private void RegisterMessages() {
            Messenger.Default.Register<ShiftCutMessage>(this, OnShiftCutMessage);
        }

        private void OnShiftCutMessage(ShiftCutMessage pMessage) {
            if (!pMessage.IsLocalChange)
                Run_SearchCommand();
        }

        private async void OnSwitchCompShiftCommand() {
            SetSwitchCompShiftRp _rp = await __repository.SetSwitchCompShift(new SetSwitchCompShiftRt() {
                pCompMainNo = LoginInfo.wCompMainNo,
                pCompNo = LoginInfo.wCompNo,
                pCageCodeIn = LoginInfo.wCageCodeIn,
                pLineGrp = LoginInfo.wLineGrp,
                pUpdBy = base.UpdateUserRid ?? 0
            });

            if (_rp.msg == Share.Global.Constants.ConstantString.STR_OK) {

                if (_rp.wData != null) {
                    if (LoginInfo.wInputShift.First() != _rp.wData.wInputShift) {
                        Messenger.Default.Send(new ShiftCutMessage {
                            IsLocalChange = true,
                            CurrentCompDate = _rp.wData.wInputDate,
                            CurrentCompShift = _rp.wData.wInputShift
                        });
                    }

                    //2019-11-11 發現營運Rollsmary.opt.eOPTranDtlSection , RollsMary_Operate.dbo.eOperateTran, RollsMary_Operate.dbo.eOperateTranDtl的wPeriodCodeIn不正確，原因是截更的時候如果已經跳了月份，但沒有更新LoginInfo.wPeriodCodeIn,所以這裡加上
                    if (LoginInfo.wCageCodeIn == _rp.wData.wCageCodeIn && !string.IsNullOrEmpty(_rp.wData.wPeriodCodeIn) && LoginInfo.wPeriodCodeIn != _rp.wData.wPeriodCodeIn) {
                        LoginInfo.wPeriodCodeIn = _rp.wData.wPeriodCodeIn;
                    }
                }

                //OnLoadShiftCutCommand();
                __ucPagerVM.PageNum = 1;
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _rp.msg);
            }

            AllowShiftCut = true;
        }

        private async void OnLoadShiftCutCommand() {
            GetCompShiftListRp _rp = await __repository.GetCompShiftList(new GetCompShiftListRt() {
                pCompNo = SearchPanelVM.UcCompanyVM.wCompNo,
                pCageCodeIn = SearchPanelVM.UcCompanyVM.wCageCodeIn ?? "",
                pPeriodCodeIn = String.Format("{0}_{1}_00", LoginInfo.wCompNo, SearchPanelVM.UcDateVM.wYearMth),
                bPageSize = UcPagerVM.PageSize,
                bPageNum = UcPagerVM.PageNum
            });

            if (_rp == null || _rp.wLst == null)
                return;

            CompShiftDataList = new ObservableCollection<GetCompShiftResult>(_rp.wLst);

            UcPagerVM.RecordCount = CompShiftDataList.Select(s => s.wCnt).FirstOrDefault() ?? 0;

            if (LoginInfo.wCompMainNo == _spvm.UcCompanyVM.wCompNo) {
                if (_rp.wLst.Length > 0) {
                    GetCompShiftResult _rec = _rp.wLst[0];
                    CurrentShiftStr = '[' + _rec.wCompCName + "]" + Environment.NewLine + Share.Resources.Lang.global_txtShiftNo + ": " + _rec.wStartDateTime == null ? "" : ((DateTime)_rec.wStartDateTime).ToString(ConstantString.STR_DATE);
                }
            }
        }

        //private void OnShiftCutCommand(object pPasswordBox) {
        //    if (pPasswordBox is System.Windows.Controls.PasswordBox) {
        //        System.Windows.Controls.PasswordBox _pb = pPasswordBox as System.Windows.Controls.PasswordBox;

        //        if (string.IsNullOrEmpty(_pb.Password)) {
        //            ShowMessage(DialogType.Information, Share.Resources.Lang.global_msgMissActionCode);
        //            return;
        //        }

        //        base.Check_ActionCode(ActionType.SHIFTCUT.ToString(), _pb.Password, "", this.FunctionCd);
        //    }
        //}

        private void __ucPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    OnLoadShiftCutCommand();
                    break;
            }
        }

        private void SetInitSearchPanel() {
            _spvm.UcCompanyVM.wCompNo = LoginInfo.wCompNo;
            _spvm.UcDateVM.wYearMthText = Lang.global_txtYearMth;
            _spvm.UcDateVM.wYearMth = LoginInfo.wYearMth;
        }

        #endregion private functions
    }
}