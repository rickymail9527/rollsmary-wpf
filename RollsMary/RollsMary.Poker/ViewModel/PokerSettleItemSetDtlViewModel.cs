using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Poker.PokerService;
using RollsMary.Poker.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Poker.ViewModel {
    public class PokerSettleItemSetDtlViewModel : ViewModelBase {

        public override void Cleanup() {

            if (_UcCompanyVM != null) {
                _UcCompanyVM.PropertyChanged -= UcCompanyVM_PropertyChanged;
                _UcCompanyVM.Cleanup();
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PokerSettleItemSetDtlViewModel>(TypeKey);
        }

        #region properties

        private IPokerRepository __repository;
        #endregion

        public PokerSettleItemSetDtlViewModel(IPokerRepository repository) {
            ChipCodeChange = new RelayCommand<object>(LoadMCurrLst);
            __repository = repository;
        }

        #region getter and setter

        private UcCompanyViewModel _UcCompanyVM;
        public UcCompanyViewModel UcCompanyVM {
            get {
                if (_UcCompanyVM == null) {
                    _UcCompanyVM = new UcCompanyViewModel() {
                        IsShowAllCompany = false,
                        IsShowComp = false,
                        IsShowAllLocation = false,
                        IsShowLocation = true,
                        IsShowCage = false
                    };
                }
                _UcCompanyVM.PropertyChanged += UcCompanyVM_PropertyChanged;

                return _UcCompanyVM;
            }
        }

        private UcAgentViewModel _UcAgentVM;
        public UcAgentViewModel UcAgentVM {
            get {
                if (_UcAgentVM == null) {
                    _UcAgentVM = new UcAgentViewModel(this.FunctionCd);
                }
                return _UcAgentVM;
            }
        }

        //ChipCodeLst
        //private ObservableCollection<GetChip_ByLocationResult> _ChipCodeLst;
        //public ObservableCollection<GetChip_ByLocationResult> ChipCodeLst { get { return _ChipCodeLst; } set { Set(() => ChipCodeLst, ref _ChipCodeLst, value); } }
        //CurrCodeLst
        private ObservableCollection<CurrencyModel> _CurrCodeLst;
        public ObservableCollection<CurrencyModel> CurrCodeLst { get { return _CurrCodeLst; } set { Set(() => CurrCodeLst, ref _CurrCodeLst, value); } }


        //ListView上面幾個控件的可見性
        private Visibility _VisSpChip = Visibility.Collapsed;
        public Visibility VisSpChip { get { return _VisSpChip; } set { Set(() => VisSpChip, ref _VisSpChip, value); } }

        private Visibility _VisSpCurr = Visibility.Collapsed;
        public Visibility VisSpCurr { get { return _VisSpCurr; } set { Set(() => VisSpCurr, ref _VisSpCurr, value); } }

        private Visibility _VisSpPlayType = Visibility.Collapsed;
        public Visibility VisSpPlayType { get { return _VisSpPlayType; } set { Set(() => VisSpPlayType, ref _VisSpPlayType, value); } }

        private string _chipCode = "";
        public string chipCode { get { return _chipCode; } set { Set(() => chipCode, ref _chipCode, value); } }

        private string _currCode = "";
        public string currCode { get { return _currCode; } set { Set(() => currCode, ref _currCode, value); } }

        private string _playTypeCode = "";
        public string playTypeCode { get { return _playTypeCode; } set { Set(() => playTypeCode, ref _playTypeCode, value); } }

        private string _location = "";
        public string location { get { return _location; } set { Set(() => location, ref _location, value); } }

        #endregion

        #region ICommand
        public ICommand ChipCodeChange { get; set; }

        #endregion

        #region Public Function

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.POKERSETTLEITEMSETDTL;
            this.TitleName = Lang.typePOKERSETTLEITEMSETDTL_Core;
            base.Set_ViewModel();
        }


        public override void Preload() {
            LoadData();

            base.Preload();
        }

        public override bool Before_SaveCommand() {

            if (string.IsNullOrEmpty(_UcCompanyVM.wLocation)) {
                ShowMessage(DialogType.Information, Lang.txtMsgInfoInputMissing);
                return false;
            } else {
                bool _isAllRequireFieldHasValue = true;

                switch (_UcCompanyVM.SelectedLocation.wLocation) {
                    case "philippines":
                    case "manila":
                    case "vietnam":
                    case "cambodia":
                        if (_UcAgentVM.wAgentCodeIn == null || string.IsNullOrEmpty(chipCode) || string.IsNullOrEmpty(currCode) ||
                            string.IsNullOrEmpty(playTypeCode)) {
                            _isAllRequireFieldHasValue = false;
                        }
                        break;
                    case "macau":
                        if (_UcAgentVM.wAgentCodeIn == null || string.IsNullOrEmpty(currCode)) {
                            _isAllRequireFieldHasValue = false;
                        }
                        break;
                    default:
                        if (_UcAgentVM.wAgentCodeIn == null) {
                            _isAllRequireFieldHasValue = false;
                        }
                        break;
                }

                if (!_isAllRequireFieldHasValue) {
                    ShowMessage(DialogType.Information, Lang.txtMsgInfoInputMissing);
                    return false;
                }
            }

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();

            base.Run_SaveCommand();
        }

        #endregion

        #region Private Function
        void UcCompanyVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wLocation") {
                if (!string.IsNullOrEmpty(_UcCompanyVM.SelectedLocation.wLocation) && location != _UcCompanyVM.SelectedLocation.wLocation) {

                    LoadData();
                }
            }
        }

        private async void LoadMCurrency() {

            //GetChip_ByLocationRp _u = await __repository.GetChip_ByLocation(new GetChip_ByLocationRt() {
            //    pLocation = UcCompanyVM.wLocation
            //});
            //if (_u.wRecordCount > 0 && _u.msg == "OK") {
            //    ChipCodeLst = new ObservableCollection<GetChip_ByLocationResult>(_u.wLst.OrderBy(e => e.wChipCode));
            //} else {
            //    if (ChipCodeLst != null) {
            //        ChipCodeLst.Clear();
            //    }
            //}

            LoadMCurrLst(null);
            InputSetting();
        }

        private void LoadMCurrLst(object chipCode) {
            //GetChip_ByLocationResult _selectItem = chipCode as GetChip_ByLocationResult;
            List<CurrencyModel> _currList = new List<CurrencyModel>();
            //if (_selectItem != null) {
            //    string _chipCodeAvailable = "HKD,CNY";
            //    if (_chipCodeAvailable != "") {
            //        string[] _includeCurrCode = _chipCodeAvailable.Split(",".ToCharArray(), StringSplitOptions.RemoveEmptyEntries);
            //        foreach (string i in _includeCurrCode) {
            //            _currList.Add(new CurrencyModel { wCurrCode = i, wCName = i });
            //        }
            //    }
            //    CurrCodeLst = new ObservableCollection<CurrencyModel>(_currList);
            //    currCode = "";
            //} else if (_UcCompanyVM.SelectedLocation.wLocation == "macau") {
            //    UcCompanyModel _Company = SysInfo.UcCompany.Where(e => e.wCompNo == _UcCompanyVM.wCompNo).FirstOrDefault();

            //    string[] _includeCurrCode = _Company.wCurrCodeAvailable.Split(",".ToCharArray(), StringSplitOptions.RemoveEmptyEntries);
            //    foreach (string i in _includeCurrCode) {
            //        if (!_currList.Any(curr => curr.wCurrCode == i)) {
            //            _currList.Add(new CurrencyModel { wCurrCode = i, wCName = i });
            //        }
            //    }
            //    CurrCodeLst = new ObservableCollection<CurrencyModel>(_currList);
            //    currCode = "";
            //} else {
            //    if (CurrCodeLst != null) {
            //        CurrCodeLst.Clear();
            //    }
            //}
            string _chipCodeAvailable = "HKD,CNY";
            if (_chipCodeAvailable != "") {
                string[] _includeCurrCode = _chipCodeAvailable.Split(",".ToCharArray(), StringSplitOptions.RemoveEmptyEntries);
                foreach (string i in _includeCurrCode) {
                    _currList.Add(new CurrencyModel { wCurrCode = i, wCName = i });
                }
            }
            CurrCodeLst = new ObservableCollection<CurrencyModel>(_currList);
            currCode = "";
        }

        private void InputSetting() {
            chipCode = "";
            currCode = "HKD";
            playTypeCode = "";
        }

        private async void SaveData() {
            IsBusy = true;

            try {
                SetPokerSettleItemSet_SpecialRt _rt = new SetPokerSettleItemSet_SpecialRt() {
                    pLocationGrp = _UcCompanyVM.SelectedLocation.wLocationGrp,
                    pAgentCodeIn = _UcAgentVM.wAgentCodeIn,
                    pCurrCode = currCode,
                    pUpdBy = base.UpdateUserRid ?? 0,
                    pUpdDt = DateTime.UtcNow.AddHours(8)
                };

                OnlyMsgRp _u = await __repository.SetPokerSettleItemSet_Special(_rt);
                if (_u.msg == "OK") {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    base.Run_CloseCommand();
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _u);
                }
            } catch (Exception ex) {
                throw ex;
            } finally {
                IsBusy = false;
            }

        }

        private void LoadData() {
            location = _UcCompanyVM.SelectedLocation.wLocation;
            switch (_UcCompanyVM.SelectedLocation.wLocation) {
                case "philippines":
                case "manila":
                case "vietnam":
                case "cambodia":
                    VisSpPlayType = Visibility.Visible;
                    VisSpChip = Visibility.Visible;
                    VisSpCurr = Visibility.Visible;
                    break;
                case "macau":
                    VisSpPlayType = Visibility.Collapsed;
                    VisSpChip = Visibility.Collapsed;
                    VisSpCurr = Visibility.Visible;
                    break;
                default:
                    VisSpPlayType = Visibility.Collapsed;
                    VisSpChip = Visibility.Collapsed;
                    VisSpCurr = Visibility.Collapsed;
                    break;

            }

            LoadMCurrency();
        }

        #endregion
    }
}
