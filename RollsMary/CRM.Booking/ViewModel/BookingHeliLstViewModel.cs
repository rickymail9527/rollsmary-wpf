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
using RollsMary.Share.Helper;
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
    internal class BookingHeliLstViewModel : ViewModelBase {
        #region CLEANUP
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (UcPagerVM != null) {
                UcPagerVM.PropertyChanged -= UcPagerVM_PropertyChanged;
                UcPagerVM.Cleanup();
            }
            if (SearchPanelVM != null) {
                SearchPanelVM.Cleanup();
            }
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<BookingHeliLstViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion CLEANUP

        #region PRIVATE VARIABLES
        private DateTime? __debitDtKey;
        private DateTime? __fromDebitDtKey = DateTime.MinValue;
        private DateTime? __fromDepartureDtKey = DateTime.MinValue;
        private DateTime? __toDebitDtKey = DateTime.MaxValue;
        private DateTime? __toDepartureDtKey = DateTime.MaxValue;
        private IBookingRepository __repository;
        private List<MultipleSelection<long>> __debitCounterRidXMLKeys;
        private List<MultipleSelection<string>> __bookingStatusXMLKeys;
        private long? __routeRidKey = 0;
        private string __bookingLocationKey = string.Empty;
        private string __debitAgentCodeInKey = string.Empty;
        private string __followUpDeptCodeKey = string.Empty;
        private string __nonceGuid = Guid.NewGuid().ToString();
        private string __orderNoKey = string.Empty;
        private string __refNoKey = string.Empty;
        private string __reqAgentCodeInKey = string.Empty;
        private string __reqDeptCodeKey = string.Empty;
        #endregion PRIVATE VARIABLES

        #region PROPERTY  
        private SearchPanelViewModel __searchPanelVM;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (__searchPanelVM == null) {
                    __searchPanelVM = new SearchPanelViewModel(this.FunctionCd) {
                        SearchPanelModel = new List<SearchPanelModel>()
                    };
                    __searchPanelVM.ShowShortSearchPanel();
                }

                return __searchPanelVM;
            }
            private set { Set(() => SearchPanelVM, ref __searchPanelVM, value); }
        }

        private UcPagerViewModel __ucPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (__ucPagerVM == null) {
                    __ucPagerVM = new UcPagerViewModel { PageSize = 100, PageNum = 1 };
                    __ucPagerVM.PropertyChanged += UcPagerVM_PropertyChanged;
                }
                return __ucPagerVM;
            }
        }

        private ActionBookingHeliRt __actionBookingheliResultData;
        public ActionBookingHeliRt ActionBookingheliResultData {
            get { return __actionBookingheliResultData; }
            set { Set(() => ActionBookingheliResultData, ref __actionBookingheliResultData, value); }
        }

        private ObservableCollection<GetBookingHeliLstResult> __BookingHeliData;
        public ObservableCollection<GetBookingHeliLstResult> BookingHeliData {
            get { return __BookingHeliData; }
            set { Set(() => BookingHeliData, ref __BookingHeliData, value); }
        }

        private DataList<Option> __followUpDeptCodeLst;
        public DataList<Option> FollowUpDeptCodeLst {
            get { return __followUpDeptCodeLst; }
            set { Set(() => FollowUpDeptCodeLst, ref __followUpDeptCodeLst, value); }
        }

        private DataList<Option> __reqDeptCodeLst;
        public DataList<Option> ReqDeptCodeLst {
            get { return __reqDeptCodeLst; }
            set { Set(() => ReqDeptCodeLst, ref __reqDeptCodeLst, value); }
        }

        private DataList<Option> __routeLst;
        public DataList<Option> RouteLst {
            get { return __routeLst; }
            set { Set(() => RouteLst, ref __routeLst, value); }
        }

        private DataList<Option> __serviceCounterLst;
        public DataList<Option> ServiceCounterLst {
            get { return __serviceCounterLst; }
            set { Set(() => ServiceCounterLst, ref __serviceCounterLst, value); }
        }

        private DataList<Option> __supplierLst;
        public DataList<Option> SupplierLst {
            get { return __supplierLst; }
            set { Set(() => SupplierLst, ref __supplierLst, value); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
            }
        }

        private ObservableCollection<SeteVoucherResult> __voucherLstData;
        public ObservableCollection<SeteVoucherResult> VoucherLstData {
            get { return __voucherLstData; }
            set { Set(() => VoucherLstData, ref __voucherLstData, value); }
        }

        #region Custom Query
        private bool __sortedCustomQueryColumnAcsc;
        public bool SortedCustomQueryColumnAcsc {
            get { return __sortedCustomQueryColumnAcsc; }
            set { Set(() => SortedCustomQueryColumnAcsc, ref __sortedCustomQueryColumnAcsc, value); }
        }

        private CustomQueryView __customQueryData;
        public CustomQueryView CustomQueryData {
            get { return __customQueryData ?? (__customQueryData = new CustomQueryView()); }
        }

        private Option __visibleCustomQueryColumn;
        public Option VisibleCustomColumn {
            get { return __visibleCustomQueryColumn; }
            set { Set(() => VisibleCustomColumn, ref __visibleCustomQueryColumn, value); }
        }

        private string __sortedCustomQueryColumn = string.Empty;
        public string SortedCustomQueryColumn {
            get { return __sortedCustomQueryColumn; }
            set { Set(() => SortedCustomQueryColumn, ref __sortedCustomQueryColumn, value); }
        }

        private string __sortedCustomQueryColumnName = string.Empty;
        public string SortedCustomQueryColumnName {
            get { return __sortedCustomQueryColumnName; }
            set { Set(() => SortedCustomQueryColumnName, ref __sortedCustomQueryColumnName, value); }
        }
        #endregion Custom Query
        #endregion PROPERTY

        #region ICOMMAND
        private ICommand __editBookingHeliCommand;
        public ICommand EditBookingHeliCommand {
            get { return __editBookingHeliCommand ?? (__editBookingHeliCommand = new RelayCommand<object>((param) => EditBookingHeli(param))); }
        }

        private ICommand __removeBookingHeliCommand;
        public ICommand RemoveBookingHeliCommand {
            get { return __removeBookingHeliCommand ?? (__removeBookingHeliCommand = new RelayCommand<object>((param) => RemoveBookingHeli(param))); }
        }

        private ICommand __sendSMSCommand;
        public ICommand SendSMSCommand {
            get { return __sendSMSCommand ?? (__sendSMSCommand = new RelayCommand<object>((param) => SendSMS(param))); }
        }
        #endregion

        #region CONSTRUCTOR
        public BookingHeliLstViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
        }
        #endregion CONSTRUCTOR

        #region OVERRIDE FUNCTIONS
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.HELICOPTERTICKETBOOKINGLST;
            ModuleTitle = "HELICOPTERTICKETBOOKINGLST";
            TitleName = Lang.typeHELICOPTERTICKETBOOKINGLST_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.DelCommand, false);

            this.OnLoaded();
        }

        private async void OnLoaded() {
            this.IsBusy = true;

            await this.LoadSearchPanelData();
            this.SetCustomQuery();
            this.SetDateCustomQuery();
            this.SearchPanelVM.ShowShortSearchPanel();

            this.IsBusy = false;

            Run_Base_Command(CommandLst.SearchCommand);
        }

        public override void Run_ResetCommand() {
            SearchPanelVM.Reset();

            #region Custom Query

            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, SearchPanelVM, LoginInfo.wUsrSysLang, typeof(GetBookingHeliLstResult));

            SortedCustomQueryColumn = CustomQueryData.SortedColumn;
            SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
            SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

            GetFilterResult(SearchPanelVM.ItemList.Where(obj => obj.IsSelected).FirstOrDefault() == null);

            #endregion Custom Query

            this.SetDateCustomQuery();
        }

        public override void Run_SearchCommand() {
            SearchStr = SearchPanelVM.GetSearchStr();
            GetFilterResult(false);
            SearchStr_Org = SearchPanelVM.GetSearchStr();
            UcPagerVM.PageNum = 1;
            //LoadData(); This command is run inside __UcPagerVM Property Changed.
            base.Run_SearchCommand();
        }

        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bData = new ActionBookingHeliRt() { bIp = LoginInfo.wCurrentIp }, bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
            CreatePopup(typeof(BookingHeliDtlView), "", _param, true, ActionType.INSERT);

            Run_Base_Command(CommandLst.SearchCommand);
        }

        public async override void Run_ListViewExportAllCommand(object pListView) {
            try {
                this.IsBusy = true;

                var _rp = await Task.Factory.StartNew(() => this.LoadData(1, int.MaxValue));
                var list = this.LoadDataCallback(_rp);
                if (list?.Length > 0)
                    ExportToExcel.ExportFromListView<GetBookingHeliLstResult>(pListView as ListView, list);
            } catch (Exception e) {
                ShowMessage(DialogType.Error, e.Message);
            } finally {
                this.IsBusy = false;
            }
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteData(pParam.bData as GetBookingHeliLstResult);
        }
        #endregion OVERRIDE FUNCTIONS

        #region PROPERTY CHANGED EVENTS
        private async void UcPagerVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    if (SearchStr_Org != SearchPanelVM.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        this.IsBusy = true;
                        await this.LoadData();
                        this.IsBusy = false;
                    }
                    break;
            }
        }
        #endregion EVENTS

        #region ASYNC CALLS
        private async Task LoadSearchPanelData() {
            try {
                DataList<Option> _supplierLst = null;
                ObservableCollection<Option> _statusLst = null;
                DataList<Option> _departmentLst = null;
                DataList<Option> _serviceCounterLst = null;
                DataList<Option> _routeLst = null;

                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                        () => _supplierLst = new DataList<Option>(Helper.Utils.GetLookupList("HELICOPTER_BOOKING_LOCATION")),
                        () => _statusLst = Helper.Utils.GetLookupList("HELICOPTER_BOOKING_STATUS", false),
                        () => _departmentLst = this.LoadDepartment(),
                        () => _serviceCounterLst = this.LoadServiceCounter(),
                        () => _routeLst = this.LoadRoute());
                });

                SupplierLst = _supplierLst;
                StatusLst = _statusLst;
                ReqDeptCodeLst = _departmentLst;
                FollowUpDeptCodeLst = _departmentLst;
                ServiceCounterLst = _serviceCounterLst;
                RouteLst = _routeLst;

                this.SearchPanelVM = this.GetSearchPanelVM();
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }

        }

        private DataList<Option> LoadDepartment() {
            var _departmentLst = new DataList<Option> { new Option { Title = string.Empty, Key = string.Empty } };
            _departmentLst.AddRange(DepartmentLst.OptionsForRealDept?.Select(item => new Option { Title = item.Key.Trim() + " - " + item.Title.Trim(), Key = item.Key }));

            return _departmentLst;
        }

        private DataList<Option> LoadRoute() {
            var _routeLst = new DataList<Option> { new Option { Title = string.Empty, Key = "0" } };

            var _rt = new GetRouteRt {
                pStatus = "A",
                pVehicle = "HELI",
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };
            var _rp = __repository.GetRoute(_rt);

            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                foreach (var item in _rp.wLst) {
                    string director = item.wIsTwoWay == 'Y' ? "<->" : "->";
                    _routeLst.Add(new Option { Title = item.wRouteFromCode + director + item.wRouteToCode + ", " + item.wRouteFrom + director + item.wRouteTo, Key = item.RowID.ToString() });
                }
            }

            return _routeLst;
        }

        private DataList<Option> LoadServiceCounter() {
            var _serviceCounterLst = new DataList<Option>();

            if (SysInfo.mServiceCounter?.Count > 0)
                _serviceCounterLst.AddRange(SysInfo.mServiceCounter.Select(item => new Option { Title = item.wCode + " - " + item.wName, Key = item.RowID.ToString() }));

            return _serviceCounterLst;
        }

        private async Task LoadData() {
            try {
                var _rp = await Task.Factory.StartNew(() => this.LoadData(UcPagerVM.PageNum, UcPagerVM.PageSize));
                var list = this.LoadDataCallback(_rp);
                if (list?.Length > 0) {
                    BookingHeliData = new ObservableCollection<GetBookingHeliLstResult>(list);
                    UcPagerVM.RecordCount = BookingHeliData.FirstOrDefault()?.wRecordCount ?? 0;

                    SearchPanelVM.ShowShortSearchPanel();
                } else {
                    BookingHeliData?.Clear();
                    UcPagerVM.RecordCount = 0;
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private GetBookingHeliLstRp LoadData(int pageNum, int pageSize) {
            var _rt = new GetBookingHeliLstRt() {
                pOrderNo = __orderNoKey,
                pFromDebitDt = __fromDebitDtKey,
                pToDebitDt = __toDebitDtKey,
                pFromDepartureDt = __fromDepartureDtKey,
                pToDepartureDt = __toDepartureDtKey,
                pRouteRid = __routeRidKey,
                pDebitDt = __debitDtKey,
                pDebitAgentCodeIn = __debitAgentCodeInKey,
                pDebitCounterRidXML = __debitCounterRidXMLKeys.ToArray(),
                pReqDeptCd = __reqDeptCodeKey,
                pFollowUpDeptCd = __followUpDeptCodeKey,
                pRefNo = __refNoKey,
                pReqAgentCodeIn = __reqAgentCodeInKey,
                pBookingLocation = __bookingLocationKey,
                pBookingStatusXML = __bookingStatusXMLKeys.ToArray(),
                bSort = SortedCustomQueryColumn,
                bPageNum = pageNum,
                bPageSize = pageSize,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp,
                pFromDebitDate = __fromDebitDtKey?.ToString(ConstantString.STR_DATETIME),
                pToDebitDate = __toDebitDtKey?.ToString(ConstantString.STR_DATETIME),
                pFromDepartureDate = __fromDepartureDtKey?.ToString(ConstantString.STR_DATETIME),
                pToDepartureDate = __toDepartureDtKey?.ToString(ConstantString.STR_DATETIME),
                pDebitDate = __debitDtKey?.ToString(ConstantString.STR_DATETIME)
            };

            return __repository.GetBookingHeliLst(_rt);
        }

        private GetBookingHeliLstResult[] LoadDataCallback(GetBookingHeliLstRp rp) {
            GetBookingHeliLstResult[] list = null;

            if (rp.msg == "OK") {
                if (rp.wLst?.Length > 0) {
                    list = rp.wLst;

                    var _routeLst = Helper.Utils.GetLookupList("HELICOPTER_ROUTE_LOCATION", true, false);
                    list.Foreach(item => item.wRouteFromAndTo = $"{_routeLst.FirstOrDefault(route => route.Key == item.wRouteFrom)?.Title} -> {_routeLst.FirstOrDefault(route => route.Key == item.wRouteTo)?.Title}");

                    string _sort = UcPagerVM.SortParam ?? "";
                    if (!string.IsNullOrEmpty(_sort)) {
                        if (_sort.IndexOf("|txtDebitDt_DESC|") == 0) {//wDebitDt
                            list = list.OrderByDescending(s => s.wDebitDt).ToArray();
                        } else if (_sort.IndexOf("|txtDebitDt|") == 0) {
                            list = list.OrderBy(s => s.wDebitDt).ToArray();
                        } else if (_sort.IndexOf("|wDebitServiceCounter_DESC|") == 0) { //wDebitServiceCounter
                            list = list.OrderByDescending(s => s.wDebitCounterRid).ToArray();
                        } else if (_sort.IndexOf("|wDebitServiceCounter|") == 0) {
                            list = list.OrderBy(s => s.wDebitCounterRid).ToArray();
                        } else if (_sort.IndexOf("|wName_DESC|") == 0) {//wName - Ticktet No
                            list = list.OrderByDescending(s => s.wTicketNo).ToArray();
                        } else if (_sort.IndexOf("|wName|") == 0) {//Name - Ticket No
                            list = list.OrderBy(s => s.wTicketNo).ToArray();
                        } else if (_sort.IndexOf("|wAgentCodeIn_DESC|") == 0) { //wAgentCodeIn
                            list = list.OrderByDescending(s => s.wAgentCodeIn).ToArray();
                        } else if (_sort.IndexOf("|wAgentCodeIn|") == 0) {
                            list = list.OrderBy(s => s.wAgentCodeIn).ToArray();
                        } else if (_sort.IndexOf("|txtPaymentMethod_DESC|") == 0) { //wPaymentMethod
                            list = list.OrderByDescending(s => s.wPaymentMethod).ToArray();
                        } else if (_sort.IndexOf("|txtPaymentMethod|") == 0) {
                            list = list.OrderBy(s => s.wPaymentMethod).ToArray();
                        } else if (_sort.IndexOf("|txtTotalAmt_DESC|") == 0) {//wTotalAmt
                            list = list.OrderByDescending(s => s.wTotalAmt).ToArray();
                        } else if (_sort.IndexOf("|txtTotalAmt|") == 0) {
                            list = list.OrderBy(s => s.wTotalAmt).ToArray();
                        } else if (_sort.IndexOf("|wOrderNumber_DESC|") == 0) { //wOrderNo
                            list = list.OrderByDescending(s => s.wOrderNo).ToArray();
                        } else if (_sort.IndexOf("|wOrderNumber|") == 0) {
                            list = list.OrderBy(s => s.wOrderNo).ToArray();
                        } else if (_sort.IndexOf("|wBookingLocation_DESC|") == 0) { //wBookingLocation
                            list = list.OrderByDescending(s => s.wBookingLocation).ToArray();
                        } else if (_sort.IndexOf("|wBookingLocation|") == 0) {
                            list = list.OrderBy(s => s.wBookingLocation).ToArray();
                        } else if (_sort.IndexOf("|wRoute_DESC|") == 0) { //wRoute
                            list = list.OrderByDescending(s => s.wRouteFrom).ToArray();
                        } else if (_sort.IndexOf("|wRoute|") == 0) {
                            list = list.OrderBy(s => s.wRouteFrom).ToArray();
                        } else if (_sort.IndexOf("|txtCRMDepartDt_DESC|") == 0) { //wDepartDt
                            list = list.OrderByDescending(s => s.wDepartDt).ToArray();
                        } else if (_sort.IndexOf("|txtCRMDepartDt|") == 0) {
                            list = list.OrderBy(s => s.wDepartDt).ToArray();
                        } else if (_sort.IndexOf("|txtCRMQuantity_DESC|") == 0) { //wQuantity
                            list = list.OrderByDescending(s => s.wQuantity).ToArray();
                        } else if (_sort.IndexOf("|txtCRMQuantity|") == 0) {
                            list = list.OrderBy(s => s.wQuantity).ToArray();
                        } else if (_sort.IndexOf("|txtStatus_DESC|") == 0) { //wStatus
                            list = list.OrderByDescending(s => s.wQuantity).ToArray();
                        } else if (_sort.IndexOf("|txtStatus|") == 0) {
                            list = list.OrderBy(s => s.wQuantity).ToArray();
                        } else if (_sort.IndexOf("|wUpdByCName_DESC|") == 0) { //wUpdBy
                            list = list.OrderByDescending(s => s.wUpdByCName).ToArray();
                        } else if (_sort.IndexOf("|wUpdByCName|") == 0) {
                            list = list.OrderBy(s => s.wUpdByCName).ToArray();
                        }
                    }

                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + rp.msg);
            }

            return list;
        }

        private async Task LoadVoucher(long pBookingRid) {
            var _rt = new GetVoucherByBookingRidRt() {
                pBookingRid = pBookingRid,
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = await Task.Factory.StartNew(() => __repository.GetVoucherByBookingRid(_rt));

            this.VoucherLstData = LoadVocherCallback(_rp?.wLst);
        }

        private ObservableCollection<SeteVoucherResult> LoadVocherCallback(IEnumerable<GetVoucherByBookingRidResult> list) {
            return list?.Any() != true ? new ObservableCollection<SeteVoucherResult>() : new ObservableCollection<SeteVoucherResult>(
                list.Select(item => new SeteVoucherResult {
                    RowID = item.RowID,
                    wBookingRid = item.wBookingRid,
                    wVoucherRid = item.wVoucherRid,
                    wStatus = "T",
                    wUpdBy = item.wUpdBy
                }));
        }
        #endregion ASYNC CALLS

        #region PRIVATE FUNCTIONS
        private async void EditBookingHeli(object pRecord) {
            GetBookingHeliLstResult result = pRecord as GetBookingHeliLstResult;
            ModelBase _param = new ModelBase() { bRowID = result.wBookingRid, bData = result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.HELICOPTERTICKETBOOKINGLST };
            CreatePopup(typeof(BookingHeliDtlView), "", _param, true, ActionType.UPDATE);

            this.IsBusy = true;
            await this.LoadData();
            this.IsBusy = false;
        }

        private void GetFilterResult(bool pIsInit) {
            __bookingLocationKey = null;
            __bookingStatusXMLKeys = new List<MultipleSelection<string>>();
            __debitAgentCodeInKey = null;
            __debitCounterRidXMLKeys = new List<MultipleSelection<long>>();
            __debitDtKey = null;
            __followUpDeptCodeKey = null;
            __fromDebitDtKey = null;
            __fromDepartureDtKey = null;
            __orderNoKey = null;
            __refNoKey = null;
            __reqAgentCodeInKey = null;
            __reqDeptCodeKey = null;
            __routeRidKey = null;
            __toDebitDtKey = null;
            __toDepartureDtKey = null;

            if (!pIsInit) {
                __bookingLocationKey = SearchPanelVM.UcList5VM.Key;
                __debitAgentCodeInKey = SearchPanelVM.UcAgentCodeVM2.wAgentCodeIn;
                __followUpDeptCodeKey = SearchPanelVM.UcList4VM.Key;
                __orderNoKey = SearchPanelVM.wText2;
                __reqAgentCodeInKey = SearchPanelVM.UcAgentCodeVM.wAgentCodeIn;
                __reqDeptCodeKey = SearchPanelVM.UcList3VM.Key;
                __refNoKey = SearchPanelVM.wText1;
                __routeRidKey = long.Parse(SearchPanelVM.UcList1VM.Key ?? "0");

                if (SearchPanelVM.UcDateTimePeriodVM.wFmDate != null)
                    __fromDepartureDtKey = SearchPanelVM.UcDateTimePeriodVM.wFmDate.Value.Date;

                if (SearchPanelVM.UcDateTimePeriodVM.wToDate != null)
                    __toDepartureDtKey = SearchPanelVM.UcDateTimePeriodVM.wToDate.Value.Date.AddDays(1).AddMilliseconds(-1);

                if (SearchPanelVM.UcDateTimePeriod2VM.wFmDate != null)
                    __fromDebitDtKey = SearchPanelVM.UcDateTimePeriod2VM.wFmDate.Value.Date;

                if (SearchPanelVM.UcDateTimePeriod2VM.wToDate != null)
                    __toDebitDtKey = SearchPanelVM.UcDateTimePeriod2VM.wToDate.Value.Date.AddDays(1).AddMilliseconds(-1);

                if (SearchPanelVM.UcDateVM.wDate != null)
                    __debitDtKey = SearchPanelVM.UcDateVM.wDate.Value.Date;

                SearchPanelVM.UcList2VM.ItemList.Where(obj => obj.IsSelected == true).ToList().ForEach(obj => { __debitCounterRidXMLKeys.Add(new MultipleSelection<long>() { SelectionItem = long.Parse(obj.Key) }); });

                SearchPanelVM.UcList6VM.ItemList.Where(obj => obj.IsSelected == true).ToList().ForEach(obj => { __bookingStatusXMLKeys.Add(new MultipleSelection<string>() { SelectionItem = obj.Key }); });
            }
        }
        private void SetDateCustomQuery() {
            if (SearchPanelVM.SelectedItem?.Key == "HELICOPTERTICKETBOOKINGLST_TODAYBOOKING") {
                SearchPanelVM.UcDateTimePeriod2VM.wFmDate = DateTime.Now;
                SearchPanelVM.UcDateTimePeriod2VM.wToDate = DateTime.Now;
            }
            if (SearchPanelVM.SelectedItem?.Key == "HELICOPTERTICKETBOOKINGLST_TODAYSETOFF") {
                SearchPanelVM.UcDateTimePeriodVM.wFmDate = DateTime.Now;
                SearchPanelVM.UcDateTimePeriodVM.wToDate = DateTime.Now;
            }
        }
        private async void OnDeleteData(GetBookingHeliLstResult result) {

            try {
                this.IsBusy = true;
                await this.LoadVoucher(result.wBookingRid);

                ActionBookingheliResultData = new ActionBookingHeliRt() { pBookingHeliResult = new GetBookingHeliByBookingRidResult(), bIp = LoginInfo.wCurrentIp };

                this.SetFerryBookingDetails(result);
                this.SetBookingFerryActivityLogForDelete(result);
                ActionBookingheliResultData.pVoucherLst = VoucherLstData?.ToArray();
                var _rt = ActionBookingheliResultData;
                _rt.bActionType = 'D';
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bNonceToken = __nonceGuid;
                _rt.bIp = LoginInfo.wCurrentIp;

                var _rp = await Task.Factory.StartNew(() => __repository.ActionBookingHeli(_rt, result.wBookingRid, ActionType.DELETE));
                if (_rp?.msg == "OK")
                    await this.LoadData();
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Ferry Ticket Allotment Delete", ex.Message));
            } finally {
                this.IsBusy = false;
            }
        }

        private void RemoveBookingHeli(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord });
            }
        }

        private void SendSMS(object pRecord) {
            try {
                GetBookingHeliLstResult result = pRecord as GetBookingHeliLstResult;
                // Send SMS
                CreatePopup(typeof(PopupCRMSMSPreviewView), "", new ModelBase() {
                    bPageActionType = SMSTemplateType.SMS_CRM_HELIBOOKING_UPDATE,
                    bRowID = result.wBookingRid,
                    bRefNo = "SMS_CRM_HELIBOOKING"
                }, true);
                //-----------------------------------------------------------------
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Send SMS - Helicopter Booking", ex.Message));
            } finally {
                IsBusy = false;
            }
        }

        private void SetBookingFerryActivityLogForDelete(GetBookingHeliLstResult result) {
            if (result != null) {
                string wCategory = string.Empty;
                if (SysInfo.mCRMDBLookup?.Count > 0)
                    wCategory = SysInfo.mCRMDBLookup.Where(item => item.wType == "BOOKING_CATEGORY").FirstOrDefault(item => item.wTitle.ToUpper() == "FERRY BOOKING")?.wCode;

                if (string.IsNullOrEmpty(wCategory)) {
                    wCategory = "FERRY BOOKING";
                }
            }
        }

        private void SetFerryBookingDetails(GetBookingHeliLstResult result) {
            if (result != null) {
                ActionBookingheliResultData.pBookingHeliResult.RowID = result.RowID;
                ActionBookingheliResultData.pBookingHeliResult.wBookingStatus = result.wBookingStatus == "C" ? "RF" : "CL";
                ActionBookingheliResultData.pBookingHeliResult.wUseBlackCardFlag = 'F';
                ActionBookingheliResultData.pBookingHeliResult.wStatus = 'A';
                ActionBookingheliResultData.pBookingHeliResult.wIsCharteredFlight = 'N';
                ActionBookingheliResultData.pBookingHeliResult.wUpdBy = base.UpdateUserRid ?? 0;

                ActionBookingheliResultData.pBookingResult = new SetBookingResult();
                ActionBookingheliResultData.pBookingResult.RowID = result.wBookingRid;
                ActionBookingheliResultData.pBookingResult.wUpdBy = base.UpdateUserRid ?? 0;
                ActionBookingheliResultData.pBookingResult.wCancelBy = LoginInfo.wUserRid.GetValueOrDefault();
                ActionBookingheliResultData.pBookingResult.wBookingStatus = "DL";

            }
        }

        private SearchPanelViewModel GetSearchPanelVM() {
            var _spvm = new SearchPanelViewModel(this.FunctionCd) {
                ItemList = new DataList<Option>(),
                SelectedItem = new Option(),
                ItemListConfig = true,
                SearchPanelModel = new List<SearchPanelModel>()
            };

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pRefNo",
                    pControl = SearchControl.Text1,
                    pSeq = 1,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pText_Text = Lang.txtQueryRefNo
                });

            //pFromDebitDt & pToDebitDt, label is same as pDebit's one
            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pFromDepartureDt",
                    pControl = SearchControl.DateTimePeriod,
                    pSeq = 2,
                    pVisibility = true,
                    pDatePeriod_txtDatePeriod = Lang.txtQueryDepartDt,
                    pDatePeriod_IsShowDateShift = false,
                    pDatePeriod_IsShowTime = false
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pFromDebitDt",
                    pControl = SearchControl.DateTimePeriod2,
                    pSeq = 3,
                    pVisibility = true,
                    pDatePeriod_txtDatePeriod = Lang.txtDebitDate,
                    pDatePeriod_IsShowDateShift = false,
                    pDatePeriod_IsShowTime = false
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pRouteRid",
                    pControl = SearchControl.UcList1,
                    pSeq = 4,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = RouteLst.ToList(),
                    pUcList_ItemListName = Lang.txtQueryRoute,
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            //pDebitDt, label is same as pFromDebitDt & pToDebitDts' one
            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pDebitDt",
                    pControl = SearchControl.Date,
                    pSeq = 5,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pDate_DateText = Lang.txtDebitDate,
                    pDateIsShowDate = true
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pReqAgentCodeIn",
                    pControl = SearchControl.AgentCode,
                    pSeq = 6,
                    pVisibility = true,
                    pAgentCode_Text = Lang.txtQueryReqAgentCode_Display
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pDebitAgentCodeIn",
                    pControl = SearchControl.AgentCode2,
                    pSeq = 7,
                    pVisibility = true,
                    pAgentCode_Text = Lang.txtQueryAgentCode_Display
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pDebitCounterRidXML",
                    pControl = SearchControl.UcList2,
                    pSeq = 8,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = ServiceCounterLst.ToList(),
                    pUcList_ItemListName = Lang.txtQueryDebitServiceCounter,
                    pUcList_SelectionMode = SelectionMode.Multiple,
                    pUcList_ShowType = UcListShowType.ListBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pReqDeptCode",
                    pControl = SearchControl.UcList3,
                    pSeq = 9,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = ReqDeptCodeLst.ToList(),
                    pUcList_ItemListName = Lang.txtQueryReqDepartment,
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pFollowUpDeptCode",
                    pControl = SearchControl.UcList4,
                    pSeq = 10,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = FollowUpDeptCodeLst.ToList(),
                    pUcList_ItemListName = Lang.txtQueryDeptFollwedCd,
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pOrderNo",
                    pControl = SearchControl.Text2,
                    pSeq = 11,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pText_Text = Lang.txtQueryOrderNo
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pBookingLocation",
                    pControl = SearchControl.UcList5,
                    pSeq = 12,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = SupplierLst.ToList(),
                    pUcList_ItemListName = Lang.txtQueryBookingLocation,
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pBookingStatusXML",
                    pControl = SearchControl.UcList6,
                    pUcList_ItemListName = Lang.wStatus,
                    pVisibility = true,
                    pSeq = 13,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = StatusLst.ToList(),
                    pUcList_SelectionMode = SelectionMode.Multiple,
                    pUcList_ShowType = UcListShowType.ListBox
                });

            // Assign ItemList later in Preload()
            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "CustomQueryView",
                    pControl = SearchControl.UcList7,
                    pUcList_ItemListName = Lang.txtVisibleColumn,
                    pVisibility = true,
                    pSeq = 14,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = new List<Option>(),
                    pUcList_SelectionMode = SelectionMode.Multiple,
                    pUcList_ShowType = UcListShowType.CheckBox
                });

            _spvm.UcAgentCodeVM.IsPopup = false;
            _spvm.UcAgentCodeVM.IsShowAgentRemark = false;

            _spvm.UcAgentCodeVM2.IsPopup = false;
            _spvm.UcAgentCodeVM2.IsShowAgentRemark = false;

            return _spvm;
        }

        #region Custom Query
        private void SetCustomQuery() {

            CustomQueryData.VisibleColumn = new Option();
            CustomQueryData.VisibleColumn.PropertyChanged -= OnUcList7VMItemPropertyChanged;
            CustomQueryData.VisibleColumn.PropertyChanged += OnUcList7VMItemPropertyChanged;
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, SearchPanelVM, LoginInfo.wUsrSysLang, typeof(GetBookingHeliLstResult));

            //Avoid repeating property change after StartLoadingCustomQueryView
            SearchPanelVM.PropertyChanged -= SPVM_PropertyChanged;
            SearchPanelVM.PropertyChanged += SPVM_PropertyChanged;

            if (SearchPanelVM.ItemList.FirstOrDefault(item => item.IsSelected) != null)
                AddPropertyChangedForColumnCheckBox();

            SortedCustomQueryColumn = CustomQueryData.SortedColumn;
            SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
            SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

            GetFilterResult(SearchPanelVM.ItemList.FirstOrDefault(item => item.IsSelected) == null);
        }

        /// <summary>
        /// Method AddPropertyChangedForColumnCheckBox add handler for all check boxes
        /// </summary>
        private void AddPropertyChangedForColumnCheckBox() {
            try {
                foreach (Option _item in SearchPanelVM.UcList7VM.ItemList.ToList()) {
                    _item.PropertyChanged -= OnUcList7VMItemPropertyChanged;
                    _item.PropertyChanged += OnUcList7VMItemPropertyChanged;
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
                CustomQueryData.StartLoadingCustomQueryView(false, FunctionCd, SearchPanelVM, LoginInfo.wUsrSysLang, typeof(GetBookingHeliLstResult), "", 0, (sender as Option).Key);
                if ((sender as Option).Key != "")
                    AddPropertyChangedForColumnCheckBox();

                SortedCustomQueryColumn = CustomQueryData.SortedColumn;
                SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
                SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

                SearchPanelVM.RefreshLayout();
                this.SetDateCustomQuery();
                Run_Base_Command(CommandLst.SearchCommand);
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        /// <summary>
        /// Event OnUcList7VMItemPropertyChanged will listen to all column check boxes
        /// It will also be useful when initialize the column check boxes list
        /// </summary>
        /// <param name="sender"></param>
        /// <param name="e"></param>
        private void OnUcList7VMItemPropertyChanged(object sender, PropertyChangedEventArgs e) {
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