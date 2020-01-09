using CRM.Booking.BookingService;
using CRM.Booking.Service;
using CRM.Booking.View;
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
    public class TourGuideLstViewModel : ViewModelBase {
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
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<TourGuideLstViewModel>(TypeKey);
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
        private string __nonceGuid = Guid.NewGuid().ToString();
        private string __orderNoKey = string.Empty;
        private string __paymentMethodKey = string.Empty;
        private string __refNoKey = string.Empty;
        private string __regionKey = string.Empty;
        private string __reqAgentCodeInKey = string.Empty;
        private string __reqDeptCodeKey = string.Empty;
        private DateTime? __endtDtKey;
        private DateTime? __startDtKey;
        private DateTime? __fromDebitDtKey = DateTime.MinValue;
        private DateTime? __toDebitDtKey = DateTime.MaxValue;
        private List<MultipleSelection<long>> __debitCounterRidXMLKeys;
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
                    __ucPagerVM = new UcPagerViewModel() { PageNum = 1, PageSize = 100 };
                    __ucPagerVM.PropertyChanged += UcPagerVM_PropertyChanged;
                }

                return __ucPagerVM;
            }
        }

        private ObservableCollection<GetBookingTourGuideLstResult> __bookingTourLst;
        public ObservableCollection<GetBookingTourGuideLstResult> BookingTourLst {
            get { return __bookingTourLst; }
            set { Set(() => BookingTourLst, ref __bookingTourLst, value); }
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

        private ObservableCollection<Option> __serviceCounterLst;
        public ObservableCollection<Option> ServiceCounterLst {
            get { return __serviceCounterLst; }
            set { Set(() => ServiceCounterLst, ref __serviceCounterLst, value); }
        }

        private ObservableCollection<Option> __regionLst;
        public ObservableCollection<Option> RegionLst {
            get { return __regionLst; }
            set { Set(() => RegionLst, ref __regionLst, value); }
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
        private ICommand __editBookingTourCommand;
        public ICommand EditBookingTourCommand {
            get { return __editBookingTourCommand ?? (__editBookingTourCommand = new RelayCommand<GetBookingTourGuideLstResult>(EditBookingTour)); }
        }

        private ICommand __removeBookingTourCommand;
        public ICommand RemoveBookingTourCommand {
            get { return __removeBookingTourCommand ?? (__removeBookingTourCommand = new RelayCommand<GetBookingTourGuideLstResult>(RemoveBookingTour)); }
        }

        private ICommand __sendSMSCommand;
        public ICommand SendSMSCommand {
            get { return __sendSMSCommand ?? (__sendSMSCommand = new RelayCommand<GetBookingTourGuideLstResult>(SendSMS)); }
        }
        #endregion

        #region CONSTRUCTOR
        public TourGuideLstViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE FUNCTIONS
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.TOURGUIDELST;
            ModuleTitle = "TOURGUIDELST";
            TitleName = Lang.typeTOURGUIDE_Core;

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
            ModelBase _param = new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.TOURGUIDEDTL };
            CreatePopup(typeof(TourGuideDtlView), string.Empty, _param, true, ActionType.INSERT);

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

        public override async void Run_ListViewExportAllCommand(object pListView) {
            try {
                this.IsBusy = true;

                var _rp = await Task.Run(() => this.LoadData(1, int.MaxValue));
                var list = this.LoadDataCallback(_rp);
                if (list?.Length > 0)
                    ExportToExcel.ExportFromListView<GetBookingTourGuideLstResult>(pListView as ListView, list);
            } catch (Exception e) {
                ShowMessage(DialogType.Error, e.Message);
            } finally {
                this.IsBusy = false;
            }
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteBookingTour(pParam.bData as GetBookingTourGuideLstResult);
        }
        #endregion

        #region EVENTS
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
        #endregion EVENTS

        #region ASYNC CALLS
        private async Task LoadSearchPanelData() {
            try {
                ObservableCollection<Option> _serviceCounterLst = null;
                ObservableCollection<Option> _departmentLst = null;
                ObservableCollection<Option> _travelAgencyLst = null;
                ObservableCollection<Option> _regionLst = null;
                ObservableCollection<Option> _paymentMethodLst = null;
                ObservableCollection<Option> _bookingStatusLst = null;

                await Task.Run(() => {
                    Parallel.Invoke(
                        () => Thread.Sleep(500), // 此處要加個延時，否則線程切換會導致界面卡比較長時間
                        () => _regionLst = Helper.Utils.GetLookupList("REGION", true, true),
                        () => _paymentMethodLst = Helper.Utils.GetLookupList("PAYMENT_TYPE", true),
                        () => _bookingStatusLst = Helper.Utils.GetLookupList("TOUR_GUIDE_STATUS", false),
                        () => _serviceCounterLst = this.LoadServiceCounter(),
                        () => _departmentLst = this.LoadDepartment(),
                        () => _travelAgencyLst = this.LoadTravelAgency());
                });

                ServiceCounterLst = _serviceCounterLst;
                DepartmentLst = _departmentLst;
                TravelAgencyLst = _travelAgencyLst;
                RegionLst = _regionLst;
                PaymentMethodLst = _paymentMethodLst;
                BookingStatusLst = _bookingStatusLst;

                this.SearchPanelVM = this.GetSearchPanelVM();
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private ObservableCollection<Option> LoadDepartment() {
            var _list = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = string.Empty } };
            _list.AddRange(RollsMary.Share.Global.OptionLst.DepartmentLst.OptionsForRealDept?.Select(item => new Option { Title = item.Key.Trim() + " - " + item.Title.Trim(), Key = item.Key }));

            return _list;
        }

        private ObservableCollection<Option> LoadServiceCounter() {
            var _list = new ObservableCollection<Option>();
            _list.AddRange(SysInfo.mServiceCounter?.Select(item => new Option { Title = item.wCode + " - " + item.wName, Key = item.RowID.ToString() }));

            return _list;
        }

        private ObservableCollection<Option> LoadTravelAgency() {
            return CRM.Share.Global.OptionLst.TravelAgencyList.GetTourGuideTravelAgencyLst(true);
        }

        private async Task LoadData() {
            try {
                var _rp = await Task.Run(() => this.LoadData(UcPagerVM.PageNum, UcPagerVM.PageSize));
                var list = this.LoadDataCallback(_rp);
                if (list?.Length > 0) {
                    BookingTourLst = new ObservableCollection<GetBookingTourGuideLstResult>(list);
                    UcPagerVM.RecordCount = BookingTourLst.First()?.wRecordCount ?? 0;

                    SearchPanelVM.ShowShortSearchPanel();
                } else {
                    BookingTourLst?.Clear();
                    UcPagerVM.RecordCount = 0;
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private GetBookingTourGuideLstRp LoadData(int pPageNum, int pPageSize) {
            var _rt = new GetBookingTourGuideLstRt() {
                pRefNo = __refNoKey,
                pFromDebitDt = __fromDebitDtKey,
                pToDebitDt = __toDebitDtKey,
                pDebitCounterRidXML = __debitCounterRidXMLKeys.ToArray(),
                pReqDeptCode = __reqDeptCodeKey,
                pFollowUpDeptCode = __followUpDeptCodeKey,
                pDebitAgentCodeIn = __debitAgentCodeInKey,
                pReqAgentCodeIn = __reqAgentCodeInKey,
                pTravelAgencyRid = __travelAgencyRidKey,
                pRegion = __regionKey,
                pStartDt = __startDtKey,
                pEndtDt = __endtDtKey,
                pOrderNo = __orderNoKey,
                pPaymentMethod = __paymentMethodKey,
                pBookingStatusXML = __bookingStatusXMLKeys.ToArray(),
                bSort = SortedCustomQueryColumn,
                bPageNum = pPageNum,
                bPageSize = pPageSize,
                pFromDebitDate = __fromDebitDtKey?.ToString(ConstantString.STR_DATETIME),
                pToDebitDate = __toDebitDtKey?.ToString(ConstantString.STR_DATETIME),
                pStartDate = __startDtKey?.ToString(ConstantString.STR_DATETIME),
                pEndtDate = __endtDtKey?.ToString(ConstantString.STR_DATETIME),
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return __repository.GetBookingTourGuideLst(_rt);
        }

        private GetBookingTourGuideLstResult[] LoadDataCallback(GetBookingTourGuideLstRp _rp) {
            GetBookingTourGuideLstResult[] _list = null;

            if (_rp?.msg == "OK") {
                if (_rp.wLst?.Length > 0) {
                    _list = _rp.wLst;

                    string _sort = UcPagerVM.SortParam ?? string.Empty;
                    if (!string.IsNullOrEmpty(_sort)) {
                        if (_sort.IndexOf("|txtDebitDate_DESC|") == 0) {//wSvCtrCode
                            _list = _list.OrderByDescending(s => s.wDebitDt).ToArray();
                        } else if (_sort.IndexOf("|txtDebitDate|") == 0) {
                            _list = _list.OrderBy(s => s.wDebitDt).ToArray();
                        } else if (_sort.IndexOf("|wBookingRefNo_DESC|") == 0) {//wIssueLocation
                            _list = _list.OrderByDescending(s => s.wRefNo).ToArray();
                        } else if (_sort.IndexOf("|wBookingRefNo|") == 0) {
                            _list = _list.OrderBy(s => s.wRefNo).ToArray();
                        } else if (_sort.IndexOf("|wDebitServiceCounter_DESC|") == 0) { //wTicketNo
                            _list = _list.OrderByDescending(s => s.wDebitServiceCounterName).ToArray();
                        } else if (_sort.IndexOf("|wDebitServiceCounter|") == 0) {
                            _list = _list.OrderBy(s => s.wDebitServiceCounterName).ToArray();
                        } else if (_sort.IndexOf("|wDebitAccount_DESC|") == 0) {//wValidDate
                            _list = _list.OrderByDescending(s => s.wAgentCode_Display).ToArray();
                        } else if (_sort.IndexOf("|wDebitAccount|") == 0) {
                            _list = _list.OrderBy(s => s.wAgentCode_Display).ToArray();
                        } else if (_sort.IndexOf("|wDebitAgent_DESC|") == 0) { //wTicketType
                            _list = _list.OrderByDescending(s => s.wDebitClientName).ToArray();
                        } else if (_sort.IndexOf("|wDebitAgent|") == 0) {
                            _list = _list.OrderBy(s => s.wDebitClientName).ToArray();
                        } else if (_sort.IndexOf("|wCurrency_DESC|") == 0) { //wRoute
                            _list = _list.OrderByDescending(s => s.wCurrCode).ToArray();
                        } else if (_sort.IndexOf("|wCurrency|") == 0) {
                            _list = _list.OrderBy(s => s.wCurrCode).ToArray();
                        } else if (_sort.IndexOf("|wTotalAmount_DESC|") == 0) { //wFerryClass
                            _list = _list.OrderByDescending(s => s.wTotalAmt).ToArray();
                        } else if (_sort.IndexOf("|wTotalAmount|") == 0) {
                            _list = _list.OrderBy(s => s.wTotalAmt).ToArray();
                        } else if (_sort.IndexOf("|wOrderNo_DESC|") == 0) { //wAmount
                            _list = _list.OrderByDescending(s => s.wOrderNo).ToArray();
                        } else if (_sort.IndexOf("|wOrderNo|") == 0) {
                            _list = _list.OrderBy(s => s.wOrderNo).ToArray();
                        } else if (_sort.IndexOf("|wRequestedServiceCounter_DESC|") == 0) { //
                            _list = _list.OrderByDescending(s => s.requestedServiceCounter).ToArray();
                        } else if (_sort.IndexOf("|wRequestedServiceCounter|") == 0) {
                            _list = _list.OrderBy(s => s.requestedServiceCounter).ToArray();
                        } else if (_sort.IndexOf("|wAgencyName_DESC|") == 0) { //
                            _list = _list.OrderByDescending(s => s.wAgencyName).ToArray();
                        } else if (_sort.IndexOf("|wAgencyName|") == 0) {
                            _list = _list.OrderBy(s => s.wAgencyName).ToArray();
                        } else if (_sort.IndexOf("|wLangCd_DESC|") == 0) { //wUpdBy
                            _list = _list.OrderByDescending(s => s.wLang).ToArray();
                        } else if (_sort.IndexOf("|wLangCd|") == 0) {
                            _list = _list.OrderBy(s => s.wLang).ToArray();
                        }
                    }
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } else {
                if (_rp != null)
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }

            return _list;
        }
        #endregion

        #region PRIVATE FUNCTIONS
        private async void EditBookingTour(GetBookingTourGuideLstResult result) {
            ModelBase _param = new ModelBase() {
                bRowID = result.wBookingRid,
                bActionType = ActionType.UPDATE,
                bFunctionCd = ViewModelCode.TOURGUIDELST
            };
            CreatePopup(typeof(TourGuideDtlView), string.Empty, _param, true, ActionType.UPDATE);

            this.IsBusy = true;
            await this.LoadData();
            this.IsBusy = false;
        }

        private void RemoveBookingTour(GetBookingTourGuideLstResult result) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = result });
            }
        }

        private async void OnDeleteBookingTour(GetBookingTourGuideLstResult result) {
            if (result?.RowID > 0 && result?.wBookingRid > 0) {
                try {
                    // Check經手人，如果沒有，提示經手人錯誤
                    long _wUpdBy = base.UpdateUserRid.GetValueOrDefault(0);
                    if (_wUpdBy <= 0) {
                        throw new ArgumentException(Lang.global_msgMissActionCode);
                    } else {
                        this.IsBusy = true;

                        var _rt = new ActionBookingTourRt {
                            bActionType = 'D',
                            bNonceToken = __nonceGuid,
                            bMainCompNo = LoginInfo.wCompMainNo,
                            bIp = LoginInfo.wCurrentIp
                        };
                        _rt.pBookingResult = SetBookingResult(result, _wUpdBy);
                        _rt.pBookingTourResult = SetBookingTourResult(result, _wUpdBy);
                        _rt.pVoucherLst = null; // 傳空值，刪除所有使用的消費券


                        var _rp = await Task.Run(() => __repository.ActionBookingTour(_rt, ActionType.DELETE));
                        if (_rp.msg != "OK") {
                            ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Booking Tour Delete", _rp.msg));
                        } else {
                            await this.LoadData();
                        }
                    }
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Booking Tour Delete", e.Message));
                } finally {
                    this.IsBusy = false;
                }
            }
        }

        private SetBookingResult SetBookingResult(GetBookingTourGuideLstResult result, long pUpdBy) {
            return result == null ? null : new SetBookingResult {
                RowID = result.wBookingRid,
                wCancelBy = pUpdBy,
                wUpdBy = pUpdBy,
                wBookingStatus = "DL"
            };
        }

        private GetBookingTourGuideResult SetBookingTourResult(GetBookingTourGuideLstResult result, long pUpdBy) {
            return result == null ? null : new GetBookingTourGuideResult {
                RowID = result.RowID,
                wBookingRid = result.wBookingRid,
                wBookingStatus = string.Compare(result.wBookingStatus, "C", true) == 0 ? "RF" : "CL",
                wOldBookingStatus = result.wBookingStatus, // 此值不能为空
                wStatus = 'T',
                wUpdBy = pUpdBy
            };
        }

        private void SendSMS(GetBookingTourGuideLstResult result) {
            try {
                CreatePopup(typeof(Share.View.Popup.PopupCRMSMSPreviewView), string.Empty, new ModelBase() {
                    bPageActionType = result.wBookingStatus == "RF" ? SMSTemplateType.SMS_CRM_TOURGUIDEBOOKING_REFUND : SMSTemplateType.SMS_CRM_TOURGUIDEBOOKING,
                    bRowID = result.wBookingRid,
                    bRefNo = "SMS_CRM_TOURGUIDEBOOKING"
                }, true);
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Send SMS - Booking Tour Guide", e.Message));
            }
        }

        private SearchPanelViewModel GetSearchPanelVM() {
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
                    pName = "pRegion",
                    pControl = SearchControl.UcList5,
                    pSeq = 9,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = RegionLst.ToList(),
                    pUcList_ItemListName = Lang.txtQueryRegion,
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pStartDt",
                    pControl = SearchControl.Date,
                    pSeq = 10,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pDate_DateText = Lang.txtQueryStartDt,
                    pDateIsShowDate = true
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pEndtDt",
                    pControl = SearchControl.Date2,
                    pSeq = 11,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pDate_DateText = Lang.txtQueryEndtDt,
                    pDateIsShowDate = true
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
                    pName = "pPaymentMethod",
                    pControl = SearchControl.UcList6,
                    pSeq = 13,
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
                    pControl = SearchControl.UcList8,
                    pUcList_ItemListName = Lang.txtVisibleColumn,
                    pVisibility = true,
                    pSeq = 15,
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
            __endtDtKey = null;
            __followUpDeptCodeKey = null;
            __fromDebitDtKey = null;
            __orderNoKey = null;
            __paymentMethodKey = null;
            __refNoKey = null;
            __regionKey = null;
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
                __regionKey = SearchPanelVM.UcList5VM.Key;
                __reqAgentCodeInKey = SearchPanelVM.UcAgentCodeVM2.wAgentCodeIn;
                __reqDeptCodeKey = SearchPanelVM.UcList2VM.Key;
                __travelAgencyRidKey = long.Parse(SearchPanelVM.UcList4VM.Key);

                if (SearchPanelVM.UcDateTimePeriodVM.wFmDate != null)
                    __fromDebitDtKey = SearchPanelVM.UcDateTimePeriodVM.wFmDate.Value.Date;

                if (SearchPanelVM.UcDateTimePeriodVM.wToDate != null)
                    __toDebitDtKey = SearchPanelVM.UcDateTimePeriodVM.wToDate.Value.Date.AddDays(1).AddMilliseconds(-1);

                if (SearchPanelVM.UcDateVM.wDate != null)
                    __startDtKey = SearchPanelVM.UcDateVM.wDate.Value.Date;

                if (SearchPanelVM.UcDate2VM.wDate != null)
                    __endtDtKey = SearchPanelVM.UcDate2VM.wDate.Value.Date;

                SearchPanelVM.UcList1VM.ItemList.Where(x => x.IsSelected == true).Foreach(x => __debitCounterRidXMLKeys.Add(new MultipleSelection<long>() { SelectionItem = long.Parse(x.Key) }));

                SearchPanelVM.UcList7VM.ItemList.Where(x => x.IsSelected == true).Foreach(x => __bookingStatusXMLKeys.Add(new MultipleSelection<string>() { SelectionItem = x.Key }));
            }
        }

        #region Custom Query
        private void SetCustomQuery() {
            CustomQueryData.VisibleColumn = new Option();
            CustomQueryData.VisibleColumn.PropertyChanged -= OnUcList8VMItemPropertyChanged;
            CustomQueryData.VisibleColumn.PropertyChanged += OnUcList8VMItemPropertyChanged;
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, SearchPanelVM, LoginInfo.wUsrSysLang, typeof(GetBookingTourGuideLstResult));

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
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, SearchPanelVM, LoginInfo.wUsrSysLang, typeof(GetBookingTourGuideLstResult));

            SortedCustomQueryColumn = CustomQueryData.SortedColumn;
            SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
            SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

            GetFilterResult(SearchPanelVM.ItemList.FirstOrDefault(item => item.IsSelected) == null);
        }

        private void SetDateCustomQuery() {
            if (SearchPanelVM.SelectedItem?.Key == "TOURGUIDELST_CURRENTMONTH") {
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
                CustomQueryData.StartLoadingCustomQueryView(false, FunctionCd, SearchPanelVM, LoginInfo.wUsrSysLang, typeof(GetBookingTourGuideLstResult), "", 0, (sender as Option).Key);
                if ((sender as Option).Key != "")
                    AddPropertyChangedForColumnCheckBox();

                SortedCustomQueryColumn = CustomQueryData.SortedColumn;
                SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
                SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

                SearchPanelVM.RefreshLayout();
                this.SetDateCustomQuery();

                Run_Base_Command(CommandLst.SearchCommand);

                this.__isResetSearchDone = true;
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

        private void SPVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            var _spvm = sender as SearchPanelViewModel;
            if (e.PropertyName != "SelectedItem" || _spvm.SelectedItem == null)
                return;

            _spvm.SelectedItem.PropertyChanged -= OnSPVMSelectedItemPropertyChanged;
            _spvm.SelectedItem.PropertyChanged += OnSPVMSelectedItemPropertyChanged;
        }
        #endregion Custom Query
        #endregion PRIVATE FUNCTIONS
    }
}