using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Settlement.Service;
using RollsMary.Settlement.SettlementService;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Settlement.ViewModel.Popup {
    public class PopupAddSettleInstantCommViewModel : ViewModelBase {


        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupAddSettleInstantCommViewModel>(TypeKey);
        }

        #region private properties
        private ISettlementRepository __repository;
        #endregion

        public PopupAddSettleInstantCommViewModel() {
            __repository = new SettlementRepository();
        }

        #region Public Function
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.SETTLEINSTANTMANAGEMENT;
            ModuleTitle = "";
            TitleName = "";

            base.Set_ViewModel();
        }

        public override void Preload() {

            UcCompanyVM2.IsPlayTypeFollowRollComp = true;
            UcAgentCodeVM.PropertyChanged += UcAgentCodeVM_PropertyChanged;
            UcAgentCodeVM2.PropertyChanged += UcAgentCodeVM2_PropertyChanged;
            UcCompanyVM2.PropertyChanged += UcCompanyVM2_PropertyChanged;
            UcSettleTypeListVM.PropertyChanged += UcSettleTypeListVM_PropertyChanged;
            SettleInstantCommSet.PropertyChanged += SettleInstantCommSet_PropertyChanged;
            SettleInstantCommSet.wType = "I";
            UcSettleTypeListVM.SelectedValue = "I";
            UcSettleTypeListVM.wIsEnabled = false;
            base.Preload();

            Set_CommandEnable(Share.Global.Constants.CommandLst.ResetCommand, false);
            Set_CommandEnable(Share.Global.Constants.CommandLst.AddCommand, false);
            Set_CommandEnable(Share.Global.Constants.CommandLst.SearchCommand, false);
        }

        private void SettleInstantCommSet_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wType") {
                IsShowAgentUc = __SettleInstantCommSet.wType == "I";
                IsShowHavePoint = __SettleInstantCommSet.wType == "I" && __SettleInstantCommSet.wSettleType == "MI";
                if (__SettleInstantCommSet.wType == "D")
                    LoadData("");
            } else if (e.PropertyName == "wSettleType") {
                IsMI = __SettleInstantCommSet.wSettleType == "MI";
                IsShowHavePoint = __SettleInstantCommSet.wSettleType == "MI" && __SettleInstantCommSet.wType == "I";
            }
        }

        private void UcSettleTypeListVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            SettleInstantCommSet.PropertyChanged -= SettleInstantCommSet_PropertyChanged;
            SettleInstantCommSet.PropertyChanged += SettleInstantCommSet_PropertyChanged;
            if (e.PropertyName == "SelectedItem") {
                if (__UcSettleTypeListVM.SelectedValue == "MI")
                    SettleInstantCommSet.wSettleType = "MI";
                else
                    SettleInstantCommSet.wSettleType = "I";
            }
        }

        private void UcAgentCodeVM2_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wAgentCodeIn")
                if (!string.IsNullOrEmpty(_UcAgentCodeVM2.wAgentCodeIn))
                    LoadData(_UcAgentCodeVM2.wAgentCodeIn);
        }

        private void UcCompanyVM2_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wLocation" ||
                   e.PropertyName == "wChipCode" ||
                   e.PropertyName == "wCompNo" ||
                   e.PropertyName == "wCurrCode" ||
                   e.PropertyName == "wPlayType") {
                if (!string.IsNullOrEmpty(_UcAgentCodeVM.wAgentCodeIn))
                    LoadData(_UcAgentCodeVM.wAgentCodeIn);
            }
        }

        private void UcAgentCodeVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wAgentCodeIn") {
                if (!string.IsNullOrEmpty(_UcCompanyVM2.wLocation))
                    LoadData(_UcAgentCodeVM.wAgentCodeIn);
            }
        }

        public override void Run_SaveCommand() {
            base.Run_SaveCommand();

            SaveData();
        }
        #endregion

        #region Properties

        private UcAgentViewModel _UcAgentCodeVM;
        public UcAgentViewModel UcAgentCodeVM {
            get {
                if (_UcAgentCodeVM == null) {
                    _UcAgentCodeVM = new UcAgentViewModel();
                }
                return _UcAgentCodeVM;
            }
        }

        private UcAgentViewModel _UcAgentCodeVM2;
        public UcAgentViewModel UcAgentCodeVM2 {
            get {
                if (_UcAgentCodeVM2 == null) {
                    _UcAgentCodeVM2 = new UcAgentViewModel();
                    _UcAgentCodeVM2.VisAgentCodeText = System.Windows.Visibility.Collapsed;
                }
                return _UcAgentCodeVM2;
            }
        }

        private UcCompanyViewModel _UcCompanyVM2;
        public UcCompanyViewModel UcCompanyVM2 {
            get {
                //Load when using control
                if (_UcCompanyVM2 == null) {
                    _UcCompanyVM2 = new UcCompanyViewModel();
                    _UcCompanyVM2.IsShowLocation = true;
                    _UcCompanyVM2.IsShowComp = false;
                    _UcCompanyVM2.IsShowCurrCode = true;
                    _UcCompanyVM2.IsShowDropDownComp = true;
                    _UcCompanyVM2.IsShowAllCompany = true;
                    _UcCompanyVM2.IsShowAllLocation = true;
                    _UcCompanyVM2.IsCompanyAll = false;
                    _UcCompanyVM2.IsChipAll = false;
                    _UcCompanyVM2.IsShowChipCode = true;
                    _UcCompanyVM2.IsShowChipType = false;
                    _UcCompanyVM2.IsShowPlayType = true;
                    _UcCompanyVM2.IsShowDoubleIdentity = false;
                }
                return _UcCompanyVM2;
            }
        }

        private GetSettleInstantCommSetLstResult __SettleInstantCommSet;
        public GetSettleInstantCommSetLstResult SettleInstantCommSet {
            get {
                if (__SettleInstantCommSet == null) {
                    __SettleInstantCommSet = new GetSettleInstantCommSetLstResult();
                }
                return __SettleInstantCommSet;
            }
            set { Set(() => SettleInstantCommSet, ref __SettleInstantCommSet, value); }
        }

        private UcListViewModel __UcSettleTypeListVM;
        public UcListViewModel UcSettleTypeListVM {
            get {
                if (__UcSettleTypeListVM == null) {
                    __UcSettleTypeListVM = new UcListViewModel();
                    __UcSettleTypeListVM.ItemList = new List<Share.Models.Option>();
                    __UcSettleTypeListVM.ItemList.AddRange(InstantSettleTypeOptLst.Options);
                    __UcSettleTypeListVM.ItemListName = Lang.global_txtValue;
                }
                return __UcSettleTypeListVM;
            }
            set {
                Set(() => UcSettleTypeListVM, ref __UcSettleTypeListVM, value);
            }
        }

        private bool _IsMI;
        public bool IsMI { get { return _IsMI; } set { Set(() => IsMI, ref _IsMI, value); } }

        private bool _IsShowAgentUc;
        public bool IsShowAgentUc { get { return _IsShowAgentUc; } set { Set(() => IsShowAgentUc, ref _IsShowAgentUc, value); } }

        private bool _IsShowHavePoint;
        public bool IsShowHavePoint { get { return _IsShowHavePoint; } set { Set(() => IsShowHavePoint, ref _IsShowHavePoint, value); } }

        #endregion

        #region Private Function
        private void SaveData() {
            if (PageActionType == ActionType.INSERT) {
                List<GetSettleInstantCommSetLstResult> _Lst = new List<GetSettleInstantCommSetLstResult>();
                _Lst.Add(SettleInstantCommSet);
                __repository.SetSettleInstantCommSetProcess(new SetSettleInstantCommSetProcessRt() {
                    pData = _Lst.ToArray()
                });
            } else if (PageActionType == ActionType.UPDATE) {
                List<GetSettleInstantCommSetLstResult> _Lst = new List<GetSettleInstantCommSetLstResult>();
                SettleInstantCommSet.RecordState = "U";
                SettleInstantCommSet.wUpdBy = LoginInfo.wUserRid;
                SettleInstantCommSet.wUpdDt = DateTime.UtcNow.AddHours(8);
                _Lst.Add(SettleInstantCommSet);
                __repository.SetSettleInstantCommSetProcess(new SetSettleInstantCommSetProcessRt() {
                    pData = _Lst.ToArray()
                });
            }
        }

        private void ResetSettleType() {
            UcSettleTypeListVM.wIsEnabled = false;
            UcSettleTypeListVM.SelectedValue = "I";
        }

        private async void LoadData(string pAgentCodeIn) {
            if (string.IsNullOrEmpty(UcAgentCodeVM.wAgentCodeIn) && string.IsNullOrEmpty(UcAgentCodeVM2.wAgentCodeIn))
                return;
            if (!string.IsNullOrEmpty(_UcCompanyVM2.wLocation) &&
                !string.IsNullOrEmpty(_UcCompanyVM2.wCageCodeIn) &&
                !string.IsNullOrEmpty(__SettleInstantCommSet.wType) &&
                !string.IsNullOrEmpty(_UcCompanyVM2.wCurrCode) &&
                !string.IsNullOrEmpty(_UcCompanyVM2.wChipCode) &&
                _UcCompanyVM2.wPlayType != null) {

                try {
                    IsBusy = true;
                    GetSettleInstantCommSetLstRp _rp = await __repository.GetSettleInstantCommSetLst(new GetSettleInstantCommSetLstRt() {
                        pLocation = _UcCompanyVM2.wLocation,
                        pCompNo = _UcCompanyVM2.wCompNo,
                        pCageCodeIn = _UcCompanyVM2.wCageCodeIn,
                        pAgentCodeIn = pAgentCodeIn,
                        pIncludeDownLine = "N",
                        pChipCode = _UcCompanyVM2.wChipCode,
                        pCurrCode = _UcCompanyVM2.wCurrCode,
                        pPlayType = _UcCompanyVM2.wPlayType,
                        pSettleType = __UcSettleTypeListVM.SelectedValue,
                        pType = __SettleInstantCommSet.wType
                    });
                    if (_rp.wLst == null || _rp.wLst.Count() == 0) {
                        PageActionType = ActionType.INSERT;
                        ResetSettleType();
                        if (!string.IsNullOrEmpty(_UcAgentCodeVM2.wAgentCodeIn))
                            ShowMessage(DialogType.Caution, Lang.global_msgErrRecordNotFound);
                    } else {
                        if (string.IsNullOrEmpty(UcAgentCodeVM2.wAgentCodeIn)) {
                            PageActionType = ActionType.UPDATE;
                            var _Lst = new DataList<GetSettleInstantCommSetLstResult>(_rp.wLst);
                            SettleInstantCommSet = _Lst.Where(x => x.wChipCode == _UcCompanyVM2.wChipCode &&
                                    x.wCurrCode == _UcCompanyVM2.wCurrCode && x.wPlayType == _UcCompanyVM2.wPlayType &&
                                    x.wCageCodeIn == _UcCompanyVM2.wCageCodeIn && x.wCompNo == _UcCompanyVM2.wCompNo).FirstOrDefault();
                            UcSettleTypeListVM.wIsEnabled = SettleInstantCommSet.wHaveMthInstant == "Y";
                            UcSettleTypeListVM.SelectedValue = SettleInstantCommSet.wType;
                        } else {
                            var obj = _rp.wLst.FirstOrDefault();
                            SettleInstantCommSet.wHaveMthInstant = obj.wHaveMthInstant;
                            SettleInstantCommSet.wCommRate_C = obj.wCommRate_C;
                            SettleInstantCommSet.wCommRate_CI = obj.wCommRate_CI;
                            SettleInstantCommSet.wCommRate_S = obj.wCommRate_S;
                            SettleInstantCommSet.wCommRate_I = obj.wCommRate_I;
                            SettleInstantCommSet.wCommRate_MI = obj.wCommRate_MI;
                            SettleInstantCommSet.wDrinkRate_C = obj.wDrinkRate_C;
                            SettleInstantCommSet.wDrinkRate_CI = obj.wDrinkRate_CI;
                            SettleInstantCommSet.wDrinkRate_S = obj.wDrinkRate_S;
                            SettleInstantCommSet.wDrinkRate_I = obj.wDrinkRate_I;
                            SettleInstantCommSet.wDrinkRate_MI = obj.wDrinkRate_MI;
                        }
                    }
                    if (string.IsNullOrEmpty(_UcAgentCodeVM2.wAgentCodeIn))
                        SettleInstantCommSet.wAgentCodeIn = _UcAgentCodeVM.wAgentCodeIn;
                    UcAgentCodeVM2.Reset();
                } catch (Exception _ex) {
                    ShowMessage(DialogType.Error, _ex.Message);
                } finally {
                    IsBusy = false;
                }
            } else {
                PageActionType = ActionType.INSERT;
            }
        }
        #endregion
    }
}
