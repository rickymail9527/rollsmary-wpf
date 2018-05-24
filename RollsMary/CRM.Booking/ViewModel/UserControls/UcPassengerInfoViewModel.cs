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
            if (__ucDebitDateVM != null) {
                __ucDebitDateVM.Cleanup();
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
        private GetPersonTravelDocListResult[] __tempPersonTravelDocLst;
        private bool __isAddedAdditionalExpenses;
        private bool __isUpdate;
        private byte[] __fileData;
        private IBookingRepository __repository;
        private List<UcAirTicketRouteModel> temp;
        private string __nonceGuid = Guid.NewGuid().ToString();
        private UcPassengerInfoModel _ucPassengerInfoModel = new UcPassengerInfoModel();
        private List<GetAirTicketRouteLstResult> __passengerRouteList;
        private List<mCRMLookupModel> __commonStatusList;
        private List<Option> __clientStatusList;
        private ObservableCollection<Option> __airportLst;
        private ObservableCollection<Option> __airLineLst;
        private Type __paramInDataType;
        #endregion

        #region PROPERTY
        private UcAgentViewModel __ucAgentVM;
        public UcAgentViewModel UCAgentVM {
            get {
                if (__ucAgentVM == null) {
                    __ucAgentVM = new UcAgentViewModel(this.FunctionCd) {
                        wAgentCodeText = Lang.wAccount,
                        IsShowAgentRemark = false
                    };
                    __ucAgentVM.PropertyChanged += UcAgentVM_PropertyChanged;
                }
                return __ucAgentVM;
            }
        }

        private UcDebitDateViewModel __ucDebitDateVM;
        public UcDebitDateViewModel UCDebitDateVM {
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

        private UcAirTicketRouteDtlViewModel __ucRouteDetailsVM;
        public UcAirTicketRouteDtlViewModel UCRouteDetailsVM {
            get {
                //Load when using control
                if (__ucRouteDetailsVM == null) {
                    __ucRouteDetailsVM = new UcAirTicketRouteDtlViewModel();
                    __ucRouteDetailsVM.PropertyChanged += UcRouteDetailsVM_PropertyChanged;
                }
                return __ucRouteDetailsVM;
            }
        }

        private BitmapImage __image;
        public BitmapImage Image {
            get { return __image; }
            set { Set(() => Image, ref __image, value); }
        }

        private BookingType __bookingType;
        public BookingType BookingType {
            get { return __bookingType; }
            set { Set(() => BookingType, ref __bookingType, value); }
        }

        private bool __isAirTicketChangeOrder;
        public bool IsAirTicketChangeOrder {
            get { return __isAirTicketChangeOrder; }
            set { Set(() => IsAirTicketChangeOrder, ref __isAirTicketChangeOrder, value); }
        }

        private bool __isAirTicketVisible;
        public bool IsAirTicketVisible {
            get { return __isAirTicketVisible; }
            set { Set(() => IsAirTicketVisible, ref __isAirTicketVisible, value); }
        }

        private bool __isCasinoCardVisible;
        public bool IsCasinoCardVisible {
            get { return __isCasinoCardVisible; }
            set { Set(() => IsCasinoCardVisible, ref __isCasinoCardVisible, value); }
        }

        private bool __isChangeOrder;
        public bool IsChangeOrder {
            get { return __isChangeOrder; }
            set { Set(() => IsChangeOrder, ref __isChangeOrder, value); }
        }

        private bool __isChangeOrderEnable;
        public bool IsChangeOrderEnable {
            get { return __isChangeOrderEnable; }
            set { Set(() => IsChangeOrderEnable, ref __isChangeOrderEnable, value); }
        }

        private bool __isCheckInServiceDetailsVisible;
        public bool IsCheckInServiceDetailsVisible {
            get { return __isCheckInServiceDetailsVisible; }
            set { Set(() => IsCheckInServiceDetailsVisible, ref __isCheckInServiceDetailsVisible, value); }
        }

        private bool __isClientListEnable = true;
        public bool IsClientListEnable {
            get { return __isClientListEnable; }
            set { Set(() => IsClientListEnable, ref __isClientListEnable, value); }
        }

        private bool __isDebitDateVisible;
        public bool IsDebitDateVisible {
            get { return __isDebitDateVisible; }
            set { Set(() => IsDebitDateVisible, ref __isDebitDateVisible, value); }
        }

        private bool __isDetailEnable;
        public bool IsDetailEnable {
            get { return __isDetailEnable; }
            set { Set(() => IsDetailEnable, ref __isDetailEnable, value); }
        }

        private bool __isEditClient;
        public bool IsEditClient {
            get { return __isEditClient; }
            set { Set(() => IsEditClient, ref __isEditClient, value); }
        }

        private bool __isEnableDetails;
        public bool IsEnableDetails {
            get { return __isEnableDetails; }
            set { Set(() => IsEnableDetails, ref __isEnableDetails, value); }
        }

        private bool __isEnablePriceCost;
        public bool IsEnablePriceCost {
            get { return __isEnablePriceCost; }
            set { Set(() => IsEnablePriceCost, ref __isEnablePriceCost, value); }
        }

        private bool __isEnableTicketNo;
        public bool IsEnableTicketNo {
            get { return __isEnableTicketNo; }
            set { Set(() => IsEnableTicketNo, ref __isEnableTicketNo, value); }
        }

        private bool __isHeliEnable;
        public bool IsHeliEnable {
            get { return __isHeliEnable; }
            set { Set(() => IsHeliEnable, ref __isHeliEnable, value); }
        }

        private bool __isHeliPassenger;
        public bool IsHeliPassenger {
            get { return __isHeliPassenger; }
            set { Set(() => IsHeliPassenger, ref __isHeliPassenger, value); }
        }

        private bool __isHeliVisible;
        public bool IsHeliVisible {
            get { return __isHeliVisible; }
            set { Set(() => IsHeliVisible, ref __isHeliVisible, value); }
        }

        private bool __isImageAvailableToShow;
        public bool IsImageAvailableToShow {
            get { return __isImageAvailableToShow; }
            set { Set(() => IsImageAvailableToShow, ref __isImageAvailableToShow, value); }
        }

        private bool __isNewCheckInServiceRecord;
        public bool IsNewCheckInServiceRecord {
            get { return __isNewCheckInServiceRecord; }
            set { Set(() => IsNewCheckInServiceRecord, ref __isNewCheckInServiceRecord, value); }
        }

        private bool __isPickUpServiceDetailsVisible;
        public bool IsPickUpServiceDetailsVisible {
            get { return __isPickUpServiceDetailsVisible; }
            set { Set(() => IsPickUpServiceDetailsVisible, ref __isPickUpServiceDetailsVisible, value); }
        }

        private bool __isSelectAllVisible;
        public bool IsSelectAllVisible {
            get { return __isSelectAllVisible; }
            set { Set(() => IsSelectAllVisible, ref __isSelectAllVisible, value); }
        }

        private bool __isTravelDocEnable = true;
        public bool IsTravelDocEnable {
            get { return __isTravelDocEnable; }
            set { Set(() => IsTravelDocEnable, ref __isTravelDocEnable, value); }
        }

        private bool __isTravelDocSelected;
        public bool IsTravelDocSelected {
            get { return __isTravelDocSelected; }
            set { Set(() => IsTravelDocSelected, ref __isTravelDocSelected, value); }
        }

        private bool __isVisaPassenger;
        public bool IsVisaPassenger {
            get { return __isVisaPassenger; }
            set { Set(() => IsVisaPassenger, ref __isVisaPassenger, value); }
        }

        private bool __isVisaVisible;
        public bool IsVisaVisible {
            get { return __isVisaVisible; }
            set { Set(() => IsVisaVisible, ref __isVisaVisible, value); }
        }

        private bool __isWaitingToDepartVisible;
        public bool IsWaitingToDepartVisible {
            get { return __isWaitingToDepartVisible; }
            set { Set(() => IsWaitingToDepartVisible, ref __isWaitingToDepartVisible, value); }
        }

        private bool __isEnableAmount;
        public bool IsEnableAmount {
            get { return __isEnableAmount; }
            set { Set(() => IsEnableAmount, ref __isEnableAmount, value); }
        }

        private bool __isEnableCost;
        public bool IsEnableCost {
            get { return __isEnableCost; }
            set { Set(() => IsEnableCost, ref __isEnableCost, value); }
        }

        private bool __isReset;
        public bool IsReset {
            get { return __isReset; }
            set { Set(() => IsReset, ref __isReset, value); }
        }

        private char __oldIsWaiting;
        public char OldIsWaiting {
            get { return __oldIsWaiting; }
            set { Set(() => OldIsWaiting, ref __oldIsWaiting, value); }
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
            set { Set(() => UnitPrice, ref __unitPrice, value); }
        }

        private GetPassengerDetailsByAirTicketNoResult __passengerDetailsData;
        public GetPassengerDetailsByAirTicketNoResult PassengerDetailsData {
            get { return __passengerDetailsData; }
            set { Set(() => PassengerDetailsData, ref __passengerDetailsData, value); }
        }

        private GetPerson_BookingResult __clientData;
        public GetPerson_BookingResult ClientData {
            get { return __clientData; }
            set { Set(() => ClientData, ref __clientData, value); }
        }

        private GetPersonTravelDocListResult __selectedListitem;
        public GetPersonTravelDocListResult SelectedListitem {
            get { return __selectedListitem; }
            set { Set(() => SelectedListitem, ref __selectedListitem, value); }
        }

        private GetPriceCostAndHandlingFeeResult __getPriceCostAndHandlingFeeResult;
        public GetPriceCostAndHandlingFeeResult GetPriceCostAndHandlingFeeResult {
            get { return __getPriceCostAndHandlingFeeResult; }
            set { Set(() => GetPriceCostAndHandlingFeeResult, ref __getPriceCostAndHandlingFeeResult, value); }
        }

        private int __imageHeight;
        public int ImageHeight {
            get { return __imageHeight; }
            set { Set(() => ImageHeight, ref __imageHeight, value); }
        }

        private int __imageWidth;
        public int ImageWidth {
            get { return __imageWidth; }
            set { Set(() => ImageWidth, ref __imageWidth, value); }
        }

        private List<GetPassengerDetailsByAirTicketNoResult> __passengerDetailsDataList;
        public List<GetPassengerDetailsByAirTicketNoResult> PassengerDetailsDataList {
            get { return __passengerDetailsDataList; }
            set { Set(() => PassengerDetailsDataList, ref __passengerDetailsDataList, value); }
        }

        private List<string> __oldSelectedTravelDocIds;
        public List<string> OldSelectedTravelDocIds {
            get { return __oldSelectedTravelDocIds; }
            set { Set(() => OldSelectedTravelDocIds, ref __oldSelectedTravelDocIds, value); }
        }

        private List<string> __selectedTravelDocIds;
        public List<string> SelectedTravelDocIds {
            get { return __selectedTravelDocIds; }
            set { Set(() => SelectedTravelDocIds, ref __selectedTravelDocIds, value); }
        }

        private List<UcAirTicketRouteModel> __oldAirTicketRoutesResultList;
        public List<UcAirTicketRouteModel> OldAirTicketRoutesResultList {
            get { return __oldAirTicketRoutesResultList; }
            set { Set(() => OldAirTicketRoutesResultList, ref __oldAirTicketRoutesResultList, value); }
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
                if (Set(() => ClientId, ref __clientId, value))
                    this.SetClientData(value);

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
            get { return __clientLst; }
            set {
                Set(() => ClientLst, ref __clientLst, value);
                this.ClientProvider = new Provider.ClientNameSuggestionProvider(value?.Select(client => new Option { KeyID = client.RowID, Key = client.RowID.ToString(), Title = client.wCName }));
            }
        }

        private ObservableCollection<GetPersonTravelDocListResult> __personTravelDocListResult;
        public ObservableCollection<GetPersonTravelDocListResult> PersonTravelDocListResult {
            get { return __personTravelDocListResult ?? (__personTravelDocListResult = new ObservableCollection<GetPersonTravelDocListResult>()); }
            set {
                Set(() => PersonTravelDocListResult, ref __personTravelDocListResult, value);
                if (value != null && value.Count == 0) {
                    SelectedImageList = new ObservableCollection<ImageExtension>();
                    IsAllTravelDocSelected = "N";
                }
            }
        }

        private ObservableCollection<ImageExtension> __selectedImageList = new ObservableCollection<ImageExtension>();
        public ObservableCollection<ImageExtension> SelectedImageList {
            get { return __selectedImageList; }
            set {
                Set(() => SelectedImageList, ref __selectedImageList, value);
                RaisePropertyChanged("Image");
            }
        }

        private ObservableCollection<Option> __applicationVisaType;
        public ObservableCollection<Option> ApplicationVisaType {
            get { return __applicationVisaType; }
            set { Set(() => ApplicationVisaType, ref __applicationVisaType, value); }
        }

        private ObservableCollection<Option> __casinoCardList;
        public ObservableCollection<Option> CasinoCardList {
            get { return __casinoCardList ?? (__casinoCardList = new ObservableCollection<Option>()); }
        }

        private ObservableCollection<Option> __routeLst;
        public ObservableCollection<Option> RouteLst {
            get { return this.__routeLst; }
            set { Set(() => RouteLst, ref __routeLst, value); }
        }

        private ObservableCollection<Option> __visaApplicationStatus;
        public ObservableCollection<Option> VisaApplicationStatus {
            get { return this.__visaApplicationStatus; }
            set { Set(() => VisaApplicationStatus, ref __visaApplicationStatus, value); }
        }

        private Option __selectedClient;
        public Option SelectedClient {
            get { return __selectedClient; }
            set {
                if (value != null) {
                    IsEditClient = true;
                } else {
                    IsEditClient = false;
                }

                if (Set(() => SelectedClient, ref __selectedClient, value)) {
                    if (value != null) {
                        this.ClientId = value.KeyID.Value;
                    } else {
                        this.ClientId = 0;
                    }
                }
            }
        }

        private Provider.ClientNameSuggestionProvider __clientProvider;
        public Provider.ClientNameSuggestionProvider ClientProvider {
            get { return __clientProvider; }
            set { Set(() => ClientProvider, ref __clientProvider, value); }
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

        private string __bookingClientStatus;
        public string BookingClientStatus {
            get { return __bookingClientStatus; }
            set { Set(() => BookingClientStatus, ref __bookingClientStatus, value); }
        }

        private string __bookingFlightTypeName;
        public string BookingFlightTypeName {
            get { return __bookingFlightTypeName; }
            set { Set(() => BookingFlightTypeName, ref __bookingFlightTypeName, value); }
        }

        private string __bookingRefNo;
        public string BookingRefNo {
            get { return __bookingRefNo; }
            set { Set(() => BookingRefNo, ref __bookingRefNo, value); }
        }

        private string __checkInOrPickUpServiceDtlTitle;
        public string CheckInOrPickUpServiceDtlTitle {
            get { return __checkInOrPickUpServiceDtlTitle; }
            set { Set(() => CheckInOrPickUpServiceDtlTitle, ref __checkInOrPickUpServiceDtlTitle, value); }
        }

        private string __clientStatusName;
        public string ClientStatusName {
            get { return __clientStatusName; }
            set { Set(() => ClientStatusName, ref __clientStatusName, value); }
        }

        private string __currency;
        public string Currency {
            get { return __currency; }
            set { Set(() => Currency, ref __currency, value); }
        }

        private string __isAllTravelDocSelected;
        public string IsAllTravelDocSelected {
            get { return __isAllTravelDocSelected; }
            set { Set(() => IsAllTravelDocSelected, ref __isAllTravelDocSelected, value); }
        }

        private string __oldBookingClientStatus;
        public string OldBookingClientStatus {
            get { return __oldBookingClientStatus; }
            set { Set(() => OldBookingClientStatus, ref __oldBookingClientStatus, value); }
        }

        private string __clientText;
        public string ClientText {
            get { return __clientText; }
            set { Set(() => ClientText, ref __clientText, value); }
        }

        private UcPassengerInfoModel __oldPassengerInfoModel;
        public UcPassengerInfoModel OldPassengerInfoModel {
            get { return __oldPassengerInfoModel; }
            set { Set(() => OldPassengerInfoModel, ref __oldPassengerInfoModel, value); }
        }

        private UcPassengerInfoModel __passengerInfoModel;
        public UcPassengerInfoModel PassengerInfoModel {
            get { return __passengerInfoModel; }
            set { Set(() => PassengerInfoModel, ref __passengerInfoModel, value); }
        }

        // preload完data，設置窗口居中
        private bool __isWindowCenterScreen;
        public bool IsWindowCenterScreen {
            get { return __isWindowCenterScreen; }
            set { Set(() => IsWindowCenterScreen, ref __isWindowCenterScreen, value); }
        }
        #endregion PROPERTY

        #region ICOMMAND
        private ICommand __addClientCmd;
        public ICommand AddClientCmd {
            get { return __addClientCmd ?? (__addClientCmd = new RelayCommand(() => AddClient())); }
        }

        private ICommand __addPersonTravelDoccmd;
        public ICommand AddPersonTravelDocCmd {
            get { return __addPersonTravelDoccmd ?? (__addPersonTravelDoccmd = new RelayCommand(() => AddPersonTravelDoc())); }
        }

        private ICommand __editPersonTravelDoccmd;
        public ICommand EditPersonTravelDocCmd {
            get { return __editPersonTravelDoccmd ?? (__editPersonTravelDoccmd = new RelayCommand<object>((param) => EditPassengerInfo(param))); }
        }

        private ICommand __editClientCmd;
        public ICommand EditClientCmd {
            get { return __editClientCmd ?? (__editClientCmd = new RelayCommand(() => EditClient())); }
        }

        private ICommand __selectAllTravelDocCommand;
        public ICommand selectAllTravelDocCommand {
            get { return __selectAllTravelDocCommand ?? (__selectAllTravelDocCommand = new RelayCommand<object>((param) => SelectAllTravelCommand(param))); }
        }

        private ICommand __selectTravelDocCommand;
        public ICommand selectTravelDocCommand {
            get { return __selectTravelDocCommand ?? (__selectTravelDocCommand = new RelayCommand<object>((param) => SelectTravelDocCommand(param))); }
        }

        private ICommand __viewImage;
        public ICommand ViewImageCmd {
            get { return __viewImage ?? (__viewImage = new RelayCommand<object>((param) => ViewImage(param))); }
        }
        #endregion

        #region CONSTRUCTOR
        public UcPassengerInfoViewModel() {
            __repository = new BookingRepository();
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
            //Set_CommandEnable(CommandLst.SaveCommand, true);

            this.OnLoaded();
        }

        private async void OnLoaded() {
            this.IsBusy = true;

            await this.LoadDropDownData();

            var _originalPassengerInfo = new UcPassengerInfoModel();
            var _passengerInfoLst = ParamIn.bData as List<UcPassengerInfoModel>;
            if (_passengerInfoLst != null) {
                this.PassengerInfoLst = _passengerInfoLst;
                // Actual Passenger Info Data
                this.PassengerInfoModel = (UcPassengerInfoModel)RollsMary.Share.Utils.CloneObject(_passengerInfoLst.FirstOrDefault());
                // Original Passenger Info Data
                _originalPassengerInfo = (UcPassengerInfoModel)RollsMary.Share.Utils.CloneObject(_passengerInfoLst.LastOrDefault());
            } else {
                PassengerInfoModel = (UcPassengerInfoModel)RollsMary.Share.Utils.CloneObject(ParamIn.bData);
            }

            __paramInDataType = ParamIn.bData.GetType();
            PassengerInfoModel.AdditionalExpenseModel = null;
            IsImageAvailableToShow = true;
            IsDetailEnable = true;
            // 如果是機票類，可以修改航程
            IsChangeOrderVisible = !PassengerInfoModel.IsCharteredFlight;
            //客戶資料頁只有直升機非包機、飛機、簽證才能退款
            IsRefundVisible = false;
            IsHeliEnable = false;
            IsDebitDateVisible = true;

            UCDebitDateVM.wDebitDate = PassengerInfoModel.wDebitDt;
            UCDebitDateVM.wExpenseDateTime = PassengerInfoModel.wExpDt;
            BookingRefNo = PassengerInfoModel.BookingRefNo;
            BookingType = PassengerInfoModel.BookingType;
            ParentBookingType = BookingType;

            if (PassengerInfoModel.BookingClientStatus == "CO" || PassengerInfoModel.BookingClientStatus == "WT") {
                BookingStatus = "C";
                BookingClientStatus = "C";
                ParentBookingStatus = "C";
            } else {
                BookingStatus = PassengerInfoModel.BookingClientStatus;
                BookingClientStatus = PassengerInfoModel.BookingClientStatus;
                ParentBookingStatus = PassengerInfoModel.BookingStatus;
            }
            if (ParamIn.bActionType == ActionType.INSERT) BookingClientStatus = "P";

            await this.LoadData(this.PassengerInfoModel, _originalPassengerInfo);

            this.IsInitState = false;
            this.IsBusy = false;
            // preload完data，設置窗口居中
            this.IsWindowCenterScreen = true;
        }

        private async Task LoadData(UcPassengerInfoModel passengerInfo, UcPassengerInfoModel originalPassengerInfo) {
            if (passengerInfo.ReqAgentCodeIn > 0) {
                // 戶口改變Call API，此處需要用異步處理
                await Task.Factory.StartNew(() => {
                    if (ParamIn.bActionType == ActionType.UPDATE) {
                        // Update允許加載非"Active"的戶口，否則舊數據（戶口已停用），加載后戶口顯示不出來（IncludeTerminate = "Y"）
                        // 加載完成后，不可以再修改為已停用的戶口（IncludeTerminate = string.Empty）
                        UCAgentVM.IncludeTerminate = "Y";
                        UCAgentVM.wAgentCodeIn = passengerInfo.ReqAgentCodeIn.ToString();
                        UCAgentVM.IncludeTerminate = string.Empty;
                    } else {
                        UCAgentVM.wAgentCodeIn = passengerInfo.ReqAgentCodeIn.ToString();
                    }
                });

                // 此處要Load一次LoadPerson，當IsInitial = true時， UcAgentVM_PropertyChanged不運行LoadPerson
                if (UCAgentVM.AgentData?.wAgentCodeIn != null) {
                    await LoadPerson(UCAgentVM.AgentData.wAgentCodeIn);
                } else {
                    ClientLst = new ObservableCollection<GetPerson_BookingResult>();
                    PersonTravelDocListResult = new ObservableCollection<GetPersonTravelDocListResult>();
                }
            }

            // 異步方法 上面LoadPerson時給ClientId賦值后就會執行一次了
            if (ClientId <= 0)
                await LoadCasinoList(passengerInfo.GetPassengerDetailsResult.wPersonRid);
            UCDebitDateVM.Status = BookingClientStatus;

            switch (BookingType) {
                case BookingType.AIRTICKET:
                    IsAirTicketVisible = true;
                    IsSelectAllVisible = true;
                    IsVisaPassenger = false;
                    IsRefundVisible = true;
                    BookingFlightTypeName = passengerInfo.BookingFlightTypeName;
                    UCRouteDetailsVM.IsVisibileAddFlightBtn = BookingFlightTypeName == BookingFlightType.MULTI.ToString();
                    Currency = passengerInfo.Currency;
                    UpdateCancelReasonAndCancelDate();

                    GetAirTicketRouteLstRp _rp = null;

                    await Task.Factory.StartNew(() => {
                        Parallel.Invoke(
                            () => this.LoadAirportList(),
                            () => _rp = this.LoadAirTicketRouteLst());
                    });

                    // Copy方式保存OldAirTicketRoutes
                    UpdateOldAirTicketRoutesResultList(_rp);

                    if (passengerInfo.IsPassengerType) {
                        UpdateAirTicketRoutesForPassengerType(_rp);
                    } else {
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
                                item.IsWtAndExpiryDtVisible = BookingClientStatus != "P" ? true : false;
                                item.IsExpiryDtVisible = x.wIsWaiting == 'Y' ? true : false;
                                item.IsWtAndExpiryDtEnable = passengerInfo.BookingClientStatus == "RF" ? false : true;
                                return item;
                            }).OrderBy(x => x.wLine).ToList();

                            UCRouteDetailsVM.AirRouteLst = new ObservableCollection<UcAirTicketRouteModel>(passengerInfo.UcAirTicketRouteModelList);
                        }
                    }
                    //Keep Old Values For SMS Checking
                    //-----------------------------------------------------------------
                    OldBookingClientStatus = BookingClientStatus;
                    OldIsWaiting = passengerInfo.GetPassengerDetailsResult.wIsWaiting;
                    //-----------------------------------------------------------------
                    break;
                case BookingType.CHECKINSERVICE:
                    IsCheckInServiceDetailsVisible = true;
                    CheckInOrPickUpServiceDtlTitle = Lang.wCheckInServiceDtl;
                    UpdateCancelReasonAndCancelDate();
                    IsNewCheckInServiceRecord = false;
                    await LoadCheckInServiceDetails();
                    IsSelectAllVisible = true;
                    IsDebitDateVisible = false;
                    IsVisaPassenger = false;
                    IsHeliPassenger = false;
                    break;
                case BookingType.PICKUPSERVICE:
                    IsCheckInServiceDetailsVisible = true;
                    CheckInOrPickUpServiceDtlTitle = Lang.wPickupService;
                    UpdateCancelReasonAndCancelDate();
                    IsPickUpServiceDetailsVisible = true;
                    IsNewCheckInServiceRecord = true;
                    //IsClientListEnable = true;
                    await LoadCheckInServiceDetails();
                    IsSelectAllVisible = true;
                    IsDebitDateVisible = false;
                    IsVisaPassenger = false;
                    IsHeliPassenger = false;
                    break;
                case BookingType.HELI:
                    await LoadHeliDetails(passengerInfo.GetPassengerDetailsResult.wPersonRid);
                    UpdateCancelReasonAndCancelDate();
                    IsHeliEnable = false;
                    IsVisaPassenger = false;
                    IsNewCheckInServiceRecord = true;
                    IsHeliPassenger = true;
                    IsRefundVisible = !passengerInfo.IsCharteredFlight;
                    break;
                case BookingType.FERRY:
                    IsHeliVisible = false;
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

                    ApplicationVisaType = _visaTypeLst;
                    VisaApplicationStatus = _visaStatusLst;

                    IsVisaVisible = true;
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
                    wDepartDt = DateTime.Now;
                    IsDebitDateVisible = false;
                    IsVisaPassenger = false;
                    IsHeliPassenger = false;
                    break;
            }

            if (PersonTravelDocListResult?.Count > 0)
                IsAllTravelDocSelected = PersonTravelDocListResult.All(item => item.IsSelected == "Y") ? "Y" : "N";
            LockUnLockFields();
            //Set_ViewModel();
            this.UpdatePassengerStatus();
            CheckSelectedDocument();
            DisplayStatus();
            if (string.IsNullOrWhiteSpace(BookingClientStatus)) {
                ClientStatusName = __clientStatusList.FirstOrDefault(x => x.Key == "P")?.Title;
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
                                                        passengerInfo.BookingClientStatus == "RF" && // Determine if this order is changed to refund status
                                                        passengerInfo.BookingClientStatus != originalPassengerInfo.BookingClientStatus); // Determine if this order is ever changed
        }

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

        public override void Run_CancelCommand() {
            BookingClientStatus = "CL";
            UCDebitDateVM.Status = "CL";
            LockUnLockFields();
            DisplayStatus();
            UCDebitDateVM.wDebitDate = DateTime.Now.Date;
            UCDebitDateVM.wCancelDate = DateTime.Now.Date;
            UCDebitDateVM.wCancelDebitDate = DateTime.Now.Date;
            UCDebitDateVM.IsCancelVisible = true;
            UCDebitDateVM.IsCancelDebitVisible = false;
            base.Run_CancelCommand();
        }

        public async override void Run_ChangeOrderCommand() {
            await ResetData();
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

        public async override void Run_DelCommand() {
            var result = PassengerInfoModel.GetPassengerDetailsResult;

            string _status = (IsHeliPassenger || IsVisaPassenger) ? "DL" : "T";
            if (result.wPassengerBookingStatus == "A")
                _status = "T";

            ParamIn.bActionType = ActionType.DELETE;

            var resultLst = new[] {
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
                } else {
                    base.Run_DelCommand();
                    base.Run_CloseCommand();
                }
            } catch {

            } finally {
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
                await ResetData();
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
                UCDebitDateVM.wDebitDate = DateTime.Now.Date;
                UCDebitDateVM.wCancelDate = DateTime.Now.Date;
                UCDebitDateVM.wCancelDebitDate = DateTime.Now.Date;
                UCDebitDateVM.IsCancelVisible = true;
                //退款状态，显示退款扣数日期
                UCDebitDateVM.IsCancelDebitVisible = true;
            }
            base.Run_RefundCommand();
        }

        public async override void Run_ResetCommand() {
            await ResetData();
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
                foreach (var _routeItem in UCRouteDetailsVM.AirRouteLst) {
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

                __paramInDataType = ParamIn.bData.GetType();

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

                //Set_ViewModel();
                this.UpdatePassengerStatus();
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
                    wTakeOffDtStr = _ucPassengerInfoModel.GetPassengerDetailsResult.wTakeOffDtStr,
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
                    foreach (var _routeItem in UCRouteDetailsVM.AirRouteLst) {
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

                ActionPassengerDetailsRt _rt = new ActionPassengerDetailsRt() { bIp = LoginInfo.wCurrentIp };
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
                    //Set_ViewModel();
                    this.UpdatePassengerStatus();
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

        public async override void Run_WaitingToDepartCommand() {
            OldBookingClientStatus = "WT";
            await ResetData();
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
        #endregion OVERRIDE FUNCTIONS

        #region EVENTS
        private async void UcAgentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "AgentData") {
                if (sender != null) {
                    if (UCAgentVM.AgentData?.wAgentCodeIn != null) {
                        if (!this.IsInitState)
                            await LoadPerson(UCAgentVM.AgentData.wAgentCodeIn);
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
                        item.wIsWaiting = UCRouteDetailsVM.AirRouteLst?.Where(i => i.wLine == item.wLine).ToList().FirstOrDefault()?.wIsWaiting ?? x.wIsWaiting;
                        item.wExpiryDt = UCRouteDetailsVM.AirRouteLst?.Where(i => i.wLine == item.wLine).ToList().FirstOrDefault()?.wExpiryDt ?? x.wExpiryDt;
                        item.IsWtAndExpiryDtVisible = true;
                        item.IsWtAndExpiryDtEnable = true;
                        item.IsExpiryDtVisible = item.wIsWaiting == 'Y' ? true : false;
                        return item;
                    }).ToList();
                }
                UCRouteDetailsVM.AirRouteLst = new ObservableCollection<UcAirTicketRouteModel>(PassengerInfoModel.UcAirTicketRouteModelList.OrderBy(x => x.wLine));

                foreach (var tmpLst in UCRouteDetailsVM.AirRouteLst) {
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
                        pDepartureDate = wDepartDt,
                        bIp = LoginInfo.wCurrentIp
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

        private async Task LoadCasinoList(long wPersonRid) {
            CasinoCardList?.Clear();
            if (wPersonRid > 0) {
                var _rt = new GetCasinoByPersonRt {
                    pPersonRID = wPersonRid,
                    bIp = LoginInfo.wCurrentIp
                };
                var _rp = await Task.Factory.StartNew(() => __repository.GetCasinoByPerson(_rt));
                if (_rp.msg == "OK" && _rp.wLst?.Length > 0) {
                    CasinoCardList.AddRange(_rp.wLst.Select(result => new Option { Title = result.wCardNo, Key = result.RowID.ToString() }));
                }
            }
        }
        #endregion ASYNC CALLS

        #region PRIVATE FUNCTIONS
        private void UpdatePassengerStatus() {
            if (!string.IsNullOrEmpty(BookingClientStatus)) {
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
                BookingStatus = BookingClientStatus;
                if (ParentBookingType == BookingType.VISA || ParentBookingType == BookingType.PICKUPSERVICE)
                    IsChangeOrderVisible = false;
                UpdateActionBarStausButtonHandler();
                /*------- Status Management Comman Code Ended ----*/
            }

            if ((ParentBookingType == BookingType.AIRTICKET || ParentBookingType == BookingType.HELI) && BookingStatus == "C") {
                Set_CommandEnable(CommandLst.Ext4Command, false);
            }
        }

        private async void SetClientData(long clientId) {
            if (clientId > 0) {
                ClientData = ClientLst.FirstOrDefault(item => item.RowID == clientId);
                if (BookingType == BookingType.HOTEL)
                    await LoadCasinoList(clientId);

                LoadPersonTravelDocData();
                SelectedClient = ClientProvider.ClientLst.FirstOrDefault(item => item.KeyID == clientId);
            }
        }
        private static void ReduceImageSizeToThumbnail(BitmapImage _img, int height) {
            _img.DecodePixelHeight = height;
        }

        private async void AddClient() {
            ModelBase _param = new ModelBase() { bData = new GetPerson_BookingResult() { wAgentCodeIn = PassengerInfoModel.ReqAgentCodeIn.ToString() }, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.PERSONDTL };
            CreatePopup("CRM.Master.dll", "CRM.Master.View.PersonDtlView", "PersonDtlView", _param, true, ActionType.INSERT, true, false);
            List<string> SelectedTravelDocIdForEditClient = new List<string>();
            if (PersonTravelDocListResult != null && PersonTravelDocListResult.Count > 0)
                SelectedTravelDocIdForEditClient = PersonTravelDocListResult.Where(p => p.IsSelected == "Y").Select(p => p.RowID.ToString()).ToList();

            long _previousValue = 0;
            if (ClientId > 0) {
                _previousValue = ClientId;
            }
            await LoadPerson(PassengerInfoModel.ReqAgentCodeIn.ToString());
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
            //for (int i = 0; l && i < __tempPersonTravelDocLst.Length; i++) {
            if (__tempPersonTravelDocLst != null && __tempPersonTravelDocLst.Length > 0 && pDocument != null) {
                foreach (var s in __tempPersonTravelDocLst) {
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
                    pValue = PassengerInfoModel.GetPassengerDetailsResult.wClientTicketNo,
                    bIp = LoginInfo.wCurrentIp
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
            if (__passengerRouteList != null && UCRouteDetailsVM.AirRouteLst != null) {
                if (__passengerRouteList.Count != UCRouteDetailsVM.AirRouteLst.Count) {
                    _isChanged = true;
                } else {
                    foreach (UcAirTicketRouteModel item in UCRouteDetailsVM.AirRouteLst) {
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
                    foreach (var _item in UCRouteDetailsVM.AirRouteLst) {
                        _item.wType = BookingType.PASSENGER.ToString();// Asign wType As Passenger
                        _item.wTypeRid = PassengerInfoModel.GetPassengerDetailsResult.RowID;
                    }
                } else
                    UCRouteDetailsVM.AirRouteLst.Clear();
            }
        }

        private bool CheckRoomBooking() {
            if (OldPassengerInfoModel.GetPassengerDetailsResult.wCasinoCardRid != PassengerInfoModel.GetPassengerDetailsResult.wCasinoCardRid)
                return true;
            return false;
        }

        private void CheckSelectedDocument() {
            OldSelectedTravelDocIds = new List<string>();
            if (PassengerInfoModel.SetPassengerTravelDocResult?.Count > 0) {
                if (PersonTravelDocListResult?.Count > 0) {
                    PersonTravelDocListResult.Foreach(item => item.IsSelected = "N");

                    foreach (var item in PassengerInfoModel.SetPassengerTravelDocResult) {
                        var _doc = PersonTravelDocListResult.FirstOrDefault(x => x.RowID == item.wPersonTravelDocRid);
                        if (_doc != null) {
                            _doc.IsSelected = "Y";
                            OldSelectedTravelDocIds.Add(_doc.RowID.ToString());
                        }
                    }
                }
            } else if (SelectedTravelDocIds?.Count > 0) {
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
            UCAgentVM.AgentData = null;
            UCAgentVM.wAgentCode = string.Empty;
            UCAgentVM.wAgentCName = string.Empty;
            ClientLst = new ObservableCollection<GetPerson_BookingResult>();
        }

        private bool ComparePassengerRouteChanges() {
            bool _isChanged = false;
            if (OldAirTicketRoutesResultList != null) {
                if (OldAirTicketRoutesResultList.Count != UCRouteDetailsVM.AirRouteLst.Count) {
                    _isChanged = true;
                } else {
                    foreach (UcAirTicketRouteModel item in UCRouteDetailsVM.AirRouteLst) {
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
                        Option clstatus = __clientStatusList.FirstOrDefault(x => x.Key == "CL");
                        if (clstatus != null)
                            ClientStatusName = clstatus.Title;
                    } else if ((BookingClientStatus == "CL" || BookingClientStatus == "UQ") &&
                         (BookingType == BookingType.VISA || BookingType == BookingType.HELI || BookingType == BookingType.AIRTICKET)) {
                        Option clstatus = __clientStatusList.FirstOrDefault(x => x.Key == "CL");
                        if (clstatus != null)
                            ClientStatusName = clstatus.Title;
                    } else {
                        Option result = __clientStatusList.FirstOrDefault(x => x.Key == BookingClientStatus);
                        if (result != null)
                            ClientStatusName = result.Title;
                    }
                }
            }
        }

        private async void EditClient() {
            var _rt = new GetPersonAuthRt() {
                pAgentCodeIn = PassengerInfoModel.ReqAgentCodeIn.ToString(),
                pAgentCode = "",
                pCName = ClientData?.wCName,
                pRole = "",
                pStatus = ' ',
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = __repository.GetPersonAuth(_rt);

            if (_rp != null && _rp.msg == "OK" && _rp.wLst?.Length > 0) {
                GetPersonAuth_BookingResult data = new GetPersonAuth_BookingResult();
                if (ClientData != null) {
                    data = _rp.wLst.Where(ls => ls.RowID == ClientData.RowID).FirstOrDefault();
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
                await LoadPerson(PassengerInfoModel.ReqAgentCodeIn.ToString());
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

                SelectedClient = ClientProvider.ClientLst.FirstOrDefault(item => item.KeyID == ClientId);
                this.ClientData.wCName = SelectedClient?.Title;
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
            _getPassengerDetailsResult.wPersonRole = SysInfo.mCRMDBLookup?.Where(item => item.wType == "PERSON_ROLE").FirstOrDefault(item => item.wCode == ClientData.wRole)?.wTitle;
            _getPassengerDetailsResult.wGender = ClientData.wGender;
            _getPassengerDetailsResult.wExpiryDt = PassengerInfoModel.GetPassengerDetailsResult.wExpiryDt;
            // Keep original action for air ticket / heli identification
            _getPassengerDetailsResult.wPassengerBookingStatus = string.IsNullOrEmpty(OldBookingClientStatus) ? BookingClientStatus : OldBookingClientStatus;
            _getPassengerDetailsResult.wPersonRid = (long)ClientId;
            if (UCAgentVM.AgentData != null) {
                _getPassengerDetailsResult.wAgentCode_Display = UCAgentVM.AgentData.wAgentCode_Display;
                _getPassengerDetailsResult.wRequesterAcc = Convert.ToInt64(UCAgentVM.AgentData.wAgentCodeIn);
            }
            //_getPassengerDetailsResult.wAgentCode_Display = ReqAgentCode;
            if (BookingType == BookingType.CHECKINSERVICE || BookingType == BookingType.PICKUPSERVICE) {
                if (wDepartDt != null && wDepartDt != DateTime.MinValue) {
                    _getPassengerDetailsResult.wTakeOffDt = wDepartDt;
                    _getPassengerDetailsResult.wTakeOffDtStr = wDepartDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME);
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
                _getPassengerDetailsResult.wTakeOffDtStr = wDepartDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME);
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
            var _rt = new GetAirportListForBookingRt() { bIp = LoginInfo.wCurrentIp };
            var _rp = __repository.GetAirportList(_rt);
            __airportLst = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = " " } };
            if (_rp.msg == "OK" && _rp.wLst?.Length > 0) {
                __airportLst.AddRange(_rp.wLst.Where(item => item.wLangCd.ToLower() == LoginInfo.wUsrSysLang.ToLower() && item.wStatus != 'T')
                            .Select(item => new Option { Title = item.wCode + ", " + (LoginInfo.wUsrSysLang.ToLower().Equals("zh-tw") ? item.wCName : item.wEName) + ", " + item.wCity, Key = item.RowID.ToString() }));
            }
        }

        private void UpdateAirTicketRoutesForPassengerType(GetAirTicketRouteLstRp _rp) {
            if (_rp?.msg == "OK") {
                if (_rp.wLst?.Length > 0) {
                    if (_rp.wLst.Any(item => item.wType == BookingType.PASSENGER.ToString())) {
                        __passengerRouteList = _rp.wLst.Where(item => item.wType == BookingType.PASSENGER.ToString()).OrderBy(item => item.wLine).ToList();
                        __passengerRouteList.ForEach(item => item.wTypeRid = PassengerInfoModel.GetPassengerDetailsResult.wPassengerSeqNo.GetValueOrDefault(0));
                        UCRouteDetailsVM.AirRouteLst = CreateRouteList(__passengerRouteList);
                    } else {
                        __passengerRouteList = _rp.wLst.ToList();
                        __passengerRouteList.OrderBy(item => item.wLine);
                        UCRouteDetailsVM.AirRouteLst = CreateRouteList(__passengerRouteList);
                    }

                    //当前客户机票航线
                    UCRouteDetailsVM.AirRouteLst?.Foreach(item => {
                        item.SelectedDepartureAirport = this.__airportLst.FirstOrDefault(x => x.Key == item.wDepartureAirportRid.ToString());
                        item.SelectedArrivalAirport = this.__airportLst.FirstOrDefault(x => x.Key == item.wArrivalAirportRid.ToString());
                        item.SelectedAirline = this.__airLineLst.FirstOrDefault(x => x.Key == item.wAirline.ToString());
                        item.IsWtAndExpiryDtVisible = BookingClientStatus != "P" ? true : false;
                        item.IsExpiryDtVisible = item.wIsWaiting == 'Y' ? true : false;
                    });
                }
            }
        }

        private GetAirTicketRouteLstRp LoadAirTicketRouteLst() {
            var _rt = new GetAirTicketRouteLstRt() {
                bLangCd = LoginInfo.wUsrSysLang,
                pStatus = 'A',
                pType = BookingType.PASSENGER.ToString(),
                pTypeRid = PassengerInfoModel.GetPassengerDetailsResult.RowID,
                pBookingRid = PassengerInfoModel.BookingRid,
                bIp = LoginInfo.wCurrentIp
            };

            return __repository.GetAirTicketRouteLst(_rt);
        }

        private void UpdateOldAirTicketRoutesResultList(GetAirTicketRouteLstRp _rp) {
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                OldAirTicketRoutesResultList = _rp.wLst.Where(item => item.wType == BookingType.PASSENGER.ToString()).Select(item => {
                    var Route = new UcAirTicketRouteModel();
                    RollsMary.Share.Utils.CopyClassProperties(item, ref Route);
                    Route.wTypeRid = Route.wTypeRid;
                    Route.wType = BookingType.PASSENGER.ToString();
                    Route.wIsWaiting = Route.wIsWaiting;
                    Route.IsWtAndExpiryDtVisible = BookingClientStatus != "P" ? true : false;
                    Route.IsWtAndExpiryDtEnable = PassengerInfoModel.BookingClientStatus == "RF" ? false : true;
                    return Route;
                }).ToList();
            }
        }

        private void UpdateCancelReasonAndCancelDate() {
            if (BookingClientStatus == "CL" || BookingClientStatus == "RF") {
                //扣数日期不使用取消扣数日期
                //UCDebitDateVM.wDebitDate = PassengerInfoModel.GetPassengerDetailsResult.wCancelDebitDt;
                UCDebitDateVM.wCancelDate = PassengerInfoModel.GetPassengerDetailsResult.wCancelDt ?? DateTime.Now.Date;
                UCDebitDateVM.wCancelDebitDate = PassengerInfoModel.GetPassengerDetailsResult.wCancelDebitDt ?? DateTime.Now.Date;
                UCDebitDateVM.wCancelReason = PassengerInfoModel.GetPassengerDetailsResult.wCancelReasonCd;
                UCDebitDateVM.wOtherReason = PassengerInfoModel.GetPassengerDetailsResult.wOtherReason;
                UCDebitDateVM.IsCancelVisible = true;
                UCDebitDateVM.IsCancelDebitVisible = this.BookingStatus == "RF";
                //UCDebitDateVM.IsDebitDateEnable = this.BookingStatus == "RF";
            }
        }

        private async Task LoadCheckInServiceDetails() {
            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                UcPassengerInfoModel _ucPassengerInfoModel = PassengerInfoLst != null ? PassengerInfoLst.FirstOrDefault() : (ParamIn.bData as UcPassengerInfoModel);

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
                UCAgentVM.wAgentCodeIn = _ucPassengerInfoModel.GetPassengerDetailsResult.wRequesterAcc.ToString();
                // 此處要Load一次LoadPerson，當IsInitial = true時， UcAgentVM_PropertyChanged不運行LoadPerson
                if (UCAgentVM.AgentData?.wAgentCodeIn != null) {
                    await LoadPerson(UCAgentVM.AgentData.wAgentCodeIn);
                } else {
                    ClientLst = new ObservableCollection<GetPerson_BookingResult>();
                    PersonTravelDocListResult = new ObservableCollection<GetPersonTravelDocListResult>();
                }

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

        private async Task LoadHeliDetails(long pPersonRid) {
            IsHeliVisible = true;

            RouteLst = await Task.Factory.StartNew(() => LoadRouteLst());

            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                UnitPrice = PassengerInfoModel.wTicketPrice;
                if (PassengerInfoModel.GetPassengerDetailsResult.wChangeOrderCount <= 0) {
                    wDepartDt = PassengerInfoModel.wDepartDt;
                    RouteRid = PassengerInfoModel.wRouteRid.Equals(0) ? -1 : PassengerInfoModel.wRouteRid;
                } else {
                    wDepartDt = PassengerInfoModel.GetPassengerDetailsResult.wTakeOffDt;
                    RouteRid = PassengerInfoModel.GetPassengerDetailsResult.wRouteRid.Equals(0) ? -1 : PassengerInfoModel.GetPassengerDetailsResult.wRouteRid;
                }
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
                        bLangCd = LoginInfo.wUsrSysLang,
                        bIp = LoginInfo.wCurrentIp
                    };
                    GetPassengerDetailsByAirTicketNoRp _u = __repository.GetPassengerDetailsByAirTicketNo(_rt);
                    if (_u.msg == "OK") {
                        if (_u.wRecordCount > 0) {
                            //IsClientListEnable = BookingType == BookingType.PICKUPSERVICE;
                            IsNewCheckInServiceRecord = BookingType == BookingType.PICKUPSERVICE;
                            PassengerDetailsDataList = new List<GetPassengerDetailsByAirTicketNoResult>(_u.wLst);
                            PassengerDetailsData = PassengerDetailsDataList[0];
                            wDepartDt = PassengerDetailsData.wTakeOffDateTime ?? DateTime.Now;
                            PassengerInfoModel.ReqAgentCodeIn = PassengerDetailsData.wRequesterAcc;
                            UCAgentVM.wAgentCodeIn = PassengerDetailsData.wRequesterAcc.ToString();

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

        //Load only comman drop downs
        private async Task LoadDropDownData() {
            try {
                List<mCRMLookupModel> _commonStatusLst = null;
                List<Option> _passengerStatuslst = null;
                ObservableCollection<Option> _airLineLst = null;

                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                        () => _passengerStatuslst = CRMCommonStatusOptLst.OptionsAll,
                        () => _commonStatusLst = SysInfo.mCRMDBLookup.Where(item => item.wType == "COMMON_STATUS").ToList(),
                        () => _airLineLst = Helper.Utils.GetLookupList("AIRLINES"));
                });

                this.__commonStatusList = _commonStatusLst;
                this.__clientStatusList = _passengerStatuslst;
                this.__airLineLst = _airLineLst;
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.wBookingAirTicket, ParamIn.bActionType.ToString(), e.Message));
            }
        }

        private async Task LoadPerson(string wAgentCodeIn) {
            SelectedImageList = new ObservableCollection<ImageExtension>();

            var _rt = new GetPersonRt {
                pAgentCodeIn = wAgentCodeIn,
                pCName = null,
                pRole = null,
                pStatus = 'A',
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = await Task.Factory.StartNew(() => __repository.GetPerson(_rt));
            if (_rp.wLst?.Length > 0) {
                ClientLst = new ObservableCollection<GetPerson_BookingResult>(_rp.wLst);
            }

            if (ParamIn.bRowID != 0) {
                if (__paramInDataType != null && (__paramInDataType == typeof(UcPassengerInfoModel) || __paramInDataType == typeof(List<UcPassengerInfoModel>))) {
                    long _personRid = 0;
                    if (PassengerInfoLst?.FirstOrDefault()?.GetPassengerDetailsResult != null)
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
                    pPassengerRid = (_passengerRid < 1 ? -1 : _passengerRid),
                    bIp = LoginInfo.wCurrentIp
                };
                GetPersonTravelDocListRp _u = __repository.GetPersonTravelDocList(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        __tempPersonTravelDocLst = _u.wLst;
                        GetPersonTravelDocListResult[] _lst = null;
                        List<GetPersonTravelDocListResult> plst = new List<GetPersonTravelDocListResult>();
                        //客户旅遊證件 与图片是一对多 有些记录 只有图片数据不一样 所以要过滤一些客户旅遊證件数据重复的数据 以免显示多条一样是数据
                        for (int i = 0; __tempPersonTravelDocLst != null && __tempPersonTravelDocLst.Length > 0 && i < __tempPersonTravelDocLst.Length; i++) {
                            if (plst.Count > 0) {
                                bool flag = true;
                                foreach (var s in plst) {
                                    if (s.RowID == __tempPersonTravelDocLst[i].RowID) {
                                        flag = false;
                                        break;
                                    }
                                }
                                if (flag)
                                    plst.Add(__tempPersonTravelDocLst[i]);
                            } else {
                                plst.Add(__tempPersonTravelDocLst[i]);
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
            wDepartDt = DateTime.Now;
            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                var _ucPassengerInfoModel = (ParamIn.bData as UcPassengerInfoModel) ?? new UcPassengerInfoModel();
                ClientId = _ucPassengerInfoModel.GetPassengerDetailsResult.wPersonRid;
            }
        }

        private ObservableCollection<Option> LoadRouteLst() {
            var _rt = new GetRouteRt {
                bPageSize = int.MaxValue,
                pwLangCd = LoginInfo.wUsrSysLang,
                pwStatus = "A",
                bIp = LoginInfo.wCurrentIp
            };
            var _rp = __repository.GetRoute(_rt);

            var _routeLst = new ObservableCollection<Option>() { new Option { Title = string.Empty, Key = " " } };
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                _routeLst.AddRange(_rp.wLst.Where(x => x.wVehicle.ToLower() == "heli").Select(item => new Option { Title = item.wRouteFrom + " to " + item.wRouteTo, Key = item.RowID.ToString() }));
            }

            return _routeLst;
        }

        private void LoadTourGuideDetails() {
            IsDebitDateVisible = false;
            wDepartDt = DateTime.Now;
            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                _ucPassengerInfoModel = (ParamIn.bData as UcPassengerInfoModel) ?? new UcPassengerInfoModel();
                ClientId = _ucPassengerInfoModel.GetPassengerDetailsResult.wPersonRid;
            }
        }

        private ObservableCollection<Option> LoadVisaType() {
            var _visaTypeLst = new ObservableCollection<Option>() { new Option { Title = string.Empty, Key = "" } };
            if (SysInfo.mCRMDBLookup?.Count > 0)
                _visaTypeLst.AddRange(SysInfo.mCRMDBLookup.Where(item => item.wType == "VISA_TYPE").Select(item => new Option { Title = item.wCode + " - " + item.wTitle, Key = item.wCode }));

            return _visaTypeLst;
        }

        private ObservableCollection<Option> LoadVisaStatus() {
            var _visaStatusLst = new ObservableCollection<Option>() { new Option { Title = string.Empty, Key = "" } };
            if (SysInfo.mCRMDBLookup?.Count > 0)
                _visaStatusLst.AddRange(SysInfo.mCRMDBLookup.Where(item => item.wType == "VISA_PROGRESS").Select(result => new Option { Title = result.wCode + " - " + result.wTitle, Key = result.wCode }));

            return _visaStatusLst;
        }

        private void LockUnLockFields() {
            IsEnableDetails = true;
            IsEnablePriceCost = true;
            IsEnableTicketNo = true;
            IsAirTicketChangeOrder = false;
            UCRouteDetailsVM.IsEnableAirRoute = false;
            UCRouteDetailsVM.IsEnableAirTravelClass = true;
            //IsTravelDocEnable = true;
            //IsClientListEnable = true;
            switch (BookingClientStatus) {
                case "P":
                    IsEnablePriceCost = true;
                    IsEnableTicketNo = true;
                    IsAirTicketChangeOrder = false;
                    UCRouteDetailsVM.IsEnableAirRoute = false;
                    UCRouteDetailsVM.IsEnableAirTravelClass = true;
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
                    UCRouteDetailsVM.IsEnableAirRoute = false;
                    if (PassengerInfoModel.BookingType == BookingType.AIRTICKET)
                        UCRouteDetailsVM.IsEnableAirTravelClass = false;
                    else
                        UCRouteDetailsVM.IsEnableAirTravelClass = true;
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
                    UCRouteDetailsVM.IsEnableAirRoute = false;
                    UCRouteDetailsVM.IsEnableAirTravelClass = false;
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
                    UCRouteDetailsVM.IsEnableAirRoute = true;
                    //IsClientListEnable = BookingType == BookingType.AIRTICKET;
                    //IsTravelDocEnable = BookingType == BookingType.AIRTICKET;
                    if (PassengerInfoModel.BookingType == BookingType.AIRTICKET)
                        UCRouteDetailsVM.IsEnableAirTravelClass = true;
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

        private async Task ResetData(bool isWTEnable = false) {
            //Reset Passenger Info data
            if (PassengerInfoLst != null) {
                if (PassengerInfoLst.LastOrDefault() != null) {
                    IsReset = true;
                    PassengerInfoModel = (UcPassengerInfoModel)RollsMary.Share.Utils.CloneObject(PassengerInfoLst.LastOrDefault());
                    await LoadPerson(UCAgentVM.AgentData.wAgentCodeIn);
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
                                UCRouteDetailsVM.IsVisibileAddFlightBtn = true;
                            Currency = PassengerInfoModel.Currency;

                            if (PassengerInfoModel.IsPassengerType)
                                UpdateAirTicketRoutesForPassengerType(this.LoadAirTicketRouteLst());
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

                                UCRouteDetailsVM.AirRouteLst = new ObservableCollection<UcAirTicketRouteModel>(PassengerInfoModel.UcAirTicketRouteModelList.OrderBy(x => x.wLine));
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
                            UpdateOldAirTicketRoutesResultList(this.LoadAirTicketRouteLst());

                            break;

                        case BookingType.HELI:
                            RouteRid = -1;
                            wDepartDt = PassengerInfoModel.GetPassengerDetailsResult.wTakeOffDt;
                            await LoadHeliDetails(PassengerInfoModel.GetPassengerDetailsResult.wPersonRid);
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
                if (PersonTravelDocListResult != null)
                    PersonTravelDocListResult = new ObservableCollection<GetPersonTravelDocListResult>(PersonTravelDocListResult.Select(p => { p.IsSelected = IsAllTravelDocSelected; return p; }).ToList());
                else PersonTravelDocListResult = new ObservableCollection<GetPersonTravelDocListResult>();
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
                    wDebitDt = pAdditionalExpensesServiceCounter.wDebitDate != null ? Convert.ToDateTime(pAdditionalExpensesServiceCounter.wDebitDate) : DateTime.Now.Date,
                    wExpDt = pAdditionalExpensesServiceCounter.wExpDt != null ? Convert.ToDateTime(pAdditionalExpensesServiceCounter.wExpDt) : DateTime.Now,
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

            if (string.IsNullOrWhiteSpace(UCAgentVM.wAgentCodeIn)) {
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
                if (UCRouteDetailsVM != null && UCRouteDetailsVM.AirRouteLst != null && UCRouteDetailsVM.AirRouteLst.Count > 0) {
                    for (int i = 0; i < UCRouteDetailsVM.AirRouteLst.Count; i++) {
                        //出發機場
                        if (UCRouteDetailsVM.AirRouteLst[i].SelectedDepartureAirport == null) {
                            if (!string.IsNullOrWhiteSpace(UCRouteDetailsVM.AirRouteLst[i].DepartureAirportName) && __airportLst != null && __airportLst.Count > 0) {
                                if (__airportLst.Where(obj => obj.Title == UCRouteDetailsVM.AirRouteLst[i].DepartureAirportName).ToList().Count == 0) {
                                    UCRouteDetailsVM.AirRouteLst[i].DepartureAirportName = string.Empty;
                                    ShowMessage(DialogType.Warning, Lang.msgDepartureAirportError);
                                    return false;
                                } else {
                                    UCRouteDetailsVM.AirRouteLst[i].SelectedDepartureAirport = __airportLst.Where(dl => dl.Title == UCRouteDetailsVM.AirRouteLst[i].DepartureAirportName).FirstOrDefault();
                                }
                            } else if (!string.IsNullOrWhiteSpace(UCRouteDetailsVM.AirRouteLst[i].DepartureAirportName) && (__airportLst == null || __airportLst.Count == 0)) {
                                UCRouteDetailsVM.AirRouteLst[i].DepartureAirportName = string.Empty;
                                ShowMessage(DialogType.Warning, Lang.msgDepartureAirportError);
                                return false;
                            }
                        }
                        //抵達機場
                        if (UCRouteDetailsVM.AirRouteLst[i].SelectedArrivalAirport == null) {
                            if (!string.IsNullOrWhiteSpace(UCRouteDetailsVM.AirRouteLst[i].ArrivalAirportName) && __airportLst != null && __airportLst.Count > 0) {
                                if (__airportLst.Where(obj => obj.Title == UCRouteDetailsVM.AirRouteLst[i].ArrivalAirportName).ToList().Count == 0) {
                                    UCRouteDetailsVM.AirRouteLst[i].ArrivalAirportName = string.Empty;
                                    ShowMessage(DialogType.Warning, Lang.msgArrivalAirportError);
                                    return false;
                                } else {
                                    UCRouteDetailsVM.AirRouteLst[i].SelectedArrivalAirport = __airportLst.Where(dl => dl.Title == UCRouteDetailsVM.AirRouteLst[i].ArrivalAirportName).FirstOrDefault();
                                }
                            } else if (!string.IsNullOrWhiteSpace(UCRouteDetailsVM.AirRouteLst[i].ArrivalAirportName) && (__airportLst == null || __airportLst.Count == 0)) {
                                UCRouteDetailsVM.AirRouteLst[i].ArrivalAirportName = string.Empty;
                                ShowMessage(DialogType.Warning, Lang.msgArrivalAirportError);
                                return false;
                            }
                        }
                        //航機
                        if (UCRouteDetailsVM.AirRouteLst[i].SelectedAirline == null) {
                            if (!string.IsNullOrWhiteSpace(UCRouteDetailsVM.AirRouteLst[i].AirlineName) && __airLineLst != null && __airLineLst.Count > 0) {
                                if (__airLineLst.Where(obj => obj.Title == UCRouteDetailsVM.AirRouteLst[i].AirlineName).ToList().Count == 0) {
                                    UCRouteDetailsVM.AirRouteLst[i].AirlineName = string.Empty;
                                    ShowMessage(DialogType.Warning, Lang.msgAirlineError);
                                    return false;
                                } else {
                                    UCRouteDetailsVM.AirRouteLst[i].SelectedAirline = __airLineLst.Where(dl => dl.Title == UCRouteDetailsVM.AirRouteLst[i].AirlineName).FirstOrDefault();
                                }
                            } else if (!string.IsNullOrWhiteSpace(UCRouteDetailsVM.AirRouteLst[i].AirlineName) && (__airLineLst == null || __airLineLst.Count == 0)) {
                                UCRouteDetailsVM.AirRouteLst[i].AirlineName = string.Empty;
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