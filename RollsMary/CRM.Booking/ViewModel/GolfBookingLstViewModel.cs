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
    public class GolfBookingLstViewModel : ViewModelBase {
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
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<GolfBookingLstViewModel>(TypeKey);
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
        private string __reqAgentCodeInKey = string.Empty;
        private string __reqDeptCodeKey = string.Empty;
        private string __golfCourseKey = string.Empty;
        private string __golfExpTypeKey = string.Empty;
        private DateTime? __fromApplyDtKey = DateTime.MinValue;
        private DateTime? __toApplyDtKey = DateTime.MaxValue;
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
                    __ucPagerVM = new UcPagerViewModel { PageNum = 1, PageSize = 100 };
                    __ucPagerVM.PropertyChanged += UcPagerVM_PropertyChanged;
                }

                return __ucPagerVM;
            }
        }

        private ObservableCollection<GetBookingGolfCourseLstResult> __bookingGolfCourseLst;
        public ObservableCollection<GetBookingGolfCourseLstResult> BookingGolfCourseLst {
            get { return __bookingGolfCourseLst; }
            set { Set(() => BookingGolfCourseLst, ref __bookingGolfCourseLst, value); }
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

        private ObservableCollection<Option> __golfExpTypeLst;
        public ObservableCollection<Option> GolfExpTypeLst {
            get { return __golfExpTypeLst; }
            set { Set(() => GolfExpTypeLst, ref __golfExpTypeLst, value); }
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

        private ObservableCollection<Option> __cityLst;
        public ObservableCollection<Option> CityLst {
            get { return __cityLst; }
            set { Set(() => CityLst, ref __cityLst, value); }
        }

        private ObservableCollection<Option> __golfCourseLst;
        public ObservableCollection<Option> GolfCourseLst {
            get { return __golfCourseLst; }
            set { Set(() => GolfCourseLst, ref __golfCourseLst, value); }
        }
        #region Custom Query
        private CustomQueryView __customQueryData;
        public CustomQueryView CustomQueryData {
            get { return __customQueryData ?? (__customQueryData = new CustomQueryView()); }
        }

        private bool __sortedCustomQueryColumnAcsc;
        public bool SortedCustomQueryColumnAcsc {
            get { return __sortedCustomQueryColumnAcsc; }
            set { Set(() => SortedCustomQueryColumnAcsc, ref __sortedCustomQueryColumnAcsc, value); }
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
        private ICommand __editBookingGolfCourseCommand;
        public ICommand EditBookingGolfCourseCommand {
            get { return __editBookingGolfCourseCommand ?? (__editBookingGolfCourseCommand = new RelayCommand<GetBookingGolfCourseLstResult>(EditBookingGolfCourse)); }
        }

        private ICommand __removeBookingGolfCourseCommand;
        public ICommand RemoveBookingGolfCourseCommand {
            get { return __removeBookingGolfCourseCommand ?? (__removeBookingGolfCourseCommand = new RelayCommand<GetBookingGolfCourseLstResult>(RemoveBookingGolfCourse)); }
        }

        private ICommand __sendSMSCommand;
        public ICommand SendSMSCommand {
            get { return __sendSMSCommand ?? (__sendSMSCommand = new RelayCommand<GetBookingGolfCourseLstResult>(SendSMS)); }
        }
        #endregion

        #region CONSTRUCTOR
        public GolfBookingLstViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE FUNCTIONS
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.GOLFBOOKINGLST;
            ModuleTitle = "GOLFBOOKINGLST";
            TitleName = Lang.typeGOLFBOOKINGLST_Core;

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

            base.Run_Base_Command(CommandLst.SearchCommand);
        }

        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.GOLFBOOKINGDETAILS };
            CreatePopup(typeof(GolfBookingDtlView), string.Empty, _param, true, ActionType.INSERT);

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
                    ExportToExcel.ExportFromListView<GetBookingPickUpLstResult>(pListView as ListView, list);
            }
            catch (Exception e) {
                ShowMessage(DialogType.Error, e.Message);
            }
            finally {
                this.IsBusy = false;
            }
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteBookingGolfCourse(pParam.bData as GetBookingGolfCourseLstResult);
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

        #region Load Data
        private async Task LoadSearchPanelData() {
            try {
                ObservableCollection<Option> _serviceCounterLst = null;
                ObservableCollection<Option> _departmentLst = null;
                ObservableCollection<Option> _travelAgencyLst = null;
                ObservableCollection<Option> _golfExpTypeLst = null;
                //TODO:球場資料
                ObservableCollection<Option> _golfCourseLst = null;
                ObservableCollection<Option> _paymentMethodLst = null;
                ObservableCollection<Option> _bookingStatusLst = null;
                ObservableCollection<Option> _cityLst = null;

                await Task.Run(() => {
                    Parallel.Invoke(
                        () => Thread.Sleep(500), // 此處要加個延時，否則線程切換會導致界面卡比較長時間
                        () => _serviceCounterLst = this.LoadServiceCounter(),
                        () => _departmentLst = this.LoadDepartment(),
                        () => _golfCourseLst = this.LoadGolfCourse(),
                        () => _travelAgencyLst = TravelAgencyList.GetGolfCoursTravelAgencyLst(),
                        () => _golfExpTypeLst = new ObservableCollection<Option>(CRMGolfExpTypeLst.Options),
                        () => _paymentMethodLst = Helper.Utils.GetLookupList("PAYMENT_TYPE", true),
                        () => _bookingStatusLst = Helper.Utils.GetLookupList("GOLF_COURSE_STATUS", false),
                        () => _cityLst = Helper.Utils.GetLookupList("CITY", true, false));
                });

                ServiceCounterLst = _serviceCounterLst;
                DepartmentLst = _departmentLst;
                GolfCourseLst = _golfCourseLst;
                TravelAgencyLst = _travelAgencyLst;
                GolfExpTypeLst = _golfExpTypeLst;
                PaymentMethodLst = _paymentMethodLst;
                BookingStatusLst = _bookingStatusLst;
                CityLst = _cityLst;

                this.SearchPanelVM = this.GetSearchPanelVM();
            }
            catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private ObservableCollection<Option> LoadServiceCounter() {
            var _serviceCounterLst = new ObservableCollection<Option>();
            _serviceCounterLst.AddRange(SysInfo.mServiceCounter?.Select(item => new Option { Title = item.wCode + " - " + item.wName, Key = item.RowID.ToString() }));

            return _serviceCounterLst;
        }

        private ObservableCollection<Option> LoadDepartment() {
            var _departmentLst = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = string.Empty } };
            _departmentLst.AddRange(RollsMary.Share.Global.OptionLst.DepartmentLst.OptionsForRealDept?.Select(item => new Option { Title = item.Key.Trim() + " - " + item.Title.Trim(), Key = item.Key.ToString() }));

            return _departmentLst;
        }

        private ObservableCollection<Option> LoadGolfCourse() {
            var _golfCourseLst = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = string.Empty } };
            return _golfCourseLst;
        }

        private async Task LoadData() {
            try {
                var _rp = await Task.Run(() => this.LoadData(UcPagerVM.PageNum, UcPagerVM.PageSize));
                var list = this.LoadDataCallback(_rp);
                if (list?.Length > 0) {
                    BookingGolfCourseLst = new ObservableCollection<GetBookingGolfCourseLstResult>(list);
                    UcPagerVM.RecordCount = BookingGolfCourseLst.First().wRecordCount ?? 0;

                    SearchPanelVM.ShowShortSearchPanel();
                }
                else {
                    BookingGolfCourseLst?.Clear();
                    UcPagerVM.RecordCount = 0;
                }
            }
            catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private GetBookingGolfCourseLstRp LoadData(int pageNum, int pageSize) {
            var _rt = new GetBookingGolfCourseLstRt() {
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
                pFromApplyDt = __fromApplyDtKey,
                pToApplyDt = __toApplyDtKey,
                pGolfCourse = __golfCourseKey,
                pGolfExpType = __golfExpTypeKey,
                pPaymentMethod = __paymentMethodKey,
                pBookingStatusXML = __bookingStatusXMLKeys.ToArray(),
                pFromDebitDate = __fromDebitDtKey?.ToString(ConstantString.STR_DATETIME),
                pToDebitDate = __toDebitDtKey?.ToString(ConstantString.STR_DATETIME),
                pFromApplyDate = __fromApplyDtKey?.ToString(ConstantString.STR_DATETIME),
                pToApplyDate = __toApplyDtKey?.ToString(ConstantString.STR_DATETIME),
                bSort = SortedCustomQueryColumn,
                bPageNum = pageNum,
                bPageSize = pageSize,
                bIp = LoginInfo.wCurrentIp,
                bLangCd = LoginInfo.wUsrSysLang,
            };
            return __repository.GetBookingGolfCourseLst(_rt);
        }

        private GetBookingGolfCourseLstResult[] LoadDataCallback(GetBookingGolfCourseLstRp _rp) {
            GetBookingGolfCourseLstResult[] list = null;

            if (_rp?.msg == "OK") {
                if (_rp.wLst?.Length > 0) {
                    list = _rp.wLst;

                    string _sort = UcPagerVM.SortParam.IsNull(string.Empty);
                    /// TODO: 這裡還沒做
                    //if (!string.IsNullOrEmpty(_sort)) {
                    //    if (_sort.IndexOf("|wwDayOfStay_DESC|") == 0) {
                    //        list = list.OrderByDescending(s => s.wDayOfStay).ToArray();
                    //    } else if (_sort.IndexOf("|wDayOfStay|") == 0) {
                    //        list = list.OrderBy(s => s.wDayOfStay).ToArray();
                    //    } else if (_sort.IndexOf("|wStartDate_DESC|") == 0) {
                    //        list = list.OrderByDescending(s => s.wStartDate).ToArray();
                    //    } else if (_sort.IndexOf("|wStartDate|") == 0) {
                    //        list = list.OrderBy(s => s.wStartDate).ToArray();
                    //    } else if (_sort.IndexOf("|wStatus_DESC|") == 0) {
                    //        list = list.OrderByDescending(s => s.wStatus).ToArray();
                    //    } else if (_sort.IndexOf("|wStatus|") == 0) {
                    //        list = list.OrderBy(s => s.wStatus).ToArray();
                    //    } else if (_sort.IndexOf("|wBedType_DESC|") == 0) {
                    //        list = list.OrderByDescending(s => s.wBedType).ToArray();
                    //    } else if (_sort.IndexOf("|wBedType|") == 0) {
                    //        list = list.OrderBy(s => s.wBedType).ToArray();
                    //    } else if (_sort.IndexOf("|wCrtDt_DESC|") == 0) {
                    //        list = list.OrderByDescending(s => s.wCrtDt).ToArray();
                    //    } else if (_sort.IndexOf("|wCrtDt|") == 0) {
                    //        list = list.OrderBy(s => s.wCrtDt).ToArray();
                    //    }
                    //}
                }
                else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            }
            else {
                ShowMessage(DialogType.Error, _rp.msg);
            }

            return list;
        }
        #endregion

        #region PRIVATE FUNCTIONS
        private async void EditBookingGolfCourse(GetBookingGolfCourseLstResult result) {
            var _param = new ModelBase() {
                bRowID = result.RowID,
                bActionType = ActionType.UPDATE,
                bFunctionCd = ViewModelCode.GOLFBOOKINGDETAILS
            };
            CreatePopup(typeof(GolfBookingDtlView), string.Empty, _param, true, ActionType.UPDATE);

            this.IsBusy = true;
            await this.LoadData();
            this.IsBusy = false;
        }

        private void RemoveBookingGolfCourse(GetBookingGolfCourseLstResult result) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmCancelBooking, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = result });
            }
        }

        private async void OnDeleteBookingGolfCourse(GetBookingGolfCourseLstResult result) {
            if (result?.RowID > 0 && result?.wBookingRid > 0) {
                try {
                    // Check經手人，如果沒有，提示經手人錯誤
                    long _wUpdBy = base.UpdateUserRid.GetValueOrDefault(0);
                    if (_wUpdBy <= 0) {
                        throw new ArgumentException(Lang.global_msgMissActionCode);
                    }
                    else {
                        this.IsBusy = true;

                        var _rt = new ActionBookingGolfCourseRt {
                            bActionType = 'D',
                            bNonceToken = __nonceGuid,
                            bMainCompNo = LoginInfo.wCompMainNo,
                            bIp = LoginInfo.wCurrentIp
                        };
                        _rt.pBookingResult = SetBookingResult(result, _wUpdBy);
                        _rt.pBookingGolfCourseResult = SetBookingGolfCourseResult(result, _wUpdBy);

                        var _rp = await Task.Run(() => __repository.ActionBookingGolfCourse(_rt, ActionType.DELETE));
                        if (_rp.msg != "OK") {
                            ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Golf Course Delete", ActionType.DELETE.ToString(), _rp.msg));
                        }
                        else {
                            await this.LoadData();
                        }
                    }
                }
                catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Booking Golf Course Delete", e.Message));
                }
                finally {
                    IsBusy = false;
                }
            }
        }

        private SetBookingResult SetBookingResult(GetBookingGolfCourseLstResult result, long pUpdBy) {
            return result == null ? null : new SetBookingResult {
                RowID = result.wBookingRid,
                wCancelBy = pUpdBy,
                wUpdBy = pUpdBy,
                wBookingStatus = "DL"
            };
        }

        private GetBookingGolfCourseResult SetBookingGolfCourseResult(GetBookingGolfCourseLstResult result, long pUpdBy) {
            return result == null ? null : new GetBookingGolfCourseResult {
                RowID = result.RowID,
                wBookingRid = result.wBookingRid,
                wBookingStatus = string.Compare(result.wBookingStatus, "C", true) == 0 ? "RF" : "CL",
                wOldBookingStatus = result.wBookingStatus, // 此值不能为空
                wStatus = 'T',
                wUpdBy = pUpdBy
            };
        }

        private void SendSMS(GetBookingGolfCourseLstResult result) {
            try {
                CreatePopup(typeof(PopupCRMSMSPreviewView), string.Empty, new ModelBase() {
                    //TODO:SMS template
                    bPageActionType = result.wBookingStatus == "RF" ? SMSTemplateType.SMS_CRM_PICKUPDROPOFFBOOKING_REFUND : SMSTemplateType.SMS_CRM_PICKUPDROPOFFBOOKING,
                    bRowID = result.wBookingRid,
                    bRefNo = "SMS_CRM_PICKUPDROPOFF"
                }, true);
            }
            catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Send SMS - Booking PickUp", e.Message));
            }
            finally {
                IsBusy = false;
            }
        }

        private void GetFilterResult(bool pIsInit) {
            __fromApplyDtKey = null;
            __toApplyDtKey = null;
            __bookingStatusXMLKeys = new List<MultipleSelection<string>>();
            __debitAgentCodeInKey = null;
            __debitCounterRidXMLKeys = new List<MultipleSelection<long>>();
            __followUpDeptCodeKey = null;
            __fromDebitDtKey = null;
            __orderNoKey = null;
            __golfCourseKey = null;
            __golfExpTypeKey = null;
            __paymentMethodKey = null;
            __refNoKey = null;
            __reqAgentCodeInKey = null;
            __reqDeptCodeKey = null;
            __toDebitDtKey = null;
            __travelAgencyRidKey = null;

            if (!pIsInit) {
                __refNoKey = SearchPanelVM.wText1;
                __reqDeptCodeKey = SearchPanelVM.UcList3VM.Key;
                __followUpDeptCodeKey = SearchPanelVM.UcList4VM.Key;
                __debitAgentCodeInKey = SearchPanelVM.UcAgentCodeVM.wAgentCodeIn;
                __reqAgentCodeInKey = SearchPanelVM.UcAgentCodeVM2.wAgentCodeIn;
                __travelAgencyRidKey = long.Parse(SearchPanelVM.UcList5VM.Key);
                __golfCourseKey = SearchPanelVM.UcList2VM.Key;
                __golfExpTypeKey = SearchPanelVM.UcList6VM.Key;
                __paymentMethodKey = SearchPanelVM.UcList7VM.Key;
                __orderNoKey = SearchPanelVM.wText2;

                if (SearchPanelVM.UcDateTimePeriodVM.wFmDate != null)
                    __fromDebitDtKey = SearchPanelVM.UcDateTimePeriodVM.wFmDate.Value.Date;

                if (SearchPanelVM.UcDateTimePeriodVM.wToDate != null)
                    __toDebitDtKey = SearchPanelVM.UcDateTimePeriodVM.wToDate.Value.Date.AddDays(1).AddMilliseconds(-1);
                if (SearchPanelVM.UcDateTimePeriod2VM.wFmDate != null)
                    __fromApplyDtKey = SearchPanelVM.UcDateTimePeriod2VM.wFmDate.Value.Date;
                if (SearchPanelVM.UcDateTimePeriod2VM.wToDate != null)
                    __toApplyDtKey = SearchPanelVM.UcDateTimePeriod2VM.wToDate.Value.Date.AddDays(1).AddMilliseconds(-1);

                SearchPanelVM.UcList1VM.ItemList.Where(item => item.IsSelected).Foreach(item => __debitCounterRidXMLKeys.Add(new MultipleSelection<long> { SelectionItem = long.Parse(item.Key) }));

                SearchPanelVM.UcList8VM.ItemList.Where(item => item.IsSelected).Foreach(item => __bookingStatusXMLKeys.Add(new MultipleSelection<string> { SelectionItem = item.Key }));
            }
        }

        private SearchPanelViewModel GetSearchPanelVM() {
            var _spvm = new SearchPanelViewModel(this.FunctionCd) {
                ItemList = new DataList<Option>(),
                SelectedItem = new Option(),
                SearchPanelModel = new List<SearchPanelModel>(),
                ItemListConfig = true
            };
            //預訂編號
            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pRefNo",
                    pControl = SearchControl.Text1,
                    pSeq = 1,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pText_Text = Lang.txtQueryRefNo
                });
            //扣數日期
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
            //使用日期
            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pFromApplyDt",
                    pControl = SearchControl.DateTimePeriod2,
                    pSeq = 3,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pDatePeriod_txtDatePeriod = Lang.txtQueryApplyDt,
                    pDatePeriod_IsShowDateShift = false,
                    pDatePeriod_IsShowTime = false
                });
            //扣數服務櫃台
            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pDebitCounterRidXML",
                    pControl = SearchControl.UcList1,
                    pSeq = 4,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = ServiceCounterLst.ToList(),
                    pUcList_ItemListName = Lang.txtQueryDebitServiceCounter,
                    pUcList_SelectionMode = SelectionMode.Multiple,
                    pUcList_ShowType = UcListShowType.ListBox
                });
            //球場
            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pGolfCourse",
                    pControl = SearchControl.UcList2,
                    pSeq = 5,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = GolfCourseLst.ToList(),
                    pUcList_ItemListName = Lang.txtQueryGolfCourse,
                    pUcList_SelectionMode = SelectionMode.Multiple,
                    pUcList_ShowType = UcListShowType.ComboBox
                });
            //使用戶口
            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pReqAgentCodeIn",
                    pControl = SearchControl.AgentCode2,
                    pSeq = 6,
                    pVisibility = true,
                    pAgentCode_Text = Lang.txtQueryReqAgentCode_Display
                });
            //扣數戶口
            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pDebitAgentCodeIn",
                    pControl = SearchControl.AgentCode,
                    pSeq = 7,
                    pVisibility = true,
                    pAgentCode_Text = Lang.txtQueryAgentCode_Display
                });
            //要求部門
            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pReqDeptCode",
                    pControl = SearchControl.UcList3,
                    pSeq = 8,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = DepartmentLst.ToList(),
                    pUcList_ItemListName = Lang.txtQueryReqDepartment,
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });
            //跟進部門
            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pFollowUpDeptCode",
                    pControl = SearchControl.UcList4,
                    pSeq = 9,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = DepartmentLst.ToList(),
                    pUcList_ItemListName = Lang.txtQueryDeptFollwedCd,
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });
            //代訂人電話

            //供應商
            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pTravelAgencyRid",
                    pControl = SearchControl.UcList5,
                    pSeq = 10,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = TravelAgencyLst.ToList(),
                    pUcList_ItemListName = Lang.txtQueryTravelAgencyRidByName,
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            //_spvm.SearchPanelModel.Add(
            //    new SearchPanelModel {
            //        pName = "pOrderNo",
            //        pControl = SearchControl.Text2,
            //        pSeq = 9,
            //        pVisibility = true,
            //        pParentPanel = ParentPanel.NormalPanel,
            //        pText_Text = Lang.txtQueryOrderNo
            //    });

            //類型
            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pGoldExpType",
                    pControl = SearchControl.UcList6,
                    pSeq = 11,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = GolfExpTypeLst.ToList(),
                    pUcList_ItemListName = Lang.txtQueryServiceType,
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });
            //付款方式
            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pPaymentMethod",
                    pControl = SearchControl.UcList7,
                    pSeq = 12,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = PaymentMethodLst.ToList(),
                    pUcList_ItemListName = Lang.txtQueryPaymentMethod,
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });
            //
            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pBookingStatusXML",
                    pControl = SearchControl.UcList8,
                    pUcList_ItemListName = Lang.wStatus,
                    pVisibility = true,
                    pSeq = 13,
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
                    pControl = SearchControl.UcList9,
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
            CustomQueryData.VisibleColumn.PropertyChanged -= OnUcList11VMItemPropertyChanged;
            CustomQueryData.VisibleColumn.PropertyChanged += OnUcList11VMItemPropertyChanged;
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, SearchPanelVM, LoginInfo.wUsrSysLang, typeof(GetBookingRoomLstResult));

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
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, SearchPanelVM, LoginInfo.wUsrSysLang, typeof(GetBookingRoomLstResult));

            SortedCustomQueryColumn = CustomQueryData.SortedColumn;
            SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
            SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

            GetFilterResult(SearchPanelVM.ItemList.FirstOrDefault(item => item.IsSelected) == null);
        }

        private void SetDateCustomQuery() {
            if (SearchPanelVM.SelectedItem?.Key == "ROOMBOOKINGLST_TODAYCHECKIN" || SearchPanelVM.SelectedItem?.Key == "ROOMBOOKINGLST_KEYNOTDELIVERED" || SearchPanelVM.SelectedItem?.Key == "ROOMBOOKINGLST_KEYNOTDELIVEREDTOCUSTOMER") {
                SearchPanelVM.UcDateTimePeriodVM.wFmDate = DateTime.Now;
                SearchPanelVM.UcDateTimePeriodVM.wToDate = DateTime.Now;
            }
            if (SearchPanelVM.SelectedItem?.Key == "ROOMBOOKINGLST_TODAYDUEOUT")
                SearchPanelVM.UcDateVM.wDate = DateTime.Now;
        }

        /// <summary>
        /// Method AddPropertyChangedForColumnCheckBox add handler for all check boxes
        /// </summary>
        private void AddPropertyChangedForColumnCheckBox() {
            try {
                foreach (var item in SearchPanelVM.UcList11VM.ItemList) {
                    item.PropertyChanged -= OnUcList11VMItemPropertyChanged;
                    item.PropertyChanged += OnUcList11VMItemPropertyChanged;
                }
            }
            catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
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
                CustomQueryData.StartLoadingCustomQueryView(false, FunctionCd, SearchPanelVM, LoginInfo.wUsrSysLang, typeof(GetBookingRoomLstResult), "", 0, (sender as Option).Key);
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
        /// Event OnUcList11VMItemPropertyChanged will listen to all column check boxes
        /// It will also be useful when initialize the column check boxes list
        /// </summary>
        /// <param name="sender"></param>
        /// <param name="e"></param>
        private void OnUcList11VMItemPropertyChanged(object sender, PropertyChangedEventArgs e) {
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
        #endregion
    }
}
