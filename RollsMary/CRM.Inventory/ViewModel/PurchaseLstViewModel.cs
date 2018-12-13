using CRM.Inventory.InventoryService;
using CRM.Inventory.Service;
using CRM.Inventory.View;
using CRM.Share.View.Popup;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share;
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
using System.Threading.Tasks;
using System.Windows.Controls;
using System.Windows.Input;

namespace CRM.Inventory.ViewModel {
    class PurchaseLstViewModel : ViewModelBase {

        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__UcPagerVM != null) {
                __UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                __UcPagerVM.Cleanup();
            }
            if (SearchPanelVM != null) {
                SearchPanelVM.UcList6VM.PropertyChanged -= UcList6VM_PropertyChanged;
                SearchPanelVM.Cleanup();
            }

            base.Cleanup();

            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PurchaseLstViewModel>(TypeKey);
            /**************************************************************/
        }

        #region private properties
        private IInventoryRepository __repository;

        private string __lotNoKey = "";
        private string __vendorKey = "";
        private string __categoryKey = "";
        private string __agentCodeKey = "";
        private string __guestCodeKey = "";
        private DateTime? __fromDate;
        private DateTime? __toDate;
        private DateTime? __fromExpiryDt;
        private DateTime? __toExpiryDt;
        private string __purchaseStatusKey = "";
        private string __pType = "";
        private string __pIsExpired = "";
        private string __statusKey = "";
        private string __departmentKey = "";
        private string __saleStatusKey = "";
        private List<MultipleSelection<long>> __warehouseRidXMLKeys;

        #endregion private properties

        private UcPagerViewModel __UcPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (__UcPagerVM == null) {
                    __UcPagerVM = new UcPagerViewModel();
                    //__UcPagerVM.PageSize = 999;
                    __UcPagerVM.PageNum = 1;
                    __UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return __UcPagerVM;
            }
        }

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

        public PurchaseLstViewModel(IInventoryRepository pRepository) {
            __repository = pRepository;
        }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.PURCHASELST;
            ModuleTitle = "PURCHASELST";
            TitleName = Lang.txtPurchaseLst;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SaveCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            this.OnLoaded();
        }


        private async void OnLoaded() {

            this.IsBusy = true;
            await this.LoadSearchPanelData();
            this.SearchPanelVM.ShowShortSearchPanel();
            SearchPanelVM.UcList5VM.SelectedValue = "A";
            __statusKey = "A";
            __fromDate = (SearchPanelVM.UcDateTimePeriodVM != null) ? SearchPanelVM.UcDateTimePeriodVM.wFmDate : null;
            __toDate = (SearchPanelVM.UcDateTimePeriodVM != null) ? SearchPanelVM.UcDateTimePeriodVM.wToDate : null;
            __fromExpiryDt = (SearchPanelVM.UcDateTimePeriod2VM != null) ? SearchPanelVM.UcDateTimePeriod2VM.wFmDate : null;
            __toExpiryDt = (SearchPanelVM.UcDateTimePeriod2VM != null) ? SearchPanelVM.UcDateTimePeriod2VM.wToDate : null;


            SearchPanelVM.UcList6VM.PropertyChanged -= UcList6VM_PropertyChanged;
            SearchPanelVM.UcList6VM.PropertyChanged += UcList6VM_PropertyChanged;
            SearchPanelVM.UcList6VM.SelectedValue = LoginInfo.wDept;
            __departmentKey = LoginInfo.wDept;
            this.IsBusy = false;
            Run_Base_Command(CommandLst.SearchCommand);
        }

        private async Task LoadSearchPanelData() {
            try {
                ObservableCollection<Option> _statusLst = null;
                ObservableCollection<Option> _vendorLst = null;
                ObservableCollection<Option> _departmentLst = null;
                ObservableCollection<Option> _categoryLst = null;
                ObservableCollection<Option> _purchaseStatusLst = null;
                ObservableCollection<Option> _purchaseTypeLst = null;
                ObservableCollection<Option> _warehouseAllLst = null;
                ObservableCollection<Option> _expiredLst = null;
                ObservableCollection<Option> _saleStatusLst = null;

                await Task.Run(() => {
                    Parallel.Invoke(
                        () => _statusLst = this.LoadStatus(),
                        () => _vendorLst = this.LoadVendor(),
                        () => _departmentLst = this.LoadDepartment(),
                        () => _warehouseAllLst = this.LoadWarehouse(),
                        () => _categoryLst = this.LoadCategory(),
                        () => _purchaseStatusLst = this.LoadPurchaseStatus(),
                        () => _purchaseTypeLst = this.LoadPurchaseType(),
                        () => _saleStatusLst = this.LoadSaleStatus(),
                        () => _expiredLst = new ObservableCollection<Option> { new Option { Title = Lang.global_txtYes, Key = "" } });
                });

                StatusLst = _statusLst;
                VendorLst = _vendorLst;
                DepartmentLst = _departmentLst;
                CategoryLst = _categoryLst;
                PurchaseStatusLst = _purchaseStatusLst;
                PurchaseTypeLst = _purchaseTypeLst;
                WarehouseAllLst = _warehouseAllLst;
                ExpiredLst = _expiredLst;
                SaleStatusLst = _saleStatusLst;

                this.SearchPanelVM = this.GetSearchPanelVM();

            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }

        }


        public async override void Run_ListViewExportAllCommand(object pListView) {
            this.IsBusy = true;

            var _rp = await Task.Factory.StartNew(() => this.LoadData(1, int.MaxValue));
            var list = this.LoadDataCallback(_rp);
            if (list?.Length > 0 == true) {
                ExportToExcel.ExportFromListView<GetPurchaseLstResult>(pListView as ListView, list);
            }

            base.Run_ListViewExportAllCommand(pListView);

            this.IsBusy = false;
        }

        public async override void Run_ExportCommand() {
            try {
                this.IsBusy = true;

                this.GetFilterResult(false);

                var _filterLst = new Dictionary<string, string>() {
                    { "pLotNo", __lotNoKey },
                    { "pVendorRid",  __vendorKey},
                    { "pCategoryRid",  __categoryKey},
                    { "pAgentCodeIn",  __agentCodeKey},
                    { "pGuestCodeIn", __guestCodeKey},
                    { "pFromDt", __fromDate?.ToString("yyyy-MM-dd") },
                    { "pToDt", __toDate?.ToString("yyyy-MM-dd")},
                    { "pFromExpiryDt",  __fromExpiryDt?.ToString("yyyy-MM-dd")},
                    { "pToExpiryDt",  __toExpiryDt?.ToString("yyyy-MM-dd")},
                    { "pType", __pType },
                    { "pIsExpired", __pIsExpired},
                    { "pPurchaseStatus", __purchaseStatusKey},
                    { "pDepartmentCode", __departmentKey},
                    { "pWarehouseRid", __warehouseRidXMLKeys?.Count > 0 ? string.Join(",", __warehouseRidXMLKeys.Select(item => item.SelectionItem)) : null},
                    { "pStatus", __statusKey },
                    { "pSaleStatus", __saleStatusKey}
                };

                var _rt = new GetPurchaseReportRt() {
                    pXMLFilter = $"<Filter {string.Join(" ", _filterLst.Where(x => !string.IsNullOrWhiteSpace(x.Value)).Select(x => $"{x.Key}=\"{x.Value}\""))}/>",
                    pLangCd = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };

                var _rp = await Task.Run(() => __repository.GetPurchaseReport(_rt));
                if (_rp?.msg == "OK") {
                    if (_rp.wData?.Length > 0) {
                        Open_Files(_rp.wData, this.FunctionCd, ExportFileType.EXCEL, 0);
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    if (_rp != null)
                        ShowMessage(DialogType.Error, _rp.msg);
                }
            } catch (Exception e) {
                this.ShowMessage(DialogType.Error, e.Message);
            } finally {
                this.IsBusy = false;
            }
        }
        #region Command
        public override void Run_ResetCommand() {
            SearchPanelVM?.Reset();
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr = SearchPanelVM.GetSearchStr();
            GetFilterResult(false);
            SearchStr_Org = SearchPanelVM.GetSearchStr();
            UcPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }

        private void GetFilterResult(bool pIsInit) {
            __lotNoKey = "";
            __vendorKey = "";
            __categoryKey = "";
            __agentCodeKey = "";
            __guestCodeKey = "";
            __fromDate = null;
            __toDate = null;
            __fromExpiryDt = null;
            __toExpiryDt = null;
            __purchaseStatusKey = "";
            __pType = "";
            __pIsExpired = "";
            //__spvm.UcList5VM.SelectedValue = "A";
            __statusKey = "A";
            __departmentKey = "";
            __saleStatusKey = "";
            __warehouseRidXMLKeys = new List<MultipleSelection<long>>();

            if (!pIsInit) {
                __lotNoKey = SearchPanelVM.wText1;
                __vendorKey = SearchPanelVM.UcList1VM.Key;
                __categoryKey = SearchPanelVM.UcList3VM.Key;
                __agentCodeKey = Convert.ToString(string.IsNullOrEmpty(SearchPanelVM.UcAgentCodeVM.wAgentCodeIn) ? "" : SearchPanelVM.UcAgentCodeVM.wAgentCodeIn);
                __guestCodeKey = Convert.ToString(string.IsNullOrEmpty(SearchPanelVM.UcAgentCodeVM2.wAgentCodeIn) ? "" : SearchPanelVM.UcAgentCodeVM2.wAgentCodeIn);
                __fromDate = (SearchPanelVM.UcDateTimePeriodVM != null) ? SearchPanelVM.UcDateTimePeriodVM.wFmDate : null;
                __toDate = (SearchPanelVM.UcDateTimePeriodVM != null) ? SearchPanelVM.UcDateTimePeriodVM.wToDate : null;
                __fromExpiryDt = (SearchPanelVM.UcDateTimePeriod2VM != null) ? SearchPanelVM.UcDateTimePeriod2VM.wFmDate : null;
                __toExpiryDt = (SearchPanelVM.UcDateTimePeriod2VM != null) ? SearchPanelVM.UcDateTimePeriod2VM.wToDate : null;
                __purchaseStatusKey = SearchPanelVM.UcList4VM.Key;
                __pType = SearchPanelVM.UcList10VM.Key;
                __statusKey = SearchPanelVM.UcList5VM?.Key ?? __statusKey;
                __departmentKey = SearchPanelVM.UcList6VM.Key;
                __saleStatusKey = SearchPanelVM.UcList2VM.Key;
                SearchPanelVM.UcList7VM.ItemList.Where(obj => obj.IsSelected == true && obj.Key != "").ToList().ForEach(obj => { __warehouseRidXMLKeys.Add(new MultipleSelection<long>() { SelectionItem = long.Parse(obj.Key) }); });
                __pIsExpired = SearchPanelVM.UcList9VM.ItemList.Any(obj => obj.IsSelected == true) ? "Y" : "N";
            }
        }


        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.PURCHASELST };
            CreatePopup(typeof(PurchaseDtlView), "", _param, true, ActionType.INSERT);

            Run_Base_Command(CommandLst.SearchCommand);
        }

        #endregion

        #region GridCommand

        #region EditCommand
        private ICommand __editGridCommand;
        public ICommand EditGridCommand {
            get {
                if (__editGridCommand == null) {
                    __editGridCommand = new RelayCommand<object>((param) => EditData(param));
                }
                return __editGridCommand;
            }
        }

        private async void EditData(object pRecord) {
            GetPurchaseLstResult result = pRecord as GetPurchaseLstResult;
            ModelBase _param = new ModelBase() { bRowID = result.RowID, bData = result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.PURCHASELST };
            CreatePopup(typeof(PurchaseDtlView), "", _param, true, ActionType.UPDATE);

            this.IsBusy = true;
            await LoadData();
            this.IsBusy = false;
        }

        #endregion

        #region DelCommand
        private ICommand __delGridCommand;
        public ICommand DelGridCommand {
            get {
                if (__delGridCommand == null) {
                    __delGridCommand = new RelayCommand<object>((param) => DelData(param));
                }
                return __delGridCommand;
            }
        }
        private void DelData(object pRecord) {
            Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord });
        }
        #endregion

        #region sendSMS
        private ICommand __sendSMSCommand;
        public ICommand SendSMSCommand {
            get {
                if (__sendSMSCommand == null) {
                    __sendSMSCommand = new RelayCommand<object>((param) => SendSMS(param));
                }
                return __sendSMSCommand;
            }
        }

        private void SendSMS(object pRecord) {
            try {
                GetPurchaseLstResult result = pRecord as GetPurchaseLstResult;
                CreatePopup(typeof(PopupCRMSMSPreviewView), "", new ModelBase() {
                    bPageActionType = SMSTemplateType.SMS_CRM_PURCHASE_REMINDER,
                    bRowID = result.RowID,
                    bRefNo = "SMS_CRM_PURCHASE_REMINDER",
                    bMsg = result.wNotifier,
                    bAgentCodeIn = result.wAgentCodeIn
                }, true);
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Send SMS - PURCHASE_REMINDER", e.Message));
            }
        }
        #endregion

        #endregion

        #region Data Binding  
        private ObservableCollection<GetPurchaseLstResult> __PurchaseLstData;
        public ObservableCollection<GetPurchaseLstResult> PurchaseLstData {
            get { return __PurchaseLstData; }
            set {
                Set(() => PurchaseLstData, ref __PurchaseLstData, value);
            }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }

        private ObservableCollection<Option> __purchasestatusLst;
        public ObservableCollection<Option> PurchaseStatusLst {
            get { return this.__purchasestatusLst; }
            set { Set(() => PurchaseStatusLst, ref __purchasestatusLst, value); }
        }

        private ObservableCollection<Option> __purchasetypeLst;
        public ObservableCollection<Option> PurchaseTypeLst {
            get { return this.__purchasetypeLst; }
            set { Set(() => PurchaseTypeLst, ref __purchasetypeLst, value); }
        }

        private ObservableCollection<Option> __vendorLst;
        public ObservableCollection<Option> VendorLst {
            get { return this.__vendorLst; }
            set { Set(() => VendorLst, ref __vendorLst, value); }
        }
        private ObservableCollection<Option> __warehouseLst;
        public ObservableCollection<Option> WarehouseLst {
            get { return this.__warehouseLst; }
            set { Set(() => WarehouseLst, ref __warehouseLst, value); }
        }
        private ObservableCollection<Option> __categoryLst;
        public ObservableCollection<Option> CategoryLst {
            get { return this.__categoryLst; }
            set { Set(() => CategoryLst, ref __categoryLst, value); }
        }

        private ObservableCollection<Option> __purchaseLst;
        public ObservableCollection<Option> PurchaseLst {
            get { return this.__purchaseLst; }
            set { Set(() => PurchaseLst, ref __purchaseLst, value); }
        }

        private ObservableCollection<Option> __warehouseAllLst;
        public ObservableCollection<Option> WarehouseAllLst {
            get { return __warehouseAllLst; }
            set { Set(() => WarehouseAllLst, ref __warehouseAllLst, value); }
        }


        private ObservableCollection<Option> __departmentLst;
        public ObservableCollection<Option> DepartmentLst {
            get { return this.__departmentLst; }
            set { Set(() => DepartmentLst, ref __departmentLst, value); }
        }

        private ObservableCollection<Option> __expiredLst;
        private ObservableCollection<Option> ExpiredLst {
            get { return __expiredLst; }
            set { Set(() => ExpiredLst, ref __expiredLst, value); }
        }

        private ObservableCollection<Option> __saleStatusLst;
        public ObservableCollection<Option> SaleStatusLst {
            get { return __saleStatusLst; }
            set { Set(() => SaleStatusLst, ref __saleStatusLst, value); }
        }
        #endregion

        #region Function

        private async Task LoadData() {

            var _rp = await Task.Factory.StartNew(() => this.LoadData(UcPagerVM.PageNum, UcPagerVM.PageSize));
            var list = this.LoadDataCallback(_rp);
            if (list?.Length > 0) {
                PurchaseLstData = new ObservableCollection<GetPurchaseLstResult>(list);
                PurchaseLstData.Foreach(item => item.wIsAllowDel = ((item.wStatus != 'A' || item.wPurchaseStatus == "COMPLETE" || !WarehouseLst.Where(q => q.Key == item.wInWarehouseRid.ToString()).Any()) ? false : true));
                UcPagerVM.RecordCount = PurchaseLstData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                SearchPanelVM.ShowShortSearchPanel();

            } else {
                if (PurchaseLstData != null)
                    PurchaseLstData.Clear();

                UcPagerVM.RecordCount = 0;
            }
        }

        private GetPurchaseLstRp LoadData(int pageNum, int pageSize) {

            GetPurchaseLstRt _rt = new GetPurchaseLstRt() {
                pLotNo = string.IsNullOrEmpty(__lotNoKey) ? "" : __lotNoKey,
                pVendorRid = string.IsNullOrEmpty(__vendorKey) ? 0 : Convert.ToInt64(__vendorKey),
                pCategoryRid = string.IsNullOrEmpty(__categoryKey) ? 0 : Convert.ToInt64(__categoryKey),
                pAgentCodeIn = __agentCodeKey,
                pGuestCodeIn = __guestCodeKey,
                pFromDt = __fromDate,
                pToDt = __toDate,
                pFromExpiryDt = __fromExpiryDt,
                pToExpiryDt = __toExpiryDt,
                pType = string.IsNullOrEmpty(__pType) ? "" : __pType,
                pIsExpired = __pIsExpired,
                pPurchaseStatus = string.IsNullOrEmpty(__purchaseStatusKey) ? "" : __purchaseStatusKey,
                pDepartmentCode = string.IsNullOrEmpty(__departmentKey) ? "" : __departmentKey,
                pWarehouseRidXML = __warehouseRidXMLKeys == null ? null : __warehouseRidXMLKeys.ToArray(),
                pLang = LoginInfo.wUsrSysLang,
                pStatus = string.IsNullOrEmpty(__statusKey) ? ' ' : Convert.ToChar(__statusKey),
                pSaleStatus = __saleStatusKey.IsNull(string.Empty),
                pPageNum = pageNum,
                pPageSize = pageSize,
                bIp = LoginInfo.wCurrentIp
            };
            return __repository.GetPurchaseLst(_rt);
        }


        private GetPurchaseLstResult[] LoadDataCallback(GetPurchaseLstRp _rp) {
            if (_rp.msg == "OK") {
                if ((_rp?.wLst?.Length ?? 0) > 0) {

                    // Merge with Vendor, type, Purchase type and Warehouse List                                               
                    foreach (var item in _rp.wLst) {
                        item.wLotNoDisplay = item.wLotNo.Substring(item.wLotNo.IndexOf('-') + 1, item.wLotNo.Length - item.wLotNo.IndexOf('-') - 1);
                        item.wVendorName = VendorLst.Where(v => v.Key == Convert.ToString(item.wVendorRid)).FirstOrDefault()?.Title ?? "";
                        item.wInWarehouseName = WarehouseAllLst.Where(v => v.Key == Convert.ToString(item.wInWarehouseRid)).FirstOrDefault()?.Title ?? "";
                        item.wPurchaseTypeName = PurchaseTypeLst.Where(v => v.Key == item.wType).FirstOrDefault()?.Title ?? "";
                        item.wPurchaseStatusName = PurchaseStatusLst.Where(v => v.Key == item.wPurchaseStatus).FirstOrDefault()?.Title ?? "";
                        item.wMaturityDate = string.IsNullOrEmpty(item.wAgentCodeIn) ? null : ((item.wMaturityDate?.Date == null || item.wMaturityDate?.Date.ToString("yyyy-MM-dd") == "0001-01-01") && item.wPurchaseStatus == "COMPLETE") ? DateTime.Now.AddDays(90) : item.wMaturityDate;
                        item.wStockStatus = item.wMaturityDate?.Date == null ? null : DateTime.Now.Date.CompareTo(item.wMaturityDate?.Date) < 0 ? Lang.global_txtNotExpired : Lang.global_txtExpired;

                        // 落單服務櫃台
                        var _serviceCounter = SysInfo.mServiceCounter?.FirstOrDefault(x => x.RowID == item.wPurchaseCounter.TryParse<long>());
                        if (_serviceCounter != null)
                            item.wPurchaseCounter = $"{_serviceCounter.wCode} - {_serviceCounter.wName}";
                    }

                    return _rp.wLst;
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }
            return null;
        }


        private ObservableCollection<Option> LoadStatus() {
            ObservableCollection<Option> statusList = new ObservableCollection<Option>();
            statusList.Add(new Option { Title = Lang.txtAll, Key = "" });

            if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "COMMON_STATUS"))
                    statusList.Add(new Option { Title = result.wTitle, Key = result.wCode.ToString() });
            }

            return statusList;
        }

        private ObservableCollection<Option> LoadPurchaseStatus() {
            ObservableCollection<Option> _lst = new ObservableCollection<Option>();
            _lst.Add(new Option { Title = Lang.txtAll, Key = "" });
            try {

                GetProcessLstRp _rp = __repository.GetProcessLst(new GetProcessLstRt() { pScopeType = "STATE", pProcessType = "INVENTORY_PURCHASE", bIp = LoginInfo.wCurrentIp });
                if (_rp != null && _rp.wLst.Count() > 0) {
                    foreach (var result in _rp.wLst.GroupBy(x => x.wCurrectStepValue).Select(x => new { wCurrectStepValue = x.Key }).ToList()) {
                        _lst.Add(new Option { Title = SysInfo.mCRMDBLookup.Where(x => x.wType.Equals("INVENTORY_PURCHASE") && x.wCode.Equals(result.wCurrectStepValue))?.FirstOrDefault()?.wTitle, Key = result.wCurrectStepValue });
                    }
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
            return _lst;
        }
        private ObservableCollection<Option> LoadPurchaseType() {
            ObservableCollection<Option> _lst = new ObservableCollection<Option>();
            _lst.Add(new Option { Title = Lang.txtAll, Key = "" });

            if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "PURCHASE_TYPE" && obj.wStatus == 'A'))
                    _lst.Add(new Option { Title = result.wTitle, Key = result.wCode.ToString() });
            }

            return _lst;
        }

        private ObservableCollection<Option> LoadVendor() {
            ObservableCollection<Option> _lst = new ObservableCollection<Option>();
            _lst.Add(new Option { Title = Lang.txtAll, Key = "" });
            try {
                var _rp = __repository.GetVendorLst(new GetVendorLstRt() {
                    pName = "",
                    pTel = "",
                    pStatus = ' ',
                    pPageNum = 1,
                    pPageSize = 9999,
                    bIp = LoginInfo.wCurrentIp
                });
                if (_rp != null && _rp.wLst.Count() > 0) {
                    foreach (GetVendorLstResult result in _rp.wLst.ToList())
                        _lst.Add(new Option { Title = (LoginInfo.wUsrSysLang == "zh-TW" ? result.wCName : result.wEName), Key = result.RowID.ToString() });
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
            return _lst;
        }

        private ObservableCollection<Option> LoadWarehouse(string pDeptCd = "") {
            ObservableCollection<Option> _warehouseLst = new ObservableCollection<Option>();
            if (pDeptCd == "")
                _warehouseLst.Add(new Option { Title = Lang.All, Key = "" });
            try {

                GetWarehouseLstRp _rp = __repository.GetWarehouseLst(new GetWarehouseLstRt() { pRowID = 0, pName = "", pDepartmentCode = pDeptCd, pCounterRid = 0, pIsDefault = ' ', pWarehouseRidXML = null, pStatus = ' ', pPageNum = 1, pPageSize = int.MaxValue, bIp = LoginInfo.wCurrentIp });
                foreach (GetWarehouseLstResult _result in _rp.wLst) {
                    _warehouseLst.Add(new Option { Title = LoginInfo.wUsrSysLang.ToLower() == "en-gb" ? _result.wEName : _result.wCName, Key = _result.RowID.ToString() });
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
            return _warehouseLst;
        }

        private ObservableCollection<Option> LoadDepartment() {
            ObservableCollection<Option> _departmentLst = new ObservableCollection<Option>();
            _departmentLst.Add(new Option { Title = Lang.txtAll, Key = "" });

            _departmentLst.AddRange(RollsMary.Share.Global.OptionLst.DepartmentLst.OptionsForRealDept);

            return _departmentLst;
        }
        private ObservableCollection<Option> LoadCategory() {
            ObservableCollection<Option> _lst = new ObservableCollection<Option>();
            _lst.Add(new Option { Title = Lang.txtAll, Key = "" });
            try {
                GetItemCategoryLstRp _rp = __repository.GetItemCategoryLst(new GetItemCategoryLstRt() {
                    pName = "",
                    pStatus = ' ',
                    pPageNum = 1,
                    pPageSize = 99999,
                    bIp = LoginInfo.wCurrentIp
                });

                if (_rp != null && _rp.wLst.Count() > 0) {
                    foreach (GetItemCategoryLstResult result in _rp.wLst.ToList())
                        _lst.Add(new Option { Title = (LoginInfo.wUsrSysLang == "zh-TW" ? result.wCName : result.wEName), Key = result.RowID.ToString() });
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
            return _lst;
        }

        private ObservableCollection<Option> LoadSaleStatus() {
            var _lst = new ObservableCollection<Option> {
                new Option { Title = Lang.txtAll, Key = string.Empty },
                new Option { Key = "OPEN" },
                new Option { Key = "COMPLETE" }
            };

            _lst.Where(item => !string.IsNullOrWhiteSpace(item.Key)).Foreach(item => item.Title = SysInfo.mCRMDBLookup.FirstOrDefault(x => x.wType == "INVENTORY_SALES" && x.wStatus == 'A' && x.wCode == item.Key)?.wTitle);

            return _lst;
        }
        #endregion

        #region UC      
        //Search Panel Binding      

        private SearchPanelViewModel GetSearchPanelVM() {
            var _spvm = new SearchPanelViewModel(this.FunctionCd) {
                SearchPanelModel = new List<SearchPanelModel>()
            };

            _spvm.SearchPanelModel.Add(
                    new SearchPanelModel {
                        pControl = SearchControl.Text1,
                        pSeq = 1,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pText_Text = Lang.wLotNo
                    });
            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pControl = SearchControl.UcList1,
                    pUcList_ItemListName = Lang.wVendorName,
                    pVisibility = true,
                    pSeq = 2,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = VendorLst?.ToList() ?? new List<Option>(),
                    pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pControl = SearchControl.UcList6,
                    pUcList_ItemListName = Lang.wDepartment,
                    pVisibility = true,
                    pSeq = 3,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = DepartmentLst?.ToList() ?? new List<Option>(),
                    pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
           new SearchPanelModel {
               pName = "pWarehouseRidXML",
               pControl = SearchControl.UcList7,
               pSeq = 4,
               pVisibility = true,
               pParentPanel = ParentPanel.NormalPanel,
               pUcList_ItemList = WarehouseLst?.ToList() ?? new List<Option>(),
               pUcList_ItemListName = Lang.txtWarehouse,
               pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Multiple,
               pUcList_ShowType = UcListShowType.ListBox
           });
            _spvm.SearchPanelModel.Add(
               new SearchPanelModel {
                   pName = "pAgentCodeIn",
                   pControl = SearchControl.AgentCode,
                   _pAgentCode_Text = Lang.txtOrderAccount,
                   pSeq = 5,
                   pVisibility = true,
               });
            _spvm.SearchPanelModel.Add(
              new SearchPanelModel {
                  pName = "pGuestCodeIn",
                  pControl = SearchControl.AgentCode2,
                  _pAgentCode_Text = Lang.txtGuestAccount,
                  pSeq = 6,
                  pVisibility = true,
              });
            _spvm.SearchPanelModel.Add(
              new SearchPanelModel {
                  pControl = SearchControl.UcList3,
                  pUcList_ItemListName = Lang.txtItemCategory,
                  pVisibility = true,
                  pSeq = 7,
                  pParentPanel = ParentPanel.NormalPanel,
                  pUcList_ItemList = CategoryLst?.ToList() ?? new List<Option>(),
                  pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                  pUcList_ShowType = UcListShowType.ComboBox
              });
            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pControl = SearchControl.DateTimePeriod,
                    pSeq = 8,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pDatePeriod_txtDatePeriod = Lang.wTime,
                    pDatePeriod_IsShowDateShift = false,
                    pDatePeriod_IsShowTime = false
                });
            //---------------------------------------------------
            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pControl = SearchControl.DateTimePeriod2,
                    pSeq = 9,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pDatePeriod_txtDatePeriod = Lang.wExpiryDate,
                    pDatePeriod_IsShowDateShift = false,
                    pDatePeriod_IsShowTime = false
                });
            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pControl = SearchControl.UcList9,
                    pUcList_ItemListName = Lang.global_txtExpired,
                    pVisibility = true,
                    pSeq = 10,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = ExpiredLst?.ToList() ?? new List<Option>(),
                    pUcList_SelectionMode = SelectionMode.Multiple,
                    pUcList_ShowType = UcListShowType.ListBox
                });
            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pControl = SearchControl.UcList10,
                    pUcList_ItemListName = Lang.txtType,
                    pVisibility = true,
                    pSeq = 11,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = PurchaseTypeLst?.ToList() ?? new List<Option>(),
                    pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });
            //---------------------------------
            _spvm.SearchPanelModel.Add(
                 new SearchPanelModel {
                     pControl = SearchControl.UcList4,
                     pUcList_ItemListName = Lang.wPurchaseStatus,
                     pVisibility = true,
                     pSeq = 12,
                     pParentPanel = ParentPanel.NormalPanel,
                     pUcList_ItemList = PurchaseStatusLst?.ToList() ?? new List<Option>(),
                     pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                     pUcList_ShowType = UcListShowType.ComboBox
                 });

            _spvm.SearchPanelModel.Add(
                 new SearchPanelModel {
                     pControl = SearchControl.UcList2,
                     pUcList_ItemListName = Lang.wSalesStatus,
                     pVisibility = true,
                     pSeq = 13,
                     pParentPanel = ParentPanel.NormalPanel,
                     pUcList_ItemList = SaleStatusLst.ToList(),
                     pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                     pUcList_ShowType = UcListShowType.ComboBox
                 });

            _spvm.SearchPanelModel.Add(
                 new SearchPanelModel {
                     pControl = SearchControl.UcList5,
                     pUcList_ItemListName = Lang.wStatus,
                     pVisibility = true,
                     pSeq = 14,
                     pParentPanel = ParentPanel.NormalPanel,
                     pUcList_ItemList = StatusLst?.ToList() ?? new List<Option>(),
                     pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                     pUcList_ShowType = UcListShowType.ComboBox
                 });

            _spvm.UcAgentCodeVM.IsPopup = false;
            _spvm.UcAgentCodeVM.IsShowAgentRemark = false;
            _spvm.UcAgentCodeVM2.IsPopup = false;
            _spvm.UcAgentCodeVM2.IsShowAgentRemark = false;

            return _spvm;
        }

        #endregion

        #region UcPagerVM
        private async void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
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

        #endregion
        #region ProcessAction
        public async override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            switch (pActionType) {
                case "DELETE":
                    DelRecord(pParam.bData);

                    this.IsBusy = true;
                    await LoadData();
                    this.IsBusy = false;

                    break;
            }
        }
        #endregion

        #region Del Record
        private async void DelRecord(object pRecord) {
            IsBusy = true;
            try {

                GetPurchaseLstResult _result = pRecord as GetPurchaseLstResult;
                _result.wUpdBy = (long)base.UpdateUserRid;
                _result.RecordState = "D";

                SetPurchaseRt _setRt = new SetPurchaseRt();
                GetPurchaseResult[] _lst = new GetPurchaseResult[1];
                _lst[0] = Utils.CastWithPropertyNames<GetPurchaseResult>(_result);
                _setRt.pLst = _lst;
                _setRt.bMainCompNo = LoginInfo.wCompMainNo;
                _setRt.bIp = LoginInfo.wCurrentIp;
                SetPurchaseRp _setRp = await Task.Factory.StartNew(() => __repository.SetPurchase(_setRt));

                if (!_setRp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Purchase - Delete", ParamIn.bActionType.ToString(), _setRp.msg));
                } else {
                    await LoadData();
                    ShowMessage(DialogType.Information, Lang.Msg_DelSuccess);
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Purchase - Delete", ex.Message));
            } finally {
                IsBusy = false;
            }
        }
        #endregion

        #region SPVM
        private void UcList6VM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            try {
                this.IsBusy = true;
                WarehouseLst = this.LoadWarehouse((sender as UcListViewModel).SelectedValue);
                this.IsBusy = false;

                SearchPanelVM.UcList7VM.ItemList = WarehouseLst.OrderBy(ob => ob.Title).ToList();
                SearchPanelVM.RefreshLayout();
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }
        #endregion
    }
}
