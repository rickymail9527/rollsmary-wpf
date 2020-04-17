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
    public class BookingAirTicketLstViewModel : ViewModelBase {
        #region CLEANUP
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (UcPagerVM != null) {
                UcPagerVM.PropertyChanged -= UcPagerVM_PropertyChanged;
                UcPagerVM.Cleanup();
            }

            SearchPanelVM.Cleanup();
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<BookingAirTicketLstViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion CLEANUP

        #region PRIVATE VARIABLES
        private IBookingRepository __repository;

        private long? __arrivalAirportRidKey = 0;
        private long? __departureAirportRidKey = 0;
        private long? __travelAgencyRidKey = 0;
        private string __debitAgentCodeInKey = string.Empty;
        private string __flightTypeKey = string.Empty;
        private string __followUpDeptCodeKey = string.Empty;
        private string __isTicketCollectedKey = string.Empty;
        private string __nonceGuid = Guid.NewGuid().ToString();
        private string __orderNoKey = string.Empty;
        private string __paymentMethodKey = string.Empty;
        private string __refNoKey = string.Empty;
        private string __reqAgentCodeInKey = string.Empty;
        private string __reqDeptCodeKey = string.Empty;
        private DateTime? __arrivalDtKey;
        private DateTime? __fromDebitDtKey = DateTime.MinValue;
        private DateTime? __takeOffDtKey;
        private DateTime? __toDebitDtKey = DateTime.MaxValue;
        private List<MultipleSelection<long>> __debitCounterRidXMLKeys;
        private List<MultipleSelection<long>> __ticketCollectionCdXMLKeys;
        private List<MultipleSelection<string>> __bookingStatusXMLKeys;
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

        private ObservableCollection<GetBookingAirTicketLstResult> __bookingAirTicketLst;
        public ObservableCollection<GetBookingAirTicketLstResult> BookingAirTicketLst {
            get { return __bookingAirTicketLst; }
            set { Set(() => BookingAirTicketLst, ref __bookingAirTicketLst, value); }
        }

        private ObservableCollection<Option> __airportLst;
        public ObservableCollection<Option> AirportLst {
            get { return __airportLst; }
            set { Set(() => AirportLst, ref __airportLst, value); }
        }

        private ObservableCollection<Option> __departmentLst;
        public ObservableCollection<Option> DepartmentLst {
            get { return __departmentLst; }
            set { Set(() => DepartmentLst, ref __departmentLst, value); }
        }

        private ObservableCollection<Option> __flightTypeLst;
        public ObservableCollection<Option> FlightTypeLst {
            get { return __flightTypeLst; }
            set { Set(() => FlightTypeLst, ref __flightTypeLst, value); }
        }

        private ObservableCollection<Option> __paymentMethodLst;
        public ObservableCollection<Option> PaymentMethodLst {
            get { return __paymentMethodLst; }
            set { Set(() => PaymentMethodLst, ref __paymentMethodLst, value); }
        }

        private ObservableCollection<Option> __serviceCounterLst;
        public ObservableCollection<Option> ServiceCounterLst {
            get { return __serviceCounterLst; }
            set { Set(() => ServiceCounterLst, ref __serviceCounterLst, value); }
        }

        private ObservableCollection<Option> __ticketCollectionPointLst;
        public ObservableCollection<Option> TicketCollectionPointLst {
            get { return __ticketCollectionPointLst; }
            set { Set(() => TicketCollectionPointLst, ref __ticketCollectionPointLst, value); }
        }

        private ObservableCollection<Option> __isTicketCollectedLst;
        public ObservableCollection<Option> IsTicketCollectedLst {
            get { return __isTicketCollectedLst; }
            set { Set(() => IsTicketCollectedLst, ref __isTicketCollectedLst, value); }
        }

        private ObservableCollection<Option> __travelAgencyLst;
        public ObservableCollection<Option> TravelAgencyLst {
            get { return __travelAgencyLst; }
            set { Set(() => TravelAgencyLst, ref __travelAgencyLst, value); }
        }

        private ObservableCollection<Option> __bookingStatusLst;
        public ObservableCollection<Option> BookingStatusLst {
            get { return __bookingStatusLst; }
            set { Set(() => BookingStatusLst, ref __bookingStatusLst, value); }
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
        private ICommand __editBookingAirTicketCommand;
        public ICommand EditBookingAirTicketCommand {
            get { return __editBookingAirTicketCommand ?? (__editBookingAirTicketCommand = new RelayCommand<GetBookingAirTicketLstResult>(EditBookingAirTicket)); }
        }

        private ICommand __removeBookingAirTicketCommand;
        public ICommand RemoveBookingAirTicketCommand {
            get { return __removeBookingAirTicketCommand ?? (__removeBookingAirTicketCommand = new RelayCommand<GetBookingAirTicketLstResult>(RemoveBookingAirTicket)); }
        }

        private ICommand __sendSMSCommand;
        public ICommand SendSMSCommand {
            get { return __sendSMSCommand ?? (__sendSMSCommand = new RelayCommand<GetBookingAirTicketLstResult>(SendSMS)); }
        }
        #endregion

        #region CONSTRUCTOR
        public BookingAirTicketLstViewModel(IBookingRepository pBookingRepository) {
            __repository = pBookingRepository;
        }
        #endregion CONSTRUCTOR

        #region OVERRIDE FUNCTIONS
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.BOOKINGAIRTICKETLST;
            ModuleTitle = ViewModelCode.BOOKINGAIRTICKETLST;
            TitleName = Lang.typeBOOKINGAIRTICKETLST_Core;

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
            ModelBase _param = new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.BOOKINGAIRDTL };
            CreatePopup(typeof(BookingAirTicketDtlView), string.Empty, _param, true, ActionType.INSERT);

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
                    ExportToExcel.ExportFromListView<GetBookingAirTicketLstResult>(pListView as ListView, list);
            } catch (Exception e) {
                ShowMessage(DialogType.Error, e.Message);
            } finally {
                this.IsBusy = false;
            }
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteBookingAirTicket(pParam.bData as GetBookingAirTicketLstResult);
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
                ObservableCollection<Option> _departmentLst = null;
                ObservableCollection<Option> _serviceCounterLst = null;
                ObservableCollection<Option> _travelAgencyLst = null;
                ObservableCollection<Option> _isTicketCollectedLst = null;
                ObservableCollection<Option> _ticketCollectionLst = null;
                ObservableCollection<Option> _airportLst = null;
                ObservableCollection<Option> _flightTypeLst = null;
                ObservableCollection<Option> _paymentMethodLst = null;
                ObservableCollection<Option> _bookingStatusLst = null;

                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                        () => _departmentLst = this.LoadDepartment(),
                        () => _serviceCounterLst = this.LoadServiceCounter(),
                        () => _travelAgencyLst = this.LoadTravelAgency(),
                        () => _isTicketCollectedLst = this.LoadIsTicketCollected(),
                        () => _ticketCollectionLst = this.LoadTicketCollectionPoint(),
                        () => _airportLst = this.LoadAirport(),
                        () => _flightTypeLst = Helper.Utils.GetLookupList(CRMConstant.AirTicketType),
                        () => _paymentMethodLst = Helper.Utils.GetLookupList("PAYMENT_TYPE", true),
                        () => _bookingStatusLst = Helper.Utils.GetLookupList("AIR_TICKET_BOOKING_STATUS", false));
                });

                DepartmentLst = _departmentLst;
                ServiceCounterLst = _serviceCounterLst;
                TravelAgencyLst = _travelAgencyLst;
                IsTicketCollectedLst = _isTicketCollectedLst;
                TicketCollectionPointLst = _ticketCollectionLst;
                AirportLst = _airportLst;
                FlightTypeLst = _flightTypeLst;
                PaymentMethodLst = _paymentMethodLst;
                BookingStatusLst = _bookingStatusLst;

                this.SearchPanelVM = this.GetSearchPanelVM();
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private ObservableCollection<Option> LoadDepartment() {
            var _departmentLst = new ObservableCollection<Option>() { new Option { Title = string.Empty, Key = string.Empty } };
            _departmentLst.AddRange(RollsMary.Share.Global.OptionLst.DepartmentLst.OptionsForRealDept?.Select(item => new Option { Key = item.Key, Title = item.Key.Trim() + " - " + item.Title.Trim() }));

            return _departmentLst;
        }

        private ObservableCollection<Option> LoadServiceCounter() {
            var _serviceCounterLst = new ObservableCollection<Option>();
            _serviceCounterLst.AddRange(SysInfo.mServiceCounter?.Select(item => new Option { Title = item.wCode + " - " + item.wName, Key = item.RowID.ToString() }));

            return _serviceCounterLst;
        }

        private ObservableCollection<Option> LoadTravelAgency() {
            return Share.Global.OptionLst.TravelAgencyList.GetAirTicketTravelAgencyLst(true);
        }

        private ObservableCollection<Option> LoadIsTicketCollected() {
            var _isTicketCollectedLst = new ObservableCollection<Option>() { new Option { Title = string.Empty, Key = string.Empty } };
            _isTicketCollectedLst.AddRange(CRMYesNoOptionLst.Options);

            return _isTicketCollectedLst;
        }

        private ObservableCollection<Option> LoadTicketCollectionPoint() {
            var _rt = new GetTicketCollectionPointRt() {
                pBookingType = "AIRTICKET",
                pStatus = 'A',
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };
            var _rp = __repository.GetTicketCollectionPoint(_rt);
            var _ticketCollectionCdLst = new ObservableCollection<Option>();
            //Note : Pls note that Key is Service Counter Rid but not Ticket Collection Point Rid so that conversion of default value in custom query can be performed with LoginInfo.wServiceCounterRid wCollectionPointCd
            if (_rp.msg == "OK" && _rp.wLst?.Length > 0) {
                foreach (var item in _rp.wLst.Where(item => SysInfo.mServiceCounter?.FirstOrDefault(x => x.wCollectionPointCd == item.RowID.ToString()) != null)) {
                    string _key = SysInfo.mServiceCounter.FirstOrDefault(x => x.wCollectionPointCd == item.RowID.ToString()).RowID.ToString();
                    _ticketCollectionCdLst.Add(new Option { Title = item.wCode + " - " + item.wName, Key = _key });
                }
            }

            return _ticketCollectionCdLst;
        }

        private ObservableCollection<Option> LoadAirport() {
            var _rt = new GetAirportListForBookingRt() {
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = __repository.GetAirportList(_rt);

            var _airportLst = new ObservableCollection<Option>() { new Option { Title = string.Empty, Key = "0" } };
            _airportLst.AddRange(_rp?.wLst?.Where(item => string.Compare(item.wLangCd, LoginInfo.wUsrSysLang, true) == 0 && item.wStatus == 'A')
                       .Select(item => new Option { Key = item.RowID.ToString(), Title = item.wCode.Trim() + ", " + (string.Compare(LoginInfo.wUsrSysLang, "zh-tw", true) == 0 ? item.wCName : item.wEName) + ", " + item.wCity.Trim() }));

            return _airportLst;
        }

        private async Task LoadData() {
            try {
                var _rp = await Task.Factory.StartNew(() => this.LoadData(UcPagerVM.PageNum, UcPagerVM.PageSize));
                var list = this.LoadDataCallback(_rp);
                if (list?.Length > 0) {
                    BookingAirTicketLst = new ObservableCollection<GetBookingAirTicketLstResult>(list);
                    UcPagerVM.RecordCount = list.FirstOrDefault()?.wRecordCount ?? 0;

                    SearchPanelVM.ShowShortSearchPanel();
                } else {
                    BookingAirTicketLst?.Clear();
                    UcPagerVM.RecordCount = 0;
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private GetBookingAirTicketLstRp LoadData(int pageNum, int pageSize) {
            var request = new GetBookingAirTicketLstRt() {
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
                pFlightType = __flightTypeKey,
                pDepartureAirportRid = __departureAirportRidKey,
                pTakeOffDt = __takeOffDtKey,
                pArrivalAirportRid = __arrivalAirportRidKey,
                pArrivalDt = __arrivalDtKey,
                pTicketCollectionCdXML = __ticketCollectionCdXMLKeys.ToArray(),
                pPaymentMethod = __paymentMethodKey,
                pIsTicketCollected = __isTicketCollectedKey,
                pBookingStatusXML = __bookingStatusXMLKeys.ToArray(),
                bSort = SortedCustomQueryColumn,
                bLangCd = LoginInfo.wUsrSysLang,
                bPageNum = pageNum,
                bPageSize = pageSize,
                bIp = LoginInfo.wCurrentIp,
                pFromDebitDate = __fromDebitDtKey?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME),
                pToDebitDate = __toDebitDtKey?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME),
                pTakeOffDate = __takeOffDtKey?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME),
                pArrivalDate = __arrivalDtKey?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME)
            };

            return __repository.GetBookingAirTicketLst(request);
        }

        private GetBookingAirTicketLstResult[] LoadDataCallback(GetBookingAirTicketLstRp rp) {
            GetBookingAirTicketLstResult[] list = null;

            if (rp.msg == "OK") {
                if (rp.wLst?.Length > 0) {
                    var _cityLst = Helper.Utils.GetLookupList("CITY", true, false);
                    list = rp.wLst;
                    list.Foreach(x => {
                        x.wFirstDepartureAirportAndCity = x.wFirstDepartureAirport + _cityLst.FirstOrDefault(m => m.Key == x.wFirstDepartAirportCityCd)?.Title;
                        x.wSecondArrivalAirportAndCity = x.wSecondArrivalAirport + _cityLst.FirstOrDefault(m => m.Key == x.wSecondArrivalAirportCityCd)?.Title;
                    });

                    string _sort = UcPagerVM.SortParam ?? string.Empty;
                    if (!string.IsNullOrEmpty(_sort)) {
                        if (_sort.IndexOf("|txtDebitDt_DESC|") == 0) {//wDebitDt
                            list = list.OrderByDescending(s => s.wDebitDt).ToArray();
                        } else if (_sort.IndexOf("|txtDebitDt|") == 0) {
                            list = list.OrderBy(s => s.wDebitDt).ToArray();
                        } else if (_sort.IndexOf("|wDebitServiceCounter_DESC|") == 0) { //wDebitServiceCounter
                            list = list.OrderByDescending(s => s.wDebitServiceCounter).ToArray();
                        } else if (_sort.IndexOf("|wDebitServiceCounter|") == 0) {
                            list = list.OrderBy(s => s.wDebitServiceCounter).ToArray();
                        } else if (_sort.IndexOf("|wTotalAmt_DESC|") == 0) {
                            list = list.OrderByDescending(s => s.wTotalAmt).ToArray();
                        } else if (_sort.IndexOf("|wTotalAmt|") == 0) {
                            list = list.OrderBy(s => s.wTotalAmt).ToArray();
                        } else if (_sort.IndexOf("|wOrderNumber_DESC|") == 0) {
                            list = list.OrderByDescending(s => s.wOrderNo).ToArray();
                        } else if (_sort.IndexOf("|wOrderNumber|") == 0) {
                            list = list.OrderBy(s => s.wOrderNo).ToArray();
                        } else if (_sort.IndexOf("|wUpdByCName_DESC|") == 0) {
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
        #endregion

        #region PRIVATE FUNCTIONS
        private async void EditBookingAirTicket(GetBookingAirTicketLstResult result) {
            ModelBase _param = new ModelBase() {
                bRowID = result.wBookingRid,
                bActionType = ActionType.UPDATE,
                bFunctionCd = ViewModelCode.BOOKINGAIRTICKETLST,
            };
            CreatePopup(typeof(BookingAirTicketDtlView), string.Empty, _param, true, _param.bActionType);

            this.IsBusy = true;
            await this.LoadData();
            this.IsBusy = false;
        }

        private void RemoveBookingAirTicket(GetBookingAirTicketLstResult result) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = result });
            }
        }

        // removeBookingAirTicket -> RemoveBookingAirTicket --> px_ProcessAction
        private async void OnDeleteBookingAirTicket(GetBookingAirTicketLstResult result) {
            if (result?.RowID > 0 && result?.wBookingRid > 0) {
                try {
                    // Check經手人，如果沒有，提示經手人錯誤
                    long _wUpdBy = base.UpdateUserRid.GetValueOrDefault(0);
                    if (_wUpdBy <= 0) {
                        throw new ArgumentException(Lang.global_msgMissActionCode);
                    } else {

                        this.IsBusy = true;

                        var _rt = new ActionBookingAirTicketRt() {
                            bActionType = 'D',
                            bNonceToken = __nonceGuid,
                            bMainCompNo = LoginInfo.wCompMainNo,
                            bIp = LoginInfo.wCurrentIp
                        };
                        _rt.pBookingResult = SetBookingResult(result, _wUpdBy);
                        _rt.pBookingAirTicketResult = SetBookingAirTicketResult(result, _wUpdBy);
                        _rt.pAirTicketRouteLst = await SetAirTicketRouteLst(result);

                        var _rp = await Task.Factory.StartNew(() => __repository.ActionBookingAirTicket(_rt, ActionType.DELETE));
                        if (_rp.msg != "OK") {
                            ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Air Ticket Delete", ParamIn.bActionType.ToString(), _rp.msg));
                        } else {
                            await this.LoadData();
                        }
                    }
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Booking Air Ticket Delete", e.Message));
                } finally {
                    this.IsBusy = true;
                }
            }
        }

        private SetBookingResult SetBookingResult(GetBookingAirTicketLstResult result, long pUpdBy) {
            return result == null ? null : new SetBookingResult {
                RowID = result.wBookingRid,
                wUpdBy = pUpdBy,
                wCancelBy = pUpdBy,
                wBookingStatus = "DL"
            };
        }

        private GetBookingAirTicketResult SetBookingAirTicketResult(GetBookingAirTicketLstResult result, long pUpdBy) {
            return result == null ? null : new GetBookingAirTicketResult {
                RowID = result.RowID,
                wBookingRid = result.wBookingRid,
                wBookingStatus = string.Compare(result.wBookingStatus, "C", true) == 0 ? "RF" : "CL",
                wOldBookingStatus = result.wBookingStatus, // 此值不能為空
                wIsRefund = result.wIsRefund,
                wExpiryDt = result.wExpiryDt,
                wFlightType = result.wFlightType,
                wStatus = 'T',
                wUpdBy = pUpdBy,
                wUpdDt = RollsMary.Share.Utils.Now,
            };
        }

        private async Task<GetAirTicketRouteLstResult[]> SetAirTicketRouteLst(GetBookingAirTicketLstResult result) {
            var _rt = new GetAirTicketRouteLstRt() {
                pBookingRid = result.wBookingRid,
                pType = "AIRTICKET",
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = await Task.Factory.StartNew(() => __repository.GetAirTicketRouteLst(_rt));
            return _rp?.wLst;
        }

        private void SendSMS(GetBookingAirTicketLstResult result) {
            try {
                CreatePopup(typeof(PopupCRMSMSPreviewView), "", new ModelBase() {
                    bPageActionType = result.wBookingStatus == "RF" ? SMSTemplateType.SMS_CRM_AIRTICKETBOOKING_CANCEL : SMSTemplateType.SMS_CRM_AIRTICKETBOOKING,
                    bRowID = result.wBookingRid,
                    bRefNo = "SMS_CRM_AIRTICKETBOOKING"
                }, true);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Send SMS - Booking Air Ticket", ex.Message));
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
                    pUcList_ItemList = TravelAgencyLst?.ToList(),
                    pUcList_ItemListName = Lang.txtQueryTravelAgencyRidByName,
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pOrderNo",
                    pControl = SearchControl.Text2,
                    pSeq = 9,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pText_Text = Lang.txtQueryOrderNo
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pFlightType",
                    pControl = SearchControl.UcList5,
                    pSeq = 10,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = FlightTypeLst.ToList(),
                    pUcList_ItemListName = Lang.txtQueryFlightType,
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pDepartureAirportRid",
                    pControl = SearchControl.UcList6,
                    pSeq = 11,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = AirportLst.ToList(),
                    pUcList_ItemListName = Lang.txtQueryDepartureAirport,
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pTakeOffDt",
                    pControl = SearchControl.Date,
                    pSeq = 12,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pDate_DateText = Lang.txtQueryTakeOffDt,
                    pDateIsShowDate = true
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pArrivalAirportRid",
                    pControl = SearchControl.UcList7,
                    pSeq = 13,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = AirportLst.ToList(),
                    pUcList_ItemListName = Lang.txtQueryArrivalAirport,
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pArrivalDt",
                    pControl = SearchControl.Date2,
                    pSeq = 14,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pDate_DateText = Lang.txtQueryArrivalDt,
                    pDateIsShowDate = true
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pTicketCollectionCdXML",
                    pControl = SearchControl.UcList8,
                    pSeq = 15,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = TicketCollectionPointLst.ToList(),
                    pUcList_ItemListName = Lang.txtQueryTicCollPointByName,
                    pUcList_SelectionMode = SelectionMode.Multiple,
                    pUcList_ShowType = UcListShowType.ListBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pPaymentMethod",
                    pControl = SearchControl.UcList9,
                    pSeq = 16,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = PaymentMethodLst.ToList(),
                    pUcList_ItemListName = Lang.txtQueryPaymentMethod,
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pIsTicketCollected",
                    pControl = SearchControl.UcList10,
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
                    pName = "pBookingStatusXML",
                    pControl = SearchControl.UcList11,
                    pUcList_ItemListName = Lang.txtQueryBookingStatus,
                    pVisibility = true,
                    pSeq = 18,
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

        private void GetFilterResult(bool pIsInit) {
            __arrivalAirportRidKey = null;
            __arrivalDtKey = null;
            __bookingStatusXMLKeys = new List<MultipleSelection<string>>();
            __debitAgentCodeInKey = null;
            __debitCounterRidXMLKeys = new List<MultipleSelection<long>>();
            __departureAirportRidKey = null;
            __flightTypeKey = null;
            __followUpDeptCodeKey = null;
            __fromDebitDtKey = null;
            __isTicketCollectedKey = null;
            __orderNoKey = null;
            __paymentMethodKey = null;
            __refNoKey = null;
            __reqAgentCodeInKey = null;
            __reqDeptCodeKey = null;
            __takeOffDtKey = null;
            __ticketCollectionCdXMLKeys = new List<MultipleSelection<long>>();
            __toDebitDtKey = null;
            __travelAgencyRidKey = null;

            if (!pIsInit) {
                __arrivalAirportRidKey = SearchPanelVM.UcList7VM.Key.TryParse<long>();
                __debitAgentCodeInKey = SearchPanelVM.UcAgentCodeVM.wAgentCodeIn;
                __departureAirportRidKey = SearchPanelVM.UcList6VM.Key.TryParse<long>();
                __flightTypeKey = SearchPanelVM.UcList5VM.Key;
                __followUpDeptCodeKey = SearchPanelVM.UcList3VM.Key;
                __orderNoKey = SearchPanelVM.wText2;
                __paymentMethodKey = SearchPanelVM.UcList9VM.Key;
                __refNoKey = SearchPanelVM.wText1;
                __reqAgentCodeInKey = SearchPanelVM.UcAgentCodeVM2.wAgentCodeIn;
                __reqDeptCodeKey = SearchPanelVM.UcList2VM.Key;
                __travelAgencyRidKey = SearchPanelVM.UcList4VM.Key.TryParse<long>();

                if (SearchPanelVM.UcDateTimePeriodVM.wFmDate != null)
                    __fromDebitDtKey = SearchPanelVM.UcDateTimePeriodVM.wFmDate.Value.Date;

                if (SearchPanelVM.UcDateTimePeriodVM.wToDate != null)
                    __toDebitDtKey = SearchPanelVM.UcDateTimePeriodVM.wToDate.Value.Date.AddDays(1).AddMilliseconds(-1);

                if (SearchPanelVM.UcDateVM.wDate != null)
                    __takeOffDtKey = SearchPanelVM.UcDateVM.wDate.Value.Date;

                if (SearchPanelVM.UcDate2VM.wDate != null)
                    __arrivalDtKey = SearchPanelVM.UcDate2VM.wDate.Value.Date;

                SearchPanelVM.UcList1VM.ItemList.Where(item => item.IsSelected).Foreach(item => { __debitCounterRidXMLKeys.Add(new MultipleSelection<long>() { SelectionItem = item.Key.TryParse<long>() }); });

                foreach (var item in SearchPanelVM.UcList8VM.ItemList.Where(item => item.IsSelected)) {
                    long _id = item.Key.TryParse<long>();
                    if (SysInfo.mServiceCounter?.FirstOrDefault(x => x.RowID == _id) != null) {
                        long _selectionItem = SysInfo.mServiceCounter.FirstOrDefault(x => x.RowID == _id).wCollectionPointCd.TryParse<long>();
                        __ticketCollectionCdXMLKeys.Add(new MultipleSelection<long>() { SelectionItem = _selectionItem });
                    }
                }

                SearchPanelVM.UcList11VM.ItemList.Where(obj => obj.IsSelected).Foreach(item => { __bookingStatusXMLKeys.Add(new MultipleSelection<string>() { SelectionItem = item.Key }); });

                if (SearchPanelVM.UcList10VM.Key == "Y")
                    __isTicketCollectedKey = "true";
                else if (SearchPanelVM.UcList10VM.Key == "N")
                    __isTicketCollectedKey = "false";
            }
        }
        private void SetDateCustomQuery() {
            if (SearchPanelVM.SelectedItem?.Key == "BOOKINGAIRTICKETLST_CURRENTMONTH") {
                double _tmpDoubleVal, _tmpDoubleVal2;
                double.TryParse(((DateTime.UtcNow.Day - 1) * -1).ToString(), out _tmpDoubleVal);
                DateTime _lastDateOfMonth = new DateTime(DateTime.UtcNow.Year, DateTime.UtcNow.Month, 1).AddMonths(1).AddDays(-1);
                double.TryParse((_lastDateOfMonth.Day - DateTime.UtcNow.Day).ToString(), out _tmpDoubleVal2);

                SearchPanelVM.UcDateTimePeriodVM.wFmDate = DateTime.Now.AddDays(_tmpDoubleVal);
                SearchPanelVM.UcDateTimePeriodVM.wToDate = DateTime.Now.AddDays(_tmpDoubleVal2);
            }
        }
        #region Custom Query
        private void SetCustomQuery() {
            CustomQueryData.VisibleColumn = new Option();
            CustomQueryData.VisibleColumn.PropertyChanged += OnUcList12VMItemPropertyChanged;
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, SearchPanelVM, LoginInfo.wUsrSysLang, typeof(GetBookingAirTicketLstResult));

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
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, SearchPanelVM, LoginInfo.wUsrSysLang, typeof(GetBookingAirTicketLstResult));

            SortedCustomQueryColumn = CustomQueryData.SortedColumn;
            SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
            SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

            GetFilterResult(SearchPanelVM.ItemList.FirstOrDefault(item => item.IsSelected) == null);
        }

        /// <summary>
        /// Method AddPropertyChangedForColumnCheckBox add handler for all check boxes
        /// </summary>
        private void AddPropertyChangedForColumnCheckBox() {
            if (SearchPanelVM.UcList12VM?.ItemList != null) {
                //過濾器中顯示欄位 有的不起作用 不要顯示英文
                SearchPanelVM.UcList12VM.ItemList.Where(obj => obj.Key == "wFirstDepartureAirportAndCity" || obj.Key == "wSecondArrivalAirportAndCity" || obj.Key == "wSecondArrivalAirportCityCd")
                    .Foreach(item => { item.IsEnabled = false; item.IsSelected = false; });

                foreach (var item in SearchPanelVM.UcList12VM.ItemList) {
                    item.PropertyChanged -= OnUcList12VMItemPropertyChanged;
                    item.PropertyChanged += OnUcList12VMItemPropertyChanged;
                }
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
                CustomQueryData.StartLoadingCustomQueryView(false, FunctionCd, SearchPanelVM, LoginInfo.wUsrSysLang, typeof(GetBookingAirTicketLstResult), "", 0, (sender as Option).Key);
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
            // 此處要先設置為空再Update，否則更新不了ListView
            VisibleCustomColumn = null;
            VisibleCustomColumn = sender as Option;
        }

        /// <summary>
        /// Event SPVM_PropertyChanged will handle spvm property notification
        /// This must be created before event OnSPVMSelectedItemPropertyChanged so that category notification can be received
        /// </summary>
        /// <param name="sender"></param>
        /// <param name="e"></param>
        private void SPVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            var item = sender as SearchPanelViewModel;
            if (item.SelectedItem != null && e.PropertyName == "SelectedItem") {
                item.SelectedItem.PropertyChanged -= OnSPVMSelectedItemPropertyChanged;
                item.SelectedItem.PropertyChanged += OnSPVMSelectedItemPropertyChanged;
            }
        }
        #endregion Custom Query
        #endregion PRIVATE FUNCTIONS
    }
}