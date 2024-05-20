using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Input;
using CRM.Booking.BookingService;
using CRM.Booking.Helper;
using CRM.Booking.Model;
using CRM.Booking.Service;
using CRM.Booking.View;
using CRM.Booking.View.UserControls;
using CRM.Booking.ViewModel.UserControls;
using CRM.Share.Global.OptionLst;
using CRM.Share.Model;
using CRM.Share.ShareService;
using CRM.Share.View;
using CRM.Share.View.Popup;
using CRM.Share.ViewModel.UserControls;
using GalaSoft.MvvmLight.Command;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;

namespace CRM.Booking.ViewModel {
    public class RoomBookingDtlViewModel : BookingBase {
        #region CLEAN UP
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucStrCounterAndAccountVM != null) {
                __ucStrCounterAndAccountVM.PropertyChanged -= UcStrCounterAndAccountVM_PropertyChanged;
                __ucStrCounterAndAccountVM.UcAgentVM.PropertyChanged -= UcStrCounterAndAccountVM_UcAgentVM_PropertyChanged;
                __ucStrCounterAndAccountVM.Cleanup();
            }

            if (__ucAdditionalExpensesLstVM != null) {
                __ucAdditionalExpensesLstVM.Cleanup();
            }

            if (__ucDebitDateVM != null) {
                __ucDebitDateVM.Cleanup();
            }

            if (__ucTaskSheetLstVM != null) {
                __ucTaskSheetLstVM.Cleanup();
            }

            if (__ucTravelPackageVM != null) {
                __ucTravelPackageVM.Cleanup();
            }

            if (__ucBookingRelatedExpTranLstVM != null) {
                __ucBookingRelatedExpTranLstVM.Cleanup();
            }

            if (__ucDocumentLstVM != null) {
                __ucDocumentLstVM.Cleanup();
            }

            if (__ucCashTransferVM != null) {
                __ucCashTransferVM.Cleanup();
            }

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<RoomBookingDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region PRIVATE FIELDS
        // 因为在Add new后立即完成后再修改入住日期，会修改ActionType，这样会导致ParamIn.ActionType修改，而影响到LoadBookingData的错误判断
        // 首次进入此页面时的ActionType，在Preload设置此值，      
        // private ActionType? elderActionType; // need to remove

        private string __oldBookingStatus = "P"; // 订单Get到数据后，Save后的状态，Save时此值需要回传，除了LoadBookingRoomDataCallback，其他地方禁止设置此值 

        private string __nonceGuid = Guid.NewGuid().ToString();
        private string __originalBookingStatus = string.Empty;

        private string __chargeGuid = string.Empty;

        private IBookingRepository __repository;

        private GetBookingResult __oldBookingResult;
        private GetBookingRoomByBookingRidResult __oldBookingRoomResult;
        private GetHotelDailyCheckInRecordByRoombookingIdResult[] __oldHotelChangeCheckInLst;
        private List<GetPassengerByBookingRidResult> __oldPassengerLst;

        private List<SetPassengerTravelDocResult> __setPassengerTravelDocLst;
        private ReadOnlyCollection<GetProgramAgentLstResult> __programAgentLst;
        #endregion

        #region PROPERTY
        private UcStrCounterAndAccountViewModel __ucStrCounterAndAccountVM;
        public UcStrCounterAndAccountViewModel UcStrCounterAndAccountVM {
            get {
                if (__ucStrCounterAndAccountVM == null) {
                    __ucStrCounterAndAccountVM = new UcStrCounterAndAccountViewModel(Visibility.Visible, false, false) {
                        IsAutoCompleteCoordinator = true
                    };
                    __ucStrCounterAndAccountVM.PropertyChanged += UcStrCounterAndAccountVM_PropertyChanged;
                    __ucStrCounterAndAccountVM.UcAgentVM.PropertyChanged += UcStrCounterAndAccountVM_UcAgentVM_PropertyChanged;
                }

                return __ucStrCounterAndAccountVM;
            }
        }

        private UcTaskSheetLstViewModel __ucTaskSheetLstVM;
        public UcTaskSheetLstViewModel UcTaskSheetLstVM {
            get { return __ucTaskSheetLstVM ?? (__ucTaskSheetLstVM = new UcTaskSheetLstViewModel()); }
        }

        private UcTravelPackageViewModel __ucTravelPackageVM;
        public UcTravelPackageViewModel UcTravelPackageVM {
            get {
                if (__ucTravelPackageVM == null) {
                    __ucTravelPackageVM = new UcTravelPackageViewModel();
                    __ucTravelPackageVM.PropertyChanged += UcTravelPackageVM_PropertyChanged;
                }

                return __ucTravelPackageVM;
            }
        }

        private UcAdditionalExpensesLstViewModel __ucAdditionalExpensesLstVM;
        public UcAdditionalExpensesLstViewModel UcAdditionalExpensesLstVM {
            get {
                if (__ucAdditionalExpensesLstVM == null) {
                    __ucAdditionalExpensesLstVM = new UcAdditionalExpensesLstViewModel();
                    __ucAdditionalExpensesLstVM.wOtherExpText = Lang.wRoomExp;
                    __ucAdditionalExpensesLstVM.AddAdditonalExpensesCmd = new RelayCommand(AddAdditonalExpense);
                    __ucAdditionalExpensesLstVM.EditAdditionalExpCmd = new RelayCommand<object>(EditAdditonalExpense);
                    __ucAdditionalExpensesLstVM.DeleteAdditionalExpCmd = new RelayCommand<object>(DeleteAdditonalExpense);
                }

                return __ucAdditionalExpensesLstVM;
            }
        }

        private UcBookingRelatedExpTranLstViewModel __ucBookingRelatedExpTranLstVM;
        public UcBookingRelatedExpTranLstViewModel UcBookingRelatedExpTranVM {
            get { return __ucBookingRelatedExpTranLstVM ?? (__ucBookingRelatedExpTranLstVM = new UcBookingRelatedExpTranLstViewModel()); }
        }

        private UcCashTransferViewModel __ucCashTransferVM;
        public UcCashTransferViewModel UcCashTransferVM {
            get {
                if (__ucCashTransferVM == null) {
                    __ucCashTransferVM = new UcCashTransferViewModel();
                    __ucCashTransferVM.AddCashTransferCmd = new RelayCommand(AddCashTransfer);
                    __ucCashTransferVM.EditCashTransferCmd = new RelayCommand<object>(EditCashTransfer);
                }

                return __ucCashTransferVM;
            }
        }

        public UcDebitDateViewModel __ucDebitDateVM;
        public UcDebitDateViewModel UcDebitDateVM {
            get { return __ucDebitDateVM ?? (__ucDebitDateVM = new UcDebitDateViewModel()); }
        }

        private UcDocumentLstViewModel __ucDocumentLstVM;
        public UcDocumentLstViewModel UcDocumentLstVM {
            get { return __ucDocumentLstVM ?? (__ucDocumentLstVM = new UcDocumentLstViewModel()); }
        }

        private GetBookingResult __bookingResult;
        public GetBookingResult BookingResult {
            get { return __bookingResult ?? (__bookingResult = new GetBookingResult()); }
            set { Set(() => BookingResult, ref __bookingResult, value); }
        }

        private GetBookingHotelByBookingRidResult __bookingHotelResult;
        public GetBookingHotelByBookingRidResult BookingHotelResult {
            get { return __bookingHotelResult ?? (__bookingHotelResult = new GetBookingHotelByBookingRidResult()); }
            set { Set(() => BookingHotelResult, ref __bookingHotelResult, value); }
        }

        private GetBookingRoomByBookingRidResult __bookingRoomResult;
        public GetBookingRoomByBookingRidResult BookingRoomResult {
            get {
                if (__bookingRoomResult == null) {
                    __bookingRoomResult = new GetBookingRoomByBookingRidResult();
                    __bookingRoomResult.PropertyChanged += BookingRoomResult_PropertyChanged;
                }
                
                return __bookingRoomResult;
            }
            set {
                if (__bookingRoomResult != null) {
                    __bookingRoomResult.PropertyChanged -= BookingRoomResult_PropertyChanged;
                }

                if (value != null) {
                    value.PropertyChanged -= BookingRoomResult_PropertyChanged;
                    value.PropertyChanged += BookingRoomResult_PropertyChanged;
                }

                Set(() => BookingRoomResult, ref __bookingRoomResult, value);
            }
        }

        private ObservableCollection<GetPassengerByBookingRidResult> __passengerLst;
        public ObservableCollection<GetPassengerByBookingRidResult> PassengerLst {
            get { return __passengerLst ?? (__passengerLst = new ObservableCollection<GetPassengerByBookingRidResult>()); }
            set { Set(() => PassengerLst, ref __passengerLst, value); }
        }

        // 入住記錄
        private ObservableCollection<GetHotelDailyCheckInRecordByRoombookingIdResult> __hotelCheckInLst;
        public ObservableCollection<GetHotelDailyCheckInRecordByRoombookingIdResult> HotelCheckInLst {
            get { return __hotelCheckInLst ?? (__hotelCheckInLst = new ObservableCollection<GetHotelDailyCheckInRecordByRoombookingIdResult>()); }
            set { Set(() => HotelCheckInLst, ref __hotelCheckInLst, value); }
        }

        // 更改入住記錄
        private ObservableCollection<GetHotelChangeCheckInListByRoomBookingRIdResult> __hotelChangeLst;
        public ObservableCollection<GetHotelChangeCheckInListByRoomBookingRIdResult> HotelChangeLst {
            get { return __hotelChangeLst ?? (__hotelChangeLst = new ObservableCollection<GetHotelChangeCheckInListByRoomBookingRIdResult>()); }
            set { Set(() => HotelChangeLst, ref __hotelChangeLst, value); }
        }

        private GetDocumentByRefTable_ShareRt __getDocumentByRefTableRt;
        public GetDocumentByRefTable_ShareRt GetDocumentByRefTableRt {
            get { return __getDocumentByRefTableRt ?? (__getDocumentByRefTableRt = UcDocumentLstVM.GetDocumentByRefTableRt); }
        }

        private GetTaskSheetLst_Base_ShareRt __taskSheetLstRt;
        public GetTaskSheetLst_Base_ShareRt TaskSheetLstRt {
            get { return __taskSheetLstRt ?? (__taskSheetLstRt = UcTaskSheetLstVM.TaskSheetLstRt); }
        }

        private ObservableCollection<Option> __companyLst;
        public ObservableCollection<Option> CompanyLst {
            get { return __companyLst; }
            set { Set(() => CompanyLst, ref __companyLst, value); }
        }

        private ObservableCollection<Option> __paymentMethodLst;
        public ObservableCollection<Option> PaymentMethodLst {
            get { return __paymentMethodLst; }
            set { Set(() => PaymentMethodLst, ref __paymentMethodLst, value); }
        }

        private ObservableCollection<Option> __giftReasonLst;
        public ObservableCollection<Option> GiftReasonLst {
            get { return __giftReasonLst; }
            set { Set(() => GiftReasonLst, ref __giftReasonLst, value); }
        }

        private ObservableCollection<Option> __supplierLst;
        public ObservableCollection<Option> SupplierLst {
            get { return __supplierLst; }
            set { Set(() => SupplierLst, ref __supplierLst, value); }
        }

        // 包含wStatus = 'T'的部份，但是IsEnable=false, Provider自動過濾掉
        private ObservableCollection<Option> __hotelLst;
        public ObservableCollection<Option> HotelLst {
            get { return __hotelLst ?? (__hotelLst = new ObservableCollection<Option>()); }
            set { Set(() => HotelLst, ref __hotelLst, value); }
        }

        // 包含wStatus = 'T'的部份，但是IsEnable=false, Provider自動過濾掉
        private ObservableCollection<Option> __roomLst;
        public ObservableCollection<Option> RoomLst {
            get { return __roomLst ?? (__roomLst = new ObservableCollection<Option>()); }
            set { Set(() => RoomLst, ref __roomLst, value); }
        }

        // 包含wStatus = 'T'的部份，但是IsEnable=false, Provider自動過濾掉
        private ObservableCollection<Option> __allotmentRoomLst;
        public ObservableCollection<Option> AllotmentRoomLst {
            get { return __allotmentRoomLst ?? (__allotmentRoomLst = new ObservableCollection<Option>()); }
            set { Set(() => AllotmentRoomLst, ref __allotmentRoomLst, value); }
        }

        private ObservableCollection<Option> __roomExpenseStateLst;
        public ObservableCollection<Option> RoomExpenseStateLst {
            get { return __roomExpenseStateLst; }
            set { Set(() => RoomExpenseStateLst, ref __roomExpenseStateLst, value); }
        }

        private ObservableCollection<Option> __bedTypeLst;
        public ObservableCollection<Option> BedTypeLst {
            get { return __bedTypeLst; }
            set { Set(() => BedTypeLst, ref __bedTypeLst, value); }
        }

        private ObservableCollection<Option> __keyCollectionMethodLst;
        public ObservableCollection<Option> KeyCollectionMethodLst {
            get { return __keyCollectionMethodLst; }
            set { Set(() => KeyCollectionMethodLst, ref __keyCollectionMethodLst, value); }
        }

        private ObservableCollection<Option> __programLst;
        public ObservableCollection<Option> ProgramLst {
            get { return __programLst; }
            set { Set(() => ProgramLst, ref __programLst, value); }
        }


        private Option __selectedVIPCompany;
        public Option SelectedVIPCompany {
            get { return __selectedVIPCompany; }
            set {
                Set(() => SelectedVIPCompany, ref __selectedVIPCompany, value);
                BookingRoomResult.wVIPCompNo = (value?.Key).TryParse<int>();
            }
        }

        private string __vipCompanyName;
        public string VIPCompanyName {
            get { return __vipCompanyName; }
            set { Set(() => VIPCompanyName, ref __vipCompanyName, value); }
        }

        private Option __selectedSupplier;
        public Option SelectedSupplier {
            get { return __selectedSupplier; }
            set {
                Set(() => SelectedSupplier, ref __selectedSupplier, value);
                BookingRoomResult.wTravelAgencyRid = (value?.Key).TryParse<long>();
            }
        }

        private Option __selectedHotel;
        public Option SelectedHotel {
            get { return __selectedHotel; }
            set {
                Set(() => SelectedHotel, ref __selectedHotel, value);
                if (value == null) {
                    BookingRoomResult.wHotelRid = -1;
                } else {
                    BookingRoomResult.wHotelRid = (value?.Key).TryParse<long>();

                    // 更換了酒店，重新獲取房間配額
                    this.LoadRoomAllotment();
                    // 計算房間入住記錄總值
                    this.CalculateAmount();

                    if (UseAgencyAllotment) {
                        IsUseUpAllotment = 'N';
                        IsTotalAmountEnable = false;
                        UseExtraAllotment = false;
                        SelectedAllotmentRoom = null;
                    }
                }
            }
        }

        private Option __selectedRoom;
        public Option SelectedRoom {
            get { return __selectedRoom; }
            set {
                var oldValue = __selectedRoom;
                Set(() => SelectedRoom, ref __selectedRoom, value);
                if (value != null) {
                    //选择前后房间类型的Key不一样时才执行更新操作，因为前后两个value可能不一样，但key是一样的（房间类型一样）
                    if (oldValue?.Key != value.Key) {
                        BookingRoomResult.wHotelRoomRid = (value.Key).TryParse<long>(-1);
                        CalculateAmount();
                    }
                } else {
                    BookingRoomResult.wHotelRoomRid = -1;
                    CalculateAmount();
                }
            }
        }

        private Option __selectedAllotmentRoom;
        public Option SelectedAllotmentRoom {
            get { return __selectedAllotmentRoom; }
            set {
                Set(() => SelectedAllotmentRoom, ref __selectedAllotmentRoom, value);
                if (value != null) {
                    AllotmentGroupRid = (value.Key).TryParse<long>(-1);
                    LoadHotelRoomData(); // ?
                } else {
                    RoomLst = null;
                    SelectedRoom = null;
                    AllotmentGroupRid = -1;
                }
            }
        }

        private Option __selectedProgram;
        public Option SelectedProgram {
            get { return __selectedProgram; }
            set {
                Set(() => SelectedProgram, ref __selectedProgram, value);
                BookingResult.wProgramCentreRid = (value?.Key).TryParse<long>();
            }
        }

        private long __allotmentGroupRid;
        public long AllotmentGroupRid {
            get { return __allotmentGroupRid; }
            set { Set(() => AllotmentGroupRid, ref __allotmentGroupRid, value); }
        }

        private string __supplierName;
        public string SupplierName {
            get { return __supplierName; }
            set { Set(() => SupplierName, ref __supplierName, value); }
        }

        private string __hotelName;
        public string HotelName {
            get { return __hotelName; }
            set { Set(() => HotelName, ref __hotelName, value); }
        }

        private string __allotmentRoomName;
        public string AllotmentRoomName {
            get { return __allotmentRoomName; }
            set { Set(() => AllotmentRoomName, ref __allotmentRoomName, value); }
        }

        private string __roomName;
        public string RoomName {
            get { return __roomName; }
            set { Set(() => RoomName, ref __roomName, value); }
        }

        private DateTime __checkInDate;
        public DateTime CheckInDate {
            get { return __checkInDate; }
            set {
                Set(() => CheckInDate, ref __checkInDate, value.Date == DateTime.MinValue ? __checkInDate : value.Date);
                // 如果入住日期大於等於退房日期，退房日期 = 入住日期 + 1天
                if (CheckInDate >= CheckOutDate)
                    CheckOutDate = CheckInDate.AddDays(1);

                CalculateDayOfStay();
                CalculateAmount();
            }
        }

        private DateTime __checkOutDate;
        public DateTime CheckOutDate {
            get { return __checkOutDate.Date; }
            set {
                Set(() => CheckOutDate, ref __checkOutDate, value.Date == DateTime.MinValue ? __checkOutDate : value.Date);
                // 如果退房日期小於等於入住日期，入住日期 = 退房日期 - 1天
                if (CheckOutDate <= CheckInDate)
                    CheckInDate = CheckOutDate.AddDays(-1);

                CalculateDayOfStay();
                CalculateAmount();
            }
        }

        private int __dayOfStay;
        public int DayOfStay {
            get { return __dayOfStay; }
            set { Set(() => DayOfStay, ref __dayOfStay, value); }
        }

        private decimal __totalAmount;
        public decimal TotalAmount {
            get { return __totalAmount; }
            set {
                Set(() => TotalAmount, ref __totalAmount, value);
                SetExpAmt();
            }
        }


        

        private decimal __totalCost;
        public decimal TotalCost {
            get { return __totalCost; }
            set { Set(() => TotalCost, ref __totalCost, value); }
        }

        private string __paymentMethod;
        public string PaymentMethod {
            get { return __paymentMethod; }
            set {
                var _oldValue = __paymentMethod;

                Set(() => PaymentMethod, ref __paymentMethod, value);
                SetExpAmt();

                if (PaymentMethod == "GC" || PaymentMethod == "RC0") {
                    IsVisPaymentMethod_DC = Visibility.Collapsed;
                    IsVisPaymentMethod_GC_RC0 = Visibility.Visible;
                } else if (PaymentMethod == "DA" || PaymentMethod == "DC") {
                    IsVisPaymentMethod_DC = Visibility.Visible;
                    IsVisPaymentMethod_GC_RC0 = Visibility.Collapsed;
                } else {
                    IsVisPaymentMethod_DC = Visibility.Collapsed;
                    IsVisPaymentMethod_GC_RC0 = Visibility.Collapsed;

                    // 初始化時不能把此值設置為空
                    // 如果選擇旅遊套票，付款方式選擇了‘公司送客’，送客原因會出不來
                    if (!IsInitState) {
                        BookingResult.wGiftReasonCd = string.Empty;
                    }
                }

                // Program付款方式Lock住扣數戶口唔比改
                if (!this.IsInitState) {
                    this.UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = this.PaymentMethod != "PR";
                }

                // 由Program付款方式切換到其他付款方式，扣數戶口自動切換回使用戶口
                if (_oldValue == "PR" && value != "PR" && !this.IsInitState) {
                    this.SelectedProgram = null;
                    UcStrCounterAndAccountVM.UcAgentVM1.wAgentCode = UcStrCounterAndAccountVM.UcAgentVM.AgentData?.wAgentCode_Old;
                    UcStrCounterAndAccountVM.UcAgentVM1.wAgentCodeIn = null;
                }

                // 由其他付款方式切換到Program付款方式，扣數戶口自動切換回公司戶口，默認選中首個Program ID
                if (_oldValue != "PR" && value == "PR" && !this.IsInitState) {
                    this.SetProgramPaymentMethodValue();
                }
            }
        }

        private bool __isUseUpAllotmentEnable = true;
        public bool IsUseUpAllotmentEnable {
            get { return __isUseUpAllotmentEnable; }
            set { Set(() => IsUseUpAllotmentEnable, ref __isUseUpAllotmentEnable, value); }
        }

        // 用盡房額
        private char __isUseUpAllotment = 'N';
        public char IsUseUpAllotment {
            get { return __isUseUpAllotment; }
            set {
                Set(() => IsUseUpAllotment, ref __isUseUpAllotment, value);
                CalculateAmount();
            }
        }

        // 使用額外房
        private bool __useExtraAllotment;
        public bool UseExtraAllotment {
            get { return __useExtraAllotment; }
            set {
                Set(() => UseExtraAllotment, ref __useExtraAllotment, value);

                if (value) {
                    CalculateAmount();
                } else {
                    IsUseUpAllotment = 'N';
                }
            }
        }

        // 外館房
        private bool __useAgencyAllotment;
        public bool UseAgencyAllotment {
            get { return __useAgencyAllotment; }
            set {
                Set(() => UseAgencyAllotment, ref __useAgencyAllotment, value);
                CalculateAmount();
                DisplayRoomAllotment = !UseAgencyAllotment;
                if (UseAgencyAllotment) {
                    IsTotalAmountEnable = false;
                    UseExtraAllotment = false;
                    IsUseUpAllotment = 'N';
                    SelectedAllotmentRoom = null;
                }
            }
        }

        private string __roomNumber;
        public string RoomNumber {
            get { return __roomNumber; }
            set {
                Set(() => RoomNumber, ref __roomNumber, value);
                if (!string.IsNullOrWhiteSpace(RoomNumber)) {
                    BookingRoomResult.wRoomNo = RoomNumber;
                  
                    HotelCheckInLst.Foreach(item => item.wRoomNo = RoomNumber);
                }
            }
        }

        

        private bool __displayAgencyHotel;
        public bool DisplayAgencyHotel {
            get { return __displayAgencyHotel; }
            set {
                Set(() => DisplayAgencyHotel, ref __displayAgencyHotel, value);
                if (!this.IsInitState)
                    this.LoadHotelDataCallback(this.LoadHotelData(value, BookingHotelResult.wBookingRid));
            }
        }

        private string __programName;
        public string ProgramName {
            get { return __programName; }
            set { Set(() => ProgramName, ref __programName, value); }
        }


        private char __isIncludeBreakfast;
        public char IsIncludeBreakfast {
            get { return __isIncludeBreakfast; }
            set {
                Set(() => IsIncludeBreakfast, ref __isIncludeBreakfast, value);
                CalculateAmount();
            }
        }

        // 酒店預訂編號
        private string __bookingHotelRefNo;
        public string BookingHotelRefNo {
            get { return __bookingHotelRefNo; }
            set { Set(() => BookingHotelRefNo, ref __bookingHotelRefNo, value); }
        }

        private string __addionalExpInProgressMsg;
        public string AddionalExpInProgressMsg {
            get { return __addionalExpInProgressMsg; }
            set { Set(() => AddionalExpInProgressMsg, ref __addionalExpInProgressMsg, value); }
        }

        //是否已經確認消費（P狀態 = false）
        private bool __isBookingInProcess;
        public bool IsBookingInProcess {
            get { return __isBookingInProcess; }
            set { Set(() => IsBookingInProcess, ref __isBookingInProcess, value); }
        }

        private bool __isBookingEnable = true;
        public bool IsBookingEnable {
            get { return __isBookingEnable; }
            set { Set(() => IsBookingEnable, ref __isBookingEnable, value); }
        }

        private bool __isCounterViewEnable = true;
        public bool IsCounterViewEnable {
            get { return __isCounterViewEnable; }
            set { Set(() => IsCounterViewEnable, ref __isCounterViewEnable, value); }
        }

        private bool __isTotalAmountEnable;
        public bool IsTotalAmountEnable {
            get { return __isTotalAmountEnable; }
            set { Set(() => IsTotalAmountEnable, ref __isTotalAmountEnable, value); }
        }

        private bool __displayRoomAllotment = true;
        public bool DisplayRoomAllotment {
            get { return __displayRoomAllotment; }
            set { Set(() => DisplayRoomAllotment, ref __displayRoomAllotment, value); }
        }

        private bool __isPaymentMethod_DC = true;
        public bool IsPaymentMethod_DC {
            get { return __isPaymentMethod_DC; }
            set { Set(() => IsPaymentMethod_DC, ref __isPaymentMethod_DC, value); }
        }

        private Visibility __isVisPaymentMethod_DC = Visibility.Collapsed;
        public Visibility IsVisPaymentMethod_DC {
            get { return __isVisPaymentMethod_DC; }
            set { Set(() => IsVisPaymentMethod_DC, ref __isVisPaymentMethod_DC, value); }
        }

        private Visibility __isVisPaymentMethod_GC_RC0 = Visibility.Hidden;
        public Visibility IsVisPaymentMethod_GC_RC0 {
            get { return __isVisPaymentMethod_GC_RC0; }
            set { Set(() => IsVisPaymentMethod_GC_RC0, ref __isVisPaymentMethod_GC_RC0, value); }
        }

        private bool __isProgramIDEnabled;
        public bool IsProgramIDEnabled {
            get { return __isProgramIDEnabled; }
            set { Set(() => IsProgramIDEnabled, ref __isProgramIDEnabled, value); }
        }

        // OP#1043 人數
        private int __numberPeople;
        public int NumberPeople {
            get { return __numberPeople; }
            set { Set(() => NumberPeople, ref __numberPeople, value); }
        }

        #endregion

        #region ICOMMAND
        private ICommand __addPassengerCommand;
        public ICommand AddPassengerCommand {
            get { return __addPassengerCommand ?? (__addPassengerCommand = new RelayCommand(AddPassenger)); }
        }

        private ICommand __editPassengerCommand;
        public ICommand EditPassengerCommand {
            get { return __editPassengerCommand ?? (__editPassengerCommand = new RelayCommand<GetPassengerByBookingRidResult>(EditPassenger)); }
        }

        private ICommand __deletePassengerCommand;
        public ICommand DeletePassengerCommand {
            get { return __deletePassengerCommand ?? (__deletePassengerCommand = new RelayCommand<GetPassengerByBookingRidResult>(DeletePassenger)); }
        }

        private ICommand __editChangeCheckInCommnd;
        public ICommand EditChangeCheckInCommand {
            get { return __editChangeCheckInCommnd ?? (__editChangeCheckInCommnd = new RelayCommand<GetHotelChangeCheckInListByRoomBookingRIdResult>(EditChangeCheckIn)); }
        }

        private ICommand __sendSMSCommand;
        public ICommand SendSMSCommand {
            get { return __sendSMSCommand ?? (__sendSMSCommand = new RelayCommand<GetHotelChangeCheckInListByRoomBookingRIdResult>(SendSMS)); }
        }

        private ICommand __openRelatedCashTransferCommand;
        public ICommand OpenRelatedCashTransferCommand {
            get { return __openRelatedCashTransferCommand ?? (__openRelatedCashTransferCommand = new RelayCommand(OpenRelatedCashTransfer)); }
        }

        private ICommand __copyBookingCommand;
        public ICommand CopyBookingCommand {
            get { return __copyBookingCommand ?? (__copyBookingCommand = new RelayCommand<object>(CopyBooking)); }
        }
        #endregion

        #region CONSTRUCTOR
        public RoomBookingDtlViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE FUNCTIONS
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.ROOMBOOKINGDETAILS;
            ModuleTitle = "ROOMBOOKINGDETAILS";
            TitleName = Lang.typeROOMBOOKINGDETAILS_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.ResetCommand, false);
            Set_CommandEnable(CommandLst.ResetCommand, false);
            Set_CommandEnable(CommandLst.SearchCommand, false);
            Set_CommandEnable(CommandLst.PreviewCommand, false);
            Set_CommandEnable(CommandLst.SavePrintCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.ExportCommand, false);
            Set_CommandEnable(CommandLst.ApproveCommand, false);

            this.OnLoaded();
        }

        private async void OnLoaded() {
            this.IsBusy = true;

            await LoadDropDownData();

            bool hasError = true;

            // 從HotelBookingDtlViewModel才是ParamIn.bActionType == ActionType.INSERT，此時ParamIn.bData is GetBookingRoomByBookingRidResult
            if (ParamIn.bActionType == ActionType.INSERT) {
                // eBookingHotel.RowID
                var pBookindHotelRid = ParamIn.bRowID;
                BookingRoomResult = ParamIn.bData as GetBookingRoomByBookingRidResult;
                // 添加新的房間訂單，需要加載酒店訂單的資料作為默認值（eBookingHotel）
                hasError = await this.LoadBookingHotel(pBookindHotelRid);

                if (!hasError) {
                    this.LoadHotelDataCallback(await Task.Run(() => this.LoadHotelData(BookingHotelResult.wIsAgentHotel == 'Y', BookingHotelResult.wBookingRid)));
                    // 必須Load完Hotel才能Load Service Counter，否則HotelLst會是空
                    await LoadServiceCounterData();
                }
            } else if (ParamIn.bActionType == ActionType.UPDATE) {
                // eBookingRoom.RowID
                //工作日誌、不達標等【相關訂務】： pBookingRoomRid = ParamIn.bRowID;
                var pBookingRoomRid = ParamIn.bRowID;

                hasError = await this.LoadBookingRoom(pBookingRoomRid);

            } else if (ParamIn.bActionType == ActionType.COPY) {
                var actionBooking = ParamIn.bData as ActionRoomBookingDetailsRt;
                var _bookingRoomResult = actionBooking.pRoomBookingResult;

                BookingRoomResult.wHotelBookingRid = _bookingRoomResult.wHotelBookingRid;

                // 酒店
                var _bookingHotelRp = await Task.Run(() => this.LoadBookingHotelDataByBookingHotelRid(_bookingRoomResult.wHotelBookingRid));
                hasError = this.LoadBookingHotelDataCallback(_bookingHotelRp);

                // 酒店的eBooking(wBookingType="HOTEL")
                var _bookingRp = LoadBookingData(BookingHotelResult.wBookingRid);
                LoadBookingDataCallback(_bookingRp);

                if (!hasError) {
                    this.LoadHotelDataCallback(await Task.Run(() => this.LoadHotelData(_bookingRoomResult.wDisplayAgencyHotel == 'Y', BookingHotelResult.wBookingRid)));
                    // 必須Load完Hotel才能Load Service Counter，否則HotelLst會是空
                    await LoadServiceCounterData();
                }
            }

            if (hasError) {
                base.PopupClose();
                return;
            }

            UcStrCounterAndAccountVM.IsVisibleDebitAccount = Visibility.Visible;
            UcStrCounterAndAccountVM.IsUpdate = false;
            UcStrCounterAndAccountVM.LoadData(false);
            UcStrCounterAndAccountVM.IsDebitAgentEnabled = false;

            if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                // Set Hotel Booking's eBooking Data
                await this.UpdateBookingData(false);

                BookingHotelRefNo = BookingHotelResult.wRefNo;
                PaymentMethod = BookingHotelResult.wPaymentMethod;
                CheckInDate = BookingHotelResult.wStartDate;
                CheckOutDate = BookingHotelResult.wEndDate;
                DayOfStay = BookingHotelResult.wDayOfStay;
                DisplayAgencyHotel = BookingHotelResult.wIsAgentHotel == 'Y';
                UseAgencyAllotment = BookingHotelResult.wUseTravelAgency == 'Y';
                
                BookingRoomResult.wGetKeyMethod = "1";
                BookingRoomResult.wBookingStatus = "P";
                BookingRoomResult.wBedType = BookingHotelResult.wBedType;
                BookingRoomResult.wRemark = BookingHotelResult.wRemark;
                BookingRoomResult.wTravelAgencyRid = BookingHotelResult.wTravelAgencyRid;
                BookingRoomResult.wCounterRid = LoginInfo.wServiceCounterRid;
                

                UcDebitDateVM.IsEnable = true;
                UcDebitDateVM.wExpenseDateTime = DateTime.Now;
                UcDebitDateVM.wDebitDate = DateTime.Now.Date;

                UcStrCounterAndAccountVM.IsEditMode = true;

                // 酒店查詢，默認選中第一間酒店
                var _bookingRoomResult = ParamIn.bData as GetBookingRoomByBookingRidResult;
                if (!string.IsNullOrWhiteSpace(_bookingRoomResult?.wHotelName)) {
                    var _hotelCd = _bookingRoomResult.wHotelName.Split(new[] { ',' }, StringSplitOptions.RemoveEmptyEntries).FirstOrDefault();

                    BookingRoomResult.wHotelRid = (this.HotelLst.Where(item => item.IsEnabled).FirstOrDefault(x => x.Title.StartsWith(_hotelCd))?.Key).TryParse<long>();
                }
            } else if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                //如果該條record是昨天createb，按金 = 0 ,訂單 = 處理中，按金日期= 昨天的日期，但今天再開的時候，就要自動update至今天的日期
                if (BookingResult.wDepositAmt == 0 && BookingRoomResult.wBookingStatus == "P") {
                    BookingResult.wDepositDebitDt = DateTime.Now.Date;
                    UcStrCounterAndAccountVM.wDepositDebitDate = DateTime.Now.Date;
                }

                await this.UpdateBookingData(false);
                this.UpdateBookingRoomData();

                UcCashTransferVM.BookingRid = BookingRoomResult.wBookingRid;
                
                await UcCashTransferVM.LoadData();

                // Booking Related Expenses Transaction
                UcBookingRelatedExpTranVM.BookingRid = BookingHotelResult.wBookingRid;
                UcBookingRelatedExpTranVM.BookingRoomRid = BookingRoomResult.RowID;
                UcBookingRelatedExpTranVM.LangCd = LoginInfo.wUsrSysLang;
                UcBookingRelatedExpTranVM.Status = 'A';
                UcBookingRelatedExpTranVM.LoadData();

                // Related Document
                GetDocumentByRefTableRt.pRefRID = BookingRoomResult.RowID;
                GetDocumentByRefTableRt.pRefTable = "eBookingRoom";

                TaskSheetLstRt.pRelatedRid = BookingRoomResult.RowID;
                TaskSheetLstRt.pRelatedType = "eBookingRoom";

            } else if (ParamIn.bActionType.Equals(ActionType.COPY)) {
                UcDebitDateVM.IsEnable = true;
                UcStrCounterAndAccountVM.IsEditMode = true;
                BookingRoomResult.wBookingStatus = "P";
                BookingRoomResult.wGetKeyPasscode = new Random().Next(0, 1000000).ToString("D6");

                var actionBooking = ParamIn.bData as ActionRoomBookingDetailsRt;

                UpdateBookingDataCopy(actionBooking.pBookingResult);
                UpdateBookingRoomDataByCopy(actionBooking.pRoomBookingResult);

                await this.UpdateBookingData(false);

                if (ParamIn.bType == "COPY" && UseAgencyAllotment) {
                    foreach (var item in HotelCheckInLst) {
                        foreach (var result in actionBooking.pHotelDailyCheckInLst) {
                            if (item.wBookingDate == result.wBookingDate) {
                                item.wCost = result.wCost;
                                item.wPrice = result.wPrice;
                                item.wBreakfastPrice = result.wBreakfastPrice;
                                item.wExtraBedPrice = result.wExtraBedPrice;
                            }
                        }
                    }
                    TotalAmount = actionBooking.pHotelDailyCheckInLst.Sum(item => item.wPrice + item.wBreakfastPrice + item.wExtraBedPrice);
                    TotalCost = actionBooking.pHotelDailyCheckInLst.Sum(item => item.wCost + item.wBreakfastPrice + item.wExtraBedPrice);
                }

                ParamIn.bActionType = ActionType.INSERT;
            }

            this.IsBookingInProcess = BookingRoomResult.wBookingStatus.IsNull("P") == "P";
            this.SelectedHotel = HotelLst.FirstOrDefault(item => item.Key == BookingRoomResult.wHotelRid.ToString());
            this.SelectedAllotmentRoom = AllotmentRoomLst.FirstOrDefault(item => item.Key == AllotmentGroupRid.ToString());
            this.SelectedRoom = RoomLst.FirstOrDefault(item => item.Key == BookingRoomResult.wHotelRoomRid.ToString());
            this.SelectedSupplier = SupplierLst?.FirstOrDefault(item => item.Key == BookingRoomResult.wTravelAgencyRid.ToString());
            this.SelectedVIPCompany = CompanyLst?.FirstOrDefault(item => item.Key == BookingRoomResult.wVIPCompNo.ToString());

            if (ParamIn != null) {
                this.PageActionType = ParamIn.bActionType;
                UcStrCounterAndAccountVM.PageActionType = this.PageActionType;
            }

            if (PaymentMethod == "DC" && UcCashTransferVM.CashTransferLst_UserControlData?.Count > 0)
                IsPaymentMethod_DC = false;

            // 使用戶口Program Setting
            if (BookingHotelResult.wPaymentMethod == "PR") {
                await this.LoadProgramLst(BookingResult.wReqAgentCodeIn);
            }

            if (BookingResult.wProgramCentreRid > 0) {
                SelectedProgram = ProgramLst?.FirstOrDefault(item => item.Key == BookingResult.wProgramCentreRid.ToString());
            }

            //SMS
            __originalBookingStatus = BookingRoomResult.wBookingStatus;

            KeepOldBookingResult();

            base.Preload();

            UcStrCounterAndAccountVM.IsInitState = false;
            this.UcTravelPackageVM.IsInitState = false;
            this.IsDirty = false;
            this.IsBusy = false;
            this.IsInitState = false;
        }

        protected override void PreCheckUpdateActionBar() {
            if (BookingRoomResult.wBookingRid > 0) {
                /*------- Status Management Comman Code Started ----*/
                TypeOfBooking = BookingType.ROOM;
                BookingStatus = BookingRoomResult.wBookingStatus;
                UpdateActionBarStausButtonHandler();
                /*------- Status Management Comman Code Ended ----*/

                wHasClientGetKey = BookingRoomResult.wHasClientGetKey == 'Y' ? 'Y' : 'N';
                wHasStaffGetKey = BookingRoomResult.wHasStaffGetKey == 'Y' ? 'Y' : 'N';
                if (wHasStaffGetKey == 'Y' && wHasClientGetKey == 'N') {
                    IsCounterKeyVisible = false;
                }

                if (BookingRoomResult.wBookingStatus?.ToUpper() == "RF")
                    UcDebitDateVM.IsEnableCancelDebitDate = false;
            }

            LockUnLockFields(BookingRoomResult.wBookingStatus);

            base.PreCheckUpdateActionBar();
        }

        public override bool Before_SaveCommand() {
            if (this.IsBusy) return false;

            string _bookingStatus = BookingRoomResult.wBookingStatus.IsNull("P");
            if (_bookingStatus == "C" && __originalBookingStatus != "C"
                && BookingResult.wDepositAmt > 0
                && Convert.ToDateTime(UcDebitDateVM.wDebitDate).Date != Convert.ToDateTime(UcStrCounterAndAccountVM.wDepositDebitDate).Date) {
                if (MessageBox.Show(Lang.msg_DifferenceDates_IsSave, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel) != MessageBoxResult.OK) {
                    return false;
                }
            }

            SetBookingRoomResult();

            if (!BeforeSaveBookingResult()) {
                return false;
            }

            if (!BeforeSaveBookingRoomResult()) {
                return false;
            }

            if (!IsRoomNumberValid()) {
                ShowMessage(DialogType.Caution, Lang.wRoomNumber);
                return false;
            }

            // 本館房Check房額并計算總值，外館房不需要Check
            if (!UseAgencyAllotment && !IsRoomAllotmentValid())
                return false;

            //如果是退款状态，需要將总值和成本归零
            if (BookingRoomResult.wBookingStatus != "RF") {
                TotalAmount = HotelCheckInLst.Sum(x => x.wPrice + x.wBreakfastPrice + x.wExtraBedPrice);
                TotalCost = HotelCheckInLst.Sum(x => x.wCost + x.wBreakfastPrice + x.wExtraBedPrice);
                SetExpAmt();
            } else {
                TotalAmount = 0;
                TotalCost = 0;
            }

            ShowAddionalExpInProgressMsg(true);

            return base.Before_SaveCommand();
        }

        public override async void Run_SaveCommand() {
            if (BookingResult != null && BookingRoomResult != null && !this.IsBusy) {
                var hasError = await SaveBookingResult(base.UpdateUserRid.GetValueOrDefault(0));
                if (!hasError) {
                    this.PreCheckUpdateActionBar();
                    base.Run_SaveCommand();
                }
            }
        }

        public override void Run_CancelCommand() {
            BookingRoomResult.wBookingStatus = "CL";
            UcDebitDateVM.IsCancelDebitVisible = false;
            UcDebitDateVM.IsCancelVisible = true;
        }

        public override async void Run_UnqualifiedCommand() {
            //取消按金的日期 不可早於 確認該筆按金時的日期
            if (BookingResult.wDepositAmt > 0 &&
                (Convert.ToDateTime(UcDebitDateVM.wDebitDate).Date < BookingResult.wDepositDebitDt.Date)) {
                ShowMessage(DialogType.Caution, Lang.msgCancelDepositError);
                return;
            }

            if (this.BookingRoomResult.RowID > 0) {
                var _result = new GetUnqualifiedResult {
                    wAgentCodeIn = UcStrCounterAndAccountVM.wDebitAccount,
                    wBookingRid = this.BookingRoomResult.RowID,
                    wBookingType = "eBookingRoom"
                };

                ModelBase _param = new ModelBase() { bData = _result, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.ROOMBOOKINGDETAILS };
                CreatePopup(typeof(UnqualifiedDtlView), string.Empty, _param, true, ActionType.INSERT, true, false);

                if (_param.bRefNo == "UNQUILIFED" && _param.bRowID > 0) {
                    BookingRoomResult.wUnqualifiedRid = _param.bRowID;
                    Set_CommandEnable(CommandLst.Ext1Command, false);
                    Set_CommandEnable(CommandLst.Ext2Command, false);
                    Set_CommandEnable(CommandLst.Ext3Command, false);

                    BookingRoomResult.wUnqualifiedRid = _param.bRowID;
                    BookingRoomResult.wBookingStatus = "UQ";
                    UcDebitDateVM.IsOtherReasonVisible = false;
                    UcDebitDateVM.IsCancelVisible = false;

                    _result = _param.bData as GetUnqualifiedResult;
                    if (_result?.wUpdBy > 0) {
                        // Update this.BookingResult
                        this.SetBookingRoomResult();
                        // Save RF Result
                        var hasError = await this.SaveBookingResult(_result.wUpdBy);
                        if (!hasError) {
                            this.PreCheckUpdateActionBar();
                            base.Run_SaveCommand();
                        }
                    }
                }
            }
        }

        public override void Run_ConfirmPaymentCommand() {
            if (BookingRoomResult.RowID <= 0) {
                ShowMessage(DialogType.Caution, Lang.Msg_SaveBookingValidationMessage);
                return;
            }

            string _oldBookingStatus = BookingRoomResult.wBookingStatus;
            BookingRoomResult.wBookingStatus = "C";

            if (!BeforeSaveBookingResult() || !BeforeSaveBookingRoomResult()) {
                BookingRoomResult.wBookingStatus = _oldBookingStatus;
                return;
            }

            UcStrCounterAndAccountVM.wDepositAmt = 0;
            UcDebitDateVM.IsOtherReasonVisible = false;
            UcDebitDateVM.IsCancelVisible = false;
        }

        public override void Run_RefundCommand() {
            BookingRoomResult.wBookingStatus = "RF";
            //如果是退款状态，需要成总值和成本归零
            this.TotalAmount = 0;
            this.TotalCost = 0;

            UcDebitDateVM.IsCancelVisible = true;
            UcDebitDateVM.IsCancelDebitVisible = true;
        }

        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                if (__oldBookingRoomResult != null) {
                    if (__oldBookingRoomResult.wOrderNo != BookingRoomResult.wOrderNo ||
                        __oldBookingRoomResult.wRemark != BookingRoomResult.wRemark ||
                        __oldBookingRoomResult.wNoteRemark != BookingRoomResult.wNoteRemark ||
                        __oldBookingRoomResult.wUseMemberCard != BookingRoomResult.wUseMemberCard ||
                        __oldBookingRoomResult.wConfirmationNo != BookingRoomResult.wConfirmationNo ||
                        __oldBookingRoomResult.wCashReceiptNo != BookingRoomResult.wCashReceiptNo ||
                        __oldBookingRoomResult.wBedType != BookingRoomResult.wBedType ||
                        __oldBookingRoomResult.wIsConsigned != BookingRoomResult.wIsConsigned ||
                        __oldBookingRoomResult.wCallCustomer != BookingRoomResult.wCallCustomer ||
                        __oldBookingRoomResult.wQuickCollectKey != BookingRoomResult.wQuickCollectKey ||
                        __oldBookingRoomResult.wIsCleaning != BookingRoomResult.wIsCleaning ||
                        __oldBookingRoomResult.wReGetKeyDate != BookingRoomResult.wReGetKeyDate ||
                        __oldBookingRoomResult.wNoteRemark != BookingRoomResult.wNoteRemark ||
                        __oldBookingRoomResult.wSameFloor != BookingRoomResult.wSameFloor ||
                        __oldBookingRoomResult.wIsConnectedRoom != BookingRoomResult.wIsConnectedRoom ||
                        __oldBookingRoomResult.wGetKeyMethod != BookingRoomResult.wGetKeyMethod ||
                        __oldBookingRoomResult.wRoomExpenseState != BookingRoomResult.wRoomExpenseState ||
                        __oldBookingRoomResult.wTotalAmount != TotalAmount ||
                        __oldBookingRoomResult.wActualTotalAmount != BookingRoomResult.wActualTotalAmount ||
                        __oldBookingRoomResult.wTotalCost != TotalCost ||
                        __oldBookingRoomResult.wIsSmoke != BookingRoomResult.wIsSmoke ||
                        __oldBookingRoomResult.wIsExtraBed != BookingRoomResult.wIsExtraBed)
                        IsDirty = true;
                }
            }

            if (!IsDirty)
                IsDirty = ComparePassengerChanges();

            return base.Before_CloseCommand();
        }

        /// <summary>
        /// 更改入住日期
        /// </summary>
        public override void Run_ChangeCheckInCommand() {
            this.AddChangeCheckIn();
        }

        public override void Run_CheckOutCommand() {
            if (BookingRoomResult.wBookingStatus == "RF") {
                TotalAmount = __oldBookingRoomResult.wTotalAmount;
                TotalCost = __oldBookingRoomResult.wTotalCost;
                UcDebitDateVM.IsCancelVisible = false;
                UcDebitDateVM.IsCancelDebitVisible = false;
            }

            BookingRoomResult.wBookingStatus = "CO";
        }

        public override void Run_CancelCheckOutCommand() {
            if (BookingRoomResult.wBookingStatus == "RF") {
                TotalAmount = __oldBookingRoomResult.wTotalAmount;
                TotalCost = __oldBookingRoomResult.wTotalCost;
                UcDebitDateVM.IsCancelVisible = false;
                UcDebitDateVM.IsCancelDebitVisible = false;
            }

            BookingRoomResult.wBookingStatus = "CI";
            BookingRoomResult.wHasStaffGetKey = 'Y';
            BookingRoomResult.wHasClientGetKey = 'Y';
        }

        /// <summary>
        /// 服務部取鑰匙
        /// </summary>
        /// <returns></returns>
        public override bool Run_CounterCollectKeyCommand() {
            if (BookingRoomResult.wBookingStatus == "RF") {
                this.TotalAmount = __oldBookingRoomResult.wTotalAmount;
                this.TotalCost = __oldBookingRoomResult.wTotalCost;
                UcDebitDateVM.IsCancelVisible = false;
                UcDebitDateVM.IsCancelDebitVisible = false;
            }

            var _flag = false;
            if (Before_SaveCommand()) {
                this.LoadUserInfo();

                // 服務部取鑰匙備註
                var _taskSheet = new GetTaskSheetResult {
                    wRelatedRid = BookingRoomResult.RowID,
                    wRelatedType = "eBookingRoom",
                    wTaskType = "002",
                    wSubTaskType = "002999",
                    wRemark = string.Format(
                        Lang.txtCollectKeyRemarkTemplate.Replace("\\r\\n", Environment.NewLine),
                        DateTime.Now.ToString(ConstantString.STR_DATETIME),
                        BookingRoomResult.wGetKeyMethod == "2" ? Lang.txtHotelCollectKeyRemark : Lang.txtServiceCollectKeyRemark,
                        (RollsMary.Share.Global.OptionLst.DepartmentLst.OptionsAll.FirstOrDefault(item => item.Key == LoginInfo.wDept)?.Title).IsNull(string.Empty),
                        LoginInfo.wCName,
                        LoginInfo.wUserId)
                };

                var _param = new ModelBase() {
                    bActionType = ActionType.INSERT,
                    bData = _taskSheet
                };

                _flag = CreatePopup("CRM.Share.dll", "CRM.Share.View.Popup.PopupTaskSheetView", string.Empty, _param, false, ActionType.INSERT);
                if (_flag) {
                    // 服務部取完鑰匙，則 “服務部取匙” 按鈕就不再可見，“客人取鑰匙” 按鈕可見
                    IsCounterKeyVisible = false;
                    wHasStaffGetKey = 'Y';
                    BookingRoomResult.wHasStaffGetKey = 'Y';
                    // 客人入住了，服務部還可以取鑰匙，所以如果是入住狀態，剛不改變wBookingStatus，否則統一變成 “完成” 狀態
                    BookingRoomResult.wBookingStatus = BookingRoomResult.wBookingStatus == "CI" ? "CI" : "C";

                    // Save Result（保存服務部取鑰匙狀態）
                    this.SaveBookingResult((_param.bData as GetTaskSheetResult)?.wUpdBy ?? 0, true);
                }
            }

            return _flag;
        }

        /// <summary>
        /// 客人取鑰匙
        /// </summary>
        /// <returns></returns>
        public override bool Run_ClientCollectKeyCommand() {
            if (BookingRoomResult.wBookingStatus == "RF") {
                this.TotalAmount = __oldBookingRoomResult.wTotalAmount;
                this.TotalCost = __oldBookingRoomResult.wTotalCost;
                UcDebitDateVM.IsCancelVisible = false;
                UcDebitDateVM.IsCancelDebitVisible = false;
            }

            var _flag = false;
            if (Before_SaveCommand()) {
                this.LoadUserInfo();

                // 客人取鑰匙備註
                var _taskSheet = new GetTaskSheetResult {
                    wRelatedRid = BookingRoomResult.RowID,
                    wRelatedType = "eBookingRoom",
                    wTaskType = "002",
                    wSubTaskType = "002998",
                    wRemark = string.Format(
                        Lang.txtCollectKeyRemarkTemplate.Replace("\\r\\n", Environment.NewLine),
                        DateTime.Now.ToString(ConstantString.STR_DATETIME),
                        Lang.txtClientCollectKeyRemark,
                        (RollsMary.Share.Global.OptionLst.DepartmentLst.OptionsAll.FirstOrDefault(item => item.Key == LoginInfo.wDept)?.Title).IsNull(string.Empty),
                        LoginInfo.wCName,
                        LoginInfo.wUserId)
                };

                var _param = new ModelBase() {
                    bActionType = ActionType.INSERT,
                    bData = _taskSheet,
                    bPageActionType = "CLIENT"
                };

                _flag = CreatePopup("CRM.Share.dll", "CRM.Share.View.Popup.PopupTaskSheetView", string.Empty, _param, false, ActionType.INSERT);
                if (_flag) {
                    // 客人取完鑰匙，則 “客人取匙” 按鈕就不再可見，“服務部取鑰匙” 按鈕可見
                    IsCounterKeyVisible = true;
                    wHasClientGetKey = 'Y';
                    BookingRoomResult.wHasClientGetKey = 'Y';
                    // 客人取完鑰匙，且服務部也取了鑰匙，代表 “已入住”， 否則統一變成 “完成” 狀態
                    BookingRoomResult.wBookingStatus = BookingRoomResult.wHasStaffGetKey == 'Y' ? "CI" : "C";

                    // Save Result（保存客人取鑰匙狀態）
                    this.SaveBookingResult((_param.bData as GetTaskSheetResult)?.wUpdBy ?? 0, false);
                }
            }
            return _flag;
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            switch (pFunctionCd) {
                case "ADDITIONALEXPENSESLST":
                    OnDeleteAdditionalExpense(pParam.bData as AdditionalExpensesDetails);
                    break;

                case "ROOMBOOKINGDETAILS":
                    OnDeletePassenger(pParam.bData as GetPassengerByBookingRidResult);
                    break;
            }
        }
        #endregion

        #region PROPERTY CHANGED EVENTS
        private void BookingRoomResult_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wBookingStatus":
                    if (new[] { "CL", "UQ", "RF" }.Contains(BookingRoomResult.wBookingStatus)) {
                        BookingRoomResult.wCancelDt = BookingRoomResult.wCancelDt ?? DateTime.Now.Date;
                        UcDebitDateVM.wCancelDate = BookingRoomResult.wCancelDt;
                    }

                    if (BookingRoomResult.wBookingStatus == "RF") {
                        BookingRoomResult.wCancelDebitDt = BookingRoomResult.wCancelDebitDt ?? DateTime.Now.Date;
                        UcDebitDateVM.wCancelDebitDate = BookingRoomResult.wCancelDebitDt;
                    }

                    UcDebitDateVM.Status = BookingRoomResult.wBookingStatus;

                    // 取消、不達標、退款、退房禁止輸入按金
                    // bool _oldIsDepositEnabled = UcStrCounterAndAccountVM.IsEnableDepositAmt;
                    // UcStrCounterAndAccountVM.IsEnableDepositAmt = !new[] { "CL", "UQ", "RF", "CO" }.Contains(BookingRoomResult.wBookingStatus);
                    //如果按金由Enable --> Disable，按金要變為0，例如:C先輸入按金，再退款，此時不應該再有按金
                    // if (_oldIsDepositEnabled && !UcStrCounterAndAccountVM.IsEnableDepositAmt)
                    //UcStrCounterAndAccountVM.wDepositAmt = 0;

                    // 取消、不達標、退款、退房禁止輸入按金
                    UcStrCounterAndAccountVM.IsEnableDepositAmt = !new[] { "CL", "UQ", "RF", "CO" }.Contains(BookingRoomResult.wBookingStatus);
                    //如果按金由Enable --> Disable，按金要變為0，例如:C先輸入按金，再退款，此時不應該再有按金
                    if (!UcStrCounterAndAccountVM.IsEnableDepositAmt)
                        UcStrCounterAndAccountVM.wDepositAmt = 0;
                    break;
                default:
                    break;
            }
        }

        private void UcStrCounterAndAccountVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wDebitStrCounter" && !this.IsInitState) {
                this.LoadRoomAllotment();

                // 如果扣數戶口改變，則需要選擇性地清空房間配額（如果沒有）
                this.SelectedAllotmentRoom = this.AllotmentRoomLst.FirstOrDefault(item => item.Key == this.SelectedAllotmentRoom?.Key);

            }
        }

        private void UcStrCounterAndAccountVM_UcAgentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wAgentCodeIn":
                    TaskSheetLstRt.pRelateAgentCodeIn = UcStrCounterAndAccountVM.UcAgentVM.wAgentCodeIn;

                    // 是否可以揀選Program付款方式
                    var _programAgent = this.__programAgentLst?.FirstOrDefault(ma => ma.wAgentCodeIn == UcStrCounterAndAccountVM.UcAgentVM.wAgentCodeIn);
                    this.PaymentMethodLst.Where(item => item.Key == "PR").Foreach(item => item.IsEnabled = _programAgent != null);

                    // 2020-02-12：不需要Default付款方式為Program，如果付款方式原來如果是PR，使用戶口不支持PR，付款方式Default為DA
                    if (!this.IsInitState && _programAgent == null && this.PaymentMethod == "PR") {
                        this.PaymentMethod = "DA";
                    }
                    break;
            }
        }

        private void UcTravelPackageVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "IsUseTravelPackage":
                    if (BookingRoomResult.wBookingStatus.IsNull("P") == "P" && !UcTravelPackageVM.IsInitState) {
                        if (UcTravelPackageVM.IsUseTravelPackage) {
                            PaymentMethod = "TP";
                            BookingRoomResult.wActualTotalAmount = 0;
                        } else if (PaymentMethod == "TP") {
                            PaymentMethod = "DA";
                        }
                    }
                    break;
            }
        }
        #endregion

        #region Load DropDown
        private async Task LoadDropDownData() {
            try {
                ObservableCollection<Option> _bedTypeLst = null;
                ObservableCollection<Option> _paymentMethodLst = null;
                ObservableCollection<Option> _keyCollectionMethodLst = null;
                ObservableCollection<Option> _giftReasonLst = null;
                ObservableCollection<Option> _travelAgencyLst = null;
                ObservableCollection<Option> _roomExpenseStateLst = null;
                ObservableCollection<Option> _companyLst = null;


                await Task.Run(() => {
                    Parallel.Invoke(
                        // () => HotelRoomLst.Get(),
                        () => this.LoadProgramAgentLst(),
                        () => _companyLst = this.LoadCompany(),
                        () => _travelAgencyLst = TravelAgencyList.GetHotelTravelAgencyLst(),
                        () => _bedTypeLst = Utils.GetLookupList("BED_TYPE"),
                        () => _paymentMethodLst = Utils.GetLookupList("PAYMENT_TYPE_HOTEL"),
                        () => _keyCollectionMethodLst = Utils.GetLookupList("GET_KEY_METHOD", false),
                        () => _roomExpenseStateLst = Utils.GetLookupList("ROOM_EXPENSE_STATE", true, false),
                        () => _giftReasonLst = Utils.GetLookupList(Share.Global.Constants.CRMConstant.GiftReason));

                });

                CompanyLst = _companyLst;
                SupplierLst = _travelAgencyLst;
                BedTypeLst = _bedTypeLst;
                PaymentMethodLst = new ObservableCollection<Option>(_paymentMethodLst.Foreach(item => item.IsEnabled = item.Key != "PR"));
                KeyCollectionMethodLst = _keyCollectionMethodLst;
                RoomExpenseStateLst = _roomExpenseStateLst;
                GiftReasonLst = _giftReasonLst;
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.wBookingRoom, ParamIn.bActionType.ToString(), e.Message));
            }
        }
        private ObservableCollection<Option> LoadCompany() {
            return new ObservableCollection<Option>(SysInfo.UcCompany.Where(item => item.wCompNo > 0).GroupBy(item => new { item.wCompNo, item.wEName, item.wCName }).Select(item => new Option { Key = item.Key.wCompNo.ToString(), Title = string.Compare(LoginInfo.wUsrSysLang, "en-GB", true) == 0 ? item.Key.wEName : item.Key.wCName }).OrderBy(item => item.Title));
        }

        // 加載酒店訂單指定地區的酒店選項
        private GetHotelListRp LoadHotelData(bool pDisplayAgencyHotel, long pHotelBookingRid) {
            var _rt = new GetHotelListRt() {
                pBookingRid = pHotelBookingRid,
                pOnlyBaseHotel = !pDisplayAgencyHotel ? 'Y' : 'N',
                bIp = LoginInfo.wCurrentIp
            };

            return pHotelBookingRid <= 0 ? null : __repository.GetHotelList(_rt);
        }

        private void LoadHotelDataCallback(GetHotelListRp _rp) {
            if (_rp?.wLst?.Length > 0) {
                var _hotelLst = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = string.Empty } };
                _hotelLst.AddRange(_rp.wLst?.Select(item => new Option { Title = item.wCode + " - " + item.wName, Key = item.RowID.ToString(), IsEnabled = item.wStatus == 'A' }));

                HotelLst = _hotelLst;
            } else {
                HotelLst = null;
            }
        }

        // 加載指定酒店的房間選項
        private void LoadHotelRoomData() {
            if (BookingRoomResult.wHotelRid > 0) {
                var _roomLst = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = "0" } };

                var _hotelRoomLst = Helper.OptionLst.AllotmentRoomLst.Get(BookingRoomResult.wHotelRid, this.AllotmentGroupRid, UcStrCounterAndAccountVM.wDebitStrCounter.TryParse<long>());
                _roomLst.AddRange(_hotelRoomLst.Select(item => new Option { Title = item.Title, Key = item.KeyID.ToString(), IsEnabled = item.IsEnabled }));

                RoomLst = _roomLst;
            }
        }

        // 加載房間配額
        private void LoadRoomAllotment() {
            var _rt = new GetRoomAllotmentRt() {
                pServiceCounterRid = UcStrCounterAndAccountVM.wDebitStrCounter.TryParse<long>(),
                pHotelRid = BookingRoomResult.wHotelRid,
                bIp = LoginInfo.wCurrentIp
            };
            var _rp = __repository.GetRoomAllotment(_rt);

            var _roomAllotLst = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = " " } };

            if (_rp.msg == "OK" && _rp.wLst?.Length > 0) {
                foreach (var item in _rp.wLst) {
                    if (_roomAllotLst.FirstOrDefault(x => x.Key == item.RowID.ToString()) == null)
                        _roomAllotLst.Add(new Option { Title = item.wCode + " - " + item.wName.Trim(), Key = item.RowID.ToString(), IsEnabled = item.wStatus == 'A' });
                }
            }

            AllotmentRoomLst = _roomAllotLst;
        }

        private void LoadProgramAgentLst() {
            var _rt = new GetProgramAgentLstRt { bIp = LoginInfo.wCurrentIp };
            var _rp = this.__repository.GetProgramAgentLst(_rt);
            var _lst = new ObservableCollection<GetProgramAgentLstResult>();
            _lst.AddRange(_rp.wLst);

            this.__programAgentLst = new ReadOnlyCollection<GetProgramAgentLstResult>(_lst);
        }
        private async Task LoadProgramLst(string pAgentCodeIn) {
            var _rt = new GetProgramLstRt { pAgentCodeIn = pAgentCodeIn, bIp = LoginInfo.wCurrentIp };
            var _rp = await Task.Run(() => this.__repository.GetProgramLst(_rt));
            var _lst = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = "0", IsEnabled = true } };
            _lst.AddRange(_rp?.wLst?.Select(item => new Option { Key = item.RowID.ToString(), KeyID = item.RowID, Title = $"{item.wRefNo} - {item.wName}", IsEnabled = item.wStatus == "A" }).OrderBy(item => item.Title));

            this.ProgramLst = new ObservableCollection<Option>(_lst);
        }


        #endregion

        #region Load Booking

        #region ParamIn.bActionType == ActionType.INSERT，加載eBookingHotel信息
        /// <summary>
        /// ParamIn.bActionType == ActionType.INSERT，加載eBookingHotel信息
        /// </summary>
        /// <param name="pBookingHotelRid">eBookingHotel.RowID</param>
        /// <returns></returns>
        private async Task<bool> LoadBookingHotel(long pBookingHotelRid) {
            bool hasError = false;

            if (pBookingHotelRid > 0) {
                try {
                    //獲取取匙密碼
                    string _keyPasscode = string.Empty;
                    GetBookingHotelByBookingRidRp _hotelRp = null;

                    await Task.Run(() => {
                        Parallel.Invoke(
                            () => _hotelRp = this.LoadBookingHotelDataByBookingHotelRid(pBookingHotelRid),
                            () => _keyPasscode = __repository.GetRoomKeyPasscode());
                    });

                    hasError = this.LoadBookingHotelDataCallback(_hotelRp);
                    BookingRoomResult.wGetKeyPasscode = _keyPasscode;
                    PaymentMethod = BookingHotelResult.wPaymentMethod;

                    if (!hasError) {
                        var _bookingRp = LoadBookingData(BookingHotelResult.wBookingRid);
                        LoadBookingDataCallback(_bookingRp);

                        // insert時，不需要顯示Hotel的預訂編號
                        BookingResult.wRefNo = string.Empty;
                    }
                } catch (Exception e) {
                    hasError = true;
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.wBookingRoom, ParamIn.bActionType.ToString(), e.Message));
                }
            } else {
                hasError = true;
                ShowMessage(DialogType.Error, string.Format(Lang.txtBookingNoError, pBookingHotelRid));
            }

            return hasError;
        }

        #endregion

        #region ParamIn.bActionType == ActionType.UPDATE，加載eBookingRoom信息

        /// <summary>
        /// ParamIn.bActionType == ActionType.UPDATE，加載eBookingRoom信息
        /// </summary>
        /// <param name="pBookingRoomRid">eBookingRoom.RowID</param>
        /// <returns></returns>
        private async Task<bool> LoadBookingRoom(long pBookingRoomRid) {
            bool hasError = false;

            if (pBookingRoomRid > 0) {
                try {
                    GetBookingRoomByBookingRidRp _bookingRoomRp = null;
                    GetBookingHotelByBookingRidRp _bookingHotelRp = null;

                    await Task.Run(() => {
                        Parallel.Invoke(
                            () => _bookingRoomRp = this.LoadBookingRoomData(pBookingRoomRid),
                            () => _bookingHotelRp = this.LoadBookingHotelDataByBookingRoomRid(pBookingRoomRid));
                    });
                    
                    if (!hasError)
                        hasError = this.LoadBookingRoomDataCallback(_bookingRoomRp);

                    if (!hasError)
                        hasError = this.LoadBookingHotelDataCallback(_bookingHotelRp);

                    // load eBookingRoom、eBookingHotel失敗，不再load其他數據
                    if (!hasError)
                        hasError = await this.LoadBookingRelatedData(BookingHotelResult.wBookingRid, BookingRoomResult.wBookingRid, BookingRoomResult.RowID, BookingRoomResult.wDisplayAgencyHotel == 'Y');
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.wBookingLeadingService, ParamIn.bActionType.ToString(), e.Message));
                }
            } else {
                hasError = true;
                ShowMessage(DialogType.Error, string.Format(Lang.txtBookingNoError, pBookingRoomRid));
            }

            return hasError;
        }

        /// <summary>
        /// 房間訂單相關數據
        /// </summary>
        /// <param name="pHotelBookingRid">eBookingHotel.wBookingRid</param>
        /// <param name="pRoomBookingRid">eBookingRoom.wBookingRid</param>
        /// <param name="pBookingRoomRid">eBookingRoom.RowID</param>
        /// <param name="pDisplayAgencyHotel">外錧酒店</param>
        /// <returns></returns>
        private async Task<bool> LoadBookingRelatedData(long pHotelBookingRid, long pRoomBookingRid, long pBookingRoomRid, bool pDisplayAgencyHotel) {
            GetBookingRp _bookingRp = null;
            GetHotelListRp _hotelRp = null;
            GetPassengerByBookingRidRp _passengerRp = null;
            GetPassengerTravelDocsRp _travelDocRp = null;
            GetRoomExpensesByRoomBookingIdRp _addExpRp = null;
            GetHotelChangeCheckInListByRoomBookingRidRp _hotelChangeRp = null; // 更改入住日期
            GetHotelDailyCheckInRecordByRoombookingIdRp _hotelCheckInRp = null; // 入住記錄

            await Task.Run(() => {
                Parallel.Invoke(
                    () => _bookingRp = this.LoadBookingData(pRoomBookingRid),
                    () => _passengerRp = this.LoadPassengerData(pBookingRoomRid),
                    () => _travelDocRp = this.LoadPassengerTravelDocData(pBookingRoomRid),
                    () => _addExpRp = this.LoadAdditionalExpenseData(pBookingRoomRid),
                    () => _hotelChangeRp = this.LoadHotelChangeData(pBookingRoomRid),
                    () => _hotelCheckInRp = this.LoadHotelCheckInData(pBookingRoomRid),
                    () => _hotelRp = this.LoadHotelData(pDisplayAgencyHotel, pHotelBookingRid));
            });

            this.LoadHotelDataCallback(_hotelRp);
            this.LoadPassengerDataCallback(_passengerRp);
            this.LoadPassengerTravelDocDataCallback(_travelDocRp);
            this.LoadAdditionalExpenseDataCallback(_addExpRp);
            this.LoadHotelCheckInDataCallback(_hotelCheckInRp);
            this.LoadHotelChangeChangeDataCallback(_hotelChangeRp);

            return this.LoadBookingDataCallback(_bookingRp);
        }

        #endregion

        /// <summary>
        /// 新加房間資料：ParamIn.bActionType = ActionType.INSERT，pBookingRid = eBookingHotel.wBookingRid
        /// 更新房間資料：ParamIn.bActionType = ActionType.Update，pBookingRid = eBookingRoom.wBookingRid
        /// </summary>
        /// <param name="pBookingRid">eBooking.RowID</param>
        /// <returns></returns>
        private GetBookingRp LoadBookingData(long pBookingRid) {
            var _rt = new GetBookingRt() {
                pBookingRid = pBookingRid,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingRid <= 0 ? null : __repository.GetBooking(_rt);
        }

        private bool LoadBookingDataCallback(GetBookingRp _rp) {
            bool hasError = true;

            if (_rp != null) {
                if (_rp.msg == "OK") {
                    if (_rp.wLst?.Length > 0) {
                        BookingResult = _rp.wLst.First(); // eBooking Record

                        hasError = false;
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, _rp.msg);
                }
            }

            return hasError;
        }

        #region 加載eBookingHotel酒店訂單

        /// <summary>
        /// 加載eBookingHotel.RowID = pBookingHotelRid酒店訂單
        /// </summary>
        /// <param name="pBookingHotelRid">eBookingHotel.RowID</param>
        /// <returns></returns>
        private GetBookingHotelByBookingRidRp LoadBookingHotelDataByBookingHotelRid(long pBookingHotelRid) {
            var _rt = new GetBookingHotelByBookingRidRt() {
                pBookingHotelRid = pBookingHotelRid,
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingHotelRid <= 0 ? null : __repository.GetBookingHotelByBookingRid(_rt);
        }

        /// <summary>
        /// 加載eBookingRoom.wHotelBookingRid = pBookingRoomRid酒店訂單
        /// </summary>
        /// <param name="pBookingRoomRid">eBookingRoom.RowID</param>
        /// <returns></returns>
        private GetBookingHotelByBookingRidRp LoadBookingHotelDataByBookingRoomRid(long pBookingRoomRid) {
            var _rt = new GetBookingHotelByBookingRidRt() {
                pBookingRoomRid = pBookingRoomRid,
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingRoomRid <= 0 ? null : __repository.GetBookingHotelByBookingRid(_rt);
        }

        private bool LoadBookingHotelDataCallback(GetBookingHotelByBookingRidRp _rp) {
            bool hasError = true;
            if (_rp != null) {
                if (_rp.msg == "OK") {
                    if (_rp.wLst?.Length > 0) {
                        BookingHotelResult = _rp.wLst.First(); // eBookingHotel Record

                        hasError = false;
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, _rp.msg);
                }
            }

            return hasError;
        }

        #endregion

        private GetBookingRoomByBookingRidRp LoadBookingRoomData(long pBookingRoomRid) {
            var _rt = new GetBookingRoomByBookingRidRt {
                pBookingRoomRid = pBookingRoomRid,
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingRoomRid <= 0 ? null : __repository.GetBookingRoomByBookingRid(_rt);
        }

        private bool LoadBookingRoomDataCallback(GetBookingRoomByBookingRidRp _rp) {
            bool hasError = true;
            if (_rp != null) {
                if (_rp.msg == "OK") {
                    if (_rp.wLst?.Length > 0) {
                        BookingRoomResult = _rp.wLst.First(); // eBookingHotel Record

                        this.__oldBookingStatus = BookingRoomResult.wBookingStatus; // 唯一设置此值的地方                       
                        
                        hasError = false; 
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, _rp.msg);
                }
            }

            return hasError;
        }

        // 房間預訂的客人關聯： eBookingHotel.wBookingRid + eBookingRoom.RowID
        private GetPassengerByBookingRidRp LoadPassengerData(long pBookingRoomRid) {
            var _rt = new GetPassengerByBookingRidRt() {
                pBookingRid = pBookingRoomRid,
                pType = BookingType.HOTEL.ToString(),
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingRoomRid <= 0 ? null : __repository.GetPassengerByBookingRid(_rt);
        }

        private void LoadPassengerDataCallback(GetPassengerByBookingRidRp _rp) {
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                _rp.wLst.Foreach(item => item.wPersonRole = SysInfo.mCRMDBLookup.FirstOrDefault(x => x.wType == "PERSON_ROLE" && x.wCode == item.wPersonRole.Trim())?.wTitle);

                PassengerLst = new ObservableCollection<GetPassengerByBookingRidResult>(_rp.wLst);
            } else {
                PassengerLst = new ObservableCollection<GetPassengerByBookingRidResult>();
            }

            __oldPassengerLst = PassengerLst.Select(x => {
                var item = new GetPassengerByBookingRidResult();
                RollsMary.Share.Utils.CopyClassProperties(x, ref item);
                return item;
            }).ToList();
        }

        private GetPassengerTravelDocsRp LoadPassengerTravelDocData(long pBookingRoomRid) {
            var _rt = new GetPassengerTravelDocRt() {
                pRoomBookingRid = pBookingRoomRid,
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingRoomRid <= 0 ? null : __repository.GetPassengerTravelDocs(_rt);
        }

        private void LoadPassengerTravelDocDataCallback(GetPassengerTravelDocsRp _rp) {
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                var _lst = _rp.wLst.Select(item => new SetPassengerTravelDocResult {
                    RowID = item.RowID,
                    wPassengerDetailsRid = item.wPassengerDetailsRid,
                    wPersonTravelDocRid = item.wPersonTravelDocRid,
                    wSeqNo = PassengerLst.FirstOrDefault(x => x.RowID == item.wPassengerDetailsRid)?.wPassengerSeqNo ?? 0,
                    wUpdBy = item.wUpdBy,
                    wUpdDt = item.wUpdDt
                });

                __setPassengerTravelDocLst = new List<SetPassengerTravelDocResult>(_lst);
            } else {
                __setPassengerTravelDocLst = new List<SetPassengerTravelDocResult>();
            }
        }

        // 房間其他消費： eBookingRoom.RowID + eBookingRoom.wBookingRid
        private GetRoomExpensesByRoomBookingIdRp LoadAdditionalExpenseData(long pBookingRoomRid) {
            var _rt = new GetRoomExpensesByRoomBookingIdRt() {
                pBookingRid = pBookingRoomRid,
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingRoomRid <= 0 ? null : __repository.GetRoomExpensesByRoomBookingId(_rt);
        }

        private void LoadAdditionalExpenseDataCallback(GetRoomExpensesByRoomBookingIdRp _rp) {
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                var addExpLst = new List<AdditionalExpensesDetails>();
                foreach (var item in _rp.wLst) {
                    var addExp = new AdditionalExpensesDetails {
                        RowID = item.RowID,
                        wDebitDate = item.wDebitDate,
                        wDebitServiceCounter = item.wDebitServiceCounter,
                        wDebitAccount = item.wDebitAccount,
                        wDebitClient = item.wDebitClient,
                        PaymentMethodName = item.PaymentMethodName,
                        wExpenseTypeName = item.wExpenseTypeName,
                        wExpenseSubtypeName = item.wExpenseSubtypeName,
                        wTotalAmt = item.wTotalAmt,
                        wOrderNo = item.OrderNo,
                        wBookingId = item.wBookingRid,
                        wIsUseBlackCard = item.wIsUseBlackCard == 'Y' ? 'Y' : 'N',
                        wCost = item.wCost,
                        wCrtBy = item.wCrtBy,
                        wCrtDt = item.wCrtDt,
                        wCurrcode = item.wCurrcode,
                        wExpAmt = item.wExpAmt,
                        wExpenseSubtype = item.wExpenseSubtype,
                        wExpenseType = item.wExpenseType,
                        wPaymentMethod = item.wPaymentMethod,
                        wReceiptNo = item.wReceiptNo,
                        wBookingStatus = item.wBookingStatus,
                        wStatusName = item.wStatusName,
                        wUpdBy = item.wUpdBy,
                        wUpdDt = item.wUpdDt,
                        wRemarks = item.wRemark,
                        wSeqNo = item.wSeqNo,
                        wAgentCode_Display = item.wDebitAccount,
                        wAgentCodeIn = item.wAgentCodeIn,
                        wSpaRid = item.wSpaRid,
                        wRestaurantRid = item.wRestaurantRid,
                        wTravelAgencyRid = item.wTravelAgencyRid,
                        wRefNo = item.wRefNo,
                        wBookingRefRid = item.wBookingRefRid
                    };

                    addExpLst.Add(addExp);
                }

                UcAdditionalExpensesLstVM.AdditionalExpensesList = addExpLst;
            }

            bool _oldIsInitState = IsInitState;
            this.IsInitState = true;
            this.UpdateAdditionalFee();
            this.ShowAddionalExpInProgressMsg();
            this.IsInitState = _oldIsInitState;
        }

        // 入住記錄
        private GetHotelDailyCheckInRecordByRoombookingIdRp LoadHotelCheckInData(long pBookingRoomRid) {
            var _rt = new GetHotelDailyCheckInRecordByRoombookingIdRt() {
                pBookingRoomRid = pBookingRoomRid,
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingRoomRid <= 0 ? null : __repository.GetHotelDailyCheckInRecordByRoombookingId(_rt);
        }

        private void LoadHotelCheckInDataCallback(GetHotelDailyCheckInRecordByRoombookingIdRp _rp) {
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0)
                HotelCheckInLst = new ObservableCollection<GetHotelDailyCheckInRecordByRoombookingIdResult>(_rp.wLst);
            else
                HotelCheckInLst.Clear();

        }

        // 更改入住日期
        private GetHotelChangeCheckInListByRoomBookingRidRp LoadHotelChangeData(long pBookingRoomRid) {
            var _rt = new GetHotelChangeCheckInListByRoomBookingRidRt() {
                pRoomBookingRid = pBookingRoomRid,
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingRoomRid <= 0 ? null : __repository.GetHotelChangeCheckInListByRoomBookingRid(_rt);
        }

        private void LoadHotelChangeChangeDataCallback(GetHotelChangeCheckInListByRoomBookingRidRp _rp) {
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0)
                HotelChangeLst = new ObservableCollection<GetHotelChangeCheckInListByRoomBookingRIdResult>(_rp.wLst);
            else
                HotelChangeLst.Clear();
        }

        /// <summary>
        /// 服務櫃檯默認酒店
        /// </summary>
        /// <returns></returns>
        private async Task LoadServiceCounterData() {
            var _rt = new GetServiceCounterRt() {
                pDefaultHotelCode = "",
                pRegion = "",
                pName = "",
                pStatus = ' ',
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = await Task.Run(() => __repository.GetServiceCounter(_rt));
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                //加上空值判斷，如果找不到登錄服務櫃檯，此處會報出Null Instance Exception
                string defaultHotelCd = _rp.wLst.FirstOrDefault(item => item.RowID == LoginInfo.wServiceCounterRid)?.wDefaultHotelCode;
                if (!string.IsNullOrWhiteSpace(defaultHotelCd))
                    SelectedHotel = HotelLst.Where(item => item.IsEnabled).FirstOrDefault(item => item.Title.StartsWith(defaultHotelCd));
            }
        }


        #endregion

        #region Save Booking
        /// <summary>
        /// 服務部、客人取完鑰匙后保存房間訂單
        /// </summary>
        /// <param name="pUpdBy">經手人</param>
        /// <param name="pIsStaffGetKey">是否服務部取鑰匙，是則需要發SMS</param>
        private async void SaveBookingResult(long pUpdBy, bool pIsStaffGetKey) {
            if (pUpdBy > 0) {
                // Update this.BookingResult
                this.SetBookingRoomResult();
                // Save Result
                var hasError = await this.SaveBookingResult(pUpdBy, () => {
                    // 服務部取鑰匙發SMS，客人取鑰匙不發SMS
                    if (pIsStaffGetKey) {
                        //Send sms
                        //var _smsModelLst = new List<RollsMary.Share.Models.SMS.SetSMSModel>();
                        //var _smsModel = new RollsMary.Share.Models.SMS.SetSMSModel();
                        //_smsModel.RowID = BookingRoomResult.RowID;
                        //_smsModel.SMSType = SMSTemplateType.SMS_CRM_ROOMBOOKING_COLLECTKEY;
                        //_smsModel.MainCompNo = LoginInfo.wCompMainNo;
                        //_smsModel.ActionType = 'I';
                        //_smsModel.pUpdBy = base.UpdateUserRid ?? 0;
                        //_smsModel.pNotSendSMS = true;
                        //_smsModel.pPreviewMode = true;
                        //_smsModel.pRowIDList = (new List<long>() { BookingRoomResult.RowID });

                        try {
                            CreatePopup(typeof(PopupCRMSMSPreviewView), string.Empty, new ModelBase() {
                                //bData = _smsModel,
                                bPageActionType = SMSTemplateType.SMS_CRM_ROOMBOOKING_COLLECTKEY,
                                bRowID = BookingRoomResult.RowID,
                                bRefNo = "SMS_CRM_ROOMBOOKING",
                                bGuid = __nonceGuid
                            }, true);
                        } catch (Exception e) {
                            ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.global_msgErrSMS, ParamIn.bActionType.ToString(), e.Message));
                        }
                    }

                    //load uc tasksheet
                    TaskSheetLstRt.pRelatedRid = 0;
                    TaskSheetLstRt.pRelatedRid = BookingRoomResult.RowID;
                    TaskSheetLstRt.pRelatedType = "eBookingRoom";
                });
                if (!hasError) {
                    this.PreCheckUpdateActionBar();
                    base.Run_SaveCommand();
                }
            }
        }

        private async Task<bool> SaveBookingResult(long pUpdBy, Action callback = null) {
            var hasError = true;

            if (!this.IsBusy) {
                try {
                    // 如果沒有經手人，拋出異常
                    if (pUpdBy < 0)
                        throw new ArgumentException(Lang.global_msgMissActionCode);

                    this.IsBusy = true;

                    var _rt = new ActionRoomBookingDetailsRt {
                        bActionType = ParamIn.bActionType.ToString()[0],
                        bNonceToken = __nonceGuid,
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bIp = LoginInfo.wCurrentIp
                    };
                    _rt.pBookingResult = SetBookingResult(BookingRoomResult.wBookingStatus, pUpdBy);
                    _rt.pRoomBookingResult = SetBookingRoomResult(BookingRoomResult.wBookingStatus, pUpdBy);
                    _rt.pHotelDailyCheckInLst = SetHotelCheckInResult(BookingRoomResult.wBookingStatus, pUpdBy);
                    _rt.pPassengerLst = SetPassengerResult(BookingRoomResult.wBookingStatus, pUpdBy);
                    _rt.pPassengerTravelDocLst = SetPassengerTravelDocResult(pUpdBy);
                    // 获取扣數櫃台的貨幣
                    _rt.pRoomBookingResult.wCurrCode = this.GetDebitCounterCurrrCode(BookingResult.wDebitCounterRid);
                    //根据房间资料，重新设置房间入住记录的房额、房间类型，如果在此处不同步一，可能会造成房间资料的数据跟入住记录的数据不一致的情况
                    _rt.pHotelDailyCheckInLst.Foreach(item => {
                        item.wCurrCode = _rt.pRoomBookingResult.wCurrCode;
                        item.wAllotmentGroupRid = _rt.pRoomBookingResult.wAllotmentGroupRid;
                        item.wRoomRid = _rt.pRoomBookingResult.wHotelRoomRid;
                    });

                    //datime 转string 转到WCF 解决时区
                    _rt.pBookingResult.wCancelDate = _rt.pBookingResult.wCancelDt?.ToString(ConstantString.STR_DATETIME);
                    _rt.pBookingResult.wDepositDebitDate = _rt.pBookingResult.wDepositDebitDt.ToString(ConstantString.STR_DATE);
                    _rt.pBookingResult.wCancelDebitDate = _rt.pBookingResult.wCancelDebitDt?.ToString(ConstantString.STR_DATE);
                    _rt.pBookingResult.wDebitDate = _rt.pBookingResult.wDebitDt.ToString(ConstantString.STR_DATE);
                    _rt.pRoomBookingResult.wStartDt = _rt.pRoomBookingResult.wStartDate.ToString(ConstantString.STR_DATE);
                    _rt.pRoomBookingResult.wEndDt = _rt.pRoomBookingResult.wEndtDate.ToString(ConstantString.STR_DATE);
                    _rt.pBookingResult.wExpDateTime = _rt.pBookingResult.wExpDt.ToString(ConstantString.STR_DATETIME);

                    SetDefualtValue(_rt);

                    var _rp = await Task.Run(() => __repository.ActionRoomBookingDetails(_rt, ParamIn.bActionType));
                    if (_rp.msg != "OK") {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Room", ParamIn.bActionType.ToString(), _rp.msg));
                    } else {
                        hasError = false;

                        var pBookingRoomRid = _rp.wBookingRoomRid;

                        if (pBookingRoomRid > 0) {
                            IsInitState = true;

                            if (new[] { "RF", "CL", "CO" }.Contains(_rt.pRoomBookingResult.wBookingStatus)) {
                                //Send SMS
                                if (ParamIn.bActionType != ActionType.INSERT &&
                                    __originalBookingStatus != _rt.pRoomBookingResult.wBookingStatus &&
                                    _rt.pRoomBookingResult.wBookingStatus == "RF") {
                                    __originalBookingStatus = _rt.pRoomBookingResult.wBookingStatus;
                                    decimal _chargAmount = 0;
                                    if (_rt.pRoomBookingResult.wUseAgencyAllotment == 'N' &&
                                        (_rt.pRoomBookingResult.wPaymentMethod == "DC" || _rt.pRoomBookingResult.wPaymentMethod == "CASH")) {
                                        bool _isRefund = IsHandlingFeeExisted(10011, 10000000010012);
                                        if (_isRefund && MessageBox.Show(Lang.Msg_RefundHandlingFee, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                                            _chargAmount = (SysInfo.mServiceCounter.FirstOrDefault(item => item.RowID == _rt.pBookingResult.wDebitCounterRid)?.wHandlingFee ?? 0) * DayOfStay;
                                        }
                                    }

                                    string _actionType = "";
                                    if (__oldBookingRoomResult.wHasStaffGetKey != BookingRoomResult.wHasStaffGetKey && BookingRoomResult.wGetKeyMethod == "1") {       // Service Department Code
                                        _actionType = "COUNTER";
                                    } else if (__oldBookingRoomResult.wHasStaffGetKey != BookingRoomResult.wHasStaffGetKey && BookingRoomResult.wGetKeyMethod == "2") {  // Hotel Front Desk Code
                                        _actionType = "HOTEL";
                                    } else if (BookingRoomResult.wGetKeyMethod == "1") {       // Service Department Code
                                        _actionType = "COUNTER";
                                    } else if (BookingRoomResult.wGetKeyMethod == "2") {  // Hotel Front Desk Code
                                        _actionType = "HOTEL";
                                    }

                                    if (!string.IsNullOrWhiteSpace(_actionType)) {
                                        var _smsModel = new RollsMary.Share.Models.SMS.SetSMSPreviewModel();
                                        _smsModel.RowID = __bookingRoomResult.RowID;                  // Must be a key
                                                                                                      //_smsModel.pExtNo = _actionType;
                                        _smsModel.pTelNo = _chargAmount.ToString();

                                        if (_actionType == "COUNTER") {
                                            _smsModel.SMSType = SMSTemplateType.SMS_CRM_ROOMBOOKING_COUNTERCOLLECTKEY_CANCEL;
                                        } else {
                                            _smsModel.SMSType = SMSTemplateType.SMS_CRM_ROOMBOOKING_HOTELCOLLECTKEY_CANCEL;
                                        }

                                        CreatePopup(typeof(PopupCRMSMSPreviewView), string.Empty, new ModelBase() {
                                            bPageActionType = _smsModel.SMSType,
                                            bRowID = _smsModel.RowID,
                                            bRefNo = "SMS_CRM_ROOMBOOKING",
                                            bData = _smsModel,
                                            bGuid = __nonceGuid
                                        }, true);
                                    }
                                }

                                base.Run_CloseCommand();
                            } else {

                                await this.LoadBookingRoom(pBookingRoomRid);
                                await UpdateBookingData(true);

                                TaskSheetLstRt.pRelatedRid = pBookingRoomRid;
                                TaskSheetLstRt.pRelatedType = "eBookingRoom";

                                GetDocumentByRefTableRt.pRefRID = pBookingRoomRid;
                                GetDocumentByRefTableRt.pRefTable = "eBookingRoom";

                                //此處需要使用eBookingHotel.wBookingRid，而不是eBookingRoom.wBookingRid
                                UcBookingRelatedExpTranVM.BookingRid = BookingHotelResult.wBookingRid;
                                //ActionRoomBookingDetails返回值的bookingId為eBookingRoom.RowId，而非eBooking.RowId
                                UcBookingRelatedExpTranVM.BookingRoomRid = pBookingRoomRid;
                                UcBookingRelatedExpTranVM.LangCd = LoginInfo.wUsrSysLang;
                                UcBookingRelatedExpTranVM.Status = 'A';
                                UcBookingRelatedExpTranVM.LoadData();

                                UcCashTransferVM.BookingRid = BookingRoomResult.wBookingRid;
                                await UcCashTransferVM.LoadData();

                                KeepOldBookingResult();

                                ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);

                                if (ParamIn.bActionType == ActionType.INSERT) {
                                    ParamIn.bActionType = ActionType.UPDATE;
                                }

                                this.IsInitState = false;
                                this.IsDirty = false;

                                // Send SMS
                                //----------------------------------------------------------
                                if (ParamIn.bActionType != ActionType.INSERT &&
                                    __originalBookingStatus != _rt.pRoomBookingResult.wBookingStatus &&
                                    (new[] { "C", "RF", "UQ", "CL" }.Contains(_rt.pRoomBookingResult.wBookingStatus))) {
                                    __originalBookingStatus = _rt.pRoomBookingResult.wBookingStatus;

                                    __chargeGuid = "";
                                    if (_rt.pRoomBookingResult.wUseAgencyAllotment == 'N' &&
                                        _rt.pRoomBookingResult.wBookingStatus == "C" &&
                                        (_rt.pRoomBookingResult.wPaymentMethod == "DC" || _rt.pRoomBookingResult.wPaymentMethod == "CASH") &&
                                        MessageBox.Show(Lang.Msg_AddAdditionExpConfForDC, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {

                                        await AddAdditionalExpense(10000000010012);
                                    }

                                    string _actionType = "";
                                    if (__oldBookingRoomResult.wHasStaffGetKey != BookingRoomResult.wHasStaffGetKey && BookingRoomResult.wGetKeyMethod == "1") {       // Service Department Code
                                        _actionType = "COUNTER";
                                    } else if (__oldBookingRoomResult.wHasStaffGetKey != BookingRoomResult.wHasStaffGetKey && BookingRoomResult.wGetKeyMethod == "2") {  // Hotel Front Desk Code
                                        _actionType = "HOTEL";
                                    } else if (new[] { "RF", "UQ", "CL" }.Contains(_rt.pRoomBookingResult.wBookingStatus) && BookingRoomResult.wGetKeyMethod == "1") {       // Service Department Code
                                        _actionType = "COUNTER";
                                    } else if (string.IsNullOrEmpty(__oldBookingRoomResult.wGetKeyMethod) &&
                                                 new[] { "RF", "UQ", "CL" }.Contains(_rt.pRoomBookingResult.wBookingStatus) && BookingRoomResult.wGetKeyMethod == "2") {  // Hotel Front Desk Code
                                        _actionType = "HOTEL";
                                    } else if (BookingRoomResult.wGetKeyMethod == "1") {       // Service Department Code
                                        _actionType = "COUNTER";
                                    } else if (BookingRoomResult.wGetKeyMethod == "2") {  // Hotel Front Desk Code
                                        _actionType = "HOTEL";
                                    }

                                    if (!string.IsNullOrWhiteSpace(_actionType)) {
                                        List<RollsMary.Share.Models.SMS.SetSMSModel> smsModelList = new List<RollsMary.Share.Models.SMS.SetSMSModel>();
                                        RollsMary.Share.Models.SMS.SetSMSPreviewModel _smsModel = new RollsMary.Share.Models.SMS.SetSMSPreviewModel();
                                        _smsModel.RowID = __bookingRoomResult.RowID;                  // Must be a key
                                                                                                      //_smsModel.pExtNo = _actionType;
                                        if (new[] { "RF", "UQ", "CL" }.Contains(_rt.pRoomBookingResult.wBookingStatus)) {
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

                                        CreatePopup(typeof(PopupCRMSMSPreviewView), string.Empty, new ModelBase() {
                                            bPageActionType = _smsModel.SMSType,
                                            bRowID = _smsModel.RowID,
                                            bRefNo = "SMS_CRM_ROOMBOOKING",
                                            bData = _smsModel,
                                            bGuid = __chargeGuid
                                        }, true);
                                    }
                                }
                            }
                        }

                        this.IsBookingInProcess = BookingRoomResult.wBookingStatus.IsNull("P") == "P";

                        callback?.Invoke();
                    }
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Room", ParamIn.bActionType.ToString(), e.Message));
                } finally {
                    this.IsBusy = false;
                }
            }

            return hasError;
        }

        private SetBookingResult SetBookingResult(string pBookingStatus, long pUpdBy) {
            pBookingStatus = pBookingStatus.IsNull("P").ToUpper();

            var _bookingResult = new SetBookingResult {
                RowID = BookingRoomResult.wBookingRid, // 此處最好不要用BookingResult.RowID，Insert時，BookingResult.RowID = BookingHotelResult.wBookingRid
                wBookingType = "ROOM",
                wRefNo = BookingRoomResult.wBookingRid > 0 ? BookingResult.wRefNo : BookingHotelRefNo,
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
                wApprovalAgentCodeIn = UcStrCounterAndAccountVM.wOwnerCode.IsNull(string.Empty),
                wDebitDt = UcDebitDateVM.wDebitDate ?? DateTime.Now.Date,
                wDebitDate = (UcDebitDateVM.wDebitDate ?? DateTime.Now.Date).ToString(ConstantString.STR_DATE),
                wExpDt = UcDebitDateVM.wExpenseDateTime ?? DateTime.Now,
                wExpDateTime = (UcDebitDateVM.wExpenseDateTime ?? DateTime.Now).ToString(ConstantString.STR_DATETIME),
                wCrtBy = BookingRoomResult.wBookingRid > 0 ? BookingResult.wCrtBy : pUpdBy,
                wCrtDt = BookingRoomResult.wBookingRid > 0 ? BookingResult.wCrtDt : RollsMary.Share.Utils.Now,
                wUpdBy = pUpdBy,
                wUpdDt = RollsMary.Share.Utils.Now,
                wUseTravelPkg = UcTravelPackageVM.IsUseTravelPackage ? 'Y' : 'N',
                wTravePkgRid = !UcTravelPackageVM.IsUseTravelPackage ? 0 : UcTravelPackageVM.wTravePkgRid.TryParse<long>(),
                wEventCodeRid = UcTravelPackageVM.wEventCodeRid,
                wDeptFollwedCd = UcStrCounterAndAccountVM.wDeptFollwedCd.IsNull(string.Empty),
                wStaffTelephone = UcStrCounterAndAccountVM.wStaffTelephone.IsNull(string.Empty),
                wStaffFollwedRid = UcStrCounterAndAccountVM.wStaffFollwedRid > 0 ? UcStrCounterAndAccountVM.wStaffFollwedRid : -1,
                wAsstBookerEmail = UcStrCounterAndAccountVM.wAsstBookerEmail.IsNull(string.Empty),
                wOwnerAuthTelephone = UcStrCounterAndAccountVM.wOwnerAuthTelephone.IsNull(string.Empty),
                wDepositAmt = UcStrCounterAndAccountVM.wDepositAmt,
                wDepositDebitDt = UcStrCounterAndAccountVM.wDepositDebitDate ?? DateTime.Today,
                wGiftReasonCd = BookingResult.wGiftReasonCd.IsNull(string.Empty),
                wBookingStatus = pBookingStatus,
                wCoordinator = UcStrCounterAndAccountVM.wCoordinator,
                wIsUser = UcStrCounterAndAccountVM.IsUser ? 'Y' : 'N',
                wUser = UcStrCounterAndAccountVM.wUser,
                wProgramCentreRid = BookingResult.wProgramCentreRid,
                
            };

            if (new[] { "CL", "UQ", "RF" }.Contains(pBookingStatus)) {
                _bookingResult.wCancelBy = pUpdBy;
                _bookingResult.wCancelDt = UcDebitDateVM.wCancelDate;
                _bookingResult.wCancelDate = UcDebitDateVM.wCancelDate?.ToString(ConstantString.STR_DATE);
                _bookingResult.wCancelDebitDt = UcDebitDateVM.wCancelDebitDate;
                _bookingResult.wCancelDebitDate = UcDebitDateVM.wCancelDebitDate?.ToString(ConstantString.STR_DATE);
            }

            if (new[] { "CL", "RF" }.Contains(pBookingStatus)) {
                _bookingResult.wCancelReasonCd = UcDebitDateVM.wCancelReason.IsNull(string.Empty);
                _bookingResult.wOtherReason = UcDebitDateVM.wOtherReason.IsNull(string.Empty);
            } else {
                _bookingResult.wCancelReasonCd = string.Empty;
                _bookingResult.wOtherReason = string.Empty;
            }

            _bookingResult.wDepositDebitDate = _bookingResult.wDepositDebitDt.ToString(ConstantString.STR_DATE);

            return _bookingResult;
        }

        private GetBookingRoomResult SetBookingRoomResult(string pBookingStatus, long pUpdBy) {
            pBookingStatus = pBookingStatus.IsNull("P").ToUpper();
            
            return new GetBookingRoomResult {
                RowID = BookingRoomResult.RowID,
                wBookingRid = BookingRoomResult.wBookingRid,
                wHotelBookingRid = BookingRoomResult.wHotelBookingRid,
                wRequestRid = BookingRoomResult.wRequestRid,
                wHotelRid = BookingRoomResult.wHotelRid,
                wHotelRoomRid = UseAgencyAllotment ? -1 : BookingRoomResult.wHotelRoomRid,
                wTravelAgencyRid = UseAgencyAllotment ? BookingRoomResult.wTravelAgencyRid : -1,
                wAllotmentGroupRid = UseAgencyAllotment ? -1 : AllotmentGroupRid,
                wOrderNo = BookingRoomResult.wOrderNo,
                wBedType = BookingRoomResult.wBedType,
                wStartDate = CheckInDate,
                wEndtDate = CheckOutDate,
                wDayOfStay = DayOfStay,
                wPaymentMethod = PaymentMethod,
                wReceiptNo = BookingRoomResult.wReceiptNo,
                wVoucherNo = BookingRoomResult.wVoucherNo,
                wConfirmationNo = BookingRoomResult.wConfirmationNo,
                wCashReceiptNo = BookingRoomResult.wCashReceiptNo,
                wCashTransferReceiptNo = BookingRoomResult.wCashTransferReceiptNo,
                wGetKeyMethod = BookingRoomResult.wGetKeyMethod,
                wCurrCode = BookingRoomResult.wCurrCode,
                wUseMemberCard = BookingRoomResult.wUseMemberCard,
                wIncludeBreakfast = IsIncludeBreakfast,
                wUseExtraAllotment = UseExtraAllotment ? 'Y' : 'N',
                wUseUpAllotment = IsUseUpAllotment,
                wTotalAmount = TotalAmount,
                wAdditionalFee = BookingRoomResult.wAdditionalFee,
                wActualTotalAmount = BookingRoomResult.wActualTotalAmount,
                wTotalCost = TotalCost,
                wRoomNo = BookingRoomResult.wRoomNo,
                wGetKeyPasscode = BookingRoomResult.wGetKeyPasscode,
                wHasStaffGetKey = BookingRoomResult.wHasStaffGetKey,
                wHasClientGetKey = BookingRoomResult.wHasClientGetKey,
                wReGetKeyDate = BookingRoomResult.wReGetKeyDate,
                wSmsCount = BookingRoomResult.wSmsCount,
                wIsConsigned = BookingRoomResult.wIsConsigned,
                wSameFloor = BookingRoomResult.wSameFloor,
                wRoomExpenseState = BookingRoomResult.wRoomExpenseState,
                wCallCustomer = BookingRoomResult.wCallCustomer,
                wQuickCollectKey = BookingRoomResult.wQuickCollectKey,
                wIsCleaning = BookingRoomResult.wIsCleaning,
                wWarmReminderSMS = BookingRoomResult.wWarmReminderSMS,
                wNoteRemark = BookingRoomResult.wNoteRemark,
                wIsConnectedRoom = BookingRoomResult.wIsConnectedRoom,
                wIsSmoke = BookingRoomResult.wIsSmoke,
                wIsExtraBed = BookingRoomResult.wIsExtraBed,
                wRemark = BookingRoomResult.wRemark,
                wCheckoutRemarks = BookingRoomResult.wCheckoutRemarks,
                wRoomSMSSent = BookingRoomResult.wRoomSMSSent,
                wDisplayAgencyHotel = DisplayAgencyHotel ? 'Y' : 'N',
                wUseAgencyAllotment = UseAgencyAllotment ? 'Y' : 'N',
                wUnqualifiedRid = BookingRoomResult.wUnqualifiedRid,
                wCounterRid = BookingRoomResult.wCounterRid,
                wVIPCompNo = BookingRoomResult.wVIPCompNo,
                wVIPNo = BookingRoomResult.wVIPNo,
                wStatus = BookingRoomResult.wStatus == 'T' ? 'T' : 'A',
                wBookingStatus = pBookingStatus,
                wOldBookingStatus = this.__oldBookingStatus, // 返回此值用来判断订单是否被其他用户做了状态转换操作（确认消费等）
                wCrtBy = BookingRoomResult.RowID > 0 ? BookingRoomResult.wCrtBy : pUpdBy,
                wCrtDt = BookingRoomResult.RowID > 0 ? BookingRoomResult.wCrtDt : RollsMary.Share.Utils.Now,
                wUpdBy = pUpdBy,
                wUpdDt = RollsMary.Share.Utils.Now,
                wOccupancy = NumberPeople //OP#1043 新增人數

            };
        }

        private GetPassengerDetailsResult[] SetPassengerResult(string pBookingStatus, long pUpdBy) {
            pBookingStatus = pBookingStatus.IsNull("P").ToUpper();

            var _passengerLst = PassengerLst.Select(item => new GetPassengerDetailsResult {
                RowID = item.RowID,
                wBookingRid = item.wBookingRid,
                wRoomBookingRid = BookingRoomResult.RowID,
                wPersonRid = item.wPersonRid,
                wClientTicketNo = string.Empty,
                wStatus = item.wStatus.IsNull("A"),
                wRemark = item.wRemark.IsNull(string.Empty),
                wRequesterAcc = item.wRequesterAcc > 0 ? item.wRequesterAcc : -1,
                wUpdBy = pUpdBy,
                wUpdDt = RollsMary.Share.Utils.Now,
                wCrtBy = pUpdBy,
                wCrtDt = RollsMary.Share.Utils.Now,
                wType = BookingType.HOTEL.ToString(),
                wAmount = item.wAmount,
                wCost = item.wCost,
                wPassengerSeqNo = item.wPassengerSeqNo,
                wCancelBy = item.wCancelBy,
                wCancelDebitDt = item.wCancelDebitDt,
                wCancelDt = item.wCancelDt,
                wCancelReasonCd = item.wCancelReasonCd.IsNull(string.Empty),
                wOtherReason = item.wOtherReason.IsNull(string.Empty),
                wIsWaiting = 'N',
                wRouteRid = -1,
                wPassengerBookingStatus = item.wPassengerBookingStatus,
            }).ToArray();

            if (pBookingStatus == "CL" || pBookingStatus == "RF" || pBookingStatus == "UQ")
                _passengerLst.Where(item => item.wStatus == "A").Foreach(item => item.wPassengerBookingStatus = "CL");
            else if (pBookingStatus == "C")
                _passengerLst.Where(item => item.wStatus == "A").Foreach(item => item.wPassengerBookingStatus = "C");

            return _passengerLst.ToArray();
        }

        private SetPassengerTravelDocResult[] SetPassengerTravelDocResult(long pUpdBy) {
            return this.__setPassengerTravelDocLst?.Foreach(item => {
                item.wUpdBy = pUpdBy.ToString();
                item.wUpdDt = RollsMary.Share.Utils.Now;
            }).ToArray();
        }

        private GetHotelDailyCheckInRecordByRoombookingIdResult[] SetHotelCheckInResult(string pBookingStatus, long pUpdBy) {
            pBookingStatus = pBookingStatus.IsNull("P").ToUpper();

            return HotelCheckInLst.Select(item => new GetHotelDailyCheckInRecordByRoombookingIdResult {
                RowID = item.RowID,
                wAgencyRoom = item.wAgencyRoom == 'Y' ? 'Y' : 'N',
                wAllotmentGroupRid = item.wAllotmentGroupRid,
                wBookingStatus = pBookingStatus,
                wAllotmentType = item.wAllotmentType,
                wBookingDate = item.wBookingDate.Date,
                wCName = item.wCName,
                wCost = item.wCost,
                wUpdBy = pUpdBy,
                wCrtDt = RollsMary.Share.Utils.Now,
                wDismiss = item.wDismiss == 'Y' ? 'Y' : 'N',
                wExtent = item.wExtent == 'Y' ? 'Y' : 'N',
                wExtraRoom = item.wExtraRoom == 'Y' ? 'Y' : 'N',
                wHotelName = item.wHotelName,
                wHotelRid = item.wHotelRid,
                wIncludeBreakfast = item.wIncludeBreakfast == 'Y' ? 'Y' : 'N',
                wPrice = item.wPrice,
                wExtraBed = item.wExtraBed == 'Y' ? 'Y' : 'N',
                wBreakfastPrice = item.wBreakfastPrice,
                wExtraBedPrice = item.wExtraBedPrice,
                wRoomBookingRid = item.wRoomBookingRid,
                WRoomName = item.WRoomName,
                wRoomNo = item.wRoomNo,
                wRoomRid = item.wRoomRid,
                wStatus = item.wStatus == 'T' ? 'T' : 'A'
            }).ToArray();
        }

        private void SetBookingRoomResult() {           
            BookingRoomResult.wUseMemberCard = BookingRoomResult.wUseMemberCard == 'Y' ? 'Y' : 'N';
            BookingRoomResult.wDisplayAgencyHotel = DisplayAgencyHotel ? 'Y' : 'N';
            BookingRoomResult.wUseAgencyAllotment = UseAgencyAllotment ? 'Y' : 'N';
            BookingRoomResult.wIncludeBreakfast = IsIncludeBreakfast;
            BookingRoomResult.wUseExtraAllotment = UseExtraAllotment ? 'Y' : 'N';
            BookingRoomResult.wUseUpAllotment = IsUseUpAllotment;
            BookingRoomResult.wRoomNo = RoomNumber.IsNull(string.Empty);
            BookingRoomResult.wHotelRoomRid = UseAgencyAllotment ? -1 : BookingRoomResult.wHotelRoomRid;
            BookingRoomResult.wGetKeyMethod = BookingRoomResult.wGetKeyMethod.IsNull(string.Empty);
            BookingRoomResult.wCashReceiptNo = BookingRoomResult.wCashReceiptNo;
            BookingRoomResult.wBedType = BookingRoomResult.wBedType.IsNull(string.Empty);
            BookingRoomResult.wHasStaffGetKey = BookingRoomResult.wHasStaffGetKey == 'Y' ? 'Y' : 'N';
            BookingRoomResult.wHasClientGetKey = BookingRoomResult.wHasClientGetKey == 'Y' ? 'Y' : 'N';
            BookingRoomResult.wIsConsigned = BookingRoomResult.wIsConsigned == 'Y' ? 'Y' : 'N';
            BookingRoomResult.wSameFloor = BookingRoomResult.wSameFloor == 'Y' ? 'Y' : 'N';
            BookingRoomResult.wCallCustomer = BookingRoomResult.wCallCustomer == 'Y' ? 'Y' : 'N';
            BookingRoomResult.wQuickCollectKey = BookingRoomResult.wQuickCollectKey == 'Y' ? 'Y' : 'N';
            BookingRoomResult.wIsCleaning = BookingRoomResult.wIsCleaning == 'Y' ? 'Y' : 'N';
            BookingRoomResult.wWarmReminderSMS = BookingRoomResult.wWarmReminderSMS == 'Y' ? 'Y' : 'N';
            BookingRoomResult.wNoteRemark = BookingRoomResult.wNoteRemark == 'Y' ? 'Y' : 'N';
            BookingRoomResult.wIsConnectedRoom = BookingRoomResult.wIsConnectedRoom == 'Y' ? 'Y' : 'N';
            BookingRoomResult.wIsSmoke = BookingRoomResult.wIsSmoke == 'Y' ? 'Y' : 'N';
            BookingRoomResult.wIsExtraBed = BookingRoomResult.wIsExtraBed == 'Y' ? 'Y' : 'N';
            BookingRoomResult.wRoomSMSSent = BookingRoomResult.wRoomSMSSent == 'Y' ? 'Y' : 'N';
            BookingRoomResult.wOrderNo = BookingRoomResult.wOrderNo.IsNull(string.Empty);
            BookingRoomResult.wConfirmationNo = BookingRoomResult.wConfirmationNo.IsNull(string.Empty);
            BookingRoomResult.wRemark = BookingRoomResult.wRemark.IsNull(string.Empty);
            BookingRoomResult.wRoomNo = BookingRoomResult.wRoomNo.IsNull(string.Empty);
            BookingRoomResult.wRoomExpenseState = BookingRoomResult.wRoomExpenseState.IsNull(string.Empty);
            BookingRoomResult.wVoucherNo = BookingRoomResult.wVoucherNo.IsNull(string.Empty);
            BookingRoomResult.wReceiptNo = BookingRoomResult.wReceiptNo.IsNull(string.Empty);
            BookingRoomResult.wCashReceiptNo = BookingRoomResult.wCashReceiptNo.IsNull(string.Empty);
            BookingRoomResult.wCashTransferReceiptNo = BookingRoomResult.wCashTransferReceiptNo.IsNull(string.Empty);
            BookingRoomResult.wGetKeyPasscode = BookingRoomResult.wGetKeyPasscode.IsNull(string.Empty);
            BookingRoomResult.wAsstBooker = UcStrCounterAndAccountVM.ComboText;
            BookingRoomResult.wAssBookerTel = UcStrCounterAndAccountVM.wAssistantBookerPhn;
            BookingRoomResult.wReqDepartment = UcStrCounterAndAccountVM.wDepartmentRequested;
            BookingRoomResult.wReqUserRid = UcStrCounterAndAccountVM.wStaffRequested.TryParse<long>(-1);
            BookingRoomResult.wReqCounterRid = UcStrCounterAndAccountVM.wReqStrCounter.TryParse<long>(-1);
            BookingRoomResult.wApprovalAgentCodeIn = UcStrCounterAndAccountVM.wOwnerCode.IsNull(string.Empty);
            BookingRoomResult.wCancelDebitDt = UcDebitDateVM.wCancelDebitDate;          

        }

        private bool IsHandlingFeeExisted(long pExpenseType, long pExpenseSubType) {
            return UcAdditionalExpensesLstVM.AdditionalExpensesList?.Count(item => item.wExpenseType == pExpenseType && item.wExpenseSubtype == pExpenseSubType && item.wBookingStatus == "C") > 0;
        }

        private void LoadUserInfo() {
            if (string.IsNullOrWhiteSpace(LoginInfo.wCName)) {
                var _rt = new GetMUsr_ByIdRt() {
                    pLangCd = LoginInfo.wUsrSysLang,
                    pRowId = LoginInfo.wUserRid.GetValueOrDefault(-1),
                    bIp = LoginInfo.wCurrentIp
                };

                var _rp = __repository.GetMUsr_ById(_rt);
                if (_rp?.msg == "OK" && _rp.wLst?.Length > 0)
                    LoginInfo.wCName = _rp.wLst.FirstOrDefault()?.wCName;
            }
        }

        private void SetDefualtValue(ActionRoomBookingDetailsRt rt) {
            string _bookingStatus = rt.pRoomBookingResult.wBookingStatus.IsNull("P");
            if (new[] { "P", "CL", "UQ", "RF" }.Contains(_bookingStatus)) {
                rt.pRoomBookingResult.wPaymentMethod = rt.pRoomBookingResult.wPaymentMethod.IsNull(__oldBookingRoomResult.wPaymentMethod);
                rt.pBookingResult.wReqDepartment = rt.pBookingResult.wReqDepartment.IsNull("0");
            }
        }
        #endregion

        #region Copy Booking
        private void CopyBooking(Object pRecord) {
            if (BookingRoomResult.RowID <= 0 || BookingRoomResult.wBookingRid <= 0) {
                ShowMessage(DialogType.Information, Lang.Msg_SaveBookingValidationMessage);
            } else {
                var actionBooking = new ActionRoomBookingDetailsRt() { bIp = LoginInfo.wCurrentIp };
                actionBooking.pBookingResult = SetBookingResult("P", 0);
                actionBooking.pRoomBookingResult = SetBookingRoomResult("P", 0);
                actionBooking.pHotelDailyCheckInLst = HotelCheckInLst.ToArray();

                base.Run_CloseCommand();

                ModelBase _param = new ModelBase() { bData = actionBooking, bActionType = ActionType.COPY, bFunctionCd = ViewModelCode.BOOKINGCHECKINLST, bRowID = ParamIn.bRowID, bType = "COPY" };
                CreatePopup(typeof(RoomBookingDtlView), string.Empty, _param, true, ActionType.COPY);
            }
        }

        private void UpdateBookingDataCopy(SetBookingResult pBookingResult) {
            BookingResult.wRefNo = string.Empty;
            BookingResult.wDebitCounterRid = pBookingResult.wDebitCounterRid;
            BookingResult.wReqCounterRid = pBookingResult.wReqCounterRid;
            BookingResult.wReqAgentCodeIn = pBookingResult.wReqAgentCodeIn;
            BookingResult.wDebitAgentCodeIn = pBookingResult.wDebitAgentCodeIn;
            BookingResult.wAsstBooker = pBookingResult.wAsstBooker;
            BookingResult.wAssBookerTel = pBookingResult.wAssBookerTel;
            BookingResult.wReqCustomerRid = pBookingResult.wReqCustomerRid;
            BookingResult.wReqDepartment = pBookingResult.wReqDepartment;
            BookingResult.wReqUserRid = pBookingResult.wReqUserRid;
            BookingResult.wDebitCustomerRid = pBookingResult.wDebitCustomerRid;
            BookingResult.wApprovalAgentCodeIn = pBookingResult.wApprovalAgentCodeIn;
            BookingResult.wAsstBookerEmail = pBookingResult.wAsstBookerEmail;
            BookingResult.wDeptFollwedCd = pBookingResult.wDeptFollwedCd;
            BookingResult.wStaffFollwedRid = pBookingResult.wStaffFollwedRid;
            BookingResult.wStaffTelephone = pBookingResult.wStaffTelephone;
            BookingResult.wOwnerAuthTelephone = pBookingResult.wOwnerAuthTelephone;
            BookingResult.wDepositAmt = 0;
            BookingResult.wCoordinator = pBookingResult.wCoordinator;
            BookingResult.wIsUser = pBookingResult.wIsUser;
            BookingResult.wUser = pBookingResult.wUser;
            BookingResult.wProgramCentreRid = pBookingResult.wProgramCentreRid;
            BookingHotelRefNo = pBookingResult.wRefNo.Split('-')[0];
        }

        private void UpdateBookingRoomDataByCopy(GetBookingRoomResult pRoomBookingResult) {
            //Load 旅游套票
            BookingRoomResult.wTravelAgencyRid = pRoomBookingResult.wTravelAgencyRid;

            //Load 预定资料
            PaymentMethod = pRoomBookingResult.wPaymentMethod;
            BookingRoomResult.wPaymentMethod = pRoomBookingResult.wPaymentMethod;
            BookingRoomResult.wOrderNo = pRoomBookingResult.wOrderNo;
            BookingRoomResult.wHotelRid = pRoomBookingResult.wHotelRid;

            BookingRoomResult.wHotelRoomRid = pRoomBookingResult.wHotelRoomRid;
            DisplayAgencyHotel = pRoomBookingResult.wDisplayAgencyHotel == 'Y';
            UseAgencyAllotment = pRoomBookingResult.wUseAgencyAllotment == 'Y';
            AllotmentGroupRid = pRoomBookingResult.wAllotmentGroupRid;
            CheckInDate = pRoomBookingResult.wStartDate;
            CheckOutDate = pRoomBookingResult.wEndtDate;
            TotalAmount = pRoomBookingResult.wTotalAmount;
            BookingRoomResult.wActualTotalAmount = pRoomBookingResult.wActualTotalAmount;
            BookingRoomResult.wRemark = pRoomBookingResult.wRemark;
            BookingRoomResult.wCashReceiptNo = pRoomBookingResult.wCashReceiptNo;
            BookingRoomResult.wTravelAgencyRid = pRoomBookingResult.wTravelAgencyRid;
            UseExtraAllotment = pRoomBookingResult.wUseExtraAllotment == 'Y';
            IsUseUpAllotment = pRoomBookingResult.wUseUpAllotment;
            BookingRoomResult.wBedType = pRoomBookingResult.wBedType;
            BookingRoomResult.wConfirmationNo = pRoomBookingResult.wConfirmationNo;
            IsIncludeBreakfast = pRoomBookingResult.wIncludeBreakfast;
            DayOfStay = pRoomBookingResult.wDayOfStay;
            TotalCost = pRoomBookingResult.wTotalCost;
            BookingRoomResult.wUseMemberCard = pRoomBookingResult.wUseMemberCard;
            BookingRoomResult.wCheckoutRemarks = pRoomBookingResult.wCheckoutRemarks;
            //Load 其他资料
            RoomNumber = pRoomBookingResult.wRoomNo;
            BookingRoomResult.wGetKeyMethod = pRoomBookingResult.wGetKeyMethod;
            BookingRoomResult.wReGetKeyDate = pRoomBookingResult.wReGetKeyDate;
            BookingRoomResult.wSameFloor = pRoomBookingResult.wSameFloor;
            BookingRoomResult.wRoomExpenseState = pRoomBookingResult.wRoomExpenseState;
            BookingRoomResult.wIsConsigned = pRoomBookingResult.wIsConsigned;
            BookingRoomResult.wCallCustomer = pRoomBookingResult.wCallCustomer;
            BookingRoomResult.wQuickCollectKey = pRoomBookingResult.wQuickCollectKey;
            BookingRoomResult.wIsCleaning = pRoomBookingResult.wIsCleaning;
            BookingRoomResult.wNoteRemark = pRoomBookingResult.wNoteRemark;
            BookingRoomResult.wIsConnectedRoom = pRoomBookingResult.wIsConnectedRoom;
            BookingRoomResult.wIsSmoke = pRoomBookingResult.wIsSmoke;
            BookingRoomResult.wIsExtraBed = pRoomBookingResult.wIsExtraBed;
        }
        #endregion

        #region 更改入住日期
        private void AddChangeCheckIn() {
            //重新設置酒店、配額、房間，否則完成后馬上修改入住日期，入住記錄會沒有值
            // BookingRoomResult.wHotelRid = this.__selectedHotelRid;
            BookingRoomResult.wHotelName = this.SelectedHotel?.Title.Split('-').Last().Trim();
            BookingRoomResult.wAllotmentGroupRid = this.AllotmentGroupRid;
            BookingRoomResult.wAllotmentName = this.SelectedAllotmentRoom?.Title.Split('-').Last().Trim();
            // BookingRoomResult.wHotelRoomRid = this.__selectedRoomid;
            BookingRoomResult.wHotelRoomName = this.SelectedRoom?.Title.Split('-').Last().Trim();
            BookingRoomResult.wRoomNo = RoomNumber;//用来check 更改时间后 房号是否重复 
            var _param = new ModelBase() {
                bRowID = BookingRoomResult.RowID,
                bMsg = UcStrCounterAndAccountVM.wDepositDebitDate.ToString() + ',' + BookingResult.wDepositAmt + ',' + BookingResult.wDepositDebitDt,
                bData = BookingRoomResult,
                bActionType = ActionType.INSERT,
                bFunctionCd = ViewModelCode.CHANGECHECKINDATEDTL
            };
            CreatePopup(typeof(ChangeCheckinDateDtlView), string.Empty, _param, true, ActionType.INSERT);

            //var _roomBooking = _param?.bData as GetBookingRoomByBookingRidResult;
            ////數據改變了則重新load
            //LoadBookingRoomByChangeCheckIn(BookingRoomResult);

            //var _bookingRp = LoadBookingData(BookingRoomResult.wBookingRid);
            //LoadBookingDataCallback(_bookingRp);
            //await UpdateBookingData(true);

            ////更改動作: 每次都要做更改作都要生成一個新的取房密碼
            //BookingRoomResult.wGetKeyPasscode = (_roomBooking).wGetKeyPasscode;

            //數據改變了則重新load
            this.ReloadBookingRoomAfterHotelChange(BookingRoomResult.RowID);
        }

        private void EditChangeCheckIn(GetHotelChangeCheckInListByRoomBookingRIdResult result) {
            var _result = new GetHotelChangeCheckInListResult {
                wRoomBookingRid = result.wRoomBookingRid,
                RowID = result.RowID,
                UseAgencyAllotment = BookingRoomResult.wUseAgencyAllotment
            };
            var _param = new ModelBase() {
                bRowID = _result.RowID,
                bData = _result,
                bActionType = ActionType.UPDATE,
                bFunctionCd = ViewModelCode.CHANGECHECKINDATEDTL
            };
            CreatePopup(typeof(ChangeCheckinDateDtlView), string.Empty, _param, true, ActionType.UPDATE);

            //數據改變了則重新load
            //if (_param?.bData as GetHotelChangeCheckInListResult != _result) {
            //    LoadBookingRoomByChangeCheckIn(_param.bData as GetBookingRoomByBookingRidResult);

            //    //task:更改日期記錄版面更改場館及戶口資料時,房間訂務內的場館及戶口資料都要跟着變--> 判断是否rowid 的最大的 如果不是 说明edit不是最新的更改记录 也不用重新Load 数据
            //    if (HotelChangeCheckInLst.Where(x => x.RowID > result.RowID)?.Any() == false) {
            //        var _bookingRp = LoadBookingData(BookingRoomResult.wBookingRid);
            //        LoadBookingDataCallback(_bookingRp);

            //        await UpdateBookingData(true);
            //    }
            //}

            //數據改變了則重新load
            this.ReloadBookingRoomAfterHotelChange(result.wRoomBookingRid);
        }

        private async void ReloadBookingRoomAfterHotelChange(long pBookingRoomRid) {
            this.IsInitState = true;
            this.IsBusy = true;

            await this.LoadBookingRoom(pBookingRoomRid);
            await UpdateBookingData(true);
            UpdateBookingRoom();

            UcBookingRelatedExpTranVM.LoadData();

            KeepOldBookingResult();
            PreCheckUpdateActionBar();

            this.IsInitState = false;
            this.IsBusy = false;
        }

        private void UpdateBookingRoom() {
            Set_CommandEnable(CommandLst.ResetCommand, false);
            Set_CommandEnable(CommandLst.SearchCommand, false);
            Set_CommandEnable(CommandLst.PreviewCommand, false);
            Set_CommandEnable(CommandLst.SavePrintCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.ExportCommand, false);
            Set_CommandEnable(CommandLst.ApproveCommand, false);

            UcDebitDateVM.wDebitDate = BookingResult.wDebitDt;
            UcDebitDateVM.wExpenseDateTime = BookingResult.wExpDt;
            UcDebitDateVM.wCancelReason = UcDebitDateVM.wCancelReason.IsNull(BookingResult.wCancelReasonCd);

            BookingHotelRefNo = BookingRoomResult.wRefNo.Split('-')[0];
            RoomNumber = BookingRoomResult.wRoomNo;
            DisplayAgencyHotel = BookingRoomResult.wDisplayAgencyHotel == 'Y';
            UseAgencyAllotment = BookingRoomResult.wUseAgencyAllotment == 'Y';
            //修改入住日期不应该影响房间的付款方式
            //SelectedPaymentMethod = roomBookingDetails.wPaymentMethodCode;
            CheckInDate = BookingRoomResult.wStartDate;
            CheckOutDate = BookingRoomResult.wEndtDate;
            TotalCost = BookingRoomResult.wTotalCost;
            TotalAmount = BookingRoomResult.wTotalAmount;
            DayOfStay = BookingRoomResult.wDayOfStay;
            IsIncludeBreakfast = BookingRoomResult.wIncludeBreakfast;
            UseExtraAllotment = BookingRoomResult.wUseExtraAllotment == 'Y';
            IsUseUpAllotment = BookingRoomResult.wUseUpAllotment;
            BookingRoomResult.wHotelRoomRid = BookingRoomResult.wHotelRoomRid;
            AllotmentGroupRid = BookingRoomResult.wAllotmentGroupRid;

            if (new[] { "P", "C" }.Contains(BookingRoomResult.wBookingStatus)) {
                UcDebitDateVM.IsCancelVisible = false;
                UcDebitDateVM.IsCancelDebitVisible = false;
            }
        }

        private void SendSMS(GetHotelChangeCheckInListByRoomBookingRIdResult result) {
            try {
                // Send SMS
                var _smsModel = new RollsMary.Share.Models.SMS.SetSMSPreviewModel();
                // Assume Counter to get Key and Early Check In as Default Action

                // SMS ==> Early Check -in, Early Check-out, Late Check-in and Extend
                // wAction == "ECI" || wAction == "ECO" || wAction == "LC" || wAction == "EX")
                string _action = result.wAction;
                if (_action != "C" && _action != "RF") {
                    if (BookingRoomResult.wGetKeyMethod == "1") {       // Service Department Code
                        _smsModel.pExtNo = "SMS_CRM_HOTELCHANGE_COUNTERCOLLECTKEY_" + _action;
                    } else if (BookingRoomResult.wGetKeyMethod == "2") {  // Hotel Front Desk Code
                        _smsModel.pExtNo = "SMS_CRM_HOTELCHANGE_HOTELCOLLECTKEY_" + _action;
                    }

                    CreatePopup(typeof(PopupCRMSMSPreviewView), string.Empty, new ModelBase() {
                        bData = _smsModel,
                        bPageActionType = SMSTemplateType.SMS_CRM_HOTELCHANGE,
                        bRowID = result.RowID,
                        bRefNo = "SMS_CRM_HOTELCHANGE"
                    }, true);
                } else {
                    CreatePopup(typeof(PopupCRMSMSPreviewView), string.Empty, new ModelBase() {
                        bPageActionType = _action == "RF" ? (BookingRoomResult.wGetKeyMethod == "1" ? SMSTemplateType.SMS_CRM_ROOMBOOKING_COUNTERCOLLECTKEY_CANCEL : SMSTemplateType.SMS_CRM_ROOMBOOKING_HOTELCOLLECTKEY_CANCEL) : (BookingRoomResult.wGetKeyMethod == "1" ? SMSTemplateType.SMS_CRM_ROOMBOOKING_COUNTERCOLLECTKEY : SMSTemplateType.SMS_CRM_ROOMBOOKING_HOTELCOLLECTKEY),
                        bRowID = result.wRoomBookingRid,
                        bRefNo = "SMS_CRM_ROOMBOOKING"
                    }, true);
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Send SMS - Room Change Check In", e.Message));
            }
        }
        #endregion

        #region CashTransfer
        private async void AddCashTransfer() {
            if (__oldBookingRoomResult.wPaymentMethod == PaymentMethod &&
                BookingRoomResult.wBookingRid > 0 &&
                BookingResult.wDebitAgentCodeIn == UcStrCounterAndAccountVM.wDebitAccount &&
                BookingResult.wDebitCounterRid == UcStrCounterAndAccountVM.wDebitStrCounter.TryParse<long>()) {
                var _result = new GetBookingByCashTransferResult() {
                    RowID = BookingRoomResult.wBookingRid,
                    wDebitAgentCodeIn = BookingResult.wDebitAgentCodeIn,
                    wDebitCounterRid = UcStrCounterAndAccountVM.wDebitStrCounter.TryParse<long>()
                };
                var _param = new ModelBase() { bData = _result, bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                CreatePopup(typeof(CashTransferDtlView), string.Empty, _param, true, ActionType.UPDATE);

                UcCashTransferVM.BookingRid = BookingRoomResult.wBookingRid;
                await UcCashTransferVM.LoadData();

                if (UcCashTransferVM.CashTransferLst_UserControlData?.Count() > 0) {
                    BookingRoomResult.wCashReceiptNo = string.Join(",", UcCashTransferVM.CashTransferLst_UserControlData.Select(item => item.wRefNo));
                    IsPaymentMethod_DC = false;
                }
            } else {
                ShowMessage(DialogType.Information, Lang.msg_saveBookingDetailBeforeAddingPassangerInfo);
            }
        }

        private async void EditCashTransfer(object pRecord) {
            var _result = pRecord as GetCashTransferLst_UserControlResult;
            var _param = new ModelBase() { bRowID = _result.RowID, bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            CreatePopup(typeof(CashTransferDtlView), string.Empty, _param, true, ActionType.UPDATE);

            UcCashTransferVM.BookingRid = BookingRoomResult.wBookingRid;
            await UcCashTransferVM.LoadData();
        }

        private async void OpenRelatedCashTransfer() {
            if (BookingRoomResult.wBookingRid > 0) {
                var _result = new GetCashTransferByBookingResult() { wOutAgentCodeIn = BookingResult.wDebitAgentCodeIn, wCrtDt = BookingResult.wDebitDt };
                var _param = new ModelBase() { bData = _result, bFunctionCd = FunctionCd, bRowID = BookingRoomResult.wBookingRid, bRefNo = "" };
                CreatePopup(typeof(UcRelatedCashTransferView), string.Empty, _param, true);

                if (!string.IsNullOrWhiteSpace(_param.bRefNo) && BookingRoomResult.wCashReceiptNo != _param.bRefNo)
                    BookingRoomResult.wCashReceiptNo = _param.bRefNo;

                UcCashTransferVM.BookingRid = BookingRoomResult.wBookingRid;
                await UcCashTransferVM.LoadData();
            } else {
                ShowMessage(DialogType.Information, Lang.msg_saveHeliBookingFirst);
            }
        }
        #endregion

        #region AdditonalExpense
        private async void AddAdditonalExpense() {
            if (BookingRoomResult.RowID <= 0 || BookingRoomResult.wBookingRid <= 0) {
                ShowMessage(DialogType.Information, Lang.msg_saveBookingDetailBeforeAddingPassangerInfo);
            } else {
                var _param = new ModelBase() {
                    bData = new AdditionalExpensesDetails {
                        wRoomBookingRid = BookingRoomResult.RowID,
                        pAdditionalExpensesServiceCounter = Utils.SetAdditionalExpensesServiceCounter(UcStrCounterAndAccountVM, UcDebitDateVM, UcTravelPackageVM.wEventCodeRid)
                    },
                    bActionType = ActionType.INSERT,
                    bFunctionCd = FunctionCd
                };
                _param.bPageActionType = "AdditionalExpenseDetails";
                _param.bRowID = BookingRoomResult.wBookingRid;
                _param.bMsg = "Room";
                CreatePopup(typeof(AdditionalExpensesInfoDtlView), string.Empty, _param, true, ActionType.INSERT, true, false);

                this.LoadAdditionalExpenseDataCallback(await Task.Run(() => LoadAdditionalExpenseData(BookingRoomResult.RowID)));
            }
        }

        private async void EditAdditonalExpense(object pRecord) {
            var _result = pRecord as AdditionalExpensesDetails;

            var _param = new ModelBase() { bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            _param.bPageActionType = "AdditionalExpenseDetails";
            _param.bRowID = _result.wBookingRefRid;
            _param.bMsg = "Room";
            CreatePopup(typeof(AdditionalExpensesInfoDtlView), string.Empty, _param, true, ActionType.UPDATE, true, false);

            this.LoadAdditionalExpenseDataCallback(await Task.Run(() => LoadAdditionalExpenseData(BookingRoomResult.RowID)));
        }

        private void DeleteAdditonalExpense(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord }, "ADDITIONALEXPENSESLST");
            }
        }

        private async void OnDeleteAdditionalExpense(AdditionalExpensesDetails result) {
            // Check經手人，如果沒有，提示經手人錯誤
            long _wUpdBy = base.UpdateUserRid.GetValueOrDefault(0);
            if (_wUpdBy <= 0) {
                ShowMessage(DialogType.Warning, Lang.global_msgMissActionCode);
            } else {
                var _rt = new ActionBookingAdditionalExpensesRt {
                    bActionType = 'D',
                    bNonceToken = __nonceGuid,
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bIp = LoginInfo.wCurrentIp
                };
                _rt.pBookingResult = SetBookingResult(result, _wUpdBy);
                _rt.pAdditionalExpenseResult = SetAdditionalExpenseResult(result, _wUpdBy);
                _rt.pVoucherLst = null;

                var _rp = __repository.ActionBookingAdditionalExpenses(_rt, result.wBookingRefRid, ActionType.DELETE);
                if (_rp.msg != "OK") {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Additional Expenses Booking", ParamIn.bActionType.ToString(), _rp.msg));
                } else {
                    this.LoadAdditionalExpenseDataCallback(await Task.Run(() => LoadAdditionalExpenseData(BookingRoomResult.RowID)));
                }
            }
        }

        private SetBookingResult SetBookingResult(AdditionalExpensesDetails result, long pUpdBy) {
            return result == null ? null : new SetBookingResult {
                RowID = result.wBookingRefRid,
                wCancelBy = pUpdBy,
                wUpdBy = pUpdBy,
                wBookingStatus = "DL"
            };
        }

        private GetAdditionalExpenseResult SetAdditionalExpenseResult(AdditionalExpensesDetails result, long pUpdBy) {
            return result == null ? null : new GetAdditionalExpenseResult() {
                RowID = result.RowID,
                wBookingRefRid = result.wBookingRefRid,
                wBookingStatus = string.Compare(result.wBookingStatus, "C", true) == 0 ? "RF" : "CL",
                wOldBookingStatus = result.wBookingStatus,
                wStatus = 'T',
                wUpdBy = pUpdBy,
                wUpdDt = RollsMary.Share.Utils.Now
            };
        }

        // 存卡更改入住日期手續費
        private async Task AddAdditionalExpense(long pExpenseSubType) {
            try {
                var _rp = await Task.Run(() => this.LoadBookingData(BookingRoomResult.wBookingRid));

                if (_rp.msg == "OK" || _rp.wLst?.Length > 0) {
                    var _bookingResult = _rp.wLst.FirstOrDefault();

                    var _addExp = new AdditionalExpensesDetails {
                        wRoomBookingRid = BookingRoomResult.RowID,
                        wOrderNo = BookingRoomResult.wOrderNo,
                        wBookingId = BookingRoomResult.wBookingRid,
                        wPaymentMethod = PaymentMethod,
                        wCurrcode = BookingRoomResult.wCurrCode,
                        wExpenseSubtype = pExpenseSubType,
                        wTotalAmt = (SysInfo.mServiceCounter.FirstOrDefault(x => x.RowID == _bookingResult.wDebitCounterRid)?.wHandlingFee ?? 0) * DayOfStay,
                        pAdditionalExpensesServiceCounter = new AdditionalExpenseServiceCounter {
                            wAccountRequested = _bookingResult.wReqAgentCodeIn,
                            wDebitStrCounter = _bookingResult.wDebitCounterRid.ToString(),
                            wAssistantBooker = _bookingResult.wAsstBooker,
                            wAssistantBookerPhn = _bookingResult.wAssBookerTel,
                            wDebitAccount = _bookingResult.wDebitAgentCodeIn,
                            wDebitAccountName = _bookingResult.wDebitCustomerRid.ToString(),
                            wDebitClientAccount = _bookingResult.wDebitCustomerRid.ToString(),
                            wClientRequested = _bookingResult.wReqCustomerRid.ToString(),
                            wDepartmentRequested = _bookingResult.wReqDepartment,
                            wReqStrCounter = _bookingResult.wReqCounterRid.ToString(),
                            wStaffRequested = _bookingResult.wReqUserRid.ToString(),
                            wAgentCode1 = _bookingResult.wDebitAgentCodeIn,
                            wAgentCode2 = _bookingResult.wReqAgentCodeIn,
                            wDebitDate = UcDebitDateVM.wDebitDate,
                            wExpDt = UcDebitDateVM.wExpenseDateTime,
                            wEventCodeRid = _bookingResult.wEventCodeRid,
                            wDeptFollwedCd = _bookingResult.wDeptFollwedCd,
                            wStaffTelephone = _bookingResult.wStaffTelephone,
                            wStaffFollwedRid = _bookingResult.wStaffFollwedRid,
                            wOwnerAuthTelephone = _bookingResult.wOwnerAuthTelephone,
                            wAsstBookerEmail = _bookingResult.wAsstBookerEmail,
                        }
                    };

                    var _param = new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                    _param.bPageActionType = "AdditionalExpenseDetails";
                    _param.bRowID = BookingRoomResult.wBookingRid;
                    _param.bMsg = "Room";
                    CreatePopup(typeof(AdditionalExpensesInfoDtlView), "AdditionalExpensesInfoDtlView", _param, true, ActionType.INSERT, true, false);

                    if (!string.IsNullOrEmpty(_param.bGuid)) {
                        __chargeGuid = _param.bGuid;
                    }

                    this.LoadAdditionalExpenseDataCallback(await Task.Run(() => LoadAdditionalExpenseData(BookingRoomResult.RowID)));
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, e.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void UpdateAdditionalFee() {
            if (UcAdditionalExpensesLstVM.AdditionalExpensesList?.Count > 0) {
                var _lst = UcAdditionalExpensesLstVM.AdditionalExpensesList.Where(x => x.wExpenseSubtype != 10000000010027 && (x.wBookingStatus.ToUpper().Equals("C")));
                BookingRoomResult.wAdditionalFee = _lst.Sum(x => x.wTotalAmt);
            } else {
                BookingRoomResult.wAdditionalFee = 0;
            }
        }

        // 未完成其他消费数量
        private void ShowAddionalExpInProgressMsg(bool pDisplayMsg = false) {
            var _unCompletedCount = UcAdditionalExpensesLstVM?.AdditionalExpensesList?.Count(x => x.wBookingStatus == "P");
            if (_unCompletedCount > 0) {
                if (pDisplayMsg && BookingRoomResult.wBookingStatus == "C")
                    ShowMessage(DialogType.Information, string.Format(Lang.Msg_AdditionalExpensesInInProgress, _unCompletedCount));
                else
                    AddionalExpInProgressMsg = string.Format(Lang.Msg_AdditionalExpensesInInProgress, _unCompletedCount);
            } else
                AddionalExpInProgressMsg = string.Empty;
        }
        #endregion

        #region Passenger
        private void AddPassenger() {
            if (BookingResult.RowID > 0 && BookingRoomResult.wBookingRid > 0) {
                UcPassengerInfoModel _passenger = SetPassengerDetails(null);
                _passenger.wPassengerSeqNo = (PassengerLst.Max(x => x.wPassengerSeqNo) ?? 0) + 1;
                _passenger.GetPassengerDetailsResult.wPassengerSeqNo = (PassengerLst.Max(x => x.wPassengerSeqNo) ?? 0) + 1;
                _passenger.ReqAgentCodeIn = UcStrCounterAndAccountVM.wAccountRequested.TryParse<long>();

                var _param = new ModelBase { bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                _param.bData = _passenger;
                _param.bPageActionType = ViewModelCode.UCPASSENGERINFO;
                CreatePopup(typeof(UcPassengerInfoView), string.Empty, _param, true, ActionType.INSERT);

                if (_param.bPageActionType.Equals(ViewModelCode.UCPASSENGERINFO) && _param.bData != null) {
                    SetPassengerLst(_param);
                }
            } else {
                ShowMessage(DialogType.Information, Lang.Msg_SaveBookingValidationMessage);
            }
        }

        private void EditPassenger(GetPassengerByBookingRidResult result) {
            var _param = new ModelBase { bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            _param.bRowID = result.wPersonRid;
            _param.bData = SetPassengerDetails(result);
            _param.bPageActionType = ViewModelCode.UCPASSENGERINFO;
            CreatePopup(typeof(UcPassengerInfoView), string.Empty, _param, true, ActionType.UPDATE);

            if (_param.bPageActionType.Equals(ViewModelCode.UCPASSENGERINFO) && _param.bData != null) {
                SetPassengerLst(_param);
            }
        }

        private UcPassengerInfoModel SetPassengerDetails(GetPassengerByBookingRidResult result) {
            var _passenger = new UcPassengerInfoModel();

            _passenger.ReqAgentCode = UcStrCounterAndAccountVM.wAccountRequested;

            if (result != null) {
                //Opend Passenger Info Page from booking page to update data
                _passenger.GetPassengerDetailsResult = (GetPassengerByBookingRidResult)RollsMary.Share.Utils.CloneObject(result);
                _passenger.ReqAgentCodeIn = result.wRequesterAcc;
                _passenger.PassengerBookingStatus = result.wPassengerBookingStatus;
                _passenger.BookingRefNo = Utils.GetPassengerRefNo(BookingResult.wRefNo, result.wPassengerSeqNo);
                _passenger.wPassengerSeqNo = result.wPassengerSeqNo.GetValueOrDefault(0);

                var _setPassengerTravelDocLst = new List<SetPassengerTravelDocResult>();
                if (this.__setPassengerTravelDocLst?.Count > 0)
                    _setPassengerTravelDocLst.AddRange(this.__setPassengerTravelDocLst.Where(x => x.wPassengerDetailsRid == result.RowID || x.wPassengerDetailsRid == result.wPassengerSeqNo));

                _passenger.SetPassengerTravelDocResult = _setPassengerTravelDocLst;
            } else {
                _passenger.ReqAgentCodeIn = UcStrCounterAndAccountVM.wAccountRequested.TryParse<long>();
                _passenger.wPassengerSeqNo = (PassengerLst.Max(x => x.wPassengerSeqNo) ?? 0) + 1;

                _passenger.GetPassengerDetailsResult = new GetPassengerByBookingRidResult {
                    RowID = 0,
                    wStatus = "A",
                    wPassengerSeqNo = _passenger.wPassengerSeqNo,
                    wPassengerBookingStatus = string.Empty,
                    wCrtBy = base.UpdateUserRid ?? 0,
                    wCrtDt = RollsMary.Share.Utils.Now
                };

                _passenger.BookingRefNo = Utils.GetPassengerRefNo(BookingResult.wRefNo, _passenger.GetPassengerDetailsResult.wPassengerSeqNo);
            }

            _passenger.BookingType = BookingType.HOTEL;
            _passenger.wDebitDt = UcDebitDateVM.wDebitDate;
            _passenger.wExpDt = UcDebitDateVM.wExpenseDateTime;
            _passenger.BookingRid = BookingHotelResult.wBookingRid;
            _passenger.BookingStatus = BookingRoomResult.wBookingStatus;

            return _passenger;
        }

        private void SetPassengerLst(ModelBase pRtn) {
            var _passenger = pRtn.bData as UcPassengerInfoModel;

            if (_passenger != null) {
                // 刪除舊的緩存記錄
                if (_passenger.GetPassengerDetailsResult.RowID > 0) {
                    PassengerLst.Remove(PassengerLst.FirstOrDefault(x => x.RowID == _passenger.GetPassengerDetailsResult.RowID));
                } else if (PassengerLst.Count > 0) {
                    PassengerLst.Remove(PassengerLst.FirstOrDefault(x => x.wPassengerSeqNo == _passenger.GetPassengerDetailsResult.wPassengerSeqNo));
                }

                _passenger.GetPassengerDetailsResult.wBookingRid = BookingHotelResult.wBookingRid;
                _passenger.GetPassengerDetailsResult.wRefNo = Utils.GetPassengerRefNo(BookingResult.wRefNo, _passenger.GetPassengerDetailsResult.wPassengerSeqNo);
                this.PassengerLst.Add(_passenger.GetPassengerDetailsResult);

                // 旅遊證件
                if (_passenger.SetPassengerTravelDocResult?.Count > 0) {
                    var _passengerTravelDocLst = new List<SetPassengerTravelDocResult>();
                    if (this.__setPassengerTravelDocLst?.Count > 0) {
                        _passengerTravelDocLst = this.__setPassengerTravelDocLst;
                        SetPassengerTravelDocResult doc = null;
                        while ((doc = _passengerTravelDocLst.FirstOrDefault(x => x.wSeqNo == _passenger.SetPassengerTravelDocResult[0].wSeqNo)) != null) {
                            _passengerTravelDocLst.Remove(doc);
                        }
                    }
                    _passengerTravelDocLst.AddRange(_passenger.SetPassengerTravelDocResult);

                    this.__setPassengerTravelDocLst = _passengerTravelDocLst;
                }
            }
        }


        private void DeletePassenger(GetPassengerByBookingRidResult result) {
            Check_ActionCodeProcess("DELPASSENGER", new ModelBase() { bData = result }, "ROOMBOOKINGDETAILS");
        }

        private void OnDeletePassenger(GetPassengerByBookingRidResult result) {
            // 删除乘客
            int index = PassengerLst.IndexOf(result);
            if (index > -1) {
                PassengerLst[index].wPassengerBookingStatus = "DL";
                PassengerLst[index].wStatus = "T";
            }

            // 删除乘客旅游证件
            SetPassengerTravelDocResult doc = null;
            while ((doc = __setPassengerTravelDocLst?.FirstOrDefault(x => x.wSeqNo == result.wPassengerSeqNo)) != null) {
                __setPassengerTravelDocLst.Remove(doc);
            }
        }
        #endregion

        #region Event
        // 加床，重新計算總值、成本
        public void ExtraBed() {
            if (__oldBookingStatus.IsNull("P") == "P") {
                CalculateAmount();
            }
        }
        #endregion

        #region PRIVATE FUNCTIONS
        private void SetExpAmt() {
            switch (PaymentMethod) {
                case "DA":
                //case "ST-CASH": //Sun Travel-Cash
                //case "ST-AP": //Sun Travel-Alipay
                //case "ST-BT": //Sun Travel-Bank Transfer
                //case "ST-CC": //Sun Travel-Credit Card
                //case "ST-WC": // Sun Travel-WeChat
                case "PR"://Program
                    BookingRoomResult.wActualTotalAmount = TotalAmount;
                    break;
                case "GC": //Gifts from company
                    BookingRoomResult.wActualTotalAmount = TotalAmount;
                    break;
                default:
                    BookingRoomResult.wActualTotalAmount = 0;
                    break;
            }
        }

        private async void SetProgramPaymentMethodValue() {
            var _programAgent = this.__programAgentLst?.FirstOrDefault(ma => ma.wAgentCodeIn == UcStrCounterAndAccountVM.UcAgentVM.wAgentCodeIn);
            if (_programAgent != null) {
                UcStrCounterAndAccountVM.UcAgentVM1.wAgentCode = this.PRDebitAgentCode;
                UcStrCounterAndAccountVM.UcAgentVM1.wAgentCodeIn = null;
                await this.LoadProgramLst(_programAgent.wAgentCodeIn);
            } else {
                this.ProgramLst?.Clear();
            }

            this.SelectedProgram = this.ProgramLst?.Where(item => item.Key.TryParse<long>() > 0 && item.IsEnabled).FirstOrDefault();
        }

        private void CalculateDayOfStay() {
            if (CheckInDate != DateTime.MinValue && CheckOutDate != DateTime.MinValue && CheckInDate.Date != CheckOutDate.Date) {
                var totalDays = (int)Math.Ceiling((CheckOutDate - CheckInDate).TotalDays);
                DayOfStay = (totalDays < 0 ? 0 : totalDays);
            } else {
                DayOfStay = 0;
            }
        }

        public void CalculateAmountAndCost() {
            if (UseAgencyAllotment) {
                if (!(new[] { "CL", "UQ", "C", "RF" }.Contains(__originalBookingStatus))) {
                    TotalAmount = HotelCheckInLst.Sum(x => x.wPrice + x.wBreakfastPrice + x.wExtraBedPrice);
                }
                //成本開放在任何的狀態下都可以修改, 而且修改後要update 大單的總成本
                TotalCost = HotelCheckInLst.Sum(x => x.wCost + x.wBreakfastPrice + x.wExtraBedPrice);
            } else {
                if (new[] { "C" }.Contains(__originalBookingStatus)) {
                    TotalCost = HotelCheckInLst.Sum(x => x.wCost + x.wBreakfastPrice + x.wExtraBedPrice);
                } else {
                    TotalCost = HotelCheckInLst.Sum(x => x.wCost + x.wBreakfastPrice + x.wExtraBedPrice);
                    TotalAmount = HotelCheckInLst.Sum(x => x.wPrice + x.wBreakfastPrice + x.wExtraBedPrice);
                }
            }
        }

        private bool CalculateAmount() {
            bool isValid = true;

            if ((!IsInitState || (ParamIn.bType == "COPY" && IsInitState)) && (__oldBookingRoomResult?.wBookingStatus).IsNull("P") == "P") {
                CalculateDayOfStay();

                if (BookingRoomResult.wHotelRid > 0 && DayOfStay > 0) {
                    IsBusy = true;

                    BookingRoomResult.wActualTotalAmount = 0;

                    #region 入住記錄 ???
                    List<GetHotelDailyCheckInRecordByRoombookingIdResult> _oldHotelCheckInLst = null;
                    if ((__oldBookingRoomResult?.wBookingStatus).IsNull("P") != "P") {
                        var _rp = this.LoadHotelCheckInData(BookingRoomResult.RowID);
                        _oldHotelCheckInLst = _rp?.wLst?.ToList();
                    }

                    if (_oldHotelCheckInLst == null)
                        _oldHotelCheckInLst = new List<GetHotelDailyCheckInRecordByRoombookingIdResult>();
                    #endregion

                    #region 房間配額設置
                    List<GetRoomPricingDetailsByRoomIdAllotmentIdResult> _roomPriceLst = null;
                    if (!UseAgencyAllotment)
                        _roomPriceLst = GetRoomPriceLst();

                    if (_roomPriceLst == null)
                        _roomPriceLst = new List<GetRoomPricingDetailsByRoomIdAllotmentIdResult>();
                    #endregion

                    //判断是否是在选择使用外馆酒店的条件下 选择是否包含早餐 是的话就备份一份 目的是获取之前填写的价格  还原在挑选是否包含早餐是 价格被清0
                    if (UseExtraAllotment || (UseAgencyAllotment && HotelCheckInLst?.Any() == true && HotelCheckInLst[0].wAgencyRoom == 'Y')) {
                        __oldHotelChangeCheckInLst = new GetHotelDailyCheckInRecordByRoombookingIdResult[HotelCheckInLst.Count()];
                        HotelCheckInLst.CopyTo(__oldHotelChangeCheckInLst, 0);
                    } else {
                        __oldHotelChangeCheckInLst = null;
                    }
                    HotelCheckInLst.Clear();

                    DateTime date = CheckInDate;
                    int dayOfStayCounter = 1;
                    while (dayOfStayCounter <= DayOfStay) {
                        if (!UseAgencyAllotment) {
                            if (AllotmentGroupRid > 0 && BookingRoomResult.wHotelRoomRid > 0) {
                                var _roomPrice = _roomPriceLst.FirstOrDefault(x => x.wDate == date && x.wAllotmentGroupRid == AllotmentGroupRid && x.wRoomRid == BookingRoomResult.wHotelRoomRid);
                                if (_roomPrice != null) {
                                    if ((__oldBookingRoomResult?.wBookingStatus).IsNull("P") != "P" && date >= BookingRoomResult.wStartDate
                                        && date < BookingRoomResult.wEndtDate && _oldHotelCheckInLst.Count > 0) {
                                        var _result = _oldHotelCheckInLst.FirstOrDefault(x => x.wBookingDate == date);
                                        if (_result != null) {
                                            _result.wIncludeBreakfast = IsIncludeBreakfast;
                                            // 2019-03-19
                                            //_result.wPrice = _roomPrice.wRoomPrice + (IsIncludeBreakfast == 'Y' ? _roomPrice.wBreakfastPrice : 0);
                                            _result.wPrice = _roomPrice.wRoomPrice;
                                            _result.wCost = _roomPrice.wRoomCost;
                                            _result.wBreakfastPrice = IsIncludeBreakfast == 'Y' ? _roomPrice.wBreakfastPrice : 0;
                                            _result.wExtraBedPrice = BookingRoomResult.wIsExtraBed == 'Y' ? _roomPrice.wExtraBedPrice : 0;
                                            _result.wExtraBed = BookingRoomResult.wIsExtraBed;
                                            HotelCheckInLst.Add(_result);
                                        }
                                    } else if ((UseExtraAllotment && IsUseUpAllotment != 'Y')) {
                                        // 使用額外房
                                        var _checkIn = CreateHotelCheckInForAllotmentRoom(_roomPrice, 'Y');
                                        var _result = __oldHotelChangeCheckInLst?.FirstOrDefault(x => x.wBookingDate == date);

                                        if (_result != null) {
                                            _checkIn.wPrice = _result.wPrice;
                                            _checkIn.wCost = _result.wCost;
                                            _checkIn.wBreakfastPrice = IsIncludeBreakfast == 'Y' ? _result.wBreakfastPrice : 0;
                                            _checkIn.wExtraBedPrice = BookingRoomResult.wIsExtraBed == 'Y' ? _result.wExtraBedPrice : 0;
                                        }

                                        HotelCheckInLst.Add(_checkIn);
                                    } else if (UseExtraAllotment && IsUseUpAllotment == 'Y') {
                                        //if (_roomPrice.wAllotmentQty < 1 || _roomPrice.wAllotmentQty <= (_roomPrice.wBookedQty - _roomPrice.wExtraQty)) {
                                        //    HotelCheckInLst.Add(CreateHotelCheckInForAllotmentRoom(_roomPrice, 'Y'));
                                        //} else {
                                        //    HotelCheckInLst.Add(CreateHotelCheckInForAllotmentRoom(_roomPrice, 'N'));
                                        //}

                                        // 優先使用房間配額，如果沒有才使用額外房
                                        var _checkIn = CreateHotelCheckInForAllotmentRoom(_roomPrice, _roomPrice.wRoomLeftQty > 0 ? 'N' : 'Y');
                                        var _result = __oldHotelChangeCheckInLst?.FirstOrDefault(x => x.wBookingDate == date);

                                        if (_result != null) {
                                            if (_result != null) {
                                                _checkIn.wPrice = _result.wPrice;
                                                _checkIn.wCost = _result.wCost;
                                                _checkIn.wBreakfastPrice = IsIncludeBreakfast == 'Y' ? _result.wBreakfastPrice : 0;
                                                _checkIn.wExtraBedPrice = BookingRoomResult.wIsExtraBed == 'Y' ? _result.wExtraBedPrice : 0;
                                            }
                                        }

                                        HotelCheckInLst.Add(_checkIn);
                                    } else {
                                        //if (_roomPrice.wAllotmentQty > 0 && _roomPrice.wAllotmentQty > (_roomPrice.wBookedQty - _roomPrice.wExtraQty)) {
                                        //    HotelCheckInLst.Add(CreateHotelCheckInForAllotmentRoom(_roomPrice, 'N'));
                                        //} 
                                        if (_roomPrice.wRoomLeftQty > 0) {
                                            HotelCheckInLst.Add(CreateHotelCheckInForAllotmentRoom(_roomPrice, 'N'));
                                        } else {
                                            ShowNoRoomMessage();
                                            isValid = false;
                                            break;
                                        }
                                    }
                                } else {
                                    ShowNoRoomMessage();
                                    isValid = false;
                                    break;
                                }
                            }
                        } else {
                            HotelCheckInLst.Add(CreateHotelCheckInForAgencyHotel(date));
                        }

                        date = date.AddDays(1);
                        dayOfStayCounter++;
                    }

                    var _totalAmount = HotelCheckInLst.Sum(x => x.wPrice + x.wBreakfastPrice + x.wExtraBedPrice);
                    var _totalCost = HotelCheckInLst.Sum(x => x.wCost + x.wBreakfastPrice + x.wExtraBedPrice);

                    // 本館房
                    if (!UseAgencyAllotment) {
                        if (_totalAmount > 0) {
                            IsTotalAmountEnable = false;
                            TotalAmount = _totalAmount;
                        } else {
                            IsTotalAmountEnable = true;
                            TotalAmount = 0;
                        }

                        if (_totalCost > 0) {
                            TotalCost = _totalCost;
                        } else {
                            TotalCost = 0;
                        }

                        if (_totalAmount <= 0) {
                            var _price = TotalAmount / DayOfStay;
                            HotelCheckInLst.Foreach(x => x.wPrice = _price < 0 ? 0 : _price);
                        }

                        if (_totalCost <= 0) {
                            var _cost = TotalCost / DayOfStay;
                            HotelCheckInLst.ToList().ForEach(x => x.wCost = _cost < 0 ? 0 : _cost);
                        }
                    } else {
                        this.CalculateAmountAndCost();
                    }

                    IsBusy = false;
                } else {
                    this.HotelCheckInLst.Clear();
                }

                SetExpAmt();
            }

            return isValid;
        }

        private List<GetRoomPricingDetailsByRoomIdAllotmentIdResult> GetRoomPriceLst() {
            var _lst = new List<GetRoomPricingDetailsByRoomIdAllotmentIdResult>();
            if (BookingRoomResult.wHotelRid > 0) {
                var _rt = new GetRoomPricingDetailsByRoomIdAllotmentIdRt() {
                    pRoomRid = BookingRoomResult.wHotelRoomRid,
                    pAllotmentGroupId = AllotmentGroupRid,
                    pStartDate = CheckInDate,
                    pEndDate = CheckOutDate,
                    bIp = LoginInfo.wCurrentIp
                };

                var _rp = __repository.GetRoomPricingDetailsByRoomIdAllotmentId(_rt);
                if (_rp?.wLst?.Length > 0)
                    _lst.AddRange(_rp.wLst);
            }

            return _lst;
        }

        private GetHotelDailyCheckInRecordByRoombookingIdResult CreateHotelCheckInForAllotmentRoom(GetRoomPricingDetailsByRoomIdAllotmentIdResult roomPrice, char IsExtraRoom) {
            var _result = new GetHotelDailyCheckInRecordByRoombookingIdResult() {
                wAgencyRoom = 'N',
                wAllotmentGroupRid = roomPrice.wAllotmentGroupRid,
                wBookingDate = roomPrice.wDate,
                wAllotmentType = AllotmentRoomLst.FirstOrDefault(x => x.Key == AllotmentGroupRid.ToString())?.Title?.Split(new[] { '-' }, StringSplitOptions.RemoveEmptyEntries).Last().Trim(),
                wHotelRid = BookingRoomResult.wHotelRid,
                wHotelName = HotelLst.FirstOrDefault(x => x.Key == BookingRoomResult.wHotelRid.ToString())?.Title?.Split(new[] { '-' }, StringSplitOptions.RemoveEmptyEntries).Last().Trim(),
                wRoomRid = roomPrice.wRoomRid,
                WRoomName = RoomLst?.FirstOrDefault(x => x.Key == roomPrice.wRoomRid.ToString())?.Title?.Split(new[] { '-' }, StringSplitOptions.RemoveEmptyEntries).Last().Trim(),
                wCurrCode = BookingRoomResult.wCurrCode,
                wRoomNo = RoomNumber.IsNull(string.Empty),
                wUpdBy = base.UpdateUserRid ?? 0,
                wDismiss = 'N',
                wExtent = 'N',
                wStatus = 'A',
                wIncludeBreakfast = IsIncludeBreakfast,
                wExtraRoom = IsExtraRoom,
                wCrtDt = RollsMary.Share.Utils.Now,
                wCName = LoginInfo.wUserId,
                wCost = roomPrice.wRoomCost,
                wPrice = roomPrice.wRoomPrice,
                wBreakfastPrice = IsIncludeBreakfast == 'Y' ? roomPrice.wBreakfastPrice : 0,
                wExtraBedPrice = BookingRoomResult.wIsExtraBed == 'Y' ? roomPrice.wExtraBedPrice : 0,
                wExtraBed = BookingRoomResult.wIsExtraBed,
                wBookingStatus = "P"
            };

            return _result;
        }

        private GetHotelDailyCheckInRecordByRoombookingIdResult CreateHotelCheckInForAgencyHotel(DateTime date) {
            var _result = new GetHotelDailyCheckInRecordByRoombookingIdResult() {
                wAgencyRoom = 'Y',
                wAllotmentGroupRid = -1,
                wBookingDate = date,
                wAllotmentType = "",
                wHotelRid = BookingRoomResult.wHotelRid,
                wHotelName = HotelLst.FirstOrDefault(x => x.Key == BookingRoomResult.wHotelRid.ToString())?.Title?.Split(new[] { '-' }, StringSplitOptions.RemoveEmptyEntries).Last().Trim() ?? string.Empty,
                wRoomRid = -1,
                WRoomName = "",
                wCurrCode = BookingRoomResult.wCurrCode,
                wRoomNo = RoomNumber.IsNull(string.Empty),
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
                wBreakfastPrice = 0,
                wExtraBedPrice = 0,
                wExtraBed = BookingRoomResult.wIsExtraBed,
                wBookingStatus = "P"
            };

            //恢复原来已设置日期的价格、成本，如果是新增的入住记录，价格和成本默认为0
            var _hotelCheckIn = __oldHotelChangeCheckInLst?.FirstOrDefault(item => item.wBookingDate == date);
            if (_hotelCheckIn != null) {
                _result.wPrice = _hotelCheckIn.wPrice;
                _result.wCost = _hotelCheckIn.wCost;
                _result.wBreakfastPrice = IsIncludeBreakfast == 'Y' ? _hotelCheckIn.wBreakfastPrice : 0;
                _result.wExtraBedPrice = BookingRoomResult.wIsExtraBed == 'Y' ? _hotelCheckIn.wExtraBedPrice : 0;
            }

            return _result;
        }

        private void ShowNoRoomMessage() {
            HotelCheckInLst.Clear();
            TotalAmount = 0;
            TotalCost = 0;
            ShowMessage(DialogType.Information, Lang.global_NoRoomsAvailableMsg);
        }

        private async Task UpdateBookingData(bool isChangeCheckIn) {
            // need to remove
            //------------------------------------------------
            //if (!isChangeCheckIn) {
            //    BookingResult.wAsstBooker = BookingRoomResult.wAsstBooker;
            //    BookingResult.wAssBookerTel = BookingRoomResult.wAssBookerTel;
            //    BookingResult.wReqDepartment = BookingRoomResult.wReqDepartment;
            //    BookingResult.wReqUserRid = BookingRoomResult.wReqUserRid;
            //    BookingResult.wReqCounterRid = BookingRoomResult.wReqCounterRid;
            //    BookingResult.wApprovalAgentCodeIn = BookingRoomResult.wApprovalAgentCodeIn;
            //    BookingResult.wAsstBookerEmail = BookingRoomResult.wAsstBookerEmail;
            //    BookingResult.wDeptFollwedCd = BookingRoomResult.wDeptFollwedCd;
            //    BookingResult.wStaffFollwedRid = BookingRoomResult.wStaffFollwedRid;
            //    BookingResult.wStaffTelephone = BookingRoomResult.wStaffTelephone;
            //    BookingResult.wOwnerAuthTelephone = BookingRoomResult.wOwnerAuthTelephone;
            //    BookingResult.wDebitCounterRid = BookingRoomResult.wDebitCounterRid;
            //}
            //------------------------------------------------

            UcStrCounterAndAccountVM.IsEditMode = true;
            UcStrCounterAndAccountVM.UcAgentVM.IncludeTerminate = "Y";
            UcStrCounterAndAccountVM.UcAgentVM1.IncludeTerminate = "Y";
            await UcStrCounterAndAccountVM.SetServiceCounterAndAccount(
                BookingResult.wDebitCounterRid,
                BookingResult.wReqCounterRid,
                    BookingResult.wReqAgentCodeIn,
                    BookingResult.wDebitAgentCodeIn,
                    BookingResult.wAsstBooker,
                    BookingResult.wAssBookerTel,
                    BookingResult.wReqCustomerRid,
                    BookingResult.wReqDepartment,
                    BookingResult.wReqUserRid,
                    BookingResult.wDebitCustomerRid,
                    BookingResult.wApprovalAgentCodeIn,
                    BookingResult.wCoordinator,
                    BookingResult.wIsUser,
                    BookingResult.wUser,
                    BookingResult.wAsstBookerEmail,
                    BookingResult.wDeptFollwedCd,
                    BookingResult.wStaffFollwedRid,
                    BookingResult.wStaffTelephone,
                    BookingResult.wOwnerAuthTelephone,
                    BookingResult.wDepositAmt,
                    BookingResult.wBookingType == "ROOM" ? BookingResult.wDepositDebitDt : DateTime.Today);
            UcStrCounterAndAccountVM.UcAgentVM.IncludeTerminate = string.Empty;
            UcStrCounterAndAccountVM.UcAgentVM1.IncludeTerminate = string.Empty;

            UcDebitDateVM.Status = BookingRoomResult.wBookingStatus;
            UcDebitDateVM.wDebitDate = BookingResult.wDebitDt;
            UcDebitDateVM.wExpenseDateTime = BookingResult.wExpDateTime.TryParse<DateTime>(BookingResult.wExpDt);
            UcDebitDateVM.wCancelDate = BookingResult.wCancelDt;
            UcDebitDateVM.wCancelDebitDate = BookingResult.wCancelDebitDt;
            UcDebitDateVM.wCancelReason = BookingResult.wCancelReasonCd;
            UcDebitDateVM.wOtherReason = BookingResult.wOtherReason;

            UcTravelPackageVM.IsUseTravelPackage = BookingResult.wUseTravelPkg == 'Y';
            UcTravelPackageVM.wTravePkgRid = BookingResult.wTravePkgRid.ToString();
            UcTravelPackageVM.wEventCodeRid = BookingResult.wEventCodeRid;
            if (UcTravelPackageVM.EventCodeLst?.Count > 0 && UcTravelPackageVM.wEventCodeRid > 0) {
                UcTravelPackageVM.SelectedEventCode = UcTravelPackageVM.EventCodeLst.FirstOrDefault(obj => obj.Key == UcTravelPackageVM.wEventCodeRid.ToString());
            }

            UcStrCounterAndAccountVM.SetOldObject();
        }

        private void UpdateBookingRoomData() {
            //Travel Package
            //UcTravelPackageVM.IsUseTravelPackage = BookingRoomResult.wUseTravelPkg == 'Y';
            //UcTravelPackageVM.wTravePkgRid = BookingRoomResult.wTravelPkgRid.ToString();
            //UcTravelPackageVM.wEventCodeRid = BookingRoomResult.wEventCodeRid.GetValueOrDefault();
            //if (UcTravelPackageVM.EventCodeLst?.Count > 0 && UcTravelPackageVM.wEventCodeRid > 0) {
            //    UcTravelPackageVM.SelectedEventCode = UcTravelPackageVM.EventCodeLst.FirstOrDefault(item => item.Key == UcTravelPackageVM.wEventCodeRid.ToString());
            //}

            UcDebitDateVM.UcUpdatedbyVM.IsShow = true;
            UcDebitDateVM.UcUpdatedbyVM.wUpdDt = BookingRoomResult.wUpdDt;
            UcDebitDateVM.UcUpdatedbyVM.wCreateDate = BookingRoomResult.wCrtDt;
            UcDebitDateVM.UcUpdatedbyVM.wUpdByCName = BookingRoomResult.wUpdByCName;
            UcDebitDateVM.UcUpdatedbyVM.wCreatedByCName = BookingRoomResult.wCreatedByCName;

            RoomNumber = BookingRoomResult.wRoomNo;
            BookingHotelRefNo = BookingRoomResult.wRefNo.Split('-')[0];

            CheckInDate = BookingRoomResult.wStartDate;
            CheckOutDate = BookingRoomResult.wEndtDate;
            DayOfStay = BookingRoomResult.wDayOfStay;
            TotalAmount = BookingRoomResult.wTotalAmount;
            TotalCost = BookingRoomResult.wTotalCost;
            IsIncludeBreakfast = BookingRoomResult.wIncludeBreakfast;
            DisplayAgencyHotel = BookingRoomResult.wDisplayAgencyHotel == 'Y';
            UseAgencyAllotment = BookingRoomResult.wUseAgencyAllotment == 'Y';
            UseExtraAllotment = BookingRoomResult.wUseExtraAllotment == 'Y';
            IsUseUpAllotment = BookingRoomResult.wUseUpAllotment == 'Y' ? 'Y' : 'N';
            AllotmentGroupRid = BookingRoomResult.wAllotmentGroupRid;
            // 付款方式要放到IsUseTravelPackage後面，IsUseTravelPackage Property Changed會修改付款方式
            PaymentMethod = BookingRoomResult.wPaymentMethod;
            NumberPeople = BookingRoomResult.wOccupancy; //OP1043 人數(Get db data update View);
            
        }

        private void LockUnLockFields(string pBookingStatus) {
            /* ----- Grid Visibility Common Code Started ----- */
            UpdateGridVisibilityHandler(pBookingStatus);
            UcAdditionalExpensesLstVM.IsVisibleAddAdditionalExpBtn = true;
            UcAdditionalExpensesLstVM.IsVisibleDeleteAdditionalExpBtn = AdditionalExpGridStatusHandler.DeleteVisibility;
            UcAdditionalExpensesLstVM.IsVisibleEditAdditionalExpBtn = AdditionalExpGridStatusHandler.EditVisibility;
            /* ----- Grid Visibility Common Code Ended ----- */

            if (ParamIn.bActionType == ActionType.UPDATE)
                this.SetCopyButtonVisible();

            UcTravelPackageVM.IsEnable = true;

            UcStrCounterAndAccountVM.IsReqServiceCounterEnable = true; //Service Counter Requested
            UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true; //Assistant Booker Phone
            UcStrCounterAndAccountVM.IsDeptReqEnable = true; //Department Requested
            UcStrCounterAndAccountVM.IsStaffReqEnable = true; //Staff Requested
            UcStrCounterAndAccountVM.IsAsstBookerEnable = true; //Assistant Booker
            UcStrCounterAndAccountVM.IsOwnerEnable = true;
            UcStrCounterAndAccountVM.IsDebitServiceCounterEnable = true; //Debit Service Counter
            UcStrCounterAndAccountVM.IsAccReqEnable = false; //Account Requested
            UcStrCounterAndAccountVM.IsClientReqEnable = false; //Requested Agent
            UcStrCounterAndAccountVM.IsDebitClientEnable = false; //Debit Agent

            switch (pBookingStatus) {
                case "P":
                    IsBookingEnable = true;
                    UcDebitDateVM.IsExpenseDateEnable = true;
                    UcDebitDateVM.IsDebitDateEnable = true;
                    UcStrCounterAndAccountVM.IsAccReqEnable = true;
                    UcStrCounterAndAccountVM.IsDebitClientEnable = true;
                    UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = this.PaymentMethod != "PR";
                    IsPaymentMethod_DC = true;
                    IsProgramIDEnabled = true;
                    break;

                case "C":
                    IsUseUpAllotmentEnable = false;
                    IsBookingEnable = false;
                    IsPaymentMethod_DC = false;
                    UcDebitDateVM.IsExpenseDateEnable = false;
                    UcDebitDateVM.IsDebitDateEnable = false;
                    UcDebitDateVM.IsCancelVisible = false;
                    UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = false;
                    UcStrCounterAndAccountVM.IsDebitServiceCounterEnable = false;
                    IsProgramIDEnabled = false;
                    break;

                case "CI":
                    IsBookingEnable = false;
                    IsPaymentMethod_DC = false;
                    UcDebitDateVM.IsExpenseDateEnable = false;
                    UcDebitDateVM.IsDebitDateEnable = false;
                    UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = false;
                    UcStrCounterAndAccountVM.IsDebitServiceCounterEnable = false;
                    IsProgramIDEnabled = false;
                    break;

                case "CL":
                    IsBookingEnable = false;
                    IsPaymentMethod_DC = false;
                    UcDebitDateVM.IsExpenseDateEnable = false;
                    UcDebitDateVM.IsCancelDebitVisible = false;
                    UcDebitDateVM.IsCancelVisible = true;
                    UcDebitDateVM.IsDebitDateEnable = false;
                    UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = false;
                    UcStrCounterAndAccountVM.IsDebitServiceCounterEnable = false;
                    IsProgramIDEnabled = false;
                    break;

                case "RF":
                    IsBookingEnable = false;
                    IsPaymentMethod_DC = false;
                    UcDebitDateVM.IsExpenseDateEnable = false;
                    UcDebitDateVM.IsCancelVisible = true;
                    UcDebitDateVM.IsCancelDebitVisible = true;
                    UcDebitDateVM.IsDebitDateEnable = false;
                    UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = false;
                    UcStrCounterAndAccountVM.IsDebitServiceCounterEnable = false;
                    IsProgramIDEnabled = false;
                    break;

                case "UQ":
                    IsBookingEnable = false;
                    IsPaymentMethod_DC = false;
                    UcDebitDateVM.IsExpenseDateEnable = false;
                    UcDebitDateVM.IsCancelVisible = false;
                    UcDebitDateVM.IsDebitDateEnable = false;
                    UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = false;
                    UcStrCounterAndAccountVM.IsDebitServiceCounterEnable = false;
                    IsProgramIDEnabled = false;
                    break;

                case "CO":
                    IsBookingEnable = false;
                    IsPaymentMethod_DC = false;
                    UcDebitDateVM.IsExpenseDateEnable = false;
                    UcDebitDateVM.IsDebitDateEnable = false;
                    UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = false;
                    UcStrCounterAndAccountVM.IsDebitServiceCounterEnable = false;
                    IsProgramIDEnabled = false;
                    break;

                case "DL":
                    IsCounterViewEnable = false;
                    IsBookingEnable = false;
                    IsPaymentMethod_DC = false;
                    UcDebitDateVM.IsExpenseDateEnable = false;
                    UcDebitDateVM.IsDebitDateEnable = false;
                    UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = false;
                    UcStrCounterAndAccountVM.IsDebitServiceCounterEnable = false;
                    IsProgramIDEnabled = false;
                    break;

                default:
                    break;
            }
        }

        private void KeepOldBookingResult() {
            __oldBookingResult = (GetBookingResult)RollsMary.Share.Utils.CloneObject(BookingResult);
            __oldBookingRoomResult = (GetBookingRoomByBookingRidResult)RollsMary.Share.Utils.CloneObject(BookingRoomResult);

            UcStrCounterAndAccountVM.SetOldObject();
        }
        #endregion

        #region Validate Or Compare
        private bool BeforeSaveBookingResult() {
            if (!ValidateAutoComplete()) return false;

            if ((string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.UcAgentVM.wAgentCode))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingRoom, " " + Lang.wRequestAccount)));
                return false;
            }

            if ((string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.UcAgentVM.wAgentCName))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingRoom, " " + Lang.wReqCustomerRid)));
                return false;
            }

            if (string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wDebitStrCounter)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingRoom, " " + Lang.wDebitServiceCounter)));
                return false;
            }

            if (string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wReqStrCounter)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingRoom, " " + Lang.wStrCntRequestedForBooking)));
                return false;
            }

            if (BookingRoomResult.wBookingStatus == "C") {
                if (string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wCoordinator)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingRoom, " " + Lang.wCoordinator)));
                    return false;
                }

                if (string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wUser)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingRoom, " " + Lang.wUser)));
                    return false;
                }
            }

            //确认消费时要check確認戶主/授權人
            if (BookingRoomResult.wBookingStatus == "C" && UcStrCounterAndAccountVM.UcAgentVM.AgentData?.wType == "AGENT" && string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.cmbOwnerText)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingRoom, " " + Lang.wAccOwnerAuthorizer)));
                return false;
            }

            if (!new[] { "P", "UQ", "CL", "RF" }.Contains(BookingRoomResult.wBookingStatus.IsNull("P"))) {
                if (UcTravelPackageVM.IsUseTravelPackage && UcTravelPackageVM.wTravePkgRid.TryParse<long>() <= 0) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingRoom, " " + Lang.wTravelPackage)));
                    return false;
                }
            }

            return true;
        }

        private bool BeforeSaveBookingRoomResult() {
            if (!new[] { "P", "CL", "UQ", "RF" }.Contains(BookingRoomResult.wBookingStatus.IsNull("P"))) {
                if (UseAgencyAllotment && BookingRoomResult.wTravelAgencyRid <= 0) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingRoom, " " + Lang.wSupplier)));
                    return false;
                }

                if (BookingRoomResult.wHotelRid <= 0) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.msgHotelNameError));
                    return false;
                }

                if (!UseAgencyAllotment && AllotmentGroupRid <= 0) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.msgAllotmentNameError));
                    return false;
                }

                if (!UseAgencyAllotment && BookingRoomResult.wHotelRoomRid <= 0) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.msgRoomNameError));
                    return false;
                }

                if (CheckInDate.Date == DateTime.MinValue) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingRoom, " " + Lang.wStartDate)));
                    return false;
                }

                if (CheckOutDate.Date == DateTime.MinValue) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingRoom, " " + Lang.wEndDate)));
                    return false;
                }

                if (DayOfStay <= 0) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingRoom, " " + Lang.wDayOfStay)));
                    return false;
                }

                if (string.IsNullOrWhiteSpace(PaymentMethod)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.msgPaymentMethodError));
                    return false;
                }

                if (string.IsNullOrWhiteSpace(BookingRoomResult.wReqDepartment)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingRoom, " " + Lang.wRequestedDepartment)));
                    return false;
                }

                if (BookingRoomResult.wReGetKeyDate.HasValue && (BookingRoomResult.wReGetKeyDate.Value.Date > CheckOutDate.Date || BookingRoomResult.wReGetKeyDate.Value.Date < CheckInDate.Date)) {
                    ShowMessage(DialogType.Caution, string.Format("{0} {1}", Lang.wBookingRoom, Lang.Msg_ResetKeyCollectionValidation));
                    return false;
                }

                if ((PaymentMethod == "GC" || PaymentMethod == "RC0") && UcStrCounterAndAccountVM.SelectedStaffReq == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingRoom, " " + Lang.wStaffReqForBooking)));
                    return false;
                }
                if (PaymentMethod == "PR" && BookingResult.wProgramCentreRid <= 0) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingRoom, " " + Lang.wProgramID)));
                    return false;
                }
            }

            if (this.PaymentMethod == "PR" && UcStrCounterAndAccountVM.UcAgentVM1.AgentData?.wAgentCode_Old != this.PRDebitAgentCode) {
                ShowMessage(DialogType.Caution, Lang.msgProgramPayDebitAgentError);
                return false;
            }

            if ((BookingRoomResult.wBookingStatus != "CL" && BookingRoomResult.wBookingStatus != "UQ") && TotalAmount < 0) {
                if (!UseAgencyAllotment && HotelCheckInLst.Count <= 0)
                    ShowMessage(DialogType.Caution, Lang.global_NoRoomsAvailableMsg);
                else
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingRoom, " " + Lang.wTotalAmount)));

                return false;
            }

            if (UseExtraAllotment && (BookingRoomResult.wBookingStatus != "CL" && BookingRoomResult.wBookingStatus != "UQ")) {
                if (HotelCheckInLst.Count > 0) {
                    // 未输入金额（处理中）
                    if (IsBookingInProcess && HotelCheckInLst.Count != HotelCheckInLst.Count(item => item.wPrice > 0)) {
                        if (MessageBox.Show(string.Format(Lang.msg_SaveFieldInputMissing, Lang.wCheckInRecord + Lang.wAmount), Lang.global_txtAskConfirm, MessageBoxButton.OKCancel) != MessageBoxResult.OK) {
                            return false;
                        }
                    }

                    // 未输入成本
                    if (HotelCheckInLst.Count != HotelCheckInLst.Count(item => item.wCost > 0)) {
                        if (MessageBox.Show(string.Format(Lang.msg_SaveFieldInputMissing, Lang.wCheckInRecord + Lang.wCost), Lang.global_txtAskConfirm, MessageBoxButton.OKCancel) != MessageBoxResult.OK) {
                            return false;
                        }
                    }
                }
            }

            if (string.IsNullOrWhiteSpace(BookingRoomResult.wGetKeyMethod)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.msgKeyCollectionMethodError));
                return false;
            }

            if (!UcDebitDateVM.ValidateCancelStatus(BookingRoomResult.wBookingStatus, Lang.wBookingRoom)) {
                return false;
            }

            return true;
        }

        private bool IsRoomAllotmentValid() {
            // P --> P， P --> C 需要Check一下房額，其他狀態不Check
            return new[] { "P", "C" }.Contains(BookingRoomResult.wBookingStatus.IsNull("P")) ? this.CalculateAmount() : true;
        }

        private bool ComparePassengerChanges() {
            if ((__oldPassengerLst?.Count ?? 0) != (PassengerLst?.Count ?? 0)) {
                return true;
            }

            if (PassengerLst != null && __oldPassengerLst != null) {
                for (int i = 0; i < PassengerLst.Count; i++) {
                    if (__oldPassengerLst[i].wPersonRid != PassengerLst[i].wPersonRid ||
                        __oldPassengerLst[i].wRemark != PassengerLst[i].wRemark ||
                        __oldPassengerLst[i].wRequesterAcc != PassengerLst[i].wRequesterAcc ||
                        __oldPassengerLst[i].wAmount != PassengerLst[i].wAmount ||
                        __oldPassengerLst[i].wCost != PassengerLst[i].wCost ||
                        __oldPassengerLst[i].wCancelDebitDt != PassengerLst[i].wCancelDebitDt ||
                        __oldPassengerLst[i].wCancelDt != PassengerLst[i].wCancelDt ||
                        __oldPassengerLst[i].wCancelReasonCd != PassengerLst[i].wCancelReasonCd ||
                        __oldPassengerLst[i].wOtherReason != PassengerLst[i].wOtherReason ||
                        __oldPassengerLst[i].wStatus != PassengerLst[i].wStatus ||
                        __oldPassengerLst[i].wPassengerBookingStatus != PassengerLst[i].wPassengerBookingStatus)
                        return true;
                }
            }

            return false;
        }

        private bool IsRoomNumberValid() {
            bool _isValid = true;

            try {
                //房号，酒店，时间不为空,新增的时候 都要check 房号
                if (!string.IsNullOrWhiteSpace(RoomNumber) && (ParamIn.bActionType == ActionType.INSERT || __oldBookingRoomResult.wRoomNo != RoomNumber) && SelectedHotel != null) {
                    var _rt = new GetRoomNoRt() {
                        pFromDt = CheckInDate,
                        pToDt = CheckOutDate,
                        pRoomNo = RoomNumber,
                        pHotelRid = SelectedHotel.Key.TryParse<long>(),
                        pBookingRoomRid = BookingRoomResult.RowID,
                        bIp = LoginInfo.wCurrentIp
                    };
                   
                    var _rp = __repository.CheckRoomNo(_rt);
                    if (_rp.wLst.Count() > 0 && _rp.wLst[0].wCount > 0) {
                        _isValid = false;
                    }
                }
            } catch {
            }

            return _isValid;
        }

        private bool ValidateAutoComplete() {
            //要求同事
            if (UcStrCounterAndAccountVM.SelectedStaffReq == null && !string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.StaffReqName)) {
                UcStrCounterAndAccountVM.SelectedStaffReq = UcStrCounterAndAccountVM.StaffReqLst?.Select(x => new Option { Key = x.wCName, Title = x.wCName + x.Ename, KeyID = x.RowID }).FirstOrDefault(x => x.Title == UcStrCounterAndAccountVM.StaffReqName);
                if (UcStrCounterAndAccountVM.SelectedStaffReq == null) {
                    UcStrCounterAndAccountVM.StaffReqName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.wStaffRequestedNotExists);
                    return false;
                }
            }

            //跟進同事
            if (UcStrCounterAndAccountVM.SelectStaffFoll == null && !string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.StaffFollName)) {
                UcStrCounterAndAccountVM.SelectStaffFoll = UcStrCounterAndAccountVM.StaffFollLst?.Select(x => new Option { Key = x.wCName, Title = x.wCName + x.Ename, KeyID = x.RowID }).FirstOrDefault(x => x.Title == UcStrCounterAndAccountVM.StaffFollName);
                if (UcStrCounterAndAccountVM.SelectStaffFoll == null) {
                    UcStrCounterAndAccountVM.StaffFollName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.wStaffFollwedNotExists);
                    return false;
                }
            }

            //要求部門
            if (UcStrCounterAndAccountVM.SelectedDepartment == null && !string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.DepartmentName)) {
                UcStrCounterAndAccountVM.SelectedDepartment = UcStrCounterAndAccountVM.DepartmentLst?.FirstOrDefault(x => x.Title == UcStrCounterAndAccountVM.DepartmentName);
                if (UcStrCounterAndAccountVM.SelectedDepartment == null) {
                    UcStrCounterAndAccountVM.DepartmentName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.wDepNotExists);
                    return false;
                }
            }

            //跟進部門
            if (UcStrCounterAndAccountVM.FollowUpDeptCd == null && !string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.FollowUpDeptName)) {
                UcStrCounterAndAccountVM.FollowUpDeptCd = UcStrCounterAndAccountVM.DepartmentLst?.FirstOrDefault(x => x.Title == UcStrCounterAndAccountVM.FollowUpDeptName);
                if (UcStrCounterAndAccountVM.FollowUpDeptCd == null) {
                    UcStrCounterAndAccountVM.FollowUpDeptName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.wDeptFollowedNotExists);
                    return false;
                }
            }

            //扣數服務櫃檯
            if (UcStrCounterAndAccountVM.SelectedDebitStrCounter == null && !string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.DebitStrCounterName)) {
                UcStrCounterAndAccountVM.SelectedDebitStrCounter = UcStrCounterAndAccountVM.ServiceCountLst?.FirstOrDefault(x => x.Title == UcStrCounterAndAccountVM.DebitStrCounterName);
                if (UcStrCounterAndAccountVM.SelectedDebitStrCounter == null) {
                    UcStrCounterAndAccountVM.DebitStrCounterName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.wDebitServiceCounterNotExists);
                    return false;
                }
            }

            //使用服務櫃檯
            if (UcStrCounterAndAccountVM.SelectedRequestedStrCounter == null && !string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.RequestedStrCounterName)) {
                UcStrCounterAndAccountVM.SelectedRequestedStrCounter = UcStrCounterAndAccountVM.ServiceCountLst?.FirstOrDefault(x => x.Title == UcStrCounterAndAccountVM.RequestedStrCounterName);
                if (UcStrCounterAndAccountVM.SelectedRequestedStrCounter == null) {
                    UcStrCounterAndAccountVM.RequestedStrCounterName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.wStrCntRequestedForBookingNotExists);
                    return false;
                }
            }

            // 供應商
            if (SelectedSupplier == null && !string.IsNullOrWhiteSpace(SupplierName)) {
                SelectedSupplier = SupplierLst?.Where(x => x.IsEnabled).FirstOrDefault(x => x.Title == SupplierName);
                if (SelectedSupplier == null) {
                    SupplierName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.msgSupplierError);
                    return false;
                }
            }

            // 酒店
            if (SelectedHotel == null && !string.IsNullOrWhiteSpace(HotelName)) {
                SelectedHotel = HotelLst?.Where(x => x.IsEnabled).FirstOrDefault(x => x.Title == HotelName);
                if (SelectedHotel == null) {
                    HotelName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.msgHotelNameError);
                    return false;
                }
            }

            //配額名稱 
            if (SelectedAllotmentRoom == null && !string.IsNullOrWhiteSpace(AllotmentRoomName)) {
                SelectedAllotmentRoom = AllotmentRoomLst?.Where(x => x.IsEnabled).FirstOrDefault(x => x.Title == AllotmentRoomName);
                if (SelectedAllotmentRoom == null) {
                    AllotmentRoomName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.msgAllotmentNameError);
                    return false;
                }
            }

            //房間類型
            if (SelectedRoom == null && !string.IsNullOrWhiteSpace(RoomName)) {
                SelectedRoom = RoomLst?.Where(x => x.IsEnabled).FirstOrDefault(x => x.Title == RoomName);
                if (SelectedRoom == null) {
                    RoomName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.msgRoomNameError);
                    return false;
                }
            }

            // 酒店會員
            if (SelectedVIPCompany == null && !string.IsNullOrWhiteSpace(VIPCompanyName)) {
                SelectedVIPCompany = CompanyLst?.Where(item => item.IsEnabled).FirstOrDefault(item => item.Title == VIPCompanyName);
                //if (SelectedVIPCompany == null) {
                //    VIPCompanyName = string.Empty;
                //    ShowMessage(DialogType.Warning, Lang.txtVIPCompany);
                //    return false;
                //}
            }

            // Program ID
            if (SelectedProgram == null) {
                if (!string.IsNullOrWhiteSpace(ProgramName)) {
                    SelectedProgram = ProgramLst?.FirstOrDefault(item => item.Title == ProgramName);
                    if (SelectedProgram == null) {
                        ProgramName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.msgProgramIDError);
                        return false;
                    }
                }
            }

            return true;
        }
        #endregion
    }
}
