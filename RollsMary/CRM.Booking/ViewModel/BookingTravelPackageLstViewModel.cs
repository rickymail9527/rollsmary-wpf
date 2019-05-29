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
    public class BookingTravelPackageLstViewModel : ViewModelBase {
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
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<BookingTravelPackageLstViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region PRIVATE VARIABLES
        private IBookingRepository __repository;

        // 刷新操作是否已執行
        private bool __isResetSearchDone = false;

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
        private DateTime? __endDtKey;
        private DateTime? __startDtKey;
        private DateTime? __fromDebitDtKey = DateTime.MinValue;
        private DateTime? __toDebitDtKey = DateTime.MaxValue;
        private List<MultipleSelection<long>> __debitCounterRidXMLKeys;
        private List<MultipleSelection<string>> __bookingStatusXMLKeys;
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
                    __ucPagerVM = new UcPagerViewModel { PageSize = 100, PageNum = 1 };
                    __ucPagerVM.PropertyChanged += UcPagerVM_PropertyChanged;
                }

                return __ucPagerVM;
            }
        }

        private ObservableCollection<GetBookingTravelPackageLstResult> __bookingTravelPkgLst;
        public ObservableCollection<GetBookingTravelPackageLstResult> BookingTravelPkgLst {
            get { return __bookingTravelPkgLst; }
            set { Set(() => BookingTravelPkgLst, ref __bookingTravelPkgLst, value); }
        }

        private ObservableCollection<Option> __cityLst;
        public ObservableCollection<Option> CityLst {
            get { return __cityLst; }
            set { Set(() => CityLst, ref __cityLst, value); }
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

        private ObservableCollection<Option> __travelPkgTypeLst;
        public ObservableCollection<Option> TravelPkgTypeLst {
            get { return __travelPkgTypeLst; }
            set { Set(() => TravelPkgTypeLst, ref __travelPkgTypeLst, value); }
        }

        private ObservableCollection<Option> __serviceCounterLst;
        public ObservableCollection<Option> ServiceCounterLst {
            get { return __serviceCounterLst; }
            set { Set(() => ServiceCounterLst, ref __serviceCounterLst, value); }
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
        #endregion

        #region ICOMMAND
        private ICommand __editBookingTravelPkgCommand;
        public ICommand EditBookingTravelPkgCommand {
            get { return __editBookingTravelPkgCommand ?? (__editBookingTravelPkgCommand = new RelayCommand<GetBookingTravelPackageLstResult>(EditBookingTravelPkg)); }
        }

        private ICommand __removeBookingTravelPkgCommand;
        public ICommand RemoveBookingTravelPkgCommand {
            get { return __removeBookingTravelPkgCommand ?? (__removeBookingTravelPkgCommand = new RelayCommand<GetBookingTravelPackageLstResult>(RemoveBookingTravelPkg)); }
        }

        private ICommand __sendSMSCommand;
        public ICommand SendSMSCommand {
            get { return __sendSMSCommand ?? (__sendSMSCommand = new RelayCommand<GetBookingTravelPackageLstResult>(SendSMS)); }
        }
        #endregion

        #region CONSTRUCTOR
        public BookingTravelPackageLstViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.BOOKINGTRAVELPACKAGELST;
            ModuleTitle = "BOOKINGTRAVELPACKAGELST";
            TitleName = Lang.typeBOOKINGTRAVELPACKAGELST_Core;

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
            this.SearchPanelVM.ShowShortSearchPanel();

            this.IsBusy = false;

            Run_Base_Command(CommandLst.SearchCommand);
        }

        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
            CreatePopup(typeof(BookingTravelPackageDtlView), string.Empty, _param, true, ActionType.INSERT);

            Run_Base_Command(CommandLst.SearchCommand);
        }

        public override void Run_ResetCommand() {
            this.__isResetSearchDone = false;

            SearchPanelVM.Reset();

            this.ResetCustomQuery();

            // 如果ResetCustomQuery（觸發OnSPVMSelectedItemPropertyChanged）已經搜索過一次，就不再進行搜索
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

                var _rp = await Task.Factory.StartNew(() => this.LoadData(1, int.MaxValue));
                var list = this.LoadDataCallback(_rp);
                if (list?.Length > 0)
                    ExportToExcel.ExportFromListView<GetBookingTravelPackageLstResult>(pListView as ListView, list);
            } catch (Exception e) {
                ShowMessage(DialogType.Error, e.Message);
            } finally {
                this.IsBusy = false;
            }
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteBookingTravelPkg(pParam.bData as GetBookingTravelPackageLstResult);
        }
        #endregion

        #region PROPERTY CHANGED EVENTS
        private async void UcPagerVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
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

        #region LOADDROPDOWN
        private async Task LoadSearchPanelData() {
            try {
                ObservableCollection<Option> _departmentLst = null;
                ObservableCollection<Option> _travelAgencyLst = null;
                ObservableCollection<Option> _serviceCounterLst = null;
                ObservableCollection<Option> _cityLst = null;
                ObservableCollection<Option> _paymentMethodLst = null;
                ObservableCollection<Option> _travelPkgTypeLst = null;
                ObservableCollection<Option> _bookingStatusLst = null;

                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                        () => Thread.Sleep(500), // 此處要加個延時，否則線程切換會導致界面卡比較長時間
                        () => _departmentLst = this.LoadDepartment(),
                        () => _travelAgencyLst = this.LoadTravelAgency(),
                        () => _serviceCounterLst = this.LoadServiceCounter(),
                        () => _cityLst = Helper.Utils.GetLookupList(CRMConstant.City),
                        () => _paymentMethodLst = Helper.Utils.GetLookupList("PAYMENT_TYPE"),
                        () => _travelPkgTypeLst = Helper.Utils.GetLookupList(CRMConstant.PackageType),
                        () => _bookingStatusLst = Helper.Utils.GetLookupList(CRMConstant.TravelPackageStatus, false));
                });

                DepartmentLst = _departmentLst;
                TravelAgencyLst = _travelAgencyLst;
                ServiceCounterLst = _serviceCounterLst;
                CityLst = _cityLst;
                PaymentMethodLst = _paymentMethodLst;
                TravelPkgTypeLst = _travelPkgTypeLst;
                BookingStatusLst = _bookingStatusLst;

                this.SearchPanelVM = this.GetSearchPanelVM();
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private ObservableCollection<Option> LoadDepartment() {
            var _departmentLst = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = string.Empty } };
            _departmentLst.AddRange(RollsMary.Share.Global.OptionLst.DepartmentLst.OptionsForRealDept?.Select(item => new Option { Title = item.Key.Trim() + " - " + item.Title.Trim(), Key = item.Key }));

            return _departmentLst;
        }

        private ObservableCollection<Option> LoadServiceCounter() {
            var _serviceCounterLst = new ObservableCollection<Option>();
            _serviceCounterLst.AddRange(SysInfo.mServiceCounter?.Select(item => new Option { Title = item.wCode + " - " + item.wName, Key = item.RowID.ToString() }));

            return _serviceCounterLst;
        }

        private ObservableCollection<Option> LoadTravelAgency() {
            return CRM.Share.Global.OptionLst.TravelAgencyList.GetTravelPkgTravelAgencyLst(true);
        }
        #endregion

        #region LOADBOOKING
        private async Task LoadData() {
            try {
                var _rp = await Task.Factory.StartNew(() => this.LoadData(UcPagerVM.PageNum, UcPagerVM.PageSize));
                var list = this.LoadDataCallback(_rp);
                if (list?.Length > 0) {
                    BookingTravelPkgLst = new ObservableCollection<GetBookingTravelPackageLstResult>(list);
                    UcPagerVM.RecordCount = list.First().wRecordCount ?? 0;

                    SearchPanelVM.ShowShortSearchPanel();
                } else {
                    BookingTravelPkgLst?.Clear();
                    UcPagerVM.RecordCount = 0;
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private GetBookingTravelPackageLstRp LoadData(int pageNum, int pageSize) {
            var request = new GetBookingTravelPkgLstRt() {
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
                bSort = SortedCustomQueryColumn,
                bPageNum = pageNum,
                bPageSize = pageSize,
                bLangCd = LoginInfo.wUsrSysLang,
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

        #endregion

        #region PRIVATE FUNCTIONS
        private async void EditBookingTravelPkg(GetBookingTravelPackageLstResult rseult) {
            var _param = new ModelBase() {
                bRowID = rseult.wBookingRid,
                bActionType = ActionType.UPDATE,
                bFunctionCd = FunctionCd
            };
            CreatePopup(typeof(BookingTravelPackageDtlView), string.Empty, _param, true, _param.bActionType);

            this.IsBusy = true;
            await this.LoadData();
            this.IsBusy = false;
        }

        private void RemoveBookingTravelPkg(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord });
            }
        }

        private async void OnDeleteBookingTravelPkg(GetBookingTravelPackageLstResult result) {
            if (result?.RowID > 0 && result?.wBookingRid > 0) {
                try {
                    // Check經手人，如果沒有，提示經手人錯誤
                    long _wUpdBy = base.UpdateUserRid.GetValueOrDefault(0);
                    if (_wUpdBy <= 0) {
                        throw new ArgumentException(Lang.global_msgMissActionCode);
                    } else {
                        this.IsBusy = true;

                        var _rt = new ActionBookingTravelPkgRt() {
                            bActionType = 'D',
                            bNonceToken = __nonceGuid,
                            bMainCompNo = LoginInfo.wCompMainNo,
                            bIp = LoginInfo.wCurrentIp
                        };

                        _rt.pBookingResult = SetBookingResult(result, _wUpdBy);
                        _rt.pBookingTravelPkgResult = SetBookingTravelPackageResult(result, _wUpdBy);

                        var _rp = await Task.Factory.StartNew(() => __repository.ActionBookingTravelPackage(_rt, ActionType.DELETE));
                        if (_rp.msg != "OK") {
                            ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Travel Package Booking", ActionType.DELETE.ToString(), _rp.msg));
                        } else {
                            await this.LoadData();
                        }
                    }
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Travel Package Booking", e.Message));
                } finally {
                    this.IsBusy = true;
                }
            }
        }

        private SetBookingResult SetBookingResult(GetBookingTravelPackageLstResult result, long pUpdBy) {
            return result == null ? null : new SetBookingResult {
                RowID = result.wBookingRid,
                wUpdBy = pUpdBy,
                wCancelBy = pUpdBy,
                wBookingStatus = "DL"
            };
        }

        private GetBookingTravelPackageResult SetBookingTravelPackageResult(GetBookingTravelPackageLstResult result, long pUpdBy) {
            return result == null ? null : new GetBookingTravelPackageResult {
                RowID = result.RowID,
                wBookingRid = result.wBookingRid,
                wBookingStatus = string.Compare(result.wBookingStatus, "C", true) == 0 ? "RF" : "CL",
                wOldBookingStatus = result.wBookingStatus,
                wStatus = 'T',
                wUpdBy = pUpdBy,
                wUpdDt = RollsMary.Share.Utils.Now
            };
        }

        private void SendSMS(GetBookingTravelPackageLstResult result) {
            try {
                CreatePopup(typeof(Share.View.Popup.PopupCRMSMSPreviewView), string.Empty, new ModelBase() {
                    bPageActionType = result.wBookingStatus == "RF" ? SMSTemplateType.SMS_CRM_TRAVELPACKAGEBOOKING_REFUND : SMSTemplateType.SMS_CRM_TRAVELPACKAGEBOOKING,
                    bRowID = result.wBookingRid,
                    bRefNo = "SMS_CRM_TRAVELPACKAGEBOOKING"
                }, true);
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Send SMS - Travel Package Booking", e.Message));
            } finally {
                IsBusy = false;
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
                    pUcList_ItemList = TravelAgencyLst.ToList(),
                    pUcList_ItemListName = Lang.txtQueryTravelAgencyRidByName,
                    pUcList_SelectionMode = SelectionMode.Single,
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
                    pUcList_SelectionMode = SelectionMode.Single,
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
                    pUcList_SelectionMode = SelectionMode.Single,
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
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pPkgTypeCd",
                    pControl = SearchControl.UcList8,
                    pSeq = 14,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = TravelPkgTypeLst.ToList(),
                    pUcList_ItemListName = Lang.txtQueryPkgTypeCd,
                    pUcList_SelectionMode = SelectionMode.Single,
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
                    pSeq = 16,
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

        #region Custom Query
        private void SetCustomQuery() {
            CustomQueryData.VisibleColumn = new Option();
            CustomQueryData.VisibleColumn.PropertyChanged -= OnUcList10VMItemPropertyChanged;
            CustomQueryData.VisibleColumn.PropertyChanged += OnUcList10VMItemPropertyChanged;
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, SearchPanelVM, LoginInfo.wUsrSysLang, typeof(GetBookingTravelPackageLstResult));

            //Avoid repeating property change after StartLoadingCustomQueryView
            SearchPanelVM.PropertyChanged -= SPVM_PropertyChanged;
            SearchPanelVM.PropertyChanged += SPVM_PropertyChanged;

            if (SearchPanelVM.ItemList.FirstOrDefault(x => x.IsSelected) != null)
                AddPropertyChangedForColumnCheckBox();

            SortedCustomQueryColumn = CustomQueryData.SortedColumn;
            SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
            SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

            GetFilterResult(SearchPanelVM.ItemList.FirstOrDefault(x => x.IsSelected) == null);
        }

        private void ResetCustomQuery() {
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, SearchPanelVM, LoginInfo.wUsrSysLang, typeof(GetBookingTravelPackageLstResult));

            SortedCustomQueryColumn = CustomQueryData.SortedColumn;
            SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
            SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

            GetFilterResult(SearchPanelVM.ItemList.FirstOrDefault(x => x.IsSelected) == null);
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

                SearchPanelVM.RefreshLayout();

                Run_Base_Command(CommandLst.SearchCommand);
                this.__isResetSearchDone = true;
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
        #endregion
    }
}