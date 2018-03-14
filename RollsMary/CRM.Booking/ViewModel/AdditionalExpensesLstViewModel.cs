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

    internal class AdditionalExpensesLstViewModel : ViewModelBase {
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
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<AdditionalExpensesLstViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion CLEANUP

        #region PRIVATE VARIABLES
        private DateTime? __fromDebitDtKey = DateTime.MinValue;
        private DateTime? __toDebitDtKey = DateTime.MaxValue;
        private IBookingRepository __repository;
        private List<MultipleSelection<long>> __debitCounterRidXMLKeys;
        private List<MultipleSelection<string>> __bookingStatusXMLKeys;
        private long? __expenseSubTypeKey = 0;
        private long? __expenseTypeKey = 0;
        private string __debitAgentCodeInKey;
        private string __followUpDeptCodeKey = string.Empty;
        private string __nonceGuid = Guid.NewGuid().ToString();
        private string __orderNoKey = string.Empty;
        private string __refNoKey = string.Empty;
        private string __reqAgentCodeInKey = string.Empty;
        private string __reqDeptCodeKey = string.Empty;
        #endregion PRIVATE VARIABLES

        #region PROPERTY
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

        private UcPagerViewModel __ucPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (__ucPagerVM == null) {
                    __ucPagerVM = new UcPagerViewModel {
                        PageSize = 100,
                        PageNum = 1
                    };
                    __ucPagerVM.PropertyChanged += UcPagerVM_PropertyChanged;
                }
                return __ucPagerVM;
            }
        }

        private ActionBookingAdditionalExpensesRt __actionAdditionalExpensesResultData;
        public ActionBookingAdditionalExpensesRt ActionAdditionalExpensesResultData {
            get { return __actionAdditionalExpensesResultData; }
            set { Set(() => ActionAdditionalExpensesResultData, ref __actionAdditionalExpensesResultData, value); }
        }

        private ObservableCollection<GetAdditionalExpenseLstResult> __additionalExpenseInfoData;
        public ObservableCollection<GetAdditionalExpenseLstResult> AdditionalExpenseInfoData {
            get { return __additionalExpenseInfoData; }
            set { Set(() => AdditionalExpenseInfoData, ref __additionalExpenseInfoData, value); }
        }

        private DataList<Option> __expenseTypeLst;
        public DataList<Option> ExpenseTypeLst {
            get { return __expenseTypeLst; }
            set { Set(() => ExpenseTypeLst, ref __expenseTypeLst, value); }
        }

        private DataList<Option> __expenseSubTypeLst;
        public DataList<Option> ExpenseSubTypeLst {
            get { return __expenseSubTypeLst; }
            set { Set(() => ExpenseSubTypeLst, ref __expenseSubTypeLst, value); }
        }

        private DataList<Option> __followUpDeptCodeLst;
        public DataList<Option> FollowUpDeptCodeLst {
            get { return __followUpDeptCodeLst; }
            set { Set(() => FollowUpDeptCodeLst, ref __followUpDeptCodeLst, value); }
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

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return __statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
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
        private ICommand __deleteData;
        public ICommand DeleteData {
            get { return __deleteData ?? (__deleteData = new RelayCommand<object>((param) => DeleteAdditionalExpensesData(param))); }
        }

        private ICommand __editData;
        public ICommand EditData {
            get { return __editData ?? (__editData = new RelayCommand<object>((param) => EditAdditionalExpensesData(param))); }
        }

        private ICommand __sendSMS;
        public ICommand sendSMS {
            get { return __sendSMS ?? (__sendSMS = new RelayCommand<object>((param) => SendSMS(param))); }
        }
        #endregion

        #region CONSTRUCTOR
        public AdditionalExpensesLstViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
        }
        #endregion CONSTRUCTOR

        #region OVERRIDE FUNCTIONS
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.ADDITIONALEXPENSESLST;
            ModuleTitle = "ADDITIONALEXPENSESLST";
            TitleName = Lang.typeADDITIONALEXPENSESLST_Core;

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
            ModelBase _param = new ModelBase() { bData = new GetAdditionalExpenseLstResult(), bActionType = ActionType.INSERT, bFunctionCd = FunctionCd, bPageActionType = "ActionAdditionalExpenses" };
            CreatePopup(typeof(AdditionalExpensesInfoDtlView), string.Empty, _param, true, ActionType.INSERT);

            this.IsBusy = true;
            await this.LoadData();
            this.IsBusy = false;
        }

        public async override void Run_ResetCommand() {
            SearchPanelVM?.Reset();

            #region Custom Query
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, SearchPanelVM, LoginInfo.wUsrSysLang, typeof(GetAdditionalExpenseLstResult));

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
            //LoadData(); This command is run inside __UcPagerVM Property Changed.
        }

        public async override void Run_ListViewExportAllCommand(object pListView) {
            try {
                this.IsBusy = true;

                var _rp = await Task.Factory.StartNew(() => this.LoadData(1, int.MaxValue));
                var list = this.LoadDataCallback(_rp);
                if (list?.Length > 0) {
                    ExportToExcel.ExportFromListView<GetAdditionalExpenseLstResult>(pListView as ListView, list);
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            } finally {
                this.IsBusy = false;
            }
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteData(pParam.bData as GetAdditionalExpenseLstResult);
        }
        #endregion OVERRIDE FUNCTIONS

        #region PRIVATE FUNCTIONS
        #region Custom Query
        private void SetCustomQuery() {
            CustomQueryData.VisibleColumn = new Option();
            CustomQueryData.VisibleColumn.PropertyChanged -= OnUcList7VMItemPropertyChanged;
            CustomQueryData.VisibleColumn.PropertyChanged += OnUcList7VMItemPropertyChanged;
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, SearchPanelVM, LoginInfo.wUsrSysLang, typeof(GetAdditionalExpenseLstResult));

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
                foreach (Option _item in SearchPanelVM.UcList7VM.ItemList.ToList()) {
                    _item.PropertyChanged -= OnUcList7VMItemPropertyChanged;
                    _item.PropertyChanged += OnUcList7VMItemPropertyChanged;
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
                CustomQueryData.StartLoadingCustomQueryView(false, FunctionCd, SearchPanelVM, LoginInfo.wUsrSysLang, typeof(GetAdditionalExpenseLstResult), "", 0, (sender as Option).Key);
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
        /// Event OnUcList7VMItemPropertyChanged will listen to all column check boxes
        /// It will also be useful when initialize the column check boxes list
        /// </summary>
        /// <param name="sender"></param>
        /// <param name="e"></param>
        private void OnUcList7VMItemPropertyChanged(object sender, PropertyChangedEventArgs e) {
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

        private async void UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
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
            __debitAgentCodeInKey = null;
            __debitCounterRidXMLKeys = new List<MultipleSelection<long>>();
            __expenseSubTypeKey = null;
            __expenseTypeKey = null;
            __followUpDeptCodeKey = null;
            __fromDebitDtKey = null;
            __orderNoKey = null;
            __refNoKey = null;
            __reqAgentCodeInKey = null;
            __reqDeptCodeKey = null;
            __bookingStatusXMLKeys = new List<MultipleSelection<string>>();
            __toDebitDtKey = null;

            if (!pIsInit) {
                __debitAgentCodeInKey = SearchPanelVM.UcAgentCodeVM2.wAgentCodeIn;
                __expenseSubTypeKey = long.Parse(SearchPanelVM.UcList5VM.Key ?? "0");
                __expenseTypeKey = long.Parse(SearchPanelVM.UcList4VM.Key ?? "0");
                __followUpDeptCodeKey = SearchPanelVM.UcList3VM.Key;
                __orderNoKey = SearchPanelVM.wText2;
                __refNoKey = SearchPanelVM.wText1;
                __reqAgentCodeInKey = SearchPanelVM.UcAgentCodeVM.wAgentCodeIn;
                __reqDeptCodeKey = SearchPanelVM.UcList2VM.Key;

                if (SearchPanelVM.UcDateTimePeriodVM.wFmDate != null)
                    __fromDebitDtKey = SearchPanelVM.UcDateTimePeriodVM.wFmDate.Value.Date;

                if (SearchPanelVM.UcDateTimePeriodVM.wToDate != null)
                    __toDebitDtKey = SearchPanelVM.UcDateTimePeriodVM.wToDate.Value.Date.AddDays(1).AddMilliseconds(-1);

                SearchPanelVM.UcList1VM.ItemList.Where(obj => obj.IsSelected == true).ToList().ForEach(obj => { __debitCounterRidXMLKeys.Add(new MultipleSelection<long>() { SelectionItem = long.Parse(obj.Key) }); });

                SearchPanelVM.UcList6VM.ItemList.Where(obj => obj.IsSelected == true).ToList().ForEach(obj => { __bookingStatusXMLKeys.Add(new MultipleSelection<string>() { SelectionItem = obj.Key }); });
            }
        }

        private async void EditAdditionalExpensesData(object pRecord) {
            GetAdditionalExpenseLstResult _rec = pRecord as GetAdditionalExpenseLstResult;
            ModelBase _param = new ModelBase() {
                bData = _rec,
                bActionType = ActionType.UPDATE,
                bFunctionCd = FunctionCd,
                bRowID = _rec.wBookingRefRid > 0 ? _rec.wBookingRefRid : _rec.wBookingRid, // 【其他消費】自己的wBookingRid與【相關預訂】wBookingRefRid被對調使用（eAdditionalExpense.wBookingRefRid = eBooking.RowID， [相關預訂].wBookingRid = eAdditionalExpense.wBookingRid)
                bPageActionType = "ActionAdditionalExpenses"
            };
            CreatePopup(typeof(AdditionalExpensesInfoDtlView), "", _param, true, _param.bActionType);

            this.IsBusy = true;
            await this.LoadData();
            this.IsBusy = false;
        }

        private void DeleteAdditionalExpensesData(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord });
            }
        }

        private async void OnDeleteData(GetAdditionalExpenseLstResult result) {
            try {
                IsBusy = true;

                ActionAdditionalExpensesResultData = new ActionBookingAdditionalExpensesRt() {
                    bActionType = 'D',
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bNonceToken = __nonceGuid,
                    bIp = LoginInfo.wCurrentIp
                };
                ActionAdditionalExpensesResultData.pAdditionalExpenses = new GetAdditionalExpenseResult();

                SetAdditionalExpensesDetails(result);
                SetBookingActivityLogForDelete(result);
                LoadVocherCallback(await Task.Factory.StartNew(() => LoadVoucher(result.wBookingRefRid)));

                if (VoucherLstData?.Count > 0)
                    ActionAdditionalExpensesResultData.pVoucherResult = VoucherLstData.ToArray();

                var _rt = ActionAdditionalExpensesResultData;

                var _rp = await Task.Factory.StartNew(() => __repository.ActionBookingAdditionalExpenses(_rt, result.wBookingRefRid, ActionType.DELETE));
                if (_rp.msg != "OK") {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Additional Expenses Booking", ParamIn.bActionType.ToString(), _rp.msg));
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Additional Expenses Booking", ex.Message));
            } finally {
                await LoadData();

                this.IsBusy = false;
            }
        }

        private GeteVoucherRp LoadVoucher(long pBookingRid) {
            var _rt = new GeteVoucherRt {
                pwBookingRid = pBookingRid,
                bIp = LoginInfo.wCurrentIp
            };

            return __repository.GeteVoucher(_rt);
        }

        private void LoadVocherCallback(GeteVoucherRp _rp) {
            VoucherLstData = new ObservableCollection<SeteVoucherResult>();
            if (_rp?.wLst?.Length > 0)
                VoucherLstData.AddRange(_rp.wLst.Select(item => new SeteVoucherResult {
                    RowID = item.RowID,
                    wBookingRid = item.wBookingRid,
                    wVoucherRid = item.wVoucherRid,
                    wStatus = "T",
                    wUpdBy = item.wUpdBy
                }));
        }

        private void SetAdditionalExpensesDetails(GetAdditionalExpenseLstResult result) {
            ActionAdditionalExpensesResultData.pAdditionalExpenses.RowID = result.RowID;
            if (!string.IsNullOrEmpty(result.wBookingStatus) && result.wBookingStatus == "C") {
                ActionAdditionalExpensesResultData.pAdditionalExpenses.wBookingStatus = "RF";
            } else {
                ActionAdditionalExpensesResultData.pAdditionalExpenses.wBookingStatus = "CL";
            }
            ActionAdditionalExpensesResultData.pAdditionalExpenses.wStatus = 'T';
            ActionAdditionalExpensesResultData.pAdditionalExpenses.wUpdBy = base.UpdateUserRid ?? 0;
            ActionAdditionalExpensesResultData.pAdditionalExpenses.wUpdDt = RollsMary.Share.Utils.Now;

            ActionAdditionalExpensesResultData.pBookingResult = new SetBookingResult();
            ActionAdditionalExpensesResultData.pBookingResult.RowID = result.wBookingRefRid;
            ActionAdditionalExpensesResultData.pBookingResult.wUpdBy = base.UpdateUserRid ?? 0;
            ActionAdditionalExpensesResultData.pBookingResult.wCancelBy = base.UpdateUserRid ?? 0;
        }

        private void SetBookingActivityLogForDelete(GetAdditionalExpenseLstResult result) {
            if (result != null) {
                string wCategory = string.Empty;
                if (SysInfo.mCRMDBLookup?.Count > 0) {
                    foreach (var item in SysInfo.mCRMDBLookup.Where(item => item.wType == "BOOKING_CATEGORY" && item.wStatus == 'A')) {
                        if (item.wTitle.ToUpper().Equals("ADDITIONALEXPENSES")) {
                            wCategory = item.wCode;
                            break;
                        }
                    }
                }

                if (string.IsNullOrEmpty(wCategory))
                    wCategory = "ADDITIONALEXPENSES";
            }
        }

        private void SendSMS(object pRecord) {
            try {
                var result = pRecord as GetAdditionalExpenseLstResult;
                // Send SMS
                CreatePopup(typeof(PopupCRMSMSPreviewView), "", new ModelBase() {
                    bPageActionType = SMSTemplateType.SMS_CRM_ADDITIONALEXPENSESBOOKING,
                    bRowID = result.wBookingRefRid,
                    bRefNo = "SMS_CRM_ADDITIONALEXPENSESBOOKING"
                }, true);
                //-----------------------------------------------------------------
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Send SMS - Additional Expense Booking", ex.Message));
            }
        }

        private async void UcList4VM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            __expenseTypeKey = long.Parse(SearchPanelVM.UcList4VM.Key ?? "0");
            ExpenseSubTypeLst = await Task.Factory.StartNew(() => LoadExpenseSubType());
            SearchPanelVM.UcList5VM.ItemList = ExpenseSubTypeLst.ToList();
        }

        private async Task LoadSearchPanelData() {
            try {
                DataList<Option> _serviceCounterLst = null;
                DataList<Option> _expenseTypeLst = null;
                DataList<Option> _expenseSubTypeLst = null;
                DataList<Option> _departmentLst = null;
                ObservableCollection<Option> _statusLst = null;

                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                        () => _serviceCounterLst = this.LoadServiceCounter(),
                        () => _expenseTypeLst = this.LoadExpenseType(),
                        () => _expenseSubTypeLst = this.LoadExpenseSubType(),
                        () => _departmentLst = this.LoadDepartment(),
                        () => _statusLst = this.LoadStatus());
                });

                ServiceCounterLst = _serviceCounterLst;
                ExpenseTypeLst = _expenseTypeLst;
                ExpenseSubTypeLst = _expenseSubTypeLst;
                ReqDeptCodeLst = _departmentLst;
                FollowUpDeptCodeLst = _departmentLst;
                StatusLst = _statusLst;

                this.SearchPanelVM = this.GetSearchPanelVM();
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private DataList<Option> LoadDepartment() {
            var _departmentLst = new DataList<Option> { new Option { Title = string.Empty, Key = string.Empty } };

            if (DepartmentLst.OptionsForRealDept?.Count > 0)
                _departmentLst.AddRange(DepartmentLst.OptionsForRealDept.Select(item => new Option { Title = item.Key.Trim() + " - " + item.Title.Trim(), Key = item.Key }));

            return _departmentLst;
        }

        private DataList<Option> LoadExpenseType() {
            var _expenseTypeLst = new DataList<Option> { new Option { Title = string.Empty, Key = "0" } };
            var _rp = __repository.GetExpenseType(new GetExpenseTypeRt() { pName = null, pwCode = null, bPageSize = int.MaxValue, pwExpenseCategory = null, pStatus = "A", bIp = LoginInfo.wCurrentIp });
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0)
                _expenseTypeLst.AddRange(_rp.wLst.OrderBy(item => item.wCode).Select(item => new Option { Title = item.wCode + " - " + item.wName, Key = item.RowID.ToString() }));

            return _expenseTypeLst;
        }

        private DataList<Option> LoadExpenseSubType() {
            var _expenseSubTypeLst = new DataList<Option> { new Option { Title = string.Empty, Key = "0" } };

            if (__expenseTypeKey > 0) {
                var _rp = __repository.GetExpenseSubtype(new GetExpenseSubtypeRt() { wExpenseTypeId = __expenseTypeKey.Value, bPageSize = int.MaxValue, bIp = LoginInfo.wCurrentIp });
                if (_rp?.msg == "OK" && _rp.wLst?.Length > 0)
                    _expenseSubTypeLst.AddRange(_rp.wLst.OrderBy(item => item.wCode).Select(item => new Option { Title = item.wCode + " - " + item.wName, Key = item.RowID.ToString() }));
            }

            return _expenseSubTypeLst;
        }

        private DataList<Option> LoadServiceCounter() {
            var _serviceCounterLst = new DataList<Option>();

            if (SysInfo.mServiceCounter?.Count > 0)
                _serviceCounterLst.AddRange(SysInfo.mServiceCounter.Select(item => new Option { Title = item.wCode + " - " + item.wName, Key = item.RowID.ToString() }));

            return _serviceCounterLst;
        }

        private ObservableCollection<Option> LoadStatus() {
            return Helper.Utils.GetLookupList("ADDITIONAL_EXPENSES_STATUS", false);
        }

        private async Task LoadData() {
            try {
                var _rp = await Task.Factory.StartNew(() => this.LoadData(UcPagerVM.PageNum, UcPagerVM.PageSize));
                var list = this.LoadDataCallback(_rp);
                if (list?.Length > 0) {
                    AdditionalExpenseInfoData = new ObservableCollection<GetAdditionalExpenseLstResult>(list);
                    UcPagerVM.RecordCount = list.FirstOrDefault()?.wRecordCount ?? 0;

                    SearchPanelVM.ShowShortSearchPanel();
                } else {
                    AdditionalExpenseInfoData?.Clear();
                    UcPagerVM.RecordCount = 0;
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private GetAdditionalExpenseLstRp LoadData(int pageNum, int pageSize) {
            var request = new GetAdditionalExpenseRt() {
                pOrderNo = __orderNoKey,
                pFromDebitDt = __fromDebitDtKey,
                pToDebitDt = __toDebitDtKey,
                pDebitAgentCodeIn = __debitAgentCodeInKey,
                pDebitCounterRidXML = __debitCounterRidXMLKeys.ToArray(),
                pReqDeptCd = __reqDeptCodeKey,
                pFollowUpDeptCd = __followUpDeptCodeKey,
                pExpenseType = __expenseTypeKey,
                pExpenseSubType = __expenseSubTypeKey,
                pRefNo = __refNoKey,
                pReqAgentCodeIn = __reqAgentCodeInKey,
                pBookingStatusXML = __bookingStatusXMLKeys.ToArray(),
                pSort = SortedCustomQueryColumn,
                bLangCd = LoginInfo.wUsrSysLang,
                bPageNum = pageNum,
                bPageSize = pageSize,
                bIp = LoginInfo.wCurrentIp
            };

            return __repository.GetAdditionalExpenseLst(request);
        }

        private GetAdditionalExpenseLstResult[] LoadDataCallback(GetAdditionalExpenseLstRp rp) {
            GetAdditionalExpenseLstResult[] list = null;

            if (rp.msg == "OK") {
                if (rp.wLst?.Length > 0) {
                    list = rp.wLst;

                    string _sort = UcPagerVM.SortParam ?? "";
                    if (!string.IsNullOrEmpty(_sort)) {
                        if (_sort.IndexOf("wDebitDt_DESC|") == 0) {
                            list = list.OrderByDescending(s => s.wDebitDt).ToArray();
                        } else if (_sort.IndexOf("|wDebitDt|") == 0) {
                            list = list.OrderBy(s => s.wDebitDt).ToArray();
                        } else if (_sort.IndexOf("|wDebitServiceCounter_DESC|") == 0) {
                            list = list.OrderByDescending(s => s.wDebitServiceCounter).ToArray();
                        } else if (_sort.IndexOf("|wDebitServiceCounter|") == 0) {
                            list = list.OrderBy(s => s.wDebitServiceCounter).ToArray();
                        } else if (_sort.IndexOf("|wAgentCode_Display_DESC|") == 0) {
                            list = list.OrderByDescending(s => s.wAgentCode_Display).ToArray();
                        } else if (_sort.IndexOf("|wAgentCode_Display|") == 0) {
                            list = list.OrderBy(s => s.wAgentCode_Display).ToArray();
                        } else if (_sort.IndexOf("|wPaymentMethod_DESC|") == 0) {
                            list = list.OrderByDescending(s => s.wPaymentMethod).ToArray();
                        } else if (_sort.IndexOf("|wPaymentMethod|") == 0) {
                            list = list.OrderBy(s => s.wPaymentMethod).ToArray();
                        } else if (_sort.IndexOf("|wTotalAmt_DESC|") == 0) {
                            list = list.OrderByDescending(s => s.wTotalAmt).ToArray();
                        } else if (_sort.IndexOf("|wTotalAmt|") == 0) {
                            list = list.OrderBy(s => s.wTotalAmt).ToArray();
                        } else if (_sort.IndexOf("|wOrderNo_DESC|") == 0) {
                            list = list.OrderByDescending(s => s.wOrderNo).ToArray();
                        } else if (_sort.IndexOf("|wOrderNo|") == 0) {
                            list = list.OrderBy(s => s.wOrderNo).ToArray();
                        } else if (_sort.IndexOf("|wExpenseTypeName_DESC|") == 0) {
                            list = list.OrderByDescending(s => s.wExpenseTypeName).ToArray();
                        } else if (_sort.IndexOf("|wExpenseTypeName|") == 0) {
                            list = list.OrderBy(s => s.wExpenseTypeName).ToArray();
                        } else if (_sort.IndexOf("|wExpenseSubtypeName_DESC|") == 0) {
                            list = list.OrderByDescending(s => s.wExpenseSubtypeName).ToArray();
                        } else if (_sort.IndexOf("|wExpenseSubtypeName|") == 0) {
                            list = list.OrderBy(s => s.wExpenseSubtypeName).ToArray();
                        } else if (_sort.IndexOf("|wBookingStatus|") == 0) {
                            list = list.OrderByDescending(s => s.wBookingStatus).ToArray();
                        } else if (_sort.IndexOf("|wBookingStatus|") == 0) {
                            list = list.OrderBy(s => s.wBookingStatus).ToArray();
                        } else if (_sort.IndexOf("|wCurrcode_DESC|") == 0) {
                            list = list.OrderByDescending(s => s.wCurrcode).ToArray();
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
                    pName = "pReqAgentCodeIn",
                    pControl = SearchControl.AgentCode,
                    pSeq = 3,
                    pVisibility = true,
                    pAgentCode_Text = Lang.txtQueryReqAgentCode_Display
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pDebitAgentCodeIn",
                    pControl = SearchControl.AgentCode2,
                    pSeq = 4,
                    pVisibility = true,
                    pAgentCode_Text = Lang.txtQueryAgentCode_Display
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pDebitCounterRidXML",
                    pControl = SearchControl.UcList1,
                    pSeq = 5,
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
                    pSeq = 6,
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
                    pSeq = 7,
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
                    pSeq = 8,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pText_Text = Lang.txtQueryOrderNo
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pExpenseType",
                    pControl = SearchControl.UcList4,
                    pVisibility = true,
                    pSeq = 9,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = ExpenseTypeLst.ToList(),
                    pUcList_ItemListName = Lang.txtQueryExpenseTypeName,
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pExpenseSubType",
                    pControl = SearchControl.UcList5,
                    pVisibility = true,
                    pSeq = 10,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = ExpenseSubTypeLst.ToList(),
                    pUcList_ItemListName = Lang.txtQueryExpenseSubtypeName,
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pBookingStatusXML",
                    pControl = SearchControl.UcList6,
                    pVisibility = true,
                    pSeq = 11,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = StatusLst.ToList(),
                    pUcList_ItemListName = Lang.wStatus,
                    pUcList_SelectionMode = SelectionMode.Multiple,
                    pUcList_ShowType = UcListShowType.ListBox
                });

            // Assign ItemList later in Preload()
            // Name must be CustomQueryView
            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "CustomQueryView",
                    pControl = SearchControl.UcList7,
                    pUcList_ItemListName = Lang.txtVisibleColumn,
                    pVisibility = true,
                    pSeq = 12,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = new List<Option>(),
                    pUcList_SelectionMode = SelectionMode.Multiple,
                    pUcList_ShowType = UcListShowType.CheckBox
                });

            _spvm.UcAgentCodeVM.IsPopup = false;
            _spvm.UcAgentCodeVM.IsShowAgentRemark = false;

            _spvm.UcAgentCodeVM2.IsPopup = false;
            _spvm.UcAgentCodeVM2.IsShowAgentRemark = false;

            _spvm.UcList4VM.PropertyChanged -= UcList4VM_PropertyChanged;
            _spvm.UcList4VM.PropertyChanged += UcList4VM_PropertyChanged;

            return _spvm;
        }
        #endregion PRIVATE FUNCTIONS
    }
}