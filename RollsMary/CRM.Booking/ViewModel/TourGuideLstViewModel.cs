using CRM.Booking.BookingService;
using CRM.Booking.Service;
using CRM.Booking.View;
using CRM.Share.Helper;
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

    internal class TourGuideLstViewModel : ViewModelBase {
        #region CLEANUP
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__UcPagerVM != null) {
                __UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                __UcPagerVM.Cleanup();
            }
            __spvm.Cleanup();
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<TourGuideLstViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion CLEANUP

        #region PRIVATE VARIABLES
        private DateTime? __endtDtKey;
        private DateTime? __fromDebitDtKey = DateTime.MinValue;
        private DateTime? __startDtKey;
        private DateTime? __toDebitDtKey = DateTime.MaxValue;
        private IBookingRepository __repository;
        private List<MultipleSelection<long>> __debitCounterRidXMLKeys;
        private List<MultipleSelection<string>> __bookingStatusXMLKeys;
        private long? __travelAgencyRidKey = 0;
        private string __debitAgentCodeInKey = string.Empty;
        private string __followUpDeptCodeKey = string.Empty;
        private string __nonceGuid = Guid.NewGuid().ToString();
        private string __orderNoKey = string.Empty;
        private string __paymentMethodKey = string.Empty;
        private string __refNoKey = string.Empty;
        private string __regionKey = string.Empty;
        private string __reqAgentCodeInKey = string.Empty;
        private string __reqDeptCodeKey = string.Empty;
        #endregion PRIVATE VARIABLES

        #region PROPERTY
        private ActionBookingFerryResult __actionBookingTourResultData;
        public ActionBookingFerryResult ActionBookingTourResultData {
            get { return __actionBookingTourResultData; }
            set {
                Set(() => ActionBookingTourResultData, ref __actionBookingTourResultData, value);
                RaisePropertyChanged("ActionBookingTourResultData ");
            }
        }

        private ActionBookingTourRt __actionTourBookingResultData;
        public ActionBookingTourRt ActionTourBookingResultData {
            get { return __actionTourBookingResultData; }
            set {
                Set(() => ActionTourBookingResultData, ref __actionTourBookingResultData, value);
                RaisePropertyChanged("ActionTourBookingResultData ");
            }
        }

        private DataList<Option> __followUpDeptCodeLst;
        public DataList<Option> FollowUpDeptCodeLst {
            get { return __followUpDeptCodeLst; }
            set {
                Set(() => FollowUpDeptCodeLst, ref __followUpDeptCodeLst, value);
            }
        }

        private DataList<Option> __paymentMethodLst;
        public DataList<Option> PaymentMethodLst {
            get { return __paymentMethodLst; }
            set {
                Set(() => PaymentMethodLst, ref __paymentMethodLst, value);
            }
        }

        private DataList<Option> __regionLst;
        public DataList<Option> RegionLst {
            get { return __regionLst; }
            set {
                Set(() => RegionLst, ref __regionLst, value);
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

        private DataList<Option> __travelAgencyLst;
        public DataList<Option> TravelAgencyLst {
            get { return __travelAgencyLst; }
            set {
                Set(() => TravelAgencyLst, ref __travelAgencyLst, value);
            }
        }

        private ICommand __editBookingTour;
        public ICommand editBookingTour {
            get {
                if (__editBookingTour == null) {
                    __editBookingTour = new RelayCommand<object>((param) => EditBookingTour(param));
                }
                return __editBookingTour;
            }
        }

        private ICommand __removeBookingTour;
        public ICommand removeBookingTour {
            get {
                if (__removeBookingTour == null)
                    __removeBookingTour = new RelayCommand<object>((param) => RemoveBookingTour(param));

                return __removeBookingTour;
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

        private ObservableCollection<GetBookingTourGuideLstResult> __BookingTourData;
        public ObservableCollection<GetBookingTourGuideLstResult> BookingTourData {
            get { return __BookingTourData; }
            set { Set(() => BookingTourData, ref __BookingTourData, value); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
                RaisePropertyChanged("StatusLst");
            }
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

                    LoadServiceCounter();
                    LoadDepartment();
                    LoadTravelAgency();
                    LoadRegion();
                    LoadPaymentMethod();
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
                            pUcList_ItemList = TravelAgencyLst.ToList(),
                            pUcList_ItemListName = Lang.txtQueryTravelAgencyRidByName,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pRegion",
                            pControl = SearchControl.UcList5,
                            pSeq = 9,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = RegionLst.ToList(),
                            pUcList_ItemListName = Lang.txtQueryRegion,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pStartDt",
                            pControl = SearchControl.Date,
                            pSeq = 10,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pDate_DateText = Lang.txtQueryStartDt,
                            pDateIsShowDate = true
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pEndtDt",
                            pControl = SearchControl.Date2,
                            pSeq = 11,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pDate_DateText = Lang.txtQueryEndtDt,
                            pDateIsShowDate = true
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pOrderNo",
                            pControl = SearchControl.Text2,
                            pSeq = 12,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pText_Text = Lang.txtQueryOrderNo
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pPaymentMethod",
                            pControl = SearchControl.UcList6,
                            pSeq = 13,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = PaymentMethodLst.ToList(),
                            pUcList_ItemListName = Lang.txtQueryPaymentMethod,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pBookingStatusXML",
                            pControl = SearchControl.UcList7,
                            pUcList_ItemListName = Lang.wStatus,
                            pVisibility = true,
                            pSeq = 14,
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
                            pControl = SearchControl.UcList8,
                            pUcList_ItemListName = Lang.txtVisibleColumn,
                            pVisibility = true,
                            pSeq = 15,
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

        private UcPagerViewModel __UcPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (__UcPagerVM == null) {
                    __UcPagerVM = new UcPagerViewModel();
                    __UcPagerVM.PageSize = 100;
                    __UcPagerVM.PageNum = 1;
                    __UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return __UcPagerVM;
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
        public TourGuideLstViewModel(IBookingRepository pRepository) {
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
            CustomQueryData.VisibleColumn.PropertyChanged -= OnUcList8VMItemPropertyChanged;
            CustomQueryData.VisibleColumn.PropertyChanged += OnUcList8VMItemPropertyChanged;
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, __spvm, LoginInfo.wUsrSysLang, typeof(GetBookingTourGuideLstResult));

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
            OnDeleteData(pParam.bData as GetBookingTourGuideLstResult);
        }

        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.TOURGUIDEDTL };
            CreatePopup(typeof(TourGuideDtlView), "", _param, true, ActionType.INSERT);
            LoadData();
            base.Run_AddCommand();
        }

        public override void Run_ResetCommand() {
            if (__spvm != null) {
                __spvm.Reset();
            }

            #region Custom Query
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, __spvm, LoginInfo.wUsrSysLang, typeof(GetBookingTourGuideLstResult));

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
            __UcPagerVM.PageNum = 1;
            //LoadData(); This command is run inside __UcPagerVM Property Changed.
            base.Run_SearchCommand();
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.TOURGUIDELST;
            ModuleTitle = "TOURGUIDELST";
            TitleName = Lang.typeTOURGUIDE_Core;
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
        public async override void Run_ListViewExportAllCommand(object pListView) {
            this.IsBusy = true;

            var list = await this.LoadData(1, int.MaxValue);
            if (list?.Any() == true) {
                ExportToExcel.ExportFromListView<GetBookingTourGuideLstResult>(pListView as ListView, list);
            }

            base.Run_ListViewExportAllCommand(pListView);

            this.IsBusy = false;
        }
        #endregion ASYNC CALLS

        #region PRIVATE FUNCTIONS
        private void EditBookingTour(object pRecord) {
            GetBookingTourGuideLstResult result = pRecord as GetBookingTourGuideLstResult;
            ModelBase _param = new ModelBase() { bRowID = result.wBookingRid, bData = result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.TOURGUIDELST };
            CreatePopup(typeof(TourGuideDtlView), "", _param, true, ActionType.UPDATE);
            LoadData();
        }

        private void GetFilterResult(bool pIsInit) {
            __bookingStatusXMLKeys = new List<MultipleSelection<string>>();
            __debitAgentCodeInKey = null;
            __debitCounterRidXMLKeys = new List<MultipleSelection<long>>();
            __endtDtKey = null;
            __followUpDeptCodeKey = null;
            __fromDebitDtKey = null;
            __orderNoKey = null;
            __paymentMethodKey = null;
            __refNoKey = null;
            __regionKey = null;
            __reqAgentCodeInKey = null;
            __reqDeptCodeKey = null;
            __startDtKey = null;
            __toDebitDtKey = null;
            __travelAgencyRidKey = null;

            if (!pIsInit) {
                __debitAgentCodeInKey = __spvm.UcAgentCodeVM.wAgentCodeIn;
                __followUpDeptCodeKey = __spvm.UcList3VM.Key;
                __orderNoKey = __spvm.wText2;
                __paymentMethodKey = __spvm.UcList6VM.Key;
                __refNoKey = __spvm.wText1;
                __regionKey = __spvm.UcList5VM.Key;
                __reqAgentCodeInKey = __spvm.UcAgentCodeVM2.wAgentCodeIn;
                __reqDeptCodeKey = __spvm.UcList2VM.Key;
                __travelAgencyRidKey = long.Parse(__spvm.UcList4VM.Key);

                if (__spvm.UcDateTimePeriodVM.wFmDate != null)
                    __fromDebitDtKey = __spvm.UcDateTimePeriodVM.wFmDate.Value.Date;

                if (__spvm.UcDateTimePeriodVM.wToDate != null)
                    __toDebitDtKey = __spvm.UcDateTimePeriodVM.wToDate.Value.Date.AddDays(1).AddMilliseconds(-1);

                if (__spvm.UcDateVM.wDate != null)
                    __startDtKey = __spvm.UcDateVM.wDate.Value.Date;

                if (__spvm.UcDate2VM.wDate != null)
                    __endtDtKey = __spvm.UcDate2VM.wDate.Value.Date;

                __spvm.UcList1VM.ItemList.Where(obj => obj.IsSelected == true).ToList().ForEach(obj => { __debitCounterRidXMLKeys.Add(new MultipleSelection<long>() { SelectionItem = long.Parse(obj.Key) }); });

                __spvm.UcList7VM.ItemList.Where(obj => obj.IsSelected == true).ToList().ForEach(obj => { __bookingStatusXMLKeys.Add(new MultipleSelection<string>() { SelectionItem = obj.Key }); });
            }
        }

        private async void LoadData() {
            this.IsBusy = true;

            var list = await this.LoadData(UcPagerVM.PageNum, UcPagerVM.PageSize);
            if (list?.Any() == true) {
                BookingTourData = new ObservableCollection<GetBookingTourGuideLstResult>(list);
                __UcPagerVM.RecordCount = BookingTourData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                if (__spvm != null) {
                    __spvm.ShowShortSearchPanel();
                }
            } else {
                if (BookingTourData != null)
                    BookingTourData.Clear();

                __UcPagerVM.RecordCount = 0;
            }

            this.IsBusy = false;
        }

        private async Task<GetBookingTourGuideLstResult[]> LoadData(int pageNum, int pageSize) {
            GetBookingTourGuideLstRt request = new GetBookingTourGuideLstRt() {
                pRefNo = __refNoKey,
                pFromDebitDt = __fromDebitDtKey,
                pToDebitDt = __toDebitDtKey,
                pDebitCounterRidXML = __debitCounterRidXMLKeys.ToArray(),
                pReqDeptCode = __reqDeptCodeKey,
                pFollowUpDeptCode = __followUpDeptCodeKey,
                pDebitAgentCodeIn = __debitAgentCodeInKey,
                pReqAgentCodeIn = __reqAgentCodeInKey,
                pTravelAgencyRid = __travelAgencyRidKey,
                pRegion = __regionKey,
                pStartDt = __startDtKey,
                pEndtDt = __endtDtKey,
                pOrderNo = __orderNoKey,
                pPaymentMethod = __paymentMethodKey,
                pBookingStatusXML = __bookingStatusXMLKeys.ToArray(),
                pSort = SortedCustomQueryColumn,
                bLangCd = LoginInfo.wUsrSysLang,
                bPageNum = pageNum,
                bPageSize = pageSize,
                bIp = LoginInfo.wCurrentIp
            };

            try {
                var response = await __repository.GetBookingTourGuideLstAsync(request);

                if (response.msg == "OK") {
                    if (response.wRecordCount > 0) {
                        var list = response.wLst;

                        string _sort = __UcPagerVM.SortParam ?? "";
                        if (!string.IsNullOrEmpty(_sort)) {
                            if (_sort.IndexOf("|txtDebitDate_DESC|") == 0) {//wSvCtrCode
                                list = list.OrderByDescending(s => s.wDebitDt).ToArray();
                            } else if (_sort.IndexOf("|txtDebitDate|") == 0) {
                                list = list.OrderBy(s => s.wDebitDt).ToArray();
                            } else if (_sort.IndexOf("|wBookingRefNo_DESC|") == 0) {//wIssueLocation
                                list = list.OrderByDescending(s => s.wRefNo).ToArray();
                            } else if (_sort.IndexOf("|wBookingRefNo|") == 0) {
                                list = list.OrderBy(s => s.wRefNo).ToArray();
                            } else if (_sort.IndexOf("|wDebitServiceCounter_DESC|") == 0) { //wTicketNo
                                list = list.OrderByDescending(s => s.wDebitServiceCounterName).ToArray();
                            } else if (_sort.IndexOf("|wDebitServiceCounter|") == 0) {
                                list = list.OrderBy(s => s.wDebitServiceCounterName).ToArray();
                            } else if (_sort.IndexOf("|wDebitAccount_DESC|") == 0) {//wValidDate
                                list = list.OrderByDescending(s => s.wAgentCode_Display).ToArray();
                            } else if (_sort.IndexOf("|wDebitAccount|") == 0) {
                                list = list.OrderBy(s => s.wAgentCode_Display).ToArray();
                            } else if (_sort.IndexOf("|wDebitAgent_DESC|") == 0) { //wTicketType
                                list = list.OrderByDescending(s => s.wDebitClientName).ToArray();
                            } else if (_sort.IndexOf("|wDebitAgent|") == 0) {
                                list = list.OrderBy(s => s.wDebitClientName).ToArray();
                            } else if (_sort.IndexOf("|wCurrency_DESC|") == 0) { //wRoute
                                list = list.OrderByDescending(s => s.wCurrCode).ToArray();
                            } else if (_sort.IndexOf("|wCurrency|") == 0) {
                                list = list.OrderBy(s => s.wCurrCode).ToArray();
                            } else if (_sort.IndexOf("|wTotalAmount_DESC|") == 0) { //wFerryClass
                                list = list.OrderByDescending(s => s.wTotalAmt).ToArray();
                            } else if (_sort.IndexOf("|wTotalAmount|") == 0) {
                                list = list.OrderBy(s => s.wTotalAmt).ToArray();
                            } else if (_sort.IndexOf("|wOrderNo_DESC|") == 0) { //wAmount
                                list = list.OrderByDescending(s => s.wOrderNo).ToArray();
                            } else if (_sort.IndexOf("|wOrderNo|") == 0) {
                                list = list.OrderBy(s => s.wOrderNo).ToArray();
                            } else if (_sort.IndexOf("|wRequestedServiceCounter_DESC|") == 0) { //
                                list = list.OrderByDescending(s => s.requestedServiceCounter).ToArray();
                            } else if (_sort.IndexOf("|wRequestedServiceCounter|") == 0) {
                                list = list.OrderBy(s => s.requestedServiceCounter).ToArray();
                            } else if (_sort.IndexOf("|wAgencyName_DESC|") == 0) { //
                                list = list.OrderByDescending(s => s.wAgencyName).ToArray();
                            } else if (_sort.IndexOf("|wAgencyName|") == 0) {
                                list = list.OrderBy(s => s.wAgencyName).ToArray();
                            } else if (_sort.IndexOf("|wLangCd_DESC|") == 0) { //wUpdBy
                                list = list.OrderByDescending(s => s.wLang).ToArray();
                            } else if (_sort.IndexOf("|wLangCd|") == 0) {
                                list = list.OrderBy(s => s.wLang).ToArray();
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

        private void LoadPaymentMethod() {
            try {
                PaymentMethodLst = new DataList<Option>(Helper.Utils.GetLookupList("PAYMENT_TYPE", true));
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        private void LoadRegion() {
            try {
                DataList<Option> _regionLst = new DataList<Option>(Helper.Utils.GetLookupList("REGION", true, true));

                RegionLst = _regionLst;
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
                StatusLst = Helper.Utils.GetLookupList("TOUR_GUIDE_STATUS", false);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadTravelAgency() {
            try {
                DataList<Option> _travelAgencyLst = new DataList<Option>();
                _travelAgencyLst.Add(new Option { Title = string.Empty, Key = "0" });
                GetTravelAgencyListRp _u = __repository.GetTravelAgencyList(new GetTravelAgencyListRt() { pStatus = 'A', bLangCd = LoginInfo.wUsrSysLang , bIp = LoginInfo.wCurrentIp });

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
            GeteVoucherRp _eVoucherLst = __repository.GeteVoucher(new GeteVoucherRt() { pwBookingRid = pBookingRid , bIp = LoginInfo.wCurrentIp });
            if (_eVoucherLst.wRecordCount > 0) {
                LoadVocherLst(_eVoucherLst.wLst.ToList());
            } else {
                VoucherLstData = new ObservableCollection<SeteVoucherResult>();
            }
        }

        private void OnDeleteData(GetBookingTourGuideLstResult pRecord) {
            IsBusy = true;
            try {
                GetBookingTourGuideLstResult result = pRecord;
                ActionBookingTourRt _rt = new ActionBookingTourRt();
                ActionTourBookingResultData = new ActionBookingTourRt();
                ActionTourBookingResultData.pBookingTourResult = new GetBookingTourGuideResult();
                ActionTourBookingResultData.pAdditionalExpenses = new List<AdditionalExpensesResult>().ToArray();
                ActionTourBookingResultData.pVoucherResult = new List<SeteVoucherResult>().ToArray();
                VoucherLstData = new ObservableCollection<SeteVoucherResult>();

                SetBookingTourgDetails(result); ;
                LoadVoucher(result.wBookingRid);
                if (VoucherLstData != null && VoucherLstData.Count > 0) {
                    ActionTourBookingResultData.pVoucherResult = VoucherLstData.ToArray();
                }

                ActionTourBookingResultData.pBookingResult = new SetBookingResult();
                ActionTourBookingResultData.pBookingResult.RowID = result.wBookingRid;
                //ActionTourBookingResultData.pBookingResult.wUpdBy = LoginInfo.wUserRid.GetValueOrDefault();
                ActionTourBookingResultData.pBookingResult.wUpdBy = base.UpdateUserRid ?? 0;
                ActionTourBookingResultData.pBookingResult.wCancelBy = LoginInfo.wUserRid.GetValueOrDefault();

                _rt = ActionTourBookingResultData;
                _rt.bActionType = 'D';
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bNonceToken = __nonceGuid;
                _rt.bIp = LoginInfo.wCurrentIp;

                ActionBookingTourRp _rp = __repository.ActionBookingTour(_rt, ActionType.DELETE);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Booking Tour Delete", ex.Message));
            } finally {
                IsBusy = false;
            }
            LoadData();
        }

        private void RemoveBookingTour(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord });
            }
        }

        private void SendSMS(object pRecord) {
            try {
                GetBookingTourGuideLstResult _rec = pRecord as GetBookingTourGuideLstResult;
                // Send SMS
                CreatePopup(typeof(Share.View.Popup.PopupCRMSMSPreviewView), "", new ModelBase() {
                    bPageActionType = SMSTemplateType.SMS_CRM_TOURGUIDEBOOKING,
                    bRowID = _rec.wBookingRid,
                    bRefNo = "SMS_CRM_TOURGUIDEBOOKING"
                }, true);
                //-----------------------------------------------------------------
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Send SMS - Tour Guide Booking", ex.Message));
            } finally {
                IsBusy = false;
            }
        }

        private void SetBookingTourgDetails(GetBookingTourGuideLstResult result) {
            if (result != null) {
                ActionTourBookingResultData.pBookingTourResult = new GetBookingTourGuideResult {
                    RowID = result.RowID,
                    wBookingRid = result.wBookingRid,
                    wTravelAgencyRid = result.wTravelAgencyRid,
                    wOrderNo = result.wOrderNo,
                    wBookingStatus = result.wBookingStatus == "C" ? "RF" : "CL",
                    wCurrCode = result.wCurrCode,
                    wTotalAmt = result.wTotalAmt,
                    wLang = result.wLang,
                    wStatus = 'A',
                    wCrtDt = RollsMary.Share.Utils.Now,
                    wCrtBy = base.UpdateUserRid ?? 0,
                    //wUpdBy = (long)LoginInfo.wUserRid,
                    wUpdBy = base.UpdateUserRid ?? 0,
                    wUpdDt = RollsMary.Share.Utils.Now,
                    wIsUseBlackCard = 'N'
                };
            }
        }

        #region Custom Query
        /// <summary>
        /// Method AddPropertyChangedForColumnCheckBox add handler for all check boxes
        /// </summary>
        private void AddPropertyChangedForColumnCheckBox() {
            try {
                foreach (Option _item in __spvm.UcList8VM.ItemList.ToList()) {
                    _item.PropertyChanged -= OnUcList8VMItemPropertyChanged;
                    _item.PropertyChanged += OnUcList8VMItemPropertyChanged;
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
                CustomQueryData.StartLoadingCustomQueryView(false, FunctionCd, __spvm, LoginInfo.wUsrSysLang, typeof(GetBookingTourGuideLstResult), "", 0, (sender as Option).Key);
                if ((sender as Option).Key != "")
                    AddPropertyChangedForColumnCheckBox();

                SortedCustomQueryColumn = CustomQueryData.SortedColumn;
                SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
                SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

                GetFilterResult(false);
                __UcPagerVM.PageNum = 1;
                //LoadData(); This command is run inside __UcPagerVM Property Changed.
                __spvm.RefreshLayout();
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        /// <summary>
        /// Event OnUcList8VMItemPropertyChanged will listen to all column check boxes
        /// It will also be useful when initialize the column check boxes list
        /// </summary>
        /// <param name="sender"></param>
        /// <param name="e"></param>
        private void OnUcList8VMItemPropertyChanged(object sender, PropertyChangedEventArgs e) {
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