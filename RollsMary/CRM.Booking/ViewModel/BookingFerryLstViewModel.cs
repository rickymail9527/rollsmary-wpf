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

    internal class BookingFerryLstViewModel : ViewModelBase {
        #region CLEANUP
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucPagerVM != null) {
                __ucPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                __ucPagerVM.Cleanup();
            }
            __spvm.Cleanup();
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<BookingFerryLstViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion CLEANUP

        #region PRIVATE VARIABLES
        private char? __waivedKey = ' ';
        private DateTime? __debitDtKey;
        private DateTime? __fromDebitDtKey = DateTime.MinValue;
        private DateTime? __fromDepartureDtKey = DateTime.MinValue;
        private DateTime? __toDebitDtKey = DateTime.MaxValue;
        private DateTime? __toDepartureDtKey = DateTime.MaxValue;
        private IBookingRepository __repository;
        private List<MultipleSelection<long>> __debitCounterRidXMLKeys;
        private List<MultipleSelection<long>> __ticketCollectionCdXMLKeys;
        private List<MultipleSelection<string>> __bookingStatusXMLKeys;
        private List<MultipleSelection<string>> __ticketTypeXMLKeys;
        private long? __routeRidKey = 0;
        private long? __travelAgencyRidKey = 0;
        private string __classCdKey = string.Empty;
        private string __debitAgentCodeInKey = string.Empty;
        private string __followUpDeptCodeKey = string.Empty;
        private string __isTicketCollectedKey = string.Empty;
        private string __nonceGuid = Guid.NewGuid().ToString();
        private string __orderNoKey = string.Empty;
        private string __refNoKey = string.Empty;
        private string __reqAgentCodeInKey = string.Empty;
        private string __reqDeptCodeKey = string.Empty;
        #endregion PRIVATE VARIABLES

        #region PROPERTY
        private ActionBookingFerryRt __actionBookingFerryResultData;
        public ActionBookingFerryRt ActionBookingFerryResultData {
            get { return __actionBookingFerryResultData; }
            set {
                Set(() => ActionBookingFerryResultData, ref __actionBookingFerryResultData, value);
            }
        }

        private bool __isReturnBusy = false;
        public bool IsReturnBusy {
            get { return __isReturnBusy; }
            set { Set(() => IsReturnBusy, ref __isReturnBusy, value); }
        }

        private DataList<Option> __classCdLst;
        public DataList<Option> ClassCdLst {
            get { return __classCdLst; }
            set {
                Set(() => ClassCdLst, ref __classCdLst, value);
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

        private DataList<Option> __reqDeptCodeLst;
        public DataList<Option> ReqDeptCodeLst {
            get { return __reqDeptCodeLst; }
            set {
                Set(() => ReqDeptCodeLst, ref __reqDeptCodeLst, value);
            }
        }

        private DataList<Option> __routeLst;
        public DataList<Option> RouteLst {
            get { return __routeLst; }
            set {
                Set(() => RouteLst, ref __routeLst, value);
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
        private DataList<Option> __ticketTypeLst;
        public DataList<Option> TicketTypeLst {
            get { return __ticketTypeLst; }
            set {
                Set(() => TicketTypeLst, ref __ticketTypeLst, value);
            }
        }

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

        private DataList<Option> __waivedLst;
        public DataList<Option> WaivedLst {
            get { return __waivedLst; }
            set {
                Set(() => WaivedLst, ref __waivedLst, value);
            }
        }

        private ICommand __editBookingFerry;
        public ICommand editBookingFerry {
            get {
                if (__editBookingFerry == null) {
                    __editBookingFerry = new RelayCommand<object>((param) => EditBookingFerry(param));
                }
                return __editBookingFerry;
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

        private ICommand __removeBookingFerry;
        public ICommand removeBookingFerry {
            get {
                if (__removeBookingFerry == null)
                    __removeBookingFerry = new RelayCommand<object>((param) => RemoveBookingFerry(param));

                return __removeBookingFerry;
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

        private ObservableCollection<GetBookingFerryLstResult> __bookingFerryData;
        public ObservableCollection<GetBookingFerryLstResult> BookingFerryData {
            get { return __bookingFerryData; }
            set { Set(() => BookingFerryData, ref __bookingFerryData, value); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
            }
        }

        private ObservableCollection<SetAllotmentTicketResult> __ticketAllotmentLstData;
        public ObservableCollection<SetAllotmentTicketResult> TicketAllotmentLstData {
            get { return __ticketAllotmentLstData; }
            set { Set(() => TicketAllotmentLstData, ref __ticketAllotmentLstData, value); }
        }

        private ObservableCollection<SeteVoucherResult> __voucherLstData;
        public ObservableCollection<SeteVoucherResult> VoucherLstData {
            get { return __voucherLstData; }
            set { Set(() => VoucherLstData, ref __voucherLstData, value); }
        }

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

                    LoadClassCd();
                    LoadDepartment();
                    LoadYesNoOptionLst();
                    LoadRoute();
                    LoadServiceCounter();
                    LoadStatus();
                    LoadTicketCollectionCd();
                    LoadTicketType();
                    LoadTravelAgency();

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pRefNo",
                            pControl = SearchControl.Text1,
                            pSeq = 1,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pText_Text = Lang.txtQueryRefNo
                        });

                    //pFromDebitDt & pToDebitDt, label is same as pDebit's one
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
                            pName = "pFromDepartureDt",
                            pControl = SearchControl.DateTimePeriod2,
                            pSeq = 3,
                            pVisibility = true,
                            pDatePeriod_txtDatePeriod = Lang.txtQueryDepartDt,
                            pDatePeriod_IsShowDateShift = false,
                            pDatePeriod_IsShowTime = false
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pRouteRid",
                            pControl = SearchControl.UcList1,
                            pSeq = 4,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = RouteLst.ToList(),
                            pUcList_ItemListName = Lang.txtQueryRoute,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    //pDebitDt, label is same as pFromDebitDt & pToDebitDts' one
                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pDebitDt",
                            pControl = SearchControl.Date,
                            pSeq = 5,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pDate_DateText = Lang.txtDebitDate,
                            pDateIsShowDate = true
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pReqAgentCodeIn",
                            pControl = SearchControl.AgentCode,
                            pSeq = 6,
                            pVisibility = true,
                            pAgentCode_Text = Lang.txtQueryReqAgentCode_Display
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pDebitAgentCodeIn",
                            pControl = SearchControl.AgentCode2,
                            pSeq = 7,
                            pVisibility = true,
                            pAgentCode_Text = Lang.txtQueryAgentCode_Display
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pDebitCounterRidXML",
                            pControl = SearchControl.UcList2,
                            pSeq = 8,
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
                            pControl = SearchControl.UcList3,
                            pSeq = 9,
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
                            pControl = SearchControl.UcList4,
                            pSeq = 10,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = FollowUpDeptCodeLst.ToList(),
                            pUcList_ItemListName = Lang.txtQueryDeptFollwedCd,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pOrderNo",
                            pControl = SearchControl.Text2,
                            pSeq = 11,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pText_Text = Lang.txtQueryOrderNo
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pTravelAgencyRid",
                            pControl = SearchControl.UcList5,
                            pSeq = 12,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = TravelAgencyLst.ToList(),
                            pUcList_ItemListName = Lang.txtQueryTravelAgencyRidByName,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pTicketTypeXML",
                            pControl = SearchControl.UcList6,
                            pSeq = 13,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = TicketTypeLst.ToList(),
                            pUcList_ItemListName = Lang.txtQueryTicketType,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Multiple,
                            pUcList_ShowType = UcListShowType.ListBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pClassCd",
                            pControl = SearchControl.UcList7,
                            pSeq = 14,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = ClassCdLst.ToList(),
                            pUcList_ItemListName = Lang.txtQueryClassCd,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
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
                            pName = "pIsTicketCollected",
                            pControl = SearchControl.UcList9,
                            pSeq = 16,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = IsTicketCollectedLst.ToList(),
                            pUcList_ItemListName = Lang.txtQueryIsCollected,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pWaived",
                            pControl = SearchControl.UcList10,
                            pSeq = 17,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = WaivedLst.ToList(),
                            pUcList_ItemListName = Lang.txtQueryWaived,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pBookingStatusXML",
                            pControl = SearchControl.UcList11,
                            pUcList_ItemListName = Lang.wStatus,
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
        public BookingFerryLstViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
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
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, __spvm, LoginInfo.wUsrSysLang, typeof(GetBookingFerryLstResult));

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
            OnDeleteData(pParam.bData as GetBookingFerryLstResult);
        }

        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bData = BookingFerryData, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.BOOKINGFERRYDTL };
            CreatePopup(typeof(BookingFerryDtlView), "", _param, true, ActionType.UPDATE);
            LoadData();
        }

        public override void Run_ResetCommand() {
            if (__spvm != null) {
                __spvm.Reset();
            }

            #region Custom Query
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, __spvm, LoginInfo.wUsrSysLang, typeof(GetBookingFerryLstResult));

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
            FunctionCd = ViewModelCode.BOOKINGFERRYLST;
            ModuleTitle = "BOOKINGFERRYLST";
            TitleName = Lang.typeBOOKINGFERRYLST_Core;
            base.Set_ViewModel();
        }
        #endregion OVERRIDE FUNCTIONS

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

        #region ASYNC CALLS
        private async void LoadData() {
            this.IsBusy = true;

            var list = await this.LoadData(UcPagerVM.PageNum, UcPagerVM.PageSize);
            if (list?.Any() == true) {
                BookingFerryData = new ObservableCollection<GetBookingFerryLstResult>(list);
                __ucPagerVM.RecordCount = BookingFerryData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                if (__spvm != null) {
                    __spvm.ShowShortSearchPanel();
                }
            } else {
                if (BookingFerryData != null)
                    BookingFerryData.Clear();

                __ucPagerVM.RecordCount = 0;
            }

            this.IsBusy = false;
        }

        private async Task<GetBookingFerryLstResult[]> LoadData(int pageNum, int pageSize) {
            var request = new GetBookingFerryRt() {
                pOrderNo = __orderNoKey,
                pFromDebitDt = __fromDebitDtKey,
                pToDebitDt = __toDebitDtKey,
                pFromDepartureDt = __fromDepartureDtKey,
                pToDepartureDt = __toDepartureDtKey,
                pRouteRid = __routeRidKey,
                pDebitDt = __debitDtKey,
                pDebitAgentCodeIn = __debitAgentCodeInKey,
                pDebitCounterRidXML = __debitCounterRidXMLKeys.ToArray(),
                pReqDeptCode = __reqDeptCodeKey,
                pFollowUpDeptCode = __followUpDeptCodeKey,
                pClassCd = __classCdKey,
                pTicketCollectionCdXML = __ticketCollectionCdXMLKeys.ToArray(),
                pIsTicketCollected = __isTicketCollectedKey,
                pWaived = __waivedKey,
                pRefNo = __refNoKey,
                pReqAgentCodeIn = __reqAgentCodeInKey,
                pTravelAgencyRid = __travelAgencyRidKey,
                pTicketTypeXML = __ticketTypeXMLKeys.ToArray(),
                pBookingRefRid = 0,
                pSort = SortedCustomQueryColumn,
                pBookingStatusXML = __bookingStatusXMLKeys.ToArray(),
                bLangCd = LoginInfo.wUsrSysLang,
                bPageNum = pageNum,
                bPageSize = pageSize,
                bIp = LoginInfo.wCurrentIp
            };

            try {
                var response = await __repository.GetBookingFerryLstAsync(request);

                if (response.msg == "OK") {
                    if (response.wRecordCount > 0) {
                        var list = response.wLst;

                        string _sort = __ucPagerVM.SortParam ?? "";
                        if (!string.IsNullOrEmpty(_sort)) {
                            if (_sort.IndexOf("|txtDebitDt_DESC|") == 0) {//wSvCtrCode
                                list = list.OrderByDescending(s => s.wDebitDt).ToArray();
                            } else if (_sort.IndexOf("|txtDebitDt|") == 0) {
                                list = list.OrderBy(s => s.wDebitDt).ToArray();
                            } else if (_sort.IndexOf("|wName_DESC|") == 0) {//wIssueLocation
                                list = list.OrderByDescending(s => s.wTicketId).ToArray();
                            } else if (_sort.IndexOf("|wName|") == 0) {
                                list = list.OrderBy(s => s.wTicketId).ToArray();
                            } else if (_sort.IndexOf("|txtTotalAmt_DESC|") == 0) {//wValidDate
                                list = list.OrderByDescending(s => s.wCost).ToArray();
                            } else if (_sort.IndexOf("|txtTotalAmt|") == 0) {
                                list = list.OrderBy(s => s.wCost).ToArray();
                            } else if (_sort.IndexOf("|wOrderNumber_DESC|") == 0) { //wTicketType
                                list = list.OrderByDescending(s => s.wOrderNo).ToArray();
                            } else if (_sort.IndexOf("|wOrderNumber|") == 0) {
                                list = list.OrderBy(s => s.wOrderNo).ToArray();
                            } else if (_sort.IndexOf("|wRoute_DESC|") == 0) { //wRoute
                                list = list.OrderByDescending(s => s.wRoute).ToArray();
                            } else if (_sort.IndexOf("|wRoute|") == 0) {
                                list = list.OrderBy(s => s.wRoute).ToArray();
                            } else if (_sort.IndexOf("|txtCRMDepartDateTime_DESC|") == 0) { //wFerryClass
                                list = list.OrderByDescending(s => s.wDepartDt).ToArray();
                            } else if (_sort.IndexOf("|txtCRMDepartDateTime|") == 0) {
                                list = list.OrderBy(s => s.wDepartDt).ToArray();
                            } else if (_sort.IndexOf("|txtCRMQuantity_DESC|") == 0) { //wAmount
                                list = list.OrderByDescending(s => s.wQuantity).ToArray();
                            } else if (_sort.IndexOf("|txtCRMQuantity|") == 0) {
                                list = list.OrderBy(s => s.wQuantity).ToArray();
                            } else if (_sort.IndexOf("|wDebitServiceCounter_DESC|") == 0) { //
                                list = list.OrderByDescending(s => s.wDebitServiceCounter).ToArray();
                            } else if (_sort.IndexOf("|wDebitServiceCounter|") == 0) {
                                list = list.OrderBy(s => s.wDebitServiceCounter).ToArray();
                            } else if (_sort.IndexOf("|wDebitAccount_DESC|") == 0) { //
                                list = list.OrderByDescending(s => s.wDebitAccount).ToArray();
                            } else if (_sort.IndexOf("|wDebitAccount|") == 0) {
                                list = list.OrderBy(s => s.wDebitAccount).ToArray();
                            } else if (_sort.IndexOf("|wDebitClient_DESC|") == 0) { //
                                list = list.OrderByDescending(s => s.wDebitClientName).ToArray();
                            } else if (_sort.IndexOf("|wDebitClient|") == 0) {
                                list = list.OrderBy(s => s.wDebitClientName).ToArray();
                            } else if (_sort.IndexOf("|wUpdByCName_DESC|") == 0) { //wUpdBy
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
                ExportToExcel.ExportFromListView<GetBookingFerryLstResult>(pListView as ListView, list);
            }

            base.Run_ListViewExportAllCommand(pListView);

            this.IsBusy = false;
        }
        #endregion ASYNC CALLS

        #region PRIVATE FUNCTIONS
        private void EditBookingFerry(object pRecord) {
            GetBookingFerryLstResult result = pRecord as GetBookingFerryLstResult;

            ModelBase _param = new ModelBase() { bRowID = result.wBookingRid, bData = result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.BOOKINGFERRYLST };

            CreatePopup(typeof(BookingFerryLstView), "", _param, true, ActionType.UPDATE);
        }

        private void EditData(object pRecord) {
            GetBookingFerryLstResult _rec = pRecord as GetBookingFerryLstResult;
            ModelBase _param = new ModelBase() { bData = _rec, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.BOOKINGFERRYLST, bRowID = _rec.wBookingRid };
            CreatePopup(typeof(BookingFerryDtlView), "", _param, true, _param.bActionType);
            LoadData();
        }

        private void GetFilterResult(bool pIsInit) {
            __bookingStatusXMLKeys = new List<MultipleSelection<string>>();
            __classCdKey = null;
            __debitAgentCodeInKey = null;
            __debitCounterRidXMLKeys = new List<MultipleSelection<long>>();
            __debitDtKey = null;
            __followUpDeptCodeKey = null;
            __fromDebitDtKey = null;
            __fromDepartureDtKey = null;
            __isTicketCollectedKey = null;
            __orderNoKey = null;
            __refNoKey = null;
            __reqAgentCodeInKey = null;
            __reqDeptCodeKey = null;
            __routeRidKey = null;
            __ticketCollectionCdXMLKeys = new List<MultipleSelection<long>>();
            __ticketTypeXMLKeys = new List<MultipleSelection<string>>();
            __toDebitDtKey = null;
            __toDepartureDtKey = null;
            __travelAgencyRidKey = null;
            __waivedKey = null;

            if (!pIsInit) {
                __classCdKey = __spvm.UcList7VM.Key;
                __debitAgentCodeInKey = __spvm.UcAgentCodeVM2.wAgentCodeIn;
                __followUpDeptCodeKey = __spvm.UcList4VM.Key;
                __orderNoKey = __spvm.wText2;
                __refNoKey = __spvm.wText1;
                __reqAgentCodeInKey = __spvm.UcAgentCodeVM.wAgentCodeIn;
                __reqDeptCodeKey = __spvm.UcList3VM.Key;
                __routeRidKey = long.Parse(__spvm.UcList1VM.Key ?? "0");
                __travelAgencyRidKey = long.Parse(__spvm.UcList5VM.Key);
                __waivedKey = char.Parse(__spvm.UcList10VM.Key);

                if (__spvm.UcDateTimePeriodVM.wFmDate != null)
                    __fromDebitDtKey = __spvm.UcDateTimePeriodVM.wFmDate.Value.Date;

                if (__spvm.UcDateTimePeriodVM.wToDate != null)
                    __toDebitDtKey = __spvm.UcDateTimePeriodVM.wToDate.Value.Date.AddDays(1).AddMilliseconds(-1);

                if (__spvm.UcDateTimePeriod2VM.wFmDate != null)
                    __fromDepartureDtKey = __spvm.UcDateTimePeriod2VM.wFmDate.Value.Date;

                if (__spvm.UcDateTimePeriod2VM.wToDate != null)
                    __toDepartureDtKey = __spvm.UcDateTimePeriod2VM.wToDate.Value.Date.AddDays(1).AddMilliseconds(-1);

                if (__spvm.UcDateVM.wDate != null)
                    __debitDtKey = __spvm.UcDateVM.wDate.Value.Date;

                __spvm.UcList2VM.ItemList.Where(obj => obj.IsSelected == true).ToList().ForEach(obj => { __debitCounterRidXMLKeys.Add(new MultipleSelection<long>() { SelectionItem = long.Parse(obj.Key) }); });

                foreach (Option _item in __spvm.UcList8VM.ItemList.Where(obj => obj.IsSelected == true)) {
                    long _id = long.Parse(_item.Key);
                    if (SysInfo.mServiceCounter != null && SysInfo.mServiceCounter.Count > 0 && SysInfo.mServiceCounter.Where(obj => obj.RowID == _id) != null) {
                        long _selectionItem = long.Parse(SysInfo.mServiceCounter.Where(obj => obj.RowID == _id).Select(obj => obj.wCollectionPointCd).FirstOrDefault() ?? "0");
                        __ticketCollectionCdXMLKeys.Add(new MultipleSelection<long>() { SelectionItem = _selectionItem });
                    }
                }

                __spvm.UcList6VM.ItemList.Where(obj => obj.IsSelected == true).ToList().ForEach(obj => { __ticketTypeXMLKeys.Add(new MultipleSelection<string>() { SelectionItem = obj.Key }); });

                __spvm.UcList11VM.ItemList.Where(obj => obj.IsSelected == true).ToList().ForEach(obj => { __bookingStatusXMLKeys.Add(new MultipleSelection<string>() { SelectionItem = obj.Key }); });

                if (__spvm.UcList9VM.Key == "Y")
                    __isTicketCollectedKey = "true";
                else if (__spvm.UcList9VM.Key == "N")
                    __isTicketCollectedKey = "false";
            }
        }

        private void loadAllotment(GetBookingFerryLstResult pResult) {
            GetAllotmentTicketRp _allotmentTicketLst = __repository.GetAllotmentTicket(new GetAllotmentTicketRt() { pwBookingRid = pResult.wBookingRid, pwLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });
            if (_allotmentTicketLst.wRecordCount > 0) {
                TicketAllotmentLstData = new ObservableCollection<SetAllotmentTicketResult>();
                SetAllotmentTicketResult _rt;
                if (_allotmentTicketLst.wLst.ToList() != null && _allotmentTicketLst.wLst.ToList().Count > 0) {
                    foreach (GetAllotmentTicketResult item in _allotmentTicketLst.wLst.ToList()) {
                        _rt = new SetAllotmentTicketResult();
                        _rt.RowID = item.RowID;
                        _rt.wBookingRid = item.wBookingRid;
                        _rt.wTicketStatus = "N";
                        _rt.wUpdDt = item.wUpdDt;
                        //_rt.wUpdBy = (long)LoginInfo.wUserRid;
                        _rt.wUpdBy = base.UpdateUserRid ?? 0;
                        TicketAllotmentLstData.Add(_rt);
                    }
                }
            }
        }

        private void LoadClassCd() {
            try {
                ClassCdLst = new DataList<Option>(Helper.Utils.GetLookupList(CRMConstant.FerryClass, true));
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

        private void LoadRoute() {
            try {
                DataList<Option> _routeLst = new DataList<Option>();
                _routeLst.Add(new Option { Title = string.Empty, Key = "0" });
                GetRouteRp _u = __repository.GetRoute(new GetRouteRt { bPageSize = int.MaxValue, pwLangCd = LoginInfo.wUsrSysLang, pwStatus = "A", pwVehicle = "FERRY", bIp = LoginInfo.wCurrentIp });

                if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {
                    foreach (GetRoute_BookingResult result in _u.wLst) {
                        if (result.wIsTwoWay == 'Y')
                            _routeLst.Add(new Option { Title = result.wRouteFromCode + "<->" + result.wRouteToCode + ", " + result.wRouteFrom + "<->" + result.wRouteTo, Key = result.RowID.ToString() });
                        else
                            _routeLst.Add(new Option { Title = result.wRouteFromCode + "->" + result.wRouteToCode + ", " + result.wRouteFrom + "->" + result.wRouteTo, Key = result.RowID.ToString() });
                    }
                }

                RouteLst = _routeLst;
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
            IsBusy = true;
            try {
                StatusLst = Helper.Utils.GetLookupList("FERRY_STATUS", false);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadTicketCollectionCd() {
            try {
                DataList<Option> _ticketCollectionCdLst = new DataList<Option>();
                GetTicketCollectionPointRp _u = __repository.GetTicketCollectionPoint(new GetTicketCollectionPointRt() { pStatus = 'A', bLangCd = LoginInfo.wUsrSysLang, pBookingType = "FERRY", bIp = LoginInfo.wCurrentIp });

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

        private void LoadTicketType() {
            try {
                TicketTypeLst = new DataList<Option>(Helper.Utils.GetLookupList(CRMConstant.FerryTicketType, false));
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        private void LoadTravelAgency() {
            try {
                DataList<Option> _travelAgencyLst = new DataList<Option>();
                _travelAgencyLst.Add(new Option { Title = string.Empty, Key = "0" });
                GetTravelAgencyListRp _u = __repository.GetTravelAgencyList(new GetTravelAgencyListRt() { pStatus = 'A', bLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });

                if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {
                    foreach (GetTravelAgencyList_BookingResult _result in _u.wLst)
                        _travelAgencyLst.Add(new Option { Title = _result.wCode + " - " + _result.wName, Key = _result.RowID.ToString() });
                }

                TravelAgencyLst = _travelAgencyLst;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        private void LoadVocherLst(List<GeteVoucherResult> pResult) {
            VoucherLstData = new ObservableCollection<SeteVoucherResult>();
            SeteVoucherResult rt;
            if (pResult != null && pResult.Count > 0) {
                foreach (GeteVoucherResult item in pResult) {
                    rt = new SeteVoucherResult();
                    rt.RowID = item.RowID;
                    rt.wBookingRid = item.wBookingRid;
                    rt.wVoucherRid = item.wVoucherRid;
                    rt.wStatus = "T";
                    rt.wUpdBy = item.wUpdBy;
                    VoucherLstData.Add(rt);
                }
            }
        }

        private void LoadVoucher(long pBookingRid) {
            GeteVoucherRp _eVoucherLst = __repository.GeteVoucher(new GeteVoucherRt() { pwBookingRid = pBookingRid, bIp = LoginInfo.wCurrentIp });
            if (_eVoucherLst.wRecordCount > 0) {
                LoadVocherLst(_eVoucherLst.wLst.ToList());
            } else {
                VoucherLstData = new ObservableCollection<SeteVoucherResult>();
            }
        }

        private void LoadYesNoOptionLst() {
            try {
                DataList<Option> _isTicketCollectedLst = new DataList<Option>();
                DataList<Option> _waivedLst = new DataList<Option>();
                _isTicketCollectedLst.Add(new Option { Title = string.Empty, Key = null });
                _waivedLst.Add(new Option { Title = string.Empty, Key = " " });

                if (CRMYesNoOptionLst.Options != null && CRMYesNoOptionLst.Options.Count() > 0) {
                    foreach (Option _result in CRMYesNoOptionLst.Options) {
                        _isTicketCollectedLst.Add(_result);
                        _waivedLst.Add(_result);
                    }
                }

                IsTicketCollectedLst = _isTicketCollectedLst;
                WaivedLst = _waivedLst;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        private void OnDeleteData(GetBookingFerryLstResult pRecord) {
            IsBusy = true;
            try {
                GetBookingFerryLstResult result = pRecord;
                ActionBookingFerryRt _rt = new ActionBookingFerryRt();
                ActionBookingFerryResultData = new ActionBookingFerryRt() { bIp = LoginInfo.wCurrentIp };
                ActionBookingFerryResultData.pBookingFerryResult = new GetBookingFerryResult();
                VoucherLstData = new ObservableCollection<SeteVoucherResult>();
                SetFerryBookingDetails(result);
                SetBookingFerryActivityLogForDelete(result);
                loadAllotment(result);
                LoadVoucher(result.wBookingRid);
                if (VoucherLstData != null && VoucherLstData.Count > 0) {
                    ActionBookingFerryResultData.pEVoucherResult = VoucherLstData.ToArray();
                }
                if (TicketAllotmentLstData != null) {
                    ActionBookingFerryResultData.pAllotmentTicketResult = TicketAllotmentLstData.ToArray();
                }
                _rt = ActionBookingFerryResultData;
                _rt.bActionType = 'D';
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bNonceToken = __nonceGuid;
                _rt.bIp = LoginInfo.wCurrentIp;

                ActionBookingFerryRp _rp = __repository.ActionBookingFerry(_rt, ActionType.DELETE);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Booking Ferry Delete", ex.Message));
            } finally {
                IsBusy = false;
            }

            LoadData();
        }

        private void RemoveBookingFerry(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord });
            }
        }

        private void SendSMS(object pRecord) {
            try {
                GetBookingFerryLstResult result = pRecord as GetBookingFerryLstResult;
                // Send SMS
                CreatePopup(typeof(PopupCRMSMSPreviewView), "", new ModelBase() {
                    bPageActionType = SMSTemplateType.SMS_CRM_FERRYBOOKING,
                    bRowID = result.wBookingRid,
                    bRefNo = "SMS_CRM_FERRYBOOKING"
                }, true);
                //-----------------------------------------------------------------
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Send SMS - Ferry Ticket Booking", ex.Message));
            } finally {
                IsBusy = false;
            }
        }

        private void SetBookingFerryActivityLogForDelete(GetBookingFerryLstResult pResult) {
            if (pResult == null) {
                return;
            }
            string wCategory = string.Empty;
            if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                foreach (mCRMLookupModel item in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "BOOKING_CATEGORY").ToList()) {
                    if (item.wTitle.ToUpper().Equals("FERRY BOOKING")) {
                        wCategory = item.wCode;
                        break;
                    }
                }
            }
            if (string.IsNullOrEmpty(wCategory)) {
                wCategory = "FERRY BOOKING";
            }
        }

        private void SetFerryBookingDetails(GetBookingFerryLstResult pResult) {
            if (pResult != null) {
                ActionBookingFerryResultData.pBookingFerryResult.RowID = pResult.RowID;
                if (!string.IsNullOrEmpty(pResult.wBookingStatus) && pResult.wBookingStatus.ToLower().Equals("c")) {
                    ActionBookingFerryResultData.pBookingFerryResult.wBookingStatus = "RF";
                } else {
                    ActionBookingFerryResultData.pBookingFerryResult.wBookingStatus = "CL";
                }
                ActionBookingFerryResultData.pBookingFerryResult.wStatus = 'T';
                ActionBookingFerryResultData.pBookingFerryResult.wWaived = 'N';
                ActionBookingFerryResultData.pBookingFerryResult.wUseBlackCard = 'N';
                //ActionBookingFerryResultData.pBookingFerryResult.wUpdBy = LoginInfo.wUserRid.GetValueOrDefault();
                ActionBookingFerryResultData.pBookingFerryResult.wUpdBy = base.UpdateUserRid ?? 0;
                ActionBookingFerryResultData.pBookingFerryResult.wBookingRid = pResult.wBookingRid;

                ActionBookingFerryResultData.pBookingResult = new SetBookingResult();
                ActionBookingFerryResultData.pBookingResult.RowID = pResult.wBookingRid;
                ActionBookingFerryResultData.pBookingResult.wCancelBy = LoginInfo.wUserRid.GetValueOrDefault();
                //ActionBookingFerryResultData.pBookingResult.wUpdBy = LoginInfo.wUserRid.GetValueOrDefault();
                ActionBookingFerryResultData.pBookingResult.wUpdBy = base.UpdateUserRid ?? 0;
            }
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
                CustomQueryData.StartLoadingCustomQueryView(false, FunctionCd, __spvm, LoginInfo.wUsrSysLang, typeof(GetBookingFerryLstResult), "", 0, (sender as Option).Key);
                if ((sender as Option).Key != "")
                    AddPropertyChangedForColumnCheckBox();

                SortedCustomQueryColumn = CustomQueryData.SortedColumn;
                SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
                SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

                GetFilterResult(false);
                __ucPagerVM.PageNum = 1;
                //LoadData(); This command is run inside __UcPagerVM Property Changed.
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
    }
}