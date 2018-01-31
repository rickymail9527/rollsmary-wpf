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

    internal class PickupServiceLstViewModel : ViewModelBase {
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
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PickupServiceLstViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion CLEANUP

        #region CONSTRUCTOR
        public PickupServiceLstViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
        }
        #endregion CONSTRUCTOR

        #region PRIVATE VARIABLES
        private DateTime? __applyDtKey;
        private DateTime? __fromDebitDtKey = DateTime.MinValue;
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
        private string __reqAgentCodeInKey = string.Empty;
        private string __reqDeptCodeKey = string.Empty;
        private string __serviceTypeKey = string.Empty;
        #endregion PRIVATE VARIABLES

        #region PROPERTY
        private ActionBookingFerryResult __actionBookingResultData;
        public ActionBookingFerryResult ActionBookingResultData {
            get { return __actionBookingResultData; }
            set {
                Set(() => ActionBookingResultData, ref __actionBookingResultData, value);
            }
        }

        private ActionBookingPickUpRt __actionPickUpBookingResultData;
        public ActionBookingPickUpRt ActionPickUpBookingResultData {
            get { return __actionPickUpBookingResultData; }
            set {
                Set(() => ActionPickUpBookingResultData, ref __actionPickUpBookingResultData, value);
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

        private DataList<Option> __serviceTypeLst;
        public DataList<Option> ServiceTypeLst {
            get { return __serviceTypeLst; }
            set {
                Set(() => ServiceTypeLst, ref __serviceTypeLst, value);
            }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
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

        private ICommand __editBookingPickUp;
        public ICommand editBookingPickUp {
            get {
                if (__editBookingPickUp == null) {
                    __editBookingPickUp = new RelayCommand<object>((param) => EditBookingPickUp(param));
                }
                return __editBookingPickUp;
            }
        }

        private ICommand __removeBookingPickUp;
        public ICommand removeBookingPickUp {
            get {
                if (__removeBookingPickUp == null)
                    __removeBookingPickUp = new RelayCommand<object>((param) => RemoveBookingPickUp(param));

                return __removeBookingPickUp;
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

        private ObservableCollection<GetBookingPickUpLstResult> __BookingPickUpData;
        public ObservableCollection<GetBookingPickUpLstResult> BookingPickUpData {
            get { return __BookingPickUpData; }
            set { Set(() => BookingPickUpData, ref __BookingPickUpData, value); }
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
                    LoadServiceType();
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
                            pName = "pOrderNo",
                            pControl = SearchControl.Text2,
                            pSeq = 9,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pText_Text = Lang.txtQueryOrderNo
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pApplyDt",
                            pControl = SearchControl.Date,
                            pSeq = 10,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pDate_DateText = Lang.txtQueryApplyDt,
                            pDateIsShowDate = true
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pServiceType",
                            pControl = SearchControl.UcList5,
                            pSeq = 11,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = ServiceTypeLst.ToList(),
                            pUcList_ItemListName = Lang.txtQueryServiceType,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pPaymentMethod",
                            pControl = SearchControl.UcList6,
                            pSeq = 12,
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
                            pSeq = 13,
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
                            pSeq = 14,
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
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, __spvm, LoginInfo.wUsrSysLang, typeof(GetBookingPickUpLstResult));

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

        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.PICKUPSERVICEDTL };
            CreatePopup(typeof(PickupServiceDtlView), "", _param, true, ActionType.INSERT);
            LoadData();
            base.Run_AddCommand();
        }

        public override void Run_ResetCommand() {
            if (__spvm != null) {
                __spvm.Reset();
            }

            #region Custom Query
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, __spvm, LoginInfo.wUsrSysLang, typeof(GetBookingPickUpLstResult));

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
            FunctionCd = ViewModelCode.PICKUPSERVICELST;
            ModuleTitle = "PICKUPSERVICELST";
            TitleName = Lang.type_PICKUPSERVICE_Core;
            base.Set_ViewModel();
        }
        #endregion OVERRIDE FUNCTIONS

        #region ASYNC CALLS
        private async void LoadData() {
            this.IsBusy = true;

            var list = await this.LoadData(UcPagerVM.PageNum, UcPagerVM.PageSize);
            if (list?.Any() == true) {
                BookingPickUpData = new ObservableCollection<GetBookingPickUpLstResult>(list);
                __UcPagerVM.RecordCount = BookingPickUpData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                if (__spvm != null) {
                    __spvm.ShowShortSearchPanel();
                }
            } else {
                if (BookingPickUpData != null)
                    BookingPickUpData.Clear();

                __UcPagerVM.RecordCount = 0;
            }

            this.IsBusy = false;
        }

        private async Task<GetBookingPickUpLstResult[]> LoadData(int pageNum, int pageSize) {
            var request = new GetBookingPickUpLstRt() {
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
                pApplyDt = __applyDtKey,
                pServiceType = __serviceTypeKey,
                pPaymentMethod = __paymentMethodKey,
                pBookingStatusXML = __bookingStatusXMLKeys.ToArray(),
                pSort = SortedCustomQueryColumn,
                bLangCd = LoginInfo.wUsrSysLang,
                bPageNum = pageNum,
                bPageSize = pageSize,
                bIp = LoginInfo.wCurrentIp
            };

            try {
                var response = await __repository.GetBookingPickUpLstAsync(request);
                if (response.msg == "OK") {
                    if (response.wRecordCount > 0) {
                        var list = response.wLst;
                        ObservableCollection<Option> _cityLst = Helper.Utils.GetLookupList("CITY", true, false);
                        list.Foreach(x => {
                            x.wDepartAirportByCodeAndNameAndCity = x.wDepartAirportByCode + x.wDepartAirportByName + _cityLst.Where(m => m.Key == x.wDepartAirportByCityCode).Select(s => s.Title).FirstOrDefault();
                            x.wDestinationByCodeAndNameAndCity = x.wDestinationByCode + x.wDestinationByName + _cityLst.Where(m => m.Key == x.wDestinationByCityCode).Select(s => s.Title).FirstOrDefault();
                        });

                        string _sort = __UcPagerVM.SortParam ?? "";
                        if (!string.IsNullOrEmpty(_sort)) {
                            if (_sort.IndexOf("|txtDebitDt_DESC|") == 0) {//wSvCtrCode
                                list = list.OrderByDescending(s => s.wDebitDt).ToArray();
                            } else if (_sort.IndexOf("|txtDebitDt|") == 0) {
                                list = list.OrderBy(s => s.wDebitDt).ToArray();
                            } else if (_sort.IndexOf("|txtTotalAmt_DESC|") == 0) {//wValidDate
                                list = list.OrderByDescending(s => s.wTotalAmt).ToArray();
                            } else if (_sort.IndexOf("|txtTotalAmt|") == 0) {
                                list = list.OrderBy(s => s.wTotalAmt).ToArray();
                            } else if (_sort.IndexOf("|wOrderNumber_DESC|") == 0) { //wTicketType
                                list = list.OrderByDescending(s => s.wOrderNo).ToArray();
                            } else if (_sort.IndexOf("|wOrderNumber|") == 0) {
                                list = list.OrderBy(s => s.wOrderNo).ToArray();
                            } else if (_sort.IndexOf("|wDebitClient|") == 0) {
                                list = list.OrderBy(s => s.wDebitClientName).ToArray();
                            } else if (_sort.IndexOf("|wUpdByCName_DESC|") == 0) { //wUpdBy
                                list = list.OrderByDescending(s => s.wUpdByCName).ToArray();
                            } else if (_sort.IndexOf("|wUpdByCName|") == 0) {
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
                ExportToExcel.ExportFromListView<GetBookingPickUpLstResult>(pListView as ListView, list);
            }

            base.Run_ListViewExportAllCommand(pListView);

            this.IsBusy = false;
        }
        #endregion ASYNC CALLS

        #region PRIVATE FUNCTIONS
        private void EditBookingPickUp(object pRecord) {
            GetBookingPickUpLstResult result = pRecord as GetBookingPickUpLstResult;
            ModelBase _param = new ModelBase() { bRowID = result.wBookingRid, bData = result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.PICKUPSERVICEDTL };
            CreatePopup(typeof(PickupServiceDtlView), "", _param, true, ActionType.UPDATE);
            LoadData();
        }

        private void GetFilterResult(bool pIsInit) {
            __applyDtKey = null;
            __bookingStatusXMLKeys = new List<MultipleSelection<string>>();
            __debitAgentCodeInKey = null;
            __debitCounterRidXMLKeys = new List<MultipleSelection<long>>();
            __followUpDeptCodeKey = null;
            __fromDebitDtKey = null;
            __orderNoKey = null;
            __serviceTypeKey = null;
            __paymentMethodKey = null;
            __refNoKey = null;
            __reqAgentCodeInKey = null;
            __reqDeptCodeKey = null;
            __toDebitDtKey = null;
            __travelAgencyRidKey = null;

            if (!pIsInit) {
                __refNoKey = __spvm.wText1;
                __reqDeptCodeKey = __spvm.UcList2VM.Key;
                __followUpDeptCodeKey = __spvm.UcList3VM.Key;
                __debitAgentCodeInKey = __spvm.UcAgentCodeVM.wAgentCodeIn;
                __reqAgentCodeInKey = __spvm.UcAgentCodeVM2.wAgentCodeIn;
                __travelAgencyRidKey = long.Parse(__spvm.UcList4VM.Key);
                __serviceTypeKey = __spvm.UcList5VM.Key;
                __paymentMethodKey = __spvm.UcList6VM.Key;
                __orderNoKey = __spvm.wText2;

                if (__spvm.UcDateTimePeriodVM.wFmDate != null)
                    __fromDebitDtKey = __spvm.UcDateTimePeriodVM.wFmDate.Value.Date;

                if (__spvm.UcDateTimePeriodVM.wToDate != null)
                    __toDebitDtKey = __spvm.UcDateTimePeriodVM.wToDate.Value.Date.AddDays(1).AddMilliseconds(-1);

                if (__spvm.UcDateVM.wDate != null)
                    __applyDtKey = __spvm.UcDateVM.wDate.Value.Date;

                __spvm.UcList1VM.ItemList.Where(obj => obj.IsSelected == true).ToList().ForEach(obj => { __debitCounterRidXMLKeys.Add(new MultipleSelection<long>() { SelectionItem = long.Parse(obj.Key) }); });

                __spvm.UcList7VM.ItemList.Where(obj => obj.IsSelected == true).ToList().ForEach(obj => { __bookingStatusXMLKeys.Add(new MultipleSelection<string>() { SelectionItem = obj.Key }); });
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

        private void LoadServiceType() {
            try {
                ServiceTypeLst = new DataList<Option>(CRMPickupDropOffLst.Options);
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        private void LoadStatus() {
            IsBusy = true;
            try {
                StatusLst = Helper.Utils.GetLookupList("PICK_UP_SERVICE_STATUS", false);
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

        private void OnDeleteData(GetBookingPickUpLstResult pRecord) {
            IsBusy = true;
            try {
                ActionPickUpBookingResultData = new ActionBookingPickUpRt();
                GetBookingPickUpLstResult result = pRecord;
                ActionBookingPickUpRt _rt = new ActionBookingPickUpRt();
                VoucherLstData = new ObservableCollection<SeteVoucherResult>();
                ActionPickUpBookingResultData.pBookingPickUpResult = new GetBookingPickUpResult();
                //ActionPickUpBookingResultData.pBookingPickUpResult.wUpdBy = (long)LoginInfo.wUserRid;
                ActionPickUpBookingResultData.pBookingPickUpResult.wUpdBy = base.UpdateUserRid ?? 0;
                ActionPickUpBookingResultData.pBookingPickUpResult.RowID = result.RowID;

                if (result.wBookingStatus == "C")
                    ActionPickUpBookingResultData.pBookingPickUpResult.wBookingStatus = "RF";
                else
                    ActionPickUpBookingResultData.pBookingPickUpResult.wBookingStatus = "CL";

                ActionPickUpBookingResultData.pBookingPickUpResult.wStatus = 'A';
                ActionPickUpBookingResultData.pBookingPickUpResult.wUseBlackCard = 'N';
                ActionPickUpBookingResultData.pBookingPickUpResult.wUpdDt = RollsMary.Share.Utils.Now;
                ActionPickUpBookingResultData.pBookingPickUpResult.wCrtDt = RollsMary.Share.Utils.Now;

                ActionPickUpBookingResultData.pAdditionalExpenses = new List<AdditionalExpensesResult>().ToArray();

                ActionPickUpBookingResultData.pVoucherResult = new List<SeteVoucherResult>().ToArray();
                LoadVoucher(result.wBookingRid);
                if (VoucherLstData != null && VoucherLstData.Count > 0) {
                    ActionPickUpBookingResultData.pVoucherResult = VoucherLstData.ToArray();
                }

                ActionPickUpBookingResultData.pBookingResult = new SetBookingResult();
                ActionPickUpBookingResultData.pBookingResult.RowID = result.wBookingRid;
                //ActionPickUpBookingResultData.pBookingResult.wUpdBy = LoginInfo.wUserRid.GetValueOrDefault();
                ActionPickUpBookingResultData.pBookingResult.wUpdBy = base.UpdateUserRid ?? 0;
                ActionPickUpBookingResultData.pBookingResult.wCancelBy = LoginInfo.wUserRid.GetValueOrDefault();

                _rt = ActionPickUpBookingResultData;
                _rt.bActionType = 'D';
                ParamIn.bActionType = ActionType.DELETE;
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bNonceToken = __nonceGuid;
                _rt.bIp = LoginInfo.wCurrentIp;

                ActionBookingPickUpRp _rp = __repository.ActionBookingPickUp(_rt, ParamIn.bActionType);
                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "PickUp Booking Details", ParamIn.bActionType.ToString(), _rp.msg));
                } else {
                    LoadData();
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "PickUp Booking", ex.Message));
            } finally {
                IsBusy = false;
            }
        }

        private void RemoveBookingPickUp(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmCancelBooking, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord });
            }
        }

        private void SendSMS(object pRecord) {
            try {
                GetBookingPickUpLstResult result = pRecord as GetBookingPickUpLstResult;
                // Send SMS
                CreatePopup(typeof(PopupCRMSMSPreviewView), "", new ModelBase() {
                    bPageActionType = SMSTemplateType.SMS_CRM_PICKUPDROPOFFBOOKING,
                    bRowID = result.wBookingRid,
                    bRefNo = "SMS_CRM_PICKUPDROPOFF"
                }, true);
                //-----------------------------------------------------------------
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Send SMS - Pick up/ Drop off Booking", ex.Message));
            } finally {
                IsBusy = false;
            }
        }

        private void SetBookingPickUpDetails(GetBookingPickUpResult result) {
            if (result != null) {
                ActionPickUpBookingResultData.pBookingPickUpResult = new GetBookingPickUpResult {
                    RowID = result.RowID,
                    wBookingRid = result.wBookingRid,
                    //wRegion = result.wRegion,
                    wTravelAgencyRid = result.wTravelAgencyRid,
                    wOrderNo = result.wOrderNo,
                    wApplyDt = result.wApplyDt,
                    //wDepartureDt = result.wDepartureDt,
                    wCarNo = result.wCarNo,
                    wDriverName = result.wDriverName,
                    wDriverPhone = result.wDriverPhone,
                    //wFlightNo = result.wFlightNo,
                    //wNoOfPeople = result.wNoOfPeople,
                    wServiceType = result.wServiceType,
                    wBookingStatus = "CL",
                    // wVenue = result.wVenue,
                    wSeqNo = (int)result.wSeqNo,
                    wCurrCode = result.wCurrCode,
                    wPaymentMethod = result.wPaymentMethod,//BookingPickUpResultData.wPaymentMethod,
                    wReceiptNo = result.wReceiptNo,
                    wExpenseAmt = result.wExpenseAmt,
                    wTotalAmt = result.wTotalAmt,
                    wTotalCost = result.wTotalCost,
                    wRemark = result.wRemark,
                    wStatus = 'A',
                    wCrtDt = RollsMary.Share.Utils.Now,
                    wCrtBy = base.UpdateUserRid ?? 0,
                    //wUpdBy = (long)LoginInfo.wUserRid,
                    wUpdBy = base.UpdateUserRid ?? 0,
                    wUpdDt = RollsMary.Share.Utils.Now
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
                CustomQueryData.StartLoadingCustomQueryView(false, FunctionCd, __spvm, LoginInfo.wUsrSysLang, typeof(GetBookingPickUpLstResult), "", 0, (sender as Option).Key);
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