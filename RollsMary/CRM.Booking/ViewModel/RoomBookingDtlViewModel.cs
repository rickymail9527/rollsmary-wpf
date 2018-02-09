using CRM.Booking.BookingService;
using CRM.Booking.Helper;
using CRM.Booking.Model;
using CRM.Booking.Service;
using CRM.Booking.View;
using CRM.Booking.View.UserControls;
using CRM.Booking.ViewModel.UserControls;
using CRM.Share.Model;
using CRM.Share.ShareService;
using CRM.Share.View;
using CRM.Share.View.Popup;
using CRM.Share.ViewModel.UserControls;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Input;

namespace CRM.Booking.ViewModel {

    internal class RoomBookingDtlViewModel : BookingBase {
        #region CLEAN UP
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucStrCounterAndAccountVM != null) {
                __ucStrCounterAndAccountVM.PropertyChanged -= __ucStrCounterAndAccountVM_PropertyChanged;
                __ucStrCounterAndAccountVM.Cleanup();
            }
            if (__ucExpenseDateTime != null) {
                __ucExpenseDateTime.PropertyChanged -= __ucExpenseDateTime_PropertyChanged;
                __ucExpenseDateTime.Cleanup();
            }
            if (__ucAdditionalExpensesLstVM != null) {
                __ucAdditionalExpensesLstVM.PropertyChanged -= __ucAdditionalExpensesLstVM_PropertyChanged;
                __ucAdditionalExpensesLstVM.Cleanup();
            }
            if (__uCDebitDateVM != null) {
                __uCDebitDateVM.PropertyChanged -= __uCDebitDateVM_PropertyChanged;
                __uCDebitDateVM.Cleanup();
            }
            if (__ucTaskSheetLstViewModel != null) {
                __ucTaskSheetLstViewModel.PropertyChanged -= __ucTaskSheetLstViewModel_PropertyChanged;
                __ucTaskSheetLstViewModel.Cleanup();
                __ucTaskSheetLstViewModel = null;
            }
            if (__ucTravelPackageVM != null) {
                __ucTravelPackageVM.Cleanup();
            }
            if (__ucBookingRelatedExpTranLstVM != null) {
                __ucBookingRelatedExpTranLstVM.PropertyChanged -= __ucBookingRelatedExpTranLstVM_PropertyChanged;
                __ucBookingRelatedExpTranLstVM.Cleanup();
                __ucBookingRelatedExpTranLstVM = null;
            }
            if (__ucDocumentLstViewModel != null)
                __ucDocumentLstViewModel.PropertyChanged -= __ucDocumentLstViewModel_PropertyChanged;

            if (__ucCashTransferVM != null) {
                __ucCashTransferVM.PropertyChanged -= __ucCashTransferVM_PropertyChanged;
                __ucCashTransferVM.Cleanup();
                __ucCashTransferVM = null;
            }

            base.Cleanup();
            /***************** ﹚璶 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<RoomBookingDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion CLEAN UP

        #region PRIVATE VARIABLES
        //因为在Add new后立即完成后再修改入住日期，会修改ActionType，这样会导致ParamIn.ActionType修改，而影响到LoadBookingData的错误判断
        //首次进入此页面时的ActionType，在Preload设置些值，      
        private ActionType? elderActionType;
        private AdditionalExpensesDetails __additionalExpensesDetails;
        private bool __IsCheckAvailability;
        private GetHotelDailyCheckInRecordByRoombookingIdResult[] _tempHotelCheckInListData;
        private GetPassengerDetailsByBookingId_BookingResult __editPassInfo = null;
        //For SMS
        private GetRoomBookingDetailsResult __RoomBookingDetailsResultOriData;
        private IBookingRepository __repository;
        //Rewrite later, if doing this, better put in static
        private List<GetHotelRoom_BookingResult> __AllHotelRoomLst = new List<GetHotelRoom_BookingResult>();
        private List<GetPassengerDetailsByBookingId_BookingResult> __oldPassengerInfoListData;
        private long __selectedHotelRid;
        private long __selectedRoomid;
        private string __nonceGuid = Guid.NewGuid().ToString();
        private string __originalBookingStatus = string.Empty;
        private string __smsType;
        private string __wDebitAccountName = null;
        private string tempPaymentMethod = string.Empty;
        private string tempReqDepartment = string.Empty;
        public ObservableCollection<Option> __currencyList;
        #endregion PRIVATE VARIABLES

        #region PROPERTY
        private AdditionalExpensesModel __additionalExpensesDtl;
        public AdditionalExpensesModel AdditionalExpensesDtl {
            get {
                return __additionalExpensesDtl;
            }
            set {
                Set(() => AdditionalExpensesDtl, ref __additionalExpensesDtl, value);
            }
        }

        private bool __isAmountEnable;
        public bool IsAmountEnable {
            get { return __isAmountEnable; }
            set {
                Set(() => IsAmountEnable, ref __isAmountEnable, value);
            }
        }

        //是否已經確認消費（P狀態 = false）
        private bool __isBookingInProcess;
        public bool IsBookingInProcess {
            get { return __isBookingInProcess; }
            set { Set(() => IsBookingInProcess, ref __isBookingInProcess, value); }
        }

        private bool __isCanEnable = true;
        public bool IsCanEnable {
            get {
                return __isCanEnable;
            }
            set {
                Set(() => IsCanEnable, ref __isCanEnable, value);
            }
        }

        private bool __isCostEnable;
        public bool IsCostEnable {
            get { return __isAmountEnable; }
            set {
                Set(() => IsCostEnable, ref __isCostEnable, value);
            }
        }

        private bool __isCounterCollectKeyChecked { get; set; }

        private bool __isDisplayAddionalExpenseMsg;
        public bool IsDisplayAddionalExpenseMsg {
            get { return __isDisplayAddionalExpenseMsg; }
            set {
                Set(() => IsDisplayAddionalExpenseMsg, ref __isDisplayAddionalExpenseMsg, value);
            }
        }

        private bool __isDisplayRoomAllotment;
        public bool IsDisplayRoomAllotment {
            get {
                return __isDisplayRoomAllotment;
            }
            set {
                Set(() => IsDisplayRoomAllotment, ref __isDisplayRoomAllotment, value);
            }
        }

        private bool __isEnable;
        public bool IsEnable {
            get { return __isEnable; }
            set {
                Set(() => IsEnable, ref __isEnable, value);
            }
        }

        private bool __isEnableBookingDetails;
        public bool IsEnableBookingDetails {
            get {
                return __isEnableBookingDetails;
            }
            set {
                Set(() => IsEnableBookingDetails, ref __isEnableBookingDetails, value);
            }
        }
        private bool __isPaymentMethod_DC = true;
        public bool IsPaymentMethod_DC {
            get { return this.__isPaymentMethod_DC; }
            set {
                Set(() => IsPaymentMethod_DC, ref __isPaymentMethod_DC, value);
            }
        }
        private bool __isEnableCheckInGroup;
        public bool IsEnableCheckInGroup {
            get {
                return __isEnableCheckInGroup;
            }
            set {
                Set(() => IsEnableCheckInGroup, ref __isEnableCheckInGroup, value);
            }
        }

        private bool __isLockPage;
        public bool IsLockPage {
            get {
                return __isLockPage;
            }
            set {
                Set(() => IsLockPage, ref __isLockPage, value);
            }
        }

        private bool __isUseExtraAllotment;
        public bool IsUseExtraAllotment {
            get {
                return __isUseExtraAllotment;
            }
            set {
                Set(() => IsUseExtraAllotment, ref __isUseExtraAllotment, value);

                if (value) {
                    AmountCalculations();
                } else {
                    IsUseUpAllotment = 'N';
                }
            }
        }

        private bool __useAgencyAllotment;
        public bool UseAgencyAllotment {
            get { return __useAgencyAllotment; }
            set {
                Set(() => UseAgencyAllotment, ref __useAgencyAllotment, value);
                AmountCalculations();
                IsDisplayRoomAllotment = !UseAgencyAllotment;
                if (UseAgencyAllotment) {
                    IsAmountEnable = false;
                    IsCostEnable = false;
                    IsUseExtraAllotment = false;
                    IsUseUpAllotment = 'N';

                    //TotalAmount = 0;
                    //TotalCost = 0;

                    //if (HotelCheckInListData != null && HotelCheckInListData.Count > 0) {
                    //    HotelCheckInListData.ToList().ForEach(x => x.wPrice = 0);
                    //    HotelCheckInListData.ToList().ForEach(x => x.wCost = 0);
                    //}

                    SelectedAllotmentRoom = null;
                }
            }
        }

        private bool _displayAgencyHotel;
        public bool DisplayAgencyHotel {
            get {
                return _displayAgencyHotel;
            }
            set {
                Set(() => DisplayAgencyHotel, ref _displayAgencyHotel, value);
                LoadHotelDropDown();
            }
        }

        private char __isIncludeBreakfast;
        public char IsIncludeBreakfast {
            get {
                return __isIncludeBreakfast;
            }
            set {
                Set(() => IsIncludeBreakfast, ref __isIncludeBreakfast, value);
                AmountCalculations();
            }
        }

        private char __isUseUpAllotment = 'N';
        public char IsUseUpAllotment {
            get {
                return __isUseUpAllotment;
            }
            set {
                Set(() => IsUseUpAllotment, ref __isUseUpAllotment, value);
                AmountCalculations();
            }
        }

        private DateTime __checkInDate;
        public DateTime CheckInDate {
            get { return this.__checkInDate; }
            set {
                Set(() => CheckInDate, ref __checkInDate, value);
                CalculateDayOfStay();
                AmountCalculations();
            }
        }

        private DateTime __checkOutDate;
        public DateTime CheckOutDate {
            get { return this.__checkOutDate; }
            set {
                Set(() => CheckOutDate, ref __checkOutDate, value);
                CalculateDayOfStay();
                AmountCalculations();
            }
        }

        private decimal __totalAmount;
        public decimal TotalAmount {
            get { return this.__totalAmount; }
            set {
                Set(() => TotalAmount, ref __totalAmount, value);
                //RoomBookingDetailsResultData.wTotalAmount = value;
                ExpenseAmountCalculations();
            }
        }

        private decimal __totalCost;
        public decimal TotalCost {
            get { return this.__totalCost; }
            set {
                Set(() => TotalCost, ref __totalCost, value);
                //RoomBookingDetailsResultData.wTotalCost = value;
                //AmountCalculations();
            }
        }

        private GetBookingHotelResult __RoomBookingHotelResult;
        public GetBookingHotelResult RoomBookingHotelResult {
            get { return __RoomBookingHotelResult; }
            set { Set(() => RoomBookingHotelResult, ref __RoomBookingHotelResult, value); }
        }

        private GetBookingResult __bookingResultData;
        public GetBookingResult BookingResultData {
            get { return __bookingResultData; }
            set {
                Set(() => BookingResultData, ref __bookingResultData, value);
            }
        }

        private GetBookingRoomResult __roomBookingDetailsOldData { get; set; }

        private GetDocumentByRefTable_ShareRt __getDocumentByRefTableRt;
        public GetDocumentByRefTable_ShareRt GetDocumentByRefTableRt {
            get { return __getDocumentByRefTableRt ?? (__getDocumentByRefTableRt = UcDocumentLstViewModel.GetDocumentByRefTableRt); }
        }

        private GetHotelBookingRequestResult __hotelRequestResultData;
        public GetHotelBookingRequestResult HotelRequestResultData {
            get { return __hotelRequestResultData; }
            set { Set(() => HotelRequestResultData, ref __hotelRequestResultData, value); }
        }

        private GetRoomBookingDetailsResult __RoomBookingDetailsResultData;
        public GetRoomBookingDetailsResult RoomBookingDetailsResultData {
            get { return __RoomBookingDetailsResultData; }
            set { Set(() => RoomBookingDetailsResultData, ref __RoomBookingDetailsResultData, value); }
        }

        //UC TaskSheetLst
        private GetTaskSheetLst_Base_ShareRt __taskSheetLstRt;
        public GetTaskSheetLst_Base_ShareRt TaskSheetLstRt {
            get { return __taskSheetLstRt ?? (__taskSheetLstRt = UcTaskSheetLstViewModel.TaskSheetLstRt); }
        }

        private ICommand __addPassengerInfocmd;
        public ICommand AddPassengerInfoCmd {
            get {
                if (__addPassengerInfocmd == null) {
                    __addPassengerInfocmd = new RelayCommand(() => AddPassengerInfo());
                }
                return __addPassengerInfocmd;
            }
        }

        private ICommand __changeAmountCmd;
        public ICommand ChangeAmountCmd {
            get {
                if (__changeAmountCmd == null) {
                    __changeAmountCmd = new RelayCommand(() => ChangeAmountAndCost());
                }
                return __changeAmountCmd;
            }
        }

        private ICommand __deletePassengerInfocmd;
        public ICommand DeletePassengerInfoCmd {
            get {
                if (__deletePassengerInfocmd == null) {
                    __deletePassengerInfocmd = new RelayCommand<object>((param) => DeletePassengerInfo(param));
                }
                return __deletePassengerInfocmd;
            }
        }

        private ICommand __editChangeCheckInDatePageCmd;
        public ICommand EditChangeCheckInDatePageCmd {
            get {
                if (__editChangeCheckInDatePageCmd == null) {
                    __editChangeCheckInDatePageCmd = new RelayCommand<object>((param) => EditChangeCheckInDatePage(param));
                }
                return __editChangeCheckInDatePageCmd;
            }
        }

        private ICommand __editPassengerInfocmd;
        public ICommand EditPassengerInfoCmd {
            get {
                if (__editPassengerInfocmd == null) {
                    __editPassengerInfocmd = new RelayCommand<object>((param) => EditPassengerInfo(param));
                }
                return __editPassengerInfocmd;
            }
        }

        private ICommand __openRelatedCashTransferCommand;
        public ICommand OpenRelatedCashTransferCommand {
            get {
                if (__openRelatedCashTransferCommand == null) {
                    __openRelatedCashTransferCommand = new RelayCommand(() => OpenRelatedCashTransfer());
                }
                return __openRelatedCashTransferCommand;
            }
        }

        private ICommand __sendSMS;
        public ICommand sendSMS {
            get {
                if (__sendSMS == null)
                    __sendSMS = new RelayCommand<object>((param) => SendSMS(param));

                return __sendSMS;
            }
        }

        private ICommand _copyOrder;
        public ICommand CopyOrder {
            get {
                if (_copyOrder == null) {
                    _copyOrder = new RelayCommand<object>((param) => CopyOrderData(param));
                }
                return _copyOrder;
            }
        }

        private int __dayOfStay;
        public int DayOfStay {
            get { return __dayOfStay; }
            set {
                Set(() => DayOfStay, ref __dayOfStay, value);
            }
        }

        private int __wSeqNo;
        public int wSeqNo {
            get { return __wSeqNo; }
            set {
                Set(() => wSeqNo, ref __wSeqNo, value);
            }
        }

        private List<GetHotelDailyCheckInRecordByRoombookingIdResult> HotelCheckInRecordOldList { get; set; }

        private List<GetRoomAllotment_BookingResult> _roomAllotmentList { get; set; }

        private List<GetRoomPricingDetailsByRoomIdAllotmentIdResult> __roomPricingDetails { get; set; }

        private List<Option> __allotmentRoomNameLst;
        public List<Option> AllotmentRoomNameLst {
            get { return this.__allotmentRoomNameLst; }
            set {
                Set(() => AllotmentRoomNameLst, ref __allotmentRoomNameLst, value);
                this.AllotmentRoomProvider = new Provider.RoomBookingChangeSuggestionProvider(value?.Select(obj => new Option { Key = obj.Key, Title = obj.Title }).ToList());
            }
        }

        private List<Option> __bedTypeLst;
        public List<Option> BedTypeLst {
            get { return this.__bedTypeLst; }
            set {
                Set(() => BedTypeLst, ref __bedTypeLst, value);
            }
        }

        private List<Option> __currencyLst;
        public List<Option> CurrencyLst {
            get { return this.__currencyLst; }
            set {
                Set(() => CurrencyLst, ref __currencyLst, value);
            }
        }

        private List<Option> __keyCollectionMethodLst;
        public List<Option> KeyCollectionMethodLst {
            get { return this.__keyCollectionMethodLst; }
            set {
                Set(() => KeyCollectionMethodLst, ref __keyCollectionMethodLst, value);
            }
        }

        private List<Option> __paymentMethodLst;
        public List<Option> PaymentMethodLst {
            get { return this.__paymentMethodLst; }
            set {
                Set(() => PaymentMethodLst, ref __paymentMethodLst, value);
            }
        }

        private List<Option> __regionLst;
        public List<Option> RegionLst {
            get { return this.__regionLst; }
            set {
                Set(() => RegionLst, ref __regionLst, value);
            }
        }

        private List<Option> __roomBookingStatusLst;
        public List<Option> RoomBookingStatusLst {
            get { return __roomBookingStatusLst; }
            set {
                Set(() => RoomBookingStatusLst, ref __roomBookingStatusLst, value);
            }
        }

        private List<Option> __roomLst;
        public List<Option> RoomLst {
            get { return this.__roomLst; }
            set {
                Set(() => RoomLst, ref __roomLst, value);
                this.RoomProvider = new Provider.RoomBookingChangeSuggestionProvider(value?.Select(obj => new Option { Key = obj.Key, Title = obj.Title }).ToList());
            }
        }

        private List<Option> __roomNameLst;
        public List<Option> RoomNameLst {
            get { return this.__roomNameLst; }
            set {
                Set(() => RoomNameLst, ref __roomNameLst, value);
            }
        }

        private List<Option> __travelAgencyLst;
        public List<Option> TravelAgencyLst {
            get { return this.__travelAgencyLst; }
            set {
                Set(() => TravelAgencyLst, ref __travelAgencyLst, value);
            }
        }

        private List<SetPassengerTravelDocResult> __setPassengerTravelDocList { get; set; }

        private long __allotmentGroupRid;
        public long AllotmentGroupRid {
            get { return __allotmentGroupRid; }
            set {
                Set(() => AllotmentGroupRid, ref __allotmentGroupRid, value);
            }
        }

        private ObservableCollection<GetHotel_ShareResult> __hotelNameLst;
        public ObservableCollection<GetHotel_ShareResult> HotelNameLst {
            get { return __hotelNameLst; }
            set { Set(() => HotelNameLst, ref __hotelNameLst, value); }
        }

        private ObservableCollection<GetHotel_ShareResult> __lvData;
        public ObservableCollection<GetHotel_ShareResult> lvData {
            get { return __lvData; }
            set { Set(() => lvData, ref __lvData, value); }
        }

        private ObservableCollection<GetHotelChangeCheckInListByRoomBookingRIdResult> _hotelChangeCheckInListResultData;
        public ObservableCollection<GetHotelChangeCheckInListByRoomBookingRIdResult> HotelChangeCheckInListResultData {
            get { return _hotelChangeCheckInListResultData; }
            set { Set(() => HotelChangeCheckInListResultData, ref _hotelChangeCheckInListResultData, value); }
        }

        private ObservableCollection<GetHotelDailyCheckInRecordByRoombookingIdResult> __hotelCheckInListData;
        public ObservableCollection<GetHotelDailyCheckInRecordByRoombookingIdResult> HotelCheckInListData {
            get { return __hotelCheckInListData ?? (__hotelCheckInListData = new ObservableCollection<GetHotelDailyCheckInRecordByRoombookingIdResult>()); }
            set { Set(() => HotelCheckInListData, ref __hotelCheckInListData, value); }
        }

        private ObservableCollection<GetPassengerDetailsByBookingId_BookingResult> __passengerInfoListData;
        public ObservableCollection<GetPassengerDetailsByBookingId_BookingResult> PassengerInfoListData {
            get { return __passengerInfoListData; }
            set {
                Set(() => PassengerInfoListData, ref __passengerInfoListData, value);
            }
        }

        private ObservableCollection<GetServiceCounter_BookingResult> __ServiceCounterData;
        public ObservableCollection<GetServiceCounter_BookingResult> ServiceCounterData {
            get { return __ServiceCounterData; }
            set { Set(() => ServiceCounterData, ref __ServiceCounterData, value); }
        }

        private ObservableCollection<Option> __giftReasonLst;
        public ObservableCollection<Option> GiftReasonLst {
            get { return this.__giftReasonLst; }
            set {
                Set(() => GiftReasonLst, ref __giftReasonLst, value);
            }
        }

        private ObservableCollection<Option> __hotelLst;
        public ObservableCollection<Option> HotelLst {
            get { return this.__hotelLst; }
            set {
                Set(() => HotelLst, ref __hotelLst, value);
                this.HotelProvider = new Provider.RoomBookingChangeSuggestionProvider(value?.Select(hotelLst => new Option { Key = hotelLst.Key, Title = hotelLst.Title }).ToList());
            }
        }

        private ObservableCollection<Option> expenseStates;
        public ObservableCollection<Option> ExpenseStates {
            get {
                if (expenseStates?.Any() != true)
                    expenseStates = Utils.GetLookupList("ROOM_EXPENSE_STATE", true, false);
                return expenseStates;
            }
        }

        private Option __selectedAllotmentRoom;
        public Option SelectedAllotmentRoom {
            get { return this.__selectedAllotmentRoom; }
            set {
                Set(() => SelectedAllotmentRoom, ref __selectedAllotmentRoom, value);
                if (value != null) {
                    long _allotmentGroupRid = -1;
                    if (Int64.TryParse(value.Key, out _allotmentGroupRid)) {
                        AllotmentGroupRid = _allotmentGroupRid;
                        LoadRoomDropDown();
                    }
                } else {
                    AllotmentGroupRid = -1;
                    RoomLst = null;
                    SelectedRoom = null;
                }
            }
        }

        private Option __selectedHotel;
        public Option SelectedHotel {
            get { return this.__selectedHotel; }
            set {
                Set(() => SelectedHotel, ref __selectedHotel, value);
                if (value != null) {
                    __selectedHotelRid = Convert.ToInt64(value.Key);
                    LoadRoomAllotmentNameList();
                    AmountCalculations();
                    if (UseAgencyAllotment) {
                        IsAmountEnable = false;
                        IsCostEnable = false;
                        IsUseExtraAllotment = false;
                        IsUseUpAllotment = 'N';
                        SelectedAllotmentRoom = null;
                    }
                } else {
                    //遞歸死循環，內存溢出
                    //SelectedHotel = null;
                    __selectedHotelRid = -1;
                }
            }
        }

        private Option __selectedRoom;
        public Option SelectedRoom {
            get { return this.__selectedRoom; }
            set {
                var oldValue = __selectedRoom;
                Set(() => SelectedRoom, ref __selectedRoom, value);
                if (value != null) {
                    //选择前后房间类型的Key不一样时才执行更新操作，因为前后两个value可能不一样，但key是一样的（房间类型一样）
                    if (oldValue?.Key != value.Key) {
                        Int64 _roomId = -1;
                        if (Int64.TryParse(value.Key, out _roomId)) {
                            __selectedRoomid = RoomBookingDetailsResultData.wHotelRoomRid = _roomId;
                            AmountCalculations();
                        }
                    }
                } else {
                    __selectedRoomid = RoomBookingDetailsResultData.wHotelRoomRid = -1;
                    AmountCalculations();
                }
            }
        }

        private Option __selectedSupplier;
        public Option SelectedSupplier {
            get { return this.__selectedSupplier; }
            set {
                Set(() => SelectedSupplier, ref __selectedSupplier, value);
                if (RoomBookingDetailsResultData != null) { RoomBookingDetailsResultData.wTravelAgencyRid = value != null ? Convert.ToInt64(value.Key) : 0; }
            }
        }

        private Provider.RoomBookingChangeSuggestionProvider __allotmentRoomProvider;
        public Provider.RoomBookingChangeSuggestionProvider AllotmentRoomProvider {
            get { return this.__allotmentRoomProvider; }
            set {
                Set(() => AllotmentRoomProvider, ref __allotmentRoomProvider, value);
            }
        }

        private Provider.RoomBookingChangeSuggestionProvider __hotelProvider;
        public Provider.RoomBookingChangeSuggestionProvider HotelProvider {
            get { return this.__hotelProvider; }
            set {
                Set(() => HotelProvider, ref __hotelProvider, value);
            }
        }

        private Provider.RoomBookingChangeSuggestionProvider __roomProvider;
        public Provider.RoomBookingChangeSuggestionProvider RoomProvider {
            get { return __roomProvider; }
            set {
                Set(() => RoomProvider, ref __roomProvider, value);
            }
        }

        private SetBookingResult __setBookingResultOldData { get; set; }

        private string __addionalExpInProgressMsg;
        public string AddionalExpInProgressMsg {
            get { return __addionalExpInProgressMsg; }
            set {
                Set(() => AddionalExpInProgressMsg, ref __addionalExpInProgressMsg, value);
                IsDisplayAddionalExpenseMsg = string.IsNullOrWhiteSpace(value) ? false : true;
            }
        }

        private string __bookingNumber;
        public string BookingNumber {
            get {
                return __bookingNumber;
            }
            set {
                Set(() => BookingNumber, ref __bookingNumber, value);
            }
        }

        private string __chargeGuid { get; set; }

        private string __roomNumber;
        public string RoomNumber {
            get {
                return __roomNumber;
            }
            set {
                Set(() => RoomNumber, ref __roomNumber, value);
                if (!string.IsNullOrEmpty(RoomNumber)) {
                    RoomBookingDetailsResultData.wRoomNo = RoomNumber;
                    if (HotelCheckInListData != null && HotelCheckInListData.Count > 0)
                        HotelCheckInListData.ToList().ForEach(y => y.wRoomNo = RoomNumber);
                }
            }
        }

        private string __selectedPaymentMethod;
        public string SelectedPaymentMethod {
            get { return this.__selectedPaymentMethod; }
            set {
                Set(() => SelectedPaymentMethod, ref __selectedPaymentMethod, value);
                ExpenseAmountCalculations();

                if (SelectedPaymentMethod == "GC" || SelectedPaymentMethod == "RC0") {
                    IsVisPaymentMethod_GC_RC0 = Visibility.Visible;
                    IsVisPaymentMethod_DC = Visibility.Collapsed;
                } else if (SelectedPaymentMethod == "DC") {
                    IsVisPaymentMethod_DC = Visibility.Visible;
                    IsVisPaymentMethod_GC_RC0 = Visibility.Collapsed;
                } else {
                    IsVisPaymentMethod_GC_RC0 = Visibility.Collapsed;
                    IsVisPaymentMethod_DC = Visibility.Collapsed;

                    if (!IsInitState) {
                        BookingResultData.wGiftReasonCd = "";
                    }
                }
            }
        }

        private string __status;
        public string Status {
            get { return this.__status; }
            set {
                Set(() => Status, ref __status, value);

                if (Status == "CL" || Status == "RF" || Status == "UQ") {
                    if (!RoomBookingDetailsResultData.wCancelDt.HasValue)
                        RoomBookingDetailsResultData.wCancelDt = RollsMary.Share.Utils.Now;
                    if (Status == "RF") {
                        RoomBookingDetailsResultData.wCancelDebitDt = RoomBookingDetailsResultData.wCancelDebitDt.HasValue ? RoomBookingDetailsResultData.wCancelDebitDt : DateTime.Now.Date;
                        UCDebitDateVM.wCancelDebitDate = RoomBookingDetailsResultData.wCancelDebitDt;
                    }
                    UCDebitDateVM.wCancelDate = RoomBookingDetailsResultData.wCancelDt;
                    LoadUnQualifiedReasonDropDown();
                }

                // 取消、不達標、退款、退房禁止輸入按金
                bool oldDepositEnabled = UcStrCounterAndAccountVM.IsEnableDepositAmt;
                UcStrCounterAndAccountVM.IsEnableDepositAmt = !new[] { "CL", "UQ", "RF", "CO" }.Contains(Status);
                //如果按金由Enable --> Disable，按金要變為0，例如:C先輸入按金，再退款，此時不應該再有按金
                if (oldDepositEnabled && !UcStrCounterAndAccountVM.IsEnableDepositAmt)
                    UcStrCounterAndAccountVM.wDepositAmt = 0;

                //EnableDisableControls();
            }
        }

        private string __wCreatedBy;
        public string wCreatedBy {
            get { return this.__wCreatedBy; }
            set {
                Set(() => wCreatedBy, ref __wCreatedBy, value);
            }
        }
        private string __supplierName;
        public string SupplierName {
            get {
                return __supplierName;
            }
            set {
                Set(() => SupplierName, ref __supplierName, value);
            }
        }
        private string __hotelName;
        public string HotelName {
            get {
                return __hotelName;
            }
            set {
                Set(() => HotelName, ref __hotelName, value);
            }
        }
        private string __allotmentRoomName;
        public string AllotmentRoomName {
            get {
                return __allotmentRoomName;
            }
            set {
                Set(() => AllotmentRoomName, ref __allotmentRoomName, value);
            }
        }
        private string __roomName;
        public string RoomName {
            get {
                return __roomName;
            }
            set {
                Set(() => RoomName, ref __roomName, value);
            }
        }

        private UcAdditionalExpensesLstViewModel __ucAdditionalExpensesLstVM;
        public UcAdditionalExpensesLstViewModel ucAdditionalExpensesLstVM {
            get {
                if (__ucAdditionalExpensesLstVM == null) {
                    __ucAdditionalExpensesLstVM = new UcAdditionalExpensesLstViewModel();
                    __ucAdditionalExpensesLstVM.PropertyChanged += __ucAdditionalExpensesLstVM_PropertyChanged;

                    __ucAdditionalExpensesLstVM.wOtherExpText = Lang.wRoomExp;
                    if (__ucAdditionalExpensesLstVM.AddAdditonalExpensesCmd == null) {
                        __ucAdditionalExpensesLstVM.AddAdditonalExpensesCmd = new RelayCommand(() => AdditionalDetailsCmd());
                    }

                    if (__ucAdditionalExpensesLstVM.EditAdditionalExpCmd == null) {
                        __ucAdditionalExpensesLstVM.EditAdditionalExpCmd = new RelayCommand<object>((param) => EditAdditonalExpenseDetails(param));
                    }

                    if (__ucAdditionalExpensesLstVM.DeleteAdditionalExpCmd == null) {
                        __ucAdditionalExpensesLstVM.DeleteAdditionalExpCmd = new RelayCommand<object>((param) => DeleteAdditonalExpenseDetails(param));
                    }
                }
                return __ucAdditionalExpensesLstVM;
            }
            set {
                Set(() => ucAdditionalExpensesLstVM, ref __ucAdditionalExpensesLstVM, value);
            }
        }

        private UcBookingRelatedExpTranLstViewModel __ucBookingRelatedExpTranLstVM;
        public UcBookingRelatedExpTranLstViewModel UcBookingRelatedExpTranVM {
            get {
                //Load when using control
                if (__ucBookingRelatedExpTranLstVM == null) {
                    __ucBookingRelatedExpTranLstVM = new UcBookingRelatedExpTranLstViewModel();
                    __ucBookingRelatedExpTranLstVM.PropertyChanged += __ucBookingRelatedExpTranLstVM_PropertyChanged;
                }
                return __ucBookingRelatedExpTranLstVM;
            }
        }

        private UcCashTransferViewModel __ucCashTransferVM;
        public UcCashTransferViewModel UcCashTransferVM {
            get {
                //Load when using control
                if (__ucCashTransferVM == null) {
                    __ucCashTransferVM = new UcCashTransferViewModel();
                    __ucCashTransferVM.PropertyChanged += __ucCashTransferVM_PropertyChanged;

                    if (__ucCashTransferVM.AddCashTransferCmd == null) {
                        __ucCashTransferVM.AddCashTransferCmd = new RelayCommand(() => AddCashTransfer());
                    }

                    if (__ucCashTransferVM.EditCashTransferCmd == null) {
                        __ucCashTransferVM.EditCashTransferCmd = new RelayCommand<object>((param) => EditCashTransfer(param));
                    }
                }

                return __ucCashTransferVM;
            }
        }

        private UcDateViewModel __ucExpenseDateTime;
        public UcDateViewModel UcExpenseDateTime {
            get {
                //Load when using control
                if (__ucExpenseDateTime == null) {
                    __ucExpenseDateTime = new UcDateViewModel();
                    __ucExpenseDateTime.PropertyChanged += __ucExpenseDateTime_PropertyChanged;
                    __ucExpenseDateTime.IsShowYear = false;
                    __ucExpenseDateTime.IsShowYearMth = false;
                    __ucExpenseDateTime.IsShowDateText = false;
                    __ucExpenseDateTime.IsShowDate = true;
                    __ucExpenseDateTime.IsShowTime = true;
                }
                return __ucExpenseDateTime;
            }
        }

        private UcDocumentLstViewModel __ucDocumentLstViewModel;
        public UcDocumentLstViewModel UcDocumentLstViewModel {
            get {
                if (__ucDocumentLstViewModel == null) {
                    __ucDocumentLstViewModel = new UcDocumentLstViewModel();
                    __ucDocumentLstViewModel.PropertyChanged += __ucDocumentLstViewModel_PropertyChanged;
                }

                return __ucDocumentLstViewModel;
            }
        }

        private UcStrCounterAndAccountViewModel __ucStrCounterAndAccountVM;
        public UcStrCounterAndAccountViewModel UcStrCounterAndAccountVM {
            get {
                //Load when using control
                if (__ucStrCounterAndAccountVM == null) {
                    __ucStrCounterAndAccountVM = new UcStrCounterAndAccountViewModel(Visibility.Visible, false, false);
                    __ucStrCounterAndAccountVM.PropertyChanged += __ucStrCounterAndAccountVM_PropertyChanged;
                }
                return __ucStrCounterAndAccountVM;
            }
            set {
                Set(() => UcStrCounterAndAccountVM, ref __ucStrCounterAndAccountVM, value);
            }
        }

        private UcTaskSheetLstViewModel __ucTaskSheetLstViewModel;
        public UcTaskSheetLstViewModel UcTaskSheetLstViewModel {
            get {
                if (__ucTaskSheetLstViewModel == null) {
                    __ucTaskSheetLstViewModel = new UcTaskSheetLstViewModel();
                    __ucTaskSheetLstViewModel.PropertyChanged += __ucTaskSheetLstViewModel_PropertyChanged;
                }

                return __ucTaskSheetLstViewModel;
            }
        }

        private UcTravelPackageViewModel __ucTravelPackageVM;
        public UcTravelPackageViewModel UcTravelPackageVM {
            get {
                //Load when using control
                if (__ucTravelPackageVM == null) {
                    __ucTravelPackageVM = new UcTravelPackageViewModel();
                    __ucTravelPackageVM.PropertyChanged += __ucTravelPackageVM_PropertyChanged;
                }
                return __ucTravelPackageVM;
            }
            set {
                Set(() => UcTravelPackageVM, ref __ucTravelPackageVM, value);
            }
        }

        private Visibility __IsVisAddMode;
        public Visibility IsVisAddMode {
            get { return __IsVisAddMode; }
            set {
                Set(() => IsVisAddMode, ref __IsVisAddMode, value);
            }
        }

        private Visibility __isVisPaymentMethod_DC = Visibility.Collapsed;
        public Visibility IsVisPaymentMethod_DC {
            get { return __isVisPaymentMethod_DC; }
            set { Set(() => IsVisPaymentMethod_DC, ref __isVisPaymentMethod_DC, value); }
        }

        private Visibility _isShowCopy;
        public Visibility IsShowCopy {
            get { return _isShowCopy; }
            set { Set(() => IsShowCopy, ref _isShowCopy, value); }
        }

        private Visibility _isVisPaymentMethod_GC_RC0 = Visibility.Hidden;
        public Visibility IsVisPaymentMethod_GC_RC0 {
            get { return _isVisPaymentMethod_GC_RC0; }
            set { Set(() => IsVisPaymentMethod_GC_RC0, ref _isVisPaymentMethod_GC_RC0, value); }
        }

        public UcDebitDateViewModel __uCDebitDateVM;
        public UcDebitDateViewModel UCDebitDateVM {
            get {
                if (__uCDebitDateVM == null) {
                    __uCDebitDateVM = new UcDebitDateViewModel();
                    __uCDebitDateVM.PropertyChanged += __uCDebitDateVM_PropertyChanged;
                }

                return __uCDebitDateVM;
            }
            set { Set(() => UCDebitDateVM, ref __uCDebitDateVM, value); }
        }
        #endregion PROPERTY

        #region CONSTRUCTOR
        public RoomBookingDtlViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
        }
        #endregion CONSTRUCTOR

        #region OVERRIDE FUNCTIONS
        public override bool Before_CloseCommand() {
            if (!IsDirty && __roomBookingDetailsOldData != null) {
                if (__roomBookingDetailsOldData.wOrderNo != RoomBookingDetailsResultData.wOrderNo ||
                    __roomBookingDetailsOldData.wRemark != RoomBookingDetailsResultData.wRemark ||
                    __roomBookingDetailsOldData.wNoteRemark != RoomBookingDetailsResultData.wNoteRemark ||
                    __roomBookingDetailsOldData.wUseMemberCard != RoomBookingDetailsResultData.wUseMemberCard ||
                    __roomBookingDetailsOldData.wConfirmationNo != RoomBookingDetailsResultData.wConfirmationNo ||
                    __roomBookingDetailsOldData.wCashReceiptNo != RoomBookingDetailsResultData.wCashReceiptNo ||
                    __roomBookingDetailsOldData.wBedType != RoomBookingDetailsResultData.wBedType ||
                    __roomBookingDetailsOldData.wIsConsigned != RoomBookingDetailsResultData.wIsConsigned ||
                    __roomBookingDetailsOldData.wCallCustomer != RoomBookingDetailsResultData.wCallCustomer ||
                    __roomBookingDetailsOldData.wQuickCollectKey != RoomBookingDetailsResultData.wQuickCollectKey ||
                    __roomBookingDetailsOldData.wIsCleaning != RoomBookingDetailsResultData.wIsCleaning ||
                    __roomBookingDetailsOldData.wReGetKeyDate != RoomBookingDetailsResultData.wReGetKeyDate ||
                    __roomBookingDetailsOldData.wNoteRemark != RoomBookingDetailsResultData.wNoteRemark ||
                    __roomBookingDetailsOldData.wSameFloor != RoomBookingDetailsResultData.wSameFloor ||
                    __roomBookingDetailsOldData.wIsConnectedRoom != RoomBookingDetailsResultData.wIsConnectedRoom ||
                    __roomBookingDetailsOldData.wGetKeyMethod != RoomBookingDetailsResultData.wGetKeyMethod ||
                    __roomBookingDetailsOldData.wRoomExpenseState != RoomBookingDetailsResultData.wRoomExpenseState ||
                    __roomBookingDetailsOldData.wTotalAmount != TotalAmount ||
                    __roomBookingDetailsOldData.wActualTotalAmount != RoomBookingDetailsResultData.wActualTotalAmount ||
                    __roomBookingDetailsOldData.wTotalCost != TotalCost)
                    IsDirty = true;
            }
            if (!IsDirty) { IsDirty = ComparePassengerInfoDataChanges(); }
            return base.Before_CloseCommand();
        }

        public override bool Before_SaveCommand() {
            SetRoomBookingDetailObject();
            //LoadCancellationInfo();

            if (!BeforeRoomBookingDetail()) {
                return false;
            }
            if (!BeforeBookingRuslt()) {
                return false;
            }
            if (CheckRoomNumber()) {
                ShowMessage(DialogType.Caution, Lang.wRoomNumber);
                return false;
            }
            __isSave = true;
            if (IsDisplayRoomAllotment)
                AmountCalculations();

            if ((TotalAmount == 0 || TotalCost == 0 || RoomBookingDetailsResultData.wActualTotalAmount == 0) && RoomBookingDetailsResultData.wBookingStatus != "RF"
                && HotelCheckInListData != null && HotelCheckInListData.Count > 0) {
                TotalAmount = HotelCheckInListData.Sum(x => x.wPrice);
                TotalCost = HotelCheckInListData.Sum(x => x.wCost);
                ExpenseAmountCalculations();

            }

            if (!__isSave)
                return false;

            ShowAddionalExpInProgressMsg(true);

            return base.Before_SaveCommand();
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            if (!pRtnType.Equals(PopupResultType.Cancel)) {
                switch (pFunctionCd.ToUpper()) {
                    case ViewModelCode.ADDITIONALEXPENSEDTL:
                        List<AdditionalExpensesDetails> tmpGridList = new List<AdditionalExpensesDetails>();
                        if (ucAdditionalExpensesLstVM.AdditionalExpensesList != null) {
                            tmpGridList = ucAdditionalExpensesLstVM.AdditionalExpensesList;
                        }
                        ucAdditionalExpensesLstVM.AdditionalExpensesList = null;
                        AdditionalExpensesModel output = pRtn.bData as AdditionalExpensesModel;
                        output.pAdditionalExpensesDetails.wDebitAccount = __wDebitAccountName;
                        tmpGridList.Add(output.pAdditionalExpensesDetails);
                        ucAdditionalExpensesLstVM.AdditionalExpensesList = tmpGridList;
                        CalculateAdditionalAmount();
                        break;
                }
            }

            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }

        public async override void Preload() {
            this.elderActionType = ParamIn.bActionType;

            //Set user controls init state to true
            UcStrCounterAndAccountVM.IsInitState = true;

            string _bookingNo;
            IsBusy = true;

            //工作日誌、不達標【相關訂務】
            if (ParamIn.bActionType == ActionType.UPDATE) {
                ParamIn.bData = null;
                var result = await Task.Factory.StartNew(() => this.__repository.GetRoomBookingDetails(new GetRoomBookingDetailsRt {
                    pRoomBookingRID = ParamIn.bRowID,
                    bLangCd = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                }));
                if (result.msg == "OK") {
                    if (result.wLst?.Any() == true) {
                        ParamIn.bData = result.wLst.FirstOrDefault();
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, result.msg);
                }

                //No Record, close the detail window
                if (ParamIn.bData == null) {
                    base.PopupClose();
                    return;
                }
            }

            //UcStrCounterAndAccountVM = new UcStrCounterAndAccountViewModel(Visibility.Visible, false, false);
            UcStrCounterAndAccountVM.IsVisibleDebitAccount = Visibility.Visible;
            UcStrCounterAndAccountVM.IsUpdate = false;
            UcStrCounterAndAccountVM.LoadData(false);
            UcStrCounterAndAccountVM.IsDebitAgentEnabled = false;

            UcStrCounterAndAccountVM.IsUpdate = false;
            UcStrCounterAndAccountVM.IsEnable = true;
            IsDisplayRoomAllotment = true;
            UcBookingRelatedExpTranVM.IsVisible = true;
            Set_CommandEnable(CommandLst.ResetCommand, false);
            //Set_CommandEnable(CommandLst.SaveCommand, true);
            Set_CommandEnable(CommandLst.ResetCommand, false);
            Set_CommandEnable(CommandLst.SearchCommand, false);
            Set_CommandEnable(CommandLst.PreviewCommand, false);
            Set_CommandEnable(CommandLst.SavePrintCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.ExportCommand, false);
            Set_CommandEnable(CommandLst.ApproveCommand, false);
            GetRoomBookingDetailsResult tempRoomBookingDetailsResultData = new GetRoomBookingDetailsResult();
            GetBookingHotelResult tempRoomBookingHotelResult = new GetBookingHotelResult();
            //重做copy 功能
            //if (!ParamIn.bActionType.Equals(ActionType.COPY)) {
            if (RoomBookingDetailsResultData == null && ParamIn.bData.GetType().Name == "GetRoomBookingDetailsResult") {
                ParamIn.bData = RollsMary.Share.Utils.CastWithPropertyNames<GetRoomBookingDetailsResult>(ParamIn.bData);
            }

            RoomBookingDetailsResultData = (ParamIn.bData as GetRoomBookingDetailsResult);
            if (RoomBookingDetailsResultData == null)
                RoomBookingDetailsResultData = new GetRoomBookingDetailsResult();

            // For SMS Checking
            __RoomBookingDetailsResultOriData = new GetRoomBookingDetailsResult();

            __RoomBookingDetailsResultOriData = (GetRoomBookingDetailsResult)RollsMary.Share.Utils.CloneObject(RoomBookingDetailsResultData);

            //}
            //else {
            //    tempRoomBookingDetailsResultData = new GetRoomBookingDetailsResult();
            //    tempRoomBookingDetailsResultData = (ParamIn.bData as GetRoomBookingDetailsResult);
            //    RoomBookingDetailsResultData = new GetRoomBookingDetailsResult();
            //    if (tempRoomBookingDetailsResultData != null) {
            //        RoomBookingDetailsResultData.wHotelBookingRid = tempRoomBookingDetailsResultData.wHotelBookingRid;
            //    }
            //    __RoomBookingDetailsResultOriData = new GetRoomBookingDetailsResult();
            //    __RoomBookingDetailsResultOriData = (GetRoomBookingDetailsResult)RollsMary.Share.Utils.CloneObject(RoomBookingDetailsResultData);

            //}
            if (ParamIn.bActionType.Equals(ActionType.COPY)) {
                RoomBookingDetailsResultData.wHotelBookingRid = (ParamIn.bData as ActionRoomBookingDetailsRt).pSetRoomBookingDetailsResult.wHotelBookingRid;
            }
            List<Task> _taskList = new List<Task>();
            _taskList.Add(Task.Factory.StartNew(() => LoadDropDown()));

            GetBookingHotelRt _rt = new GetBookingHotelRt() {
                bPageNum = 1,
                bPageSize = 999,
                pHotelBookingRid = RoomBookingDetailsResultData.wHotelBookingRid,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };
            GetBookingHotelRp _hotelBookingResponse = await __repository.GetBookingHotelAsync(_rt);
            if (_hotelBookingResponse.msg == "OK") {
                //重做copy 功能
                //if (!ParamIn.bActionType.Equals(ActionType.COPY)) {
                _bookingNo = string.Format("{0}-{1}", RoomBookingDetailsResultData.wRefNo, RoomBookingDetailsResultData.wBookingSeqNo.ToString("D3"));
                if (!string.IsNullOrWhiteSpace(_bookingNo))
                    BookingNumber = _bookingNo;
                GetBookingHotelResult[] _lst = _hotelBookingResponse.wLst;
                if (_lst.Count() > 0) {
                    RoomBookingHotelResult = new ObservableCollection<GetBookingHotelResult>(_lst)[0];
                    if (tempRoomBookingDetailsResultData != null)  //在此必須要用房間的值替換 hotel 中的值，否則會令房間類型變沒
                        RoomBookingHotelResult.wUseTravelAgency = tempRoomBookingDetailsResultData.wUseAgencyAllotment;
                }
                await LoadBookingData();
                if (string.IsNullOrEmpty(RoomBookingDetailsResultData.wBedType) || string.IsNullOrWhiteSpace(RoomBookingDetailsResultData.wBedType))
                    RoomBookingDetailsResultData.wBedType = RoomBookingHotelResult.wBedType;
                BookingNumber = RoomBookingHotelResult.wRefNo;
                DisplayAgencyHotel = (RoomBookingHotelResult.wIsAgentHotel == 'Y');
                UseAgencyAllotment = (RoomBookingHotelResult.wUseTravelAgency == 'Y');
                SelectedPaymentMethod = RoomBookingHotelResult.wPaymentMethod;
                tempPaymentMethod = RoomBookingHotelResult.wPaymentMethod;
                CheckInDate = RoomBookingHotelResult.wStartDate;
                CheckOutDate = RoomBookingHotelResult.wEndDate;
                DayOfStay = RoomBookingHotelResult.wDayOfStay;
                if (string.IsNullOrEmpty(RoomBookingDetailsResultData.wRemark) || string.IsNullOrWhiteSpace(RoomBookingDetailsResultData.wRemark))
                    RoomBookingDetailsResultData.wRemark = RoomBookingHotelResult.wRemark;
                //}
                //else {
                //    GetBookingHotelResult[] _lst = _hotelBookingResponse.wLst;
                //    tempRoomBookingHotelResult = new GetBookingHotelResult();
                //    RoomBookingHotelResult = tempRoomBookingHotelResult;
                //    tempRoomBookingHotelResult = new ObservableCollection<GetBookingHotelResult>(_lst)[0];
                //    LoadBookingDataCopy(tempRoomBookingHotelResult, tempRoomBookingDetailsResultData);

                //    _bookingNo = string.Format("{0}-{1}", tempRoomBookingDetailsResultData.wRefNo, tempRoomBookingDetailsResultData.wBookingSeqNo.ToString("D3"));
                //    //RoomBookingDetailsResultData.wRefNo = tempRoomBookingDetailsResultData.wRefNo;
                //    RoomBookingDetailsResultData.wBookingSeqNo = tempRoomBookingDetailsResultData.wBookingSeqNo;
                //    if (!string.IsNullOrWhiteSpace(_bookingNo)) {
                //        BookingNumber = _bookingNo;
                //    }

                //    if (string.IsNullOrEmpty(RoomBookingDetailsResultData.wBedType) || string.IsNullOrWhiteSpace(RoomBookingDetailsResultData.wBedType)) {
                //        RoomBookingHotelResult.wBedType = tempRoomBookingHotelResult.wBedType;
                //        RoomBookingDetailsResultData.wBedType = RoomBookingHotelResult.wBedType;
                //    }
                //    RoomBookingHotelResult.wIsAgentHotel = tempRoomBookingHotelResult.wIsAgentHotel;
                //    RoomBookingHotelResult.wUseTravelAgency = tempRoomBookingHotelResult.wUseTravelAgency;
                //    RoomBookingHotelResult.wPaymentMethod = tempRoomBookingHotelResult.wPaymentMethod;
                //    tempPaymentMethod = tempRoomBookingHotelResult.wPaymentMethod;
                //    RoomBookingHotelResult.wStartDate = tempRoomBookingHotelResult.wStartDate;
                //    RoomBookingHotelResult.wEndDate = tempRoomBookingHotelResult.wEndDate;
                //    RoomBookingHotelResult.wDayOfStay = tempRoomBookingHotelResult.wDayOfStay;
                //    //RoomBookingDetailsResultData.wTotalCost = tempRoomBookingDetailsResultData.wTotalCost;
                //    //RoomBookingDetailsResultData.wTotalAmount = tempRoomBookingDetailsResultData.wTotalAmount;
                //    DisplayAgencyHotel = (RoomBookingHotelResult.wIsAgentHotel == 'Y');
                //    UseAgencyAllotment = (RoomBookingHotelResult.wUseTravelAgency == 'Y');
                //    SelectedPaymentMethod = RoomBookingHotelResult.wPaymentMethod;
                //    CheckInDate = RoomBookingHotelResult.wStartDate;
                //    CheckOutDate = RoomBookingHotelResult.wEndDate;
                //    DayOfStay = RoomBookingHotelResult.wDayOfStay;
                //    //TotalCost = RoomBookingDetailsResultData.wTotalCost;
                //    //TotalAmount = RoomBookingDetailsResultData.wTotalAmount;

                //    if (string.IsNullOrEmpty(RoomBookingDetailsResultData.wRemark) || string.IsNullOrWhiteSpace(RoomBookingDetailsResultData.wRemark)) {
                //        RoomBookingHotelResult.wRemark = tempRoomBookingHotelResult.wRemark;
                //        RoomBookingDetailsResultData.wRemark = RoomBookingHotelResult.wRemark;
                //    }

                //}
                //set login info service counter 的 Currency
                //RoomBookingDetailsResultData.wCurrCode = SysInfo.mServiceCounter.Where(x => x.RowID == LoginInfo.wServiceCounterRid).Select(y => y.wCurrCode).FirstOrDefault();
                //if (RoomBookingDetailsResultData.wCurrCode == null) {
                //    if (!string.IsNullOrEmpty(LoginInfo.wCurrCode)) {
                //        RoomBookingDetailsResultData.wCurrCode = LoginInfo.wCurrCode;
                //    } else {
                RoomBookingDetailsResultData.wCurrCode = "HKD";
                //    }
                //}
                //RoomBookingDetailsResultData.wCurrCode = LoginInfo.wCurrCode;

                IsVisAddMode = Visibility.Collapsed;
                IsShowCopy = Visibility.Hidden;
                if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                    LoadServiceCounterData();
                    RoomBookingDetailsResultData.wCounterRid = LoginInfo.wServiceCounterRid;
                    RoomBookingDetailsResultData.wBookingStatus = Status = "P";
                    RoomBookingDetailsResultData.wTravelAgencyRid = RoomBookingHotelResult.wTravelAgencyRid;
                    //獲取取匙密碼
                    string _pGetKeyPasscode = string.Empty;
                    __repository.CheckRoomKeyPasscode(ref _pGetKeyPasscode);
                    RoomBookingDetailsResultData.wGetKeyPasscode = _pGetKeyPasscode;

                    UcStrCounterAndAccountVM.IsEditMode = true;
                    RoomBookingDetailsResultData.wGetKeyMethod = "1";
                    UCDebitDateVM.IsEnable = true;
                    RoomBookingDetailsResultData.wBookingStatus = "P";
                    var roomDetails = ParamIn.bData as GetRoomBookingDetailsResult;
                    if (roomDetails != null && !string.IsNullOrWhiteSpace(roomDetails.wHotelName))
                        __selectedHotelRid = Convert.ToInt64(this.HotelLst?.FirstOrDefault(hotel => hotel.Title.StartsWith(roomDetails.wHotelName.Split(',').First()))?.Key ?? "0");
                    __IsCheckAvailability = true;
                } else if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                    //暂时隐藏
                    if (LoginInfo.RoleFunctionList.Where(q => q.wFunctionCd == FunctionCd && q.wActionType == "COPY" && q.wActionType != "MENU").Any()) {
                        IsShowCopy = Visibility.Visible;
                    }
                    UCDebitDateVM.Status = RoomBookingDetailsResultData.wBookingStatus;
                    UcStrCounterAndAccountVM.IsEditMode = true;
                    Status = RoomBookingDetailsResultData.wBookingStatus.Trim();
                    LoadUnQualifiedReasonDropDown();
                    UCDebitDateVM.wCancelReason = RoomBookingDetailsResultData.wCancelReasonCd;
                    UCDebitDateVM.wOtherReason = RoomBookingDetailsResultData.wOtherReason;
                    RoomNumber = RoomBookingDetailsResultData.wRoomNo;
                    BookingNumber = BookingNumber.Split('-')[0];
                    DisplayAgencyHotel = (RoomBookingDetailsResultData.wDisplayAgencyHotel == 'Y');
                    UseAgencyAllotment = (RoomBookingDetailsResultData.wUseAgencyAllotment == 'Y');
                    SelectedPaymentMethod = RoomBookingDetailsResultData.wPaymentMethod;
                    CheckInDate = RoomBookingDetailsResultData.wStartDate;
                    CheckOutDate = RoomBookingDetailsResultData.wEndtDate;
                    TotalCost = RoomBookingDetailsResultData.wTotalCost;
                    TotalAmount = RoomBookingDetailsResultData.wTotalAmount;
                    DayOfStay = RoomBookingDetailsResultData.wDayOfStay;
                    IsIncludeBreakfast = RoomBookingDetailsResultData.wIncludeBreakfast;
                    IsUseExtraAllotment = (RoomBookingDetailsResultData.wUseExtraAllotment == 'Y');
                    IsUseUpAllotment = RoomBookingDetailsResultData.wUseUpAllotment == 'Y' ? 'Y' : 'N';
                    //Travel Package
                    UcTravelPackageVM.IsUseTravelPackage = RoomBookingDetailsResultData.wUseTravelPkg == 'Y' ? true : false;
                    UcTravelPackageVM.wTravePkgRid = RoomBookingDetailsResultData.wTravelPkgRid.ToString();
                    UcTravelPackageVM.wEventCodeRid = RoomBookingDetailsResultData.wEventCodeRid;
                    if (UcTravelPackageVM.EventCodeLst != null && UcTravelPackageVM.EventCodeLst.Count > 0 && UcTravelPackageVM.wEventCodeRid > 0) {
                        UcTravelPackageVM.SelectedEventCode = UcTravelPackageVM.EventCodeLst.Where(obj => obj.Key == UcTravelPackageVM.wEventCodeRid.ToString()).FirstOrDefault();
                    }
                    //
                    UCDebitDateVM.UcUpdatedbyVM.wUpdByCName = RoomBookingDetailsResultData.wUpdByCName;
                    UCDebitDateVM.UcUpdatedbyVM.wUpdDt = RoomBookingDetailsResultData.wUpdDt;
                    UCDebitDateVM.UcUpdatedbyVM.wCreateDate = RoomBookingDetailsResultData.wCrtDt;
                    UCDebitDateVM.UcUpdatedbyVM.wCreatedByCName = RoomBookingDetailsResultData.wCreatedByCName;
                    UCDebitDateVM.UcUpdatedbyVM.IsShow = true;
                    // Load Additional Expenses.
                    if ((ParamIn.bData as GetRoomBookingDetailsResult) != null && (ParamIn.bData as GetRoomBookingDetailsResult).RowID > 0) {
                        _taskList.Add(Task.Factory.StartNew(() => LoadAdditionalExpenseDetails(RoomBookingDetailsResultData.RowID)));
                        _taskList.Add(Task.Factory.StartNew(() => LoadPassengerInfo(RoomBookingDetailsResultData.RowID)));
                        _taskList.Add(Task.Factory.StartNew(() => LoadChangeCheckInDateData(RoomBookingDetailsResultData.RowID)));
                        _taskList.Add(Task.Factory.StartNew(() => LoadCheckInRecordData(RoomBookingDetailsResultData.RowID)));
                    }
                    //This is because sometimes RoomName was not populating.
                    __selectedHotelRid = RoomBookingDetailsResultData.wHotelRid;
                    __selectedRoomid = RoomBookingDetailsResultData.wHotelRoomRid;

                    AllotmentGroupRid = RoomBookingDetailsResultData.wAllotmentGroupRid;
                    //UC TaskSheetLst
                    if ((ParamIn.bData as GetRoomBookingDetailsResult).RowID > 0) {
                        IsVisAddMode = Visibility.Visible;
                        TaskSheetLstRt.pRelatedRid = (ParamIn.bData as GetRoomBookingDetailsResult).RowID;
                        TaskSheetLstRt.pRelatedType = "eBookingRoom";
                        // Related Document
                        GetDocumentByRefTableRt.pRefRID = (ParamIn.bData as GetRoomBookingDetailsResult).RowID;
                        GetDocumentByRefTableRt.pRefTable = "eBookingRoom";

                        //璶эノHotelwBookingRid, RoomΤ琂 BookingRid, o━ノ
                        //UcBookingRelatedExpTranVM.BookingRid = (ParamIn.bData as GetRoomBookingDetailsResult).wBookingRid;
                        UcBookingRelatedExpTranVM.BookingRid = RoomBookingHotelResult.wBookingRid;
                        UcBookingRelatedExpTranVM.BookingRoomRid = (ParamIn.bData as GetRoomBookingDetailsResult).RowID;
                        UcBookingRelatedExpTranVM.LangCd = LoginInfo.wUsrSysLang;
                        UcBookingRelatedExpTranVM.Status = 'A';
                        UcBookingRelatedExpTranVM.LoadData();

                        UcCashTransferVM.BookingRid = RoomBookingDetailsResultData.wBookingRid;
                        await UcCashTransferVM.LoadData();
                    }
                    //IsLockPage = ((LoginInfo.wServiceCounterRid != (ParamIn.bData as GetRoomBookingDetailsResult).wCounterRid) && !IsCentralServiceCounter());
                    //所以场馆的人都可以編輯，就不要lock單，
                    //IsLockPage = LoginInfo.wServiceCounterRid != (ParamIn.bData as GetRoomBookingDetailsResult).wReqCounterRid;
                    __IsCheckAvailability = Status == "P";

                    //如果該條record是昨天createb，按金 = 0 ,訂單 = 處理中，按金日期= 昨天的日期，但今天再開的時候，就要自動update至今天的日期
                    if (BookingResultData?.wDepositAmt == 0 && RoomBookingDetailsResultData?.wBookingStatus == "P") {
                        BookingResultData.wDepositDebitDt = DateTime.Now.Date;
                        UcStrCounterAndAccountVM.wDepositDebitDate = DateTime.Now.Date;
                    }

                    Set_ViewModel();
                } else if (ParamIn.bActionType.Equals(ActionType.COPY)) {
                    LoadServiceCounterData();
                    RoomBookingDetailsResultData.wBookingStatus = Status = "P";
                    Random generator = new Random();
                    RoomBookingDetailsResultData.wGetKeyPasscode = generator.Next(0, 1000000).ToString("D6");
                    UcStrCounterAndAccountVM.IsEditMode = true;
                    UCDebitDateVM.IsEnable = true;
                    RoomBookingDetailsResultData.wBookingStatus = "P";
                    ActionRoomBookingDetailsRt tempActionRoomBookingData = (ParamIn.bData as ActionRoomBookingDetailsRt);
                    if (tempActionRoomBookingData != null) {
                        //Load 场馆及户口
                        await LoadBookingDataCopy(tempActionRoomBookingData);
                        if (tempActionRoomBookingData.pSetRoomBookingDetailsResult != null) {
                            //Load 旅游套票
                            RoomBookingDetailsResultData.wTravelAgencyRid = tempActionRoomBookingData.pSetRoomBookingDetailsResult.wTravelAgencyRid;
                            UcTravelPackageVM.IsUseTravelPackage = tempActionRoomBookingData.pSetRoomBookingDetailsResult.wUseTravelPkg == 'Y' ? true : false;
                            UcTravelPackageVM.wTravePkgRid = tempActionRoomBookingData.pSetRoomBookingDetailsResult.wTravelPkgRid.ToString();
                            UcTravelPackageVM.wEventCodeRid = tempActionRoomBookingData.pSetRoomBookingDetailsResult.wEventCodeRid;
                            if (UcTravelPackageVM.EventCodeLst != null && UcTravelPackageVM.EventCodeLst.Count > 0 && UcTravelPackageVM.wEventCodeRid > 0) {
                                UcTravelPackageVM.SelectedEventCode = UcTravelPackageVM.EventCodeLst.Where(obj => obj.Key == UcTravelPackageVM.wEventCodeRid.ToString()).FirstOrDefault();
                            }
                            //Load 预定资料
                            SelectedPaymentMethod = tempActionRoomBookingData.pSetRoomBookingDetailsResult.wPaymentMethod;
                            RoomBookingDetailsResultData.wOrderNo = tempActionRoomBookingData.pSetRoomBookingDetailsResult.wOrderNo;
                            __selectedHotelRid = RoomBookingDetailsResultData.wHotelRid = tempActionRoomBookingData.pSetRoomBookingDetailsResult.wHotelRid;
                            __selectedRoomid = tempActionRoomBookingData.pSetRoomBookingDetailsResult.wHotelRoomRid;
                            UseAgencyAllotment = tempActionRoomBookingData.pSetRoomBookingDetailsResult.wUseAgencyAllotment == 'Y';
                            AllotmentGroupRid = tempActionRoomBookingData.pSetRoomBookingDetailsResult.wAllotmentGroupRid;
                            CheckInDate = tempActionRoomBookingData.pSetRoomBookingDetailsResult.wStartDate;
                            CheckOutDate = tempActionRoomBookingData.pSetRoomBookingDetailsResult.wEndtDate;
                            TotalAmount = tempActionRoomBookingData.pSetRoomBookingDetailsResult.wTotalAmount;
                            RoomBookingDetailsResultData.wActualTotalAmount = tempActionRoomBookingData.pSetRoomBookingDetailsResult.wActualTotalAmount;
                            RoomBookingDetailsResultData.wRemark = tempActionRoomBookingData.pSetRoomBookingDetailsResult.wRemark;
                            RoomBookingDetailsResultData.wCashReceiptNo = tempActionRoomBookingData.pSetRoomBookingDetailsResult.wCashReceiptNo;
                            RoomBookingDetailsResultData.wTravelAgencyRid = tempActionRoomBookingData.pSetRoomBookingDetailsResult.wTravelAgencyRid;
                            DisplayAgencyHotel = tempActionRoomBookingData.pSetRoomBookingDetailsResult.wDisplayAgencyHotel == 'Y';
                            BookingNumber = BookingNumber.Split('-')[0];
                            IsUseExtraAllotment = tempActionRoomBookingData.pSetRoomBookingDetailsResult.wUseExtraAllotment == 'Y';
                            IsUseUpAllotment = tempActionRoomBookingData.pSetRoomBookingDetailsResult.wUseUpAllotment;
                            RoomBookingDetailsResultData.wBedType = tempActionRoomBookingData.pSetRoomBookingDetailsResult.wBedType;
                            RoomBookingDetailsResultData.wConfirmationNo = tempActionRoomBookingData.pSetRoomBookingDetailsResult.wConfirmationNo;
                            IsIncludeBreakfast = tempActionRoomBookingData.pSetRoomBookingDetailsResult.wIncludeBreakfast;
                            DayOfStay = tempActionRoomBookingData.pSetRoomBookingDetailsResult.wDayOfStay;
                            TotalCost = tempActionRoomBookingData.pSetRoomBookingDetailsResult.wTotalCost;
                            RoomBookingDetailsResultData.wUseMemberCard = tempActionRoomBookingData.pSetRoomBookingDetailsResult.wUseMemberCard;
                            RoomBookingDetailsResultData.wCheckoutRemarks = tempActionRoomBookingData.pSetRoomBookingDetailsResult.wCheckoutRemarks;
                            //Load 其他资料
                            RoomNumber = tempActionRoomBookingData.pSetRoomBookingDetailsResult.wRoomNo;
                            RoomBookingDetailsResultData.wGetKeyMethod = tempActionRoomBookingData.pSetRoomBookingDetailsResult.wGetKeyMethod;
                            RoomBookingDetailsResultData.wReGetKeyDate = tempActionRoomBookingData.pSetRoomBookingDetailsResult.wReGetKeyDate;
                            RoomBookingDetailsResultData.wSameFloor = tempActionRoomBookingData.pSetRoomBookingDetailsResult.wSameFloor;
                            RoomBookingDetailsResultData.wRoomExpenseState = tempActionRoomBookingData.pSetRoomBookingDetailsResult.wRoomExpenseState;
                            RoomBookingDetailsResultData.wIsConsigned = tempActionRoomBookingData.pSetRoomBookingDetailsResult.wIsConsigned;
                            RoomBookingDetailsResultData.wCallCustomer = tempActionRoomBookingData.pSetRoomBookingDetailsResult.wCallCustomer;
                            RoomBookingDetailsResultData.wQuickCollectKey = tempActionRoomBookingData.pSetRoomBookingDetailsResult.wQuickCollectKey;
                            RoomBookingDetailsResultData.wIsCleaning = tempActionRoomBookingData.pSetRoomBookingDetailsResult.wIsCleaning;
                            RoomBookingDetailsResultData.wNoteRemark = tempActionRoomBookingData.pSetRoomBookingDetailsResult.wNoteRemark;
                            RoomBookingDetailsResultData.wIsConnectedRoom = tempActionRoomBookingData.pSetRoomBookingDetailsResult.wIsConnectedRoom;
                        }
                    }
                    ParamIn.bActionType = ActionType.INSERT;
                }
                ParamOut = ParamIn;
                IsEnable = true;
                wCreatedBy = LoginInfo.wUserId;
                KeepOldValues();

                Task.WaitAll(_taskList.ToArray());
                if (__selectedHotelRid > 0 && HotelLst != null && HotelLst.Count > 0)
                    SelectedHotel = HotelLst.Where(obj => obj.Key == __selectedHotelRid.ToString()).FirstOrDefault();
                if (AllotmentGroupRid > 0 && AllotmentRoomNameLst != null && AllotmentRoomNameLst.Count > 0)
                    SelectedAllotmentRoom = AllotmentRoomNameLst.Where(obj => obj.Key == AllotmentGroupRid.ToString()).FirstOrDefault();
                if (__selectedRoomid > 0 && RoomLst != null && RoomLst.Count > 0) {
                    if (RoomLst.Where(obj => obj.Key == __selectedRoomid.ToString()) != null)
                        SelectedRoom = RoomLst.Where(obj => obj.Key == __selectedRoomid.ToString()).FirstOrDefault();
                }
                //if (!string.IsNullOrEmpty(RoomBookingDetailsResultData.wHotelRoomName) && RoomLst != null && RoomLst.Count > 0)
                //    SelectedRoom = RoomLst.Where(obj => obj.Title.Contains(RoomBookingDetailsResultData.wHotelRoomName)).FirstOrDefault();

                //SMS
                __originalBookingStatus = __RoomBookingDetailsResultOriData.wBookingStatus;

                EnableDisableControls();
                if (Status == "RF") {
                    UCDebitDateVM.IsEnableCancelDebitDate = false;
                }
                if (IsLockPage) {
                    LockPage();
                }

                if (ParamIn != null) {
                    this.PageActionType = ParamIn.bActionType;

                    if (UcStrCounterAndAccountVM != null)
                        UcStrCounterAndAccountVM.PageActionType = this.PageActionType;
                }
            }
            if (TravelAgencyLst != null && TravelAgencyLst.Count > 0 && RoomBookingDetailsResultData.wTravelAgencyRid > 0) {
                SelectedSupplier = TravelAgencyLst.Where(obj => obj.Key == RoomBookingDetailsResultData.wTravelAgencyRid.ToString()).FirstOrDefault();
            }
            if (SelectedPaymentMethod == "DC" && UcCashTransferVM != null && UcCashTransferVM.CashTransferLst_UserControlData != null && UcCashTransferVM.CashTransferLst_UserControlData.Count > 0)
                IsPaymentMethod_DC = false;
            UcStrCounterAndAccountVM.IsInitState = false;
            IsBusy = false;
            IsDirty = false;
            this.IsBookingInProcess = (RoomBookingDetailsResultData?.wBookingStatus ?? "P") == "P";
            base.Preload();
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            switch (pFunctionCd) {
                case "ADDITIONALEXPENSESLST":
                    OnDeleteAdditionalExpenseData(pParam.bData as AdditionalExpensesDetails);
                    break;

                case "BOOKINGCHECKINPASSENGERLST":
                    OnDeletePassengerInfoData(pParam.bData as GetPassengerDetailsByBookingId_BookingResult);
                    break;
            }
        }

        public override void Run_CancelCheckOutCommand() {
            if (Status == "RF") {
                this.TotalAmount = __roomBookingDetailsOldData.wTotalAmount;
                this.TotalCost = __roomBookingDetailsOldData.wTotalCost;
                UCDebitDateVM.IsCancelVisible = false;
                UCDebitDateVM.IsCancelDebitVisible = false;
            }

            Status = "CI";
            RoomBookingDetailsResultData.wBookingStatus = Status;
            RoomBookingDetailsResultData.wHasStaffGetKey = 'Y';
            RoomBookingDetailsResultData.wHasClientGetKey = 'Y';
        }

        public override void Run_CancelCommand() {
            Status = "CL";
            RoomBookingDetailsResultData.wBookingStatus = Status;

            LoadCancellationInfo();
            UCDebitDateVM.IsCancelDebitVisible = false;
            UCDebitDateVM.IsCancelVisible = true;
        }

        public override void Run_ChangeCheckInCommand() {
            AddChangeCheckInDatePage();
        }

        public override void Run_CheckOutCommand() {
            if (Status == "RF") {
                this.TotalAmount = __roomBookingDetailsOldData.wTotalAmount;
                this.TotalCost = __roomBookingDetailsOldData.wTotalCost;
                UCDebitDateVM.IsCancelVisible = false;
                UCDebitDateVM.IsCancelDebitVisible = false;
            }

            Status = "CO";

            //在房间预订做加上了一个 退房備註field  所以就不需要了 弹出框了
            //GetTaskSheetResult _taskSheet = new GetTaskSheetResult();
            //_taskSheet.wRelatedRid = RoomBookingDetailsResultData.RowID;
            //_taskSheet.wRelatedType = "eBookingRoom";
            //_taskSheet.wTaskType = "002";
            //_taskSheet.wSubTaskType = "002997";
            //_taskSheet.wRemark = string.Format(Lang.txtCollectKeyRemarkTemplate.Replace("\\r\\n", Environment.NewLine),
            //   RollsMary.Share.Utils.Now.ToString(ConstantString.STR_DATETIME),
            //   Lang.wCheckoutRemarks,
            //   RollsMary.Share.Global.OptionLst.DepartmentLst.OptionsAll.Where(dept => dept.Key == LoginInfo.wDept).Select(dept => dept.Title).FirstOrDefault(),
            //   LoginInfo.wUserId);
            //CreatePopup("CRM.Share.dll",
            //                   "CRM.Share.View.Popup.PopupTaskSheetView",
            //                   "",
            //                   new ModelBase() {
            //                       bActionType = ActionType.INSERT,
            //                       bData = _taskSheet,
            //                       bPageActionType = "CLIENT"
            //                   },
            //                   false,
            //                   ActionType.INSERT);

            //load uc tasksheet
            TaskSheetLstRt.pRelatedRid = 0;
            TaskSheetLstRt.pRelatedRid = RoomBookingDetailsResultData.RowID;
            TaskSheetLstRt.pRelatedType = "eBookingRoom";
            RoomBookingDetailsResultData.wBookingStatus = Status;
        }

        public override void Run_ConfirmPaymentCommand() {
            string tempStatus = Status;
            Status = "C";
            RoomBookingDetailsResultData.wBookingStatus = Status;
            if (!BeforeRoomBookingDetail() || !BeforeBookingRuslt()) {
                Status = tempStatus;
                RoomBookingDetailsResultData.wBookingStatus = Status;
                return;
            } else {
                __IsCheckAvailability = true;
                UcStrCounterAndAccountVM.wDepositAmt = 0;
                UCDebitDateVM.IsOtherReasonVisible = false;
                UCDebitDateVM.IsCancelVisible = false;
            }
        }

        public override void Run_RefundCommand() {
            Status = "RF";
            RoomBookingDetailsResultData.wBookingStatus = Status;
            //如果是退款状态，需要成总值和成本归零
            this.TotalAmount = 0;
            this.TotalCost = 0;

            LoadCancellationInfo();
            UCDebitDateVM.IsCancelVisible = true;
            UCDebitDateVM.IsCancelDebitVisible = true;
        }

        public override bool Run_CounterCollectKeyCommand() {
            if (Status == "RF") {
                this.TotalAmount = __roomBookingDetailsOldData.wTotalAmount;
                this.TotalCost = __roomBookingDetailsOldData.wTotalCost;
                UCDebitDateVM.IsCancelVisible = false;
                UCDebitDateVM.IsCancelDebitVisible = false;
            }

            if (Status != "CI")
                Status = "C";

            bool flag = false;
            if (Before_SaveCommand()) {
                this.LoadUserInfo();

                GetTaskSheetResult _taskSheet = new GetTaskSheetResult();
                _taskSheet.wRelatedRid = RoomBookingDetailsResultData.RowID;
                _taskSheet.wRelatedType = "eBookingRoom";
                _taskSheet.wTaskType = "002";
                _taskSheet.wSubTaskType = "002999";
                _taskSheet.wRemark = string.Format(Lang.txtCollectKeyRemarkTemplate.Replace("\\r\\n", Environment.NewLine),
                    RollsMary.Share.Utils.Now.ToString(ConstantString.STR_DATETIME),
                    RoomBookingDetailsResultData.wGetKeyMethod == "1" ? Lang.txtServiceCollectKeyRemark : RoomBookingDetailsResultData.wGetKeyMethod == "2" ? Lang.txtHotelCollectKeyRemark : Lang.txtServiceCollectKeyRemark,
                    RollsMary.Share.Global.OptionLst.DepartmentLst.OptionsAll.Where(dept => dept.Key == LoginInfo.wDept).Select(dept => dept.Title).FirstOrDefault(),
                    LoginInfo.wCName, LoginInfo.wUserId);

                flag = CreatePopup("CRM.Share.dll",
                                    "CRM.Share.View.Popup.PopupTaskSheetView",
                                    "",
                                    new ModelBase() {
                                        bActionType = ActionType.INSERT,
                                        bData = _taskSheet
                                    },
                                    false,
                                    ActionType.INSERT);
                if (flag) {
                    RoomBookingDetailsResultData.wBookingStatus = Status;
                    IsCounterKeyVisible = false;
                    wHasStaffGetKey = RoomBookingDetailsResultData.wHasStaffGetKey = 'Y';

                    Run_SaveCommand();

                    //Send sms
                    List<RollsMary.Share.Models.SMS.SetSMSModel> smsModelList = new List<RollsMary.Share.Models.SMS.SetSMSModel>();
                    RollsMary.Share.Models.SMS.SetSMSModel _smsModel = new RollsMary.Share.Models.SMS.SetSMSModel();
                    _smsModel.RowID = RoomBookingDetailsResultData.RowID;                  // Must be a key
                                                                                           /*
                                                                                           _smsModel.SMSType = (RoomBookingDetailsResultData.wGetKeyMethodCode == "1" && (RoomBookingDetailsResultData.IsExtension ?? false)) ? SMSTemplateType.SMS_CRM_ROOMBOOKING_EXTCOUNTERCOLLECTKEY :
                                                                                                               (RoomBookingDetailsResultData.wGetKeyMethodCode == "2" && (RoomBookingDetailsResultData.IsExtension ?? false)) ? SMSTemplateType.SMS_CRM_ROOMBOOKING_EXTHOTELCOLLECTKEY :
                                                                                                               RoomBookingDetailsResultData.wGetKeyMethodCode == "1" ? SMSTemplateType.SMS_CRM_ROOMBOOKING_COUNTERCOLLECTKEY :
                                                                                                               RoomBookingDetailsResultData.wGetKeyMethodCode == "2" ? SMSTemplateType.SMS_CRM_ROOMBOOKING_HOTELCOLLECTKEY :
                                                                                                               (RoomBookingDetailsResultData.wGetKeyMethodCode == "" && (RoomBookingDetailsResultData.IsExtension ?? false)) ? SMSTemplateType.SMS_CRM_ROOMBOOKING_EXTCOUNTERCOLLECTKEY :
                                                                                                               SMSTemplateType.SMS_CRM_ROOMBOOKING_COUNTERCOLLECTKEY;
                                                                                           */
                                                                                           //_smsModel.SMSType = RoomBookingDetailsResultData.wGetKeyMethodCode == "1" ? SMSTemplateType.SMS_CRM_ROOMBOOKING_COUNTERCOLLECTKEY : SMSTemplateType.SMS_CRM_ROOMBOOKING_HOTELCOLLECTKEY;
                    _smsModel.SMSType = SMSTemplateType.SMS_CRM_ROOMBOOKING_COLLECTKEY;
                    _smsModel.MainCompNo = LoginInfo.wCompMainNo;
                    _smsModel.ActionType = 'I';
                    //_smsModel.pUpdBy = LoginInfo.wUserRid;
                    _smsModel.pUpdBy = base.UpdateUserRid ?? 0;
                    _smsModel.pNotSendSMS = true;
                    _smsModel.pPreviewMode = true;
                    _smsModel.pRowIDList = (new List<long>() { RoomBookingDetailsResultData.RowID });

                    // ┬ 放纳矗ボ
                    try {
                        CreatePopup(typeof(PopupCRMSMSPreviewView), "", new ModelBase() {
                            //bData = _smsModel,
                            bPageActionType = _smsModel.SMSType,
                            bRowID = RoomBookingDetailsResultData.RowID,
                            bRefNo = "SMS_CRM_ROOMBOOKING",
                            bGuid = __nonceGuid
                        }, true);
                    } catch (Exception ex) {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.global_msgErrSMS, ParamIn.bActionType.ToString(), ex.Message));
                    }

                    //load uc tasksheet
                    TaskSheetLstRt.pRelatedRid = 0;
                    TaskSheetLstRt.pRelatedRid = RoomBookingDetailsResultData.RowID;
                    TaskSheetLstRt.pRelatedType = "eBookingRoom";
                }
            }

            return flag;
        }

        public override bool Run_ClientCollectKeyCommand() {
            if (Status == "RF") {
                this.TotalAmount = __roomBookingDetailsOldData.wTotalAmount;
                this.TotalCost = __roomBookingDetailsOldData.wTotalCost;
                UCDebitDateVM.IsCancelVisible = false;
                UCDebitDateVM.IsCancelDebitVisible = false;
            }

            Status = "C";

            bool flag = false;
            if (Before_SaveCommand()) {
                this.LoadUserInfo();

                GetTaskSheetResult _taskSheet = new GetTaskSheetResult();
                _taskSheet.wRelatedRid = RoomBookingDetailsResultData.RowID;
                _taskSheet.wRelatedType = "eBookingRoom";
                _taskSheet.wTaskType = "002";
                _taskSheet.wSubTaskType = "002998";
                _taskSheet.wRemark = string.Format(Lang.txtCollectKeyRemarkTemplate.Replace("\\r\\n", Environment.NewLine),
                    RollsMary.Share.Utils.Now.ToString(ConstantString.STR_DATETIME),
                   Lang.txtClientCollectKeyRemark,
                   RollsMary.Share.Global.OptionLst.DepartmentLst.OptionsAll.Where(dept => dept.Key == LoginInfo.wDept).Select(dept => dept.Title).FirstOrDefault(),
                   LoginInfo.wCName, LoginInfo.wUserId);
                flag = CreatePopup("CRM.Share.dll",
                                    "CRM.Share.View.Popup.PopupTaskSheetView",
                                    "",
                                    new ModelBase() {
                                        bActionType = ActionType.INSERT,
                                        bData = _taskSheet,
                                        bPageActionType = "CLIENT"
                                    },
                                    false,
                                    ActionType.INSERT);
                if (flag) {
                    IsCounterKeyVisible = true;
                    wHasClientGetKey = RoomBookingDetailsResultData.wHasClientGetKey = 'Y';
                    if (RoomBookingDetailsResultData.wHasStaffGetKey == 'Y')
                        Status = "CI";
                    RoomBookingDetailsResultData.wBookingStatus = Status;

                    Run_SaveCommand();

                    //load uc tasksheet
                    TaskSheetLstRt.pRelatedRid = 0;
                    TaskSheetLstRt.pRelatedRid = RoomBookingDetailsResultData.RowID;
                    TaskSheetLstRt.pRelatedType = "eBookingRoom";
                }
            }
            return flag;
        }

        public override void Run_ResetCommand() {
            base.Run_ResetCommand();
        }

        public override void Run_SaveCommand() {
            try {
                SaveRoomBookingResults();
                //SaveRoomBookingResults爲Async處理，此句代碼會先執行，在這里是多餘的
                //UcBookingRelatedExpTranVM.LoadData();
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Room Detail", ParamIn.bActionType.ToString(), ex.Message));
            }
            base.Run_SaveCommand();
        }

        public override void Run_UnqualifiedCommand() {
            if (this.RoomBookingDetailsResultData?.RowID > 0) {
                var result = new GetUnqualifiedResult {
                    wAgentCodeIn = UcStrCounterAndAccountVM.wDebitAccount,
                    wBookingRid = this.RoomBookingDetailsResultData.RowID,
                    wBookingType = "eBookingRoom"
                };

                ModelBase _param = new ModelBase() { bData = result, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.ROOMBOOKINGDETAILS };
                CreatePopup(typeof(UnqualifiedDtlView), "", _param, true, ActionType.INSERT, true, false);

                if (_param.bRefNo == "UNQUILIFED" && _param.bRowID > 0) {
                    RoomBookingDetailsResultData.wUnqualifiedRid = _param.bRowID;
                    Set_CommandEnable(CommandLst.Ext1Command, false);
                    Set_CommandEnable(CommandLst.Ext2Command, false);
                    Set_CommandEnable(CommandLst.Ext3Command, false);
                    Status = "UQ";
                    RoomBookingDetailsResultData.wBookingStatus = Status;

                    LoadCancellationInfo();
                    UCDebitDateVM.IsOtherReasonVisible = false;
                    UCDebitDateVM.IsCancelVisible = false;
                }
            }
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.ROOMBOOKINGDETAILS;
            ModuleTitle = "ROOMBOOKINGDETAILS";
            TitleName = Lang.typeROOMBOOKINGDETAILS_Core;

            /*------- Status Management Comman Code Started ----*/
            if (!string.IsNullOrEmpty(Status)) {
                TypeOfBooking = BookingType.ROOM;
                BookingStatus = Status;
                if (RoomBookingDetailsResultData != null) {
                    wHasClientGetKey = RoomBookingDetailsResultData.wHasClientGetKey;
                    wHasStaffGetKey = RoomBookingDetailsResultData.wHasStaffGetKey;
                    if (wHasStaffGetKey == 'Y' && wHasClientGetKey == 'N') {
                        IsCounterKeyVisible = false;
                    }
                }
                UpdateActionBarStausButtonHandler();
            }
            /*------- Status Management Comman Code Ended ----*/

            base.Set_ViewModel();
        }
        #endregion OVERRIDE FUNCTIONS

        #region EVENTS
        private void __ucAdditionalExpensesLstVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("ucAdditionalExpensesLstViewModel" + "_" + e.PropertyName);
        }

        private void __ucBookingRelatedExpTranLstVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcBookingRelatedExpTranLstViewModel" + "_" + e.PropertyName);
        }

        private void __ucCashTransferVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcCashTransferViewModel" + "_" + e.PropertyName);
        }

        private void __uCDebitDateVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcDebitDateViewModel" + "_" + e.PropertyName);
        }

        private void __ucDocumentLstViewModel_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcDocumentLstViewModel" + "_" + e.PropertyName);
        }

        private void __ucExpenseDateTime_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcDateViewModel" + "_" + e.PropertyName);
        }

        private void __ucStrCounterAndAccountVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcStrCounterAndAccountViewModel" + "_" + e.PropertyName);
            if (e.PropertyName == "wDebitStrCounter")
                LoadRoomAllotmentNameList();
        }

        private void __ucTaskSheetLstViewModel_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcTaskSheetLstViewModel" + "_" + e.PropertyName);
        }

        private void __ucTravelPackageVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "IsUseTravelPackage":
                    if (RoomBookingDetailsResultData.wBookingStatus == null || RoomBookingDetailsResultData.wBookingStatus == "P") {
                        if (__ucTravelPackageVM.IsUseTravelPackage) {
                            SelectedPaymentMethod = "TP";
                        } else {
                            SelectedPaymentMethod = "DA";
                        }
                    }
                    break;
            }
            RaisePropertyChanged("UcTravelPackageViewModel" + "_" + e.PropertyName);
        }
        #endregion EVENTS

        #region ASYNC CALLS
        private async void LoadAdditionalExpenseDetails(long wBookingRid) {
            IsBusy = true;
            try {
                if (wBookingRid > 0) {
                    AdditionalExpensesDetails tmpAdditionalExpenseInfo;
                    GetRoomExpensesByRoomBookingIdRp _additionalExpenseList = __repository.GetRoomExpensesByRoomBookingId(new GetRoomExpensesByRoomBookingIdRt() { pwBookingId = wBookingRid, bLangCd = LoginInfo.wUsrSysLang, bPageNum = 1, bPageSize = 999, bIp = LoginInfo.wCurrentIp });

                    if (_additionalExpenseList.msg.Equals("OK") && _additionalExpenseList.wRecordCount > 0) {
                        List<AdditionalExpensesDetails> tmpAdditionalExpenseLst = new List<AdditionalExpensesDetails>();
                        if (ucAdditionalExpensesLstVM.AdditionalExpensesList == null) {
                            ucAdditionalExpensesLstVM.AdditionalExpensesList = new List<AdditionalExpensesDetails>();
                        }

                        foreach (GetRoomExpensesByRoomBookingIdResult result in _additionalExpenseList.wLst) {
                            tmpAdditionalExpenseInfo = new AdditionalExpensesDetails();

                            tmpAdditionalExpenseInfo.RowID = result.RowID;

                            tmpAdditionalExpenseInfo.wDebitDate = result.wDebitDate;
                            //tmpAdditionalExpenseInfo.wDebitServiceCounter = UcStrCounterAndAccountVM.wDebitStrCounter;
                            //tmpAdditionalExpenseInfo.wDebitAccount = __wDebitAccountName;
                            //tmpAdditionalExpenseInfo.wDebitClient = UcStrCounterAndAccountVM.wDebitClientAccountName;

                            tmpAdditionalExpenseInfo.wDebitServiceCounter = result.wDebitServiceCounter;
                            tmpAdditionalExpenseInfo.wDebitAccount = result.wDebitAccount;
                            tmpAdditionalExpenseInfo.wDebitClient = result.wDebitClient;

                            tmpAdditionalExpenseInfo.PaymentMethodName = result.PaymentMethodName;
                            tmpAdditionalExpenseInfo.wExpenseTypeName = result.wExpenseTypeName;
                            tmpAdditionalExpenseInfo.wExpenseSubtypeName = result.wExpenseSubtypeName;
                            tmpAdditionalExpenseInfo.wStatusName = result.wStatusName;

                            tmpAdditionalExpenseInfo.wTotalAmt = result.wTotalAmt;
                            tmpAdditionalExpenseInfo.wOrderNo = result.OrderNo;
                            tmpAdditionalExpenseInfo.wBookingId = result.wBookingRid;
                            tmpAdditionalExpenseInfo.wBookingRefRid = result.wBookingRefRid;
                            tmpAdditionalExpenseInfo.wIsUseBlackCard = result.wIsUseBlackCard;
                            tmpAdditionalExpenseInfo.wCost = result.wCost;
                            tmpAdditionalExpenseInfo.wCrtBy = result.wCrtBy;
                            tmpAdditionalExpenseInfo.wCrtDt = result.wCrtDt;
                            tmpAdditionalExpenseInfo.wCurrcode = result.wCurrcode;

                            Option _currency = __currencyList.FirstOrDefault(x => x.Key == result.wCurrcode);
                            if (_currency != null)
                                tmpAdditionalExpenseInfo.wCurrencyName = _currency.Title;

                            tmpAdditionalExpenseInfo.wExpAmt = result.wExpAmt;
                            tmpAdditionalExpenseInfo.wExpenseSubtype = result.wExpenseSubtype;
                            tmpAdditionalExpenseInfo.wExpenseType = result.wExpenseType;
                            tmpAdditionalExpenseInfo.wPaymentMethod = result.wPaymentMethod;
                            tmpAdditionalExpenseInfo.wReceiptNo = result.wReceiptNo;
                            tmpAdditionalExpenseInfo.wBookingStatus = result.wBookingStatus;
                            tmpAdditionalExpenseInfo.wUpdBy = result.wUpdBy;
                            tmpAdditionalExpenseInfo.wUpdDt = result.wUpdDt;
                            tmpAdditionalExpenseInfo.wAgentCode_Display = result.wDebitAccount;
                            tmpAdditionalExpenseInfo.wRemarks = result.wRemark;
                            tmpAdditionalExpenseInfo.wSeqNo = result.wSeqNo;
                            tmpAdditionalExpenseInfo.wSpaRid = result.wSpaRid;
                            tmpAdditionalExpenseInfo.wRestaurantRid = result.wRestaurantRid;
                            tmpAdditionalExpenseInfo.wTravelAgencyRid = result.wTravelAgencyRid;
                            tmpAdditionalExpenseInfo.pAdditionalExpensesServiceCounter = GetAdditionalExpenseServiceCounterDetails(result.wBookingRefRid);
                            tmpAdditionalExpenseInfo.wRefNo = tmpAdditionalExpenseInfo.pAdditionalExpensesServiceCounter.wRefNo;
                            if (UcStrCounterAndAccountVM.SelectedDebitStrCounter != null)
                                tmpAdditionalExpenseInfo.wDebitServiceCounter = UcStrCounterAndAccountVM.SelectedDebitStrCounter.Title;

                            if (tmpAdditionalExpenseInfo.wBookingRefRid > 0) {
                                GeteVoucherRp _eVoucherLst = await Task.Factory.StartNew(() => __repository.GeteVoucher(new GeteVoucherRt() { pwBookingRid = tmpAdditionalExpenseInfo.wBookingRefRid, bIp = LoginInfo.wCurrentIp }));
                                tmpAdditionalExpenseInfo.pVoucherList = CRM.Booking.Helper.Utils.GetVoucherLst(_eVoucherLst);
                            }

                            tmpAdditionalExpenseLst.Add(tmpAdditionalExpenseInfo);
                        }
                        if (tmpAdditionalExpenseLst != null && tmpAdditionalExpenseLst.Count > 0) {
                            ucAdditionalExpensesLstVM.AdditionalExpensesList = tmpAdditionalExpenseLst;
                        }
                    }
                    IsInitState = true;
                    CalculateAdditionalAmount();
                    ShowAddionalExpInProgressMsg();
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
                IsInitState = false;
            }
        }

        private async void LoadDataAfterChangeCheckIn(GetRoomBookingDetailsResult roomBookingDetails) {
            if (roomBookingDetails == null)
                return;

            IsBusy = true;
            try {
                string _bookingNo = string.Empty;
                if (roomBookingDetails != null) {
                    _bookingNo = string.Format("{0}-{1}", roomBookingDetails.wRefNo, roomBookingDetails.wBookingSeqNo.ToString("D3"));
                    RoomBookingDetailsResultData.wOrderNo = roomBookingDetails.wOrderNo;
                    RoomBookingDetailsResultData.wCashReceiptNo = roomBookingDetails.wCashReceiptNo;
                }
                GetBookingHotelRt _rt = new GetBookingHotelRt() {
                    bPageNum = 1,
                    bPageSize = 999,
                    pHotelBookingRid = roomBookingDetails == null ? 0 : roomBookingDetails.wHotelBookingRid,
                    bLangCd = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };
                GetBookingHotelRp _u = await __repository.GetBookingHotelAsync(_rt);

                if (_u.msg == "OK") {
                    if (_u.wLst.Count() > 0) {
                        UcStrCounterAndAccountVM.IsUpdate = false;
                        UcStrCounterAndAccountVM.IsEnable = true;
                        GetBookingHotelResult[] _lst = _u.wLst;
                        RoomBookingHotelResult = new ObservableCollection<GetBookingHotelResult>(_lst)[0];
                        //更新当前房间预订状态
                        //RoomBookingDetailsResultData.wBookingStatus = RoomBookingHotelResult.wBookingStatus;--房间的状态 不应该和酒店的状态一样
                        RoomBookingDetailsResultData.wHasClientGetKey = roomBookingDetails.wHasClientGetKey;
                        RoomBookingDetailsResultData.wHasStaffGetKey = roomBookingDetails.wHasStaffGetKey;
                        //fiexd bug 進入「更改入住日期」續房或其他更改動作後，系統會把房間預訂的场馆及户口数据 变得跟酒店预订的一樣
                        //LoadBookingData();
                        if (string.IsNullOrEmpty(RoomBookingDetailsResultData.wRemark) || string.IsNullOrWhiteSpace(RoomBookingDetailsResultData.wRemark))
                            RoomBookingDetailsResultData.wRemark = RoomBookingHotelResult.wRemark;

                        UCDebitDateVM.wDebitDate = BookingResultData.wDebitDt;
                        UCDebitDateVM.wExpenseDateTime = BookingResultData.wExpDt;
                        //RoomBookingDetailsResultData = roomBookingDetails; //-- 因為不需要將入住日期的改動帶到房間預?，所以屏蔽了這句?
                        //Set_CommandEnable(CommandLst.ResetCommand, false);
                        //Set_CommandEnable(CommandLst.SaveCommand, true);
                        Set_CommandEnable(CommandLst.ResetCommand, false);
                        Set_CommandEnable(CommandLst.SearchCommand, false);
                        Set_CommandEnable(CommandLst.PreviewCommand, false);
                        Set_CommandEnable(CommandLst.SavePrintCommand, false);
                        Set_CommandEnable(CommandLst.DelCommand, false);
                        Set_CommandEnable(CommandLst.AddCommand, false);
                        Set_CommandEnable(CommandLst.ExportCommand, false);
                        Set_CommandEnable(CommandLst.ApproveCommand, false);
                        //            LoadBookingHotelData(roomBookingDetails.wHotelBookingRid);
                        BookingNumber = _bookingNo;
                        UcStrCounterAndAccountVM.IsEditMode = true;
                        Status = roomBookingDetails.wBookingStatus.Trim();
                        UCDebitDateVM.wCancelReason = UCDebitDateVM.wCancelReason ?? BookingResultData.wCancelReasonCd;
                        RoomNumber = roomBookingDetails.wRoomNo;
                        BookingNumber = BookingNumber.Split('-')[0];
                        DisplayAgencyHotel = (roomBookingDetails.wDisplayAgencyHotel == 'Y');
                        UseAgencyAllotment = (roomBookingDetails.wUseAgencyAllotment == 'Y');
                        //修改入住日期不应该影响房间的付款方式
                        //SelectedPaymentMethod = roomBookingDetails.wPaymentMethodCode;
                        CheckInDate = roomBookingDetails.wStartDate;
                        CheckOutDate = roomBookingDetails.wEndtDate;
                        TotalCost = roomBookingDetails.wTotalCost;
                        TotalAmount = roomBookingDetails.wTotalAmount;
                        DayOfStay = roomBookingDetails.wDayOfStay;
                        IsIncludeBreakfast = roomBookingDetails.wIncludeBreakfast;
                        IsUseExtraAllotment = (roomBookingDetails.wUseExtraAllotment == 'Y');
                        IsUseUpAllotment = roomBookingDetails.wUseUpAllotment;
                        LoadAdditionalExpenseDetails(roomBookingDetails.RowID);
                        LoadChangeCheckInDateData(roomBookingDetails.RowID);
                        LoadPassengerInfo(roomBookingDetails.RowID);
                        LoadCheckInRecordData(roomBookingDetails.RowID);
                        __selectedRoomid = roomBookingDetails.wHotelRoomRid;
                        RoomBookingDetailsResultData.wHotelRoomRid = __selectedRoomid;
                        AllotmentGroupRid = roomBookingDetails.wAllotmentGroupRid;
                        EnableDisableControls();
                        KeepOldValues();
                        Set_ViewModel();

                        //加載相關消費
                        UcBookingRelatedExpTranVM.LoadData();
                    }
                }
            } finally {
                IsBusy = false;
            }
        }

        private async void LoadPassengerInfo(long pBookingRid) {
            IsBusy = true;
            try {
                var _clientRp = await __repository.GetPassengerDetailsIdAsync(new BookingService.GetPassengerDetailsByBookingIdRt() {
                    pBookingRid = pBookingRid,
                    pwType = BookingType.HOTEL.ToString(),
                    pwLangCd = LoginInfo.wUsrSysLang,
                    bPageNum = 1,
                    bPageSize = 9999,
                    bIp = LoginInfo.wCurrentIp
                });
                IsInitState = true;
                if (_clientRp.msg.Equals("OK") && _clientRp.wRecordCount > 0) {
                    //PassengerInfoListData = new ObservableCollection<GetPassengerDetailsByBookingIdResult>(_clientRp.wLst);
                    if (_clientRp.wLst.Count() > 0) {
                        foreach (var p in _clientRp.wLst) {
                            p.wPersonRole = SysInfo.mCRMDBLookup.Where(x => x.wType == "PERSON_ROLE" && x.wCode == p.wPersonRole.Trim()).FirstOrDefault()?.wTitle;
                        }
                        PassengerInfoListData = new ObservableCollection<GetPassengerDetailsByBookingId_BookingResult>(_clientRp.wLst.Where(obj => obj.wRequesterAcc.ToString() == UcStrCounterAndAccountVM.wAccountRequested));
                    }
                } else
                    PassengerInfoListData = new ObservableCollection<GetPassengerDetailsByBookingId_BookingResult>();
                __oldPassengerInfoListData = PassengerInfoListData.Select(x => {
                    var item = new GetPassengerDetailsByBookingId_BookingResult();
                    RollsMary.Share.Utils.CopyClassProperties(x, ref item);
                    return item;
                }).ToList();
                await LoadPassengerTravelDocs();
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
                IsInitState = false;
            }
        }

        private async Task LoadPassengerTravelDocs() {
            GetPassengerTravelDocsRp _clientRp = await __repository.GetPassengerTravelDocsAsync(new GetPassengerTravelDocRt() {
                pRoomBookingRid = RoomBookingDetailsResultData.RowID,
                bLangCd = LoginInfo.wUsrSysLang,
                bPageNum = 1,
                bPageSize = 9999,
                bIp = LoginInfo.wCurrentIp
            });
            __setPassengerTravelDocList = new List<SetPassengerTravelDocResult>();
            SetPassengerTravelDocResult _setPassengerTravelDocResult = null;
            if (_clientRp.msg == "OK" && _clientRp.wLst != null && _clientRp.wLst.Count() > 0) {
                foreach (GetPassengerTravelDocsResult item in _clientRp.wLst) {
                    _setPassengerTravelDocResult = new SetPassengerTravelDocResult();
                    _setPassengerTravelDocResult.RowID = item.RowID;
                    _setPassengerTravelDocResult.wPassengerDetailsRid = item.wPassengerDetailsRid;
                    _setPassengerTravelDocResult.wPersonTravelDocRid = item.wPersonTravelDocRid;
                    _setPassengerTravelDocResult.wSeqNo = PassengerInfoListData.ToList().Find(x => x.RowID == item.wPassengerDetailsRid).wPassengerSeqNo.GetValueOrDefault(0);
                    _setPassengerTravelDocResult.wUpdBy = item.wUpdBy;
                    _setPassengerTravelDocResult.wUpdDt = item.wUpdDt;
                    __setPassengerTravelDocList.Add(_setPassengerTravelDocResult);
                }
            }
        }

        private async void SaveRoomBookingResults() {
            //同一时间只能有一个保存线程，防止频繁多线程保存导致数据错乱
            if (this.IsBusy) {
                return;
            }

            try {
                this.IsBusy = true;
                if (RoomBookingDetailsResultData == null)
                    return;
                // 获取扣數櫃台的貨幣
                RoomBookingDetailsResultData.wCurrCode = this.GetDebitCounterCurrrCode(BookingResultData.wDebitCounterRid);
                ActionRoomBookingDetailsRt actionRoomBooking = new ActionRoomBookingDetailsRt();
                actionRoomBooking.pBookingResult = GetBookingResultRecord();
                actionRoomBooking.pSetRoomBookingDetailsResult = LoadRoomBookingDetailsResult();
                actionRoomBooking.pAdditionalExpenses = SetAdditionalExpensesList();

                if (HotelCheckInListData != null) {
                    foreach (var item in HotelCheckInListData) {
                        item.wCurrCode = this.GetDebitCounterCurrrCode(BookingResultData.wDebitCounterRid);
                        //set 经手人
                        item.wUpdBy = base.UpdateUserRid ?? 0;
                    }
                    actionRoomBooking.pSetHotelCheckInResult = HotelCheckInListData.ToArray();
                }
                actionRoomBooking.pPassengerDetailsResult = SetPassengerData();
                if (RoomBookingDetailsResultData.wBookingStatus.Equals("CL") || RoomBookingDetailsResultData.wBookingStatus.Equals("RF") || RoomBookingDetailsResultData.wBookingStatus.Equals("UQ")) {
                    if (actionRoomBooking.pPassengerDetailsResult != null && actionRoomBooking.pPassengerDetailsResult.Count() > 0) {
                        foreach (SetPassengerDetailsResult _rec in actionRoomBooking.pPassengerDetailsResult) {
                            if (_rec.wStatus == "A") {
                                _rec.wPassengerBookingStatus = "CL";
                            }
                        }
                    }
                }
                if (__setPassengerTravelDocList != null && __setPassengerTravelDocList.Count > 0)
                    actionRoomBooking.pSetPassengerTravelDocResult = __setPassengerTravelDocList.ToArray();

                ActionRoomBookingDetailsRt _rt = new ActionRoomBookingDetailsRt();

                _rt = actionRoomBooking;
                _rt.bActionType = ParamIn.bActionType.ToString().ToCharArray()[0];
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bNonceToken = __nonceGuid;
                _rt.bIp = LoginInfo.wCurrentIp;
                SetDefualtValue(_rt);

                //根据房间资料，重新设置房间入住记录的房额、房间类型，如果在此处不同步一，可能会造成房间资料的数据跟入住记录的数据不一致的情况
                if (_rt.pSetHotelCheckInResult?.Any() == true) {
                    foreach (var item in _rt.pSetHotelCheckInResult) {
                        item.wAllotmentGroupRid = _rt.pSetRoomBookingDetailsResult.wAllotmentGroupRid;
                        item.wRoomRid = _rt.pSetRoomBookingDetailsResult.wHotelRoomRid;
                    }
                }

                //datime 转string 转到WCF 解决时区
                _rt.pBookingResult.wCancelDate = _rt.pBookingResult.wCancelDt?.ToString(ConstantString.STR_DATETIME) ?? null;
                _rt.pBookingResult.wDepositDebitDate = _rt.pBookingResult.wDepositDebitDt.ToString(ConstantString.STR_DATE) ?? null;
                _rt.pBookingResult.wCancelDebitDate = _rt.pBookingResult.wCancelDebitDt?.ToString(ConstantString.STR_DATE) ?? null;
                _rt.pBookingResult.wDebitDate = _rt.pBookingResult.wDebitDt.ToString(ConstantString.STR_DATE) ?? null;
                _rt.pSetRoomBookingDetailsResult.wStartDt = _rt.pSetRoomBookingDetailsResult.wStartDate.ToString(ConstantString.STR_DATE) ?? null;
                _rt.pSetRoomBookingDetailsResult.wEndDt = _rt.pSetRoomBookingDetailsResult.wEndtDate.ToString(ConstantString.STR_DATE) ?? null;
                _rt.pBookingResult.wExpDateTime = _rt.pBookingResult.wExpDt.ToString(ConstantString.STR_DATETIME) ?? null;

                ActionRoomBookingDetailsRp _rp = await Task.Factory.StartNew(() => __repository.ActionRoomBookingDetails(_rt, ParamIn.bActionType));
                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Room Details", ParamIn.bActionType.ToString(), _rp.msg));
                } else {
                    if (_rp.RoomBookingRid != null) {
                        ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);
                        if (Status != "P")
                            __IsCheckAvailability = false;
                        LoadPassengerInfo(Convert.ToInt64(_rp.RoomBookingRid));
                        IsInitState = true;
                        __isCounterCollectKeyChecked = false;

                        if (Status == "RF" || Status == "CL" || Status == "CO") {
                            //Send SMS
                            if (ParamIn.bActionType != ActionType.INSERT &&
                                    __originalBookingStatus != actionRoomBooking.pSetRoomBookingDetailsResult.wBookingStatus &&
                                     actionRoomBooking.pSetRoomBookingDetailsResult.wBookingStatus == "RF") {
                                __originalBookingStatus = actionRoomBooking.pSetRoomBookingDetailsResult.wBookingStatus;
                                decimal _chargAmount = 0;
                                if (actionRoomBooking.pSetRoomBookingDetailsResult.wUseAgencyAllotment == 'N' &&
                                    (actionRoomBooking.pSetRoomBookingDetailsResult.wPaymentMethod == "DC" || actionRoomBooking.pSetRoomBookingDetailsResult.wPaymentMethod == "CASH")) {
                                    bool _isRefund = IsHandlingFeeExisted(10011, 10000000010012);
                                    if (_isRefund && MessageBox.Show(Lang.Msg_RefundHandlingFee, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                                        _chargAmount = SysInfo.mServiceCounter.Where(obj => obj.RowID == actionRoomBooking.pBookingResult.wDebitCounterRid).Select(obj => obj.wHandlingFee).FirstOrDefault() * DayOfStay;
                                    }
                                }

                                string _actionType = "";
                                if (__RoomBookingDetailsResultOriData.wHasStaffGetKey != RoomBookingDetailsResultData.wHasStaffGetKey &&
                                        RoomBookingDetailsResultData.wGetKeyMethod == "1") {       // Service Department Code
                                    _actionType = "COUNTER";
                                } else if (__RoomBookingDetailsResultOriData.wHasStaffGetKey != RoomBookingDetailsResultData.wHasStaffGetKey &&
                                             RoomBookingDetailsResultData.wGetKeyMethod == "2") {  // Hotel Front Desk Code
                                    _actionType = "HOTEL";
                                } else if (RoomBookingDetailsResultData.wGetKeyMethod == "1") {       // Service Department Code
                                    _actionType = "COUNTER";
                                } else if (RoomBookingDetailsResultData.wGetKeyMethod == "2") {  // Hotel Front Desk Code
                                    _actionType = "HOTEL";
                                }

                                if (!string.IsNullOrEmpty(_actionType)) {
                                    // Reset
                                    __smsType = "";
                                    if (!string.IsNullOrEmpty(_actionType)) {
                                        List<RollsMary.Share.Models.SMS.SetSMSModel> smsModelList = new List<RollsMary.Share.Models.SMS.SetSMSModel>();
                                        RollsMary.Share.Models.SMS.SetSMSPreviewModel _smsModel = new RollsMary.Share.Models.SMS.SetSMSPreviewModel();
                                        _smsModel.RowID = __RoomBookingDetailsResultData.RowID;                  // Must be a key
                                                                                                                 //_smsModel.pExtNo = _actionType;
                                        _smsModel.pTelNo = _chargAmount.ToString();

                                        if (_actionType == "COUNTER") {
                                            _smsModel.SMSType = SMSTemplateType.SMS_CRM_ROOMBOOKING_COUNTERCOLLECTKEY_CANCEL;
                                        } else {
                                            _smsModel.SMSType = SMSTemplateType.SMS_CRM_ROOMBOOKING_HOTELCOLLECTKEY_CANCEL;
                                        }
                                        CreatePopup(typeof(PopupCRMSMSPreviewView), "", new ModelBase() {
                                            bPageActionType = _smsModel.SMSType,
                                            bRowID = _smsModel.RowID,
                                            bRefNo = "SMS_CRM_ROOMBOOKING",
                                            bData = _smsModel,
                                            bGuid = __nonceGuid
                                        }, true);
                                    }
                                }
                            }

                            base.Run_CloseCommand();
                        } else {
                            ParamIn.bActionType = ActionType.UPDATE;
                            elderActionType = ActionType.UPDATE;
                            actionRoomBooking.pSetRoomBookingDetailsResult.RowID = (long)_rp.RoomBookingRid;
                            RoomBookingDetailsResultData.RowID = (long)_rp.RoomBookingRid;
                            RoomBookingDetailsResultData.wBookingRid = _rp.BookingRid.GetValueOrDefault(0);
                            wSeqNo = (int)_rp.seqNo;
                            if (wSeqNo > 0) {
                                RoomBookingDetailsResultData.wRefNo = BookingNumber?.Contains("-") == true ? BookingNumber : $"{BookingNumber}-{wSeqNo.ToString("D3")}";
                                RoomBookingDetailsResultData.wBookingSeqNo = wSeqNo;
                            }
                            await this.LoadBookingData(true);
                            LoadChangeCheckInDateData(_rp.RoomBookingRid.GetValueOrDefault(-1));
                            LoadCheckInRecordData(RoomBookingDetailsResultData.RowID);
                            RoomBookingDetailsResultData.wBookingStatus = Status;
                            RoomBookingDetailsResultData.wStartDate = CheckInDate;
                            RoomBookingDetailsResultData.wEndtDate = CheckOutDate;
                            EnableDisableControls();
                            IsInitState = true;
                            if (Status == "RF") {
                                UCDebitDateVM.IsEnableCancelDebitDate = false;
                            }
                            RoomBookingDetailsResultData.wBookingStatus = RoomBookingDetailsResultData.wBookingStatus;
                            KeepOldValues();
                            Set_ViewModel();
                            GetDocumentByRefTableRt.pRefRID = (long)_rp.RoomBookingRid;
                            GetDocumentByRefTableRt.pRefTable = "eBookingRoom";

                            //此處需要使用Hotel.wBookingRid，而不是Room.wBookingRid
                            UcBookingRelatedExpTranVM.BookingRid = RoomBookingHotelResult.wBookingRid;
                            //ActionRoomBookingDetails返回值的bookingId為eBookingRoom.RowId，而非eBooking.RowId
                            UcBookingRelatedExpTranVM.BookingRoomRid = (long)_rp.RoomBookingRid;
                            UcBookingRelatedExpTranVM.LangCd = LoginInfo.wUsrSysLang;
                            UcBookingRelatedExpTranVM.Status = 'A';
                            UcBookingRelatedExpTranVM.LoadData();

                            UcCashTransferVM.BookingRid = RoomBookingDetailsResultData.wBookingRid;
                            await UcCashTransferVM.LoadData();

                            //Send SMS
                            if (ParamIn.bActionType != ActionType.INSERT &&
                                    __originalBookingStatus != actionRoomBooking.pSetRoomBookingDetailsResult.wBookingStatus &&
                                    (actionRoomBooking.pSetRoomBookingDetailsResult.wBookingStatus == "C" ||
                                     actionRoomBooking.pSetRoomBookingDetailsResult.wBookingStatus == "RF" ||
                                     actionRoomBooking.pSetRoomBookingDetailsResult.wBookingStatus == "UQ" ||
                                     actionRoomBooking.pSetRoomBookingDetailsResult.wBookingStatus == "CL")) {
                                __originalBookingStatus = actionRoomBooking.pSetRoomBookingDetailsResult.wBookingStatus;

                                __chargeGuid = "";
                                if (actionRoomBooking.pSetRoomBookingDetailsResult.wUseAgencyAllotment == 'N' &&
                                    actionRoomBooking.pSetRoomBookingDetailsResult.wBookingStatus == "C" &&
                                    (actionRoomBooking.pSetRoomBookingDetailsResult.wPaymentMethod == "DC" || actionRoomBooking.pSetRoomBookingDetailsResult.wPaymentMethod == "CASH") &&
                                    MessageBox.Show(Lang.Msg_AddAdditionExpConfForDC, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK))
                                    await SetAdditionalExpensesServiceCounterAsync(10000000010012);

                                string _actionType = "";
                                if (__RoomBookingDetailsResultOriData.wHasStaffGetKey != RoomBookingDetailsResultData.wHasStaffGetKey &&
                                        RoomBookingDetailsResultData.wGetKeyMethod == "1") {       // Service Department Code
                                    _actionType = "COUNTER";
                                } else if (__RoomBookingDetailsResultOriData.wHasStaffGetKey != RoomBookingDetailsResultData.wHasStaffGetKey &&
                                             RoomBookingDetailsResultData.wGetKeyMethod == "2") {  // Hotel Front Desk Code
                                    _actionType = "HOTEL";
                                } else if ((actionRoomBooking.pSetRoomBookingDetailsResult.wBookingStatus == "RF" ||
                                             actionRoomBooking.pSetRoomBookingDetailsResult.wBookingStatus == "UQ" ||
                                             actionRoomBooking.pSetRoomBookingDetailsResult.wBookingStatus == "CL"
                                     ) && RoomBookingDetailsResultData.wGetKeyMethod == "1") {       // Service Department Code
                                    _actionType = "COUNTER";
                                } else if (string.IsNullOrEmpty(__RoomBookingDetailsResultOriData.wGetKeyMethod) &&
                                             (
                                              actionRoomBooking.pSetRoomBookingDetailsResult.wBookingStatus == "RF" ||
                                              actionRoomBooking.pSetRoomBookingDetailsResult.wBookingStatus == "UQ" ||
                                              actionRoomBooking.pSetRoomBookingDetailsResult.wBookingStatus == "CL"
                                             ) && RoomBookingDetailsResultData.wGetKeyMethod == "2") {  // Hotel Front Desk Code
                                    _actionType = "HOTEL";
                                }

                                if (!string.IsNullOrEmpty(_actionType)) {
                                    // Reset
                                    __smsType = "";

                                    if (!string.IsNullOrEmpty(_actionType)) {
                                        List<RollsMary.Share.Models.SMS.SetSMSModel> smsModelList = new List<RollsMary.Share.Models.SMS.SetSMSModel>();
                                        RollsMary.Share.Models.SMS.SetSMSPreviewModel _smsModel = new RollsMary.Share.Models.SMS.SetSMSPreviewModel();
                                        _smsModel.RowID = __RoomBookingDetailsResultData.RowID;                  // Must be a key
                                                                                                                 //_smsModel.pExtNo = _actionType;
                                        if (actionRoomBooking.pSetRoomBookingDetailsResult.wBookingStatus == "RF" ||
                                              actionRoomBooking.pSetRoomBookingDetailsResult.wBookingStatus == "UQ" ||
                                              actionRoomBooking.pSetRoomBookingDetailsResult.wBookingStatus == "CL"
                                              ) {
                                            if (_actionType == "COUNTER") {
                                                _smsModel.SMSType = SMSTemplateType.SMS_CRM_ROOMBOOKING_COUNTERCOLLECTKEY_CANCEL;
                                            } else {
                                                _smsModel.SMSType = SMSTemplateType.SMS_CRM_ROOMBOOKING_HOTELCOLLECTKEY_CANCEL;
                                            }
                                        } else {
                                            if (_actionType == "COUNTER") {
                                                _smsModel.SMSType = SMSTemplateType.SMS_CRM_ROOMBOOKING_COUNTERCOLLECTKEY;
                                            } else {
                                                _smsModel.SMSType = SMSTemplateType.SMS_CRM_ROOMBOOKING_HOTELCOLLECTKEY;
                                            }
                                        }

                                        //_smsModel.MainCompNo = LoginInfo.wCompMainNo;
                                        //_smsModel.ActionType = 'I';
                                        //_smsModel.pUpdBy = base.UpdateUserRid ?? 0;
                                        //_smsModel.pPreviewMode = true;
                                        //smsModelList.Add(_smsModel);
                                        //var _smsList = BaseSetSMSCRMSync(smsModelList);

                                        //if (_smsList != null && _smsList.Count > 0) {
                                        CreatePopup(typeof(PopupCRMSMSPreviewView), "", new ModelBase() {
                                            bPageActionType = _smsModel.SMSType,
                                            bRowID = _smsModel.RowID,
                                            bRefNo = "SMS_CRM_ROOMBOOKING",
                                            bData = _smsModel,
                                            bGuid = __chargeGuid   // __nonceGuid
                                        }, true);
                                        //}
                                    }
                                }
                            }

                            LoadAdditionalExpenseDetails(RoomBookingDetailsResultData.RowID);
                            IsVisAddMode = Visibility.Visible;
                            TaskSheetLstRt.pRelatedRid = (long)_rp.RoomBookingRid;
                            TaskSheetLstRt.pRelatedType = "eBookingRoom";
                        }
                    }

                    this.IsBookingInProcess = (RoomBookingDetailsResultData?.wBookingStatus ?? "P") == "P";
                    IsInitState = false;
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Room Details", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                this.IsBusy = false;
            }
        }

        private async Task SetAdditionalExpensesServiceCounterAsync(long pExpenseSubType = 0) {
            try {
                GetBookingResult _getBookingResult;
                GetBookingRp _rp = await __repository.GetBookingAsync(new GetBookingRt() { pBookingId = RoomBookingDetailsResultData.wBookingRid, bIp = LoginInfo.wCurrentIp });

                if (!_rp.msg.Equals("OK") || _rp.wRecordCount <= 0) {
                    return;
                } else {
                    _getBookingResult = _rp.wLst.FirstOrDefault();
                    __additionalExpensesDetails = new AdditionalExpensesDetails();
                    __additionalExpensesDetails.pAdditionalExpensesServiceCounter = new AdditionalExpenseServiceCounter();
                    __additionalExpensesDetails.pAdditionalExpensesServiceCounter.wAccountRequested = Convert.ToString(_getBookingResult.wReqAgentCodeIn);
                    __additionalExpensesDetails.pAdditionalExpensesServiceCounter.wDebitStrCounter = Convert.ToString(_getBookingResult.wDebitCounterRid);

                    __additionalExpensesDetails.pAdditionalExpensesServiceCounter.wAssistantBooker = _getBookingResult.wAsstBooker;
                    __additionalExpensesDetails.pAdditionalExpensesServiceCounter.wAssistantBookerPhn = _getBookingResult.wAssBookerTel;

                    __additionalExpensesDetails.pAdditionalExpensesServiceCounter.wDebitAccount = _getBookingResult.wDebitAgentCodeIn;
                    __additionalExpensesDetails.pAdditionalExpensesServiceCounter.wDebitAccountName = Convert.ToString(_getBookingResult.wDebitCustomerRid);
                    __additionalExpensesDetails.pAdditionalExpensesServiceCounter.wDebitClientAccount = Convert.ToString(_getBookingResult.wDebitCustomerRid);

                    __additionalExpensesDetails.pAdditionalExpensesServiceCounter.wClientRequested = Convert.ToString(_getBookingResult.wReqCustomerRid);
                    __additionalExpensesDetails.pAdditionalExpensesServiceCounter.wDepartmentRequested = _getBookingResult.wReqDepartment;
                    __additionalExpensesDetails.pAdditionalExpensesServiceCounter.wReqStrCounter = _getBookingResult.wReqCounterRid.ToString();

                    __additionalExpensesDetails.pAdditionalExpensesServiceCounter.wStaffRequested = _getBookingResult.wReqUserRid.ToString();

                    __additionalExpensesDetails.pAdditionalExpensesServiceCounter.wAgentCode1 = _getBookingResult.wDebitAgentCodeIn;
                    __additionalExpensesDetails.pAdditionalExpensesServiceCounter.wAgentCode2 = _getBookingResult.wReqAgentCodeIn;

                    __additionalExpensesDetails.pAdditionalExpensesServiceCounter.wDebitDate = UCDebitDateVM.wDebitDate;
                    __additionalExpensesDetails.pAdditionalExpensesServiceCounter.wExpDt = UCDebitDateVM.wExpenseDateTime;
                    __additionalExpensesDetails.pAdditionalExpensesServiceCounter.wEventCodeRid = _getBookingResult.wEventCodeRid;

                    __additionalExpensesDetails.pAdditionalExpensesServiceCounter.wDeptFollwedCd = _getBookingResult.wDeptFollwedCd;
                    __additionalExpensesDetails.pAdditionalExpensesServiceCounter.wStaffTelephone = _getBookingResult.wStaffTelephone;
                    __additionalExpensesDetails.pAdditionalExpensesServiceCounter.wStaffFollwedRid = _getBookingResult.wStaffFollwedRid;
                    __additionalExpensesDetails.pAdditionalExpensesServiceCounter.wOwnerAuthTelephone = _getBookingResult.wOwnerAuthTelephone;
                    __additionalExpensesDetails.pAdditionalExpensesServiceCounter.wAsstBookerEmail = _getBookingResult.wAsstBookerEmail;

                    __additionalExpensesDetails.wRoomBookingRid = RoomBookingDetailsResultData.RowID;
                    __additionalExpensesDetails.wOrderNo = RoomBookingDetailsResultData.wOrderNo;
                    __additionalExpensesDetails.wBookingId = RoomBookingDetailsResultData.wBookingRid;
                    __additionalExpensesDetails.wPaymentMethod = SelectedPaymentMethod;
                    __additionalExpensesDetails.wCurrcode = RoomBookingDetailsResultData.wCurrCode;
                    __additionalExpensesDetails.wExpenseSubtype = pExpenseSubType;
                    __additionalExpensesDetails.wTotalAmt = SysInfo.mServiceCounter.Where(obj => obj.RowID == _getBookingResult.wDebitCounterRid).Select(obj => obj.wHandlingFee).FirstOrDefault() * DayOfStay;
                }
                OpenAddionalExpense();
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            } finally {
                IsBusy = false;
            }
        }
        #endregion ASYNC CALLS

        #region PRIVATE FUNCTIONS
        private void AddAdditionalExpLstData(object pRtn) {
            List<AdditionalExpensesDetails> tmpGridList = new List<AdditionalExpensesDetails>();
            if (ucAdditionalExpensesLstVM.AdditionalExpensesList != null) {
                tmpGridList = ucAdditionalExpensesLstVM.AdditionalExpensesList;
            }
            ucAdditionalExpensesLstVM.AdditionalExpensesList = null;
            AdditionalExpensesModel output = pRtn as AdditionalExpensesModel;
            output.pAdditionalExpensesDetails.pVoucherList = output.pVoucherDetails;
            tmpGridList.Add(output.pAdditionalExpensesDetails);
            ucAdditionalExpensesLstVM.AdditionalExpensesList = tmpGridList;
            CalculateAdditionalAmount();
        }

        private async void AddCashTransfer() {
            if (__roomBookingDetailsOldData.wPaymentMethod == SelectedPaymentMethod &&
                UcStrCounterAndAccountVM != null &&
                RoomBookingDetailsResultData.wBookingRid > 0 &&
                BookingResultData?.wDebitAgentCodeIn == UcStrCounterAndAccountVM.wDebitAccount &&
                BookingResultData?.wDebitCounterRid == UcStrCounterAndAccountVM.wDebitStrCounter.TryParse<long>()) {
                GetBookingByCashTransferResult _item = new GetBookingByCashTransferResult() {
                    RowID = RoomBookingDetailsResultData.wBookingRid,
                    wDebitAgentCodeIn = BookingResultData.wDebitAgentCodeIn,
                    wDebitCounterRid = UcStrCounterAndAccountVM.wDebitStrCounter.TryParse<long>()
                };
                ModelBase _param = new ModelBase() { bData = _item, bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                CreatePopup(typeof(CashTransferDtlView), "", _param, true, ActionType.UPDATE);
                UcCashTransferVM.BookingRid = RoomBookingDetailsResultData.wBookingRid;
                await UcCashTransferVM.LoadData();
                if (UcCashTransferVM != null && UcCashTransferVM.CashTransferLst_UserControlData != null && UcCashTransferVM.CashTransferLst_UserControlData.Count() > 0) {
                    RoomBookingDetailsResultData.wCashReceiptNo = string.Join(",", UcCashTransferVM.CashTransferLst_UserControlData.Select(obj => obj.wRefNo));
                    IsPaymentMethod_DC = false;
                }

            } else {
                ShowMessage(DialogType.Information, Lang.msg_saveBookingDetailBeforeAddingPassangerInfo);
            }
        }

        private async void AddChangeCheckInDatePage() {
            //重新設置酒店、配額、房間，否則完成后馬上修改入住日期，入住記錄會沒有值
            RoomBookingDetailsResultData.wHotelRid = this.__selectedHotelRid;
            RoomBookingDetailsResultData.wHotelName = this.SelectedHotel?.Title.Split('-').Last().Trim();
            RoomBookingDetailsResultData.wAllotmentGroupRid = this.AllotmentGroupRid;
            RoomBookingDetailsResultData.wAllotmentName = this.SelectedAllotmentRoom?.Title.Split('-').Last().Trim();
            RoomBookingDetailsResultData.wHotelRoomRid = this.__selectedRoomid;
            RoomBookingDetailsResultData.wHotelRoomName = this.SelectedRoom?.Title.Split('-').Last().Trim();
            RoomBookingDetailsResultData.wRoomNo = RoomNumber;//用来check 更改时间后 房号是否重复
            ModelBase _param = new ModelBase() { bRowID = RoomBookingDetailsResultData.RowID, bData = RoomBookingDetailsResultData, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.CHANGECHECKINDATEDTL };
            CreatePopup(typeof(ChangeCheckinDateDtlView), "", _param, true, ActionType.INSERT);
            //數據改變了則重新load
            if (_param != null && _param.bData != null && _param.bData as GetRoomBookingDetailsResult != RoomBookingDetailsResultData) {
                LoadDataAfterChangeCheckIn(_param.bData as GetRoomBookingDetailsResult);
                __smsType = _param.bRefNo;
                await LoadBookingData(true);
            }
            //更改動作: 每次都要做更改作都要生成一個新的取房密碼
            RoomBookingDetailsResultData.wGetKeyPasscode = (_param.bData as GetRoomBookingDetailsResult).wGetKeyPasscode;

        }

        private void AdditionalDetailsCmd() {
            if (RoomBookingDetailsResultData.RowID <= 0) {
                ShowMessage(DialogType.Information, Lang.msg_saveBookingDetailBeforeAddingPassangerInfo);
                return;
            } else {
                AdditionalExpensesDetails _additionalExpensesDetails = new AdditionalExpensesDetails();
                _additionalExpensesDetails.wRoomBookingRid = RoomBookingDetailsResultData.RowID;
                _additionalExpensesDetails.pAdditionalExpensesServiceCounter = Utils.SetAdditionalExpensesServiceCounter(UcStrCounterAndAccountVM, UCDebitDateVM, UcTravelPackageVM.wEventCodeRid);
                ModelBase _param = new ModelBase() { bData = _additionalExpensesDetails, bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                _param.bPageActionType = "AdditionalExpenseDetails";
                _param.bRowID = RoomBookingDetailsResultData.wBookingRid; //Original : _param.bRowID = BookingResultData.RowID;
                _param.bMsg = "Room";
                CreatePopup(typeof(AdditionalExpensesInfoDtlView), "", _param, true, ActionType.INSERT, true, false);

                LoadAdditionalExpenseDetails(RoomBookingDetailsResultData.RowID);
            }
        }

        private void AddPassengerInfo() {
            if (RoomBookingDetailsResultData != null && RoomBookingDetailsResultData.RowID < 1) {
                ShowMessage(DialogType.Information, Lang.Msg_SaveBookingValidationMessage);
                return;
            }
            if (PassengerInfoListData == null)
                PassengerInfoListData = new ObservableCollection<GetPassengerDetailsByBookingId_BookingResult>();
            __editPassInfo = null;
            UcPassengerInfoModel _passModel = CreatePassengerInfoDetails(null);
            if (RoomBookingDetailsResultData != null && !string.IsNullOrEmpty(UcStrCounterAndAccountVM.wAccountRequested)) {
                ModelBase _param = new ModelBase() { bData = null, bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                _param.bPageActionType = ViewModelCode.UCPASSENGERINFO;
                _param.bData = _passModel;
                _passModel.ReqAgentCodeIn = Convert.ToInt64(UcStrCounterAndAccountVM.wAccountRequested);
                CreatePopup(typeof(UcPassengerInfoView), string.Empty, _param, true, ActionType.INSERT);
                if (_param.bPageActionType.Equals(ViewModelCode.UCPASSENGERINFO) && _param.bData != null) {
                    BindPassenger(_param.bData as UcPassengerInfoModel);
                }
            } else {
                ShowMessage(DialogType.Information, Lang.Msg_SaveBookingValidationMessage);
                return;
            }
        }

        private void AmountCalculations() {
            if (!IsInitState) {
                if (__IsCheckAvailability) {
                    if (__selectedHotelRid > 0) {
                        IsBusy = true;
                        if (DayOfStay > 0) {
                            CalculateDayOfStay();
                            decimal _totalAmount = 0;
                            decimal _totalCost = 0;
                            RoomBookingDetailsResultData.wActualTotalAmount = 0;
                            if (RoomBookingDetailsResultData.wBookingStatus == "C")
                                LoadCheckInOldRecordData(RoomBookingDetailsResultData.RowID);
                            int dayOfStayCounter = 1;
                            DateTime date = CheckInDate;
                            if (!UseAgencyAllotment)
                                GetRoomPriceDetails();

                            //判断在是否是在选择使用外馆酒店的条件下 选择是否包含早餐 是的话就备份一份 目的是获取之前填写的价格  还原在挑选是否包含早餐是 价格被清0
                            if (UseAgencyAllotment && HotelCheckInListData?.Any() == true && HotelCheckInListData[0].wAgencyRoom == 'Y') {
                                _tempHotelCheckInListData = new GetHotelDailyCheckInRecordByRoombookingIdResult[HotelCheckInListData.Count()];
                                HotelCheckInListData.CopyTo(_tempHotelCheckInListData, 0);
                            } else {
                                _tempHotelCheckInListData = null;
                            }
                            HotelCheckInListData.Clear();

                            while (dayOfStayCounter <= DayOfStay) {
                                if (!UseAgencyAllotment) {
                                    if (__roomPricingDetails != null && AllotmentGroupRid > 0 && RoomBookingDetailsResultData.wHotelRoomRid > 0) {
                                        GetRoomPricingDetailsByRoomIdAllotmentIdResult _roomDetails = __roomPricingDetails.Find(z => z.wDate == date && z.wAllotmentGroupRid == AllotmentGroupRid && z.wRoomRid == RoomBookingDetailsResultData.wHotelRoomRid);
                                        if (_roomDetails != null) {
                                            if (RoomBookingDetailsResultData.wBookingStatus == "C" && date >= RoomBookingDetailsResultData.wStartDate
                                                && date < RoomBookingDetailsResultData.wEndtDate && HotelCheckInRecordOldList.Count > 0 && !IsSave) {
                                                GetHotelDailyCheckInRecordByRoombookingIdResult _result = HotelCheckInRecordOldList.Find(x => x.wBookingDate == date);
                                                if (_result != null) {
                                                    _result.wIncludeBreakfast = IsIncludeBreakfast;
                                                    _result.wPrice = _roomDetails.wRoomPrice + (IsIncludeBreakfast == 'Y' ? _roomDetails.wBreakfastPrice : 0);
                                                    _result.wCost = _roomDetails.wRoomCost;
                                                    HotelCheckInListData.Add(_result);
                                                }
                                            } else if ((IsUseExtraAllotment && IsUseUpAllotment == 'N'))
                                                CreateHotelCheckInList(_roomDetails, 'Y');
                                            else if (IsUseUpAllotment == 'Y' && IsUseExtraAllotment) {
                                                if (_roomDetails.wAllotmentQty < 1 || _roomDetails.wAllotmentQty <= (_roomDetails.wBookedQty - _roomDetails.wExtraQty)) {
                                                    CreateHotelCheckInList(_roomDetails, 'Y');
                                                } else
                                                    CreateHotelCheckInList(_roomDetails, 'N');
                                            } else {
                                                if (_roomDetails.wAllotmentQty > 0 && _roomDetails.wAllotmentQty > (_roomDetails.wBookedQty - _roomDetails.wExtraQty))
                                                    CreateHotelCheckInList(_roomDetails, 'N');
                                                else {
                                                    ShowNoRoomMessage();
                                                    __isSave = false;
                                                    break;
                                                }
                                            }
                                        } else {
                                            ShowNoRoomMessage();
                                            __isSave = false;
                                            break;
                                        }
                                        _totalAmount = HotelCheckInListData.Sum(x => x.wPrice);
                                        _totalCost = HotelCheckInListData.Sum(x => x.wCost);
                                    } else {
                                        if (AllotmentGroupRid > 0 && RoomBookingDetailsResultData.wHotelRoomRid > 0) {
                                            ShowNoRoomMessage();
                                            __isSave = false;
                                            break;
                                        }
                                    }
                                } else {
                                    CreateHotelCheckInListForAgencyHotel(date);
                                }
                                date = date.AddDays(1);
                                dayOfStayCounter++;
                                __isSave = true;
                            }
                            if (!UseAgencyAllotment) {
                                if (_totalAmount > 0) {
                                    IsAmountEnable = false;
                                    TotalAmount = _totalAmount;
                                } else {
                                    IsAmountEnable = true;
                                    TotalAmount = 0;
                                }
                                if (_totalCost > 0) {
                                    IsCostEnable = false;
                                    TotalCost = _totalCost;
                                } else {
                                    TotalCost = 0;
                                    IsCostEnable = true;
                                }
                                if (_totalAmount <= 0)
                                    HotelCheckInListData.ToList().ForEach(x => x.wPrice = ((TotalAmount / DayOfStay) < 0 ? 0 : (TotalAmount / DayOfStay)));
                                if (_totalCost <= 0)
                                    HotelCheckInListData.ToList().ForEach(x => x.wCost = ((TotalCost / DayOfStay) < 0 ? 0 : (TotalCost / DayOfStay)));
                            } else {
                                this.ChangeAmountAndCost();
                            }
                        } else
                            HotelCheckInListData = new ObservableCollection<GetHotelDailyCheckInRecordByRoombookingIdResult>();

                        IsBusy = false;
                    } else {
                        this.HotelCheckInListData.Clear();
                    }
                }
                ExpenseAmountCalculations();
            }
        }

        private bool BeforeBookingRuslt() {
            if (!ValidateAutoComplete()) return false;
            if ((string.IsNullOrEmpty(UcStrCounterAndAccountVM.UcAgentVM.wAgentCode))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingRoom, " " + Lang.wRequestAccount)));
                return false;
            } else if ((string.IsNullOrEmpty(UcStrCounterAndAccountVM.UcAgentVM.wAgentCName))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingRoom, " " + Lang.wReqCustomerRid)));
                return false;
            } else if (string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wDebitStrCounter)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingRoom, " " + Lang.wDebitServiceCounter)));
                return false;
            } else if (string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wReqStrCounter)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingRoom, " " + Lang.wStrCntRequestedForBooking)));
                return false;
            }
            //确认消费时要check確認戶主/授權人
            if (Status == "C" && UcStrCounterAndAccountVM.UcAgentVM.AgentData?.wType == "AGENT" && string.IsNullOrEmpty(UcStrCounterAndAccountVM.cmbOwnerText)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingRoom, " " + Lang.wAccOwnerAuthorizer)));
                return false;
            }
            if (Status != "P" && Status != "UQ" && Status != "CL" && Status != "RF") {
                if ((!((!string.IsNullOrWhiteSpace(UcTravelPackageVM.wTravePkgRid) ? Convert.ToInt64(UcTravelPackageVM.wTravePkgRid) : 0) > 0) && UcTravelPackageVM.IsUseTravelPackage)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingRoom, " " + Lang.wTravelPackage)));
                    return false;
                }
            }

            return true;
        }
        private bool ValidateAutoComplete() {
            //要求同事
            if (UcStrCounterAndAccountVM.SelectedStaffReq == null) {
                if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.StaffReqName) && UcStrCounterAndAccountVM.StaffReqLst != null && UcStrCounterAndAccountVM.StaffReqLst.Count > 0) {
                    if (UcStrCounterAndAccountVM.StaffReqLst.Where(obj => obj.wCName + obj.Ename == UcStrCounterAndAccountVM.StaffReqName).ToList().Count == 0) {
                        UcStrCounterAndAccountVM.StaffReqName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.wStaffRequestedNotExists);
                        return false;
                    } else {
                        UcStrCounterAndAccountVM.SelectedStaffReq = UcStrCounterAndAccountVM.StaffReqLst.Select(lst => new Option { Key = lst.wCName, Title = lst.wCName + lst.Ename, KeyID = lst.RowID }).ToList().Where(obj => obj.Title == UcStrCounterAndAccountVM.StaffReqName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.StaffReqName) && (UcStrCounterAndAccountVM.StaffReqLst == null || UcStrCounterAndAccountVM.StaffReqLst.Count == 0)) {
                    UcStrCounterAndAccountVM.StaffReqName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.wStaffRequestedNotExists);
                    return false;
                }
            }
            //跟進同事
            if (UcStrCounterAndAccountVM.SelectStaffFoll == null) {
                if (!string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.StaffFollName) && UcStrCounterAndAccountVM.StaffFollLst != null && UcStrCounterAndAccountVM.StaffFollLst.Count > 0) {
                    if (UcStrCounterAndAccountVM.StaffFollLst.Where(obj => obj.wCName + obj.Ename == UcStrCounterAndAccountVM.StaffFollName).ToList().Count == 0) {
                        UcStrCounterAndAccountVM.StaffFollName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.wStaffFollwedNotExists);
                        return false;
                    } else {
                        UcStrCounterAndAccountVM.SelectStaffFoll = UcStrCounterAndAccountVM.StaffFollLst.Select(lst => new Option { Key = lst.wCName, Title = lst.wCName + lst.Ename, KeyID = lst.RowID }).ToList().Where(obj => obj.Title == UcStrCounterAndAccountVM.StaffFollName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.StaffFollName) && (UcStrCounterAndAccountVM.StaffFollLst == null || UcStrCounterAndAccountVM.StaffFollLst.Count == 0)) {
                    UcStrCounterAndAccountVM.StaffFollName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.wStaffFollwedNotExists);
                    return false;
                }
            }
            //要求部門
            if (UcStrCounterAndAccountVM.SelectedDepartment == null) {
                if (!string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.DepartmentName) && UcStrCounterAndAccountVM.DepartmentLst != null && UcStrCounterAndAccountVM.DepartmentLst.Count > 0) {
                    if (UcStrCounterAndAccountVM.DepartmentLst.Where(obj => obj.Title == UcStrCounterAndAccountVM.DepartmentName).ToList().Count == 0) {
                        UcStrCounterAndAccountVM.DepartmentName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.wDepNotExists);
                        return false;
                    } else {
                        UcStrCounterAndAccountVM.SelectedDepartment = UcStrCounterAndAccountVM.DepartmentLst.Where(w => w.Title == UcStrCounterAndAccountVM.DepartmentName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.DepartmentName) && UcStrCounterAndAccountVM.DepartmentLst == null) {
                    UcStrCounterAndAccountVM.DepartmentName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.wDepNotExists);
                    return false;
                }
            }
            //跟進部門
            if (UcStrCounterAndAccountVM.FollowUpDeptCd == null) {
                if (!string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.FollowUpDeptName) && UcStrCounterAndAccountVM.DepartmentLst != null && UcStrCounterAndAccountVM.DepartmentLst.Count > 0) {
                    if (UcStrCounterAndAccountVM.DepartmentLst.Where(obj => obj.Title == UcStrCounterAndAccountVM.FollowUpDeptName).ToList().Count == 0) {
                        UcStrCounterAndAccountVM.FollowUpDeptName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.wDeptFollowedNotExists);
                        return false;
                    } else {
                        UcStrCounterAndAccountVM.FollowUpDeptCd = UcStrCounterAndAccountVM.DepartmentLst.Where(w => w.Title == UcStrCounterAndAccountVM.FollowUpDeptName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.FollowUpDeptName) && UcStrCounterAndAccountVM.DepartmentLst == null) {
                    UcStrCounterAndAccountVM.FollowUpDeptName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.wDeptFollowedNotExists);
                    return false;
                }
            }
            //扣數服務櫃檯
            if (UcStrCounterAndAccountVM.SelectedDebitStrCounter == null) {
                if (!string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.DebitStrCounterName) && UcStrCounterAndAccountVM.ServiceCountLst != null && UcStrCounterAndAccountVM.ServiceCountLst.Count > 0) {
                    if (UcStrCounterAndAccountVM.ServiceCountLst.Where(obj => obj.Title == UcStrCounterAndAccountVM.DebitStrCounterName).ToList().Count == 0) {
                        UcStrCounterAndAccountVM.DebitStrCounterName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.wDebitServiceCounterNotExists);
                        return false;
                    } else {
                        UcStrCounterAndAccountVM.SelectedDebitStrCounter = UcStrCounterAndAccountVM.ServiceCountLst.Where(dl => dl.Title == UcStrCounterAndAccountVM.DebitStrCounterName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.DebitStrCounterName) && (UcStrCounterAndAccountVM.ServiceCountLst == null || UcStrCounterAndAccountVM.ServiceCountLst.Count == 0)) {
                    UcStrCounterAndAccountVM.DebitStrCounterName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.wDebitServiceCounterNotExists);
                    return false;
                }
            }
            //使用服務櫃檯
            if (UcStrCounterAndAccountVM.SelectedRequestedStrCounter == null) {
                if (!string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.RequestedStrCounterName) && UcStrCounterAndAccountVM.ServiceCountLst != null && UcStrCounterAndAccountVM.ServiceCountLst.Count > 0) {
                    if (UcStrCounterAndAccountVM.ServiceCountLst.Where(obj => obj.Title == UcStrCounterAndAccountVM.RequestedStrCounterName).ToList().Count == 0) {
                        UcStrCounterAndAccountVM.RequestedStrCounterName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.wStrCntRequestedForBookingNotExists);
                        return false;
                    } else {
                        UcStrCounterAndAccountVM.SelectedRequestedStrCounter = UcStrCounterAndAccountVM.ServiceCountLst.Where(dl => dl.Title == UcStrCounterAndAccountVM.RequestedStrCounterName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.RequestedStrCounterName) && (UcStrCounterAndAccountVM.ServiceCountLst == null || UcStrCounterAndAccountVM.ServiceCountLst.Count == 0)) {
                    UcStrCounterAndAccountVM.RequestedStrCounterName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.wStrCntRequestedForBookingNotExists);
                    return false;
                }
            }
            // 供應商
            if (SelectedSupplier == null) {
                if (!string.IsNullOrWhiteSpace(SupplierName) && TravelAgencyLst != null && TravelAgencyLst.Count > 0) {
                    if (TravelAgencyLst.Where(obj => obj.Title == SupplierName).ToList().Count == 0) {
                        SupplierName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.msgSupplierError);
                        return false;
                    } else {
                        SelectedSupplier = TravelAgencyLst.Where(dl => dl.Title == SupplierName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(SupplierName) && (TravelAgencyLst == null || TravelAgencyLst.Count == 0)) {
                    SupplierName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.msgSupplierError);
                    return false;
                }
            }
            // 酒店
            if (SelectedHotel == null) {
                if (!string.IsNullOrWhiteSpace(HotelName) && HotelLst != null && HotelLst.Count > 0) {
                    if (HotelLst.Where(obj => obj.Title == HotelName).ToList().Count == 0) {
                        HotelName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.msgHotelNameError);
                        return false;
                    } else {
                        SelectedHotel = HotelLst.Where(dl => dl.Title == HotelName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(HotelName) && (HotelLst == null || HotelLst.Count == 0)) {
                    HotelName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.msgHotelNameError);
                    return false;
                }
            }
            //配額名稱 
            if (SelectedAllotmentRoom == null) {
                if (!string.IsNullOrWhiteSpace(AllotmentRoomName) && AllotmentRoomNameLst != null && AllotmentRoomNameLst.Count > 0) {
                    if (AllotmentRoomNameLst.Where(obj => obj.Title == AllotmentRoomName).ToList().Count == 0) {
                        AllotmentRoomName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.msgAllotmentNameError);
                        return false;
                    } else {
                        SelectedAllotmentRoom = AllotmentRoomNameLst.Where(dl => dl.Title == AllotmentRoomName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(AllotmentRoomName) && (AllotmentRoomNameLst == null || AllotmentRoomNameLst.Count == 0)) {
                    AllotmentRoomName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.msgAllotmentNameError);
                    return false;
                }
            }
            //房間類型
            if (SelectedRoom == null) {
                if (!string.IsNullOrWhiteSpace(RoomName) && RoomLst != null && RoomLst.Count > 0) {
                    if (RoomLst.Where(obj => obj.Title == RoomName).ToList().Count == 0) {
                        RoomName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.msgRoomNameError);
                        return false;
                    } else {
                        SelectedRoom = RoomLst.Where(dl => dl.Title == RoomName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(RoomName) && (RoomLst == null || RoomLst.Count == 0)) {
                    RoomName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.msgRoomNameError);
                    return false;
                }
            }
            return true;
        }

        private bool BeforeRoomBookingDetail() {
            if (Status != "" && Status != "P" && Status != null && Status != "CL" && Status != "UQ" && Status != "RF") {
                if (UseAgencyAllotment && RoomBookingDetailsResultData.wTravelAgencyRid <= 0) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingRoom, " " + Lang.wSupplier)));
                    return false;
                }
                if (__selectedHotelRid <= 0) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.msgHotelNameError));
                    return false;
                }
                if (!UseAgencyAllotment && AllotmentGroupRid <= 0) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.msgAllotmentNameError));
                    return false;
                }
                if (!UseAgencyAllotment && RoomBookingDetailsResultData.wHotelRoomRid <= 0) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.msgRoomNameError));
                    return false;
                }
                if (CheckInDate == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingRoom, " " + Lang.wStartDate)));
                    return false;
                }
                if (CheckOutDate == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingRoom, " " + Lang.wEndDate)));
                    return false;
                }
                if (DayOfStay <= 0) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingRoom, " " + Lang.wDayOfStay)));
                    return false;
                }
                if (string.IsNullOrEmpty(SelectedPaymentMethod) || SelectedPaymentMethod.Trim() == "") {
                    ShowMessage(DialogType.Caution, string.Format(Lang.msgPaymentMethodError));
                    return false;
                }
                //if (string.IsNullOrEmpty(RoomBookingDetailsResultData.wOrderNo)) {
                //    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingRoom, " " + Lang.wOrderNo)));
                //    return false;
                //}
                if (string.IsNullOrEmpty(RoomBookingDetailsResultData.wCurrCode)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingRoom, " " + Lang.wCurrency)));
                    return false;
                }

                if (string.IsNullOrEmpty(RoomBookingDetailsResultData.wReqDepartment)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingRoom, " " + Lang.wRequestedDepartment)));
                    return false;
                }
                if (RoomBookingDetailsResultData.wReGetKeyDate.HasValue && (RoomBookingDetailsResultData.wReGetKeyDate.Value.Date > CheckOutDate.Date || RoomBookingDetailsResultData.wReGetKeyDate.Value.Date < CheckInDate.Date)) {
                    ShowMessage(DialogType.Caution, string.Format("{0} {1}", Lang.wBookingRoom, Lang.Msg_ResetKeyCollectionValidation));
                    return false;
                }
                if ((SelectedPaymentMethod == "GC" || SelectedPaymentMethod == "RC0") && UcStrCounterAndAccountVM.SelectedStaffReq == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingRoom, " " + Lang.wStaffReqForBooking)));
                    return false;
                }
            }
            if ((Status != "CL" || Status != "UQ") && TotalAmount < 0) {
                if (!UseAgencyAllotment && (HotelCheckInListData == null || HotelCheckInListData.Count <= 0))
                    ShowMessage(DialogType.Caution, Lang.global_NoRoomsAvailableMsg);
                else
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingRoom, " " + Lang.wTotalAmount)));
                return false;
            }
            if (string.IsNullOrEmpty(RoomBookingDetailsResultData.wGetKeyMethod)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.msgKeyCollectionMethodError));
                return false;
            }

            if ((Status == "CL" || Status == "RF") && string.IsNullOrWhiteSpace(UCDebitDateVM.wCancelReason)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingRoom, " " + Lang.wCancelReason)));
                return false;
            }
            return true;
        }

        private void BindPassenger(UcPassengerInfoModel pPassengerInfoModelData) {
            string _bookingNo = RoomBookingDetailsResultData.wRefNo; //string.Format("{0}-{1}", RoomBookingDetailsResultData.wRefNo, RoomBookingDetailsResultData.wBookingSeqNo.ToString("D3"));

            if (__setPassengerTravelDocList == null)
                __setPassengerTravelDocList = new List<SetPassengerTravelDocResult>();
            if (__editPassInfo != null && PassengerInfoListData.Count > 0)
                PassengerInfoListData.Remove(__editPassInfo);
            __editPassInfo = null;
            if (pPassengerInfoModelData != null) {
                GetPassengerDetailsByBookingId_BookingResult _passInfo = new GetPassengerDetailsByBookingId_BookingResult();
                _passInfo = pPassengerInfoModelData.GetPassengerDetailsResult;
                if (_passInfo.wCrtDt == DateTime.MinValue) {
                    _passInfo.wCrtDt = RollsMary.Share.Utils.Now;
                    _passInfo.wCrtBy = LoginInfo.wUserRid.GetValueOrDefault();
                }
                _passInfo.wBookingRid = RoomBookingHotelResult.wBookingRid;
                _passInfo.wRefNo = Helper.Utils.GetPassengerRefNo(_bookingNo, _passInfo.wPassengerSeqNo);
                PassengerInfoListData.Add(_passInfo);

                if (__setPassengerTravelDocList != null && __setPassengerTravelDocList.Count > 0) {
                    __setPassengerTravelDocList.RemoveAll(x => x.wPassengerDetailsRid == _passInfo.wPassengerSeqNo);
                    __setPassengerTravelDocList.RemoveAll(x => x.wPassengerDetailsRid == _passInfo.RowID);
                } else
                    __setPassengerTravelDocList = new List<BookingService.SetPassengerTravelDocResult>();
                if (pPassengerInfoModelData.SetPassengerTravelDocResult != null && pPassengerInfoModelData.SetPassengerTravelDocResult.Count > 0)
                    __setPassengerTravelDocList.AddRange(pPassengerInfoModelData.SetPassengerTravelDocResult);
            }
        }

        private void CalculateAdditionalAmount() {
            if (RoomBookingDetailsResultData != null) {
                if (ucAdditionalExpensesLstVM != null && ucAdditionalExpensesLstVM.AdditionalExpensesList != null && ucAdditionalExpensesLstVM.AdditionalExpensesList.Count > 0) {
                    var _additionalExpensesLst = ucAdditionalExpensesLstVM.AdditionalExpensesList.Where(a => a.wBookingStatus.ToUpper().Equals("C") || a.wBookingStatus.ToUpper().Equals("P"));
                    if (_additionalExpensesLst != null) {
                        RoomBookingDetailsResultData.wAdditionalFee = _additionalExpensesLst.Sum(a => a.wTotalAmt);
                    }
                }
            }
        }

        private void CalculateDayOfStay() {
            int totalDays = 0;
            if (CheckInDate != DateTime.MinValue && CheckOutDate != DateTime.MinValue && CheckInDate.Date != CheckOutDate.Date) {
                TimeSpan ts = CheckOutDate - CheckInDate;
                totalDays = (int)Math.Ceiling(ts.TotalDays);
                if (ts.TotalDays < 1 && ts.TotalDays > 0)
                    totalDays = 1;
                else
                    totalDays = (int)(ts.TotalDays);
                DayOfStay = (totalDays < 0 ? 0 : totalDays);
            } else
                DayOfStay = 0;
        }

        //private void CalculateDayOfStay() {
        //    int totalDays = 0;
        //    if (CheckInDate != null && CheckInDate != null) {
        //        if (CheckInDate == CheckOutDate) {
        //            totalDays = 1;
        //        } else {
        //            TimeSpan ts = CheckOutDate - CheckInDate;
        //            totalDays = (int)Math.Ceiling(ts.TotalDays);
        //            if (ts.TotalDays < 1 && ts.TotalDays > 0)
        //                totalDays = 1;
        //            else
        //                totalDays = (int)(ts.TotalDays);
        //        }
        //    }
        //    DayOfStay = (totalDays < 0 ? 0 : totalDays);
        //}

        private void ChangeAmountAndCost() {
            if (HotelCheckInListData != null && HotelCheckInListData.Count > 0) {
                if (UseAgencyAllotment) {
                    if (!(new[] { "CL", "UQ", "C", "RF" }.Contains(__originalBookingStatus))) {
                        TotalCost = HotelCheckInListData.Sum(x => x.wCost);
                        TotalAmount = HotelCheckInListData.Sum(x => x.wPrice);
                    }
                } else {
                    if (RoomBookingDetailsResultData.wBookingStatus == "C") {
                        TotalCost = HotelCheckInListData.Sum(x => x.wCost);
                    } else {
                        TotalCost = HotelCheckInListData.Sum(x => x.wCost);
                        TotalAmount = HotelCheckInListData.Sum(x => x.wPrice);
                    }
                }
            }
        }

        private bool CheckRoomNumber() {
            try {
                //房号，酒店，时间不为空,新增的时候 都要check 房号
                if (!string.IsNullOrEmpty(RoomNumber) && (ParamIn.bActionType.Equals(ActionType.INSERT) || __roomBookingDetailsOldData.wRoomNo != RoomNumber) && SelectedHotel != null && CheckInDate != null && CheckOutDate != null) {
                    GetRoomNoRt _rt = new GetRoomNoRt() {
                        pFromDt = CheckInDate,
                        pToDt = CheckOutDate,
                        pRoomNo = RoomNumber,
                        pHotelRid = Convert.ToInt64(SelectedHotel.Key),
                        pBookingRoomId = RoomBookingDetailsResultData.RowID,
                        bIp = LoginInfo.wCurrentIp
                    };
                    GetRoomNoRp _u = __repository.CheckRoomNo(_rt);
                    if (_u.wLst.Count() > 0 && _u.wLst[0].wCount > 0) {
                        return true;
                    }
                }
            } catch (Exception) {
            }
            return false;
        }

        private bool ComparePassengerInfoDataChanges() {
            if (__oldPassengerInfoListData == null && PassengerInfoListData != null && PassengerInfoListData.Count > 0) {
                return true;
            }
            if (PassengerInfoListData == null && __oldPassengerInfoListData != null && __oldPassengerInfoListData.Count > 0) {
                return true;
            }
            if (PassengerInfoListData != null && __oldPassengerInfoListData != null) {
                if (PassengerInfoListData.Count() != __oldPassengerInfoListData.Count())
                    return true;
                else {
                    for (int i = 0; i < PassengerInfoListData.Count(); i++) {
                        if (__oldPassengerInfoListData[i].wCasinoCardRid != PassengerInfoListData[i].wCasinoCardRid ||
                            __oldPassengerInfoListData[i].wPersonRid != PassengerInfoListData[i].wPersonRid ||
                            __oldPassengerInfoListData[i].wRemark != PassengerInfoListData[i].wRemark ||
                            __oldPassengerInfoListData[i].wRequesterAcc != PassengerInfoListData[i].wRequesterAcc ||
                            __oldPassengerInfoListData[i].wApplicationType != PassengerInfoListData[i].wApplicationType ||
                            __oldPassengerInfoListData[i].wApplicationStatus != PassengerInfoListData[i].wApplicationStatus ||
                            __oldPassengerInfoListData[i].wAmount != PassengerInfoListData[i].wAmount ||
                            __oldPassengerInfoListData[i].wCost != PassengerInfoListData[i].wCost ||
                            __oldPassengerInfoListData[i].wIsValidDateLessThanSixMnth != PassengerInfoListData[i].wIsValidDateLessThanSixMnth ||
                            __oldPassengerInfoListData[i].wRefRid != PassengerInfoListData[i].wRefRid ||
                            __oldPassengerInfoListData[i].wCancelDebitDt != PassengerInfoListData[i].wCancelDebitDt ||
                            __oldPassengerInfoListData[i].wCancelDt != PassengerInfoListData[i].wCancelDt ||
                            __oldPassengerInfoListData[i].wCancelReasonCd != PassengerInfoListData[i].wCancelReasonCd ||
                            __oldPassengerInfoListData[i].wOtherReason != PassengerInfoListData[i].wOtherReason ||
                            __oldPassengerInfoListData[i].wStatus != PassengerInfoListData[i].wStatus ||
                            __oldPassengerInfoListData[i].wPassengerBookingStatus != PassengerInfoListData[i].wPassengerBookingStatus)
                            return true;
                    }
                }
            }

            return false;
        }

        private bool CompareRoomBookingChanges() {
            if (__roomBookingDetailsOldData == null)
                return false;

            if (__roomBookingDetailsOldData.wHotelRid != __selectedHotelRid)
                return true;
            else if (__roomBookingDetailsOldData.wHotelRoomRid != (UseAgencyAllotment ? -1 : RoomBookingDetailsResultData.wHotelRoomRid))
                return true;
            else if (__roomBookingDetailsOldData.wTravelAgencyRid != (UseAgencyAllotment ? RoomBookingDetailsResultData.wTravelAgencyRid : -1))
                return true;
            else if (__roomBookingDetailsOldData.wAllotmentGroupRid != (UseAgencyAllotment ? -1 : AllotmentGroupRid))
                return true;
            else if (__roomBookingDetailsOldData.wOrderNo != RoomBookingDetailsResultData.wOrderNo)
                return true;
            else if (__roomBookingDetailsOldData.wBedType != RoomBookingDetailsResultData.wBedType)
                return true;
            else if (__roomBookingDetailsOldData.wDayOfStay != DayOfStay)
                return true;
            else if (__roomBookingDetailsOldData.wOrderNo != RoomBookingDetailsResultData.wOrderNo)
                return true;
            else if (__roomBookingDetailsOldData.wPaymentMethod != SelectedPaymentMethod)
                return true;
            else if (__roomBookingDetailsOldData.wReceiptNo != RoomBookingDetailsResultData.wReceiptNo)
                return true;
            else if (__roomBookingDetailsOldData.wConfirmationNo != RoomBookingDetailsResultData.wConfirmationNo)
                return true;
            else if (__roomBookingDetailsOldData.wCashReceiptNo != RoomBookingDetailsResultData.wCashReceiptNo)
                return true;
            else if (__roomBookingDetailsOldData.wGetKeyMethod != RoomBookingDetailsResultData.wGetKeyMethod)
                return true;
            else if (__roomBookingDetailsOldData.wCurrCode != RoomBookingDetailsResultData.wCurrCode)
                return true;
            else if (__roomBookingDetailsOldData.wUseMemberCard != RoomBookingDetailsResultData.wUseMemberCard)
                return true;
            else if (__roomBookingDetailsOldData.wIncludeBreakfast != IsIncludeBreakfast)
                return true;
            else if (__roomBookingDetailsOldData.wUseExtraAllotment != (IsUseExtraAllotment ? 'Y' : 'N'))
                return true;
            else if (__roomBookingDetailsOldData.wUseUpAllotment != IsUseUpAllotment)
                return true;
            else if (__roomBookingDetailsOldData.wTotalAmount != TotalAmount)
                return true;
            else if (__roomBookingDetailsOldData.wAdditionalFee != RoomBookingDetailsResultData.wAdditionalFee)
                return true;
            else if (__roomBookingDetailsOldData.wActualTotalAmount != RoomBookingDetailsResultData.wActualTotalAmount)
                return true;
            else if (__roomBookingDetailsOldData.wTotalCost != TotalCost)
                return true;
            else if (__roomBookingDetailsOldData.wRoomNo != RoomBookingDetailsResultData.wRoomNo)
                return true;
            else if (__roomBookingDetailsOldData.wGetKeyPasscode != RoomBookingDetailsResultData.wGetKeyPasscode)
                return true;
            else if (__roomBookingDetailsOldData.wHasStaffGetKey != RoomBookingDetailsResultData.wHasStaffGetKey)
                return true;
            else if (__roomBookingDetailsOldData.wHasClientGetKey != RoomBookingDetailsResultData.wHasClientGetKey)
                return true;
            else if (__roomBookingDetailsOldData.wReGetKeyDate != RoomBookingDetailsResultData.wReGetKeyDate)
                return true;
            else if (__roomBookingDetailsOldData.wRoomExpenseState != RoomBookingDetailsResultData.wRoomExpenseState)
                return true;
            else if (__roomBookingDetailsOldData.wQuickCollectKey != RoomBookingDetailsResultData.wQuickCollectKey)
                return true;
            else if (__roomBookingDetailsOldData.wSmsCount != RoomBookingDetailsResultData.wSmsCount)
                return true;
            else if (__roomBookingDetailsOldData.wCallCustomer != RoomBookingDetailsResultData.wCallCustomer)
                return true;
            else if (__roomBookingDetailsOldData.wIsConsigned != RoomBookingDetailsResultData.wIsConsigned)
                return true;
            else if (__roomBookingDetailsOldData.wIsCleaning != RoomBookingDetailsResultData.wIsCleaning)
                return true;
            else if (__roomBookingDetailsOldData.wWarmReminderSMS != RoomBookingDetailsResultData.wWarmReminderSMS)
                return true;
            else if (__roomBookingDetailsOldData.wNoteRemark != RoomBookingDetailsResultData.wNoteRemark)
                return true;
            else if (__roomBookingDetailsOldData.wIsConnectedRoom != RoomBookingDetailsResultData.wIsConnectedRoom)
                return true;
            else if (__roomBookingDetailsOldData.wRoomSMSSent != RoomBookingDetailsResultData.wRoomSMSSent)
                return true;
            else if (__roomBookingDetailsOldData.wDisplayAgencyHotel != (DisplayAgencyHotel ? 'Y' : 'N'))
                return true;
            else if (__roomBookingDetailsOldData.wUseAgencyAllotment != (UseAgencyAllotment ? 'Y' : 'N'))
                return true;
            else if (__roomBookingDetailsOldData.wBookingStatus != Status)
                return true;
            else if (__roomBookingDetailsOldData.wCancelReasonCd != UCDebitDateVM.wCancelReason)
                return true;
            else if (__roomBookingDetailsOldData.wNoteRemark != RoomBookingDetailsResultData.wNoteRemark)
                return true;
            else if (__roomBookingDetailsOldData.wRemark != RoomBookingDetailsResultData.wRemark)
                return true;
            else if (__roomBookingDetailsOldData.wSameFloor != RoomBookingDetailsResultData.wSameFloor)
                return true;
            else if (__roomBookingDetailsOldData.wCheckoutRemarks != RoomBookingDetailsResultData.wCheckoutRemarks)
                return true;
            else if (__roomBookingDetailsOldData.wTravelPkgRid.ToString() != (string.IsNullOrEmpty(UcTravelPackageVM.wTravePkgRid) ? "-1" : UcTravelPackageVM.wTravePkgRid))
                return true;
            else if (__roomBookingDetailsOldData.wEventCodeRid != UcTravelPackageVM.wEventCodeRid)
                return true;
            else if (__roomBookingDetailsOldData.wCancelDt != UCDebitDateVM.wCancelDate ||
                __roomBookingDetailsOldData.wCancelDebitDt != UCDebitDateVM.wCancelDebitDate ||
                __roomBookingDetailsOldData.wCancelReasonCd != UCDebitDateVM.wCancelReason ||
                __roomBookingDetailsOldData.wOtherReason != (string.IsNullOrEmpty(UCDebitDateVM.wOtherReason) ? "" : UCDebitDateVM.wOtherReason))
                return true;
            else if (__setBookingResultOldData.wDebitDt != UCDebitDateVM.wDebitDate ||
                __setBookingResultOldData.wExpDt != UCDebitDateVM.wExpenseDateTime)
                return true;
            return false;
        }

        private void CopyOrderData(Object pRecord) {
            if (RoomBookingDetailsResultData != null && RoomBookingDetailsResultData.RowID < 1) {
                ShowMessage(DialogType.Information, Lang.Msg_SaveBookingValidationMessage);
                return;
            }
            ActionRoomBookingDetailsRt tempactionRoomBooking = new ActionRoomBookingDetailsRt() { bIp = LoginInfo.wCurrentIp };
            tempactionRoomBooking.pBookingResult = GetBookingResultRecord();
            tempactionRoomBooking.pSetRoomBookingDetailsResult = LoadRoomBookingDetailsResult();
            Before_CloseCommand();
            base.Run_CloseCommand();

            ModelBase _param = new ModelBase() { bData = tempactionRoomBooking, bActionType = ActionType.COPY, bFunctionCd = ViewModelCode.BOOKINGCHECKINLST, bRowID = ParamIn.bRowID };
            CreatePopup(typeof(RoomBookingDtlView), string.Empty, _param, true, _param.bActionType);
        }

        private void CreateHotelCheckInList(GetRoomPricingDetailsByRoomIdAllotmentIdResult roomDetails, char IsExtraRoom) {
            GetHotelDailyCheckInRecordByRoombookingIdResult _hotelCheckIn = new GetHotelDailyCheckInRecordByRoombookingIdResult() {
                wAgencyRoom = 'N',
                wAllotmentGroupRid = roomDetails.wAllotmentGroupRid,
                wBookingDate = roomDetails.wDate,
                wAllotmentType = AllotmentRoomNameLst.Find(x => x.Key == AllotmentGroupRid.ToString())?.Title,
                wHotelRid = __selectedHotelRid,
                wHotelName = HotelLst.FirstOrDefault(x => x.Key == __selectedHotelRid.ToString())?.Title,
                wRoomRid = roomDetails.wRoomRid,
                WRoomName = RoomLst?.Find(x => x.Key == roomDetails.wRoomRid.ToString())?.Title,
                wCurrCode = RoomBookingDetailsResultData.wCurrCode,
                wRoomNo = string.IsNullOrEmpty(RoomNumber) ? string.Empty : RoomNumber,
                wUpdBy = base.UpdateUserRid ?? 0,
                wDismiss = 'N',
                wExtent = 'N',
                wStatus = 'A',
                wIncludeBreakfast = IsIncludeBreakfast,
                wExtraRoom = IsExtraRoom,
                wCrtDt = RollsMary.Share.Utils.Now,
                wCName = LoginInfo.wUserId,
                wCost = roomDetails.wRoomCost,
                wPrice = roomDetails.wRoomPrice + (IsIncludeBreakfast == 'Y' ? roomDetails.wBreakfastPrice : 0),
                wBookingStatus = "P"
            };
            HotelCheckInListData.Add(_hotelCheckIn);
        }

        private void CreateHotelCheckInListForAgencyHotel(DateTime date) {
            GetHotelDailyCheckInRecordByRoombookingIdResult _hotelCheckIn = new GetHotelDailyCheckInRecordByRoombookingIdResult() {
                wAgencyRoom = 'Y',
                wAllotmentGroupRid = -1,
                wBookingDate = date,
                wAllotmentType = "",
                wHotelRid = __selectedHotelRid,
                wHotelName = HotelLst.FirstOrDefault(x => x.Key == __selectedHotelRid.ToString())?.Title ?? string.Empty,
                wRoomRid = -1,
                WRoomName = "",
                wCurrCode = RoomBookingDetailsResultData.wCurrCode,
                wRoomNo = string.IsNullOrEmpty(RoomNumber) ? string.Empty : RoomNumber,
                wUpdBy = base.UpdateUserRid ?? 0,
                wDismiss = 'N',
                wExtent = 'N',
                wStatus = 'A',
                wIncludeBreakfast = IsIncludeBreakfast,
                wExtraRoom = 'N',
                wCrtDt = RollsMary.Share.Utils.Now,
                wCName = LoginInfo.wUserId,
                wPrice = 0,
                wCost = 0,
                wBookingStatus = "P"
            };

            //恢复原来已设置日期的价格、成本，如果是新增的入住记录，价格和成本默认为0
            var tempHotelCheckIn = _tempHotelCheckInListData?.FirstOrDefault(item => item.wBookingDate == date);
            if (tempHotelCheckIn != null) {
                _hotelCheckIn.wPrice = tempHotelCheckIn.wPrice;
                _hotelCheckIn.wCost = tempHotelCheckIn.wCost;
            }
            HotelCheckInListData.Add(_hotelCheckIn);
        }

        private UcPassengerInfoModel CreatePassengerInfoDetails(GetPassengerDetailsByBookingId_BookingResult _result) {
            string _bookingNo = RoomBookingDetailsResultData.wRefNo; //string.Format("{0}-{1}", RoomBookingDetailsResultData.wRefNo, RoomBookingDetailsResultData.wBookingSeqNo.ToString("D3"));
            UcPassengerInfoModel _ucPassengerInfoModel = new UcPassengerInfoModel();
            _ucPassengerInfoModel.BookingType = BookingType.HOTEL;
            _ucPassengerInfoModel.ReqAgentCode = UcStrCounterAndAccountVM.wAccountRequested;
            _ucPassengerInfoModel.wDebitDt = UCDebitDateVM.wDebitDate;
            _ucPassengerInfoModel.wExpDt = UCDebitDateVM.wExpenseDateTime;
            if (_result != null) {
                _ucPassengerInfoModel.ReqAgentCodeIn = _result.wRequesterAcc;
                _ucPassengerInfoModel.BookingClientStatus = _result.wPassengerBookingStatus;
                _ucPassengerInfoModel.ReqAgentCodeIn = _result.wRequesterAcc;
                if (RoomBookingDetailsResultData != null && _result != null) {
                    //Opend Passenger Info Page from booking page to update data
                    _ucPassengerInfoModel.GetPassengerDetailsResult = _result;
                    _ucPassengerInfoModel.wPassengerSeqNo = _result.wPassengerSeqNo.GetValueOrDefault(0);
                    _ucPassengerInfoModel.BookingRefNo = Helper.Utils.GetPassengerRefNo(_bookingNo, _result.wPassengerSeqNo);
                    if (__setPassengerTravelDocList != null && __setPassengerTravelDocList.Count > 0) {
                        List<SetPassengerTravelDocResult> _list = new List<BookingService.SetPassengerTravelDocResult>();
                        _list.AddRange(__setPassengerTravelDocList.FindAll(x => x.wPassengerDetailsRid == _result.wPassengerSeqNo));
                        _list.AddRange(__setPassengerTravelDocList.FindAll(x => x.wPassengerDetailsRid == _result.RowID));
                        _ucPassengerInfoModel.SetPassengerTravelDocResult = _list;
                    }
                }
            }
            _ucPassengerInfoModel.wDebitDt = UCDebitDateVM.wDebitDate;
            _ucPassengerInfoModel.wExpDt = UCDebitDateVM.wExpenseDateTime;
            _ucPassengerInfoModel.BookingRid = RoomBookingHotelResult.wBookingRid;
            _ucPassengerInfoModel.BookingStatus = RoomBookingDetailsResultData.wBookingStatus;
            // We need to remove all Row Ids before save which are having value < 0 and reest it to 0.

            if (_result == null) {
                _ucPassengerInfoModel.ReqAgentCodeIn = Convert.ToInt64(UcStrCounterAndAccountVM.wAccountRequested);
                _ucPassengerInfoModel.GetPassengerDetailsResult = new GetPassengerDetailsByBookingId_BookingResult();
                if (PassengerInfoListData != null) {
                    _ucPassengerInfoModel.wPassengerSeqNo = Convert.ToInt16((PassengerInfoListData.Max(x => x.wPassengerSeqNo) + 1) > 0 ? (PassengerInfoListData.Max(x => x.wPassengerSeqNo) + 1) : 1);
                } else if (PassengerInfoListData.Count < 1 || PassengerInfoListData == null) {
                    _ucPassengerInfoModel.wPassengerSeqNo = 1;
                }
                _ucPassengerInfoModel.GetPassengerDetailsResult.wPassengerSeqNo = _ucPassengerInfoModel.wPassengerSeqNo;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wCrtDt = RollsMary.Share.Utils.Now;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wStatus = "A";
                _ucPassengerInfoModel.GetPassengerDetailsResult.wCrtBy = base.UpdateUserRid ?? 0;
                _ucPassengerInfoModel.BookingClientStatus = string.Empty;

                if (PassengerInfoListData != null && PassengerInfoListData.Count > 0)
                    _ucPassengerInfoModel.GetPassengerDetailsResult.RowID = 0;
                _ucPassengerInfoModel.BookingRefNo = Helper.Utils.GetPassengerRefNo(_bookingNo, _ucPassengerInfoModel.GetPassengerDetailsResult.wPassengerSeqNo);
            }
            return _ucPassengerInfoModel;
        }

        private void DeleteAdditonalExpenseDetails(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord }, "ADDITIONALEXPENSESLST");
            }
        }

        private void DeletePassengerInfo(object pRecord) {
            Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord }, "BOOKINGCHECKINPASSENGERLST");
        }

        private void EditAdditonalExpenseDetails(object pRecord) {
            AdditionalExpensesDetails result = pRecord as AdditionalExpensesDetails;
            ModelBase _param = new ModelBase() { bData = new GetAdditionalExpenseResult(), bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            _param.bPageActionType = "AdditionalExpenseDetails";
            _param.bRowID = result.wBookingRefRid;
            _param.bMsg = "Room";
            CreatePopup(typeof(AdditionalExpensesInfoDtlView), "", _param, true, ActionType.UPDATE, true, false);
            LoadAdditionalExpenseDetails(RoomBookingDetailsResultData.RowID);
        }

        private async void EditCashTransfer(object pRecord) {
            GetCashTransferLst_UserControlResult _rec = pRecord as GetCashTransferLst_UserControlResult;
            ModelBase _param = new ModelBase() { bRowID = _rec.RowID, bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            CreatePopup(typeof(CashTransferDtlView), "", _param, true, ActionType.UPDATE);
            UcCashTransferVM.BookingRid = RoomBookingDetailsResultData.wBookingRid;
            await UcCashTransferVM.LoadData();
        }

        private async void EditChangeCheckInDatePage(object pRecord) {
            GetHotelChangeCheckInListByRoomBookingRIdResult tempParam = pRecord as GetHotelChangeCheckInListByRoomBookingRIdResult;
            GetHotelChangeCheckInListResult result = new GetHotelChangeCheckInListResult {
                wRoomBookingRid = tempParam.wRoomBookingRid,
                RowID = tempParam.RowID,
                UseAgencyAllotment = RoomBookingDetailsResultData.wUseAgencyAllotment
            };
            ModelBase _param = new ModelBase() { bRowID = result.RowID, bData = result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.CHANGECHECKINDATEDTL };
            CreatePopup(typeof(ChangeCheckinDateDtlView), "", _param, true, ActionType.UPDATE);
            //數據改變了則重新load
            if (_param != null && _param.bData != null && _param.bData as GetHotelChangeCheckInListResult != result) {
                LoadDataAfterChangeCheckIn(_param.bData as GetRoomBookingDetailsResult);
                //task:更改日期記錄版面更改場館及戶口資料時,房間訂務內的場館及戶口資料都要跟着變--> 判断是否rowid 的最大的 如果不是 说明edit不是最新的更改记录 也不用重新Load 数据
                if (HotelChangeCheckInListResultData.Where(x => x.RowID > tempParam.RowID)?.Any() == false)
                    await LoadBookingData(true);
                __smsType = _param.bRefNo;
            }
        }

        private void EditPassengerInfo(object pRecord) {
            ModelBase _param = new ModelBase() { bData = null, bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            GetPassengerDetailsByBookingId_BookingResult _passengerDetailsByBookingIdResult = pRecord as GetPassengerDetailsByBookingId_BookingResult;
            __editPassInfo = _passengerDetailsByBookingIdResult;
            _param.bData = CreatePassengerInfoDetails(_passengerDetailsByBookingIdResult);
            _param.bRowID = _passengerDetailsByBookingIdResult.wPersonRid;
            _param.bPageActionType = ViewModelCode.UCPASSENGERINFO;
            CreatePopup(typeof(UcPassengerInfoView), string.Empty, _param, true, ActionType.UPDATE);
            if (_param.bPageActionType.Equals(ViewModelCode.UCPASSENGERINFO) && _param.bData != null) {
                BindPassenger(_param.bData as UcPassengerInfoModel);
            }
        }

        private void EnableDisableControls() {
            /* ----- Grid Visibility Common Code Started ----- */
            IsInitState = true;
            TypeOfBooking = BookingType.ROOM;
            UpdateGridVisibilityHandler(Status);
            //ucAdditionalExpensesLstVM.IsVisibleAddAdditionalExpBtn = AdditionalExpGridStatusHandler.AddVisibility;
            ucAdditionalExpensesLstVM.IsVisibleAddAdditionalExpBtn = true;
            ucAdditionalExpensesLstVM.IsVisibleDeleteAdditionalExpBtn = AdditionalExpGridStatusHandler.DeleteVisibility;
            ucAdditionalExpensesLstVM.IsVisibleEditAdditionalExpBtn = AdditionalExpGridStatusHandler.EditVisibility;
            /* ----- Grid Visibility Common Code Ended ----- */
            IsEnableCheckInGroup = false;
            UcTravelPackageVM.IsEnable = true;
            LockUnlockServiceCounter(true, false);

            switch (Status) {
                case "P":
                    IsEnableBookingDetails = true;
                    UCDebitDateVM.IsExpenseDateEnable = true;
                    UCDebitDateVM.IsDebitDateEnable = true;
                    UcStrCounterAndAccountVM.IsDebitClientEnable = true;
                    break;

                case "C":
                    IsCanEnable = false;
                    IsEnableBookingDetails = false;
                    IsPaymentMethod_DC = false;
                    UCDebitDateVM.IsExpenseDateEnable = false;
                    UCDebitDateVM.IsDebitDateEnable = false;
                    UCDebitDateVM.IsCancelVisible = false;
                    UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = false;
                    UcStrCounterAndAccountVM.IsDebitServiceCounterEnable = false;
                    break;

                case "CI":
                    IsEnableBookingDetails = false;
                    IsPaymentMethod_DC = false;
                    UCDebitDateVM.IsExpenseDateEnable = false;
                    UCDebitDateVM.IsDebitDateEnable = false;
                    UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = false;
                    UcStrCounterAndAccountVM.IsDebitServiceCounterEnable = false;
                    break;

                case "CL":
                    IsEnableBookingDetails = false;
                    IsPaymentMethod_DC = false;
                    LoadCancellationInfo();
                    UCDebitDateVM.IsExpenseDateEnable = false;
                    UCDebitDateVM.IsCancelDebitVisible = false;
                    UCDebitDateVM.IsCancelVisible = true;
                    UCDebitDateVM.IsDebitDateEnable = false;
                    UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = false;
                    UcStrCounterAndAccountVM.IsDebitServiceCounterEnable = false;
                    break;

                case "RF":
                    IsEnableBookingDetails = false;
                    IsPaymentMethod_DC = false;
                    LoadCancellationInfo();
                    UCDebitDateVM.IsExpenseDateEnable = false;
                    UCDebitDateVM.IsCancelVisible = true;
                    UCDebitDateVM.IsCancelDebitVisible = true;
                    UCDebitDateVM.IsDebitDateEnable = false;
                    UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = false;
                    UcStrCounterAndAccountVM.IsDebitServiceCounterEnable = false;
                    break;

                case "UQ":
                    IsEnableBookingDetails = false;
                    IsPaymentMethod_DC = false;
                    LoadCancellationInfo();
                    UCDebitDateVM.IsExpenseDateEnable = false;
                    UCDebitDateVM.IsCancelVisible = false;
                    UCDebitDateVM.IsDebitDateEnable = false;
                    UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = false;
                    UcStrCounterAndAccountVM.IsDebitServiceCounterEnable = false;
                    break;

                case "CO":
                    IsEnableBookingDetails = false;
                    IsPaymentMethod_DC = false;
                    UCDebitDateVM.IsExpenseDateEnable = false;
                    UCDebitDateVM.IsDebitDateEnable = false;
                    UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = false;
                    UcStrCounterAndAccountVM.IsDebitServiceCounterEnable = false;
                    break;
            }
            IsInitState = false;
        }

        private void ExpenseAmountCalculations() {
            switch (SelectedPaymentMethod) {
                case "GC":
                case "DA":
                case "ST-CASH": //Sun Travel-Cash
                case "ST-AP": //Sun Travel-Alipay
                case "ST-BT": //Sun Travel-Bank Transfer
                case "ST-CC": //Sun Travel-Credit Card
                    RoomBookingDetailsResultData.wActualTotalAmount = TotalAmount;
                    break;

                default:
                    RoomBookingDetailsResultData.wActualTotalAmount = 0;
                    break;
            }
        }

        private AdditionalExpenseServiceCounter GetAdditionalExpenseServiceCounterDetails(long wBookingRefRid) {
            AdditionalExpenseServiceCounter additionalExpenseServiceCounter = new AdditionalExpenseServiceCounter();

            GetBookingResult AdditionalExpBookingResultData = new GetBookingResult();
            GetBookingRp _rp = GetBookingDetails(wBookingRefRid);
            if (_rp.msg.Equals("OK") && _rp.wRecordCount > 0) {
                AdditionalExpBookingResultData = _rp.wLst.FirstOrDefault();
            } else {
                ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
            }

            if (RoomBookingDetailsResultData != null) {
                //if (!string.IsNullOrEmpty(BookingResultData.wReqAgentCodeIn)) {
                //    GetAgentAuthList_ByAgentCodeInForPassengerRp objDetails = __repository.GetAgentAuthList_ByAgentCodeInForPassenger(new GetAgentAuthList_ByAgentCodeInForPassengerRt() { pAgentCodeIn = AdditionalExpBookingResultData.wReqAgentCodeIn, pwType = "", pwStatus = 'A', bLangCd = LoginInfo.wUsrSysLang });
                //    if (objDetails.msg.Equals("OK") && objDetails.wRecordCount > 0 && objDetails.wLst != null && objDetails.wLst.Length > 0) {
                //        additionalExpenseServiceCounter.wAgentCode1 = objDetails.wLst[0].wAgentCode;
                //        additionalExpenseServiceCounter.wAgentCName1 = objDetails.wLst[0].ChName;
                //    }
                //}

                //if (!string.IsNullOrEmpty(BookingResultData.wDebitAgentCodeIn)) {
                //    GetAgentAuthList_ByAgentCodeInForPassengerRp objDetails = __repository.GetAgentAuthList_ByAgentCodeInForPassenger(new GetAgentAuthList_ByAgentCodeInForPassengerRt() { pAgentCodeIn = AdditionalExpBookingResultData.wDebitAgentCodeIn, pwType = "", pwStatus = 'A', bLangCd = LoginInfo.wUsrSysLang });
                //    if (objDetails.msg.Equals("OK") && objDetails.wRecordCount > 0 && objDetails.wLst != null && objDetails.wLst.Length > 0) {
                //        additionalExpenseServiceCounter.wAgentCode2 = objDetails.wLst[0].wAgentCode;
                //        additionalExpenseServiceCounter.wAgentCName2 = objDetails.wLst[0].ChName;
                //        additionalExpenseServiceCounter.wDebitAccountName = objDetails.wLst[0].wCName;
                //    }
                //}

                if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wClientRequested)) {
                    var objDetails = __repository.GetAgentAuthList_ByAgentCodeInForPassenger(new BookingService.GetAgentAuthList_ByAgentCodeInForPassengerRt() { pAgentCodeIn = AdditionalExpBookingResultData.wReqCustomerRid.ToString(), pwType = "", pwStatus = 'A', bLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });
                    if (objDetails.msg.Equals("OK") && objDetails.wRecordCount > 0 && objDetails.wLst != null && objDetails.wLst.Length > 0) {
                        //UcStrCounterAndAccountVM2.cmbClientText = objDetails.wLst[0].wCName;
                        additionalExpenseServiceCounter.wClientRequestedName = objDetails.wLst[0].wCName;
                    }
                }

                if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wDebitClientAccount)) {
                    var objDetails = __repository.GetAgentAuthList_ByAgentCodeInForPassenger(new BookingService.GetAgentAuthList_ByAgentCodeInForPassengerRt() { pAgentCodeIn = AdditionalExpBookingResultData.wDebitCustomerRid.ToString(), pwType = "", pwStatus = 'A', bLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });
                    if (objDetails.msg.Equals("OK") && objDetails.wRecordCount > 0 && objDetails.wLst != null && objDetails.wLst.Length > 0) {
                        //UcStrCounterAndAccountVM2.cmbDebitClientText = objDetails.wLst[0].wCName;
                        additionalExpenseServiceCounter.wDebitClientAccountName = objDetails.wLst[0].wCName;
                    }
                }

                if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wStaffRequested)) {
                    var objDetails = __repository.GetMUsr_ById(new BookingService.GetMUsr_ByIdRt() { pRowId = AdditionalExpBookingResultData.wReqUserRid, bLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });
                    if (objDetails.msg.Equals("OK") && objDetails.wRecordCount > 0 && objDetails.wLst != null && objDetails.wLst.Length > 0) {
                        //UcStrCounterAndAccountVM2.cmbStaffReqText = objDetails.wLst[0].wCName;
                        additionalExpenseServiceCounter.wStaffRequestedName = objDetails.wLst[0].wCName;
                    }
                }
                additionalExpenseServiceCounter.wAccountRequested = AdditionalExpBookingResultData.wReqAgentCodeIn;
                additionalExpenseServiceCounter.wDebitStrCounter = AdditionalExpBookingResultData.wDebitCounterRid.ToString();

                additionalExpenseServiceCounter.wAssistantBooker = AdditionalExpBookingResultData.wAsstBooker;
                additionalExpenseServiceCounter.wAssistantBookerPhn = AdditionalExpBookingResultData.wAssBookerTel;

                additionalExpenseServiceCounter.wDebitAccount = AdditionalExpBookingResultData.wDebitAgentCodeIn;
                additionalExpenseServiceCounter.wClientRequested = AdditionalExpBookingResultData.wReqCustomerRid.ToString();
                additionalExpenseServiceCounter.wDebitClientAccount = AdditionalExpBookingResultData.wDebitCustomerRid.ToString();
                additionalExpenseServiceCounter.wDepartmentRequested = AdditionalExpBookingResultData.wReqDepartment;
                additionalExpenseServiceCounter.wReqStrCounter = AdditionalExpBookingResultData.wReqCounterRid.ToString();
                additionalExpenseServiceCounter.wStaffRequested = AdditionalExpBookingResultData.wReqUserRid.ToString();
                additionalExpenseServiceCounter.wDebitDate = RollsMary.Share.Utils.Now;
                additionalExpenseServiceCounter.wRefNo = AdditionalExpBookingResultData.wRefNo;
                additionalExpenseServiceCounter.wEventCodeRid = AdditionalExpBookingResultData.wEventCodeRid;
                additionalExpenseServiceCounter.wDeptFollwedCd = AdditionalExpBookingResultData.wDeptFollwedCd;
                additionalExpenseServiceCounter.wStaffTelephone = AdditionalExpBookingResultData.wStaffTelephone;
                additionalExpenseServiceCounter.wStaffFollwedRid = AdditionalExpBookingResultData.wStaffFollwedRid;
                additionalExpenseServiceCounter.wOwnerAuthTelephone = AdditionalExpBookingResultData.wOwnerAuthTelephone;
                additionalExpenseServiceCounter.wAsstBookerEmail = AdditionalExpBookingResultData.wAsstBookerEmail;
            }
            return additionalExpenseServiceCounter;
        }

        private GetBookingRp GetBookingDetails(long wBookingRid) {
            return __repository.GetBooking(new GetBookingRt() { pBookingId = wBookingRid, bIp = LoginInfo.wCurrentIp });
        }

        private SetBookingResult GetBookingResultRecord() {
            SetBookingResult _setBookingResult = new SetBookingResult();

            _setBookingResult.wDebitDt = UCDebitDateVM.wDebitDate == null ? RollsMary.Share.Utils.Now : (DateTime)UCDebitDateVM.wDebitDate;
            _setBookingResult.wExpDt = (DateTime)UCDebitDateVM.wExpenseDateTime;

            _setBookingResult.RowID = RoomBookingDetailsResultData.wBookingRid;
            if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wDebitStrCounter))
                _setBookingResult.wDebitCounterRid = Convert.ToInt64(UcStrCounterAndAccountVM.wDebitStrCounter);

            if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wReqStrCounter))
                _setBookingResult.wReqCounterRid = Convert.ToInt64(UcStrCounterAndAccountVM.wReqStrCounter);

            _setBookingResult.wReqAgentCodeIn = UcStrCounterAndAccountVM.wAccountRequested;

            _setBookingResult.wDebitAgentCodeIn = UcStrCounterAndAccountVM.wDebitAccount;
            _setBookingResult.wApprovalAgentCodeIn = UcStrCounterAndAccountVM.wOwnerCode; // need to change Acount Owner/Authorizier - query how to get

            if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wClientRequested))
                _setBookingResult.wReqCustomerRid = Convert.ToInt64(UcStrCounterAndAccountVM.wClientRequested);

            if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wDebitClientAccount))
                _setBookingResult.wDebitCustomerRid = Convert.ToInt64(UcStrCounterAndAccountVM.wDebitClientAccount);

            _setBookingResult.wReqDepartment = UcStrCounterAndAccountVM.wDepartmentRequested;

            if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wStaffRequested))
                _setBookingResult.wReqUserRid = Convert.ToInt64(UcStrCounterAndAccountVM.wStaffRequested);

            _setBookingResult.wAsstBooker = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.ComboText) ? "" : UcStrCounterAndAccountVM.ComboText;
            _setBookingResult.wAssBookerTel = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wAssistantBookerPhn) ? "" : UcStrCounterAndAccountVM.wAssistantBookerPhn;
            //_setBookingResult.wUpdBy = (long)LoginInfo.wUserRid;
            _setBookingResult.wUpdBy = base.UpdateUserRid ?? 0;
            _setBookingResult.wDepositAmt = UcStrCounterAndAccountVM.wDepositAmt;
            _setBookingResult.wDepositDebitDt = UcStrCounterAndAccountVM.wDepositDebitDate ?? DateTime.Today;
            _setBookingResult.wBookingStatus = Status;
            _setBookingResult.wBookingType = "ROOM";
            if (BookingResultData != null) {
                _setBookingResult.wUpdDt = BookingResultData.wUpdDt;
                _setBookingResult.wCrtDt = BookingResultData.wCrtDt;
                _setBookingResult.wCrtBy = base.UpdateUserRid ?? 0;
                string _refNo = string.Format("{0}-{1}", BookingResultData.wRefNo.Split('-').First(), RoomBookingDetailsResultData.wBookingSeqNo.ToString("D3"));
                _setBookingResult.wRefNo = _refNo;

                _setBookingResult.wGUID = BookingResultData.wGUID;
            }

            _setBookingResult.wDeptFollwedCd = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wDeptFollwedCd) ? string.Empty : UcStrCounterAndAccountVM.wDeptFollwedCd;
            _setBookingResult.wStaffTelephone = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wStaffTelephone) ? string.Empty : UcStrCounterAndAccountVM.wStaffTelephone;
            _setBookingResult.wStaffFollwedRid = UcStrCounterAndAccountVM.wStaffFollwedRid > 0 ? UcStrCounterAndAccountVM.wStaffFollwedRid : -1;
            _setBookingResult.wAsstBookerEmail = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wAsstBookerEmail) ? string.Empty : UcStrCounterAndAccountVM.wAsstBookerEmail;
            _setBookingResult.wOwnerAuthTelephone = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wOwnerAuthTelephone) ? string.Empty : UcStrCounterAndAccountVM.wOwnerAuthTelephone;
            _setBookingResult.wOtherReason = string.Empty;
            _setBookingResult.wUpdDt = RollsMary.Share.Utils.Now;
            _setBookingResult.wGiftReasonCd = BookingResultData.wGiftReasonCd;
            _setBookingResult.wTravePkgRid = (string.IsNullOrWhiteSpace(UcTravelPackageVM.wTravePkgRid) || !UcTravelPackageVM.IsUseTravelPackage) ? 0 : Convert.ToInt64(UcTravelPackageVM.wTravePkgRid);

            if (Status == "RF" || Status == "UQ" || Status == "CL") {
                _setBookingResult.wCancelBy = LoginInfo.wUserRid.GetValueOrDefault(0);
                _setBookingResult.wOtherReason = UCDebitDateVM.wOtherReason == null ? string.Empty : UCDebitDateVM.wOtherReason;
                if (Status == "RF" || Status == "CL") {
                    _setBookingResult.wCancelReasonCd = UCDebitDateVM.wCancelReason;
                }
                _setBookingResult.wCancelDebitDt = UCDebitDateVM.wCancelDebitDate;
                _setBookingResult.wCancelDt = UCDebitDateVM.wCancelDate;
            }
            return _setBookingResult;
        }

        private void GetRoomPriceDetails() {
            __roomPricingDetails = new List<GetRoomPricingDetailsByRoomIdAllotmentIdResult>();
            if (RoomBookingDetailsResultData != null && __selectedHotelRid > 0) {
                GetRoomPricingDetailsByRoomIdAllotmentIdRt _req = new GetRoomPricingDetailsByRoomIdAllotmentIdRt() {
                    pwRoomRid = RoomBookingDetailsResultData.wHotelRoomRid,
                    pwAllotmentGroupId = AllotmentGroupRid,
                    pwStartDate = CheckInDate,
                    pwEndDate = CheckOutDate,
                    bIp = LoginInfo.wCurrentIp
                };
                GetRoomPricingDetailsByRoomIdAllotmentIdRp _response = __repository.GetRoomPricingDetailsByRoomIdAllotmentId(_req);
                if (_response.wRecordCount > 0) {
                    __roomPricingDetails = _response.wLst.ToList();
                }
            }
        }

        private bool IsCentralServiceCounter() {
            mSysTableModel _item = SysInfo.mSysTable.FirstOrDefault(p => p.wItemCode.Equals("CENTRAL_COUNTER"));
            bool _isCentralServiceCounter = false;
            if (_item != null && _item.wValue != null) {
                _isCentralServiceCounter = (LoginInfo.wServiceCounterRid == Convert.ToInt64(_item.wValue));
            }
            return _isCentralServiceCounter;
        }

        private bool IsHandlingFeeExisted(long pExpenseType = 0, long pExpenseSubType = 0) {
            try {
                return ucAdditionalExpensesLstVM.AdditionalExpensesList.ToList().Where(obj => obj.wExpenseType == pExpenseType && obj.wExpenseSubtype == pExpenseSubType && obj.wBookingStatus == "C").Any();
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
            return false;
        }

        private void KeepOldValues() {
            __roomBookingDetailsOldData = (GetBookingRoomResult)RollsMary.Share.Utils.CloneObject(LoadRoomBookingDetailsResult());
            __setBookingResultOldData = (SetBookingResult)RollsMary.Share.Utils.CloneObject(GetBookingResultRecord());
            UcStrCounterAndAccountVM.SetOldObject();
        }

        private async Task LoadBookingData(bool isChangeCheckIn = false) {//isChangeCheckIn 标记是否是更改入住日期 是则要 Load更改后的数据
            if (RoomBookingDetailsResultData != null) {
                long _bookingRid = (elderActionType == ActionType.UPDATE ? RoomBookingDetailsResultData.wBookingRid : RoomBookingHotelResult.wBookingRid);
                GetBookingRp _rp = __repository.GetBooking(new GetBookingRt() { pBookingId = _bookingRid, bIp = LoginInfo.wCurrentIp });
                if (_rp.msg.Equals("OK") && _rp.wRecordCount > 0) {
                    BookingResultData = _rp.wLst.FirstOrDefault();

                    if (elderActionType == ActionType.UPDATE && !isChangeCheckIn) {
                        BookingResultData.wAsstBooker = RoomBookingDetailsResultData.wAsstBooker;
                        BookingResultData.wAssBookerTel = RoomBookingDetailsResultData.wAssBookerTel;
                        BookingResultData.wReqDepartment = RoomBookingDetailsResultData.wReqDepartment;
                        BookingResultData.wReqUserRid = RoomBookingDetailsResultData.wReqUserRid;
                        BookingResultData.wReqCounterRid = RoomBookingDetailsResultData.wReqCounterRid;
                        BookingResultData.wApprovalAgentCodeIn = RoomBookingDetailsResultData.wApprovalAgentCodeIn;
                        BookingResultData.wAsstBookerEmail = RoomBookingDetailsResultData.wAsstBookerEmail;
                        BookingResultData.wDeptFollwedCd = RoomBookingDetailsResultData.wDeptFollwedCd;
                        BookingResultData.wStaffFollwedRid = RoomBookingDetailsResultData.wStaffFollwedRid;
                        BookingResultData.wStaffTelephone = RoomBookingDetailsResultData.wStaffTelephone;
                        BookingResultData.wOwnerAuthTelephone = RoomBookingDetailsResultData.wOwnerAuthTelephone;
                        BookingResultData.wDebitCounterRid = RoomBookingDetailsResultData.wDebitCounterRid;
                    }
                    long _debitCounterRid = BookingResultData.wDebitCounterRid;
                    //if (ParamIn.bActionType.Equals(ActionType.INSERT))
                    //    _debitCounterRid = LoginInfo.wServiceCounterRid;

                    UcStrCounterAndAccountVM.UcAgentVM.IncludeTerminate = "Y";
                    UcStrCounterAndAccountVM.UcAgentVM1.IncludeTerminate = "Y";
                    await UcStrCounterAndAccountVM.SetServiceCounterAndAccount(_debitCounterRid, BookingResultData.wReqCounterRid,
                            BookingResultData.wReqAgentCodeIn, BookingResultData.wDebitAgentCodeIn, BookingResultData.wAsstBooker,
                            BookingResultData.wAssBookerTel, BookingResultData.wReqCustomerRid, BookingResultData.wReqDepartment,
                            BookingResultData.wReqUserRid, BookingResultData.wDebitCustomerRid, BookingResultData.wApprovalAgentCodeIn,
                            BookingResultData.wAsstBookerEmail, BookingResultData.wDeptFollwedCd, BookingResultData.wStaffFollwedRid,
                            BookingResultData.wStaffTelephone, BookingResultData.wOwnerAuthTelephone, BookingResultData.wDepositAmt, BookingResultData.wBookingType == "ROOM" ? BookingResultData.wDepositDebitDt : DateTime.Today);
                    UcStrCounterAndAccountVM.UcAgentVM.IncludeTerminate = string.Empty;
                    UcStrCounterAndAccountVM.UcAgentVM1.IncludeTerminate = string.Empty;
                    UcStrCounterAndAccountVM.SetOldObject();
                    UCDebitDateVM.wDebitDate = BookingResultData.wDebitDt;
                    //UCDebitDateVM.wExpenseDateTime = BookingResultData.wExpDt;
                    UCDebitDateVM.wExpenseDateTime = string.IsNullOrEmpty(BookingResultData.wExpDateTime) ? BookingResultData.wExpDt : Convert.ToDateTime(BookingResultData.wExpDateTime);
                }
            }
        }

        private async Task LoadBookingDataCopy(ActionRoomBookingDetailsRt tempActionRoomBookingData) {
            if (tempActionRoomBookingData.pBookingResult != null) {
                UcStrCounterAndAccountVM.IsEditMode = true;
                BookingResultData.wDebitCounterRid = tempActionRoomBookingData.pBookingResult.wDebitCounterRid;
                BookingResultData.wReqCounterRid = tempActionRoomBookingData.pBookingResult.wReqCounterRid;
                BookingResultData.wReqAgentCodeIn = tempActionRoomBookingData.pBookingResult.wReqAgentCodeIn;
                BookingResultData.wDebitAgentCodeIn = tempActionRoomBookingData.pBookingResult.wDebitAgentCodeIn;
                BookingResultData.wAsstBooker = tempActionRoomBookingData.pBookingResult.wAsstBooker;
                BookingResultData.wAssBookerTel = tempActionRoomBookingData.pBookingResult.wAssBookerTel;
                BookingResultData.wReqCustomerRid = tempActionRoomBookingData.pBookingResult.wReqCustomerRid;
                BookingResultData.wReqDepartment = tempActionRoomBookingData.pBookingResult.wReqDepartment;
                BookingResultData.wReqUserRid = tempActionRoomBookingData.pBookingResult.wReqUserRid;
                BookingResultData.wDebitCustomerRid = tempActionRoomBookingData.pBookingResult.wDebitCustomerRid;
                BookingResultData.wApprovalAgentCodeIn = tempActionRoomBookingData.pBookingResult.wApprovalAgentCodeIn;
                BookingResultData.wAsstBookerEmail = tempActionRoomBookingData.pBookingResult.wAsstBookerEmail;
                BookingResultData.wDeptFollwedCd = tempActionRoomBookingData.pBookingResult.wDeptFollwedCd;
                BookingResultData.wStaffFollwedRid = tempActionRoomBookingData.pBookingResult.wStaffFollwedRid;
                BookingResultData.wStaffTelephone = tempActionRoomBookingData.pBookingResult.wStaffTelephone;
                BookingResultData.wOwnerAuthTelephone = tempActionRoomBookingData.pBookingResult.wOwnerAuthTelephone;
                BookingResultData.wDepositAmt = tempActionRoomBookingData.pBookingResult.wDepositAmt;
                await UcStrCounterAndAccountVM.SetServiceCounterAndAccount(BookingResultData.wDebitCounterRid, BookingResultData.wReqCounterRid,
                        BookingResultData.wReqAgentCodeIn, BookingResultData.wDebitAgentCodeIn, BookingResultData.wAsstBooker,
                        BookingResultData.wAssBookerTel, BookingResultData.wReqCustomerRid, BookingResultData.wReqDepartment,
                        BookingResultData.wReqUserRid, BookingResultData.wDebitCustomerRid, BookingResultData.wApprovalAgentCodeIn,
                        BookingResultData.wAsstBookerEmail, BookingResultData.wDeptFollwedCd, BookingResultData.wStaffFollwedRid,
                        BookingResultData.wStaffTelephone, BookingResultData.wOwnerAuthTelephone, BookingResultData.wDepositAmt);
                UcStrCounterAndAccountVM.SetOldObject();
            }
        }

        private void LoadCancellationInfo() {
            if (Status == "CL" || Status == "RF") {
                UCDebitDateVM.wCancelDate = RoomBookingDetailsResultData.wCancelDt;
                if (Status == "RF") {
                    RoomBookingDetailsResultData.wCancelDebitDt = RoomBookingDetailsResultData.wCancelDebitDt.HasValue ? RoomBookingDetailsResultData.wCancelDebitDt : DateTime.Now.Date;
                    UCDebitDateVM.wCancelDebitDate = RoomBookingDetailsResultData.wCancelDebitDt;
                }
            }
        }

        private void LoadCheckInOldRecordData(long eBookingRoomId) {
            if (HotelCheckInRecordOldList == null)
                HotelCheckInRecordOldList = new List<GetHotelDailyCheckInRecordByRoombookingIdResult>();
            GetHotelDailyCheckInRecordByRoombookingIdRt _req = new GetHotelDailyCheckInRecordByRoombookingIdRt() {
                pBookingRoomRId = eBookingRoomId,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };
            GetHotelDailyCheckInRecordByRoombookingIdRp _resp = __repository.GetHotelDailyCheckInRecordByRoombookingId(_req);
            HotelCheckInRecordOldList = _resp.wLst.ToList();
        }

        private void LoadDropDown() {
            RoomBookingStatusLst = Helper.Utils.GetLookupList("ROOM_BOOKING_STATUS", false, false).ToList();
            RegionLst = Helper.Utils.GetLookupList("REGION").ToList();
            BedTypeLst = Helper.Utils.GetLookupList("BED_TYPE").ToList();
            CurrencyLst = Helper.Utils.GetLookupList("CURRENCY", false).ToList();
            PaymentMethodLst = Helper.Utils.GetLookupList("PAYMENT_TYPE_HOTEL").ToList();
            KeyCollectionMethodLst = Helper.Utils.GetLookupList("GET_KEY_METHOD", false).ToList();
            GiftReasonLst = Helper.Utils.GetLookupList(Share.Global.Constants.CRMConstant.GiftReason);

            List<Task> _taskList = new List<Task>();
            //_taskList.Add(Task.Factory.StartNew(() => LoadHotelDropDown()));
            _taskList.Add(Task.Factory.StartNew(() => LoadTravelAgency()));
            Task.WaitAll(_taskList.ToArray());

            __currencyList = new ObservableCollection<Option>();
            if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "CURRENCY").ToList())
                    __currencyList.Add(new Option { Title = result.wTitle, Key = result.wCode.ToString() });
            }
        }

        private void LoadHotelDropDown() {
            if (RoomBookingHotelResult != null) {
                ObservableCollection<Option> _hotelLst = new ObservableCollection<Option>();
                _hotelLst.Add(new Option { Title = string.Empty, Key = "" });
                GetHotelListRt _rt = new GetHotelListRt() {
                    pIsLoadBaseHotel = (DisplayAgencyHotel ? '0' : '1'),
                    bLangCd = LoginInfo.wUsrSysLang,
                    pBookingRid = RoomBookingHotelResult.wBookingRid,
                    bPageNum = 1,
                    bPageSize = int.MaxValue,
                    bIp = LoginInfo.wCurrentIp
                };
                GetHotelListRp _u = __repository.GetHotelList(_rt);
                if (HotelLst != null && HotelLst.Count > 0)
                    HotelLst.Clear();
                if (_u.msg.Equals("OK") && _u.wLst.Count() > 0) {
                    foreach (GetHotelListResult item in _u.wLst) {
                        _hotelLst.Add(new Option { Title = item.wCode + " - " + item.wName, Key = item.RowID.ToString() });
                    }
                    HotelLst = _hotelLst;
                }
            }

            if (HotelLst == null)
                HotelLst = new ObservableCollection<Option>();
        }

        private void LoadRoomAllotmentNameList() {
            List<Option> _RoomAllotNameList = new List<Option>();
            long _wDebitCounterRid = -1;
            long.TryParse(UcStrCounterAndAccountVM.wDebitStrCounter, out _wDebitCounterRid);
            var _rt = new BookingService.GetRoomAllotmentRt() {
                pwServiceCounterRid = _wDebitCounterRid,
                pwHotelRid = __selectedHotelRid,
                pStatus = 'A',
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bIp = LoginInfo.wCurrentIp
            };
            var _rp = __repository.GetRoomAllotment(_rt);
            _RoomAllotNameList.Add(new Option { Title = string.Empty, Key = " " });
            if (AllotmentRoomNameLst != null && AllotmentRoomNameLst.Count > 0)
                AllotmentRoomNameLst.Clear();

            if (_rp.msg.Equals("OK") && _rp.wRecordCount > 0) {
                _roomAllotmentList = _rp.wLst.ToList();
                foreach (var result in _rp.wLst) {
                    Option _option = _RoomAllotNameList.Find(x => x.Key == result.RowID.ToString());
                    if (_option == null)
                        _RoomAllotNameList.Add(new Option { Title = result.wCode + " - " + result.wName.Trim(), Key = result.RowID.ToString() });
                }
            }
            AllotmentRoomNameLst = _RoomAllotNameList;
        }

        private GetBookingRoomResult LoadRoomBookingDetailsResult() {
            long _wDebitCounterRid = -1;
            long.TryParse(UcStrCounterAndAccountVM.wDebitStrCounter, out _wDebitCounterRid);
            GetBookingRoomResult result = new GetBookingRoomResult {
                RowID = RoomBookingDetailsResultData.RowID,
                wBookingRid = RoomBookingDetailsResultData.wBookingRid,
                wHotelBookingRid = RoomBookingDetailsResultData.wHotelBookingRid,
                wRequestRid = RoomBookingDetailsResultData.wRequestRid,
                wHotelRid = __selectedHotelRid,
                wHotelRoomRid = (UseAgencyAllotment ? -1 : RoomBookingDetailsResultData.wHotelRoomRid),
                wTravelAgencyRid = (UseAgencyAllotment ? RoomBookingDetailsResultData.wTravelAgencyRid : -1),
                wAllotmentGroupRid = (UseAgencyAllotment ? -1 : AllotmentGroupRid),
                wOrderNo = RoomBookingDetailsResultData.wOrderNo,
                wBedType = RoomBookingDetailsResultData.wBedType,
                wStartDate = CheckInDate,
                wEndtDate = CheckOutDate,
                wDayOfStay = DayOfStay,
                wPaymentMethod = SelectedPaymentMethod,
                wReceiptNo = RoomBookingDetailsResultData.wReceiptNo,
                wVoucherNo = RoomBookingDetailsResultData.wVoucherNo,
                wConfirmationNo = RoomBookingDetailsResultData.wConfirmationNo,
                wCashReceiptNo = RoomBookingDetailsResultData.wCashReceiptNo,
                wCashTransferReceiptNo = RoomBookingDetailsResultData.wCashTransferReceiptNo,
                wGetKeyMethod = RoomBookingDetailsResultData.wGetKeyMethod,
                wCurrCode = RoomBookingDetailsResultData.wCurrCode,
                wUseMemberCard = RoomBookingDetailsResultData.wUseMemberCard,
                wIncludeBreakfast = IsIncludeBreakfast,
                wUseExtraAllotment = IsUseExtraAllotment ? 'Y' : 'N',
                wUseUpAllotment = IsUseUpAllotment,
                wTotalAmount = TotalAmount,
                wAdditionalFee = RoomBookingDetailsResultData.wAdditionalFee,
                wActualTotalAmount = RoomBookingDetailsResultData.wActualTotalAmount,
                wTotalCost = TotalCost,
                wRoomNo = RoomBookingDetailsResultData.wRoomNo,
                wGetKeyPasscode = RoomBookingDetailsResultData.wGetKeyPasscode,
                wHasStaffGetKey = RoomBookingDetailsResultData.wHasStaffGetKey,
                wHasClientGetKey = RoomBookingDetailsResultData.wHasClientGetKey,
                wReGetKeyDate = RoomBookingDetailsResultData.wReGetKeyDate,
                wSmsCount = RoomBookingDetailsResultData.wSmsCount,
                wIsConsigned = RoomBookingDetailsResultData.wIsConsigned,
                wSameFloor = RoomBookingDetailsResultData.wSameFloor,
                wRoomExpenseState = RoomBookingDetailsResultData.wRoomExpenseState,
                wCallCustomer = RoomBookingDetailsResultData.wCallCustomer,
                wQuickCollectKey = RoomBookingDetailsResultData.wQuickCollectKey,
                wIsCleaning = RoomBookingDetailsResultData.wIsCleaning,
                wWarmReminderSMS = RoomBookingDetailsResultData.wWarmReminderSMS,
                wNoteRemark = RoomBookingDetailsResultData.wNoteRemark,
                wIsConnectedRoom = RoomBookingDetailsResultData.wIsConnectedRoom,
                wRemark = RoomBookingDetailsResultData.wRemark,
                wCheckoutRemarks = RoomBookingDetailsResultData.wCheckoutRemarks,
                wRoomSMSSent = RoomBookingDetailsResultData.wRoomSMSSent,
                wDisplayAgencyHotel = DisplayAgencyHotel ? 'Y' : 'N',
                wUseAgencyAllotment = UseAgencyAllotment ? 'Y' : 'N',
                wCrtDt = RollsMary.Share.Utils.Now,
                wCrtBy = LoginInfo.wUserRid.GetValueOrDefault(0),
                //wUpdBy = LoginInfo.wUserRid.GetValueOrDefault(0),
                wUpdBy = base.UpdateUserRid ?? 0,
                wUpdDt = RollsMary.Share.Utils.Now,
                wStatus = RoomBookingDetailsResultData.wStatus == 'Y' ? 'A' : 'T',
                wBookingStatus = Status,
                wUnqualifiedRid = RoomBookingDetailsResultData.wUnqualifiedRid,
                wCounterRid = RoomBookingDetailsResultData.wCounterRid,
                wAsstBooker = string.IsNullOrWhiteSpace(RoomBookingDetailsResultData.wAsstBooker) ? string.Empty : RoomBookingDetailsResultData.wAsstBooker,
                wAssBookerTel = string.IsNullOrWhiteSpace(RoomBookingDetailsResultData.wAssBookerTel) ? string.Empty : RoomBookingDetailsResultData.wAssBookerTel,
                wReqDepartment = RoomBookingDetailsResultData.wReqDepartment,
                wReqUserRid = RoomBookingDetailsResultData.wReqUserRid,
                wReqCounterRid = RoomBookingDetailsResultData.wReqCounterRid,
                wApprovalAgentCodeIn = RoomBookingDetailsResultData.wApprovalAgentCodeIn,
                wOtherReason = __uCDebitDateVM.wOtherReason == null ? string.Empty : __uCDebitDateVM.wOtherReason,
                wCancelReasonCd = __uCDebitDateVM.wCancelReason,
                wUseTravelPkg = ((UcTravelPackageVM.IsUseTravelPackage)) ? 'Y' : 'N',
                wTravelPkgRid = (string.IsNullOrWhiteSpace(UcTravelPackageVM.wTravePkgRid) || !UcTravelPackageVM.IsUseTravelPackage) ? -1 : Convert.ToInt64(UcTravelPackageVM.wTravePkgRid),
                wEventCodeRid = ((UcTravelPackageVM.wEventCodeRid) == 0) ? 0 : UcTravelPackageVM.wEventCodeRid,
                wAsstBookerEmail = UcStrCounterAndAccountVM.wAsstBookerEmail,
                wDeptFollwedCd = UcStrCounterAndAccountVM.wDeptFollwedCd,
                wStaffFollwedRid = UcStrCounterAndAccountVM.wStaffFollwedRid,
                wStaffTelephone = UcStrCounterAndAccountVM.wStaffTelephone,
                wOwnerAuthTelephone = UcStrCounterAndAccountVM.wOwnerAuthTelephone,
                wDebitCounterRid = _wDebitCounterRid
            };
            if (result.wBookingStatus == "RF" || result.wBookingStatus == "UQ" || result.wBookingStatus == "CL") {
                result.wCancelBy = LoginInfo.wUserRid.GetValueOrDefault(0);
                if (result.wBookingStatus == "RF")
                    //result.wCancelDebitDt = RoomBookingDetailsResultData.wCancelDebitDt;

                    result.wCancelReasonCd = __uCDebitDateVM.wCancelReason;
                //result.wCancelDt = RoomBookingDetailsResultData.wCancelDt;
                result.wCancelDebitDt = __uCDebitDateVM.wCancelDebitDate;
                result.wCancelDt = __uCDebitDateVM.wCancelDate;
            }

            return result;
        }

        private void LoadRoomDropDown() {
            if (__selectedHotelRid > 0) {
                List<Option> _roomLst = new List<Option>();
                var _hotelRoomLst = new List<GetHotelRoom_BookingResult>();
                _roomLst.Add(new Option { Title = string.Empty, Key = "0" });

                if (__AllHotelRoomLst.Count == 0) {
                    var _rt = new GetHotelRoomRt() {
                        pStatus = 'A',
                        bLangCd = LoginInfo.wUsrSysLang,
                        bPageNum = 1,
                        bPageSize = int.MaxValue,
                        bIp = LoginInfo.wCurrentIp
                    };
                    var _u = __repository.GetHotelRoom(_rt);
                    if (_u.msg.Equals("OK") && _u.wLst.Count() > 0) {
                        __AllHotelRoomLst = _u.wLst.ToList();
                    }
                }

                _hotelRoomLst = __AllHotelRoomLst.Where(hr => hr.wHotelRid == __selectedHotelRid).ToList();
                foreach (var item in _hotelRoomLst) {
                    _roomLst.Add(new Option { Title = item.wCode + " - " + item.wName.Trim(), Key = item.RowID.ToString() });
                }
                RoomLst = _roomLst;
            }
        }

        private void LoadServiceCounterData() {
            try {
                GetServiceCounterRt _rt = new GetServiceCounterRt() {
                    pDefaultHotelCode = "",
                    pRegion = "",
                    pName = "",
                    pStatus = ' ',
                    bPageNum = 1,
                    bPageSize = 999,
                    bIp = LoginInfo.wCurrentIp
                };
                GetServiceCounterRp _u = __repository.GetServiceCounter(_rt);
                if (_u.msg == "OK" && _u.wRecordCount > 0) {
                    ServiceCounterData = new ObservableCollection<GetServiceCounter_BookingResult>(_u.wLst);
                    //加上空值判斷，如果找不到登錄服務櫃檯，此處會報出Null Instance Exception
                    string temp = ServiceCounterData.FirstOrDefault(x => x.RowID == LoginInfo.wServiceCounterRid)?.wDefaultHotelCode;
                    SelectedHotel = HotelLst.FirstOrDefault(x => !string.IsNullOrWhiteSpace(temp) && x.Title.StartsWith(temp));
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
        }

        private void LoadTravelAgency() {
            List<Option> travelAgencyList = new List<Option>();

            GetTravelAgencyListRp _u = __repository.GetTravelAgencyList(new GetTravelAgencyListRt() { pStatus = 'A', bLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });
            travelAgencyList.Add(new Option { Title = string.Empty, Key = "0" });
            if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {
                foreach (GetTravelAgencyList_BookingResult result in _u.wLst.Where(obj => obj.wIsHotel == 'Y'))
                    travelAgencyList.Add(new Option { Title = result.wCode + " - " + result.wName, Key = result.RowID.ToString() });
            }
            TravelAgencyLst = travelAgencyList;
        }

        private void LoadUnQualifiedReasonDropDown() {
            string reasonTypeName = string.Empty;
            switch (Status) {
                case "UQ":
                    reasonTypeName = "UNQUALIFIED_REASON";
                    break;

                case "CL":
                case "RF":
                    reasonTypeName = "CANCEL_REASON";
                    break;
            }

            UCDebitDateVM.UnQualifiedReasonLst = Helper.Utils.GetLookupList(reasonTypeName).ToList();
        }

        private void LockPage() {
            Set_CommandEnable(CommandLst.SaveCommand, false);
            Set_CommandEnable(CommandLst.Ext1Command, false);
            Set_CommandEnable(CommandLst.Ext2Command, false);
            Set_CommandEnable(CommandLst.Ext3Command, false);
            Set_CommandEnable(CommandLst.Ext4Command, false);
            Set_CommandEnable(CommandLst.Ext5Command, false);
            Set_CommandEnable(CommandLst.ResetCommand, false);
        }

        private void LockUnlockServiceCounter(bool requestInfo, bool debitInfo) {
            UcStrCounterAndAccountVM.IsReqServiceCounterEnable = requestInfo; //Service Counter Requested
            UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = requestInfo; //Assistant Booker Phone
            UcStrCounterAndAccountVM.IsDeptReqEnable = requestInfo; //Department Requested
            UcStrCounterAndAccountVM.IsStaffReqEnable = requestInfo; //Staff Requested
            UcStrCounterAndAccountVM.IsAsstBookerEnable = requestInfo; //Assistant Booker
            UcStrCounterAndAccountVM.IsOwnerEnable = requestInfo;
            UcStrCounterAndAccountVM.IsDebitServiceCounterEnable = requestInfo; //Debit Service Counter
            UcStrCounterAndAccountVM.IsAccReqEnable = debitInfo; //Account Requested
            UcStrCounterAndAccountVM.IsClientReqEnable = debitInfo; //Requested Agent
            //UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = debitInfo; //Debit Account
            UcStrCounterAndAccountVM.IsDebitClientEnable = debitInfo; //Debit Agent
        }

        private void OnDeleteAdditionalExpenseData(AdditionalExpensesDetails pRecord) {
            AdditionalExpensesDetails result = pRecord;
            List<SeteVoucherResult> VoucherLstData = new List<SeteVoucherResult>();
            ActionBookingAdditionalExpensesRt _rt = new ActionBookingAdditionalExpensesRt();
            ActionBookingAdditionalExpensesRt ActionAdditionalExpensesResultData = new ActionBookingAdditionalExpensesRt();
            ActionAdditionalExpensesResultData.pAdditionalExpenses = new GetAdditionalExpenseResult();

            Utils.SetAdditionalExpensesDetailsForDelete(result, ref ActionAdditionalExpensesResultData);
            VoucherLstData = Utils.LoadVoucherForDelete(result.wBookingRefRid, __repository).ToList();
            if (VoucherLstData != null && VoucherLstData.Count > 0) {
                ActionAdditionalExpensesResultData.pVoucherResult = VoucherLstData.ToArray();
            }
            _rt = ActionAdditionalExpensesResultData;
            _rt.bActionType = 'D';
            _rt.bMainCompNo = LoginInfo.wCompMainNo;
            _rt.bNonceToken = __nonceGuid;
            _rt.bIp = LoginInfo.wCurrentIp;
            ActionBookingAdditionalExpensesRp _rp = __repository.ActionBookingAdditionalExpenses(_rt, result.wBookingId, ActionType.DELETE);
            if (!_rp.msg.Equals("OK")) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Additional Expenses Booking", ParamIn.bActionType.ToString(), _rp.msg));
            }
            LoadAdditionalExpenseDetails(RoomBookingDetailsResultData.RowID);
        }

        private void OnDeletePassengerInfoData(GetPassengerDetailsByBookingId_BookingResult pRecord) {
            if (__setPassengerTravelDocList != null && __setPassengerTravelDocList.Count > 0) {
                __setPassengerTravelDocList.Remove(__setPassengerTravelDocList.FirstOrDefault(r => r.wSeqNo == pRecord.wPassengerSeqNo));
            }
            int infoIndex = PassengerInfoListData.IndexOf(pRecord);
            if (infoIndex > -1) {
                PassengerInfoListData[infoIndex].wPassengerBookingStatus = "DL";
                PassengerInfoListData[infoIndex].wStatus = "T";
            }
            //PassengerInfoListData.Remove(pRecord);
        }

        private void OpenAddionalExpense() {
            ModelBase _param = new ModelBase() { bData = __additionalExpensesDetails, bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
            _param.bPageActionType = "AdditionalExpenseDetails";
            _param.bRowID = RoomBookingDetailsResultData.wBookingRid; //Original : _param.bRowID = BookingResultData.RowID;
            _param.bMsg = "Room";
            CreatePopup(typeof(AdditionalExpensesInfoDtlView), "AdditionalExpensesInfoDtlView", _param, true, ActionType.INSERT, true, false);
            if (!string.IsNullOrEmpty(_param.bGuid)) {
                __chargeGuid = _param.bGuid;
            }
        }

        private async void OpenRelatedCashTransfer() {
            if (RoomBookingDetailsResultData.wBookingRid > 0) {
                GetCashTransferByBookingResult _item = new GetCashTransferByBookingResult() { wOutAgentCodeIn = BookingResultData.wDebitAgentCodeIn, wCrtDt = BookingResultData.wDebitDt };
                ModelBase _param = new ModelBase() { bData = _item, bFunctionCd = FunctionCd, bRowID = RoomBookingDetailsResultData.wBookingRid, bRefNo = "" };
                CreatePopup(typeof(UcRelatedCashTransferView), "", _param, true);
                if (RoomBookingDetailsResultData != null && !string.IsNullOrEmpty(_param.bRefNo) && RoomBookingDetailsResultData.wCashReceiptNo != _param.bRefNo)
                    RoomBookingDetailsResultData.wCashReceiptNo = _param.bRefNo;
                UcCashTransferVM.BookingRid = RoomBookingDetailsResultData.wBookingRid;
                await UcCashTransferVM.LoadData();
            } else {
                ShowMessage(DialogType.Information, Lang.msg_saveHeliBookingFirst);
            }
        }

        private void SendSMS(object pRecord) {
            try {
                GetHotelChangeCheckInListByRoomBookingRIdResult result = pRecord as GetHotelChangeCheckInListByRoomBookingRIdResult;
                // Send SMS
                RollsMary.Share.Models.SMS.SetSMSPreviewModel _smsPreviewModel = new RollsMary.Share.Models.SMS.SetSMSPreviewModel();
                // Assume Counter to get Key and Early Check In as Default Action

                // SMS ==> Early Check -in, Early Check-out, Late Check-in and Extend
                // wAction == "ECI" || wAction == "ECO" || wAction == "LC" || wAction == "EX")
                string _action = "ECI";
                if (result.wAction == "ECI" || result.wAction == "ECO" || result.wAction == "LC" || result.wAction == "EX") {
                    _action = result.wAction;
                }
                _smsPreviewModel.pExtNo = "SMS_CRM_HOTELCHANGE_COUNTERCOLLECTKEY_" + _action;
                CreatePopup(typeof(Share.View.Popup.PopupCRMSMSPreviewView), "", new ModelBase() {
                    bData = _smsPreviewModel,
                    bPageActionType = SMSTemplateType.SMS_CRM_HOTELCHANGE,
                    bRowID = result.RowID,
                    bRefNo = "SMS_CRM_HOTELCHANGE"
                }, true);
                //-----------------------------------------------------------------
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Send SMS - Room Change Check In Date Booking", ex.Message));
            }
        }

        private AdditionalExpensesResult[] SetAdditionalExpensesList() {
            List<AdditionalExpensesResult> additionalExpenseResult = new List<AdditionalExpensesResult>();
            AdditionalExpensesResult objAdditionalExpensesResult;

            if (ucAdditionalExpensesLstVM != null && ucAdditionalExpensesLstVM.AdditionalExpensesList != null && ucAdditionalExpensesLstVM.AdditionalExpensesList.Count > 0) {
                foreach (AdditionalExpensesDetails result in ucAdditionalExpensesLstVM.AdditionalExpensesList) {
                    objAdditionalExpensesResult = new AdditionalExpensesResult();
                    objAdditionalExpensesResult.SetAdditionalExpenses = new SetAdditionalExpensesResult();
                    objAdditionalExpensesResult.SetAdditionalExpenses.RowID = result.RowID;
                    objAdditionalExpensesResult.SetAdditionalExpenses.PaymentMethodName = result.PaymentMethodName;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wBookingRid = RoomBookingHotelResult.wBookingRid;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wBookingRefRid = result.wBookingRefRid;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wRoomBookingRid = RoomBookingDetailsResultData.RowID;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wCost = result.wCost;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wCrtBy = result.wCrtBy;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wCrtDt = result.wCrtDt;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wCurrcode = result.wCurrcode;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wExpAmt = result.wExpAmt;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wExpenseSubtype = result.wExpenseSubtype;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wExpenseSubtypeName = result.wExpenseSubtypeName;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wExpenseType = result.wExpenseType;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wExpenseTypeName = result.wExpenseTypeName;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wIsUseBlackCard = result.wIsUseBlackCard;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wOrderNo = result.wOrderNo;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wPaymentMethod = result.wPaymentMethod;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wReceiptNo = result.wReceiptNo;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wRemark = result.wRemarks;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wSeqNo = result.wSeqNo;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wBookingStatus = result.wBookingStatus;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wStatusName = result.wStatusName;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wTotalAmt = result.wTotalAmt;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wUpdBy = result.wUpdBy;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wUpdDt = result.wUpdDt;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wSpaRid = result.wSpaRid;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wRestaurantRid = result.wRestaurantRid;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wTravelAgencyRid = result.wTravelAgencyRid;
                    if (result.pAdditionalExpensesServiceCounter != null) {
                        objAdditionalExpensesResult.wSetBookingResult = SetBookingDetailsFromAdditionalExpensesServiceCounter(result.pAdditionalExpensesServiceCounter);

                        if (objAdditionalExpensesResult.wSetBookingResult.RowID == 0) {
                            if (result.wBookingRefRid == 0) {
                                objAdditionalExpensesResult.wSetBookingResult.RowID = result.RowID;
                            } else {
                                objAdditionalExpensesResult.wSetBookingResult.RowID = result.wBookingRefRid;
                            }
                        }
                        // Set cancel reson and date
                        if (result.wBookingStatus == "CL" || result.wBookingStatus == "RF") {
                            objAdditionalExpensesResult.wSetBookingResult.wCancelDt = result.wCancelDt;
                            objAdditionalExpensesResult.wSetBookingResult.wCancelReasonCd = result.wCancelReason;
                            objAdditionalExpensesResult.wSetBookingResult.wOtherReason = (result.wOtherReason == null ? string.Empty : result.wOtherReason);
                        }
                    }

                    List<SeteVoucherResult> setVoucherList = new List<SeteVoucherResult>();
                    if (result.pVoucherList != null) {
                        foreach (VoucherDetails item in result.pVoucherList) {
                            SeteVoucherResult objVoucher = new SeteVoucherResult();
                            objVoucher.RowID = result.RowID;
                            objVoucher.wVoucherRid = item.wVoucherRid;
                            objVoucher.wVoucherNo = item.wVoucherNo;
                            objVoucher.wVoucherType = item.wVoucherType;
                            objVoucher.wAmount = item.wAmount;
                            objVoucher.wServiceCounterName = item.wServiceCounterName;
                            objVoucher.wServiceCounterRid = item.wServiceCounterRid;
                            objVoucher.wLineGrp = item.wLineGrp;//CurrentLineGrp;
                            objVoucher.wCurrCode = item.wCurrCode;
                            objVoucher.wRemark = item.wRemark;
                            objVoucher.wTicketType = item.wVoucherType;
                            objVoucher.wSeqNo = 1;
                            objVoucher.wStatus = item.wStatus;
                            objVoucher.wCrtDt = item.wCrtDt;
                            objVoucher.wCrtBy = item.wCrtBy;
                            objVoucher.wUpdBy = item.wUpdBy;
                            objVoucher.wUpdDt = item.wUpdDt;
                            if (result != null && result.wBookingRefRid > 0) {
                                objVoucher.wBookingRid = result.wBookingRefRid;
                            }
                            setVoucherList.Add(objVoucher);
                        }
                    }
                    objAdditionalExpensesResult.wSeteVoucherList = setVoucherList.ToArray();

                    additionalExpenseResult.Add(objAdditionalExpensesResult);
                }
            }
            return additionalExpenseResult.ToArray();
        }

        private void SetAdditionalExpensesServiceCounter() {
            AdditionalExpensesDtl.pAdditionalExpensesServiceCounter.wAccountRequested = UcStrCounterAndAccountVM.wAccountRequested;
            AdditionalExpensesDtl.pAdditionalExpensesServiceCounter.wDebitStrCounter = UcStrCounterAndAccountVM.wDebitStrCounter;

            AdditionalExpensesDtl.pAdditionalExpensesServiceCounter.wAssistantBooker = UcStrCounterAndAccountVM.ComboText;
            AdditionalExpensesDtl.pAdditionalExpensesServiceCounter.wAssistantBookerPhn = UcStrCounterAndAccountVM.wAssistantBookerPhn;

            AdditionalExpensesDtl.pAdditionalExpensesServiceCounter.wDebitAccount = UcStrCounterAndAccountVM.wDebitAccount;
            AdditionalExpensesDtl.pAdditionalExpensesServiceCounter.wDebitAccountName = UcStrCounterAndAccountVM.wDebitAccountName;

            AdditionalExpensesDtl.pAdditionalExpensesServiceCounter.wClientRequested = UcStrCounterAndAccountVM.wClientRequested;
            AdditionalExpensesDtl.pAdditionalExpensesServiceCounter.wClientRequestedName = UcStrCounterAndAccountVM.wClientRequestedName;

            AdditionalExpensesDtl.pAdditionalExpensesServiceCounter.wDebitClientAccount = UcStrCounterAndAccountVM.wDebitClientAccount;
            AdditionalExpensesDtl.pAdditionalExpensesServiceCounter.wDebitClientAccountName = UcStrCounterAndAccountVM.wDebitClientAccountName;

            AdditionalExpensesDtl.pAdditionalExpensesServiceCounter.wDepartmentRequested = UcStrCounterAndAccountVM.wDepartmentRequested;
            AdditionalExpensesDtl.pAdditionalExpensesServiceCounter.wReqStrCounter = UcStrCounterAndAccountVM.wReqStrCounter;
            AdditionalExpensesDtl.pAdditionalExpensesServiceCounter.wStaffRequested = UcStrCounterAndAccountVM.wStaffRequested;
            AdditionalExpensesDtl.pAdditionalExpensesServiceCounter.wStaffRequestedName = UcStrCounterAndAccountVM.wStaffRequestedName;

            AdditionalExpensesDtl.pAdditionalExpensesServiceCounter.wAgentCode1 = UcStrCounterAndAccountVM.UcAgentVM.wAgentCode;
            AdditionalExpensesDtl.pAdditionalExpensesServiceCounter.wAgentCode2 = UcStrCounterAndAccountVM.UcAgentVM1.wAgentCode;
            AdditionalExpensesDtl.pAdditionalExpensesServiceCounter.wAgentCName1 = UcStrCounterAndAccountVM.UcAgentVM.wAgentCName;
            AdditionalExpensesDtl.pAdditionalExpensesServiceCounter.wAgentCName2 = UcStrCounterAndAccountVM.UcAgentVM1.wAgentCName;

            AdditionalExpensesDtl.pAdditionalExpensesServiceCounter.wDebitDate = RollsMary.Share.Utils.Now;
            AdditionalExpensesDtl.pAdditionalExpensesServiceCounter.wExpDt = UcExpenseDateTime.wDateTime;

            AdditionalExpensesDtl.pAdditionalExpensesServiceCounter.wDeptFollwedCd = UcStrCounterAndAccountVM.wDeptFollwedCd;
            AdditionalExpensesDtl.pAdditionalExpensesServiceCounter.wStaffTelephone = UcStrCounterAndAccountVM.wStaffTelephone;
            AdditionalExpensesDtl.pAdditionalExpensesServiceCounter.wStaffFollwedRid = UcStrCounterAndAccountVM.wStaffFollwedRid;
            AdditionalExpensesDtl.pAdditionalExpensesServiceCounter.wOwnerAuthTelephone = UcStrCounterAndAccountVM.wOwnerAuthTelephone;
            AdditionalExpensesDtl.pAdditionalExpensesServiceCounter.wAsstBookerEmail = UcStrCounterAndAccountVM.wAsstBookerEmail;
            AdditionalExpensesDtl.pAdditionalExpensesServiceCounter.wEventCodeRid = UcTravelPackageVM.wEventCodeRid;
        }

        private SetBookingResult SetBookingDetailsFromAdditionalExpensesServiceCounter(AdditionalExpenseServiceCounter pAdditionalExpensesServiceCounter) {
            SetBookingResult wSetBookingResult = new SetBookingResult();
            if (pAdditionalExpensesServiceCounter != null) {
                wSetBookingResult = new SetBookingResult {
                    wAgentCode = pAdditionalExpensesServiceCounter.wAgentCode1,
                    wBookingType = "ADDITIONALEXPENSES",
                    wDebitCounterRid = !string.IsNullOrEmpty(pAdditionalExpensesServiceCounter.wDebitStrCounter) ? Convert.ToInt64(pAdditionalExpensesServiceCounter.wDebitStrCounter) : 0,
                    wReqCounterRid = !string.IsNullOrEmpty(pAdditionalExpensesServiceCounter.wReqStrCounter) ? Convert.ToInt64(pAdditionalExpensesServiceCounter.wReqStrCounter) : 0,
                    wReqAgentCodeIn = pAdditionalExpensesServiceCounter.wAccountRequested,
                    wDebitAgentCodeIn = pAdditionalExpensesServiceCounter.wDebitAccount,
                    wApprovalAgentCodeIn = pAdditionalExpensesServiceCounter.wDebitAccount,
                    wReqCustomerRid = !string.IsNullOrEmpty(pAdditionalExpensesServiceCounter.wClientRequested) ? Convert.ToInt64(pAdditionalExpensesServiceCounter.wClientRequested) : 0,
                    wDebitCustomerRid = !string.IsNullOrEmpty(pAdditionalExpensesServiceCounter.wDebitClientAccount) ? Convert.ToInt64(pAdditionalExpensesServiceCounter.wDebitClientAccount) : 0,
                    wReqDepartment = pAdditionalExpensesServiceCounter.wDepartmentRequested,
                    wReqUserRid = !string.IsNullOrEmpty(pAdditionalExpensesServiceCounter.wStaffRequested) ? Convert.ToInt64(pAdditionalExpensesServiceCounter.wStaffRequested) : 0,
                    wAsstBooker = pAdditionalExpensesServiceCounter.wAssistantBooker,
                    wAssBookerTel = pAdditionalExpensesServiceCounter.wAssistantBookerPhn,
                    wDebitDt = pAdditionalExpensesServiceCounter.wDebitDate != null ? Convert.ToDateTime(pAdditionalExpensesServiceCounter.wDebitDate) : RollsMary.Share.Utils.Now,
                    wExpDt = pAdditionalExpensesServiceCounter.wExpDt != null ? Convert.ToDateTime(pAdditionalExpensesServiceCounter.wExpDt) : RollsMary.Share.Utils.Now,
                    wEventCodeRid = pAdditionalExpensesServiceCounter.wEventCodeRid,
                    wDeptFollwedCd = pAdditionalExpensesServiceCounter.wDeptFollwedCd,
                    wStaffFollwedRid = pAdditionalExpensesServiceCounter.wStaffFollwedRid,
                    wStaffTelephone = pAdditionalExpensesServiceCounter.wStaffTelephone,
                    wAsstBookerEmail = pAdditionalExpensesServiceCounter.wAsstBookerEmail,
                    wOwnerAuthTelephone = pAdditionalExpensesServiceCounter.wOwnerAuthTelephone,
                    wOtherReason = string.Empty,
                    wCrtBy = LoginInfo.wUserRid.GetValueOrDefault(),
                    //wUpdBy = LoginInfo.wUserRid.GetValueOrDefault()
                    wUpdBy = base.UpdateUserRid ?? 0
                };
            }
            return wSetBookingResult;
        }

        private SetPassengerDetailsResult[] SetPassengerData() {
            List<SetPassengerDetailsResult> _passengerDetailsList = new List<SetPassengerDetailsResult>();
            if (PassengerInfoListData != null && PassengerInfoListData.Count > 0) {
                foreach (GetPassengerDetailsByBookingId_BookingResult result in PassengerInfoListData) {
                    SetPassengerDetailsResult _passengerDetailsResult = new SetPassengerDetailsResult();
                    _passengerDetailsResult.wBookingRid = result.wBookingRid;
                    _passengerDetailsResult.wRoomBookingRid = RoomBookingDetailsResultData.RowID;
                    _passengerDetailsResult.wCasinoCardRid = result.wCasinoCardRid;
                    _passengerDetailsResult.RowID = result.RowID;
                    _passengerDetailsResult.wPersonRid = result.wPersonRid;
                    _passengerDetailsResult.wPersonTravelDocRid = -1;
                    _passengerDetailsResult.wTakeOffDt = DateTime.MinValue;
                    _passengerDetailsResult.wClientTicketNo = string.Empty;
                    _passengerDetailsResult.wStatus = string.IsNullOrEmpty(result.wStatus) ? "A" : result.wStatus;
                    _passengerDetailsResult.wPassengerBookingStatus = result.wPassengerBookingStatus;
                    _passengerDetailsResult.wAirTicketBookingRid = -1;
                    _passengerDetailsResult.wAirTicketGroupBookingRid = -1;
                    _passengerDetailsResult.wDestination = string.Empty;
                    _passengerDetailsResult.wRemark = (string.IsNullOrEmpty(result.wRemark) ? string.Empty : result.wRemark);
                    _passengerDetailsResult.wCheckInServiceBookingRid = -1;
                    _passengerDetailsResult.wDepartFlightNo = string.Empty;
                    _passengerDetailsResult.wAirlineId = string.Empty;
                    _passengerDetailsResult.wPrivatePlaneBookingId = -1;
                    _passengerDetailsResult.wRequesterAcc = result.wRequesterAcc > 0 ? result.wRequesterAcc : -1;
                    _passengerDetailsResult.wClientBookingId = -1;
                    //_passengerDetailsResult.wUpdBy = LoginInfo.wUserRid.GetValueOrDefault(-1);
                    _passengerDetailsResult.wUpdBy = base.UpdateUserRid ?? 0;
                    _passengerDetailsResult.wUpdDt = RollsMary.Share.Utils.Now;
                    _passengerDetailsResult.wCrtBy = LoginInfo.wUserRid.GetValueOrDefault(-1);
                    _passengerDetailsResult.wCrtDt = RollsMary.Share.Utils.Now;
                    _passengerDetailsResult.wType = BookingType.HOTEL.ToString();
                    _passengerDetailsResult.wApplicationType = result.wApplicationType;
                    _passengerDetailsResult.wApplicationStatus = result.wApplicationStatus;
                    _passengerDetailsResult.wAmount = result.wAmount;
                    _passengerDetailsResult.wCost = result.wCost;
                    _passengerDetailsResult.wIsValidDateLessThanSixMnth = result.wIsValidDateLessThanSixMnth == '\0' ? 'N' : 'Y';
                    _passengerDetailsResult.wRefRid = result.wRefRid;
                    _passengerDetailsResult.wPassengerSeqNo = result.wPassengerSeqNo;
                    _passengerDetailsResult.wCancelBy = result.wCancelBy;
                    _passengerDetailsResult.wCancelDebitDt = result.wCancelDebitDt;
                    _passengerDetailsResult.wCancelDt = result.wCancelDt;
                    _passengerDetailsResult.wCancelReasonCd = result.wCancelReasonCd;
                    _passengerDetailsResult.wOtherReason = result.wOtherReason == null ? string.Empty : result.wOtherReason;
                    _passengerDetailsResult.wIsWaiting = 'N';
                    _passengerDetailsResult.wRouteRid = -1;
                    _passengerDetailsResult.wOrderNo = string.Empty;
                    //如果大单状态是 完成  小单的状态 也要变为 完成
                    if (_passengerDetailsResult.wPassengerBookingStatus != "DL")
                        _passengerDetailsResult.wPassengerBookingStatus = RoomBookingDetailsResultData.wBookingStatus == "C" ? "C" : result.wPassengerBookingStatus;
                    _passengerDetailsList.Add(_passengerDetailsResult);
                }
            }
            return _passengerDetailsList.ToArray();
        }

        private void SetRoomBookingDetailObject() {
            if (RoomBookingDetailsResultData.wUseMemberCard == '\0') {
                RoomBookingDetailsResultData.wUseMemberCard = 'N';
            }
            RoomBookingDetailsResultData.wDisplayAgencyHotel = DisplayAgencyHotel ? 'Y' : 'N';
            RoomBookingDetailsResultData.wUseAgencyAllotment = UseAgencyAllotment ? 'Y' : 'N';
            RoomBookingDetailsResultData.wIncludeBreakfast = IsIncludeBreakfast;
            RoomBookingDetailsResultData.wUseExtraAllotment = IsUseExtraAllotment ? 'Y' : 'N';
            RoomBookingDetailsResultData.wUseUpAllotment = IsUseUpAllotment;
            RoomBookingDetailsResultData.wRoomNo = (string.IsNullOrEmpty(RoomNumber) ? string.Empty : RoomNumber);
            RoomBookingDetailsResultData.wHotelRoomRid = !UseAgencyAllotment ? __selectedRoomid : -1;
            RoomBookingDetailsResultData.wGetKeyMethod = (string.IsNullOrEmpty(RoomBookingDetailsResultData.wGetKeyMethod) ? string.Empty : RoomBookingDetailsResultData.wGetKeyMethod);
            RoomBookingDetailsResultData.wCashReceiptNo = RoomBookingDetailsResultData.wCashReceiptNo;
            if (string.IsNullOrEmpty(RoomBookingDetailsResultData.wBedType) || string.IsNullOrWhiteSpace(RoomBookingDetailsResultData.wBedType))
                RoomBookingDetailsResultData.wBedType = string.Empty;

            if (RoomBookingDetailsResultData.wHasStaffGetKey == '\0') {
                RoomBookingDetailsResultData.wHasStaffGetKey = 'N';
            }
            if (RoomBookingDetailsResultData.wHasClientGetKey == '\0') {
                RoomBookingDetailsResultData.wHasClientGetKey = 'N';
            }
            if (RoomBookingDetailsResultData.wIsConsigned == '\0') {
                RoomBookingDetailsResultData.wIsConsigned = 'N';
            }
            if (RoomBookingDetailsResultData.wSameFloor == '\0') {
                RoomBookingDetailsResultData.wSameFloor = 'N';
            }
            if (RoomBookingDetailsResultData.wCallCustomer == '\0') {
                RoomBookingDetailsResultData.wCallCustomer = 'N';
            }
            if (RoomBookingDetailsResultData.wQuickCollectKey == '\0') {
                RoomBookingDetailsResultData.wQuickCollectKey = 'N';
            }
            if (RoomBookingDetailsResultData.wIsCleaning == '\0') {
                RoomBookingDetailsResultData.wIsCleaning = 'N';
            }
            if (RoomBookingDetailsResultData.wWarmReminderSMS == '\0') {
                RoomBookingDetailsResultData.wWarmReminderSMS = 'N';
            }
            if (RoomBookingDetailsResultData.wNoteRemark == '\0') {
                RoomBookingDetailsResultData.wNoteRemark = 'N';
            }
            if (RoomBookingDetailsResultData.wIsConnectedRoom == '\0') {
                RoomBookingDetailsResultData.wIsConnectedRoom = 'N';
            }

            if (RoomBookingDetailsResultData.wRoomSMSSent == '\0') {
                RoomBookingDetailsResultData.wRoomSMSSent = 'N';
            }

            if (RoomBookingDetailsResultData.wOrderNo == null) {
                RoomBookingDetailsResultData.wOrderNo = string.Empty;
            }
            if (RoomBookingDetailsResultData.wConfirmationNo == null) {
                RoomBookingDetailsResultData.wConfirmationNo = string.Empty;
            }
            if (RoomBookingDetailsResultData.wRemark == null) {
                RoomBookingDetailsResultData.wRemark = string.Empty;
            }
            if (RoomBookingDetailsResultData.wRoomNo == null) {
                RoomBookingDetailsResultData.wRoomNo = string.Empty;
            }
            if (RoomBookingDetailsResultData.wRoomExpenseState == null) {
                RoomBookingDetailsResultData.wRoomExpenseState = string.Empty;
            }
            if (RoomBookingDetailsResultData.wVoucherNo == null) {
                RoomBookingDetailsResultData.wVoucherNo = string.Empty;
            }
            if (RoomBookingDetailsResultData.wReceiptNo == null) {
                RoomBookingDetailsResultData.wReceiptNo = string.Empty;
            }
            if (RoomBookingDetailsResultData.wCashReceiptNo == null) {
                RoomBookingDetailsResultData.wCashReceiptNo = string.Empty;
            }
            if (RoomBookingDetailsResultData.wCashTransferReceiptNo == null) {
                RoomBookingDetailsResultData.wCashTransferReceiptNo = string.Empty;
            }
            if (RoomBookingDetailsResultData.wGetKeyPasscode == null) {
                RoomBookingDetailsResultData.wGetKeyPasscode = string.Empty;
            }
            RoomBookingDetailsResultData.wAsstBooker = UcStrCounterAndAccountVM.ComboText;
            RoomBookingDetailsResultData.wAssBookerTel = UcStrCounterAndAccountVM.wAssistantBookerPhn;
            RoomBookingDetailsResultData.wReqDepartment = UcStrCounterAndAccountVM.wDepartmentRequested;
            RoomBookingDetailsResultData.wReqUserRid = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wStaffRequested) ? -1 : Convert.ToInt64(UcStrCounterAndAccountVM.wStaffRequested);
            RoomBookingDetailsResultData.wReqCounterRid = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wReqStrCounter) ? -1 : Convert.ToInt64(UcStrCounterAndAccountVM.wReqStrCounter);
            RoomBookingDetailsResultData.wApprovalAgentCodeIn = UcStrCounterAndAccountVM.wOwnerCode == null ? string.Empty : UcStrCounterAndAccountVM.wOwnerCode;
            RoomBookingDetailsResultData.wCancelDebitDt = UCDebitDateVM.wCancelDebitDate;
        }

        private void ShowAddionalExpInProgressMsg(bool pDisplayMsg = false) {
            if (Status == "C" && ucAdditionalExpensesLstVM != null && ucAdditionalExpensesLstVM.AdditionalExpensesList != null && ucAdditionalExpensesLstVM.AdditionalExpensesList.Count > 0) {
                List<AdditionalExpensesDetails> _additionalExpensesList = ucAdditionalExpensesLstVM.AdditionalExpensesList.ToList().FindAll(x => x.wBookingStatus == "P");
                if (_additionalExpensesList != null && _additionalExpensesList.Count > 0) {
                    if (pDisplayMsg)
                        ShowMessage(DialogType.Information, string.Format(Lang.Msg_AdditionalExpensesInInProgress, _additionalExpensesList.Count));
                    else
                        AddionalExpInProgressMsg = string.Format(Lang.Msg_AdditionalExpensesInInProgress, _additionalExpensesList.Count);
                } else
                    AddionalExpInProgressMsg = string.Empty;
                _additionalExpensesList = null;
            } else
                AddionalExpInProgressMsg = string.Empty;
        }

        private void ShowNoRoomMessage() {
            HotelCheckInListData.Clear();
            TotalAmount = 0;
            TotalCost = 0;
            ShowMessage(DialogType.Information, Lang.global_NoRoomsAvailableMsg);
        }

        public void LoadChangeCheckInDateData(long eBookingRoomId) {
            if (eBookingRoomId > 0) {
                GetChangeCheckInListByRoomBookingRIdRt _req = new GetChangeCheckInListByRoomBookingRIdRt() {
                    pRoombookingRid = eBookingRoomId,
                    bLangCd = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };
                GetChangeCheckInListByRoomBookingRIdRp _resp = __repository.GetChangeCheckInListByRoomBookingRId(_req);
                if (_resp.msg == "OK") {
                    if (_resp.wRecordCount > 0) {
                        HotelChangeCheckInListResultData = new ObservableCollection<GetHotelChangeCheckInListByRoomBookingRIdResult>(_resp.wLst);
                    }
                }
            }
        }

        public void LoadCheckInRecordData(long eBookingRoomId) {
            if (eBookingRoomId > 0) {
                GetHotelDailyCheckInRecordByRoombookingIdRt _req = new GetHotelDailyCheckInRecordByRoombookingIdRt() {
                    pBookingRoomRId = eBookingRoomId,
                    bLangCd = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };
                GetHotelDailyCheckInRecordByRoombookingIdRp _resp = __repository.GetHotelDailyCheckInRecordByRoombookingId(_req);
                if (_resp.msg == "OK") {
                    if (_resp.wRecordCount > 0) {
                        HotelCheckInListData = new ObservableCollection<GetHotelDailyCheckInRecordByRoombookingIdResult>(_resp.wLst);
                    }
                }
            }
        }

        private void LoadUserInfo() {
            if (string.IsNullOrEmpty(LoginInfo.wCName)) {
                GetMUsr_ByIdRp _usr = __repository.GetMUsr_ById(new GetMUsr_ByIdRt() { bLangCd = LoginInfo.wUsrSysLang, pRowId = (long)LoginInfo.wUserRid, bIp = LoginInfo.wCurrentIp });
                if (_usr.msg == "OK" && _usr.wRecordCount > 0) {
                    LoginInfo.wCName = _usr.wLst.FirstOrDefault()?.wCName;
                }
            }
        }
        #endregion PRIVATE FUNCTIONS

        #region PUBLIC FUNCTIONS
        public void SetDefualtValue(ActionRoomBookingDetailsRt rt) {
            string tempStatus = rt.pSetRoomBookingDetailsResult?.wBookingStatus ?? "P";
            if ((tempStatus == "P" || tempStatus == "RF" || tempStatus == "CL" || tempStatus == "UQ")) {
                rt.pSetRoomBookingDetailsResult.wPaymentMethod = rt.pSetRoomBookingDetailsResult.wPaymentMethod == null || rt.pSetRoomBookingDetailsResult.wPaymentMethod == "" ? tempPaymentMethod : SelectedPaymentMethod;
                rt.pBookingResult.wReqDepartment = (rt.pBookingResult.wReqDepartment = rt.pBookingResult.wReqDepartment ?? "") == "" ? "0" : rt.pBookingResult.wReqDepartment;
            }
        }
        #endregion PUBLIC FUNCTIONS
    }
}