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
    public class BookingFerryLstViewModel : ViewModelBase {
        #region CLEANUP
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucPagerVM != null) {
                __ucPagerVM.PropertyChanged -= UcPagerVM_PropertyChanged;
                __ucPagerVM.Cleanup();
            }

            SearchPanelVM.Cleanup();

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<BookingFerryLstViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion CLEANUP

        #region PRIVATE VARIABLES
        private IBookingRepository __repository;

        private char? __waivedKey = ' ';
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
        private string __urlTypeKey = string.Empty;
        private DateTime? __debitDtKey;
        private DateTime? __fromDebitDtKey = DateTime.MinValue;
        private DateTime? __toDebitDtKey = DateTime.MaxValue;
        private DateTime? __fromDepartureDtKey = DateTime.MinValue;
        private DateTime? __toDepartureDtKey = DateTime.MaxValue;
        private List<MultipleSelection<long>> __debitCounterRidXMLKeys;
        private List<MultipleSelection<long>> __ticketCollectionCdXMLKeys;
        private List<MultipleSelection<string>> __bookingStatusXMLKeys;
        private List<MultipleSelection<string>> __ticketTypeXMLKeys;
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
                    __ucPagerVM = new UcPagerViewModel { PageNum = 1, PageSize = 100 };
                    __ucPagerVM.PropertyChanged += UcPagerVM_PropertyChanged;
                }

                return __ucPagerVM;
            }
        }

        private ObservableCollection<GetBookingFerryLstResult> __bookingFerryLst;
        public ObservableCollection<GetBookingFerryLstResult> BookingFerryLst {
            get { return __bookingFerryLst; }
            set { Set(() => BookingFerryLst, ref __bookingFerryLst, value); }
        }

        private ObservableCollection<Option> __classCdLst;
        public ObservableCollection<Option> ClassCdLst {
            get { return __classCdLst; }
            set { Set(() => ClassCdLst, ref __classCdLst, value); }
        }

        private ObservableCollection<Option> __isTicketCollectedLst;
        public ObservableCollection<Option> IsTicketCollectedLst {
            get { return __isTicketCollectedLst; }
            set { Set(() => IsTicketCollectedLst, ref __isTicketCollectedLst, value); }
        }

        private ObservableCollection<Option> __departmentLst;
        public ObservableCollection<Option> DepartmentLst {
            get { return __departmentLst; }
            set { Set(() => DepartmentLst, ref __departmentLst, value); }
        }

        private ObservableCollection<Option> __routeLst;
        public ObservableCollection<Option> RouteLst {
            get { return __routeLst; }
            set { Set(() => RouteLst, ref __routeLst, value); }
        }

        private ObservableCollection<Option> __serviceCounterLst;
        public ObservableCollection<Option> ServiceCounterLst {
            get { return __serviceCounterLst; }
            set { Set(() => ServiceCounterLst, ref __serviceCounterLst, value); }
        }

        private ObservableCollection<Option> __ticketTypeLst;
        public ObservableCollection<Option> TicketTypeLst {
            get { return __ticketTypeLst; }
            set { Set(() => TicketTypeLst, ref __ticketTypeLst, value); }
        }

        private ObservableCollection<Option> __ticketCollectionCdLst;
        public ObservableCollection<Option> TicketCollectionCdLst {
            get { return __ticketCollectionCdLst; }
            set { Set(() => TicketCollectionCdLst, ref __ticketCollectionCdLst, value); }
        }

        private ObservableCollection<Option> __travelAgencyLst;
        public ObservableCollection<Option> TravelAgencyLst {
            get { return __travelAgencyLst; }
            set { Set(() => TravelAgencyLst, ref __travelAgencyLst, value); }
        }

        private ObservableCollection<Option> __waivedLst;
        public ObservableCollection<Option> WaivedLst {
            get { return __waivedLst; }
            set { Set(() => WaivedLst, ref __waivedLst, value); }
        }

        private ObservableCollection<Option> __bookingStatusLst;
        public ObservableCollection<Option> BookingStatusLst {
            get { return __bookingStatusLst; }
            set { Set(() => BookingStatusLst, ref __bookingStatusLst, value); }
        }

        private ObservableCollection<Option> __urlTypeLst;
        public ObservableCollection<Option> URLTypeLst {
            get { return __urlTypeLst; }
            set { Set(() => URLTypeLst, ref __urlTypeLst, value); }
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
        #endregion
        #endregion PROPERTY

        #region ICOMMAND

        private ICommand __editBookingFerryCommand;
        public ICommand EditBookingFerryCommand {
            get { return __editBookingFerryCommand ?? (__editBookingFerryCommand = new RelayCommand<GetBookingFerryLstResult>(EditBookingFerry)); }
        }

        private ICommand __removeBookingFerryCommand;
        public ICommand RemoveBookingFerryCommand {
            get { return __removeBookingFerryCommand ?? (__removeBookingFerryCommand = new RelayCommand<GetBookingFerryLstResult>(RemoveBookingFerry)); }
        }

        private ICommand __sendSMSCommand;
        public ICommand SendSMSCommand {
            get { return __sendSMSCommand ?? (__sendSMSCommand = new RelayCommand<GetBookingFerryLstResult>(SendSMS)); }
        }
        #endregion

        #region CONSTRUCTOR
        public BookingFerryLstViewModel(IBookingRepository repository) {
            __repository = repository;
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

            this.SearchStr = null;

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

        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.BOOKINGFERRYDTL };
            CreatePopup(typeof(BookingFerryDtlView), string.Empty, _param, true, ActionType.INSERT);

            Run_Base_Command(CommandLst.SearchCommand);
        }

        public override void Run_ResetCommand() {
            SearchPanelVM.Reset();

            this.ResetCustomQuery();
            this.SetDateCustomQuery();
        }

        public override void Run_SearchCommand() {
            GetFilterResult(false);
            SearchStr = SearchPanelVM.GetSearchStr();

            UcPagerVM.PageNum = 1;
        }

        public async override void Run_ListViewExportAllCommand(object pListView) {
            try {
                this.IsBusy = true;

                var _rp = await Task.Factory.StartNew(() => this.LoadData(1, int.MaxValue));
                var list = this.LoadDataCallback(_rp);
                if (list?.Length > 0)
                    ExportToExcel.ExportFromListView<GetBookingFerryLstResult>(pListView as ListView, list);
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            } finally {
                this.IsBusy = false;
            }
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteBookingFerry(pParam.bData as GetBookingFerryLstResult);
        }
        #endregion OVERRIDE FUNCTIONS

        #region PROPERTY CHANGED EVENTS
        private async void UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    // 翻頁時，如果搜索條件有改變，必須要輸入行動碼才能Load數據
                    if (SearchStr != SearchPanelVM.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        this.IsBusy = true;
                        await this.LoadData();
                        this.IsBusy = false;
                    }
                    break;
            }
        }
        #endregion

        #region ASYNC CALL
        private async Task LoadSearchPanelData() {
            try {
                ObservableCollection<Option> _waivedLst = null;
                ObservableCollection<Option> _isTicketCollectedLst = null;
                ObservableCollection<Option> _classCdLst = null;
                ObservableCollection<Option> _departmentLst = null;
                ObservableCollection<Option> _routeLst = null;
                ObservableCollection<Option> _serviceCounterLst = null;
                ObservableCollection<Option> _ticketCollectionCdLst = null;
                ObservableCollection<Option> _ticketTypeLst = null;
                ObservableCollection<Option> _travelAgencyLst = null;
                ObservableCollection<Option> _bookingStatusLst = null;
                ObservableCollection<Option> _urlTypeLst = null;

                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                        () => _waivedLst = this.LoadWaived(),
                        () => _isTicketCollectedLst = this.LoadIsTicketCollected(),
                        () => _departmentLst = this.LoadDepartment(),
                        () => _routeLst = this.LoadRoute(),
                        () => _serviceCounterLst = this.LoadServiceCounter(),
                        () => _ticketCollectionCdLst = this.LoadTicketCollectionCd(),
                        () => _travelAgencyLst = this.LoadTravelAgency(),
                        () => _ticketTypeLst = Helper.Utils.GetLookupList(CRMConstant.FerryTicketType, false),
                        () => _classCdLst = Helper.Utils.GetLookupList(CRMConstant.FerryClass, true),
                        () => _bookingStatusLst = Helper.Utils.GetLookupList("FERRY_STATUS", false),
                        () => _urlTypeLst = Utils.GetLookupList(CRMConstant.FerryURLType));
                });

                WaivedLst = _waivedLst;
                IsTicketCollectedLst = _isTicketCollectedLst;
                ClassCdLst = _classCdLst;
                DepartmentLst = _departmentLst;
                RouteLst = _routeLst;
                ServiceCounterLst = _serviceCounterLst;
                BookingStatusLst = _bookingStatusLst;
                TicketCollectionCdLst = _ticketCollectionCdLst;
                TicketTypeLst = _ticketTypeLst;
                TravelAgencyLst = _travelAgencyLst;
                URLTypeLst = _urlTypeLst;

                this.SearchPanelVM = this.GetSearchPanelViewModel();
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        // 是否已取票
        private ObservableCollection<Option> LoadIsTicketCollected() {
            var _list = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = string.Empty } };
            _list.AddRange(CRMYesNoOptionLst.Options);

            return _list;
        }

        // 是否申請豁免
        private ObservableCollection<Option> LoadWaived() {
            var _list = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = string.Empty } };
            _list.AddRange(CRMYesNoOptionLst.Options);

            return _list;
        }

        private ObservableCollection<Option> LoadDepartment() {
            var _list = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = string.Empty } };
            _list.AddRange(RollsMary.Share.Global.OptionLst.DepartmentLst.OptionsForRealDept?.Select(item => new Option { Title = item.Key.Trim() + " - " + item.Title.Trim(), Key = item.Key }));

            return _list;
        }

        private ObservableCollection<Option> LoadRoute() {
            var _rt = new GetRouteRt {
                pStatus = "A",
                pVehicle = "FERRY",
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = __repository.GetRoute(_rt);

            var _list = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = "0" } };
            _list.AddRange(_rp?.wLst?.Select(item => new Option { Title = item.wRouteFromCode + (item.wIsTwoWay == 'Y' ? "<->" : "->") + item.wRouteToCode + ", " + item.wRouteFrom + (item.wIsTwoWay == 'Y' ? "<->" : "->") + item.wRouteTo, Key = item.RowID.ToString() }));

            return _list;
        }

        private ObservableCollection<Option> LoadServiceCounter() {
            var _list = new ObservableCollection<Option>();
            _list.AddRange(SysInfo.mServiceCounter?.Select(item => new Option { Title = item.wCode + " - " + item.wName, Key = item.RowID.ToString() }));

            return _list;
        }

        private ObservableCollection<Option> LoadTicketCollectionCd() {
            var _rt = new GetTicketCollectionPointRt() {
                pStatus = 'A',
                pBookingType = "FERRY",
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = __repository.GetTicketCollectionPoint(_rt);
            //Note : Pls note that Key is Service Counter Rid but not Ticket Collection Point Rid so that conversion of default value in custom query can be performed with LoginInfo.wServiceCounterRid
            var _list = new ObservableCollection<Option>();
            if (_rp?.wLst?.Length > 0) {
                if (SysInfo.mServiceCounter?.Count > 0) {
                    foreach (var item in _rp.wLst.Where(item => SysInfo.mServiceCounter.Any(obj => obj.wCollectionPointCd == item.RowID.ToString()))) {
                        string _key = SysInfo.mServiceCounter.FirstOrDefault(obj => obj.wCollectionPointCd == item.RowID.ToString()).RowID.ToString();
                        _list.Add(new Option { Title = item.wCode + " - " + item.wName, Key = _key });
                    }
                }
            }

            return _list;
        }

        private ObservableCollection<Option> LoadTravelAgency() {
            return CRM.Share.Global.OptionLst.TravelAgencyList.GetFerryTicketTravelAgencyLst(true);
        }

        private async Task LoadData() {
            try {
                var _rp = await Task.Factory.StartNew(() => this.LoadData(UcPagerVM.PageNum, UcPagerVM.PageSize));
                var list = this.LoadDataCallback(_rp);
                if (list?.Length > 0) {
                    BookingFerryLst = new ObservableCollection<GetBookingFerryLstResult>(list);
                    UcPagerVM.RecordCount = list.FirstOrDefault()?.wRecordCount ?? 0;

                    SearchPanelVM.ShowShortSearchPanel();
                } else {
                    BookingFerryLst?.Clear();
                    UcPagerVM.RecordCount = 0;
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private GetBookingFerryLstRp LoadData(int pPageNum, int pPageSize) {
            var _rt = new GetBookingFerryLstRt() {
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
                pBookingRid = 0,
                bSort = SortedCustomQueryColumn,
                pBookingStatusXML = __bookingStatusXMLKeys.ToArray(),
                pFromDebitDate = __fromDebitDtKey?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME),
                pToDebitDate = __toDebitDtKey?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME),
                pFromDepartureDate = __fromDepartureDtKey?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME),
                pToDepartureDate = __toDepartureDtKey?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME),
                pDebitDate = __debitDtKey?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME),
                bPageNum = pPageNum,
                bPageSize = pPageSize,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp,
                pURLType = __urlTypeKey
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
        #endregion

        #region PRIVATE FUNCTIONS
        private async void EditBookingFerry(GetBookingFerryLstResult result) {
            ModelBase _param = new ModelBase() {
                bRowID = result.wBookingRid,
                bActionType = ActionType.UPDATE,
                bFunctionCd = ViewModelCode.BOOKINGFERRYLST
            };
            CreatePopup(typeof(BookingFerryDtlView), string.Empty, _param, true, ActionType.UPDATE);

            this.IsBusy = true;
            await this.LoadData();
            this.IsBusy = false;
        }

        private void RemoveBookingFerry(GetBookingFerryLstResult result) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = result });
            }
        }

        private async void OnDeleteBookingFerry(GetBookingFerryLstResult result) {
            if (result?.RowID > 0 && result?.wBookingRid > 0) {
                try {
                    // Check經手人，如果沒有，提示經手人錯誤
                    long _wUpdBy = base.UpdateUserRid.GetValueOrDefault(0);
                    if (_wUpdBy <= 0) {
                        throw new ArgumentException(Lang.global_msgMissActionCode);
                    } else {
                        this.IsBusy = true;

                        var _rt = new ActionBookingFerryRt() {
                            bActionType = 'D',
                            bNonceToken = __nonceGuid,
                            bMainCompNo = LoginInfo.wCompMainNo,
                            bIp = LoginInfo.wCurrentIp
                        };
                        _rt.pBookingResult = SetBookingResult(result, _wUpdBy);
                        _rt.pBookingFerryResult = SetBookingFerryResult(result, _wUpdBy);
                        _rt.pAllotmentTicketLst = await this.LoadAllotmentTicket(result, _wUpdBy);
                        _rt.pVoucherLst = null; // 傳空值，刪除所有使用的消費券

                        var _rp = await Task.Factory.StartNew(() => __repository.ActionBookingFerry(_rt, ActionType.DELETE));
                        if (_rp.msg != "OK") {
                            ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Ferry Delete", ParamIn.bActionType.ToString(), _rp.msg));
                        } else {
                            await this.LoadData();
                        }
                    }
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Booking Ferry Delete", e.Message));
                } finally {
                    IsBusy = false;
                }
            }
        }

        private SetBookingResult SetBookingResult(GetBookingFerryLstResult result, long pUpdBy) {
            return result == null ? null : new SetBookingResult {
                RowID = result.wBookingRid,
                wCancelBy = pUpdBy,
                wUpdBy = pUpdBy,
                wBookingStatus = "DL"
            };
        }

        private GetBookingFerryResult SetBookingFerryResult(GetBookingFerryLstResult result, long pUpdBy) {
            return result == null ? null : new GetBookingFerryResult {
                RowID = result.RowID,
                wBookingRid = result.wBookingRid,
                wBookingStatus = string.Compare(result.wBookingStatus, "C", true) == 0 ? "RF" : "CL",
                wOldBookingStatus = result.wBookingStatus, // 此值不能为空
                wStatus = 'T',
                wWaived = 'N',
                wUseBlackCard = 'N',
                wUpdBy = pUpdBy
            };
        }

        private async Task<SetAllotmentTicketResult[]> LoadAllotmentTicket(GetBookingFerryLstResult pResult, long pUpdBy) {
            var _rt = new GetAllotmentTicketRt() {
                pBookingRid = pResult.wBookingRid,
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = await Task.Factory.StartNew(() => __repository.GetAllotmentTicket(_rt));

            return _rp?.wLst?.Select(item => new SetAllotmentTicketResult {
                RowID = item.RowID,
                wBookingRid = item.wBookingRid,
                wTicketStatus = "N",
                wUpdDt = item.wUpdDt,
                wUpdBy = pUpdBy
            }).ToArray();
        }

        private void SendSMS(GetBookingFerryLstResult result) {
            try {
                CreatePopup(typeof(PopupCRMSMSPreviewView), "", new ModelBase() {
                    bPageActionType = result.wBookingStatus == "RF" ? SMSTemplateType.SMS_CRM_FERRYBOOKING_CANCEL : SMSTemplateType.SMS_CRM_FERRYBOOKING,
                    bRowID = result.wBookingRid,
                    bRefNo = "SMS_CRM_FERRYBOOKING"
                }, true);
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Send SMS - Booking Ferry Ticket", e.Message));
            }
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
                   pName = "pURLType",
                   pControl = SearchControl.UcList13,
                   pSeq = 8,
                   pVisibility = true,
                   pParentPanel = ParentPanel.NormalPanel,
                   pUcList_ItemList = URLTypeLst.ToList(),
                   pUcList_ItemListName = Lang.wURLType,
                   pUcList_SelectionMode = SelectionMode.Single,
                   pUcList_ShowType = UcListShowType.ComboBox
               });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pDebitCounterRidXML",
                    pControl = SearchControl.UcList2,
                    pSeq = 9,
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
                    pSeq = 10,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = DepartmentLst.ToList(),
                    pUcList_ItemListName = Lang.txtQueryReqDepartment,
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pFollowUpDeptCode",
                    pControl = SearchControl.UcList4,
                    pSeq = 11,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = DepartmentLst.ToList(),
                    pUcList_ItemListName = Lang.txtQueryDeptFollwedCd,
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pOrderNo",
                    pControl = SearchControl.Text2,
                    pSeq = 12,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pText_Text = Lang.txtQueryOrderNo
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pTravelAgencyRid",
                    pControl = SearchControl.UcList5,
                    pSeq = 13,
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
                    pSeq = 14,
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
                    pSeq = 15,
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
                    pSeq = 16,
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
                    pSeq = 17,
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
                    pSeq = 18,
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
                    pSeq = 19,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = BookingStatusLst.ToList(),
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
                    pSeq = 20,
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
            __urlTypeKey = null;

            if (!pIsInit) {
                __classCdKey = SearchPanelVM.UcList7VM.Key;
                __debitAgentCodeInKey = SearchPanelVM.UcAgentCodeVM2.wAgentCodeIn;
                __followUpDeptCodeKey = SearchPanelVM.UcList4VM.Key;
                __orderNoKey = SearchPanelVM.wText2;
                __refNoKey = SearchPanelVM.wText1;
                __reqAgentCodeInKey = SearchPanelVM.UcAgentCodeVM.wAgentCodeIn;
                __reqDeptCodeKey = SearchPanelVM.UcList3VM.Key;
                __routeRidKey = SearchPanelVM.UcList1VM.Key.TryParse<long>();
                __travelAgencyRidKey = SearchPanelVM.UcList5VM.Key.TryParse<long>();
                __waivedKey = SearchPanelVM.UcList10VM.Key.TryParse<char>(' ');
                __urlTypeKey = SearchPanelVM.UcList13VM.Key;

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

                SearchPanelVM.UcList2VM.ItemList.Where(item => item.IsSelected).Foreach(item => { __debitCounterRidXMLKeys.Add(new MultipleSelection<long>() { SelectionItem = long.Parse(item.Key) }); });

                foreach (var item in SearchPanelVM.UcList8VM.ItemList.Where(item => item.IsSelected)) {
                    long _id = long.Parse(item.Key);
                    if (SysInfo.mServiceCounter?.Any(x => x.RowID == _id) == true) {
                        long _selectionItem = long.Parse(SysInfo.mServiceCounter.FirstOrDefault(x => x.RowID == _id)?.wCollectionPointCd ?? "0");
                        __ticketCollectionCdXMLKeys.Add(new MultipleSelection<long>() { SelectionItem = _selectionItem });
                    }
                }

                SearchPanelVM.UcList6VM.ItemList.Where(item => item.IsSelected).Foreach(item => { __ticketTypeXMLKeys.Add(new MultipleSelection<string>() { SelectionItem = item.Key }); });

                SearchPanelVM.UcList11VM.ItemList.Where(item => item.IsSelected).Foreach(item => { __bookingStatusXMLKeys.Add(new MultipleSelection<string>() { SelectionItem = item.Key }); });

                if (SearchPanelVM.UcList9VM.Key == "Y")
                    __isTicketCollectedKey = "true";
                else if (SearchPanelVM.UcList9VM.Key == "N")
                    __isTicketCollectedKey = "false";
            }
        }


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

        private void ResetCustomQuery() {
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, SearchPanelVM, LoginInfo.wUsrSysLang, typeof(GetBookingFerryLstResult));

            SortedCustomQueryColumn = CustomQueryData.SortedColumn;
            SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
            SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

            GetFilterResult(SearchPanelVM.ItemList.FirstOrDefault(item => item.IsSelected) == null);
        }

        private void SetDateCustomQuery() {
            if (SearchPanelVM.SelectedItem?.Key == "BOOKINGFERRYLST_TODAYBOOKING") {
                SearchPanelVM.UcDateTimePeriodVM.wFmDate = DateTime.Now;
                SearchPanelVM.UcDateTimePeriodVM.wToDate = DateTime.Now;
            }
        }

        /// <summary>
        /// Method AddPropertyChangedForColumnCheckBox add handler for all check boxes
        /// </summary>
        private void AddPropertyChangedForColumnCheckBox() {
            try {
                foreach (var item in SearchPanelVM.UcList12VM.ItemList) {
                    item.PropertyChanged -= OnUcList12VMItemPropertyChanged;
                    item.PropertyChanged += OnUcList12VMItemPropertyChanged;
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

                SearchPanelVM.RefreshLayout();
                this.SetDateCustomQuery();
                Run_Base_Command(CommandLst.SearchCommand);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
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
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
        }

        /// <summary>
        /// Event SPVM_PropertyChanged will handle spvm property notification
        /// This must be created before event OnSPVMSelectedItemPropertyChanged so that category notification can be received
        /// </summary>
        /// <param name="sender"></param>
        /// <param name="e"></param>
        private void SPVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            var _item = sender as SearchPanelViewModel;
            if (e.PropertyName != "SelectedItem" || _item.SelectedItem == null)
                return;

            _item.SelectedItem.PropertyChanged -= OnSPVMSelectedItemPropertyChanged;
            _item.SelectedItem.PropertyChanged += OnSPVMSelectedItemPropertyChanged;
        }
        #endregion
        #endregion PRIVATE FUNCTIONS
    }
}