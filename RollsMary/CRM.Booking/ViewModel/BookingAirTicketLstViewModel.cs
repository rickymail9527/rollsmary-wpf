using CRM.Booking.BookingService;
using CRM.Booking.Service;
using CRM.Booking.View;
using CRM.Share.Global.Constants;
using CRM.Share.Helper;
using CRM.Share.View.Popup;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Helper.Report;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;

namespace CRM.Booking.ViewModel {

    internal class BookingAirTicketLstViewModel : ViewModelBase {
        #region CLEANUP
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucPagerVM != null) {
                __ucPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                __ucPagerVM.Cleanup();
            }
            __spvm.Cleanup();
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<BookingAirTicketLstViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion CLEANUP

        #region PRIVATE VARIABLES
        private DateTime? __arrivalDtKey;
        private DateTime? __fromDebitDtKey = DateTime.MinValue;
        private DateTime? __takeOffDtKey;
        private DateTime? __toDebitDtKey = DateTime.MaxValue;
        private IBookingRepository __repository;
        private List<MultipleSelection<long>> __debitCounterRidXMLKeys;
        private List<MultipleSelection<long>> __ticketCollectionCdXMLKeys;
        private List<MultipleSelection<string>> __bookingStatusXMLKeys;
        private long? __arrivalAirportRidKey = 0;
        private long? __departureAirportRidKey = 0;
        private long? __travelAgencyRidKey = 0;
        private string __debitAgentCodeInKey = string.Empty;
        private string __flightTypeKey = string.Empty;
        private string __followUpDeptCodeKey = string.Empty;
        private string __isTicketCollectedKey = string.Empty;
        private string __nonceGuid = Guid.NewGuid().ToString();
        private string __orderNoKey = string.Empty;
        private string __paymentMethodKey = string.Empty;
        private string __refNoKey = string.Empty;
        private string __reqAgentCodeInKey = string.Empty;
        private string __reqDeptCodeKey = string.Empty;
        #endregion PRIVATE VARIABLES

        #region PROPERTY
        private ActionBookingAirTicketRt __actionBookingAirTicketResultData;
        public ActionBookingAirTicketRt ActionBookingAirTicketResultData {
            get { return __actionBookingAirTicketResultData; }
            set {
                Set(() => ActionBookingAirTicketResultData, ref __actionBookingAirTicketResultData, value);
                RaisePropertyChanged("ActionBookingAirTicketResultData ");
            }
        }

        private DataList<Option> __arrivalAirportLst;
        public DataList<Option> ArrivalAirportLst {
            get { return __arrivalAirportLst; }
            set {
                Set(() => ArrivalAirportLst, ref __arrivalAirportLst, value);
            }
        }

        private DataList<Option> __departureAirportLst;
        public DataList<Option> DepartureAirportLst {
            get { return __departureAirportLst; }
            set {
                Set(() => DepartureAirportLst, ref __departureAirportLst, value);
            }
        }

        private DataList<Option> __flightTypeLst;
        public DataList<Option> FlightTypeLst {
            get { return __flightTypeLst; }
            set {
                Set(() => FlightTypeLst, ref __flightTypeLst, value);
            }
        }

        private DataList<Option> __followUpDeptCodeLst;
        public DataList<Option> FollowUpDeptCodeLst {
            get { return __followUpDeptCodeLst; }
            set {
                Set(() => FollowUpDeptCodeLst, ref __followUpDeptCodeLst, value);
            }
        }

        private DataList<Option> __isTicketCollectedLst;
        public DataList<Option> IsTicketCollectedLst {
            get { return __isTicketCollectedLst; }
            set {
                Set(() => IsTicketCollectedLst, ref __isTicketCollectedLst, value);
            }
        }

        private DataList<Option> __paymentMethodLst;
        public DataList<Option> PaymentMethodLst {
            get { return __paymentMethodLst; }
            set {
                Set(() => PaymentMethodLst, ref __paymentMethodLst, value);
            }
        }

        private DataList<Option> __reqDeptCodeLst;
        public DataList<Option> ReqDeptCodeLst {
            get { return __reqDeptCodeLst; }
            set {
                Set(() => ReqDeptCodeLst, ref __reqDeptCodeLst, value);
            }
        }

        private DataList<Option> __serviceCounterLst;
        public DataList<Option> ServiceCounterLst {
            get { return __serviceCounterLst; }
            set {
                Set(() => ServiceCounterLst, ref __serviceCounterLst, value);
            }
        }

        private DataList<Option> __ticketCollectionCdLst;
        public DataList<Option> TicketCollectionCdLst {
            get { return __ticketCollectionCdLst; }
            set {
                Set(() => TicketCollectionCdLst, ref __ticketCollectionCdLst, value);
            }
        }

        private DataList<Option> __travelAgencyLst;
        public DataList<Option> TravelAgencyLst {
            get { return __travelAgencyLst; }
            set {
                Set(() => TravelAgencyLst, ref __travelAgencyLst, value);
            }
        }

        private ICommand __editGrid;
        public ICommand editGrid {
            get {
                if (__editGrid == null) {
                    __editGrid = new RelayCommand<object>((param) => EditData(param));
                }
                return __editGrid;
            }
        }

        private ICommand __removeBookingAirTicket;
        public ICommand removeBookingAirTicket {
            get {
                if (__removeBookingAirTicket == null)
                    __removeBookingAirTicket = new RelayCommand<object>((param) => RemoveBookingAirTicket(param));

                return __removeBookingAirTicket;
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

        private ObservableCollection<GetBookingAirTicketLstResult> __bookingAirTicketData;
        public ObservableCollection<GetBookingAirTicketLstResult> BookingAirTicketData {
            get { return __bookingAirTicketData; }
            set { Set(() => BookingAirTicketData, ref __bookingAirTicketData, value); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
                RaisePropertyChanged("StatusLst");
            }
        }

        //Search Panel Binding
        private SearchPanelViewModel __spvm;

        public SearchPanelViewModel SearchPanelVM {
            get {
                if (__spvm == null) {
                    // Assign ItemList later in Preload()
                    __spvm = new SearchPanelViewModel(this.FunctionCd) {
                        ItemList = new DataList<Option>(),
                        SelectedItem = new Option(),
                        ItemListConfig = true
                    };
                    __spvm.SearchPanelModel = new List<SearchPanelModel>();

                    LoadServiceCounter();
                    LoadDepartment();
                    LoadTravelAgency();
                    LoadFlightType();
                    LoadAirport();
                    LoadTicketCollectionCd();
                    LoadPaymentMethod();
                    LoadIsTicketCollected();
                    LoadStatus();

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pRefNo",
                            pControl = SearchControl.Text1,
                            pSeq = 1,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pText_Text = Lang.txtQueryRefNo
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pFromDebitDt",
                            pControl = SearchControl.DateTimePeriod,
                            pSeq = 2,
                            pVisibility = true,
                            pDatePeriod_txtDatePeriod = Lang.txtDebitDate,
                            pDatePeriod_IsShowDateShift = false,
                            pDatePeriod_IsShowTime = false
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pDebitCounterRidXML",
                            pControl = SearchControl.UcList1,
                            pSeq = 3,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = ServiceCounterLst.ToList(),
                            pUcList_ItemListName = Lang.txtQueryDebitServiceCounter,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Multiple,
                            pUcList_ShowType = UcListShowType.ListBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pReqDeptCode",
                            pControl = SearchControl.UcList2,
                            pSeq = 4,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = ReqDeptCodeLst.ToList(),
                            pUcList_ItemListName = Lang.txtQueryReqDepartment,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pFollowUpDeptCode",
                            pControl = SearchControl.UcList3,
                            pSeq = 5,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = FollowUpDeptCodeLst.ToList(),
                            pUcList_ItemListName = Lang.txtQueryDeptFollwedCd,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pDebitAgentCodeIn",
                            pControl = SearchControl.AgentCode,
                            pSeq = 6,
                            pVisibility = true,
                            pAgentCode_Text = Lang.txtQueryAgentCode_Display
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pReqAgentCodeIn",
                            pControl = SearchControl.AgentCode2,
                            pSeq = 7,
                            pVisibility = true,
                            pAgentCode_Text = Lang.txtQueryReqAgentCode_Display
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pTravelAgencyRid",
                            pControl = SearchControl.UcList4,
                            pSeq = 8,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = TravelAgencyLst?.ToList(),
                            pUcList_ItemListName = Lang.txtQueryTravelAgencyRidByName,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pOrderNo",
                            pControl = SearchControl.Text2,
                            pSeq = 9,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pText_Text = Lang.txtQueryOrderNo
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pFlightType",
                            pControl = SearchControl.UcList5,
                            pSeq = 10,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = FlightTypeLst.ToList(),
                            pUcList_ItemListName = Lang.txtQueryFlightType,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pDepartureAirportRid",
                            pControl = SearchControl.UcList6,
                            pSeq = 11,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = DepartureAirportLst.ToList(),
                            pUcList_ItemListName = Lang.txtQueryDepartureAirport,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pTakeOffDt",
                            pControl = SearchControl.Date,
                            pSeq = 12,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pDate_DateText = Lang.txtQueryTakeOffDt,
                            pDateIsShowDate = true
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pArrivalAirportRid",
                            pControl = SearchControl.UcList7,
                            pSeq = 13,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = ArrivalAirportLst.ToList(),
                            pUcList_ItemListName = Lang.txtQueryArrivalAirport,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pArrivalDt",
                            pControl = SearchControl.Date2,
                            pSeq = 14,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pDate_DateText = Lang.txtQueryArrivalDt,
                            pDateIsShowDate = true
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pTicketCollectionCdXML",
                            pControl = SearchControl.UcList8,
                            pSeq = 15,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = TicketCollectionCdLst.ToList(),
                            pUcList_ItemListName = Lang.txtQueryTicCollPointByName,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Multiple,
                            pUcList_ShowType = UcListShowType.ListBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pPaymentMethod",
                            pControl = SearchControl.UcList9,
                            pSeq = 16,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = PaymentMethodLst.ToList(),
                            pUcList_ItemListName = Lang.txtQueryPaymentMethod,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pIsTicketCollected",
                            pControl = SearchControl.UcList10,
                            pSeq = 17,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = IsTicketCollectedLst.ToList(),
                            pUcList_ItemListName = Lang.txtQueryIsCollected,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pBookingStatusXML",
                            pControl = SearchControl.UcList11,
                            pUcList_ItemListName = Lang.txtQueryBookingStatus,
                            pVisibility = true,
                            pSeq = 18,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = StatusLst.ToList(),
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Multiple,
                            pUcList_ShowType = UcListShowType.ListBox
                        });

                    // Assign ItemList later in Preload()
                    // Name must be CustomQueryView
                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "CustomQueryView",
                            pControl = SearchControl.UcList12,
                            pUcList_ItemListName = Lang.txtVisibleColumn,
                            pVisibility = true,
                            pSeq = 19,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = new List<Option>(),
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Multiple,
                            pUcList_ShowType = UcListShowType.CheckBox
                        });

                    __spvm.UcAgentCodeVM.IsPopup = false;
                    __spvm.UcAgentCodeVM.IsShowAgentRemark = false;

                    __spvm.UcAgentCodeVM2.IsPopup = false;
                    __spvm.UcAgentCodeVM2.IsShowAgentRemark = false;
                }
                return __spvm;
            }
        }

        private UcPagerViewModel __ucPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (__ucPagerVM == null) {
                    __ucPagerVM = new UcPagerViewModel();
                    __ucPagerVM.PageSize = 100;
                    __ucPagerVM.PageNum = 1;
                    __ucPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return __ucPagerVM;
            }
        }

        #region Custom Query
        private bool __sortedCustomQueryColumnAcsc = false;
        public bool SortedCustomQueryColumnAcsc {
            get { return __sortedCustomQueryColumnAcsc; }
            set {
                Set(() => SortedCustomQueryColumnAcsc, ref __sortedCustomQueryColumnAcsc, value);
            }
        }

        private CustomQueryView __customQueryData;
        public CustomQueryView CustomQueryData {
            get {
                if (__customQueryData == null)
                    __customQueryData = new CustomQueryView();
                return __customQueryData;
            }
        }

        private Option __visibleCustomQueryColumn;
        public Option VisibleCustomColumn {
            get { return __visibleCustomQueryColumn; }
            set {
                Set(() => VisibleCustomColumn, ref __visibleCustomQueryColumn, value);
                RaisePropertyChanged("VisibleCustomColumn");
            }
        }

        private string __sortedCustomQueryColumn = "";
        public string SortedCustomQueryColumn {
            get { return __sortedCustomQueryColumn; }
            set {
                Set(() => SortedCustomQueryColumn, ref __sortedCustomQueryColumn, value);
            }
        }

        private string __sortedCustomQueryColumnName = "";
        public string SortedCustomQueryColumnName {
            get { return __sortedCustomQueryColumnName; }
            set {
                Set(() => SortedCustomQueryColumnName, ref __sortedCustomQueryColumnName, value);
            }
        }
        #endregion Custom Query
        #endregion PROPERTY

        #region CONSTRUCTOR
        public BookingAirTicketLstViewModel(IBookingRepository pBookingRepository) {
            __repository = pBookingRepository;
        }
        #endregion CONSTRUCTOR

        #region OVERRIDE FUNCTIONS
        public override bool Before_SearchCommand() {
            return base.Before_SearchCommand();
        }

        public override void Preload() {
            //Set_CommandEnable(CommandLst.AddCommand, true);
            //Set_CommandEnable(CommandLst.SearchCommand, true);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            Set_CommandEnable(CommandLst.DelCommand, false);

            #region Custom Query
            CustomQueryData.VisibleColumn = new Option();
            CustomQueryData.VisibleColumn.PropertyChanged -= OnUcList12VMItemPropertyChanged;
            CustomQueryData.VisibleColumn.PropertyChanged += OnUcList12VMItemPropertyChanged;
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, __spvm, LoginInfo.wUsrSysLang, typeof(GetBookingAirTicketLstResult));

            //Avoid repeating property change after StartLoadingCustomQueryView
            __spvm.PropertyChanged -= SPVM_PropertyChanged;
            __spvm.PropertyChanged += SPVM_PropertyChanged;

            if (__spvm.ItemList.Where(obj => obj.IsSelected).FirstOrDefault() != null)
                AddPropertyChangedForColumnCheckBox();

            SortedCustomQueryColumn = CustomQueryData.SortedColumn;
            SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
            SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

            GetFilterResult(__spvm.ItemList.Where(obj => obj.IsSelected).FirstOrDefault() == null);
            #endregion Custom Query

            LoadData();
            base.Preload();
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteData(pParam.bData as GetBookingAirTicketLstResult);
        }

        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bData = BookingAirTicketData, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.BOOKINGAIRDTL };
            CreatePopup(typeof(BookingAirTicketDtlView), string.Empty, _param, true, ActionType.INSERT);
            LoadData();
            base.Run_AddCommand();
        }

        public override void Run_ResetCommand() {
            if (__spvm != null) {
                __spvm.Reset();
            }

            #region Custom Query
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, __spvm, LoginInfo.wUsrSysLang, typeof(GetBookingAirTicketLstResult));

            SortedCustomQueryColumn = CustomQueryData.SortedColumn;
            SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
            SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

            GetFilterResult(__spvm.ItemList.Where(obj => obj.IsSelected).FirstOrDefault() == null);
            #endregion Custom Query

            LoadData();
            base.Run_ResetCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr = __spvm.GetSearchStr();

            GetFilterResult(false);
            __ucPagerVM.PageNum = 1;
            //LoadData(); This command is run inside __UcPagerVM Property Changed.
            base.Run_SearchCommand();
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.BOOKINGAIRTICKETLST;
            ModuleTitle = ViewModelCode.BOOKINGAIRTICKETLST;
            TitleName = Lang.typeBOOKINGAIRTICKETLST_Core;
            base.Set_ViewModel();
        }
        #endregion OVERRIDE FUNCTIONS

        #region ASYNC CALLS
        private async void LoadData() {
            this.IsBusy = true;

            var list = await this.LoadData(UcPagerVM.PageNum, UcPagerVM.PageSize);
            if (list?.Any() == true) {
                BookingAirTicketData = new ObservableCollection<GetBookingAirTicketLstResult>(list);
                __ucPagerVM.RecordCount = BookingAirTicketData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                if (__spvm != null) {
                    __spvm.ShowShortSearchPanel();
                }
            } else {
                if (BookingAirTicketData != null)
                    BookingAirTicketData.Clear();
                __ucPagerVM.RecordCount = 0;
            }

            this.IsBusy = false;
        }

        private async Task<GetBookingAirTicketLstResult[]> LoadData(int pageNum, int pageSize) {
            var request = new GetBookingAirTicketLstRt() {
                pRefNo = __refNoKey,
                pFromDebitDt = __fromDebitDtKey,
                pToDebitDt = __toDebitDtKey,
                pDebitCounterRidXML = __debitCounterRidXMLKeys.ToArray(),
                pReqDeptCode = __reqDeptCodeKey,
                pFollowUpDeptCode = __followUpDeptCodeKey,
                pDebitAgentCodeIn = __debitAgentCodeInKey,
                pReqAgentCodeIn = __reqAgentCodeInKey,
                pTravelAgencyRid = __travelAgencyRidKey,
                pOrderNo = __orderNoKey,
                pFlightType = __flightTypeKey,
                pDepartureAirportRid = __departureAirportRidKey,
                pTakeOffDt = __takeOffDtKey,
                pArrivalAirportRid = __arrivalAirportRidKey,
                pArrivalDt = __arrivalDtKey,
                pTicketCollectionCdXML = __ticketCollectionCdXMLKeys.ToArray(),
                pPaymentMethod = __paymentMethodKey,
                pIsTicketCollected = __isTicketCollectedKey,
                pBookingStatusXML = __bookingStatusXMLKeys.ToArray(),
                pSort = SortedCustomQueryColumn,
                bLangCd = LoginInfo.wUsrSysLang,
                bPageNum = pageNum,
                bPageSize = pageSize
            };

            try {
                var response = await __repository.GetBookingAirTicketLstAsync(request);
                if (response.msg == "OK") {
                    if (response.wRecordCount > 0) {
                        var list = response.wLst;
                        ObservableCollection<Option> _cityLst = Helper.Utils.GetLookupList("CITY", true, false);
                        list.Foreach(x => {
                            x.wFirstDepartureAirportAndCity = x.wFirstDepartureAirport + _cityLst.Where(m => m.Key == x.wFirstDepartAirportCityCd).Select(s => s.Title).FirstOrDefault();
                            x.wSecondArrivalAirportAndCity = x.wSecondArrivalAirport + _cityLst.Where(m => m.Key == x.wSecondArrivalAirportCityCd).Select(s => s.Title).FirstOrDefault();
                        });

                        string _sort = __ucPagerVM.SortParam ?? string.Empty;
                        if (!string.IsNullOrEmpty(_sort)) {
                            if (_sort.IndexOf("|txtDebitDt_DESC|") == 0) {//wDebitDt
                                list = list.OrderByDescending(s => s.wDebitDt).ToArray();
                            } else if (_sort.IndexOf("|txtDebitDt|") == 0) {
                                list = list.OrderBy(s => s.wDebitDt).ToArray();
                            } else if (_sort.IndexOf("|wDebitServiceCounter_DESC|") == 0) { //wDebitServiceCounter
                                list = list.OrderByDescending(s => s.wDebitServiceCounter).ToArray();
                            } else if (_sort.IndexOf("|wDebitServiceCounter|") == 0) {
                                list = list.OrderBy(s => s.wDebitServiceCounter).ToArray();
                            } else if (_sort.IndexOf("|wTotalAmt_DESC|") == 0) {
                                list = list.OrderByDescending(s => s.wTotalAmt).ToArray();
                            } else if (_sort.IndexOf("|wTotalAmt|") == 0) {
                                list = list.OrderBy(s => s.wTotalAmt).ToArray();
                            } else if (_sort.IndexOf("|wOrderNumber_DESC|") == 0) {
                                list = list.OrderByDescending(s => s.wOrderNo).ToArray();
                            } else if (_sort.IndexOf("|wOrderNumber|") == 0) {
                                list = list.OrderBy(s => s.wOrderNo).ToArray();
                            } else if (_sort.IndexOf("|wUpdByCName_DESC|") == 0) {
                                list = list.OrderByDescending(s => s.wUpdByCName).ToArray();
                            } else if (_sort.IndexOf("|wUpdByCName|") == 0) {
                                list = list.OrderBy(s => s.wUpdByCName).ToArray();
                            }
                        }
                        return list;
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + response.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
            return null;
        }

        public async override void Run_ListViewExportAllCommand(object pListView) {
            this.IsBusy = true;

            var list = await this.LoadData(1, int.MaxValue);
            if (list?.Any() == true) {
                ExportToExcel.ExportFromListView<GetBookingAirTicketLstResult>(pListView as ListView, list);
            }

            base.Run_ListViewExportAllCommand(pListView);

            this.IsBusy = false;
        }
        #endregion ASYNC CALLS

        #region PRIVATE FUNCTIONS
        private void EditData(object pRecord) {
            GetBookingAirTicketLstResult _rec = pRecord as GetBookingAirTicketLstResult;
            ModelBase _param = new ModelBase() { bData = _rec, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.BOOKINGAIRTICKETLST, bRowID = _rec.wBookingRid };
            CreatePopup(typeof(BookingAirTicketDtlView), string.Empty, _param, true, _param.bActionType);
            LoadData();
        }

        private void GetFilterResult(bool pIsInit) {
            __arrivalAirportRidKey = null;
            __arrivalDtKey = null;
            __bookingStatusXMLKeys = new List<MultipleSelection<string>>();
            __debitAgentCodeInKey = null;
            __debitCounterRidXMLKeys = new List<MultipleSelection<long>>();
            __departureAirportRidKey = null;
            __flightTypeKey = null;
            __followUpDeptCodeKey = null;
            __fromDebitDtKey = null;
            __isTicketCollectedKey = null;
            __orderNoKey = null;
            __paymentMethodKey = null;
            __refNoKey = null;
            __reqAgentCodeInKey = null;
            __reqDeptCodeKey = null;
            __takeOffDtKey = null;
            __ticketCollectionCdXMLKeys = new List<MultipleSelection<long>>();
            __toDebitDtKey = null;
            __travelAgencyRidKey = null;

            if (!pIsInit) {
                __arrivalAirportRidKey = long.Parse(__spvm.UcList7VM.Key);
                __debitAgentCodeInKey = __spvm.UcAgentCodeVM.wAgentCodeIn;
                __departureAirportRidKey = long.Parse(__spvm.UcList6VM.Key);
                __flightTypeKey = __spvm.UcList5VM.Key;
                __followUpDeptCodeKey = __spvm.UcList3VM.Key;
                __orderNoKey = __spvm.wText2;
                __paymentMethodKey = __spvm.UcList9VM.Key;
                __refNoKey = __spvm.wText1;
                __reqAgentCodeInKey = __spvm.UcAgentCodeVM2.wAgentCodeIn;
                __reqDeptCodeKey = __spvm.UcList2VM.Key;
                __travelAgencyRidKey = long.Parse(__spvm.UcList4VM.Key);

                if (__spvm.UcDateTimePeriodVM.wFmDate != null)
                    __fromDebitDtKey = __spvm.UcDateTimePeriodVM.wFmDate.Value.Date;

                if (__spvm.UcDateTimePeriodVM.wToDate != null)
                    __toDebitDtKey = __spvm.UcDateTimePeriodVM.wToDate.Value.Date.AddDays(1).AddMilliseconds(-1);

                if (__spvm.UcDateVM.wDate != null)
                    __takeOffDtKey = __spvm.UcDateVM.wDate.Value.Date;

                if (__spvm.UcDate2VM.wDate != null)
                    __arrivalDtKey = __spvm.UcDate2VM.wDate.Value.Date;

                __spvm.UcList1VM.ItemList.Where(obj => obj.IsSelected == true).ToList().ForEach(obj => { __debitCounterRidXMLKeys.Add(new MultipleSelection<long>() { SelectionItem = long.Parse(obj.Key) }); });

                foreach (Option _item in __spvm.UcList8VM.ItemList.Where(obj => obj.IsSelected == true)) {
                    long _id = long.Parse(_item.Key);
                    if (SysInfo.mServiceCounter != null && SysInfo.mServiceCounter.Count > 0 && SysInfo.mServiceCounter.Where(obj => obj.RowID == _id) != null) {
                        long _selectionItem = long.Parse(SysInfo.mServiceCounter.Where(obj => obj.RowID == _id).Select(obj => obj.wCollectionPointCd).FirstOrDefault() ?? "0");
                        __ticketCollectionCdXMLKeys.Add(new MultipleSelection<long>() { SelectionItem = _selectionItem });
                    }
                }

                __spvm.UcList11VM.ItemList.Where(obj => obj.IsSelected == true).ToList().ForEach(obj => { __bookingStatusXMLKeys.Add(new MultipleSelection<string>() { SelectionItem = obj.Key }); });

                if (__spvm.UcList10VM.Key == "Y")
                    __isTicketCollectedKey = "true";
                else if (__spvm.UcList10VM.Key == "N")
                    __isTicketCollectedKey = "false";
            }
        }

        private void LoadAirport() {
            DataList<Option> _airportLst = new DataList<Option>();
            _airportLst.Add(new Option { Title = string.Empty, Key = "0" });
            try {
                GetAirportListForBookingRp _u = __repository.GetAirportList(new GetAirportListForBookingRt());

                if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {
                    foreach (GetAirportListForBookingResult _result in _u.wLst.Where(obj => obj.wLangCd.ToLower() == LoginInfo.wUsrSysLang.ToLower() && obj.wStatus != 'T'))
                        _airportLst.Add(new Option { Title = _result.wCode.Trim() + ", " + (LoginInfo.wUsrSysLang.ToLower().Equals("zh-tw") ? _result.wCName : _result.wEName) + ", " + _result.wCity.Trim(), Key = _result.RowID.ToString() });
                }

                ArrivalAirportLst = _airportLst;
                DepartureAirportLst = _airportLst;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        private void LoadDepartment() {
            try {
                DataList<Option> _departmentLst = new DataList<Option>();
                _departmentLst.Add(new Option { Title = string.Empty, Key = string.Empty });

                if (DepartmentLst.OptionsForRealDept != null && DepartmentLst.OptionsForRealDept.Count > 0) {
                    foreach (Option _result in DepartmentLst.OptionsForRealDept.ToList())
                        _departmentLst.Add(new Option { Title = _result.Key.Trim() + " - " + _result.Title.Trim(), Key = _result.Key.ToString() });
                }

                ReqDeptCodeLst = _departmentLst;
                FollowUpDeptCodeLst = _departmentLst;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        private void LoadFlightType() {
            try {
                FlightTypeLst = new DataList<Option>(Helper.Utils.GetLookupList(CRMConstant.AirTicketType));
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        private void LoadIsTicketCollected() {
            try {
                DataList<Option> _isTicketCollectedLst = new DataList<Option>();
                _isTicketCollectedLst.Add(new Option { Title = string.Empty, Key = null });

                if (CRMYesNoOptionLst.Options != null && CRMYesNoOptionLst.Options.Count() > 0) {
                    foreach (Option _result in CRMYesNoOptionLst.Options)
                        _isTicketCollectedLst.Add(_result);
                }

                IsTicketCollectedLst = _isTicketCollectedLst;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        private void LoadPaymentMethod() {
            try {
                PaymentMethodLst = new DataList<Option>(Helper.Utils.GetLookupList("PAYMENT_TYPE", true));
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        private void LoadServiceCounter() {
            try {
                DataList<Option> _serviceCounterLst = new DataList<Option>();

                if (SysInfo.mServiceCounter != null && SysInfo.mServiceCounter.Count > 0) {
                    foreach (mServiceCounterModel _result in SysInfo.mServiceCounter.ToList())
                        _serviceCounterLst.Add(new Option { Title = _result.wCode + " - " + _result.wName, Key = _result.RowID.ToString() });
                }

                ServiceCounterLst = _serviceCounterLst;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        private void LoadStatus() {
            StatusLst = Helper.Utils.GetLookupList("AIR_TICKET_BOOKING_STATUS", false);
        }

        private void LoadTicketCollectionCd() {
            try {
                DataList<Option> _ticketCollectionCdLst = new DataList<Option>();
                GetTicketCollectionPointRp _u = __repository.GetTicketCollectionPoint(new GetTicketCollectionPointRt() { pStatus = 'A', bLangCd = LoginInfo.wUsrSysLang, pBookingType = "AIRTICKET" });

                //Note : Pls note that Key is Service Counter Rid but not Ticket Collection Point Rid so that conversion of default value in custom query can be performed with LoginInfo.wServiceCounterRid
                if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {
                    foreach (GetTicketCollectionPoint_BookingResult _result in _u.wLst)
                        if (SysInfo.mServiceCounter != null && SysInfo.mServiceCounter.Count > 0 && SysInfo.mServiceCounter.Where(obj => obj.wCollectionPointCd == _result.RowID.ToString()).FirstOrDefault() != null) {
                            string _key = SysInfo.mServiceCounter.Where(obj => obj.wCollectionPointCd == _result.RowID.ToString()).Select(obj => obj.RowID.ToString()).FirstOrDefault();
                            _ticketCollectionCdLst.Add(new Option { Title = _result.wCode + " - " + _result.wName, Key = _key });
                        }
                }

                TicketCollectionCdLst = _ticketCollectionCdLst;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        private void LoadTravelAgency() {
            try {
                DataList<Option> _travelAgencyLst = new DataList<Option>();
                _travelAgencyLst.Add(new Option { Title = string.Empty, Key = "0" });
                GetTravelAgencyListRp _u = __repository.GetTravelAgencyList(new GetTravelAgencyListRt() { pStatus = 'A', bLangCd = LoginInfo.wUsrSysLang });

                if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {
                    foreach (GetTravelAgencyList_BookingResult _result in _u.wLst.Where(obj => obj.wIsAirTic == 'Y'))
                        _travelAgencyLst.Add(new Option { Title = _result.wCode + " - " + _result.wName, Key = _result.RowID.ToString() });
                }

                TravelAgencyLst = _travelAgencyLst;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        private void OnDeleteData(GetBookingAirTicketLstResult pResult) {
            IsBusy = true;
            try {
                ActionBookingAirTicketResultData = new ActionBookingAirTicketRt();

                //GetBookingAirTicketResult _result = new GetBookingAirTicketResult();

                //_result.RowID = pResult.RowID;
                //_result.wBookingRid = pResult.wBookingRid;
                //_result.wBookingStatus = pResult.wBookingStatus;
                //ActionBookingAirTicketResultData.pBookingAirTicketResult = pResult;

                SetBooking(pResult);
                SetAirBookingDetails(pResult);
                SetAirTicketRoutess(pResult);
                ActionBookingAirTicketResultData.bActionType = 'D';
                ActionBookingAirTicketResultData.bMainCompNo = LoginInfo.wCompMainNo;
                ActionBookingAirTicketResultData.bNonceToken = __nonceGuid;

                ActionBookingAirTicketRp _rp = __repository.ActionBookingAirTicket(ActionBookingAirTicketResultData, ActionType.DELETE);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Air Booking  Delete", ex.Message));
            }

            LoadData();
        }

        private void RemoveBookingAirTicket(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord });
            }
        }

        private void SendSMS(object pRecord) {
            try {
                GetBookingAirTicketLstResult _rec = pRecord as GetBookingAirTicketLstResult;
                // Send SMS
                CreatePopup(typeof(PopupCRMSMSPreviewView), "", new ModelBase() {
                    bPageActionType = SMSTemplateType.SMS_CRM_AIRTICKETBOOKING,
                    bRowID = _rec.wBookingRid,
                    bRefNo = "SMS_CRM_AIRTICKETBOOKING"
                }, true);
                //-----------------------------------------------------------------
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Send SMS - Air Ticket Booking", ex.Message));
            } finally {
                IsBusy = false;
            }
        }

        private void SetAirBookingDetails(GetBookingAirTicketLstResult _result) {
            if (_result != null) {
                ActionBookingAirTicketResultData.pBookingAirTicketResult = new BookingService.GetBookingAirTicketResult();
                ActionBookingAirTicketResultData.pBookingAirTicketResult.wStatus = 'A';
                ActionBookingAirTicketResultData.pBookingAirTicketResult.RowID = _result.RowID;
                ActionBookingAirTicketResultData.pBookingAirTicketResult.wBookingRid = _result.wBookingRid;
                ActionBookingAirTicketResultData.pBookingAirTicketResult.wIsRefund = _result.wIsRefund;
                //ActionBookingAirTicketResultData.pBookingAirTicketResult.wUpdBy = LoginInfo.wUserRid.GetValueOrDefault();
                ActionBookingAirTicketResultData.pBookingAirTicketResult.wUpdBy = base.UpdateUserRid ?? 0;
                ActionBookingAirTicketResultData.pBookingAirTicketResult.wUpdDt = DateTime.Now;
                ActionBookingAirTicketResultData.pBookingAirTicketResult.wExpiryDt = _result.wExpiryDt;
            }
        }

        private void SetBooking(GetBookingAirTicketLstResult _result) {
            ActionBookingAirTicketResultData.pBookingResult = new SetBookingResult();
            ActionBookingAirTicketResultData.pBookingResult.RowID = _result.wBookingRid;
            //ActionBookingAirTicketResultData.pBookingResult.wUpdBy = LoginInfo.wUserRid.GetValueOrDefault();
            ActionBookingAirTicketResultData.pBookingResult.wUpdBy = base.UpdateUserRid ?? 0;
            ActionBookingAirTicketResultData.pBookingResult.wCancelBy = LoginInfo.wUserRid.GetValueOrDefault();
        }

        #region Custom Query
        /// <summary>
        /// Method AddPropertyChangedForColumnCheckBox add handler for all check boxes
        /// </summary>
        private void AddPropertyChangedForColumnCheckBox() {
            try {
                foreach (Option _item in __spvm.UcList12VM.ItemList.ToList()) {
                    _item.PropertyChanged -= OnUcList12VMItemPropertyChanged;
                    _item.PropertyChanged += OnUcList12VMItemPropertyChanged;
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        /// <summary>
        /// Event OnSPVMSelectedItemPropertyChanged will handle category selection
        /// However, reset will also trigger this method
        /// </summary>
        /// <param name="sender"></param>
        /// <param name="e"></param>
        private void OnSPVMSelectedItemPropertyChanged(object sender, PropertyChangedEventArgs e) {
            try {
                CustomQueryData.StartLoadingCustomQueryView(false, FunctionCd, __spvm, LoginInfo.wUsrSysLang, typeof(GetBookingAirTicketLstResult), "", 0, (sender as Option).Key);
                if ((sender as Option).Key != "")
                    AddPropertyChangedForColumnCheckBox();

                SortedCustomQueryColumn = CustomQueryData.SortedColumn;
                SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
                SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

                GetFilterResult(false);
                LoadData();
                __spvm.RefreshLayout();
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        /// <summary>
        /// Event OnUcList12VMItemPropertyChanged will listen to all column check boxes
        /// It will also be useful when initialize the column check boxes list
        /// </summary>
        /// <param name="sender"></param>
        /// <param name="e"></param>
        private void OnUcList12VMItemPropertyChanged(object sender, PropertyChangedEventArgs e) {
            try {
                VisibleCustomColumn = null;
                VisibleCustomColumn = sender as Option;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        /// <summary>
        /// Event SPVM_PropertyChanged will handle spvm property notification
        /// This must be created before event OnSPVMSelectedItemPropertyChanged so that category notification can be received
        /// </summary>
        /// <param name="sender"></param>
        /// <param name="e"></param>
        private void SPVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            SearchPanelViewModel _item = sender as SearchPanelViewModel;
            if (e.PropertyName != "SelectedItem" || _item.SelectedItem == null)
                return;

            _item.SelectedItem.PropertyChanged -= OnSPVMSelectedItemPropertyChanged;
            _item.SelectedItem.PropertyChanged += OnSPVMSelectedItemPropertyChanged;
        }
        #endregion Custom Query
        #endregion PRIVATE FUNCTIONS

        #region PUBLIC FUNCTIONS
        public void SetAirTicketRoutess(GetBookingAirTicketLstResult _result) {
            GetAirTicketRouteLstRt _rt = new GetAirTicketRouteLstRt();
            _rt.pType = "AIRTICKET";
            _rt.pBookingRid = _result.wBookingRid;
            GetAirTicketRouteLstRp _rp = __repository.GetAirTicketRouteLst(_rt);
            if (_rp.msg.Equals("OK") && _rp.wRecordCount > 0) {
                ActionBookingAirTicketResultData.pAirTicketRoutessResult = _rp.wLst;
            }
        }
        #endregion PUBLIC FUNCTIONS

        #region EVENTS
        private void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    LoadData();
                    break;
            }
        }
        #endregion EVENTS
    }
}