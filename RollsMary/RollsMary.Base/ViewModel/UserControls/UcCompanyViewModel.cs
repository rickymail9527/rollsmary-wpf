using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Base.ViewModel.UserControls {

    public class UcCompanyViewModel : ViewModelBase, IShortItemList {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcCompanyViewModel>(TypeKey);
        }

        private bool __UpdateCageLock = false;
        private IBaseRepository __repository;

        //Constructor
        public UcCompanyViewModel() {
            wCageCodeIn = Share.Global.LoginInfo.wCageCodeIn;
            wLocation = Share.Global.LoginInfo.wLocation;
            __repository = new BaseRepository();
        }


        #region Setting 

        private bool __isShowLocation = true;

        public bool IsShowLocation {
            get { return __isShowLocation; }
            set {
                Set(() => IsShowLocation, ref __isShowLocation, value);
                if (!value) {
                    __wLocation = "";
                    SelectedLocation = null;
                }
                RaisePropertyChanged("VisLocation");
            }
        }

        public bool __isShowAllCurrency = false;

        public bool IsShowAllCurrency {
            get { return __isShowAllCurrency; }
            set {
                Set(() => IsShowAllCurrency, ref __isShowAllCurrency, value);
            }
        }

        private bool __isShowLocationCurrCodeOnly = false;

        public bool IsShowLocationCurrCodeOnly {
            get { return __isShowLocationCurrCodeOnly; }
            set {
                Set(() => IsShowLocationCurrCodeOnly, ref __isShowLocationCurrCodeOnly, value);
            }
        }

        private bool __isShowComp = false;

        public bool IsShowComp {
            get { return __isShowComp; }
            set {
                Set(() => IsShowComp, ref __isShowComp, value);

                VisComp = value ? Visibility.Visible : Visibility.Collapsed;

                IsShowCage = !value;

                RaisePropertyChanged("CompanyResult");
                RaisePropertyChanged("VisComp");

            }
        }

        private bool __isShowCurrCode = false;

        public bool IsShowCurrCode {
            get { return __isShowCurrCode; }
            set {
                Set(() => IsShowCurrCode, ref __isShowCurrCode, value);
                RaisePropertyChanged("VisCurrCode");
            }
        }

        private bool __isShowChipCode = false;

        public bool IsShowChipCode {
            get { return __isShowChipCode; }
            set {
                Set(() => IsShowChipCode, ref __isShowChipCode, value);
                RaisePropertyChanged("VisChipCode");
            }
        }

        private bool __isShowChipType = false;

        public bool IsShowChipType {
            get { return __isShowChipType; }
            set {
                Set(() => IsShowChipType, ref __isShowChipType, value);
                RaisePropertyChanged("VisChipType");
            }
        }

        private bool __isShowPlayType = false;

        public bool IsShowPlayType {
            get { return __isShowPlayType; }
            set {
                Set(() => IsShowPlayType, ref __isShowPlayType, value);
                RaisePropertyChanged("VisPlayType");
            }
        }

        private bool _IsShowDoubleIdentity = false;

        public bool IsShowDoubleIdentity {
            get { return _IsShowDoubleIdentity; }
            set {
                Set(() => IsShowDoubleIdentity, ref _IsShowDoubleIdentity, value);
                RaisePropertyChanged("VisDoubleIdentity");
            }
        }

        private bool __isShowDropDownComp = true;

        public bool IsShowDropDownComp {
            get { return __isShowDropDownComp; }
            set {
                Set(() => IsShowDropDownComp, ref __isShowDropDownComp, value);
                if (IsShowCage)
                    VisCage = value ? Visibility.Visible : Visibility.Collapsed;
                else {
                    VisCage = Visibility.Collapsed;
                    VisComp = Visibility.Collapsed;
                }
                this.RaisePropertyChanged("VisCompListBox");
            }
        }

        private bool __isShowCage = true;

        public bool IsShowCage {
            get { return __isShowCage; }
            set {
                Set(() => IsShowCage, ref __isShowCage, value);

                VisCage = value ? Visibility.Visible : Visibility.Collapsed;

                this.RaisePropertyChanged("VisCompListBox");
                RaisePropertyChanged("VisCage");
            }
        }


        private bool __isShowAllCompany = true;
        public bool IsShowAllCompany {
            get { return __isShowAllCompany; }
            set {
                Set(() => IsShowAllCompany, ref __isShowAllCompany, value);
                RaisePropertyChanged("CompanyResult");
            }
        }


        private bool __isCompanyAll = false;
        public bool IsCompanyAll {
            get { return __isCompanyAll; }
            set {
                Set(() => IsCompanyAll, ref __isCompanyAll, value);
                RaisePropertyChanged("CompanyResult");
            }
        }

        private bool __isCompanyAllGrp = false;
        public bool IsCompanyAllGrp {
            get { return __isCompanyAllGrp; }
            set {
                Set(() => IsCompanyAllGrp, ref __isCompanyAllGrp, value);
                RaisePropertyChanged("CompanyResult");
            }
        }

        private bool __isShowAllLocation = true;
        public bool IsShowAllLocation {
            get { return __isShowAllLocation; }
            set {
                Set(() => IsShowAllLocation, ref __isShowAllLocation, value);
                RaisePropertyChanged("LocationResult");
            }
        }

        private bool __isShowBPlayCompany = false;
        public bool IsShowBPlayCompany { get { return __isShowBPlayCompany; } set { Set(() => IsShowBPlayCompany, ref __isShowBPlayCompany, value); } }

        private bool __IsShowHideCurrCode = false;
        public bool IsShowHideCurrCode { get { return __IsShowHideCurrCode; } set { Set(() => IsShowHideCurrCode, ref __IsShowHideCurrCode, value); } }

        private bool __isEnabled = true;
        public bool wIsEnabled {
            get { return __isEnabled; }
            set { Set(() => wIsEnabled, ref __isEnabled, value); IsCurrCodeEnabled = value; }
        }

        private bool __isShowHKDCurrCode = false;
        public bool IsShowHKDCurrCode {
            get { return __isShowHKDCurrCode; }
            set {
                Set(() => IsShowHKDCurrCode, ref __isShowHKDCurrCode, value);
            }
        }

        private bool __isBPlayCompany = false;
        public bool IsBPlayCompany {
            get { return __isBPlayCompany; }
            set {
                Set(() => IsBPlayCompany, ref __isBPlayCompany, value);
                RaisePropertyChanged("CompanyResult");
            }
        }

        private bool __IsHideCurrCode = false;
        public bool IsHideCurrCode {
            get { return __IsHideCurrCode; }
            set {
                Set(() => IsHideCurrCode, ref __IsHideCurrCode, value);
                RaisePropertyChanged("CurrCodeResult");
            }
        }

        private bool __isCurrCodeEnabled = true;
        public bool IsCurrCodeEnabled {
            get { return __isCurrCodeEnabled; }
            set { Set(() => IsCurrCodeEnabled, ref __isCurrCodeEnabled, value); }
        }

        private bool __canSetCurrCodeResult = false;
        public bool CanSetCurrCodeResult {
            get { return __canSetCurrCodeResult; }
            set { Set(() => CanSetCurrCodeResult, ref __canSetCurrCodeResult, value); }
        }

        #endregion

        #region Visibility
        public Visibility VisLocation {
            get {
                return IsShowLocation ? Visibility.Visible : Visibility.Collapsed;
            }
        }

        public Visibility VisBComp {
            get { return IsShowBPlayCompany ? Visibility.Visible : Visibility.Collapsed; }
        }
        public Visibility VisHideCurrCode {
            get { return IsShowHideCurrCode ? Visibility.Visible : Visibility.Collapsed; }
        }

        private Visibility __visComp = Visibility.Collapsed;
        public Visibility VisComp {
            get { return __visComp; }
            set { Set(() => VisComp, ref __visComp, value); }
        }

        private Visibility __visCage = Visibility.Visible;
        public Visibility VisCage {
            get { return __visCage; }
            set { Set(() => VisCage, ref __visCage, value); }
        }

        private Visibility __visCompText = Visibility.Visible;
        public Visibility VisCompText {
            get { return __visCompText; }
            set { Set(() => VisCompText, ref __visCompText, value); }
        }

        private Visibility __visCurrCode = Visibility.Visible;
        public Visibility VisCurrCode {
            get { return __visCurrCode; }
            set { Set(() => VisCurrCode, ref __visCurrCode, IsShowCurrCode ? value : Visibility.Collapsed); }
        }

        private Visibility _VisChipCode = Visibility.Collapsed;

        public Visibility VisChipCode {
            //get { return _VisChipCode; }
            //fix the bug of set IsShowChipCode will not influence the value of VisChipCode
            get { return _VisChipCode == Visibility.Visible || IsShowChipCode ? Visibility.Visible : Visibility.Collapsed; }
            set { Set(() => VisChipCode, ref _VisChipCode, IsShowChipCode ? value : Visibility.Collapsed); }
        }

        public Visibility VisCompListBox {
            get {
                if (IsShowCage)
                    return IsShowDropDownComp ? Visibility.Collapsed : Visibility.Visible;
                else
                    return Visibility.Collapsed;
            }
        }

        private Visibility _VisChipType = Visibility.Collapsed;

        public Visibility VisChipType {
            //get { return _VisChipType; }
            //fix the bug of set IsShowChipType will ont influence the value of VisChipType
            get { return _VisChipType == Visibility.Visible || IsShowChipType ? Visibility.Visible : Visibility.Collapsed; }
            set { Set(() => VisChipType, ref _VisChipType, IsShowChipType ? value : Visibility.Collapsed); }
        }

        private Visibility _VisDoubleIdentity = Visibility.Collapsed;

        public Visibility VisDoubleIdentity {
            //get { return _VisDoubleIdentity; }
            //fix the bug of set IsShowChipType will ont influence the value of VisChipType
            get { return _VisDoubleIdentity == Visibility.Visible || IsShowDoubleIdentity ? Visibility.Visible : Visibility.Collapsed; }
            set { Set(() => VisDoubleIdentity, ref _VisDoubleIdentity, IsShowDoubleIdentity ? value : Visibility.Collapsed); }
        }


        private Visibility _VisPlayType = Visibility.Collapsed;

        public Visibility VisPlayType {
            //get { return _VisPlayType; }
            //fix set IsShowPlayType will ont influence the value of VisChipType
            get { return _VisPlayType == Visibility.Visible || IsShowPlayType ? Visibility.Visible : Visibility.Collapsed; }
            set { Set(() => VisPlayType, ref _VisPlayType, IsShowPlayType ? value : Visibility.Collapsed); }
        }

        #endregion

        #region Command

        private ICommand _selectAllCommand;
        public ICommand SelectAllCommand {
            get {
                if (_selectAllCommand == null) {
                    _selectAllCommand = new RelayCommand(() => MutilComp.SelectAll());
                }
                return _selectAllCommand;
            }
        }

        private ICommand _unselectAllCommand;
        public ICommand UnselectAllCommand {
            get {
                if (_unselectAllCommand == null) {
                    _unselectAllCommand = new RelayCommand(() => MutilComp.UnselectAll());
                }
                return _unselectAllCommand;
            }
        }

        #endregion

        #region Get / Set


        private List<UcCompanyModel> UcCompanyLst {
            get {
                if (IsShowAllCompany) {
                    if (IsCompanyAll) {//全部
                        return RollsMary.Share.Global.OptionLst.UcCompanyLst.OptionsAll;
                    }
                    else if (IsCompanyAllGrp) {//全部和集團
                        return RollsMary.Share.Global.OptionLst.UcCompanyLst.OptionsAllGrp;
                    }
                    else {//集團
                        return RollsMary.Share.Global.OptionLst.UcCompanyLst.OptionsGrp;
                    }
                }
                else {
                    return Share.Global.SysInfo.UcCompany;
                }
            }
        }

        public List<vwCountryModel> LocationResult {
            get {
                if (IsShowAllLocation) {
                    return Share.Global.OptionLst.CountryLst.CountriesAll;
                }
                else {
                    return Share.Global.OptionLst.CountryLst.Countries;
                }
            }
        }

        private string __wLocation = Share.Global.LoginInfo.wLocation;
        public string wLocation {
            get { return __wLocation ?? string.Empty; }
            set {
                Set(() => wLocation, ref __wLocation, value);
                RaisePropertyChanged("CompanyResult");
                RaisePropertyChanged("wCompNo");

                //20150803： change location， set default company（罰息調整），以前在CompanyResult裏面會導致 設不到星際以外的初始公司（出糧管理）
                //-------------------------------------------
                if ((SelectedCompany == null && CompanyResult.Where(x => x.wLocation != "ALL").Any()) ||
                   (SelectedCompany != null && !CompanyResult.Where(x => x.wCompNo == wCompNo).Any())) {
                    wCompNo = CompanyResult.Where(x => x.wLocation != "ALL").FirstOrDefault().wCompNo;
                }

                if (IsShowCurrCode) {
                    RaisePropertyChanged("CurrCodeResult");
                }
                if (IsShowChipCode)
                    RaisePropertyChanged("ChipCodeResult");
                //-------------------------------------------

                if (IsShowLocationCurrCodeOnly) {
                    RaisePropertyChanged("CurrCodeResult");
                    wCurrCode = SelectedLocation.wCurrCode;
                }
            }
        }

        private vwCountryModel __selectedLocation = new vwCountryModel();
        public vwCountryModel SelectedLocation {
            get { return __selectedLocation; }
            set {
                Set(() => SelectedLocation, ref __selectedLocation, value);
            }
        }

        private string __wLocationText = Lang.wLocation;
        public string wLocationText { get { return __wLocationText; } set { Set(() => wLocationText, ref __wLocationText, value); } }

        private UcCompanyModel __selectedCompany;
        public UcCompanyModel SelectedCompany {
            get { return __selectedCompany; }
            set {
                Set(() => SelectedCompany, ref __selectedCompany, value);
                if (value != null) {
                    if (__wCompNo != 0) {
                        if (!CurrCodeResult.Where(q => q.Key == wCurrCode).Any()) {
                            wCurrCode = value.wCurrCode;
                        }
                    }
                }
            }
        }


        private int __wCompNo;
        public int wCompNo {
            get { return __wCompNo; }
            set {
                Set(() => wCompNo, ref __wCompNo, value);

                if (UcCompanyLst.Where(q => q.wCompNo == wCompNo).Any()) {

                    if (UcCompanyLst.Where(q => q.wCageCodeIn == wCageCodeIn).Select(s => s.wCompNo).FirstOrDefault() == value) {

                        if (IsShowComp) {
                            SelectedCompany = UcCompanyLst.Where(q => q.wCompNo == wCompNo).FirstOrDefault();
                            if (!__UpdateCageLock) {
                                __UpdateCageLock = true;
                                wCageCodeIn = SelectedCompany.wCageCodeIn;
                                __UpdateCageLock = false;
                            }
                        }
                        else {
                            SelectedCompany = UcCompanyLst.Where(q => q.wCageCodeIn == wCageCodeIn).FirstOrDefault();
                        }


                        if (IsShowAllCompany == false && value == 0) {
                            SelectedCompany = UcCompanyLst.Where(q => q.wLocation == wLocation).FirstOrDefault();
                        }
                    }
                    else {
                        SelectedCompany = UcCompanyLst.Where(q => q.wCompNo == wCompNo).FirstOrDefault();

                        if (!__UpdateCageLock) {
                            __UpdateCageLock = true;
                            wCageCodeIn = SelectedCompany.wCageCodeIn;
                            __UpdateCageLock = false;
                        }
                    }


                }
                //CurrCodeResult = null;
                RaisePropertyChanged("CurrCodeResult");
                RaisePropertyChanged("wCurrCode");
                RaisePropertyChanged("ChipTypeResult");
                RaisePropertyChanged("PlayTypeResult");
                RaisePropertyChanged("DoubleIdentityResult");
                RaisePropertyChanged("wCompCName");
                RaisePropertyChanged("wCompEName");
            }
        }

        private string __wCompCName;
        public string wCompCName {
            get { return SelectedCompany.wCName; }
            set {
                Set(() => wCompCName, ref __wCompCName, value);
            }
        }

        private string __wCompEName;
        public string wCompEName {
            get { return SelectedCompany.wEName; }
            set {
                Set(() => wCompEName, ref __wCompEName, value);
            }
        }

        private string __wCompanyText = Lang.global_txtComp;
        public string wCompanyText { get { return __wCompanyText; } set { Set(() => wCompanyText, ref __wCompanyText, value); } }

        private string __wCageCodeIn = "";
        public string wCageCodeIn {
            get { return __wCageCodeIn; }
            set {
                Set(() => wCageCodeIn, ref __wCageCodeIn, value);

                if (!__UpdateCageLock) {
                    __UpdateCageLock = true;
                    wCompNo = CompanyResult.Where(q => q.wCageCodeIn == wCageCodeIn).Select(s => s.wCompNo).FirstOrDefault();
                    __UpdateCageLock = false;
                }
            }
        }

        private List<Option> __currCodeResult;
        public List<Option> CurrCodeResult {
            get {
                VisCurrCode = Visibility.Visible;
                if (CanSetCurrCodeResult == false) {//借貸批額 公司貨幣選擇
                    if (UcCompanyLst.Where(c => c.wCompNo == wCompNo && wCompNo != 0 && wCompNo != -1).Any()) {
                        if (Share.Global.SysInfo.IsAllSelectRollModeComp(wCompNo)) {
                            //IsShowCurrCode = true;
                        }
                        //VisCurrCode = Visibility.Visible;
                        if (IsShowDropDownComp) {
                            if (!IsHideCurrCode) {
                                if (!IsShowAllCurrency) {
                                    __currCodeResult = Share.Global.OptionLst.CurrCodeLst.Options.Where(q => UcCompanyLst.Where(c => c.wCompNo == wCompNo).FirstOrDefault().wCurrCodeAvailable.Contains(q.Key)).ToList();
                                }
                                else {
                                    __currCodeResult = Share.Global.OptionLst.CurrCodeLst.OptionsAll.Where(q => UcCompanyLst.Where(c => c.wCompNo == wCompNo).FirstOrDefault().wCurrCodeAvailable.Contains(q.Key)).ToList();
                                }
                            }
                            else { __currCodeResult = Share.Global.OptionLst.CurrCodeLst.Options.ToList(); }
                            //wCurrCode = UcCompanyLst.Where(c => c.wCompNo == wCompNo).FirstOrDefault().wCurrCode;
                        }
                        else {
                            __currCodeResult = new List<Option>();
                            foreach (UcCompanyModel _comp in CompanyResult) {
                                if (_comp.wCurrCodeAvailable != null) {
                                    foreach (Option opt in Share.Global.OptionLst.CurrCodeLst.OptionsAll.Where(q => _comp.wCurrCodeAvailable.Contains(q.Key))) {
                                        if (!__currCodeResult.Contains(opt))
                                            __currCodeResult.Add(opt);
                                    }
                                    //_CurrCodeResult.AddRange(Share.Global.OptionLst.CurrCodeLst.OptionsAll.Where(q => _comp.wCurrCodeAvailable.Contains(q.Key)));
                                }
                            }
                        }
                    }
                    else {
                        //VisCurrCode = Visibility.Collapsed;
                        if (wCompNo == 0) {
                            //Show ALL curr code for CompNo = 
                            if (string.IsNullOrEmpty(wLocation)) {
                                if (!IsShowAllCurrency) {
                                    __currCodeResult = Share.Global.OptionLst.CurrCodeLst.Options;
                                }
                                else {
                                    __currCodeResult = Share.Global.OptionLst.CurrCodeLst.OptionsAll;
                                }
                            }
                            else {
                                var _q = UcCompanyLst.Where(c => c.wLocation == wLocation);
                                if (_q.Any()) {
                                    if (!IsShowAllCurrency) {
                                        __currCodeResult = Share.Global.OptionLst.CurrCodeLst.Options.Where(q => _q.FirstOrDefault().wCurrCodeAvailable.Contains(q.Key)).ToList();
                                    }
                                    else {
                                        //2024-10-11 Osborn modify, OP#1333
                                        //__currCodeResult = Share.Global.OptionLst.CurrCodeLst.OptionsAll.Where(q => _q.FirstOrDefault().wCurrCodeAvailable.Contains(q.Key)).ToList();
                                        __currCodeResult = Share.Global.OptionLst.CurrCodeLst.OptionsAll.Where(q => _q.Select(s => s.wCurrCodeAvailable).Aggregate((i, j) => i + "," + j).Contains(q.Key)).ToList();
                                    }
                                }
                                else {
                                    if (!IsShowAllCurrency) {
                                        __currCodeResult = Share.Global.OptionLst.CurrCodeLst.Options;
                                    }
                                    else {
                                        __currCodeResult = Share.Global.OptionLst.CurrCodeLst.OptionsAll;
                                    }
                                }
                            }
                        }
                    }
                    if (IsShowLocationCurrCodeOnly == true) {
                        __currCodeResult = Share.Global.OptionLst.CurrCodeLst.Options.Where(q => q.Key == SelectedLocation.wCurrCode).ToList();
                    }
                }
                if (IsShowHKDCurrCode) {
                    if (!__currCodeResult.Where(q => q.Key == "HKD").Any()) {
                        __currCodeResult.Add(
                             Share.Global.OptionLst.CurrCodeLst.Options.Where(q => q.Key == "HKD").FirstOrDefault());
                    }
                }

                if (LoginInfo.wIsDICJ) {
                    __currCodeResult = new List<Option>() { Share.Global.OptionLst.CurrCodeLst.Options.Where(q => q.Key == "HKD").FirstOrDefault() };
                }


                return __currCodeResult;
            }
            set {
                Set(() => CurrCodeResult, ref __currCodeResult, value);
            }
        }

        private string __wCurrCode;
        public string wCurrCode {
            get { return __wCurrCode; }
            set {
                Set(() => wCurrCode, ref __wCurrCode, value);
                if (IsShowDropDownComp)
                    RaisePropertyChanged("ChipCodeResult");
            }
        }

        public List<RollComboModel> CompRollComboResult {
            get {
                return Share.Global.OptionLst.CompRollComboLst.CompRollCombos;
            }
        }

        private RollComboModel __selectedCompRollCombo;
        public RollComboModel SelectedCompRollCombo {
            get { return __selectedCompRollCombo; }
            set {
                Set(() => SelectedCompRollCombo, ref __selectedCompRollCombo, value);
            }
        }

        private List<Option> __chipCodeResult;
        public List<Option> ChipCodeResult {
            get {
                List<ChipModel> _chipModelLst = new List<ChipModel>();
                List<RollComboModel> _tmpLst = new List<RollComboModel>();
                __chipCodeResult = new List<Option>();

                if (IsShowDropDownComp) {
                    if (Share.Global.SysInfo.IsAllSelectRollModeComp(wCompNo)) {
                        //IsShowChipCode = true;
                        //VisChipCode = Visibility.Visible;
                        _tmpLst = CompRollComboResult.Where(c => c.wCompNo == wCompNo && c.wCurrCode == wCurrCode).ToList();
                        //_ChipCodeResult = Share.Global.OptionLst.CurrCodeLst.Options.Where(q => _tmpLst.Contains(q.Key)).ToList();
                        foreach (Option opt in Share.Global.OptionLst.ChipCodeOptLst.OptionsAll.Join(_tmpLst, b => b.Key, a => a.wChipCode, (a, b) => a).ToList()) {
                            if (!__chipCodeResult.Contains(opt)) {
                                __chipCodeResult.Add(opt);
                            }
                        }
                    }
                    else {
                        //IsShowChipCode = false;
                        //VisChipCode = Visibility.Collapsed;
                        _chipModelLst.AddRange(SysInfo.ChipListAll.Where(q => q.wCageCodeIn == wCageCodeIn));
                        __chipCodeResult.Add(Share.Global.OptionLst.ChipCodeOptLst.OptionsAll.Where(q => q.Key == "").FirstOrDefault());
                        foreach (Option opt in Share.Global.OptionLst.ChipCodeOptLst.OptionsAll.Join(_chipModelLst, b => b.Key, a => a.wChipCode, (a, b) => a).ToList()) {
                            if (!__chipCodeResult.Contains(opt)) {
                                __chipCodeResult.Add(opt);
                            }
                        }
                    }
                }
                else {
                    __chipCodeResult.Add(Share.Global.OptionLst.ChipCodeOptLst.OptionsAll.Where(q => q.Key == "").FirstOrDefault());
                    foreach (UcCompanyModel _comp in CompanyResult) {
                        _chipModelLst.AddRange(SysInfo.ChipListAll.Where(q => q.wCageCodeIn == _comp.wCageCodeIn));
                        _tmpLst.AddRange(CompRollComboResult.Where(c => c.wCompNo == wCompNo));
                    }
                    foreach (Option opt in Share.Global.OptionLst.ChipCodeOptLst.OptionsAll.Join(_chipModelLst, b => b.Key, a => a.wChipCode, (a, b) => a).ToList()) {
                        if (!__chipCodeResult.Contains(opt)) {
                            __chipCodeResult.Add(opt);
                        }
                    }
                }

                return __chipCodeResult;
            }
            set {
                Set(() => ChipCodeResult, ref __chipCodeResult, value);
            }
        }

        private string _wChipCode;
        public string wChipCode {
            get { return _wChipCode; }
            set {
                Set(() => wChipCode, ref _wChipCode, value);
            }
        }

        private List<Option> _ChipTypeResult;
        public List<Option> ChipTypeResult {
            get {
                // DailyScrum@2015-11-17, agreed to show all options
                //if (Share.Global.SysInfo.IsManilaComp(wCompNo)) {
                //IsShowChipType = true;
                VisChipType = Visibility.Visible;
                _ChipTypeResult = Share.Global.OptionLst.RollChipTypeLst.OptionsAll.ToList();
                //wCurrCode = UcCompanyLst.Where(c => c.wCompNo == wCompNo).FirstOrDefault().wCurrCode;
                //} else {
                //    //IsShowChipType = false;
                //    VisChipType = Visibility.Collapsed;
                //    _ChipTypeResult = null;
                //}
                return _ChipTypeResult;
            }
            set {
                Set(() => ChipTypeResult, ref _ChipTypeResult, value);
            }
        }

        private string _wChipType;
        public string wChipType {
            get { return _wChipType; }
            set {
                Set(() => wChipType, ref _wChipType, value);
            }
        }

        private List<Option> _PlayTypeResult;
        public List<Option> PlayTypeResult {
            get {
                // DailyScrum@2015-11-17, agreed to show all options
                //if (Share.Global.SysInfo.IsManilaComp(wCompNo)) {
                //IsShowPlayType = true;
                VisPlayType = Visibility.Visible;
                _PlayTypeResult = Share.Global.OptionLst.RollPlayTypeLst.OptionsAll.ToList();
                //wCurrCode = UcCompanyLst.Where(c => c.wCompNo == wCompNo).FirstOrDefault().wCurrCode;
                //} else {
                //    //IsShowPlayType = false;
                //    VisPlayType = Visibility.Collapsed;
                //    _PlayTypeResult = null;
                //}
                return _PlayTypeResult;
            }
            set {
                Set(() => PlayTypeResult, ref _PlayTypeResult, value);
            }
        }

        private string _wPlayType;
        public string wPlayType {
            get { return _wPlayType; }
            set {
                Set(() => wPlayType, ref _wPlayType, value);
            }
        }

        private List<Option> _DoubleIdentityResult;
        public List<Option> DoubleIdentityResult {
            get {
                // DailyScrum@2015-11-17, agreed to show all options
                //if (wLocation == "korea") {
                VisDoubleIdentity = Visibility.Visible;
                _DoubleIdentityResult = Share.Global.OptionLst.DoubleIdentityOptLst.OptionsAll.ToList();
                //} else {
                //    VisDoubleIdentity = Visibility.Collapsed;
                //    _DoubleIdentityResult = null;
                //}
                return _DoubleIdentityResult;
            }
            set {
                Set(() => DoubleIdentityResult, ref _DoubleIdentityResult, value);
            }
        }

        private string _wDoubleIdentity;
        public string wDoubleIdentity {
            get { return _wDoubleIdentity; }
            set {
                Set(() => wDoubleIdentity, ref _wDoubleIdentity, value);
            }
        }

        private SelectionList<UcCompanyModel> _companys;

        public SelectionList<UcCompanyModel> MutilComp {
            get { return _companys; }
            set {
                Set(() => MutilComp, ref _companys, value);
            }
        }


        public List<ShortSearchPanelItemModel> ToShortItem() {
            List<ShortSearchPanelItemModel> _lst = new List<ShortSearchPanelItemModel>();
            if (VisLocation == Visibility.Visible) {
                if (SelectedLocation != null) {
                    _lst.Add(new ShortSearchPanelItemModel() { ItemTitle = wLocationText, ItemValue = SelectedLocation.wTitle });
                }
            }
            if (VisCage == Visibility.Visible) {
                if (SelectedCompany != null) {
                    _lst.Add(new ShortSearchPanelItemModel() { ItemTitle = wCompanyText, ItemValue = SelectedCompany.wCageCName });
                }
            }
            if (VisComp == Visibility.Visible) {
                if (SelectedCompany != null) {
                    _lst.Add(new ShortSearchPanelItemModel() { ItemTitle = wCompanyText, ItemValue = SelectedCompany.wCName });
                }
            }
            if (VisBComp == Visibility.Visible) {
                if (IsBPlayCompany) {
                    _lst.Add(new ShortSearchPanelItemModel() { ItemTitle = "", ItemValue = Lang.txtBComp });
                }
            }
            if (VisHideCurrCode == Visibility.Visible) {
                if (IsHideCurrCode) {
                    _lst.Add(new ShortSearchPanelItemModel() { ItemTitle = "", ItemValue = Lang.txtBComp });
                }
            }
            if (VisCurrCode == Visibility.Visible) {
                string _desc = CurrCodeResult == null ? null : CurrCodeResult.Where(s => s.Key == wCurrCode).Select(s => s.Title).FirstOrDefault();
                _lst.Add(new ShortSearchPanelItemModel() { ItemTitle = Lang.global_txtCurrency, ItemValue = _desc });
            }

            if (VisCompListBox == Visibility.Visible) {
                string _desc = string.Empty; // MutilComp.SelectedItems.Select(q => q.wCName).ToString();
                foreach (var item in MutilComp.SelectedItems) {
                    if (!string.IsNullOrEmpty(_desc)) {
                        _desc += ",";
                    }
                    _desc += item.wCName;
                }
                _lst.Add(new ShortSearchPanelItemModel() { ItemTitle = Lang.global_txtSelectAll, ItemValue = _desc });
            }
            if (VisChipCode == Visibility.Visible) {
                string _desc = ChipCodeResult == null ? null : ChipCodeResult.Where(s => s.Key == wChipCode).Select(s => s.Title).FirstOrDefault();
                _lst.Add(new ShortSearchPanelItemModel() { ItemTitle = Lang.global_txtChip, ItemValue = _desc });
            }
            if (VisChipType == Visibility.Visible) {
                string _desc = ChipTypeResult == null ? null : ChipTypeResult.Where(s => s.Key == wChipType).Select(s => s.Title).FirstOrDefault();
                _lst.Add(new ShortSearchPanelItemModel() { ItemTitle = Lang.txtChipType, ItemValue = _desc });
            }
            if (VisPlayType == Visibility.Visible) {
                string _desc = PlayTypeResult == null ? null : PlayTypeResult.Where(s => s.Key == wPlayType).Select(s => s.Title).FirstOrDefault();
                _lst.Add(new ShortSearchPanelItemModel() { ItemTitle = Lang.global_txtBettingMethod, ItemValue = _desc });
            }

            if (VisDoubleIdentity == Visibility.Visible) {
                string _desc = DoubleIdentityResult == null ? null : DoubleIdentityResult.Where(s => s.Key == wDoubleIdentity).Select(s => s.Title).FirstOrDefault();
                _lst.Add(new ShortSearchPanelItemModel() { ItemTitle = Lang.txtNonDoubleIdentity, ItemValue = _desc });
            }
            return _lst;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.UCCOMPANY;
            ModuleTitle = "Uc Company";
            SelectedLocation = LocationResult.Where(x => x.wLocation == Share.Global.LoginInfo.wLocation).FirstOrDefault();

            base.Set_ViewModel();
        }

        private List<UcCompanyModel> __CompanyResult;
        public List<UcCompanyModel> CompanyResult {
            get {

                var _return = UcCompanyLst.Where(q =>
                    (q.wLocation == __wLocation || q.wLocation == (IsShowAllCompany ? "ALL" : "")) ||
                    (__wLocation == "" && q.wLocation != (IsShowAllCompany ? "" : "ALL"))).ToList();

                if (IsBPlayCompany) {
                    List<int> _BCompLst = new List<int>(Share.Global.Func.Get_ValueSource("BPLAYCOMPANY", false).Select(s => int.Parse(s.Key)));
                    _return = _return.Where(q => _BCompLst.Contains(q.wCompNo) || q.wLocation == "ALL").ToList();
                    if (_return.Count > 0 && !_return.Where(q => q.wCompNo == wCompNo).Any()) {
                        wCompNo = _return.FirstOrDefault().wCompNo;
                    }
                }

                if (__CompanyResult != null) {
                    if (__CompanyResult.Where(q => q.wLocation != "ALL" && q.wLocation != __wLocation).Any() || __CompanyResult.Count == 0) {
                        MutilComp = new SelectionList<UcCompanyModel>(_return.Where(q => q.wLocation != "ALL"));
                        MutilComp.SelectAll();
                        RaisePropertyChanged("MutilComp");

                        //__CompanyResult = _return;
                    }
                }
                else {
                    MutilComp = new SelectionList<UcCompanyModel>(_return.Where(q => q.wLocation != "ALL"));
                    MutilComp.SelectAll();
                    RaisePropertyChanged("MutilComp");

                    //__CompanyResult = _return;
                }

                __CompanyResult = _return;


                //如果Show Comp 要GROUP 埋COMP黎SHOW
                if (IsShowComp) {
                    var groupComp = from e in __CompanyResult
                                    group e by e.wCompNo into r
                                    select new { wCompNo = r.Key, wCageCodeIn = r.Min(d => d.wCageCodeIn) };

                    __CompanyResult = __CompanyResult.Where(q => groupComp.Select(s => s.wCageCodeIn).Contains(q.wCageCodeIn)).ToList();
                }



                return __CompanyResult;
            }
        }


        #endregion

        public void Reset() {
            wLocation = Share.Global.LoginInfo.wLocation;
            wCompNo = Share.Global.LoginInfo.wCompNo;
        }
    }
}
