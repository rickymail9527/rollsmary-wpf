using CRM.Master.MasterService;
using CRM.Master.Service;
using CRM.Share.Global.Constants;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Net;
using System.Text.RegularExpressions;
using System.Threading;
using System.Windows.Input;
using System.Windows.Media.Imaging;
using System.Xml.Linq;

namespace CRM.Master.ViewModel {
    public class RestaurantSettingDtlViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<RestaurantSettingDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #region PrivateProperty
        private IMasterRepository __repository;
        private GetRestaurantSettings_MasterResult _oldRestaurantSettingResult;
        #endregion

        public RestaurantSettingDtlViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
        }

        private SetRestaurantSettingResult __setRestaurantSettingResultData;
        public SetRestaurantSettingResult SetRestaurantSettingResultData {
            get { return __setRestaurantSettingResultData; }
            set {
                Set(() => SetRestaurantSettingResultData, ref __setRestaurantSettingResultData, value);
            }
        }

        private bool __isActive;
        public bool IsActive {
            get { return __isActive; }
            set {
                Set(() => IsActive, ref __isActive, value);
            }
        }

        private ObservableCollection<Option> _statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this._statusLst; }
            set {
                Set(() => StatusLst, ref _statusLst, value);
            }
        }

        private string __hotelText;
        public string HotelText {
            get {
                return __hotelText;
            }
            set {
                Set(() => HotelText, ref __hotelText, value);
            }
        }
        private string __regionName;
        public string RegionName {
            get { return __regionName; }
            set {
                Set(() => RegionName, ref __regionName, value);
            }
        }
        #region Property
        private ObservableCollection<Option> __levelList;
        public ObservableCollection<Option> LevelList {
            get { return this.__levelList; }
            set {
                Set(() => LevelList, ref __levelList, value);
            }
        }

        private string __createdByName;
        public string CreatedByName {
            get { return this.__createdByName; }
            set {
                Set(() => CreatedByName, ref __createdByName, value);
            }
        }

        private ObservableCollection<Option> __hotelList;
        public ObservableCollection<Option> HotelList {
            get { return this.__hotelList; }
            set {
                Set(() => HotelList, ref __hotelList, value);
            }
        }

        private ObservableCollection<Option> __regionList;
        public ObservableCollection<Option> RegionList {
            get { return this.__regionList; }
            set {
                Set(() => RegionList, ref __regionList, value);
            }
        }

        private Option __selectedRegion;
        public Option SelectedRegion {
            get {
                return __selectedRegion;
            }
            set {
                Set(() => SelectedRegion, ref __selectedRegion, value);
                if (SetRestaurantSettingResultData != null) {
                    SetRestaurantSettingResultData.wRegion = value != null ? value.Key : string.Empty;
                }
            }
        }

        private String __telephone;
        public string Telephone {
            get {
                return __telephone;
            }
            set {
                string _pattern = @"\+{1}([0-9]{1,3})-[0-9]*$\;?";
                string _pattern1 = "^[0-9]*$";
                if (string.IsNullOrEmpty(value) || Regex.IsMatch(value, _pattern) && value.TakeWhile(c => c == '+').Count() == 1) {
                    Set(() => Telephone, ref __telephone, value);
                } else if (string.IsNullOrEmpty(value) || Regex.IsMatch(value, _pattern1)) {
                    CRM.Share.Helper.Utils.SetTelCountryCode(ref value);
                    Set(() => Telephone, ref __telephone, value);
                } else {
                    ShowMessage(DialogType.Warning, Lang.msgErrIncorrectPhoneFormat);
                    Set(() => Telephone, ref __telephone, "");
                }
            }
        }

        #region GoogleMap
        public string Location = string.Empty;
        private BitmapImage _mapImage;
        public BitmapImage MapImage {
            get { return this._mapImage; }
            set {
                Set(() => MapImage, ref _mapImage, value);
                RaisePropertyChanged("MapImage");
            }
        }

        private string __address;
        public string Address {
            get { return this.__address; }
            set {
                Set(() => Address, ref __address, value);
                if (value != null)
                    MapAddressToGoolgeMap();
            }
        }

        private string __mapType;
        public string MapType {
            get { return this.__mapType; }
            set {
                Set(() => MapType, ref __mapType, value);
            }
        }

        private XDocument __geoDoc;
        public XDocument GeoDoc {
            get { return this.__geoDoc; }
            set {
                Set(() => GeoDoc, ref __geoDoc, value);
                RaisePropertyChanged("GeoDoc");
            }
        }

        private ICommand lostFocusCommand;

        public ICommand LostFocusCommand {
            get {
                if (lostFocusCommand == null) {
                    lostFocusCommand = new RelayCommand<object>((param) => this.MapAddressToGoolgeMap(), null);
                }
                return lostFocusCommand;
            }
        }

        private Option __selectedHotel;
        public Option SelectedHotel {
            get { return this.__selectedHotel; }
            set {
                Set(() => SelectedHotel, ref __selectedHotel, value);
                if (SetRestaurantSettingResultData != null) {
                    SetRestaurantSettingResultData.wHotelRid = value != null ? Convert.ToInt64(value.Key) : 0;
                }
            }
        }
        #endregion

        public void NumberValidationTextBox(object sender, TextCompositionEventArgs e) {
            Regex regex = new Regex("[^0-9]+");
            e.Handled = regex.IsMatch(e.Text);
        }

        #endregion

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.RESTAURANTSETTINGDTL;
            ModuleTitle = "RESTAURANTSETTINGDTL";
            TitleName = Lang.txtRESTAURANTSETTINGLST;

            base.Set_ViewModel();
        }

        public override void Preload() {
            //Set_CommandEnable(CommandLst.SaveCommand, true);
            SetRestaurantSettingResultData = new SetRestaurantSettingResult();
            _oldRestaurantSettingResult = new GetRestaurantSettings_MasterResult();
            LoadDropDownData();
            LoadHotelList();
            IsActive = true;
            SetRestaurantSettingResultData.wStatus = Status.Active.ToString();
            if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                //Set_CommandEnable(CommandLst.ResetCommand, true);
                SetRestaurantSettingResultData.wStatus = "A";
                CreatedByName = LoginInfo.wUserId;
                _oldRestaurantSettingResult.wStatus = SetRestaurantSettingResultData.wStatus;

            } else if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                GetRestaurantSettings_MasterResult _result = ParamIn.bData as GetRestaurantSettings_MasterResult;
                _oldRestaurantSettingResult = ParamIn.bData as GetRestaurantSettings_MasterResult;
                if (_result != null) {
                    if (_result.wStatus.Equals(((char)Status.Terminate).ToString())) {
                        IsActive = false;
                        Set_CommandEnable(CommandLst.ResetCommand, false);
                    }
                    SetRestaurantSettingResultData.RowID = _result.RowID;
                    SetRestaurantSettingResultData.wCrtBy = _result.wCrtBy;
                    SetRestaurantSettingResultData.wCrtDt = _result.wCrtDt;
                    SetRestaurantSettingResultData.wCuisine = _result.wCuisine;
                    SetRestaurantSettingResultData.wHotelRid = _result.wHotelRid;
                    if (HotelList != null && HotelList.Count > 0 && SetRestaurantSettingResultData.wHotelRid > 0) {
                        SelectedHotel = HotelList.Where(obj => obj.Key == SetRestaurantSettingResultData.wHotelRid.ToString()).FirstOrDefault();
                    }
                    SetRestaurantSettingResultData.wIsBtm = _result.wIsBtm;
                    SetRestaurantSettingResultData.wIsSign = _result.wIsSign;
                    SetRestaurantSettingResultData.wLevel = _result.wLevel;
                    SetRestaurantSettingResultData.wMenu = _result.wMenu;
                    SetRestaurantSettingResultData.wMinCharge = _result.wMinCharge;
                    SetRestaurantSettingResultData.wName = _result.wName;
                    SetRestaurantSettingResultData.wNoOfSeat = _result.wNoOfSeat;
                    SetRestaurantSettingResultData.wAwards = _result.wAwards;
                    Telephone = _result.wPhone;
                    SetRestaurantSettingResultData.wRegion = _result.wRegion;
                    if (!string.IsNullOrEmpty(SetRestaurantSettingResultData.wRegion) && RegionList != null && RegionList.Count > 0) {
                        SelectedRegion = RegionList.Where(dl => dl.Key == SetRestaurantSettingResultData.wRegion).FirstOrDefault();
                    }
                    SetRestaurantSettingResultData.wSeqNo = _result.wSeqNo;
                    SetRestaurantSettingResultData.wStatus = _result.wStatus;
                    SetRestaurantSettingResultData.wUpdBy = _result.wUpdBy;
                    SetRestaurantSettingResultData.wUpdDt = _result.wUpdDt;
                    SetRestaurantSettingResultData.wWorkHours = _result.wWorkHours;
                    SetRestaurantSettingResultData.wDressRequire = _result.wDressRequire;
                    Address = _result.wAddress;
                    CreatedByName = _result.wCreatedByCName;
                    Set_CommandEnable(CommandLst.ResetCommand, false);
                }

            }

            Set_CommandEnable(CommandLst.DelCommand, this.CanDelete &&
               (string.Equals(SetRestaurantSettingResultData.wStatus.ToString(), "P", StringComparison.OrdinalIgnoreCase) ||
               string.Equals(SetRestaurantSettingResultData.wStatus.ToString(), "A", StringComparison.OrdinalIgnoreCase)));
            base.Preload();
        }

        #region Command
        public override void Run_ResetCommand() {
            base.Run_ResetCommand();
        }

        #region SaveCommand
        public override bool Before_SaveCommand() {
            if (!ValidateBooking()) {
                return false;
            }

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            try {
                bool isNoError = SaveRestaurantSettingResults();
                if (isNoError) {
                    Run_CloseCommand();
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Restaurant Booking Details", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }
        #endregion

        #region CloseCommand
        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                IsDirty = CompareRestaurantSetting();
            }
            bool result = base.Before_CloseCommand();
            if (!result) {
                Run_Base_Command(CommandLst.SaveCommand);
            }
            return result;
        }
        #endregion

        #region DeleteCommand
        public override void Run_DelCommand() {
            try {
                GetRestaurantSettings_MasterResult _result = _oldRestaurantSettingResult;

                SetRestaurantSettingResult _restaurantSettingResult = new SetRestaurantSettingResult();
                _restaurantSettingResult.RowID = _result.RowID;
                _restaurantSettingResult.wIsBtm = _result.wIsBtm;
                _restaurantSettingResult.wIsSign = _result.wIsSign;

                List<SetRestaurantSettingResult> list = new List<SetRestaurantSettingResult>();
                list.Add(_restaurantSettingResult);

                SetRestaurantSettingRt rt = new SetRestaurantSettingRt();
                rt.bIp = LoginInfo.wCurrentIp;
                rt.pLst = list.ToArray();
                rt.bActionType = ActionType.DELETE.ToString().ToCharArray()[0];
                rt.bMainCompNo = LoginInfo.wCompMainNo;
                ParamIn.bActionType = ActionType.DELETE;
                SetRestaurantSettingRp _rp = __repository.SetRestaurantSetting(rt, ParamIn.bActionType);
                if (_rp.msg.Equals("OK")) {
                    base.Run_DelCommand();
                    base.Run_CloseCommand();
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", Lang.typeRESTAURANT_Core, ex.Message));
            }

        }
        #endregion
        #endregion

        #region Private method
        private bool CompareRestaurantSetting() {
            if (Address != _oldRestaurantSettingResult.wAddress)
                return true;
            else if (SetRestaurantSettingResultData.wAwards != _oldRestaurantSettingResult.wAwards)
                return true;
            else if (SetRestaurantSettingResultData.wCuisine != _oldRestaurantSettingResult.wCuisine)
                return true;
            else if (SetRestaurantSettingResultData.wHotelRid != _oldRestaurantSettingResult.wHotelRid)
                return true;
            else if (SetRestaurantSettingResultData.wIsBtm != _oldRestaurantSettingResult.wIsBtm)
                return true;
            else if (SetRestaurantSettingResultData.wIsSign != _oldRestaurantSettingResult.wIsSign)
                return true;
            else if (SetRestaurantSettingResultData.wLevel != _oldRestaurantSettingResult.wLevel)
                return true;
            else if (SetRestaurantSettingResultData.wMenu != _oldRestaurantSettingResult.wMenu)
                return true;
            else if (SetRestaurantSettingResultData.wMinCharge != _oldRestaurantSettingResult.wMinCharge)
                return true;
            else if (SetRestaurantSettingResultData.wName != _oldRestaurantSettingResult.wName)
                return true;
            else if (SetRestaurantSettingResultData.wNoOfSeat != _oldRestaurantSettingResult.wNoOfSeat)
                return true;
            else if (Telephone != _oldRestaurantSettingResult.wPhone)
                return true;
            else if (SetRestaurantSettingResultData.wRegion != _oldRestaurantSettingResult.wRegion)
                return true;
            else if (SetRestaurantSettingResultData.wSeqNo != _oldRestaurantSettingResult.wSeqNo)
                return true;
            else if (SetRestaurantSettingResultData.wStatus != _oldRestaurantSettingResult.wStatus)
                return true;
            else if (SetRestaurantSettingResultData.wWorkHours != _oldRestaurantSettingResult.wWorkHours)
                return true;

            return false;
        }
        private bool SaveRestaurantSettingResults() {
            try {
                List<SetRestaurantSettingResult> list = new List<SetRestaurantSettingResult>();
                SetRestaurantSettingResultData.wPhone = Telephone;
                SetRestaurantSettingResultData.wUpdBy = base.UpdateUserRid.GetValueOrDefault(0);
                SetRestaurantSettingResultData.wUpdDt = DateTime.Now;
                SetRestaurantSettingResultData.wCrtBy = base.UpdateUserRid.GetValueOrDefault(0);
                SetRestaurantSettingResultData.wCrtDt = DateTime.Now;
                list.Add(SetRestaurantSettingResultData);

                SetRestaurantSettingRt rt = new SetRestaurantSettingRt();
                rt.bIp = LoginInfo.wCurrentIp;
                rt.pLst = list.ToArray();
                rt.bActionType = ParamIn.bActionType.ToString().ToCharArray()[0];
                rt.bMainCompNo = LoginInfo.wCompMainNo;
                SetRestaurantSettingRp _rp = __repository.SetRestaurantSetting(rt, ParamIn.bActionType);
                if (_rp.msg == "OK") {
                    Run_CloseCommand();
                } else {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.typeRESTAURANT_Core, ParamIn.bActionType.ToString(), _rp.msg));
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.typeRESTAURANT_Core, ParamIn.bActionType.ToString(), ex.Message));
            }
            return true;
        }

        private bool ValidateBooking() {
            //地區
            if (SelectedRegion == null) {
                if (!string.IsNullOrWhiteSpace(RegionName) && RegionList != null && RegionList.Count > 0) {
                    if (RegionList.Where(obj => obj.Title == RegionName).ToList().Count == 0) {
                        RegionName = string.Empty;
                        ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wRegion)));
                        return false;
                    } else {
                        SelectedRegion = RegionList.Where(dl => dl.Title == RegionName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(RegionName) && (RegionList == null || RegionList.Count == 0)) {
                    RegionName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wRegion)));
                    return false;
                }
            }
            //酒店
            if (SelectedHotel == null) {
                if (!string.IsNullOrWhiteSpace(HotelText) && HotelList != null && HotelList.Count > 0) {
                    if (HotelList.Where(obj => obj.Title == HotelText).ToList().Count == 0) {
                        HotelText = string.Empty;
                        ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wHotel)));
                        return false;
                    } else {
                        SelectedHotel = HotelList.Where(dl => dl.Title == HotelText).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(HotelText) && (HotelList == null || HotelList.Count == 0)) {
                    HotelText = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wHotel)));
                    return false;
                }
            }
            if (string.IsNullOrEmpty(SetRestaurantSettingResultData.wName) || SetRestaurantSettingResultData.wName.Trim() == "") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wRestaurant, " " + Lang.wName)));
                return false;
            } else if (string.IsNullOrEmpty(SetRestaurantSettingResultData.wRegion) || SetRestaurantSettingResultData.wRegion.Trim() == "") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wRestaurant, " " + Lang.wRegion)));
                return false;
            }

            SetSettingRestaurantDatailObject();
            return true;
        }

        private void LoadDropDownData() {
            LevelList = Helper.Utils.GetLookupList("RESTAURANT_LEVEL");
            RegionList = Helper.Utils.GetLookupList("REGION");
            StatusLst = Helper.Utils.GetLookupList("COMMON_STATUS");
        }

        private void SetSettingRestaurantDatailObject() {
            SetRestaurantSettingResultData.wAddress = Address != null ? Address : string.Empty;
            SetRestaurantSettingResultData.wCuisine = SetRestaurantSettingResultData.wCuisine != null ? SetRestaurantSettingResultData.wCuisine : string.Empty;
            SetRestaurantSettingResultData.wLevel = SetRestaurantSettingResultData.wLevel != null ? SetRestaurantSettingResultData.wLevel : string.Empty;
            SetRestaurantSettingResultData.wMenu = SetRestaurantSettingResultData.wMenu != null ? SetRestaurantSettingResultData.wMenu : string.Empty;
            SetRestaurantSettingResultData.wRegion = SetRestaurantSettingResultData.wRegion != null ? SetRestaurantSettingResultData.wRegion : string.Empty;
            SetRestaurantSettingResultData.wStatus = SetRestaurantSettingResultData.wStatus != null ? SetRestaurantSettingResultData.wStatus : string.Empty;
            SetRestaurantSettingResultData.wWorkHours = SetRestaurantSettingResultData.wWorkHours != null ? SetRestaurantSettingResultData.wWorkHours : string.Empty;
            SetRestaurantSettingResultData.wUpdBy = base.UpdateUserRid ?? 0;
            SetRestaurantSettingResultData.wUpdDt = DateTime.Now;
            if (SetRestaurantSettingResultData.wAwards == null) {
                SetRestaurantSettingResultData.wAwards = string.Empty;
            }
            if (SetRestaurantSettingResultData.wIsBtm == '\0') {
                SetRestaurantSettingResultData.wIsBtm = 'N';
            }
            if (SetRestaurantSettingResultData.wIsSign == '\0') {
                SetRestaurantSettingResultData.wIsSign = 'N';
            }
            if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                SetRestaurantSettingResultData.wCrtBy = base.UpdateUserRid ?? 0;
                SetRestaurantSettingResultData.wCrtDt = DateTime.Now;
                SetRestaurantSettingResultData.wStatus = "A";
            }
        }

        private void LoadHotelList() {

            ObservableCollection<Option> _hotelList = new ObservableCollection<Option>();
            GetHotelRt _rt = new GetHotelRt() {
                pStatus = ' ',
                bLangCd = LoginInfo.wUsrSysLang,
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bIp = LoginInfo.wCurrentIp
            };
            GetHotelRp _rp = __repository.GetHotel(_rt);

            _hotelList.Add(new Option { Title = string.Empty, Key = " " });
            if (_rp.msg.Equals("OK") && _rp.wRecordCount > 0) {

                foreach (GetHotel_MasterResult result in _rp.wLst)
                    _hotelList.Add(new Option { Title = result.wHotelCode + " - " + result.wName, Key = result.RowID.ToString(), IsEnabled = result.wStatus == 'A' });
            }
            HotelList = new ObservableCollection<Option>(from i in _hotelList orderby i.Title select i);
        }

        #endregion

        #region Google map
        public void MapAddressToGoolgeMap() {
            if ((Address != string.Empty) && Address != null) {
                Location = Address.Replace(" ", "+");
                //zoom = 15;
                MapType = "roadmap";
                Thread geoThread = new Thread(GetGeocodeData);
                geoThread.Start();
                ShowMapImage();
                geoThread.Abort();
            }
        }

        private void GetGeocodeData() {
            string geocodeURL = "http://maps.googleapis.com/maps/api/" + "geocode/xml?address=" + Location + "&sensor=false";
            try {
                GeoDoc = XDocument.Load(geocodeURL);
            } catch (WebException ex) {
                //this.Dispatcher.BeginInvoke(new ThreadStart(HideProgressBar), DispatcherPriority.Normal, null);
                //MessageBox.Show("Ensure that internet connection is available.", "Map App", MessageBoxButton.OK, MessageBoxImage.Error);
                return;
            }

            //this.Dispatcher.BeginInvoke(new ThreadStart(ShowGeocodeData), DispatcherPriority.Normal, null);
        }

        private void ShowMapImage() {
            BitmapImage bmpImage = new BitmapImage();
            //string mapURL = "http://maps.googleapis.com/maps/api/staticmap?" + "size=500x400&markers=size:mid%7Ccolor:red%7C" + Address + "&zoom=" + zoom + "&maptype=" + MapType + "&sensor=false";
            string mapURL = "http://maps.googleapis.com/maps/api/staticmap?" + "size=500x400&markers=size:mid%7Ccolor:red%7C" + Location + "&maptype=" + MapType + "&sensor=false";
            bmpImage.BeginInit();
            bmpImage.UriSource = new Uri(mapURL);
            bmpImage.EndInit();

            MapImage = bmpImage;
        }

        private void ShowGeocodeData() {
            string responseStatus = GeoDoc.Element("status").Value;
            if (responseStatus == "OK") {
                string formattedaddress = GeoDoc.Element("formatted_address").Value;
                string latitude = GeoDoc.Element("lat").Value;
                string longitude = GeoDoc.Element("lng").Value;
                string locationType = GeoDoc.Element("location_type").Value;

                //AddressTxtBlck.Text = formattedaddress;
                //LatitudeTxtBlck.Text = latitude;
                //LongitudeTxtBlck.Text = longitude;

                switch (locationType) {
                    case "APPROXIMATE":
                        //AccuracyTxtBlck.Text = "Approximate";
                        break;
                    case "ROOFTOP":
                        //AccuracyTxtBlck.Text = "Precise";
                        break;
                    default:
                        //AccuracyTxtBlck.Text = "Approximate";
                        break;
                }

                //lat = Double.Parse(latitude);
                //lng = Double.Parse(longitude);

            }
        }

        private void MoveUp() {
            // Default zoom is 15 and at this level changing
            // the center point is done by 0.003 degrees. 
            // Shifting the center point is done by higher values
            // at zoom levels less than 15.
            double diff = 0;
            double shift = 0;
            // Use 88 to avoid values beyond 90 degrees of lat.
            //if ((lat < 88)) {
            //    if ((zoom == 15)) {
            //        lat += 0.003;
            //    } else if ((zoom > 15)) {
            //        diff = zoom - 15;
            //        shift = ((15 - diff) * 0.003) / 15;
            //        lat += shift;
            //    } else {
            //        diff = 15 - zoom;
            //        shift = ((15 + diff) * 0.003) / 15;
            //        lat += shift;
            //    }
            //    ShowMapUsingLatLng();
            //} else {
            //    lat = 90;
            //}
        }
        #endregion
    }
}
