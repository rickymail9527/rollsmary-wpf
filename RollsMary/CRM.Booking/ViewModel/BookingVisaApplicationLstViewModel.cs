using CRM.Booking.BookingService;
using CRM.Booking.Service;
using CRM.Booking.View;
using CRM.Share.Global.OptionLst;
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
using System.Threading;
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
            if (__ucPagerVM != null) {
                __ucPagerVM.PropertyChanged -= UcPagerVM_PropertyChanged;
                __ucPagerVM.Cleanup();
            }

            SearchPanelVM.Cleanup();

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<BookingVisaApplicationLstViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region PRIVATE VARIABLES
        private IBookingRepository __repository;

        // 刷新操作是否已執行
        private bool __isResetSearchDone = false;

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
        private DateTime? __applyDtKey;
        private DateTime? __fromDebitDtKey = DateTime.MinValue;
        private DateTime? __toDebitDtKey = DateTime.MaxValue;
        private List<MultipleSelection<long>> __debitCounterRidXMLKeys;
        private List<MultipleSelection<long>> __ticketCollectionCdXMLKeys;
        private List<MultipleSelection<string>> __bookingStatusXMLKeys;
        //2024-10-09 Osborn add, OP#1345
        private string __processStatusKey = string.Empty;
        #endregion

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

        private ObservableCollection<GetBookingVisaLstResult> __bookingVisaLst;
        public ObservableCollection<GetBookingVisaLstResult> BookingVisaLst {
            get { return __bookingVisaLst; }
            set { Set(() => BookingVisaLst, ref __bookingVisaLst, value); }
        }

        private ObservableCollection<Option> __departmentLst;
        public ObservableCollection<Option> DepartmentLst {
            get { return __departmentLst; }
            set { Set(() => DepartmentLst, ref __departmentLst, value); }
        }

        private ObservableCollection<Option> __paymentMethodLst;
        public ObservableCollection<Option> PaymentMethodLst {
            get { return __paymentMethodLst; }
            set { Set(() => PaymentMethodLst, ref __paymentMethodLst, value); }
        }

        private ObservableCollection<Option> __isTicketCollectedLst;
        public ObservableCollection<Option> IsTicketCollectedLst {
            get { return __isTicketCollectedLst; }
            set { Set(() => IsTicketCollectedLst, ref __isTicketCollectedLst, value); }
        }

        private ObservableCollection<Option> __serviceCounterLst;
        public ObservableCollection<Option> ServiceCounterLst {
            get { return __serviceCounterLst; }
            set { Set(() => ServiceCounterLst, ref __serviceCounterLst, value); }
        }

        private ObservableCollection<Option> __bookingStatusLst;
        public ObservableCollection<Option> BookingStatusLst {
            get { return __bookingStatusLst; }
            set { Set(() => BookingStatusLst, ref __bookingStatusLst, value); }
        }

        private ObservableCollection<Option> __travelAgencyLst;
        public ObservableCollection<Option> TravelAgencyLst {
            get { return __travelAgencyLst; }
            set { Set(() => TravelAgencyLst, ref __travelAgencyLst, value); }
        }

        private ObservableCollection<Option> __placeOfIssueLst;
        public ObservableCollection<Option> PlaceOfIssueLst {
            get { return __placeOfIssueLst; }
            set { Set(() => PlaceOfIssueLst, ref __placeOfIssueLst, value); }
        }

        private ObservableCollection<Option> __ticketCollectionCdLst;
        public ObservableCollection<Option> TicketCollectionCdLst {
            get { return __ticketCollectionCdLst; }
            set { Set(() => TicketCollectionCdLst, ref __ticketCollectionCdLst, value); }
        }

        //2024-10-09 Osborn add, OP＃1345,辦理狀態
        private ObservableCollection<Option> __processStatusList;
        public ObservableCollection<Option> ProcessStatusList {
            get { return __processStatusList; }
            set { Set(() => ProcessStatusList, ref __processStatusList, value); }
        }

        #region Custom Query
        private bool __sortedCustomQueryColumnAcsc = false;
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
        #endregion

        #region ICOMMAND
        private ICommand __editBookingVisaCommand;
        public ICommand EditBookingVisaCommand {
            get { return __editBookingVisaCommand ?? (__editBookingVisaCommand = new RelayCommand<GetBookingVisaLstResult>(EditBookingVisa)); }
        }

        private ICommand __removeBookingVisaCommand;
        public ICommand RemoveBookingVisaCommand {
            get { return __removeBookingVisaCommand ?? (__removeBookingVisaCommand = new RelayCommand<GetBookingVisaLstResult>(RemoveBookingVisa)); }
        }

        private ICommand __sendSMSCommand;
        public ICommand SendSMSCommand {
            get { return __sendSMSCommand ?? (__sendSMSCommand = new RelayCommand<GetBookingVisaLstResult>(SendSMS)); }
        }
        #endregion

        #region CONSTRUCTOR
        public BookingVisaApplicationLstViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE FUNCTIONS
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.VISAAPPLICATIONBOOKINGLST;
            ModuleTitle = "VISAAPPLICATIONBOOKINGLST";
            TitleName = Lang.typeVISAAPPLICATIONBOOKINGLST_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.DelCommand, false);

            this.SearchStr = null;

            this.OnLoaded();
        }

        public async void OnLoaded() {
            this.IsBusy = true;

            await this.LoadSearchPanelData();
            this.SetCustomQuery();
            this.SetDateCustomQuery();
            this.SearchPanelVM.ShowShortSearchPanel();

            this.IsBusy = false;

            Run_Base_Command(CommandLst.SearchCommand);
        }

        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
            CreatePopup(typeof(BookingVisaApplicationDtlView), string.Empty, _param, true, ActionType.INSERT);

            Run_Base_Command(CommandLst.SearchCommand);
        }

        public override void Run_ResetCommand() {
            this.__isResetSearchDone = false;

            SearchPanelVM.Reset();

            this.ResetCustomQuery();
            this.SetDateCustomQuery();

            // 如果ResetCustomQuery已經搜索過一次，就不再進行搜索
            if (!this.__isResetSearchDone)
                Run_Base_Command(CommandLst.SearchCommand);
        }

        public override void Run_SearchCommand() {
            GetFilterResult(false);
            SearchStr = SearchPanelVM.GetSearchStr();

            UcPagerVM.PageNum = 1;
        }

        public async override void Run_ListViewExportAllCommand(object pListView) {
            try {
                this.IsBusy = true;

                var _rp = await Task.Run(() => this.LoadData(1, int.MaxValue));
                var list = this.LoadDataCallback(_rp);
                if (list?.Length > 0)
                    ExportToExcel.ExportFromListView<GetBookingVisaLstResult>(pListView as ListView, list);
            }
            catch (Exception e) {
                ShowMessage(DialogType.Error, e.Message);
            }
            finally {
                this.IsBusy = false;
            }
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteBookingVisa(pParam.bData as GetBookingVisaLstResult);
        }
        #endregion

        #region PROPERTY CHANGED EVENTS
        private async void UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    // 翻頁時，如果搜索條件有改變，必須要輸入行動碼才能Load數據
                    if (SearchStr != SearchPanelVM.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    }
                    else {
                        this.IsBusy = true;
                        await this.LoadData();
                        this.IsBusy = false;
                    }
                    break;
            }
        }
        #endregion

        #region ASYNC CALLS
        private async Task LoadSearchPanelData() {
            try {
                ObservableCollection<Option> _serviceCounterLst = null;
                ObservableCollection<Option> _departmentLst = null;
                ObservableCollection<Option> _travelAgencyLst = null;
                ObservableCollection<Option> _placeOfIssueLst = null;
                ObservableCollection<Option> _paymentMethodLst = null;
                ObservableCollection<Option> _bookingStatusLst = null;
                ObservableCollection<Option> _ticketCollectionCdLst = null;
                ObservableCollection<Option> _isTicketCollectedLst = null;
                //2024-10-09 Osborn add, OP#1345, 辦理狀態
                ObservableCollection<Option> _processStatusLst = null;

                await Task.Run(() => {
                    Parallel.Invoke(
                        () => Thread.Sleep(500), // 此處要加個延時，否則線程切換會導致界面卡比較長時間
                        () => _serviceCounterLst = this.LoadServiceCounter(),
                        () => _departmentLst = this.LoadDepartment(),
                        () => _travelAgencyLst = TravelAgencyList.GetVisaTravelAgencyLst(),
                        () => _ticketCollectionCdLst = this.LoadTicketCollectionCd(),
                        () => _isTicketCollectedLst = this.LoadIsTicketCollected(),
                        () => _placeOfIssueLst = Helper.Utils.GetLookupList("ID_ISSUE_PLACE", true),
                        () => _paymentMethodLst = Helper.Utils.GetLookupList("PAYMENT_TYPE", true),
                        () => _bookingStatusLst = Helper.Utils.GetLookupList("VISA_APPLICATION_STATUS", false),
                        () => _processStatusLst = this.LoadVisaStatus());
                });

                ServiceCounterLst = _serviceCounterLst;
                DepartmentLst = _departmentLst;
                TravelAgencyLst = _travelAgencyLst;
                PlaceOfIssueLst = _placeOfIssueLst;
                PaymentMethodLst = _paymentMethodLst;
                BookingStatusLst = _bookingStatusLst;
                TicketCollectionCdLst = _ticketCollectionCdLst;
                IsTicketCollectedLst = _isTicketCollectedLst;
                //2024-10-09 Osborn add, OP#1345, 辦理狀態
                ProcessStatusList = _processStatusLst;
                this.SearchPanelVM = this.SetSearchPanelVM();
            }
            catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private ObservableCollection<Option> LoadServiceCounter() {
            var _list = new ObservableCollection<Option>();
            _list.AddRange(SysInfo.mServiceCounter?.Select(item => new Option { Title = item.wCode + " - " + item.wName, Key = item.RowID.ToString() }));

            return _list;
        }

        private ObservableCollection<Option> LoadDepartment() {
            var _list = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = string.Empty } };
            _list.AddRange(RollsMary.Share.Global.OptionLst.DepartmentLst.OptionsForRealDept?.Select(item => new Option { Title = item.Key.Trim() + " - " + item.Title.Trim(), Key = item.Key }));

            return _list;
        }

        private ObservableCollection<Option> LoadIsTicketCollected() {
            var _isTicketCollectedLst = new ObservableCollection<Option>() { new Option { Title = string.Empty, Key = null } };
            _isTicketCollectedLst.AddRange(CRMYesNoOptionLst.Options);

            return _isTicketCollectedLst;
        }

        private ObservableCollection<Option> LoadTicketCollectionCd() {
            var _rt = new GetTicketCollectionPointRt() {
                pBookingType = "VISA",
                pStatus = 'A',
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };
            var _rp = __repository.GetTicketCollectionPoint(_rt);
            var _list = new ObservableCollection<Option>();
            //Note : Pls note that Key is Service Counter Rid but not Ticket Collection Point Rid so that conversion of default value in custom query can be performed with LoginInfo.wServiceCounterRid wCollectionPointCd
            if (_rp.msg == "OK" && _rp.wLst?.Length > 0) {
                foreach (var item in _rp.wLst.Where(item => SysInfo.mServiceCounter?.FirstOrDefault(x => x.wCollectionPointCd == item.RowID.ToString()) != null)) {
                    string _key = SysInfo.mServiceCounter.FirstOrDefault(x => x.wCollectionPointCd == item.RowID.ToString()).RowID.ToString();
                    _list.Add(new Option { Title = item.wCode + " - " + item.wName, Key = _key });
                }
            }

            return _list;
        }

        //2024-10-09 Osborn add, OP#1345, 辦理狀態
        private ObservableCollection<Option> LoadVisaStatus() {
            var _visaStatusLst = new ObservableCollection<Option>() { new Option { Title = string.Empty, Key = string.Empty } };
            _visaStatusLst.AddRange(SysInfo.mCRMDBLookup?.Where(item => item.wType == "VISA_PROGRESS")
                                                         .Select(result => new Option { Title = result.wCode + " - " + result.wTitle, Key = result.wCode }));
            return _visaStatusLst;
        }

        private async Task LoadData() {
            try {
                var rp = await Task.Run(() => this.LoadData(UcPagerVM.PageNum, UcPagerVM.PageSize));
                var list = this.LoadDataCallback(rp);
                if (list?.Length > 0) {
                    BookingVisaLst = new ObservableCollection<GetBookingVisaLstResult>(list);
                    UcPagerVM.RecordCount = list.First().wRecordCount ?? 0;

                    SearchPanelVM.ShowShortSearchPanel();
                }
                else {
                    BookingVisaLst?.Clear();
                    UcPagerVM.RecordCount = 0;
                }
            }
            catch (Exception e) {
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
                //2024-10-09 Osborn add, OP#1345
                pProcessStatus = __processStatusKey,
                bSort = SortedCustomQueryColumn,
                pBookingRid = 0,
                bPageNum = pageNum,
                bPageSize = pageSize,
                pFromDebitDate = __fromDebitDtKey?.ToString(ConstantString.STR_DATETIME),
                pToDebitDate = __toDebitDtKey?.ToString(ConstantString.STR_DATETIME),
                pApplyDate = __applyDtKey?.ToString(ConstantString.STR_DATETIME),
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp,
            };

            return __repository.GetBookingVisaLst(request);
        }

        private GetBookingVisaLstResult[] LoadDataCallback(GetBookingVisaLstRp _rp) {
            GetBookingVisaLstResult[] list = null;

            if (_rp?.msg == "OK") {
                if (_rp.wLst?.Length > 0) {
                    list = _rp.wLst;
                }
                else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            }
            else {
                if (_rp != null)
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }

            return list;
        }
        #endregion

        #region PRIVATE FUNCTIONS
        private async void EditBookingVisa(GetBookingVisaLstResult result) {
            ModelBase _param = new ModelBase() {
                bRowID = result.wBookingRid,
                bActionType = ActionType.UPDATE,
                bFunctionCd = ViewModelCode.VISAAPPLICATIONBOOKINGLST
            };
            CreatePopup(typeof(BookingVisaApplicationDtlView), string.Empty, _param, true, _param.bActionType);

            this.IsBusy = true;
            await LoadData();
            this.IsBusy = false;
        }

        private void RemoveBookingVisa(GetBookingVisaLstResult result) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = result });
            }
        }

        private async void OnDeleteBookingVisa(GetBookingVisaLstResult result) {
            if (result?.RowId > 0 && result?.wBookingRid > 0) {
                try {
                    // Check經手人，如果沒有，提示經手人錯誤
                    long _wUpdBy = base.UpdateUserRid.GetValueOrDefault(0);
                    if (_wUpdBy <= 0) {
                        throw new ArgumentException(Lang.global_msgMissActionCode);
                    }
                    else {
                        IsBusy = true;

                        var _rt = new ActionBookingVisaRt {
                            bActionType = 'D',
                            bNonceToken = __nonceGuid,
                            bMainCompNo = LoginInfo.wCompMainNo,
                            bIp = LoginInfo.wCurrentIp
                        };
                        _rt.pBookingResult = SetBookingResult(result, _wUpdBy);
                        _rt.pBookingVisaResult = SetBookingVisaResult(result, _wUpdBy);
                        _rt.pVoucherLst = null; // 傳空值，刪除所有使用的消費券

                        var _rp = await Task.Run(() => __repository.ActionBookingVisa(_rt, result.wBookingRid, ActionType.DELETE));
                        if (_rp.msg != "OK") {
                            ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Visa Delete", ActionType.DELETE.ToString(), _rp.msg));
                        }
                        else {
                            await this.LoadData();
                        }
                    }
                }
                catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Booking Visa Delete", e.Message));
                }
                finally {
                    this.IsBusy = false;
                }
            }
        }

        private SetBookingResult SetBookingResult(GetBookingVisaLstResult result, long pUpdBy) {
            return result == null ? null : new SetBookingResult {
                RowID = result.wBookingRid,
                wCancelBy = pUpdBy,
                wUpdBy = pUpdBy,
                wBookingStatus = "DL"
            };
        }

        private GetBookingVisaResult SetBookingVisaResult(GetBookingVisaLstResult result, long pUpdBy) {
            return result == null ? null : new GetBookingVisaResult {
                RowId = result.RowId,
                wBookingRid = result.wBookingRid,
                wBookingStatus = string.Compare(result.wBookingStatus, "C", true) == 0 ? "RF" : "CL",
                wOldBookingStatus = result.wBookingStatus, // 此值不能为空
                wStatus = 'T',
                wUpdBy = pUpdBy
            };
        }

        private void SendSMS(GetBookingVisaLstResult result) {
            try {
                CreatePopup(typeof(PopupCRMSMSPreviewView), string.Empty, new ModelBase() {
                    bPageActionType = result.wBookingStatus == "RF" ? SMSTemplateType.SMS_CRM_VISABOOKING_REFUND : SMSTemplateType.SMS_CRM_VISABOOKING,
                    bRowID = result.wBookingRid,
                    bRefNo = "SMS_CRM_VISABOOKING"
                }, true);
            }
            catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Send SMS - Booking Visa", e.Message));
            }
            finally {
                IsBusy = false;
            }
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
            //2024-10-09 Osborn add, OP#1345
            __processStatusKey = null;

            if (!pIsInit) {
                __refNoKey = SearchPanelVM.wText1;
                __reqDeptCodeKey = SearchPanelVM.UcList2VM.Key;
                __followUpDeptCodeKey = SearchPanelVM.UcList3VM.Key;
                __debitAgentCodeInKey = SearchPanelVM.UcAgentCodeVM.wAgentCodeIn;
                __reqAgentCodeInKey = SearchPanelVM.UcAgentCodeVM2.wAgentCodeIn;
                __travelAgencyRidKey = long.Parse(SearchPanelVM.UcList4VM.Key);
                __placeOfIssueKey = SearchPanelVM.UcList5VM.Key;
                __paymentMethodKey = SearchPanelVM.UcList6VM.Key;
                __processStatusKey = SearchPanelVM.UcList11VM.Key;
                if (SearchPanelVM.UcDateTimePeriodVM.wFmDate != null)
                    __fromDebitDtKey = SearchPanelVM.UcDateTimePeriodVM.wFmDate.Value.Date;

                if (SearchPanelVM.UcDateTimePeriodVM.wToDate != null)
                    __toDebitDtKey = SearchPanelVM.UcDateTimePeriodVM.wToDate.Value.Date.AddDays(1).AddMilliseconds(-1);

                if (SearchPanelVM.UcDateVM.wDate != null)
                    __applyDtKey = SearchPanelVM.UcDateVM.wDate.Value.Date;

                SearchPanelVM.UcList1VM.ItemList.Where(item => item.IsSelected).Foreach(obj => { __debitCounterRidXMLKeys.Add(new MultipleSelection<long>() { SelectionItem = long.Parse(obj.Key) }); });

                foreach (Option _item in SearchPanelVM.UcList7VM.ItemList.Where(item => item.IsSelected)) {
                    long _id = long.Parse(_item.Key);
                    if (SysInfo.mServiceCounter?.FirstOrDefault(x => x.RowID == _id) != null) {
                        long _selectionItem = long.Parse(SysInfo.mServiceCounter.FirstOrDefault(x => x.RowID == _id).wCollectionPointCd ?? "0");
                        __ticketCollectionCdXMLKeys.Add(new MultipleSelection<long>() { SelectionItem = _selectionItem });
                    }
                }

                SearchPanelVM.UcList9VM.ItemList.Where(item => item.IsSelected).Foreach(obj => { __bookingStatusXMLKeys.Add(new MultipleSelection<string>() { SelectionItem = obj.Key }); });

                if (SearchPanelVM.UcList8VM.Key == "Y")
                    __isTicketCollectedKey = "true";
                else if (SearchPanelVM.UcList8VM.Key == "N")
                    __isTicketCollectedKey = "false";
            }
        }

        private SearchPanelViewModel SetSearchPanelVM() {
            var _spvm = new SearchPanelViewModel(this.FunctionCd) {
                ItemList = new DataList<Option>(),
                SelectedItem = new Option(),
                SearchPanelModel = new List<SearchPanelModel>(),
                ItemListConfig = true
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
                    pName = "pDebitCounterRidXML",
                    pControl = SearchControl.UcList1,
                    pSeq = 3,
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
                    pControl = SearchControl.UcList2,
                    pSeq = 4,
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
                    pControl = SearchControl.UcList3,
                    pSeq = 5,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = DepartmentLst.ToList(),
                    pUcList_ItemListName = Lang.txtQueryDeptFollwedCd,
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pDebitAgentCodeIn",
                    pControl = SearchControl.AgentCode,
                    pSeq = 6,
                    pVisibility = true,
                    pAgentCode_Text = Lang.txtQueryAgentCode_Display
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pReqAgentCodeIn",
                    pControl = SearchControl.AgentCode2,
                    pSeq = 7,
                    pVisibility = true,
                    pAgentCode_Text = Lang.txtQueryReqAgentCode_Display
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pTravelAgencyRid",
                    pControl = SearchControl.UcList4,
                    pSeq = 8,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = TravelAgencyLst.ToList(),
                    pUcList_ItemListName = Lang.txtQueryTravelAgencyRidByName,
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pApplyDt",
                    pControl = SearchControl.Date,
                    pSeq = 9,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pDate_DateText = Lang.txtQueryApplyDt,
                    pDateIsShowDate = true
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pPlaceOfIssue",
                    pControl = SearchControl.UcList5,
                    pSeq = 10,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = PlaceOfIssueLst.ToList(),
                    pUcList_ItemListName = Lang.txtQueryPlaceOfIssue,
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pPaymentMethod",
                    pControl = SearchControl.UcList6,
                    pSeq = 11,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = PaymentMethodLst.ToList(),
                    pUcList_ItemListName = Lang.txtQueryPaymentMethod,
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pTicketCollectionCdXML",
                    pControl = SearchControl.UcList7,
                    pSeq = 12,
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
                    pControl = SearchControl.UcList8,
                    pSeq = 13,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = IsTicketCollectedLst.ToList(),
                    pUcList_ItemListName = Lang.txtQueryIsCollected,
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pBookingStatusXML",
                    pControl = SearchControl.UcList9,
                    pUcList_ItemListName = Lang.wStatus,
                    pVisibility = true,
                    pSeq = 14,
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
                    pControl = SearchControl.UcList10,
                    pUcList_ItemListName = Lang.txtVisibleColumn,
                    pVisibility = true,
                    pSeq = 15,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = new List<Option>(),
                    pUcList_SelectionMode = SelectionMode.Multiple,
                    pUcList_ShowType = UcListShowType.CheckBox
                });
            //2024-10-09 Osborn add, OP#1345, 客戶申請狀態
            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pPassengerStatus",
                    pControl = SearchControl.UcList11,
                    pUcList_ItemListName = Lang.txtProcessStatus,
                    pVisibility = true,
                    pSeq = 16,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = ProcessStatusList.ToList(),
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });
            _spvm.UcAgentCodeVM.IsPopup = false;
            _spvm.UcAgentCodeVM.IsShowAgentRemark = false;

            _spvm.UcAgentCodeVM2.IsPopup = false;
            _spvm.UcAgentCodeVM2.IsShowAgentRemark = false;

            return _spvm;
        }
        #endregion PRIVATE FUNCTIONS

        #region Custom Query
        private void SetCustomQuery() {
            CustomQueryData.VisibleColumn = new Option();
            CustomQueryData.VisibleColumn.PropertyChanged -= OnUcList10VMItemPropertyChanged;
            CustomQueryData.VisibleColumn.PropertyChanged += OnUcList10VMItemPropertyChanged;
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, SearchPanelVM, LoginInfo.wUsrSysLang, typeof(GetBookingVisaLstResult));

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
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, SearchPanelVM, LoginInfo.wUsrSysLang, typeof(GetBookingVisaLstResult));

            SortedCustomQueryColumn = CustomQueryData.SortedColumn;
            SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
            SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

            GetFilterResult(SearchPanelVM.ItemList.FirstOrDefault(item => item.IsSelected) == null);
        }

        private void SetDateCustomQuery() {
            if (SearchPanelVM.SelectedItem?.Key == "VISAAPPLICATIONBOOKINGLST_CURRENTMONTH") {
                double _tmpDoubleVal, _tmpDoubleVal2;
                double.TryParse(((DateTime.UtcNow.Day - 1) * -1).ToString(), out _tmpDoubleVal);
                DateTime _lastDateOfMonth = new DateTime(DateTime.UtcNow.Year, DateTime.UtcNow.Month, 1).AddMonths(1).AddDays(-1);
                double.TryParse((_lastDateOfMonth.Day - DateTime.UtcNow.Day).ToString(), out _tmpDoubleVal2);

                SearchPanelVM.UcDateTimePeriodVM.wFmDate = DateTime.Now.AddDays(_tmpDoubleVal);
                SearchPanelVM.UcDateTimePeriodVM.wToDate = DateTime.Now.AddDays(_tmpDoubleVal2);
            }
        }

        /// <summary>
        /// Method AddPropertyChangedForColumnCheckBox add handler for all check boxes
        /// </summary>
        private void AddPropertyChangedForColumnCheckBox() {
            try {
                foreach (Option _item in SearchPanelVM.UcList10VM.ItemList.ToList()) {
                    _item.PropertyChanged -= OnUcList10VMItemPropertyChanged;
                    _item.PropertyChanged += OnUcList10VMItemPropertyChanged;
                }
            }
            catch (Exception _ex) {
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
                CustomQueryData.StartLoadingCustomQueryView(false, FunctionCd, SearchPanelVM, LoginInfo.wUsrSysLang, typeof(GetBookingVisaLstResult), "", 0, (sender as Option).Key);
                if ((sender as Option).Key != "")
                    AddPropertyChangedForColumnCheckBox();

                SortedCustomQueryColumn = CustomQueryData.SortedColumn;
                SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
                SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

                SearchPanelVM.RefreshLayout();
                this.SetDateCustomQuery();

                Run_Base_Command(CommandLst.SearchCommand);

                this.__isResetSearchDone = true;
            }
            catch (Exception _ex) {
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
            VisibleCustomColumn = sender as Option;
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
    }
}
