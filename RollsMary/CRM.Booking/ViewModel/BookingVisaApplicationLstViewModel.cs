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
            __searchPanelVM.Cleanup();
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
            get { return __editGrid ?? (__editGrid = new RelayCommand<object>((param) => EditData(param))); }
        }

        private ICommand __removeBookingVisa;
        public ICommand RemoveBookingVisa {
            get { return __removeBookingVisa ?? (__removeBookingVisa = new RelayCommand<object>((param) => DeleteBookingVisa(param))); }
        }

        private ICommand __sendSMS;
        public ICommand sendSMS {
            get { return __sendSMS ?? (__sendSMS = new RelayCommand<object>((param) => SendSMS(param))); }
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
            }
        }

        private ObservableCollection<SeteVoucherResult> __voucherLstData;
        public ObservableCollection<SeteVoucherResult> VoucherLstData {
            get { return __voucherLstData; }
            set { Set(() => VoucherLstData, ref __voucherLstData, value); }
        }

        //Search Panel Binding
        private SearchPanelViewModel __searchPanelVM;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (__searchPanelVM == null) {
                    __searchPanelVM = new SearchPanelViewModel(this.FunctionCd) {
                        ItemList = new DataList<Option>(),
                        SelectedItem = new Option(),
                        ItemListConfig = true
                    };
                    __searchPanelVM.SearchPanelModel = new List<SearchPanelModel>();
                    __searchPanelVM.ShowShortSearchPanel();
                }

                return __searchPanelVM;
            }
            set { Set(() => SearchPanelVM, ref __searchPanelVM, value); }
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

        #region CONSTRUCTOR
        public BookingVisaApplicationLstViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
        }
        #endregion CONSTRUCTOR

        #region OVERRIDE FUNCTIONS
        public override bool Before_SearchCommand() {
            //SearchStr = __searchPanelVM.GetSearchStr();

            return base.Before_SearchCommand();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.DelCommand, false);

            this.OnLoaded();
        }

        public async void OnLoaded() {
            this.IsBusy = true;

            await this.LoadSearchPanelData();
            this.SetCustomQuery();
            this.SearchPanelVM.ShowShortSearchPanel();

            this.IsBusy = false;

            Run_Base_Command(CommandLst.SearchCommand);
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteData(pParam.bData as GetBookingVisaLstResult);
        }

        public async override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bData = null, bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
            CreatePopup(typeof(BookingVisaApplicationDtlView), "", _param, true, ActionType.INSERT);
            this.IsBusy = true;
            await LoadData();
            this.IsBusy = false;
            base.Run_AddCommand();
        }

        public async override void Run_ResetCommand() {
            __searchPanelVM?.Reset();

            #region Custom Query
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, __searchPanelVM, LoginInfo.wUsrSysLang, typeof(GetBookingVisaLstResult));

            SortedCustomQueryColumn = CustomQueryData.SortedColumn;
            SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
            SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

            GetFilterResult(__searchPanelVM.ItemList.Where(obj => obj.IsSelected).FirstOrDefault() == null);
            #endregion Custom Query

            this.IsBusy = true;
            await LoadData();
            this.IsBusy = false;
            base.Run_ResetCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr = __searchPanelVM.GetSearchStr();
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
        private async void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    this.IsBusy = true;
                    await LoadData();
                    this.IsBusy = false;
                    break;
            }
        }
        #endregion EVENTS

        #region ASYNC CALLS
        public async override void Run_ListViewExportAllCommand(object pListView) {
            try {
                this.IsBusy = true;
                var rp = await Task.Factory.StartNew(() => this.LoadData(1, int.MaxValue));
                var list = this.LoadDataCallback(rp);
                if (list?.Length > 0)
                    ExportToExcel.ExportFromListView<GetBookingVisaLstResult>(pListView as ListView, rp.wLst);
            } catch (Exception e) {
                ShowMessage(DialogType.Error, e.Message);
            } finally {
                this.IsBusy = false;
            }
        }
        #endregion ASYNC CALLS

        #region PRIVATE FUNCTIONS
        private void DeleteBookingVisa(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord });
            }
        }

        private async void EditData(object pRecord) {
            GetBookingVisaLstResult result = pRecord as GetBookingVisaLstResult;
            ModelBase _param = new ModelBase() { bData = result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.BOOKINGCHECKINLST, bRowID = result.wBookingRid };
            CreatePopup(typeof(BookingVisaApplicationDtlView), "", _param, true, _param.bActionType);

            this.IsBusy = true;
            await LoadData();
            this.IsBusy = false;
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
                if (__searchPanelVM.SelectedItem?.Key == "VISAAPPLICATIONBOOKINGLST_CURRENTMONTH") {
                    double _tmpDoubleVal, _tmpDoubleVal2;
                    double.TryParse(((DateTime.UtcNow.Day - 1) * -1).ToString(), out _tmpDoubleVal);
                    DateTime _lastDateOfMonth = new DateTime(DateTime.UtcNow.Year, DateTime.UtcNow.Month, 1).AddMonths(1).AddDays(-1);
                    double.TryParse((_lastDateOfMonth.Day - DateTime.UtcNow.Day).ToString(), out _tmpDoubleVal2);

                    __searchPanelVM.UcDateTimePeriodVM.wFmDate = DateTime.Now.AddDays(_tmpDoubleVal);
                    __searchPanelVM.UcDateTimePeriodVM.wToDate = DateTime.Now.AddDays(_tmpDoubleVal2);
                }
                __refNoKey = __searchPanelVM.wText1;
                __reqDeptCodeKey = __searchPanelVM.UcList2VM.Key;
                __followUpDeptCodeKey = __searchPanelVM.UcList3VM.Key;
                __debitAgentCodeInKey = __searchPanelVM.UcAgentCodeVM.wAgentCodeIn;
                __reqAgentCodeInKey = __searchPanelVM.UcAgentCodeVM2.wAgentCodeIn;
                __travelAgencyRidKey = long.Parse(__searchPanelVM.UcList4VM.Key);
                __placeOfIssueKey = __searchPanelVM.UcList5VM.Key;
                __paymentMethodKey = __searchPanelVM.UcList6VM.Key;

                if (__searchPanelVM.UcDateTimePeriodVM.wFmDate != null)
                    __fromDebitDtKey = __searchPanelVM.UcDateTimePeriodVM.wFmDate.Value.Date;

                if (__searchPanelVM.UcDateTimePeriodVM.wToDate != null)
                    __toDebitDtKey = __searchPanelVM.UcDateTimePeriodVM.wToDate.Value.Date.AddDays(1).AddMilliseconds(-1);

                if (__searchPanelVM.UcDateVM.wDate != null)
                    __applyDtKey = __searchPanelVM.UcDateVM.wDate.Value.Date;

                __searchPanelVM.UcList1VM.ItemList.Where(obj => obj.IsSelected == true).ToList().ForEach(obj => { __debitCounterRidXMLKeys.Add(new MultipleSelection<long>() { SelectionItem = long.Parse(obj.Key) }); });

                foreach (Option _item in __searchPanelVM.UcList7VM.ItemList.Where(obj => obj.IsSelected == true)) {
                    long _id = long.Parse(_item.Key);
                    if (SysInfo.mServiceCounter?.FirstOrDefault(x => x.RowID == _id) != null) {
                        long _selectionItem = long.Parse(SysInfo.mServiceCounter.FirstOrDefault(x => x.RowID == _id).wCollectionPointCd ?? "0");
                        __ticketCollectionCdXMLKeys.Add(new MultipleSelection<long>() { SelectionItem = _selectionItem });
                    }
                }

                __searchPanelVM.UcList9VM.ItemList.Where(obj => obj.IsSelected == true).ToList().ForEach(obj => { __bookingStatusXMLKeys.Add(new MultipleSelection<string>() { SelectionItem = obj.Key }); });

                if (__searchPanelVM.UcList8VM.Key == "Y")
                    __isTicketCollectedKey = "true";
                else if (__searchPanelVM.UcList8VM.Key == "N")
                    __isTicketCollectedKey = "false";
            }
        }

        private async Task LoadData() {
            try {
                var rp = await Task.Factory.StartNew(() => this.LoadData(UcPagerVM.PageNum, UcPagerVM.PageSize));
                var list = this.LoadDataCallback(rp);
                if (list?.Length > 0) {
                    BookingVisaData = new ObservableCollection<GetBookingVisaLstResult>(rp.wLst);
                    __UcPagerVM.RecordCount = BookingVisaData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;

                    SearchPanelVM.ShowShortSearchPanel();
                } else {
                    BookingVisaData?.Clear();
                    __UcPagerVM.RecordCount = 0;
                }

            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private GetBookingVisaLstRp LoadData(int pageNum, int pageSize) {
            var request = new GetBookingVisaLstRt() {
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
                bLangCd = LoginInfo.wUsrSysLang,
                pBookingRid = 0,
                bPageNum = pageNum,
                bPageSize = pageSize,
                bIp = LoginInfo.wCurrentIp,
                pFromDebitDate = __fromDebitDtKey?.ToString(ConstantString.STR_DATETIME),
                pToDebitDate = __toDebitDtKey?.ToString(ConstantString.STR_DATETIME),
                pApplyDate = __applyDtKey?.ToString(ConstantString.STR_DATETIME),
            };

            return __repository.GetBookingVisaLst(request);
        }
        private GetBookingVisaLstResult[] LoadDataCallback(GetBookingVisaLstRp rp) {
            GetBookingVisaLstResult[] list = null;
            if (rp.msg == "OK") {
                if (rp.wLst?.Length > 0) {
                    list = rp.wLst;
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + rp.msg);
            }
            return list;
        }
        private async Task LoadSearchPanelData() {
            try {
                //先Get完數據再統一Update UI Binding Property
                DataList<Option> _serviceCounterLst = null;
                DataList<Option> _departmentLst = null;
                DataList<Option> _travelAgencyLst = null;
                DataList<Option> _placeOfIssueLst = null;
                DataList<Option> _paymentMethodLst = null;
                DataList<Option> _ticketCollectionCdLst = null;
                DataList<Option> _isTicketCollectedLst = null;
                ObservableCollection<Option> _statusLst = null;

                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                        () => _serviceCounterLst = this.LoadServiceCounter(),
                        () => _departmentLst = this.LoadDepartment(),
                        () => _travelAgencyLst = this.LoadTravelAgency(),
                        () => _placeOfIssueLst = this.LoadPlaceOfIssue(),
                        () => _paymentMethodLst = this.LoadPaymentMethod(),
                        () => _ticketCollectionCdLst = this.LoadTicketCollectionCd(),
                        () => _isTicketCollectedLst = this.LoadIsTicketCollected(),
                        () => _statusLst = this.LoadStatus());
                });

                ServiceCounterLst = _serviceCounterLst;
                ReqDeptCodeLst = _departmentLst;
                FollowUpDeptCodeLst = _departmentLst;
                TravelAgencyLst = _travelAgencyLst;
                PlaceOfIssueLst = _placeOfIssueLst;
                PaymentMethodLst = _paymentMethodLst;
                TicketCollectionCdLst = _ticketCollectionCdLst;
                IsTicketCollectedLst = _isTicketCollectedLst;
                StatusLst = _statusLst;

                this.SearchPanelVM = this.SetSearchPanelVM();
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private DataList<Option> LoadDepartment() {
            var _departmentLst = new DataList<Option> { new Option { Title = string.Empty, Key = string.Empty } };
            if (DepartmentLst.OptionsForRealDept?.Count > 0) {
                foreach (var _result in DepartmentLst.OptionsForRealDept)
                    _departmentLst.Add(new Option { Title = _result.Key.Trim() + " - " + _result.Title.Trim(), Key = _result.Key.ToString() });
            }

            return _departmentLst;
        }

        private DataList<Option> LoadIsTicketCollected() {
            var _isTicketCollectedLst = new DataList<Option>() { new Option { Title = string.Empty, Key = null } };
            if (CRMYesNoOptionLst.Options?.Count > 0) {
                foreach (var item in CRMYesNoOptionLst.Options)
                    _isTicketCollectedLst.Add(item);
            }

            return _isTicketCollectedLst;
        }

        private DataList<Option> LoadPaymentMethod() {
            return new DataList<Option>(Helper.Utils.GetLookupList("PAYMENT_TYPE", true));
        }

        private DataList<Option> LoadPlaceOfIssue() {
            return new DataList<Option>(Helper.Utils.GetLookupList("ID_ISSUE_PLACE", true));
        }

        private DataList<Option> LoadServiceCounter() {
            var _serviceCounterLst = new DataList<Option>();
            if (SysInfo.mServiceCounter?.Count > 0) {
                foreach (var item in SysInfo.mServiceCounter)
                    _serviceCounterLst.Add(new Option { Title = item.wCode + " - " + item.wName, Key = item.RowID.ToString() });
            }

            return _serviceCounterLst;
        }

        private ObservableCollection<Option> LoadStatus() {
            return Helper.Utils.GetLookupList("FERRY_STATUS", false);
        }

        private DataList<Option> LoadTicketCollectionCd() {
            var _rt = new GetTicketCollectionPointRt() {
                pBookingType = "FERRY",
                pStatus = 'A',
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };
            var _rp = __repository.GetTicketCollectionPoint(_rt);
            var _ticketCollectionCdLst = new DataList<Option>();
            //Note : Pls note that Key is Service Counter Rid but not Ticket Collection Point Rid so that conversion of default value in custom query can be performed with LoginInfo.wServiceCounterRid wCollectionPointCd
            if (_rp.msg == "OK" && _rp.wLst?.Length > 0) {
                foreach (var item in _rp.wLst.Where(item => SysInfo.mServiceCounter?.FirstOrDefault(x => x.wCollectionPointCd == item.RowID.ToString()) != null)) {
                    string _key = SysInfo.mServiceCounter.FirstOrDefault(x => x.wCollectionPointCd == item.RowID.ToString()).RowID.ToString();
                    _ticketCollectionCdLst.Add(new Option { Title = item.wCode + " - " + item.wName, Key = _key });
                }
            }

            return _ticketCollectionCdLst;
        }

        private DataList<Option> LoadTravelAgency() {
            var _rp = __repository.GetTravelAgencyList(new GetTravelAgencyListRt() {
                pStatus = 'A',
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            });
            var _travelAgencyLst = new DataList<Option>() { new Option { Title = string.Empty, Key = "0" } };
            if (_rp.msg == "OK" && _rp.wLst?.Length > 0) {
                foreach (var item in _rp.wLst)
                    _travelAgencyLst.Add(new Option { Title = item.wCode + " - " + item.wName, Key = item.RowID.ToString() });
            }

            return _travelAgencyLst;
        }
        private SearchPanelViewModel SetSearchPanelVM() {
            var _searchPanelVM = new SearchPanelViewModel(this.FunctionCd) {
                ItemList = new DataList<Option>(),
                SelectedItem = new Option(),
                ItemListConfig = true
            };
            _searchPanelVM.SearchPanelModel = new List<SearchPanelModel>();
            _searchPanelVM.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pRefNo",
                    pControl = SearchControl.Text1,
                    pSeq = 1,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pText_Text = Lang.txtQueryRefNo
                });

            _searchPanelVM.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pFromDebitDt",
                    pControl = SearchControl.DateTimePeriod,
                    pSeq = 2,
                    pVisibility = true,
                    pDatePeriod_txtDatePeriod = Lang.txtDebitDate,
                    pDatePeriod_IsShowDateShift = false,
                    pDatePeriod_IsShowTime = false
                });

            _searchPanelVM.SearchPanelModel.Add(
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

            _searchPanelVM.SearchPanelModel.Add(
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

            _searchPanelVM.SearchPanelModel.Add(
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

            _searchPanelVM.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pDebitAgentCodeIn",
                    pControl = SearchControl.AgentCode,
                    pSeq = 6,
                    pVisibility = true,
                    pAgentCode_Text = Lang.txtQueryAgentCode_Display
                });

            _searchPanelVM.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pReqAgentCodeIn",
                    pControl = SearchControl.AgentCode2,
                    pSeq = 7,
                    pVisibility = true,
                    pAgentCode_Text = Lang.txtQueryReqAgentCode_Display
                });

            _searchPanelVM.SearchPanelModel.Add(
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

            _searchPanelVM.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pApplyDt",
                    pControl = SearchControl.Date,
                    pSeq = 9,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pDate_DateText = Lang.txtQueryApplyDt,
                    pDateIsShowDate = true
                });

            _searchPanelVM.SearchPanelModel.Add(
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

            _searchPanelVM.SearchPanelModel.Add(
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

            _searchPanelVM.SearchPanelModel.Add(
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

            _searchPanelVM.SearchPanelModel.Add(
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

            _searchPanelVM.SearchPanelModel.Add(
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
            _searchPanelVM.SearchPanelModel.Add(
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

            _searchPanelVM.UcAgentCodeVM.IsPopup = false;
            _searchPanelVM.UcAgentCodeVM.IsShowAgentRemark = false;

            _searchPanelVM.UcAgentCodeVM2.IsPopup = false;
            _searchPanelVM.UcAgentCodeVM2.IsShowAgentRemark = false;
            _searchPanelVM.ShowShortSearchPanel();

            return _searchPanelVM;
        }
        #region Custom Query
        private void SetCustomQuery() {
            CustomQueryData.VisibleColumn = new Option();
            CustomQueryData.VisibleColumn.PropertyChanged -= OnUcList10VMItemPropertyChanged;
            CustomQueryData.VisibleColumn.PropertyChanged += OnUcList10VMItemPropertyChanged;
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, __searchPanelVM, LoginInfo.wUsrSysLang, typeof(GetBookingVisaLstResult));

            //Avoid repeating property change after StartLoadingCustomQueryView
            __searchPanelVM.PropertyChanged -= SPVM_PropertyChanged;
            __searchPanelVM.PropertyChanged += SPVM_PropertyChanged;

            if (__searchPanelVM.ItemList.Where(obj => obj.IsSelected).FirstOrDefault() != null)
                AddPropertyChangedForColumnCheckBox();

            SortedCustomQueryColumn = CustomQueryData.SortedColumn;
            SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
            SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

            GetFilterResult(__searchPanelVM.ItemList.Where(obj => obj.IsSelected).FirstOrDefault() == null);
        }
        /// <summary>
        /// Method AddPropertyChangedForColumnCheckBox add handler for all check boxes
        /// </summary>
        private void AddPropertyChangedForColumnCheckBox() {
            try {
                foreach (Option _item in __searchPanelVM.UcList10VM.ItemList.ToList()) {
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
                CustomQueryData.StartLoadingCustomQueryView(false, FunctionCd, __searchPanelVM, LoginInfo.wUsrSysLang, typeof(GetBookingVisaLstResult), "", 0, (sender as Option).Key);
                if ((sender as Option).Key != "")
                    AddPropertyChangedForColumnCheckBox();

                SortedCustomQueryColumn = CustomQueryData.SortedColumn;
                SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
                SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

                GetFilterResult(false);
                __UcPagerVM.PageNum = 1;
                //LoadData(); This command is run inside __UcPagerVM Property Changed.
                __searchPanelVM.RefreshLayout();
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
            GeteVoucherRp _eVoucherLst = __repository.GeteVoucher(new GeteVoucherRt() { pwBookingRid = pBookingRid, bIp = LoginInfo.wCurrentIp });
            if (_eVoucherLst.wRecordCount > 0) {
                LoadVocherLst(_eVoucherLst.wLst.ToList());
            } else {
                VoucherLstData = new ObservableCollection<SeteVoucherResult>();
            }
        }

        private async void OnDeleteData(GetBookingVisaLstResult pRecord) {
            IsBusy = true;
            try {
                GetBookingVisaLstResult result = pRecord;
                ActionBookingVisaRt _rt = new ActionBookingVisaRt();
                ActionBookingVisaDtlResultData = new ActionBookingVisaRt() { bIp = LoginInfo.wCurrentIp };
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
                _rt.bIp = LoginInfo.wCurrentIp;

                ActionBookingVisaRp _rp = __repository.ActionBookingVisaListResult(_rt, result.wBookingRid, ActionType.DELETE);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Visa Application  Delete", ex.Message));
            }

            await this.LoadData();
            this.IsBusy = false;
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
            if (SysInfo.mCRMDBLookup?.Count > 0) {
                foreach (mCRMLookupModel item in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "BOOKING_CATEGORY")) {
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
                ActionBookingVisaDtlResultData.pBookingVisaResult.wUpdDt = RollsMary.Share.Utils.Now;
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