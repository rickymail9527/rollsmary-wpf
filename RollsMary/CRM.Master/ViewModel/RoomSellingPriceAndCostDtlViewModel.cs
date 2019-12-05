using CRM.Master.MasterService;
using CRM.Master.Service;
using CRM.Share.ViewModel;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;

namespace CRM.Master.ViewModel {
    public class RoomSellingPriceAndCostDtlViewModel : ViewModelBase {
        #region CLEANUP
        public override void Cleanup() {
            if (__ucUpdatedByVM != null) {
                __ucUpdatedByVM.Cleanup();
            }

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<RoomSellingPriceAndCostDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region PRIVATE FIELDS
        private IMasterRepository __repository;
        #endregion

        #region Property
        private UcUpdatedbyViewModel __ucUpdatedByVM;
        public UcUpdatedbyViewModel UcUpdatedByVM {
            get { return __ucUpdatedByVM ?? (__ucUpdatedByVM = new UcUpdatedbyViewModel()); }
        }

        private GetHotelRoomPricingResult __oldHotelRoomPricingResult = new GetHotelRoomPricingResult();
        private GetHotelRoomPricingResult __hotelRoomPricingResult;
        public GetHotelRoomPricingResult HotelRoomPricingResult {
            get { return __hotelRoomPricingResult ?? (__hotelRoomPricingResult = new GetHotelRoomPricingResult { wStatus = 'A' }); }
            set { Set(() => HotelRoomPricingResult, ref __hotelRoomPricingResult, value); }
        }

        private ObservableCollection<Option> __currencyLst;
        public ObservableCollection<Option> CurrencyLst {
            get { return __currencyLst; }
            set { Set(() => CurrencyLst, ref __currencyLst, value); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return __statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }

        private ObservableCollection<Option> __hotelLst;
        public ObservableCollection<Option> HotelLst {
            get { return __hotelLst; }
            set { Set(() => HotelLst, ref __hotelLst, value); }
        }

        private ObservableCollection<Option> __allRoomLst;
        public ObservableCollection<Option> AllRoomlst {
            get { return __allRoomLst; }
            set { Set(() => AllRoomlst, ref __allRoomLst, value); }
        }

        private ObservableCollection<Option> __roomLst;
        public ObservableCollection<Option> RoomLst {
            get { return __roomLst; }
            set { Set(() => RoomLst, ref __roomLst, value); }
        }

        private Option __selectedHotel;
        public Option SelectedHotel {
            get { return __selectedHotel; }
            set {
                Set(() => SelectedHotel, ref __selectedHotel, value);
                HotelRID = (value?.Key).TryParse<long>();
            }
        }

        private long __hotelRID;
        public long HotelRID {
            get { return __hotelRID; }
            set {
                Set(() => HotelRID, ref __hotelRID, value);
                LoadHotelRoomDropDown(value);
            }
        }

        private string __hotelName;
        public string HotelName {
            get { return __hotelName; }
            set { Set(() => HotelName, ref __hotelName, value); }
        }

        private Option __selectedHotelRoom;
        public Option SelectedHotelRoom {
            get { return __selectedHotelRoom; }
            set {
                Set(() => SelectedHotelRoom, ref __selectedHotelRoom, value);
                RoomRID = (value?.Key).TryParse<long>(0);
            }
        }

        private long __roomRID;
        public long RoomRID {
            get { return __roomRID; }
            set { Set(() => RoomRID, ref __roomRID, value); }
        }

        private string __roomName;
        public string RoomName {
            get { return __roomName; }
            set { Set(() => RoomName, ref __roomName, value); }
        }

        private DateTime? __wStartDate = DateTime.Now;
        public DateTime? wStartDate {
            get { return __wStartDate; }
            set { Set(() => wStartDate, ref __wStartDate, value); }
        }

        private DateTime? __wEndDate = DateTime.Now;
        public DateTime? wEndDate {
            get { return __wEndDate; }
            set { Set(() => wEndDate, ref __wEndDate, value); }
        }

        private bool __wIsSPeriod;
        public bool wIsSPeriod {
            get { return __wIsSPeriod; }
            set { Set(() => wIsSPeriod, ref __wIsSPeriod, value); }
        }

        private bool __isEditEnable = true;
        public bool IsEditEnable {
            get { return __isEditEnable; }
            set { Set(() => IsEditEnable, ref __isEditEnable, value); }
        }

        private bool __isEnableRoom;
        public bool IsEnableRoom {
            get { return __isEnableRoom; }
            set { Set(() => IsEnableRoom, ref __isEnableRoom, value); }
        }

        private bool __isActive = true;
        public bool IsActive {
            get { return __isActive; }
            set { Set(() => IsActive, ref __isActive, value); }
        }
        #endregion

        #region CONSTRUCTOR
        public RoomSellingPriceAndCostDtlViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.ROOMSELLINGPRICEANDCOSTDTL;
            ModuleTitle = "ROOMSELLINGPRICEANDCOSTDTL";
            TitleName = Lang.typeROOMSELLINGPRICEANDCOSTDTL_Core;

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
            this.IsBusy = true;

            await this.LoadDropDownData();

            if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                var _lst = ParamIn.bData as ObservableCollection<GetHotelRoomPricingResult>;
                HotelRoomPricingResult.wSeqNo = _lst?.Count > 0 ? _lst.Max(item => item.wSeqNo) + 1 : 1;
                HotelRoomPricingResult.wCurrCode = "HKD";
                HotelRoomPricingResult.wStatus = 'A';
                HotelRoomPricingResult.wIsSpecialDate = 'N';

                __oldHotelRoomPricingResult = new GetHotelRoomPricingResult();
                __oldHotelRoomPricingResult.wCurrCode = HotelRoomPricingResult.wCurrCode;
                __oldHotelRoomPricingResult.wStatus = HotelRoomPricingResult.wStatus;
                __oldHotelRoomPricingResult.wSeqNo = HotelRoomPricingResult.wSeqNo;
                __oldHotelRoomPricingResult.wIsSpecialDate = HotelRoomPricingResult.wIsSpecialDate;
            } else if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                IsEditEnable = false;

                var _hotelRoomPricingResult = __oldHotelRoomPricingResult = ParamIn.bData as GetHotelRoomPricingResult;

                if (_hotelRoomPricingResult != null) {
                    HotelRoomPricingResult.RowID = _hotelRoomPricingResult.RowID;
                    HotelRoomPricingResult.wCrtBy = _hotelRoomPricingResult.wCrtBy;
                    HotelRoomPricingResult.wCrtDt = _hotelRoomPricingResult.wCrtDt;
                    HotelRoomPricingResult.wCurrCode = _hotelRoomPricingResult.wCurrCode;
                    HotelRoomPricingResult.wHotelName = _hotelRoomPricingResult.wHotelName;
                    HotelRoomPricingResult.wMonBreakfastPrice = _hotelRoomPricingResult.wMonBreakfastPrice;
                    HotelRoomPricingResult.wMonRoomCost = _hotelRoomPricingResult.wMonRoomCost;
                    HotelRoomPricingResult.wMonRoomPrice = _hotelRoomPricingResult.wMonRoomPrice;
                    HotelRoomPricingResult.wMonExtraBedPrice = _hotelRoomPricingResult.wMonExtraBedPrice;
                    HotelRoomPricingResult.wTueBreakfastPrice = _hotelRoomPricingResult.wTueBreakfastPrice;
                    HotelRoomPricingResult.wTueRoomCost = _hotelRoomPricingResult.wTueRoomCost;
                    HotelRoomPricingResult.wTueRoomPrice = _hotelRoomPricingResult.wTueRoomPrice;
                    HotelRoomPricingResult.wTueExtraBedPrice = _hotelRoomPricingResult.wTueExtraBedPrice;
                    HotelRoomPricingResult.wWedBreakfastPrice = _hotelRoomPricingResult.wWedBreakfastPrice;
                    HotelRoomPricingResult.wWedRoomCost = _hotelRoomPricingResult.wWedRoomCost;
                    HotelRoomPricingResult.wWedRoomPrice = _hotelRoomPricingResult.wWedRoomPrice;
                    HotelRoomPricingResult.wWedExtraBedPrice = _hotelRoomPricingResult.wWedExtraBedPrice;
                    HotelRoomPricingResult.wThuBreakfastPrice = _hotelRoomPricingResult.wThuBreakfastPrice;
                    HotelRoomPricingResult.wThuRoomCost = _hotelRoomPricingResult.wThuRoomCost;
                    HotelRoomPricingResult.wThuRoomPrice = _hotelRoomPricingResult.wThuRoomPrice;
                    HotelRoomPricingResult.wThuExtraBedPrice = _hotelRoomPricingResult.wThuExtraBedPrice;
                    HotelRoomPricingResult.wFriBreakfastPrice = _hotelRoomPricingResult.wFriBreakfastPrice;
                    HotelRoomPricingResult.wFriRoomCost = _hotelRoomPricingResult.wFriRoomCost;
                    HotelRoomPricingResult.wFriRoomPrice = _hotelRoomPricingResult.wFriRoomPrice;
                    HotelRoomPricingResult.wFriExtraBedPrice = _hotelRoomPricingResult.wFriExtraBedPrice;
                    HotelRoomPricingResult.wSatBreakfastPrice = _hotelRoomPricingResult.wSatBreakfastPrice;
                    HotelRoomPricingResult.wSatRoomCost = _hotelRoomPricingResult.wSatRoomCost;
                    HotelRoomPricingResult.wSatRoomPrice = _hotelRoomPricingResult.wSatRoomPrice;
                    HotelRoomPricingResult.wSatExtraBedPrice = _hotelRoomPricingResult.wSatExtraBedPrice;
                    HotelRoomPricingResult.wSunBreakfastPrice = _hotelRoomPricingResult.wSunBreakfastPrice;
                    HotelRoomPricingResult.wSunRoomCost = _hotelRoomPricingResult.wSunRoomCost;
                    HotelRoomPricingResult.wSunRoomPrice = _hotelRoomPricingResult.wSunRoomPrice;
                    HotelRoomPricingResult.wSunExtraBedPrice = _hotelRoomPricingResult.wSunExtraBedPrice;
                    HotelRoomPricingResult.wHotelName = _hotelRoomPricingResult.wHotelName;
                    HotelRoomPricingResult.wRecordCount = _hotelRoomPricingResult.wRecordCount;
                    HotelRoomPricingResult.wSeqNo = _hotelRoomPricingResult.wSeqNo;
                    HotelRoomPricingResult.wStatus = _hotelRoomPricingResult.wStatus;
                    HotelRoomPricingResult.wUpdBy = _hotelRoomPricingResult.wUpdBy;
                    HotelRoomPricingResult.wUpdDt = _hotelRoomPricingResult.wUpdDt;

                    IsActive = _hotelRoomPricingResult.wStatus == 'A';
                    HotelRID = _hotelRoomPricingResult.wHotelRid;
                    RoomRID = _hotelRoomPricingResult.wHotelRoomRid;
                    wStartDate = _hotelRoomPricingResult.wStartDt;
                    wEndDate = _hotelRoomPricingResult.wEndDt;
                    wIsSPeriod = _hotelRoomPricingResult.wIsSpecialDate == 'Y';
                    TitleName = string.Format("{0} - {1} - {2}", HotelRoomPricingResult.wHotelName, HotelRoomPricingResult.wHotelRoomName, ((DateTime)wStartDate).ToShortDateString());

                    UcUpdatedByVM.wUpdByCName = _hotelRoomPricingResult.wUpdByCName;
                    UcUpdatedByVM.wUpdDt = _hotelRoomPricingResult.wUpdDt;
                    UcUpdatedByVM.wCreateDate = _hotelRoomPricingResult.wCrtDt;
                    UcUpdatedByVM.wCreatedByCName = _hotelRoomPricingResult.wCreatedByCName;
                    UcUpdatedByVM.IsShow = true;
                }
            }

            if (HotelLst?.Count > 0 && HotelRID > 0)
                SelectedHotel = HotelLst.FirstOrDefault(item => item.Key == HotelRID.ToString());

            this.IsBusy = false;
        }

        public override bool Before_CloseCommand() {
            IsDirty = IsDirty || CompareRoomSellingPriceAndCost();

            bool result = base.Before_CloseCommand();
            if (!result)
                Run_Base_Command(CommandLst.SaveCommand);

            return result;
        }

        public override bool Before_SaveCommand() {
            if (!wIsSPeriod)
                wEndDate = null;

            //酒店名稱
            if (SelectedHotel == null) {
                if (!string.IsNullOrWhiteSpace(HotelName) && HotelLst?.Count > 0) {
                    if (HotelLst.Count(item => item.Title == HotelName) == 0) {
                        HotelName = string.Empty;
                        ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wHotelName)));
                        return false;
                    } else {
                        SelectedHotel = HotelLst.FirstOrDefault(item => item.Title == HotelName);
                    }
                } else if (!string.IsNullOrWhiteSpace(HotelName) && (HotelLst == null || HotelLst.Count == 0)) {
                    HotelName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wHotelName)));
                    return false;
                }
            }

            //房間類型
            if (SelectedHotelRoom == null) {
                if (!string.IsNullOrWhiteSpace(RoomName) && RoomLst?.Count > 0) {
                    if (RoomLst.Count(item => item.Title == RoomName) == 0) {
                        RoomName = string.Empty;
                        ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.txtRoom)));
                        return false;
                    } else {
                        SelectedHotelRoom = RoomLst.FirstOrDefault(item => item.Title == RoomName);
                    }
                } else if (!string.IsNullOrWhiteSpace(RoomName) && (RoomLst == null || RoomLst.Count == 0)) {
                    RoomName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.txtRoom)));
                    return false;
                }
            }

            if (HotelRID <= 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wHotelName));
                return false;
            } else if (RoomRID <= 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.txtRoom));
                return false;
            } else if (wStartDate == null || wStartDate == DateTime.MinValue) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wStartDate));
                return false;
            } else if (wIsSPeriod && (wEndDate == null || wEndDate == DateTime.MinValue)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wEndDate));
                return false;
            } else if (wIsSPeriod && wStartDate.GetValueOrDefault() > wEndDate.GetValueOrDefault()) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInvalidInputData, Lang.wStartDate));
                return false;
            } else if (string.IsNullOrWhiteSpace(HotelRoomPricingResult.wCurrCode)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.msgCurrencyError));
                return false;
            }

            if (wIsSPeriod && HotelRoomPricingResult.wStatus == 'A') {
                var _oldHotelRoomPricingResult = GetOldHotelRoomPricing();
                if (_oldHotelRoomPricingResult != null) {
                    ShowMessage(DialogType.Caution, string.Format("{0} : {1}  -  {2} {3} {0} : {4}  -  {5} {6}", Lang.wSpecialPeriod,
                       _oldHotelRoomPricingResult.wStartDt.ToShortDateString(), ((DateTime)_oldHotelRoomPricingResult.wEndDt).ToShortDateString(), Lang.wAnd,
                       ((DateTime)wStartDate).ToShortDateString(), ((DateTime)wEndDate).ToShortDateString(),
                       Lang.global_msgInfoCannotBeExistedAtTheSameTime));
                    return false;
                }
            }
            return base.Before_SaveCommand();
        }

        public override async void Run_SaveCommand() {
            if (!this.IsBusy) {
                try {
                    // Check經手人，如果沒有，提示經手人錯誤
                    long _wUpdBy = base.UpdateUserRid.GetValueOrDefault(0);
                    if (_wUpdBy <= 0)
                        throw new ArgumentException(Lang.global_msgMissActionCode);

                    this.IsBusy = true;

                    var _rt = new SetHotelRoomPricingRt {
                        bActionType = ParamIn.bActionType.ToString()[0],
                        bIp = LoginInfo.wCurrentIp,
                        bMainCompNo = LoginInfo.wCompMainNo
                    };
                    _rt.pLst = new[] {
                        new SetHotelRoomPricingResult {
                            RowID = HotelRoomPricingResult.RowID,
                            wHotelRoomRid = RoomRID,
                            wCurrCode = HotelRoomPricingResult.wCurrCode,
                            wEndDate = wEndDate,
                            wStartDate = (DateTime)wStartDate,
                            wMonBreakfastPrice = HotelRoomPricingResult.wMonBreakfastPrice,
                            wMonRoomCost = HotelRoomPricingResult.wMonRoomCost,
                            wMonRoomPrice = HotelRoomPricingResult.wMonRoomPrice,
                            wMonExtraBedPrice = HotelRoomPricingResult.wMonExtraBedPrice,
                            wTueBreakfastPrice = HotelRoomPricingResult.wTueBreakfastPrice,
                            wTueRoomCost = HotelRoomPricingResult.wTueRoomCost,
                            wTueRoomPrice = HotelRoomPricingResult.wTueRoomPrice,
                            wTueExtraBedPrice = HotelRoomPricingResult.wTueExtraBedPrice,
                            wWedBreakfastPrice = HotelRoomPricingResult.wWedBreakfastPrice,
                            wWedRoomCost = HotelRoomPricingResult.wWedRoomCost,
                            wWedRoomPrice = HotelRoomPricingResult.wWedRoomPrice,
                            wWedExtraBedPrice = HotelRoomPricingResult.wWedExtraBedPrice,
                            wThuBreakfastPrice = HotelRoomPricingResult.wThuBreakfastPrice,
                            wThuRoomCost = HotelRoomPricingResult.wThuRoomCost,
                            wThuRoomPrice = HotelRoomPricingResult.wThuRoomPrice,
                            wThuExtraBedPrice = HotelRoomPricingResult.wThuExtraBedPrice,
                            wFriBreakfastPrice = HotelRoomPricingResult.wFriBreakfastPrice,
                            wFriRoomCost = HotelRoomPricingResult.wFriRoomCost,
                            wFriRoomPrice = HotelRoomPricingResult.wFriRoomPrice,
                            wFriExtraBedPrice = HotelRoomPricingResult.wFriExtraBedPrice,
                            wSatBreakfastPrice = HotelRoomPricingResult.wSatBreakfastPrice,
                            wSatRoomCost = HotelRoomPricingResult.wSatRoomCost,
                            wSatRoomPrice = HotelRoomPricingResult.wSatRoomPrice,
                            wSatExtraBedPrice = HotelRoomPricingResult.wSatExtraBedPrice,
                            wSunBreakfastPrice = HotelRoomPricingResult.wSunBreakfastPrice,
                            wSunRoomCost = HotelRoomPricingResult.wSunRoomCost,
                            wSunRoomPrice = HotelRoomPricingResult.wSunRoomPrice,
                            wSunExtraBedPrice = HotelRoomPricingResult.wSunExtraBedPrice,
                            wSeqNo = HotelRoomPricingResult.wSeqNo,
                            wCrtBy = HotelRoomPricingResult.RowID > 0 ? HotelRoomPricingResult.wCrtBy : _wUpdBy,
                            wCrtDt = HotelRoomPricingResult.RowID > 0 ? HotelRoomPricingResult.wCrtDt : DateTime.Now,
                            wUpdBy = _wUpdBy,
                            wUpdDt = DateTime.Now,
                            wStatus = HotelRoomPricingResult.wStatus == 'T' ? 'T' : 'A',
                            wIsSpecialDate = wIsSPeriod ? 'Y' : 'N'
                        }
                    };

                    var _rp = await Task.Run(() => __repository.SetHotelRoomPricing(_rt, ParamIn.bActionType));
                    if (_rp?.msg == "OK") {
                        Run_CloseCommand();
                    } else {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Hotel Room Price ", ParamIn.bActionType.ToString(), _rp.msg));
                    }
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Hotel Room Price ", ParamIn.bActionType.ToString(), e.Message));
                } finally {
                    IsBusy = false;
                }
            }
        }

        public override async void Run_DelCommand() {
            try {
                // Check經手人，如果沒有，提示經手人錯誤
                long _wUpdBy = base.UpdateUserRid.GetValueOrDefault(0);
                if (_wUpdBy <= 0) {
                    throw new ArgumentException(Lang.global_msgMissActionCode);
                } else {
                    this.IsBusy = true;

                    var _rt = new SetHotelRoomPricingRt {
                        bActionType = 'D',
                        bIp = LoginInfo.wCurrentIp,
                        bMainCompNo = LoginInfo.wCompMainNo
                    };
                    _rt.pLst = new[] {
                        new SetHotelRoomPricingResult {
                            RowID = __oldHotelRoomPricingResult.RowID,
                            wHotelRoomRid = __oldHotelRoomPricingResult.wHotelRoomRid,
                            wIsSpecialDate = __oldHotelRoomPricingResult.wIsSpecialDate,
                            wStatus = 'T',
                            wUpdBy = _wUpdBy
                        }
                    };

                    var _rp = await Task.Run(() => __repository.SetHotelRoomPricing(_rt, ActionType.DELETE));
                    if (_rp?.msg == "OK") {
                        base.Run_DelCommand();
                        base.Run_CloseCommand();
                    }
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "HotelRoomPrice Delete", e.Message));
            } finally {
                this.IsBusy = false;
            }
        }
        #endregion

        #region Load DropDown
        private async Task LoadDropDownData() {
            try {
                ObservableCollection<Option> _hotelLst = null;
                ObservableCollection<Option> _roomLst = null;
                ObservableCollection<Option> _currencyLst = null;
                ObservableCollection<Option> _statusLst = null;

                await Task.Run(() => {
                    Parallel.Invoke(
                        () => _hotelLst = this.LoadHotelData(),
                        () => _roomLst = this.LoadRoomData(),
                        () => _currencyLst = this.LoadCurrencyData(),
                        () => _statusLst = this.LoadStatus());
                });

                HotelLst = _hotelLst;
                AllRoomlst = _roomLst;
                CurrencyLst = _currencyLst;
                StatusLst = _statusLst;
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private ObservableCollection<Option> LoadStatus() {
            return Helper.Utils.GetLookupList("COMMON_STATUS");
        }

        private ObservableCollection<Option> LoadCurrencyData() {
            var _lst = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = "0" } };
            _lst.AddRange(Helper.Utils.GetLookupList("CURRENCY", false));

            return _lst;
        }

        private ObservableCollection<Option> LoadHotelData() {
            var _lst = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = "0" } };

            var _rt = new GetHotelRt() {
                pStatus = ' ',
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bIp = LoginInfo.wCurrentIp,
                bLangCd = LoginInfo.wUsrSysLang,
            };

            var _rp = __repository.GetHotel(_rt);
            _lst.AddRange(_rp.wLst?.Select(item => new Option { Title = item.wHotelCode + " - " + item.wName, Key = item.RowID.ToString(), IsEnabled = item.wStatus == 'A' }).OrderBy(item => item.Title));

            return _lst;
        }

        private ObservableCollection<Option> LoadRoomData() {
            var _lst = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = "0" } };
            var _rt = new GetHotelRoomRt() {
                pStatus = ' ',
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bIp = LoginInfo.wCurrentIp,
                bLangCd = LoginInfo.wUsrSysLang,
            };

            var _rp = __repository.GetHotelRoom(_rt);
            if (_rp?.msg == "OK") {
                _lst.AddRange(_rp.wLst?.Select(item => new Option { Title = item.wRoomCode + " - " + item.wName, Key = item.RowID.ToString(), wDescr = item.wHotelRid.ToString(), IsEnabled = item.wStatus == 'A' }));
            } else {
                if (_rp != null)
                    ShowMessage(DialogType.Error, _rp.msg);
            }

            return _lst;
        }

        private void LoadHotelRoomDropDown(long pHotelRid) {
            var _lst = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = "0" } };
            if (pHotelRid > 0) {
                _lst.AddRange(this.AllRoomlst?.Where(item => item.wDescr == pHotelRid.ToString()).Select(item => new Option { Title = item.Title, Key = item.Key, IsEnabled = item.IsEnabled }));

                RoomLst = _lst;

                IsEnableRoom = IsEditEnable;

                SelectedHotelRoom = RoomLst.FirstOrDefault(item => item.Key == RoomRID.ToString());
            } else {
                RoomLst?.Clear();
                SelectedHotelRoom = null;
            }
        }
        #endregion

        private GetHotelRoomPricingResult GetOldHotelRoomPricing() {
            var _rt = new GetHotelRoomPricingRt() {
                pStatus = 'A',
                pIsSpecialDate = 'Y',
                pHotelRoomRid = RoomRID,
                bPageNum = 1,
                bPageSize = int.MaxValue,
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = __repository.GetHotelRoomPricing(_rt);

            return _rp?.wLst?.FirstOrDefault(item => item.wHotelRoomRid == RoomRID && item.wIsSpecialDate == 'Y' && item.wStatus == 'A' &&
                DateTime.Compare(item.wStartDt, (DateTime)wEndDate) <= 0 && DateTime.Compare((DateTime)item.wEndDt, (DateTime)wStartDate) >= 0
                && item.RowID != HotelRoomPricingResult.RowID);
        }

        private bool CompareRoomSellingPriceAndCost() {
            char IsSpecialPeriod = wIsSPeriod == true ? 'Y' : 'N';
            if (HotelRoomPricingResult.wCurrCode != __oldHotelRoomPricingResult.wCurrCode)
                return true;
            if (HotelRID != __oldHotelRoomPricingResult.wHotelRid)
                return true;
            if (RoomRID != __oldHotelRoomPricingResult.wHotelRoomRid)
                return true;
            else if (IsSpecialPeriod != __oldHotelRoomPricingResult.wIsSpecialDate)
                return true;
            else if (HotelRoomPricingResult.wStatus != __oldHotelRoomPricingResult.wStatus)
                return true;
            else if (wStartDate != null && wStartDate != __oldHotelRoomPricingResult.wStartDt)
                return true;
            else if (HotelRoomPricingResult.wMonRoomPrice != __oldHotelRoomPricingResult.wMonRoomPrice)
                return true;
            else if (HotelRoomPricingResult.wMonBreakfastPrice != __oldHotelRoomPricingResult.wMonBreakfastPrice)
                return true;
            else if (HotelRoomPricingResult.wMonRoomCost != __oldHotelRoomPricingResult.wMonRoomCost)
                return true;
            else if (HotelRoomPricingResult.wThuBreakfastPrice != __oldHotelRoomPricingResult.wThuBreakfastPrice)
                return true;
            else if (HotelRoomPricingResult.wThuRoomCost != __oldHotelRoomPricingResult.wThuRoomCost)
                return true;
            else if (HotelRoomPricingResult.wThuRoomPrice != __oldHotelRoomPricingResult.wThuRoomPrice)
                return true;
            else if (HotelRoomPricingResult.wTueBreakfastPrice != __oldHotelRoomPricingResult.wTueBreakfastPrice)
                return true;
            else if (HotelRoomPricingResult.wTueRoomCost != __oldHotelRoomPricingResult.wTueRoomCost)
                return true;
            else if (HotelRoomPricingResult.wTueRoomPrice != __oldHotelRoomPricingResult.wTueRoomPrice)
                return true;
            else if (HotelRoomPricingResult.wWedBreakfastPrice != __oldHotelRoomPricingResult.wWedBreakfastPrice)
                return true;
            else if (HotelRoomPricingResult.wWedRoomCost != __oldHotelRoomPricingResult.wWedRoomCost)
                return true;
            else if (HotelRoomPricingResult.wWedRoomPrice != __oldHotelRoomPricingResult.wWedRoomPrice)
                return true;
            else if (HotelRoomPricingResult.wFriBreakfastPrice != __oldHotelRoomPricingResult.wFriBreakfastPrice)
                return true;
            else if (HotelRoomPricingResult.wFriRoomCost != __oldHotelRoomPricingResult.wFriRoomCost)
                return true;
            else if (HotelRoomPricingResult.wFriRoomPrice != __oldHotelRoomPricingResult.wFriRoomPrice)
                return true;
            else if (HotelRoomPricingResult.wSatBreakfastPrice != __oldHotelRoomPricingResult.wSatBreakfastPrice)
                return true;
            else if (HotelRoomPricingResult.wSatRoomCost != __oldHotelRoomPricingResult.wSatRoomCost)
                return true;
            else if (HotelRoomPricingResult.wSatRoomPrice != __oldHotelRoomPricingResult.wSatRoomPrice)
                return true;
            else if (HotelRoomPricingResult.wSunBreakfastPrice != __oldHotelRoomPricingResult.wSunBreakfastPrice)
                return true;
            else if (HotelRoomPricingResult.wSunRoomCost != __oldHotelRoomPricingResult.wSunRoomCost)
                return true;
            else if (HotelRoomPricingResult.wSunRoomPrice != __oldHotelRoomPricingResult.wSunRoomPrice)
                return true;
            else if (HotelRoomPricingResult.wMonExtraBedPrice != __oldHotelRoomPricingResult.wMonExtraBedPrice)
                return true;
            else if (HotelRoomPricingResult.wTueExtraBedPrice != __oldHotelRoomPricingResult.wTueExtraBedPrice)
                return true;
            else if (HotelRoomPricingResult.wWedExtraBedPrice != __oldHotelRoomPricingResult.wWedExtraBedPrice)
                return true;
            else if (HotelRoomPricingResult.wThuExtraBedPrice != __oldHotelRoomPricingResult.wThuExtraBedPrice)
                return true;
            else if (HotelRoomPricingResult.wFriExtraBedPrice != __oldHotelRoomPricingResult.wFriExtraBedPrice)
                return true;
            else if (HotelRoomPricingResult.wSatExtraBedPrice != __oldHotelRoomPricingResult.wSatExtraBedPrice)
                return true;
            else if (HotelRoomPricingResult.wSunExtraBedPrice != __oldHotelRoomPricingResult.wSunExtraBedPrice)
                return true;

            return false;
        }
    }
}
