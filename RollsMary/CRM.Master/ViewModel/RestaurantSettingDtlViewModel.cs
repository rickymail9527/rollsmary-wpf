using CRM.Master.MasterService;
using CRM.Master.Service;
using CRM.Share.Global.OptionLst;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Text.RegularExpressions;
using System.Threading.Tasks;
using System.Windows.Media.Imaging;

namespace CRM.Master.ViewModel {
    public class RestaurantSettingDtlViewModel : ViewModelBase {
        #region CLEANUP
        public override void Cleanup() {
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<RestaurantSettingDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region FIELDS
        private IMasterRepository __repository;
        #endregion

        #region PROPERTY
        private GetRestaurantLstResult __oldRestaurantResult = new GetRestaurantLstResult { wStatus = "A" };
        private SetRestaurantResult __restaurantResult;
        public SetRestaurantResult RestaurantResult {
            get { return __restaurantResult ?? (__restaurantResult = new SetRestaurantResult { wStatus = "A" }); }
            set { Set(() => RestaurantResult, ref __restaurantResult, value); }
        }

        private ObservableCollection<Option> __hotelLst;
        public ObservableCollection<Option> HotelLst {
            get { return __hotelLst; }
            set { Set(() => HotelLst, ref __hotelLst, value); }
        }

        private ObservableCollection<Option> __regionLst;
        public ObservableCollection<Option> RegionLst {
            get { return __regionLst; }
            set { Set(() => RegionLst, ref __regionLst, value); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return __statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }

        private Option __selectedHotel;
        public Option SelectedHotel {
            get { return __selectedHotel; }
            set {
                Set(() => SelectedHotel, ref __selectedHotel, value);
                RestaurantResult.wHotelRid = (value?.Key).TryParse<long>();
            }
        }

        private string __hotelName;
        public string HotelName {
            get { return __hotelName; }
            set { Set(() => HotelName, ref __hotelName, value); }
        }

        private Option __selectedRegion;
        public Option SelectedRegion {
            get { return __selectedRegion; }
            set {
                Set(() => SelectedRegion, ref __selectedRegion, value);
                RestaurantResult.wRegion = (value?.Key).IsNull(string.Empty);
            }
        }

        private string __regionName;
        public string RegionName {
            get { return __regionName; }
            set { Set(() => RegionName, ref __regionName, value); }
        }

        private string __telephone;
        public string Telephone {
            get { return __telephone; }
            set {
                string _pattern = @"\+{1}([0-9]{1,3})-[0-9]*$\;?";
                string _pattern1 = "^[0-9]*$";
                if (string.IsNullOrWhiteSpace(value) || (Regex.IsMatch(value, _pattern) && value.Count(ch => ch == '+') == 1)) {
                    Set(() => Telephone, ref __telephone, value);
                } else if (Regex.IsMatch(value, _pattern1)) {
                    CRM.Share.Helper.Utils.SetTelCountryCode(ref value);
                    Set(() => Telephone, ref __telephone, value);
                } else {
                    ShowMessage(DialogType.Warning, Lang.msgErrIncorrectPhoneFormat);
                    Set(() => Telephone, ref __telephone, string.Empty);
                }
            }
        }

        private BitmapImage __mapImage;
        public BitmapImage MapImage {
            get { return __mapImage; }
            set { Set(() => MapImage, ref __mapImage, value); }
        }

        private string __address;
        public string Address {
            get { return __address; }
            set {
                if (Set(() => Address, ref __address, value) && !string.IsNullOrWhiteSpace(value)) {
                    MapAddressToGoolgeMap(value);
                }
            }
        }

        private string __createdByName = LoginInfo.wUserId;
        public string CreatedByName {
            get { return __createdByName; }
            set { Set(() => CreatedByName, ref __createdByName, value); }
        }

        private bool __isActive = true;
        public bool IsActive {
            get { return __isActive; }
            set { Set(() => IsActive, ref __isActive, value); }
        }
        #endregion

        #region CONSTRUCTOR
        public RestaurantSettingDtlViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.RESTAURANTSETTINGDTL;
            ModuleTitle = "RESTAURANTSETTINGDTL";
            TitleName = Lang.txtRESTAURANTSETTINGLST;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            Set_CommandEnable(CommandLst.ResetCommand, false);

            this.OnLoaded();
        }

        private async void OnLoaded() {
            await this.LoadDropDownData();

            if (ParamIn.bActionType == ActionType.UPDATE) {
                __oldRestaurantResult = ParamIn.bData as GetRestaurantLstResult;

                if (__oldRestaurantResult != null) {
                    RestaurantResult.RowID = __oldRestaurantResult.RowID;
                    RestaurantResult.wCuisine = __oldRestaurantResult.wCuisine;
                    RestaurantResult.wHotelRid = __oldRestaurantResult.wHotelRid;
                    RestaurantResult.wIsBtm = __oldRestaurantResult.wIsBtm;
                    RestaurantResult.wIsSign = __oldRestaurantResult.wIsSign;
                    RestaurantResult.wLevel = __oldRestaurantResult.wLevel;
                    RestaurantResult.wMenu = __oldRestaurantResult.wMenu;
                    RestaurantResult.wMinCharge = __oldRestaurantResult.wMinCharge;
                    RestaurantResult.wName = __oldRestaurantResult.wName;
                    RestaurantResult.wNoOfSeat = __oldRestaurantResult.wNoOfSeat;
                    RestaurantResult.wAwards = __oldRestaurantResult.wAwards;
                    RestaurantResult.wRegion = __oldRestaurantResult.wRegion;
                    RestaurantResult.wWorkHours = __oldRestaurantResult.wWorkHours;
                    RestaurantResult.wDressRequire = __oldRestaurantResult.wDressRequire;
                    RestaurantResult.wSeqNo = __oldRestaurantResult.wSeqNo;
                    RestaurantResult.wStatus = __oldRestaurantResult.wStatus;
                    RestaurantResult.wCrtDt = __oldRestaurantResult.wCrtDt;
                    RestaurantResult.wCrtBy = __oldRestaurantResult.wCrtBy;
                    RestaurantResult.wUpdDt = __oldRestaurantResult.wUpdDt;
                    RestaurantResult.wUpdBy = __oldRestaurantResult.wUpdBy;

                    Address = __oldRestaurantResult.wAddress;
                    Telephone = __oldRestaurantResult.wPhone;
                    CreatedByName = __oldRestaurantResult.wCreatedByCName;

                    SelectedHotel = HotelLst?.FirstOrDefault(item => item.Key == RestaurantResult.wHotelRid?.ToString());
                    SelectedRegion = RegionLst?.FirstOrDefault(item => item.Key == RestaurantResult.wRegion);

                    this.IsActive = RestaurantResult.wStatus == "A";

                    if (!this.IsActive) {
                        Set_CommandEnable(CommandLst.SaveCommand, false);
                    }
                }
            }

            base.Preload();
        }
        #endregion

        #region SaveCommand
        public override bool Before_SaveCommand() {
            //地區
            if (SelectedRegion == null && !string.IsNullOrWhiteSpace(RegionName)) {
                SelectedRegion = RegionLst?.FirstOrDefault(item => item.Title == RegionName);
                if (SelectedRegion == null) {
                    RegionName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wRegion)));
                    return false;
                }
            }

            //酒店
            if (SelectedHotel == null && !string.IsNullOrWhiteSpace(HotelName)) {
                SelectedHotel = HotelLst.FirstOrDefault(item => item.Title == HotelName);
                if (SelectedHotel == null) {
                    HotelName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wHotel)));
                    return false;
                }
            }

            if (string.IsNullOrWhiteSpace(RestaurantResult.wName)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wRestaurant, " " + Lang.wName)));
                return false;
            }
            if (string.IsNullOrWhiteSpace(RestaurantResult.wRegion)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wRestaurant, " " + Lang.wRegion)));
                return false;
            }

            return base.Before_SaveCommand();
        }

        public override async void Run_SaveCommand() {
            if (!this.IsBusy) {
                try {
                    var pUpdBy = base.UpdateUserRid ?? 0;
                    // 如果沒有經手人，拋出異常
                    if (pUpdBy <= 0)
                        throw new ArgumentException(Lang.global_msgMissActionCode);

                    this.IsBusy = true;

                    var _rt = new SetRestaurantRt {
                        bActionType = ParamIn.bActionType.ToString()[0],
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bIp = LoginInfo.wCurrentIp
                    };
                    _rt.pLst = new[] {
                        new SetRestaurantResult{
                            RowID = RestaurantResult.RowID,
                            wDressRequire = RestaurantResult.wDressRequire,
                            wHotelRid = RestaurantResult.wHotelRid,
                            wMinCharge = RestaurantResult.wMinCharge,
                            wName = RestaurantResult.wName.IsNull(string.Empty),
                            wNoOfSeat = RestaurantResult.wNoOfSeat,
                            wAddress = Address.IsNull(string.Empty),
                            wPhone = Telephone.IsNull(string.Empty),
                            wCuisine = RestaurantResult.wCuisine.IsNull(string.Empty),
                            wLevel = RestaurantResult.wLevel.IsNull(string.Empty),
                            wMenu = RestaurantResult.wMenu.IsNull(string.Empty),
                            wRegion = RestaurantResult.wRegion.IsNull(string.Empty),
                            wWorkHours = RestaurantResult.wWorkHours.IsNull(string.Empty),
                            wAwards = RestaurantResult.wAwards.IsNull(string.Empty),
                            wIsBtm = RestaurantResult.wIsBtm == 'Y' ? 'Y' : 'N',
                            wIsSign = RestaurantResult.wIsSign == 'Y' ? 'Y' :'N',
                            wSeqNo = RestaurantResult.wSeqNo,
                            wStatus = RestaurantResult.wStatus.IsNull(string.Empty),
                            wUpdBy = pUpdBy
                        }
                    };

                    var _rp = await Task.Run(() => __repository.SetRestaurant(_rt, ParamIn.bActionType));
                    if (_rp.msg == "OK") {
                        ShowMessage(DialogType.Information, string.Format("{0} {1} - {2}", Lang.typeRESTAURANT_Core, ParamIn.bActionType.ToString(), Lang.global_msgSuccess));

                        Run_CloseCommand();
                    } else {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.typeRESTAURANT_Core, ParamIn.bActionType.ToString(), _rp.msg));
                    }
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.typeRESTAURANT_Core, ParamIn.bActionType.ToString(), e.Message));
                } finally {
                    IsBusy = false;
                }
            }
        }

        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                IsDirty = CompareRestaurantDtl();
            }

            bool result = base.Before_CloseCommand();

            if (!result) {
                Run_Base_Command(CommandLst.SaveCommand);
            }

            return result;
        }
        #endregion

        #region PRIVATE FUNCTION
        private async Task LoadDropDownData() {
            try {
                ObservableCollection<Option> _hotelLst = null;
                ObservableCollection<Option> _regionLst = null;
                ObservableCollection<Option> _statusLst = null;

                await Task.Run(() => {
                    Parallel.Invoke(
                        () => _hotelLst = this.LoadHotelLst(),
                        () => _regionLst = LookupLst.Get("REGION"),
                        () => _statusLst = LookupLst.Get("COMMON_STATUS"));
                });

                HotelLst = _hotelLst;
                RegionLst = _regionLst;
                StatusLst = _statusLst;
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.typeRESTAURANT_Core, ParamIn.bActionType.ToString(), e.Message));
            }
        }

        private ObservableCollection<Option> LoadHotelLst() {
            var _rt = new GetHotelLstRt() {
                pStatus = ' ',
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = __repository.GetHotelLst(_rt);
            var _lst = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = string.Empty } };
            _lst.AddRange(_rp?.wLst?.Select(result => new Option { Title = result.wHotelCode + " - " + result.wName, Key = result.RowID.ToString(), IsEnabled = result.wStatus == 'A' }).OrderBy(item => item.Title));

            return _lst;
        }

        private bool CompareRestaurantDtl() {
            if (Address != __oldRestaurantResult.wAddress)
                return true;
            else if (RestaurantResult.wAwards != __oldRestaurantResult.wAwards)
                return true;
            else if (RestaurantResult.wCuisine != __oldRestaurantResult.wCuisine)
                return true;
            else if (RestaurantResult.wHotelRid != __oldRestaurantResult.wHotelRid)
                return true;
            else if (RestaurantResult.wIsBtm != __oldRestaurantResult.wIsBtm)
                return true;
            else if (RestaurantResult.wIsSign != __oldRestaurantResult.wIsSign)
                return true;
            else if (RestaurantResult.wLevel != __oldRestaurantResult.wLevel)
                return true;
            else if (RestaurantResult.wMenu != __oldRestaurantResult.wMenu)
                return true;
            else if (RestaurantResult.wMinCharge != __oldRestaurantResult.wMinCharge)
                return true;
            else if (RestaurantResult.wName != __oldRestaurantResult.wName)
                return true;
            else if (RestaurantResult.wNoOfSeat != __oldRestaurantResult.wNoOfSeat)
                return true;
            else if (Telephone != __oldRestaurantResult.wPhone)
                return true;
            else if (RestaurantResult.wRegion != __oldRestaurantResult.wRegion)
                return true;
            else if (RestaurantResult.wSeqNo != __oldRestaurantResult.wSeqNo)
                return true;
            else if (RestaurantResult.wStatus != __oldRestaurantResult.wStatus)
                return true;
            else if (RestaurantResult.wWorkHours != __oldRestaurantResult.wWorkHours)
                return true;

            return false;
        }
        #endregion

        #region Google map
        private void MapAddressToGoolgeMap(string address) {
            if (!string.IsNullOrWhiteSpace(address)) {
                ShowMapImage(address.Replace(" ", "+"), "roadmap");
            }
        }

        private void ShowMapImage(string ocation, string maptype) {
            BitmapImage bmpImage = new BitmapImage();
            //string mapURL = "http://maps.googleapis.com/maps/api/staticmap?" + "size=500x400&markers=size:mid%7Ccolor:red%7C" + Address + "&zoom=" + zoom + "&maptype=" + MapType + "&sensor=false";
            string mapURL = "http://maps.googleapis.com/maps/api/staticmap?" + "size=500x400&markers=size:mid%7Ccolor:red%7C" + ocation + "&maptype=" + maptype + "&sensor=false";
            bmpImage.BeginInit();
            bmpImage.UriSource = new Uri(mapURL);
            bmpImage.EndInit();

            MapImage = bmpImage;
        }
        #endregion
    }
}
