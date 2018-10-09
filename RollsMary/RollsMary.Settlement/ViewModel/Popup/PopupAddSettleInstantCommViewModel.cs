using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Settlement.Service;
using RollsMary.Settlement.SettlementService;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Settlement.ViewModel.Popup {
    public class PopupAddSettleInstantCommViewModel : ViewModelBase {


        public override void Cleanup() {
            if (_UcAgentCodeVM != null) {
                _UcAgentCodeVM.PropertyChanged -= UcAgentCodeVM_PropertyChanged;
                _UcAgentCodeVM.Cleanup();
            }
            if (_UcAgentCodeVM2 != null) {
                _UcAgentCodeVM2.PropertyChanged -= UcAgentCodeVM2_PropertyChanged;
                _UcAgentCodeVM2.Cleanup();
            }
            if (_UcCompanyVM != null) {
                _UcCompanyVM.PropertyChanged -= UcCompanyVM_PropertyChanged;
                _UcCompanyVM.Cleanup();
            }
            if (_UcSettleTypeListVM != null) {
                _UcSettleTypeListVM.PropertyChanged -= UcSettleTypeListVM_PropertyChanged;
                _UcSettleTypeListVM.Cleanup();
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupAddSettleInstantCommViewModel>(TypeKey);
        }

        #region Private Properties
        private ISettlementRepository __repository;
        #endregion


        #region ICommand
        public ICommand ChipCodeChange { get; set; }

        public ICommand SettingChange { get; set; }
        #endregion

        public PopupAddSettleInstantCommViewModel() {
            ChipCodeChange = new RelayCommand<object>(LoadMCurrLst);
            SettingChange = new RelayCommand(OnSettingChange);
            __repository = new SettlementRepository();
        }

        #region Public Function
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.POPUPADDSETTLEINSTANTCOMM;
            ModuleTitle = "";
            TitleName = "";

            base.Set_ViewModel();
        }

        public override void Preload() {
            UcAgentCodeVM.PropertyChanged += UcAgentCodeVM_PropertyChanged;
            UcAgentCodeVM2.PropertyChanged += UcAgentCodeVM2_PropertyChanged;
            UcCompanyVM.PropertyChanged += UcCompanyVM_PropertyChanged;
            UcSettleTypeListVM.PropertyChanged += UcSettleTypeListVM_PropertyChanged;
            SettleInstantCommSet.wType = "I";
            UcSettleTypeListVM.SelectedValue = "I";
            UcSettleTypeListVM.wIsEnabled = false;
            LoadMCurrency();
            VisSpPlayType = SysInfo.IsAllSelectRollModeComp(UcCompanyVM.wCompNo) ? Visibility.Visible : Visibility.Collapsed;
            base.Preload();
        }

        private void SettleInstantCommSet_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wType") {
                VisLineGrp = Visibility.Collapsed;
                IsShowAgentUc = __SettleInstantCommSet.wType == "I" || __SettleInstantCommSet.wType == "D1";
                RaisePropertyChanged("IsRefSettingEnable");
                IsShowHavePoint = (__SettleInstantCommSet.wType == "I" || __SettleInstantCommSet.wType == "D1") && __SettleInstantCommSet.wSettleType == "MI";
                if (__SettleInstantCommSet.wType == "D") {
                    LoadData("");
                    VisLineGrp = Visibility.Visible;
                }
            }
        }

        private void UcSettleTypeListVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "SelectedItem") {
                LoadData(_UcAgentCodeVM.wAgentCodeIn);
            }
        }

        private void UcAgentCodeVM2_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wAgentCodeIn")
                if (_UcAgentCodeVM2.wAgentCodeIn != null) {
                    LoadData(_UcAgentCodeVM2.wAgentCodeIn);
                }
        }

        private void UcCompanyVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wLocation" || e.PropertyName == "wCompNo") {
                LoadMCurrency();
                VisSpPlayType = SysInfo.IsAllSelectRollModeComp(_UcCompanyVM.wCompNo) ? Visibility.Visible : Visibility.Collapsed;
                PageActionType = ActionType.INSERT;
                IsRefSettingEnable = true;
                ResetSettleCommSet();
            }
        }

        private void UcAgentCodeVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wAgentCodeIn") {
                LoadData(_UcAgentCodeVM.wAgentCodeIn);
            }
        }

        private void OnSettingChange() {
            LoadData(_UcAgentCodeVM.wAgentCodeIn);
        }

        public override bool Before_SaveCommand() {
            if (SettleInstantCommSet == null) {
                return false;
            }
            if ((SettleInstantCommSet.wType == "D1" || SettleInstantCommSet.wType == "I") && string.IsNullOrEmpty(SettleInstantCommSet.wAgentCodeIn) && string.IsNullOrEmpty(UcAgentCodeVM.wAgentCodeIn)) {
                ShowMessage(DialogType.Warning, Lang.msgInfoPlsInput + Lang.wAgentCode);
                return false;
            }
            if (string.IsNullOrEmpty(SettleInstantCommSet.wChipCode)) {
                ShowMessage(DialogType.Warning, Lang.msgInfoPlsInput + Lang.wChipCode);
                return false;
            }

            if (string.IsNullOrEmpty(SettleInstantCommSet.wCurrCode)) {
                ShowMessage(DialogType.Warning, Lang.msgInfoPlsInput + Lang.wCurrCode);
                return false;
            }
            return base.Before_SaveCommand();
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
                    _UcAgentCodeVM.IsShowAgentRemark = false;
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
                    _UcAgentCodeVM2.IsShowAgentRemark = false;
                }
                return _UcAgentCodeVM2;
            }
        }

        private UcCompanyViewModel _UcCompanyVM;
        public UcCompanyViewModel UcCompanyVM {
            get {
                //Load when using control
                if (_UcCompanyVM == null) {
                    _UcCompanyVM = new UcCompanyViewModel();
                    _UcCompanyVM.IsShowLocation = true;
                    _UcCompanyVM.IsShowComp = false;
                    _UcCompanyVM.IsShowCurrCode = false;
                    _UcCompanyVM.IsShowDropDownComp = true;
                    _UcCompanyVM.IsShowAllCompany = false;
                    _UcCompanyVM.IsShowAllLocation = false;
                    _UcCompanyVM.IsCompanyAll = false;
                    _UcCompanyVM.IsShowChipCode = false;
                    _UcCompanyVM.IsShowChipType = false;
                    _UcCompanyVM.IsShowPlayType = false;
                    _UcCompanyVM.IsShowDoubleIdentity = false;
                }
                return _UcCompanyVM;
            }
        }

        private GetSettleInstantCommSetLstResult __SettleInstantCommSet;
        public GetSettleInstantCommSetLstResult SettleInstantCommSet {
            get {
                if (__SettleInstantCommSet == null) {
                    __SettleInstantCommSet = new GetSettleInstantCommSetLstResult();
                    SettleInstantCommSet.PropertyChanged += SettleInstantCommSet_PropertyChanged;
                }
                return __SettleInstantCommSet;
            }
            set {
                Set(() => SettleInstantCommSet, ref __SettleInstantCommSet, value);
                SettleInstantCommSet.PropertyChanged -= SettleInstantCommSet_PropertyChanged;
                SettleInstantCommSet.PropertyChanged += SettleInstantCommSet_PropertyChanged;
            }
        }

        private UcListViewModel _UcSettleTypeListVM;
        public UcListViewModel UcSettleTypeListVM {
            get {
                if (_UcSettleTypeListVM == null) {
                    _UcSettleTypeListVM = new UcListViewModel();
                    _UcSettleTypeListVM.ItemList = new List<Share.Models.Option>();
                    _UcSettleTypeListVM.ItemList.AddRange(InstantSettleTypeOptLst.Options);
                    _UcSettleTypeListVM.ItemListName = Lang.global_txtValue;
                }
                return _UcSettleTypeListVM;
            }
            set {
                Set(() => UcSettleTypeListVM, ref _UcSettleTypeListVM, value);
            }
        }

        //ChipCodeLst
        private ObservableCollection<GetChip_ByCompNoResult> _ChipCodeLst;
        public ObservableCollection<GetChip_ByCompNoResult> ChipCodeLst { get { return _ChipCodeLst; } set { Set(() => ChipCodeLst, ref _ChipCodeLst, value); } }

        //CurrCodeLst
        private ObservableCollection<CurrencyModel> _CurrCodeLst;
        public ObservableCollection<CurrencyModel> CurrCodeLst { get { return _CurrCodeLst; } set { Set(() => CurrCodeLst, ref _CurrCodeLst, value); } }

        private List<Option> _PlayTypeLst;
        public List<Option> PlayTypeLst { get { return _PlayTypeLst; } set { Set(() => PlayTypeLst, ref _PlayTypeLst, value); } }

        private Visibility _VisSpPlayType = Visibility.Collapsed;
        public Visibility VisSpPlayType { get { return _VisSpPlayType; } set { Set(() => VisSpPlayType, ref _VisSpPlayType, value); } }

        private Visibility _VisLineGrp = Visibility.Collapsed;
        public Visibility VisLineGrp { get { return _VisLineGrp; } set { Set(() => VisLineGrp, ref _VisLineGrp, value); } }

        private bool _IsMI;
        public bool IsMI { get { return _IsMI; } set { Set(() => IsMI, ref _IsMI, value); } }

        private bool _IsShowAgentUc;
        public bool IsShowAgentUc { get { return _IsShowAgentUc; } set { Set(() => IsShowAgentUc, ref _IsShowAgentUc, value); } }

        private bool _IsShowHavePoint;
        public bool IsShowHavePoint { get { return _IsShowHavePoint; } set { Set(() => IsShowHavePoint, ref _IsShowHavePoint, value); } }

        private bool _IsRefSettingEnable = true;
        public bool IsRefSettingEnable { get { return _IsRefSettingEnable && IsShowAgentUc && (SettleInstantCommSet != null && SettleInstantCommSet.wType == "I"); } set { Set(() => IsRefSettingEnable, ref _IsRefSettingEnable, value); } }

        #endregion

        #region Private Function
        private async void SaveData() {
            try {
                IsBusy = true;

                OnlyMsgRp _u = new OnlyMsgRp();

                if (SettleInstantCommSet.wType == "D") {
                    SettleInstantCommSet.wHaveMthInstant = SettleInstantCommSet.wHavePoint = "Y";
                    SettleInstantCommSet.wAgentCodeIn = "";
                }

                SettleInstantCommSet.wLineGrp = SettleInstantCommSet.wType == "D" ? (SettleInstantCommSet.wLineGrp ?? "") : "";
                SettleInstantCommSet.wUpdBy = LoginInfo.wUserRid;
                SettleInstantCommSet.wUpdDt = DateTime.UtcNow.AddHours(8);

                GetSettleInstantCommSetLstResult _SaveData = (GetSettleInstantCommSetLstResult)SettleInstantCommSet.Clone();

                if (_SaveData.wType == "D1") {
                    _SaveData.wType = "D";
                }

                if (PageActionType == ActionType.INSERT) {
                    _SaveData.RecordState = "I";
                    List<GetSettleInstantCommSetLstResult> _Lst = new List<GetSettleInstantCommSetLstResult>();
                    _Lst.Add(_SaveData);
                    _u = await __repository.SetSettleInstantCommSetProcess(new SetSettleInstantCommSetProcessRt() {
                        pData = _Lst.ToArray(),
                        bMainCompNo = LoginInfo.wCompMainNo
                    });
                } else if (PageActionType == ActionType.UPDATE) {
                    List<GetSettleInstantCommSetLstResult> _Lst = new List<GetSettleInstantCommSetLstResult>();
                    _SaveData.RecordState = "U";
                    _Lst.Add(_SaveData);
                    _u = await __repository.SetSettleInstantCommSetProcess(new SetSettleInstantCommSetProcessRt() {
                        pData = _Lst.ToArray(),
                        bMainCompNo = LoginInfo.wCompMainNo
                    });
                }

                if (_u.ErrCode == 0) {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    Run_CloseCommand(PopupResultType.Success);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + _u.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadMCurrency() {
            GetChip_ByCompNoRp _u = __repository.GetChip_ByCompNo(new GetChip_ByCompNoRt() {
                pCompNo = UcCompanyVM.wCompNo
            });
            if (_u.wRecordCount > 0 && _u.msg == "OK") {
                ChipCodeLst = new ObservableCollection<GetChip_ByCompNoResult>(_u.wLst);
            } else {
                if (ChipCodeLst != null) {
                    ChipCodeLst.Clear();
                }
            }

            LoadMCurrLst(null);
            InputSetting();
        }

        private void InputSetting() {
            __SettleInstantCommSet.wChipCode = "";
            __SettleInstantCommSet.wCurrCode = "";
            __SettleInstantCommSet.wPlayType = "";
        }

        private void LoadMCurrLst(object chipCode) {
            if (chipCode != null) {
                GetChip_ByCompNoResult _selectItem = chipCode as GetChip_ByCompNoResult;
                List<CurrencyModel> _currList = new List<CurrencyModel>();
                if (_selectItem != null) {
                    // Set CurrCode
                    string _chipCodeAvailable = _selectItem.wCurrCodeRelate;
                    if (_chipCodeAvailable != "") {
                        string[] _includeCurrCode = _chipCodeAvailable.Split(",".ToCharArray(), StringSplitOptions.RemoveEmptyEntries);
                        foreach (string i in _includeCurrCode) {
                            _currList.Add(new CurrencyModel { wCurrCode = i, wCName = i });
                        }
                    }
                    CurrCodeLst = new ObservableCollection<CurrencyModel>(_currList);
                    SettleInstantCommSet.wCurrCode = "";

                    // PlayType
                    string _playTypeAvailable = _selectItem.wPlayTypeRelate;
                    if (_playTypeAvailable != "") {
                        string[] _includePlayType = _playTypeAvailable.Split(",".ToCharArray(), StringSplitOptions.RemoveEmptyEntries);
                        PlayTypeLst = new List<Option>(PlayTypeCodeLst.Options.Where(s => _includePlayType.Contains(s.Key)));
                    }
                } else if (_UcCompanyVM.SelectedLocation.wLocation == "macau") {
                    foreach (var c in ChipCodeLst) {
                        string[] _includeCurrCode = c.wCurrCodeRelate.Split(",".ToCharArray(), StringSplitOptions.RemoveEmptyEntries);
                        foreach (string i in _includeCurrCode) {
                            if (!_currList.Any(curr => curr.wCurrCode == i)) {
                                _currList.Add(new CurrencyModel { wCurrCode = i, wCName = i });
                            }
                        }
                    }

                    CurrCodeLst = new ObservableCollection<CurrencyModel>(_currList);
                    SettleInstantCommSet.wCurrCode = "";
                } else {
                    if (CurrCodeLst != null) {
                        CurrCodeLst.Clear();
                    }
                }
            } else {
                if (CurrCodeLst != null) {
                    CurrCodeLst.Clear();
                }

                if (PlayTypeLst != null) {
                    PlayTypeLst.Clear();
                }
            }
            
        }

        private void ResetSettleCommSet() {
            SettleInstantCommSet.RowID = 0;
            this.ResetSettleComm();
            UcSettleTypeListVM.wIsEnabled = false;
            UcSettleTypeListVM.SelectedValue = "I";

            SettleInstantCommSet.wSettleType = "I";

            SettleInstantCommSet.wHaveMthInstant = "N";
            SettleInstantCommSet.wHavePoint = "N";

            __SettleInstantCommSet.wCompNo = _UcCompanyVM.wCompNo;
            __SettleInstantCommSet.wCageCodeIn = _UcCompanyVM.wCageCodeIn;

            if ((__SettleInstantCommSet.wType == "I" || __SettleInstantCommSet.wType == "D1") && UcAgentCodeVM.AgentData != null) {
                SettleInstantCommSet.wAgentCodeIn = UcAgentCodeVM.wAgentCodeIn;
                SettleInstantCommSet.wAgentCName = UcAgentCodeVM.wAgentCName;
                SettleInstantCommSet.wLineGrp = UcAgentCodeVM.AgentData.wLineGrp;
            }
        }

        private void ResetSettleComm() {

            SettleInstantCommSet.wCommRate_C = 0;
            SettleInstantCommSet.wCommRate_S = 0;
            SettleInstantCommSet.wCommRate_I = 0;
            SettleInstantCommSet.wCommRate_CI = 0;
            SettleInstantCommSet.wCommRate_MI = 0;

            SettleInstantCommSet.wDrinkRate_C = 0;
            SettleInstantCommSet.wDrinkRate_S = 0;
            SettleInstantCommSet.wDrinkRate_I = 0;
            SettleInstantCommSet.wDrinkRate_CI = 0;
            SettleInstantCommSet.wDrinkRate_MI = 0;
        }

        private async void LoadData(string pAgentCodeIn) {
            if (string.IsNullOrEmpty(UcAgentCodeVM.wAgentCodeIn) && string.IsNullOrEmpty(UcAgentCodeVM2.wAgentCodeIn) && SettleInstantCommSet.wType != "D")
                return;
            if (!string.IsNullOrEmpty(_UcCompanyVM.wLocation) &&
                !string.IsNullOrEmpty(_UcCompanyVM.wCageCodeIn) &&
                !string.IsNullOrEmpty(__SettleInstantCommSet.wType) &&
                !string.IsNullOrEmpty(__SettleInstantCommSet.wCurrCode) &&
                !string.IsNullOrEmpty(__SettleInstantCommSet.wChipCode) &&
                ((VisSpPlayType == Visibility.Visible && __SettleInstantCommSet.wPlayType != null) || VisSpPlayType == Visibility.Collapsed)) {
                string _type = __SettleInstantCommSet.wType == "D1" ? "D" : __SettleInstantCommSet.wType;

                try {
                    IsBusy = true;
                    GetSettleInstantCommSetLstRp _rp = await __repository.GetSettleInstantCommSetLst(new GetSettleInstantCommSetLstRt() {
                        pLocation = _UcCompanyVM.wLocation,
                        pCompNo = _UcCompanyVM.wCompNo,
                        pCageCodeIn = _UcCompanyVM.wCageCodeIn,
                        pAgentCodeIn = pAgentCodeIn,
                        pIncludeDownLine = "N",
                        pChipCode = __SettleInstantCommSet.wChipCode,
                        pCurrCode = __SettleInstantCommSet.wCurrCode,
                        pPlayType = __SettleInstantCommSet.wPlayType ?? "",
                        pSettleType = _UcSettleTypeListVM.SelectedValue,
                        pType = _type// __SettleInstantCommSet.wType
                    });
                    if (_rp.wLst == null || _rp.wLst.Count() == 0) {
                        PageActionType = ActionType.INSERT;
                        IsRefSettingEnable = true;
                        ResetSettleCommSet();
                        ShowMessage(DialogType.Caution, Lang.global_msgErrRecordNotFound);
                    } else {
                        _rp.wLst.Where(r => r.wType == "D" && !string.IsNullOrEmpty(r.wAgentCodeIn)).ToList().ForEach(r => r.wType = "D1");

                        if (string.IsNullOrEmpty(UcAgentCodeVM2.wAgentCodeIn)) {//Load Agent Setting
                            PageActionType = ActionType.UPDATE;
                            IsRefSettingEnable = false;
                            var _Lst = new DataList<GetSettleInstantCommSetLstResult>(_rp.wLst);
                            SettleInstantCommSet = _Lst.Where(x => x.wChipCode == __SettleInstantCommSet.wChipCode &&
                                    x.wCurrCode == __SettleInstantCommSet.wCurrCode && x.wPlayType == (__SettleInstantCommSet.wPlayType ?? "") &&
                                    x.wCageCodeIn == _UcCompanyVM.wCageCodeIn && x.wCompNo == _UcCompanyVM.wCompNo).FirstOrDefault();
                            UcSettleTypeListVM.wIsEnabled = SettleInstantCommSet.wHaveMthInstant == "Y";
                            UcSettleTypeListVM.SelectedValue = SettleInstantCommSet.wSettleType;
                        } else {//Load Reference Agent Setting
                            var obj = _rp.wLst.FirstOrDefault();
                            SettleInstantCommSet = (GetSettleInstantCommSetLstResult)obj.Clone();
                            SettleInstantCommSet.wAgentCodeIn = UcAgentCodeVM.wAgentCodeIn;
                            SettleInstantCommSet.wAgentCName = UcAgentCodeVM.wAgentCName;
                            SettleInstantCommSet.wLineGrp = UcAgentCodeVM.AgentData.wLineGrp;

                            SettleInstantCommSet.wSettleType = "I";//New Setting Record Should Not Have Month Instant Option
                            SettleInstantCommSet.RowID = 0;//
                            PageActionType = ActionType.INSERT;

                            UcAgentCodeVM2.Reset();
                        }

                        IsMI = __SettleInstantCommSet.wSettleType == "MI";
                        IsShowHavePoint = __SettleInstantCommSet.wSettleType == "MI" && __SettleInstantCommSet.wType == "I";
                    }
                    if (string.IsNullOrEmpty(_UcAgentCodeVM2.wAgentCodeIn))
                        SettleInstantCommSet.wAgentCodeIn = _UcAgentCodeVM.wAgentCodeIn;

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
