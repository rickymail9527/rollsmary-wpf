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

    internal class BookingShowTicketLstViewModel : ViewModelBase {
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
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<BookingShowTicketLstViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion CLEANUP

        #region PRIVATE VARIABLES
        private char? __haveTicketKey = ' ';
        private DateTime? __fromDebitDtKey = DateTime.MinValue;
        private DateTime? __fromShowDtKey = DateTime.MinValue;
        private DateTime? __toDebitDtKey = DateTime.MaxValue;
        private DateTime? __toShowDtKey = DateTime.MaxValue;
        private IBookingRepository __repository;
        private List<MultipleSelection<long>> __debitCounterRidXMLKeys;
        private List<MultipleSelection<long>> __ticketCollectionCdXMLKeys;
        private List<MultipleSelection<string>> __bookingStatusXMLKeys;
        private long? __showRidKey = 0;
        private string __debitAgentCodeInKey = string.Empty;
        private string __followUpDeptCodeKey = string.Empty;
        private string __isTicketCollectedKey = string.Empty;
        private string __nonceGuid = Guid.NewGuid().ToString();
        private string __refNoKey = string.Empty;
        private string __reqAgentCodeInKey = string.Empty;
        private string __reqDeptCodeKey = string.Empty;
        #endregion PRIVATE VARIABLES

        #region PROPERTY
        private ActionBookingShowTicketRt __actionBookingShowTicketResultData;
        public ActionBookingShowTicketRt ActionBookingShowTicketResultData {
            get { return __actionBookingShowTicketResultData; }
            set {
                Set(() => ActionBookingShowTicketResultData, ref __actionBookingShowTicketResultData, value);
                RaisePropertyChanged("ActionBookingShowTicketResultData ");
            }
        }

        private bool __isReturnBusy = false;
        public bool IsReturnBusy {
            get { return __isReturnBusy; }
            set { Set(() => IsReturnBusy, ref __isReturnBusy, value); }
        }

        private DataList<Option> __followUpDeptCodeLst;
        public DataList<Option> FollowUpDeptCodeLst {
            get { return __followUpDeptCodeLst; }
            set {
                Set(() => FollowUpDeptCodeLst, ref __followUpDeptCodeLst, value);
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

        private DataList<Option> __showLst;
        public DataList<Option> ShowLst {
            get { return __showLst; }
            set {
                Set(() => ShowLst, ref __showLst, value);
            }
        }

        private DataList<Option> __ticketCollectionCdLst;
        public DataList<Option> TicketCollectionCdLst {
            get { return __ticketCollectionCdLst; }
            set {
                Set(() => TicketCollectionCdLst, ref __ticketCollectionCdLst, value);
            }
        }

        private DataList<Option> __ticketLst;
        public DataList<Option> TicketLst {
            get { return __ticketLst; }
            set {
                Set(() => TicketLst, ref __ticketLst, value);
            }
        }

        private ICommand __cancelShowTicket;
        public ICommand cancelShowTicket {
            get {
                if (__cancelShowTicket == null)
                    __cancelShowTicket = new RelayCommand<object>((param) => CancelShowTicket(param));
                return __cancelShowTicket;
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

        private ICommand __sendSMS;
        public ICommand sendSMS {
            get {
                if (__sendSMS == null)
                    __sendSMS = new RelayCommand<object>((param) => SendSMS(param));

                return __sendSMS;
            }
        }

        private ObservableCollection<GetBookingShowTicketLstResult> __BookingShowTicketInfoData;
        public ObservableCollection<GetBookingShowTicketLstResult> BookingShowTicketInfoData {
            get { return __BookingShowTicketInfoData; }
            set { Set(() => BookingShowTicketInfoData, ref __BookingShowTicketInfoData, value); }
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

                    LoadTicket();
                    LoadTicketCollectionCd();
                    LoadShows();
                    LoadServiceCounter();
                    LoadDepartment();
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
                            pName = "pHaveTicket",
                            pControl = SearchControl.UcList1,
                            pSeq = 2,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = TicketLst.ToList(),
                            pUcList_ItemListName = Lang.txtQueryHaveTicket,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pFromDebitDt",
                            pControl = SearchControl.DateTimePeriod,
                            pSeq = 3,
                            pVisibility = true,
                            pDatePeriod_txtDatePeriod = Lang.txtDebitDate,
                            pDatePeriod_IsShowDateShift = false,
                            pDatePeriod_IsShowTime = false
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pFromShowDt",
                            pControl = SearchControl.DateTimePeriod2,
                            pSeq = 4,
                            pVisibility = true,
                            pDatePeriod_txtDatePeriod = Lang.txtQueryShowDt,
                            pDatePeriod_IsShowDateShift = false,
                            pDatePeriod_IsShowTime = false
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pTicketCollectionCdXML",
                            pControl = SearchControl.UcList2,
                            pSeq = 5,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = TicketCollectionCdLst.ToList(),
                            pUcList_ItemListName = Lang.txtQueryTicCollPointByName,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Multiple,
                            pUcList_ShowType = UcListShowType.ListBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pShowRid",
                            pControl = SearchControl.UcList3,
                            pSeq = 6,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = ShowLst.ToList(),
                            pUcList_ItemListName = Lang.txtQueryShowName,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pReqAgentCodeIn",
                            pControl = SearchControl.AgentCode,
                            pSeq = 7,
                            pVisibility = true,
                            pAgentCode_Text = Lang.txtQueryReqAgentCode_Display
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pDebitAgentCodeIn",
                            pControl = SearchControl.AgentCode2,
                            pSeq = 8,
                            pVisibility = true,
                            pAgentCode_Text = Lang.txtQueryAgentCode_Display
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pDebitCounterRidXML",
                            pControl = SearchControl.UcList4,
                            pSeq = 9,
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
                            pControl = SearchControl.UcList5,
                            pSeq = 10,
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
                            pControl = SearchControl.UcList6,
                            pSeq = 11,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = FollowUpDeptCodeLst.ToList(),
                            pUcList_ItemListName = Lang.txtQueryDeptFollwedCd,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pIsTicketCollected",
                            pControl = SearchControl.UcList7,
                            pSeq = 12,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = TicketLst.ToList(),
                            pUcList_ItemListName = Lang.txtQueryIsCollected,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pBookingStatusXML",
                            pControl = SearchControl.UcList8,
                            pSeq = 13,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = StatusLst.ToList(),
                            pUcList_ItemListName = Lang.wStatus,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Multiple,
                            pUcList_ShowType = UcListShowType.ListBox
                        });

                    // Assign ItemList later in Preload()
                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "CustomQueryView",
                            pControl = SearchControl.UcList9,
                            pUcList_ItemListName = Lang.txtVisibleColumn,
                            pVisibility = true,
                            pSeq = 14,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = new List<Option>(),
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Multiple,
                            pUcList_ShowType = UcListShowType.CheckBox
                        });

                    __spvm.UcAgentCodeVM2.IsPopup = false;
                    __spvm.UcAgentCodeVM2.IsShowAgentRemark = false;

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
        public BookingShowTicketLstViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
        }
        #endregion CONSTRUCTOR

        #region OVERRIDE FUNCTIONS
        public override bool Before_SearchCommand() {
            return base.Before_SearchCommand();
        }

        public override void Preload() {
            //Set_CommandEnable(CommandLst.SearchCommand, true);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            //Set_CommandEnable(CommandLst.AddCommand, true);
            Set_CommandEnable(CommandLst.DelCommand, false);

            #region Custom Query
            CustomQueryData.VisibleColumn = new Option();
            CustomQueryData.VisibleColumn.PropertyChanged -= OnUcList9VMItemPropertyChanged;
            CustomQueryData.VisibleColumn.PropertyChanged += OnUcList9VMItemPropertyChanged;
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, __spvm, LoginInfo.wUsrSysLang, typeof(GetBookingShowTicketLstResult));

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
            OnDeleteData(pParam.bData as GetBookingShowTicketLstResult);
        }

        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bData = BookingShowTicketInfoData, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.BOOKINGSHOWTICKETLST };
            CreatePopup(typeof(BookingShowTicketInfoDtlView), "", _param, true, ActionType.INSERT);
            LoadData();
            base.Run_AddCommand();
        }

        public override void Run_ResetCommand() {
            if (__spvm != null) {
                __spvm.Reset();
            }

            #region Custom Query
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, __spvm, LoginInfo.wUsrSysLang, typeof(GetBookingShowTicketLstResult));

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
            FunctionCd = ViewModelCode.BOOKINGSHOWTICKETLST;
            ModuleTitle = "BOOKINGSHOWTICKETLST";
            TitleName = "Show Ticket Booking List";
            TitleName = Lang.showTicketBookingLst;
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
                BookingShowTicketInfoData = new ObservableCollection<GetBookingShowTicketLstResult>(list);
                __UcPagerVM.RecordCount = BookingShowTicketInfoData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                if (__spvm != null) {
                    __spvm.ShowShortSearchPanel();
                }
            } else {
                if (BookingShowTicketInfoData != null)
                    BookingShowTicketInfoData.Clear();

                __UcPagerVM.RecordCount = 0;
            }

            this.IsBusy = false;
        }

        private async Task<GetBookingShowTicketLstResult[]> LoadData(int pageNum, int pageSize) {
            var request = new GetShowTicketBookingLstRt() {
                pRefNo = __refNoKey,
                pHaveTicket = __haveTicketKey,
                pFromDebitDt = __fromDebitDtKey,
                pToDebitDt = __toDebitDtKey,
                pFromShowDt = __fromShowDtKey,
                pToShowDt = __toShowDtKey,
                pTicketCollectionCdXML = __ticketCollectionCdXMLKeys.ToArray(),
                pShowRid = __showRidKey,
                pReqAgentCodeIn = __reqAgentCodeInKey,
                pDebitAgentCodeIn = __debitAgentCodeInKey,
                pDebitCounterRidXML = __debitCounterRidXMLKeys.ToArray(),
                pReqDeptCode = __reqDeptCodeKey,
                pFollowUpDeptCode = __followUpDeptCodeKey,
                pIsTicketCollected = __isTicketCollectedKey,
                pBookingStatusXML = __bookingStatusXMLKeys.ToArray(),
                pSort = SortedCustomQueryColumn,
                bLangCd = LoginInfo.wUsrSysLang,
                bPageNum = pageNum,
                bPageSize = pageSize,
                bIp = LoginInfo.wCurrentIp
            };

            try {
                var response = await __repository.GetShowTicketBookingLstAsync(request);
                if (response.msg == "OK") {
                    if (response.wRecordCount > 0) {
                        var list = response.wLst;

                        string _sort = __UcPagerVM.SortParam ?? "";
                        if (!string.IsNullOrEmpty(_sort)) {
                            if (_sort.IndexOf("|txtDebitDate_DESC|") == 0) {//txtDebitDate
                                list = list.OrderByDescending(s => s.wDebitDt).ToArray();
                            } else if (_sort.IndexOf("|txtDebitDate|") == 0) {
                                list = list.OrderBy(s => s.wDebitDt).ToArray();
                            } else if (_sort.IndexOf("|wDebitServiceCounter_DESC|") == 0) {//wDebitServiceCounter
                                list = list.OrderByDescending(s => s.wDebitServiceCounterName).ToArray();
                            } else if (_sort.IndexOf("|wDebitServiceCounter|") == 0) {
                                list = list.OrderBy(s => s.wDebitServiceCounterName).ToArray();
                            } else if (_sort.IndexOf("|wDebitAccount_DESC|") == 0) { //wDebitAccount
                                list = list.OrderByDescending(s => s.wAgentCode_Display).ToArray();
                            } else if (_sort.IndexOf("|wDebitAccount|") == 0) {
                                list = list.OrderBy(s => s.wAgentCode_Display).ToArray();
                                //} else if (_sort.IndexOf("|wDebitClientName_DESC|") == 0) {//wTravelDocType
                                //    list = list.OrderByDescending(s => s.wDebitClientName).ToArray();
                                //} else if (_sort.IndexOf("|wDebitClientName|") == 0) {
                                //    list = list.OrderBy(s => s.wDebitClientName).ToArray();
                            } else if (_sort.IndexOf("|wTotalAmount_DESC|") == 0) { //wTravelDocNo
                                list = list.OrderByDescending(s => s.wTotalAmt).ToArray();
                            } else if (_sort.IndexOf("|wTotalAmount|") == 0) {
                                list = list.OrderBy(s => s.wTotalAmt).ToArray();
                            } else if (_sort.IndexOf("|wExpOrderNumber_DESC|") == 0) { //wRoute
                                list = list.OrderByDescending(s => s.wOrderNo).ToArray();
                            } else if (_sort.IndexOf("|wExpOrderNumber|") == 0) {
                                list = list.OrderBy(s => s.wOrderNo).ToArray();
                            } else if (_sort.IndexOf("|txtBookingNoGeneratedByCRM_DESC|") == 0) { //wBookingRid
                                list = list.OrderByDescending(s => s.wBookingRid).ToArray();
                            } else if (_sort.IndexOf("|txtBookingNoGeneratedByCRM|") == 0) {
                                list = list.OrderBy(s => s.wBookingRid).ToArray();
                            } else if (_sort.IndexOf("|wRequestedDepartment_DESC|") == 0) { //wBookingRid
                                list = list.OrderByDescending(s => s.wReqDepartment).ToArray();
                            } else if (_sort.IndexOf("|wRequestedDepartment|") == 0) {
                                list = list.OrderBy(s => s.wReqDepartment).ToArray();
                            } else if (_sort.IndexOf("|txtRequestedServiceCounter_DESC|") == 0) { //wBookingRid
                                list = list.OrderByDescending(s => s.wRequestedServiceCounter).ToArray();
                            } else if (_sort.IndexOf("|txtRequestedServiceCounter|") == 0) {
                                list = list.OrderBy(s => s.wRequestedServiceCounter).ToArray();
                            } else if (_sort.IndexOf("|txtShowDateTime_DESC|") == 0) { //wUpdBy
                                list = list.OrderByDescending(s => s.wShowDt).ToArray();
                            } else if (_sort.IndexOf("|txtShowDateTime|") == 0) {
                                list = list.OrderBy(s => s.wShowDt).ToArray();
                            } else if (_sort.IndexOf("|txtShow_DESC|") == 0) { //wUpdBy
                                list = list.OrderByDescending(s => s.wShowName).ToArray();
                            } else if (_sort.IndexOf("|txtShow|") == 0) {
                                list = list.OrderBy(s => s.wShowName).ToArray();
                                //} else if (_sort.IndexOf("|txtTotalQuantity_DESC|") == 0) { //wUpdBy
                                //    _lst = _lst.OrderByDescending(s => s.wTotalQuantity).ToArray();
                                //} else if (_sort.IndexOf("|txtTotalQuantity|") == 0) {
                                //    _lst = _lst.OrderBy(s => s.wTotalQuantity).ToArray();
                            } else if (_sort.IndexOf("|txtStatus_DESC|") == 0) { //wUpdBy
                                list = list.OrderByDescending(s => s.wUpdByCName).ToArray();
                            } else if (_sort.IndexOf("|txtStatus|") == 0) {
                                list = list.OrderBy(s => s.wUpdByCName).ToArray();
                            } else if (_sort.IndexOf("|wUpdDt|") == 0) {
                                list = list.OrderBy(s => s.wUpdDt).ToArray();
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
                ExportToExcel.ExportFromListView<GetBookingShowTicketLstResult>(pListView as ListView, list);
            }

            base.Run_ListViewExportAllCommand(pListView);

            this.IsBusy = false;
        }
        #endregion ASYNC CALLS

        #region PRIVATE FUNCTIONS
        private void CancelShowTicket(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmCancelBooking, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord });
            }
        }

        private void EditData(object pRecord) {
            GetBookingShowTicketLstResult result = pRecord as GetBookingShowTicketLstResult;
            ModelBase _param = new ModelBase() { bRowID = result.wBookingRid, bData = result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.BOOKINGSHOWTICKETLST };
            CreatePopup(typeof(BookingShowTicketInfoDtlView), "", _param, true, ActionType.UPDATE);
            LoadData();
        }

        private void GetFilterResult(bool pIsInit) {
            __debitAgentCodeInKey = null;
            __debitCounterRidXMLKeys = new List<MultipleSelection<long>>();
            __followUpDeptCodeKey = null;
            __fromDebitDtKey = null;
            __fromShowDtKey = null;
            __haveTicketKey = null;
            __isTicketCollectedKey = null;
            __refNoKey = null;
            __reqAgentCodeInKey = null;
            __reqDeptCodeKey = null;
            __showRidKey = null;
            __bookingStatusXMLKeys = new List<MultipleSelection<string>>();
            __ticketCollectionCdXMLKeys = new List<MultipleSelection<long>>();
            __toDebitDtKey = null;
            __toShowDtKey = null;

            if (!pIsInit) {
                __debitAgentCodeInKey = __spvm.UcAgentCodeVM2.wAgentCodeIn;
                __followUpDeptCodeKey = __spvm.UcList6VM.Key;
                __haveTicketKey = char.Parse(__spvm.UcList1VM.Key == "" ? " " : __spvm.UcList1VM.Key);
                __refNoKey = __spvm.wText1;
                __reqAgentCodeInKey = __spvm.UcAgentCodeVM.wAgentCodeIn;
                __reqDeptCodeKey = __spvm.UcList5VM.Key;
                __showRidKey = long.Parse(__spvm.UcList3VM.Key);

                if (__spvm.UcDateTimePeriodVM.wFmDate != null)
                    __fromDebitDtKey = __spvm.UcDateTimePeriodVM.wFmDate.Value.Date;

                if (__spvm.UcDateTimePeriodVM.wToDate != null)
                    __toDebitDtKey = __spvm.UcDateTimePeriodVM.wToDate.Value.Date.AddDays(1).AddMilliseconds(-1);

                if (__spvm.UcDateTimePeriod2VM.wFmDate != null)
                    __fromShowDtKey = __spvm.UcDateTimePeriod2VM.wFmDate.Value.Date;

                if (__spvm.UcDateTimePeriod2VM.wToDate != null)
                    __toShowDtKey = __spvm.UcDateTimePeriod2VM.wToDate.Value.Date.AddDays(1).AddMilliseconds(-1);

                __spvm.UcList4VM.ItemList.Where(obj => obj.IsSelected == true).ToList().ForEach(obj => { __debitCounterRidXMLKeys.Add(new MultipleSelection<long>() { SelectionItem = long.Parse(obj.Key) }); });

                foreach (Option _item in __spvm.UcList2VM.ItemList.Where(obj => obj.IsSelected == true)) {
                    long _id = long.Parse(_item.Key);
                    if (SysInfo.mServiceCounter != null && SysInfo.mServiceCounter.Count > 0 && SysInfo.mServiceCounter.Where(obj => obj.RowID == _id) != null) {
                        long _selectionItem = long.Parse(SysInfo.mServiceCounter.Where(obj => obj.RowID == _id).Select(obj => obj.wCollectionPointCd).FirstOrDefault() ?? "0");
                        __ticketCollectionCdXMLKeys.Add(new MultipleSelection<long>() { SelectionItem = _selectionItem });
                    }
                }

                __spvm.UcList8VM.ItemList.Where(obj => obj.IsSelected == true).ToList().ForEach(obj => { __bookingStatusXMLKeys.Add(new MultipleSelection<string>() { SelectionItem = obj.Key }); });

                if (__spvm.UcList7VM.Key == "Y")
                    __isTicketCollectedKey = "true";
                else if (__spvm.UcList7VM.Key == "N")
                    __isTicketCollectedKey = "false";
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

        private void LoadServiceCounter() {
            IsBusy = true;
            try {
                ServiceCounterLst = new DataList<Option>();
                DataList<Option> _serviceCounterLst = new DataList<Option>();

                if (SysInfo.mServiceCounter != null && SysInfo.mServiceCounter.Count > 0) {
                    foreach (mServiceCounterModel _result in SysInfo.mServiceCounter.ToList())
                        _serviceCounterLst.Add(new Option { Title = _result.wCode + " - " + _result.wName, Key = _result.RowID.ToString() });
                }

                ServiceCounterLst = _serviceCounterLst;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadShows() {
            ShowLst = new DataList<Option>();
            DataList<Option> _showList = new DataList<Option>();

            GetShowRt _rt = new GetShowRt() {
                pwName = "",
                pwStatus = "",
                bPageNum = 1,
                bPageSize = 99,
                pLangcd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };
            GetShowRp _u = __repository.GetShow(_rt);

            if (_u.msg == "OK") {
                if (_u.wRecordCount > 0) {
                    _showList.Add(new Option { Title = string.Empty, Key = "0" });
                    foreach (GetShow_BookingResult item in _u.wLst) {
                        _showList.Add(new Option { Title = item.wName, Key = item.RowID.ToString() });
                    }
                }
            }

            ShowLst = _showList;
        }

        private void LoadStatus() {
            IsBusy = true;
            try {
                StatusLst = Helper.Utils.GetLookupList("PERFORMANCE_TICKET_STATUS", false);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadTicket() {
            try {
                DataList<Option> _ticketLst = new DataList<Option>();
                _ticketLst.Add(new Option { Title = string.Empty, Key = string.Empty });

                if (CRMYesNoOptionLst.Options != null && CRMYesNoOptionLst.Options.Count() > 0) {
                    foreach (Option _result in CRMYesNoOptionLst.Options)
                        _ticketLst.Add(_result);
                }

                TicketLst = _ticketLst;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        private void LoadTicketCollectionCd() {
            try {
                DataList<Option> _ticketCollectionCdLst = new DataList<Option>();
                GetTicketCollectionPointRp _u = __repository.GetTicketCollectionPoint(new GetTicketCollectionPointRt() { pStatus = 'A', bLangCd = LoginInfo.wUsrSysLang, pBookingType = "SHOWTICKET" , bIp = LoginInfo.wCurrentIp });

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

        private void OnDeleteData(GetBookingShowTicketLstResult pRecord) {
            IsBusy = true;
            try {
                ActionBookingShowTicketResultData = new ActionBookingShowTicketRt() { bIp = LoginInfo.wCurrentIp };
                GetBookingShowTicketLstResult result = pRecord;
                ActionBookingShowTicketRt _rt = new ActionBookingShowTicketRt();
                VoucherLstData = new ObservableCollection<SeteVoucherResult>();
                ActionBookingShowTicketResultData.pBookingShowTicketResult = new GetBookingShowTicketResult();
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wUpdBy = base.UpdateUserRid ?? 0;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.RowID = result.RowID;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wUseBlackCard = 'A';
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wStatus = 'A';
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wHaveTicket = 'N';
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wOtherName = string.Empty;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wScalpedTicket = 'N';
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wIsShowFullDay = 'N';

                if (result.wBookingStatus == "C")
                    ActionBookingShowTicketResultData.pBookingShowTicketResult.wBookingStatus = "RF";
                else
                    ActionBookingShowTicketResultData.pBookingShowTicketResult.wBookingStatus = "CL";

                ActionBookingShowTicketResultData.pBookingShowTicketResult.wUpdDt = RollsMary.Share.Utils.Now;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wCrtDt = RollsMary.Share.Utils.Now;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wShowDt = RollsMary.Share.Utils.Now;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wUpdBy = base.UpdateUserRid ?? 0;

                ActionBookingShowTicketResultData.pBookingResult = new BookingService.SetBookingResult();
                ActionBookingShowTicketResultData.pBookingResult.RowID = result.wBookingRid;
                ActionBookingShowTicketResultData.pBookingResult.wUpdBy = base.UpdateUserRid ?? 0;
                ActionBookingShowTicketResultData.pBookingResult.wCancelBy = base.UpdateUserRid ?? 0;

                ActionBookingShowTicketResultData.pBookingShowTicketCollectionResult = new List<GetBookingShowTicketResult>().ToArray();
                ActionBookingShowTicketResultData.pAdditionalExpenses = new List<AdditionalExpensesResult>().ToArray();
                ActionBookingShowTicketResultData.pShowTicketBookingInfoResult = new GetShowTicketBookingInfoByBookingIdResult();
                if (ActionBookingShowTicketResultData.pShowTicketBookingInfoResult.wStatus == '\0')
                    ActionBookingShowTicketResultData.pShowTicketBookingInfoResult.wStatus = 'A';
                if (ActionBookingShowTicketResultData.pShowTicketBookingInfoResult.wUseBlackCard == '\0')
                    ActionBookingShowTicketResultData.pShowTicketBookingInfoResult.wUseBlackCard = 'N';
                ActionBookingShowTicketResultData.pTicketCollectionResult = new SetTicketCollectionResult();
                ActionBookingShowTicketResultData.pVoucherResult = new List<SeteVoucherResult>().ToArray();
                LoadVoucher(result.wBookingRid);
                if (VoucherLstData != null && VoucherLstData.Count > 0) {
                    ActionBookingShowTicketResultData.pVoucherResult = VoucherLstData.ToArray();
                }
                _rt.pResult = ActionBookingShowTicketResultData;
                _rt.bActionType = 'D';
                ParamIn.bActionType = ActionType.DELETE;
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bNonceToken = __nonceGuid;
                _rt.bIp = LoginInfo.wCurrentIp;

                ActionBookingShowTicketRp _rp = __repository.ActionBookingShowTicket(_rt, ParamIn.bActionType);
                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Show Booking Details", ParamIn.bActionType.ToString(), _rp.msg));
                } else {
                    LoadData();
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Show Ticket Booking", ex.Message));
            } finally {
                IsBusy = false;
            }
        }

        private void SendSMS(object pRecord) {
            try {
                GetBookingShowTicketLstResult result = pRecord as GetBookingShowTicketLstResult;
                // Send SMS
                CreatePopup(typeof(PopupCRMSMSPreviewView), "", new ModelBase() {
                    bPageActionType = SMSTemplateType.SMS_CRM_SHOWBOOKING,
                    bRowID = result.wBookingRid,
                    bRefNo = "SMS_CRM_SHOWBOOKING"
                }, true);
                //-----------------------------------------------------------------
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Send SMS - Show Ticket Booking", ex.Message));
            } finally {
                IsBusy = false;
            }
        }

        #region Custom Query

        /// <summary>
        /// Method AddPropertyChangedForColumnCheckBox add handler for all check boxes
        /// </summary>
        private void AddPropertyChangedForColumnCheckBox() {
            try {
                foreach (Option _item in __spvm.UcList9VM.ItemList.ToList()) {
                    _item.PropertyChanged -= OnUcList9VMItemPropertyChanged;
                    _item.PropertyChanged += OnUcList9VMItemPropertyChanged;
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
                CustomQueryData.StartLoadingCustomQueryView(false, FunctionCd, __spvm, LoginInfo.wUsrSysLang, typeof(GetBookingShowTicketLstResult), "", 0, (sender as Option).Key);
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
        /// Event OnUcList9VMItemPropertyChanged will listen to all column check boxes
        /// It will also be useful when initialize the column check boxes list
        /// </summary>
        /// <param name="sender"></param>
        /// <param name="e"></param>
        private void OnUcList9VMItemPropertyChanged(object sender, PropertyChangedEventArgs e) {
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