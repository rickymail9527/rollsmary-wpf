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

            SearchPanelVM?.Cleanup();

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
            set { Set(() => SearchPanelVM, ref __searchPanelVM, value); }
        }

        private UcPagerViewModel __ucPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (__ucPagerVM == null) {
                    __ucPagerVM = new UcPagerViewModel {
                        PageSize = 100,
                        PageNum = 1
                    };
                    __ucPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return __ucPagerVM;
            }
        }

        private ActionBookingFerryRt __actionBookingFerryResultData;
        public ActionBookingFerryRt ActionBookingFerryResultData {
            get { return __actionBookingFerryResultData; }
            set { Set(() => ActionBookingFerryResultData, ref __actionBookingFerryResultData, value); }
        }

        private DataList<Option> __classCdLst;
        public DataList<Option> ClassCdLst {
            get { return __classCdLst; }
            set { Set(() => ClassCdLst, ref __classCdLst, value); }
        }

        private DataList<Option> __followUpDeptCodeLst;
        public DataList<Option> FollowUpDeptCodeLst {
            get { return __followUpDeptCodeLst; }
            set { Set(() => FollowUpDeptCodeLst, ref __followUpDeptCodeLst, value); }
        }

        private DataList<Option> __isTicketCollectedLst;
        public DataList<Option> IsTicketCollectedLst {
            get { return __isTicketCollectedLst; }
            set { Set(() => IsTicketCollectedLst, ref __isTicketCollectedLst, value); }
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

        private DataList<Option> __ticketTypeLst;
        public DataList<Option> TicketTypeLst {
            get { return __ticketTypeLst; }
            set { Set(() => TicketTypeLst, ref __ticketTypeLst, value); }
        }

        private DataList<Option> __ticketCollectionCdLst;
        public DataList<Option> TicketCollectionCdLst {
            get { return __ticketCollectionCdLst; }
            set { Set(() => TicketCollectionCdLst, ref __ticketCollectionCdLst, value); }
        }

        private DataList<Option> __travelAgencyLst;
        public DataList<Option> TravelAgencyLst {
            get { return __travelAgencyLst; }
            set { Set(() => TravelAgencyLst, ref __travelAgencyLst, value); }
        }

        private DataList<Option> __waivedLst;
        public DataList<Option> WaivedLst {
            get { return __waivedLst; }
            set { Set(() => WaivedLst, ref __waivedLst, value); }
        }

        private ObservableCollection<GetBookingFerryLstResult> __bookingFerryData;
        public ObservableCollection<GetBookingFerryLstResult> BookingFerryData {
            get { return __bookingFerryData; }
            set { Set(() => BookingFerryData, ref __bookingFerryData, value); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return __statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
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

        // Custom Query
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

        private string __sortedCustomQueryColumn = "";
        public string SortedCustomQueryColumn {
            get { return __sortedCustomQueryColumn; }
            set { Set(() => SortedCustomQueryColumn, ref __sortedCustomQueryColumn, value); }
        }

        private string __sortedCustomQueryColumnName = "";
        public string SortedCustomQueryColumnName {
            get { return __sortedCustomQueryColumnName; }
            set { Set(() => SortedCustomQueryColumnName, ref __sortedCustomQueryColumnName, value); }
        }
        #endregion PROPERTY

        #region ICOMMAND
        private ICommand __editBookingFerry;
        public ICommand editBookingFerry {
            get { return __editBookingFerry ?? (__editBookingFerry = new RelayCommand<object>((param) => EditBookingFerry(param))); }
        }

        private ICommand __editGrid;
        public ICommand editGrid {
            get { return __editGrid ?? (__editGrid = new RelayCommand<object>((param) => EditData(param))); }
        }

        private ICommand __removeBookingFerry;
        public ICommand removeBookingFerry {
            get { return __removeBookingFerry ?? (__removeBookingFerry = new RelayCommand<object>((param) => RemoveBookingFerry(param))); }
        }

        private ICommand __sendSMS;
        public ICommand sendSMS {
            get { return __sendSMS ?? (__sendSMS = new RelayCommand<object>((param) => SendSMS(param))); }
        }
        #endregion

        #region CONSTRUCTOR
        public BookingFerryLstViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
        }
        #endregion CONSTRUCTOR

        #region OVERRIDE FUNCTIONS
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.BOOKINGFERRYLST;
            ModuleTitle = "BOOKINGFERRYLST";
            TitleName = Lang.typeBOOKINGFERRYLST_Core;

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
            this.SearchPanelVM.ShowShortSearchPanel();

            this.IsBusy = false;

            Run_Base_Command(CommandLst.SearchCommand);
        }

        public async override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bData = BookingFerryData, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.BOOKINGFERRYDTL };
            CreatePopup(typeof(BookingFerryDtlView), "", _param, true, ActionType.UPDATE);
            this.IsBusy = true;
            await this.LoadData();
            this.IsBusy = false;
        }

        public async override void Run_ResetCommand() {
            SearchPanelVM.Reset();

            #region Custom Query
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, SearchPanelVM, LoginInfo.wUsrSysLang, typeof(GetBookingFerryLstResult));

            SortedCustomQueryColumn = CustomQueryData.SortedColumn;
            SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
            SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

            GetFilterResult(SearchPanelVM.ItemList.Where(obj => obj.IsSelected).FirstOrDefault() == null);
            #endregion Custom Query

            if (string.IsNullOrWhiteSpace(SearchPanelVM.SelectedItem?.Key)) {
                this.IsBusy = true;
                await this.LoadData();
                this.IsBusy = false;
            }
        }

        public override void Run_SearchCommand() {
            SearchStr = SearchPanelVM.GetSearchStr();
            GetFilterResult(false);
            UcPagerVM.PageNum = 1;
            //LoadData(); This command is run inside UcPagerVM Property Changed.
            base.Run_SearchCommand();
        }

        public async override void Run_ListViewExportAllCommand(object pListView) {
            try {
                this.IsBusy = true;

                var _rp = await Task.Factory.StartNew(() => this.LoadData(1, int.MaxValue));
                var list = this.LoadDataCallback(_rp);
                if (list?.Length > 0) {
                    ExportToExcel.ExportFromListView<GetBookingFerryLstResult>(pListView as ListView, list);
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            } finally {
                this.IsBusy = false;
            }
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteData(pParam.bData as GetBookingFerryLstResult);
        }
        #endregion OVERRIDE FUNCTIONS

        #region PRIVATE FUNCTIONS

        #region Custom Query
        private void SetCustomQuery() {
            CustomQueryData.VisibleColumn = new Option();
            CustomQueryData.VisibleColumn.PropertyChanged -= OnUcList12VMItemPropertyChanged;
            CustomQueryData.VisibleColumn.PropertyChanged += OnUcList12VMItemPropertyChanged;
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, SearchPanelVM, LoginInfo.wUsrSysLang, typeof(GetBookingFerryLstResult));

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
                foreach (Option _item in SearchPanelVM.UcList12VM.ItemList.ToList()) {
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
                CustomQueryData.StartLoadingCustomQueryView(false, FunctionCd, SearchPanelVM, LoginInfo.wUsrSysLang, typeof(GetBookingFerryLstResult), "", 0, (sender as Option).Key);
                if ((sender as Option).Key != "")
                    AddPropertyChangedForColumnCheckBox();

                SortedCustomQueryColumn = CustomQueryData.SortedColumn;
                SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
                SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

                GetFilterResult(false);
                UcPagerVM.PageNum = 1;
                //LoadData(); This command is run inside UcPagerVM Property Changed.
                SearchPanelVM.RefreshLayout();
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
        #endregion

        private async void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    this.IsBusy = true;
                    await this.LoadData();
                    this.IsBusy = false;
                    break;
            }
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
                __classCdKey = SearchPanelVM.UcList7VM.Key;
                __debitAgentCodeInKey = SearchPanelVM.UcAgentCodeVM2.wAgentCodeIn;
                __followUpDeptCodeKey = SearchPanelVM.UcList4VM.Key;
                __orderNoKey = SearchPanelVM.wText2;
                __refNoKey = SearchPanelVM.wText1;
                __reqAgentCodeInKey = SearchPanelVM.UcAgentCodeVM.wAgentCodeIn;
                __reqDeptCodeKey = SearchPanelVM.UcList3VM.Key;
                __routeRidKey = long.Parse(SearchPanelVM.UcList1VM.Key ?? "0");
                __travelAgencyRidKey = long.Parse(SearchPanelVM.UcList5VM.Key);
                __waivedKey = char.Parse(SearchPanelVM.UcList10VM.Key);

                if (SearchPanelVM.UcDateTimePeriodVM.wFmDate != null)
                    __fromDebitDtKey = SearchPanelVM.UcDateTimePeriodVM.wFmDate.Value.Date;

                if (SearchPanelVM.UcDateTimePeriodVM.wToDate != null)
                    __toDebitDtKey = SearchPanelVM.UcDateTimePeriodVM.wToDate.Value.Date.AddDays(1).AddMilliseconds(-1);

                if (SearchPanelVM.UcDateTimePeriod2VM.wFmDate != null)
                    __fromDepartureDtKey = SearchPanelVM.UcDateTimePeriod2VM.wFmDate.Value.Date;

                if (SearchPanelVM.UcDateTimePeriod2VM.wToDate != null)
                    __toDepartureDtKey = SearchPanelVM.UcDateTimePeriod2VM.wToDate.Value.Date.AddDays(1).AddMilliseconds(-1);

                if (SearchPanelVM.UcDateVM.wDate != null)
                    __debitDtKey = SearchPanelVM.UcDateVM.wDate.Value.Date;

                SearchPanelVM.UcList2VM.ItemList.Where(obj => obj.IsSelected == true).ToList().ForEach(obj => { __debitCounterRidXMLKeys.Add(new MultipleSelection<long>() { SelectionItem = long.Parse(obj.Key) }); });

                foreach (Option _item in SearchPanelVM.UcList8VM.ItemList.Where(obj => obj.IsSelected == true)) {
                    long _id = long.Parse(_item.Key);
                    if (SysInfo.mServiceCounter != null && SysInfo.mServiceCounter.Count > 0 && SysInfo.mServiceCounter.Where(obj => obj.RowID == _id) != null) {
                        long _selectionItem = long.Parse(SysInfo.mServiceCounter.Where(obj => obj.RowID == _id).Select(obj => obj.wCollectionPointCd).FirstOrDefault() ?? "0");
                        __ticketCollectionCdXMLKeys.Add(new MultipleSelection<long>() { SelectionItem = _selectionItem });
                    }
                }

                SearchPanelVM.UcList6VM.ItemList.Where(obj => obj.IsSelected == true).Foreach(obj => { __ticketTypeXMLKeys.Add(new MultipleSelection<string>() { SelectionItem = obj.Key }); });

                SearchPanelVM.UcList11VM.ItemList.Where(obj => obj.IsSelected == true).Foreach(obj => { __bookingStatusXMLKeys.Add(new MultipleSelection<string>() { SelectionItem = obj.Key }); });

                if (SearchPanelVM.UcList9VM.Key == "Y")
                    __isTicketCollectedKey = "true";
                else if (SearchPanelVM.UcList9VM.Key == "N")
                    __isTicketCollectedKey = "false";
            }
        }

        private async void EditData(object pRecord) {
            GetBookingFerryLstResult _rec = pRecord as GetBookingFerryLstResult;
            ModelBase _param = new ModelBase() { bData = _rec, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.BOOKINGFERRYLST, bRowID = _rec.wBookingRid };
            CreatePopup(typeof(BookingFerryDtlView), "", _param, true, _param.bActionType);

            this.IsBusy = true;
            await this.LoadData();
            this.IsBusy = false;
        }

        private void EditBookingFerry(object pRecord) {
            GetBookingFerryLstResult result = pRecord as GetBookingFerryLstResult;
            ModelBase _param = new ModelBase() { bRowID = result.wBookingRid, bData = result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.BOOKINGFERRYLST };

            CreatePopup(typeof(BookingFerryLstView), "", _param, true, ActionType.UPDATE);
        }

        private void RemoveBookingFerry(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord });
            }
        }

        private async void OnDeleteData(GetBookingFerryLstResult pRecord) {
            try {
                this.IsBusy = true;
                VoucherLstData = new ObservableCollection<SeteVoucherResult>();

                GetBookingFerryLstResult result = pRecord;
                GetAllotmentTicketRp _allotmentRp = null;
                GeteVoucherRp _voucherRp = null;
                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                        () => _allotmentRp = this.LoadAllotment(result),
                        () => _voucherRp = this.LoadVoucher(result.wBookingRid));
                });

                LoadAllotmentCallback(_allotmentRp);
                LoadVoucherCallback(_voucherRp);

                ActionBookingFerryResultData = new ActionBookingFerryRt();
                ActionBookingFerryResultData.pBookingFerryResult = new GetBookingFerryResult();
                SetFerryBookingDetails(result);
                SetBookingFerryActivityLogForDelete(result);
                ActionBookingFerryResultData.pEVoucherResult = VoucherLstData?.ToArray();
                ActionBookingFerryResultData.pAllotmentTicketResult = TicketAllotmentLstData?.ToArray();

                var _rt = ActionBookingFerryResultData;
                _rt.bActionType = 'D';
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bNonceToken = __nonceGuid;
                _rt.bIp = LoginInfo.wCurrentIp;

                var _rp = await Task.Factory.StartNew(() => __repository.ActionBookingFerry(_rt, ActionType.DELETE));
                if (_rp.msg != "OK") {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Ferry Delete", ParamIn.bActionType.ToString(), _rp.msg));
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Booking Ferry Delete", e.Message));
            } finally {
                await this.LoadData();

                IsBusy = false;
            }
        }

        private GeteVoucherRp LoadVoucher(long pBookingRid) {
            var _rt = new GeteVoucherRt() {
                pwBookingRid = pBookingRid,
                bIp = LoginInfo.wCurrentIp
            };

            return __repository.GeteVoucher(_rt);
        }

        private void LoadVoucherCallback(GeteVoucherRp _rp) {
            VoucherLstData = new ObservableCollection<SeteVoucherResult>();
            if (_rp?.wLst?.Length > 0) {
                VoucherLstData.AddRange(_rp.wLst.Select(item => new SeteVoucherResult {
                    RowID = item.RowID,
                    wBookingRid = item.wBookingRid,
                    wVoucherRid = item.wVoucherRid,
                    wStatus = "T",
                    wUpdBy = item.wUpdBy
                }));
            }
        }

        private GetAllotmentTicketRp LoadAllotment(GetBookingFerryLstResult pResult) {
            var _rt = new GetAllotmentTicketRt() {
                pwBookingRid = pResult.wBookingRid,
                pwLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return __repository.GetAllotmentTicket(_rt);
        }

        private void LoadAllotmentCallback(GetAllotmentTicketRp _rp) {
            TicketAllotmentLstData = new ObservableCollection<SetAllotmentTicketResult>();
            if (_rp?.wLst?.Length > 0) {
                TicketAllotmentLstData.AddRange(_rp.wLst.Select(item => new SetAllotmentTicketResult {
                    RowID = item.RowID,
                    wBookingRid = item.wBookingRid,
                    wTicketStatus = "N",
                    wUpdDt = item.wUpdDt,
                    wUpdBy = base.UpdateUserRid ?? 0
                }));
            }
        }

        private void SetBookingFerryActivityLogForDelete(GetBookingFerryLstResult pResult) {
            if (pResult != null) {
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
                ActionBookingFerryResultData.pBookingFerryResult.wUpdBy = base.UpdateUserRid ?? 0;
                ActionBookingFerryResultData.pBookingFerryResult.wBookingRid = pResult.wBookingRid;

                ActionBookingFerryResultData.pBookingResult = new SetBookingResult();
                ActionBookingFerryResultData.pBookingResult.RowID = pResult.wBookingRid;
                ActionBookingFerryResultData.pBookingResult.wCancelBy = base.UpdateUserRid ?? 0;
                ActionBookingFerryResultData.pBookingResult.wUpdBy = base.UpdateUserRid ?? 0;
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

        private async Task LoadSearchPanelData() {
            try {
                DataList<Option> _waivedLst = null;
                DataList<Option> _isTicketCollectedLst = null;
                DataList<Option> _classCdLst = null;
                DataList<Option> _departmentLst = null;
                DataList<Option> _routeLst = null;
                DataList<Option> _serviceCounterLst = null;
                DataList<Option> _ticketCollectionCdLst = null;
                DataList<Option> _ticketTypeLst = null;
                DataList<Option> _travelAgencyLst = null;
                ObservableCollection<Option> _statusLst = null;

                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                        () => _waivedLst = this.LoadWaived(),
                        () => _isTicketCollectedLst = this.LoadIsTicketCollected(),
                        () => _classCdLst = this.LoadClassCd(),
                        () => _departmentLst = this.LoadDepartment(),
                        () => _routeLst = this.LoadRoute(),
                        () => _serviceCounterLst = this.LoadServiceCounter(),
                        () => _statusLst = this.LoadStatus(),
                        () => _ticketCollectionCdLst = this.LoadTicketCollectionCd(),
                        () => _ticketTypeLst = this.LoadTicketType(),
                        () => _travelAgencyLst = this.LoadTravelAgency());
                });

                WaivedLst = _waivedLst;
                IsTicketCollectedLst = _isTicketCollectedLst;
                ClassCdLst = _classCdLst;
                ReqDeptCodeLst = _departmentLst;
                FollowUpDeptCodeLst = _departmentLst;
                RouteLst = _routeLst;
                ServiceCounterLst = _serviceCounterLst;
                StatusLst = _statusLst;
                TicketCollectionCdLst = _ticketCollectionCdLst;
                TicketTypeLst = _ticketTypeLst;
                TravelAgencyLst = _travelAgencyLst;

                this.SearchPanelVM = this.GetSearchPanelViewModel();
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private DataList<Option> LoadIsTicketCollected() {
            var _isTicketCollectedLst = new DataList<Option> { new Option { Title = string.Empty, Key = null } };

            if (CRMYesNoOptionLst.Options?.Count > 0)
                _isTicketCollectedLst.AddRange(CRMYesNoOptionLst.Options);

            return _isTicketCollectedLst;
        }

        // 是否申請豁免
        private DataList<Option> LoadWaived() {
            var _waivedLst = new DataList<Option> { new Option { Title = string.Empty, Key = " " } };

            if (CRMYesNoOptionLst.Options?.Count > 0)
                _waivedLst.AddRange(CRMYesNoOptionLst.Options);

            return _waivedLst;
        }

        private DataList<Option> LoadClassCd() {
            return new DataList<Option>(Helper.Utils.GetLookupList(CRMConstant.FerryClass, true));
        }

        private DataList<Option> LoadDepartment() {
            var _departmentLst = new DataList<Option> { new Option { Title = string.Empty, Key = string.Empty } };

            if (DepartmentLst.OptionsForRealDept?.Count > 0)
                _departmentLst.AddRange(DepartmentLst.OptionsForRealDept.Select(item => new Option { Title = item.Key.Trim() + " - " + item.Title.Trim(), Key = item.Key.ToString() }));

            return _departmentLst;
        }

        private DataList<Option> LoadRoute() {
            var _routeLst = new DataList<Option> { new Option { Title = string.Empty, Key = "0" } };

            var _rt = new GetRouteRt {
                bPageSize = int.MaxValue,
                pwLangCd = LoginInfo.wUsrSysLang,
                pwStatus = "A",
                pwVehicle = "FERRY",
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = __repository.GetRoute(_rt);
            if (_rp.msg == "OK" && _rp.wLst?.Length > 0)
                _routeLst.AddRange(_rp.wLst.Select(item => new Option { Title = item.wRouteFromCode + (item.wIsTwoWay == 'Y' ? "<->" : "->") + item.wRouteToCode + ", " + item.wRouteFrom + (item.wIsTwoWay == 'Y' ? "<->" : "->") + item.wRouteTo, Key = item.RowID.ToString() }));

            return _routeLst;
        }

        private DataList<Option> LoadServiceCounter() {
            var _serviceCounterLst = new DataList<Option>();

            if (SysInfo.mServiceCounter?.Count > 0)
                _serviceCounterLst.AddRange(SysInfo.mServiceCounter.Select(item => new Option { Title = item.wCode + " - " + item.wName, Key = item.RowID.ToString() }));

            return _serviceCounterLst;
        }

        private ObservableCollection<Option> LoadStatus() {
            return Helper.Utils.GetLookupList("FERRY_STATUS", false);
        }

        private DataList<Option> LoadTicketCollectionCd() {
            var _ticketCollectionCdLst = new DataList<Option>();

            var _rt = new GetTicketCollectionPointRt() {
                pStatus = 'A',
                bLangCd = LoginInfo.wUsrSysLang,
                pBookingType = "FERRY",
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = __repository.GetTicketCollectionPoint(_rt);
            //Note : Pls note that Key is Service Counter Rid but not Ticket Collection Point Rid so that conversion of default value in custom query can be performed with LoginInfo.wServiceCounterRid
            if (_rp.msg == "OK" && _rp.wLst?.Length > 0) {
                if (SysInfo.mServiceCounter?.Count > 0) {
                    foreach (var item in _rp.wLst.Where(item => SysInfo.mServiceCounter.Any(obj => obj.wCollectionPointCd == item.RowID.ToString()))) {
                        string _key = SysInfo.mServiceCounter.FirstOrDefault(obj => obj.wCollectionPointCd == item.RowID.ToString()).RowID.ToString();
                        _ticketCollectionCdLst.Add(new Option { Title = item.wCode + " - " + item.wName, Key = _key });
                    }
                }
            }

            return _ticketCollectionCdLst;
        }

        private DataList<Option> LoadTicketType() {
            return new DataList<Option>(Helper.Utils.GetLookupList(CRMConstant.FerryTicketType, false));
        }

        private DataList<Option> LoadTravelAgency() {
            var _travelAgencyLst = new DataList<Option> { new Option { Title = string.Empty, Key = "0" } };

            var _rt = new GetTravelAgencyListRt() {
                pStatus = 'A',
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = __repository.GetTravelAgencyList(_rt);

            if (_rp.msg == "OK" && _rp.wLst?.Length > 0)
                _travelAgencyLst.AddRange(_rp.wLst.Select(item => new Option { Title = item.wCode + " - " + item.wName, Key = item.RowID.ToString() }));

            return _travelAgencyLst;
        }

        private async Task LoadData() {
            try {
                var _rp = await Task.Factory.StartNew(() => this.LoadData(UcPagerVM.PageNum, UcPagerVM.PageSize));
                var list = this.LoadDataCallback(_rp);
                if (list?.Length > 0) {
                    BookingFerryData = new ObservableCollection<GetBookingFerryLstResult>(list);
                    UcPagerVM.RecordCount = list.FirstOrDefault()?.wRecordCount ?? 0;

                    SearchPanelVM.ShowShortSearchPanel();
                } else {
                    BookingFerryData?.Clear();
                    UcPagerVM.RecordCount = 0;
                }

            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private GetBookingFerryLstRp LoadData(int pageNum, int pageSize) {
            var _rt = new GetBookingFerryRt() {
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

            return __repository.GetBookingFerryLst(_rt);
        }

        private GetBookingFerryLstResult[] LoadDataCallback(GetBookingFerryLstRp _rp) {
            GetBookingFerryLstResult[] list = null;

            if (_rp.msg == "OK") {
                if (_rp.wLst?.Length > 0) {
                    list = _rp.wLst;

                    string _sort = UcPagerVM.SortParam ?? "";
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
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }

            return list;
        }

        private SearchPanelViewModel GetSearchPanelViewModel() {
            var _spvm = new SearchPanelViewModel(this.FunctionCd) {
                ItemList = new DataList<Option>(),
                SelectedItem = new Option(),
                SearchPanelModel = new List<SearchPanelModel>(),
                ItemListConfig = true,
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
                    pName = "pFromDebitDt",
                    pControl = SearchControl.DateTimePeriod,
                    pSeq = 2,
                    pVisibility = true,
                    pDatePeriod_txtDatePeriod = Lang.txtDebitDate,
                    pDatePeriod_IsShowDateShift = false,
                    pDatePeriod_IsShowTime = false
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pFromDepartureDt",
                    pControl = SearchControl.DateTimePeriod2,
                    pSeq = 3,
                    pVisibility = true,
                    pDatePeriod_txtDatePeriod = Lang.txtQueryDepartDt,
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
                    pName = "pTravelAgencyRid",
                    pControl = SearchControl.UcList5,
                    pSeq = 12,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = TravelAgencyLst.ToList(),
                    pUcList_ItemListName = Lang.txtQueryTravelAgencyRidByName,
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pTicketTypeXML",
                    pControl = SearchControl.UcList6,
                    pSeq = 13,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = TicketTypeLst.ToList(),
                    pUcList_ItemListName = Lang.txtQueryTicketType,
                    pUcList_SelectionMode = SelectionMode.Multiple,
                    pUcList_ShowType = UcListShowType.ListBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pClassCd",
                    pControl = SearchControl.UcList7,
                    pSeq = 14,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = ClassCdLst.ToList(),
                    pUcList_ItemListName = Lang.txtQueryClassCd,
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pTicketCollectionCdXML",
                    pControl = SearchControl.UcList8,
                    pSeq = 15,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = TicketCollectionCdLst.ToList(),
                    pUcList_ItemListName = Lang.txtQueryTicCollPointByName,
                    pUcList_SelectionMode = SelectionMode.Multiple,
                    pUcList_ShowType = UcListShowType.ListBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pIsTicketCollected",
                    pControl = SearchControl.UcList9,
                    pSeq = 16,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = IsTicketCollectedLst.ToList(),
                    pUcList_ItemListName = Lang.txtQueryIsCollected,
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pWaived",
                    pControl = SearchControl.UcList10,
                    pSeq = 17,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = WaivedLst.ToList(),
                    pUcList_ItemListName = Lang.txtQueryWaived,
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pBookingStatusXML",
                    pControl = SearchControl.UcList11,
                    pUcList_ItemListName = Lang.wStatus,
                    pVisibility = true,
                    pSeq = 18,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = StatusLst.ToList(),
                    pUcList_SelectionMode = SelectionMode.Multiple,
                    pUcList_ShowType = UcListShowType.ListBox
                });

            // Assign ItemList later in Preload()
            // Name must be CustomQueryView
            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "CustomQueryView",
                    pControl = SearchControl.UcList12,
                    pUcList_ItemListName = Lang.txtVisibleColumn,
                    pVisibility = true,
                    pSeq = 19,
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
        #endregion PRIVATE FUNCTIONS
    }
}