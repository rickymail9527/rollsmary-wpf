using CRM.Master.MasterService;
using CRM.Master.Service;
using CRM.Share.Global.OptionLst;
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

        #region FIELDS
        private IMasterRepository __repository;
        #endregion

        #region PROPERTY
        private UcUpdatedbyViewModel __ucUpdatedByVM;
        public UcUpdatedbyViewModel UcUpdatedByVM {
            get { return __ucUpdatedByVM ?? (__ucUpdatedByVM = new UcUpdatedbyViewModel { IsShow = false }); }
        }

        private GetHotelRoomPricingLstResult __oldHotelRoomPricingResult = new GetHotelRoomPricingLstResult { wStatus = 'A' };
        private GetHotelRoomPricingLstResult __hotelRoomPricingResult;
        public GetHotelRoomPricingLstResult HotelRoomPricingResult {
            get { return __hotelRoomPricingResult ?? (__hotelRoomPricingResult = new GetHotelRoomPricingLstResult { wStatus = 'A' }); }
            set { Set(() => HotelRoomPricingResult, ref __hotelRoomPricingResult, value); }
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

            if (ParamIn.bActionType == ActionType.INSERT) {
                var _lst = ParamIn.bData as ObservableCollection<GetHotelRoomPricingLstResult>;
                HotelRoomPricingResult.wSeqNo = _lst?.Count > 0 ? _lst.Max(item => item.wSeqNo) + 1 : 1;
                HotelRoomPricingResult.wCurrCode = "HKD";
                HotelRoomPricingResult.wStatus = 'A';
                HotelRoomPricingResult.wIsSpecialDate = 'N';

                __oldHotelRoomPricingResult = new GetHotelRoomPricingLstResult();
                __oldHotelRoomPricingResult.wCurrCode = HotelRoomPricingResult.wCurrCode;
                __oldHotelRoomPricingResult.wStatus = HotelRoomPricingResult.wStatus;
                __oldHotelRoomPricingResult.wSeqNo = HotelRoomPricingResult.wSeqNo;
                __oldHotelRoomPricingResult.wIsSpecialDate = HotelRoomPricingResult.wIsSpecialDate;
            } else if (ParamIn.bActionType == ActionType.UPDATE) {
                IsEditEnable = false;

                __oldHotelRoomPricingResult = ParamIn.bData as GetHotelRoomPricingLstResult;

                if (__oldHotelRoomPricingResult != null) {
                    HotelRoomPricingResult.RowID = __oldHotelRoomPricingResult.RowID;
                    HotelRoomPricingResult.wCrtBy = __oldHotelRoomPricingResult.wCrtBy;
                    HotelRoomPricingResult.wCrtDt = __oldHotelRoomPricingResult.wCrtDt;
                    HotelRoomPricingResult.wCurrCode = __oldHotelRoomPricingResult.wCurrCode;
                    HotelRoomPricingResult.wHotelName = __oldHotelRoomPricingResult.wHotelName;
                    HotelRoomPricingResult.wMonBreakfastPrice = __oldHotelRoomPricingResult.wMonBreakfastPrice;
                    HotelRoomPricingResult.wMonRoomCost = __oldHotelRoomPricingResult.wMonRoomCost;
                    HotelRoomPricingResult.wMonRoomPrice = __oldHotelRoomPricingResult.wMonRoomPrice;
                    HotelRoomPricingResult.wMonExtraBedPrice = __oldHotelRoomPricingResult.wMonExtraBedPrice;
                    HotelRoomPricingResult.wTueBreakfastPrice = __oldHotelRoomPricingResult.wTueBreakfastPrice;
                    HotelRoomPricingResult.wTueRoomCost = __oldHotelRoomPricingResult.wTueRoomCost;
                    HotelRoomPricingResult.wTueRoomPrice = __oldHotelRoomPricingResult.wTueRoomPrice;
                    HotelRoomPricingResult.wTueExtraBedPrice = __oldHotelRoomPricingResult.wTueExtraBedPrice;
                    HotelRoomPricingResult.wWedBreakfastPrice = __oldHotelRoomPricingResult.wWedBreakfastPrice;
                    HotelRoomPricingResult.wWedRoomCost = __oldHotelRoomPricingResult.wWedRoomCost;
                    HotelRoomPricingResult.wWedRoomPrice = __oldHotelRoomPricingResult.wWedRoomPrice;
                    HotelRoomPricingResult.wWedExtraBedPrice = __oldHotelRoomPricingResult.wWedExtraBedPrice;
                    HotelRoomPricingResult.wThuBreakfastPrice = __oldHotelRoomPricingResult.wThuBreakfastPrice;
                    HotelRoomPricingResult.wThuRoomCost = __oldHotelRoomPricingResult.wThuRoomCost;
                    HotelRoomPricingResult.wThuRoomPrice = __oldHotelRoomPricingResult.wThuRoomPrice;
                    HotelRoomPricingResult.wThuExtraBedPrice = __oldHotelRoomPricingResult.wThuExtraBedPrice;
                    HotelRoomPricingResult.wFriBreakfastPrice = __oldHotelRoomPricingResult.wFriBreakfastPrice;
                    HotelRoomPricingResult.wFriRoomCost = __oldHotelRoomPricingResult.wFriRoomCost;
                    HotelRoomPricingResult.wFriRoomPrice = __oldHotelRoomPricingResult.wFriRoomPrice;
                    HotelRoomPricingResult.wFriExtraBedPrice = __oldHotelRoomPricingResult.wFriExtraBedPrice;
                    HotelRoomPricingResult.wSatBreakfastPrice = __oldHotelRoomPricingResult.wSatBreakfastPrice;
                    HotelRoomPricingResult.wSatRoomCost = __oldHotelRoomPricingResult.wSatRoomCost;
                    HotelRoomPricingResult.wSatRoomPrice = __oldHotelRoomPricingResult.wSatRoomPrice;
                    HotelRoomPricingResult.wSatExtraBedPrice = __oldHotelRoomPricingResult.wSatExtraBedPrice;
                    HotelRoomPricingResult.wSunBreakfastPrice = __oldHotelRoomPricingResult.wSunBreakfastPrice;
                    HotelRoomPricingResult.wSunRoomCost = __oldHotelRoomPricingResult.wSunRoomCost;
                    HotelRoomPricingResult.wSunRoomPrice = __oldHotelRoomPricingResult.wSunRoomPrice;
                    HotelRoomPricingResult.wSunExtraBedPrice = __oldHotelRoomPricingResult.wSunExtraBedPrice;
                    HotelRoomPricingResult.wHotelName = __oldHotelRoomPricingResult.wHotelName;
                    HotelRoomPricingResult.wRecordCount = __oldHotelRoomPricingResult.wRecordCount;
                    HotelRoomPricingResult.wSeqNo = __oldHotelRoomPricingResult.wSeqNo;
                    HotelRoomPricingResult.wStatus = __oldHotelRoomPricingResult.wStatus;
                    HotelRoomPricingResult.wUpdBy = __oldHotelRoomPricingResult.wUpdBy;
                    HotelRoomPricingResult.wUpdDt = __oldHotelRoomPricingResult.wUpdDt;

                    HotelRID = __oldHotelRoomPricingResult.wHotelRid;
                    RoomRID = __oldHotelRoomPricingResult.wHotelRoomRid;
                    wStartDate = __oldHotelRoomPricingResult.wStartDt;
                    wEndDate = __oldHotelRoomPricingResult.wEndDt;
                    wIsSPeriod = __oldHotelRoomPricingResult.wIsSpecialDate == 'Y';

                    UcUpdatedByVM.IsShow = true;
                    UcUpdatedByVM.wCreateDate = __oldHotelRoomPricingResult.wCrtDt;
                    UcUpdatedByVM.wCreatedByCName = __oldHotelRoomPricingResult.wCreatedByCName;
                    UcUpdatedByVM.wUpdDt = __oldHotelRoomPricingResult.wUpdDt;
                    UcUpdatedByVM.wUpdByCName = __oldHotelRoomPricingResult.wUpdByCName;

                    this.IsActive = __oldHotelRoomPricingResult.wStatus == 'A';

                    if (!this.IsActive) {
                        Set_CommandEnable(CommandLst.SaveCommand, false);
                    }
                }
            }

            SelectedHotel = HotelLst?.FirstOrDefault(item => item.Key == HotelRID.ToString());

            this.IsBusy = false;
        }

        public override bool Before_SaveCommand() {
            if (!wIsSPeriod)
                wEndDate = null;

            //酒店名稱
            if (SelectedHotel == null && !string.IsNullOrWhiteSpace(HotelName)) {
                SelectedHotel = HotelLst?.FirstOrDefault(item => item.Title == HotelName);
                if (SelectedHotel == null) {
                    HotelName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wHotelName)));
                    return false;
                }
            }

            //房間類型
            if (SelectedHotelRoom == null && !string.IsNullOrWhiteSpace(RoomName)) {
                SelectedHotelRoom = RoomLst?.FirstOrDefault(item => item.Title == RoomName);
                if (SelectedHotelRoom == null) {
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
            } else if (wStartDate.GetValueOrDefault() == DateTime.MinValue) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wStartDate));
                return false;
            } else if (wIsSPeriod && (wEndDate.GetValueOrDefault() == DateTime.MinValue)) {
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
                    long pUpdBy = base.UpdateUserRid.GetValueOrDefault(0);
                    if (pUpdBy <= 0)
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
                            wStartDate = wStartDate.Value.Date,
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
                            wIsSpecialDate = wIsSPeriod ? 'Y' : 'N',
                            wSeqNo = HotelRoomPricingResult.wSeqNo,
                            wStatus = HotelRoomPricingResult.wStatus == 'T' ? 'T' : 'A',
                            wCrtBy = HotelRoomPricingResult.RowID > 0 ? HotelRoomPricingResult.wCrtBy : pUpdBy,
                            wCrtDt = HotelRoomPricingResult.RowID > 0 ? HotelRoomPricingResult.wCrtDt : DateTime.Now,
                            wUpdBy = pUpdBy,
                            wUpdDt = DateTime.Now,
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

        public override bool Before_CloseCommand() {
            IsDirty = IsDirty || CompareRoomSellingPriceAndCost();

            bool result = base.Before_CloseCommand();

            if (!result)
                Run_Base_Command(CommandLst.SaveCommand);

            return result;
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
                        () => _hotelLst = this.LoadHotelLst(),
                        () => _roomLst = this.LoadRoomLst(),
                        () => _currencyLst = this.LoadCurrencyLst(),
                        () => _statusLst = LookupLst.Get("COMMON_STATUS"));
                });

                HotelLst = _hotelLst;
                AllRoomlst = _roomLst;
                CurrencyLst = _currencyLst;
                StatusLst = _statusLst;
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private ObservableCollection<Option> LoadCurrencyLst() {
            var _lst = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = "0" } };
            _lst.AddRange(LookupLst.Get("CURRENCY", false));

            return _lst;
        }

        private ObservableCollection<Option> LoadHotelLst() {
            var _rt = new GetHotelLstRt() {
                pStatus = ' ',
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bIp = LoginInfo.wCurrentIp,
                bLangCd = LoginInfo.wUsrSysLang,
            };

            var _rp = __repository.GetHotelLst(_rt);

            var _lst = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = "0" } };
            _lst.AddRange(_rp.wLst?.Select(item => new Option { Title = item.wHotelCode + " - " + item.wName, Key = item.RowID.ToString(), IsEnabled = item.wStatus == 'A' }).OrderBy(item => item.Title));

            return _lst;
        }

        private ObservableCollection<Option> LoadRoomLst() {
            var _rt = new GetHotelRoomLstRt() {
                pStatus = ' ',
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bIp = LoginInfo.wCurrentIp,
                bLangCd = LoginInfo.wUsrSysLang,
            };

            var _rp = __repository.GetHotelRoomLst(_rt);

            var _lst = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = "0" } };
            _lst.AddRange(_rp.wLst?.Select(item => new Option { Title = item.wRoomCode + " - " + item.wName, Key = item.RowID.ToString(), wDescr = item.wHotelRid.ToString(), IsEnabled = item.wStatus == 'A' }));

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

        private GetHotelRoomPricingLstResult GetOldHotelRoomPricing() {
            var _rt = new GetHotelRoomPricingLstRt() {
                pStatus = 'A',
                pIsSpecialDate = 'Y',
                pHotelRoomRid = RoomRID,
                bPageNum = 1,
                bPageSize = int.MaxValue,
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = __repository.GetHotelRoomPricingLst(_rt);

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
