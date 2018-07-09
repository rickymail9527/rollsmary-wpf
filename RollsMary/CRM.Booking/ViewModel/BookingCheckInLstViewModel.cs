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

    public class BookingCheckInLstViewModel : ViewModelBase {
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
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<BookingCheckInLstViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion CLEANUP

        #region PRIVATE VARIABLES
        private char? __VIPRoomKey = ' ';
        private DateTime? __arrivalTimeToG15nG16Key;
        private DateTime? __departDtKey;
        private DateTime? __fromDebitDtKey = DateTime.MinValue;
        private DateTime? __toDebitDtKey = DateTime.MaxValue;
        private IBookingRepository __repository;
        private List<MultipleSelection<long>> __debitCounterRidXMLKeys;
        private List<MultipleSelection<string>> __bookingStatusXMLKeys;
        private long? __supplierKey = 0;
        private string __debitAgentCodeInKey = string.Empty;
        private string __flightNoKey = string.Empty;
        private string __followUpDeptCodeKey = string.Empty;
        private string __nonceGuid = Guid.NewGuid().ToString();
        private string __orderNoKey = string.Empty;
        private string __paymentMethodKey = string.Empty;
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
                    __ucPagerVM = new UcPagerViewModel { PageNum = 1, PageSize = 100 };
                    __ucPagerVM.PropertyChanged += UcPagerVM_PropertyChanged;
                }

                return __ucPagerVM;
            }
        }

        private ActionCheckInServiceRt __actionCheckInServiceDtlResultData;
        public ActionCheckInServiceRt ActionCheckInServiceDtlResultData {
            get { return __actionCheckInServiceDtlResultData; }
            set { Set(() => ActionCheckInServiceDtlResultData, ref __actionCheckInServiceDtlResultData, value); }
        }

        private ObservableCollection<Option> __followUpDeptCodeLst;
        public ObservableCollection<Option> FollowUpDeptCodeLst {
            get { return __followUpDeptCodeLst; }
            set { Set(() => FollowUpDeptCodeLst, ref __followUpDeptCodeLst, value); }
        }

        private ObservableCollection<Option> __paymentMethodLst;
        public ObservableCollection<Option> PaymentMethodLst {
            get { return __paymentMethodLst; }
            set { Set(() => PaymentMethodLst, ref __paymentMethodLst, value); }
        }

        private ObservableCollection<Option> __reqDeptCodeLst;
        public ObservableCollection<Option> ReqDeptCodeLst {
            get { return __reqDeptCodeLst; }
            set { Set(() => ReqDeptCodeLst, ref __reqDeptCodeLst, value); }
        }

        private ObservableCollection<Option> __serviceCounterLst;
        public ObservableCollection<Option> ServiceCounterLst {
            get { return __serviceCounterLst; }
            set { Set(() => ServiceCounterLst, ref __serviceCounterLst, value); }
        }

        private ObservableCollection<Option> __supplierLst;
        public ObservableCollection<Option> SupplierLst {
            get { return __supplierLst; }
            set { Set(() => SupplierLst, ref __supplierLst, value); }
        }

        private ObservableCollection<Option> __vipRoomLst;
        public ObservableCollection<Option> VIPRoomLst {
            get { return __vipRoomLst; }
            set { Set(() => VIPRoomLst, ref __vipRoomLst, value); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return __statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }

        private ObservableCollection<GetCheckInServiceLstResult> __checkInServiceLst;
        public ObservableCollection<GetCheckInServiceLstResult> CheckInServiceLst {
            get { return __checkInServiceLst; }
            set { Set(() => CheckInServiceLst, ref __checkInServiceLst, value); }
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
        #endregion Custom Query
        #endregion PROPERTY

        #region ICOMMAND
        private ICommand __editGridCommand;
        public ICommand EditGridCommand {
            get { return __editGridCommand ?? (__editGridCommand = new RelayCommand<object>((param) => EditData(param))); }
        }

        private ICommand __removeCheckInTicketCommand;
        public ICommand RemoveCheckInServiceTicketCommand {
            get { return __removeCheckInTicketCommand ?? (__removeCheckInTicketCommand = new RelayCommand<object>((param) => RemoveCheckInServiceTicket(param))); }
        }

        private ICommand __sendSMSCommand;
        public ICommand SendSMSCommand {
            get { return __sendSMSCommand ?? (__sendSMSCommand = new RelayCommand<object>((param) => SendSMS(param))); }
        }
        #endregion

        #region CONSTRUCTOR
        public BookingCheckInLstViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
        }
        #endregion CONSTRUCTOR

        #region OVERRIDE FUNCTIONS
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.BOOKINGCHECKINLST;
            ModuleTitle = "BOOKINGCHECKINLST";
            TitleName = Lang.typeCHECK_IN_SERVICE_Core;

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
            SearchPanelVM?.Reset();

            #region Custom Query
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, SearchPanelVM, LoginInfo.wUsrSysLang, typeof(GetCheckInServiceLstResult));

            SortedCustomQueryColumn = CustomQueryData.SortedColumn;
            SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
            SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

            GetFilterResult(SearchPanelVM.ItemList.FirstOrDefault(item => item.IsSelected) == null);
            #endregion Custom Query
            this.SetDateCustomQuery();

            this.SetDateCustomQuery();

        }

        public override void Run_SearchCommand() {
            SearchStr = SearchPanelVM.GetSearchStr();
            GetFilterResult(false);
            SearchStr_Org = SearchPanelVM.GetSearchStr();
            UcPagerVM.PageNum = 1;
        }

        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bData = null, bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
            CreatePopup(typeof(BookingCheckInDtlView), "", _param, true, ActionType.INSERT);

            Run_Base_Command(CommandLst.SearchCommand);
        }

        public override async void Run_ListViewExportAllCommand(object pListView) {
            try {
                this.IsBusy = true;

                var _rp = await Task.Factory.StartNew(() => this.LoadData(1, int.MaxValue));
                var list = this.LoadDataCallback(_rp);
                if (list?.Length > 0)
                    ExportToExcel.ExportFromListView<GetCheckInServiceLstResult>(pListView as ListView, list);
            } catch (Exception e) {
                ShowMessage(DialogType.Error, e.Message);
            } finally {
                this.IsBusy = false;
            }
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteData(pParam.bData as GetCheckInServiceLstResult);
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
                ObservableCollection<Option> _paymentMethodLst = null;
                ObservableCollection<Option> _statusLst = null;
                ObservableCollection<Option> _departmentLst = null;
                ObservableCollection<Option> _serviceCounterLst = null;
                ObservableCollection<Option> _supplierLst = null;
                ObservableCollection<Option> _vipRoomLst = null;

                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                        () => _paymentMethodLst = Helper.Utils.GetLookupList("PAYMENT_TYPE", true),
                        () => _statusLst = Helper.Utils.GetLookupList("BOARDING_SERVICE_BOOKING_STATUS", false, true),
                        () => _departmentLst = this.LoadDepartment(),
                        () => _serviceCounterLst = this.LoadServiceCounter(),
                        () => _supplierLst = this.LoadSupplier(),
                        () => _vipRoomLst = this.LoadVIPRoom());
                });

                ReqDeptCodeLst = _departmentLst;
                StatusLst = _statusLst;
                FollowUpDeptCodeLst = _departmentLst;
                PaymentMethodLst = _paymentMethodLst;
                ServiceCounterLst = _serviceCounterLst;
                SupplierLst = _supplierLst;
                VIPRoomLst = _vipRoomLst;

                this.SearchPanelVM = this.GetSearchPanelVM();
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private ObservableCollection<Option> LoadDepartment() {
            var _departmentLst = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = string.Empty } };
            _departmentLst.AddRange(DepartmentLst.OptionsForRealDept?.Select(item => new Option { Title = item.Key.Trim() + " - " + item.Title.Trim(), Key = item.Key }));

            return _departmentLst;
        }

        private ObservableCollection<Option> LoadServiceCounter() {
            var _serviceCounterLst = new ObservableCollection<Option>();
            _serviceCounterLst.AddRange(SysInfo.mServiceCounter?.Select(item => new Option { Title = item.wCode + " - " + item.wName, Key = item.RowID.ToString() }));

            return _serviceCounterLst;
        }

        private ObservableCollection<Option> LoadSupplier() {
            return CRM.Share.Global.OptionLst.TravelAgencyList.GetCheckInTravelAgencyLst(true);
        }

        private ObservableCollection<Option> LoadVIPRoom() {
            var _vipRoomLst = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = " " } };
            _vipRoomLst.AddRange(CRMYesNoOptionLst.Options);

            return _vipRoomLst;
        }

        private async Task LoadData() {
            try {
                var _rp = await Task.Factory.StartNew(() => this.LoadData(UcPagerVM.PageNum, UcPagerVM.PageSize));
                var list = this.LoadDataCallback(_rp);
                if (list?.Length > 0) {
                    CheckInServiceLst = new ObservableCollection<GetCheckInServiceLstResult>(list);
                    UcPagerVM.RecordCount = CheckInServiceLst.FirstOrDefault()?.wRecordCount ?? 0;

                    SearchPanelVM.ShowShortSearchPanel();
                } else {
                    CheckInServiceLst?.Clear();
                    UcPagerVM.RecordCount = 0;
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private GetCheckInServiceLstRp LoadData(int pPageNum, int pPageSize) {
            var _rt = new GetCheckInServiceLstRt() {
                pRefNo = __refNoKey,
                pFromDebitDt = __fromDebitDtKey,
                pToDebitDt = __toDebitDtKey,
                pDebitCounterRidXML = __debitCounterRidXMLKeys.ToArray(),
                pReqDeptCode = __reqDeptCodeKey,
                pFollowUpDeptCode = __followUpDeptCodeKey,
                pDebitAgentCodeIn = __debitAgentCodeInKey,
                pReqAgentCodeIn = __reqAgentCodeInKey,
                pSupplier = __supplierKey,
                pFlightNo = __flightNoKey,
                pDepartDt = __departDtKey,
                pArrivalTimeToG15nG16 = __arrivalTimeToG15nG16Key,
                pOrderNo = __orderNoKey,
                pVIPRoom = __VIPRoomKey,
                pPaymentMethod = __paymentMethodKey,
                pBookingStatusXML = __bookingStatusXMLKeys.ToArray(),
                bSort = SortedCustomQueryColumn,
                bPageNum = pPageNum,
                bPageSize = pPageSize,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return __repository.GetCheckInServiceLst(_rt);
        }

        private GetCheckInServiceLstResult[] LoadDataCallback(GetCheckInServiceLstRp _rp) {
            GetCheckInServiceLstResult[] list = null;

            if (_rp.msg == "OK") {
                if (_rp.wLst?.Length > 0) {
                    list = _rp.wLst;
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }

            return list;
        }
        #endregion ASYNC CALLS

        #region PRIVATE FUNCTIONS
        private async void EditData(object pRecord) {
            GetCheckInServiceLstResult result = pRecord as GetCheckInServiceLstResult;
            ModelBase _param = new ModelBase() { bRowID = result.wBookingRid, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.BOOKINGCHECKINLST };
            CreatePopup(typeof(BookingCheckInDtlView), "", _param, true, _param.bActionType);

            this.IsBusy = true;
            await this.LoadData();
            this.IsBusy = false;
        }

        private void RemoveCheckInServiceTicket(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord });
            }
        }

        private void SendSMS(object pRecord) {
            try {
                GetCheckInServiceLstResult _rec = pRecord as GetCheckInServiceLstResult;
                // Send SMS
                CreatePopup(typeof(PopupCRMSMSPreviewView), "", new ModelBase() {
                    bPageActionType = SMSTemplateType.SMS_CRM_CHECKINBOOKING,
                    bRowID = _rec.wBookingRid,
                    bRefNo = "SMS_CRM_CHECKINBOOKING"
                }, true);
                //-----------------------------------------------------------------
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Send SMS - Check In Booking", ex.Message));
            } finally {
                IsBusy = false;
            }
        }

        private async void OnDeleteData(GetCheckInServiceLstResult result) {
            try {
                this.IsBusy = true;

                ActionCheckInServiceDtlResultData = new ActionCheckInServiceRt() { bIp = LoginInfo.wCurrentIp };
                ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult = new GetCheckInServiceResult();
                SetCheckInServiceDetails(result);
                SetCheckInServiceActivityLogForDelete(result);
                ActionCheckInServiceDtlResultData.pVoucherLst = await LoadVoucher(result.wBookingRid);
                ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wCrtDt = RollsMary.Share.Utils.Now;

                var _rt = ActionCheckInServiceDtlResultData;
                _rt.bActionType = 'D';
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bNonceToken = __nonceGuid;
                _rt.bIp = LoginInfo.wCurrentIp;

                var _rp = __repository.ActionCheckInService(_rt, ActionType.DELETE);
                if (_rp.msg != "OK") {
                    ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Check-In Service  Delete", _rp.msg));
                } else {
                    await this.LoadData();
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Check-In Service  Delete", e.Message));
            } finally {
                this.IsBusy = false;
            }
        }

        private Task<SeteVoucherResult[]> LoadVoucher(long pBookingRid) {
            return Task.Factory.StartNew(() => {
                var _rt = new GetVoucherByBookingRidRt() {
                    pBookingRid = pBookingRid,
                    bIp = LoginInfo.wCurrentIp
                };

                var _rp = __repository.GetVoucherByBookingRid(_rt);
                var list = _rp?.wLst;

                return list?.Any() != true ? null : list.Select(item => new SeteVoucherResult {
                    RowID = item.RowID,
                    wBookingRid = item.wBookingRid,
                    wVoucherRid = item.wVoucherRid,
                    wStatus = "T",
                    wUpdBy = item.wUpdBy
                }).ToArray();
            });
        }

        private void SetCheckInServiceActivityLogForDelete(GetCheckInServiceLstResult result) {
            if (result == null) {
                return;
            }
            string wCategory = string.Empty;
            if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                foreach (mCRMLookupModel item in SysInfo.mCRMDBLookup.Where(x => x.wType == "CheckIn_Service_Category" && x.wStatus == 'A').ToList()) {
                    if (item.wTitle.ToUpper().Equals("Check-In Service")) {
                        wCategory = item.wCode;
                        break;
                    }
                }
            }
            if (string.IsNullOrEmpty(wCategory)) {
                wCategory = "Check-In";
            }
        }

        private void SetCheckInServiceDetails(GetCheckInServiceLstResult result) {
            if (result != null) {
                ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.RowID = result.RowId;

                if (result.wBookingStatus == "C")
                    ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wBookingStatus = "RF";
                else
                    ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wBookingStatus = "CL";

                ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wUpdBy = base.UpdateUserRid ?? 0;
                ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wUpdDt = RollsMary.Share.Utils.Now;
                ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wVIPRoom = 'N';
                ActionCheckInServiceDtlResultData.pBookingCheckInServiceResult.wStatus = 'T';
                ActionCheckInServiceDtlResultData.pBookingResult = new SetBookingResult();
                ActionCheckInServiceDtlResultData.pBookingResult.RowID = result.wBookingRid;
                ActionCheckInServiceDtlResultData.pBookingResult.wUpdBy = base.UpdateUserRid ?? 0;
                ActionCheckInServiceDtlResultData.pBookingResult.wCancelBy = LoginInfo.wUserRid.GetValueOrDefault();
                ActionCheckInServiceDtlResultData.pBookingResult.wBookingStatus = "DL";
            }
        }

        private void GetFilterResult(bool pIsInit) {
            __arrivalTimeToG15nG16Key = null;
            __bookingStatusXMLKeys = new List<MultipleSelection<string>>();
            __debitAgentCodeInKey = null;
            __debitCounterRidXMLKeys = new List<MultipleSelection<long>>();
            __departDtKey = null;
            __followUpDeptCodeKey = null;
            __flightNoKey = null;
            __fromDebitDtKey = null;
            __orderNoKey = null;
            __paymentMethodKey = null;
            __refNoKey = null;
            __reqAgentCodeInKey = null;
            __reqDeptCodeKey = null;
            __supplierKey = null;
            __toDebitDtKey = null;
            __VIPRoomKey = null;

            if (!pIsInit) {
                __debitAgentCodeInKey = SearchPanelVM.UcAgentCodeVM.wAgentCodeIn;
                __followUpDeptCodeKey = SearchPanelVM.UcList3VM.Key;
                __flightNoKey = SearchPanelVM.wText2;
                __orderNoKey = SearchPanelVM.wText3;
                __paymentMethodKey = SearchPanelVM.UcList6VM.Key;
                __refNoKey = SearchPanelVM.wText1;
                __reqAgentCodeInKey = SearchPanelVM.UcAgentCodeVM2.wAgentCodeIn;
                __reqDeptCodeKey = SearchPanelVM.UcList2VM.Key;
                __supplierKey = long.Parse(SearchPanelVM.UcList4VM.Key);
                __VIPRoomKey = char.Parse(SearchPanelVM.UcList5VM.Key);

                if (SearchPanelVM.UcDateTimePeriodVM.wFmDate != null)
                    __fromDebitDtKey = SearchPanelVM.UcDateTimePeriodVM.wFmDate.Value.Date;

                if (SearchPanelVM.UcDateTimePeriodVM.wToDate != null)
                    __toDebitDtKey = SearchPanelVM.UcDateTimePeriodVM.wToDate.Value.Date.AddDays(1).AddMilliseconds(-1);

                if (SearchPanelVM.UcDateVM.wDate != null)
                    __departDtKey = SearchPanelVM.UcDateVM.wDate.Value.Date;

                if (SearchPanelVM.UcDate2VM.wDate != null)
                    __arrivalTimeToG15nG16Key = SearchPanelVM.UcDate2VM.wDate.Value.Date;

                SearchPanelVM.UcList1VM.ItemList.Where(obj => obj.IsSelected == true).ToList().ForEach(obj => { __debitCounterRidXMLKeys.Add(new MultipleSelection<long>() { SelectionItem = long.Parse(obj.Key) }); });

                SearchPanelVM.UcList7VM.ItemList.Where(obj => obj.IsSelected == true).ToList().ForEach(obj => { __bookingStatusXMLKeys.Add(new MultipleSelection<string>() { SelectionItem = obj.Key }); });
            }
        }
        private void SetDateCustomQuery() {
            if (SearchPanelVM.SelectedItem?.Key == "BOOKINGCHECKINLST_CURRENTMONTH") {
                double _tmpDoubleVal, _tmpDoubleVal2;
                double.TryParse(((DateTime.UtcNow.Day - 1) * -1).ToString(), out _tmpDoubleVal);
                DateTime _lastDateOfMonth = new DateTime(DateTime.UtcNow.Year, DateTime.UtcNow.Month, 1).AddMonths(1).AddDays(-1);
                double.TryParse((_lastDateOfMonth.Day - DateTime.UtcNow.Day).ToString(), out _tmpDoubleVal2);

                SearchPanelVM.UcDateTimePeriodVM.wFmDate = DateTime.Now.AddDays(_tmpDoubleVal);
                SearchPanelVM.UcDateTimePeriodVM.wToDate = DateTime.Now.AddDays(_tmpDoubleVal2);
            }
            if (SearchPanelVM.SelectedItem?.Key == "BOOKINGCHECKINLST_TODAY") {
                SearchPanelVM.UcDate2VM.wDate = DateTime.Now;
            }
        }

        private SearchPanelViewModel GetSearchPanelVM() {
            var _spvm = new SearchPanelViewModel(this.FunctionCd) {
                SearchPanelModel = new List<SearchPanelModel>(),
                ItemList = new DataList<Option>(),
                SelectedItem = new Option(),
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
                    pUcList_ItemList = ReqDeptCodeLst.ToList(),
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
                    pUcList_ItemList = FollowUpDeptCodeLst.ToList(),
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
                    pName = "pSupplier",
                    pControl = SearchControl.UcList4,
                    pSeq = 8,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = SupplierLst.ToList(),
                    pUcList_ItemListName = Lang.txtQuerySupplier,
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pFlightNo",
                    pControl = SearchControl.Text2,
                    pSeq = 9,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pText_Text = Lang.txtQueryFlightNo
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pDepartDt",
                    pControl = SearchControl.Date,
                    pSeq = 10,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pDate_DateText = Lang.txtQueryDepartDt,
                    pDateIsShowDate = true
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pArrivalTimeToG15nG16",
                    pControl = SearchControl.Date2,
                    pSeq = 11,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pDate_DateText = Lang.wArrivalTimeToG17G18,
                    pDateIsShowDate = true
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pOrderNo",
                    pControl = SearchControl.Text3,
                    pSeq = 13,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pText_Text = Lang.txtQueryOrderNo
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pVIPRoom",
                    pControl = SearchControl.UcList5,
                    pSeq = 14,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = VIPRoomLst.ToList(),
                    pUcList_ItemListName = Lang.txtQueryVIPRoom,
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pPaymentMethod",
                    pControl = SearchControl.UcList6,
                    pSeq = 15,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = PaymentMethodLst.ToList(),
                    pUcList_ItemListName = Lang.txtQueryPaymentMethod,
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pBookingStatusXML",
                    pControl = SearchControl.UcList7,
                    pUcList_ItemListName = Lang.txtQueryBookingStatus,
                    pVisibility = true,
                    pSeq = 16,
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
                    pControl = SearchControl.UcList8,
                    pUcList_ItemListName = Lang.txtVisibleColumn,
                    pVisibility = true,
                    pSeq = 17,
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
            CustomQueryData.VisibleColumn.PropertyChanged -= OnUcList8VMItemPropertyChanged;
            CustomQueryData.VisibleColumn.PropertyChanged += OnUcList8VMItemPropertyChanged;
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, SearchPanelVM, LoginInfo.wUsrSysLang, typeof(GetCheckInServiceLstResult));

            //Avoid repeating property change after StartLoadingCustomQueryView
            SearchPanelVM.PropertyChanged -= SPVM_PropertyChanged;
            SearchPanelVM.PropertyChanged += SPVM_PropertyChanged;

            if (SearchPanelVM.ItemList.Where(obj => obj.IsSelected).FirstOrDefault() != null)
                AddPropertyChangedForColumnCheckBox();

            SortedCustomQueryColumn = CustomQueryData.SortedColumn;
            SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
            SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

            GetFilterResult(SearchPanelVM.ItemList.Where(obj => obj.IsSelected).FirstOrDefault() == null);
        }

        /// <summary>
        /// Method AddPropertyChangedForColumnCheckBox add handler for all check boxes
        /// </summary>
        private void AddPropertyChangedForColumnCheckBox() {
            try {
                foreach (Option _item in SearchPanelVM.UcList8VM.ItemList.ToList()) {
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
                CustomQueryData.StartLoadingCustomQueryView(false, FunctionCd, SearchPanelVM, LoginInfo.wUsrSysLang, typeof(GetCheckInServiceLstResult), "", 0, (sender as Option).Key);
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