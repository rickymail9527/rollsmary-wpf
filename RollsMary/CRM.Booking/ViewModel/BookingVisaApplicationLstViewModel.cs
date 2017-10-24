using CRM.Booking.BookingService;
using CRM.Booking.Service;
using CRM.Booking.View;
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

    public class BookingVisaApplicationLstViewModel : ViewModelBase {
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
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<BookingVisaApplicationLstViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion CLEANUP

        #region PRIVATE VARIABLES
        private DateTime? __applyDtKey;
        private DateTime? __fromDebitDtKey = DateTime.MinValue;
        private DateTime? __toDebitDtKey = DateTime.MaxValue;
        private IBookingRepository __repository;
        private List<MultipleSelection<long>> __debitCounterRidXMLKeys;
        private List<MultipleSelection<long>> __ticketCollectionCdXMLKeys;
        private List<MultipleSelection<string>> __bookingStatusXMLKeys;
        private long? __travelAgencyRidKey = 0;
        private string __debitAgentCodeInKey = string.Empty;
        private string __followUpDeptCodeKey = string.Empty;
        private string __isTicketCollectedKey = string.Empty;
        private string __nonceGuid = Guid.NewGuid().ToString();
        private string __paymentMethodKey = string.Empty;
        private string __placeOfIssueKey = string.Empty;
        private string __refNoKey = string.Empty;
        private string __reqAgentCodeInKey = string.Empty;
        private string __reqDeptCodeKey = string.Empty;
        #endregion PRIVATE VARIABLES

        #region PROPERTY
        private ActionBookingVisaRt __actionBookingVisaResultData;
        public ActionBookingVisaRt ActionBookingVisaDtlResultData {
            get { return __actionBookingVisaResultData; }
            set {
                Set(() => ActionBookingVisaDtlResultData, ref __actionBookingVisaResultData, value);
                RaisePropertyChanged("ActionBookingVisaDtlResultData ");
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

        private DataList<Option> __placeOfIssueLst;
        public DataList<Option> PlaceOfIssueLst {
            get { return __placeOfIssueLst; }
            set {
                Set(() => PlaceOfIssueLst, ref __placeOfIssueLst, value);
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
        public ICommand EditGrid {
            get {
                if (__editGrid == null) {
                    __editGrid = new RelayCommand<object>((param) => EditData(param));
                }
                return __editGrid;
            }
        }

        private ICommand __removeBookingVisa;
        public ICommand RemoveBookingVisa {
            get {
                if (__removeBookingVisa == null)
                    __removeBookingVisa = new RelayCommand<object>((param) => DeleteBookingVisa(param));

                return __removeBookingVisa;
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

        private ObservableCollection<GetBookingVisaLstResult> __BookingVisaData;
        public ObservableCollection<GetBookingVisaLstResult> BookingVisaData {
            get { return __BookingVisaData; }
            set { Set(() => BookingVisaData, ref __BookingVisaData, value); }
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
                    LoadPlaceOfIssue();
                    LoadPaymentMethod();
                    LoadTicketCollectionCd();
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
                            pUcList_ItemList = TravelAgencyLst.ToList(),
                            pUcList_ItemListName = Lang.txtQueryTravelAgencyRidByName,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pApplyDt",
                            pControl = SearchControl.Date,
                            pSeq = 9,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pDate_DateText = Lang.txtQueryApplyDt,
                            pDateIsShowDate = true
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pPlaceOfIssue",
                            pControl = SearchControl.UcList5,
                            pSeq = 10,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = PlaceOfIssueLst.ToList(),
                            pUcList_ItemListName = Lang.txtQueryPlaceOfIssue,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pPaymentMethod",
                            pControl = SearchControl.UcList6,
                            pSeq = 11,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = PaymentMethodLst.ToList(),
                            pUcList_ItemListName = Lang.txtQueryPaymentMethod,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pTicketCollectionCdXML",
                            pControl = SearchControl.UcList7,
                            pSeq = 12,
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
                            pControl = SearchControl.UcList8,
                            pSeq = 13,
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
                            pControl = SearchControl.UcList9,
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
                            pControl = SearchControl.UcList10,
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
        public BookingVisaApplicationLstViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
        }
        #endregion CONSTRUCTOR

        #region OVERRIDE FUNCTIONS
        public override bool Before_SearchCommand() {
            //SearchStr = __spvm.GetSearchStr();

            return base.Before_SearchCommand();
        }

        public override void Preload() {
            //Set_CommandEnable(CommandLst.SearchCommand, true);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            //Set_CommandEnable(CommandLst.AddCommand, true);
            Set_CommandEnable(CommandLst.DelCommand, false);

            #region Custom Query
            CustomQueryData.VisibleColumn = new Option();
            CustomQueryData.VisibleColumn.PropertyChanged -= OnUcList10VMItemPropertyChanged;
            CustomQueryData.VisibleColumn.PropertyChanged += OnUcList10VMItemPropertyChanged;
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, __spvm, LoginInfo.wUsrSysLang, typeof(GetBookingVisaLstResult));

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
            OnDeleteData(pParam.bData as GetBookingVisaLstResult);
        }

        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bData = null, bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
            CreatePopup(typeof(BookingVisaApplicationDtlView), "", _param, true, ActionType.INSERT);
            LoadData();
            base.Run_AddCommand();
        }

        public override void Run_ResetCommand() {
            if (__spvm != null) {
                __spvm.Reset();
            }

            #region Custom Query
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, __spvm, LoginInfo.wUsrSysLang, typeof(GetBookingVisaLstResult));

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
            FunctionCd = ViewModelCode.VISAAPPLICATIONBOOKINGLST;
            ModuleTitle = "VISAAPPLICATIONBOOKINGLST";
            TitleName = Lang.typeVISAAPPLICATIONBOOKINGLST_Core;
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
                ExportToExcel.ExportFromListView<GetBookingVisaLstResult>(pListView as ListView, list);
            }
            base.Run_ListViewExportAllCommand(pListView);

            this.IsBusy = false;
        }
        #endregion ASYNC CALLS

        #region PRIVATE FUNCTIONS
        private void DeleteBookingVisa(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord });
            }
        }

        private void EditData(object pRecord) {
            GetBookingVisaLstResult _rec = pRecord as GetBookingVisaLstResult;
            ModelBase _param = new ModelBase() { bData = _rec, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.BOOKINGCHECKINLST, bRowID = (pRecord as GetBookingVisaLstResult).wBookingRid };
            CreatePopup(typeof(BookingVisaApplicationDtlView), "", _param, true, _param.bActionType);
            LoadData();
        }

        private void GetFilterResult(bool pIsInit) {
            __refNoKey = null;
            __fromDebitDtKey = null;
            __toDebitDtKey = null;
            __debitCounterRidXMLKeys = new List<MultipleSelection<long>>();
            __ticketCollectionCdXMLKeys = new List<MultipleSelection<long>>();
            __reqDeptCodeKey = null;
            __followUpDeptCodeKey = null;
            __debitAgentCodeInKey = null;
            __reqAgentCodeInKey = null;
            __travelAgencyRidKey = null;
            __applyDtKey = null;
            __placeOfIssueKey = null;
            __paymentMethodKey = null;
            __isTicketCollectedKey = null;
            __bookingStatusXMLKeys = new List<MultipleSelection<string>>();

            if (!pIsInit) {
                __refNoKey = __spvm.wText1;
                __reqDeptCodeKey = __spvm.UcList2VM.Key;
                __followUpDeptCodeKey = __spvm.UcList3VM.Key;
                __debitAgentCodeInKey = __spvm.UcAgentCodeVM.wAgentCodeIn;
                __reqAgentCodeInKey = __spvm.UcAgentCodeVM2.wAgentCodeIn;
                __travelAgencyRidKey = long.Parse(__spvm.UcList4VM.Key);
                __placeOfIssueKey = __spvm.UcList5VM.Key;
                __paymentMethodKey = __spvm.UcList6VM.Key;

                if (__spvm.UcDateTimePeriodVM.wFmDate != null)
                    __fromDebitDtKey = __spvm.UcDateTimePeriodVM.wFmDate.Value.Date;

                if (__spvm.UcDateTimePeriodVM.wToDate != null)
                    __toDebitDtKey = __spvm.UcDateTimePeriodVM.wToDate.Value.Date.AddDays(1).AddMilliseconds(-1);

                if (__spvm.UcDateVM.wDate != null)
                    __applyDtKey = __spvm.UcDateVM.wDate.Value.Date;

                __spvm.UcList1VM.ItemList.Where(obj => obj.IsSelected == true).ToList().ForEach(obj => { __debitCounterRidXMLKeys.Add(new MultipleSelection<long>() { SelectionItem = long.Parse(obj.Key) }); });

                foreach (Option _item in __spvm.UcList7VM.ItemList.Where(obj => obj.IsSelected == true)) {
                    long _id = long.Parse(_item.Key);
                    if (SysInfo.mServiceCounter != null && SysInfo.mServiceCounter.Count > 0 && SysInfo.mServiceCounter.Where(obj => obj.RowID == _id) != null) {
                        long _selectionItem = long.Parse(SysInfo.mServiceCounter.Where(obj => obj.RowID == _id).Select(obj => obj.wCollectionPointCd).FirstOrDefault() ?? "0");
                        __ticketCollectionCdXMLKeys.Add(new MultipleSelection<long>() { SelectionItem = _selectionItem });
                    }
                }

                __spvm.UcList9VM.ItemList.Where(obj => obj.IsSelected == true).ToList().ForEach(obj => { __bookingStatusXMLKeys.Add(new MultipleSelection<string>() { SelectionItem = obj.Key }); });

                if (__spvm.UcList8VM.Key == "Y")
                    __isTicketCollectedKey = "true";
                else if (__spvm.UcList8VM.Key == "N")
                    __isTicketCollectedKey = "false";
            }
        }

        private async void LoadData() {
            this.IsBusy = true;

            var list = await this.LoadData(UcPagerVM.PageNum, UcPagerVM.PageSize);
            if (list?.Any() == true) {
                BookingVisaData = new ObservableCollection<GetBookingVisaLstResult>(list);
                __UcPagerVM.RecordCount = BookingVisaData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                if (__spvm != null) {
                    __spvm.ShowShortSearchPanel();
                }
            } else {
                if (BookingVisaData != null)
                    BookingVisaData.Clear();

                __UcPagerVM.RecordCount = 0;
            }

            this.IsBusy = false;
        }

        private async Task<GetBookingVisaLstResult[]> LoadData(int pageNum, int pageSize) {
            var request = new GetBookingVisaRt() {
                pRefNo = __refNoKey,
                pFromDebitDt = __fromDebitDtKey,
                pToDebitDt = __toDebitDtKey,
                pDebitCounterRidXML = __debitCounterRidXMLKeys.ToArray(),
                pReqDeptCode = __reqDeptCodeKey,
                pFollowUpDeptCode = __followUpDeptCodeKey,
                pDebitAgentCodeIn = __debitAgentCodeInKey,
                pReqAgentCodeIn = __reqAgentCodeInKey,
                pTravelAgencyRid = __travelAgencyRidKey,
                pApplyDt = __applyDtKey,
                pPlaceOfIssue = __placeOfIssueKey,
                pPaymentMethod = __paymentMethodKey,
                pTicketCollectionCdXML = __ticketCollectionCdXMLKeys.ToArray(),
                pIsTicketCollected = __isTicketCollectedKey,
                pBookingStatusXML = __bookingStatusXMLKeys.ToArray(),
                pSort = SortedCustomQueryColumn,
                pwLangCd = LoginInfo.wUsrSysLang,
                pBookingRid = 0,
                bPageNum = pageNum,
                bPageSize = pageSize
            };

            try {
                var response = await __repository.GetBookingVisaLstResultAsync(request);

                if (response.msg == "OK") {
                    if (response.wRecordCount > 0) {
                        GetBookingVisaLstResult[] list = response.wLst;

                        string _sort = __UcPagerVM.SortParam ?? "";
                        if (!string.IsNullOrEmpty(_sort)) {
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

        private void LoadPlaceOfIssue() {
            try {
                PlaceOfIssueLst = new DataList<Option>(Helper.Utils.GetLookupList("ID_ISSUE_PLACE", true));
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
                GetTicketCollectionPointRp _u = __repository.GetTicketCollectionPoint(new GetTicketCollectionPointRt() { pStatus = 'A', bLangCd = LoginInfo.wUsrSysLang, pBookingType = "FERRY" });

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
                    foreach (GetTravelAgencyList_BookingResult _result in _u.wLst)
                        _travelAgencyLst.Add(new Option { Title = _result.wCode + " - " + _result.wName, Key = _result.RowID.ToString() });
                }

                TravelAgencyLst = _travelAgencyLst;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        #region Custom Query
        /// <summary>
        /// Method AddPropertyChangedForColumnCheckBox add handler for all check boxes
        /// </summary>
        private void AddPropertyChangedForColumnCheckBox() {
            try {
                foreach (Option _item in __spvm.UcList10VM.ItemList.ToList()) {
                    _item.PropertyChanged -= OnUcList10VMItemPropertyChanged;
                    _item.PropertyChanged += OnUcList10VMItemPropertyChanged;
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
                CustomQueryData.StartLoadingCustomQueryView(false, FunctionCd, __spvm, LoginInfo.wUsrSysLang, typeof(GetBookingVisaLstResult), "", 0, (sender as Option).Key);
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
        /// Event OnUcList10VMItemPropertyChanged will listen to all column check boxes
        /// It will also be useful when initialize the column check boxes list
        /// </summary>
        /// <param name="sender"></param>
        /// <param name="e"></param>
        private void OnUcList10VMItemPropertyChanged(object sender, PropertyChangedEventArgs e) {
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
            GeteVoucherRp _eVoucherLst = __repository.GeteVoucher(new GeteVoucherRt() { pwBookingRid = pBookingRid });
            if (_eVoucherLst.wRecordCount > 0) {
                LoadVocherLst(_eVoucherLst.wLst.ToList());
            } else {
                VoucherLstData = new ObservableCollection<SeteVoucherResult>();
            }
        }

        private void OnDeleteData(GetBookingVisaLstResult pRecord) {
            IsBusy = true;
            try {
                GetBookingVisaLstResult result = pRecord;
                ActionBookingVisaRt _rt = new ActionBookingVisaRt();
                ActionBookingVisaDtlResultData = new ActionBookingVisaRt();
                ActionBookingVisaDtlResultData.pBookingVisaResult = new GetBookingVisaResult();
                VoucherLstData = new ObservableCollection<SeteVoucherResult>();
                SetVisaBookingDetails(result);
                SetBookingActivityLogForDelete(result);
                LoadVoucher(result.wBookingRid);
                if (VoucherLstData != null && VoucherLstData.Count > 0) {
                    ActionBookingVisaDtlResultData.pVoucherResult = VoucherLstData.ToArray();
                }
                _rt = ActionBookingVisaDtlResultData;
                _rt.bActionType = 'D';
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bNonceToken = __nonceGuid;

                ActionBookingVisaRp _rp = __repository.ActionBookingVisaListResult(_rt, result.wBookingRid, ActionType.DELETE);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Visa Application  Delete", ex.Message));
            }

            LoadData();
        }

        private void SendSMS(object pRecord) {
            try {
                GetBookingVisaLstResult _rec = pRecord as GetBookingVisaLstResult;
                // Send SMS
                CreatePopup(typeof(PopupCRMSMSPreviewView), "", new ModelBase() {
                    bPageActionType = SMSTemplateType.SMS_CRM_VISABOOKING,
                    bRowID = _rec.wBookingRid,
                    bRefNo = "SMS_CRM_VISABOOKING"
                }, true);
                //-----------------------------------------------------------------
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Send SMS - Visa Booking", ex.Message));
            } finally {
                IsBusy = false;
            }
        }

        private void SetBookingActivityLogForDelete(GetBookingVisaLstResult result) {
            if (result == null) {
                return;
            }
            string wCategory = string.Empty;
            if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                foreach (mCRMLookupModel item in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "BOOKING_CATEGORY").ToList()) {
                    if (item.wTitle.ToUpper().Equals("VISA APPLICATION")) {
                        wCategory = item.wCode;
                        break;
                    }
                }
            }
            if (string.IsNullOrEmpty(wCategory)) {
                wCategory = "Visa";
            }
        }

        private void SetVisaBookingDetails(GetBookingVisaLstResult pGetBookingVisaResult) {
            if (pGetBookingVisaResult != null) {
                ActionBookingVisaDtlResultData.pBookingVisaResult.RowId = pGetBookingVisaResult.RowId;
                ActionBookingVisaDtlResultData.pBookingVisaResult.wBookingRid = pGetBookingVisaResult.wBookingRid;
                //ActionBookingVisaDtlResultData.pBookingVisaResult.wClientTicketId = (ParamIn.bData as GetBookingAirTicketResult).wClientTicketId;

                if (pGetBookingVisaResult.wStatusCode == "C")
                    ActionBookingVisaDtlResultData.pBookingVisaResult.wBookingStatus = "RF";
                else
                    ActionBookingVisaDtlResultData.pBookingVisaResult.wBookingStatus = "CL";

                ActionBookingVisaDtlResultData.pBookingVisaResult.wStatus = pGetBookingVisaResult.wStatus;
                ActionBookingVisaDtlResultData.pBookingVisaResult.wOrderNo = pGetBookingVisaResult.wOrderNo;
                ActionBookingVisaDtlResultData.pBookingVisaResult.wApplyDt = pGetBookingVisaResult.wApplyDt;

                ActionBookingVisaDtlResultData.pBookingVisaResult.wPlaceOfIssue = pGetBookingVisaResult.wPlaceOfIssue;
                ActionBookingVisaDtlResultData.pBookingVisaResult.wPaymentMethod = pGetBookingVisaResult.wPaymentMethod;
                ActionBookingVisaDtlResultData.pBookingVisaResult.wCurrCode = pGetBookingVisaResult.wCurrCode;
                ActionBookingVisaDtlResultData.pBookingVisaResult.wExpAmt = pGetBookingVisaResult.wExpAmt;
                ActionBookingVisaDtlResultData.pBookingVisaResult.wTotalAmt = pGetBookingVisaResult.wTotalAmt;
                ActionBookingVisaDtlResultData.pBookingVisaResult.wUpdBy = pGetBookingVisaResult.wUpdBy;
                ActionBookingVisaDtlResultData.pBookingVisaResult.wUpdDt = DateTime.Now;
                ActionBookingVisaDtlResultData.pBookingVisaResult.wUseBlackCard = 'N';

                ActionBookingVisaDtlResultData.pBookingResult = new SetBookingResult();
                ActionBookingVisaDtlResultData.pBookingResult.RowID = pGetBookingVisaResult.wBookingRid;
                //ActionBookingVisaDtlResultData.pBookingResult.wUpdBy = LoginInfo.wUserRid.GetValueOrDefault();
                ActionBookingVisaDtlResultData.pBookingResult.wUpdBy = base.UpdateUserRid ?? 0;
                ActionBookingVisaDtlResultData.pBookingResult.wCancelBy = LoginInfo.wUserRid.GetValueOrDefault();
            }
        }
        #endregion PRIVATE FUNCTIONS
    }
}