using GalaSoft.MvvmLight.Command;
using RollsMary.Base.BaseService;
using RollsMary.Base.Model;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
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
        private Visibility __VisDetail = Visibility.Collapsed;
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
        private List<mCountryDtlModel> __countryLst;
        public List<mCountryDtlModel> CountryLst { get { return __countryLst; } set { Set(() => CountryLst, ref __countryLst, value); } }

        private List<mCountryDtlModel> __countryDataLst;
        public List<mCountryDtlModel> CountryDataLst { get { return __countryDataLst; } set { Set(() => CountryDataLst, ref __countryDataLst, value); } }

        private mCountryDtlModel __SelectedCountry;
        public mCountryDtlModel SelectedCountry { get { if (__SelectedCountry == null) __SelectedCountry = new mCountryDtlModel(); return __SelectedCountry; } set { Set(() => SelectedCountry, ref __SelectedCountry, value); } }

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
        public bool IsPopupList { get { return (IsFocusText || IsFocusLst); } }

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

        private bool __isFocusLst = false;
        public bool IsFocusLst {
            get { return __isFocusLst; }
            set {
                Set(() => IsFocusLst, ref __isFocusLst, value);
                RaisePropertyChanged("IsPopupList");
            }
        }
        #endregion

        #region Province
        private List<mCountryDtlModel> __ProvinceLst;
        public List<mCountryDtlModel> ProvinceLst { get { return __ProvinceLst; } set { Set(() => ProvinceLst, ref __ProvinceLst, value); } }

        private List<mCountryDtlModel> __ProvinceDataLst;
        public List<mCountryDtlModel> ProvinceDataLst { get { return __ProvinceDataLst; } set { Set(() => ProvinceDataLst, ref __ProvinceDataLst, value); } }

        private mCountryDtlModel __SelectedProvince;
        public mCountryDtlModel SelectedProvince { get { return __SelectedProvince; } set { Set(() => SelectedProvince, ref __SelectedProvince, value); } }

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
        public bool IsPopupProvinceList { get { return (IsFocusProvinceText || IsFocusProvinceLst); } }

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

        private bool __isFocusProvinceLst = false;
        public bool IsFocusProvinceLst {
            get { return __isFocusProvinceLst; }
            set {
                Set(() => IsFocusProvinceLst, ref __isFocusProvinceLst, value);
                RaisePropertyChanged("IsPopupProvinceList");
            }
        }
        #endregion

        #region County
        private List<mCountryDtlModel> __countyLst;
        public List<mCountryDtlModel> CountyLst { get { return __countyLst; } set { Set(() => CountyLst, ref __countyLst, value); } }

        private List<mCountryDtlModel> __countyDataLst;
        public List<mCountryDtlModel> CountyDataLst { get { return __countyDataLst; } set { Set(() => CountyDataLst, ref __countyDataLst, value); } }

        private mCountryDtlModel __SelectedCounty;
        public mCountryDtlModel SelectedCounty { get { return __SelectedCounty; } set { Set(() => SelectedCounty, ref __SelectedCounty, value); } }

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
        public bool IsPopupCountyList { get { return (IsFocusCountyText || IsFocusCountyLst); } }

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

        private bool __isFocusCountyLst = false;
        public bool IsFocusCountyLst {
            get { return __isFocusCountyLst; }
            set {
                Set(() => IsFocusCountyLst, ref __isFocusCountyLst, value);
                RaisePropertyChanged("IsPopupCountyList");
            }
        }
        #endregion

        #region City
        private List<mCountryDtlModel> __CityLst;
        public List<mCountryDtlModel> CityLst { get { return __CityLst; } set { Set(() => CityLst, ref __CityLst, value); } }

        private List<mCountryDtlModel> __CityDataLst;
        public List<mCountryDtlModel> CityDataLst { get { return __CityDataLst; } set { Set(() => CityDataLst, ref __CityDataLst, value); } }

        private mCountryDtlModel __SelectedCity;
        public mCountryDtlModel SelectedCity { get { return __SelectedCity; } set { Set(() => SelectedCity, ref __SelectedCity, value); } }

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
        public bool IsPopupCityList { get { return (IsFocusCityText || IsFocusCityLst); } }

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

        private bool __isFocusCityLst = false;
        public bool IsFocusCityLst {
            get { return __isFocusCityLst; }
            set {
                Set(() => IsFocusCityLst, ref __isFocusCityLst, value);
                RaisePropertyChanged("IsPopupCityList");
            }
        }
        #endregion

        /// <summary>
        /// Please get below Enter result for saving data
        /// </summary>
        private mCountryDtlModel __Enteredcountry;
        public mCountryDtlModel EnteredCountry { get { if (__Enteredcountry == null) __Enteredcountry = new mCountryDtlModel(); return __Enteredcountry; } set { Set(() => EnteredCountry, ref __Enteredcountry, value); } }

        private mCountryDtlModel __EnteredProvince;
        public mCountryDtlModel EnteredProvince { get { if (__EnteredProvince == null) __EnteredProvince = new mCountryDtlModel(); return __EnteredProvince; } set { Set(() => EnteredProvince, ref __EnteredProvince, value); } }

        private mCountryDtlModel __Enteredcounty;
        public mCountryDtlModel EnteredCounty { get { if (__Enteredcounty == null) __Enteredcounty = new mCountryDtlModel(); return __Enteredcounty; } set { Set(() => EnteredCounty, ref __Enteredcounty, value); } }

        private mCountryDtlModel __Enteredcity;
        public mCountryDtlModel EnteredCity { get { if (__Enteredcity == null) __Enteredcity = new mCountryDtlModel(); return __Enteredcity; } set { Set(() => EnteredCity, ref __Enteredcity, value); } }

        private string _wCurCity = "";
        public string wCurCity {
            get { return _wCurCity; }
            set { Set(() => wCurCity, ref _wCurCity, value); }
        }

        private string _wCurCountry = "";
        public string wCurCountry {
            get { return _wCurCountry; }
            set { Set(() => wCurCountry, ref _wCurCountry, value); }
        }

        private string _wCurProvince = "";
        public string wCurProvince {
            get { return _wCurProvince; }
            set { Set(() => wCurProvince, ref _wCurProvince, value); }
        }

        private string _wCurCounty = "";
        public string wCurCounty {
            get { return _wCurCounty; }
            set { Set(() => wCurCounty, ref _wCurCounty, value); }
        }
        #endregion

        #region private functions
        public void LoadNationData(string pCountryCode, string pProvinceCode, string pCityCode, string pCountyCode) {
            long _refCode = 0;
            bool refCodeParse = false;
            ClearValue(-1);

            // 國籍            
            VisDetail = pCountryCode == "CHN" ? Visibility.Visible : Visibility.Collapsed;

            CountryLst = SysInfo.CountryDtlModel.Where(s => s.wLevel == 0).ToList();
            SelectedCountry = CountryLst.Where(x => x.wCountryCode.Equals(pCountryCode)).FirstOrDefault();
            EnteredCountry = SelectedCountry;
            wCountryName = SelectedCountry.wCName;

            // 省
            if (pProvinceCode != string.Empty) {
                ProvinceLst = SysInfo.CountryDtlModel.Where(s => s.wLevel == 1).ToList();

                if (ProvinceLst.Count > 0) {
                    SelectedProvince = ProvinceLst.Where(x => x.wCountryCode.Equals(pProvinceCode)).FirstOrDefault();
                    EnteredProvince = SelectedProvince;
                    wProvinceName = SelectedProvince.wCName;
                }
            }
            else {
                if (pCountryCode == "CHN")
                    GetAddressLst(1, string.Empty, string.Empty);
            }

            // 市
            if (pCityCode != string.Empty) {
                refCodeParse = long.TryParse(pProvinceCode, out _refCode);
                if (!refCodeParse)
                    _refCode = -1;

                CityLst = SysInfo.CountryDtlModel.Where(s => s.wLevel == 2 && s.wRefID == _refCode).ToList();

                if (CityLst.Count > 0) {
                    SelectedCity = CityLst.Where(x => x.wCountryCode.Equals(pCityCode)).FirstOrDefault();
                    EnteredCity = SelectedCity;
                    wCityName = SelectedCity.wCName;
                }
            }
            else {
                if (pProvinceCode != string.Empty)
                    GetAddressLst(2, string.Empty, pProvinceCode);
            }

            // 縣
            if (pCountyCode != string.Empty) {
                refCodeParse = long.TryParse(pCityCode, out _refCode);
                if (!refCodeParse)
                    _refCode = -1;

                CountyLst = SysInfo.CountryDtlModel.Where(s => s.wLevel == 3 && s.wRefID == _refCode).ToList();

                if (CountyLst.Count > 0) {
                    SelectedCounty = CountyLst.Where(x => x.wCountryCode.Equals(pCountyCode)).FirstOrDefault();
                    EnteredCounty = SelectedCounty;
                    wCountyName = SelectedCounty.wCName;
                }
            }
            else {
                if (pCityCode != string.Empty)
                    GetAddressLst(3, string.Empty, pCityCode);
            }
        }


        private void GetAddressLst(int pLevel, string pCountryCode, string pRefCode) {
            string _countryCode = pLevel > 1 ? pCountryCode : string.Empty;

            long _refCode = 0;
            bool refCodeParse = long.TryParse(pRefCode, out _refCode);
            if (!refCodeParse)
                _refCode = -1;

            List<mCountryDtlModel> _addressList = SysInfo.CountryDtlModel.Where(s =>
                                                            s.wLevel == pLevel &&
                                                            (s.wCountryCode == _countryCode || _countryCode == "") &&
                                                            (s.wRefID == _refCode || _refCode == -1)
                                                            ).ToList();

            switch (pLevel) {
                case 0:
                    CountryLst = _addressList.ToList();
                    break;
                case 1:
                    ProvinceLst = _addressList.Where(x => x.wRefID != 0).ToList();
                    break;
                case 2:
                    CityLst = _addressList.Where(x => x.wRefID != 0).ToList();
                    break;
                case 3:
                    //CountyLst
                    CountyLst = _addressList.Where(x => x.wRefID != 0).ToList();
                    break;
            }
        }
        private void TextChanged(string pText, int pLevel) {
            pText = pText ?? "";
            switch (pLevel) {
                case 0:
                    if (CountryLst != null) {
                        if (pText != "") {
                            if (pText == wCurCountry) break; else wCurCountry = pText;
                            CountryDataLst = new List<mCountryDtlModel>(CountryLst.Where(q => q.wCName.ToLower().Contains(pText.ToLower())).ToList());
                        } else {
                            CountryDataLst = CountryLst;
                        }
                        if (CountryDataLst.Count > 0) {
                            RaisePropertyChanged("IsPopupList");
                        }

                        if (EnteredCountry != null) {
                            if (pText != EnteredCountry.wCName) {
                                EnteredCountry = new mCountryDtlModel();
                                ClearValue(0);
                            }
                        } else {
                            var country = CountryLst.Where(x => x.wCName.Equals(pText)).FirstOrDefault();
                            if (country != null) {
                                EnteredCountry = country;
                            } else {
                                SelectedCountry = new mCountryDtlModel();
                                EnteredCountry = new mCountryDtlModel();
                            }
                        }

                        VisDetail = (EnteredCountry.wCountryCode ?? "") == "CHN" ? Visibility.Visible : Visibility.Collapsed;
                    }
                    break;

                case 1:
                    if (ProvinceLst != null) {
                        if (pText != "") {
                            if (pText == wCurProvince)
                                break;
                            else
                                wCurProvince = pText;

                            ProvinceDataLst = new List<mCountryDtlModel>(ProvinceLst.Where(q => q.wCName.ToLower().Contains(pText.ToLower())).ToList());
                        } else {
                            ProvinceDataLst = ProvinceLst;
                        }

                        if (ProvinceDataLst.Count > 0) {
                            RaisePropertyChanged("IsPopupProvinceList");
                        }

                        if (EnteredProvince != null) {
                            if (pText != EnteredProvince.wCName) {
                                EnteredProvince = new mCountryDtlModel();
                                ClearValue(1);
                            }
                        } else {
                            var province = ProvinceLst.Where(x => x.wCName.Equals(pText)).FirstOrDefault();
                            if (province != null) {
                                EnteredProvince = province;
                            } else {
                                SelectedProvince = new mCountryDtlModel();
                                EnteredProvince = new mCountryDtlModel();
                            }
                        }
                    }
                    break;

                case 2:
                    if (CityLst != null) {
                        if (pText != "") {
                            if (pText == wCurCity)
                                break;
                            else
                                wCurCity = pText;

                            CityDataLst = new List<mCountryDtlModel>(CityLst.Where(q => q.wCName.ToLower().Contains(pText.ToLower())).ToList());
                        } else {
                            CityDataLst = CityLst;
                        }

                        if (CityDataLst.Count > 0) {
                            RaisePropertyChanged("IsPopupCityList");
                        }

                        if (EnteredCity != null) {
                            if (pText != EnteredCity.wCName) {
                                EnteredCity = new mCountryDtlModel();
                                ClearValue(2);
                            }
                        } else {
                            var City = CityLst.Where(x => x.wCName.Equals(pText)).FirstOrDefault();
                            if (City != null) {
                                SelectedCity = City;
                            } else {
                                SelectedCity = new mCountryDtlModel();
                                EnteredCity = new mCountryDtlModel();
                            }
                        }
                    }
                    break;

                case 3://County
                    if (CountyLst != null) {
                        if (pText != "") {
                            if (pText == wCurCounty) break; else wCurCounty = pText;
                            CountyDataLst = new List<mCountryDtlModel>(CountyLst.Where(q => q.wCName.ToLower().Contains(pText.ToLower())).ToList());
                        } else {
                            CountyDataLst = CountyLst;
                        }

                        if (CountyDataLst.Count > 0) {
                            RaisePropertyChanged("IsPopupCountyList");
                        }

                        var County = CountyLst.Where(x => x.wCName.Equals(pText)).FirstOrDefault();
                        if (County != null) {
                            SelectedCounty = County;
                        } else {
                            SelectedCounty = new mCountryDtlModel();
                            EnteredCounty = new mCountryDtlModel();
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
            if (pLevel == "0") {
                IsFocusText = false; LostFocusAction(0);
            } else if (pLevel == "1") {
                IsFocusProvinceText = false; LostFocusAction(1);
            } else if (pLevel == "2") {
                IsFocusCityText = false; LostFocusAction(2);
            } else if (pLevel == "3") {
                IsFocusCountyText = false; LostFocusAction(3);
            }
        }

        private void LostFocusAction(int pLevel) {

            switch (pLevel) {
                case 0:
                    if (wCountryName == wCurCountry)
                        break;
                    else
                        wCurCountry = wCountryName;

                    var _tempCountryLst = CountryLst.Where(q => q.wCName == wCountryName).ToList();
                    if (_tempCountryLst.Count > 0) {
                        SelectedCountry = _tempCountryLst.FirstOrDefault();
                        KeyPress("Enter,0");
                    } else {
                        if (!string.IsNullOrEmpty(wCountryName))
                            ShowMessage(DialogType.Warning, Lang.wCountry + Lang.global_msgInfoNotFound);

                        wCountryName = "";
                    }
                    break;

                case 1:
                    if (wProvinceName == wCurProvince)
                        break;
                    else
                        wCurProvince = wProvinceName;

                    var _tempProvinceLst = ProvinceLst.Where(q => q.wCName == wProvinceName).ToList(); ;

                    if (SelectedCountry != null) {
                        if (_tempProvinceLst.Count > 0) {
                            SelectedProvince = _tempProvinceLst.FirstOrDefault();
                            KeyPress("Enter,1");
                        } else {
                            if (!string.IsNullOrEmpty(wProvinceName))
                                ShowMessage(DialogType.Warning, Lang.wProvince + Lang.global_msgInfoNotFound);

                            wProvinceName = "";
                        }
                    } else {
                        ClearValue(1);
                        ShowMessage(DialogType.Warning, Lang.global_msgInfoPlsChoose + Lang.wCountry);
                    }
                    break;

                case 2:
                    if (CityLst == null)
                        break;

                    if (wCityName == wCurCity) break; else wCurCity = wCityName;
                    var _tempCityLst = CityLst.Where(q => q.wCName == wCityName).ToList();

                    if (SelectedProvince != null) {

                        if (_tempCityLst.Count > 0) {
                            SelectedCity = _tempCityLst.FirstOrDefault();
                            KeyPress("Enter,2");
                        } else {
                            if (!string.IsNullOrEmpty(wCityName))
                                ShowMessage(DialogType.Warning, Lang.wCity + Lang.global_msgInfoNotFound);

                            wCityName = "";
                        }
                    } else {
                        ClearValue(2);
                    }
                    break;

                case 3:
                    if (CountyLst == null)
                        break;

                    if (wCountyName == wCurCounty) break; else wCurCounty = wCountyName;
                    var _tempCountyLst = CountyLst.Where(q => q.wCName == wCountyName).ToList(); ;

                    if (SelectedCity != null) {

                        if (_tempCountyLst.Count > 0) {
                            SelectedCounty = _tempCountyLst.FirstOrDefault();
                            KeyPress("Enter,3");
                        } else {
                            if (!string.IsNullOrEmpty(wCountyName))
                                ShowMessage(DialogType.Warning, Lang.wCounty + Lang.global_msgInfoNotFound);

                            wCountyName = "";

                        }
                    } else {
                        wCountyName = "";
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
                        if (pLevel == 0) {
                            if (SelectedCountry != null) {
                                if (SelectedCountry.wCName != wCurCountry) {
                                    wCurCountry = SelectedCountry.wCName;
                                    wCountryName = SelectedCountry.wCName;
                                    EnteredCountry = SelectedCountry;
                                    if (SelectedCountry.wCountryCode == "CHN") { VisDetail = Visibility.Visible; } else { VisDetail = Visibility.Collapsed; }
                                    GetAddressLst(1, EnteredCountry.wCountryCode, string.Empty);
                                }
                            }
                            IsFocusText = false;
                            IsFocusLst = false;
                        } else if (pLevel == 1) {
                            if (SelectedProvince != null) {
                                if (SelectedProvince.wCName != wCurProvince) {
                                    wCurProvince = SelectedProvince.wCName;
                                    wProvinceName = SelectedProvince.wCName;
                                    EnteredProvince = SelectedProvince;
                                    GetAddressLst(2, string.Empty, EnteredProvince.wCountryCode);
                                }
                            }
                            IsFocusProvinceText = false;
                            IsFocusProvinceLst = false;
                        } else if (pLevel == 2) {
                            if (SelectedCity != null) {
                                if (SelectedCity.wCName != wCurCity) {
                                    wCurCity = SelectedCity.wCName;
                                    wCityName = SelectedCity.wCName;
                                    EnteredCity = SelectedCity;
                                    GetAddressLst(3, string.Empty, EnteredCity.wCountryCode);
                                }
                            }
                            IsFocusCityText = false;
                            IsFocusCityLst = false;
                        } else if (pLevel == 3) {
                            if (SelectedCounty != null) {
                                EnteredCounty = SelectedCounty;
                                wCountyName = SelectedCounty.wCName;
                            }
                            IsFocusCountyText = false;
                            IsFocusCountyLst = false;
                        }
                        break;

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
                    this.ClearCountry();
                    this.ClearProvince();
                    this.ClearCity();
                    this.ClearCounty();
                    break;

                case 0:
                    this.ClearProvince();
                    this.ClearCity();
                    this.ClearCounty();
                    break;

                case 1:
                    this.ClearCity();
                    this.ClearCounty();
                    break;

                case 2:
                    this.ClearCounty();
                    break;
            }
        }

        private void ClearCountry() {
            CountryLst = new List<mCountryDtlModel>();
            SelectedCountry = new mCountryDtlModel();
            EnteredCountry = new mCountryDtlModel();
            wCountryName = string.Empty;
        }

        private void ClearProvince() {
            if (SelectedProvince != null) {
                SelectedProvince = null;
                ProvinceDataLst = null;
                ProvinceLst = null;
                EnteredProvince = null;
                wProvinceName = string.Empty;
            }
        }

        private void ClearCity() {
            if (SelectedCity != null) {
                SelectedCity = null;
                CityDataLst = null;
                CityLst = null;
                EnteredCity = null;
                wCityName = string.Empty;
            }
        }

        private void ClearCounty() {
            if (SelectedCounty != null) {
                SelectedCounty = null;
                CountyDataLst = null;
                CountyLst = null;
                EnteredCounty = null;
                wCountyName = string.Empty;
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
