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
using System.Windows.Input;

namespace RollsMary.Base.ViewModel.Popup {
    public class PopupAddressViewModel : ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupAddressViewModel>(TypeKey);
        }

        #region private properties
        private Service.BaseRepository _repository = new Service.BaseRepository();

        #endregion
        public PopupAddressViewModel() {

        }

        #region Command
        private ICommand _getAddressCommand;
        public ICommand GetAddressCommand {
            get {
                if (_getAddressCommand == null) {
                    _getAddressCommand = new RelayCommand(() => OnGetAddressCommand());
                }
                return _getAddressCommand;
            }
        }

        private ICommand __selectionChangedCommand;
        public ICommand SelectionChangedCommand {
            get {
                if (__selectionChangedCommand == null) {
                    __selectionChangedCommand = new RelayCommand<object>((param) => SelectionChanged((param as int?)));
                }
                return __selectionChangedCommand;
            }
        }

        private RelayCommand __SubmitCommand;
        public RelayCommand SubmitCommand {
            get {
                return __SubmitCommand ??
                       (__SubmitCommand =
                           new RelayCommand(() => SubmitData())
                       );
            }
        }

        private RelayCommand __CancelCommand;
        public RelayCommand CancelCommand {
            get {
                return __CancelCommand ??
                       (__CancelCommand =
                           new RelayCommand(() => PopupClose(false))
                       );
            }
        }

        #endregion

        #region Getters and Setters
        // Enable & Visablity
        private bool __IsSelectSimpleAddress = true;
        public bool IsSelectSimpleAddress { get { return __IsSelectSimpleAddress; } set { Set(() => IsSelectSimpleAddress, ref __IsSelectSimpleAddress, value); } }

        private bool __IsSelectDetailAddress = false;
        public bool IsSelectDetailAddress { get { return __IsSelectDetailAddress; } set { Set(() => IsSelectDetailAddress, ref __IsSelectDetailAddress, value); } }

        public bool IsProvinceExist { get { return SelectedProvince != null; } }

        public bool IsCityExist { get { return SelectedCity != null; } }

        private bool __HasAddressSelection = true;
        public bool HasAddressSelection { get { return __HasAddressSelection; } set { Set(() => HasAddressSelection, ref __HasAddressSelection, value); } }

        //Search Text
        private string __wPerviousSearchText = "";

        private string _wSearchText;
        public string wSearchText {
            get { return _wSearchText; }
            set {
                Set(() => wSearchText, ref _wSearchText, value);
            }
        }

        //Temp String for detail address
        private string __wProvinceText;
        public string wProvinceText {
            get { return __wProvinceText; }
            set {
                Set(() => wProvinceText, ref __wProvinceText, value);
            }
        }

        private string __wCityText;
        public string wCityText {
            get { return __wCityText; }
            set {
                Set(() => wCityText, ref __wCityText, value);
            }
        }

        private string __wAreaText;
        public string wAreaText {
            get { return __wAreaText; }
            set {
                Set(() => wAreaText, ref __wAreaText, value);
            }
        }

        public int SelectedIndex { get; set; }

        //Level 0 Address (Country)
        private List<mCountryDtlModel> __countryLst;
        private List<mCountryDtlModel> __countryTempList;
        public List<mCountryDtlModel> CountryLst { get { return __countryLst; } set { Set(() => CountryLst, ref __countryLst, value); } }

        private mCountryDtlModel __SelectedCountry;
        public mCountryDtlModel SelectedCountry {
            get { return __SelectedCountry; }
            set { Set(() => SelectedCountry, ref __SelectedCountry, value); }
        }

        //Level 1 Address (Province)
        private List<mCountryDtlModel> __provinceLst;
        private List<mCountryDtlModel> __provinceTempList;
        public List<mCountryDtlModel> ProvinceLst { get { return __provinceLst; } set { Set(() => ProvinceLst, ref __provinceLst, value); } }

        private mCountryDtlModel __SelectedProvince;
        public mCountryDtlModel SelectedProvince {
            get { return __SelectedProvince; }
            set { Set(() => SelectedProvince, ref __SelectedProvince, value); }
        }

        //Level 2 Address (City)
        private List<mCountryDtlModel> __cityLst;
        private List<mCountryDtlModel> __cityTempList;
        public List<mCountryDtlModel> CityLst { get { return __cityLst; } set { Set(() => CityLst, ref __cityLst, value); } }

        private mCountryDtlModel __SelectedCity;
        public mCountryDtlModel SelectedCity {
            get { return __SelectedCity; }
            set { Set(() => SelectedCity, ref __SelectedCity, value); }
        }

        //Level 3 Address (Area)
        private List<mCountryDtlModel> __areaLst;
        private List<mCountryDtlModel> __areaTempList;
        public List<mCountryDtlModel> AreaLst { get { return __areaLst; } set { Set(() => AreaLst, ref __areaLst, value); } }

        private mCountryDtlModel __SelectedArea;
        public mCountryDtlModel SelectedArea {
            get { return __SelectedArea; }
            set { Set(() => SelectedArea, ref __SelectedArea, value); }
        }

        private PopupAddressModel __addressTempModel;
        public PopupAddressModel AddressTempModel {
            get { return __addressTempModel; }
            set {
                if (__addressTempModel != value) {
                    __addressTempModel = value;
                    this.RaisePropertyChanged("AddressTempModel");
                }
            }
        }


        #endregion

        #region Public Function
        public override void Preload() {
            if (ParamIn != null) {
                AddressTempModel = ((PopupAddressModel)ParamIn.bData);

                switch (AddressTempModel.AddressType) {
                    case AddressType.Nationality:
                        TitleName = Lang.wNationality;
                        LoadData(0);
                        break;
                    case AddressType.BirthNationality:
                        TitleName = Lang.wBirthNationality;
                        LoadData(1);
                        break;
                    case AddressType.PlaceOfIssue:
                        TitleName = Lang.wPlaceOfIssue;
                        LoadData(-1);
                        break;
                    case AddressType.Address:
                        SelectedIndex = 1;
                        IsSelectSimpleAddress = false;
                        IsSelectDetailAddress = true;
                        HasAddressSelection = AddressTempModel.wCountryCode == "CHN";
                        LoadData(-1);
                        break;
                    case AddressType.Province:
                        TitleName = Lang.wProvince;
                        LoadData(1);
                        break;
                    case AddressType.City:
                        TitleName = Lang.wCity;
                        LoadData(2);
                        break;
                    case AddressType.County:
                        TitleName = Lang.wCounty;
                        LoadData(3);
                        break;
                    case AddressType.Street:
                        TitleName = Lang.wStreet;
                        LoadData(4);
                        break;
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError);
            }

            this.RaisePropertyChanged("SelectedIndex");
            this.RaisePropertyChanged("HasAddressSelection");
            base.Preload();

        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.POPUPADDRESS;
            ModuleTitle = "";
            TitleName = "";

            base.Set_ViewModel();
        }
        #endregion

        #region Private Function
        public async void LoadData(int pLevel) {
            try {
                IsBusy = true;
                long refID = long.Parse(AddressTempModel.wRefCode ?? "0");
                List<mCountryDtlModel> _countryDtl = SysInfo.CountryDtlModel.Where(s => (s.wLevel == pLevel || (pLevel == -1 && s.wLevel >= 0))
                                                                                    //&& (s.wCountryCode == AddressTempModel.wCountryCode || AddressTempModel.wCountryCode == "")
                                                                                    && (s.wRefID == refID || refID == 0)).ToList();


                if (_countryDtl != null) {
                    switch (AddressTempModel.AddressType) {
                        case AddressType.Address:
                            ProvinceLst = new List<mCountryDtlModel>(_countryDtl.Where(q => q.wLevel == 1));
                            __provinceTempList = ProvinceLst;

                            __cityTempList = new List<mCountryDtlModel>(_countryDtl.Where(q => q.wLevel == 2));

                            __areaTempList = new List<mCountryDtlModel>(_countryDtl.Where(q => q.wLevel == 3));


                            break;
                        case AddressType.BirthNationality:
                        case AddressType.Province:
                            CountryLst = new List<mCountryDtlModel>(_countryDtl.Where(q => q.wLevel == 1));
                            __countryTempList = CountryLst;
                            break;

                        case AddressType.PlaceOfIssue:
                            CountryLst = new List<mCountryDtlModel>(_countryDtl.Where(q => q.wLevel == 0));
                            CountryLst.AddRange(new List<mCountryDtlModel>(_countryDtl.Where(q => q.wLevel == 1)));
                            __countryTempList = CountryLst;
                            break;

                        default:
                            CountryLst = new List<mCountryDtlModel>(_countryDtl);
                            __countryTempList = CountryLst;
                            break;
                    }
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } catch (Exception _ex) {
                throw _ex;
            } finally {
                IsBusy = false;
            }

        }

        private void OnGetAddressCommand() {
            if (__wPerviousSearchText == wSearchText) {
                return;
            }
            if (!string.IsNullOrEmpty(wSearchText)) {
                if (AddressTempModel.AddressType == AddressType.Address) {
                    switch (SelectedIndex) {
                        case 1:
                            ProvinceLst = __provinceTempList.Where(q => q.wCName.Contains(wSearchText)).ToList();
                            break;
                        case 2:
                            CityLst = __cityTempList.Where(q => q.wCName.Contains(wSearchText)).ToList();
                            break;
                        case 3:
                            AreaLst = __areaTempList.Where(q => q.wCName.Contains(wSearchText)).ToList();
                            break;

                    }
                } else {
                    CountryLst = __countryTempList.Where(q => q.wCName.Contains(wSearchText)).ToList();
                }

                __wPerviousSearchText = wSearchText;
            } else {
                if (AddressTempModel.AddressType == AddressType.Address) {
                    switch (SelectedIndex) {
                        case 1:
                            ProvinceLst = __provinceTempList;
                            break;
                        case 2:
                            CityLst = SelectedProvince == null ? __cityTempList : __cityTempList.Where(q => q.wRefID == SelectedProvince.RowID).ToList();
                            break;
                        case 3:
                            AreaLst = SelectedCity == null ? __areaTempList : __areaTempList.Where(q => q.wRefID == SelectedCity.RowID).ToList();
                            break;
                    }
                } else {
                    CountryLst = __countryTempList;
                }

                __wPerviousSearchText = "";
            }
        }

        private void SelectionChanged(int? pLevel) {
            if (pLevel != null) {
                if (AddressTempModel.AddressType == AddressType.Address) {
                    switch (pLevel) {
                        case 1:
                            if (SelectedProvince != null) {
                                AddressTempModel.wCName = "";
                                wAreaText = "";
                                wCityText = "";
                                SelectedCity = null;
                                SelectedArea = null;
                                wProvinceText = SelectedProvince.wCName;
                                AddressTempModel.wCName += SelectedProvince.wCName;
                                CityLst = __cityTempList.Where(q => q.wRefID == SelectedProvince.RowID).ToList();
                            }
                            break;
                        case 2:
                            if (SelectedCity != null) {
                                if (!String.IsNullOrEmpty(wCityText) && AddressTempModel.wCName.Contains(wCityText)) {
                                    AddressTempModel.wCName = AddressTempModel.wCName.Replace(wCityText, SelectedCity.wCName);
                                } else {
                                    AddressTempModel.wCName += "/" + SelectedCity.wCName;
                                }
                                wCityText = SelectedCity.wCName;
                                AreaLst = __areaTempList.Where(q => q.wRefID == SelectedCity.RowID).ToList();
                            }
                            break;
                        case 3:
                            if (SelectedArea != null) {
                                if (!String.IsNullOrEmpty(wAreaText) && AddressTempModel.wCName.Contains(wAreaText)) {
                                    AddressTempModel.wCName = AddressTempModel.wCName.Replace(wAreaText, SelectedArea.wCName);
                                } else {
                                    AddressTempModel.wCName += "/" + SelectedArea.wCName;
                                }
                                wAreaText = SelectedArea.wCName;

                            }
                            break;

                    }
                } else {
                    AddressTempModel.wCode = SelectedCountry.wCountryCode;
                    AddressTempModel.wCName = SelectedCountry.wCName;

                }


                this.RaisePropertyChanged("IsProvinceExist");
                this.RaisePropertyChanged("IsCityExist");
                this.RaisePropertyChanged("AddressTempModel");
            }
        }

        private void SubmitData() {
            if (AddressTempModel != null) {
                ParamOut = new ModelBase() { bData = AddressTempModel };
                Run_CloseCommand(PopupResultType.Success);
            } else {
                Run_CloseCommand(PopupResultType.Cancel);
            }
        }

        #endregion
    }
}
