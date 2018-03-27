using CRM.Booking.BookingService;
using CRM.Booking.Service;
using CRM.Booking.View;
using CRM.Share.Global.Constants;
using CRM.Share.Helper;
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

    internal class BookingTravelPackageLstViewModel : ViewModelBase {
        #region CLEANUP
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (UcPagerVM != null) {
                UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                UcPagerVM.Cleanup();
            }
            SearchPanelVM.Cleanup();
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<BookingTravelPackageLstViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion CLEANUP

        #region PRIVATE VARIABLES
        private DateTime? __endDtKey;
        private DateTime? __fromDebitDtKey = DateTime.MinValue;
        private DateTime? __startDtKey;
        private DateTime? __toDebitDtKey = DateTime.MaxValue;
        private IBookingRepository __repository;
        private List<MultipleSelection<long>> __debitCounterRidXMLKeys;
        private List<MultipleSelection<string>> __bookingStatusXMLKeys;
        private long? __travelAgencyRidKey = 0;
        private string __debitAgentCodeInKey = string.Empty;
        private string __deptCdKey = string.Empty;
        private string __destCdKey = string.Empty;
        private string __followUpDeptCodeKey = string.Empty;
        private string __nonceGuid = Guid.NewGuid().ToString();
        private string __orderNoKey = string.Empty;
        private string __paymentMethodKey = string.Empty;
        private string __pkgTypeCdKey = string.Empty;
        private string __refNoKey = string.Empty;
        private string __reqAgentCodeInKey = string.Empty;
        private string __reqDeptCodeKey = string.Empty;
        #endregion PRIVATE VARIABLES

        #region PROPERTY        
        private ActionBookingTravelPackageRt __actionBookingTravelPackageResultData;
        public ActionBookingTravelPackageRt ActionBookingTravelPackageResultData {
            get { return __actionBookingTravelPackageResultData; }
            set { Set(() => ActionBookingTravelPackageResultData, ref __actionBookingTravelPackageResultData, value); }
        }

        private bool __isReturnBusy = false;
        public bool IsReturnBusy {
            get { return __isReturnBusy; }
            set { Set(() => IsReturnBusy, ref __isReturnBusy, value); }
        }

        private DataList<Option> __cityLst;
        public DataList<Option> CityLst {
            get { return __cityLst; }
            set { Set(() => CityLst, ref __cityLst, value); }
        }

        private DataList<Option> __followUpDeptCodeLst;
        public DataList<Option> FollowUpDeptCodeLst {
            get { return __followUpDeptCodeLst; }
            set { Set(() => FollowUpDeptCodeLst, ref __followUpDeptCodeLst, value); }
        }

        private DataList<Option> __paymentMethodLst;
        public DataList<Option> PaymentMethodLst {
            get { return __paymentMethodLst; }
            set { Set(() => PaymentMethodLst, ref __paymentMethodLst, value); }
        }

        private DataList<Option> __pkgTypeCdLst;
        public DataList<Option> PkgTypeCdLst {
            get { return __pkgTypeCdLst; }
            set { Set(() => PkgTypeCdLst, ref __pkgTypeCdLst, value); }
        }

        private DataList<Option> __reqDeptCodeLst;
        public DataList<Option> ReqDeptCodeLst {
            get { return __reqDeptCodeLst; }
            set { Set(() => ReqDeptCodeLst, ref __reqDeptCodeLst, value); }
        }

        private DataList<Option> __serviceCounterLst;
        public DataList<Option> ServiceCounterLst {
            get { return __serviceCounterLst; }
            set { Set(() => ServiceCounterLst, ref __serviceCounterLst, value); }
        }

        private DataList<Option> __travelAgencyLst;
        public DataList<Option> TravelAgencyLst {
            get { return __travelAgencyLst; }
            set { Set(() => TravelAgencyLst, ref __travelAgencyLst, value); }
        }

        private ICommand __editGrid;
        public ICommand editGrid {
            get { return __editGrid ?? (__editGrid = new RelayCommand<object>((param) => EditData(param))); }
        }

        private ICommand __removeBooking;
        public ICommand removeBooking {
            get { return __removeBooking ?? (__removeBooking = new RelayCommand<object>((param) => RemoveBooking(param))); }
        }

        private ICommand __sendSMS;
        public ICommand sendSMS {
            get { return __sendSMS ?? (__sendSMS = new RelayCommand<object>((param) => SendSMS(param))); }
        }

        private ObservableCollection<GetBookingTravelPackageLstResult> __BookingTravelPackageData;
        public ObservableCollection<GetBookingTravelPackageLstResult> BookingTravelPackageData {
            get { return __BookingTravelPackageData; }
            set { Set(() => BookingTravelPackageData, ref __BookingTravelPackageData, value); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }

        //Search Panel Binding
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

        private UcPagerViewModel __UcPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (__UcPagerVM == null) {
                    __UcPagerVM = new UcPagerViewModel {
                        PageSize = 100,
                        PageNum = 1
                    };
                    __UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return __UcPagerVM;
            }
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
        #endregion Custom Query
        #endregion PROPERTY

        #region CONSTRUCTOR
        public BookingTravelPackageLstViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
        }
        #endregion CONSTRUCTOR

        #region OVERRIDE FUNCTIONS
        public override bool Before_SearchCommand() {
            return base.Before_SearchCommand();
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

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteData(pParam.bData as GetBookingTravelPackageLstResult);
        }

        public async override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bData = BookingTravelPackageData, bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
            CreatePopup(typeof(BookingTravelPackageDtlView), "", _param, true, ActionType.INSERT);
            this.IsBusy = true;
            await this.LoadData();
            this.IsBusy = false;
        }

        public async override void Run_ResetCommand() {
            SearchPanelVM?.Reset();
            #region Custom Query
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, SearchPanelVM, LoginInfo.wUsrSysLang, typeof(GetBookingTravelPackageLstResult));

            SortedCustomQueryColumn = CustomQueryData.SortedColumn;
            SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
            SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

            GetFilterResult(SearchPanelVM.ItemList.FirstOrDefault(obj => obj.IsSelected) == null);
            #endregion Custom Query

            this.IsBusy = true;
            await this.LoadData();
            this.IsBusy = false;
        }

        public override void Run_SearchCommand() {
            SearchStr = SearchPanelVM.GetSearchStr();
            GetFilterResult(false);
            UcPagerVM.PageNum = 1;
            //LoadData(); This command is run inside __UcPagerVM Property Changed.
            base.Run_SearchCommand();
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.BOOKINGTRAVELPACKAGELST;
            ModuleTitle = "BOOKINGTRAVELPACKAGELST";
            TitleName = Lang.typeBOOKINGTRAVELPACKAGELST_Core;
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
                    await this.LoadData();
                    this.IsBusy = false;
                    break;
            }
        }
        #endregion EVENTS

        #region ASYNC CALLS
        private async Task LoadData() {
            try {
                var _rp = await Task.Factory.StartNew(() => this.LoadData(UcPagerVM.PageNum, UcPagerVM.PageSize));
                var list = this.LoadDataCallback(_rp);
                if (list?.Length > 0) {
                    BookingTravelPackageData = new ObservableCollection<GetBookingTravelPackageLstResult>(list);
                    UcPagerVM.RecordCount = list.FirstOrDefault()?.wRecordCount ?? 0;

                    SearchPanelVM?.ShowShortSearchPanel();
                } else {
                    BookingTravelPackageData?.Clear();
                    UcPagerVM.RecordCount = 0;
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }
        private GetBookingTravelPackageLstRp LoadData(int pageNum, int pageSize) {
            var request = new GetBookingTravelPackageRt() {
                pRefNo = __refNoKey,
                pFromDebitDt = __fromDebitDtKey,
                pToDebitDt = __toDebitDtKey,
                pDebitCounterRidXML = __debitCounterRidXMLKeys.ToArray(),
                pReqDeptCode = __reqDeptCodeKey,
                pFollowUpDeptCode = __followUpDeptCodeKey,
                pDebitAgentCodeIn = __debitAgentCodeInKey,
                pReqAgentCodeIn = __reqAgentCodeInKey,
                pTravelAgencyRid = __travelAgencyRidKey,
                pDeptCd = __deptCdKey,
                pPaymentMethod = __paymentMethodKey,
                pStartDt = __startDtKey,
                pEndDt = __endDtKey,
                pDestCd = __destCdKey,
                pPkgTypeCd = __pkgTypeCdKey,
                pBookingStatusXML = __bookingStatusXMLKeys.ToArray(),
                pSort = SortedCustomQueryColumn,
                bLangCd = LoginInfo.wUsrSysLang,
                bPageNum = pageNum,
                bPageSize = pageSize,
                bIp = LoginInfo.wCurrentIp,
                pFromDebitDate = __fromDebitDtKey?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME),
                pToDebitDate = __toDebitDtKey?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME),
                pStartDate = __startDtKey?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME),
                pEndDate = __endDtKey?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME)
            };

            return __repository.GetBookingTravelPackageLst(request);
        }
        private GetBookingTravelPackageLstResult[] LoadDataCallback(GetBookingTravelPackageLstRp rp) {
            GetBookingTravelPackageLstResult[] list = null;

            if (rp.msg == "OK") {
                if (rp.wLst?.Length > 0) {
                    list = rp.wLst;

                    string _sort = UcPagerVM.SortParam ?? string.Empty;
                    if (!string.IsNullOrEmpty(_sort)) {
                        if (_sort.IndexOf("|wRefNo_DESC|") == 0) {//wRefNo
                            list = list.OrderByDescending(s => s.wRefNo).ToArray();
                        } else if (_sort.IndexOf("|wRefNo|") == 0) {
                            list = list.OrderBy(s => s.wRefNo).ToArray();
                        } else if (_sort.IndexOf("|wPackageTypeName_DESC|") == 0) {//wPackageTypeName
                            list = list.OrderByDescending(s => s.wPkgTypeCd).ToArray();
                        } else if (_sort.IndexOf("|wPackageTypeName|") == 0) {//wPackageTypeName
                            list = list.OrderBy(s => s.wPkgTypeCd).ToArray();
                        } else if (_sort.IndexOf("|wDeptName_DESC|") == 0) { //wDeptName
                            list = list.OrderByDescending(s => s.wDeptCd).ToArray();
                        } else if (_sort.IndexOf("|wDeptName|") == 0) {//wDeptName
                            list = list.OrderBy(s => s.wDeptCd).ToArray();
                        } else if (_sort.IndexOf("|wDestName_DESC|") == 0) { //wDestName
                            list = list.OrderByDescending(s => s.wDestCd).ToArray();
                        } else if (_sort.IndexOf("|wDestName|") == 0) {//wDestName
                            list = list.OrderBy(s => s.wDestCd).ToArray();
                        } else if (_sort.IndexOf("|wStartDate_DESC|") == 0) { //wDebitClient
                            list = list.OrderByDescending(s => s.wStartDt).ToArray();
                        } else if (_sort.IndexOf("|wStartDate|") == 0) { //wStartDate
                            list = list.OrderBy(s => s.wStartDt).ToArray();
                        } else if (_sort.IndexOf("|wEndDate_DESC|") == 0) { //wPaymentMethod
                            list = list.OrderByDescending(s => s.wEndDt).ToArray();
                        } else if (_sort.IndexOf("|wEndDate|") == 0) { //wEndDate
                            list = list.OrderBy(s => s.wEndDt).ToArray();
                        } else if (_sort.IndexOf("|wTotalAmt_DESC|") == 0) {//wTotalAmt
                            list = list.OrderByDescending(s => s.wTotalAmt).ToArray();
                        } else if (_sort.IndexOf("|wTotalAmt|") == 0) {//wTotalAmt
                            list = list.OrderBy(s => s.wTotalAmt).ToArray();
                        } else if (_sort.IndexOf("|wUpdByCName_DESC|") == 0) { //wUpdByCName
                            list = list.OrderByDescending(s => s.wUpdByCName).ToArray();
                        } else if (_sort.IndexOf("|wUpdByCName|") == 0) { //wUpdByCName
                            list = list.OrderBy(s => s.wUpdByCName).ToArray();
                        } else if (_sort.IndexOf("|wCrtDt_DESC|") == 0) { //wCrtDt
                            list = list.OrderByDescending(s => s.wCrtDt).ToArray();
                        } else if (_sort.IndexOf("|wCrtDt|") == 0) {//wCrtDt
                            list = list.OrderBy(s => s.wCrtDt).ToArray();
                        } else if (_sort.IndexOf("|wCurrCode_DESC|") == 0) { //wCurrCode
                            list = list.OrderByDescending(s => s.wCurrCode).ToArray();
                        } else if (_sort.IndexOf("|wCurrCode|") == 0) {//wCurrCode
                            list = list.OrderBy(s => s.wCurrCode).ToArray();
                        } else if (_sort.IndexOf("|TravelPackageStatusName_DESC|") == 0) { //TravelPackageStatusName
                            list = list.OrderByDescending(s => s.wBookingStatus).ToArray();
                        } else if (_sort.IndexOf("|TravelPackageStatusName|") == 0) {//TravelPackageStatusName
                            list = list.OrderBy(s => s.wBookingStatus).ToArray();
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
        public async override void Run_ListViewExportAllCommand(object pListView) {
            try {
                this.IsBusy = true;
                var _rp = await Task.Factory.StartNew(() => this.LoadData(1, int.MaxValue));
                var list = this.LoadDataCallback(_rp);
                if (list?.Length > 0)
                    ExportToExcel.ExportFromListView<GetBookingTravelPackageLstResult>(pListView as ListView, list);
                base.Run_ListViewExportAllCommand(pListView);
            } catch (Exception e) {
                ShowMessage(DialogType.Error, e.Message);
            } finally {
                this.IsBusy = false;
            }
        }
        #endregion ASYNC CALLS

        #region PRIVATE FUNCTIONS
        private async void EditData(object pRecord) {
            GetBookingTravelPackageLstResult _rec = pRecord as GetBookingTravelPackageLstResult;
            ModelBase _param = new ModelBase() { bData = _rec, bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd, bRowID = _rec.wBookingRid };
            CreatePopup(typeof(BookingTravelPackageDtlView), "", _param, true, _param.bActionType);
            this.IsBusy = true;
            await this.LoadData();
            this.IsBusy = false;
        }

        private void GetFilterResult(bool pIsInit) {
            __bookingStatusXMLKeys = new List<MultipleSelection<string>>();
            __debitAgentCodeInKey = null;
            __debitCounterRidXMLKeys = new List<MultipleSelection<long>>();
            __deptCdKey = null;
            __destCdKey = null;
            __endDtKey = null;
            __followUpDeptCodeKey = null;
            __fromDebitDtKey = null;
            __orderNoKey = null;
            __paymentMethodKey = null;
            __pkgTypeCdKey = null;
            __refNoKey = null;
            __reqAgentCodeInKey = null;
            __reqDeptCodeKey = null;
            __startDtKey = null;
            __toDebitDtKey = null;
            __travelAgencyRidKey = null;

            if (!pIsInit) {
                __debitAgentCodeInKey = SearchPanelVM.UcAgentCodeVM.wAgentCodeIn;
                __followUpDeptCodeKey = SearchPanelVM.UcList3VM.Key;
                __orderNoKey = SearchPanelVM.wText2;
                __paymentMethodKey = SearchPanelVM.UcList6VM.Key;
                __refNoKey = SearchPanelVM.wText1;
                __reqAgentCodeInKey = SearchPanelVM.UcAgentCodeVM2.wAgentCodeIn;
                __reqDeptCodeKey = SearchPanelVM.UcList2VM.Key;
                __travelAgencyRidKey = long.Parse(SearchPanelVM.UcList4VM.Key);
                __deptCdKey = SearchPanelVM.UcList5VM.Key;
                __destCdKey = SearchPanelVM.UcList7VM.Key;
                __pkgTypeCdKey = SearchPanelVM.UcList8VM.Key;

                if (SearchPanelVM.UcDateTimePeriodVM.wFmDate != null)
                    __fromDebitDtKey = SearchPanelVM.UcDateTimePeriodVM.wFmDate.Value.Date;

                if (SearchPanelVM.UcDateTimePeriodVM.wToDate != null)
                    __toDebitDtKey = SearchPanelVM.UcDateTimePeriodVM.wToDate.Value.Date.AddDays(1).AddMilliseconds(-1);

                if (SearchPanelVM.UcDateVM.wDate != null)
                    __startDtKey = SearchPanelVM.UcDateVM.wDate.Value.Date;

                if (SearchPanelVM.UcDate2VM.wDate != null)
                    __endDtKey = SearchPanelVM.UcDate2VM.wDate.Value.Date;

                SearchPanelVM.UcList1VM.ItemList.Where(obj => obj.IsSelected == true).ToList().ForEach(obj => { __debitCounterRidXMLKeys.Add(new MultipleSelection<long>() { SelectionItem = long.Parse(obj.Key) }); });

                SearchPanelVM.UcList9VM.ItemList.Where(obj => obj.IsSelected == true).ToList().ForEach(obj => { __bookingStatusXMLKeys.Add(new MultipleSelection<string>() { SelectionItem = obj.Key }); });
            }
        }
        private async Task LoadSearchPanelData() {
            try {
                DataList<Option> _serviceCounterLst = null;
                DataList<Option> _departmentLst = null;
                DataList<Option> _travelAgencyLst = null;
                DataList<Option> _cityLst = null;
                DataList<Option> _paymentMethodLst = null;
                DataList<Option> _pkgTypeCdLst = null;
                ObservableCollection<Option> _statusLst = null;

                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                        () => _serviceCounterLst = this.LoadServiceCounter(),
                        () => _departmentLst = this.LoadDepartment(),
                        () => _travelAgencyLst = this.LoadTravelAgency(),
                        () => _cityLst = this.LoadCity(),
                        () => _paymentMethodLst = this.LoadPaymentMethod(),
                        () => _pkgTypeCdLst = this.LoadPkgTypeCd(),
                        () => _statusLst = this.LoadStatus());
                });

                ServiceCounterLst = _serviceCounterLst;
                ReqDeptCodeLst = _departmentLst;
                FollowUpDeptCodeLst = _departmentLst;
                TravelAgencyLst = _travelAgencyLst;
                CityLst = _cityLst;
                PaymentMethodLst = _paymentMethodLst;
                PkgTypeCdLst = _pkgTypeCdLst;
                StatusLst = _statusLst;

                this.SearchPanelVM = this.GetSearchPanelVM();
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }
        private DataList<Option> LoadCity() {
            return new DataList<Option>(Helper.Utils.GetLookupList(CRMConstant.City));
        }

        private DataList<Option> LoadDepartment() {
            var _departmentLst = new DataList<Option>() { new Option { Title = string.Empty, Key = string.Empty } };
            if (DepartmentLst.OptionsForRealDept?.Count > 0) {
                foreach (var item in DepartmentLst.OptionsForRealDept)
                    _departmentLst.Add(new Option { Title = item.Key.Trim() + " - " + item.Title.Trim(), Key = item.Key });
            }

            return _departmentLst;
        }
        private DataList<Option> LoadPaymentMethod() {
            return new DataList<Option>(Helper.Utils.GetLookupList("PAYMENT_TYPE"));
        }

        private DataList<Option> LoadPkgTypeCd() {
            return new DataList<Option>(Helper.Utils.GetLookupList(CRMConstant.PackageType));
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
            return Helper.Utils.GetLookupList(CRMConstant.TravelPackageStatus, false);
        }
        private DataList<Option> LoadTravelAgency() {
            var _rp = __repository.GetTravelAgencyList(new GetTravelAgencyListRt() { pStatus = 'A', bLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });
            var _travelAgencyLst = new DataList<Option>() { new Option { Title = string.Empty, Key = "0" } };
            if (_rp.msg == "OK" && _rp.wLst?.Length > 0) {
                foreach (var item in _rp.wLst.Where(item => item.wIsTravelPac == 'Y'))
                    _travelAgencyLst.Add(new Option { Title = item.wCode + " - " + item.wName, Key = item.RowID.ToString() });
            }

            return _travelAgencyLst;
        }

        private async void OnDeleteData(GetBookingTravelPackageLstResult pRecord) {
            try {
                IsBusy = true;

                GetBookingTravelPackageLstResult result = pRecord;
                ActionBookingTravelPackageRt _rt = new ActionBookingTravelPackageRt();
                ActionBookingTravelPackageResultData = new ActionBookingTravelPackageRt() { bIp = LoginInfo.wCurrentIp };

                ActionBookingTravelPackageResultData.pBookingTravelPackageResult = new GetBookingTravelPackageResult();

                SetBookingTravelPackage(result);
                SetTravelPackageActivityLogForDelete(result);

                _rt = ActionBookingTravelPackageResultData;
                _rt.bActionType = 'D';
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bNonceToken = __nonceGuid;
                _rt.bIp = LoginInfo.wCurrentIp;

                await Task.Factory.StartNew(() => __repository.ActionBookingTravelPackage(_rt, ActionType.DELETE));
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Travel Package Booking Delete", ex.Message));
            } finally {
                await this.LoadData();
                this.IsBusy = true;
            }
        }

        private void RemoveBooking(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord });
            }
        }

        private void SendSMS(object pRecord) {
            try {
                GetBookingTravelPackageLstResult _rec = pRecord as GetBookingTravelPackageLstResult;
                // Send SMS
                CreatePopup(typeof(Share.View.Popup.PopupCRMSMSPreviewView), "", new ModelBase() {
                    bPageActionType = SMSTemplateType.SMS_CRM_TRAVELPACKAGEBOOKING,
                    bRowID = _rec.wBookingRid,
                    bRefNo = "SMS_CRM_TRAVELPACKAGEBOOKING"
                }, true);
                //-----------------------------------------------------------------
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Send SMS - Travel Package Booking", ex.Message));
            } finally {
                IsBusy = false;
            }
        }

        private void SetBookingTravelPackage(GetBookingTravelPackageLstResult result) {
            if (result != null) {
                ActionBookingTravelPackageResultData.pBookingTravelPackageResult.RowID = result.RowID;
                ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wStatus = 'T';
                if (!string.IsNullOrEmpty(result.wBookingStatus) && result.wBookingStatus.ToLower().Equals("c")) {
                    ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wBookingStatus = "RF";
                } else {
                    ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wBookingStatus = "CL";
                }

                ActionBookingTravelPackageResultData.pBookingResult = new SetBookingResult();
                ActionBookingTravelPackageResultData.pBookingResult.RowID = result.wBookingRid;
                //ActionBookingTravelPackageResultData.pBookingResult.wUpdBy = LoginInfo.wUserRid.GetValueOrDefault();
                ActionBookingTravelPackageResultData.pBookingResult.wUpdBy = base.UpdateUserRid ?? 0;
                ActionBookingTravelPackageResultData.pBookingResult.wCancelBy = LoginInfo.wUserRid.GetValueOrDefault();

                //ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wUpdBy = (Int64)LoginInfo.wUserRid;
                ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wUpdBy = base.UpdateUserRid ?? 0;
            }
        }

        private void SetTravelPackageActivityLogForDelete(GetBookingTravelPackageLstResult result) {
            if (result == null) {
                return;
            }
            string wCategory = string.Empty;
            if (SysInfo.mCRMDBLookup?.Count > 0) {
                foreach (var item in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "BOOKING_CATEGORY")) {
                    if (item.wTitle.ToUpper().Equals("TRAVEL PACKAGE BOOKING")) {
                        wCategory = item.wCode;
                        break;
                    }
                }
            }
            if (string.IsNullOrEmpty(wCategory)) {
                wCategory = "TRAVEL PACKAGE BOOKING";
            }
        }

        #region Custom Query
        private void SetCustomQuery() {
            CustomQueryData.VisibleColumn = new Option();
            CustomQueryData.VisibleColumn.PropertyChanged -= OnUcList10VMItemPropertyChanged;
            CustomQueryData.VisibleColumn.PropertyChanged += OnUcList10VMItemPropertyChanged;
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, SearchPanelVM, LoginInfo.wUsrSysLang, typeof(GetBookingTravelPackageLstResult));

            //Avoid repeating property change after StartLoadingCustomQueryView
            SearchPanelVM.PropertyChanged -= SPVM_PropertyChanged;
            SearchPanelVM.PropertyChanged += SPVM_PropertyChanged;

            if (SearchPanelVM.ItemList.FirstOrDefault(obj => obj.IsSelected) != null)
                AddPropertyChangedForColumnCheckBox();

            SortedCustomQueryColumn = CustomQueryData.SortedColumn;
            SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
            SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

            GetFilterResult(SearchPanelVM.ItemList.FirstOrDefault(obj => obj.IsSelected) == null);
        }
        /// <summary>
        /// Method AddPropertyChangedForColumnCheckBox add handler for all check boxes
        /// </summary>
        private void AddPropertyChangedForColumnCheckBox() {
            if (SearchPanelVM.UcList10VM?.ItemList != null) {
                foreach (var _item in SearchPanelVM.UcList10VM.ItemList) {
                    _item.PropertyChanged -= OnUcList10VMItemPropertyChanged;
                    _item.PropertyChanged += OnUcList10VMItemPropertyChanged;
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
                CustomQueryData.StartLoadingCustomQueryView(false, FunctionCd, SearchPanelVM, LoginInfo.wUsrSysLang, typeof(GetBookingTravelPackageLstResult), "", 0, (sender as Option).Key);
                if ((sender as Option).Key != "")
                    AddPropertyChangedForColumnCheckBox();

                SortedCustomQueryColumn = CustomQueryData.SortedColumn;
                SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
                SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

                GetFilterResult(false);
                UcPagerVM.PageNum = 1;
                //LoadData(); This command is run inside __UcPagerVM Property Changed.
                SearchPanelVM.RefreshLayout();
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
            var _item = sender as SearchPanelViewModel;
            if (e.PropertyName != "SelectedItem" || _item.SelectedItem == null)
                return;

            _item.SelectedItem.PropertyChanged -= OnSPVMSelectedItemPropertyChanged;
            _item.SelectedItem.PropertyChanged += OnSPVMSelectedItemPropertyChanged;
        }
        #endregion Custom Query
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
                    pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Multiple,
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
                    pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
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
                    pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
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
                    pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pDeptCd",
                    pControl = SearchControl.UcList5,
                    pSeq = 9,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = CityLst.ToList(),
                    pUcList_ItemListName = Lang.txtQueryDeptCd,
                    pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pPaymentMethod",
                    pControl = SearchControl.UcList6,
                    pSeq = 10,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = PaymentMethodLst.ToList(),
                    pUcList_ItemListName = Lang.txtQueryPaymentMethod,
                    pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pStartDt",
                    pControl = SearchControl.Date,
                    pSeq = 11,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pDate_DateText = Lang.txtQueryStartDt,
                    pDateIsShowDate = true
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pEndDt",
                    pControl = SearchControl.Date2,
                    pSeq = 12,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pDate_DateText = Lang.txtQueryEndtDt,
                    pDateIsShowDate = true
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pDestCd",
                    pControl = SearchControl.UcList7,
                    pSeq = 13,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = CityLst.ToList(),
                    pUcList_ItemListName = Lang.txtQueryDestCd,
                    pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pPkgTypeCd",
                    pControl = SearchControl.UcList8,
                    pSeq = 14,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = PkgTypeCdLst.ToList(),
                    pUcList_ItemListName = Lang.txtQueryPkgTypeCd,
                    pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pBookingStatusXML",
                    pControl = SearchControl.UcList9,
                    pUcList_ItemListName = Lang.wStatus,
                    pVisibility = true,
                    pSeq = 15,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = StatusLst.ToList(),
                    pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Multiple,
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
                    pSeq = 16,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = new List<Option>(),
                    pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Multiple,
                    pUcList_ShowType = UcListShowType.CheckBox
                });

            _spvm.UcAgentCodeVM.IsPopup = false;
            _spvm.UcAgentCodeVM.IsShowAgentRemark = false;

            _spvm.UcAgentCodeVM2.IsPopup = false;
            _spvm.UcAgentCodeVM2.IsShowAgentRemark = false;

            return _spvm;
        }
        #endregion Function PRIVATE FUNCTIONS
    }
}