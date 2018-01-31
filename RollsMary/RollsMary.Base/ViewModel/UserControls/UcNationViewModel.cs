using GalaSoft.MvvmLight.Command;
using RollsMary.Base.BaseService;
using RollsMary.Base.Model;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Windows;

namespace RollsMary.Base.ViewModel.UserControls {
    /*Address Level
        0 = Country
        1 = Province 省
        2 = City
        3 = County 縣
     */

    public class UcNationViewModel : ViewModelBase, IShortItem {

        public override void Cleanup() {

            StartAddressList = new AddressList();
            VisDetail = Visibility.Collapsed;
            ClearValue(0);
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcNationViewModel>(TypeKey);
        }

        #region private properties

        private Service.BaseRepository __repository = new Service.BaseRepository();

        #endregion private properties

        #region commands

        private RelayCommand __selectionChangedCommand;
        public RelayCommand SelectionChangedCommand {
            get {
                if (__selectionChangedCommand == null) {
                    __selectionChangedCommand = new RelayCommand(SelectionChanged);
                }
                return __selectionChangedCommand;
            }
        }

        private RelayCommand<object> __keyCommand;
        public RelayCommand<object> KeyCommand {
            get {
                if (__keyCommand == null) { __keyCommand = new RelayCommand<object>((prarm) => KeyPress(prarm as string)); }
                return __keyCommand;
            }
        }

        private RelayCommand<object> __textLostfocusCommand;
        public RelayCommand<object> TextLostFocusCommand {
            get {
                if (__textLostfocusCommand == null) {
                    //__textLostfocusCommand = new RelayCommand(OnTextLostFocusCommand);
                    __textLostfocusCommand = new RelayCommand<object>((prarm) => OnTextLostFocusCommand(prarm as string));
                }
                return __textLostfocusCommand;
            }
        }

        private RelayCommand<object> __textFocusCommand;
        public RelayCommand<object> TextFocusCommand {
            get {
                if (__textFocusCommand == null) {
                    __textFocusCommand = new RelayCommand<object>((prarm) => OnTextFocusCommand(prarm as string));
                }
                return __textFocusCommand;
            }
        }

        #endregion commands

        #region getters and setters
        private Visibility __VisDetail = Visibility.Visible;
        public Visibility VisDetail {
            get { return __VisDetail; }
            set { Set(() => VisDetail, ref __VisDetail, value); }
        }

        private bool __IsEnableNation = true;
        public bool IsEnableNation {
            get { return __IsEnableNation; }
            set { Set(() => IsEnableNation, ref __IsEnableNation, value); }
        }

        private string _wArrowLabel = ">";
        public string wArrowLabel {
            get { return _wArrowLabel; }
            set { Set(() => wArrowLabel, ref _wArrowLabel, value); }
        }

        #region Country
        private List<GetAddressListResult> __countryLst;
        public List<GetAddressListResult> CountryLst { get { return __countryLst; } set { Set(() => CountryLst, ref __countryLst, value); } }

        private List<GetAddressListResult> __countryDataLst;
        public List<GetAddressListResult> CountryDataLst { get { return __countryDataLst; } set { Set(() => CountryDataLst, ref __countryDataLst, value); } }

        private GetAddressListResult __SelectedCountry;
        public GetAddressListResult SelectedCountry { get { if (__SelectedCountry == null) __SelectedCountry = new GetAddressListResult(); return __SelectedCountry; } set { Set(() => SelectedCountry, ref __SelectedCountry, value); } }

        private int __countryDataIndex = 0;
        public int CountryDataIndex { get { return __countryDataIndex; } set { Set(() => CountryDataIndex, ref __countryDataIndex, value); } }

        private string __wCountryName = "";
        public string wCountryName {
            get { return __wCountryName; }
            set {
                Set(() => wCountryName, ref __wCountryName, value);

                if (EnteredCountry.wCName != value)
                    TextChanged(value, 0);
            }
        }
        public bool IsPopupList { get { return (IsFocusText || IsFocusBtn || IsFocusLst) && !__isLockPopup; } }

        private bool __isFocusText = false;
        public bool IsFocusText {
            get { return __isFocusText; }
            set {
                Set(() => IsFocusText, ref __isFocusText, value);

                if (EnteredCountry.wCName != wCountryName)
                    TextChanged(wCountryName, 0);
                RaisePropertyChanged("IsPopupList");
            }
        }

        private bool __isFocusBtn = false;
        public bool IsFocusBtn {
            get { return __isFocusBtn; }
            set {
                Set(() => IsFocusBtn, ref __isFocusBtn, value);
                RaisePropertyChanged("IsPopupList");
            }
        }

        private bool __isFocusLst = false;
        public bool IsFocusLst {
            get { return __isFocusLst; }
            set {
                Set(() => IsFocusLst, ref __isFocusLst, value);
                RaisePropertyChanged("IsPopupList");
            }
        }

        private bool __isLockPopup = false;
        public bool IsLockPopup {
            get { return __isLockPopup; }
            set { Set(() => IsLockPopup, ref __isLockPopup, value); }
        }
        #endregion

        #region Province
        private List<GetAddressListResult> __ProvinceLst;
        public List<GetAddressListResult> ProvinceLst { get { return __ProvinceLst; } set { Set(() => ProvinceLst, ref __ProvinceLst, value); } }

        private List<GetAddressListResult> __ProvinceDataLst;
        public List<GetAddressListResult> ProvinceDataLst { get { return __ProvinceDataLst; } set { Set(() => ProvinceDataLst, ref __ProvinceDataLst, value); } }

        private GetAddressListResult __SelectedProvince;
        public GetAddressListResult SelectedProvince { get { return __SelectedProvince; } set { Set(() => SelectedProvince, ref __SelectedProvince, value); } }

        private int __ProvinceDataIndex = 0;
        public int ProvinceDataIndex { get { return __ProvinceDataIndex; } set { Set(() => ProvinceDataIndex, ref __ProvinceDataIndex, value); } }

        private string __wProvinceName = "";
        public string wProvinceName {
            get { return __wProvinceName; }
            set {
                Set(() => wProvinceName, ref __wProvinceName, value);

                if (EnteredProvince.wCName != value)
                    TextChanged(value, 1);
            }
        }
        public bool IsPopupProvinceList { get { return (IsFocusProvinceText || IsFocusProvinceBtn || IsFocusProvinceLst) && !__isLockProvincePopup; } }

        private bool __isFocusProvinceText = false;
        public bool IsFocusProvinceText {
            get { return __isFocusProvinceText; }
            set {
                Set(() => IsFocusProvinceText, ref __isFocusProvinceText, value);

                if (EnteredProvince.wCName != wProvinceName)
                    TextChanged(wProvinceName, 1);
                RaisePropertyChanged("IsPopupProvinceList");
            }
        }

        private bool __isFocusProvinceBtn = false;
        public bool IsFocusProvinceBtn {
            get { return __isFocusProvinceBtn; }
            set {
                Set(() => IsFocusProvinceBtn, ref __isFocusProvinceBtn, value);
                RaisePropertyChanged("IsPopupProvinceList");
            }
        }

        private bool __isFocusProvinceLst = false;
        public bool IsFocusProvinceLst {
            get { return __isFocusProvinceLst; }
            set {
                Set(() => IsFocusProvinceLst, ref __isFocusProvinceLst, value);
                RaisePropertyChanged("IsPopupProvinceList");
            }
        }

        private bool __isLockProvincePopup = false;
        public bool IsLockProvincePopup {
            get { return __isLockProvincePopup; }
            set { Set(() => IsLockProvincePopup, ref __isLockProvincePopup, value); }
        }
        #endregion

        #region County
        private List<GetAddressListResult> __countyLst;
        public List<GetAddressListResult> CountyLst { get { return __countyLst; } set { Set(() => CountyLst, ref __countyLst, value); } }

        private List<GetAddressListResult> __countyDataLst;
        public List<GetAddressListResult> CountyDataLst { get { return __countyDataLst; } set { Set(() => CountyDataLst, ref __countyDataLst, value); } }

        private GetAddressListResult __SelectedCounty;
        public GetAddressListResult SelectedCounty { get { return __SelectedCounty; } set { Set(() => SelectedCounty, ref __SelectedCounty, value); } }

        private int __countyDataIndex = 0;
        public int CountyDataIndex { get { return __countyDataIndex; } set { Set(() => CountyDataIndex, ref __countyDataIndex, value); } }

        private string __wCountyName = "";
        public string wCountyName {
            get { return __wCountyName; }
            set {
                Set(() => wCountyName, ref __wCountyName, value);

                if (EnteredCounty.wCName != value)
                    TextChanged(value, 3);
            }
        }
        public bool IsPopupCountyList { get { return (IsFocusCountyText || IsFocusCountyBtn || IsFocusCountyLst) && !__isLockCountyPopup; } }

        private bool __isFocusCountyText = false;
        public bool IsFocusCountyText {
            get { return __isFocusCountyText; }
            set {
                Set(() => IsFocusCountyText, ref __isFocusCountyText, value);

                if (EnteredCounty.wCName != wCountyName)
                    TextChanged(wCountyName, 3);
                RaisePropertyChanged("IsPopupCountyList");
            }
        }

        private bool __isFocusCountyBtn = false;
        public bool IsFocusCountyBtn {
            get { return __isFocusCountyBtn; }
            set {
                Set(() => IsFocusCountyBtn, ref __isFocusCountyBtn, value);
                RaisePropertyChanged("IsPopupCountyList");
            }
        }

        private bool __isFocusCountyLst = false;
        public bool IsFocusCountyLst {
            get { return __isFocusCountyLst; }
            set {
                Set(() => IsFocusCountyLst, ref __isFocusCountyLst, value);
                RaisePropertyChanged("IsPopupCountyList");
            }
        }

        private bool __isLockCountyPopup = false;
        public bool IsLockCountyPopup {
            get { return __isLockCountyPopup; }
            set { Set(() => IsLockCountyPopup, ref __isLockCountyPopup, value); }
        }
        #endregion

        #region City
        private List<GetAddressListResult> __CityLst;
        public List<GetAddressListResult> CityLst { get { return __CityLst; } set { Set(() => CityLst, ref __CityLst, value); } }

        private List<GetAddressListResult> __CityDataLst;
        public List<GetAddressListResult> CityDataLst { get { return __CityDataLst; } set { Set(() => CityDataLst, ref __CityDataLst, value); } }

        private GetAddressListResult __SelectedCity;
        public GetAddressListResult SelectedCity { get { return __SelectedCity; } set { Set(() => SelectedCity, ref __SelectedCity, value); } }

        private int __CityDataIndex = 0;
        public int CityDataIndex { get { return __CityDataIndex; } set { Set(() => CityDataIndex, ref __CityDataIndex, value); } }

        private string __wCityName = "";
        public string wCityName {
            get { return __wCityName; }
            set {
                Set(() => wCityName, ref __wCityName, value);

                if (EnteredCity.wCName != value)
                    TextChanged(value, 2);
            }
        }
        public bool IsPopupCityList { get { return (IsFocusCityText || IsFocusCityBtn || IsFocusCityLst) && !__isLockCityPopup; } }

        private bool __isFocusCityText = false;
        public bool IsFocusCityText {
            get { return __isFocusCityText; }
            set {
                Set(() => IsFocusCityText, ref __isFocusCityText, value);

                if (EnteredCity.wCName != wCityName)
                    TextChanged(wCityName, 2);
                RaisePropertyChanged("IsPopupCityList");
            }
        }

        private bool __isFocusCityBtn = false;
        public bool IsFocusCityBtn {
            get { return __isFocusCityBtn; }
            set {
                Set(() => IsFocusCityBtn, ref __isFocusCityBtn, value);
                RaisePropertyChanged("IsPopupCityList");
            }
        }

        private bool __isFocusCityLst = false;
        public bool IsFocusCityLst {
            get { return __isFocusCityLst; }
            set {
                Set(() => IsFocusCityLst, ref __isFocusCityLst, value);
                RaisePropertyChanged("IsPopupCityList");
            }
        }

        private bool __isLockCityPopup = false;
        public bool IsLockCityPopup {
            get { return __isLockCityPopup; }
            set { Set(() => IsLockCityPopup, ref __isLockCityPopup, value); }
        }
        #endregion

        private AddressList _StartAddressList;
        public AddressList StartAddressList {
            get { return _StartAddressList; }
            set {
                Set(() => StartAddressList, ref _StartAddressList, value);
                GetAddressLst(0, StartAddressList.CountryCode, string.Empty, true);
                if (StartAddressList.CountryCode == "CHN") {
                    GetAddressLst(1, StartAddressList.CountryCode, string.Empty, true);
                    if (StartAddressList.ProvinceCode != string.Empty)
                        GetAddressLst(2, StartAddressList.CountryCode, StartAddressList.ProvinceCode, true);
                    if (StartAddressList.CityCode != string.Empty)
                        GetAddressLst(3, StartAddressList.CountryCode, StartAddressList.CityCode, true);
                }
            }
        }

        /// <summary>
        /// Please get below Enter result for saving data
        /// </summary>
        private GetAddressListResult __Enteredcountry;
        public GetAddressListResult EnteredCountry { get { if (__Enteredcountry == null) __Enteredcountry = new GetAddressListResult(); return __Enteredcountry; } set { Set(() => EnteredCountry, ref __Enteredcountry, value); } }

        private GetAddressListResult __EnteredProvince;
        public GetAddressListResult EnteredProvince { get { if (__EnteredProvince == null) __EnteredProvince = new GetAddressListResult(); return __EnteredProvince; } set { Set(() => EnteredProvince, ref __EnteredProvince, value); } }

        private GetAddressListResult __Enteredcounty;
        public GetAddressListResult EnteredCounty { get { if (__Enteredcounty == null) __Enteredcounty = new GetAddressListResult(); return __Enteredcounty; } set { Set(() => EnteredCounty, ref __Enteredcounty, value); } }

        private GetAddressListResult __Enteredcity;
        public GetAddressListResult EnteredCity { get { if (__Enteredcity == null) __Enteredcity = new GetAddressListResult(); return __Enteredcity; } set { Set(() => EnteredCity, ref __Enteredcity, value); } }

        private string _wcurCity = "";
        public string wcurCity {
            get { return _wcurCity; }
            set { Set(() => wcurCity, ref _wcurCity, value); }
        }

        private string _wcurCountry = "";
        public string wcurCountry {
            get { return _wcurCountry; }
            set { Set(() => wcurCountry, ref _wcurCountry, value); }
        }

        private string _wcurProvince = "";
        public string wcurProvince {
            get { return _wcurProvince; }
            set { Set(() => wcurProvince, ref _wcurProvince, value); }
        }

        private string _wcurCounty = "";
        public string wcurCounty {
            get { return _wcurCounty; }
            set { Set(() => wcurCounty, ref _wcurCounty, value); }
        }
        #endregion

        #region private functions


        private async void GetAddressLst(int pLevel, string pCountryCode, string pRefCode, bool pIsPreload) {
            GetAddressListRp _rp = new GetAddressListRp();
            _rp = await __repository.GetAddressListAsync(new GetAddressListRt() {
                pLevel = pLevel,
                pCountryCode = pLevel > 1 ? pCountryCode : string.Empty,
                pRefCode = pRefCode
            });

            if (_rp.wLst != null) {
                switch (pLevel) {
                    case 0:
                        CountryLst = _rp.wLst.ToList();

                        if (!string.IsNullOrEmpty(StartAddressList.CountryCode) && pIsPreload) {
                            SelectedCountry = CountryLst.Where(x => x.wCountryCode.Equals(StartAddressList.CountryCode)).FirstOrDefault();
                            EnteredCountry = SelectedCountry;
                            wCountryName = SelectedCountry.wCName;
                            if (pCountryCode == "CHN") { VisDetail = Visibility.Visible; } else { VisDetail = Visibility.Collapsed; }
                        } else {
                            SelectedCountry = new GetAddressListResult();
                            EnteredCountry = new GetAddressListResult();
                            wCountryName = string.Empty;
                        }
                        break;
                    case 1:
                        ProvinceLst = _rp.wLst.Where(x => x.wRefID != 0).ToList();

                        if (!string.IsNullOrEmpty(StartAddressList.ProvinceCode) && pIsPreload) {
                            SelectedProvince = ProvinceLst.Where(x => x.wCountryCode.Equals(StartAddressList.ProvinceCode)).FirstOrDefault();
                            EnteredProvince = SelectedProvince;
                            if (SelectedProvince != null)
                                wProvinceName = SelectedProvince.wCName;
                        } else {
                            wProvinceName = string.Empty;
                            SelectedProvince = new GetAddressListResult();
                            EnteredProvince = new GetAddressListResult();
                        }
                        break;
                    case 2:
                        CityLst = _rp.wLst.Where(x => x.wRefID != 0).ToList();

                        if (!string.IsNullOrEmpty(StartAddressList.CityCode) && pIsPreload) {
                            SelectedCity = CityLst.Where(x => x.wCountryCode.Equals(StartAddressList.CityCode)).FirstOrDefault();
                            EnteredCity = SelectedCity;
                            if (SelectedCity != null)
                                wCityName = SelectedCity.wCName;
                        } else {
                            wCityName = string.Empty;
                            SelectedCity = new GetAddressListResult();
                            EnteredCity = new GetAddressListResult();
                        }
                        break;
                    case 3:
                        //CountyLst
                        CountyLst = _rp.wLst.Where(x => x.wRefID != 0).ToList();

                        if (!string.IsNullOrEmpty(StartAddressList.CountyCode) && pIsPreload) {
                            SelectedCounty = CountyLst.Where(x => x.wCountryCode.Equals(StartAddressList.CountyCode)).FirstOrDefault();
                            EnteredCounty = SelectedCounty;
                            if (SelectedCounty != null) {
                                wCountyName = SelectedCounty.wCName;
                            }
                        } else {
                            wCountyName = string.Empty;
                            SelectedCounty = new GetAddressListResult();
                            EnteredCounty = new GetAddressListResult();
                        }
                        break;
                }
            } else {
                switch (pLevel) {
                    case 0:

                        wCountryName = string.Empty;
                        SelectedCountry = new GetAddressListResult();
                        EnteredCountry = new GetAddressListResult();

                        break;
                    case 1:

                        wProvinceName = string.Empty;
                        SelectedProvince = new GetAddressListResult();
                        EnteredProvince = new GetAddressListResult();

                        break;
                    case 2:

                        wCityName = string.Empty;
                        SelectedCity = new GetAddressListResult();
                        EnteredCity = new GetAddressListResult();

                        break;
                    case 3:
                        //CountyLst

                        wCountyName = string.Empty;
                        SelectedCounty = new GetAddressListResult();
                        EnteredCounty = new GetAddressListResult();

                        break;


                }

            }
        }
        private void TextChanged(string pText, int pLevel) {
            pText = pText ?? "";
            switch (pLevel) {
                case 0:
                    if (CountryLst != null) {
                        if (pText != "") {
                            if (pText == wcurCountry) break; else wcurCountry = pText;
                            CountryDataLst = new List<GetAddressListResult>(CountryLst.Where(q => q.wCName.ToLower().Contains(pText.ToLower())).ToList());
                        } else {
                            CountryDataLst = CountryLst;
                        }
                        if (CountryDataLst.Count > 0 && !__isLockPopup) {
                            RaisePropertyChanged("IsPopupList");
                        } else {
                            RaisePropertyChanged("IsPopupList");
                        }
                        if (EnteredCountry != null) {
                            if (pText != EnteredCountry.wCName) {
                                EnteredCountry = new GetAddressListResult();
                                ClearValue(0);
                            }
                        } else {
                            var country = CountryLst.Where(x => x.wCName.Equals(pText)).FirstOrDefault();
                            if (country != null) {
                                EnteredCountry = country;
                                if (EnteredCountry.wCountryCode == "CHN") VisDetail = Visibility.Visible; else VisDetail = Visibility.Collapsed;
                            } else {
                                SelectedCountry = new GetAddressListResult();
                                EnteredCountry = new GetAddressListResult();
                            }
                        }

                    }

                    break;
                case 1:
                    if (ProvinceLst != null) {
                        if (pText != "") {
                            if (pText == wcurProvince) break; else wcurProvince = pText;
                            ProvinceDataLst = new List<GetAddressListResult>(ProvinceLst.Where(q => q.wCName.ToLower().Contains(pText.ToLower())).ToList());
                        } else {
                            ProvinceDataLst = ProvinceLst;
                        }
                        if (ProvinceDataLst.Count > 0 && !__isLockProvincePopup) {
                            RaisePropertyChanged("IsPopupProvinceList");
                        } else {
                            RaisePropertyChanged("IsPopupProvinceList");
                        }

                        if (EnteredProvince != null) {
                            if (pText != EnteredProvince.wCName) {
                                EnteredProvince = new GetAddressListResult();
                                ClearValue(1);
                            }
                        } else {
                            var province = ProvinceLst.Where(x => x.wCName.Equals(pText)).FirstOrDefault();
                            if (province != null) { EnteredProvince = province; } else {
                                SelectedProvince = new GetAddressListResult();
                                EnteredProvince = new GetAddressListResult();
                            }
                        }


                    }


                    break;
                case 2:
                    if (CityLst != null) {
                        if (pText != "") {
                            if (pText == wcurCity) break; else wcurCity = pText;
                            CityDataLst = new List<GetAddressListResult>(CityLst.Where(q => q.wCName.ToLower().Contains(pText.ToLower())).ToList());
                        } else {
                            CityDataLst = CityLst;
                        }
                        if (CityDataLst.Count > 0 && !__isLockCityPopup) {
                            RaisePropertyChanged("IsPopupCityList");
                        } else {
                            RaisePropertyChanged("IsPopupCityList");
                        }
                        if (EnteredCity != null) {
                            if (pText != EnteredCity.wCName) {
                                EnteredCity = new GetAddressListResult();
                                ClearValue(2);
                            }
                        } else {
                            var City = CityLst.Where(x => x.wCName.Equals(pText)).FirstOrDefault();
                            if (City != null) { SelectedCity = City; } else {
                                SelectedCity = new GetAddressListResult();
                                EnteredCity = new GetAddressListResult();
                            }
                        }

                    }

                    break;
                case 3://County
                    if (CountyLst != null) {
                        if (pText != "") {
                            if (pText == wcurCounty) break; else wcurCounty = pText;
                            CountyDataLst = new List<GetAddressListResult>(CountyLst.Where(q => q.wCName.ToLower().Contains(pText.ToLower())).ToList());
                        } else {
                            CountyDataLst = CountyLst;
                        }

                        if (CountyDataLst.Count > 0 && !__isLockCountyPopup) {
                            RaisePropertyChanged("IsPopupCountyList");
                        } else {
                            RaisePropertyChanged("IsPopupCountyList");
                        }

                        var County = CountyLst.Where(x => x.wCName.Equals(pText)).FirstOrDefault();
                        if (County != null) { SelectedCounty = County; } else {
                            SelectedCounty = new GetAddressListResult();
                            EnteredCounty = new GetAddressListResult();
                        }
                    }
                    break;

            }
        }

        private void SelectionChanged() {
            //SearchImage();

        }
        private void OnTextFocusCommand(string pLevel) {

            if (pLevel == "0") IsFocusText = true;
            else if (pLevel == "1") IsFocusProvinceText = true;
            else if (pLevel == "2") IsFocusCityText = true;
            else if (pLevel == "3") IsFocusCountyText = true;

        }

        private void OnTextLostFocusCommand(string pLevel) {
            if (pLevel == "0") { IsFocusText = false; LostFocusAction(0); } else if (pLevel == "1") { IsFocusProvinceText = false; LostFocusAction(1); } else if (pLevel == "2") { IsFocusCityText = false; LostFocusAction(2); } else if (pLevel == "3") { IsFocusCountyText = false; LostFocusAction(3); }

        }

        private void LostFocusAction(int pLevel) {

            switch (pLevel) {
                case 0:
                    if (wCountryName == wcurCountry) break; else wcurCountry = wCountryName;
                    var _tempCountryLst = CountryLst.Where(q => q.wCName == wCountryName).ToList();
                    if (_tempCountryLst.Count > 0) {
                        SelectedCountry = _tempCountryLst.FirstOrDefault();
                        KeyPress("Enter,0");
                    } else {
                        //ClearValue(0);

                        if (!string.IsNullOrEmpty(wCountryName))
                            ShowMessage(DialogType.Warning, Lang.wCountry + Lang.global_msgInfoNotFound);

                        SelectedCountry = new GetAddressListResult();
                        EnteredCountry = new GetAddressListResult();
                        wCountryName = "";
                    }
                    break;

                case 1:
                    if (wProvinceName == wcurProvince) break; else wcurProvince = wProvinceName;
                    var _tempProvinceLst = ProvinceLst.Where(q => q.wCName == wProvinceName).ToList(); ;

                    if (SelectedCountry != null && SelectedCountry.wRefID != null) {

                        if (_tempProvinceLst.Count > 0) {
                            SelectedProvince = _tempProvinceLst.FirstOrDefault();
                            KeyPress("Enter,1");
                        } else {
                            ClearValue(1);
                            if (!string.IsNullOrEmpty(wProvinceName))
                                ShowMessage(DialogType.Warning, Lang.wProvince + Lang.global_msgInfoNotFound);
                        }
                    } else {
                        ClearValue(1);
                        ShowMessage(DialogType.Warning, Lang.global_msgInfoPlsChoose + Lang.wCountry);
                    }
                    break;

                case 2:
                    if (wCityName == wcurCity) break; else wcurCity = wCityName;
                    var _tempCityLst = CityLst.Where(q => q.wCName == wCityName).ToList();

                    if (SelectedProvince != null && SelectedProvince.wRefID != null) {

                        if (_tempCityLst.Count > 0) {
                            SelectedCity = _tempCityLst.FirstOrDefault();
                            KeyPress("Enter,2");
                        } else {
                            ClearValue(2);
                            if (!string.IsNullOrEmpty(wCityName))
                                ShowMessage(DialogType.Warning, Lang.wCity + Lang.global_msgInfoNotFound);
                        }
                    } else {
                        ClearValue(2);
                        //ShowMessage(DialogType.Warning, Lang.global_msgInfoPlsChoose + Lang.wProvince);
                    }
                    break;

                case 3:
                    if (wCountyName == wcurCounty) break; else wcurCounty = wCountyName;
                    var _tempCountyLst = CountyLst.Where(q => q.wCName == wCountyName).ToList(); ;

                    if (SelectedCity != null && SelectedCity.wRefID != null) {

                        if (_tempCountyLst.Count > 0) {
                            SelectedCounty = _tempCountyLst.FirstOrDefault();
                            KeyPress("Enter,3");
                        } else {

                            if (!string.IsNullOrEmpty(wCountyName))
                                ShowMessage(DialogType.Warning, Lang.wCounty + Lang.global_msgInfoNotFound);
                            wCountyName = "";
                            SelectedCounty = new GetAddressListResult();
                            EnteredCounty = new GetAddressListResult();

                        }
                    } else {
                        wCountyName = "";
                        SelectedCounty = new GetAddressListResult();
                        EnteredCounty = new GetAddressListResult();
                        //ShowMessage(DialogType.Warning, Lang.global_msgInfoPlsChoose + Lang.wCity);
                    }
                    break;
            }
        }

        private void KeyPress(string pValue) {

            string[] value = pValue.Split(',');
            string pKey = value[0];
            int pLevel = Convert.ToInt32(value[1]);

            if (CountryLst != null) {
                switch (pKey) {
                    case "Down":
                        if (pLevel == 0) {
                            if (!IsPopupList) {
                                wCountryName = "";
                                TextChanged("", pLevel);
                                CountryDataIndex = -1;
                            }
                            if (CountryDataIndex >= CountryDataLst.Count) {
                                CountryDataIndex = CountryDataLst.Count;
                            } else {
                                CountryDataIndex = CountryDataIndex + 1;
                            }
                        } else if (pLevel == 1) {
                            if (!IsPopupProvinceList) {
                                wProvinceName = "";
                                TextChanged("", pLevel);
                                ProvinceDataIndex = -1;
                            }
                            if (ProvinceDataIndex >= ProvinceDataLst.Count) {
                                ProvinceDataIndex = ProvinceDataLst.Count;
                            } else {
                                ProvinceDataIndex = ProvinceDataIndex + 1;
                            }
                        } else if (pLevel == 2) {
                            if (!IsPopupCityList) {
                                wCityName = "";
                                TextChanged("", pLevel);
                                CityDataIndex = -1;
                            }
                            if (CityDataIndex >= CityDataLst.Count) {
                                CityDataIndex = CityDataLst.Count;
                            } else {
                                CityDataIndex = CityDataIndex + 1;
                            }
                        } else if (pLevel == 3) {//County
                            if (!IsPopupCountyList) {
                                wCountyName = "";
                                TextChanged("", pLevel);
                                CountyDataIndex = -1;
                            }
                            if (CountyDataIndex >= CountyDataLst.Count) {
                                CountyDataIndex = CountyDataLst.Count;
                            } else {
                                CountyDataIndex = CountyDataIndex + 1;
                            }
                        }


                        break;
                    case "Up":
                        if (pLevel == 0) {
                            if (CountryDataIndex > 0) {
                                CountryDataIndex = CountryDataIndex - 1;
                            }
                        } else if (pLevel == 1) {
                            if (ProvinceDataIndex > 0) {
                                ProvinceDataIndex = ProvinceDataIndex - 1;
                            }
                        } else if (pLevel == 2) {
                            if (CityDataIndex > 0) {
                                CityDataIndex = CountyDataIndex - 1;
                            }
                        } else if (pLevel == 3) {
                            if (CountyDataIndex > 0) {
                                CountyDataIndex = CountyDataIndex - 1;
                            }
                        }
                        break;
                    case "InputEnter":
                    case "Enter":
                        if (!IsPopupList && !IsPopupProvinceList && !IsPopupCityList && !IsPopupCountyList) {
                            if (pLevel == 0) {

                                var country = CountryLst.Where(x => x.wCName.Equals(wCountryName)).FirstOrDefault();
                                if (country != null) {
                                    //SelectedCountry = country;
                                    EnteredCountry = country;
                                    if (SelectedCountry.wCountryCode == "CHN") VisDetail = Visibility.Visible; else VisDetail = Visibility.Collapsed;
                                    GetAddressLst(1, EnteredCountry.wCountryCode, string.Empty, false);
                                } else {
                                    ClearValue(0);
                                }
                                IsFocusText = false;
                                IsFocusBtn = false;
                                IsFocusLst = false;
                            } else if (pLevel == 1) {
                                if (ProvinceLst != null) {
                                    var province = ProvinceLst.Where(x => x.wCName.Equals(wProvinceName)).FirstOrDefault();
                                    if (province != null) {
                                        //SelectedProvince = province;
                                        //    if (SelectedProvince.wCName == wcurProvince) break; else wcurProvince = SelectedProvince.wCName;
                                        EnteredProvince = province;
                                        GetAddressLst(2, EnteredCountry.wCountryCode, EnteredProvince.wCountryCode, false);
                                    }
                                } else {
                                    ClearValue(1);
                                }
                                IsFocusProvinceText = false;
                                IsFocusProvinceBtn = false;
                                IsFocusProvinceLst = false;
                            } else if (pLevel == 2) {
                                if (CityLst != null) {
                                    var city = CityLst.Where(x => x.wCName.Equals(wCityName)).FirstOrDefault();
                                    if (city != null) {
                                        //SelectedCounty = county;
                                        EnteredCity = city;
                                        GetAddressLst(3, EnteredCountry.wCountryCode, EnteredCity.wCountryCode, false);
                                    }
                                } else {
                                    ClearValue(2);
                                }
                                IsFocusCityText = false;
                                IsFocusCityBtn = false;
                                IsFocusCityLst = false;
                            } else if (pLevel == 3) {
                                if (CountyLst != null) {//county
                                    var county = CountyLst.Where(x => x.wCName.Equals(wCountyName)).FirstOrDefault();
                                    if (county != null) {
                                        //SelectedCity = city;
                                        EnteredCounty = county;
                                    }
                                }
                                IsFocusCountyText = false;
                                IsFocusCountyBtn = false;
                                IsFocusCountyLst = false;
                            }
                            break;
                        } else {

                            if (pLevel == 0) {
                                if (SelectedCountry != null) {
                                    if (SelectedCountry.wCName == wcurCountry) break; else wcurCountry = SelectedCountry.wCName;
                                    wCountryName = SelectedCountry.wCName;
                                    EnteredCountry = SelectedCountry;
                                    if (SelectedCountry.wCountryCode == "CHN") { VisDetail = Visibility.Visible; } else { VisDetail = Visibility.Collapsed; }
                                    GetAddressLst(1, EnteredCountry.wCountryCode, string.Empty, false);
                                    ClearValue(0);
                                }
                                IsFocusText = false;
                                IsFocusBtn = false;
                                IsFocusLst = false;
                            } else if (pLevel == 1) {
                                if (SelectedProvince != null) {
                                    if (SelectedProvince.wCName == wcurProvince) break; else wcurProvince = SelectedProvince.wCName;
                                    wProvinceName = SelectedProvince.wCName;
                                    EnteredProvince = SelectedProvince;
                                    GetAddressLst(2, EnteredCountry.wCountryCode, EnteredProvince.wCountryCode, false);
                                    ClearValue(1);
                                }
                                IsFocusProvinceText = false;
                                IsFocusProvinceBtn = false;
                                IsFocusProvinceLst = false;
                            } else if (pLevel == 2) {
                                if (SelectedCity != null) {
                                    if (SelectedCity.wCName == wcurCity) break; else wcurCity = SelectedCity.wCName;
                                    wCityName = SelectedCity.wCName;
                                    EnteredCity = SelectedCity;
                                    GetAddressLst(3, EnteredCountry.wCountryCode, EnteredCity.wCountryCode, false);
                                    ClearValue(2);
                                }
                                IsFocusCityText = false;
                                IsFocusCityBtn = false;
                                IsFocusCityLst = false;
                            } else if (pLevel == 3) {
                                if (SelectedCounty != null) {
                                    EnteredCounty = SelectedCounty;
                                    wCountyName = SelectedCounty.wCName;

                                }
                                IsFocusCountyText = false;
                                IsFocusCountyBtn = false;
                                IsFocusCountyLst = false;
                            }


                            break;
                        }
                    case "ShowList":
                        if (pLevel == 0) {
                            if (IsPopupList) {
                                TextChanged("", pLevel);
                            } else {
                                wCountryName = "";
                                TextChanged("", pLevel);
                            }
                        } else if (pLevel == 1) {
                            if (IsPopupProvinceList) {
                                TextChanged("", pLevel);
                            } else {
                                wProvinceName = "";
                                TextChanged("", pLevel);
                            }
                        } else if (pLevel == 2) {
                            if (IsPopupCityList) {
                                TextChanged("", pLevel);
                            } else {
                                wCityName = "";
                                TextChanged("", pLevel);
                            }
                        } else if (pLevel == 3) {
                            if (IsPopupCountyList) {
                                TextChanged("", pLevel);
                            } else {
                                wCountyName = "";
                                TextChanged("", pLevel);
                            }
                        }
                        break;
                    case "Btn_GotFocus":
                        if (pLevel == 0) IsFocusBtn = true;
                        else if (pLevel == 1) IsFocusProvinceBtn = true;
                        else if (pLevel == 2) IsFocusCityBtn = true;
                        else if (pLevel == 3) IsFocusCountyBtn = true;

                        break;
                    case "Btn_LostFocus":
                        if (pLevel == 0) IsFocusBtn = false;
                        else if (pLevel == 1) IsFocusProvinceBtn = false;
                        else if (pLevel == 2) IsFocusCityBtn = false;
                        else if (pLevel == 3) IsFocusCountyBtn = false;

                        break;
                    case "Lst_GotFocus":
                        if (pLevel == 0) IsFocusLst = true;
                        else if (pLevel == 1) IsFocusProvinceLst = true;
                        else if (pLevel == 2) IsFocusCityLst = true;
                        else if (pLevel == 3) IsFocusCountyLst = true;

                        break;
                    case "Lst_LostFocus":
                        if (pLevel == 0) IsFocusLst = false;
                        else if (pLevel == 1) IsFocusProvinceLst = false;
                        else if (pLevel == 2) IsFocusCityLst = false;
                        else if (pLevel == 3) IsFocusCountyLst = false;

                        break;

                    default:
                        break;

                }
            }
        }

        private void ClearValue(int pLevel) {
            switch (pLevel) {
                case -1:
                    wCountryName = string.Empty;
                    CountryLst = new List<GetAddressListResult>();
                    SelectedCountry = new GetAddressListResult();
                    EnteredCountry = new GetAddressListResult();
                    wProvinceName = string.Empty;
                    wCountyName = string.Empty;
                    wCityName = string.Empty;
                    SelectedProvince = new GetAddressListResult();
                    SelectedCounty = new GetAddressListResult();
                    SelectedCity = new GetAddressListResult();
                    CountyDataLst = new List<GetAddressListResult>();
                    CountyLst = new List<GetAddressListResult>();
                    ProvinceDataLst = new List<GetAddressListResult>();
                    ProvinceLst = new List<GetAddressListResult>();
                    CityDataLst = new List<GetAddressListResult>();
                    CityLst = new List<GetAddressListResult>();
                    EnteredProvince = new GetAddressListResult();
                    EnteredCounty = new GetAddressListResult();
                    EnteredCity = new GetAddressListResult();
                    break;
                case 0:
                    wProvinceName = string.Empty;
                    wCountyName = string.Empty;
                    wCityName = string.Empty;
                    SelectedProvince = new GetAddressListResult();
                    SelectedCounty = new GetAddressListResult();
                    SelectedCity = new GetAddressListResult();
                    CountyDataLst = new List<GetAddressListResult>();
                    CountyLst = new List<GetAddressListResult>();
                    ProvinceDataLst = new List<GetAddressListResult>();
                    ProvinceLst = new List<GetAddressListResult>();
                    CityDataLst = new List<GetAddressListResult>();
                    CityLst = new List<GetAddressListResult>();
                    EnteredProvince = new GetAddressListResult();
                    EnteredCounty = new GetAddressListResult();
                    EnteredCity = new GetAddressListResult();
                    break;
                case 1:
                    wCountyName = string.Empty;
                    wCityName = string.Empty;
                    SelectedCounty = new GetAddressListResult();
                    SelectedCity = new GetAddressListResult();
                    CountyDataLst = new List<GetAddressListResult>();
                    CountyLst = new List<GetAddressListResult>();
                    CityDataLst = new List<GetAddressListResult>();
                    CityLst = new List<GetAddressListResult>();
                    EnteredCounty = new GetAddressListResult();
                    EnteredCity = new GetAddressListResult();
                    break;
                case 2:
                    wCountyName = string.Empty;
                    SelectedCounty = new GetAddressListResult();
                    CountyDataLst = new List<GetAddressListResult>();
                    CountyLst = new List<GetAddressListResult>();
                    EnteredCounty = new GetAddressListResult();
                    break;


            }
        }
        #endregion

        public ShortSearchPanelItemModel ToShortItem() {
            return new ShortSearchPanelItemModel() { ItemTitle = "", ItemValue = "" };
        }

    }

    public class AddressList {
        public string CountryCode { get; set; }
        public string ProvinceCode { get; set; }
        public string CityCode { get; set; }
        public string CountyCode { get; set; }

    }
}
