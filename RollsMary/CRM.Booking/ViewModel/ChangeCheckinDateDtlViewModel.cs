using CRM.Booking.BookingService;
using CRM.Booking.Service;
using CRM.Booking.View;
using CRM.Share.Global.Constants;
using CRM.Share.Model;
using CRM.Share.View.Popup;
using CRM.Share.ViewModel.UserControls;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Collections.Specialized;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Input;

namespace CRM.Booking.ViewModel {

    public class ChangeCheckinDateDtlViewModel : ViewModelBase {
        #region CLEANUP
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucStrCounterAndAccountVM != null) {
                __ucStrCounterAndAccountVM.PropertyChanged -= UcStrCounterAndAccountVM_PropertyChanged;
                __ucStrCounterAndAccountVM.Cleanup();
            }

            if (HotelChangeDateCheckInByBookingRoomIdResultData != null) {
                HotelChangeDateCheckInByBookingRoomIdResultData.PropertyChanged -= HotelChangeDateCheckInByBookingRoomIdResultData_PropertyChanged;
            }
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ChangeCheckinDateDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion CLEANUP

        #region PRIVATE VARIABLES
        private bool flag = false;
        private ActionType? elderActionType;
        private AdditionalExpensesDetails __additionalExpensesDetails;
        private bool __isUpdateChangeCheckIn;
        private bool __update;
        private DateTime _oldEndDate;
        private DateTime _oldStartDate;
        // For SMS Keep Org Data Set - Checking
        private GetHotelChangeDateCheckInByBookingRoomIdResult __HotelChangeDateCheckInByBookingRoomIdResultOriData;
        private GetHotelChangeDateCheckInByBookingRoomIdResult _oldGetHotelChangeCheckInListResult;
        private GetRoomBookingDetailsResult tempRoomBooking;
        private IBookingRepository __repository;
        private List<GetHotelCheckInLstByHotelChangeRidResult> newHotelCheckInLst = new List<GetHotelCheckInLstByHotelChangeRidResult>();
        private string __nonceGuid = Guid.NewGuid().ToString();
        private string tempUseTravelAgency = string.Empty;
        private GetRoomAllotmentRp __RoomAllotmentRp;
        private List<GetRoomPricingDetailsByRoomIdAllotmentIdResult> __roomPricingDetails;
        private string __chargeGuid;
        private string __roomDepositDebitDate;
        private string __roomDepositAmt;
        private string __roomOldDepositDebitDate;
        #endregion PRIVATE VARIABLES

        #region PROPERTY
        //外館
        private bool __useAgencyAllotment;
        public bool UseAgencyAllotment {
            get { return __useAgencyAllotment; }
            set { Set(() => UseAgencyAllotment, ref __useAgencyAllotment, value); }
        }

        //房间预订更期前总值
        private decimal __previousAmount;
        public decimal PreviousAmount {
            get { return __previousAmount; }
            set { Set(() => PreviousAmount, ref __previousAmount, value); }
        }

        //房间预订更期前 总成本
        private decimal __previousCost;
        public decimal PreviousCost {
            get { return __previousCost; }
            set { Set(() => PreviousCost, ref __previousCost, value); }
        }

        private decimal __totalCost;
        public decimal TotalCost {
            get { return __totalCost; }
            set { Set(() => TotalCost, ref __totalCost, value); }
        }

        private GetHotelChangeDateCheckInByBookingRoomIdResult __hotelChangeDateCheckInByBookingRoomIdResultData;
        public GetHotelChangeDateCheckInByBookingRoomIdResult HotelChangeDateCheckInByBookingRoomIdResultData {
            get { return __hotelChangeDateCheckInByBookingRoomIdResultData; }
            set {
                if (Set(() => HotelChangeDateCheckInByBookingRoomIdResultData, ref __hotelChangeDateCheckInByBookingRoomIdResultData, value) && value != null)
                    HotelChangeDateCheckInByBookingRoomIdResultData.PropertyChanged += HotelChangeDateCheckInByBookingRoomIdResultData_PropertyChanged;
            }
        }

        private ObservableCollection<GetHotelCheckInLstByHotelChangeRidResult> __hotelCheckInLst;
        public ObservableCollection<GetHotelCheckInLstByHotelChangeRidResult> HotelCheckInLst {
            get { return __hotelCheckInLst; }
            set {
                if (Set(() => HotelCheckInLst, ref __hotelCheckInLst, value) && value != null) {
                    __hotelCheckInLst.CollectionChanged += (sender, e) => {
                        switch (e.Action) {
                            case NotifyCollectionChangedAction.Add:
                                foreach (var item in e.NewItems) {
                                    var newResult = item as GetHotelCheckInLstByHotelChangeRidResult;
                                    var oldResult = newHotelCheckInLst.FirstOrDefault(x => x.wBookingDate.Date == newResult.wBookingDate.Date);
                                    if (oldResult != null) {
                                        newResult.wPrice = oldResult.wPrice;
                                        newResult.wCost = oldResult.wCost;
                                        newHotelCheckInLst.Remove(oldResult);
                                    }
                                    if (string.IsNullOrWhiteSpace(newResult.wHotelName) && newResult.wHotelRid == tempRoomBooking?.wHotelRid)
                                        newResult.wHotelName = tempRoomBooking.wHotelName;
                                    if (string.IsNullOrWhiteSpace(newResult.WRoomName) && newResult.wRoomRid == tempRoomBooking?.wHotelRoomRid)
                                        newResult.WRoomName = tempRoomBooking.wHotelRoomName;

                                    //保存外館酒店記錄（金額、成本），重複選擇可以保持記錄
                                    if (newResult.wAgencyRoom == 'Y')
                                        newHotelCheckInLst.Add(newResult);
                                }
                                break;
                            default:
                                break;
                        }
                    };
                }
            }
        }

        private List<GetHotelDailyCheckInRecordByRoombookingIdResult> __oldHotelCheckInRecordList;
        private ObservableCollection<GetHotelDailyCheckInRecordByRoombookingIdResult> __hotelCheckInListData;
        private ObservableCollection<GetHotelDailyCheckInRecordByRoombookingIdResult> HotelCheckInListData {
            get { return __hotelCheckInListData; }
            set {
                Set(() => HotelCheckInListData, ref __hotelCheckInListData, value);
                this.HotelCheckInLst = new ObservableCollection<GetHotelCheckInLstByHotelChangeRidResult>();
                if (__hotelCheckInListData != null) {
                    __hotelCheckInListData.CollectionChanged += (sender, e) => {
                        switch (e.Action) {
                            case NotifyCollectionChangedAction.Add:
                                foreach (var item in e.NewItems) {
                                    var result = new GetHotelCheckInLstByHotelChangeRidResult();
                                    Utils.CopyClassProperties(item, ref result);
                                    result.wOldRecord = result.RowID > 0 ? true : false;
                                    this.HotelCheckInLst.Add(result);

                                    var newResult = item as GetHotelDailyCheckInRecordByRoombookingIdResult;
                                    newResult.wPrice = result.wPrice;
                                    newResult.wCost = result.wCost;
                                }
                                break;

                            default:
                                break;
                        }
                    };
                }
            }
        }

        private ObservableCollection<Option> __allotmentRoomNameLst;
        public ObservableCollection<Option> AllotmentRoomNameLst {
            get { return __allotmentRoomNameLst; }
            set { Set(() => AllotmentRoomNameLst, ref __allotmentRoomNameLst, value); }
        }

        private ObservableCollection<Option> __giftReasonLst;
        public ObservableCollection<Option> GiftReasonLst {
            get { return __giftReasonLst; }
            set { Set(() => GiftReasonLst, ref __giftReasonLst, value); }
        }

        private ObservableCollection<Option> __hotelBookingActionLst;
        public ObservableCollection<Option> HotelBookingActionLst {
            get { return __hotelBookingActionLst; }
            set { Set(() => HotelBookingActionLst, ref __hotelBookingActionLst, value); }
        }

        private ObservableCollection<Option> __keyMethodList;
        public ObservableCollection<Option> KeyMethodList {
            get { return __keyMethodList; }
            set { Set(() => KeyMethodList, ref __keyMethodList, value); }
        }

        private ObservableCollection<Option> __paymentMethodList;
        public ObservableCollection<Option> PaymentMethodList {
            get { return __paymentMethodList; }
            set { Set(() => PaymentMethodList, ref __paymentMethodList, value); }
        }

        private string __dateChange;
        public string DateChange {
            get { return __dateChange; }
            set { Set(() => DateChange, ref __dateChange, value); }
        }

        private string _selectedGiftReasonCd = "";
        public string SelectedGiftReasonCd {
            get { return _selectedGiftReasonCd; }
            set { Set(() => SelectedGiftReasonCd, ref _selectedGiftReasonCd, value); }
        }

        private UcStrCounterAndAccountViewModel __ucStrCounterAndAccountVM;
        public UcStrCounterAndAccountViewModel UcStrCounterAndAccountVM {
            get {
                //Load when using control
                if (__ucStrCounterAndAccountVM == null) {
                    __ucStrCounterAndAccountVM = new UcStrCounterAndAccountViewModel(Visibility.Visible, false, false);
                    __ucStrCounterAndAccountVM.PropertyChanged += UcStrCounterAndAccountVM_PropertyChanged;
                }
                return __ucStrCounterAndAccountVM;
            }
        }

        private Visibility _isVisPaymentMethod_GC = Visibility.Hidden;
        public Visibility IsVisPaymentMethod_GC {
            get { return _isVisPaymentMethod_GC; }
            set { Set(() => IsVisPaymentMethod_GC, ref _isVisPaymentMethod_GC, value); }
        }

        public bool __IsEnableControl;
        public bool IsEnableControl {
            get { return __IsEnableControl; }
            set { Set(() => IsEnableControl, ref __IsEnableControl, value); }
        }

        public bool __IsEnabledAllotment;
        public bool IsEnabledAllotment {
            get { return __IsEnabledAllotment; }
            set { Set(() => IsEnabledAllotment, ref __IsEnabledAllotment, value); }
        }

        public bool __isEnabledAmountCtrl;
        public bool IsEnabledAmountCtrl {
            get { return __isEnabledAmountCtrl; }
            set { Set(() => IsEnabledAmountCtrl, ref __isEnabledAmountCtrl, value); }
        }

        public bool __isEnbleAllInfo;
        public bool IsEnbleAllInfo {
            get { return __isEnbleAllInfo; }
            set { Set(() => IsEnbleAllInfo, ref __isEnbleAllInfo, value); }
        }

        public bool __isIncludeBreakFast;
        public bool IsIncludeBreakFast {
            get { return __isIncludeBreakFast; }
            set {
                Set(() => IsIncludeBreakFast, ref __isIncludeBreakFast, value);
                if (__update) {
                    HotelChangeDateCheckInByBookingRoomIdResultData.wIncludeBreakfast = IsIncludeBreakFast ? 'Y' : 'N';
                    AmountCalculations();
                }
            }
        }

        //房间预订 使用外管酒店 则不显示
        public bool __isVisibleUseExtraAllotment;
        public bool IsVisibleUseExtraAllotment {
            get { return __isVisibleUseExtraAllotment; }
            set { Set(() => IsVisibleUseExtraAllotment, ref __isVisibleUseExtraAllotment, value); }
        }

        public bool __isVisibleUseUpAllotment;
        public bool IsVisibleUseUpAllotment {
            get { return IsUseExtraAllotment == 'Y'; }
            set { Set(() => IsVisibleUseUpAllotment, ref __isVisibleUseUpAllotment, value); }
        }

        public bool __wIsEnabled;
        public bool IsEnabled {
            get { return __wIsEnabled; }
            set { Set(() => IsEnabled, ref __wIsEnabled, value); }
        }

        public char __isUseExtraAllotment;
        public char IsUseExtraAllotment {
            get { return __isUseExtraAllotment; }
            set {
                Set(() => IsUseExtraAllotment, ref __isUseExtraAllotment, value);
                HotelChangeDateCheckInByBookingRoomIdResultData.wUseExtraAllotment = IsUseExtraAllotment;
                if (IsUseExtraAllotment != 'Y') {
                    //AmountCalculations();
                    if (HotelChangeDateCheckInByBookingRoomIdResultData != null)
                        HotelChangeDateCheckInByBookingRoomIdResultData.wUseUpAllotment = IsUseUpAllotment = 'N';
                }
                AmountCalculations();
                //AmountRoomsAvailable();
                RaisePropertyChanged("IsVisibleUseUpAllotment");
                RaisePropertyChanged("IsVisibleUseExtraAllotment");
            }
        }

        public char __isUseUpAllotment;
        public char IsUseUpAllotment {
            get { return __isUseUpAllotment; }
            set {
                Set(() => IsUseUpAllotment, ref __isUseUpAllotment, value);
                HotelChangeDateCheckInByBookingRoomIdResultData.wUseUpAllotment = IsUseUpAllotment;
                AmountRoomsAvailable();
                //RaisePropertyChanged("IsVisibleUseUpAllotment");
                //RaisePropertyChanged("IsVisibleUseExtraAllotment");
            }
        }

        public DateTime __checkInDateChange;
        public DateTime CheckInDateChange {
            get { return __checkInDateChange; }
            set { Set(() => CheckInDateChange, ref __checkInDateChange, value); }
        }

        public DateTime __checkOutDateChange;
        public DateTime CheckOutDateChange {
            get { return __checkOutDateChange; }
            set { Set(() => CheckOutDateChange, ref __checkOutDateChange, value); }
        }

        public DateTime __startDate;
        public DateTime StartDate {
            get { return __startDate; }
            set {
                Set(() => StartDate, ref __startDate, value);
                if (__update) {
                    if ((wAction == "ECI" && StartDate < _oldStartDate) ||
                        (wAction == "LC" && StartDate > _oldStartDate && StartDate < _oldEndDate) ||
                        (IsInitState && StartDate <= EndDate && StartDate != null && EndDate != null)) {
                        //AmountCalculations();
                        CalculateDayOfStay();
                        //Load 入住日期變動,退房日期變動
                        CheckeDateChange();
                    } else if (IsInitState) {
                        DayOfStay = 0;
                        //Load 入住日期變動,退房日期變動
                        CheckeDateChange();
                    } else {
                        ShowMessage(DialogType.Caution, Lang.txtMsgEditCheckInDate);
                    }
                }
            }
        }

        public DateTime __endDate;
        public DateTime EndDate {
            get { return __endDate; }
            set {
                Set(() => EndDate, ref __endDate, value);
                if (__update) {
                    if ((wAction == "EX" && EndDate > _oldEndDate) ||
                        (IsInitState && StartDate <= EndDate && StartDate != null && EndDate != null)) {
                        //AmountCalculations();
                        CalculateDayOfStay();
                        //Load 入住日期變動,退房日期變動
                        CheckeDateChange();
                    } else if (IsInitState) {
                        DayOfStay = 0;
                        //Load 入住日期變動,退房日期變動
                        CheckeDateChange();
                    } else {
                        DayOfStay = 0;
                        //Load 入住日期變動,退房日期變動
                        CheckeDateChange();
                    }
                }
            }
        }

        public DateTime? __newEndEndDate;
        public DateTime? NewEndEndDate {
            get { return __newEndEndDate; }
            set { Set(() => NewEndEndDate, ref __newEndEndDate, value); }
        }

        public DateTime? __newEndStartDate;
        public DateTime? NewEndStartDate {
            get { return __newEndStartDate; }
            set { Set(() => NewEndStartDate, ref __newEndStartDate, value); }
        }

        public DateTime? __newStartEndDate;
        public DateTime? NewStartEndDate {
            get { return __newStartEndDate; }
            set { Set(() => NewStartEndDate, ref __newStartEndDate, value); }
        }

        public DateTime? __newStartStartDate;
        public DateTime? NewStartStartDate {
            get { return __newStartStartDate; }
            set { Set(() => NewStartStartDate, ref __newStartStartDate, value); }
        }

        public decimal __totalAmount;
        public decimal TotalAmount {
            get { return __totalAmount; }
            set { Set(() => TotalAmount, ref __totalAmount, value); }
        }

        public int __dayOfStay;
        public int DayOfStay {
            get { return __dayOfStay; }
            set {
                Set(() => DayOfStay, ref __dayOfStay, value);
                if (value >= 0)
                    AmountCalculations();
            }
        }

        public int __dayOfStayChange;
        public int DayOfStayChange {
            get { return __dayOfStayChange; }
            set { Set(() => DayOfStayChange, ref __dayOfStayChange, value); }
        }

        public int __preiousDay;
        public int PreiousDay {
            get { return __preiousDay; }
            set { Set(() => PreiousDay, ref __preiousDay, value); }
        }

        public string __allotmentGroup;
        public string AllotmentGroup {
            get { return __allotmentGroup; }
            set { Set(() => AllotmentGroup, ref __allotmentGroup, value); }
        }

        public string __wAction;
        public string wAction {
            get { return __wAction; }
            set {
                Set(() => wAction, ref __wAction, value);
                if (__update) {
                    //更改類型 切換的時候,StartDate,EndDate順序不一樣，計算房間配額就不一樣
                    if (value == "EX" || value == "ECO") {
                        IsInitState = true;
                        StartDate = HotelChangeDateCheckInByBookingRoomIdResultData.wStartDate;
                        EndDate = HotelChangeDateCheckInByBookingRoomIdResultData.wEndtDate;
                        IsInitState = false;
                    } else {
                        IsInitState = true;
                        EndDate = HotelChangeDateCheckInByBookingRoomIdResultData.wEndtDate;
                        StartDate = HotelChangeDateCheckInByBookingRoomIdResultData.wStartDate;
                        IsInitState = false;
                    }
                    EnableDisableDatePicker();
                }
                AmountCalculations();
                //Load 入住日期變動,退房日期變動
                CheckeDateChange();
            }
        }
        #endregion PROPERTY

        #region ICOMMAND
        private ICommand __changeAmountCmd;
        public ICommand ChangeAmountCmd {
            get { return __changeAmountCmd ?? (__changeAmountCmd = new RelayCommand(() => AmountCalculations())); }
        }
        #endregion

        #region CONSTRUCTOR
        public ChangeCheckinDateDtlViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
        }
        #endregion CONSTRUCTOR

        #region OVERRIDE FUNCTIONS
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.CHANGECHECKINDATEDTL;
            ModuleTitle = "CHANGECHECKINDATEDTL";
            TitleName = Lang.typeCHANGECHECKINDATEDTL_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            Set_CommandEnable(CommandLst.ResetCommand, false);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);

            this.OnLoaded();
        }

        private async void OnLoaded() {
            this.IsBusy = true;

            this.IsInitState = true;
            this.elderActionType = ParamIn.bActionType;
            _oldGetHotelChangeCheckInListResult = new GetHotelChangeDateCheckInByBookingRoomIdResult();
            UcStrCounterAndAccountVM.IsInitState = true;
            UcStrCounterAndAccountVM.IsUpdate = false;
            UcStrCounterAndAccountVM.IsEnable = true;
            UcStrCounterAndAccountVM.IsEditMode = true;
            UcStrCounterAndAccountVM.IsShowDepositAmt = false;

            IsEnbleAllInfo = true;
            long _bookingRoomRid = 0;
            long _hotelChangeRid = 0;
            decimal? tempAmountChange = 0;
            decimal tempTotalCost = 0;

            await this.LoadDropdownData();

            //update
            var result = ParamIn.bData as GetHotelChangeCheckInListResult;
            //insert
            tempRoomBooking = ParamIn.bData as GetRoomBookingDetailsResult;

            if (result == null) {
                _bookingRoomRid = ParamIn.bRowID;
                HotelBookingActionLst = new ObservableCollection<Option>(HotelBookingActionLst.Where(item => item.Key == "ECI" || item.Key == "ECO" || item.Key == "EX" || item.Key == "LC"));
            } else {
                IsEnbleAllInfo = false;
                _bookingRoomRid = result.wRoomBookingRid;
                _hotelChangeRid = result.RowID;
                __isUpdateChangeCheckIn = true;
            }

            try {
                //加載房間入住記錄
                await this.LoadData(_bookingRoomRid, result?.RowID ?? -1, IsEnbleAllInfo);

                IsEnabled = false;
                IsEnableControl = false;
                if (HotelChangeDateCheckInByBookingRoomIdResultData != null) {
                    if (IsEnbleAllInfo)
                        HotelChangeDateCheckInByBookingRoomIdResultData.wDebitDate = DateTime.Now.Date;

                    // For SMS Checking
                    __HotelChangeDateCheckInByBookingRoomIdResultOriData = (GetHotelChangeDateCheckInByBookingRoomIdResult)Utils.CloneObject(HotelChangeDateCheckInByBookingRoomIdResultData);
                    _oldGetHotelChangeCheckInListResult = (GetHotelChangeDateCheckInByBookingRoomIdResult)Utils.CloneObject(HotelChangeDateCheckInByBookingRoomIdResultData);
                    if (_oldGetHotelChangeCheckInListResult.wIncludeBreakfast != 'Y' && _oldGetHotelChangeCheckInListResult.wIncludeBreakfast != 'N')
                        _oldGetHotelChangeCheckInListResult.wIncludeBreakfast = 'N';

                    PreviousAmount = HotelChangeDateCheckInByBookingRoomIdResultData.wTotalAmount;
                    PreviousCost = HotelChangeDateCheckInByBookingRoomIdResultData.wTotalCost;
                    if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                        //UcStrCounterAndAccountVM.wDebitStrCounter = tempRoomBooking.wDebitCounterRid.ToString();
                        wAction = "ECI";    //默認提早入住
                        HotelChangeDateCheckInByBookingRoomIdResultData.wReGetKey = 'Y';
                        HotelChangeDateCheckInByBookingRoomIdResultData.wOrderNo = "";
                        HotelChangeDateCheckInByBookingRoomIdResultData.wCashReceiptNo = "";
                        //HotelChangeDateCheckInByBookingRoomIdResultData.wDebitCounterRid = tempRoomBooking.wDebitCounterRid;
                    } else if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                        //wAction改變的時候HotelChangeDateCheckInByBookingRoomIdResultData.wAmountChange會跟著變，
                        //點擊編輯進來的時候要取列表中的值
                        tempAmountChange = HotelChangeDateCheckInByBookingRoomIdResultData.wAmountChange;
                        tempTotalCost = HotelChangeDateCheckInByBookingRoomIdResultData.wTotalCost;
                        wAction = HotelChangeDateCheckInByBookingRoomIdResultData.wAction;
                        //LoadUcStrCounterAndAccountVM();
                    }
                    //Load UcStrCounterAndAccountVM
                    //LoadUcStrCounterAndAccountVM();

                    TotalAmount = HotelChangeDateCheckInByBookingRoomIdResultData.wCurrTotalAmount;
                    TotalCost = HotelChangeDateCheckInByBookingRoomIdResultData.wCurrTotalCost;
                    AllotmentGroup = HotelChangeDateCheckInByBookingRoomIdResultData.wAllotmentRid?.ToString();
                    if (HotelChangeDateCheckInByBookingRoomIdResultData.wHotelRoomRid > 0) {
                        IsUseExtraAllotment = HotelChangeDateCheckInByBookingRoomIdResultData.wUseExtraAllotment;
                        IsUseUpAllotment = HotelChangeDateCheckInByBookingRoomIdResultData.wUseUpAllotment;
                        IsEnabledAmountCtrl = false;
                        IsVisibleUseExtraAllotment = true;
                    } else {
                        //使用外馆酒店，Insert时可以编辑变动成本和变动总值
                        //IsEnabledAmountCtrl = tempRoomBooking?.wUseAgencyAllotment == 'Y';
                        //使用外馆酒店，Insert时可以编辑變動房間入住記錄總值、成本
                        this.UseAgencyAllotment = tempRoomBooking?.wUseAgencyAllotment == 'Y';
                        IsVisibleUseExtraAllotment = false;
                    }
                    IsEnabled = true;

                    HotelChangeDateCheckInByBookingRoomIdResultData.UpdateCheckInPass = 'Y';
                    StartDate = HotelChangeDateCheckInByBookingRoomIdResultData.wNewStartDate;
                    EndDate = HotelChangeDateCheckInByBookingRoomIdResultData.wNewEndDate;
                    _oldStartDate = HotelChangeDateCheckInByBookingRoomIdResultData.wNewStartDate;
                    _oldEndDate = HotelChangeDateCheckInByBookingRoomIdResultData.wNewEndDate;
                    IsIncludeBreakFast = (HotelChangeDateCheckInByBookingRoomIdResultData.wIncludeBreakfast == 'Y');
                    CheckOutDateChange = HotelChangeDateCheckInByBookingRoomIdResultData.wCheckOutDateChange;
                    CheckInDateChange = HotelChangeDateCheckInByBookingRoomIdResultData.wCheckInDateChange;
                    if (EndDate > StartDate) {
                        PreiousDay = (int)Math.Ceiling((EndDate - StartDate).TotalDays);
                    }
                    if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                        HotelChangeDateCheckInByBookingRoomIdResultData.wAmountChange = tempAmountChange;
                        HotelChangeDateCheckInByBookingRoomIdResultData.wTotalCost = tempTotalCost;
                    }

                    var wReqAgentCodeIn = HotelChangeDateCheckInByBookingRoomIdResultData.wReqAgentCodeIn;
                    var wDebitAgentCodeIn = HotelChangeDateCheckInByBookingRoomIdResultData.wDebitAgentCodeIn;

                    #region Set UcStrCounterAndAccountVM
                    /*
                    UcStrCounterAndAccountVM.wDebitStrCounter = HotelChangeDateCheckInByBookingRoomIdResultData.wDebitCounterRid.ToString();
                    UcStrCounterAndAccountVM.wDebitStrCounter = HotelChangeDateCheckInByBookingRoomIdResultData.wDebitCounterRid.ToString();
                    UcStrCounterAndAccountVM.wAccountRequested = HotelChangeDateCheckInByBookingRoomIdResultData.wReqAgentCodeIn;
                    UcStrCounterAndAccountVM.wDebitAccount = HotelChangeDateCheckInByBookingRoomIdResultData.wDebitAgentCodeIn;
                    UcStrCounterAndAccountVM.wAssistantBooker = HotelChangeDateCheckInByBookingRoomIdResultData.wAsstBooker;
                    UcStrCounterAndAccountVM.ComboText = HotelChangeDateCheckInByBookingRoomIdResultData.wAsstBooker;
                    UcStrCounterAndAccountVM.wAssistantBookerPhn = HotelChangeDateCheckInByBookingRoomIdResultData.wAssBookerTel;

                    UcStrCounterAndAccountVM.wClientRequested = HotelChangeDateCheckInByBookingRoomIdResultData.wReqCustomerRid.ToString();
                    UcStrCounterAndAccountVM.wDebitClientAccount = HotelChangeDateCheckInByBookingRoomIdResultData.wDebitCustomerRid.ToString();

                    UcStrCounterAndAccountVM.wDepartmentRequested = HotelChangeDateCheckInByBookingRoomIdResultData.wReqDepartment;
                    UcStrCounterAndAccountVM.wStaffRequested = HotelChangeDateCheckInByBookingRoomIdResultData.wReqUserRid.ToString();

                    UcStrCounterAndAccountVM.wReqStrCounter = HotelChangeDateCheckInByBookingRoomIdResultData.wReqCounterRid.ToString();
                    UcStrCounterAndAccountVM.wDeptFollwedCd = HotelChangeDateCheckInByBookingRoomIdResultData.wDeptFollwedCd;
                    UcStrCounterAndAccountVM.wOwnerCode = HotelChangeDateCheckInByBookingRoomIdResultData.wApprovalAgentCodeIn;
                    UcStrCounterAndAccountVM.SetOwner();
                    UcStrCounterAndAccountVM.IsOwnerEnable = true;  // Acc Owner/Authorizer
                    */
                    await LoadUcStrCounterAndAccountVM();

                    /*
                    if (!string.IsNullOrEmpty(wReqAgentCodeIn)) {
                        var response = __repository.GetAgentAuthList_ByAgentCodeInForPassenger(new GetAgentAuthList_ByAgentCodeInForPassengerRt() { pAgentCodeIn = wReqAgentCodeIn, pwType = "", pwStatus = 'A', bLangCd = LoginInfo.wUsrSysLang });
                        if (response.msg.Equals("OK") && response.wLst?.Any() == true) {
                            if (UcStrCounterAndAccountVM.UcAgentVM.AgentData == null)
                                UcStrCounterAndAccountVM.UcAgentVM.AgentData = new RollsMary.Base.BaseService.GetAgentByAgentCode_UserControlResult();
                            UcStrCounterAndAccountVM.UcAgentVM.wAgentCode = response.wLst[0].wAgentCode;
                            UcStrCounterAndAccountVM.UcAgentVM.wAgentCName = response.wLst[0].ChName;
                            UcStrCounterAndAccountVM.UcAgentVM.AgentData.wAgentCodeIn = wReqAgentCodeIn;
                            UcStrCounterAndAccountVM.UcAgentVM.OnGetAgentCommand(UcStrCounterAndAccountVM.UcAgentVM.wAgentCode);
                        }
                    }
                    if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                        //Load UcStrCounterAndAccountVM
                        LoadUcStrCounterAndAccountVM();
                        if (tempRoomBooking != null) {
                            UcStrCounterAndAccountVM.wOwnerAuthTelephone = tempRoomBooking.wOwnerAuthTelephone;
                            UcStrCounterAndAccountVM.wAsstBookerEmail = tempRoomBooking.wAsstBookerEmail;
                            UcStrCounterAndAccountVM.wStaffFollwedRid = tempRoomBooking.wStaffFollwedRid;
                            UcStrCounterAndAccountVM.wStaffTelephone = tempRoomBooking.wStaffTelephone;
                        }
                    }

                    if (!string.IsNullOrEmpty(wDebitAgentCodeIn)) {
                        var response = __repository.GetAgentAuthList_ByAgentCodeInForPassenger(new GetAgentAuthList_ByAgentCodeInForPassengerRt() { pAgentCodeIn = wDebitAgentCodeIn, pwType = "", pwStatus = 'A', bLangCd = LoginInfo.wUsrSysLang });
                        if (response.msg.Equals("OK") && response.wLst?.Any() == true) {
                            if (UcStrCounterAndAccountVM.UcAgentVM1.AgentData == null)
                                UcStrCounterAndAccountVM.UcAgentVM1.AgentData = new RollsMary.Base.BaseService.GetAgentByAgentCode_UserControlResult();
                            UcStrCounterAndAccountVM.UcAgentVM1.wAgentCode = response.wLst[0].wAgentCode;
                            UcStrCounterAndAccountVM.UcAgentVM1.wAgentCName = response.wLst[0].ChName;
                            UcStrCounterAndAccountVM.wDebitAccountName = response.wLst[0].wCName;
                            UcStrCounterAndAccountVM.UcAgentVM1.AgentData.wAgentCodeIn = wDebitAgentCodeIn;
                            UcStrCounterAndAccountVM.UcAgentVM1.OnGetAgentCommand(UcStrCounterAndAccountVM.UcAgentVM1.wAgentCode);
                        }
                    }
                    */

                    if (__isUpdateChangeCheckIn) {
                        UcStrCounterAndAccountVM.IsReqServiceCounterEnable = true; //Service Counter Requested
                        UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true; //Assistant Booker Phone
                        UcStrCounterAndAccountVM.IsDeptReqEnable = true; //Department Requested
                        UcStrCounterAndAccountVM.IsStaffReqEnable = true; //Staff Requested
                        UcStrCounterAndAccountVM.IsAsstBookerEnable = true; //Assistant Booker
                        UcStrCounterAndAccountVM.IsOwnerEnable = true;
                        UcStrCounterAndAccountVM.IsDebitServiceCounterEnable = false; //Debit Service Counter
                        UcStrCounterAndAccountVM.IsAccReqEnable = false; //Account Requested
                        UcStrCounterAndAccountVM.IsClientReqEnable = false; //Requested Agent
                        UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = false; //Debit Account
                        UcStrCounterAndAccountVM.IsDebitClientEnable = false; //Debit Agent
                    }

                    UcStrCounterAndAccountVM.SetOldObject();

                    #endregion Set UcStrCounterAndAccountVM

                    if (HotelChangeDateCheckInByBookingRoomIdResultData.wPaymentMethod == "GC") {
                        IsVisPaymentMethod_GC = Visibility.Visible;
                        if (result != null) {
                            var _rt = new GetBookingRt() { pBookingId = result.wBookingRid, bIp = LoginInfo.wCurrentIp };
                            var _rp = await Task.Factory.StartNew(() => __repository.GetBooking(_rt));
                            if (_rp?.msg == null && _rp.wLst?.Length > 0) {
                                SelectedGiftReasonCd = _rp.wLst.FirstOrDefault().wGiftReasonCd;
                            }
                        }
                    } else {
                        IsVisPaymentMethod_GC = Visibility.Collapsed;
                    }

                    if (ParamIn != null) {
                        this.PageActionType = ParamIn.bActionType;

                        if (UcStrCounterAndAccountVM != null)
                            UcStrCounterAndAccountVM.PageActionType = this.PageActionType;
                    }
                    Set_CommandEnable(CommandLst.DelCommand, this.CanDelete);
                    __update = true;
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Hotel Change Date Check In", HotelChangeDateCheckInByBookingRoomIdResultData.wAction, ex.Message));
            } finally {
                flag = true;
                this.IsInitState = false;
                this.IsDirty = ParamIn.bActionType == ActionType.INSERT;
                UcStrCounterAndAccountVM.IsInitState = false;
                EnableDisableDatePicker();

                base.Preload();

                this.IsBusy = false;
            }
        }

        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                IsDirty = UcStrCounterAndAccountVM.CheckChange();
                if (!IsDirty)
                    IsDirty = CompareChagneCheckInDateDtl();
            }
            bool result = base.Before_CloseCommand();
            if (!result) {
                Run_Base_Command(CommandLst.SaveCommand);
            }
            return result;
        }

        public override bool Before_SaveCommand() {
            if (wAction == "") {
                ShowMessage(DialogType.Information, Lang.global_SelectAction);
                return false;
            }

            if (_oldStartDate == StartDate && _oldEndDate == EndDate && ParamIn.bActionType.Equals(ActionType.INSERT)) {
                ShowMessage(DialogType.Caution, Lang.wChangeCheckDate);
                return false;
            }

            if (ParamIn.bActionType == ActionType.INSERT && ((wAction == "ECI" && StartDate > _oldStartDate) || (wAction == "LC" && (StartDate <= _oldStartDate || StartDate >= _oldEndDate)))) {
                ShowMessage(DialogType.Caution, Lang.txtMsgEditCheckInDate);
                return false;
            }

            if (ParamIn.bActionType == ActionType.INSERT && wAction == "EX" && EndDate < _oldEndDate) {
                ShowMessage(DialogType.Caution, Lang.txtMsgEditCheckOutDate);
                return false;
            }

            // 入住記錄必須等於入住天數
            if (ParamIn.bActionType == ActionType.INSERT && this.HotelCheckInLst?.Count != this.DayOfStay) {
                ShowMessage(DialogType.Error, Lang.txtHotelCheckInNotMatchDayOfStay);
                return false;
            }

            //只有新增的时候才可以修改入住和退房时间并且是提前入住和续房，才需要check房号
            if (CheckRoomNumber() && ParamIn.bActionType == ActionType.INSERT && (wAction == "ECI" || wAction == "EX")) {
                ShowMessage(DialogType.Caution, Lang.wRoomNumber);
                return false;
            }

            if (string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wCoordinator)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingRoom, " " + Lang.wCoordinator)));
                return false;
            } else if (string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wUser)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingRoom, " " + Lang.wUser)));
                return false;
            }

            if (ParamIn?.bMsg != null) {
                string[] strarr = ParamIn.bMsg.Split(',');
                __roomDepositDebitDate = strarr[0]; //房間按金日期
                __roomDepositAmt = strarr[1]; //房間按金
                __roomOldDepositDebitDate = strarr[2];//房間在db的按金日期
            }

            //添加取消按金日期的判斷
            if (ParamIn?.bMsg != null && !string.IsNullOrEmpty(__roomOldDepositDebitDate) && Convert.ToDecimal(__roomDepositAmt) > 0
                && HotelChangeDateCheckInByBookingRoomIdResultData.wDebitDate != null && Convert.ToDateTime(__roomOldDepositDebitDate).Date > Convert.ToDateTime(HotelChangeDateCheckInByBookingRoomIdResultData.wDebitDate).Date) {
                ShowMessage(DialogType.Caution, Lang.msgCancelDepositError);
                return false;
            }

            if (ParamIn?.bMsg != null && !string.IsNullOrEmpty(__roomDepositDebitDate) && Convert.ToDecimal(__roomDepositAmt) > 0
            && HotelChangeDateCheckInByBookingRoomIdResultData.wDebitDate != null && Convert.ToDateTime(__roomDepositDebitDate).Date != Convert.ToDateTime(HotelChangeDateCheckInByBookingRoomIdResultData.wDebitDate).Date) {
                if (MessageBox.Show(Lang.msg_DifferenceDates_IsChangeCheckIn, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel) == MessageBoxResult.OK) {
                    if ((HotelChangeDateCheckInByBookingRoomIdResultData.wPaymentMethod == "GC" || HotelChangeDateCheckInByBookingRoomIdResultData.wPaymentMethod == "RC0") && UcStrCounterAndAccountVM.SelectedStaffReq == null) {
                        ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wStaffReqForBooking)));
                        return false;
                    } else {
                        return true;
                    }
                } else {
                    return false;
                }
            } else {
                if (MessageBox.Show(Lang.msg_ConfirmChangeCheckIn, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel) == MessageBoxResult.OK) {
                    if ((HotelChangeDateCheckInByBookingRoomIdResultData.wPaymentMethod == "GC" || HotelChangeDateCheckInByBookingRoomIdResultData.wPaymentMethod == "RC0") && UcStrCounterAndAccountVM.SelectedStaffReq == null) {
                        ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wStaffReqForBooking)));
                        return false;
                    } else {
                        return true;
                    }
                } else {
                    return false;
                }
            }
        }

        public override async void Run_SaveCommand() {
            //禁止多次點擊Save造成重複數據
            if (!this.IsBusy) {
                bool _isSaved = false;
                try {
                    IsBusy = true;
                    //Insert，Check是否有可用房額
                    //Update，不Check是否有可用房額
                    if (ParamIn.bActionType == ActionType.UPDATE || AmountCalculations()) {
                        HotelChangeDateCheckInByBookingRoomIdResultData.wAction = wAction;
                        HotelChangeDateCheckInByBookingRoomIdResultData.wDayOfStay = DayOfStay;
                        HotelChangeDateCheckInByBookingRoomIdResultData.wNewStartDate = StartDate;
                        HotelChangeDateCheckInByBookingRoomIdResultData.wNewEndDate = EndDate;
                        HotelChangeDateCheckInByBookingRoomIdResultData.wUpdDt = HotelChangeDateCheckInByBookingRoomIdResultData.wUpdDt;
                        //HotelChangeDateCheckInByBookingRoomIdResultData.wUpdBy = (long)LoginInfo.wUserRid;
                        HotelChangeDateCheckInByBookingRoomIdResultData.wUpdBy = base.UpdateUserRid ?? 0;
                        HotelChangeDateCheckInByBookingRoomIdResultData.wUpdDt = RollsMary.Share.Utils.Now;
                        //long _wClientRequested = 0;
                        long _wReqStrCounter = 0;
                        long _wStaffRequested = 0;
                        //long.TryParse(UcStrCounterAndAccountVM.wClientRequested, out _wClientRequested);
                        long.TryParse(UcStrCounterAndAccountVM.wReqStrCounter, out _wReqStrCounter);
                        long.TryParse(UcStrCounterAndAccountVM.wStaffRequested, out _wStaffRequested);
                        HotelChangeDateCheckInByBookingRoomIdResultData.wReqCounterRid = _wReqStrCounter;//_wClientRequested;
                        HotelChangeDateCheckInByBookingRoomIdResultData.wAsstBooker = string.IsNullOrEmpty(UcStrCounterAndAccountVM.ComboText) ? string.Empty : UcStrCounterAndAccountVM.ComboText;
                        HotelChangeDateCheckInByBookingRoomIdResultData.wAssBookerTel = string.IsNullOrEmpty(UcStrCounterAndAccountVM.wAssistantBookerPhn) ? string.Empty : UcStrCounterAndAccountVM.wAssistantBookerPhn;
                        HotelChangeDateCheckInByBookingRoomIdResultData.wReqDepartment = string.IsNullOrEmpty(UcStrCounterAndAccountVM.wDepartmentRequested) ? string.Empty : UcStrCounterAndAccountVM.wDepartmentRequested;
                        HotelChangeDateCheckInByBookingRoomIdResultData.wReqUserRid = _wStaffRequested;
                        HotelChangeDateCheckInByBookingRoomIdResultData.wRequestStaffRid = _wStaffRequested;
                        HotelChangeDateCheckInByBookingRoomIdResultData.wApprovalAgentCodeIn = string.IsNullOrEmpty(UcStrCounterAndAccountVM.wOwnerCode) ? string.Empty : UcStrCounterAndAccountVM.wOwnerCode;
                        HotelChangeDateCheckInByBookingRoomIdResultData.wAllotmentRid = AllotmentGroup.TryParse<long>(-1);
                        HotelChangeDateCheckInByBookingRoomIdResultData.wCoordinator = UcStrCounterAndAccountVM.wCoordinator;
                        HotelChangeDateCheckInByBookingRoomIdResultData.wIsUser = UcStrCounterAndAccountVM.IsUser ? 'Y' : 'N';
                        HotelChangeDateCheckInByBookingRoomIdResultData.wUser = UcStrCounterAndAccountVM.wUser;

                        //if (!string.IsNullOrEmpty(AllotmentGroup))
                        //    HotelChangeDateCheckInByBookingRoomIdResultData.wAllotmentRid = __RoomAllotmentRp.wLst.FirstOrDefault(x => x.RowID.ToString() == AllotmentGroup)?.RowID ?? -1;
                        //else
                        //    HotelChangeDateCheckInByBookingRoomIdResultData.wAllotmentRid = -1;
                        HotelChangeDateCheckInByBookingRoomIdResultData.wRemark = string.IsNullOrEmpty(HotelChangeDateCheckInByBookingRoomIdResultData.wRemark) ? string.Empty : HotelChangeDateCheckInByBookingRoomIdResultData.wRemark;
                        HotelChangeDateCheckInByBookingRoomIdResultData.wDateChange = DateChange;
                        ActionHotelChangeCheckInRt _rt = new ActionHotelChangeCheckInRt();
                        List<GetHotelChangeDateCheckInByBookingRoomIdResult> _reqList = new List<GetHotelChangeDateCheckInByBookingRoomIdResult>();
                        _rt.pBookingResult = GetBookingResultRecord();
                        _rt.bActionType = ParamIn.bActionType.ToString().ToCharArray()[0];
                        _reqList.Add(HotelChangeDateCheckInByBookingRoomIdResultData);
                        _rt.pRequest = _reqList.ToArray();
                        if (!__isUpdateChangeCheckIn)
                            _rt.pSetHotelCheckInResult = HotelCheckInListData.ToArray();
                        _rt.bMainCompNo = LoginInfo.wCompMainNo;
                        _rt.bIp = LoginInfo.wCurrentIp;
                        _rt.bNonceToken = __nonceGuid;
                        _rt.pIsUpdateChangeCheckIn = __isUpdateChangeCheckIn;
                        _rt.pHotelChangeLst = _reqList?.Select(item => new GetHotelChangeResult {
                            ExtensionData = item.ExtensionData,
                            RowID = item.RowID,
                            wAction = item.wAction,
                            wAllotmentRid = item.wAllotmentRid ?? 0,
                            wAmountChange = item.wAmountChange ?? 0,
                            wCashReceiptNo = item.wCashReceiptNo,
                            wCashTransferReceiptNo = item.wCashTransferReceiptNo,
                            wChangeCheckinPwd = item.UpdateCheckInPass ?? 'N',
                            wCurrCode = item.wCurrCode,
                            wDayOfStay = item.wDayOfStay,
                            wDebitDate = item.wDebitDate == null ? string.Empty : item.wDebitDate?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE),
                            wGetKeyMethod = item.wGetKeyMethod,
                            wOriStartDate = item.wStartDate,
                            wOriStartDt = item.wStartDate == null ? string.Empty : item.wStartDate.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE),
                            wOriEndDate = item.wEndtDate,
                            wOriEndDt = item.wEndtDate == null ? string.Empty : item.wEndtDate.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE),
                            wNewStartDate = item.wNewStartDate,
                            wNewStartDt = item.wNewStartDate == null ? string.Empty : item.wNewStartDate.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE),
                            wNewEndDate = item.wNewEndDate,
                            wNewEndDt = item.wNewEndDate == null ? string.Empty : item.wNewEndDate.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE),
                            wOrderNo = item.wOrderNo,
                            wPaymentMethod = item.wPaymentMethod,
                            wReGetKey = item.wReGetKey,
                            wRemark = item.wRemark,
                            wRoomBookingRid = item.wRoomBookingRid,
                            wUseExtraAllotment = item.wUseExtraAllotment,
                            wUseUpAllotment = item.wUseUpAllotment,
                            wCrtBy = item.wUpdBy,
                            wCrtDt = item.wUpdDt,
                            wUpdBy = item.wUpdBy,
                            wUpdDt = item.wUpdDt,
                            wVoucherNo = string.Empty,
                            wUseMemeberCard = item.UseBlackCard,
                            wCostChange = item.wCostChange ?? 0,
                            wTotalAmount = item.wTotalAmount,
                            wTotalCost = item.wTotalCost,
                            //I --> Insert, U --> Update, D --> Delete
                            RecordState = ParamIn.bActionType.ToString().Substring(0, 1),
                            wDateChange = item.wDateChange
                        }).ToArray();

                        //根据房间资料，重新设置房间入住记录的房额、房间类型，如果在此处不同步一，可能会造成房间资料的数据跟入住记录的数据不一致的情况
                        if (_rt.pSetHotelCheckInResult?.Any() == true) {
                            foreach (var item in _rt.pSetHotelCheckInResult) {
                                item.wAllotmentGroupRid = _rt.pRequest?.First().wAllotmentRid ?? 0;
                                item.wRoomRid = _rt.pRequest?.First().wHotelRoomRid ?? 0;
                            }
                        }

                        //datime 转string 转到WCF 解决时区
                        _rt.pBookingResult.wCancelDate = _rt.pBookingResult.wCancelDt?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME);
                        _rt.pBookingResult.wDepositDebitDate = _rt.pBookingResult.wDepositDebitDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE);
                        _rt.pBookingResult.wCancelDebitDate = _rt.pBookingResult.wCancelDebitDt?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE);
                        _rt.pBookingResult.wDebitDate = _rt.pBookingResult.wDebitDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE);


                        ActionHotelChangeCheckInRp _response = await Task.Factory.StartNew(() => __repository.ActionHotelChangeCheckIn(_rt));
                        if (_response.msg == "OK") {
                            _isSaved = true;
                            ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);
                            if (HotelChangeDateCheckInByBookingRoomIdResultData.wRoomBookingRid > 0) {
                                GetRoomBookingDetailsRp _u = await Task.Factory.StartNew(() => __repository.GetRoomBookingDetails(new GetRoomBookingDetailsRt() {
                                    bPageNum = 1,
                                    bPageSize = 999,
                                    bLangCd = LoginInfo.wUsrSysLang,
                                    pRoomBookingRID = HotelChangeDateCheckInByBookingRoomIdResultData.wRoomBookingRid,
                                    bIp = LoginInfo.wCurrentIp
                                }));
                                if (_u.msg == "OK") {
                                    if (_u.wRecordCount > 0) {
                                        ParamIn.bData = _u.wLst.FirstOrDefault();
                                        ParamOut = ParamIn;

                                        // SMS ==> Early Check -in, Early Check-out, Late Check-in and Extend
                                        if ((wAction == "ECI" || wAction == "ECO" || wAction == "LC" || wAction == "EX") && _response.HotelChangeRid > 0 && ParamIn.bActionType == ActionType.INSERT) {
                                            ParamOut.bRefNo = wAction;

                                            //Send SMS

                                            // Check In / Out Change
                                            if (__HotelChangeDateCheckInByBookingRoomIdResultOriData.wStartDate != HotelChangeDateCheckInByBookingRoomIdResultData.wNewStartDate ||
                                                __HotelChangeDateCheckInByBookingRoomIdResultOriData.wEndtDate != HotelChangeDateCheckInByBookingRoomIdResultData.wNewEndDate) {
                                                __chargeGuid = "";
                                                decimal _chargAmount = 0;
                                                if ((wAction == "ECI" || wAction == "EX") &&
                                                    !UseAgencyAllotment &&
                                                    (HotelChangeDateCheckInByBookingRoomIdResultData.wPaymentMethod == "DC" || HotelChangeDateCheckInByBookingRoomIdResultData.wPaymentMethod == "CASH")) {
                                                    if (MessageBox.Show(Lang.Msg_AddAdditionExpConfForDC, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK))
                                                        await SetAdditionalExpensesServiceCounterAsync(10000000010012);
                                                } else if ((wAction == "ECO" || wAction == "LC") &&
                                                    !UseAgencyAllotment &&
                                                    (HotelChangeDateCheckInByBookingRoomIdResultData.wPaymentMethod == "DC" || HotelChangeDateCheckInByBookingRoomIdResultData.wPaymentMethod == "CASH")) {
                                                    bool _isRefund = IsHandlingFeeExisted(10011, 10000000010012);
                                                    if (_isRefund && MessageBox.Show(Lang.Msg_RefundHandlingFee, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                                                        _chargAmount = SysInfo.mServiceCounter.Where(obj => obj.RowID == HotelChangeDateCheckInByBookingRoomIdResultData.wDebitCounterRid).Select(obj => obj.wHandlingFee).FirstOrDefault() * DayOfStayChange * -1;
                                                    }
                                                }

                                                //List<RollsMary.Share.Models.SMS.SetSMSModel> smsModelList = new List<RollsMary.Share.Models.SMS.SetSMSModel>();
                                                RollsMary.Share.Models.SMS.SetSMSPreviewModel _smsPreviewModel = new RollsMary.Share.Models.SMS.SetSMSPreviewModel();
                                                // 1 = Counter Collect Key
                                                // 2 = Hotel Collect Key
                                                string _actionType = "SMS_CRM_HOTELCHANGE";
                                                if (HotelChangeDateCheckInByBookingRoomIdResultData.wGetKeyMethod == "1") {
                                                    _actionType += "_COUNTERCOLLECTKEY";
                                                } else if (HotelChangeDateCheckInByBookingRoomIdResultData.wGetKeyMethod == "2") {
                                                    _actionType += "_HOTELCOLLECTKEY";
                                                }

                                                _smsPreviewModel.pExtNo = _actionType + "_" + wAction;
                                                _smsPreviewModel.pTelNo = _chargAmount.ToString();

                                                // Send SMS
                                                //----------------------------------------------------------
                                                try {
                                                    CreatePopup(typeof(PopupCRMSMSPreviewView), "", new ModelBase() {
                                                        bData = _smsPreviewModel,
                                                        bPageActionType = SMSTemplateType.SMS_CRM_HOTELCHANGE,
                                                        bRowID = (long)_response.HotelChangeRid,
                                                        bRefNo = "SMS_CRM_HOTELCHANGE",
                                                        bGuid = __chargeGuid        //__nonceGuid
                                                    }, true);
                                                } catch (Exception ex) {
                                                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.global_msgErrSMS, ParamIn.bActionType.ToString(), ex.Message));
                                                }
                                            }
                                        }
                                        //else if (wAction == "EX" &&
                                        //           (__HotelChangeDateCheckInByBookingRoomIdResultOriData.wStartDate != HotelChangeDateCheckInByBookingRoomIdResultData.wNewStartDate ||
                                        //            __HotelChangeDateCheckInByBookingRoomIdResultOriData.wEndtDate != HotelChangeDateCheckInByBookingRoomIdResultData.wNewEndDate)) {
                                        //    ParamOut.bRefNo = wAction;
                                        //}
                                        else
                                            ParamOut.bRefNo = "";
                                    }
                                }
                            }
                        } else {
                            if (_response.ErrCode.HasValue && _response.ErrCode == -1)
                                //ShowMessage(DialogType.Information, string.Format("{0} {1}", Lang.global_NoRoomsAvailableMsg, _response.msg));
                                ShowNoRoomMessage();
                            else
                                ShowMessage(DialogType.Information, _response.msg);
                        }
                    }
                } catch (Exception ex) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Hotel Change Date Check In", HotelChangeDateCheckInByBookingRoomIdResultData.wAction, ex.Message));
                } finally {
                    if (_isSaved)
                        Run_CloseCommand(true);
                    IsBusy = false;
                }
                base.Run_SaveCommand();
            }
        }
        #endregion OVERRIDE FUNCTIONS

        #region PROPERTY CHANGED EVENTS
        private void UcStrCounterAndAccountVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcStrCounterAndAccountViewModel" + "_" + e.PropertyName);
        }

        private void HotelChangeDateCheckInByBookingRoomIdResultData_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wPaymentMethod":
                    if (HotelChangeDateCheckInByBookingRoomIdResultData.wPaymentMethod == "GC") {
                        IsVisPaymentMethod_GC = Visibility.Visible;
                    } else {
                        IsVisPaymentMethod_GC = Visibility.Collapsed;
                        //  HotelChangeDateCheckInByBookingRoomIdResultData.pBookingResult.wGiftReasonCd = "";
                    }
                    break;
            }
            RaisePropertyChanged("HotelChangeDateCheckInByBookingRoomIdResultData" + "_" + e.PropertyName);
        }
        #endregion EVENTS

        #region ASYNC CALLS
        private async Task LoadDropdownData() {
            try {
                ObservableCollection<Option> _hotelBookingActionLst = null;
                ObservableCollection<Option> _giftReasonLst = null;
                ObservableCollection<Option> _keyMethodLst = null;
                ObservableCollection<Option> _paymentMethodLst = null;
                GetRoomAllotmentRp _roomAllotmentRp = null;

                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                        () => _hotelBookingActionLst = Helper.Utils.GetLookupList("HOTEL_BOOKING_ACTION"),
                        () => _giftReasonLst = Helper.Utils.GetLookupList(CRMConstant.GiftReason),
                        () => _keyMethodLst = Helper.Utils.GetLookupList("GET_KEY_METHOD", false),
                        () => _paymentMethodLst = Helper.Utils.GetLookupList("PAYMENT_TYPE_HOTEL", false),
                        () => _roomAllotmentRp = LoadRoomAllotmentData());
                });

                HotelBookingActionLst = _hotelBookingActionLst;
                GiftReasonLst = _giftReasonLst;
                KeyMethodList = _keyMethodLst;
                PaymentMethodList = _paymentMethodLst;
                __RoomAllotmentRp = _roomAllotmentRp;

                this.LoadRoomAllotmentDataCallback(_roomAllotmentRp);
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.Action_ChnageCheckIn, ParamIn.bActionType.ToString(), e.Message));
            }
        }

        private GetRoomAllotmentRp LoadRoomAllotmentData() {
            var request = new GetRoomAllotmentRt() {
                pStatus = ' ',
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bIp = LoginInfo.wCurrentIp
            };

            return __repository.GetRoomAllotment(request);
        }

        private void LoadRoomAllotmentDataCallback(GetRoomAllotmentRp _rp) {
            var roomAllotNameLst = new ObservableCollection<Option>();
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                foreach (var result in _rp.wLst) {
                    var _option = roomAllotNameLst.FirstOrDefault(item => item.Key == result.RowID.ToString());
                    if (_option == null)
                        roomAllotNameLst.Add(new Option { Title = result.wCode + " - " + result.wName, Key = result.RowID.ToString() });
                }
            }

            AllotmentRoomNameLst = roomAllotNameLst;
        }

        private async Task LoadData(long pRoomBookingRid, long pHotelChangeRid, bool pIsEnbleAllInfo) {
            try {
                GetHotelChangeByBookingRoomIdRp _hotelChangeRp = null;
                GetHotelCheckInLstByHotelChangeRidRp _hotelCheckInLstRp = null;
                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                        () => _hotelChangeRp = LoadHotelChange(pRoomBookingRid, pHotelChangeRid, pIsEnbleAllInfo),
                        () => _hotelCheckInLstRp = LoadHotelCheckInLst(pRoomBookingRid, pHotelChangeRid));
                });

                this.LoadHotelChangeCallback(_hotelChangeRp);
                this.LoadHotelCheckInLstCallback(_hotelCheckInLstRp);
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.Action_ChnageCheckIn, ParamIn.bActionType.ToString(), e.Message));
            }
        }

        private GetHotelChangeByBookingRoomIdRp LoadHotelChange(long pRoomBookingRid, long pHotelChangeRid = -1, bool pIsEnbleAllInfo = false) {
            var _rt = new GetHotelChangeByBookingRoomIdRt() {
                pBookingRoomRid = pRoomBookingRid,
                bLangCd = LoginInfo.wUsrSysLang,
                pHotelChangeRid = pHotelChangeRid,
                pIsForChangeCheckIn = pIsEnbleAllInfo,
                bIp = LoginInfo.wCurrentIp
            };

            return __repository.GetHotelChangeByBookingRoomId(_rt);
        }

        private void LoadHotelChangeCallback(GetHotelChangeByBookingRoomIdRp _rp) {
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0)
                HotelChangeDateCheckInByBookingRoomIdResultData = _rp.wLst.FirstOrDefault();
        }

        //通過eHotelChange.RowId獲取相關的eHotelCheckIn，當值為-1時，獲取wStatus = 'A'的記錄
        private GetHotelCheckInLstByHotelChangeRidRp LoadHotelCheckInLst(long pRoomBookingRid, long pHotelChangeRid = -1) {
            var pRt = new GetHotelCheckInLstByHotelChangeRidRt {
                pHotelChangeRid = pHotelChangeRid,
                pRoomBookingRid = pRoomBookingRid,
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return this.__repository.GetHotelCheckInLstByHotelChangeRid(pRt);
        }

        private void LoadHotelCheckInLstCallback(GetHotelCheckInLstByHotelChangeRidRp _rp) {
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0)
                HotelCheckInLst = new ObservableCollection<GetHotelCheckInLstByHotelChangeRidResult>(_rp.wLst);
        }

        private async Task SetAdditionalExpensesServiceCounterAsync(long pExpenseSubType = 0) {
            try {
                GetBookingResult _getBookingResult;
                GetBookingRp _rp = await __repository.GetBookingAsync(new GetBookingRt() { pBookingId = (ParamIn.bData as GetRoomBookingDetailsResult).wBookingRid, bIp = LoginInfo.wCurrentIp });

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

                    __additionalExpensesDetails.pAdditionalExpensesServiceCounter.wDebitDate = _getBookingResult.wDebitDt;
                    __additionalExpensesDetails.pAdditionalExpensesServiceCounter.wExpDt = _getBookingResult.wExpDt;
                    __additionalExpensesDetails.pAdditionalExpensesServiceCounter.wEventCodeRid = _getBookingResult.wEventCodeRid;

                    __additionalExpensesDetails.pAdditionalExpensesServiceCounter.wDeptFollwedCd = _getBookingResult.wDeptFollwedCd;
                    __additionalExpensesDetails.pAdditionalExpensesServiceCounter.wStaffTelephone = _getBookingResult.wStaffTelephone;
                    __additionalExpensesDetails.pAdditionalExpensesServiceCounter.wStaffFollwedRid = _getBookingResult.wStaffFollwedRid;
                    __additionalExpensesDetails.pAdditionalExpensesServiceCounter.wOwnerAuthTelephone = _getBookingResult.wOwnerAuthTelephone;
                    __additionalExpensesDetails.pAdditionalExpensesServiceCounter.wAsstBookerEmail = _getBookingResult.wAsstBookerEmail;

                    __additionalExpensesDetails.wRoomBookingRid = HotelChangeDateCheckInByBookingRoomIdResultData.wRoomBookingRid;
                    __additionalExpensesDetails.wOrderNo = HotelChangeDateCheckInByBookingRoomIdResultData.wOrderNo;
                    __additionalExpensesDetails.wBookingId = (ParamIn.bData as GetRoomBookingDetailsResult).wBookingRid;
                    __additionalExpensesDetails.wPaymentMethod = HotelChangeDateCheckInByBookingRoomIdResultData.wPaymentMethod;
                    __additionalExpensesDetails.wCurrcode = HotelChangeDateCheckInByBookingRoomIdResultData.wCurrCode;
                    __additionalExpensesDetails.wExpenseSubtype = pExpenseSubType;
                    __additionalExpensesDetails.wTotalAmt = SysInfo.mServiceCounter.Where(obj => obj.RowID == HotelChangeDateCheckInByBookingRoomIdResultData.wDebitCounterRid).Select(obj => obj.wHandlingFee).FirstOrDefault() * DayOfStayChange;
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
        private void CheckeDateChange() {
            if (flag) {
                switch (wAction) {
                    case "C":
                        CheckInDateChange = StartDate;
                        CheckOutDateChange = EndDate;
                        break;
                    case "RF":
                        CheckInDateChange = HotelChangeDateCheckInByBookingRoomIdResultData.wStartDate;
                        CheckOutDateChange = HotelChangeDateCheckInByBookingRoomIdResultData.wEndtDate;
                        break;
                    case "EX":
                        CheckInDateChange = HotelChangeDateCheckInByBookingRoomIdResultData.wEndtDate;
                        CheckOutDateChange = EndDate;
                        break;
                    case "ECI":
                        CheckInDateChange = StartDate;
                        CheckOutDateChange = HotelChangeDateCheckInByBookingRoomIdResultData.wStartDate;
                        break;
                    case "LC":
                        CheckInDateChange = HotelChangeDateCheckInByBookingRoomIdResultData.wStartDate;
                        CheckOutDateChange = StartDate;
                        break;
                    case "ECO":
                        CheckInDateChange = EndDate;
                        CheckOutDateChange = HotelChangeDateCheckInByBookingRoomIdResultData.wEndtDate;
                        break;
                    default: break;
                }
            }
        }

        //public void LoadHotelData(long pbookingRoomId) {
        //    GetHotelChangeByBookingRoomIdRt _rt = new GetHotelChangeByBookingRoomIdRt() {
        //        pBookingRoomRid = pbookingRoomId,
        //        bLangCd = LoginInfo.wUsrSysLang,
        //        pIsForChangeCheckIn = IsEnbleAllInfo,
        //        bIp = LoginInfo.wCurrentIp
        //    };
        //    GetHotelChangeByBookingRoomIdRp _response = __repository.GetHotelChangeByBookingRoomId(_rt);
        //    if (_response.msg == "OK") {
        //        if (_response.wRecordCount > 0) {
        //            HotelChangeDateCheckInByBookingRoomIdResultData = _response.wLst.FirstOrDefault();
        //            PreviousAmount = HotelChangeDateCheckInByBookingRoomIdResultData.wTotalAmount;
        //        }
        //    }
        //}

        private bool AmountCalculations() {
            //return true;
            if (__update && !IsInitState) {
                __update = false;
                GetRoomPriceDetails();
                //decimal _totalAmount = 0;
                HotelChangeDateCheckInByBookingRoomIdResultData.wTotalAmount = TotalAmount;
                HotelCheckInListData = new ObservableCollection<GetHotelDailyCheckInRecordByRoombookingIdResult>();
                LoadCheckInOldRecordData(HotelChangeDateCheckInByBookingRoomIdResultData.wRoomBookingRid);
                CalculateDayOfStay();
                int dayOfStayCounter = 1;
                DateTime date = StartDate;
                while (dayOfStayCounter <= DayOfStay) {
                    if (HotelChangeDateCheckInByBookingRoomIdResultData.wHotelRoomRid > 0) {
                        if (__roomPricingDetails != null) {
                            GetRoomPricingDetailsByRoomIdAllotmentIdResult _roomDetails = __roomPricingDetails.Find(z => z.wDate == date);
                            if (_roomDetails != null) {
                                if (date >= HotelChangeDateCheckInByBookingRoomIdResultData.wStartDate && date < HotelChangeDateCheckInByBookingRoomIdResultData.wEndtDate && __oldHotelCheckInRecordList.Count > 0) {
                                    GetHotelDailyCheckInRecordByRoombookingIdResult oldValue = __oldHotelCheckInRecordList.Find(x => x.wBookingDate == date);
                                    if (oldValue != null) {
                                        var newValue = Booking.Helper.Utils.CopyTo<GetHotelDailyCheckInRecordByRoombookingIdResult, GetHotelDailyCheckInRecordByRoombookingIdResult>(oldValue);
                                        var includeBreakfast = HotelChangeDateCheckInByBookingRoomIdResultData.wIncludeBreakfast;
                                        //更改入住日期的早餐选项不影响原来已经确定的记录
                                        newValue.wIncludeBreakfast = oldValue.wIncludeBreakfast;
                                        newValue.wPrice = oldValue.wPrice;
                                        newValue.wCost = oldValue.wCost;
                                        HotelCheckInListData.Add(newValue);
                                    } else {
                                        __update = true;
                                        return ShowNoRoomMessage();
                                    }
                                } else if (IsUseExtraAllotment == 'Y' && HotelChangeDateCheckInByBookingRoomIdResultData.wUseUpAllotment != 'Y')
                                    CreateHotelCheckInList(_roomDetails, 'Y');
                                else if (HotelChangeDateCheckInByBookingRoomIdResultData.wUseUpAllotment == 'Y' && IsUseExtraAllotment == 'Y') {
                                    if (_roomDetails.wAllotmentQty < 1 || _roomDetails.wAllotmentQty <= (_roomDetails.wBookedQty - _roomDetails.wExtraQty)) {
                                        CreateHotelCheckInList(_roomDetails, 'Y');
                                    } else
                                        CreateHotelCheckInList(_roomDetails, 'N');
                                } else {
                                    if (_roomDetails.wAllotmentQty > 0 && _roomDetails.wAllotmentQty > (_roomDetails.wBookedQty - _roomDetails.wExtraQty))
                                        CreateHotelCheckInList(_roomDetails, 'N');
                                    else {
                                        __update = true;
                                        return ShowNoRoomMessage();
                                    }
                                }
                            } else {
                                __update = true;
                                return ShowNoRoomMessage();
                            }
                        } else {
                            if (!string.IsNullOrEmpty(AllotmentGroup))
                                __update = true;
                            return ShowNoRoomMessage();
                        }
                        //_totalAmount = HotelCheckInListData.Sum(x => x.wPrice);
                        this.TotalAmount = HotelCheckInListData.Sum(x => x.wPrice);
                        this.TotalCost = HotelCheckInListData.Sum(x => x.wCost);
                        HotelChangeDateCheckInByBookingRoomIdResultData.wTotalAmount = this.TotalAmount;
                        HotelChangeDateCheckInByBookingRoomIdResultData.wTotalCost = this.TotalCost;
                        HotelChangeDateCheckInByBookingRoomIdResultData.wAmountChange = TotalAmount - PreviousAmount;
                        HotelChangeDateCheckInByBookingRoomIdResultData.wCostChange = TotalCost - PreviousCost;
                    } else {
                        if (__oldHotelCheckInRecordList != null && __oldHotelCheckInRecordList.Count > 0) {
                            GetHotelDailyCheckInRecordByRoombookingIdResult _resultAgency = __oldHotelCheckInRecordList.Find(x => x.wBookingDate == date);
                            if (_resultAgency != null) {
                                _resultAgency.wIncludeBreakfast = HotelChangeDateCheckInByBookingRoomIdResultData.wIncludeBreakfast == 'Y' ? 'Y' : 'N';
                                _resultAgency.wPrice = _resultAgency.wPrice;
                                _resultAgency.wCost = _resultAgency.wCost;
                                _resultAgency.wExtent = _resultAgency.wExtent;
                                HotelCheckInListData.Add(_resultAgency);
                            } else
                                CreateHotelCheckInListForAgencyHotel(date);
                        } else
                            CreateHotelCheckInListForAgencyHotel(date);

                        //計算變動總值、總成本
                        this.TotalAmount = HotelCheckInListData.Sum(x => x.wPrice);
                        this.TotalCost = HotelCheckInListData.Sum(x => x.wCost);
                        HotelChangeDateCheckInByBookingRoomIdResultData.wTotalAmount = this.TotalAmount;
                        HotelChangeDateCheckInByBookingRoomIdResultData.wTotalCost = this.TotalCost;
                        HotelChangeDateCheckInByBookingRoomIdResultData.wAmountChange = TotalAmount - PreviousAmount;
                        HotelChangeDateCheckInByBookingRoomIdResultData.wCostChange = TotalCost - PreviousCost;
                    }
                    date = date.AddDays(1);
                    dayOfStayCounter++;
                }

                if (tempRoomBooking?.wUseAgencyAllotment == 'Y' || (ParamIn.bData as GetHotelChangeCheckInListResult)?.UseAgencyAllotment == 'Y') {
                    if (wAction == "ECO" || wAction == "LC") {
                        if (HotelChangeDateCheckInByBookingRoomIdResultData.wAmountChange > 0) {
                            HotelChangeDateCheckInByBookingRoomIdResultData.wAmountChange = -1 * HotelChangeDateCheckInByBookingRoomIdResultData.wAmountChange;
                        }
                        if (HotelChangeDateCheckInByBookingRoomIdResultData.wCostChange > 0) {
                            HotelChangeDateCheckInByBookingRoomIdResultData.wCostChange = -1 * HotelChangeDateCheckInByBookingRoomIdResultData.wCostChange;
                        }
                    } else {
                        if (HotelChangeDateCheckInByBookingRoomIdResultData.wAmountChange < 0) {
                            HotelChangeDateCheckInByBookingRoomIdResultData.wAmountChange = -1 * HotelChangeDateCheckInByBookingRoomIdResultData.wAmountChange;
                        }
                        if (HotelChangeDateCheckInByBookingRoomIdResultData.wCostChange < 0) {
                            HotelChangeDateCheckInByBookingRoomIdResultData.wCostChange = -1 * HotelChangeDateCheckInByBookingRoomIdResultData.wCostChange;
                        }
                    }
                    this.TotalAmount = PreviousAmount + HotelChangeDateCheckInByBookingRoomIdResultData.wAmountChange ?? 0;
                    this.TotalCost = PreviousCost + HotelChangeDateCheckInByBookingRoomIdResultData.wCostChange ?? 0;
                    HotelChangeDateCheckInByBookingRoomIdResultData.wTotalCost = this.TotalCost;
                    HotelChangeDateCheckInByBookingRoomIdResultData.wTotalAmount = this.TotalAmount;
                }
                if (HotelChangeDateCheckInByBookingRoomIdResultData.wHotelRoomRid > 0) {
                    if (TotalAmount > 0) {
                        //HotelChangeDateCheckInByBookingRoomIdResultData.wTotalAmount = _totalAmount;
                        IsEnabledAmountCtrl = false;
                    } else {
                        IsEnabledAmountCtrl = true;
                        HotelCheckInListData.ToList().ForEach(x => x.wPrice = ((HotelChangeDateCheckInByBookingRoomIdResultData.wTotalAmount / DayOfStay) < 0 ? 0 : (HotelChangeDateCheckInByBookingRoomIdResultData.wTotalAmount / DayOfStay)));
                    }
                    //this.TotalCost = HotelCheckInListData?.Sum(x => x.wCost) ?? 0;
                }
                //HotelChangeDateCheckInByBookingRoomIdResultData.wAmountChange = HotelChangeDateCheckInByBookingRoomIdResultData.wTotalAmount - __previousAmount;
                //TotalAmount = HotelChangeDateCheckInByBookingRoomIdResultData.wTotalAmount;
            }
            __update = true;
            return true;
        }

        private void AmountRoomsAvailable() {
            if (flag) {
                GetRoomPriceDetails();
                LoadCheckInOldRecordData(HotelChangeDateCheckInByBookingRoomIdResultData.wRoomBookingRid);
                int dayOfStayCounter = 1;
                DateTime date = StartDate;
                HotelCheckInListData = new ObservableCollection<GetHotelDailyCheckInRecordByRoombookingIdResult>();
                while (dayOfStayCounter <= DayOfStay) {
                    if (HotelChangeDateCheckInByBookingRoomIdResultData.wHotelRoomRid > 0) {
                        if (__roomPricingDetails != null) {
                            GetRoomPricingDetailsByRoomIdAllotmentIdResult _roomDetails = __roomPricingDetails.Find(z => z.wDate == date);
                            if (_roomDetails != null) {
                                if (date >= HotelChangeDateCheckInByBookingRoomIdResultData.wStartDate && date < HotelChangeDateCheckInByBookingRoomIdResultData.wEndtDate && __oldHotelCheckInRecordList.Count > 0) {
                                    GetHotelDailyCheckInRecordByRoombookingIdResult _result = __oldHotelCheckInRecordList.Find(x => x.wBookingDate == date);
                                    if (_result == null) {
                                        ShowNoRoomMessage();
                                        __update = true;
                                        return;
                                    } else {
                                        HotelCheckInListData.Add(_result);
                                    }
                                } else if (IsUseExtraAllotment == 'Y' && HotelChangeDateCheckInByBookingRoomIdResultData.wUseUpAllotment != 'Y')
                                    CreateHotelCheckInList(_roomDetails, 'Y');
                                else if (HotelChangeDateCheckInByBookingRoomIdResultData.wUseUpAllotment == 'Y' && IsUseExtraAllotment == 'Y') {
                                    if (_roomDetails.wAllotmentQty < 1 || _roomDetails.wAllotmentQty <= (_roomDetails.wBookedQty - _roomDetails.wExtraQty)) {
                                        CreateHotelCheckInList(_roomDetails, 'Y');
                                    } else
                                        CreateHotelCheckInList(_roomDetails, 'N');
                                } else {
                                    if (_roomDetails.wAllotmentQty > 0 && _roomDetails.wAllotmentQty > (_roomDetails.wBookedQty - _roomDetails.wExtraQty))
                                        CreateHotelCheckInList(_roomDetails, 'N');
                                    else {
                                        ShowNoRoomMessage();
                                        __update = true;
                                        return;
                                    }
                                }
                            } else {
                                ShowNoRoomMessage();
                                __update = true;
                                return;
                            }
                        } else {
                            if (!string.IsNullOrEmpty(AllotmentGroup))
                                ShowNoRoomMessage();
                            __update = true;
                            return;
                        }
                    }
                    date = date.AddDays(1);
                    dayOfStayCounter++;
                }

                //計算變動總值、總成本
                this.TotalAmount = HotelCheckInListData.Sum(x => x.wPrice);
                this.TotalCost = HotelCheckInListData.Sum(x => x.wCost);
                HotelChangeDateCheckInByBookingRoomIdResultData.wTotalAmount = this.TotalAmount;
                HotelChangeDateCheckInByBookingRoomIdResultData.wTotalCost = this.TotalCost;
                HotelChangeDateCheckInByBookingRoomIdResultData.wAmountChange = TotalAmount - PreviousAmount;
                HotelChangeDateCheckInByBookingRoomIdResultData.wCostChange = TotalCost - PreviousCost;
            }
        }

        private void CalculateDayOfStay() {
            int totalDays = 0;
            if (StartDate != null && EndDate != null) {
                if (StartDate == EndDate) {
                    totalDays = 1;
                } else {
                    TimeSpan ts = EndDate - StartDate;
                    totalDays = (int)Math.Ceiling(ts.TotalDays);
                    if (ts.TotalDays < 1 && ts.TotalDays > 0)
                        totalDays = 1;
                    else
                        totalDays = (int)(ts.TotalDays);
                }
            }
            DayOfStay = (totalDays < 0 ? 0 : totalDays);

            int oldStayDays = 0;
            if (HotelChangeDateCheckInByBookingRoomIdResultData != null && HotelChangeDateCheckInByBookingRoomIdResultData.wStartDate != null
                && HotelChangeDateCheckInByBookingRoomIdResultData.wEndtDate != null) {
                if (HotelChangeDateCheckInByBookingRoomIdResultData.wStartDate == HotelChangeDateCheckInByBookingRoomIdResultData.wEndtDate) {
                    oldStayDays = 1;
                } else {
                    TimeSpan ts = HotelChangeDateCheckInByBookingRoomIdResultData.wEndtDate - HotelChangeDateCheckInByBookingRoomIdResultData.wStartDate;
                    oldStayDays = (int)Math.Ceiling(ts.TotalDays);
                    if (ts.TotalDays < 1 && ts.TotalDays > 0)
                        oldStayDays = 1;
                    else
                        oldStayDays = (int)(ts.TotalDays);
                }
            }
            DayOfStayChange = DayOfStay - oldStayDays;

            if (StartDate != null && EndDate != null && HotelChangeDateCheckInByBookingRoomIdResultData != null && HotelChangeDateCheckInByBookingRoomIdResultData.wStartDate != null
                && HotelChangeDateCheckInByBookingRoomIdResultData.wEndtDate != null) {
                if (StartDate == HotelChangeDateCheckInByBookingRoomIdResultData.wStartDate && EndDate == HotelChangeDateCheckInByBookingRoomIdResultData.wEndtDate) {
                    DateChange = string.Empty;
                } else if (StartDate > HotelChangeDateCheckInByBookingRoomIdResultData.wStartDate) {
                    DateChange = HotelChangeDateCheckInByBookingRoomIdResultData.wStartDate.ToShortDateString() + Lang.txtDateTo + StartDate.ToShortDateString();
                } else if (StartDate < HotelChangeDateCheckInByBookingRoomIdResultData.wStartDate) {
                    DateChange = StartDate.ToShortDateString() + Lang.txtDateTo + HotelChangeDateCheckInByBookingRoomIdResultData.wStartDate.ToShortDateString();
                } else if (EndDate < HotelChangeDateCheckInByBookingRoomIdResultData.wEndtDate) {
                    DateChange = EndDate.ToShortDateString() + Lang.txtDateTo + HotelChangeDateCheckInByBookingRoomIdResultData.wEndtDate.ToShortDateString();
                } else if (EndDate > HotelChangeDateCheckInByBookingRoomIdResultData.wEndtDate) {
                    DateChange = HotelChangeDateCheckInByBookingRoomIdResultData.wEndtDate.ToShortDateString() + Lang.txtDateTo + EndDate.ToShortDateString();
                }
            }
            if (wAction == "C") {
                DateChange = HotelChangeDateCheckInByBookingRoomIdResultData.wStartDate.ToShortDateString() + Lang.txtDateTo + HotelChangeDateCheckInByBookingRoomIdResultData.wEndtDate.ToShortDateString();
                DayOfStayChange = DayOfStay;
            } else if (wAction == "RF") {
                DayOfStay = 0;
                DayOfStayChange = (int)Math.Ceiling((EndDate - HotelChangeDateCheckInByBookingRoomIdResultData.wEndtDate).TotalDays);
            }
        }

        private decimal CalculateTotalAmount(ref GetRoomPricingDetailsByRoomIdAllotmentIdResult roomDetails) {
            if (HotelChangeDateCheckInByBookingRoomIdResultData.wIncludeBreakfast == 'Y') {
                TotalAmount += roomDetails.wBreakfastPrice;
                HotelChangeDateCheckInByBookingRoomIdResultData.wAmountChange = HotelChangeDateCheckInByBookingRoomIdResultData.wAmountChange + roomDetails.wBreakfastPrice;
                return (roomDetails.wRoomPrice + roomDetails.wBreakfastPrice);
            } else {
                return (roomDetails.wRoomPrice);
            }
        }

        private bool CheckRoomNumber() {
            try {
                //房号，酒店，时间不为空
                if (tempRoomBooking != null && !string.IsNullOrEmpty(tempRoomBooking.wRoomNo) && tempRoomBooking.wHotelRid > 0 && StartDate != null && EndDate != null) {
                    GetRoomNoRt _rt = new GetRoomNoRt() {
                        pFromDt = StartDate,
                        pToDt = EndDate,
                        pRoomNo = tempRoomBooking.wRoomNo,
                        pHotelRid = tempRoomBooking.wHotelRid,
                        pBookingRoomId = tempRoomBooking.RowID,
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

        private bool CompareChagneCheckInDateDtl() {
            if (HotelChangeDateCheckInByBookingRoomIdResultData == null)
                return false;

            if (HotelChangeDateCheckInByBookingRoomIdResultData.wRemark != _oldGetHotelChangeCheckInListResult.wRemark)
                return true;
            else if (HotelChangeDateCheckInByBookingRoomIdResultData.UseBlackCard != _oldGetHotelChangeCheckInListResult.UseBlackCard)
                return true;
            else if (HotelChangeDateCheckInByBookingRoomIdResultData.wOrderNo != _oldGetHotelChangeCheckInListResult.wOrderNo)
                return true;
            else if (_oldGetHotelChangeCheckInListResult.wIncludeBreakfast != (IsIncludeBreakFast ? 'Y' : 'N'))
                return true;
            else if (HotelChangeDateCheckInByBookingRoomIdResultData.wCashReceiptNo != _oldGetHotelChangeCheckInListResult.wCashReceiptNo)
                return true;

            return false;
        }

        private void CreateHotelCheckInList(GetRoomPricingDetailsByRoomIdAllotmentIdResult pRoomDetails, char pIsExtraRoom) {
            GetHotelDailyCheckInRecordByRoombookingIdResult _hotelCheckIn = new GetHotelDailyCheckInRecordByRoombookingIdResult() {
                wAgencyRoom = 'N',
                wAllotmentGroupRid = pRoomDetails.wAllotmentGroupRid,
                wAllotmentType = HotelChangeDateCheckInByBookingRoomIdResultData.wAllotmentName,
                wBookingDate = pRoomDetails.wDate,
                wHotelRid = HotelChangeDateCheckInByBookingRoomIdResultData.wHotelRid,
                wRoomRid = pRoomDetails.wRoomRid,
                wCurrCode = HotelChangeDateCheckInByBookingRoomIdResultData.wCurrCode,
                wRoomNo = HotelChangeDateCheckInByBookingRoomIdResultData.wRoomNo,
                //wUpdBy = LoginInfo.wUserRid,
                wUpdBy = base.UpdateUserRid ?? 0,
                wDismiss = 'N',
                wExtent = wAction == "EX" ? 'Y' : 'N',//只有选中“续房”才是Y，其它情况都不是
                wStatus = 'A',
                wIncludeBreakfast = HotelChangeDateCheckInByBookingRoomIdResultData.wIncludeBreakfast == 'Y' ? 'Y' : 'N',
                wExtraRoom = pIsExtraRoom,
                wCrtDt = RollsMary.Share.Utils.Now,
                wCName = LoginInfo.wUserId
            };
            _hotelCheckIn.wPrice = CalculateTotalAmount(ref pRoomDetails);
            _hotelCheckIn.wCost = pRoomDetails.wRoomCost;
            HotelCheckInListData.Add(_hotelCheckIn);
        }

        private void CreateHotelCheckInListForAgencyHotel(DateTime date) {
            GetHotelDailyCheckInRecordByRoombookingIdResult _hotelCheckIn = new GetHotelDailyCheckInRecordByRoombookingIdResult() {
                wAgencyRoom = 'Y',
                wAllotmentGroupRid = -1,
                wBookingDate = date,
                wHotelRid = HotelChangeDateCheckInByBookingRoomIdResultData.wHotelRid,
                wRoomRid = -1,
                wCurrCode = HotelChangeDateCheckInByBookingRoomIdResultData.wCurrCode,
                wRoomNo = HotelChangeDateCheckInByBookingRoomIdResultData.wRoomNo,
                //wUpdBy = LoginInfo.wUserRid,
                wUpdBy = base.UpdateUserRid ?? 0,
                wDismiss = 'N',
                wExtent = wAction == "EX" ? 'Y' : 'N',  //只有选中“续房”才是Y，其它情况都不是
                wStatus = 'A',
                wPrice = 0,
                wCost = 0,
                wIncludeBreakfast = HotelChangeDateCheckInByBookingRoomIdResultData.wIncludeBreakfast == 'Y' ? 'Y' : 'N',
                wExtraRoom = 'N',
                wCrtDt = RollsMary.Share.Utils.Now,
                wCName = LoginInfo.wUserId
            };
            HotelCheckInListData.Add(_hotelCheckIn);
        }

        private void EnableAllotment() {
            if (HotelChangeDateCheckInByBookingRoomIdResultData != null)
                if (HotelChangeDateCheckInByBookingRoomIdResultData.wHotelRoomRid > 0) {
                    AllotmentGroup = HotelChangeDateCheckInByBookingRoomIdResultData.wAllotmentRid.ToString();
                    if (wAction == "EX" || wAction == "ECI")
                        IsEnabledAllotment = true;
                    else
                        IsEnabledAllotment = false;
                }
        }

        private void EnableDisableDatePicker() {
            EnableAllotment();
            __update = false;
            NewEndStartDate = NewEndEndDate = NewStartStartDate = NewStartEndDate = null;
            __update = true;
            switch (wAction) {
                case "LC":
                    IsEnabled = ParamIn.bActionType.Equals(ActionType.INSERT) ? true : false;
                    IsEnableControl = false;
                    NewStartStartDate = StartDate.AddDays(1);
                    NewEndStartDate = EndDate.AddDays(-1);
                    break;

                case "ECI":
                    IsEnabled = ParamIn.bActionType.Equals(ActionType.INSERT) ? true : false;
                    IsEnableControl = false;
                    NewEndStartDate = HotelChangeDateCheckInByBookingRoomIdResultData.wStartDate;
                    break;

                case "ECO":
                    IsEnabled = false;
                    IsEnableControl = ParamIn.bActionType.Equals(ActionType.INSERT) ? true : false;
                    NewEndStartDate = StartDate.AddDays(1);
                    NewEndEndDate = EndDate.AddDays(-1);
                    break;

                case "EX":
                    IsEnabled = false;
                    IsEnableControl = ParamIn.bActionType.Equals(ActionType.INSERT) ? true : false;
                    NewEndStartDate = EndDate.AddDays(1);
                    break;

                default:
                    IsEnabled = false;
                    IsEnableControl = false;
                    break;
            }
        }

        private SetBookingResult GetBookingResultRecord() {
            SetBookingResult _setBookingResult = new SetBookingResult();

            _setBookingResult.RowID = HotelChangeDateCheckInByBookingRoomIdResultData.wBookingRid;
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
            _setBookingResult.wCancelBy = (long)LoginInfo.wUserRid;
            //_setBookingResult.wUpdBy = (long)LoginInfo.wUserRid;
            _setBookingResult.wUpdBy = base.UpdateUserRid ?? 0;
            _setBookingResult.wDepositAmt = UcStrCounterAndAccountVM.wDepositAmt;
            _setBookingResult.wDebitDt = HotelChangeDateCheckInByBookingRoomIdResultData.wDebitDate.GetValueOrDefault();
            _setBookingResult.wBookingType = "CHANGEHOTEL";
            if (tempRoomBooking != null) {
                _setBookingResult.wUpdDt = tempRoomBooking.wUpdDt;
                _setBookingResult.wCrtDt = tempRoomBooking.wCrtDt;
                _setBookingResult.wCrtBy = base.UpdateUserRid ?? 0;
                _setBookingResult.wRefNo = string.Format("{0}-{1}", tempRoomBooking.wRefNo, wAction);

                _setBookingResult.wGUID = tempRoomBooking.GUID ?? Guid.NewGuid();
            }

            _setBookingResult.wDeptFollwedCd = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wDeptFollwedCd) ? string.Empty : UcStrCounterAndAccountVM.wDeptFollwedCd;
            _setBookingResult.wStaffTelephone = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wStaffTelephone) ? string.Empty : UcStrCounterAndAccountVM.wStaffTelephone;
            _setBookingResult.wStaffFollwedRid = UcStrCounterAndAccountVM.wStaffFollwedRid > 0 ? UcStrCounterAndAccountVM.wStaffFollwedRid : -1;
            _setBookingResult.wAsstBookerEmail = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wAsstBookerEmail) ? string.Empty : UcStrCounterAndAccountVM.wAsstBookerEmail;
            _setBookingResult.wOwnerAuthTelephone = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wOwnerAuthTelephone) ? string.Empty : UcStrCounterAndAccountVM.wOwnerAuthTelephone;
            _setBookingResult.wOtherReason = string.Empty;
            _setBookingResult.wGiftReasonCd = SelectedGiftReasonCd;
            _setBookingResult.wUpdDt = RollsMary.Share.Utils.Now;
            _setBookingResult.wCoordinator = UcStrCounterAndAccountVM.wCoordinator;
            _setBookingResult.wIsUser = UcStrCounterAndAccountVM.IsUser ? 'Y' : 'N';
            _setBookingResult.wUser = UcStrCounterAndAccountVM.wUser;

            return _setBookingResult;
        }

        private void GetRoomPriceDetails() {
            if (HotelChangeDateCheckInByBookingRoomIdResultData.wHotelRoomRid > 0) {
                __roomPricingDetails = new List<GetRoomPricingDetailsByRoomIdAllotmentIdResult>();
                GetRoomPricingDetailsByRoomIdAllotmentIdRt _req = new GetRoomPricingDetailsByRoomIdAllotmentIdRt() {
                    pwRoomRid = HotelChangeDateCheckInByBookingRoomIdResultData.wHotelRoomRid,
                    pwAllotmentGroupId = __RoomAllotmentRp.wLst.Where(x => x.RowID.ToString() == AllotmentGroup).Select(s => s.RowID).FirstOrDefault(),
                    pwStartDate = StartDate,
                    pwEndDate = EndDate,
                    bIp = LoginInfo.wCurrentIp
                };
                GetRoomPricingDetailsByRoomIdAllotmentIdRp _response = __repository.GetRoomPricingDetailsByRoomIdAllotmentId(_req);
                if (_response.wRecordCount > 0) {
                    __roomPricingDetails = _response.wLst.ToList();
                    HotelChangeDateCheckInByBookingRoomIdResultData.wTotalAmount = 0;
                    HotelChangeDateCheckInByBookingRoomIdResultData.wTotalCost = 0;
                }
            }
        }

        private bool IsHandlingFeeExisted(long pExpenseType = 0, long pExpenseSubType = 0) {
            try {
                long? _bookingRid = HotelChangeDateCheckInByBookingRoomIdResultData.wRoomBookingRid;

                if (_bookingRid > 0 || _bookingRid != null) {
                    GetRoomExpensesByRoomBookingIdRp _rp = __repository.GetRoomExpensesByRoomBookingId(new GetRoomExpensesByRoomBookingIdRt() { pwBookingId = (long)_bookingRid, bLangCd = LoginInfo.wUsrSysLang, bPageNum = 1, bPageSize = Int32.MaxValue, bIp = LoginInfo.wCurrentIp });

                    if (_rp.msg.Equals("OK") && _rp.wRecordCount > 0) {
                        return _rp.wLst.ToList().Where(obj => obj.wExpenseType == pExpenseType && obj.wExpenseSubtype == pExpenseSubType && obj.wBookingStatus == "C").Any();
                    }
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
            return false;
        }

        private void LoadCheckInOldRecordData(long eBookingRoomId) {
            GetHotelDailyCheckInRecordByRoombookingIdRt _req = new GetHotelDailyCheckInRecordByRoombookingIdRt() {
                pBookingRoomRId = eBookingRoomId,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };
            GetHotelDailyCheckInRecordByRoombookingIdRp _resp = __repository.GetHotelDailyCheckInRecordByRoombookingId(_req);
            __oldHotelCheckInRecordList = _resp.wLst.ToList();
        }

        private async Task LoadUcStrCounterAndAccountVM() {
            if (HotelChangeDateCheckInByBookingRoomIdResultData != null) {
                UcStrCounterAndAccountVM.IsEditMode = true;

                UcStrCounterAndAccountVM.UcAgentVM.IncludeTerminate = "Y";
                UcStrCounterAndAccountVM.UcAgentVM1.IncludeTerminate = "Y";
                await UcStrCounterAndAccountVM.SetServiceCounterAndAccount(HotelChangeDateCheckInByBookingRoomIdResultData.wDebitCounterRid,
                    HotelChangeDateCheckInByBookingRoomIdResultData.wReqCounterRid,
              HotelChangeDateCheckInByBookingRoomIdResultData.wReqAgentCodeIn, HotelChangeDateCheckInByBookingRoomIdResultData.wDebitAgentCodeIn,
              HotelChangeDateCheckInByBookingRoomIdResultData.wAsstBooker, HotelChangeDateCheckInByBookingRoomIdResultData.wAssBookerTel,
              HotelChangeDateCheckInByBookingRoomIdResultData.wReqCustomerRid, HotelChangeDateCheckInByBookingRoomIdResultData.wReqDepartment,
              HotelChangeDateCheckInByBookingRoomIdResultData.wReqUserRid,
              HotelChangeDateCheckInByBookingRoomIdResultData.wDebitCustomerRid, HotelChangeDateCheckInByBookingRoomIdResultData.wApprovalAgentCodeIn,
              HotelChangeDateCheckInByBookingRoomIdResultData.wCoordinator, HotelChangeDateCheckInByBookingRoomIdResultData.wIsUser,
              HotelChangeDateCheckInByBookingRoomIdResultData.wUser,
              HotelChangeDateCheckInByBookingRoomIdResultData.wAsstBookerEmail, HotelChangeDateCheckInByBookingRoomIdResultData.wDeptFollwedCd,
              HotelChangeDateCheckInByBookingRoomIdResultData.wStaffFollwedRid, HotelChangeDateCheckInByBookingRoomIdResultData.wStaffTelephone,
              HotelChangeDateCheckInByBookingRoomIdResultData.wOwnerAuthTelephone, 0
              );

                UcStrCounterAndAccountVM.UcAgentVM.IncludeTerminate = string.Empty;
                UcStrCounterAndAccountVM.UcAgentVM1.IncludeTerminate = string.Empty;
                UcStrCounterAndAccountVM.wClientRequested = HotelChangeDateCheckInByBookingRoomIdResultData.wReqCustomerRid.ToString();
                UcStrCounterAndAccountVM.wDebitClientAccount = HotelChangeDateCheckInByBookingRoomIdResultData.wDebitCustomerRid.ToString();
                UcStrCounterAndAccountVM.wStaffRequested = HotelChangeDateCheckInByBookingRoomIdResultData.wReqUserRid.ToString();
                /*
                if (!string.IsNullOrEmpty(HotelChangeDateCheckInByBookingRoomIdResultData.wReqAgentCodeIn)) {
                    var response = __repository.GetAgentAuthList_ByAgentCodeInForPassenger(new GetAgentAuthList_ByAgentCodeInForPassengerRt() { pAgentCodeIn = HotelChangeDateCheckInByBookingRoomIdResultData.wReqAgentCodeIn, pwType = "", pwStatus = 'A', bLangCd = LoginInfo.wUsrSysLang });
                    if (response.msg.Equals("OK") && response.wLst?.Any() == true) {
                        UcStrCounterAndAccountVM.UcAgentVM.wAgentCode = response.wLst[0].wAgentCode;
                        UcStrCounterAndAccountVM.UcAgentVM.wAgentCName = response.wLst[0].ChName;
                        UcStrCounterAndAccountVM.UcAgentVM.OnGetAgentCommand(UcStrCounterAndAccountVM.UcAgentVM.wAgentCode);
                    }
                }

                if (!string.IsNullOrEmpty(HotelChangeDateCheckInByBookingRoomIdResultData.wDebitAgentCodeIn)) {
                    var response = __repository.GetAgentAuthList_ByAgentCodeInForPassenger(new GetAgentAuthList_ByAgentCodeInForPassengerRt() { pAgentCodeIn = HotelChangeDateCheckInByBookingRoomIdResultData.wDebitAgentCodeIn, pwType = "", pwStatus = 'A', bLangCd = LoginInfo.wUsrSysLang });
                    if (response.msg.Equals("OK") && response.wLst?.Any() == true) {
                        UcStrCounterAndAccountVM.UcAgentVM1.wAgentCode = response.wLst[0].wAgentCode;
                        UcStrCounterAndAccountVM.UcAgentVM1.wAgentCName = response.wLst[0].ChName;
                    }
                }

                if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wClientRequested)) {
                    var response = __repository.GetAgentAuthList_ByAgentCodeInForPassenger(new GetAgentAuthList_ByAgentCodeInForPassengerRt() { pAgentCodeIn = UcStrCounterAndAccountVM.wClientRequested, pwType = "", pwStatus = 'A', bLangCd = LoginInfo.wUsrSysLang });
                    if (response.msg.Equals("OK") && response.wLst?.Any() == true) {
                        UcStrCounterAndAccountVM.cmbClientText = response.wLst[0].wCName;
                        UcStrCounterAndAccountVM.wClientRequestedName = response.wLst[0].wCName;
                    }
                }

                if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wDebitClientAccount)) {
                    var response = __repository.GetAgentAuthList_ByAgentCodeInForPassenger(new GetAgentAuthList_ByAgentCodeInForPassengerRt() { pAgentCodeIn = UcStrCounterAndAccountVM.wDebitClientAccount, pwType = "", pwStatus = 'A', bLangCd = LoginInfo.wUsrSysLang });
                    if (response.msg.Equals("OK") && response.wLst?.Any() == true) {
                        UcStrCounterAndAccountVM.wDebitClientAccountName = response.wLst[0].wCName;
                        UcStrCounterAndAccountVM.cmbDebitClientText = response.wLst[0].wCName;
                    }
                }

                if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wStaffRequested)) {
                    var response = __repository.GetMUsr_ById(new GetMUsr_ByIdRt() { pRowId = Convert.ToInt64(UcStrCounterAndAccountVM.wStaffRequested), bLangCd = LoginInfo.wUsrSysLang });
                    if (response.msg.Equals("OK") && response.wLst?.Any() == true) {
                        UcStrCounterAndAccountVM.cmbStaffReqText = response.wLst[0].wCName;
                        UcStrCounterAndAccountVM.wStaffRequestedName = response.wLst[0].wCName;
                    }
                }
                */
                UcStrCounterAndAccountVM.wAssistantBookerPhn = HotelChangeDateCheckInByBookingRoomIdResultData.wAssBookerTel;

                //Lock  the control fields:
                UcStrCounterAndAccountVM.IsDebitServiceCounterEnable = false; //Debit Service Counter
                UcStrCounterAndAccountVM.IsAccReqEnable = false; //Account Requested
                UcStrCounterAndAccountVM.IsClientReqEnable = false; //Requested Agent
                UcStrCounterAndAccountVM.IsAccReqEnable = false; //Requested Account
                UcStrCounterAndAccountVM.UcAgentVM.wIsEnabled = false; //Requested Account
                UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = false; //Debit Account
                UcStrCounterAndAccountVM.IsDebitClientEnable = false; //Debit Agent

                UcStrCounterAndAccountVM.IsReqServiceCounterEnable = true; //Service Counter Requested
                UcStrCounterAndAccountVM.IsAsstBookerEnable = true; //Assistant Booker
                UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true; //Assistant Booker Phone
                UcStrCounterAndAccountVM.IsDeptReqEnable = true; //Department Requested
                UcStrCounterAndAccountVM.IsStaffReqEnable = true; //Staff Requested
            }
        }

        private void OpenAddionalExpense() {
            ModelBase _param = new ModelBase() { bData = __additionalExpensesDetails, bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
            _param.bPageActionType = "AdditionalExpenseDetails";
            _param.bRowID = (ParamIn.bData as GetRoomBookingDetailsResult).wBookingRid;
            _param.bMsg = "Room";
            CreatePopup(typeof(AdditionalExpensesInfoDtlView), "AdditionalExpensesInfoDtlView", _param, true, ActionType.INSERT, true, false);
            if (!string.IsNullOrEmpty(_param.bGuid)) {
                __chargeGuid = _param.bGuid;
            }
        }

        private bool ShowNoRoomMessage() {
            if (ParamIn.bActionType == ActionType.UPDATE) {
                return true;
            } else {
                ShowMessage(DialogType.Information, Lang.global_NoRoomsAvailableMsg);
                return false;
            }
        }
        #endregion PRIVATE FUNCTIONS
    }
}