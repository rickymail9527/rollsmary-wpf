using CRM.Booking.BookingService;
using CRM.Booking.Model;
using CRM.Booking.Service;
using CRM.Booking.View;
using CRM.Share.Global.Constants;
using CRM.Share.Model;
using CRM.Share.ViewModel.UserControls;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.IO;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Media.Imaging;

namespace CRM.Booking.ViewModel.UserControls {

    internal class UcPassengerInfoViewModel : BookingBase {
        #region CLEANUP
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucAgentVM != null) {
                __ucAgentVM.Cleanup();
            }
            if (__uCDebitDateVM != null) {
                __uCDebitDateVM.Cleanup();
            }
            if (__oldAirTicketRoutesResultList != null) {
                __oldAirTicketRoutesResultList = null;
            }

            if (__ucRouteDetailsVM != null) {
                __ucRouteDetailsVM.Cleanup();
            }
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcPassengerInfoViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion CLEANUP

        #region PRIVATE VARIABLES
        private bool __isAddedAdditionalExpenses;
        private bool __isUpdate;
        private byte[] __fileData;
        private IBookingRepository __repository;
        private List<UcAirTicketRouteModel> temp;
        private string __nonceGuid = Guid.NewGuid().ToString();
        private UcPassengerInfoModel _ucPassengerInfoModel = new UcPassengerInfoModel();
        #endregion PRIVATE VARIABLES

        #region PUBLIC VARIABLES
        public AdditionalExpensesDetails _additionalExpensesDetails;
        public GetDocumentByRowIDResult[] GetDocumentByRowID = null;
        public GetPersonTravelDocListResult[] tempLst = null;
        #endregion PUBLIC VARIABLES

        #region PROPERTY
        private BitmapImage __image;
        public BitmapImage Image {
            get { return this.__image; }
            set { Set(() => Image, ref __image, value); }
        }

        private BookingType __bookingType;
        public BookingType BookingType {
            get { return __bookingType; }
            set {
                Set(() => BookingType, ref __bookingType, value);
            }
        }

        private bool __isAirTicketChangeOrder;
        public bool IsAirTicketChangeOrder {
            get { return this.__isAirTicketChangeOrder; }
            set {
                Set(() => IsAirTicketChangeOrder, ref __isAirTicketChangeOrder, value);
            }
        }

        private bool __isAirTicketVisible;
        public bool IsAirTicketVisible {
            get { return this.__isAirTicketVisible; }
            set {
                Set(() => IsAirTicketVisible, ref __isAirTicketVisible, value);
            }
        }

        private bool __isCasinoCardVisible;
        public bool IsCasinoCardVisible {
            get { return this.__isCasinoCardVisible; }
            set {
                Set(() => IsCasinoCardVisible, ref __isCasinoCardVisible, value);
            }
        }

        private bool __isChangeOrder;
        public bool IsChangeOrder {
            get { return this.__isChangeOrder; }
            set {
                Set(() => IsChangeOrder, ref __isChangeOrder, value);
            }
        }

        private bool __isChangeOrderEnable;
        public bool IsChangeOrderEnable {
            get { return this.__isChangeOrderEnable; }
            set {
                Set(() => IsChangeOrderEnable, ref __isChangeOrderEnable, value);
            }
        }

        private bool __isCheckInServiceDetailsVisible;
        public bool IsCheckInServiceDetailsVisible {
            get { return this.__isCheckInServiceDetailsVisible; }
            set {
                Set(() => IsCheckInServiceDetailsVisible, ref __isCheckInServiceDetailsVisible, value);
            }
        }

        private bool __isClientListEnable = true;
        public bool IsClientListEnable {
            get { return this.__isClientListEnable; }
            set {
                Set(() => IsClientListEnable, ref __isClientListEnable, value);
            }
        }

        private bool __isDebitDateVisible;
        public bool IsDebitDateVisible {
            get { return this.__isDebitDateVisible; }
            set {
                Set(() => IsDebitDateVisible, ref __isDebitDateVisible, value);
            }
        }

        private bool __isDetailEnable;
        public bool IsDetailEnable {
            get { return this.__isDetailEnable; }
            set {
                Set(() => IsDetailEnable, ref __isDetailEnable, value);
            }
        }

        private bool __isEditClient = false;
        public bool IsEditClient {
            get { return this.__isEditClient; }
            set {
                Set(() => IsEditClient, ref __isEditClient, value);
            }
        }

        private bool __isEnableDetails;
        public bool IsEnableDetails {
            get { return this.__isEnableDetails; }
            set {
                Set(() => IsEnableDetails, ref __isEnableDetails, value);
            }
        }

        private bool __isEnablePriceCost;
        public bool IsEnablePriceCost {
            get { return this.__isEnablePriceCost; }
            set {
                Set(() => IsEnablePriceCost, ref __isEnablePriceCost, value);
            }
        }

        private bool __isEnableTicketNo;
        public bool IsEnableTicketNo {
            get { return this.__isEnableTicketNo; }
            set {
                Set(() => IsEnableTicketNo, ref __isEnableTicketNo, value);
            }
        }

        private bool __isHeliEnable;
        public bool IsHeliEnable {
            get { return this.__isHeliEnable; }
            set {
                Set(() => IsHeliEnable, ref __isHeliEnable, value);
            }
        }

        private bool __isHeliPassenger;
        public bool IsHeliPassenger {
            get { return this.__isHeliPassenger; }
            set { Set(() => IsHeliPassenger, ref __isHeliPassenger, value); }
        }

        private bool __isHeliVisible;
        public bool IsHeliVisible {
            get { return this.__isHeliVisible; }
            set {
                Set(() => IsHeliVisible, ref __isHeliVisible, value);
            }
        }

        private bool __isImageAvailableToShow;
        public bool IsImageAvailableToShow {
            get { return this.__isImageAvailableToShow; }
            set {
                Set(() => IsImageAvailableToShow, ref __isImageAvailableToShow, value);
            }
        }

        private bool __isNewCheckInServiceRecord;
        public bool IsNewCheckInServiceRecord {
            get { return this.__isNewCheckInServiceRecord; }
            set {
                Set(() => IsNewCheckInServiceRecord, ref __isNewCheckInServiceRecord, value);
            }
        }

        private bool __isPickUpServiceDetailsVisible;
        public bool IsPickUpServiceDetailsVisible {
            get { return this.__isPickUpServiceDetailsVisible; }
            set {
                Set(() => IsPickUpServiceDetailsVisible, ref __isPickUpServiceDetailsVisible, value);
            }
        }

        private bool __isSelectAllVisible;
        public bool IsSelectAllVisible {
            get { return this.__isSelectAllVisible; }
            set {
                Set(() => IsSelectAllVisible, ref __isSelectAllVisible, value);
            }
        }

        private bool __isTravelDocEnable = true;
        public bool IsTravelDocEnable {
            get { return this.__isTravelDocEnable; }
            set {
                Set(() => IsTravelDocEnable, ref __isTravelDocEnable, value);
            }
        }

        private bool __isTravelDocSelected;
        public bool IsTravelDocSelected {
            get { return this.__isTravelDocSelected; }
            set {
                Set(() => IsTravelDocSelected, ref __isTravelDocSelected, value);
            }
        }

        private bool __isVisaPassenger;
        public bool IsVisaPassenger {
            get { return this.__isVisaPassenger; }
            set { Set(() => IsVisaPassenger, ref __isVisaPassenger, value); }
        }

        private bool __isVisaVisible;
        public bool IsVisaVisible {
            get { return this.__isVisaVisible; }
            set {
                Set(() => IsVisaVisible, ref __isVisaVisible, value);
            }
        }

        private bool __isWaitingToDepartVisible;
        public bool IsWaitingToDepartVisible {
            get { return this.__isWaitingToDepartVisible; }
            set {
                Set(() => IsWaitingToDepartVisible, ref __isWaitingToDepartVisible, value);
            }
        }
        private bool __isEnableAmount;
        public bool IsEnableAmount {
            get { return this.__isEnableAmount; }
            set {
                Set(() => IsEnableAmount, ref __isEnableAmount, value);
            }
        }
        private bool __isEnableCost;
        public bool IsEnableCost {
            get { return this.__isEnableCost; }
            set {
                Set(() => IsEnableCost, ref __isEnableCost, value);
            }
        }
        private bool __isReset = false;
        public bool IsReset {
            get { return this.__isReset; }
            set {
                Set(() => IsReset, ref __isReset, value);
            }
        }

        private char __oldIsWaiting;
        public char OldIsWaiting {
            get { return __oldIsWaiting; }
            set {
                Set(() => OldIsWaiting, ref __oldIsWaiting, value);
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

        private decimal __unitPrice;
        public decimal UnitPrice {
            get { return __unitPrice; }
            set {
                Set(() => UnitPrice, ref __unitPrice, value);
            }
        }

        private GetPassengerDetailsByAirTicketNoResult __passengerDetailsData;
        public GetPassengerDetailsByAirTicketNoResult PassengerDetailsData {
            get { return this.__passengerDetailsData; }
            set {
                Set(() => PassengerDetailsData, ref __passengerDetailsData, value);
            }
        }

        private GetPerson_BookingResult __clientData;
        public GetPerson_BookingResult ClientData {
            get { return this.__clientData; }
            set {
                Set(() => ClientData, ref __clientData, value);
                //if (ClientData != null)
                //    IsEditClient = true;
                //else
                //    IsEditClient = false;
            }
        }

        private GetPersonTravelDocListResult __selectedListitem;
        public GetPersonTravelDocListResult SelectedListitem {
            get { return this.__selectedListitem; }
            set {
                Set(() => SelectedListitem, ref __selectedListitem, value);
            }
        }

        private GetPriceCostAndHandlingFeeResult __getPriceCostAndHandlingFeeResult;
        public GetPriceCostAndHandlingFeeResult GetPriceCostAndHandlingFeeResult {
            get { return this.__getPriceCostAndHandlingFeeResult; }
            set { Set(() => GetPriceCostAndHandlingFeeResult, ref __getPriceCostAndHandlingFeeResult, value); }
        }

        private ICommand __addClientCmd;
        public ICommand AddClientCmd {
            get {
                if (__addClientCmd == null) {
                    __addClientCmd = new RelayCommand(() => AddClient());
                }
                return __addClientCmd;
            }
        }

        private ICommand __addPersonTravelDoccmd;
        public ICommand AddPersonTravelDocCmd {
            get {
                if (__addPersonTravelDoccmd == null) {
                    __addPersonTravelDoccmd = new RelayCommand(() => AddPersonTravelDoc());
                }
                return __addPersonTravelDoccmd;
            }
        }
        private ICommand __editPersonTravelDoccmd;
        public ICommand EditPersonTravelDocCmd {
            get {
                if (__editPersonTravelDoccmd == null) {
                    __editPersonTravelDoccmd = new RelayCommand<object>((param) => EditPassengerInfo(param));
                }
                return __editPersonTravelDoccmd;
            }
        }

        private ICommand __editClientCmd;
        public ICommand EditClientCmd {
            get {
                if (__editClientCmd == null) {
                    __editClientCmd = new RelayCommand(() => EditClient());
                }
                return __editClientCmd;
            }
        }

        private ICommand __selectAllTravelDocCommand;
        public ICommand selectAllTravelDocCommand {
            get {
                if (__selectAllTravelDocCommand == null) {
                    __selectAllTravelDocCommand = new RelayCommand<object>((param) => SelectAllTravelCommand(param));
                }
                return __selectAllTravelDocCommand;
            }
        }

        private ICommand __selectTravelDocCommand;
        public ICommand selectTravelDocCommand {
            get {
                if (__selectTravelDocCommand == null) {
                    __selectTravelDocCommand = new RelayCommand<object>((param) => SelectTravelDocCommand(param));
                }
                return __selectTravelDocCommand;
            }
        }

        private ICommand __viewImage;
        public ICommand ViewImageCmd {
            get {
                if (__viewImage == null) {
                    __viewImage = new RelayCommand<object>((param) => ViewImage(param));
                }
                return __viewImage;
            }
        }

        private int __imageHeight;
        public int ImageHeight {
            get { return this.__imageHeight; }
            set {
                Set(() => ImageHeight, ref __imageHeight, value);
            }
        }

        private int __imageWidth;
        public int ImageWidth {
            get { return this.__imageWidth; }
            set {
                Set(() => ImageWidth, ref __imageWidth, value);
            }
        }

        private List<GetAirTicketRouteLstResult> __passengerRouteList { get; set; }

        private List<GetPassengerDetailsByAirTicketNoResult> __passengerDetailsDataList;
        public List<GetPassengerDetailsByAirTicketNoResult> PassengerDetailsDataList {
            get { return this.__passengerDetailsDataList; }
            set {
                Set(() => PassengerDetailsDataList, ref __passengerDetailsDataList, value);
            }
        }

        private List<mCRMLookupModel> __commonStatusList { get; set; }

        private List<Option> __clientStatusList { get; set; }

        private List<string> __oldSelectedTravelDocIds;
        public List<string> OldSelectedTravelDocIds {
            get { return this.__oldSelectedTravelDocIds; }
            set { Set(() => OldSelectedTravelDocIds, ref __oldSelectedTravelDocIds, value); }
        }

        private List<string> __selectedTravelDocIds;
        public List<string> SelectedTravelDocIds {
            get { return this.__selectedTravelDocIds; }
            set { Set(() => SelectedTravelDocIds, ref __selectedTravelDocIds, value); }
        }

        private List<UcAirTicketRouteModel> __oldAirTicketRoutesResultList;
        public List<UcAirTicketRouteModel> OldAirTicketRoutesResultList {
            get { return __oldAirTicketRoutesResultList; }
            set {
                Set(() => OldAirTicketRoutesResultList, ref __oldAirTicketRoutesResultList, value);
            }
        }

        private List<UcPassengerInfoModel> __passengerInfoLst;
        public List<UcPassengerInfoModel> PassengerInfoLst {
            get { return __passengerInfoLst; }
            set { Set(() => PassengerInfoLst, ref __passengerInfoLst, value); }
        }

        private long __clientId;
        public long ClientId {
            get { return __clientId; }
            set {
                Set(() => ClientId, ref __clientId, value);
                ClientData = ClientLst.Where(q => q.RowID == ClientId).FirstOrDefault();
                if (BookingType == BookingType.HOTEL)
                    LoadCasinoList(ClientId);
                if (value > 0)
                    LoadPersonTravelDocData();
                SelectedClient = ClientProvider.ClientLst.Where(obj => obj.KeyID == ClientId).FirstOrDefault();
                //不能去掉，否則點擊新增再點擊返回后會找不到
                RaisePropertyChanged("ClientId");
            }
        }

        private long __routeRid;
        public long RouteRid {
            get { return __routeRid; }
            set {
                Set(() => RouteRid, ref __routeRid, value);
                GetPriceCostAndHandlingFee();
            }
        }

        private ObservableCollection<GetPerson_BookingResult> __clientLst;
        public ObservableCollection<GetPerson_BookingResult> ClientLst {
            get { return this.__clientLst; }
            set {
                Set(() => ClientLst, ref __clientLst, value);
                this.ClientProvider = new Provider.ClientNameSuggestionProvider(value?.Select(client => new Option { KeyID = client.RowID, Key = client.RowID.ToString(), Title = client.wCName }).ToList());
            }
        }

        private ObservableCollection<GetPersonTravelDocListResult> __personTravelDocListResult;
        public ObservableCollection<GetPersonTravelDocListResult> PersonTravelDocListResult {
            get { return this.__personTravelDocListResult; }
            set {
                Set(() => PersonTravelDocListResult, ref __personTravelDocListResult, value);
                if (value != null) {
                    if (value.Count == 0) {
                        SelectedImageList = new ObservableCollection<ImageExtension>();
                        IsAllTravelDocSelected = "N";
                    }
                }
            }
        }

        private ObservableCollection<ImageExtension> __selectedImageList = new ObservableCollection<ImageExtension>();
        public ObservableCollection<ImageExtension> SelectedImageList {
            get { return this.__selectedImageList; }
            set {
                Set(() => SelectedImageList, ref __selectedImageList, value);
                RaisePropertyChanged("Image");
            }
        }

        private ObservableCollection<Option> __airportLst { get; set; }

        private ObservableCollection<Option> __applicationVisaType;
        public ObservableCollection<Option> ApplicationVisaType {
            get { return this.__applicationVisaType; }
            set { Set(() => ApplicationVisaType, ref __applicationVisaType, value); }
        }

        private ObservableCollection<Option> __casinoCardList;
        public ObservableCollection<Option> CasinoCardList {
            get { return this.__casinoCardList; }
            set {
                Set(() => CasinoCardList, ref __casinoCardList, value);
            }
        }

        private ObservableCollection<Option> _routeLst;
        public ObservableCollection<Option> RouteLst {
            get { return this._routeLst; }
            set {
                Set(() => RouteLst, ref _routeLst, value);
            }
        }

        private ObservableCollection<Option> _visaApplicationStatus;
        public ObservableCollection<Option> VisaApplicationStatus {
            get { return this._visaApplicationStatus; }
            set { Set(() => VisaApplicationStatus, ref _visaApplicationStatus, value); }
        }

        private Option selectedClient;
        public Option SelectedClient {
            get { return selectedClient; }
            set {
                if (value != null) {
                    IsEditClient = true;
                } else {
                    IsEditClient = false;
                }
                if (Set<Option>(() => SelectedClient, ref selectedClient, value)) {
                    if (value != null) {
                        this.ClientId = value.KeyID.Value;
                    } else {
                        this.ClientId = 0;
                    }
                }
            }
        }

        private Provider.ClientNameSuggestionProvider clientProvider;
        public Provider.ClientNameSuggestionProvider ClientProvider {
            get { return clientProvider; }
            set { Set<Provider.ClientNameSuggestionProvider>(() => ClientProvider, ref clientProvider, value); }
        }

        private string __airTicketNo;
        public string AirTicketNo {
            get { return this.__airTicketNo; }
            set {
                Set(() => AirTicketNo, ref __airTicketNo, value);
                if (__isUpdate)
                    LoadPassengerDetails();
            }
        }

        private string __bookingClientStatus;
        public string BookingClientStatus {
            get { return __bookingClientStatus; }
            set {
                Set(() => BookingClientStatus, ref __bookingClientStatus, value);
            }
        }

        private string __bookingFlightTypeName;
        public string BookingFlightTypeName {
            get { return __bookingFlightTypeName; }
            set {
                Set(() => BookingFlightTypeName, ref __bookingFlightTypeName, value);
            }
        }

        private string __bookingRefNo;
        public string BookingRefNo {
            get { return __bookingRefNo; }
            set {
                Set(() => BookingRefNo, ref __bookingRefNo, value);
            }
        }

        private string __checkInOrPickUpServiceDtlTitle;
        public string CheckInOrPickUpServiceDtlTitle {
            get { return this.__checkInOrPickUpServiceDtlTitle; }
            set {
                Set(() => CheckInOrPickUpServiceDtlTitle, ref __checkInOrPickUpServiceDtlTitle, value);
            }
        }

        private string __clientStatusName;
        public string ClientStatusName {
            get { return this.__clientStatusName; }
            set {
                Set(() => ClientStatusName, ref __clientStatusName, value);
            }
        }

        private string __currency;
        public string Currency {
            get { return this.__currency; }
            set {
                Set(() => Currency, ref __currency, value);
            }
        }

        private string __isAllTravelDocSelected;
        public String IsAllTravelDocSelected {
            get { return this.__isAllTravelDocSelected; }
            set {
                Set(() => IsAllTravelDocSelected, ref __isAllTravelDocSelected, value);
            }
        }

        private string __oldBookingClientStatus;
        public string OldBookingClientStatus {
            get { return __oldBookingClientStatus; }
            set {
                Set(() => OldBookingClientStatus, ref __oldBookingClientStatus, value);
            }
        }
        private string __clientText;
        public string ClientText {
            get { return __clientText; }
            set {
                Set(() => ClientText, ref __clientText, value);
            }
        }
        private UcAgentViewModel __ucAgentVM;
        public UcAgentViewModel UcAgentVM {
            get {
                if (__ucAgentVM == null) {
                    __ucAgentVM = new UcAgentViewModel(this.FunctionCd);
                    __ucAgentVM.wAgentCodeText = Lang.wAccount;
                    __ucAgentVM.IsShowAgentRemark = false;
                    __ucAgentVM.PropertyChanged += UcAgentVM_PropertyChanged;
                }
                return __ucAgentVM;
            }
        }

        private UcAirTicketRouteDtlViewModel __ucRouteDetailsVM;
        public UcAirTicketRouteDtlViewModel UcRouteDetailsVM {
            get {
                //Load when using control
                if (__ucRouteDetailsVM == null) {
                    __ucRouteDetailsVM = new UcAirTicketRouteDtlViewModel();
                    __ucRouteDetailsVM.PropertyChanged += UcRouteDetailsVM_PropertyChanged;
                }
                return __ucRouteDetailsVM;
            }
        }

        private UcPassengerInfoModel __oldPassengerInfoModel;
        public UcPassengerInfoModel OldPassengerInfoModel {
            get { return this.__oldPassengerInfoModel; }
            set { Set(() => OldPassengerInfoModel, ref __oldPassengerInfoModel, value); }
        }

        private UcPassengerInfoModel __passengerInfoModel;
        public UcPassengerInfoModel PassengerInfoModel {
            get { return this.__passengerInfoModel; }
            set { Set(() => PassengerInfoModel, ref __passengerInfoModel, value); }
        }

        public UcDebitDateViewModel __uCDebitDateVM;
        public UcDebitDateViewModel UCDebitDateVM {
            get {
                if (__uCDebitDateVM == null) {
                    __uCDebitDateVM = new UcDebitDateViewModel();
                    __uCDebitDateVM.IsDebitDateEnable = false;
                    __uCDebitDateVM.IsExpenseDateEnable = false;
                }
                return __uCDebitDateVM;
            }
            set {
                Set(() => UCDebitDateVM, ref __uCDebitDateVM, value);
            }
        }
        #endregion PROPERTY

        #region CONSTRUCTOR
        public UcPassengerInfoViewModel() {
            __repository = new BookingRepository();
        }
        #endregion CONSTRUCTOR

        #region OVERRIDE FUNCTIONS
        public override bool Before_CloseCommand() {
            if (!IsDirty && (CheckCommon() || !CheckTravelDocSelection())) {
                if (BookingType == BookingType.AIRTICKET || BookingType == BookingType.HELI) {
                    if (!PassengerInfoModel.IsPassengerType)
                        IsDirty = true;
                } else {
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
                        if (!PassengerInfoModel.IsPassengerType)
                            IsDirty = CheckAirTicket() || ComparePassengerRouteChanges();
                        else
                            IsDirty = false;
                        break;

                    case BookingType.HELI:
                        if (!PassengerInfoModel.IsPassengerType)
                            IsDirty = CheckHeli();
                        else
                            IsDirty = false;
                        break;
                }
            }
            if (IsDirty && BookingClientStatus == "CO") {
                Run_ConfirmPaymentCommand();
                if (BookingClientStatus == "C") {
                    return false;
                } else {
                    return true;
                }
            } else {
                return base.Before_CloseCommand();
            }
        }

        public override bool Before_Ext1Command() {
            if ((ParentBookingType == BookingType.AIRTICKET || ParentBookingType == BookingType.HELI) && BookingStatus == "C") {
                //refund command,no need to input action code
                Run_Ext1Command();
                return false;
            } else {
                return base.Before_Ext1Command();
            }
        }

        public override bool Before_Ext2Command() {
            if ((ParentBookingType == BookingType.AIRTICKET || ParentBookingType == BookingType.HELI) && BookingStatus == "C") {
                //change order command,no need to input action code
                Run_Ext2Command();
                return false;
            } else {
                return base.Before_Ext2Command();
            }
        }

        public override bool Before_Ext4Command() {
            if ((ParentBookingType == BookingType.AIRTICKET || ParentBookingType == BookingType.HELI) && BookingStatus == "C") {
                //cnofirm order command,no need to input action code
                Run_Ext4Command();
                return false;
            } else {
                return base.Before_Ext4Command();
            }
        }

        public override bool Before_SaveCommand() {
            if (ClientId <= 0) {
                if (!string.IsNullOrEmpty(ClientText) && ClientProvider.ClientLst != null) {
                    if (ClientProvider.ClientLst.Where(obj => obj.Title == ClientText).ToList().Count == 0) {
                        ClientText = string.Empty;
                        ShowMessage(DialogType.Caution, Lang.wClientNameNotExists);
                        return false;
                    } else {
                        SelectedClient = ClientProvider.ClientLst.Where(obj => obj.Title == ClientText).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(ClientText) && (ClientProvider.ClientLst == null)) {
                    ClientText = string.Empty;
                    ShowMessage(DialogType.Caution, Lang.wClientNameNotExists);
                    return false;
                } else {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wClientInfo, " " + Lang.wClientName)));
                    return false;
                }
            }
            if (!Validate())
                return false;
            //Run_SaveCommand();
            //return false;
            return base.Before_SaveCommand();
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            if (!pRtnType.Equals(PopupResultType.Cancel)) {
                if (pFunctionCd.ToUpper().Equals(ViewModelCode.PERSONTRAVELDOCDTL)) {
                    LoadPersonTravelDocData();
                }
            }
            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            Set_CommandEnable(CommandLst.ResetCommand, false);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            Set_CommandEnable(CommandLst.ResetCommand, false);
            //Set_CommandEnable(CommandLst.SaveCommand, true);
            LoadPassengerStatusValue();
            LoadStatusValue();
            IsImageAvailableToShow = true;
            IsDetailEnable = true;
            //IsClientListEnable = true;
            UcPassengerInfoModel _originalPassengerInfo = new UcPassengerInfoModel();
            if (IsList(ParamIn.bData)) {
                PassengerInfoLst = ParamIn.bData as List<UcPassengerInfoModel>;
                // Actual Passenger Info Data
                PassengerInfoModel = (UcPassengerInfoModel)RollsMary.Share.Utils.CloneObject(PassengerInfoLst.FirstOrDefault());
                // Original Passenger Info Data
                _originalPassengerInfo = (UcPassengerInfoModel)RollsMary.Share.Utils.CloneObject(PassengerInfoLst.LastOrDefault());
            } else {
                PassengerInfoModel = (UcPassengerInfoModel)RollsMary.Share.Utils.CloneObject(ParamIn.bData);
            }

            //if (PassengerInfoModel.ReqAgentCodeIn > 0)
            //    UcAgentVM.wAgentCodeIn = PassengerInfoModel.ReqAgentCodeIn.ToString();

            if (PassengerInfoModel.ReqAgentCodeIn > 0) {
                if (ParamIn.bActionType == ActionType.UPDATE) {
                    UcAgentVM.IncludeTerminate = "Y";
                    UcAgentVM.wAgentCodeIn = PassengerInfoModel.ReqAgentCodeIn.ToString();
                    UcAgentVM.IncludeTerminate = string.Empty;
                } else {
                    UcAgentVM.wAgentCodeIn = PassengerInfoModel.ReqAgentCodeIn.ToString();
                }
            }

            UCDebitDateVM.wDebitDate = PassengerInfoModel.wDebitDt;
            UCDebitDateVM.wExpenseDateTime = PassengerInfoModel.wExpDt;
            BookingType = PassengerInfoModel.BookingType;

            if (PassengerInfoModel.BookingClientStatus == "CO" || PassengerInfoModel.BookingClientStatus == "WT")
                BookingStatus = "C";
            else
                BookingStatus = PassengerInfoModel.BookingClientStatus;

            if (PassengerInfoModel.BookingClientStatus == "CO" || PassengerInfoModel.BookingClientStatus == "WT")
                BookingClientStatus = "C";
            else
                BookingClientStatus = PassengerInfoModel.BookingClientStatus;

            if (PassengerInfoModel.BookingClientStatus == "CO" || PassengerInfoModel.BookingClientStatus == "WT")
                ParentBookingStatus = "C";
            else
                ParentBookingStatus = PassengerInfoModel.BookingStatus;

            IsChangeOrderVisible = !PassengerInfoModel.IsCharteredFlight;
            if (ParamIn.bActionType == ActionType.INSERT) BookingClientStatus = "P";
            //客戶資料頁只有直升機非包機、飛機、簽證才能退款
            IsRefundVisible = false;
            ParentBookingType = BookingType;
            IsHeliEnable = false;
            LoadCasinoList(PassengerInfoModel.GetPassengerDetailsResult.wPersonRid);
            BookingRefNo = PassengerInfoModel.BookingRefNo;
            if (PassengerInfoModel.AdditionalExpenseModel != null) {
                _additionalExpensesDetails = new AdditionalExpensesDetails();
                PassengerInfoModel.AdditionalExpenseModel = null;
            }
            IsDebitDateVisible = true;
            switch (BookingType) {
                case BookingType.AIRTICKET:
                    LoadAirportList();
                    IsAirTicketVisible = true;
                    IsSelectAllVisible = true;
                    IsVisaPassenger = false;
                    IsRefundVisible = true;
                    BookingFlightTypeName = PassengerInfoModel.BookingFlightTypeName;
                    if (BookingFlightTypeName == BookingFlightType.MULTI.ToString())
                        UcRouteDetailsVM.IsVisibileAddFlightBtn = true;
                    Currency = PassengerInfoModel.Currency;
                    LoadCancelReasonAndCancelDate();
                    if (PassengerInfoModel.IsPassengerType)
                        LoadAirTicketRoutesForPassengerType();
                    else
                        if (PassengerInfoModel.UcAirTicketRouteModelList != null) {
                        PassengerInfoModel.UcAirTicketRouteModelList = PassengerInfoModel.UcAirTicketRouteModelList.Select(x => {
                            var item = new UcAirTicketRouteModel();
                            //小单航线修改会影响到大单航线，因为传过来的是大单航线的引用
                            //此处Copy一个副本到小单
                            RollsMary.Share.Utils.CopyClassProperties(x, ref item);
                            //小单的wTypeRid需要跟Passenger的一致（因为传过来的值是大单数据，它跟的是大单的wTypeRid）
                            item.wTypeRid = PassengerInfoModel.wPassengerSeqNo;
                            //此标志为小单的航线资料
                            item.wType = BookingType.PASSENGER.ToString();
                            item.wIsWaiting = x.wIsWaiting;
                            item.wExpiryDt = x.wExpiryDt;
                            item.IsWtAndExpiryDtVisible = BookingClientStatus != "P" ? true : false;
                            item.IsExpiryDtVisible = x.wIsWaiting == 'Y' ? true : false;
                            item.IsWtAndExpiryDtEnable = PassengerInfoModel.BookingClientStatus == "RF" ? false : true;
                            return item;
                        }).ToList();

                        UcRouteDetailsVM.AirRouteLst = new ObservableCollection<UcAirTicketRouteModel>(PassengerInfoModel.UcAirTicketRouteModelList.OrderBy(x => x.wLine));
                    }
                    //待飞 和到期日 放在航線去設定
                    //if (PassengerInfoModel.GetPassengerDetailsResult.wIsWaiting == 'Y')
                    //    IsWaitingToDepartVisible = true;
                    //這樣獲取的航線資料不是數據庫的航線資料
                    //if (UcRouteDetailsVM != null && UcRouteDetailsVM.AirRouteLst != null && UcRouteDetailsVM.AirRouteLst.Count > 0 && OldAirTicketRoutesResultList == null) {
                    //    OldAirTicketRoutesResultList = UcRouteDetailsVM.AirRouteLst.Select(x => {
                    //        var item = new UcAirTicketRouteModel();
                    //        RollsMary.Share.Utils.CopyClassProperties(x, ref item);
                    //        item.wTypeRid = item.wTypeRid;
                    //        item.wType = BookingType.PASSENGER.ToString();
                    //        item.wIsWaiting = x.wIsWaiting;
                    //        item.wExpiryDt = x.wExpiryDt;
                    //        item.IsWtAndExpiryDtVisible = BookingClientStatus != "P" ? true : false;
                    //        item.IsWtAndExpiryDtEnable = PassengerInfoModel.BookingClientStatus == "RF" ? false : true;
                    //        return item;
                    //    }).ToList();
                    //}
                    LoadOldAirTicketRoutesResultList();
                    //Keep Old Values For SMS Checking
                    //-----------------------------------------------------------------
                    OldBookingClientStatus = BookingClientStatus;
                    OldIsWaiting = PassengerInfoModel.GetPassengerDetailsResult.wIsWaiting;
                    //-----------------------------------------------------------------

                    break;

                case BookingType.CHECKINSERVICE:
                    IsCheckInServiceDetailsVisible = true;
                    CheckInOrPickUpServiceDtlTitle = Lang.wCheckInServiceDtl;
                    LoadCancelReasonAndCancelDate();
                    IsNewCheckInServiceRecord = false;
                    //IsClientListEnable = false;
                    LoadCheckInServiceDetails();
                    IsSelectAllVisible = true;
                    IsDebitDateVisible = false;
                    IsVisaPassenger = false;
                    IsHeliPassenger = false;
                    break;

                case BookingType.PICKUPSERVICE:
                    IsCheckInServiceDetailsVisible = true;
                    CheckInOrPickUpServiceDtlTitle = Lang.wPickupService;
                    LoadCancelReasonAndCancelDate();
                    IsPickUpServiceDetailsVisible = true;
                    IsNewCheckInServiceRecord = true;
                    //IsClientListEnable = true;
                    LoadCheckInServiceDetails();
                    IsSelectAllVisible = true;
                    IsDebitDateVisible = false;
                    IsVisaPassenger = false;
                    IsHeliPassenger = false;
                    break;

                case BookingType.HELI:
                    LoadHeliDetails(PassengerInfoModel.GetPassengerDetailsResult.wPersonRid);
                    LoadCancelReasonAndCancelDate();
                    IsHeliEnable = false;
                    IsVisaPassenger = false;
                    IsNewCheckInServiceRecord = true;
                    IsHeliPassenger = true;
                    IsRefundVisible = !PassengerInfoModel.IsCharteredFlight;
                    break;

                case BookingType.FERRY:
                    IsHeliVisible = false;
                    wDepartDt = RollsMary.Share.Utils.Now;
                    IsDebitDateVisible = false;
                    IsVisaPassenger = false;
                    IsHeliPassenger = false;
                    break;

                case BookingType.VISA:
                    LoadVisaDetails();
                    LoadCancelReasonAndCancelDate();
                    //显示取消/退款原因
                    //IsDebitDateVisible = false;
                    IsVisaPassenger = true;
                    IsHeliPassenger = false;
                    //暫時不可以在小單退款
                    //IsRefundVisible = true;
                    break;

                case BookingType.PRIVATEPLANE:
                    LoadPrivatePlaneDetails();
                    IsVisaPassenger = false;
                    IsHeliPassenger = false;
                    break;

                case BookingType.TOURGUIDE:
                    LoadTourGuideDetails();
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
                    IsHeliVisible = false;
                    wDepartDt = RollsMary.Share.Utils.Now;
                    IsDebitDateVisible = false;
                    IsVisaPassenger = false;
                    IsHeliPassenger = false;
                    break;
            }
            UCDebitDateVM.Status = BookingClientStatus;
            if (PersonTravelDocListResult != null && PersonTravelDocListResult.Count > 0)
                IsAllTravelDocSelected = PersonTravelDocListResult.Where(p => p.IsSelected == "Y").ToList().Count == PersonTravelDocListResult.Count ? "Y" : "N";
            LockUnLockFields();
            Set_ViewModel();
            CheckSelectedDocument();
            DisplayStatus();
            if (string.IsNullOrWhiteSpace(BookingClientStatus)) {
                ClientStatusName = __clientStatusList.ToList().Find(x => x.Key == "P").Title;
            }
            KeepOldValues();
            __isUpdate = true;
            ParamIn.bData = null;

            Set_CommandEnable(CommandLst.DelCommand, this.CanDelete &&
                (string.Equals(this.BookingStatus, "P", StringComparison.OrdinalIgnoreCase) ||
                string.Equals(this.BookingStatus, "A", StringComparison.OrdinalIgnoreCase)));
            if (this.BookingStatus == "DL") {
                IsDetailEnable = false;
            }
            if (this.BookingStatus == "RF") {
                UCDebitDateVM.IsEnableCancelDebitDate = false;
            }

            Set_CommandEnable(CommandLst.Ext1Command, true);
            if ((BookingType == BookingType.AIRTICKET || BookingType == BookingType.HELI) && ParamIn.bMsg == null) {
                Set_CommandEnable(CommandLst.SaveCommand, false);
                Set_CommandEnable(CommandLst.Ext1Command, false);
                Set_CommandEnable(CommandLst.Ext2Command, false);
                Set_CommandEnable(CommandLst.Ext3Command, false);
            }

            Set_CommandEnable(CommandLst.ResetCommand, (BookingType == BookingType.AIRTICKET || BookingType == BookingType.HELI) &&
                                                        PassengerInfoModel.BookingClientStatus == "RF" && // Determine if this order is changed to refund status
                                                        PassengerInfoModel.BookingClientStatus != _originalPassengerInfo.BookingClientStatus); // Determine if this order is ever changed          
        }

        public override void Run_CancelCommand() {
            BookingClientStatus = "CL";
            UCDebitDateVM.Status = "CL";
            LockUnLockFields();
            DisplayStatus();
            UCDebitDateVM.wDebitDate = RollsMary.Share.Utils.Now;
            UCDebitDateVM.wCancelDate = DateTime.Now.Date;
            UCDebitDateVM.wCancelDebitDate = DateTime.Now.Date;
            UCDebitDateVM.IsCancelVisible = true;
            UCDebitDateVM.IsCancelDebitVisible = false;
            base.Run_CancelCommand();
        }

        public override void Run_ChangeOrderCommand() {
            ResetData();
            Validate();
            OldBookingClientStatus = "CO";
            BookingClientStatus = "CO";
            LockUnLockFields();
            DisplayStatus();
            __isAddedAdditionalExpenses = false;
            UCDebitDateVM.IsCancelVisible = false;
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
            if (BookingClientStatus == "CO") {
                if (!Validate()) {
                    return;
                } else {
                    if (MessageBox.Show(Lang.msg_ConfirmChange, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                        Set_CommandEnable(CommandLst.SaveCommand, true);
                        BookingClientStatus = "C";
                        PassengerInfoModel.GetPassengerDetailsResult.wChangeOrderCount++;
                        IsChangeOrderEnable = true;
                    }
                }
            } else {
                Validate();
            }
            UCDebitDateVM.IsCancelVisible = false;
            LockUnLockFields();
            DisplayStatus();
            base.Run_ConfirmPaymentCommand();
        }

        public override void Run_DelCommand() {
            GetPassengerDetailsByBookingId_BookingResult result = PassengerInfoModel.GetPassengerDetailsResult;

            string _status = (IsHeliPassenger || IsVisaPassenger) ? "DL" : "T";
            if (result.wPassengerBookingStatus == "A")
                _status = "T";

            List<SetPassengerDetailsResult> resultList = new List<SetPassengerDetailsResult>();
            resultList.Add(
                    new SetPassengerDetailsResult {
                        RowID = result.RowID,
                        wBookingRid = result.wBookingRid,
                        wStatus = "T",
                        wPassengerBookingStatus = _status,
                        wPassengerSeqNo = result.wPassengerSeqNo,
                        wUpdDt = result.wUpdDt,
                        wUpdBy = (long)LoginInfo.wUserRid,
                        wType = result.wType,//PASSENGER_TYPE.PRIVATE_PLANE,
                        wIsValidDateLessThanSixMnth = result.wIsValidDateLessThanSixMnth,
                        wIsWaiting = 'N',
                        wRefRid = result.wRefRid,
                        wCancelBy = (long)LoginInfo.wUserRid,
                        wCancelReasonCd = string.Empty,
                        wOtherReason = string.Empty
                    });

            ParamIn.bActionType = ActionType.DELETE;
            SetPassengerDetailsRt rt = new SetPassengerDetailsRt();
            rt.pLst = resultList.ToArray();
            rt.bActionType = ParamIn.bActionType.ToString().ToCharArray()[0];
            rt.bMainCompNo = LoginInfo.wCompMainNo;
            SetPassengerDetailsRp _rp = __repository.SetPassengerDetails(rt, ParamIn.bActionType);
            if (!_rp.msg.Equals("OK")) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Passenger Info Details", ParamIn.bActionType.ToString(), _rp.msg));
            }

            base.Run_DelCommand();
            base.Run_CloseCommand();
        }

        public override void Run_RefundCommand() {
            bool isRefund = true;
            if (BookingType == BookingType.AIRTICKET || BookingType == BookingType.HELI) {
                if (!MessageBox.Show(Lang.msg_ConfirmRefund, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                    isRefund = false;
                }
            }

            if (isRefund) {
                ResetData();
                Set_CommandEnable(CommandLst.ResetCommand, false);
                Set_CommandEnable(CommandLst.Ext4Command, false);
                //点击了退款不能再點擊改票和待飛
                if (Ext2ActionType == "CHANGEORDER") {
                    Set_CommandEnable(CommandLst.Ext2Command, false);
                }
                if (Ext3ActionType == "WAITINGTODEPART") {
                    Set_CommandEnable(CommandLst.Ext3Command, false);
                }
                OldBookingClientStatus = "RF";
                BookingClientStatus = "RF";
                UCDebitDateVM.Status = "RF";
                LockUnLockFields();
                DisplayStatus();
                UCDebitDateVM.wDebitDate = RollsMary.Share.Utils.Now;
                UCDebitDateVM.wCancelDate = DateTime.Now.Date;
                UCDebitDateVM.wCancelDebitDate = DateTime.Now.Date;
                UCDebitDateVM.IsCancelVisible = true;
                //退款状态，显示退款扣数日期
                UCDebitDateVM.IsCancelDebitVisible = true;
            }
            base.Run_RefundCommand();
        }

        public override void Run_ResetCommand() {
            ResetData();
            LockUnLockFields();
            DisplayStatus();
            UCDebitDateVM.wCancelDate = null;
            UCDebitDateVM.wCancelDebitDate = null;
            UCDebitDateVM.IsCancelVisible = false;
            //退款状态，显示退款扣数日期
            UCDebitDateVM.IsCancelDebitVisible = false;
            Set_CommandEnable(CommandLst.ResetCommand, false);
            Set_CommandEnable(CommandLst.SaveCommand, false);
            Set_CommandEnable(CommandLst.Ext4Command, false);
            base.Run_ResetCommand();
        }

        public override async void Run_SaveCommand() {
            this.IsBusy = true;
            Set_CommandEnable(CommandLst.ResetCommand, false);
            string _personTravelDocTypes = string.Empty;
            string _personTravelDocIDNumbers = string.Empty;
            UcPassengerInfoModel _ucPassengerInfoModel = new UcPassengerInfoModel();
            _ucPassengerInfoModel.wDebitDt = UCDebitDateVM.wDebitDate;
            _ucPassengerInfoModel.wExpDt = UCDebitDateVM.wExpenseDateTime;
            SelectedTravelDocIds = PersonTravelDocListResult.Where(p => p.IsSelected == "Y").Select(p => p.RowID.ToString()).ToList();

            //if ((BookingType == BookingType.TOURGUIDE || BookingType == BookingType.PRIVATEPLANE) && string.IsNullOrWhiteSpace(BookingClientStatus))
            //    BookingClientStatus = "A";

            //if ((BookingType != BookingType.FERRY && BookingType != BookingType.TRAVEL_PACKAGE && BookingType != BookingType.HOTEL) && string.IsNullOrWhiteSpace(BookingClientStatus))
            //    BookingClientStatus = "P";
            //else {
            //    if (string.IsNullOrWhiteSpace(BookingClientStatus))
            //        BookingClientStatus = "A";
            //}
            if (string.IsNullOrWhiteSpace(BookingClientStatus))
                BookingClientStatus = "P";

            _ucPassengerInfoModel.BookingClientStatus = BookingClientStatus;
            _ucPassengerInfoModel.GetPassengerDetailsResult = GetPassengerDetails();
            _ucPassengerInfoModel.SetPassengerTravelDocResult = SetPassengerTravelDocData(_ucPassengerInfoModel.GetPassengerDetailsResult.wPassengerSeqNo.GetValueOrDefault(0),
            _ucPassengerInfoModel.GetPassengerDetailsResult.wPassengerSeqNo.GetValueOrDefault(0), ref _personTravelDocIDNumbers, ref _personTravelDocTypes);
            _ucPassengerInfoModel.GetPassengerDetailsResult.wPersonTravelDocTypeName = _personTravelDocTypes;
            _ucPassengerInfoModel.GetPassengerDetailsResult.wPersonTravelDocNo = _personTravelDocIDNumbers;
            if (BookingClientStatus == "CL" || BookingClientStatus == "RF") {
                _ucPassengerInfoModel.GetPassengerDetailsResult.wCancelDt = (_ucPassengerInfoModel.GetPassengerDetailsResult.wCancelDt.HasValue) ? _ucPassengerInfoModel.GetPassengerDetailsResult.wCancelDt : UCDebitDateVM.wCancelDate;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wCancelDebitDt = UCDebitDateVM.wCancelDebitDate;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wCancelReasonCd = UCDebitDateVM.wCancelReason;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wOtherReason = UCDebitDateVM.wOtherReason == null ? string.Empty : UCDebitDateVM.wOtherReason;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wCancelBy = (_ucPassengerInfoModel.GetPassengerDetailsResult.wCancelBy.HasValue) ? _ucPassengerInfoModel.GetPassengerDetailsResult.wCancelBy : LoginInfo.wUserRid;
            }
            if (BookingClientStatus == "RF") {
                UCDebitDateVM.IsEnableCancelDebitDate = false;
            }
            if (BookingType == BookingType.AIRTICKET) {
                List<GetAirTicketRouteLstResult> _tmpRouteLst = new List<GetAirTicketRouteLstResult>();
                foreach (var _routeItem in UcRouteDetailsVM.AirRouteLst) {
                    GetAirTicketRouteLstResult _rec = new GetAirTicketRouteLstResult();
                    RollsMary.Share.Utils.CopyClassProperties(_routeItem, ref _rec);
                    _rec.RowID = _routeItem.RowID;
                    _rec.wFlightType = string.Empty; //This is field is useless
                    //_rec.wUpdBy = _rec.wCrtBy = (long)(base.UpdateUserRid ?? 0);
                    _rec.wUpdDt = RollsMary.Share.Utils.Now;
                    _tmpRouteLst.Add(_rec);
                }
                _ucPassengerInfoModel.AirTicketRoutesResultList = _tmpRouteLst;

                _ucPassengerInfoModel.BookingClientStatus = BookingClientStatus;
                BookingStatus = BookingClientStatus;
            }

            if (__isAddedAdditionalExpenses && PassengerInfoModel.GetPassengerDetailsResult.wChangeOrderCount > 0 && PassengerInfoModel.AdditionalExpenseModel != null) {
                if (PassengerInfoModel.AdditionalExpenseModelList == null)
                    PassengerInfoModel.AdditionalExpenseModelList = new List<AdditionalExpensesModel>();
                PassengerInfoModel.AdditionalExpenseModelList.Add((AdditionalExpensesModel)RollsMary.Share.Utils.CloneObject(PassengerInfoModel.AdditionalExpenseModel));
            }

            if (PassengerInfoModel.AdditionalExpenseModelList != null && PassengerInfoModel.AdditionalExpenseModelList.Count > 0)
                _ucPassengerInfoModel.AdditionalExpenseModelList = new List<AdditionalExpensesModel>(PassengerInfoModel.AdditionalExpenseModelList);

            PassengerInfoModel.AdditionalExpenseModel = null;
            __isAddedAdditionalExpenses = false;
            if (!PassengerInfoModel.IsPassengerType) {
                if (PassengerInfoLst != null) {
                    PassengerInfoLst.RemoveAt(0);
                    PassengerInfoLst.Insert(0, _ucPassengerInfoModel);

                    ParamIn.bData = PassengerInfoLst;
                } else {
                    ParamIn.bData = _ucPassengerInfoModel;
                }

                if (!ParamIn.IsDirty)
                    ParamIn.IsDirty = CheckChanges();
                ParamOut = ParamIn;
                IsDirty = false;
                //PassengerInfoModel.GetPassengerDetailsResult.wRemark = _ucPassengerInfoModel.GetPassengerDetailsResult.wRemark;
                //PassengerInfoModel.GetPassengerDetailsResult.wCasinoCardRid = _ucPassengerInfoModel.GetPassengerDetailsResult.wCasinoCardRid;
                //PassengerInfoModel.GetPassengerDetailsResult.wApplicationStatus = _ucPassengerInfoModel.GetPassengerDetailsResult.wApplicationStatus;
                //PassengerInfoModel.GetPassengerDetailsResult.wAmount = _ucPassengerInfoModel.GetPassengerDetailsResult.wAmount;
                OldSelectedTravelDocIds = new List<string>(SelectedTravelDocIds);
                DisplayStatus();

                KeepOldValues();

                Set_ViewModel();
                LockUnLockFields();
                ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);

                base.Run_SaveCommand();
            } else {
                // To Update Passenger detail if it is from Passenger Detail List UI.
                ActionPassengerRt _actionPassengerResult = new ActionPassengerRt();
                _actionPassengerResult.pPassengerDetailsResult = new SetPassengerDetailsResult {
                    RowID = PassengerInfoModel.GetPassengerDetailsResult.RowID,
                    wBookingRid = PassengerInfoModel.GetPassengerDetailsResult.wBookingRid,
                    wCheckInServiceBookingRid = PassengerInfoModel.GetPassengerDetailsResult.wCheckInServiceBookingRid,
                    wAirTicketGroupBookingRid = _ucPassengerInfoModel.GetPassengerDetailsResult.wAirTicketGroupBookingRid,
                    wAirTicketBookingRid = _ucPassengerInfoModel.GetPassengerDetailsResult.wAirTicketBookingRid,
                    wClientTicketNo = string.IsNullOrEmpty(_ucPassengerInfoModel.GetPassengerDetailsResult.wClientTicketNo) ? string.Empty : _ucPassengerInfoModel.GetPassengerDetailsResult.wClientTicketNo,
                    wAirlineId = string.IsNullOrEmpty(_ucPassengerInfoModel.GetPassengerDetailsResult.wAirlineId) ? string.Empty : _ucPassengerInfoModel.GetPassengerDetailsResult.wAirlineId,
                    wDepartFlightNo = string.IsNullOrEmpty(_ucPassengerInfoModel.GetPassengerDetailsResult.wDepartFlightNo) ? string.Empty : _ucPassengerInfoModel.GetPassengerDetailsResult.wDepartFlightNo,
                    wTakeOffDt = _ucPassengerInfoModel.GetPassengerDetailsResult.wTakeOffDt,
                    wDestination = string.IsNullOrEmpty(_ucPassengerInfoModel.GetPassengerDetailsResult.wDestination) ? string.Empty : _ucPassengerInfoModel.GetPassengerDetailsResult.wDestination,
                    wPrivatePlaneBookingId = _ucPassengerInfoModel.GetPassengerDetailsResult.wPrivatePlaneBookingId,
                    wClientBookingId = _ucPassengerInfoModel.GetPassengerDetailsResult.wClientBookingId,
                    wRequesterAcc = _ucPassengerInfoModel.GetPassengerDetailsResult.wRequesterAcc,
                    wPersonRid = _ucPassengerInfoModel.GetPassengerDetailsResult.wPersonRid,
                    wPersonTravelDocRid = _ucPassengerInfoModel.GetPassengerDetailsResult.wPersonTravelDocRid,
                    wRemark = string.IsNullOrEmpty(_ucPassengerInfoModel.GetPassengerDetailsResult.wRemark) ? string.Empty : _ucPassengerInfoModel.GetPassengerDetailsResult.wRemark,
                    wStatus = _ucPassengerInfoModel.GetPassengerDetailsResult.wStatus,
                    wPassengerBookingStatus = BookingClientStatus,
                    wCrtBy = _ucPassengerInfoModel.GetPassengerDetailsResult.wCrtBy,
                    wCrtDt = _ucPassengerInfoModel.GetPassengerDetailsResult.wCrtDt,
                    wUpdDt = _ucPassengerInfoModel.GetPassengerDetailsResult.wUpdDt,
                    wUpdBy = _ucPassengerInfoModel.GetPassengerDetailsResult.wUpdBy,
                    wType = _ucPassengerInfoModel.GetPassengerDetailsResult.wType,
                    wApplicationStatus = string.IsNullOrEmpty(_ucPassengerInfoModel.GetPassengerDetailsResult.wApplicationStatus) ? string.Empty : _ucPassengerInfoModel.GetPassengerDetailsResult.wApplicationStatus,
                    wApplicationType = string.IsNullOrEmpty(_ucPassengerInfoModel.GetPassengerDetailsResult.wApplicationType) ? string.Empty : _ucPassengerInfoModel.GetPassengerDetailsResult.wApplicationType,
                    wAmount = _ucPassengerInfoModel.GetPassengerDetailsResult.wAmount.HasValue ? _ucPassengerInfoModel.GetPassengerDetailsResult.wAmount : 0,
                    wCost = _ucPassengerInfoModel.GetPassengerDetailsResult.wCost,
                    wIsValidDateLessThanSixMnth = 'N',
                    wRefRid = PassengerInfoModel.GetPassengerDetailsResult.wRefRid,
                    wPassengerSeqNo = PassengerInfoModel.GetPassengerDetailsResult.wPassengerSeqNo,
                    wRoomBookingRid = -1,
                    wCasinoCardRid = PassengerInfoModel.GetPassengerDetailsResult.wCasinoCardRid < 1 ? -1 : PassengerInfoModel.GetPassengerDetailsResult.wCasinoCardRid,
                    wCancelDebitDt = _ucPassengerInfoModel.GetPassengerDetailsResult.wCancelDebitDt,
                    wCancelDt = _ucPassengerInfoModel.GetPassengerDetailsResult.wCancelDt,
                    wOtherReason = _ucPassengerInfoModel.GetPassengerDetailsResult.wOtherReason == null ? string.Empty : _ucPassengerInfoModel.GetPassengerDetailsResult.wOtherReason,
                    wCancelReasonCd = _ucPassengerInfoModel.GetPassengerDetailsResult.wCancelReasonCd,
                    wCancelBy = _ucPassengerInfoModel.GetPassengerDetailsResult.wCancelBy,
                    wIsWaiting = _ucPassengerInfoModel.GetPassengerDetailsResult.wIsWaiting,
                    wRouteRid = RouteRid == 0 ? -1 : RouteRid,
                    wChangeOrderCount = _ucPassengerInfoModel.GetPassengerDetailsResult.wChangeOrderCount,
                    wOrderNo = string.IsNullOrWhiteSpace(_ucPassengerInfoModel.GetPassengerDetailsResult.wCheckInServiceOrderNo) ? string.Empty : _ucPassengerInfoModel.GetPassengerDetailsResult.wCheckInServiceOrderNo,
                    wExpiryDt = PassengerInfoModel.GetPassengerDetailsResult.wExpiryDt
                };

                if (BookingType == BookingType.AIRTICKET) {
                    CheckPassengerRouteChanges();
                    List<GetAirTicketRouteLstResult> _tmpRouteLst = new List<GetAirTicketRouteLstResult>();
                    foreach (var _routeItem in UcRouteDetailsVM.AirRouteLst) {
                        GetAirTicketRouteLstResult _rec = new GetAirTicketRouteLstResult();
                        RollsMary.Share.Utils.CopyClassProperties(_routeItem, ref _rec);
                        _rec.RowID = _routeItem.RowID;
                        _rec.wFlightType = string.Empty; //This is field is useless
                        _rec.wUpdBy = _rec.wCrtBy = (long)(base.UpdateUserRid ?? 0);
                        _rec.wUpdDt = RollsMary.Share.Utils.Now;
                        _tmpRouteLst.Add(_rec);
                    }
                    _actionPassengerResult.pAirTicketRoutesResult = _tmpRouteLst.ToArray();

                    // need to set passenger routes class to action class
                }
                if (_ucPassengerInfoModel.SetPassengerTravelDocResult != null && _ucPassengerInfoModel.SetPassengerTravelDocResult.Count > 0)
                    _actionPassengerResult.pSetPassengerTravelDocResult = _ucPassengerInfoModel.SetPassengerTravelDocResult.ToArray();

                ActionPassengerDetailsRt _rt = new ActionPassengerDetailsRt();
                _rt.pResult = _actionPassengerResult;

                if (PassengerInfoModel.AdditionalExpenseModelList != null && PassengerInfoModel.AdditionalExpenseModelList.Count > 0)
                    _rt.pResult.pAdditionalExpenseResult = SetAdditionalExpensesList();

                _rt.pBookingType = BookingType.ToString();
                _actionPassengerResult.bActionType = ParamIn.bActionType.ToString().ToCharArray()[0];
                _actionPassengerResult.bMainCompNo = LoginInfo.wCompMainNo;
                ActionPassengerDetailsRp _rp = await Task.Factory.StartNew(() => __repository.ActionPassengerDetails(_rt, ParamIn.bActionType, PassengerInfoModel.BookingRid));
                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, $"{Lang.global_msgPassengerInfoDetail} {ParamIn.bActionType.ToString()} - {_rp.msg}");
                } else {
                    ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);
                    if (PassengerInfoModel.AdditionalExpenseModelList != null && PassengerInfoModel.AdditionalExpenseModelList.Count > 0)
                        PassengerInfoModel.AdditionalExpenseModelList.Clear();
                    DisplayStatus();

                    KeepOldValues();
                    Set_ViewModel();
                    LockUnLockFields();
                }
            }
            this.IsBusy = false;
            //Before_CloseCommand();
            Run_CloseCommand();
        }

        public override void Run_UnqualifiedCommand() {
            BookingClientStatus = "UQ";
            UCDebitDateVM.IsCancelVisible = false;
            LockUnLockFields();
            DisplayStatus();
            base.Run_UnqualifiedCommand();
        }

        public override void Run_WaitingToDepartCommand() {
            OldBookingClientStatus = "WT";
            ResetData();
            if (PassengerInfoModel.GetPassengerDetailsResult.wIsWaiting == 'N') {
                IsWaitingToDepartVisible = true;
                PassengerInfoModel.GetPassengerDetailsResult.wIsWaiting = 'Y';
            } else {
                IsWaitingToDepartVisible = false;
                PassengerInfoModel.GetPassengerDetailsResult.wIsWaiting = 'N';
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
            base.Run_WaitingToDepartCommand();
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.UCPASSENGERINFO;
            ModuleTitle = ViewModelCode.UCPASSENGERINFO;
            TitleName = Lang.wClientInfo;
            if (!string.IsNullOrEmpty(BookingClientStatus)) {
                /*------- Status Management Comman Code Started ----*/
                if (ParamIn.bMsg != null)
                    if (ParamIn.bMsg == BookingType.AIRTICKET.ToString())
                        ParentBookingType = BookingType.AIRTICKET;
                    else if (ParamIn.bMsg == BookingType.PRIVATEPLANE.ToString())
                        ParentBookingType = BookingType.PRIVATEPLANE;
                    else if (ParamIn.bMsg == BookingType.CHECKINSERVICE.ToString())
                        ParentBookingType = BookingType.CHECKINSERVICE;
                    else if (ParamIn.bMsg == BookingType.HELI.ToString())
                        ParentBookingType = BookingType.HELI;
                    else if (ParamIn.bMsg == BookingType.PICKUPSERVICE.ToString())
                        ParentBookingType = BookingType.PICKUPSERVICE;
                TypeOfBooking = BookingType.PASSENGER;
                BookingStatus = BookingClientStatus;
                if (ParentBookingType == BookingType.VISA || ParentBookingType == BookingType.PICKUPSERVICE)
                    IsChangeOrderVisible = false;
                UpdateActionBarStausButtonHandler();
                /*------- Status Management Comman Code Ended ----*/
            }
            base.Set_ViewModel();
            if ((ParentBookingType == BookingType.AIRTICKET || ParentBookingType == BookingType.HELI) && BookingStatus == "C") {
                Set_CommandEnable(CommandLst.Ext4Command, false);
            }
        }
        #endregion OVERRIDE FUNCTIONS

        #region EVENTS
        private void UcAgentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "AgentData") {
                if (sender != null) {
                    if (UcAgentVM.AgentData != null && UcAgentVM.AgentData.wAgentCodeIn != null) {
                        LoadPerson(UcAgentVM.AgentData.wAgentCodeIn);
                    } else {
                        ClientLst = new ObservableCollection<GetPerson_BookingResult>();
                        PersonTravelDocListResult = new ObservableCollection<GetPersonTravelDocListResult>();
                    }
                }
            }
        }

        private void UcRouteDetailsVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "IsCheckWaiting" && BookingType == BookingType.AIRTICKET) {
                PassengerInfoModel = (UcPassengerInfoModel)RollsMary.Share.Utils.CloneObject(PassengerInfoLst.LastOrDefault());
                if (PassengerInfoModel.UcAirTicketRouteModelList != null) {
                    PassengerInfoModel.UcAirTicketRouteModelList = PassengerInfoModel.UcAirTicketRouteModelList.Select(x => {
                        var item = new UcAirTicketRouteModel();
                        //小单航线修改会影响到大单航线，因为传过来的是大单航线的引用
                        //此处Copy一个副本到小单
                        RollsMary.Share.Utils.CopyClassProperties(x, ref item);
                        //小单的wTypeRid需要跟Passenger的一致（因为传过来的值是大单数据，它跟的是大单的wTypeRid）
                        item.wTypeRid = PassengerInfoModel.wPassengerSeqNo;
                        //此标志为小单的航线资料
                        item.wType = BookingType.PASSENGER.ToString();
                        item.wIsWaiting = UcRouteDetailsVM.AirRouteLst?.Where(i => i.wLine == item.wLine).ToList().FirstOrDefault()?.wIsWaiting ?? x.wIsWaiting;
                        item.wExpiryDt = UcRouteDetailsVM.AirRouteLst?.Where(i => i.wLine == item.wLine).ToList().FirstOrDefault()?.wExpiryDt ?? x.wExpiryDt;
                        item.IsWtAndExpiryDtVisible = true;
                        item.IsWtAndExpiryDtEnable = true;
                        item.IsExpiryDtVisible = item.wIsWaiting == 'Y' ? true : false;
                        return item;
                    }).ToList();
                }
                UcRouteDetailsVM.AirRouteLst = new ObservableCollection<UcAirTicketRouteModel>(PassengerInfoModel.UcAirTicketRouteModelList.OrderBy(x => x.wLine));

                foreach (var tmpLst in UcRouteDetailsVM.AirRouteLst) {
                    foreach (var tmpOldLst in OldAirTicketRoutesResultList) {
                        if (tmpLst.RowID == tmpOldLst.RowID && tmpLst.wIsWaiting != tmpOldLst.wIsWaiting) {//待飛的checkbox有改動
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
                        } else {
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
        #endregion EVENTS

        #region ASYNC CALLS
        private async void GetPriceCostAndHandlingFee() {
            if ((!IsChangeOrder) && (PassengerInfoModel.GetPassengerDetailsResult.wChangeOrderCount <= 0) && (BookingClientStatus == null || !(BookingClientStatus.ToLower().Equals("co")))) {
                if (wDepartDt != null && wDepartDt != DateTime.MinValue && RouteRid > 0) {
                    GetPriceCostAndHandlingFeeRt _rt = new GetPriceCostAndHandlingFeeRt() {
                        pRouteRid = RouteRid,
                        pDepartureDate = wDepartDt
                    };
                    GetPriceCostAndHandlingFeeRp _u = await __repository.GetPriceCostAndHandlingFee(_rt);
                    if (_u.msg == "OK" && _u.wRecordCount > 0) {
                        GetPriceCostAndHandlingFeeResult = _u.wLst[0];
                        if (GetPriceCostAndHandlingFeeResult.wAmount >= 0) {
                            if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                                UnitPrice = GetPriceCostAndHandlingFeeResult.wAmount;
                            }
                        } else {
                            ShowMessage(DialogType.Caution, Lang.msgUpdatePriceCostOnSettingPageFirst);
                            GetPriceCostAndHandlingFeeResult = null;
                        }
                    } else {
                        ShowMessage(DialogType.Caution, Lang.msgUpdatePriceCostOnSettingPageFirst);
                        GetPriceCostAndHandlingFeeResult = null;
                    }
                }
            }
        }

        private async void LoadCasinoList(long wPersonRID) {
            if (CasinoCardList == null)
                CasinoCardList = new ObservableCollection<Option>();
            CasinoCardList.Clear();
            var objPersonRt = new GetCasinoByPersonRt {
                pPersonRID = wPersonRID
            };
            GetCasinoByPersonRp _rp = await __repository.GetCasinoByPersonAsync(objPersonRt);
            if (_rp.msg.Equals("OK") && _rp.wRecordCount > 0) {
                foreach (GetCasinoByPersonResult result in _rp.wLst)
                    CasinoCardList.Add(new Option { Title = result.wCardNo, Key = result.RowID.ToString() });
            }
        }
        #endregion ASYNC CALLS

        #region PRIVATE FUNCTIONS

        private static void ReduceImageSizeToThumbnail(BitmapImage _img, int height) {
            _img.DecodePixelHeight = height;
        }

        private void AddClient() {
            ModelBase _param = new ModelBase() { bData = new GetPerson_BookingResult() { wAgentCodeIn = PassengerInfoModel.ReqAgentCodeIn.ToString() }, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.PERSONDTL };
            CreatePopup("CRM.Master.dll", "CRM.Master.View.PersonDtlView", "PersonDtlView", _param, true, ActionType.INSERT, true, false);
            List<string> SelectedTravelDocIdForEditClient = new List<string>();
            if (PersonTravelDocListResult != null && PersonTravelDocListResult.Count > 0)
                SelectedTravelDocIdForEditClient = PersonTravelDocListResult.Where(p => p.IsSelected == "Y").Select(p => p.RowID.ToString()).ToList();

            long _previousValue = 0;
            if (ClientId > 0) {
                _previousValue = ClientId;
            }
            LoadPerson(PassengerInfoModel.ReqAgentCodeIn.ToString());
            ClientId = _previousValue;

            if (ClientLst != null && ClientLst.Where(obj => obj.RowID == ClientId).Count() == 0) {
                ClientId = -1;
                PersonTravelDocListResult = new ObservableCollection<GetPersonTravelDocListResult>();
            }

            if (PersonTravelDocListResult != null && PersonTravelDocListResult.Count > 0)
                PersonTravelDocListResult.ToList().ForEach(x => x.IsSelected = "N");

            if (SelectedTravelDocIdForEditClient != null && SelectedTravelDocIdForEditClient.Count > 0 && PersonTravelDocListResult != null && PersonTravelDocListResult.Count > 0) {
                foreach (GetPersonTravelDocListResult item in PersonTravelDocListResult) {
                    if (SelectedTravelDocIdForEditClient.Contains(item.RowID.ToString())) {
                        item.IsSelected = "Y";
                    }
                }
            }

            if (IsSelectAllVisible && PersonTravelDocListResult.Where(p => p.IsSelected == "Y") != null && PersonTravelDocListResult.Where(p => p.IsSelected == "Y").ToList().Count > 1)
                IsAllTravelDocSelected = PersonTravelDocListResult.Where(p => p.IsSelected == "Y").ToList().Count == PersonTravelDocListResult.Count ? "Y" : "N";
        }

        private void AddedDocument(GetPersonTravelDocListResult pDocument) {
            //SelectedImageList.Clear();
            //for (int i = 0; l && i < tempLst.Length; i++) {
            if (tempLst != null && tempLst.Length > 0 && pDocument != null) {
                foreach (var s in tempLst) {
                    if (s.RowID == pDocument.RowID) {
                        pDocument = s;
                        if (pDocument != null && pDocument.wDocExtension != null) {
                            string _extension = pDocument.wDocExtension.ToLower();

                            try {
                                Image = new BitmapImage();
                                BitmapImage _img = new BitmapImage();

                                var _imgFile = new Image();
                                IsImageAvailableToShow = false;

                                //null值判断
                                if (_extension.Equals("pdf")) {
                                    _imgFile = new Image {
                                        Source = new BitmapImage(
                                        new Uri(
                                        "pack://application:,,,/RollsMary.Share;Component/Resources/Images/FileFormatPdf.png"))
                                    };
                                    _img = _imgFile.Source as BitmapImage;
                                    Image = _img;
                                    ImageHeight = 80;
                                    ImageWidth = 80;
                                } else if (_extension.Equals("doc") || _extension.Equals("docx")) {
                                    _imgFile = new Image {
                                        Source = new BitmapImage(
                                       new Uri(
                                       "pack://application:,,,/RollsMary.Share;Component/Resources/Images/FileFormatDoc.png"))
                                    };
                                    _img = _imgFile.Source as BitmapImage;
                                    Image = _img;
                                    ImageHeight = 80;
                                    ImageWidth = 80;
                                } else {
                                    __fileData = pDocument.wFileData.ToArray();
                                    MemoryStream ms = new MemoryStream(__fileData);
                                    ms.Seek(0, SeekOrigin.Begin);
                                    _img.BeginInit();
                                    _img.StreamSource = ms;
                                    _img.EndInit();
                                    Image = _img;
                                    ImageHeight = 150;
                                    ImageWidth = 300;
                                }
                                //if (!SelectedImageList.Any(x => x.Id == pDocument.RowID))
                                SelectedImageList.Add(new ImageExtension(pDocument.RowID, Image, ImageWidth, ImageHeight, pDocument));
                            } catch (Exception ex) {
                                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "LoadImage ", ParamIn.bActionType.ToString(), ex.Message));
                            }
                        } else {
                            Image = null;
                            IsImageAvailableToShow = true;
                        }
                    } else {
                        Image = null;
                        IsImageAvailableToShow = true;
                    }
                }
            } else {
                Image = null;
                IsImageAvailableToShow = true;
            }
        }

        private void AddPersonTravelDoc() {
            if (ClientId <= 0) {
                ShowMessage(DialogType.Caution, "Please select client name.");
                return;
            }
            GetPersonTravelDocListResult result = new GetPersonTravelDocListResult();
            if (ClientData != null) {
                result.wCName = ClientData.wCName;
                result.wEName = ClientData.wEName;
                result.wPersonRID = ClientData.RowID;
                result.wAgentCodeIn = ClientData.wAgentCodeIn;
            }
            ModelBase _param = new ModelBase() { bData = result, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.PERSONTRAVELDOCDTL };
            CreatePopup(typeof(PersonTravelDocDtlView), "PersonTravelDocDtlView", _param, true, ActionType.UPDATE);
        }
        private void EditPassengerInfo(object pRecord) {
            GetPersonTravelDocListResult _personTravelResultData = new GetPersonTravelDocListResult();
            _personTravelResultData = pRecord as GetPersonTravelDocListResult;
            ModelBase _param = new ModelBase() { bData = _personTravelResultData, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.PERSONTRAVELDOCDTL };
            CreatePopup(typeof(PersonTravelDocDtlView), "PersonTravelDocDtlView", _param, true, ActionType.UPDATE);
        }

        private bool CheckAirTicket() {
            if (OldPassengerInfoModel.GetPassengerDetailsResult.wCost != PassengerInfoModel.GetPassengerDetailsResult.wCost)
                return true;
            else if (OldPassengerInfoModel.GetPassengerDetailsResult.wAmount != PassengerInfoModel.GetPassengerDetailsResult.wAmount)
                return true;
            if (OldPassengerInfoModel.GetPassengerDetailsResult.wClientTicketNo != PassengerInfoModel.GetPassengerDetailsResult.wClientTicketNo)
                return true;
            else if (OldPassengerInfoModel.GetPassengerDetailsResult.WOrderNo != PassengerInfoModel.GetPassengerDetailsResult.WOrderNo)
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
                } else if (ComparePassengerRouteChanges()) {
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
            if (OldPassengerInfoModel.GetPassengerDetailsResult.wClientTicketNo != AirTicketNo)
                return true;
            if (PassengerDetailsData != null && OldPassengerInfoModel.GetPassengerDetailsResult.wAirlineId != PassengerDetailsData.wAirline)
                return true;
            if (OldPassengerInfoModel.GetPassengerDetailsResult.wArrivalTime != wDepartDt)
                return true;
            if (PassengerDetailsData != null && OldPassengerInfoModel.GetPassengerDetailsResult.wDepartFlightNo != PassengerDetailsData.wDepartFlightNo)
                return true;
            if (PassengerDetailsData != null && OldPassengerInfoModel.GetPassengerDetailsResult.wDestination != PassengerDetailsData.wArrivalTerminal)
                return true;
            if (PassengerDetailsData != null && OldPassengerInfoModel.GetPassengerDetailsResult.wCheckInServiceOrderNo != PassengerDetailsData.wOrderNo)
                return true;

            return false;
        }

        private bool CheckCommon() {
            if (OldPassengerInfoModel.GetPassengerDetailsResult.wRemark != PassengerInfoModel.GetPassengerDetailsResult.wRemark)
                return true;
            else if (OldPassengerInfoModel.GetPassengerDetailsResult.wPersonRid != ClientId)
                return true;
            else if (!string.IsNullOrEmpty(BookingClientStatus) && OldPassengerInfoModel.GetPassengerDetailsResult.wPassengerBookingStatus != BookingClientStatus)
                return true;
            return false;
        }

        private bool CheckDuplicatePassengerTicketNo() {
            bool _return = false;
            if (PassengerInfoModel.ClientAirTicketNoList != null && PassengerInfoModel.ClientAirTicketNoList.Count > 0) {
                _return = PassengerInfoModel.ClientAirTicketNoList.Contains(PassengerInfoModel.GetPassengerDetailsResult.wClientTicketNo);
            }
            if (!_return) {
                GetPassengerDuplicateValuesRt _req = new GetPassengerDuplicateValuesRt() {
                    pBookingType = BookingType.AIRTICKET.ToString(),
                    pPassengerRid = PassengerInfoModel.GetPassengerDetailsResult.RowID,
                    pColumnName = "wClientTicketNo",
                    pValue = PassengerInfoModel.GetPassengerDetailsResult.wClientTicketNo
                };
                GetPassengerDuplicateValuesRp _res = __repository.GetPassengerDuplicateValues(_req);
                if (_res.msg == "OK") {
                    _return = (_res.wLst != null && _res.wLst.Count() > 0);
                }
            }
            return _return;
        }

        private bool CheckHeli() {
            if (wDepartDt != PassengerInfoModel.GetPassengerDetailsResult.wTakeOffDt ||
                UnitPrice != PassengerInfoModel.wTicketPrice ||
                RouteRid != (PassengerInfoModel.GetPassengerDetailsResult.wRouteRid.Equals(0) ? -1 : PassengerInfoModel.GetPassengerDetailsResult.wRouteRid)) {
                return true;
            }
            return false;
        }

        private void CheckPassengerRouteChanges() {
            if (__passengerRouteList == null)
                __passengerRouteList = new List<GetAirTicketRouteLstResult>();
            bool _isChanged = false;
            if (__passengerRouteList != null && UcRouteDetailsVM.AirRouteLst != null) {
                if (__passengerRouteList.Count != UcRouteDetailsVM.AirRouteLst.Count) {
                    _isChanged = true;
                } else {
                    foreach (UcAirTicketRouteModel item in UcRouteDetailsVM.AirRouteLst) {
                        GetAirTicketRouteLstResult airTicketRoute = __passengerRouteList.Find(x => x.wLine == item.wLine);
                        if (airTicketRoute != null) {
                            if (airTicketRoute.wAirline != item.wAirline) {
                                _isChanged = true;
                                break;
                            } else if (airTicketRoute.wArrivalAirportRid != item.wArrivalAirportRid) {
                                _isChanged = true;
                                break;
                            } else if (airTicketRoute.wArrivalDt != item.wArrivalDt) {
                                _isChanged = true;
                                break;
                            } else if (airTicketRoute.wTakeOffDt != item.wTakeOffDt) {
                                _isChanged = true;
                                break;
                            } else if (airTicketRoute.wClassCd != item.wClassCd) {
                                _isChanged = true;
                                break;
                            } else if (airTicketRoute.wDepartFlightNo != item.wDepartFlightNo) {
                                _isChanged = true;
                                break;
                            } else if (airTicketRoute.wDepartureAirportRid != item.wDepartureAirportRid) {
                                _isChanged = true;
                                break;
                            } else if (airTicketRoute.wDepartureTerminal != item.wDepartureTerminal) {
                                _isChanged = true;
                                break;
                            } else if (airTicketRoute.wArrivalTerminal != item.wArrivalTerminal) {
                                _isChanged = true;
                                break;
                            } else if (airTicketRoute.wFlightType != item.wFlightType) {
                                _isChanged = true;
                                break;
                            } else if (airTicketRoute.wIsReturn != item.wIsReturn) {
                                _isChanged = true;
                                break;
                            } else if (airTicketRoute.wPNRNo != item.wPNRNo) {
                                _isChanged = true;
                                break;
                            } else if ((airTicketRoute.wTakeOffDt > DateTime.MinValue || item.wTakeOffDt > DateTime.MinValue) && airTicketRoute.wTakeOffDt != item.wTakeOffDt) {
                                _isChanged = true;
                                break;
                            } else if ((airTicketRoute.wArrivalDt > DateTime.MinValue || item.wArrivalDt > DateTime.MinValue) && airTicketRoute.wArrivalDt != item.wArrivalDt) {
                                _isChanged = true;
                                break;
                            } else if (airTicketRoute.wIsReturn != item.wIsReturn) {
                                _isChanged = true;
                                break;
                            }
                        }
                    }
                }
                if (_isChanged) {
                    foreach (var _item in UcRouteDetailsVM.AirRouteLst) {
                        _item.wType = BookingType.PASSENGER.ToString();// Asign wType As Passenger
                        _item.wTypeRid = PassengerInfoModel.GetPassengerDetailsResult.RowID;
                    }
                } else
                    UcRouteDetailsVM.AirRouteLst.Clear();
            }
        }

        private bool CheckRoomBooking() {
            if (OldPassengerInfoModel.GetPassengerDetailsResult.wCasinoCardRid != PassengerInfoModel.GetPassengerDetailsResult.wCasinoCardRid)
                return true;
            return false;
        }

        private void CheckSelectedDocument() {
            OldSelectedTravelDocIds = new List<string>();
            if (PassengerInfoModel.SetPassengerTravelDocResult != null && PassengerInfoModel.SetPassengerTravelDocResult.Count > 0) {
                if (PersonTravelDocListResult != null && PersonTravelDocListResult.Count > 0) {
                    foreach (var item in PersonTravelDocListResult) {
                        item.IsSelected = "N";
                    }
                    foreach (SetPassengerTravelDocResult item in PassengerInfoModel.SetPassengerTravelDocResult) {
                        GetPersonTravelDocListResult _doc = PersonTravelDocListResult.ToList().Find(x => x.RowID == item.wPersonTravelDocRid);
                        if (_doc != null) {
                            _doc.IsSelected = "Y";
                            OldSelectedTravelDocIds.Add(_doc.RowID.ToString());
                        }
                    }
                }
            } else if (SelectedTravelDocIds != null && SelectedTravelDocIds.Count > 0) {
                OldSelectedTravelDocIds = new List<string>(SelectedTravelDocIds);
            }
        }

        private bool CheckTravelDocSelection() {
            if (PersonTravelDocListResult != null && PersonTravelDocListResult.Count > 0) {
                SelectedTravelDocIds = PersonTravelDocListResult.Where(p => p.IsSelected == "Y").Select(p => p.RowID.ToString()).ToList();
                var firstNotSecond = OldSelectedTravelDocIds.Except(SelectedTravelDocIds).ToList();
                var secondNotFirst = SelectedTravelDocIds.Except(OldSelectedTravelDocIds).ToList();
                return !firstNotSecond.Any() && !secondNotFirst.Any();
            }
            return true;
        }

        private bool CheckVisa() {
            if (OldPassengerInfoModel.GetPassengerDetailsResult.wApplicationType != PassengerInfoModel.GetPassengerDetailsResult.wApplicationType)
                return true;
            if (OldPassengerInfoModel.GetPassengerDetailsResult.wApplicationStatus != PassengerInfoModel.GetPassengerDetailsResult.wApplicationStatus)
                return true;
            if (OldPassengerInfoModel.GetPassengerDetailsResult.wAmount != PassengerInfoModel.GetPassengerDetailsResult.wAmount)
                return true;
            return false;
        }

        private void ClearAllData() {
            PersonTravelDocListResult = new ObservableCollection<GetPersonTravelDocListResult>();
            SelectedImageList = new ObservableCollection<ImageExtension>();
            ClientId = 0;
            //IsClientListEnable = true;
            IsNewCheckInServiceRecord = true;
            PassengerDetailsData = new GetPassengerDetailsByAirTicketNoResult();
            wDepartDt = DateTime.MinValue;
            UcAgentVM.AgentData = null;
            UcAgentVM.wAgentCode = string.Empty;
            UcAgentVM.wAgentCName = string.Empty;
            ClientLst = new ObservableCollection<GetPerson_BookingResult>();
        }

        private bool ComparePassengerRouteChanges() {
            bool _isChanged = false;
            if (OldAirTicketRoutesResultList != null) {
                if (OldAirTicketRoutesResultList.Count != UcRouteDetailsVM.AirRouteLst.Count) {
                    _isChanged = true;
                } else {
                    foreach (UcAirTicketRouteModel item in UcRouteDetailsVM.AirRouteLst) {
                        UcAirTicketRouteModel airTicketRoute = OldAirTicketRoutesResultList.ToList().Find(x => x.wLine == item.wLine);
                        if (airTicketRoute != null) {
                            if (airTicketRoute.wAirline != item.wAirline) {
                                _isChanged = true;
                                break;
                            } else if (airTicketRoute.wArrivalAirportRid != item.wArrivalAirportRid) {
                                _isChanged = true;
                                break;
                            } else if (airTicketRoute.wArrivalDt != item.wArrivalDt) {
                                _isChanged = true;
                                break;
                            } else if (airTicketRoute.wTakeOffDt != item.wTakeOffDt) {
                                _isChanged = true;
                                break;
                            } else if (airTicketRoute.wClassCd != item.wClassCd) {
                                _isChanged = true;
                                break;
                            } else if (airTicketRoute.wDepartFlightNo != item.wDepartFlightNo) {
                                _isChanged = true;
                                break;
                            } else if (airTicketRoute.wDepartureAirportRid != item.wDepartureAirportRid) {
                                _isChanged = true;
                                break;
                            } else if (airTicketRoute.wDepartureTerminal != item.wDepartureTerminal) {
                                _isChanged = true;
                                break;
                            } else if (airTicketRoute.wArrivalTerminal != item.wArrivalTerminal) {
                                _isChanged = true;
                                break;
                            } else if (airTicketRoute.wFlightType != item.wFlightType) {
                                _isChanged = true;
                                break;
                            } else if (airTicketRoute.wIsReturn != item.wIsReturn) {
                                _isChanged = true;
                                break;
                            } else if (airTicketRoute.wPNRNo != item.wPNRNo) {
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

        private ObservableCollection<UcAirTicketRouteModel> CreateRouteList(List<GetAirTicketRouteLstResult> pList) {
            UcAirTicketRouteModel _routeModel = null;
            ObservableCollection<UcAirTicketRouteModel> _airTicketRoutesResultList = new ObservableCollection<UcAirTicketRouteModel>();
            foreach (GetAirTicketRouteLstResult item in pList) {
                _routeModel = new UcAirTicketRouteModel();
                RollsMary.Share.Utils.CopyClassProperties(item, ref _routeModel);
                _routeModel.RowID = item.RowID;
                _routeModel.IsVisibleDeleteBtn = _airTicketRoutesResultList.Count > 1;

                if (BookingFlightTypeName != null && BookingFlightTypeName == BookingFlightType.ROUND.ToString())
                    _routeModel.IsEnableReturnBtn = false;
                else
                    _routeModel.IsEnableReturnBtn = _airTicketRoutesResultList.Count >= 1;

                _airTicketRoutesResultList.Add(_routeModel);
            }
            _airTicketRoutesResultList.OrderBy(x => x.wLine);
            return _airTicketRoutesResultList;
        }

        private void DisplayStatus() {
            if (!string.IsNullOrEmpty(BookingClientStatus)) {
                if (BookingClientStatus == "A" || BookingClientStatus == "T") {
                    mCRMLookupModel result = __commonStatusList.Find(x => x.wCode == BookingClientStatus);
                    if (result != null)
                        ClientStatusName = result.wTitle;
                } else {
                    if ((BookingClientStatus == "CL" || BookingClientStatus == "UQ" || BookingClientStatus == "RF") &&
                        (BookingType == BookingType.FERRY || BookingType == BookingType.PRIVATEPLANE || BookingType == BookingType.CHECKINSERVICE
                        || BookingType == BookingType.HOTEL || BookingType == BookingType.PICKUPSERVICE || BookingType == BookingType.TOURGUIDE
                        || BookingType == BookingType.TRAVEL_PACKAGE)) {
                        Option clstatus = __clientStatusList.ToList().Find(x => x.Key == "CL");
                        if (clstatus != null)
                            ClientStatusName = clstatus.Title;
                    } else if ((BookingClientStatus == "CL" || BookingClientStatus == "UQ") &&
                         (BookingType == BookingType.VISA || BookingType == BookingType.HELI || BookingType == BookingType.AIRTICKET)) {
                        Option clstatus = __clientStatusList.ToList().Find(x => x.Key == "CL");
                        if (clstatus != null)
                            ClientStatusName = clstatus.Title;
                    } else {
                        Option result = __clientStatusList.ToList().Find(x => x.Key == BookingClientStatus);
                        if (result != null)
                            ClientStatusName = result.Title;
                    }
                }
            }
        }

        private void EditClient() {
            GetPersonRt request = new GetPersonRt() {
                pwAgentCodeIn = PassengerInfoModel.ReqAgentCodeIn.ToString(),
                pwAgentCode = "",
                pwCName = ClientData == null ? null : ClientData.wCName,
                pwRole = "",
                pwStatus = ' ',
                pwLangCd = LoginInfo.wUsrSysLang,
                pwIsCompanyAgentCode = false
            };

            var response = __repository.GetPersonAuth(request);

            if (response.msg == "OK") {
                GetPersonAuth_BookingResult data = new GetPersonAuth_BookingResult();
                if (ClientData != null) {
                    data = response.wLst.Where(ls => ls.RowID == ClientData.RowID).FirstOrDefault();
                }
                ModelBase _param = new ModelBase() { bData = data, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.PERSONDTL };
                //ModelBase _param = new ModelBase() { bData = response.wLst.FirstOrDefault(), bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.PERSONDTL };
                List<string> SelectedTravelDocIdForEditClient = new List<string>();
                if (PersonTravelDocListResult != null && PersonTravelDocListResult.Count > 0)
                    SelectedTravelDocIdForEditClient = PersonTravelDocListResult.Where(p => p.IsSelected == "Y").Select(p => p.RowID.ToString()).ToList();

                CreatePopup("CRM.Master.dll", "CRM.Master.View.PersonDtlView", "PersonDtlView", _param, true, ActionType.UPDATE);
                long _previousValue = 0;
                if (ClientId > 0) {
                    _previousValue = ClientId;
                }
                LoadPerson(PassengerInfoModel.ReqAgentCodeIn.ToString());
                ClientId = _previousValue;
                if (ClientLst != null && ClientLst.Where(obj => obj.RowID == ClientId).Count() == 0) {
                    ClientId = -1;
                    PersonTravelDocListResult = new ObservableCollection<GetPersonTravelDocListResult>();
                }

                if (PersonTravelDocListResult != null && PersonTravelDocListResult.Count > 0)
                    PersonTravelDocListResult.ToList().ForEach(x => x.IsSelected = "N");

                if (SelectedTravelDocIdForEditClient != null && SelectedTravelDocIdForEditClient.Count > 0 && PersonTravelDocListResult != null && PersonTravelDocListResult.Count > 0) {
                    foreach (GetPersonTravelDocListResult item in PersonTravelDocListResult) {
                        if (SelectedTravelDocIdForEditClient.Contains(item.RowID.ToString())) {
                            item.IsSelected = "Y";
                        }
                    }
                }

                if (PersonTravelDocListResult.Where(p => p.IsSelected == "Y") != null && PersonTravelDocListResult.Where(p => p.IsSelected == "Y").ToList().Count > 1)
                    IsAllTravelDocSelected = PersonTravelDocListResult.Where(p => p.IsSelected == "Y").ToList().Count == PersonTravelDocListResult.Count ? "Y" : "N";
            }
        }

        private GetPassengerDetailsByBookingId_BookingResult GetPassengerDetails() {
            GetPassengerDetailsByBookingId_BookingResult _getPassengerDetailsResult = new GetPassengerDetailsByBookingId_BookingResult();
            if (PassengerInfoModel.GetPassengerDetailsResult != null) {
                _getPassengerDetailsResult.wCrtDt = RollsMary.Share.Utils.Now;
                _getPassengerDetailsResult.wCrtBy = base.UpdateUserRid ?? 0;
                _getPassengerDetailsResult.wBookingRid = PassengerInfoModel.BookingRid;
                _getPassengerDetailsResult.RowID = PassengerInfoModel.GetPassengerDetailsResult.RowID;
                _getPassengerDetailsResult.wApplicationStatus = PassengerInfoModel.GetPassengerDetailsResult.wApplicationStatus;
                _getPassengerDetailsResult.wApplicationType = PassengerInfoModel.GetPassengerDetailsResult.wApplicationType;
                _getPassengerDetailsResult.wAmount = PassengerInfoModel.GetPassengerDetailsResult.wAmount;
                _getPassengerDetailsResult.wCost = PassengerInfoModel.GetPassengerDetailsResult.wCost;
                _getPassengerDetailsResult.wIsValidDateLessThanSixMnth = PassengerInfoModel.GetPassengerDetailsResult.wIsValidDateLessThanSixMnth;
                _getPassengerDetailsResult.wStatus = PassengerInfoModel.GetPassengerDetailsResult.wStatus;
                _getPassengerDetailsResult.wRefRid = PassengerInfoModel.GetPassengerDetailsResult.wRefRid;
                _getPassengerDetailsResult.wCasinoCardRid = PassengerInfoModel.GetPassengerDetailsResult.wCasinoCardRid;
                _getPassengerDetailsResult.wPassengerSeqNo = PassengerInfoModel.GetPassengerDetailsResult.wPassengerSeqNo;
                _getPassengerDetailsResult.wChangeOrderCount = PassengerInfoModel.GetPassengerDetailsResult.wChangeOrderCount;
                _getPassengerDetailsResult.wRemark = PassengerInfoModel.GetPassengerDetailsResult.wRemark == null ? string.Empty : PassengerInfoModel.GetPassengerDetailsResult.wRemark;
            }
            _getPassengerDetailsResult.wRefNo = PassengerInfoModel.GetPassengerDetailsResult.wRefNo == null ? string.Empty : PassengerInfoModel.GetPassengerDetailsResult.wRefNo;
            _getPassengerDetailsResult.wIsWaiting = PassengerInfoModel.GetPassengerDetailsResult.wIsWaiting == 'Y' ? 'Y' : 'N';
            _getPassengerDetailsResult.wClientTicketNo = PassengerInfoModel.GetPassengerDetailsResult.wClientTicketNo;
            _getPassengerDetailsResult.wUpdDt = RollsMary.Share.Utils.Now;
            _getPassengerDetailsResult.wUpdBy = (long)LoginInfo.wUserRid;
            _getPassengerDetailsResult.wCName = ClientData.wCName;
            _getPassengerDetailsResult.wEName = ClientData.wEName;
            _getPassengerDetailsResult.wBirthdate = ClientData.wBirthdate;
            _getPassengerDetailsResult.wNickname = ClientData.wNickname;
            _getPassengerDetailsResult.wPersonRole = ClientData.wRoleName;
            _getPassengerDetailsResult.wGender = ClientData.wGender;
            _getPassengerDetailsResult.wExpiryDt = PassengerInfoModel.GetPassengerDetailsResult.wExpiryDt;
            // Keep original action for air ticket / heli identification
            _getPassengerDetailsResult.wPassengerBookingStatus = string.IsNullOrEmpty(OldBookingClientStatus) ? BookingClientStatus : OldBookingClientStatus;
            _getPassengerDetailsResult.wPersonRid = (long)ClientId;
            if (UcAgentVM.AgentData != null) {
                _getPassengerDetailsResult.wAgentCode_Display = UcAgentVM.AgentData.wAgentCode_Display;
                _getPassengerDetailsResult.wRequesterAcc = Convert.ToInt64(UcAgentVM.AgentData.wAgentCodeIn);
            }
            //_getPassengerDetailsResult.wAgentCode_Display = ReqAgentCode;
            if (BookingType == BookingType.CHECKINSERVICE || BookingType == BookingType.PICKUPSERVICE) {
                if (wDepartDt != null && wDepartDt != DateTime.MinValue) {
                    _getPassengerDetailsResult.wTakeOffDt = wDepartDt;
                }
                //由於相關機票編號不是必填, 所以要check null
                if (PassengerDetailsData != null) {
                    _getPassengerDetailsResult.wAirlineId = string.IsNullOrWhiteSpace(PassengerDetailsData.wAirline) ? string.Empty : PassengerDetailsData.wAirline;
                    _getPassengerDetailsResult.wDepartFlightNo = string.IsNullOrWhiteSpace(PassengerDetailsData.wDepartFlightNo) ? string.Empty : PassengerDetailsData.wDepartFlightNo;
                    _getPassengerDetailsResult.wDestination = string.IsNullOrWhiteSpace(PassengerDetailsData.wArrivalTerminal) ? string.Empty : PassengerDetailsData.wArrivalTerminal;
                    _getPassengerDetailsResult.wCheckInServiceBookingRid = BookingType == BookingType.CHECKINSERVICE ? PassengerInfoModel.BookingRid : -1;
                    _getPassengerDetailsResult.wAirTicketGroupBookingRid = (!(PassengerDetailsData.wBookingRid > 0)) ? -1 : 0;
                    _getPassengerDetailsResult.wAirTicketBookingRid = PassengerDetailsData.RowID;
                    _getPassengerDetailsResult.wType = BookingType == BookingType.CHECKINSERVICE ? PASSENGER_TYPE.CHECKIN_SERVICE : PASSENGER_TYPE.PICKUPSERVICE;
                    _getPassengerDetailsResult.wClientTicketNo = string.IsNullOrWhiteSpace(AirTicketNo) ? string.Empty : AirTicketNo;
                    _getPassengerDetailsResult.wCheckInServiceOrderNo = string.IsNullOrWhiteSpace(PassengerDetailsData.wOrderNo) ? string.Empty : PassengerDetailsData.wOrderNo;
                    _getPassengerDetailsResult.wIsValidDateLessThanSixMnth = 'N';
                }
            } else if (BookingType == BookingType.AIRTICKET) {
                _getPassengerDetailsResult.wType = PASSENGER_TYPE.AIRTICKET;
                _getPassengerDetailsResult.wChangeOrderCount = PassengerInfoModel.GetPassengerDetailsResult.wChangeOrderCount;
            } else if (BookingType == BookingType.HELI) {
                _getPassengerDetailsResult.wType = PASSENGER_TYPE.HELI;
                _getPassengerDetailsResult.wChangeOrderCount = PassengerInfoModel.GetPassengerDetailsResult.wChangeOrderCount;
                _getPassengerDetailsResult.wTakeOffDt = wDepartDt;
                _getPassengerDetailsResult.wRouteRid = RouteRid == 0 ? -1 : RouteRid;// PassengerInfoModel.GetPassengerDetailsResult.wRouteRid.Equals(0) ? -1 : PassengerInfoModel.GetPassengerDetailsResult.wRouteRid;
            } else if (BookingType == BookingType.FERRY) {
                _getPassengerDetailsResult.wType = PASSENGER_TYPE.FERRY;
            } else if (BookingType == BookingType.VISA) {
                _getPassengerDetailsResult.wType = PASSENGER_TYPE.VISA;
            } else if (BookingType == BookingType.PRIVATEPLANE) {
                _getPassengerDetailsResult.wType = PASSENGER_TYPE.PRIVATE_PLANE;
            } else if (BookingType == BookingType.HOTEL) {
                _getPassengerDetailsResult.wType = PASSENGER_TYPE.HOTEL;
            } else if (BookingType == BookingType.TRAVEL_PACKAGE) {
                _getPassengerDetailsResult.wType = PASSENGER_TYPE.TRAVEL_PACKAGE;
            }

            return _getPassengerDetailsResult;
        }

        private bool IsList(object pObj) {
            return pObj is IList && pObj.GetType().IsGenericType && pObj.GetType().GetGenericTypeDefinition().IsAssignableFrom(typeof(List<>));
        }

        private void KeepOldValues() {
            OldPassengerInfoModel = (UcPassengerInfoModel)RollsMary.Share.Utils.CloneObject(PassengerInfoModel);
            OldPassengerInfoModel.GetPassengerDetailsResult = (GetPassengerDetailsByBookingId_BookingResult)RollsMary.Share.Utils.CloneObject(PassengerInfoModel.GetPassengerDetailsResult);
            OldPassengerInfoModel.GetPassengerDetailsResult.wPersonRid = ClientId;
            if (BookingType == BookingType.PICKUPSERVICE || BookingType == BookingType.CHECKINSERVICE)
                OldPassengerInfoModel.GetPassengerDetailsResult.wClientTicketNo = AirTicketNo;

            if (PassengerDetailsData != null) {
                OldPassengerInfoModel.GetPassengerDetailsResult.wClientTicketNo = AirTicketNo;
                OldPassengerInfoModel.GetPassengerDetailsResult.wAirlineId = PassengerDetailsData.wAirline;
                OldPassengerInfoModel.GetPassengerDetailsResult.wDepartFlightNo = PassengerDetailsData.wDepartFlightNo;
                OldPassengerInfoModel.GetPassengerDetailsResult.wDestination = PassengerDetailsData.wArrivalTerminal;
                OldPassengerInfoModel.GetPassengerDetailsResult.wCheckInServiceOrderNo = PassengerDetailsData.wOrderNo;
                OldPassengerInfoModel.GetPassengerDetailsResult.wArrivalTime = wDepartDt;
            }
            OldPassengerInfoModel.GetPassengerDetailsResult.wPassengerBookingStatus = BookingClientStatus;
        }

        private void LoadAirportList() {
            GetAirportListForBookingRp _u = __repository.GetAirportList(new GetAirportListForBookingRt());
            __airportLst = new ObservableCollection<Option>();
            __airportLst.Add(new Option { Title = string.Empty, Key = " " });
            if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {
                foreach (GetAirportListForBookingResult result in _u.wLst.Where(obj => obj.wLangCd.ToLower() == LoginInfo.wUsrSysLang.ToLower() && obj.wStatus != 'T'))
                    __airportLst.Add(new Option { Title = result.wCode + ", " + (LoginInfo.wUsrSysLang.ToLower().Equals("zh-tw") ? result.wCName : result.wEName) + ", " + result.wCity, Key = result.RowID.ToString() });
            }
        }

        private void LoadAirTicketRoutesForPassengerType() {
            GetAirTicketRouteLstRt _req = new GetAirTicketRouteLstRt() {
                bLangCd = LoginInfo.wUsrSysLang,
                pStatus = 'A',
                pType = BookingType.PASSENGER.ToString(),
                pTypeRid = PassengerInfoModel.GetPassengerDetailsResult.RowID,
                pBookingRid = PassengerInfoModel.BookingRid
            };
            GetAirTicketRouteLstRp _getAirTicketRoutesRp = __repository.GetAirTicketRouteLst(_req);
            if (_getAirTicketRoutesRp.msg == "OK") {
                if (_getAirTicketRoutesRp.wLst != null && _getAirTicketRoutesRp.wLst.Count() > 0) {
                    if (_getAirTicketRoutesRp.wLst.ToList().FindAll(x => x.wType == BookingType.PASSENGER.ToString()).Count > 0) {
                        List<GetAirTicketRouteLstResult> _routeDetailsList = _getAirTicketRoutesRp.wLst.ToList().FindAll(x => x.wType == BookingType.PASSENGER.ToString());
                        if (_routeDetailsList != null && _routeDetailsList.Count > 0) {
                            _routeDetailsList.ForEach(x => x.wTypeRid = PassengerInfoModel.GetPassengerDetailsResult.wPassengerSeqNo.GetValueOrDefault(0));
                            UcRouteDetailsVM.AirRouteLst = CreateRouteList(_routeDetailsList);
                        }
                        __passengerRouteList = _getAirTicketRoutesRp.wLst.ToList().FindAll(x => x.wType == BookingType.AIRTICKET.ToString());
                        if (__passengerRouteList != null && __passengerRouteList.Count > 0)
                            __passengerRouteList.OrderBy(x => x.wLine);
                    } else {
                        __passengerRouteList = _getAirTicketRoutesRp.wLst.ToList();
                        if (__passengerRouteList != null && __passengerRouteList.Count > 0)
                            __passengerRouteList.OrderBy(x => x.wLine);
                        UcRouteDetailsVM.AirRouteLst = CreateRouteList(_getAirTicketRoutesRp.wLst.ToList());
                    }

                    //当前客户机票航线
                    if (UcRouteDetailsVM.AirRouteLst?.Any() == true) {
                        foreach (var item in UcRouteDetailsVM.AirRouteLst) {
                            item.SelectedDepartureAirport = this.__airportLst.FirstOrDefault(x => x.Key == item.wDepartureAirportRid.ToString());
                            item.SelectedArrivalAirport = this.__airportLst.FirstOrDefault(x => x.Key == item.wArrivalAirportRid.ToString());
                            item.SelectedAirline = Helper.Utils.GetLookupList("AIRLINES").FirstOrDefault(x => x.Key == item.wAirline.ToString());
                        }
                    }
                }
            }
        }
        private void LoadOldAirTicketRoutesResultList() {
            GetAirTicketRouteLstRt _req = new GetAirTicketRouteLstRt() {
                bLangCd = LoginInfo.wUsrSysLang,
                pStatus = 'A',
                pType = BookingType.PASSENGER.ToString(),
                pTypeRid = PassengerInfoModel.GetPassengerDetailsResult.RowID,
                pBookingRid = PassengerInfoModel.BookingRid
            };
            GetAirTicketRouteLstRp _getAirTicketRoutesRp = __repository.GetAirTicketRouteLst(_req);
            if (_getAirTicketRoutesRp.msg == "OK") {
                if (_getAirTicketRoutesRp.wLst != null && _getAirTicketRoutesRp.wLst.Count() > 0) {
                    OldAirTicketRoutesResultList = _getAirTicketRoutesRp.wLst.ToList().FindAll(x => x.wType == BookingType.PASSENGER.ToString())?.Select(x => {
                        var item = new UcAirTicketRouteModel();
                        RollsMary.Share.Utils.CopyClassProperties(x, ref item);
                        item.wTypeRid = item.wTypeRid;
                        item.wType = BookingType.PASSENGER.ToString();
                        item.wIsWaiting = x.wIsWaiting;
                        item.IsWtAndExpiryDtVisible = BookingClientStatus != "P" ? true : false;
                        item.IsWtAndExpiryDtEnable = PassengerInfoModel.BookingClientStatus == "RF" ? false : true;
                        return item;
                    }).ToList();
                }
            }
        }

        private void LoadCancelReasonAndCancelDate() {
            if (BookingClientStatus == "CL" || BookingClientStatus == "RF") {
                //扣数日期不使用取消扣数日期
                //UCDebitDateVM.wDebitDate = PassengerInfoModel.GetPassengerDetailsResult.wCancelDebitDt;
                UCDebitDateVM.wCancelDate = PassengerInfoModel.GetPassengerDetailsResult.wCancelDt ?? RollsMary.Share.Utils.Now;
                UCDebitDateVM.wCancelDebitDate = PassengerInfoModel.GetPassengerDetailsResult.wCancelDebitDt ?? RollsMary.Share.Utils.Now;
                UCDebitDateVM.wCancelReason = PassengerInfoModel.GetPassengerDetailsResult.wCancelReasonCd;
                UCDebitDateVM.wOtherReason = PassengerInfoModel.GetPassengerDetailsResult.wOtherReason;
                UCDebitDateVM.IsCancelVisible = true;
                UCDebitDateVM.IsCancelDebitVisible = this.BookingStatus == "RF";
                //UCDebitDateVM.IsDebitDateEnable = this.BookingStatus == "RF";
            }
        }

        private void LoadCheckInServiceDetails() {
            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                UcPassengerInfoModel _ucPassengerInfoModel = new UcPassengerInfoModel();

                if (PassengerInfoLst != null) {
                    _ucPassengerInfoModel = PassengerInfoLst.FirstOrDefault();
                } else {
                    _ucPassengerInfoModel = (ParamIn.bData as UcPassengerInfoModel);
                }

                PassengerDetailsData = new GetPassengerDetailsByAirTicketNoResult();
                __isUpdate = true;
                AirTicketNo = _ucPassengerInfoModel.GetPassengerDetailsResult.wClientTicketNo;
                PassengerDetailsData.wAirline = _ucPassengerInfoModel.GetPassengerDetailsResult.wAirlineId;
                PassengerDetailsData.wArrivalTerminal = _ucPassengerInfoModel.GetPassengerDetailsResult.wDestination;
                PassengerDetailsData.wDepartFlightNo = _ucPassengerInfoModel.GetPassengerDetailsResult.wDepartFlightNo;
                PassengerDetailsData.wOrderNo = _ucPassengerInfoModel.GetPassengerDetailsResult.wCheckInServiceOrderNo;
                wDepartDt = _ucPassengerInfoModel.GetPassengerDetailsResult.wTakeOffDt;
                //if (!string.IsNullOrEmpty(AirTicketNo)) {
                //    IsNewCheckInServiceRecord = false;
                //    IsClientListEnable = false;
                //}
                UcAgentVM.wAgentCodeIn = _ucPassengerInfoModel.GetPassengerDetailsResult.wRequesterAcc.ToString();
                if (BookingClientStatus == "CL") {
                    UCDebitDateVM.wCancelDate = PassengerInfoModel.GetPassengerDetailsResult.wCancelDt;
                    UCDebitDateVM.wCancelReason = PassengerInfoModel.GetPassengerDetailsResult.wCancelReasonCd;
                    UCDebitDateVM.wOtherReason = PassengerInfoModel.GetPassengerDetailsResult.wOtherReason;
                    UCDebitDateVM.IsCancelVisible = true;
                    UCDebitDateVM.IsCancelDebitVisible = false;
                } else if (BookingClientStatus == "RF") {
                    UCDebitDateVM.wCancelDebitDate = PassengerInfoModel.GetPassengerDetailsResult.wCancelDebitDt;
                    UCDebitDateVM.wCancelReason = PassengerInfoModel.GetPassengerDetailsResult.wCancelReasonCd;
                    UCDebitDateVM.wOtherReason = PassengerInfoModel.GetPassengerDetailsResult.wOtherReason;
                    UCDebitDateVM.IsCancelVisible = true;
                }
            }
        }

        private void LoadHeliDetails(long pPersonRid) {
            IsHeliVisible = true;

            LoadRouteLst();
            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                UnitPrice = PassengerInfoModel.wTicketPrice;
                if (PassengerInfoModel.GetPassengerDetailsResult.wChangeOrderCount <= 0) {
                    wDepartDt = PassengerInfoModel.wDepartDt;
                    RouteRid = PassengerInfoModel.wRouteRid.Equals(0) ? -1 : PassengerInfoModel.wRouteRid;
                } else {
                    wDepartDt = PassengerInfoModel.GetPassengerDetailsResult.wTakeOffDt;
                    RouteRid = PassengerInfoModel.GetPassengerDetailsResult.wRouteRid.Equals(0) ? -1 : PassengerInfoModel.GetPassengerDetailsResult.wRouteRid;
                }
                //PassengerInfoModel.wRouteRid.Equals(0) ? -1 : PassengerInfoModel.wRouteRid;
            } else {
                wDepartDt = PassengerInfoModel.GetPassengerDetailsResult.wTakeOffDt;
                UnitPrice = PassengerInfoModel.wTicketPrice;
                RouteRid = PassengerInfoModel.GetPassengerDetailsResult.wRouteRid.Equals(0) ? -1 : PassengerInfoModel.GetPassengerDetailsResult.wRouteRid;
            }
            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                ClientId = pPersonRid;
            }
        }

        private void LoadPassengerDetails() {
            IsBusy = true;
            try {
                if (!string.IsNullOrWhiteSpace(AirTicketNo)) {
                    GetPassengerDetailsByAirTicketNoRt _rt = new GetPassengerDetailsByAirTicketNoRt() {
                        pwStatus = ' ',
                        TicketNo = AirTicketNo,
                        bLangCd = LoginInfo.wUsrSysLang
                    };
                    GetPassengerDetailsByAirTicketNoRp _u = __repository.GetPassengerDetailsByAirTicketNo(_rt);
                    if (_u.msg == "OK") {
                        if (_u.wRecordCount > 0) {
                            //IsClientListEnable = BookingType == BookingType.PICKUPSERVICE;
                            IsNewCheckInServiceRecord = BookingType == BookingType.PICKUPSERVICE;
                            PassengerDetailsDataList = new List<GetPassengerDetailsByAirTicketNoResult>(_u.wLst);
                            PassengerDetailsData = PassengerDetailsDataList[0];
                            wDepartDt = PassengerDetailsData.wTakeOffDateTime ?? RollsMary.Share.Utils.Now;
                            PassengerInfoModel.ReqAgentCodeIn = PassengerDetailsData.wRequesterAcc;
                            UcAgentVM.wAgentCodeIn = PassengerDetailsData.wRequesterAcc.ToString();
                            if (BookingType != BookingType.PICKUPSERVICE) {
                                IsNewCheckInServiceRecord = false;
                                //IsClientListEnable = false;
                            }
                            if (PassengerDetailsData != null) {
                                if ((ClientLst.FirstOrDefault(c => c.RowID == PassengerDetailsData.wPersonRid)) != null) {
                                    ClientId = PassengerDetailsData.wPersonRid;
                                } else {
                                    PersonTravelDocListResult = new ObservableCollection<GetPersonTravelDocListResult>();
                                    ClientData = new GetPerson_BookingResult();
                                    ClientId = 0;
                                }
                            }
                        } else {
                            ClearAllData();
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                    }
                } else {
                    ClearAllData();
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        /// <summary>
        /// Load only comman drop downs
        /// </summary>
        private void LoadPassengerStatusValue() {
            __clientStatusList = CRMCommonStatusOptLst.OptionsAll.ToList();
        }

        private void LoadPerson(string wAgentCodeIn) {
            var objPersonRt = new GetPersonRt {
                pwAgentCodeIn = wAgentCodeIn,
                pwCName = null,
                pwRole = null,
                pwStatus = 'A',
                pwLangCd = LoginInfo.wUsrSysLang,
                pwIsCompanyAgentCode = false,
                bPageNum = 1,
                bPageSize = 99999
            };

            SelectedImageList = new ObservableCollection<ImageExtension>();
            GetPersonRp _personRp = __repository.GetPerson(objPersonRt);
            if (_personRp.wLst != null && _personRp.wLst.Count() > 0) {
                ClientLst = new ObservableCollection<GetPerson_BookingResult>(_personRp.wLst.ToList());
                //ReqAgentCode = ClientLst.FirstOrDefault().wTitle;
            }
            if (ParamIn.bRowID != 0) {
                if (ParamIn.bData != null && (ParamIn.bData.GetType() == typeof(UcPassengerInfoModel) || ParamIn.bData.GetType() == typeof(List<UcPassengerInfoModel>))) {
                    long _personRid = 0;
                    if (PassengerInfoLst != null && PassengerInfoLst.Count() > 0 && PassengerInfoLst.Select(obj => obj.GetPassengerDetailsResult).FirstOrDefault() != null)
                        _personRid = PassengerInfoLst.FirstOrDefault().GetPassengerDetailsResult.wPersonRid;
                    else if (PassengerInfoModel != null && PassengerInfoModel.GetPassengerDetailsResult != null)
                        _personRid = PassengerInfoModel.GetPassengerDetailsResult.wPersonRid;

                    this.ClientData = ClientLst.FirstOrDefault(item => item.RowID == _personRid);
                    ClientId = _personRid;
                    CheckSelectedDocument();

                }
                if (IsReset) {
                    this.ClientData = ClientLst.FirstOrDefault(item => item.RowID == PassengerInfoLst.LastOrDefault().GetPassengerDetailsResult.wPersonRid);
                    ClientId = PassengerInfoLst.LastOrDefault().GetPassengerDetailsResult.wPersonRid;
                    CheckSelectedDocument();
                }
            }

            if (ClientLst != null && !ClientLst.Any(x => x.RowID == ClientId)) {
                PersonTravelDocListResult = new ObservableCollection<GetPersonTravelDocListResult>();
            }
        }

        private void LoadPersonTravelDocData() {
            List<long> _selectedDocument = new List<long>();
            SelectedImageList = new ObservableCollection<ImageExtension>();
            if (PersonTravelDocListResult != null) {
                _selectedDocument = (from doc in PersonTravelDocListResult where doc.IsSelected == "Y" select doc.RowID).ToList();
            }

            IsBusy = true;
            long _passengerRid = 0;
            if (PassengerInfoModel.GetPassengerDetailsResult != null && PassengerInfoModel.GetPassengerDetailsResult.RowID > 0) {
                _passengerRid = PassengerInfoModel.GetPassengerDetailsResult.RowID;
            }
            try {
                GetPersonTravelDocListRt _rt = new GetPersonTravelDocListRt() {
                    bPageNum = 1,
                    bPageSize = int.MaxValue,
                    bLangCd = LoginInfo.wUsrSysLang,
                    pStatus = 'A',
                    pPersonRid = ClientId,
                    pPassengerRid = (_passengerRid < 1 ? -1 : _passengerRid)
                };
                GetPersonTravelDocListRp _u = __repository.GetPersonTravelDocList(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        tempLst = _u.wLst;
                        GetPersonTravelDocListResult[] _lst = null;
                        List<GetPersonTravelDocListResult> plst = new List<GetPersonTravelDocListResult>();
                        //客户旅遊證件 与图片是一对多 有些记录 只有图片数据不一样 所以要过滤一些客户旅遊證件数据重复的数据 以免显示多条一样是数据
                        for (int i = 0; tempLst != null && tempLst.Length > 0 && i < tempLst.Length; i++) {
                            if (plst.Count > 0) {
                                bool flag = true;
                                foreach (var s in plst) {
                                    if (s.RowID == tempLst[i].RowID) {
                                        flag = false;
                                        break;
                                    }
                                }
                                if (flag)
                                    plst.Add(tempLst[i]);
                            } else {
                                plst.Add(tempLst[i]);
                            }
                        }
                        _lst = plst.ToArray();
                        PersonTravelDocListResult = new ObservableCollection<GetPersonTravelDocListResult>(_lst);
                        SelectedTravelDocIds = PersonTravelDocListResult.Where(p => p.IsSelected == "Y").Select(p => p.RowID.ToString()).ToList();
                        IsAllTravelDocSelected = PersonTravelDocListResult.Where(p => p.IsSelected == "Y").ToList().Count == PersonTravelDocListResult.Count ? "Y" : "N";
                        foreach (var item in PersonTravelDocListResult) {
                            if ((item.wExpiryDate != null && item.wExpiryDate != DateTime.MinValue) && DateTime.Compare(RollsMary.Share.Utils.Now.AddMonths(6), (DateTime)item.wExpiryDate) >= 0) {
                                item.wIsValidDateLessThanSixMonth = "Y";
                            }
                        }
                    } else {
                        PersonTravelDocListResult = new ObservableCollection<GetPersonTravelDocListResult>();
                    }

                    if (!_selectedDocument.Any())
                        _selectedDocument.AddRange((from doc in PersonTravelDocListResult where doc.IsSelected == "Y" && doc.IsSelected == "Y" select doc.RowID).ToList());

                    PersonTravelDocListResult.ToList().ForEach(x => x.IsSelected = "N");
                    if (_selectedDocument != null && _selectedDocument.Count > 0) {
                        foreach (long docId in _selectedDocument) {
                            foreach (GetPersonTravelDocListResult item in PersonTravelDocListResult) {
                                if (item.RowID == docId) {
                                    item.IsSelected = "Y";
                                    AddedDocument(item);
                                    break;
                                }
                            }
                        }
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadPrivatePlaneDetails() {
            IsDebitDateVisible = false;
            wDepartDt = RollsMary.Share.Utils.Now;
            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                UcPassengerInfoModel _ucPassengerInfoModel = new UcPassengerInfoModel();
                if (!IsList(ParamIn.bData))
                    _ucPassengerInfoModel = (ParamIn.bData as UcPassengerInfoModel);
                ClientId = _ucPassengerInfoModel.GetPassengerDetailsResult.wPersonRid;
            }
        }

        private void LoadRouteLst() {
            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                wDepartDt = PassengerInfoModel.GetPassengerDetailsResult.wTakeOffDt;
            }

            ObservableCollection<Option> _routeList = new ObservableCollection<Option>();
            var response = __repository.GetRoute(new GetRouteRt { bPageSize = int.MaxValue, pwLangCd = LoginInfo.wUsrSysLang, pwStatus = "A" });

            _routeList.Add(new Option { Title = string.Empty, Key = " " });
            if (response.msg.Equals("OK") && response.wRecordCount > 0) {
                foreach (var item in response.wLst.Where(x => x.wVehicle.ToLower() == "heli").ToList())
                    _routeList.Add(new Option { Title = item.wRouteFrom + " to " + item.wRouteTo, Key = item.RowID.ToString() });
            }
            RouteLst = _routeList;
        }

        private void LoadStatusValue() {
            __commonStatusList = SysInfo.mCRMDBLookup.FindAll(obj => obj.wType == "COMMON_STATUS");
        }

        private void LoadTourGuideDetails() {
            IsDebitDateVisible = false;
            wDepartDt = RollsMary.Share.Utils.Now;
            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                UcPassengerInfoModel _ucPassengerInfoModel = new UcPassengerInfoModel();
                if (!IsList(ParamIn.bData))
                    _ucPassengerInfoModel = (ParamIn.bData as UcPassengerInfoModel);
                ClientId = _ucPassengerInfoModel.GetPassengerDetailsResult.wPersonRid;
            }
        }
        private void LoadVisaDetails() {
            IsVisaVisible = true;
            wDepartDt = RollsMary.Share.Utils.Now;
            ObservableCollection<Option> applicationVisaType = new ObservableCollection<Option>();
            applicationVisaType.Add(new Option { Title = string.Empty, Key = "" });
            if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "VISA_TYPE").ToList())
                    applicationVisaType.Add(new Option { Title = result.wCode + " - " + result.wTitle, Key = result.wCode });
            }
            ApplicationVisaType = applicationVisaType;

            ObservableCollection<Option> visaApplicationStatusList = new ObservableCollection<Option>();
            visaApplicationStatusList.Add(new Option { Title = string.Empty, Key = "" });
            if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "VISA_PROGRESS").ToList())
                    visaApplicationStatusList.Add(new Option { Title = result.wCode + " - " + result.wTitle, Key = result.wCode });
            }
            VisaApplicationStatus = visaApplicationStatusList;
        }

        private void LockUnLockFields() {
            IsEnableDetails = true;
            IsEnablePriceCost = true;
            IsEnableTicketNo = true;
            IsAirTicketChangeOrder = false;
            UcRouteDetailsVM.IsEnableAirRoute = false;
            UcRouteDetailsVM.IsEnableAirTravelClass = true;
            //IsTravelDocEnable = true;
            //IsClientListEnable = true;
            switch (BookingClientStatus) {
                case "P":
                    IsEnablePriceCost = true;
                    IsEnableTicketNo = true;
                    IsAirTicketChangeOrder = false;
                    UcRouteDetailsVM.IsEnableAirRoute = false;
                    UcRouteDetailsVM.IsEnableAirTravelClass = true;
                    IsEnableCost = true;
                    IsEnableAmount = true;
                    break;

                case "C":
                    IsEnableDetails = false;
                    IsEnablePriceCost = false;
                    IsEnableTicketNo = true;
                    //IsTravelDocEnable = false;
                    //IsClientListEnable = false;
                    IsChangeOrder = false;
                    IsHeliEnable = false;
                    IsAirTicketChangeOrder = false;
                    UcRouteDetailsVM.IsEnableAirRoute = false;
                    if (PassengerInfoModel.BookingType == BookingType.AIRTICKET)
                        UcRouteDetailsVM.IsEnableAirTravelClass = false;
                    else
                        UcRouteDetailsVM.IsEnableAirTravelClass = true;
                    //IsClientListEnable = false;
                    if (PassengerInfoModel.BookingType == BookingType.VISA) {
                        IsEnableCost = false;
                        IsEnableAmount = false;
                    }

                    break;

                case "RF":
                case "CL":
                case "UQ":
                case "T":
                    IsEnableDetails = false;
                    IsEnablePriceCost = false;
                    IsEnableTicketNo = true;
                    //IsTravelDocEnable = false;
                    IsChangeOrder = false;
                    IsHeliEnable = false;
                    IsAirTicketChangeOrder = false;
                    UcRouteDetailsVM.IsEnableAirRoute = false;
                    UcRouteDetailsVM.IsEnableAirTravelClass = false;
                    //IsClientListEnable = false;
                    UCDebitDateVM.IsCancelReasonEnable = true;
                    UCDebitDateVM.IsCancelVisible = true;
                    if (PassengerInfoModel.BookingType == BookingType.VISA) {
                        IsEnableCost = false;
                        IsEnableAmount = false;
                    }
                    break;

                case "CO":
                    IsHeliEnable = true;
                    IsEnableDetails = false;
                    IsEnablePriceCost = false;
                    IsEnableTicketNo = true;
                    UcRouteDetailsVM.IsEnableAirRoute = true;
                    //IsClientListEnable = BookingType == BookingType.AIRTICKET;
                    //IsTravelDocEnable = BookingType == BookingType.AIRTICKET;
                    if (PassengerInfoModel.BookingType == BookingType.AIRTICKET)
                        UcRouteDetailsVM.IsEnableAirTravelClass = true;
                    if (PassengerInfoModel.BookingType == BookingType.VISA) {
                        IsEnableCost = false;
                        IsEnableAmount = false;
                    }
                    break;
            }
            if (BookingType == BookingType.AIRTICKET || BookingType == BookingType.HELI) {
                if (PassengerInfoModel.GetPassengerDetailsResult.wChangeOrderCount > 0) {
                    IsChangeOrder = true;
                }
            }
        }

        private void ResetData(bool isWTEnable = false) {
            //Reset Passenger Info data
            if (PassengerInfoLst != null) {
                if (PassengerInfoLst.LastOrDefault() != null) {
                    IsReset = true;
                    PassengerInfoModel = (UcPassengerInfoModel)RollsMary.Share.Utils.CloneObject(PassengerInfoLst.LastOrDefault());
                    LoadPerson(UcAgentVM.AgentData.wAgentCodeIn);
                    UCDebitDateVM.wDebitDate = PassengerInfoModel.wDebitDt;
                    UCDebitDateVM.wExpenseDateTime = PassengerInfoModel.wExpDt;
                    BookingType = PassengerInfoModel.BookingType;

                    if (PassengerInfoModel.BookingClientStatus == "CO" || PassengerInfoModel.BookingClientStatus == "WT")
                        BookingStatus = "C";
                    else
                        BookingStatus = PassengerInfoModel.BookingClientStatus;

                    if (PassengerInfoModel.BookingClientStatus == "CO" || PassengerInfoModel.BookingClientStatus == "WT")
                        BookingClientStatus = "C";
                    else
                        BookingClientStatus = PassengerInfoModel.BookingClientStatus;

                    if (PassengerInfoModel.BookingClientStatus == "CO" || PassengerInfoModel.BookingClientStatus == "WT")
                        ParentBookingStatus = "C";
                    else
                        ParentBookingStatus = PassengerInfoModel.BookingStatus;

                    IsWaitingToDepartVisible = false;
                    IsChangeOrder = false;
                    IsChangeOrderVisible = !PassengerInfoModel.IsCharteredFlight;
                    IsRefundVisible = false;

                    switch (BookingType) {
                        case BookingType.AIRTICKET:
                            BookingFlightTypeName = PassengerInfoModel.BookingFlightTypeName;
                            if (BookingFlightTypeName == BookingFlightType.MULTI.ToString())
                                UcRouteDetailsVM.IsVisibileAddFlightBtn = true;
                            Currency = PassengerInfoModel.Currency;

                            if (PassengerInfoModel.IsPassengerType)
                                LoadAirTicketRoutesForPassengerType();
                            else if (PassengerInfoModel.UcAirTicketRouteModelList != null) {
                                PassengerInfoModel.UcAirTicketRouteModelList = PassengerInfoModel.UcAirTicketRouteModelList.Select(x => {
                                    var item = new UcAirTicketRouteModel();
                                    //小单航线修改会影响到大单航线，因为传过来的是大单航线的引用
                                    //此处Copy一个副本到小单
                                    RollsMary.Share.Utils.CopyClassProperties(x, ref item);
                                    //小单的wTypeRid需要跟Passenger的一致（因为传过来的值是大单数据，它跟的是大单的wTypeRid）
                                    item.wTypeRid = PassengerInfoModel.wPassengerSeqNo;
                                    //此标志为小单的航线资料
                                    item.wType = BookingType.PASSENGER.ToString();
                                    //item.wIsWaiting = isWTEnable ? UcRouteDetailsVM.AirRouteLst?.Where(i => i.wLine == item.wLine).ToList().FirstOrDefault()?.wIsWaiting ?? x.wIsWaiting : item.wIsWaiting;
                                    //item.wExpiryDt = isWTEnable ? UcRouteDetailsVM.AirRouteLst?.Where(i => i.wLine == item.wLine).ToList().FirstOrDefault()?.wExpiryDt ?? x.wExpiryDt : item.wExpiryDt;
                                    item.IsWtAndExpiryDtVisible = BookingClientStatus != "P" ? true : false;
                                    item.IsWtAndExpiryDtEnable = false;//退款和改单，就不能再修改待飞
                                    item.IsExpiryDtVisible = item.wIsWaiting == 'Y' ? true : false;
                                    return item;
                                }).ToList();

                                UcRouteDetailsVM.AirRouteLst = new ObservableCollection<UcAirTicketRouteModel>(PassengerInfoModel.UcAirTicketRouteModelList.OrderBy(x => x.wLine));
                            }

                            //if (PassengerInfoModel.GetPassengerDetailsResult.wIsWaiting == 'Y')
                            //    IsWaitingToDepartVisible = true;

                            //if (UcRouteDetailsVM != null && UcRouteDetailsVM.AirRouteLst != null && UcRouteDetailsVM.AirRouteLst.Count > 0 && OldAirTicketRoutesResultList == null) {
                            //    OldAirTicketRoutesResultList = UcRouteDetailsVM.AirRouteLst.Select(x => {
                            //        var item = new UcAirTicketRouteModel();
                            //        RollsMary.Share.Utils.CopyClassProperties(x, ref item);
                            //        item.wTypeRid = item.wTypeRid;
                            //        item.wType = BookingType.PASSENGER.ToString();
                            //        return item;
                            //    }).ToList();
                            //}
                            LoadOldAirTicketRoutesResultList();

                            break;

                        case BookingType.HELI:
                            RouteRid = -1;
                            wDepartDt = PassengerInfoModel.GetPassengerDetailsResult.wTakeOffDt;
                            LoadHeliDetails(PassengerInfoModel.GetPassengerDetailsResult.wPersonRid);
                            IsHeliEnable = false;
                            IsVisaPassenger = false;
                            IsNewCheckInServiceRecord = true;
                            IsHeliPassenger = true;
                            IsRefundVisible = !PassengerInfoModel.IsCharteredFlight;
                            break;
                    }
                    UCDebitDateVM.Status = BookingClientStatus;
                }
            }
        }

        private void SelectAllTravelCommand(object pRecord) {
            if ((BookingType == BookingType.HELI && PersonTravelDocListResult.Count == 1) || (BookingType != BookingType.HELI)) {
                PersonTravelDocListResult = new ObservableCollection<GetPersonTravelDocListResult>(PersonTravelDocListResult.Select(p => { p.IsSelected = IsAllTravelDocSelected; return p; }).ToList());
            } else if (BookingType == BookingType.HELI && PersonTravelDocListResult.Count > 1) {
                IsAllTravelDocSelected = "N";
            }

            SelectedImageList = new ObservableCollection<ImageExtension>();
            foreach (var item in PersonTravelDocListResult) {
                if (item.IsSelected == "Y")
                    AddedDocument(item);
                else {
                    var selectedDoc = SelectedImageList.Where(x => x.Id == item.RowID);
                    if (selectedDoc != null && selectedDoc.Count() > 0)
                        SelectedImageList.Remove(selectedDoc.First());
                }
            }
        }

        private void SelectTravelDocCommand(object pRecord) {
            GetPersonTravelDocListResult _result = pRecord as GetPersonTravelDocListResult;
            if (_result == null)
                return;

            if (BookingType != BookingType.CHECKINSERVICE && BookingType != BookingType.AIRTICKET && BookingType != BookingType.PICKUPSERVICE) {
                if (_result.IsSelected == "Y") {
                    foreach (var item in PersonTravelDocListResult.Where(x => x.RowID != _result.RowID)) {
                        item.IsSelected = "N";
                        if (SelectedImageList.Any(x => x.Id == item.RowID)) {
                            SelectedImageList.Remove(SelectedImageList.First(x => x.Id == item.RowID));
                        }
                    }
                }
                SelectedImageList = new ObservableCollection<ImageExtension>();//只能选一个证件的 就要清空
            }

            if (_result != null) {
                if (_result.IsSelected == "Y") {
                    AddedDocument(_result);
                } else if (SelectedImageList.Any(x => x.Id == _result.RowID))
                    while (SelectedImageList.Any(x => x.Id == _result.RowID)) {
                        SelectedImageList.Remove(SelectedImageList.First(x => x.Id == _result.RowID));
                    }
            }

            IsAllTravelDocSelected = PersonTravelDocListResult.Where(p => p.IsSelected == "Y").ToList().Count == PersonTravelDocListResult.Count ? "Y" : "N";
        }

        private AdditionalExpensesResult[] SetAdditionalExpensesList() {
            List<AdditionalExpensesResult> additionalExpenseResult = new List<AdditionalExpensesResult>();
            AdditionalExpensesResult objAdditionalExpensesResult;

            if (PassengerInfoModel.AdditionalExpenseModelList != null && PassengerInfoModel.AdditionalExpenseModelList.Count > 0) {
                foreach (AdditionalExpensesModel model in PassengerInfoModel.AdditionalExpenseModelList) {
                    if (model.pAdditionalExpensesDetails != null) {
                        objAdditionalExpensesResult = new AdditionalExpensesResult();
                        objAdditionalExpensesResult.SetAdditionalExpenses = new SetAdditionalExpensesResult();
                        objAdditionalExpensesResult.SetAdditionalExpenses.RowID = model.pAdditionalExpensesDetails.RowID;
                        objAdditionalExpensesResult.SetAdditionalExpenses.PaymentMethodName = model.pAdditionalExpensesDetails.PaymentMethodName;
                        objAdditionalExpensesResult.SetAdditionalExpenses.wBookingRid = PassengerInfoModel.BookingRid;
                        objAdditionalExpensesResult.SetAdditionalExpenses.wBookingRefRid = model.pAdditionalExpensesDetails.wBookingRefRid;
                        objAdditionalExpensesResult.SetAdditionalExpenses.wCost = model.pAdditionalExpensesDetails.wCost;
                        objAdditionalExpensesResult.SetAdditionalExpenses.wCrtBy = model.pAdditionalExpensesDetails.wCrtBy;
                        objAdditionalExpensesResult.SetAdditionalExpenses.wCrtDt = model.pAdditionalExpensesDetails.wCrtDt;
                        objAdditionalExpensesResult.SetAdditionalExpenses.wCurrcode = model.pAdditionalExpensesDetails.wCurrcode;
                        objAdditionalExpensesResult.SetAdditionalExpenses.wExpAmt = model.pAdditionalExpensesDetails.wExpAmt;
                        objAdditionalExpensesResult.SetAdditionalExpenses.wExpenseSubtype = model.pAdditionalExpensesDetails.wExpenseSubtype;
                        objAdditionalExpensesResult.SetAdditionalExpenses.wExpenseSubtypeName = model.pAdditionalExpensesDetails.wExpenseSubtypeName;
                        objAdditionalExpensesResult.SetAdditionalExpenses.wExpenseType = model.pAdditionalExpensesDetails.wExpenseType;
                        objAdditionalExpensesResult.SetAdditionalExpenses.wExpenseTypeName = model.pAdditionalExpensesDetails.wExpenseTypeName;
                        objAdditionalExpensesResult.SetAdditionalExpenses.wIsUseBlackCard = model.pAdditionalExpensesDetails.wIsUseBlackCard;
                        objAdditionalExpensesResult.SetAdditionalExpenses.wOrderNo = model.pAdditionalExpensesDetails.wOrderNo;
                        objAdditionalExpensesResult.SetAdditionalExpenses.wPaymentMethod = model.pAdditionalExpensesDetails.wPaymentMethod;
                        objAdditionalExpensesResult.SetAdditionalExpenses.wReceiptNo = model.pAdditionalExpensesDetails.wReceiptNo;
                        objAdditionalExpensesResult.SetAdditionalExpenses.wRemark = model.pAdditionalExpensesDetails.wRemarks;
                        objAdditionalExpensesResult.SetAdditionalExpenses.wSeqNo = model.pAdditionalExpensesDetails.wSeqNo;
                        objAdditionalExpensesResult.SetAdditionalExpenses.wBookingStatus = model.pAdditionalExpensesDetails.wBookingStatus;
                        objAdditionalExpensesResult.SetAdditionalExpenses.wStatusName = model.pAdditionalExpensesDetails.wStatusName;
                        objAdditionalExpensesResult.SetAdditionalExpenses.wTotalAmt = model.pAdditionalExpensesDetails.wTotalAmt;
                        objAdditionalExpensesResult.SetAdditionalExpenses.wUpdBy = model.pAdditionalExpensesDetails.wUpdBy;
                        objAdditionalExpensesResult.SetAdditionalExpenses.wUpdDt = model.pAdditionalExpensesDetails.wUpdDt;
                        objAdditionalExpensesResult.SetAdditionalExpenses.wSpaRid = model.pAdditionalExpensesDetails.wSpaRid;
                        objAdditionalExpensesResult.SetAdditionalExpenses.wRestaurantRid = model.pAdditionalExpensesDetails.wRestaurantRid;
                        objAdditionalExpensesResult.SetAdditionalExpenses.wTravelAgencyRid = model.pAdditionalExpensesDetails.wTravelAgencyRid;
                        if (model.pAdditionalExpensesDetails.pAdditionalExpensesServiceCounter != null) {
                            objAdditionalExpensesResult.wSetBookingResult = SetBookingDetailsFromAdditionalExpensesServiceCounter(model.pAdditionalExpensesDetails.pAdditionalExpensesServiceCounter);
                            if (objAdditionalExpensesResult.wSetBookingResult.RowID == 0) {
                                if (model.pAdditionalExpensesDetails.wBookingRefRid == 0) {
                                    objAdditionalExpensesResult.wSetBookingResult.RowID = model.pAdditionalExpensesDetails.RowID;
                                } else {
                                    objAdditionalExpensesResult.wSetBookingResult.RowID = model.pAdditionalExpensesDetails.wBookingRefRid;
                                }
                            }
                            // Set cancel reson and date
                            if (model.pAdditionalExpensesDetails.wBookingStatus == "CL" || model.pAdditionalExpensesDetails.wBookingStatus == "RF") {
                                objAdditionalExpensesResult.wSetBookingResult.wCancelDt = model.pAdditionalExpensesDetails.wCancelDt;
                                objAdditionalExpensesResult.wSetBookingResult.wCancelReasonCd = model.pAdditionalExpensesDetails.wCancelReason;
                                objAdditionalExpensesResult.wSetBookingResult.wOtherReason = (model.pAdditionalExpensesDetails.wOtherReason == null ? string.Empty : model.pAdditionalExpensesDetails.wOtherReason);
                            }
                        }

                        List<SeteVoucherResult> setVoucherList = new List<SeteVoucherResult>();
                        if (model.pAdditionalExpensesDetails.pVoucherList != null) {
                            foreach (VoucherDetails item in model.pAdditionalExpensesDetails.pVoucherList) {
                                SeteVoucherResult objVoucher = new SeteVoucherResult();
                                objVoucher.RowID = model.pAdditionalExpensesDetails.RowID;
                                objVoucher.wVoucherRid = item.wVoucherRid;
                                objVoucher.wVoucherNo = item.wVoucherNo;
                                //objVoucher.wBookingRid = result.wBookingRefRid;
                                objVoucher.wVoucherType = item.wVoucherType;
                                objVoucher.wAmount = item.wAmount;
                                objVoucher.wServiceCounterName = item.wServiceCounterName;
                                objVoucher.wServiceCounterRid = item.wServiceCounterRid;
                                objVoucher.wLineGrp = string.IsNullOrEmpty(item.wLineGrp) ? string.Empty : item.wLineGrp;
                                objVoucher.wCurrCode = item.wCurrCode;
                                objVoucher.wRemark = item.wRemark;
                                objVoucher.wTicketType = item.wVoucherType;
                                objVoucher.wSeqNo = 1;
                                objVoucher.wStatus = item.wStatus;
                                objVoucher.wCrtDt = item.wCrtDt;
                                objVoucher.wCrtBy = item.wCrtBy;
                                objVoucher.wUpdBy = item.wUpdBy;
                                objVoucher.wUpdDt = item.wUpdDt;
                                if (model.pAdditionalExpensesDetails != null && model.pAdditionalExpensesDetails.wBookingRefRid > 0) {
                                    objVoucher.wBookingRid = model.pAdditionalExpensesDetails.wBookingRefRid;
                                }
                                setVoucherList.Add(objVoucher);
                            }
                        }
                        objAdditionalExpensesResult.wSeteVoucherList = setVoucherList.ToArray();
                        additionalExpenseResult.Add(objAdditionalExpensesResult);
                    }
                }
            }
            return additionalExpenseResult.ToArray();
        }

        private SetBookingResult SetBookingDetailsFromAdditionalExpensesServiceCounter(AdditionalExpenseServiceCounter pAdditionalExpensesServiceCounter) {
            SetBookingResult wSetBookingResult = new SetBookingResult();
            if (pAdditionalExpensesServiceCounter != null) {
                wSetBookingResult = new SetBookingResult {
                    wAgentCode = pAdditionalExpensesServiceCounter.wAgentCode1,
                    wBookingType = "ADDITIONALEXPENSES",
                    wDebitCounterRid = !string.IsNullOrEmpty(pAdditionalExpensesServiceCounter.wDebitStrCounter) ? Convert.ToInt64(pAdditionalExpensesServiceCounter.wDebitStrCounter) : -1,
                    wReqCounterRid = !string.IsNullOrEmpty(pAdditionalExpensesServiceCounter.wReqStrCounter) ? Convert.ToInt64(pAdditionalExpensesServiceCounter.wReqStrCounter) : -1,
                    wReqAgentCodeIn = pAdditionalExpensesServiceCounter.wAccountRequested,
                    wDebitAgentCodeIn = pAdditionalExpensesServiceCounter.wDebitAccount,
                    wApprovalAgentCodeIn = pAdditionalExpensesServiceCounter.wDebitAccount,
                    wReqCustomerRid = !string.IsNullOrEmpty(pAdditionalExpensesServiceCounter.wClientRequested) ? Convert.ToInt64(pAdditionalExpensesServiceCounter.wClientRequested) : -1,
                    wDebitCustomerRid = !string.IsNullOrEmpty(pAdditionalExpensesServiceCounter.wDebitClientAccount) ? Convert.ToInt64(pAdditionalExpensesServiceCounter.wDebitClientAccount) : -1,
                    wReqDepartment = pAdditionalExpensesServiceCounter.wDepartmentRequested,
                    wReqUserRid = !string.IsNullOrEmpty(pAdditionalExpensesServiceCounter.wStaffRequested) ? Convert.ToInt64(pAdditionalExpensesServiceCounter.wStaffRequested) : -1,
                    wAsstBooker = pAdditionalExpensesServiceCounter.wAssistantBooker,
                    wAssBookerTel = pAdditionalExpensesServiceCounter.wAssistantBookerPhn,
                    wDebitDt = pAdditionalExpensesServiceCounter.wDebitDate != null ? Convert.ToDateTime(pAdditionalExpensesServiceCounter.wDebitDate) : RollsMary.Share.Utils.Now,
                    wExpDt = pAdditionalExpensesServiceCounter.wExpDt != null ? Convert.ToDateTime(pAdditionalExpensesServiceCounter.wExpDt) : RollsMary.Share.Utils.Now,
                    wEventCodeRid = pAdditionalExpensesServiceCounter.wEventCodeRid,
                    wTravePkgRid = pAdditionalExpensesServiceCounter.wTravePkgRid,
                    wDeptFollwedCd = pAdditionalExpensesServiceCounter.wDeptFollwedCd,
                    wStaffFollwedRid = pAdditionalExpensesServiceCounter.wStaffFollwedRid,
                    wStaffTelephone = pAdditionalExpensesServiceCounter.wStaffTelephone,
                    wAsstBookerEmail = pAdditionalExpensesServiceCounter.wAsstBookerEmail,
                    wOwnerAuthTelephone = pAdditionalExpensesServiceCounter.wOwnerAuthTelephone
                };
            }
            return wSetBookingResult;
        }

        private List<SetPassengerTravelDocResult> SetPassengerTravelDocData(int pPassengerRid, int pSeqNo, ref string pPersonTravelDocIDNumbers, ref string pPersonTravelDocTypes) {
            pPersonTravelDocIDNumbers = pPersonTravelDocTypes = string.Empty;
            List<SetPassengerTravelDocResult> _setPassengerTravelDocList = new List<SetPassengerTravelDocResult>();
            if (PersonTravelDocListResult != null) {
                List<string> _personTravelDocIDNumbersLst = new List<string>();
                List<string> _personTravelDocTypesLst = new List<string>();
                foreach (var travelDoc in PersonTravelDocListResult) {
                    if (travelDoc.IsSelected == "Y") {
                        SetPassengerTravelDocResult _setPassengerTravelDocResult = new SetPassengerTravelDocResult();
                        _setPassengerTravelDocResult.RowID = 0;
                        _setPassengerTravelDocResult.wPassengerDetailsRid = pPassengerRid;
                        _setPassengerTravelDocResult.wPersonTravelDocRid = travelDoc.RowID;
                        _setPassengerTravelDocResult.wUpdBy = LoginInfo.wUserRid.ToString();
                        _setPassengerTravelDocResult.wUpdDt = RollsMary.Share.Utils.Now;
                        _setPassengerTravelDocResult.wSeqNo = pSeqNo;
                        _setPassengerTravelDocList.Add(_setPassengerTravelDocResult);
                        if (!string.IsNullOrEmpty(travelDoc.wIDNo))
                            _personTravelDocIDNumbersLst.Add(travelDoc.wIDNo);
                        if (!string.IsNullOrEmpty(travelDoc.wIDType)) {
                            var _q = SysInfo.mCRMDBLookup.Where(q => q.wType == "ID_TYPE" && q.wCode == travelDoc.wIDType);
                            if (_q.Any())
                                _personTravelDocTypesLst.Add(_q.Select(q => q.wTitle).FirstOrDefault());
                        }
                    }
                }
                pPersonTravelDocIDNumbers = string.Join(",", _personTravelDocIDNumbersLst);
                pPersonTravelDocTypes = string.Join(",", _personTravelDocTypesLst);
            }
            if (_setPassengerTravelDocList.Count > 0) {
                return _setPassengerTravelDocList;
            } else {
                return null;
            }
        }

        private bool Validate() {
            if (BookingType == BookingType.VISA) {
                if (string.IsNullOrWhiteSpace(PassengerInfoModel.GetPassengerDetailsResult.wApplicationType)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wClientInfo, " " + Lang.wApplicationType)));
                    return false;
                } else if (string.IsNullOrWhiteSpace(PassengerInfoModel.GetPassengerDetailsResult.wApplicationStatus)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.msgStatusError));
                    return false;
                } else if (PassengerInfoModel.GetPassengerDetailsResult.wAmount == null || PassengerInfoModel.GetPassengerDetailsResult.wAmount < 0) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wClientInfo, " " + Lang.wAmount)));
                    return false;
                } else if (PassengerInfoModel.GetPassengerDetailsResult.wCost < 0) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wClientInfo, " " + Lang.wCost)));
                    return false;
                }
            }
            if ((BookingClientStatus == "CL" || BookingClientStatus == "RF") && string.IsNullOrEmpty(UCDebitDateVM.wCancelReason)) {
                if (BookingType != BookingType.PRIVATEPLANE) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wClientInfo, " " + Lang.wCancelReason)));
                    return false;
                }
            } else if (BookingType == BookingType.AIRTICKET && (!PassengerInfoModel.GetPassengerDetailsResult.wAmount.HasValue || PassengerInfoModel.GetPassengerDetailsResult.wAmount.Value < 0)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wClientInfo, " " + Lang.wPrice)));
                return false;
            } else if (BookingType == BookingType.AIRTICKET && PassengerInfoModel.GetPassengerDetailsResult.wCost < 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wClientInfo, " " + Lang.wCost)));
                return false;
            } else if ((PersonTravelDocListResult == null || PersonTravelDocListResult.Count < 1 || PersonTravelDocListResult.ToList().Find(x => x.IsSelected == "Y") == null) && BookingType != BookingType.HOTEL) {
                ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.msg_SelectTravelDoc)));
                return false;
            }

            if (string.IsNullOrWhiteSpace(UcAgentVM.wAgentCodeIn)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wClientInfo, " " + Lang.wAgentCodeIn)));
                return false;
            }
            if (BookingType == BookingType.HELI) {
                if (!IsChangeOrder && PassengerInfoModel.GetPassengerDetailsResult.wChangeOrderCount <= 0 && (BookingClientStatus == null || (!(BookingClientStatus.ToLower().Equals("co")))) &&
                        GetPriceCostAndHandlingFeeResult == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.msgUpdatePriceCostOnSettingPageFirst));
                    return false;
                }
            }
            if (BookingType == BookingType.AIRTICKET) {
                if (string.IsNullOrWhiteSpace(PassengerInfoModel.GetPassengerDetailsResult.wClientTicketNo)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wClientInfo, " " + Lang.wTicketNo)));
                    return false;
                }
                //else if (CheckDuplicatePassengerTicketNo()) {
                //    ShowMessage(DialogType.Caution, Lang.Msg_TicketNoAlreadyExists);
                //    return false;
                //}
                else if (PassengerInfoModel.GetPassengerDetailsResult.wIsWaiting == 'Y' && PassengerInfoModel.GetPassengerDetailsResult.wExpiryDt <= DateTime.MinValue) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wClientInfo, " " + Lang.wValidTill)));
                    return false;
                }
                if (UcRouteDetailsVM != null && UcRouteDetailsVM.AirRouteLst != null && UcRouteDetailsVM.AirRouteLst.Count > 0) {
                    for (int i = 0; i < UcRouteDetailsVM.AirRouteLst.Count; i++) {
                        //出發機場
                        if (UcRouteDetailsVM.AirRouteLst[i].SelectedDepartureAirport == null) {
                            if (!string.IsNullOrWhiteSpace(UcRouteDetailsVM.AirRouteLst[i].DepartureAirportName) && __airportLst != null && __airportLst.Count > 0) {
                                if (__airportLst.Where(obj => obj.Title == UcRouteDetailsVM.AirRouteLst[i].DepartureAirportName).ToList().Count == 0) {
                                    UcRouteDetailsVM.AirRouteLst[i].DepartureAirportName = string.Empty;
                                    ShowMessage(DialogType.Warning, Lang.msgDepartureAirportError);
                                    return false;
                                } else {
                                    UcRouteDetailsVM.AirRouteLst[i].SelectedDepartureAirport = __airportLst.Where(dl => dl.Title == UcRouteDetailsVM.AirRouteLst[i].DepartureAirportName).FirstOrDefault();
                                }
                            } else if (!string.IsNullOrWhiteSpace(UcRouteDetailsVM.AirRouteLst[i].DepartureAirportName) && (__airportLst == null || __airportLst.Count == 0)) {
                                UcRouteDetailsVM.AirRouteLst[i].DepartureAirportName = string.Empty;
                                ShowMessage(DialogType.Warning, Lang.msgDepartureAirportError);
                                return false;
                            }
                        }
                        //抵達機場
                        if (UcRouteDetailsVM.AirRouteLst[i].SelectedArrivalAirport == null) {
                            if (!string.IsNullOrWhiteSpace(UcRouteDetailsVM.AirRouteLst[i].ArrivalAirportName) && __airportLst != null && __airportLst.Count > 0) {
                                if (__airportLst.Where(obj => obj.Title == UcRouteDetailsVM.AirRouteLst[i].ArrivalAirportName).ToList().Count == 0) {
                                    UcRouteDetailsVM.AirRouteLst[i].ArrivalAirportName = string.Empty;
                                    ShowMessage(DialogType.Warning, Lang.msgArrivalAirportError);
                                    return false;
                                } else {
                                    UcRouteDetailsVM.AirRouteLst[i].SelectedArrivalAirport = __airportLst.Where(dl => dl.Title == UcRouteDetailsVM.AirRouteLst[i].ArrivalAirportName).FirstOrDefault();
                                }
                            } else if (!string.IsNullOrWhiteSpace(UcRouteDetailsVM.AirRouteLst[i].ArrivalAirportName) && (__airportLst == null || __airportLst.Count == 0)) {
                                UcRouteDetailsVM.AirRouteLst[i].ArrivalAirportName = string.Empty;
                                ShowMessage(DialogType.Warning, Lang.msgArrivalAirportError);
                                return false;
                            }
                        }
                        //航機
                        if (UcRouteDetailsVM.AirRouteLst[i].SelectedAirline == null) {
                            var __airLineList = Helper.Utils.GetLookupList("AIRLINES");
                            if (!string.IsNullOrWhiteSpace(UcRouteDetailsVM.AirRouteLst[i].AirlineName) && __airLineList != null && __airLineList.Count > 0) {
                                if (__airLineList.Where(obj => obj.Title == UcRouteDetailsVM.AirRouteLst[i].AirlineName).ToList().Count == 0) {
                                    UcRouteDetailsVM.AirRouteLst[i].AirlineName = string.Empty;
                                    ShowMessage(DialogType.Warning, Lang.msgAirlineError);
                                    return false;
                                } else {
                                    UcRouteDetailsVM.AirRouteLst[i].SelectedAirline = __airLineList.Where(dl => dl.Title == UcRouteDetailsVM.AirRouteLst[i].AirlineName).FirstOrDefault();
                                }
                            } else if (!string.IsNullOrWhiteSpace(UcRouteDetailsVM.AirRouteLst[i].AirlineName) && (__airLineList == null || __airLineList.Count == 0)) {
                                UcRouteDetailsVM.AirRouteLst[i].AirlineName = string.Empty;
                                ShowMessage(DialogType.Warning, Lang.msgAirlineError);
                                return false;
                            }
                        }

                    }
                }

            }
            return true;
        }

        private void ViewImage(object pRecord) {
            ImageExtension _imageDetails = pRecord as ImageExtension;

            ExportFileType exportFileType;
            switch (_imageDetails.Document.wDocExt) {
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

            Open_Files(_imageDetails.Document.wFileData.ToArray(), string.Empty, exportFileType);
        }

        #endregion PRIVATE FUNCTIONS
    }
}

#region Image Extension Class

public class ImageExtension {

    public GetPersonTravelDocListResult Document { get; set; }

    public BitmapImage DocumentImage { get; set; }

    public int Height { get; set; }

    public long Id { get; set; }

    public int Width { get; set; }
    public ImageExtension(long id, BitmapImage image, int width, int height, GetPersonTravelDocListResult document) {
        this.Id = id;
        this.DocumentImage = image;
        this.Width = width;
        this.Height = height;
        this.Document = document;
    }
}

#endregion Image Extension Class