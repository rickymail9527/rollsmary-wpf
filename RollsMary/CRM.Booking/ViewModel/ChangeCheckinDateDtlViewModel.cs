using CRM.Booking.BookingService;
using CRM.Booking.Service;
using CRM.Booking.View;
using CRM.Booking.View.UserControls;
using CRM.Booking.ViewModel.UserControls;
using CRM.Share.Global.Constants;
using CRM.Share.Global.OptionLst;
using CRM.Share.Model;
using CRM.Share.View.Popup;
using CRM.Share.ViewModel.UserControls;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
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
                __ucStrCounterAndAccountVM.Cleanup();
            }

            if (__hotelChangeResult != null) {
                __hotelChangeResult.PropertyChanged -= HotelChangeResult_PropertyChanged;
            }

            if (__ucCashTransferVM != null) {
                __ucCashTransferVM.Cleanup();
                __ucCashTransferVM = null;
            }

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ChangeCheckinDateDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region PRIVATE VARIABLES
        private bool __isLoaded = false;

        private bool __update;

        private string __chargeGuid;
        private string __nonceGuid = Guid.NewGuid().ToString();

        private IBookingRepository __repository;

        // For SMS Keep Org Data Set - Checking
        private GetBookingRoomByBookingRidResult __oldBookingRoomResult = new GetBookingRoomByBookingRidResult();
        private GetHotelChangeDateCheckInByBookingRoomIdResult __oldHotelChangeResult = new GetHotelChangeDateCheckInByBookingRoomIdResult();
        private List<GetHotelDailyCheckInRecordByRoombookingIdResult> __oldHotelCheckInLst = new List<GetHotelDailyCheckInRecordByRoombookingIdResult>();

        // 保存外館酒店更改記錄（金額、成本），重複選擇可以保持記錄
        private List<GetHotelCheckInLstByHotelChangeRidResult> __newHotelCheckInLst = new List<GetHotelCheckInLstByHotelChangeRidResult>();
        #endregion

        #region PROPERTY
        private UcStrCounterAndAccountViewModel __ucStrCounterAndAccountVM;
        public UcStrCounterAndAccountViewModel UcStrCounterAndAccountVM {
            get { return __ucStrCounterAndAccountVM ?? (__ucStrCounterAndAccountVM = new UcStrCounterAndAccountViewModel(Visibility.Visible, false, false)); }
        }

        private UcCashTransferViewModel __ucCashTransferVM;
        public UcCashTransferViewModel UcCashTransferVM {
            get {
                //Load when using control
                if (__ucCashTransferVM == null) {
                    __ucCashTransferVM = new UcCashTransferViewModel();
                    __ucCashTransferVM.AddCashTransferCmd = new RelayCommand(AddCashTransfer);
                    __ucCashTransferVM.EditCashTransferCmd = new RelayCommand<object>(EditCashTransfer);
                }

                return __ucCashTransferVM;
            }
        }

        // 房間預訂更改入住日期類型
        private ObservableCollection<Option> __hotelBookingActionLst;
        public ObservableCollection<Option> HotelBookingActionLst {
            get { return __hotelBookingActionLst; }
            set { Set(() => HotelBookingActionLst, ref __hotelBookingActionLst, value); }
        }

        // 配額名稱
        private ObservableCollection<Option> __allotmentRoomLst;
        public ObservableCollection<Option> AllotmentRoomLst {
            get { return __allotmentRoomLst; }
            set { Set(() => AllotmentRoomLst, ref __allotmentRoomLst, value); }
        }

        // 送客原因
        private ObservableCollection<Option> __giftReasonLst;
        public ObservableCollection<Option> GiftReasonLst {
            get { return __giftReasonLst; }
            set { Set(() => GiftReasonLst, ref __giftReasonLst, value); }
        }

        // 取鑰匙方式
        private ObservableCollection<Option> __keyMethodLst;
        public ObservableCollection<Option> KeyMethodLst {
            get { return __keyMethodLst; }
            set { Set(() => KeyMethodLst, ref __keyMethodLst, value); }
        }

        // 付款方式
        private ObservableCollection<Option> __paymentMethodLst;
        public ObservableCollection<Option> PaymentMethodLst {
            get { return __paymentMethodLst; }
            set { Set(() => PaymentMethodLst, ref __paymentMethodLst, value); }
        }

        // 更改入住記錄
        private GetHotelChangeDateCheckInByBookingRoomIdResult __hotelChangeResult;
        public GetHotelChangeDateCheckInByBookingRoomIdResult HotelChangeResult {
            get { return __hotelChangeResult; }
            set {
                if (__hotelChangeResult != null)
                    __hotelChangeResult.PropertyChanged -= HotelChangeResult_PropertyChanged;

                if (value != null) {
                    value.PropertyChanged -= HotelChangeResult_PropertyChanged;
                    value.PropertyChanged += HotelChangeResult_PropertyChanged;
                }

                Set(() => HotelChangeResult, ref __hotelChangeResult, value);
            }
        }

        // 入住記錄
        private ObservableCollection<GetHotelCheckInLstByHotelChangeRidResult> __hotelCheckInLst;
        public ObservableCollection<GetHotelCheckInLstByHotelChangeRidResult> HotelCheckInLst {
            get { return __hotelCheckInLst; }
            set {
                if (Set(() => HotelCheckInLst, ref __hotelCheckInLst, value) && value != null) {
                    value.CollectionChanged += (sender, e) => {
                        switch (e.Action) {
                            case NotifyCollectionChangedAction.Add:
                                foreach (var item in e.NewItems) {
                                    var newResult = item as GetHotelCheckInLstByHotelChangeRidResult;
                                    var oldResult = __newHotelCheckInLst.FirstOrDefault(x => x.wBookingDate.Date == newResult.wBookingDate.Date);
                                    if (oldResult != null) {
                                        newResult.wPrice = oldResult.wPrice;
                                        newResult.wCost = oldResult.wCost;
                                        newResult.wBreakfastPrice = oldResult.wBreakfastPrice;
                                        newResult.wExtraBedPrice = oldResult.wExtraBedPrice;
                                        newResult.wExtraBed = oldResult.wExtraBed;

                                        __newHotelCheckInLst.Remove(oldResult);
                                    }

                                    if (string.IsNullOrWhiteSpace(newResult.wHotelName) && newResult.wHotelRid == __oldBookingRoomResult?.wHotelRid)
                                        newResult.wHotelName = __oldBookingRoomResult.wHotelName;

                                    if (string.IsNullOrWhiteSpace(newResult.WRoomName) && newResult.wRoomRid == __oldBookingRoomResult?.wHotelRoomRid)
                                        newResult.WRoomName = __oldBookingRoomResult.wHotelRoomName;

                                    // 保存外館酒店更改記錄（金額、成本），重複選擇可以保持記錄
                                    if (newResult.wAgencyRoom == 'Y' || UseExtraAllotment)
                                        __newHotelCheckInLst.Add(newResult);
                                }
                                break;
                            default:
                                break;
                        }
                    };
                }
            }
        }

        // Check入住記錄，對HotelCheckInLst重新賦值
        private ObservableCollection<GetHotelDailyCheckInRecordByRoombookingIdResult> __hotelCheckInLstData;
        private ObservableCollection<GetHotelDailyCheckInRecordByRoombookingIdResult> HotelCheckInLstData {
            get { return __hotelCheckInLstData; }
            set {
                Set(() => HotelCheckInLstData, ref __hotelCheckInLstData, value);
                this.HotelCheckInLst = new ObservableCollection<GetHotelCheckInLstByHotelChangeRidResult>();

                if (__hotelCheckInLstData != null) {
                    __hotelCheckInLstData.CollectionChanged += (sender, e) => {
                        switch (e.Action) {
                            case NotifyCollectionChangedAction.Add:
                                foreach (var item in e.NewItems) {
                                    var result = new GetHotelCheckInLstByHotelChangeRidResult();
                                    Utils.CopyClassProperties(item, ref result);
                                    result.wOldRecord = result.RowID > 0 ? true : false;
                                    this.HotelCheckInLst.Add(result);

                                    // 當執行HotelCheckInLst.Add，會觸發HotelCheckInLst.CollectionChanged事件
                                    // 事件中NotifyCollectionChangedAction.Add，更新result的wPrice、wCost
                                    // 以下代碼是把result得到的值同步回item，保證item和result的wPrice、wCost一致
                                    var newResult = item as GetHotelDailyCheckInRecordByRoombookingIdResult;
                                    newResult.wPrice = result.wPrice;
                                    newResult.wCost = result.wCost;
                                    newResult.wBreakfastPrice = result.wBreakfastPrice;
                                    newResult.wExtraBedPrice = result.wExtraBedPrice;
                                    newResult.wExtraBed = result.wExtraBed;
                                }
                                break;

                            default:
                                break;
                        }
                    };
                }
            }
        }

        // 外館房
        private bool __useAgencyAllotment;
        public bool UseAgencyAllotment {
            get { return __useAgencyAllotment; }
            set { Set(() => UseAgencyAllotment, ref __useAgencyAllotment, value); }
        }

        // 房间预订更期前 总值（變動前總值）
        private decimal __previousAmount;
        public decimal PreviousAmount {
            get { return __previousAmount; }
            set { Set(() => PreviousAmount, ref __previousAmount, value); }
        }

        // 房间预订更期前 总成本（變動前總成本）
        private decimal __previousCost;
        public decimal PreviousCost {
            get { return __previousCost; }
            set { Set(() => PreviousCost, ref __previousCost, value); }
        }

        // 房间预订更期后 总值（變動后總值）
        public decimal __totalAmount;
        public decimal TotalAmount {
            get { return __totalAmount; }
            set { Set(() => TotalAmount, ref __totalAmount, value); }
        }

        // 房间预订更期后 总成本（變動后總成本）
        private decimal __totalCost;
        public decimal TotalCost {
            get { return __totalCost; }
            set { Set(() => TotalCost, ref __totalCost, value); }
        }

        // 配額名稱
        public string __allotmentGroup;
        public string AllotmentGroup {
            get { return __allotmentGroup; }
            set { Set(() => AllotmentGroup, ref __allotmentGroup, value); }
        }

        // 更改入住日期類型
        public string __wAction;
        public string wAction {
            get { return __wAction; }
            set {
                Set(() => wAction, ref __wAction, value);
                if (__update) {
                    //更改類型 切換的時候,StartDate,EndDate順序不一樣，計算房間配額就不一樣 ???
                    if (value == "EX" || value == "ECO") {
                        IsInitState = true;
                        NewCheckInDate = HotelChangeResult.wStartDate;
                        NewCheckOutDate = HotelChangeResult.wEndtDate;
                        IsInitState = false;
                    } else {
                        IsInitState = true;
                        NewCheckOutDate = HotelChangeResult.wEndtDate;
                        NewCheckInDate = HotelChangeResult.wStartDate;
                        IsInitState = false;
                    }

                    // 更新日期選擇範圍、IsEnabled
                    UpdateDatePicker();
                }

                CalculateAmount();
                //Load 入住日期變動,退房日期變動
                UpdateDateChange();
            }
        }

        // 更改入住日期
        public DateTime __newCheckInDate;
        public DateTime NewCheckInDate {
            get { return __newCheckInDate; }
            set {
                Set(() => NewCheckInDate, ref __newCheckInDate, value);
                if (__update) {
                    if ((wAction == "ECI" && NewCheckInDate < HotelChangeResult.wNewStartDate) ||
                        (wAction == "LC" && NewCheckInDate > HotelChangeResult.wNewStartDate && NewCheckInDate < HotelChangeResult.wNewEndDate) ||
                        (IsInitState && NewCheckInDate <= NewCheckOutDate)) {
                        //AmountCalculations();
                        CalculateDayOfStay();
                        //Load 入住日期變動,退房日期變動
                        UpdateDateChange();
                    } else if (IsInitState) {
                        DayOfStay = 0;
                        //Load 入住日期變動,退房日期變動
                        UpdateDateChange();
                    } else {
                        ShowMessage(DialogType.Caution, Lang.txtMsgEditCheckInDate);
                    }
                }
            }
        }

        public DateTime __newCheckOutDate;
        public DateTime NewCheckOutDate {
            get { return __newCheckOutDate; }
            set {
                Set(() => NewCheckOutDate, ref __newCheckOutDate, value);
                if (__update) {
                    if ((wAction == "EX" && NewCheckOutDate > HotelChangeResult.wNewEndDate) ||
                        (IsInitState && NewCheckInDate <= NewCheckOutDate)) {
                        //AmountCalculations();
                        CalculateDayOfStay();
                        //Load 入住日期變動,退房日期變動
                        UpdateDateChange();
                    } else if (IsInitState) {
                        DayOfStay = 0;
                        //Load 入住日期變動,退房日期變動
                        UpdateDateChange();
                    } else {
                        DayOfStay = 0;
                        //Load 入住日期變動,退房日期變動
                        UpdateDateChange();
                    }
                }
            }
        }

        // 更改入住日期可選擇範圍（開始）
        public DateTime? __newStartStartDate;
        public DateTime? NewCheckInStartDate {
            get { return __newStartStartDate; }
            set { Set(() => NewCheckInStartDate, ref __newStartStartDate, value); }
        }

        // 更改入住日期可選擇範圍（結束）
        public DateTime? __newEndStartDate;
        public DateTime? NewCheckInEndDate {
            get { return __newEndStartDate; }
            set { Set(() => NewCheckInEndDate, ref __newEndStartDate, value); }
        }

        // 更改退房日期可選擇範圍（開始）
        public DateTime? __newCheckOutStartDate;
        public DateTime? NewCheckOutStartDate {
            get { return __newCheckOutStartDate; }
            set { Set(() => NewCheckOutStartDate, ref __newCheckOutStartDate, value); }
        }

        // 更改退房日期可選擇範圍（開始）
        public DateTime? __newCheckOutEndDate;
        public DateTime? NewCheckOutEndDate {
            get { return __newCheckOutEndDate; }
            set { Set(() => NewCheckOutEndDate, ref __newCheckOutEndDate, value); }
        }

        // 入住日期變動
        public DateTime __checkInDateChange;
        public DateTime CheckInDateChange {
            get { return __checkInDateChange; }
            set { Set(() => CheckInDateChange, ref __checkInDateChange, value); }
        }

        // 退房日期變動
        public DateTime __checkOutDateChange;
        public DateTime CheckOutDateChange {
            get { return __checkOutDateChange; }
            set { Set(() => CheckOutDateChange, ref __checkOutDateChange, value); }
        }

        // 更改后入住天數
        public int __dayOfStay;
        public int DayOfStay {
            get { return __dayOfStay; }
            set {
                Set(() => DayOfStay, ref __dayOfStay, value);
                if (value >= 0)
                    CalculateAmount();
            }
        }

        // 變動入住天數
        public int __dayOfStayChange;
        public int DayOfStayChange {
            get { return __dayOfStayChange; }
            set { Set(() => DayOfStayChange, ref __dayOfStayChange, value); }
        }

        // 日期修改範圍：字符串  yyyy-MM-dd到yyyy-MM-dd
        private string __dateChange;
        public string DateChange {
            get { return __dateChange; }
            set { Set(() => DateChange, ref __dateChange, value); }
        }

        // 送客原因
        private string _selectedGiftReasonCd = string.Empty;
        public string SelectedGiftReasonCd {
            get { return _selectedGiftReasonCd; }
            set { Set(() => SelectedGiftReasonCd, ref _selectedGiftReasonCd, value); }
        }

        // 是否包含早餐
        public bool __isIncludeBreakFast;
        public bool IsIncludeBreakFast {
            get { return __isIncludeBreakFast; }
            set {
                Set(() => IsIncludeBreakFast, ref __isIncludeBreakFast, value);
                if (__update) {
                    HotelChangeResult.wIncludeBreakfast = IsIncludeBreakFast ? 'Y' : 'N';

                    // Update時，勾先早餐，不重新計算
                    if (ParamIn.bActionType == ActionType.INSERT)
                        CalculateAmount();
                }
            }
        }

        // 使用額外房
        public bool __useExtraAllotment;
        public bool UseExtraAllotment {
            get { return __useExtraAllotment; }
            set {
                Set(() => UseExtraAllotment, ref __useExtraAllotment, value);

                HotelChangeResult.wUseExtraAllotment = UseExtraAllotment ? 'Y' : 'N';
                if (UseExtraAllotment) {
                    //AmountCalculations();
                    if (HotelChangeResult != null) {
                        HotelChangeResult.wUseUpAllotment = 'N';
                        IsUseUpAllotment = 'N';
                    }
                }
                CalculateAmount();
                //AmountRoomsAvailable();
                RaisePropertyChanged("IsUseUpAllotmentVisible");
                RaisePropertyChanged("IsUseExtraAllotmentVisible");
            }
        }

        // 用盡房額
        public char __isUseUpAllotment;
        public char IsUseUpAllotment {
            get { return __isUseUpAllotment; }
            set {
                Set(() => IsUseUpAllotment, ref __isUseUpAllotment, value);

                HotelChangeResult.wUseUpAllotment = IsUseUpAllotment;
                AmountRoomsAvailable();
            }
        }

        // 金額、成本變動Enabled
        public bool __isAmountEnabled;
        public bool IsAmountEnabled {
            get { return __isAmountEnabled; }
            set { Set(() => IsAmountEnabled, ref __isAmountEnabled, value); }
        }

        //房间预订 使用外管酒店 则不显示
        public bool __isUseExtraAllotmentVisible;
        public bool IsUseExtraAllotmentVisible {
            get { return __isUseExtraAllotmentVisible; }
            set { Set(() => IsUseExtraAllotmentVisible, ref __isUseExtraAllotmentVisible, value); }
        }

        // 揀佐額外房，顯示“用盡房額”
        public bool IsUseUpAllotmentVisible => UseExtraAllotment;

        // 更改入住日期Enabled
        public bool __isNewCheckInDateEnabled;
        public bool IsNewCheckInDateEnabled {
            get { return __isNewCheckInDateEnabled; }
            set { Set(() => IsNewCheckInDateEnabled, ref __isNewCheckInDateEnabled, value); }
        }

        // 更改退房日期Enabled
        public bool __isNewCheckOutDateEnabled;
        public bool IsNewCheckOutDateEnabled {
            get { return __isNewCheckOutDateEnabled; }
            set { Set(() => IsNewCheckOutDateEnabled, ref __isNewCheckOutDateEnabled, value); }
        }

        public bool __isHotelChangeEnabled = true;
        public bool IsHotelChangeEnabled {
            get { return __isHotelChangeEnabled; }
            set { Set(() => IsHotelChangeEnabled, ref __isHotelChangeEnabled, value); }
        }

        private Visibility _isVisPaymentMethod_GC = Visibility.Hidden;
        public Visibility IsVisPaymentMethod_GC {
            get { return _isVisPaymentMethod_GC; }
            set { Set(() => IsVisPaymentMethod_GC, ref _isVisPaymentMethod_GC, value); }
        }
        #endregion

        #region ICOMMAND
        private ICommand __changeAmountCommand;
        public ICommand ChangeAmountCommand {
            get { return __changeAmountCommand ?? (__changeAmountCommand = new RelayCommand(() => CalculateAmount())); }
        }

        private ICommand __openRelatedCashTransferCommand;
        public ICommand OpenRelatedCashTransferCommand {
            get { return __openRelatedCashTransferCommand ?? (__openRelatedCashTransferCommand = new RelayCommand(OpenRelatedCashTransfer)); }
        }
        #endregion

        #region CONSTRUCTOR
        public ChangeCheckinDateDtlViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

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

            await this.LoadDropdownData();

            UcStrCounterAndAccountVM.IsUpdate = false;
            UcStrCounterAndAccountVM.IsEnable = true;
            UcStrCounterAndAccountVM.IsEditMode = true;
            UcStrCounterAndAccountVM.IsShowDepositAmt = false;

            long _bookingRoomRid = 0;
            long _hotelChangeRid = 0;
            decimal? _amountChange = 0;
            decimal _totalCost = 0;

            // Edit HotelChange Record（old record）
            var _hotelChange = ParamIn.bData as GetHotelChangeCheckInListResult;
            // Set Room Booking HotelChange（new record）
            __oldBookingRoomResult = ParamIn.bData as GetBookingRoomByBookingRidResult;

            // 新增更改入住日期
            if (__oldBookingRoomResult != null) {
                _bookingRoomRid = ParamIn.bRowID;
                // ActionType還有完成、退款，新增更改入住日期不能包含這兩個選擇
                HotelBookingActionLst = new ObservableCollection<Option>(HotelBookingActionLst.Where(item => item.Key == "ECI" || item.Key == "ECO" || item.Key == "EX" || item.Key == "LC"));
            }

            // 修改更改入住日期
            if (_hotelChange != null) {
                // Edit大部份數據是不可以修改
                IsHotelChangeEnabled = false;

                _hotelChangeRid = _hotelChange.RowID;
                _bookingRoomRid = _hotelChange.wRoomBookingRid;
            }

            //加載房間入住記錄
            await this.LoadData(_bookingRoomRid, _hotelChangeRid, IsHotelChangeEnabled);

            this.KeepOldResult();

            if (IsHotelChangeEnabled)
                HotelChangeResult.wDebitDate = DateTime.Now.Date;

            if (ParamIn.bActionType == ActionType.INSERT) {
                wAction = "ECI";    //默認提早入住
                HotelChangeResult.wReGetKey = 'Y'; // 重新取鑰匙
                HotelChangeResult.wOrderNo = string.Empty;
                HotelChangeResult.wCashReceiptNo = string.Empty;
            } else if (ParamIn.bActionType == ActionType.UPDATE) {
                //wAction改變的時候HotelChangeResult.wAmountChange會跟著變，此處保留一份備份
                //點擊編輯進來的時候要取列表中的值
                _amountChange = HotelChangeResult.wAmountChange;
                _totalCost = HotelChangeResult.wTotalCost;
                wAction = HotelChangeResult.wAction;

                UcCashTransferVM.BookingRid = HotelChangeResult.wBookingRid;
                await UcCashTransferVM.LoadData();
            }

            TotalAmount = HotelChangeResult.wCurrTotalAmount;
            TotalCost = HotelChangeResult.wCurrTotalCost;
            AllotmentGroup = HotelChangeResult.wAllotmentRid?.ToString();

            // 本館酒店
            if (HotelChangeResult.wHotelRoomRid > 0) {
                IsAmountEnabled = false;
                IsUseExtraAllotmentVisible = true;
                UseExtraAllotment = HotelChangeResult.wUseExtraAllotment == 'Y';
                IsUseUpAllotment = HotelChangeResult.wUseUpAllotment;
            } else {
                //使用外馆酒店，Insert时可以编辑变动成本和变动总值
                //IsAmountEnabled = tempRoomBooking?.wUseAgencyAllotment == 'Y';
                //使用外馆酒店，Insert时可以编辑變動房間入住記錄總值、成本
                this.UseAgencyAllotment = __oldBookingRoomResult?.wUseAgencyAllotment == 'Y';
                IsUseExtraAllotmentVisible = false;
            }

            HotelChangeResult.UpdateCheckInPass = 'Y';
            IsIncludeBreakFast = HotelChangeResult.wIncludeBreakfast == 'Y';
            NewCheckInDate = HotelChangeResult.wNewStartDate;
            NewCheckOutDate = HotelChangeResult.wNewEndDate;
            CheckOutDateChange = HotelChangeResult.wCheckOutDateChange;
            CheckInDateChange = HotelChangeResult.wCheckInDateChange;

            // 前面設置wAction時導致HotelChangeDateCheckInByBookingRoomIdResultData.wAmountChange改變，此處需要還原一下原來的值
            if (ParamIn.bActionType == ActionType.UPDATE) {
                HotelChangeResult.wAmountChange = _amountChange;
                HotelChangeResult.wTotalCost = _totalCost;
            }

            #region Set UcStrCounterAndAccountVM
            await LoadUcStrCounterAndAccountVM();

            if (_hotelChangeRid > 0) {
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
            #endregion

            if (HotelChangeResult.wPaymentMethod == "GC") {
                IsVisPaymentMethod_GC = Visibility.Visible;

                var _rp = await this.LoadBookingData(_hotelChange?.wBookingRid ?? 0);
                if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                    SelectedGiftReasonCd = _rp.wLst[0].wGiftReasonCd;
                }
            } else {
                IsVisPaymentMethod_GC = Visibility.Collapsed;
            }

            if (ParamIn != null) {
                this.PageActionType = ParamIn.bActionType;
                UcStrCounterAndAccountVM.PageActionType = ParamIn.bActionType;
            }

            this.UpdateDatePicker();

            Set_CommandEnable(CommandLst.DelCommand, this.CanDelete);

            __update = true;
            __isLoaded = true;

            UcStrCounterAndAccountVM.IsInitState = false;
            this.IsInitState = false;
            this.IsDirty = false;
            this.IsBusy = false;

            base.Preload();
        }

        public override bool Before_CloseCommand() {
            if (!IsDirty)
                IsDirty = UcStrCounterAndAccountVM.CheckChange() || CompareHotelChangeData();

            bool result = base.Before_CloseCommand();

            if (!result) {
                Run_Base_Command(CommandLst.SaveCommand);
            }

            return result;
        }

        public override bool Before_SaveCommand() {
            if (!BeforeSaveResult())
                return false;

            return base.Before_SaveCommand();
        }

        public override async void Run_SaveCommand() {
            if (!this.IsBusy) {
                var hasError = await this.SaveResult(base.UpdateUserRid.GetValueOrDefault());
                if (!hasError) {
                    base.Run_CloseCommand(true);
                }
            }
        }
        #endregion

        #region PROPERTY CHANGED EVENTS
        private void HotelChangeResult_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wPaymentMethod":
                    IsVisPaymentMethod_GC = HotelChangeResult.wPaymentMethod == "GC" ? Visibility.Visible : Visibility.Collapsed;
                    break;
            }
        }
        #endregion

        #region Load DropDown
        private async Task LoadDropdownData() {
            try {
                GetRoomAllotmentRp _roomAllotmentRp = null;
                ObservableCollection<Option> _hotelBookingActionLst = null;
                ObservableCollection<Option> _giftReasonLst = null;
                ObservableCollection<Option> _keyMethodLst = null;
                ObservableCollection<Option> _paymentMethodLst = null;

                await Task.Run(() => {
                    Parallel.Invoke(
                        () => _roomAllotmentRp = this.LoadRoomAllotmentData(),
                        () => _giftReasonLst = LookupLst.Get(CRMConstant.GiftReason),
                        () => _keyMethodLst = LookupLst.Get("GET_KEY_METHOD", false),
                        () => _paymentMethodLst = LookupLst.Get("PAYMENT_TYPE_HOTEL", false),
                        () => _hotelBookingActionLst = LookupLst.Get("HOTEL_BOOKING_ACTION"));
                });

                GiftReasonLst = _giftReasonLst;
                KeyMethodLst = _keyMethodLst;
                PaymentMethodLst = _paymentMethodLst;
                HotelBookingActionLst = _hotelBookingActionLst;

                this.LoadRoomAllotmentDataCallback(_roomAllotmentRp);
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.Action_ChnageCheckIn, ParamIn.bActionType.ToString(), e.Message));
            }
        }

        // 房額類型
        private GetRoomAllotmentRp LoadRoomAllotmentData() {
            var request = new GetRoomAllotmentRt() {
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
                        roomAllotNameLst.Add(new Option { Title = result.wCode + " - " + result.wName, Key = result.RowID.ToString(), IsEnabled = result.wStatus == 'A' });
                }
            }

            AllotmentRoomLst = roomAllotNameLst;
        }
        #endregion

        #region Load Hotel Change Data
        private async Task LoadData(long pRoomBookingRid, long pHotelChangeRid, bool pIsEnbleAllInfo) {
            try {
                GetHotelChangeByBookingRoomIdRp _hotelChangeRp = null;
                GetHotelCheckInLstByHotelChangeRidRp _hotelCheckInLstRp = null;

                await Task.Run(() => {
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

        // 更改入住日期
        // pIsForChangeCheckIn = true，insert，取eBookingRoom數據
        // pIsForChangeCheckIn = false, update, 取eHotelChange數據
        private GetHotelChangeByBookingRoomIdRp LoadHotelChange(long pRoomBookingRid, long pHotelChangeRid = -1, bool pIsForChangeCheckIn = false) {
            var _rt = new GetHotelChangeByBookingRoomRidRt() {
                pBookingRoomRid = pRoomBookingRid,
                pHotelChangeRid = pHotelChangeRid,
                pIsForChangeCheckIn = pIsForChangeCheckIn,
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return __repository.GetHotelChangeByBookingRoomId(_rt);
        }

        private void LoadHotelChangeCallback(GetHotelChangeByBookingRoomIdRp _rp) {
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0)
                HotelChangeResult = _rp.wLst.FirstOrDefault();
        }

        // 入住記錄
        //通過eHotelChange.RowId獲取相關的eHotelCheckIn，當值為-1時，獲取wStatus = 'A'的記錄
        private GetHotelCheckInLstByHotelChangeRidRp LoadHotelCheckInLst(long pRoomBookingRid, long pHotelChangeRid) {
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

        private void LoadHotelCheckInLst(long pBookingRoomRid) {
            var _rt = new GetHotelDailyCheckInRecordByRoombookingIdRt() {
                pBookingRoomRid = pBookingRoomRid,
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };
            var _rp = __repository.GetHotelDailyCheckInRecordByRoombookingId(_rt);

            __oldHotelCheckInLst = _rp.wLst.ToList();
        }

        // eBooking
        private async Task<GetBookingRp> LoadBookingData(long pBookingRid) {
            var _rt = new GetBookingRt() {
                pBookingRid = pBookingRid,
                bIp = LoginInfo.wCurrentIp
            };

            return await Task.Run(() => pBookingRid <= 0 ? null : __repository.GetBooking(_rt));
        }

        private List<GetRoomPricingDetailsByRoomIdAllotmentIdResult> GetRoomPriceLst() {
            var _roomPriceLst = new List<GetRoomPricingDetailsByRoomIdAllotmentIdResult>();

            if (HotelChangeResult.wHotelRoomRid > 0) {
                var _rt = new GetRoomPricingDetailsByRoomIdAllotmentIdRt() {
                    pRoomRid = HotelChangeResult.wHotelRoomRid,
                    pAllotmentGroupId = (this.AllotmentRoomLst.FirstOrDefault(x => x.Key == AllotmentGroup)?.Key).TryParse<long>(),
                    pStartDate = NewCheckInDate,
                    pEndDate = NewCheckOutDate,
                    bIp = LoginInfo.wCurrentIp
                };
                var _rp = __repository.GetRoomPricingDetailsByRoomIdAllotmentId(_rt);

                if (_rp.wLst?.Length > 0) {
                    _roomPriceLst.AddRange(_rp.wLst);
                    HotelChangeResult.wTotalAmount = 0;
                    HotelChangeResult.wTotalCost = 0;
                }
            }

            return _roomPriceLst;
        }
        #endregion

        #region CashTransfer
        private async void AddCashTransfer() {
            if (HotelChangeResult?.wBookingRid > 0 &&
                HotelChangeResult?.wDebitAgentCodeIn == UcStrCounterAndAccountVM.wDebitAccount &&
                HotelChangeResult?.wDebitCounterRid == UcStrCounterAndAccountVM.wDebitStrCounter.TryParse<long>()) {
                var _item = new GetBookingByCashTransferResult() {
                    RowID = HotelChangeResult.wBookingRid,
                    wDebitAgentCodeIn = HotelChangeResult.wDebitAgentCodeIn,
                    wDebitCounterRid = UcStrCounterAndAccountVM.wDebitStrCounter.TryParse<long>()
                };
                ModelBase _param = new ModelBase() { bData = _item, bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                CreatePopup(typeof(CashTransferDtlView), "", _param, true, ActionType.UPDATE);

                UcCashTransferVM.BookingRid = HotelChangeResult.wBookingRid;
                await UcCashTransferVM.LoadData();

                if (UcCashTransferVM?.CashTransferLst_UserControlData?.Count() > 0) {
                    HotelChangeResult.wCashReceiptNo = string.Join(",", UcCashTransferVM.CashTransferLst_UserControlData.Select(obj => obj.wRefNo));
                }
            } else {
                ShowMessage(DialogType.Information, Lang.msg_saveHeliBookingFirst);
            }
        }

        private async void EditCashTransfer(object pRecord) {
            var _result = pRecord as GetCashTransferLst_UserControlResult;
            ModelBase _param = new ModelBase() { bRowID = _result.RowID, bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            CreatePopup(typeof(CashTransferDtlView), "", _param, true, ActionType.UPDATE);

            UcCashTransferVM.BookingRid = HotelChangeResult.wBookingRid;
            await UcCashTransferVM.LoadData();
        }

        private async void OpenRelatedCashTransfer() {
            if (HotelChangeResult.wBookingRid > 0) {
                var _item = new GetCashTransferByBookingResult() { wOutAgentCodeIn = HotelChangeResult.wDebitAgentCodeIn, wCrtDt = HotelChangeResult.wDebitDate.Value };
                ModelBase _param = new ModelBase() { bData = _item, bFunctionCd = FunctionCd, bRowID = HotelChangeResult.wBookingRid, bRefNo = "" };
                CreatePopup(typeof(UcRelatedCashTransferView), "", _param, true);

                if (HotelChangeResult != null && !string.IsNullOrEmpty(_param.bRefNo) && HotelChangeResult.wCashReceiptNo != _param.bRefNo)
                    HotelChangeResult.wCashReceiptNo = _param.bRefNo;

                UcCashTransferVM.BookingRid = HotelChangeResult.wBookingRid;
                await UcCashTransferVM.LoadData();
            } else {
                ShowMessage(DialogType.Information, Lang.msg_saveHeliBookingFirst);
            }
        }
        #endregion

        #region Save Result
        private async Task<bool> SaveResult(long pUpdBy) {
            bool hasError = true;

            if (!this.IsBusy) {
                try {
                    // 如果沒有經手人，拋出異常
                    if (pUpdBy < 0)
                        throw new ArgumentException(Lang.global_msgMissActionCode);

                    this.IsBusy = true;

                    //Insert，Check可用房額
                    //Update，不Check可用房額
                    if (ParamIn.bActionType == ActionType.UPDATE || CalculateAmount()) {
                        var _rt = new ActionHotelChangeCheckInRt {
                            bActionType = ParamIn.bActionType.ToString()[0],
                            bNonceToken = __nonceGuid,
                            bMainCompNo = LoginInfo.wCompMainNo,
                            bIp = LoginInfo.wCurrentIp,
                        };
                        _rt.pBookingResult = this.SetBookingResult(pUpdBy);
                        _rt.pRequest = this.SetHotelChangeResult(pUpdBy);
                        _rt.pHotelChangeLst = this.SetHotelChangeResult(_rt.pRequest, pUpdBy);
                        _rt.pSetHotelCheckInResult = this.SetHotelCheckInResult(_rt.pRequest[0].wAllotmentRid, _rt.pRequest[0].wHotelRoomRid, pUpdBy); // Update更改入住日期，入住記錄不能更新
                        _rt.pIsUpdateChangeCheckIn = ParamIn.bActionType == ActionType.UPDATE;

                        //datime 转string 转到WCF 解决时区
                        _rt.pBookingResult.wCancelDate = _rt.pBookingResult.wCancelDt?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME);
                        _rt.pBookingResult.wDepositDebitDate = _rt.pBookingResult.wDepositDebitDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE);
                        _rt.pBookingResult.wCancelDebitDate = _rt.pBookingResult.wCancelDebitDt?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE);
                        _rt.pBookingResult.wDebitDate = _rt.pBookingResult.wDebitDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE);

                        var _rp = await Task.Run(() => __repository.ActionHotelChangeCheckIn(_rt));
                        if (_rp.msg == "OK") {
                            hasError = false;

                            ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);

                            if (ParamIn.bActionType == ActionType.INSERT)
                                await this.SendSMS(_rp.wHotelChangeRid);
                        } else {
                            if (_rp.ErrCode == -1)
                                ShowNoRoomMessage();
                            else
                                ShowMessage(DialogType.Error, _rp.msg);
                        }
                    }
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Hotel Change Check In", wAction, e.Message));
                } finally {
                    IsBusy = false;
                }
            }

            return hasError;
        }

        private async Task SendSMS(long pHotelChangeRid) {
            if (pHotelChangeRid > 0) {
                // SMS ==> Early Check -in, Early Check-out, Late Check-in and Extend
                if ((wAction == "ECI" || wAction == "ECO" || wAction == "LC" || wAction == "EX")) {
                    //Send SMS
                    // Check In / Out Change
                    if (__oldHotelChangeResult.wStartDate != HotelChangeResult.wNewStartDate ||
                        __oldHotelChangeResult.wEndtDate != HotelChangeResult.wNewEndDate) {
                        __chargeGuid = string.Empty;

                        // 手續費
                        //----------------------------------------------------------
                        decimal _chargAmount = 0;
                        // 非外館房，提前入住、續房，付款方式為DC、CASH，Popup收取手續費
                        if ((wAction == "ECI" || wAction == "EX") && !UseAgencyAllotment &&
                            (new[] { "DC", "CASH" }.Contains(HotelChangeResult.wPaymentMethod))) {

                            if (MessageBox.Show(Lang.Msg_AddAdditionExpConfForDC, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK))
                                __chargeGuid = await AddAdditionalExpense(10000000010012);

                        }
                        // 非外館房，延遲入住、早退，付款方式為DC、CASH，Popup退手續費
                        else if ((wAction == "ECO" || wAction == "LC") && !UseAgencyAllotment &&
                            (new[] { "DC", "CASH" }.Contains(HotelChangeResult.wPaymentMethod))) {

                            bool _isRefund = IsHandlingFeeExisted(HotelChangeResult.wRoomBookingRid, 10011, 10000000010012);
                            if (_isRefund && MessageBox.Show(Lang.Msg_RefundHandlingFee, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                                _chargAmount = (SysInfo.mServiceCounter.FirstOrDefault(item => item.RowID == HotelChangeResult.wDebitCounterRid)?.wHandlingFee ?? 0) * DayOfStayChange * -1;
                            }
                        }

                        // Send SMS
                        //----------------------------------------------------------
                        var _smsModel = new RollsMary.Share.Models.SMS.SetSMSPreviewModel();
                        // 1 = Counter Collect Key
                        // 2 = Hotel Collect Key
                        string _actionType = "SMS_CRM_HOTELCHANGE";
                        if (HotelChangeResult.wGetKeyMethod == "1") {
                            _actionType += "_COUNTERCOLLECTKEY";
                        } else if (HotelChangeResult.wGetKeyMethod == "2") {
                            _actionType += "_HOTELCOLLECTKEY";
                        }

                        _smsModel.pExtNo = _actionType + "_" + wAction;
                        _smsModel.pTelNo = _chargAmount.ToString();

                        try {
                            CreatePopup(typeof(PopupCRMSMSPreviewView), string.Empty, new ModelBase() {
                                bData = _smsModel,
                                bRowID = pHotelChangeRid,
                                bRefNo = "SMS_CRM_HOTELCHANGE",
                                bGuid = __chargeGuid,
                                bPageActionType = SMSTemplateType.SMS_CRM_HOTELCHANGE
                            }, true);
                        } catch (Exception e) {
                            ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.global_msgErrSMS, ParamIn.bActionType.ToString(), e.Message));
                        }
                    }
                }
            }
        }

        private SetBookingResult SetBookingResult(long pUpdBy) {
            var _bookingResult = new SetBookingResult {
                RowID = HotelChangeResult.wBookingRid,
                wBookingType = "CHANGEHOTEL",
                wRefNo = string.Format("{0}-{1}", HotelChangeResult.wRoomBookingRefNo, wAction),
                wGUID = Guid.NewGuid(),
                wReqCounterRid = UcStrCounterAndAccountVM.wReqStrCounter.TryParse<long>(),
                wDebitCounterRid = UcStrCounterAndAccountVM.wDebitStrCounter.TryParse<long>(),
                wReqAgentCodeIn = UcStrCounterAndAccountVM.wAccountRequested,
                wDebitAgentCodeIn = UcStrCounterAndAccountVM.wDebitAccount,
                wReqCustomerRid = UcStrCounterAndAccountVM.wClientRequested.TryParse<long>(),
                wDebitCustomerRid = UcStrCounterAndAccountVM.wDebitClientAccount.TryParse<long>(),
                wReqDepartment = UcStrCounterAndAccountVM.wDepartmentRequested.IsNull(string.Empty),
                wReqUserRid = UcStrCounterAndAccountVM.wStaffRequested.TryParse<long>(),
                wAsstBooker = UcStrCounterAndAccountVM.ComboText.IsNull(string.Empty),
                wAssBookerTel = UcStrCounterAndAccountVM.wAssistantBookerPhn.IsNull(string.Empty),
                wApprovalAgentCodeIn = UcStrCounterAndAccountVM.wOwnerCode,
                wDebitDt = HotelChangeResult.wDebitDate ?? DateTime.Now.Date,
                wDebitDate = (HotelChangeResult.wDebitDate ?? DateTime.Now.Date).ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE),
                //wExpDt = UcDebitDateVM.wExpenseDateTime ?? DateTime.Now,
                //wExpDateTime = (UcDebitDateVM.wExpenseDateTime ?? DateTime.Now).ToString(ConstantString.STR_DATETIME),
                wCrtBy = pUpdBy,
                wCrtDt = RollsMary.Share.Utils.Now,
                wUpdBy = pUpdBy,
                wUpdDt = RollsMary.Share.Utils.Now,
                wUseTravelPkg = 'N',
                wTravePkgRid = 0,
                wEventCodeRid = 0,
                wDeptFollwedCd = UcStrCounterAndAccountVM.wDeptFollwedCd.IsNull(string.Empty),
                wStaffTelephone = UcStrCounterAndAccountVM.wStaffTelephone.IsNull(string.Empty),
                wStaffFollwedRid = UcStrCounterAndAccountVM.wStaffFollwedRid > 0 ? UcStrCounterAndAccountVM.wStaffFollwedRid : -1,
                wAsstBookerEmail = UcStrCounterAndAccountVM.wAsstBookerEmail.IsNull(string.Empty),
                wOwnerAuthTelephone = UcStrCounterAndAccountVM.wOwnerAuthTelephone.IsNull(string.Empty),
                wDepositAmt = UcStrCounterAndAccountVM.wDepositAmt,
                wGiftReasonCd = SelectedGiftReasonCd.IsNull(string.Empty),
                wOtherReason = string.Empty,
                wBookingStatus = string.Empty,
                wCoordinator = UcStrCounterAndAccountVM.wCoordinator,
                wIsUser = UcStrCounterAndAccountVM.IsUser ? 'Y' : 'N',
                wUser = UcStrCounterAndAccountVM.wUser,
            };

            return _bookingResult;
        }

        private GetHotelChangeDateCheckInByBookingRoomIdResult[] SetHotelChangeResult(long pUpdBy) {
            HotelChangeResult.wAction = wAction;
            HotelChangeResult.wDayOfStay = DayOfStay;
            HotelChangeResult.wDateChange = DateChange;
            HotelChangeResult.wNewStartDate = NewCheckInDate;
            HotelChangeResult.wNewEndDate = NewCheckOutDate;
            HotelChangeResult.wReqCounterRid = UcStrCounterAndAccountVM.wReqStrCounter.TryParse<long>();
            HotelChangeResult.wAsstBooker = UcStrCounterAndAccountVM.ComboText.IsNull(string.Empty);
            HotelChangeResult.wAssBookerTel = UcStrCounterAndAccountVM.wAssistantBookerPhn.IsNull(string.Empty);
            HotelChangeResult.wAsstBookerEmail = UcStrCounterAndAccountVM.wAsstBookerEmail.IsNull(string.Empty);
            HotelChangeResult.wReqDepartment = UcStrCounterAndAccountVM.wDepartmentRequested.IsNull(string.Empty);
            HotelChangeResult.wReqUserRid = UcStrCounterAndAccountVM.wStaffRequested.TryParse<long>();
            HotelChangeResult.wRequestStaffRid = UcStrCounterAndAccountVM.wStaffRequested.TryParse<long>();
            HotelChangeResult.wApprovalAgentCodeIn = UcStrCounterAndAccountVM.wOwnerCode.IsNull(string.Empty);
            HotelChangeResult.wAllotmentRid = AllotmentGroup.TryParse<long>(-1);
            HotelChangeResult.wCoordinator = UcStrCounterAndAccountVM.wCoordinator;
            HotelChangeResult.wIsUser = UcStrCounterAndAccountVM.IsUser ? 'Y' : 'N';
            HotelChangeResult.wUser = UcStrCounterAndAccountVM.wUser;
            HotelChangeResult.wRemark = HotelChangeResult.wRemark.IsNull(string.Empty);

            var _hotelChangeResult = new GetHotelChangeDateCheckInByBookingRoomIdResult {
                RowID = HotelChangeResult.RowID,
                wBookingRid = HotelChangeResult.wBookingRid,
                wHotelBookingRid = HotelChangeResult.wHotelBookingRid,
                wRoomBookingRid = HotelChangeResult.wRoomBookingRid,
                wHotelRid = HotelChangeResult.wHotelRid,
                wHotelRoomRid = HotelChangeResult.wHotelRoomRid,
                wAllotmentRid = HotelChangeResult.wAllotmentRid,
                wAmountChange = HotelChangeResult.wAmountChange,
                wApprovalAgentCodeIn = HotelChangeResult.wApprovalAgentCodeIn,
                wAsstBooker = HotelChangeResult.wAsstBooker,
                wAssBookerTel = HotelChangeResult.wAssBookerTel,
                wAsstBookerEmail = HotelChangeResult.wAsstBookerEmail,
                wAssistanceBookerName = HotelChangeResult.wAssistanceBookerName,
                wAssistanceBookerPhone = HotelChangeResult.wAssistanceBookerPhone,
                wBedType = HotelChangeResult.wBedType,
                wCashReceiptNo = HotelChangeResult.wCashReceiptNo,
                wCashTransferReceiptNo = HotelChangeResult.wCashTransferReceiptNo,
                wCheckInDateChange = CheckInDateChange,
                wCheckOutDateChange = CheckOutDateChange,
                wCostChange = HotelChangeResult.wCostChange,
                wCurrCode = HotelChangeResult.wCurrCode,
                wCurrency = HotelChangeResult.wCurrency,
                wCurrTotalAmount = HotelChangeResult.wCurrTotalAmount,
                wCurrTotalCost = HotelChangeResult.wCurrTotalCost,
                wDateChange = HotelChangeResult.wDateChange,
                wDayOfStay = HotelChangeResult.wDayOfStay,
                wDebitAgentCodeIn = HotelChangeResult.wDebitAgentCodeIn,
                wDebitCounterRid = HotelChangeResult.wDebitCounterRid,
                wDebitCustomerRid = HotelChangeResult.wDebitCustomerRid,
                wDebitDate = HotelChangeResult.wDebitDate,
                wDeptFollwedCd = HotelChangeResult.wDeptFollwedCd,
                wEndtDate = HotelChangeResult.wEndtDate,
                wGetKeyMethod = HotelChangeResult.wGetKeyMethod,
                wIncludeBreakfast = HotelChangeResult.wIncludeBreakfast == 'Y' ? 'Y' : 'N',
                wIsHotelChangeRecord = HotelChangeResult.wIsHotelChangeRecord == 'Y' ? 'Y' : 'N',
                wNewEndDate = HotelChangeResult.wNewEndDate,
                wNewStartDate = HotelChangeResult.wNewStartDate,
                wOrderNo = HotelChangeResult.wOrderNo,
                wOwnerAuthTelephone = HotelChangeResult.wOwnerAuthTelephone,
                wPaymentMethod = HotelChangeResult.wPaymentMethod,
                wReGetKey = HotelChangeResult.wReGetKey,
                wRemark = HotelChangeResult.wRemark.IsNull(string.Empty),
                wReqAgentCodeIn = HotelChangeResult.wReqAgentCodeIn,
                wReqCounterRid = HotelChangeResult.wReqCounterRid,
                wReqCustomerRid = HotelChangeResult.wReqCustomerRid,
                wReqDepartment = HotelChangeResult.wReqDepartment,
                wRequestStaffRid = HotelChangeResult.wRequestStaffRid,
                wReqUserRid = HotelChangeResult.wReqUserRid,
                wRoomBookingRefNo = HotelChangeResult.wRoomBookingRefNo,
                wRoomNo = HotelChangeResult.wRoomNo,
                wStaffFollwedRid = HotelChangeResult.wStaffFollwedRid,
                wStaffReqForAmendments = HotelChangeResult.wStaffReqForAmendments,
                wStaffTelephone = HotelChangeResult.wStaffTelephone,
                wStartDate = HotelChangeResult.wStartDate,
                wTotalAmount = HotelChangeResult.wTotalAmount,
                wTotalCost = HotelChangeResult.wTotalCost,
                wUpdBy = pUpdBy,
                wUpdDt = RollsMary.Share.Utils.Now,
                wUseExtraAllotment = HotelChangeResult.wUseExtraAllotment,
                wUser = HotelChangeResult.wUser,
                wUseUpAllotment = HotelChangeResult.wUseUpAllotment,
                wAction = HotelChangeResult.wAction,
                UpdateCheckInPass = HotelChangeResult.UpdateCheckInPass == 'Y' ? 'Y' : 'N',
                UseBlackCard = HotelChangeResult.UseBlackCard == 'Y' ? 'Y' : 'N',
                wAllotmentName = HotelChangeResult.wAllotmentName,
                wIsUser = HotelChangeResult.wIsUser,
                wCoordinator = HotelChangeResult.wCoordinator,
                wIsExtraBed = HotelChangeResult.wIsExtraBed
            };

            return new[] { _hotelChangeResult };
        }

        private GetHotelChangeResult[] SetHotelChangeResult(GetHotelChangeDateCheckInByBookingRoomIdResult[] lst, long pUpdBy) {
            return lst?.Select(item => new GetHotelChangeResult {
                RowID = item.RowID,
                wAction = item.wAction,
                wAllotmentRid = item.wAllotmentRid.GetValueOrDefault(),
                wAmountChange = item.wAmountChange.GetValueOrDefault(),
                wCashReceiptNo = item.wCashReceiptNo,
                wCashTransferReceiptNo = item.wCashTransferReceiptNo,
                wChangeCheckinPwd = item.UpdateCheckInPass == 'Y' ? 'Y' : 'N',
                wCurrCode = item.wCurrCode,
                wDayOfStay = item.wDayOfStay,
                wDebitDate = item.wDebitDate?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE),
                wGetKeyMethod = item.wGetKeyMethod,
                wOriStartDate = item.wStartDate,
                wOriStartDt = item.wStartDate.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE),
                wOriEndDate = item.wEndtDate,
                wOriEndDt = item.wEndtDate.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE),
                wNewStartDate = item.wNewStartDate,
                wNewStartDt = item.wNewStartDate.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE),
                wNewEndDate = item.wNewEndDate,
                wNewEndDt = item.wNewEndDate.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE),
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
                wCostChange = item.wCostChange.GetValueOrDefault(),
                wTotalAmount = item.wTotalAmount,
                wTotalCost = item.wTotalCost,
                wDateChange = item.wDateChange,
                //I --> Insert, U --> Update, D --> Delete
                RecordState = ParamIn.bActionType.ToString().Substring(0, 1)
            }).ToArray();
        }

        private GetHotelDailyCheckInRecordByRoombookingIdResult[] SetHotelCheckInResult(long? pAllotmentRid, long? pHotelRoomRid, long pUpdBy) {
            var _lst = ParamIn.bActionType == ActionType.UPDATE ? null : HotelCheckInLstData.ToArray();

            //根据房间资料，重新设置房间入住记录的房额、房间类型，如果在此处不同步一，可能会造成房间资料的数据跟入住记录的数据不一致的情况
            _lst?.Foreach(item => {
                item.wAllotmentGroupRid = pAllotmentRid.GetValueOrDefault();
                item.wRoomRid = pHotelRoomRid.GetValueOrDefault();
            });

            return _lst;
        }

        private async Task<string> AddAdditionalExpense(long pExpenseSubType) {
            var _chargeGuid = string.Empty;

            try {
                var pBookingRid = (ParamIn.bData as GetBookingRoomByBookingRidResult)?.wBookingRid ?? 0;
                var _rp = await this.LoadBookingData(pBookingRid);

                if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                    var _bookingResult = _rp.wLst.FirstOrDefault();
                    var _addExp = new AdditionalExpensesDetails {
                        wRoomBookingRid = HotelChangeResult.wRoomBookingRid,
                        wOrderNo = HotelChangeResult.wOrderNo,
                        wBookingId = pBookingRid,
                        wPaymentMethod = HotelChangeResult.wPaymentMethod,
                        wCurrcode = HotelChangeResult.wCurrCode,
                        wExpenseSubtype = pExpenseSubType,
                        wTotalAmt = (SysInfo.mServiceCounter.FirstOrDefault(x => x.RowID == HotelChangeResult.wDebitCounterRid)?.wHandlingFee ?? 0) * DayOfStayChange,
                        pAdditionalExpensesServiceCounter = new AdditionalExpenseServiceCounter {
                            wAccountRequested = Convert.ToString(_bookingResult.wReqAgentCodeIn),
                            wDebitStrCounter = Convert.ToString(_bookingResult.wDebitCounterRid),
                            wAssistantBooker = _bookingResult.wAsstBooker,
                            wAssistantBookerPhn = _bookingResult.wAssBookerTel,
                            wDebitAccount = _bookingResult.wDebitAgentCodeIn,
                            wDebitAccountName = Convert.ToString(_bookingResult.wDebitCustomerRid),
                            wDebitClientAccount = Convert.ToString(_bookingResult.wDebitCustomerRid),
                            wClientRequested = Convert.ToString(_bookingResult.wReqCustomerRid),
                            wDepartmentRequested = _bookingResult.wReqDepartment,
                            wReqStrCounter = _bookingResult.wReqCounterRid.ToString(),
                            wStaffRequested = _bookingResult.wReqUserRid.ToString(),
                            wAgentCode1 = _bookingResult.wDebitAgentCodeIn,
                            wAgentCode2 = _bookingResult.wReqAgentCodeIn,
                            wDebitDate = _bookingResult.wDebitDt,
                            wExpDt = _bookingResult.wExpDt,
                            wEventCodeRid = _bookingResult.wEventCodeRid,
                            wDeptFollwedCd = _bookingResult.wDeptFollwedCd,
                            wStaffTelephone = _bookingResult.wStaffTelephone,
                            wStaffFollwedRid = _bookingResult.wStaffFollwedRid,
                            wOwnerAuthTelephone = _bookingResult.wOwnerAuthTelephone,
                            wAsstBookerEmail = _bookingResult.wAsstBookerEmail
                        }
                    };

                    var _param = new ModelBase() {
                        bData = _addExp,
                        bActionType = ActionType.INSERT,
                        bFunctionCd = FunctionCd
                    };
                    _param.bPageActionType = "AdditionalExpenseDetails";
                    _param.bRowID = pBookingRid;
                    _param.bMsg = "Room";
                    CreatePopup(typeof(AdditionalExpensesInfoDtlView), "AdditionalExpensesInfoDtlView", _param, true, ActionType.INSERT, true, false);

                    _chargeGuid = _param.bGuid.IsNull(string.Empty);
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, e.Message);
            } finally {
                IsBusy = false;
            }

            return _chargeGuid;
        }

        private bool IsHandlingFeeExisted(long pBookingRid, long pExpenseType, long pExpenseSubType) {
            try {
                if (pBookingRid > 0) {
                    var _rt = new GetRoomExpensesByRoomBookingIdRt() {
                        pBookingRid = pBookingRid,
                        bPageNum = 1,
                        bPageSize = int.MaxValue,
                        bLangCd = LoginInfo.wUsrSysLang,
                        bIp = LoginInfo.wCurrentIp
                    };
                    var _rp = __repository.GetRoomExpensesByRoomBookingId(_rt);

                    if (_rp.msg == "OK" && _rp.wLst?.Length > 0) {
                        return _rp.wLst.Count(x => x.wExpenseType == pExpenseType && x.wExpenseSubtype == pExpenseSubType && x.wBookingStatus == "C") > 0;
                    }
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }

            return false;
        }
        #endregion

        #region PRIVATE FUNCTIONS
        private void UpdateDateChange() {
            if (__isLoaded) {
                switch (wAction) {
                    case "C":
                        CheckInDateChange = NewCheckInDate;
                        CheckOutDateChange = NewCheckOutDate;
                        break;
                    case "RF":
                        CheckInDateChange = HotelChangeResult.wStartDate;
                        CheckOutDateChange = HotelChangeResult.wEndtDate;
                        break;
                    case "EX":
                        CheckInDateChange = HotelChangeResult.wEndtDate;
                        CheckOutDateChange = NewCheckOutDate;
                        break;
                    case "ECI":
                        CheckInDateChange = NewCheckInDate;
                        CheckOutDateChange = HotelChangeResult.wStartDate;
                        break;
                    case "LC":
                        CheckInDateChange = HotelChangeResult.wStartDate;
                        CheckOutDateChange = NewCheckInDate;
                        break;
                    case "ECO":
                        CheckInDateChange = NewCheckOutDate;
                        CheckOutDateChange = HotelChangeResult.wEndtDate;
                        break;
                    default: break;
                }
            }
        }

        private bool CalculateAmount() {
            //return true;
            if (__update && !IsInitState) {
                __update = false;

                HotelChangeResult.wTotalAmount = TotalAmount;
                HotelCheckInLstData = new ObservableCollection<GetHotelDailyCheckInRecordByRoombookingIdResult>();

                // 房間配額
                var __roomPriceLst = GetRoomPriceLst();
                // 獲取舊的入住記錄（__oldHotelCheckInLst）
                LoadHotelCheckInLst(HotelChangeResult.wRoomBookingRid);
                // 計算入住天數
                CalculateDayOfStay();

                int dayOfStayCounter = 1;
                DateTime date = NewCheckInDate;
                while (dayOfStayCounter <= DayOfStay) {
                    // 本館酒店
                    if (HotelChangeResult.wHotelRoomRid > 0) {
                        if (__roomPriceLst != null) {
                            var _roomPrice = __roomPriceLst.FirstOrDefault(x => x.wDate == date);
                            if (_roomPrice != null) {
                                // 舊的入住記錄
                                if (date >= HotelChangeResult.wStartDate && date < HotelChangeResult.wEndtDate && __oldHotelCheckInLst.Count > 0) {
                                    var _oldCheckIn = __oldHotelCheckInLst.FirstOrDefault(x => x.wBookingDate == date);
                                    if (_oldCheckIn != null) {
                                        var newValue = Booking.Helper.Utils.CopyTo<GetHotelDailyCheckInRecordByRoombookingIdResult, GetHotelDailyCheckInRecordByRoombookingIdResult>(_oldCheckIn);
                                        //更改入住日期的早餐选项不影响原来已经确定的记录
                                        //var includeBreakfast = HotelChangeResult.wIncludeBreakfast;
                                        newValue.wIncludeBreakfast = _oldCheckIn.wIncludeBreakfast;
                                        newValue.wPrice = _oldCheckIn.wPrice;
                                        newValue.wCost = _oldCheckIn.wCost;
                                        newValue.wBreakfastPrice = _oldCheckIn.wBreakfastPrice;
                                        newValue.wExtraBedPrice = _oldCheckIn.wExtraBedPrice;
                                        newValue.wExtraBed = _oldCheckIn.wExtraBed;
                                        HotelCheckInLstData.Add(newValue);
                                    } else {
                                        __update = true;
                                        return ShowNoRoomMessage();
                                    }
                                } else if (UseExtraAllotment && HotelChangeResult.wUseUpAllotment != 'Y') {
                                    // 使用額外房
                                    CreateHotelCheckIn(_roomPrice, 'Y');
                                } else if (UseExtraAllotment && HotelChangeResult.wUseUpAllotment == 'Y') {
                                    //if (_roomPrice.wAllotmentQty < 1 || _roomPrice.wAllotmentQty <= (_roomPrice.wBookedQty - _roomPrice.wExtraQty)) {
                                    //    CreateHotelCheckIn(_roomPrice, 'Y');
                                    //} else {
                                    //    CreateHotelCheckIn(_roomPrice, 'N');
                                    //}

                                    // 優先使用房間配額，如果沒有才使用額外房
                                    CreateHotelCheckIn(_roomPrice, _roomPrice.wRoomLeftQty > 0 ? 'N' : 'Y');
                                } else {
                                    //if (_roomPrice.wAllotmentQty > 0 && _roomPrice.wAllotmentQty > (_roomPrice.wBookedQty - _roomPrice.wExtraQty)) {
                                    //    CreateHotelCheckIn(_roomPrice, 'N');
                                    //}
                                    // 房額配額
                                    if (_roomPrice.wRoomLeftQty > 0) {
                                        CreateHotelCheckIn(_roomPrice, 'N');
                                    } else {
                                        __update = true;
                                        return ShowNoRoomMessage();
                                    }
                                }
                            } else {
                                __update = true;
                                return ShowNoRoomMessage();
                            }
                        } else {
                            if (!string.IsNullOrWhiteSpace(AllotmentGroup))
                                __update = true;
                            return ShowNoRoomMessage();
                        }
                    }
                    // 外館酒店
                    else {
                        if (__oldHotelCheckInLst?.Count > 0) {
                            var _oldCheckIn = __oldHotelCheckInLst.FirstOrDefault(x => x.wBookingDate == date);
                            if (_oldCheckIn != null) {
                                _oldCheckIn.wIncludeBreakfast = HotelChangeResult.wIncludeBreakfast == 'Y' ? 'Y' : 'N';
                                _oldCheckIn.wPrice = _oldCheckIn.wPrice;
                                _oldCheckIn.wCost = _oldCheckIn.wCost;
                                _oldCheckIn.wBreakfastPrice = _oldCheckIn.wBreakfastPrice;
                                _oldCheckIn.wExtraBedPrice = _oldCheckIn.wExtraBedPrice;
                                _oldCheckIn.wExtraBed = _oldCheckIn.wExtraBed;
                                _oldCheckIn.wExtent = _oldCheckIn.wExtent;
                                HotelCheckInLstData.Add(_oldCheckIn);
                            } else {
                                CreateHotelCheckInForAgencyHotel(date);
                            }
                        } else {
                            CreateHotelCheckInForAgencyHotel(date);
                        }
                    }

                    date = date.AddDays(1);
                    dayOfStayCounter++;
                }

                //計算變動總值、總成本
                this.TotalAmount = HotelCheckInLstData.Sum(x => x.wPrice + x.wBreakfastPrice + x.wExtraBedPrice);
                this.TotalCost = HotelCheckInLstData.Sum(x => x.wCost + x.wBreakfastPrice + x.wExtraBedPrice);
                HotelChangeResult.wTotalAmount = this.TotalAmount;
                HotelChangeResult.wTotalCost = this.TotalCost;
                HotelChangeResult.wAmountChange = TotalAmount - PreviousAmount;
                HotelChangeResult.wCostChange = TotalCost - PreviousCost;

                //if (__oldBookingRoomResult?.wUseAgencyAllotment == 'Y' || (ParamIn.bData as GetHotelChangeCheckInListResult)?.UseAgencyAllotment == 'Y') {
                //    if (wAction == "ECO" || wAction == "LC") {
                //        if (HotelChangeResult.wAmountChange > 0) {
                //            HotelChangeResult.wAmountChange = -1 * HotelChangeResult.wAmountChange;
                //        }
                //        if (HotelChangeResult.wCostChange > 0) {
                //            HotelChangeResult.wCostChange = -1 * HotelChangeResult.wCostChange;
                //        }
                //    } else {
                //        if (HotelChangeResult.wAmountChange < 0) {
                //            HotelChangeResult.wAmountChange = -1 * HotelChangeResult.wAmountChange;
                //        }
                //        if (HotelChangeResult.wCostChange < 0) {
                //            HotelChangeResult.wCostChange = -1 * HotelChangeResult.wCostChange;
                //        }
                //    }

                //    this.TotalAmount = PreviousAmount + HotelChangeResult.wAmountChange ?? 0;
                //    this.TotalCost = PreviousCost + HotelChangeResult.wCostChange ?? 0;
                //    HotelChangeResult.wTotalCost = this.TotalCost;
                //    HotelChangeResult.wTotalAmount = this.TotalAmount;
                //}

                if (HotelChangeResult.wHotelRoomRid > 0) {
                    if (TotalAmount > 0) {
                        //HotelChangeDateCheckInByBookingRoomIdResultData.wTotalAmount = _totalAmount;
                        IsAmountEnabled = false;
                    } else {
                        IsAmountEnabled = true;
                        //HotelCheckInLstData.ToList().ForEach(x => x.wPrice = ((HotelChangeResult.wTotalAmount / DayOfStay) < 0 ? 0 : (HotelChangeResult.wTotalAmount / DayOfStay)));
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
            if (__isLoaded) {
                HotelCheckInLstData = new ObservableCollection<GetHotelDailyCheckInRecordByRoombookingIdResult>();

                // 房間配額
                var __roomPriceLst = GetRoomPriceLst();
                // 獲取舊的入住記錄（__oldHotelCheckInLst）
                LoadHotelCheckInLst(HotelChangeResult.wRoomBookingRid);

                int dayOfStayCounter = 1;
                DateTime date = NewCheckInDate;
                while (dayOfStayCounter <= DayOfStay) {
                    // 本館酒店
                    if (HotelChangeResult.wHotelRoomRid > 0) {
                        if (__roomPriceLst != null) {
                            var _roomPrice = __roomPriceLst.FirstOrDefault(x => x.wDate == date);
                            if (_roomPrice != null) {
                                // 舊的入住記錄
                                if (date >= HotelChangeResult.wStartDate && date < HotelChangeResult.wEndtDate && __oldHotelCheckInLst.Count > 0) {
                                    var _oldCheckIn = __oldHotelCheckInLst.Find(x => x.wBookingDate == date);
                                    if (_oldCheckIn != null) {
                                        //HotelCheckInLstData.Add(_oldCheckIn);
                                        var newValue = Booking.Helper.Utils.CopyTo<GetHotelDailyCheckInRecordByRoombookingIdResult, GetHotelDailyCheckInRecordByRoombookingIdResult>(_oldCheckIn);
                                        //更改入住日期的早餐选项不影响原来已经确定的记录
                                        //var includeBreakfast = HotelChangeResult.wIncludeBreakfast;
                                        newValue.wIncludeBreakfast = _oldCheckIn.wIncludeBreakfast;
                                        newValue.wPrice = _oldCheckIn.wPrice;
                                        newValue.wCost = _oldCheckIn.wCost;
                                        newValue.wBreakfastPrice = _oldCheckIn.wBreakfastPrice;
                                        newValue.wExtraBedPrice = _oldCheckIn.wExtraBedPrice;
                                        newValue.wExtraBed = _oldCheckIn.wExtraBed;
                                        HotelCheckInLstData.Add(newValue);
                                    } else {
                                        ShowNoRoomMessage();
                                        __update = true;
                                        return;
                                    }
                                } else if (UseExtraAllotment && HotelChangeResult.wUseUpAllotment != 'Y') {
                                    // 使用額外房
                                    CreateHotelCheckIn(_roomPrice, 'Y');
                                } else if (UseExtraAllotment && HotelChangeResult.wUseUpAllotment == 'Y') {
                                    //if (_roomPrice.wAllotmentQty < 1 || _roomPrice.wAllotmentQty <= (_roomPrice.wBookedQty - _roomPrice.wExtraQty)) {
                                    //    CreateHotelCheckIn(_roomPrice, 'Y');
                                    //} else {
                                    //    CreateHotelCheckIn(_roomPrice, 'N');
                                    //}

                                    // 優先使用房間配額，如果沒有才使用額外房
                                    CreateHotelCheckIn(_roomPrice, _roomPrice.wRoomLeftQty > 0 ? 'N' : 'Y');
                                } else {
                                    //if (_roomPrice.wAllotmentQty > 0 && _roomPrice.wAllotmentQty > (_roomPrice.wBookedQty - _roomPrice.wExtraQty)) {
                                    //    CreateHotelCheckIn(_roomPrice, 'N');
                                    //} 
                                    // 房額配額
                                    if (_roomPrice.wRoomLeftQty > 0) {
                                        CreateHotelCheckIn(_roomPrice, 'N');
                                    } else {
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
                this.TotalAmount = HotelCheckInLstData.Sum(x => x.wPrice + x.wBreakfastPrice + x.wExtraBedPrice);
                this.TotalCost = HotelCheckInLstData.Sum(x => x.wCost + x.wBreakfastPrice + x.wExtraBedPrice);
                HotelChangeResult.wTotalAmount = this.TotalAmount;
                HotelChangeResult.wTotalCost = this.TotalCost;
                HotelChangeResult.wAmountChange = TotalAmount - PreviousAmount;
                HotelChangeResult.wCostChange = TotalCost - PreviousCost;
            }
        }

        private void CalculateDayOfStay() {
            int _newDayOfStay = NewCheckInDate == NewCheckOutDate ? 1 : (int)Math.Ceiling((NewCheckOutDate - NewCheckInDate).TotalDays);
            _newDayOfStay = _newDayOfStay < 0 ? 0 : _newDayOfStay;

            var _oldCheckInDate = HotelChangeResult.wStartDate;
            var _oldCheckOutDate = HotelChangeResult.wEndtDate;
            var _oldDayOfStay = _oldCheckInDate == _oldCheckOutDate ? 1 : (int)Math.Ceiling((_oldCheckOutDate - _oldCheckInDate).TotalDays);

            DayOfStay = _newDayOfStay;
            DayOfStayChange = _newDayOfStay - _oldDayOfStay;

            if (NewCheckInDate == HotelChangeResult.wStartDate && NewCheckOutDate == HotelChangeResult.wEndtDate) {
                DateChange = string.Empty;
            } else if (NewCheckInDate > HotelChangeResult.wStartDate) {
                DateChange = HotelChangeResult.wStartDate.ToShortDateString() + Lang.txtDateTo + NewCheckInDate.ToShortDateString();
            } else if (NewCheckInDate < HotelChangeResult.wStartDate) {
                DateChange = NewCheckInDate.ToShortDateString() + Lang.txtDateTo + HotelChangeResult.wStartDate.ToShortDateString();
            } else if (NewCheckOutDate < HotelChangeResult.wEndtDate) {
                DateChange = NewCheckOutDate.ToShortDateString() + Lang.txtDateTo + HotelChangeResult.wEndtDate.ToShortDateString();
            } else if (NewCheckOutDate > HotelChangeResult.wEndtDate) {
                DateChange = HotelChangeResult.wEndtDate.ToShortDateString() + Lang.txtDateTo + NewCheckOutDate.ToShortDateString();
            }

            if (wAction == "C") {
                DateChange = HotelChangeResult.wStartDate.ToShortDateString() + Lang.txtDateTo + HotelChangeResult.wEndtDate.ToShortDateString();
                DayOfStayChange = DayOfStay;
            } else if (wAction == "RF") {
                DayOfStay = 0;
                DayOfStayChange = (int)Math.Ceiling((NewCheckOutDate - HotelChangeResult.wEndtDate).TotalDays);
            }
        }

        //private decimal CalculateTotalAmount(ref GetRoomPricingDetailsByRoomIdAllotmentIdResult roomPrice) {
        //    if (HotelChangeResult.wIncludeBreakfast == 'Y') {
        //        TotalAmount += roomPrice.wBreakfastPrice;
        //        HotelChangeResult.wAmountChange = HotelChangeResult.wAmountChange + roomPrice.wBreakfastPrice;
        //        return roomPrice.wRoomPrice + roomPrice.wBreakfastPrice;
        //    } else {
        //        return roomPrice.wRoomPrice;
        //    }
        //}

        private void CreateHotelCheckIn(GetRoomPricingDetailsByRoomIdAllotmentIdResult roomPrice, char pIsExtraRoom) {
            HotelCheckInLstData.Add(new GetHotelDailyCheckInRecordByRoombookingIdResult() {
                wAgencyRoom = 'N',
                wAllotmentGroupRid = roomPrice.wAllotmentGroupRid,
                wAllotmentType = HotelChangeResult.wAllotmentName,
                wBookingDate = roomPrice.wDate,
                wHotelRid = HotelChangeResult.wHotelRid,
                wRoomRid = roomPrice.wRoomRid,
                wCurrCode = HotelChangeResult.wCurrCode,
                wRoomNo = HotelChangeResult.wRoomNo,
                wUpdBy = base.UpdateUserRid ?? 0,
                wDismiss = 'N',
                wExtent = wAction == "EX" ? 'Y' : 'N',//只有选中“续房”才是Y，其它情况都不是
                wStatus = 'A',
                wIncludeBreakfast = HotelChangeResult.wIncludeBreakfast == 'Y' ? 'Y' : 'N',
                wExtraRoom = pIsExtraRoom,
                wCrtDt = Utils.Now,
                wCName = LoginInfo.wUserId,
                wPrice = roomPrice.wRoomPrice,
                wCost = roomPrice.wRoomCost,
                wBreakfastPrice = HotelChangeResult.wIncludeBreakfast == 'Y' ? roomPrice.wBreakfastPrice : 0,
                wExtraBedPrice = HotelChangeResult.wIsExtraBed == 'Y' ? roomPrice.wExtraBedPrice : 0,
                wExtraBed = HotelChangeResult.wIsExtraBed == 'Y' ? 'Y' : 'N'
            });
        }

        private void CreateHotelCheckInForAgencyHotel(DateTime date) {
            HotelCheckInLstData.Add(new GetHotelDailyCheckInRecordByRoombookingIdResult() {
                wAgencyRoom = 'Y',
                wAllotmentGroupRid = -1,
                wBookingDate = date,
                wHotelRid = HotelChangeResult.wHotelRid,
                wRoomRid = -1,
                wCurrCode = HotelChangeResult.wCurrCode,
                wRoomNo = HotelChangeResult.wRoomNo,
                wUpdBy = base.UpdateUserRid ?? 0,
                wDismiss = 'N',
                wExtent = wAction == "EX" ? 'Y' : 'N',  //只有选中“续房”才是Y，其它情况都不是
                wStatus = 'A',
                wPrice = 0,
                wCost = 0,
                wBreakfastPrice = 0,
                wExtraBedPrice = 0,
                wExtraBed = HotelChangeResult.wIsExtraBed == 'Y' ? 'Y' : 'N',
                wIncludeBreakfast = HotelChangeResult.wIncludeBreakfast == 'Y' ? 'Y' : 'N',
                wExtraRoom = 'N',
                wCrtDt = Utils.Now,
                wCName = LoginInfo.wUserId
            });
        }

        private void UpdateDatePicker() {
            if (HotelChangeResult.wHotelRoomRid > 0) {
                AllotmentGroup = HotelChangeResult.wAllotmentRid.ToString();
            }

            __update = false;
            NewCheckInEndDate = null;
            NewCheckInStartDate = null;
            NewCheckOutStartDate = null;
            NewCheckOutEndDate = null;
            __update = true;

            switch (wAction) {
                case "LC": // 延遲入住
                    IsNewCheckInDateEnabled = ParamIn.bActionType == ActionType.INSERT;
                    IsNewCheckOutDateEnabled = false;
                    NewCheckInStartDate = HotelChangeResult.wStartDate.AddDays(1);
                    NewCheckInEndDate = HotelChangeResult.wEndtDate.AddDays(-1);
                    break;

                case "ECI": // 提前入住
                    IsNewCheckInDateEnabled = ParamIn.bActionType == ActionType.INSERT;
                    IsNewCheckOutDateEnabled = false;
                    NewCheckInEndDate = HotelChangeResult.wStartDate;
                    break;

                case "ECO": // 提前退房
                    IsNewCheckInDateEnabled = false;
                    IsNewCheckOutDateEnabled = ParamIn.bActionType == ActionType.INSERT;
                    NewCheckOutStartDate = HotelChangeResult.wStartDate.AddDays(1);
                    NewCheckOutEndDate = HotelChangeResult.wEndtDate.AddDays(-1);
                    break;

                case "EX": // 續房
                    IsNewCheckInDateEnabled = false;
                    IsNewCheckOutDateEnabled = ParamIn.bActionType == ActionType.INSERT;
                    NewCheckOutStartDate = HotelChangeResult.wEndtDate.AddDays(1);
                    break;

                default:
                    IsNewCheckInDateEnabled = false;
                    IsNewCheckOutDateEnabled = false;
                    break;
            }
        }

        private async Task LoadUcStrCounterAndAccountVM() {
            if (HotelChangeResult != null) {
                UcStrCounterAndAccountVM.IsEditMode = true;
                UcStrCounterAndAccountVM.UcAgentVM.IncludeTerminate = "Y";
                UcStrCounterAndAccountVM.UcAgentVM1.IncludeTerminate = "Y";
                await UcStrCounterAndAccountVM.SetServiceCounterAndAccount(
                    HotelChangeResult.wDebitCounterRid,
                    HotelChangeResult.wReqCounterRid,
                    HotelChangeResult.wReqAgentCodeIn,
                    HotelChangeResult.wDebitAgentCodeIn,
                    HotelChangeResult.wAsstBooker,
                    HotelChangeResult.wAssBookerTel,
                    HotelChangeResult.wReqCustomerRid,
                    HotelChangeResult.wReqDepartment,
                    HotelChangeResult.wReqUserRid,
                    HotelChangeResult.wDebitCustomerRid,
                    HotelChangeResult.wApprovalAgentCodeIn,
                    HotelChangeResult.wCoordinator,
                    HotelChangeResult.wIsUser,
                    HotelChangeResult.wUser,
                    HotelChangeResult.wAsstBookerEmail,
                    HotelChangeResult.wDeptFollwedCd,
                    HotelChangeResult.wStaffFollwedRid,
                    HotelChangeResult.wStaffTelephone,
                    HotelChangeResult.wOwnerAuthTelephone,
                    0);
                UcStrCounterAndAccountVM.UcAgentVM.IncludeTerminate = string.Empty;
                UcStrCounterAndAccountVM.UcAgentVM1.IncludeTerminate = string.Empty;

                UcStrCounterAndAccountVM.wClientRequested = HotelChangeResult.wReqCustomerRid.ToString();
                UcStrCounterAndAccountVM.wDebitClientAccount = HotelChangeResult.wDebitCustomerRid.ToString();
                UcStrCounterAndAccountVM.wStaffRequested = HotelChangeResult.wReqUserRid.ToString();
                UcStrCounterAndAccountVM.wAssistantBookerPhn = HotelChangeResult.wAssBookerTel;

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

        private bool ShowNoRoomMessage() {
            if (ParamIn.bActionType != ActionType.UPDATE)
                ShowMessage(DialogType.Information, Lang.global_NoRoomsAvailableMsg);

            return ParamIn.bActionType == ActionType.UPDATE;
        }

        private void KeepOldResult() {
            // For SMS Checking
            __oldHotelChangeResult = (GetHotelChangeDateCheckInByBookingRoomIdResult)Utils.CloneObject(HotelChangeResult);
            __oldHotelChangeResult.wIncludeBreakfast = __oldHotelChangeResult.wIncludeBreakfast == 'Y' ? 'Y' : 'N';

            PreviousAmount = HotelChangeResult.wTotalAmount;
            PreviousCost = HotelChangeResult.wTotalCost;
        }
        #endregion

        #region Compare and Validate
        private bool CheckRoomNumber() {
            try {
                //房号，酒店，时间不为空
                if (!string.IsNullOrEmpty(__oldBookingRoomResult?.wRoomNo) && __oldBookingRoomResult.wHotelRid > 0 && NewCheckInDate != null && NewCheckOutDate != null) {
                    var _rt = new GetRoomNoRt() {
                        pFromDt = NewCheckInDate,
                        pToDt = NewCheckOutDate,
                        pRoomNo = __oldBookingRoomResult.wRoomNo,
                        pHotelRid = __oldBookingRoomResult.wHotelRid,
                        pBookingRoomRid = __oldBookingRoomResult.RowID,
                        bIp = LoginInfo.wCurrentIp

                    };

                    var _rp = __repository.CheckRoomNo(_rt);
                    if (_rp.wLst.Count() > 0 && _rp.wLst[0].wCount > 0) {
                        return true;
                    }
                }
            } catch (Exception) {

            }

            return false;
        }

        private bool CompareHotelChangeData() {
            if (HotelChangeResult == null)
                return false;

            if (HotelChangeResult.wRemark != __oldHotelChangeResult.wRemark)
                return true;
            else if (HotelChangeResult.UseBlackCard != __oldHotelChangeResult.UseBlackCard)
                return true;
            else if (HotelChangeResult.wOrderNo != __oldHotelChangeResult.wOrderNo)
                return true;
            else if (__oldHotelChangeResult.wIncludeBreakfast != (IsIncludeBreakFast ? 'Y' : 'N'))
                return true;
            else if (HotelChangeResult.wCashReceiptNo != __oldHotelChangeResult.wCashReceiptNo)
                return true;

            return false;
        }

        private bool BeforeSaveResult() {
            if (string.IsNullOrWhiteSpace(wAction)) {
                ShowMessage(DialogType.Information, Lang.global_SelectAction);
                return false;
            }

            if (ParamIn.bActionType == ActionType.INSERT) {
                if (__oldHotelChangeResult.wNewStartDate == NewCheckInDate && __oldHotelChangeResult.wNewEndDate == NewCheckOutDate) {
                    ShowMessage(DialogType.Caution, Lang.wChangeCheckDate);
                    return false;
                }

                if ((wAction == "ECI" && NewCheckInDate > __oldHotelChangeResult.wNewStartDate) || (wAction == "LC" && (NewCheckInDate <= __oldHotelChangeResult.wNewStartDate || NewCheckInDate >= __oldHotelChangeResult.wNewEndDate))) {
                    ShowMessage(DialogType.Caution, Lang.txtMsgEditCheckInDate);
                    return false;
                }

                if (wAction == "EX" && NewCheckOutDate < __oldHotelChangeResult.wNewEndDate) {
                    ShowMessage(DialogType.Caution, Lang.txtMsgEditCheckOutDate);
                    return false;
                }

                // 入住記錄必須等於入住天數
                if (this.HotelCheckInLst?.Count != this.DayOfStay) {
                    ShowMessage(DialogType.Error, Lang.txtHotelCheckInNotMatchDayOfStay);
                    return false;
                }

                //只有新增的时候才可以修改入住和退房时间并且是提前入住和续房，才需要check房号
                if ((wAction == "ECI" || wAction == "EX") && CheckRoomNumber()) {
                    ShowMessage(DialogType.Caution, Lang.wRoomNumber);
                    return false;
                }

                if (UseExtraAllotment && HotelCheckInLst?.Count > 0) {
                    // 未输入金额
                    if (HotelCheckInLst.Count(item => item.wOldRecord != true) != HotelCheckInLst.Count(item => item.wOldRecord != true && item.wPrice > 0)) {
                        if (MessageBox.Show(string.Format(Lang.msg_SaveFieldInputMissing, Lang.wCheckInRecord + Lang.wAmount), Lang.global_txtAskConfirm, MessageBoxButton.OKCancel) != MessageBoxResult.OK) {
                            return false;
                        }
                    }

                    // 未输入成本
                    if (HotelCheckInLst.Count(item => item.wOldRecord != true) != HotelCheckInLst.Count(item => item.wOldRecord != true && item.wCost > 0)) {
                        if (MessageBox.Show(string.Format(Lang.msg_SaveFieldInputMissing, Lang.wCheckInRecord + Lang.wCost), Lang.global_txtAskConfirm, MessageBoxButton.OKCancel) != MessageBoxResult.OK) {
                            return false;
                        }
                    }
                }
            }

            if (string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wCoordinator)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingRoom, " " + Lang.wCoordinator)));
                return false;
            }

            if (string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wUser)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingRoom, " " + Lang.wUser)));
                return false;
            }

            var _roomDepositDebitDate = string.Empty;
            var _roomDepositAmt = string.Empty;
            var _roomOldDepositDebitDate = string.Empty;

            if (!string.IsNullOrWhiteSpace(ParamIn?.bMsg)) {
                var str = ParamIn.bMsg.Split(',');
                _roomDepositDebitDate = str[0]; //房間按金日期
                _roomDepositAmt = str[1]; //房間按金
                _roomOldDepositDebitDate = str[2];//房間在db的按金日期
            }

            //添加取消按金日期的判斷
            if (!string.IsNullOrWhiteSpace(ParamIn?.bMsg) && !string.IsNullOrEmpty(_roomOldDepositDebitDate) && Convert.ToDecimal(_roomDepositAmt) > 0
                && HotelChangeResult.wDebitDate != null && Convert.ToDateTime(_roomOldDepositDebitDate).Date > Convert.ToDateTime(HotelChangeResult.wDebitDate).Date) {
                ShowMessage(DialogType.Caution, Lang.msgCancelDepositError);
                return false;
            }

            if (!string.IsNullOrWhiteSpace(ParamIn?.bMsg) && !string.IsNullOrEmpty(_roomDepositDebitDate) && Convert.ToDecimal(_roomDepositAmt) > 0
            && HotelChangeResult.wDebitDate != null && Convert.ToDateTime(_roomDepositDebitDate).Date != Convert.ToDateTime(HotelChangeResult.wDebitDate).Date) {
                if (MessageBox.Show(Lang.msg_DifferenceDates_IsChangeCheckIn, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel) == MessageBoxResult.OK) {
                    if ((HotelChangeResult.wPaymentMethod == "GC" || HotelChangeResult.wPaymentMethod == "RC0") && UcStrCounterAndAccountVM.SelectedStaffReq == null) {
                        ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wStaffReqForBooking)));
                        return false;
                    } else {
                        return true;
                    }
                } else {
                    return false;
                }
            }

            if (ParamIn.bActionType == ActionType.UPDATE || MessageBox.Show(Lang.msg_ConfirmChangeCheckIn, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel) == MessageBoxResult.OK) {
                if ((HotelChangeResult.wPaymentMethod == "GC" || HotelChangeResult.wPaymentMethod == "RC0") && UcStrCounterAndAccountVM.SelectedStaffReq == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wStaffReqForBooking)));
                    return false;
                } else {
                    return true;
                }
            } else {
                return false;
            }
        }
        #endregion
    }
}