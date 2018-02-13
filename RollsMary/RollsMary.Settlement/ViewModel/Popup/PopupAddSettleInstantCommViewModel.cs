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

            UcAgentCodeVM.PropertyChanged += UcAgentCodeVM_PropertyChanged;
            UcAgentCodeVM2.PropertyChanged += UcAgentCodeVM2_PropertyChanged;
            UcCompanyVM2.PropertyChanged += UcCompanyVM2_PropertyChanged;
            UcTypeListVM.PropertyChanged += UcTypeListVM_PropertyChanged;
            SettleInstantCommSet.PropertyChanged += SettleInstantCommSet_PropertyChanged;
            SettleInstantCommSet.wType = "I";
            UcTypeListVM.SelectedValue = "I";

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

        private void UcTypeListVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "SelectedItem") {
                if (__UcTypeListVM.SelectedValue == "Y")
                    SettleInstantCommSet.wType = "MI";
                else
                    SettleInstantCommSet.wType = "I";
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

        private UcListViewModel __UcTypeListVM;
        public UcListViewModel UcTypeListVM {
            get {
                if (__UcTypeListVM == null) {
                    __UcTypeListVM = new UcListViewModel();
                    __UcTypeListVM.ItemList = new List<Share.Models.Option>();
                    __UcTypeListVM.ItemList.AddRange(InstantSettleTypeOptLst.Options);
                    __UcTypeListVM.ItemListName = Lang.global_txtValue;
                }
                return __UcTypeListVM;
            }
            set {
                Set(() => UcTypeListVM, ref __UcTypeListVM, value);
            }
        }

        //private string _wType;
        //public string wType {
        //    get { return _wType; }
        //    set {
        //        Set(() => wType, ref _wType, value);
        //        IsShowAgentUc = value == "I";
        //        IsShowHavePoint = value == "I" && _wSettleType == "MI";
        //        if (value == "D")
        //            LoadData("");
        //    }
        //}

        //private string _wSettleType;
        //public string wSettleType {
        //    get { return _wSettleType; }
        //    set {
        //        Set(() => wSettleType, ref _wSettleType, value);
        //        IsMI = value == "MI";
        //        IsShowHavePoint = value == "MI" && _wType == "I";
        //    }
        //}

        //private string _wChipCode;
        //public string wChipCode { get { return _wChipCode; } set { Set(() => wChipCode, ref _wChipCode, value); } }

        //private string _wCurrCode;
        //public string wCurrCode { get { return _wCurrCode; } set { Set(() => wCurrCode, ref _wCurrCode, value); } }

        //private string _wHaveMthInstant;
        //public string wHaveMthInstant { get { return _wHaveMthInstant; } set { Set(() => wHaveMthInstant, ref _wHaveMthInstant, value); } }

        //private string _wHavePoint;
        //public string wHavePoint {
        //    get { return _wHavePoint; }
        //    set { Set(() => wHavePoint, ref _wHavePoint, value); }
        //}

        //private string _wPlayType;
        //public string wPlayType { get { return _wPlayType; } set { Set(() => wPlayType, ref _wPlayType, value); } }

        //private decimal _wCommRate_C;
        //public decimal wCommRate_C { get { return _wCommRate_C; } set { Set(() => wCommRate_C, ref _wCommRate_C, value); } }

        //private decimal _wCommRate_CI;
        //public decimal wCommRate_CI { get { return _wCommRate_CI; } set { Set(() => wCommRate_CI, ref _wCommRate_CI, value); } }

        //private decimal _wCommRate_S;
        //public decimal wCommRate_S { get { return _wCommRate_S; } set { Set(() => wCommRate_S, ref _wCommRate_S, value); } }

        //private decimal _wCommRate_I;
        //public decimal wCommRate_I { get { return _wCommRate_I; } set { Set(() => wCommRate_I, ref _wCommRate_I, value); } }

        //private decimal _wCommRate_MI;
        //public decimal wCommRate_MI { get { return _wCommRate_MI; } set { Set(() => wCommRate_MI, ref _wCommRate_MI, value); } }

        //private decimal _wDrinkRate_C;
        //public decimal wDrinkRate_C { get { return _wDrinkRate_C; } set { Set(() => wDrinkRate_C, ref _wDrinkRate_C, value); } }

        //private decimal _wDrinkRate_CI;
        //public decimal wDrinkRate_CI { get { return _wDrinkRate_CI; } set { Set(() => wDrinkRate_CI, ref _wDrinkRate_CI, value); } }

        //private decimal _wDrinkRate_S;
        //public decimal wDrinkRate_S { get { return _wDrinkRate_S; } set { Set(() => wDrinkRate_S, ref _wDrinkRate_S, value); } }

        //private decimal _wDrinkRate_I;
        //public decimal wDrinkRate_I { get { return _wDrinkRate_I; } set { Set(() => wDrinkRate_I, ref _wDrinkRate_I, value); } }

        //private decimal _wDrinkRate_MI;
        //public decimal wDrinkRate_MI { get { return _wDrinkRate_MI; } set { Set(() => wDrinkRate_MI, ref _wDrinkRate_MI, value); } }

        private bool _IsMI;
        public bool IsMI { get { return _IsMI; } set { Set(() => IsMI, ref _IsMI, value); } }

        private bool _IsShowAgentUc;
        public bool IsShowAgentUc { get { return _IsShowAgentUc; } set { Set(() => IsShowAgentUc, ref _IsShowAgentUc, value); } }

        private bool _IsShowHavePoint;
        public bool IsShowHavePoint { get { return _IsShowHavePoint; } set { Set(() => IsShowHavePoint, ref _IsShowHavePoint, value); } }

        private bool _HaveMthInstantFlag = false;
        public bool HaveMthInstantFlag { get { return _HaveMthInstantFlag; } set { Set(() => HaveMthInstantFlag, ref _HaveMthInstantFlag, value); } }

        #endregion

        #region Private Function
        private void SaveData() {
            if (PageActionType == ActionType.INSERT) {
                List<GetSettleInstantCommSetLstResult> _Lst = new List<GetSettleInstantCommSetLstResult>();
                //SettleInstantCommSet = new GetSettleInstantCommSetLstResult() {
                //    RowID = -1,
                //    wCompNo = UcCompanyVM2.SelectedCompany.wCompNo,
                //    wAgentCodeIn = UcAgentCodeVM.wAgentCodeIn,
                //    wCageCodeIn = LoginInfo.wCageCodeIn,
                //    wLineGrp = UcAgentCodeVM.AgentData.wLineGrp,
                //    wType = wType,
                //    wSettleType = wSettleType,
                //    wChipCode = wChipCode,
                //    wCurrCode = wCurrCode,
                //    wPlayType = wPlayType,
                //    wCommRate_C = wCommRate_C,
                //    wCommRate_CI = wCommRate_CI,
                //    wCommRate_I = wCommRate_I,
                //    wCommRate_MI = wCommRate_MI,
                //    wCommRate_S = wCommRate_S,
                //    wDrinkRate_C = wDrinkRate_C,
                //    wDrinkRate_CI = wDrinkRate_CI,
                //    wDrinkRate_I = wDrinkRate_I,
                //    wDrinkRate_MI = wDrinkRate_MI,
                //    wDrinkRate_S = wDrinkRate_S,
                //    wHavePoint = wHavePoint,
                //    wHaveMthInstant = wHaveMthInstant,
                //    wUpdDt = DateTime.UtcNow.AddHours(8),
                //    wStatus = "O",
                //    RecordState = "N"
                //};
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

        private async void LoadData(string pAgentCodeIn) {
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
                        pSettleType = __UcTypeListVM.SelectedValue,
                        pType = __SettleInstantCommSet.wType
                    });
                    if (_rp.wLst == null || _rp.wLst.Count() == 0) {
                        PageActionType = ActionType.INSERT;
                        if (!string.IsNullOrEmpty(_UcAgentCodeVM2.wAgentCodeIn))
                            ShowMessage(DialogType.Caution, Lang.global_msgErrRecordNotFound);
                    } else {
                        PageActionType = ActionType.UPDATE;
                        var _Lst = new DataList<GetSettleInstantCommSetLstResult>(_rp.wLst);
                        SettleInstantCommSet = _Lst.Where(x => x.wChipCode == _UcCompanyVM2.wChipCode &&
                                x.wCurrCode == _UcCompanyVM2.wCurrCode && x.wPlayType == _UcCompanyVM2.wPlayType).FirstOrDefault();
                        HaveMthInstantFlag = SettleInstantCommSet.wHaveMthInstant == "Y";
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
