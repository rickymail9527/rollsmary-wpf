using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.IO;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Media.Imaging;
using CRM.Booking.BookingService;
using CRM.Booking.Model;
using CRM.Booking.Service;
using CRM.Booking.View;
using CRM.Share.Global.Constants;
using CRM.Share.ViewModel.UserControls;
using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.BaseService;
using RollsMary.Base.Service;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;

namespace CRM.Booking.ViewModel.UserControls {
    public class UcPassengerInfoViewModel : BookingBase {
        #region CLEANUP
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucAgentVM != null) {
                __ucAgentVM.Cleanup();
            }
            if (__ucDebitDateVM != null) {
                __ucDebitDateVM.Cleanup();
            }
            if (__oldAirTicketRouteLst != null) {
                __oldAirTicketRouteLst = null;
            }

            if (__ucRouteDtlVM != null) {
                __ucRouteDtlVM.Cleanup();
            }

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcPassengerInfoViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion CLEANUP

        #region PRIVATE VARIABLES
        private IBookingRepository __repository;
        private IBaseRepository __baseRepository;

        private List<Option> __commonStatusLst;
        private List<Option> __passengerStatusLst;
        private List<Option> __airportLst;
        private List<Option> __airLineLst;

        private List<GetAirTicketRouteLstResult> __passengerRouteLst;
        private List<UcAirTicketRouteModel> __oldAirTicketRouteLst;

        private GetPersonTravelDocListResult[] __tempPersonTravelDocLst;
        private bool __isUpdate;
        private string __nonceGuid = Guid.NewGuid().ToString();
        private UcPassengerInfoModel _ucPassengerInfoModel = new UcPassengerInfoModel();



        private Type __paramInDataType;
        #endregion

        #region PROPERTY
        private UcAgentViewModel __ucAgentVM;
        public UcAgentViewModel UCAgentVM {
            get {
                if (__ucAgentVM == null) {
                    __ucAgentVM = new UcAgentViewModel(this.FunctionCd) {
                        wAgentCodeText = Lang.wAccount,
                        IsShowAgentRemark = false,
                        IncludeTerminate = "I",
                    };
                    __ucAgentVM.PropertyChanged += UcAgentVM_PropertyChanged;
                }

                return __ucAgentVM;
            }
        }

        private UcDebitDateViewModel __ucDebitDateVM;
        public UcDebitDateViewModel UcDebitDateVM {
            get {
                if (__ucDebitDateVM == null) {
                    __ucDebitDateVM = new UcDebitDateViewModel {
                        IsDebitDateEnable = false,
                        IsExpenseDateEnable = false
                    };
                }

                return __ucDebitDateVM;
            }
        }

        private UcAirTicketRouteDtlViewModel __ucRouteDtlVM;
        public UcAirTicketRouteDtlViewModel UcRouteDtlVM {
            get {
                if (__ucRouteDtlVM == null) {
                    __ucRouteDtlVM = new UcAirTicketRouteDtlViewModel();
                    __ucRouteDtlVM.PropertyChanged += UcRouteDtlVM_PropertyChanged;
                }

                return __ucRouteDtlVM;
            }
        }

        private UcPassengerInfoModel __oldPassengerInfo;
        public UcPassengerInfoModel OldPassengerInfo {
            get { return __oldPassengerInfo; }
            set { Set(() => OldPassengerInfo, ref __oldPassengerInfo, value); }
        }

        private UcPassengerInfoModel __passengerInfo;
        public UcPassengerInfoModel PassengerInfo {
            get { return __passengerInfo; }
            set { Set(() => PassengerInfo, ref __passengerInfo, value); }
        }

        // 只有刪除了乘客值為false
        private bool __isPassengerEnable = true;
        public bool IsPassengerEnable {
            get { return __isPassengerEnable; }
            set { Set(() => IsPassengerEnable, ref __isPassengerEnable, value); }
        }

        private bool __isPassengerDtlEnable;
        public bool IsPassengerDtlEnable {
            get { return __isPassengerDtlEnable; }
            set { Set(() => IsPassengerDtlEnable, ref __isPassengerDtlEnable, value); }
        }

        private BookingType __bookingType;
        public BookingType BookingType {
            get { return __bookingType; }
            set { Set(() => BookingType, ref __bookingType, value); }
        }

        private string __bookingRefNo;
        public string BookingRefNo {
            get { return __bookingRefNo; }
            set { Set(() => BookingRefNo, ref __bookingRefNo, value); }
        }

        private string __passengerBookingStatus;
        public string PassengerBookingStatus {
            get { return __passengerBookingStatus; }
            set { Set(() => PassengerBookingStatus, ref __passengerBookingStatus, value); }
        }

        private string __passengerBookingStatusText;
        public string PassengerBookingStatusText {
            get { return __passengerBookingStatusText; }
            set { Set(() => PassengerBookingStatusText, ref __passengerBookingStatusText, value); }
        }

        #region 機票
        private bool __isAirTicketPassenger;
        public bool IsAirTicketPassenger {
            get { return __isAirTicketPassenger; }
            set { Set(() => IsAirTicketPassenger, ref __isAirTicketPassenger, value); }
        }

        private bool __isAirTicketNoEnable;
        public bool IsAirTicketNoEnable {
            get { return __isAirTicketNoEnable; }
            set { Set(() => IsAirTicketNoEnable, ref __isAirTicketNoEnable, value); }
        }

        private bool __isAirTicketAmountEnable;
        public bool IsAirTicketAmountEnable {
            get { return __isAirTicketAmountEnable; }
            set { Set(() => IsAirTicketAmountEnable, ref __isAirTicketAmountEnable, value); }
        }

        private string __currency;
        public string Currency {
            get { return __currency; }
            set { Set(() => Currency, ref __currency, value); }
        }

        private string __bookingFlightTypeName;
        public string BookingFlightTypeName {
            get { return __bookingFlightTypeName; }
            set { Set(() => BookingFlightTypeName, ref __bookingFlightTypeName, value); }
        }
        #endregion

        #region 直升機
        private bool __isHeliPassenger;
        public bool IsHeliPassenger {
            get { return __isHeliPassenger; }
            set { Set(() => IsHeliPassenger, ref __isHeliPassenger, value); }
        }

        private bool __isHeliDtlEnable;
        public bool IsHeliDtlEnable {
            get { return __isHeliDtlEnable; }
            set { Set(() => IsHeliDtlEnable, ref __isHeliDtlEnable, value); }
        }

        private ObservableCollection<Option> __heliRouteLst;
        public ObservableCollection<Option> HeliRouteLst {
            get { return __heliRouteLst; }
            set { Set(() => HeliRouteLst, ref __heliRouteLst, value); }
        }

        private long __heliRouteRid;
        public long HeliRouteRid {
            get { return __heliRouteRid; }
            set {
                Set(() => HeliRouteRid, ref __heliRouteRid, value);
                GetPriceCostAndHandlingFee();
            }
        }

        private DateTime __wDepartDt;
        public DateTime wDepartDt {
            get { return __wDepartDt; }
            set {
                Set(() => wDepartDt, ref __wDepartDt, value);
                GetPriceCostAndHandlingFee();
            }
        }
        #endregion

        #region 活動登機、機場服務
        private bool __isCheckInOrPickUpPassenger;
        public bool IsCheckInOrPickUpPassenger {
            get { return __isCheckInOrPickUpPassenger; }
            set { Set(() => IsCheckInOrPickUpPassenger, ref __isCheckInOrPickUpPassenger, value); }
        }

        private string __checkInOrPickUpTitle;
        public string CheckInOrPickUpTitle {
            get { return __checkInOrPickUpTitle; }
            set { Set(() => CheckInOrPickUpTitle, ref __checkInOrPickUpTitle, value); }
        }

        private string __airTicketNo;
        public string AirTicketNo {
            get { return __airTicketNo; }
            set {
                Set(() => AirTicketNo, ref __airTicketNo, value);
                if (__isUpdate)
                    LoadPassengerDetails();
            }
        }

        private GetPassengerDetailsByAirTicketNoResult __passengerDtl;
        public GetPassengerDetailsByAirTicketNoResult PassengerDtl {
            get { return __passengerDtl; }
            set { Set(() => PassengerDtl, ref __passengerDtl, value); }
        }
        #endregion

        #region 簽證
        private bool __isVisaPassenger;
        public bool IsVisaPassenger {
            get { return __isVisaPassenger; }
            set { Set(() => IsVisaPassenger, ref __isVisaPassenger, value); }
        }

        private bool __isVisaAmountEnable;
        public bool IsVisaAmountEnable {
            get { return __isVisaAmountEnable; }
            set { Set(() => IsVisaAmountEnable, ref __isVisaAmountEnable, value); }
        }

        private ObservableCollection<Option> __visaApplicationStatusLst;
        public ObservableCollection<Option> VisaApplicationStatusLst {
            get { return __visaApplicationStatusLst; }
            set { Set(() => VisaApplicationStatusLst, ref __visaApplicationStatusLst, value); }
        }

        private ObservableCollection<Option> __visaTypeLst;
        public ObservableCollection<Option> VisaTypeLst {
            get { return __visaTypeLst; }
            set { Set(() => VisaTypeLst, ref __visaTypeLst, value); }
        }
        #endregion

        // 是否做過更改行程
        private bool __isChangeOrder;
        public bool IsChangeOrder {
            get { return __isChangeOrder; }
            set { Set(() => IsChangeOrder, ref __isChangeOrder, value); }
        }

        // 是否正在更改行程
        private bool __isChangingOrder;
        public bool IsChangingOrder {
            get { return __isChangingOrder; }
            set { Set(() => IsChangingOrder, ref __isChangingOrder, value); }
        }

        private bool __isDebitDateVisible = true;
        public bool IsDebitDateVisible {
            get { return __isDebitDateVisible; }
            set { Set(() => IsDebitDateVisible, ref __isDebitDateVisible, value); }
        }

        private bool __isNewCheckInServiceRecord;
        public bool IsNewCheckInServiceRecord {
            get { return __isNewCheckInServiceRecord; }
            set { Set(() => IsNewCheckInServiceRecord, ref __isNewCheckInServiceRecord, value); }
        }

        private bool __isReset;
        public bool IsReset {
            get { return __isReset; }
            set { Set(() => IsReset, ref __isReset, value); }
        }

        private decimal? __unitPrice;
        public decimal? UnitPrice {
            get { return __unitPrice; }
            set { Set(() => UnitPrice, ref __unitPrice, value); }
        }

        private List<UcPassengerInfoModel> __passengerInfoLst;
        public List<UcPassengerInfoModel> PassengerInfoLst {
            get { return __passengerInfoLst; }
            set { Set(() => PassengerInfoLst, ref __passengerInfoLst, value); }
        }

        private bool __isCasinoCardVisible;
        public bool IsCasinoCardVisible {
            get { return __isCasinoCardVisible; }
            set { Set(() => IsCasinoCardVisible, ref __isCasinoCardVisible, value); }
        }

        private ObservableCollection<Option> __casinoCardLst;
        public ObservableCollection<Option> CasinoCardLst {
            get { return __casinoCardLst ?? (__casinoCardLst = new ObservableCollection<Option>()); }
        }

        private ObservableCollection<Option> __personOptionLst;
        public ObservableCollection<Option> PersonOptionLst {
            get { return __personOptionLst; }
            set { Set(() => PersonOptionLst, ref __personOptionLst, value); }
        }

        private ObservableCollection<GetPerson_BookingResult> __personLst;
        public ObservableCollection<GetPerson_BookingResult> PersonLst {
            get { return __personLst; }
            set { Set(() => PersonLst, ref __personLst, value); }
        }

        private GetPerson_BookingResult __personResult;
        public GetPerson_BookingResult PersonResult {
            get { return __personResult; }
            set { Set(() => PersonResult, ref __personResult, value); }
        }

        private Option __selectedPerson;
        public Option SelectedPerson {
            get { return __selectedPerson; }
            set {
                if (Set(() => SelectedPerson, ref __selectedPerson, value))
                    this.PersonRid = value?.KeyID ?? 0;
            }
        }

        private long __personRid;
        public long PersonRid {
            get { return __personRid; }
            set {
                if (Set(() => PersonRid, ref __personRid, value))
                    this.SetPersonData(value);

                //不能去掉，否則點擊新增再點擊返回后會找不到
                RaisePropertyChanged("PersonRid");
            }
        }

        private string __personText;
        public string PersonText {
            get { return __personText; }
            set { Set(() => PersonText, ref __personText, value); }
        }

        private bool __isMultiTravelDoc;
        public bool IsMultiTravelDoc {
            get { return __isMultiTravelDoc; }
            set { Set(() => IsMultiTravelDoc, ref __isMultiTravelDoc, value); }
        }

        private string __isAllTravelDocSelected;
        public string IsAllTravelDocSelected {
            get { return __isAllTravelDocSelected; }
            set { Set(() => IsAllTravelDocSelected, ref __isAllTravelDocSelected, value); }
        }

        private List<string> __oldSelectedTravelDocIdLst;
        public List<string> OldSelectedTravelDocIdLst {
            get { return __oldSelectedTravelDocIdLst; }
            set { Set(() => OldSelectedTravelDocIdLst, ref __oldSelectedTravelDocIdLst, value); }
        }

        private List<string> __selectedTravelDocIdLst;
        public List<string> SelectedTravelDocIdLst {
            get { return __selectedTravelDocIdLst; }
            set { Set(() => SelectedTravelDocIdLst, ref __selectedTravelDocIdLst, value); }
        }

        private ObservableCollection<GetPersonTravelDocListResult> __personTravelDocLst;
        public ObservableCollection<GetPersonTravelDocListResult> PersonTravelDocLst {
            get { return __personTravelDocLst ?? (__personTravelDocLst = new ObservableCollection<GetPersonTravelDocListResult>()); }
            set {
                Set(() => PersonTravelDocLst, ref __personTravelDocLst, value);
                if (value == null || value.Count <= 0) {
                    TravelDocImageLst = new ObservableCollection<ImageModel>();
                    IsAllTravelDocSelected = "N";
                }
            }
        }

        private ObservableCollection<ImageModel> __travelDocImageLst;
        public ObservableCollection<ImageModel> TravelDocImageLst {
            get { return __travelDocImageLst ?? (__travelDocImageLst = new ObservableCollection<ImageModel>()); }
            set { Set(() => TravelDocImageLst, ref __travelDocImageLst, value); }
        }

        // preload完data，設置窗口居中
        private bool __isWindowCenterScreen;
        public bool IsWindowCenterScreen {
            get { return __isWindowCenterScreen; }
            set { Set(() => IsWindowCenterScreen, ref __isWindowCenterScreen, value); }
        }
        #endregion

        #region ICOMMAND
        private ICommand __addPersonCommand;
        public ICommand AddPersonCommand {
            get { return __addPersonCommand ?? (__addPersonCommand = new RelayCommand(AddPerson)); }
        }

        private ICommand __editPersonCommand;
        public ICommand EditPersonCommand {
            get { return __editPersonCommand ?? (__editPersonCommand = new RelayCommand(EditPerson)); }
        }

        private ICommand __addPersonTravelDocCommand;
        public ICommand AddPersonTravelDocCommand {
            get { return __addPersonTravelDocCommand ?? (__addPersonTravelDocCommand = new RelayCommand(AddPersonTravelDoc)); }
        }

        private ICommand __editPersonTravelDocCommand;
        public ICommand EditPersonTravelDocCommand {
            get { return __editPersonTravelDocCommand ?? (__editPersonTravelDocCommand = new RelayCommand<GetPersonTravelDocListResult>(EditPersonTravelDoc)); }
        }

        private ICommand __selectTravelDocCommand;
        public ICommand SelectTravelDocCommand {
            get { return __selectTravelDocCommand ?? (__selectTravelDocCommand = new RelayCommand<GetPersonTravelDocListResult>(SelectTravelDoc)); }
        }

        private ICommand __selectAllTravelDocCommand;
        public ICommand SelectAllTravelDocCommand {
            get { return __selectAllTravelDocCommand ?? (__selectAllTravelDocCommand = new RelayCommand(SelectAllTravelDoc)); }
        }

        private ICommand __showTravelDocImageCommand;
        public ICommand ShowTravelDocImageCommand {
            get { return __showTravelDocImageCommand ?? (__showTravelDocImageCommand = new RelayCommand<ImageModel>(ShowTravelDocImage)); }
        }
        #endregion

        #region CONSTRUCTOR
        public UcPassengerInfoViewModel() {
            __repository = new BookingRepository();
            __baseRepository = new BaseRepository();
        }
        #endregion CONSTRUCTOR

        #region OVERRIDE FUNCTIONS
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.UCPASSENGERINFO;
            ModuleTitle = ViewModelCode.UCPASSENGERINFO;
            TitleName = Lang.wClientInfo;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            Set_CommandEnable(CommandLst.ResetCommand, false);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            Set_CommandEnable(CommandLst.ResetCommand, false);

            this.OnLoaded();
        }

        private async void OnLoaded() {
            this.IsBusy = true;

            await this.LoadDropDownData();

            var _oldPassengerInfo = new UcPassengerInfoModel();
            var _passengerInfoLst = ParamIn.bData as List<UcPassengerInfoModel>;
            if (_passengerInfoLst != null) {
                PassengerInfoLst = _passengerInfoLst;
                // Actual Passenger Info Data
                PassengerInfo = (UcPassengerInfoModel)RollsMary.Share.Utils.CloneObject(_passengerInfoLst.FirstOrDefault());
                // Original Passenger Info Data
                _oldPassengerInfo = (UcPassengerInfoModel)RollsMary.Share.Utils.CloneObject(_passengerInfoLst.LastOrDefault());
            }
            else {
                PassengerInfo = (UcPassengerInfoModel)RollsMary.Share.Utils.CloneObject(ParamIn.bData);
            }

            __paramInDataType = ParamIn.bData.GetType();
            // 如果是機票類，可以修改航程
            IsChangeOrderVisible = !PassengerInfo.IsCharteredFlight;
            //客戶資料頁只有直升機非包機、飛機、簽證才能退款
            IsRefundVisible = false;

            UcDebitDateVM.wDebitDate = PassengerInfo.wDebitDt;
            UcDebitDateVM.wExpenseDateTime = PassengerInfo.wExpDt;
            BookingRefNo = PassengerInfo.BookingRefNo;
            BookingType = PassengerInfo.BookingType;
            ParentBookingType = PassengerInfo.BookingType;

            if (PassengerInfo.PassengerBookingStatus == "CO" || PassengerInfo.PassengerBookingStatus == "WT") {
                BookingStatus = "C";
                PassengerBookingStatus = "C";
                ParentBookingStatus = "C";
            }
            else {
                BookingStatus = PassengerInfo.PassengerBookingStatus;
                PassengerBookingStatus = PassengerInfo.PassengerBookingStatus;
                ParentBookingStatus = PassengerInfo.BookingStatus;
            }

            if (ParamIn.bActionType == ActionType.INSERT)
                PassengerBookingStatus = "P";

            await this.LoadData(PassengerInfo, _oldPassengerInfo);

            this.IsInitState = false;
            this.IsBusy = false;
            // preload完data，設置窗口居中
            this.IsWindowCenterScreen = true;
        }

        private async Task LoadData(UcPassengerInfoModel passengerInfo, UcPassengerInfoModel oldPassengerInfo) {
            if (passengerInfo.ReqAgentCodeIn > 0) {
                // 戶口改變Call API，此處需要用異步處理
                await Task.Factory.StartNew(() => {
                    if (ParamIn.bActionType == ActionType.UPDATE) {
                        // Update允許加載非"Active"的戶口，否則舊數據（戶口已停用），加載后戶口顯示不出來（IncludeTerminate = "Y"）
                        // 加載完成后，不可以再修改為已停用的戶口（IncludeTerminate = string.Empty）
                        UCAgentVM.IncludeTerminate = "Y";
                        UCAgentVM.wAgentCodeIn = passengerInfo.ReqAgentCodeIn.ToString();
                        UCAgentVM.IncludeTerminate = string.Empty;
                    }
                    else {
                        UCAgentVM.wAgentCodeIn = passengerInfo.ReqAgentCodeIn.ToString();
                    }
                });

                // 此處要Load一次LoadPerson，當IsInitial = true時， UcAgentVM_PropertyChanged不運行LoadPerson
                if (!string.IsNullOrWhiteSpace(UCAgentVM.AgentData?.wAgentCodeIn)) {
                    LoadPerson(UCAgentVM.AgentData.wAgentCodeIn);
                }
                else {
                    PersonOptionLst = new ObservableCollection<Option>();
                    PersonTravelDocLst = new ObservableCollection<GetPersonTravelDocListResult>();
                }
            }

            // 異步方法 上面LoadPerson時給PersonRid賦值后就會執行一次了
            if (PersonRid <= 0)
                this.LoadCasinoLstCallback(await LoadCasinoLst(passengerInfo.GetPassengerDetailsResult.wPersonRid));

            UcDebitDateVM.Status = PassengerBookingStatus;

            switch (BookingType) {
                case BookingType.AIRTICKET:
                    IsAirTicketPassenger = true;
                    IsMultiTravelDoc = true;
                    IsVisaPassenger = false;
                    IsRefundVisible = true;
                    BookingFlightTypeName = passengerInfo.BookingFlightTypeName;
                    Currency = passengerInfo.Currency;
                    UpdateCancelReasonAndCancelDate();

                    GetAirTicketRouteLstRp _rp = null;

                    await Task.Factory.StartNew(() => {
                        Parallel.Invoke(
                            () => this.LoadAirportLst(),
                            () => _rp = this.LoadAirTicketRouteLst());
                    });

                    // Copy方式保存OldAirTicketRoutes
                    UpdateOldAirTicketRouteLst(_rp);

                    if (passengerInfo.IsPassengerType) {
                        UpdateAirTicketRouteLst(_rp);
                    }
                    else {
                        if (passengerInfo.UcAirTicketRouteModelList != null) {
                            passengerInfo.UcAirTicketRouteModelList = passengerInfo.UcAirTicketRouteModelList.Select(x => {
                                var item = new UcAirTicketRouteModel();
                                //小单航线修改会影响到大单航线，因为传过来的是大单航线的引用
                                //此处Copy一个副本到小单
                                RollsMary.Share.Utils.CopyClassProperties(x, ref item);
                                //小单的wTypeRid需要跟Passenger的一致（因为传过来的值是大单数据，它跟的是大单的wTypeRid）
                                item.wTypeRid = passengerInfo.wPassengerSeqNo;
                                //此标志为小单的航线资料
                                item.wType = BookingType.PASSENGER.ToString();
                                item.wIsWaiting = x.wIsWaiting;
                                item.wExpiryDt = x.wExpiryDt;
                                item.IsWtAndExpiryDtVisible = PassengerBookingStatus != "P" ? true : false;
                                item.IsExpiryDtVisible = x.wIsWaiting == 'Y' ? true : false;
                                item.IsWtAndExpiryDtEnable = passengerInfo.PassengerBookingStatus == "RF" ? false : true;
                                return item;
                            }).OrderBy(x => x.wLine).ToList();

                            UcRouteDtlVM.AirRouteLst = new ObservableCollection<UcAirTicketRouteModel>(passengerInfo.UcAirTicketRouteModelList);
                        }
                    }
                    break;
                case BookingType.CHECKINSERVICE:
                    IsCheckInOrPickUpPassenger = true;
                    CheckInOrPickUpTitle = Lang.wCheckInServiceDtl;
                    UpdateCancelReasonAndCancelDate();
                    IsNewCheckInServiceRecord = false;
                    LoadBookingCheckInService();
                    IsMultiTravelDoc = true;
                    IsDebitDateVisible = false;
                    IsVisaPassenger = false;
                    IsHeliPassenger = false;
                    break;
                case BookingType.PICKUPSERVICE:
                    IsCheckInOrPickUpPassenger = true;
                    CheckInOrPickUpTitle = Lang.wPickupService;
                    UpdateCancelReasonAndCancelDate();
                    IsNewCheckInServiceRecord = true;
                    LoadBookingCheckInService();
                    IsMultiTravelDoc = true;
                    IsDebitDateVisible = false;
                    IsVisaPassenger = false;
                    IsHeliPassenger = false;
                    break;
                case BookingType.HELI:
                    await LoadBookingHeli(passengerInfo.GetPassengerDetailsResult.wPersonRid);
                    UpdateCancelReasonAndCancelDate();
                    IsHeliDtlEnable = false;
                    IsVisaPassenger = false;
                    IsNewCheckInServiceRecord = true;
                    IsHeliPassenger = true;
                    IsRefundVisible = !passengerInfo.IsCharteredFlight;
                    break;
                case BookingType.FERRY:
                    wDepartDt = DateTime.Now;
                    IsDebitDateVisible = false;
                    IsVisaPassenger = false;
                    IsHeliPassenger = false;
                    break;
                case BookingType.VISA:

                    ObservableCollection<Option> _visaTypeLst = null;
                    ObservableCollection<Option> _visaStatusLst = null;

                    await Task.Factory.StartNew(() => {
                        Parallel.Invoke(
                            () => _visaTypeLst = this.LoadVisaType(),
                            () => _visaStatusLst = this.LoadVisaStatus());
                    });

                    VisaTypeLst = _visaTypeLst;
                    VisaApplicationStatusLst = _visaStatusLst;

                    wDepartDt = DateTime.Now;
                    UpdateCancelReasonAndCancelDate();
                    //显示取消/退款原因
                    //IsDebitDateVisible = false;
                    IsVisaPassenger = true;
                    IsHeliPassenger = false;
                    //暫時不可以在小單退款
                    //IsRefundVisible = true;
                    break;

                case BookingType.PRIVATEPLANE:
                    LoadBookingPrivatePlane();
                    IsVisaPassenger = false;
                    IsHeliPassenger = false;
                    break;

                case BookingType.TOURGUIDE:
                    LoadBookingTourGuide();
                    IsVisaPassenger = false;
                    IsHeliPassenger = false;
                    break;
                case BookingType.HOTEL:
                    IsCasinoCardVisible = true;
                    IsDebitDateVisible = false;
                    IsVisaPassenger = false;
                    IsHeliPassenger = false;
                    break;
                case BookingType.TRAVEL_PACKAGE:
                    wDepartDt = DateTime.Now;
                    IsDebitDateVisible = false;
                    IsVisaPassenger = false;
                    IsHeliPassenger = false;
                    break;
                case BookingType.GOLFCOURSE:
                    IsCasinoCardVisible = true;
                    IsDebitDateVisible = false;
                    IsVisaPassenger = false;
                    IsHeliPassenger = false;
                    break;
            }

            if (PersonTravelDocLst?.Count > 0)
                IsAllTravelDocSelected = PersonTravelDocLst.All(item => item.IsSelected == "Y") ? "Y" : "N";

            LockUnLockFields();

            this.UpdatePassengerStatus();
            CheckSelectedDocument();
            SetPassengerBookingStatusText();
            if (string.IsNullOrWhiteSpace(PassengerBookingStatus)) {
                PassengerBookingStatusText = __passengerStatusLst.FirstOrDefault(x => x.Key == "P")?.Title;
            }
            KeepOldValues();
            __isUpdate = true;
            ParamIn.bData = null;

            Set_CommandEnable(CommandLst.DelCommand, this.CanDelete &&
                (string.Equals(this.BookingStatus, "P", StringComparison.OrdinalIgnoreCase) ||
                string.Equals(this.BookingStatus, "A", StringComparison.OrdinalIgnoreCase)));
            if (this.BookingStatus == "DL") {
                IsPassengerEnable = false;
            }
            if (this.BookingStatus == "RF") {
                UcDebitDateVM.IsEnableCancelDebitDate = false;
            }

            Set_CommandEnable(CommandLst.Ext1Command, true);
            if ((BookingType == BookingType.AIRTICKET || BookingType == BookingType.HELI) && ParamIn.bMsg == null) {
                Set_CommandEnable(CommandLst.SaveCommand, false);
                Set_CommandEnable(CommandLst.Ext1Command, false);
                Set_CommandEnable(CommandLst.Ext2Command, false);
                Set_CommandEnable(CommandLst.Ext3Command, false);
            }

            Set_CommandEnable(CommandLst.ResetCommand, (BookingType == BookingType.AIRTICKET || BookingType == BookingType.HELI) &&
                                                        passengerInfo.PassengerBookingStatus == "RF" && // Determine if this order is changed to refund status
                                                        passengerInfo.PassengerBookingStatus != oldPassengerInfo.PassengerBookingStatus); // Determine if this order is ever changed
        }

        public override bool Before_CloseCommand() {
            if (!IsDirty && (CheckCommon() || !CheckTravelDocSelection())) {
                if (BookingType == BookingType.AIRTICKET || BookingType == BookingType.HELI) {
                    if (!PassengerInfo.IsPassengerType)
                        IsDirty = true;
                }
                else {
                    IsDirty = true;
                }
            }

            if (!IsDirty) {
                switch (BookingType) {
                    case BookingType.HOTEL:
                        IsDirty = CheckRoomBooking();
                        break;

                    case BookingType.VISA:
                        IsDirty = CheckVisa();
                        break;

                    case BookingType.CHECKINSERVICE:
                    case BookingType.PICKUPSERVICE:
                        IsDirty = CheckCheckIn();
                        break;

                    case BookingType.AIRTICKET:
                        if (!PassengerInfo.IsPassengerType)
                            IsDirty = CheckAirTicket() || ComparePassengerRouteChanges();
                        else
                            IsDirty = false;
                        break;

                    case BookingType.HELI:
                        if (!PassengerInfo.IsPassengerType)
                            IsDirty = CheckHeli();
                        else
                            IsDirty = false;
                        break;
                }
            }

            if (IsDirty && PassengerBookingStatus == "CO") {
                Run_ConfirmPaymentCommand();
                if (PassengerBookingStatus == "C") {
                    return false;
                }
                else {
                    return true;
                }
            }
            else {
                return base.Before_CloseCommand();
            }
        }

        public override bool Before_Ext1Command() {
            if ((ParentBookingType == BookingType.AIRTICKET || ParentBookingType == BookingType.HELI) && BookingStatus == "C") {
                //refund command,no need to input action code
                Run_Ext1Command();
                return false;
            }
            else {
                return base.Before_Ext1Command();
            }
        }

        public override bool Before_Ext2Command() {
            if ((ParentBookingType == BookingType.AIRTICKET || ParentBookingType == BookingType.HELI) && BookingStatus == "C") {
                //change order command,no need to input action code
                Run_Ext2Command();
                return false;
            }
            else {
                return base.Before_Ext2Command();
            }
        }

        public override bool Before_Ext4Command() {
            if ((ParentBookingType == BookingType.AIRTICKET || ParentBookingType == BookingType.HELI) && BookingStatus == "C") {
                //cnofirm order command,no need to input action code
                Run_Ext4Command();
                return false;
            }
            else {
                return base.Before_Ext4Command();
            }
        }

        public override bool Before_SaveCommand() {
            if (PersonRid <= 0) {
                if (!string.IsNullOrWhiteSpace(PersonText) && PersonOptionLst != null) {
                    var _client = PersonOptionLst.FirstOrDefault(client => client.Title == PersonText);
                    if (_client == null) {
                        PersonText = string.Empty;
                        ShowMessage(DialogType.Caution, Lang.wClientNameNotExists);
                        return false;
                    }
                    else {
                        SelectedPerson = _client;
                    }
                }
                else if (!string.IsNullOrWhiteSpace(PersonText) && (PersonOptionLst == null)) {
                    PersonText = string.Empty;
                    ShowMessage(DialogType.Caution, Lang.wClientNameNotExists);
                    return false;
                }
                else {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wClientInfo, " " + Lang.wClientName)));
                    return false;
                }
            }

            if (!IsBookingValid())
                return false;

            return base.Before_SaveCommand();
        }

        public override void Run_CancelCommand() {
            PassengerBookingStatus = "CL";
            UcDebitDateVM.Status = PassengerBookingStatus;

            UcDebitDateVM.wDebitDate = DateTime.Now.Date;
            UcDebitDateVM.wCancelDate = DateTime.Now.Date;
            UcDebitDateVM.wCancelDebitDate = DateTime.Now.Date;
            UcDebitDateVM.IsCancelVisible = true;
            UcDebitDateVM.IsCancelDebitVisible = false;

            LockUnLockFields();
            SetPassengerBookingStatusText();
        }

        public async override void Run_ChangeOrderCommand() {
            await ResetPassengerInfo();
            IsBookingValid();

            PassengerBookingStatus = "CO";
            LockUnLockFields();
            SetPassengerBookingStatusText();
            UcDebitDateVM.IsCancelVisible = false;
            Set_CommandEnable(CommandLst.Ext4Command, true);
            Set_CommandEnable(CommandLst.SaveCommand, false);
            Set_CommandEnable(CommandLst.ResetCommand, false);
            //点击了改票不能再點擊退款和待飛
            if (Ext1ActionType == "REFUND") {
                Set_CommandEnable(CommandLst.Ext1Command, false);
            }
            if (Ext3ActionType == "WAITINGTODEPART") {
                Set_CommandEnable(CommandLst.Ext3Command, false);
            }
            base.Run_ChangeOrderCommand();
        }

        public override void Run_CloseCommand() {
            Set_CommandEnable(CommandLst.ResetCommand, false);
            if (ParamOut == null)
                base.Run_CloseCommand();
            else
                base.Run_CloseCommand(true);
        }

        public override void Run_ConfirmPaymentCommand() {
            Set_CommandEnable(CommandLst.ResetCommand, false);
            if (PassengerBookingStatus == "CO") {
                if (!IsBookingValid()) {
                    return;
                }
                else {
                    if (MessageBox.Show(Lang.msg_ConfirmChange, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                        Set_CommandEnable(CommandLst.SaveCommand, true);
                        PassengerBookingStatus = "C";
                        PassengerInfo.GetPassengerDetailsResult.wChangeOrderCount++;
                        IsChangingOrder = true;
                    }
                }
            }
            else {
                IsBookingValid();
            }
            UcDebitDateVM.IsCancelVisible = false;

            LockUnLockFields();
            SetPassengerBookingStatusText();
        }

        public async override void Run_DelCommand() {
            var result = PassengerInfo.GetPassengerDetailsResult;

            string _status = (IsHeliPassenger || IsVisaPassenger) ? "DL" : "T";
            if (result.wPassengerBookingStatus == "A")
                _status = "T";

            ParamIn.bActionType = ActionType.DELETE;

            var resultLst = new[] {
                new GetPassengerDetailsResult {
                        RowID = result.RowID,
                        wBookingRid = result.wBookingRid,
                        wStatus = "T",
                        wPassengerBookingStatus = _status,
                        wPassengerSeqNo = result.wPassengerSeqNo,
                        wUpdDt = result.wUpdDt,
                        wUpdBy = (long)LoginInfo.wUserRid,
                        wType = result.wType,
                        wIsWaiting = 'N',
                        wCancelBy = (long)LoginInfo.wUserRid,
                        wCancelReasonCd = string.Empty,
                        wOtherReason = string.Empty
                    }
            };

            try {
                this.IsBusy = true;

                var _rt = new SetPassengerDetailsRt() {
                    pLst = resultLst,
                    bActionType = ParamIn.bActionType.ToString()[0],
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bIp = LoginInfo.wCurrentIp
                };

                var _rp = await Task.Factory.StartNew(() => __repository.SetPassengerDetails(_rt, ParamIn.bActionType));
                if (_rp.msg != "OK") {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Passenger Info Details", ParamIn.bActionType.ToString(), _rp.msg));
                }
                else {
                    base.Run_DelCommand();
                    base.Run_CloseCommand();
                }
            }
            catch {

            }
            finally {
                this.IsBusy = false;
            }
        }

        public async override void Run_RefundCommand() {
            bool isRefund = true;
            if (BookingType == BookingType.AIRTICKET || BookingType == BookingType.HELI) {
                if (!MessageBox.Show(Lang.msg_ConfirmRefund, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                    isRefund = false;
                }
            }

            if (isRefund) {
                await ResetPassengerInfo();
                Set_CommandEnable(CommandLst.ResetCommand, false);
                Set_CommandEnable(CommandLst.Ext4Command, false);
                //点击了退款不能再點擊改票和待飛
                if (Ext2ActionType == "CHANGEORDER") {
                    Set_CommandEnable(CommandLst.Ext2Command, false);
                }
                if (Ext3ActionType == "WAITINGTODEPART") {
                    Set_CommandEnable(CommandLst.Ext3Command, false);
                }

                PassengerBookingStatus = "RF";
                UcDebitDateVM.Status = PassengerBookingStatus;
                LockUnLockFields();
                SetPassengerBookingStatusText();
                UcDebitDateVM.wDebitDate = DateTime.Now.Date;
                UcDebitDateVM.wCancelDate = DateTime.Now.Date;
                UcDebitDateVM.wCancelDebitDate = DateTime.Now.Date;
                UcDebitDateVM.IsCancelVisible = true;
                //退款状态，显示退款扣数日期
                UcDebitDateVM.IsCancelDebitVisible = true;
            }
            base.Run_RefundCommand();
        }

        public async override void Run_ResetCommand() {
            await ResetPassengerInfo();
            LockUnLockFields();
            SetPassengerBookingStatusText();
            UcDebitDateVM.wCancelDate = null;
            UcDebitDateVM.wCancelDebitDate = null;
            UcDebitDateVM.IsCancelVisible = false;
            //退款状态，显示退款扣数日期
            UcDebitDateVM.IsCancelDebitVisible = false;

            Set_CommandEnable(CommandLst.ResetCommand, false);
            Set_CommandEnable(CommandLst.SaveCommand, false);
            Set_CommandEnable(CommandLst.Ext4Command, false);
        }

        public override void Run_UnqualifiedCommand() {
            PassengerBookingStatus = "UQ";
            UcDebitDateVM.IsCancelVisible = false;

            LockUnLockFields();
            SetPassengerBookingStatusText();
        }

        public async override void Run_WaitingToDepartCommand() {
            await ResetPassengerInfo();

            if (PassengerInfo.GetPassengerDetailsResult.wIsWaiting == 'N') {
                PassengerInfo.GetPassengerDetailsResult.wIsWaiting = 'Y';
            }
            else {
                PassengerInfo.GetPassengerDetailsResult.wIsWaiting = 'N';
            }

            Set_CommandEnable(CommandLst.Ext4Command, false);
            //点击了待飛不能再點擊退款和改票
            Set_CommandEnable(CommandLst.ResetCommand, false);
            if (Ext1ActionType == "REFUND") {
                Set_CommandEnable(CommandLst.Ext1Command, false);
            }
            if (Ext2ActionType == "CHANGEORDER") {
                Set_CommandEnable(CommandLst.Ext2Command, false);
            }
        }

        public override async void Run_SaveCommand() {
            this.IsBusy = true;
            Set_CommandEnable(CommandLst.ResetCommand, false);
            string _personTravelDocTypes = string.Empty;
            string _personTravelDocIDNumbers = string.Empty;
            var _ucPassengerInfoModel = new UcPassengerInfoModel();
            _ucPassengerInfoModel.wDebitDt = UcDebitDateVM.wDebitDate;
            _ucPassengerInfoModel.wExpDt = UcDebitDateVM.wExpenseDateTime;
            SelectedTravelDocIdLst = PersonTravelDocLst.Where(x => x.IsSelected == "Y").Select(x => x.RowID.ToString()).ToList();

            if (string.IsNullOrWhiteSpace(PassengerBookingStatus))
                PassengerBookingStatus = "P";

            _ucPassengerInfoModel.PassengerBookingStatus = PassengerBookingStatus;
            _ucPassengerInfoModel.GetPassengerDetailsResult = SetPassengerResult();

            _ucPassengerInfoModel.SetPassengerTravelDocResult = SetPassengerTravelDocResult(
                                        _ucPassengerInfoModel.GetPassengerDetailsResult.wPassengerSeqNo.GetValueOrDefault(0),
                                        _ucPassengerInfoModel.GetPassengerDetailsResult.wPassengerSeqNo.GetValueOrDefault(0),
                                        ref _personTravelDocIDNumbers,
                                        ref _personTravelDocTypes
            );

            _ucPassengerInfoModel.GetPassengerDetailsResult.wPersonTravelDocTypeName = _personTravelDocTypes;
            _ucPassengerInfoModel.GetPassengerDetailsResult.wPersonTravelDocNo = _personTravelDocIDNumbers;
            if (PassengerBookingStatus == "CL" || PassengerBookingStatus == "RF") {
                _ucPassengerInfoModel.GetPassengerDetailsResult.wCancelDt = (_ucPassengerInfoModel.GetPassengerDetailsResult.wCancelDt.HasValue) ? _ucPassengerInfoModel.GetPassengerDetailsResult.wCancelDt : UcDebitDateVM.wCancelDate;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wCancelDebitDt = UcDebitDateVM.wCancelDebitDate;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wCancelReasonCd = UcDebitDateVM.wCancelReason;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wOtherReason = UcDebitDateVM.wOtherReason == null ? string.Empty : UcDebitDateVM.wOtherReason;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wCancelBy = (_ucPassengerInfoModel.GetPassengerDetailsResult.wCancelBy.HasValue) ? _ucPassengerInfoModel.GetPassengerDetailsResult.wCancelBy : LoginInfo.wUserRid;
            }
            if (PassengerBookingStatus == "RF") {
                UcDebitDateVM.IsEnableCancelDebitDate = false;
            }

            if (BookingType == BookingType.AIRTICKET) {
                var _routLst = new List<GetAirTicketRouteLstResult>();
                foreach (var item in UcRouteDtlVM.AirRouteLst) {
                    var _route = new GetAirTicketRouteLstResult();
                    RollsMary.Share.Utils.CopyClassProperties(item, ref _route);
                    _route.RowID = item.RowID;
                    _route.wFlightType = string.Empty;
                    _route.wUpdDt = RollsMary.Share.Utils.Now;
                    _route.wIsDestination = item.IsDestination ? 'Y' : 'N';
                    _routLst.Add(_route);
                }
                _ucPassengerInfoModel.AirTicketRoutesResultList = _routLst;

                _ucPassengerInfoModel.PassengerBookingStatus = PassengerBookingStatus;
                BookingStatus = PassengerBookingStatus;
            }

            if (!PassengerInfo.IsPassengerType) {
                if (PassengerInfoLst != null) {
                    PassengerInfoLst.RemoveAt(0);
                    PassengerInfoLst.Insert(0, _ucPassengerInfoModel);

                    ParamIn.bData = PassengerInfoLst;
                }
                else {
                    ParamIn.bData = _ucPassengerInfoModel;
                }

                __paramInDataType = ParamIn.bData.GetType();

                if (!ParamIn.IsDirty)
                    ParamIn.IsDirty = CheckChanges();
                ParamOut = ParamIn;
                IsDirty = false;

                OldSelectedTravelDocIdLst = new List<string>(SelectedTravelDocIdLst);
                SetPassengerBookingStatusText();

                KeepOldValues();

                this.UpdatePassengerStatus();
                LockUnLockFields();
                ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);

                base.Run_SaveCommand();
            }
            else {
                // To Update Passenger detail if it is from Passenger Detail List UI.
                var _rt = new ActionPassengerDetailsRt() {
                    pBookingType = BookingType.ToString(),
                    bActionType = ParamIn.bActionType.ToString()[0],
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bIp = LoginInfo.wCurrentIp
                };
                _rt.pPassengerResult = new GetPassengerDetailsResult {
                    RowID = PassengerInfo.GetPassengerDetailsResult.RowID,
                    wBookingRid = PassengerInfo.GetPassengerDetailsResult.wBookingRid,
                    wClientTicketNo = _ucPassengerInfoModel.GetPassengerDetailsResult.wClientTicketNo.IsNull(string.Empty),
                    wDepartFlightNo = _ucPassengerInfoModel.GetPassengerDetailsResult.wDepartFlightNo.IsNull(string.Empty),
                    wTakeOffDt = _ucPassengerInfoModel.GetPassengerDetailsResult.wTakeOffDt,
                    wTakeOffDtStr = _ucPassengerInfoModel.GetPassengerDetailsResult.wTakeOffDtStr,
                    wDestination = _ucPassengerInfoModel.GetPassengerDetailsResult.wDestination.IsNull(string.Empty),
                    wRequesterAcc = _ucPassengerInfoModel.GetPassengerDetailsResult.wRequesterAcc,
                    wPersonRid = _ucPassengerInfoModel.GetPassengerDetailsResult.wPersonRid,
                    wRemark = _ucPassengerInfoModel.GetPassengerDetailsResult.wRemark.IsNull(string.Empty),
                    wStatus = _ucPassengerInfoModel.GetPassengerDetailsResult.wStatus,
                    wPassengerBookingStatus = PassengerBookingStatus,
                    wCrtBy = _ucPassengerInfoModel.GetPassengerDetailsResult.wCrtBy,
                    wCrtDt = _ucPassengerInfoModel.GetPassengerDetailsResult.wCrtDt,
                    wUpdDt = _ucPassengerInfoModel.GetPassengerDetailsResult.wUpdDt,
                    wUpdBy = _ucPassengerInfoModel.GetPassengerDetailsResult.wUpdBy,
                    wType = _ucPassengerInfoModel.GetPassengerDetailsResult.wType,
                    wApplicationStatus = _ucPassengerInfoModel.GetPassengerDetailsResult.wApplicationStatus.IsNull(string.Empty),
                    wApplicationType = _ucPassengerInfoModel.GetPassengerDetailsResult.wApplicationType.IsNull(string.Empty),
                    wAmount = _ucPassengerInfoModel.GetPassengerDetailsResult.wAmount.GetValueOrDefault(0),
                    wCost = _ucPassengerInfoModel.GetPassengerDetailsResult.wCost,
                    wPassengerSeqNo = PassengerInfo.GetPassengerDetailsResult.wPassengerSeqNo,
                    wRoomBookingRid = -1,
                    wCasinoCardRid = PassengerInfo.GetPassengerDetailsResult.wCasinoCardRid < 1 ? -1 : PassengerInfo.GetPassengerDetailsResult.wCasinoCardRid,
                    wCancelDebitDt = _ucPassengerInfoModel.GetPassengerDetailsResult.wCancelDebitDt,
                    wCancelDt = _ucPassengerInfoModel.GetPassengerDetailsResult.wCancelDt,
                    wOtherReason = _ucPassengerInfoModel.GetPassengerDetailsResult.wOtherReason.IsNull(string.Empty),
                    wCancelReasonCd = _ucPassengerInfoModel.GetPassengerDetailsResult.wCancelReasonCd,
                    wCancelBy = _ucPassengerInfoModel.GetPassengerDetailsResult.wCancelBy,
                    wIsWaiting = _ucPassengerInfoModel.GetPassengerDetailsResult.wIsWaiting,
                    wRouteRid = HeliRouteRid == 0 ? -1 : HeliRouteRid,
                    wChangeOrderCount = _ucPassengerInfoModel.GetPassengerDetailsResult.wChangeOrderCount
                };

                if (BookingType == BookingType.AIRTICKET) {
                    CheckPassengerRouteChanges();
                    var _routeLst = new List<GetAirTicketRouteLstResult>();
                    foreach (var item in UcRouteDtlVM.AirRouteLst) {
                        var _route = new GetAirTicketRouteLstResult();
                        RollsMary.Share.Utils.CopyClassProperties(item, ref _route);
                        _route.RowID = item.RowID;
                        _route.wFlightType = string.Empty; //This is field is useless
                        _route.wUpdBy = _route.wCrtBy = (long)(base.UpdateUserRid ?? 0);
                        _route.wUpdDt = RollsMary.Share.Utils.Now;
                        _route.wIsDestination = item.IsDestination ? 'Y' : 'N';
                        _routeLst.Add(_route);
                    }
                    _rt.pAirTicketRouteLst = _routeLst.ToArray();

                    // need to set passenger routes class to action class
                }

                _rt.pPassengerTravelDocLst = _ucPassengerInfoModel.SetPassengerTravelDocResult?.ToArray();
                var _rp = await Task.Factory.StartNew(() => __repository.ActionPassengerDetails(_rt, PassengerInfo.BookingRid, ParamIn.bActionType));
                if (_rp.msg != "OK") {
                    ShowMessage(DialogType.Error, $"{Lang.global_msgPassengerInfoDetail} {ParamIn.bActionType.ToString()} - {_rp.msg}");
                }
                else {
                    ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);

                    SetPassengerBookingStatusText();

                    KeepOldValues();
                    this.UpdatePassengerStatus();
                    LockUnLockFields();
                }
            }
            this.IsBusy = false;

            Run_CloseCommand();
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            if (pRtnType != PopupResultType.Cancel) {
                if (string.Compare(pFunctionCd, ViewModelCode.PERSONTRAVELDOCDTL, true) == 0) {
                    LoadPersonTravelDocData();
                }
            }
        }
        #endregion

        #region PROPERTY CHANGED EVENTS
        private void UcAgentVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            if (e.PropertyName == "AgentData" && sender != null) {
                if (UCAgentVM.AgentData?.wAgentCodeIn != null) {
                    if (!this.IsInitState)
                        LoadPerson(UCAgentVM.AgentData.wAgentCodeIn);
                }
                else {
                    PersonOptionLst = new ObservableCollection<Option>();
                    PersonTravelDocLst = new ObservableCollection<GetPersonTravelDocListResult>();
                }
            }
        }

        private void UcRouteDtlVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            if (e.PropertyName == "IsCheckWaiting" && BookingType == BookingType.AIRTICKET) {
                PassengerInfo = (UcPassengerInfoModel)RollsMary.Share.Utils.CloneObject(PassengerInfoLst.LastOrDefault());
                if (PassengerInfo.UcAirTicketRouteModelList != null) {
                    PassengerInfo.UcAirTicketRouteModelList = PassengerInfo.UcAirTicketRouteModelList.Select(x => {
                        var item = new UcAirTicketRouteModel();
                        //小单航线修改会影响到大单航线，因为传过来的是大单航线的引用
                        //此处Copy一个副本到小单
                        RollsMary.Share.Utils.CopyClassProperties(x, ref item);
                        //小单的wTypeRid需要跟Passenger的一致（因为传过来的值是大单数据，它跟的是大单的wTypeRid）
                        item.wTypeRid = PassengerInfo.wPassengerSeqNo;
                        //此标志为小单的航线资料
                        item.wType = BookingType.PASSENGER.ToString();
                        item.wIsWaiting = UcRouteDtlVM.AirRouteLst?.FirstOrDefault(i => i.wLine == item.wLine)?.wIsWaiting ?? x.wIsWaiting;
                        item.wExpiryDt = UcRouteDtlVM.AirRouteLst?.FirstOrDefault(i => i.wLine == item.wLine)?.wExpiryDt ?? x.wExpiryDt;
                        item.IsWtAndExpiryDtVisible = true;
                        item.IsWtAndExpiryDtEnable = true;
                        item.IsExpiryDtVisible = item.wIsWaiting == 'Y';
                        return item;
                    }).ToList();
                }
                UcRouteDtlVM.AirRouteLst = new ObservableCollection<UcAirTicketRouteModel>(PassengerInfo.UcAirTicketRouteModelList.OrderBy(x => x.wLine));

                foreach (var route in UcRouteDtlVM.AirRouteLst) {
                    foreach (var tmpOldLst in __oldAirTicketRouteLst) {
                        if (route.RowID == tmpOldLst.RowID && route.wIsWaiting != tmpOldLst.wIsWaiting) {//待飛的checkbox有改動
                            Set_CommandEnable(CommandLst.Ext4Command, false);
                            //点击了待飛不能再點擊退款和改票
                            Set_CommandEnable(CommandLst.ResetCommand, false);
                            if (Ext1ActionType == "REFUND") {
                                Set_CommandEnable(CommandLst.Ext1Command, false);
                            }
                            if (Ext2ActionType == "CHANGEORDER") {
                                Set_CommandEnable(CommandLst.Ext2Command, false);
                            }
                            return;
                        }
                        else {
                            Set_CommandEnable(CommandLst.Ext4Command, true);
                            Set_CommandEnable(CommandLst.ResetCommand, true);
                            if (Ext1ActionType == "REFUND") {
                                Set_CommandEnable(CommandLst.Ext1Command, true);
                            }
                            if (Ext2ActionType == "CHANGEORDER") {
                                Set_CommandEnable(CommandLst.Ext2Command, true);
                            }
                        }
                    }
                }
            }
        }
        #endregion

        #region LoadDropDownData
        private async Task LoadDropDownData() {
            try {
                List<Option> _commonStatusLst = null;
                List<Option> _passengerStatuslst = null;
                List<Option> _airLineLst = null;

                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                        () => _passengerStatuslst = CRMCommonStatusOptLst.OptionsAll,
                        () => _commonStatusLst = SysInfo.mCRMDBLookup.Where(item => item.wType == "COMMON_STATUS").Select(item => new Option { Key = item.wCode, Title = item.wTitle }).ToList(),
                        () => _airLineLst = Helper.Utils.GetLookupList("AIRLINES").ToList());
                });

                this.__commonStatusLst = _commonStatusLst;
                this.__passengerStatusLst = _passengerStatuslst;
                this.__airLineLst = _airLineLst;
            }
            catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.wBookingAirTicket, ParamIn.bActionType.ToString(), e.Message));
            }
        }

        private void LoadAirportLst() {
            __airportLst = new List<Option> { new Option { Title = string.Empty, Key = string.Empty } };

            var _rt = new GetAirportListForBookingRt() { bIp = LoginInfo.wCurrentIp };
            var _rp = __repository.GetAirportList(_rt);

            if (_rp.wLst?.Length > 0) {
                __airportLst.AddRange(_rp.wLst.Where(item => string.Compare(item.wLangCd, LoginInfo.wUsrSysLang, true) == 0)
                            .Select(item => new Option { Title = item.wCode + ", " + (string.Compare(LoginInfo.wUsrSysLang, "zh-tw", true) == 0 ? item.wCName : item.wEName) + ", " + item.wCity, Key = item.RowID.ToString() }));
            }
        }

        private GetAirTicketRouteLstRp LoadAirTicketRouteLst() {
            var _rt = new GetAirTicketRouteLstRt() {
                pBookingRid = PassengerInfo.BookingRid,
                pType = BookingType.PASSENGER.ToString(),
                pTypeRid = PassengerInfo.GetPassengerDetailsResult.RowID,
                pStatus = 'A',
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return __repository.GetAirTicketRouteLst(_rt);
        }

        private void UpdateAirTicketRouteLst(GetAirTicketRouteLstRp _rp) {
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                if (_rp.wLst.Any(item => item.wType == BookingType.PASSENGER.ToString())) {
                    __passengerRouteLst = _rp.wLst.Where(item => item.wType == BookingType.PASSENGER.ToString()).OrderBy(item => item.wLine).ToList();
                    __passengerRouteLst.ForEach(item => item.wTypeRid = PassengerInfo.GetPassengerDetailsResult.wPassengerSeqNo.GetValueOrDefault(0));
                    UcRouteDtlVM.AirRouteLst = CreateRouteLst(__passengerRouteLst);
                }
                else {
                    __passengerRouteLst = _rp.wLst.OrderBy(item => item.wLine).ToList();
                    UcRouteDtlVM.AirRouteLst = CreateRouteLst(__passengerRouteLst);
                }

                //当前客户机票航线
                UcRouteDtlVM.AirRouteLst?.Foreach(item => {
                    item.SelectedDepartureAirport = this.__airportLst.FirstOrDefault(x => x.Key == item.wDepartureAirportRid.ToString());
                    item.SelectedArrivalAirport = this.__airportLst.FirstOrDefault(x => x.Key == item.wArrivalAirportRid.ToString());
                    item.SelectedAirline = this.__airLineLst.FirstOrDefault(x => x.Key == item.wAirline.ToString());
                    item.IsWtAndExpiryDtVisible = PassengerBookingStatus != "P";
                    item.IsExpiryDtVisible = item.wIsWaiting == 'Y';
                });
            }
        }

        private void UpdateOldAirTicketRouteLst(GetAirTicketRouteLstRp _rp) {
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                __oldAirTicketRouteLst = _rp.wLst.Where(item => item.wType == BookingType.PASSENGER.ToString()).Select(item => {
                    var _route = new UcAirTicketRouteModel();
                    RollsMary.Share.Utils.CopyClassProperties(item, ref _route);
                    _route.wType = BookingType.PASSENGER.ToString();
                    _route.IsWtAndExpiryDtVisible = PassengerBookingStatus != "P";
                    _route.IsWtAndExpiryDtEnable = PassengerInfo.PassengerBookingStatus != "RF";
                    return _route;
                }).ToList();
            }
        }

        private ObservableCollection<UcAirTicketRouteModel> CreateRouteLst(IEnumerable<GetAirTicketRouteLstResult> pRouteLst) {
            var _routeLst = new ObservableCollection<UcAirTicketRouteModel>();

            if (pRouteLst?.Any() == true) {
                foreach (var item in pRouteLst.OrderBy(x => x.wLine)) {
                    var _route = new UcAirTicketRouteModel();
                    RollsMary.Share.Utils.CopyClassProperties(item, ref _route);
                    _route.RowID = item.RowID;
                    _route.IsVisibleDeleteBtn = _routeLst.Count > 1;

                    if (BookingFlightTypeName == BookingFlightType.ROUND.ToString())
                        _route.IsEnableReturnBtn = false;
                    else
                        _route.IsEnableReturnBtn = _routeLst.Count >= 1;

                    _routeLst.Add(_route);
                }
            }

            return _routeLst;
        }

        private ObservableCollection<Option> LoadHeliRouteLst() {
            var _routeLst = new ObservableCollection<Option>() { new Option { Title = string.Empty, Key = string.Empty } };

            var _rt = new GetRouteRt {
                pStatus = "A",
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };
            var _rp = __repository.GetRoute(_rt);

            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                _routeLst.AddRange(_rp.wLst.Where(item => string.Compare(item.wVehicle, "heli", true) == 0)
                                           .Select(item => new Option { Title = item.wRouteFrom + " to " + item.wRouteTo, Key = item.RowID.ToString() }));
            }

            return _routeLst;
        }

        private ObservableCollection<Option> LoadVisaType() {
            var _visaTypeLst = new ObservableCollection<Option>() { new Option { Title = string.Empty, Key = string.Empty } };

            _visaTypeLst.AddRange(SysInfo.mCRMDBLookup?.Where(item => item.wType == "VISA_TYPE")
                                                       .Select(item => new Option { Title = item.wCode + " - " + item.wTitle, Key = item.wCode }));

            return _visaTypeLst;
        }

        private ObservableCollection<Option> LoadVisaStatus() {
            var _visaStatusLst = new ObservableCollection<Option>() { new Option { Title = string.Empty, Key = string.Empty } };

            _visaStatusLst.AddRange(SysInfo.mCRMDBLookup?.Where(item => item.wType == "VISA_PROGRESS")
                                                         .Select(result => new Option { Title = result.wCode + " - " + result.wTitle, Key = result.wCode }));

            return _visaStatusLst;
        }

        private Task<GetCasinoByPersonRp> LoadCasinoLst(long pPersonRid) {
            var _rt = new GetCasinoByPersonRt {
                pPersonRid = pPersonRid,
                bIp = LoginInfo.wCurrentIp
            };

            return Task.Factory.StartNew(() => pPersonRid <= 0 ? null : __repository.GetCasinoByPerson(_rt));
        }

        private void LoadCasinoLstCallback(GetCasinoByPersonRp _rp) {
            CasinoCardLst.Clear();

            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                CasinoCardLst.AddRange(_rp.wLst.Select(result => new Option { Title = result.wCardNo, Key = result.RowID.ToString() }));
            }
        }
        #endregion

        #region Load Data
        private async void LoadPassengerDetails() {
            IsBusy = true;
            try {
                if (!string.IsNullOrWhiteSpace(AirTicketNo)) {
                    var _rt = new GetPassengerDetailsByAirTicketNoRt() {
                        pStatus = ' ',
                        pTicketNo = AirTicketNo,
                        pLangCd = LoginInfo.wUsrSysLang,
                        bIp = LoginInfo.wCurrentIp
                    };

                    var _rp = await Task.Run(() => __repository.GetPassengerDetailsByAirTicketNo(_rt));
                    if (_rp.msg == "OK") {
                        if (_rp.wLst?.Length > 0) {
                            PassengerDtl = _rp.wLst[0];
                            IsNewCheckInServiceRecord = BookingType == BookingType.PICKUPSERVICE;
                            wDepartDt = PassengerDtl.wTakeOffDateTime ?? DateTime.Now;
                            PassengerInfo.ReqAgentCodeIn = PassengerDtl.wRequesterAcc;
                            UCAgentVM.wAgentCodeIn = PassengerDtl.wRequesterAcc.ToString();

                            if ((PersonOptionLst.FirstOrDefault(c => c.KeyID == PassengerDtl.wPersonRid)) != null) {
                                PersonRid = PassengerDtl.wPersonRid;
                            }
                            else {
                                PersonTravelDocLst = new ObservableCollection<GetPersonTravelDocListResult>();
                                PersonResult = new GetPerson_BookingResult();
                                PersonRid = 0;
                            }
                        }
                        else {
                            ClearPassengerData();
                        }
                    }
                    else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                    }
                }
                else {
                    ClearPassengerData();
                }
            }
            catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
            finally {
                IsBusy = false;
            }
        }

        private void LoadPerson(string pAgentCodeIn) {
            TravelDocImageLst = new ObservableCollection<ImageModel>();

            var _rt = new GetPersonRt {
                pAgentCodeIn = pAgentCodeIn,
                pCName = null,
                pRole = null,
                pStatus = 'A',
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = __repository.GetPerson(_rt);
            if (_rp.wLst?.Length > 0) {
                PersonLst = new ObservableCollection<GetPerson_BookingResult>(_rp.wLst);
                PersonOptionLst = new ObservableCollection<Option>(_rp.wLst.Select(client => new Option { KeyID = client.RowID, Key = client.RowID.ToString(), Title = client.wCName, Birthdate = client.wBirthdate }));
            }

            if (ParamIn.bRowID != 0) {
                if (__paramInDataType == typeof(UcPassengerInfoModel) || __paramInDataType == typeof(List<UcPassengerInfoModel>)) {
                    long _personRid = 0;
                    if (PassengerInfoLst?.FirstOrDefault()?.GetPassengerDetailsResult != null)
                        _personRid = PassengerInfoLst.FirstOrDefault().GetPassengerDetailsResult.wPersonRid;
                    else if (PassengerInfo?.GetPassengerDetailsResult != null)
                        _personRid = PassengerInfo.GetPassengerDetailsResult.wPersonRid;

                    this.PersonResult = PersonLst.FirstOrDefault(item => item.RowID == _personRid);
                    PersonRid = _personRid;
                    CheckSelectedDocument();
                }

                if (IsReset) {
                    this.PersonResult = PersonLst.FirstOrDefault(item => item.RowID == PassengerInfoLst.LastOrDefault().GetPassengerDetailsResult.wPersonRid);
                    PersonRid = PassengerInfoLst.LastOrDefault().GetPassengerDetailsResult.wPersonRid;
                    CheckSelectedDocument();
                }
            }

            if (PersonOptionLst != null && !PersonOptionLst.Any(x => x.KeyID == PersonRid)) {
                PersonTravelDocLst = new ObservableCollection<GetPersonTravelDocListResult>();
            }
        }

        private void LoadPersonTravelDocData() {
            var _selectedTravelDocIdLst = PersonTravelDocLst.Where(doc => doc.IsSelected == "Y").Select(doc => doc.RowID).ToList();
            TravelDocImageLst = new ObservableCollection<ImageModel>();

            IsBusy = true;

            long _passengerRid = -1;
            if (PassengerInfo.GetPassengerDetailsResult?.RowID > 0) {
                _passengerRid = PassengerInfo.GetPassengerDetailsResult.RowID;
            }

            try {
                var _rt = new GetPersonTravelDocListRt() {
                    pStatus = 'A',
                    pPersonRid = PersonRid,
                    pPassengerRid = _passengerRid,
                    pLangCd = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };
                var _rp = __repository.GetPersonTravelDocList(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wLst?.Length > 0) {
                        __tempPersonTravelDocLst = _rp.wLst;
                        var plst = new ObservableCollection<GetPersonTravelDocListResult>();
                        //客户旅遊證件 与图片是一对多 有些记录 只有图片数据不一样 所以要过滤一些客户旅遊證件数据重复的数据 以免显示多条一样是数据
                        for (int i = 0; i < __tempPersonTravelDocLst.Length; i++) {
                            bool flag = true;
                            foreach (var s in plst) {
                                if (s.RowID == __tempPersonTravelDocLst[i].RowID) {
                                    flag = false;
                                    break;
                                }
                            }
                            if (flag)
                                plst.Add(__tempPersonTravelDocLst[i]);
                        }
                        PersonTravelDocLst = plst;

                        SelectedTravelDocIdLst = PersonTravelDocLst.Where(x => x.IsSelected == "Y").Select(p => p.RowID.ToString()).ToList();
                        IsAllTravelDocSelected = PersonTravelDocLst.Count(x => x.IsSelected == "Y") == PersonTravelDocLst.Count ? "Y" : "N";

                        foreach (var item in PersonTravelDocLst) {
                            if ((item.wExpiryDate != null && item.wExpiryDate != DateTime.MinValue) && DateTime.Compare(RollsMary.Share.Utils.Now.AddMonths(6), (DateTime)item.wExpiryDate) >= 0) {
                                item.wIsValidDateLessThanSixMonth = "Y";
                            }
                        }
                    }
                    else {
                        PersonTravelDocLst = new ObservableCollection<GetPersonTravelDocListResult>();
                    }

                    if (!_selectedTravelDocIdLst.Any())
                        _selectedTravelDocIdLst = PersonTravelDocLst.Where(doc => doc.IsSelected == "Y").Select(doc => doc.RowID).ToList();

                    PersonTravelDocLst.Foreach(x => x.IsSelected = "N");

                    if (_selectedTravelDocIdLst.Count > 0) {
                        foreach (long id in _selectedTravelDocIdLst) {
                            foreach (var item in PersonTravelDocLst.Where(item => item.RowID == id)) {
                                item.IsSelected = "Y";
                                AddTravelDocImage(item);
                            }
                        }
                    }
                }
                else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }

                //OP#39426 黑名單增加提示條件
                LoadBlackCheck();

            }
            catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
            finally {
                IsBusy = false;
            }
        }

        private async void GetPriceCostAndHandlingFee() {
            if ((!IsChangeOrder) && (PassengerInfo.GetPassengerDetailsResult.wChangeOrderCount <= 0) && (PassengerBookingStatus == null || !(PassengerBookingStatus.ToLower().Equals("co")))) {
                if (wDepartDt != DateTime.MinValue && HeliRouteRid > 0) {
                    var _rt = new GetPriceCostAndHandlingFeeRt() {
                        pRouteRid = HeliRouteRid,
                        pDepartureDate = wDepartDt,
                        bIp = LoginInfo.wCurrentIp
                    };
                    var _rp = await Task.Factory.StartNew(() => __repository.GetPriceCostAndHandlingFee(_rt));
                    if (_rp.msg == "OK") {
                        if (_rp.wLst?.Length > 0 && _rp.wLst[0].wAmount >= 0) {
                            if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                                UnitPrice = _rp.wLst[0].wAmount;
                            }
                        }
                        else {
                            ShowMessage(DialogType.Caution, Lang.msgUpdatePriceCostOnSettingPageFirst);
                            UnitPrice = null;
                        }
                    }
                    else {
                        ShowMessage(DialogType.Error, _rp.msg);
                        UnitPrice = null;
                    }
                }
            }
        }

        private void LoadBookingCheckInService() {
            if (ParamIn.bActionType == ActionType.UPDATE) {
                var _ucPassengerInfoModel = PassengerInfoLst != null ? PassengerInfoLst.FirstOrDefault() : (ParamIn.bData as UcPassengerInfoModel);

                PassengerDtl = new GetPassengerDetailsByAirTicketNoResult();
                //__isUpdate = true;
                AirTicketNo = _ucPassengerInfoModel.GetPassengerDetailsResult.wClientTicketNo;
                PassengerDtl.wArrivalTerminal = _ucPassengerInfoModel.GetPassengerDetailsResult.wDestination;
                PassengerDtl.wDepartFlightNo = _ucPassengerInfoModel.GetPassengerDetailsResult.wDepartFlightNo;
                wDepartDt = _ucPassengerInfoModel.GetPassengerDetailsResult.wTakeOffDt;
                //if (!string.IsNullOrEmpty(AirTicketNo)) {
                //    IsNewCheckInServiceRecord = false;
                //    IsClientListEnable = false;
                //}
                UCAgentVM.wAgentCodeIn = _ucPassengerInfoModel.GetPassengerDetailsResult.wRequesterAcc.ToString();
                // 此處要Load一次LoadPerson，當IsInitial = true時， UcAgentVM_PropertyChanged不運行LoadPerson
                if (UCAgentVM.AgentData?.wAgentCodeIn != null) {
                    LoadPerson(UCAgentVM.AgentData.wAgentCodeIn);
                }
                else {
                    PersonOptionLst = new ObservableCollection<Option>();
                    PersonTravelDocLst = new ObservableCollection<GetPersonTravelDocListResult>();
                }

                if (PassengerBookingStatus == "CL") {
                    UcDebitDateVM.wCancelDate = PassengerInfo.GetPassengerDetailsResult.wCancelDt;
                    UcDebitDateVM.wCancelReason = PassengerInfo.GetPassengerDetailsResult.wCancelReasonCd;
                    UcDebitDateVM.wOtherReason = PassengerInfo.GetPassengerDetailsResult.wOtherReason;
                    UcDebitDateVM.IsCancelVisible = true;
                    UcDebitDateVM.IsCancelDebitVisible = false;
                }
                else if (PassengerBookingStatus == "RF") {
                    UcDebitDateVM.wCancelDebitDate = PassengerInfo.GetPassengerDetailsResult.wCancelDebitDt;
                    UcDebitDateVM.wCancelReason = PassengerInfo.GetPassengerDetailsResult.wCancelReasonCd;
                    UcDebitDateVM.wOtherReason = PassengerInfo.GetPassengerDetailsResult.wOtherReason;
                    UcDebitDateVM.IsCancelVisible = true;
                }
            }
        }

        private async Task LoadBookingHeli(long pPersonRid) {
            HeliRouteLst = await Task.Factory.StartNew(() => LoadHeliRouteLst());

            if (ParamIn.bActionType == ActionType.UPDATE) {
                UnitPrice = PassengerInfo.wTicketPrice;

                if (PassengerInfo.GetPassengerDetailsResult.wChangeOrderCount <= 0) {
                    wDepartDt = PassengerInfo.wDepartDt;
                    HeliRouteRid = PassengerInfo.wRouteRid == 0 ? -1 : PassengerInfo.wRouteRid;
                }
                else {
                    wDepartDt = PassengerInfo.GetPassengerDetailsResult.wTakeOffDt;
                    HeliRouteRid = PassengerInfo.GetPassengerDetailsResult.wRouteRid == 0 ? -1 : PassengerInfo.GetPassengerDetailsResult.wRouteRid;
                }

                PersonRid = pPersonRid;
            }
            else {
                wDepartDt = PassengerInfo.GetPassengerDetailsResult.wTakeOffDt;
                UnitPrice = PassengerInfo.wTicketPrice;
                HeliRouteRid = PassengerInfo.GetPassengerDetailsResult.wRouteRid == 0 ? -1 : PassengerInfo.GetPassengerDetailsResult.wRouteRid;
            }
        }

        private void LoadBookingPrivatePlane() {
            IsDebitDateVisible = false;
            wDepartDt = DateTime.Now;
            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                var _ucPassengerInfoModel = (ParamIn.bData as UcPassengerInfoModel) ?? new UcPassengerInfoModel();
                PersonRid = _ucPassengerInfoModel.GetPassengerDetailsResult.wPersonRid;
            }
        }

        private void LoadBookingTourGuide() {
            IsDebitDateVisible = false;
            wDepartDt = DateTime.Now;
            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                _ucPassengerInfoModel = (ParamIn.bData as UcPassengerInfoModel) ?? new UcPassengerInfoModel();
                PersonRid = _ucPassengerInfoModel.GetPassengerDetailsResult.wPersonRid;
            }
        }



        private void LoadBlackCheck() {
            // 2020-07-22 16:30 OP#39426 黑名單增加提示條件  訂務內加入客戶資料時 所選的客人 hit中需要有黑名單提示 CUST_TRAVEL &  
            List<BlackListCheckModel> _blackListCheck = new List<BlackListCheckModel>() {
                            new BlackListCheckModel { LogType = "CUST_TRAVEL", CustFromDB = "CRM", AgentCodeIn = UCAgentVM.wAgentCodeIn , CustName =  SelectedPerson.Title, CustBirthDate = SelectedPerson.Birthdate  } };
            foreach (var _doc in PersonTravelDocLst) {
                _blackListCheck.Add(new BlackListCheckModel() { LogType = "CUST_TRAVEL_ID", CustFromDB = "CRM", AgentCodeIn = UCAgentVM.wAgentCodeIn, CustIDNo = _doc.wIDNo });
            }
            LoadBlackListInfoByMatchKey(LoginInfo.wCompNo, _blackListCheck.ToArray());

        }

        private async void LoadBlackListInfoByMatchKey(int pCompNo, BlackListCheckModel[] pChecklist) {
            var _rp = await __baseRepository.GetBlackListInfoByMatchKeyV2Async(new GetBlackListInfoByMatchKeyV2Rt { pCompNo = pCompNo, pCheckLst = pChecklist });
            //var _rp = await __repository.GetBlackListInfoByMatchKeyV2Async(new GetBlackListInfoByMatchKeyV2Rt { pCompNo = pCompNo, pCheckLst = new BlackListCheckModel[] { new BlackListCheckModel { LogType = "AGENT_SUMMARY", AgentCodeIn = pAgentCodeIn, CustFromDB = "", CustomerRID = null, CustIDNo = "", CustName = "", CustBirthDate = null } } });
            if (_rp.msg == "OK") {
                List<RollsMary.Base.ViewModel.Popup.BlackListItem> _BlackListItem = new List<RollsMary.Base.ViewModel.Popup.BlackListItem>();
                if (_rp.wLst != null && _rp.wLst.Count() > 0) {
                    string _blackCName = Lang.txtAgentBlackCName;
                    foreach (var item in _rp.wLst) {
                        string _blackBirthDate = "";
                        if (item.BirthDate != null) {
                            _blackBirthDate = ((DateTime)item.BirthDate).ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE);
                        }
                        //string _blackListLogCondition = "";
                        //_blackListLogCondition = string.IsNullOrWhiteSpace(item.LogCondition) ? "" : RollsMary.Share.Global.OptionLst.LogConditionOptLst.Options.Where(w => w.Key == item.LogCondition).FirstOrDefault()?.Title;
                        string _blackListType = "";
                        _blackListType = string.IsNullOrWhiteSpace(item.BlackListType) ? "" : RollsMary.Share.Global.OptionLst.LogBlackListTypeOptLst.Options.Where(w => w.Key == item.BlackListType).FirstOrDefault()?.Title;
                        byte[] pbyte = null;
                        if (item.PhotoData != null) {
                            pbyte = item.PhotoData.ToArray();
                        }
                        _BlackListItem.Add(new RollsMary.Base.ViewModel.Popup.BlackListItem() {
                            BlackListName = item.BlackListName,
                            BlackListType = _blackListType,
                            BlackListCompName = item.BlackListCompName,
                            IDNo = item.IDNo,
                            IDTypeName = item.IDTypeName,
                            BirthDate = item.BirthDate,
                            IsMatchBirthDate = item.IsMatchBirthDate,
                            IsMatchIDNo = item.IsMatchIDNo,
                            IsMatchName = item.IsMatchName,
                            Remark = item.Remark + (!string.IsNullOrWhiteSpace(item.CheckName) ? string.Format(" " + Lang.txtCusHitBalckLst, item.CheckName, _blackListType) : ""),
                            //Photo = _image,
                            PhotoByte = pbyte,
                            PhotoGuid = item.PhotoUUID
                        }); ;
                    }

                    Messenger.Default.Send(new RollsMary.Base.Model.BlackLstMessage {
                        Title = Lang.txtBalckLst,
                        BlackList = _BlackListItem
                    });
                }
            }
            else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }
        }
        #endregion

        #region Save Passenger Result
        private GetPassengerByBookingRidResult SetPassengerResult() {
            var _passenger = new GetPassengerByBookingRidResult();
            if (PassengerInfo.GetPassengerDetailsResult != null) {
                _passenger.wCrtDt = RollsMary.Share.Utils.Now;
                _passenger.wCrtBy = base.UpdateUserRid ?? 0;
                _passenger.wBookingRid = PassengerInfo.BookingRid;
                _passenger.RowID = PassengerInfo.GetPassengerDetailsResult.RowID;
                _passenger.wApplicationStatus = PassengerInfo.GetPassengerDetailsResult.wApplicationStatus;
                _passenger.wApplicationType = PassengerInfo.GetPassengerDetailsResult.wApplicationType;
                _passenger.wAmount = PassengerInfo.GetPassengerDetailsResult.wAmount;
                _passenger.wCost = PassengerInfo.GetPassengerDetailsResult.wCost;
                _passenger.wStatus = PassengerInfo.GetPassengerDetailsResult.wStatus;
                _passenger.wCasinoCardRid = PassengerInfo.GetPassengerDetailsResult.wCasinoCardRid;
                //2024-09-23 Osborn add
                var userCasinoCard = CasinoCardLst.FirstOrDefault(c => c.Key == PassengerInfo.GetPassengerDetailsResult.wCasinoCardRid.ToString());
                _passenger.wCasinoCard = userCasinoCard != null ? userCasinoCard.Title : string.Empty;
                _passenger.wPassengerSeqNo = PassengerInfo.GetPassengerDetailsResult.wPassengerSeqNo;
                _passenger.wChangeOrderCount = PassengerInfo.GetPassengerDetailsResult.wChangeOrderCount;
                _passenger.wRemark = PassengerInfo.GetPassengerDetailsResult.wRemark.IsNull(string.Empty);
            }
            _passenger.wRefNo = PassengerInfo.GetPassengerDetailsResult.wRefNo.IsNull(string.Empty);
            _passenger.wIsWaiting = PassengerInfo.GetPassengerDetailsResult.wIsWaiting == 'Y' ? 'Y' : 'N';
            _passenger.wClientTicketNo = PassengerInfo.GetPassengerDetailsResult.wClientTicketNo;
            _passenger.wUpdDt = RollsMary.Share.Utils.Now;
            _passenger.wUpdBy = (long)LoginInfo.wUserRid;
            _passenger.wCName = PersonResult.wCName;
            _passenger.wEName = PersonResult.wEName;
            _passenger.wBirthdate = PersonResult.wBirthdate;
            _passenger.wNickname = PersonResult.wNickname;
            _passenger.wPersonRole = SysInfo.mCRMDBLookup?.Where(item => item.wType == "PERSON_ROLE").FirstOrDefault(item => item.wCode == PersonResult.wRole)?.wTitle;
            _passenger.wGender = PersonResult.wGender;
            _passenger.wDepartFlightNo = string.Empty;
            _passenger.wDestination = string.Empty;
            // Keep original action for air ticket / heli identification
            _passenger.wPassengerBookingStatus = this.IsChangingOrder ? "CO" : PassengerBookingStatus;
            _passenger.wPersonRid = (long)PersonRid;
            if (UCAgentVM.AgentData != null) {
                _passenger.wAgentCode_Display = UCAgentVM.AgentData.wAgentCode_Display;
                _passenger.wRequesterAcc = Convert.ToInt64(UCAgentVM.AgentData.wAgentCodeIn);
            }
            //_getPassengerDetailsResult.wAgentCode_Display = ReqAgentCode;
            if (BookingType == BookingType.CHECKINSERVICE || BookingType == BookingType.PICKUPSERVICE) {
                if (wDepartDt != null && wDepartDt != DateTime.MinValue) {
                    _passenger.wTakeOffDt = wDepartDt;
                    _passenger.wTakeOffDtStr = wDepartDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME);
                }
                //由於相關機票編號不是必填, 所以要check null
                if (PassengerDtl != null) {
                    _passenger.wDepartFlightNo = string.IsNullOrWhiteSpace(PassengerDtl.wDepartFlightNo) ? string.Empty : PassengerDtl.wDepartFlightNo;
                    _passenger.wDestination = string.IsNullOrWhiteSpace(PassengerDtl.wArrivalTerminal) ? string.Empty : PassengerDtl.wArrivalTerminal;
                    _passenger.wType = BookingType == BookingType.CHECKINSERVICE ? PASSENGER_TYPE.CHECKIN_SERVICE : PASSENGER_TYPE.PICKUPSERVICE;
                    _passenger.wClientTicketNo = string.IsNullOrWhiteSpace(AirTicketNo) ? string.Empty : AirTicketNo;
                }
            }
            else if (BookingType == BookingType.AIRTICKET) {
                _passenger.wType = PASSENGER_TYPE.AIRTICKET;
                _passenger.wChangeOrderCount = PassengerInfo.GetPassengerDetailsResult.wChangeOrderCount;
            }
            else if (BookingType == BookingType.HELI) {
                _passenger.wType = PASSENGER_TYPE.HELI;
                _passenger.wChangeOrderCount = PassengerInfo.GetPassengerDetailsResult.wChangeOrderCount;
                _passenger.wTakeOffDt = wDepartDt;
                _passenger.wTakeOffDtStr = wDepartDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME);
                _passenger.wRouteRid = HeliRouteRid == 0 ? -1 : HeliRouteRid;// PassengerInfoModel.GetPassengerDetailsResult.wRouteRid.Equals(0) ? -1 : PassengerInfoModel.GetPassengerDetailsResult.wRouteRid;
            }
            else if (BookingType == BookingType.FERRY) {
                _passenger.wType = PASSENGER_TYPE.FERRY;
            }
            else if (BookingType == BookingType.VISA) {
                _passenger.wType = PASSENGER_TYPE.VISA;
            }
            else if (BookingType == BookingType.PRIVATEPLANE) {
                _passenger.wType = PASSENGER_TYPE.PRIVATE_PLANE;
            }
            else if (BookingType == BookingType.HOTEL) {
                _passenger.wType = PASSENGER_TYPE.HOTEL;
            }
            else if (BookingType == BookingType.TRAVEL_PACKAGE) {
                _passenger.wType = PASSENGER_TYPE.TRAVEL_PACKAGE;
            }
            else if (BookingType == BookingType.GOLFCOURSE) {
                _passenger.wType = PASSENGER_TYPE.GOLFCOURSE;
            }

            return _passenger;
        }

        private List<SetPassengerTravelDocResult> SetPassengerTravelDocResult(int pPassengerRid, int pSeqNo, ref string pPersonTravelDocIDNos, ref string pPersonTravelDocTypes) {
            var _travelDocLst = new List<SetPassengerTravelDocResult>();

            if (PersonTravelDocLst != null) {
                var _personTravelDocIDNumbersLst = new List<string>();
                var _personTravelDocTypesLst = new List<string>();

                foreach (var item in PersonTravelDocLst.Where(item => item.IsSelected == "Y")) {
                    var _doc = new SetPassengerTravelDocResult();
                    _doc.RowID = 0;
                    _doc.wPassengerDetailsRid = pPassengerRid;
                    _doc.wPersonTravelDocRid = item.RowID;
                    _doc.wUpdBy = LoginInfo.wUserRid.ToString();
                    _doc.wUpdDt = RollsMary.Share.Utils.Now;
                    _doc.wSeqNo = pSeqNo;
                    _travelDocLst.Add(_doc);

                    if (!string.IsNullOrWhiteSpace(item.wIDNo))
                        _personTravelDocIDNumbersLst.Add(item.wIDNo);

                    if (!string.IsNullOrWhiteSpace(item.wIDType)) {
                        var _q = SysInfo.mCRMDBLookup.FirstOrDefault(q => q.wType == "ID_TYPE" && q.wCode == item.wIDType);
                        if (_q != null)
                            _personTravelDocTypesLst.Add(_q.wTitle);
                    }
                }

                pPersonTravelDocIDNos = string.Join(",", _personTravelDocIDNumbersLst);
                pPersonTravelDocTypes = string.Join(",", _personTravelDocTypesLst);
            }
            else {
                pPersonTravelDocIDNos = string.Empty;
                pPersonTravelDocTypes = string.Empty;
            }

            return _travelDocLst.Count > 0 ? _travelDocLst : null;
        }

        #endregion

        #region PRIVATE FUNCTIONS
        private void UpdatePassengerStatus() {
            if (!string.IsNullOrEmpty(PassengerBookingStatus)) {
                /*------- Status Management Comman Code Started ----*/
                BookingType bookingType = BookingType.NONE;
                Enum.TryParse(ParamIn.bMsg, out bookingType);
                switch (bookingType) {
                    case BookingType.AIRTICKET:
                    case BookingType.PRIVATEPLANE:
                    case BookingType.CHECKINSERVICE:
                    case BookingType.HELI:
                    case BookingType.PICKUPSERVICE:
                        ParentBookingType = bookingType;
                        break;
                    default:
                        break;
                }

                TypeOfBooking = BookingType.PASSENGER;
                BookingStatus = PassengerBookingStatus;
                if (ParentBookingType == BookingType.VISA || ParentBookingType == BookingType.PICKUPSERVICE)
                    IsChangeOrderVisible = false;
                UpdateActionBarStausButtonHandler();
                /*------- Status Management Comman Code Ended ----*/
            }

            if ((ParentBookingType == BookingType.AIRTICKET || ParentBookingType == BookingType.HELI) && BookingStatus == "C") {
                Set_CommandEnable(CommandLst.Ext4Command, false);
            }
        }

        private async void SetPersonData(long pPersonRid) {
            if (pPersonRid > 0) {
                PersonResult = PersonLst.FirstOrDefault(item => item.RowID == pPersonRid);
                //2024-09-16 Osborn add, BookingType.GOLFCOURSE
                if (BookingType == BookingType.HOTEL || BookingType == BookingType.GOLFCOURSE)
                    this.LoadCasinoLstCallback(await LoadCasinoLst(pPersonRid));

                SelectedPerson = PersonOptionLst.FirstOrDefault(item => item.KeyID == pPersonRid);

                LoadPersonTravelDocData();

            }
        }

        private void SetPassengerBookingStatusText() {
            if (!string.IsNullOrWhiteSpace(PassengerBookingStatus)) {
                if (PassengerBookingStatus == "A" || PassengerBookingStatus == "T") {
                    var _status = __commonStatusLst.FirstOrDefault(x => x.Key == PassengerBookingStatus);
                    if (_status != null)
                        PassengerBookingStatusText = _status.Title;

                }
                else {
                    if ((PassengerBookingStatus == "CL" ||
                         PassengerBookingStatus == "UQ" ||
                         PassengerBookingStatus == "RF")
                            &&
                        (BookingType == BookingType.FERRY ||
                         BookingType == BookingType.PRIVATEPLANE ||
                         BookingType == BookingType.CHECKINSERVICE ||
                         BookingType == BookingType.HOTEL ||
                         BookingType == BookingType.PICKUPSERVICE ||
                         BookingType == BookingType.TOURGUIDE ||
                         BookingType == BookingType.TRAVEL_PACKAGE)
                    ) {
                        var _status = __passengerStatusLst.FirstOrDefault(x => x.Key == "CL");
                        if (_status != null)
                            PassengerBookingStatusText = _status.Title;

                    }
                    else if ((PassengerBookingStatus == "CL" ||
                              PassengerBookingStatus == "UQ")
                                  &&
                              (BookingType == BookingType.VISA ||
                               BookingType == BookingType.HELI ||
                               BookingType == BookingType.AIRTICKET)
                  ) {
                        var _status = __passengerStatusLst.FirstOrDefault(x => x.Key == "CL");
                        if (_status != null)
                            PassengerBookingStatusText = _status.Title;

                    }
                    else {
                        var _status = __passengerStatusLst.FirstOrDefault(x => x.Key == PassengerBookingStatus);
                        if (_status != null)
                            PassengerBookingStatusText = _status.Title;
                    }
                }
            }
        }

        private void UpdateCancelReasonAndCancelDate() {
            if (PassengerBookingStatus == "CL" || PassengerBookingStatus == "RF") {
                UcDebitDateVM.wCancelDate = PassengerInfo.GetPassengerDetailsResult.wCancelDt.GetValueOrDefault(DateTime.Now.Date);
                UcDebitDateVM.wCancelDebitDate = PassengerInfo.GetPassengerDetailsResult.wCancelDebitDt.GetValueOrDefault(DateTime.Now.Date);
                UcDebitDateVM.wCancelReason = PassengerInfo.GetPassengerDetailsResult.wCancelReasonCd;
                UcDebitDateVM.wOtherReason = PassengerInfo.GetPassengerDetailsResult.wOtherReason;
                UcDebitDateVM.IsCancelVisible = true;
                UcDebitDateVM.IsCancelDebitVisible = this.BookingStatus == "RF";
            }
        }

        private async Task ResetPassengerInfo() {
            if (PassengerInfoLst?.LastOrDefault() != null) {
                IsReset = true;
                PassengerInfo = (UcPassengerInfoModel)RollsMary.Share.Utils.CloneObject(PassengerInfoLst.LastOrDefault());
                LoadPerson(UCAgentVM.AgentData.wAgentCodeIn);

                BookingType = PassengerInfo.BookingType;
                UcDebitDateVM.wDebitDate = PassengerInfo.wDebitDt;
                UcDebitDateVM.wExpenseDateTime = PassengerInfo.wExpDt;

                if (PassengerInfo.PassengerBookingStatus == "CO" || PassengerInfo.PassengerBookingStatus == "WT") {
                    BookingStatus = "C";
                    ParentBookingStatus = "C";
                    PassengerBookingStatus = "C";
                }
                else {
                    BookingStatus = PassengerInfo.PassengerBookingStatus;
                    ParentBookingStatus = PassengerInfo.BookingStatus;
                    PassengerBookingStatus = PassengerInfo.PassengerBookingStatus;
                }

                IsChangeOrder = false;
                IsChangeOrderVisible = !PassengerInfo.IsCharteredFlight;
                IsRefundVisible = false;

                UcDebitDateVM.Status = PassengerBookingStatus;

                switch (BookingType) {
                    case BookingType.AIRTICKET:
                        BookingFlightTypeName = PassengerInfo.BookingFlightTypeName;
                        // UcRouteDtlVM.IsVisibileAddFlightBtn = BookingFlightTypeName == BookingFlightType.MULTI.ToString();
                        Currency = PassengerInfo.Currency;

                        if (PassengerInfo.IsPassengerType)
                            UpdateAirTicketRouteLst(await Task.Run(() => this.LoadAirTicketRouteLst()));
                        else if (PassengerInfo.UcAirTicketRouteModelList != null) {
                            //小单航线修改会影响到大单航线，因为传过来的是大单航线的引用
                            //此处Copy一个副本到小单
                            PassengerInfo.UcAirTicketRouteModelList = PassengerInfo.UcAirTicketRouteModelList.Select(x => {
                                var item = new UcAirTicketRouteModel();
                                RollsMary.Share.Utils.CopyClassProperties(x, ref item);
                                //小单的wTypeRid需要跟Passenger的一致（因为传过来的值是大单数据，它跟的是大单的wTypeRid）
                                item.wTypeRid = PassengerInfo.wPassengerSeqNo;
                                //此标志为小单的航线资料
                                item.wType = BookingType.PASSENGER.ToString();
                                item.IsWtAndExpiryDtVisible = PassengerBookingStatus != "P" ? true : false;
                                item.IsWtAndExpiryDtEnable = false;//退款和改单，就不能再修改待飞
                                item.IsExpiryDtVisible = item.wIsWaiting == 'Y' ? true : false;
                                return item;
                            }).ToList();

                            UcRouteDtlVM.AirRouteLst = new ObservableCollection<UcAirTicketRouteModel>(PassengerInfo.UcAirTicketRouteModelList.OrderBy(x => x.wLine));
                        }
                        UpdateOldAirTicketRouteLst(this.LoadAirTicketRouteLst());

                        break;

                    case BookingType.HELI:
                        HeliRouteRid = -1;
                        wDepartDt = PassengerInfo.GetPassengerDetailsResult.wTakeOffDt;
                        await LoadBookingHeli(PassengerInfo.GetPassengerDetailsResult.wPersonRid);
                        IsHeliDtlEnable = false;
                        IsVisaPassenger = false;
                        IsNewCheckInServiceRecord = true;
                        IsHeliPassenger = true;
                        IsRefundVisible = !PassengerInfo.IsCharteredFlight;
                        break;
                }
            }
        }

        private void AddTravelDocImage(GetPersonTravelDocListResult pTravelDoc) {
            if (pTravelDoc != null && __tempPersonTravelDocLst?.Length > 0) {
                foreach (var item in __tempPersonTravelDocLst.Where(item => item.RowID == pTravelDoc.RowID)) {
                    if (item.wDocExtension != null) {
                        string _extension = item.wDocExtension.IsNull(string.Empty).ToLower();

                        try {
                            BitmapImage _img = null;
                            Image _imgFile = null;
                            int _imgHeight = 0;
                            int _imgWidth = 0;

                            //null值判断
                            if (_extension.Equals("pdf")) {
                                _imgFile = new Image {
                                    Source = new BitmapImage(
                                    new Uri("pack://application:,,,/RollsMary.Share;Component/Resources/Images/FileFormatPdf.png"))
                                };
                                _img = _imgFile.Source as BitmapImage;
                                _imgHeight = 80;
                                _imgWidth = 80;
                            }
                            else if (_extension.Equals("doc") || _extension.Equals("docx")) {
                                _imgFile = new Image {
                                    Source = new BitmapImage(
                                   new Uri(
                                   "pack://application:,,,/RollsMary.Share;Component/Resources/Images/FileFormatDoc.png"))
                                };
                                _img = _imgFile.Source as BitmapImage;
                                _imgHeight = 80;
                                _imgWidth = 80;
                            }
                            else {
                                var __fileData = item.wFileData.ToArray();
                                MemoryStream ms = new MemoryStream(__fileData);
                                ms.Seek(0, SeekOrigin.Begin);
                                _img = new BitmapImage();
                                _img.BeginInit();
                                _img.StreamSource = ms;
                                _img.EndInit();
                                _imgHeight = 150;
                                _imgWidth = 300;
                            }
                            //if (!SelectedImageList.Any(x => x.Id == pDocument.RowID))
                            TravelDocImageLst.Add(new ImageModel(item.RowID, _imgWidth, _imgHeight, _img, item));
                        }
                        catch (Exception ex) {
                            ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "LoadImage ", ParamIn.bActionType.ToString(), ex.Message));
                        }
                    }
                }
            }
        }

        private void LockUnLockFields() {
            IsPassengerDtlEnable = true;
            IsAirTicketAmountEnable = true;
            IsAirTicketNoEnable = true;
            UcRouteDtlVM.IsEnableAirRoute = false;
            UcRouteDtlVM.IsVisibileAddFlightBtn = false;
            UcRouteDtlVM.IsEnableAirTravelClass = true;

            switch (PassengerBookingStatus) {
                case "P":
                    IsAirTicketAmountEnable = true;
                    IsAirTicketNoEnable = true;
                    UcRouteDtlVM.IsEnableAirRoute = false;
                    UcRouteDtlVM.IsEnableAirTravelClass = true;
                    IsVisaAmountEnable = true;
                    break;

                case "C":
                    IsPassengerDtlEnable = false;
                    IsAirTicketAmountEnable = false;
                    IsAirTicketNoEnable = true;
                    IsChangeOrder = false;
                    IsHeliDtlEnable = false;
                    UcRouteDtlVM.IsEnableAirRoute = false;
                    if (PassengerInfo.BookingType == BookingType.AIRTICKET)
                        UcRouteDtlVM.IsEnableAirTravelClass = false;
                    else
                        UcRouteDtlVM.IsEnableAirTravelClass = true;

                    if (PassengerInfo.BookingType == BookingType.VISA)
                        IsVisaAmountEnable = false;
                    break;

                case "RF":
                case "CL":
                case "UQ":
                case "T":
                    IsPassengerDtlEnable = false;
                    IsAirTicketAmountEnable = false;
                    IsAirTicketNoEnable = true;
                    IsChangeOrder = false;
                    IsHeliDtlEnable = false;
                    UcRouteDtlVM.IsEnableAirRoute = false;
                    UcRouteDtlVM.IsEnableAirTravelClass = false;
                    UcDebitDateVM.IsCancelReasonEnable = true;
                    UcDebitDateVM.IsCancelVisible = true;

                    if (PassengerInfo.BookingType == BookingType.VISA)
                        IsVisaAmountEnable = false;
                    break;

                case "CO":
                    IsHeliDtlEnable = true;
                    IsPassengerDtlEnable = false;
                    IsAirTicketAmountEnable = false;
                    IsAirTicketNoEnable = true;
                    UcRouteDtlVM.IsEnableAirRoute = true;
                    UcRouteDtlVM.IsVisibileAddFlightBtn = BookingFlightTypeName == BookingFlightType.MULTI.ToString();
                    if (PassengerInfo.BookingType == BookingType.AIRTICKET)
                        UcRouteDtlVM.IsEnableAirTravelClass = true;

                    if (PassengerInfo.BookingType == BookingType.VISA)
                        IsVisaAmountEnable = false;
                    break;
            }

            if (BookingType == BookingType.AIRTICKET || BookingType == BookingType.HELI) {
                if (PassengerInfo.GetPassengerDetailsResult.wChangeOrderCount > 0) {
                    IsChangeOrder = true;
                }
            }
        }
        #endregion

        #region Command Method
        private void AddPerson() {
            var _param = new ModelBase() {
                bAgentCodeIn = UCAgentVM.AgentData?.wAgentCodeIn,// PassengerInfo.ReqAgentCodeIn.ToString(),
                bPageActionType = "UcPassengerInfoView",
                bActionType = ActionType.INSERT,
                bFunctionCd = ViewModelCode.PERSONDTL
            };

            CreatePopup("CRM.Master.dll", "CRM.Master.View.PersonDtlView", "PersonDtlView", _param, true, ActionType.INSERT, true, false);

            var _selectedTravelDocIdForEditClient = PersonTravelDocLst.Where(x => x.IsSelected == "Y").Select(x => x.RowID).ToList();

            long _oldPersonRid = PersonRid;
            LoadPerson(PassengerInfo.ReqAgentCodeIn.ToString());
            PersonRid = _oldPersonRid;

            if (PersonOptionLst != null && PersonOptionLst.Count(x => x.KeyID == PersonRid) == 0) {
                PersonRid = -1;
                PersonTravelDocLst = new ObservableCollection<GetPersonTravelDocListResult>();
            }

            PersonTravelDocLst.Foreach(x => x.IsSelected = "N");

            if (_selectedTravelDocIdForEditClient.Count > 0 && PersonTravelDocLst.Count > 0) {
                foreach (var item in PersonTravelDocLst) {
                    if (_selectedTravelDocIdForEditClient.Contains(item.RowID)) {
                        item.IsSelected = "Y";
                    }
                }
            }

            if (IsMultiTravelDoc && PersonTravelDocLst.Count(x => x.IsSelected == "Y") > 1)
                IsAllTravelDocSelected = PersonTravelDocLst.Count(x => x.IsSelected == "Y") == PersonTravelDocLst.Count ? "Y" : "N";
        }

        private void EditPerson() {
            var _rt = new GetPersonAuthRt() {
                pAgentCodeIn = PassengerInfo.ReqAgentCodeIn.ToString(),
                pAgentCode = "",
                pCName = PersonResult?.wCName,
                pRole = "",
                pStatus = ' ',
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = __repository.GetPersonAuth(_rt);

            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                var _personAuth = new GetPersonAuth_BookingResult();
                if (PersonResult != null)
                    _personAuth = _rp.wLst.FirstOrDefault(ls => ls.RowID == PersonResult.RowID);

                var _param = new ModelBase() {
                    bData = _personAuth,
                    bActionType = ActionType.UPDATE,
                    bFunctionCd = ViewModelCode.PERSONDTL
                };

                var _selectedTravelDocIdForEditClient = PersonTravelDocLst.Where(x => x.IsSelected == "Y").Select(x => x.RowID).ToList();

                CreatePopup("CRM.Master.dll", "CRM.Master.View.PersonDtlView", "PersonDtlView", _param, true, ActionType.UPDATE);

                long _oldPersonRid = PersonRid;
                LoadPerson(PassengerInfo.ReqAgentCodeIn.ToString());
                PersonRid = _oldPersonRid;

                if (PersonOptionLst != null && PersonOptionLst.Count(x => x.KeyID == PersonRid) == 0) {
                    PersonRid = -1;
                    PersonTravelDocLst = new ObservableCollection<GetPersonTravelDocListResult>();
                }

                PersonTravelDocLst.Foreach(x => x.IsSelected = "N");

                if (_selectedTravelDocIdForEditClient.Count > 0 && PersonTravelDocLst.Count > 0) {
                    foreach (var item in PersonTravelDocLst) {
                        if (_selectedTravelDocIdForEditClient.Contains(item.RowID)) {
                            item.IsSelected = "Y";
                        }
                    }
                }

                if (IsMultiTravelDoc && PersonTravelDocLst.Count(x => x.IsSelected == "Y") > 1)
                    IsAllTravelDocSelected = PersonTravelDocLst.Count(x => x.IsSelected == "Y") == PersonTravelDocLst.Count ? "Y" : "N";

                SelectedPerson = PersonOptionLst.FirstOrDefault(item => item.KeyID == PersonRid);
                this.PersonResult.wCName = SelectedPerson?.Title;
            }
        }

        private void AddPersonTravelDoc() {
            if (PersonRid <= 0) {
                ShowMessage(DialogType.Caution, "Please select client name.");
            }
            else {
                var _result = new GetPersonTravelDocListResult();
                if (PersonResult != null) {
                    _result.wCName = PersonResult.wCName;
                    _result.wEName = PersonResult.wEName;
                    _result.wPersonRID = PersonResult.RowID;
                    _result.wAgentCodeIn = PersonResult.wAgentCodeIn;
                }
                var _param = new ModelBase() {
                    bData = _result,
                    bActionType = ActionType.INSERT,
                    bFunctionCd = ViewModelCode.PERSONTRAVELDOCDTL
                };
                CreatePopup(typeof(PersonTravelDocDtlView), "PersonTravelDocDtlView", _param, true, ActionType.UPDATE);
            }
        }

        private void EditPersonTravelDoc(GetPersonTravelDocListResult pResult) {
            var _param = new ModelBase() {
                bData = pResult,
                bActionType = ActionType.UPDATE,
                bFunctionCd = ViewModelCode.PERSONTRAVELDOCDTL
            };
            CreatePopup(typeof(PersonTravelDocDtlView), "PersonTravelDocDtlView", _param, true, ActionType.UPDATE);
        }

        private void SelectTravelDoc(GetPersonTravelDocListResult _result) {
            if (_result != null) {
                // 除了機票、流動登機、機場服務，其他預訂只能選擇一個證件
                if (BookingType != BookingType.CHECKINSERVICE && BookingType != BookingType.AIRTICKET && BookingType != BookingType.PICKUPSERVICE) {
                    // 如果選擇了一個新證件，就要把原來選擇的證件T掉
                    if (_result.IsSelected == "Y")
                        PersonTravelDocLst.Where(x => x.RowID != _result.RowID).Foreach(item => item.IsSelected = "N");
                }

                this.SetTravelDocImage();

                IsAllTravelDocSelected = PersonTravelDocLst.Count(x => x.IsSelected == "Y") == PersonTravelDocLst.Count ? "Y" : "N";
            }
        }

        private void SelectAllTravelDoc() {
            if ((BookingType == BookingType.HELI && PersonTravelDocLst.Count == 1) || (BookingType != BookingType.HELI)) {
                PersonTravelDocLst.Foreach(x => x.IsSelected = IsAllTravelDocSelected);
            }
            else if (BookingType == BookingType.HELI && PersonTravelDocLst.Count > 1) {
                IsAllTravelDocSelected = "N";
            }

            this.SetTravelDocImage();
        }

        private void SetTravelDocImage() {
            // 清空所有證件照，然後重新添加選中的證件照
            TravelDocImageLst.Clear();
            foreach (var item in PersonTravelDocLst.Where(item => item.IsSelected == "Y"))
                AddTravelDocImage(item);
        }

        private void ShowTravelDocImage(ImageModel pImage) {
            ExportFileType exportFileType;
            switch (pImage.Document.wDocExt) {
                case "pdf":
                    exportFileType = ExportFileType.PDF;
                    break;

                case "doc":
                    exportFileType = ExportFileType.DOC;
                    break;

                case "docx":
                    exportFileType = ExportFileType.DOCX;
                    break;

                default:
                    exportFileType = ExportFileType.OTHER;
                    break;
            }

            Open_Files(pImage.Document.wFileData.ToArray(), string.Empty, exportFileType);
        }
        #endregion

        #region VALIDATE OR COMPARE
        private void KeepOldValues() {
            OldPassengerInfo = (UcPassengerInfoModel)RollsMary.Share.Utils.CloneObject(PassengerInfo);
            OldPassengerInfo.GetPassengerDetailsResult = (GetPassengerByBookingRidResult)RollsMary.Share.Utils.CloneObject(PassengerInfo.GetPassengerDetailsResult);
            OldPassengerInfo.GetPassengerDetailsResult.wPersonRid = PersonRid;
            if (BookingType == BookingType.PICKUPSERVICE || BookingType == BookingType.CHECKINSERVICE)
                OldPassengerInfo.GetPassengerDetailsResult.wClientTicketNo = AirTicketNo;

            if (PassengerDtl != null) {
                OldPassengerInfo.GetPassengerDetailsResult.wClientTicketNo = AirTicketNo;
                OldPassengerInfo.GetPassengerDetailsResult.wDepartFlightNo = PassengerDtl.wDepartFlightNo;
                OldPassengerInfo.GetPassengerDetailsResult.wDestination = PassengerDtl.wArrivalTerminal;
                OldPassengerInfo.GetPassengerDetailsResult.wArrivalTime = wDepartDt;
            }
            OldPassengerInfo.GetPassengerDetailsResult.wPassengerBookingStatus = PassengerBookingStatus;
        }

        private bool IsBookingValid() {
            if (BookingType == BookingType.VISA && !this.IsBookingVisaValid())
                return false;

            if (BookingType == BookingType.AIRTICKET && !this.IsBookingAirTicketValid())
                return false;

            if ((PassengerBookingStatus == "CL" || PassengerBookingStatus == "RF") && string.IsNullOrWhiteSpace(UcDebitDateVM.wCancelReason)) {
                if (BookingType != BookingType.PRIVATEPLANE &&
                    BookingType != BookingType.TOURGUIDE) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wClientInfo, " " + Lang.wCancelReason)));
                    return false;
                }
            }
            else if ((PersonTravelDocLst?.Count(x => x.IsSelected == "Y") < 1) && BookingType != BookingType.HOTEL) {
                ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.msg_SelectTravelDoc)));
                return false;
            }

            if (string.IsNullOrWhiteSpace(UCAgentVM.wAgentCodeIn)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wClientInfo, " " + Lang.wAgentCodeIn)));
                return false;
            }

            if (BookingType == BookingType.HELI) {
                if (!IsChangeOrder && PassengerInfo.GetPassengerDetailsResult.wChangeOrderCount <= 0 && (PassengerBookingStatus == null || (!(PassengerBookingStatus.ToLower().Equals("co")))) && UnitPrice == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.msgUpdatePriceCostOnSettingPageFirst));
                    return false;
                }
            }

            return true;
        }

        private bool IsBookingAirTicketValid() {
            if (string.IsNullOrWhiteSpace(PassengerInfo.GetPassengerDetailsResult.wClientTicketNo)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wClientInfo, " " + Lang.wTicketNo)));
                return false;
            }
            else if ((PassengerInfo.GetPassengerDetailsResult.wAmount.GetValueOrDefault(-1) < 0)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wClientInfo, " " + Lang.wPrice)));
                return false;
            }
            else if (PassengerInfo.GetPassengerDetailsResult.wCost < 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wClientInfo, " " + Lang.wCost)));
                return false;
            }

            if (UcRouteDtlVM.AirRouteLst?.Count > 0) {
                for (int i = 0; i < UcRouteDtlVM.AirRouteLst.Count; i++) {
                    //出發機場
                    if (UcRouteDtlVM.AirRouteLst[i].SelectedDepartureAirport == null) {
                        if (!string.IsNullOrWhiteSpace(UcRouteDtlVM.AirRouteLst[i].DepartureAirportName) && __airportLst != null && __airportLst.Count > 0) {
                            if (__airportLst.Where(obj => obj.Title == UcRouteDtlVM.AirRouteLst[i].DepartureAirportName).ToList().Count == 0) {
                                UcRouteDtlVM.AirRouteLst[i].DepartureAirportName = string.Empty;
                                ShowMessage(DialogType.Warning, Lang.msgDepartureAirportError);
                                return false;
                            }
                            else {
                                UcRouteDtlVM.AirRouteLst[i].SelectedDepartureAirport = __airportLst.Where(dl => dl.Title == UcRouteDtlVM.AirRouteLst[i].DepartureAirportName).FirstOrDefault();
                            }
                        }
                        else if (!string.IsNullOrWhiteSpace(UcRouteDtlVM.AirRouteLst[i].DepartureAirportName) && (__airportLst == null || __airportLst.Count == 0)) {
                            UcRouteDtlVM.AirRouteLst[i].DepartureAirportName = string.Empty;
                            ShowMessage(DialogType.Warning, Lang.msgDepartureAirportError);
                            return false;
                        }
                    }
                    //抵達機場
                    if (UcRouteDtlVM.AirRouteLst[i].SelectedArrivalAirport == null) {
                        if (!string.IsNullOrWhiteSpace(UcRouteDtlVM.AirRouteLst[i].ArrivalAirportName) && __airportLst != null && __airportLst.Count > 0) {
                            if (__airportLst.Where(obj => obj.Title == UcRouteDtlVM.AirRouteLst[i].ArrivalAirportName).ToList().Count == 0) {
                                UcRouteDtlVM.AirRouteLst[i].ArrivalAirportName = string.Empty;
                                ShowMessage(DialogType.Warning, Lang.msgArrivalAirportError);
                                return false;
                            }
                            else {
                                UcRouteDtlVM.AirRouteLst[i].SelectedArrivalAirport = __airportLst.Where(dl => dl.Title == UcRouteDtlVM.AirRouteLst[i].ArrivalAirportName).FirstOrDefault();
                            }
                        }
                        else if (!string.IsNullOrWhiteSpace(UcRouteDtlVM.AirRouteLst[i].ArrivalAirportName) && (__airportLst == null || __airportLst.Count == 0)) {
                            UcRouteDtlVM.AirRouteLst[i].ArrivalAirportName = string.Empty;
                            ShowMessage(DialogType.Warning, Lang.msgArrivalAirportError);
                            return false;
                        }
                    }
                    //航機
                    if (UcRouteDtlVM.AirRouteLst[i].SelectedAirline == null) {
                        if (!string.IsNullOrWhiteSpace(UcRouteDtlVM.AirRouteLst[i].AirlineName) && __airLineLst != null && __airLineLst.Count > 0) {
                            if (__airLineLst.Where(obj => obj.Title == UcRouteDtlVM.AirRouteLst[i].AirlineName).ToList().Count == 0) {
                                UcRouteDtlVM.AirRouteLst[i].AirlineName = string.Empty;
                                ShowMessage(DialogType.Warning, Lang.msgAirlineError);
                                return false;
                            }
                            else {
                                UcRouteDtlVM.AirRouteLst[i].SelectedAirline = __airLineLst.Where(dl => dl.Title == UcRouteDtlVM.AirRouteLst[i].AirlineName).FirstOrDefault();
                            }
                        }
                        else if (!string.IsNullOrWhiteSpace(UcRouteDtlVM.AirRouteLst[i].AirlineName) && (__airLineLst == null || __airLineLst.Count == 0)) {
                            UcRouteDtlVM.AirRouteLst[i].AirlineName = string.Empty;
                            ShowMessage(DialogType.Warning, Lang.msgAirlineError);
                            return false;
                        }
                    }

                }
            }

            return true;
        }

        private bool IsBookingVisaValid() {
            if (string.IsNullOrWhiteSpace(PassengerInfo.GetPassengerDetailsResult.wApplicationType)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wClientInfo, " " + Lang.wApplicationType)));
                return false;
            }
            else if (string.IsNullOrWhiteSpace(PassengerInfo.GetPassengerDetailsResult.wApplicationStatus)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.msgStatusError));
                return false;
            }
            else if ((PassengerInfo.GetPassengerDetailsResult.wAmount.GetValueOrDefault(-1)) < 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wClientInfo, " " + Lang.wAmount)));
                return false;
            }
            else if (PassengerInfo.GetPassengerDetailsResult.wCost < 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wClientInfo, " " + Lang.wCost)));
                return false;
            }

            return true;
        }

        private bool CheckAirTicket() {
            if (OldPassengerInfo.GetPassengerDetailsResult.wCost != PassengerInfo.GetPassengerDetailsResult.wCost)
                return true;
            else if (OldPassengerInfo.GetPassengerDetailsResult.wAmount != PassengerInfo.GetPassengerDetailsResult.wAmount)
                return true;
            if (OldPassengerInfo.GetPassengerDetailsResult.wClientTicketNo != PassengerInfo.GetPassengerDetailsResult.wClientTicketNo)
                return true;
            else if (OldPassengerInfo.GetPassengerDetailsResult.WOrderNo != PassengerInfo.GetPassengerDetailsResult.WOrderNo)
                return true;
            return false;
        }

        private bool CheckChanges() {
            //check Room Booking Details
            if (BookingType == BookingType.CHECKINSERVICE || BookingType == BookingType.PICKUPSERVICE) {
                if (CheckCheckIn())
                    return true;
            }

            //check AirTicket Details
            if (BookingType == BookingType.AIRTICKET) {
                if (CheckAirTicket()) {
                    return true;
                }
                else if (ComparePassengerRouteChanges()) {
                    return true;
                }
            }

            // Check Check in service
            if (BookingType == BookingType.HOTEL) {
                if (CheckRoomBooking())
                    return true;
            }
            // Check Visa
            if (BookingType == BookingType.HOTEL) {
                if (CheckVisa())
                    return true;
            }
            // check Common Details
            if (CheckCommon())
                return true;

            // check Travel doc Details
            if (!CheckTravelDocSelection())
                return true;
            return false;
        }

        private bool CheckCheckIn() {
            if (OldPassengerInfo.GetPassengerDetailsResult.wClientTicketNo != AirTicketNo)
                return true;
            if (OldPassengerInfo.GetPassengerDetailsResult.wArrivalTime != wDepartDt)
                return true;
            if (PassengerDtl != null && OldPassengerInfo.GetPassengerDetailsResult.wDepartFlightNo != PassengerDtl.wDepartFlightNo)
                return true;
            if (PassengerDtl != null && OldPassengerInfo.GetPassengerDetailsResult.wDestination != PassengerDtl.wArrivalTerminal)
                return true;

            return false;
        }

        private bool CheckCommon() {
            if (OldPassengerInfo.GetPassengerDetailsResult.wRemark != PassengerInfo.GetPassengerDetailsResult.wRemark)
                return true;
            else if (OldPassengerInfo.GetPassengerDetailsResult.wPersonRid != PersonRid)
                return true;
            else if (!string.IsNullOrEmpty(PassengerBookingStatus) && OldPassengerInfo.GetPassengerDetailsResult.wPassengerBookingStatus != PassengerBookingStatus)
                return true;
            return false;
        }

        private bool CheckHeli() {
            if (wDepartDt != PassengerInfo.GetPassengerDetailsResult.wTakeOffDt ||
                UnitPrice != PassengerInfo.wTicketPrice ||
                HeliRouteRid != (PassengerInfo.GetPassengerDetailsResult.wRouteRid.Equals(0) ? -1 : PassengerInfo.GetPassengerDetailsResult.wRouteRid)) {
                return true;
            }
            return false;
        }

        private void CheckPassengerRouteChanges() {
            if (__passengerRouteLst == null)
                __passengerRouteLst = new List<GetAirTicketRouteLstResult>();
            bool _isChanged = false;
            if (__passengerRouteLst != null && UcRouteDtlVM.AirRouteLst != null) {
                if (__passengerRouteLst.Count != UcRouteDtlVM.AirRouteLst.Count) {
                    _isChanged = true;
                }
                else {
                    foreach (UcAirTicketRouteModel item in UcRouteDtlVM.AirRouteLst) {
                        GetAirTicketRouteLstResult airTicketRoute = __passengerRouteLst.Find(x => x.wLine == item.wLine);
                        if (airTicketRoute != null) {
                            if (airTicketRoute.wAirline != item.wAirline) {
                                _isChanged = true;
                                break;
                            }
                            else if (airTicketRoute.wArrivalAirportRid != item.wArrivalAirportRid) {
                                _isChanged = true;
                                break;
                            }
                            else if (airTicketRoute.wArrivalDt != item.wArrivalDt) {
                                _isChanged = true;
                                break;
                            }
                            else if (airTicketRoute.wTakeOffDt != item.wTakeOffDt) {
                                _isChanged = true;
                                break;
                            }
                            else if (airTicketRoute.wClassCd != item.wClassCd) {
                                _isChanged = true;
                                break;
                            }
                            else if (airTicketRoute.wDepartFlightNo != item.wDepartFlightNo) {
                                _isChanged = true;
                                break;
                            }
                            else if (airTicketRoute.wDepartureAirportRid != item.wDepartureAirportRid) {
                                _isChanged = true;
                                break;
                            }
                            else if (airTicketRoute.wDepartureTerminal != item.wDepartureTerminal) {
                                _isChanged = true;
                                break;
                            }
                            else if (airTicketRoute.wArrivalTerminal != item.wArrivalTerminal) {
                                _isChanged = true;
                                break;
                            }
                            else if (airTicketRoute.wFlightType != item.wFlightType) {
                                _isChanged = true;
                                break;
                            }
                            else if (airTicketRoute.wIsReturn != item.wIsReturn) {
                                _isChanged = true;
                                break;
                            }
                            else if (airTicketRoute.wPNRNo != item.wPNRNo) {
                                _isChanged = true;
                                break;
                            }
                            else if ((airTicketRoute.wTakeOffDt > DateTime.MinValue || item.wTakeOffDt > DateTime.MinValue) && airTicketRoute.wTakeOffDt != item.wTakeOffDt) {
                                _isChanged = true;
                                break;
                            }
                            else if ((airTicketRoute.wArrivalDt > DateTime.MinValue || item.wArrivalDt > DateTime.MinValue) && airTicketRoute.wArrivalDt != item.wArrivalDt) {
                                _isChanged = true;
                                break;
                            }
                            else if (airTicketRoute.wIsReturn != item.wIsReturn) {
                                _isChanged = true;
                                break;
                            }
                        }
                    }
                }
                if (_isChanged) {
                    foreach (var _item in UcRouteDtlVM.AirRouteLst) {
                        _item.wType = BookingType.PASSENGER.ToString();// Asign wType As Passenger
                        _item.wTypeRid = PassengerInfo.GetPassengerDetailsResult.RowID;
                    }
                }
                else
                    UcRouteDtlVM.AirRouteLst.Clear();
            }
        }

        private bool CheckRoomBooking() {
            if (OldPassengerInfo.GetPassengerDetailsResult.wCasinoCardRid != PassengerInfo.GetPassengerDetailsResult.wCasinoCardRid)
                return true;
            return false;
        }

        private void CheckSelectedDocument() {
            OldSelectedTravelDocIdLst = new List<string>();
            if (PassengerInfo.SetPassengerTravelDocResult?.Count > 0) {
                if (PersonTravelDocLst?.Count > 0) {
                    PersonTravelDocLst.Foreach(item => item.IsSelected = "N");

                    foreach (var item in PassengerInfo.SetPassengerTravelDocResult) {
                        var _doc = PersonTravelDocLst.FirstOrDefault(x => x.RowID == item.wPersonTravelDocRid);
                        if (_doc != null) {
                            _doc.IsSelected = "Y";
                            OldSelectedTravelDocIdLst.Add(_doc.RowID.ToString());
                        }
                    }
                }
            }
            else if (SelectedTravelDocIdLst?.Count > 0) {
                OldSelectedTravelDocIdLst = new List<string>(SelectedTravelDocIdLst);
            }

            this.SetTravelDocImage();
        }

        private bool CheckTravelDocSelection() {
            if (PersonTravelDocLst != null && PersonTravelDocLst.Count > 0) {
                SelectedTravelDocIdLst = PersonTravelDocLst.Where(p => p.IsSelected == "Y").Select(p => p.RowID.ToString()).ToList();
                var firstNotSecond = OldSelectedTravelDocIdLst.Except(SelectedTravelDocIdLst).ToList();
                var secondNotFirst = SelectedTravelDocIdLst.Except(OldSelectedTravelDocIdLst).ToList();
                return !firstNotSecond.Any() && !secondNotFirst.Any();
            }
            return true;
        }

        private bool CheckVisa() {
            if (OldPassengerInfo.GetPassengerDetailsResult.wApplicationType != PassengerInfo.GetPassengerDetailsResult.wApplicationType)
                return true;
            if (OldPassengerInfo.GetPassengerDetailsResult.wApplicationStatus != PassengerInfo.GetPassengerDetailsResult.wApplicationStatus)
                return true;
            if (OldPassengerInfo.GetPassengerDetailsResult.wAmount != PassengerInfo.GetPassengerDetailsResult.wAmount)
                return true;
            return false;
        }

        private void ClearPassengerData() {
            PersonTravelDocLst = new ObservableCollection<GetPersonTravelDocListResult>();
            TravelDocImageLst = new ObservableCollection<ImageModel>();
            PersonRid = 0;
            //IsClientListEnable = true;
            IsNewCheckInServiceRecord = true;
            PassengerDtl = new GetPassengerDetailsByAirTicketNoResult();
            wDepartDt = DateTime.MinValue;
            UCAgentVM.AgentData = null;
            UCAgentVM.wAgentCode = string.Empty;
            UCAgentVM.wAgentCName = string.Empty;
            PersonOptionLst = new ObservableCollection<Option>();
        }

        private bool ComparePassengerRouteChanges() {
            bool _isChanged = false;
            if (__oldAirTicketRouteLst != null) {
                if (__oldAirTicketRouteLst.Count != UcRouteDtlVM.AirRouteLst.Count) {
                    _isChanged = true;
                }
                else {
                    foreach (UcAirTicketRouteModel item in UcRouteDtlVM.AirRouteLst) {
                        UcAirTicketRouteModel airTicketRoute = __oldAirTicketRouteLst.ToList().Find(x => x.wLine == item.wLine);
                        if (airTicketRoute != null) {
                            if (airTicketRoute.wAirline != item.wAirline) {
                                _isChanged = true;
                                break;
                            }
                            else if (airTicketRoute.wArrivalAirportRid != item.wArrivalAirportRid) {
                                _isChanged = true;
                                break;
                            }
                            else if (airTicketRoute.wArrivalDt != item.wArrivalDt) {
                                _isChanged = true;
                                break;
                            }
                            else if (airTicketRoute.wTakeOffDt != item.wTakeOffDt) {
                                _isChanged = true;
                                break;
                            }
                            else if (airTicketRoute.wClassCd != item.wClassCd) {
                                _isChanged = true;
                                break;
                            }
                            else if (airTicketRoute.wDepartFlightNo != item.wDepartFlightNo) {
                                _isChanged = true;
                                break;
                            }
                            else if (airTicketRoute.wDepartureAirportRid != item.wDepartureAirportRid) {
                                _isChanged = true;
                                break;
                            }
                            else if (airTicketRoute.wDepartureTerminal != item.wDepartureTerminal) {
                                _isChanged = true;
                                break;
                            }
                            else if (airTicketRoute.wArrivalTerminal != item.wArrivalTerminal) {
                                _isChanged = true;
                                break;
                            }
                            else if (airTicketRoute.wFlightType != item.wFlightType) {
                                _isChanged = true;
                                break;
                            }
                            else if (airTicketRoute.wIsReturn != item.wIsReturn) {
                                _isChanged = true;
                                break;
                            }
                            else if (airTicketRoute.wPNRNo != item.wPNRNo) {
                                _isChanged = true;
                                break;
                            }
                        }
                    }
                }
                return _isChanged;
            }
            return _isChanged;
        }
        #endregion
    }

    public class ImageModel {
        public long Id { get; }

        public int Height { get; }

        public int Width { get; }

        public BitmapImage ImageSource { get; }

        public GetPersonTravelDocListResult Document { get; }

        public ImageModel(long id, int width, int height, BitmapImage image, GetPersonTravelDocListResult document) {
            this.Id = id;
            this.ImageSource = image;
            this.Width = width;
            this.Height = height;
            this.Document = document;
        }
    }
}
