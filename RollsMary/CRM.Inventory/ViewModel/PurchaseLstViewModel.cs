using CRM.Inventory.InventoryService;
using CRM.Inventory.Service;
using CRM.Inventory.View;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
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
            if (__searchPanelVM != null) {
                __searchPanelVM.UcList6VM.PropertyChanged -= UcList6VM_PropertyChanged;
                __searchPanelVM.Cleanup();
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
        private string __warehouseKey = "";
        private string __categoryKey = "";
        private string __agentCodeKey = "";
        private DateTime? __fromDate;
        private DateTime? __toDate;
        private string __purchaseStatusKey = "";
        private string __statusKey = "";
        private string __departmentKey = "";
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
            __searchPanelVM.UcList5VM.SelectedValue = "A";
            __statusKey = "A";
            __fromDate = (__searchPanelVM.UcDateTimePeriodVM != null) ? __searchPanelVM.UcDateTimePeriodVM.wFmDate : null;
            __toDate = (__searchPanelVM.UcDateTimePeriodVM != null) ? __searchPanelVM.UcDateTimePeriodVM.wToDate : null;

            __searchPanelVM.UcList6VM.PropertyChanged -= UcList6VM_PropertyChanged;
            __searchPanelVM.UcList6VM.PropertyChanged += UcList6VM_PropertyChanged;
            __searchPanelVM.UcList6VM.SelectedValue = LoginInfo.wDept;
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
                DataList<Option> _warehouseLst = null;
                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                        () => _statusLst = this.LoadStatus(),
                        () => _vendorLst = this.LoadVendor(),
                        () => _departmentLst = this.LoadDepartment(),
                        () => _warehouseLst = this.LoadWarehouse(),
                        () => _categoryLst = this.LoadCategory(),
                        () => _purchaseStatusLst = this.LoadPurchaseStatus(),
                        () => _purchaseTypeLst = this.LoadPurchaseType());
                });

                StatusLst = _statusLst;
                VendorLst = _vendorLst;
                DepartmentLst = _departmentLst;
                CategoryLst = _categoryLst;
                PurchaseStatusLst = _purchaseStatusLst;
                PurchaseTypeLst = _purchaseTypeLst;
                WarehouseLst = _warehouseLst;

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

        #region Command
        public async override void Run_ResetCommand() {
            if (__searchPanelVM != null) {
                __searchPanelVM.Reset();
            }
            GetFilterResult(true);
            this.IsBusy = true;
            await LoadData();
            this.IsBusy = false;
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            return base.Before_SearchCommand();
        }

        public async override void Run_SearchCommand() {
            SearchStr = __searchPanelVM.GetSearchStr();
            GetFilterResult(false);
            __UcPagerVM.PageNum = 1;
            this.IsBusy = true;
            await LoadData();
            this.IsBusy = false;
            base.Run_SearchCommand();
        }

        private void GetFilterResult(bool pIsInit) {
            __lotNoKey = "";
            __vendorKey = "";
            __warehouseKey = "";
            __categoryKey = "";
            __agentCodeKey = "";
            __fromDate = null;
            __toDate = null;
            __purchaseStatusKey = "";
            //__spvm.UcList5VM.SelectedValue = "A";
            __statusKey = "A";
            __departmentKey = "";
            __warehouseRidXMLKeys = new List<MultipleSelection<long>>();

            if (!pIsInit) {
                __lotNoKey = __searchPanelVM.wText1;
                __vendorKey = __searchPanelVM.UcList1VM.Key;
                // __warehouseKey = __spvm.UcList2VM.Key;
                __categoryKey = __searchPanelVM.UcList3VM.Key;
                __agentCodeKey = Convert.ToString(string.IsNullOrEmpty(__searchPanelVM.UcAgentCodeVM.wAgentCodeIn) ? "" : __searchPanelVM.UcAgentCodeVM.wAgentCodeIn);
                __fromDate = (__searchPanelVM.UcDateTimePeriodVM != null) ? __searchPanelVM.UcDateTimePeriodVM.wFmDate : null;
                __toDate = (__searchPanelVM.UcDateTimePeriodVM != null) ? __searchPanelVM.UcDateTimePeriodVM.wToDate : null;
                __purchaseStatusKey = __searchPanelVM.UcList4VM.Key;
                __statusKey = __searchPanelVM.UcList5VM?.Key ?? __statusKey;
                __departmentKey = __searchPanelVM.UcList6VM.Key;
                __searchPanelVM.UcList7VM.ItemList.Where(obj => obj.IsSelected == true && obj.Key != "").ToList().ForEach(obj => { __warehouseRidXMLKeys.Add(new MultipleSelection<long>() { SelectionItem = long.Parse(obj.Key) }); });
            }
        }


        public async override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.PURCHASELST };
            CreatePopup(typeof(PurchaseDtlView), "", _param, true, ActionType.INSERT);
            this.IsBusy = true;
            await LoadData();
            this.IsBusy = false;
            base.Run_AddCommand();
        }

        #endregion

        private bool __isReturnBusy = false;
        public bool IsReturnBusy {
            get { return __isReturnBusy; }
            set { Set(() => IsReturnBusy, ref __isReturnBusy, value); }
        }


        #region GridCommand

        #region EditCommand
        private ICommand __editGrid;
        public ICommand editGrid {
            get {
                if (__editGrid == null) {
                    __editGrid = new RelayCommand<object>((param) => EditData(param));
                }
                return __editGrid;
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
        private ICommand __delGrid;
        public ICommand delGrid {
            get {
                if (__delGrid == null) {
                    __delGrid = new RelayCommand<object>((param) => DelData(param));
                }
                return __delGrid;
            }
        }
        private void DelData(object pRecord) {
            Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord });
        }
        #endregion

        #endregion

        #region Data Binding  
        private ObservableCollection<GetPurchaseLstResult> __PurchaseLstData;
        public ObservableCollection<GetPurchaseLstResult> PurchaseLstData {
            get { return __PurchaseLstData; }
            set {
                Set(() => PurchaseLstData, ref __PurchaseLstData, value);
                RaisePropertyChanged("PurchaseLstData");
            }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
                RaisePropertyChanged("StatusLst");
            }
        }

        private ObservableCollection<Option> __purchasestatusLst;
        public ObservableCollection<Option> PurchaseStatusLst {
            get { return this.__purchasestatusLst; }
            set {
                Set(() => PurchaseStatusLst, ref __purchasestatusLst, value);
                RaisePropertyChanged("PurchaseStatusLst");
            }
        }

        private ObservableCollection<Option> __purchasetypeLst;
        public ObservableCollection<Option> PurchaseTypeLst {
            get { return this.__purchasetypeLst; }
            set {
                Set(() => PurchaseTypeLst, ref __purchasetypeLst, value);
                RaisePropertyChanged("PurchaseTypeLst");
            }
        }

        private ObservableCollection<Option> __vendorLst;
        public ObservableCollection<Option> VendorLst {
            get { return this.__vendorLst; }
            set {
                Set(() => VendorLst, ref __vendorLst, value);
                RaisePropertyChanged("VendorLst");
            }
        }
        private ObservableCollection<Option> __warehouseLst;
        public ObservableCollection<Option> WarehouseLst {
            get { return this.__warehouseLst; }
            set {
                Set(() => WarehouseLst, ref __warehouseLst, value);
                RaisePropertyChanged("WarehousLst");
            }
        }
        private ObservableCollection<Option> __categoryLst;
        public ObservableCollection<Option> CategoryLst {
            get { return this.__categoryLst; }
            set {
                Set(() => CategoryLst, ref __categoryLst, value);
                RaisePropertyChanged("CategoryLst");
            }
        }

        private ObservableCollection<Option> __purchaseLst;
        public ObservableCollection<Option> PurchaseLst {
            get { return this.__purchaseLst; }
            set {
                Set(() => PurchaseLst, ref __purchaseLst, value);
                RaisePropertyChanged("PurchaseLst");
            }
        }

        private List<GetWarehouseLstResult> __WarehouseLstResultByLoginData;
        public List<GetWarehouseLstResult> WarehouseLstResultByLoginData {
            get { return __WarehouseLstResultByLoginData; }
            set {
                Set(() => WarehouseLstResultByLoginData, ref __WarehouseLstResultByLoginData, value);
                RaisePropertyChanged("GetWarehouseLstResultByLoginData");
            }
        }

        private ObservableCollection<Option> __departmentLst;
        public ObservableCollection<Option> DepartmentLst {
            get { return this.__departmentLst; }
            set {
                Set(() => DepartmentLst, ref __departmentLst, value);
                RaisePropertyChanged("DepartmentLst");
            }
        }
        #endregion

        #region Function

        private async Task LoadData() {

            var _rp = await Task.Factory.StartNew(() => this.LoadData(__UcPagerVM.PageNum, __UcPagerVM.PageSize));
            var list = this.LoadDataCallback(_rp);
            if (list?.Length > 0) {
                PurchaseLstData = new ObservableCollection<GetPurchaseLstResult>(list);
                PurchaseLstData.Foreach(item => item.wIsAllowDel = ((item.wStatus != 'A' || item.wPurchaseStatus == "COMPLETE" || !WarehouseLstResultByLoginData.Where(q => q.RowID == item.wInWarehouseRid).Any()) ? false : true));
                __UcPagerVM.RecordCount = PurchaseLstData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                if (__searchPanelVM != null) {
                    __searchPanelVM.ShowShortSearchPanel();
                }
            } else {
                if (PurchaseLstData != null)
                    PurchaseLstData.Clear();

                __UcPagerVM.RecordCount = 0;
            }
        }

        private GetPurchaseLstRp LoadData(int pageNum, int pageSize) {

            GetPurchaseLstRt _rt = new GetPurchaseLstRt() {
                pLotNo = string.IsNullOrEmpty(__lotNoKey) ? "" : __lotNoKey,
                pVendorRid = string.IsNullOrEmpty(__vendorKey) ? 0 : Convert.ToInt64(__vendorKey),
                pWarehouseRid = string.IsNullOrEmpty(__warehouseKey) ? 0 : Convert.ToInt64(__warehouseKey),
                pCategoryRid = string.IsNullOrEmpty(__categoryKey) ? 0 : Convert.ToInt64(__categoryKey),
                pAgentCodeIn = __agentCodeKey,
                pFromDt = __fromDate,
                pToDt = __toDate,
                pPurchaseStatus = string.IsNullOrEmpty(__purchaseStatusKey) ? "" : __purchaseStatusKey,
                pDepartmentCode = string.IsNullOrEmpty(__departmentKey) ? "" : __departmentKey,
                pWarehouseRidXML = __warehouseRidXMLKeys == null ? null : __warehouseRidXMLKeys.ToArray(),
                pLang = LoginInfo.wUsrSysLang,
                pStatus = string.IsNullOrEmpty(__statusKey) ? ' ' : Convert.ToChar(__statusKey),
                pPageNum = pageNum,
                pPageSize = pageSize,
                bIp = LoginInfo.wCurrentIp
            };
            return __repository.GetPurchaseLst(_rt);
        }


        private GetPurchaseLstResult[] LoadDataCallback(GetPurchaseLstRp _rp) {
            try {
                if (_rp.msg == "OK") {
                    if ((_rp?.wLst?.Length ?? 0) > 0) {

                        // Merge with Vendor, type, Purchase type and Warehouse List                                               
                        foreach (var item in _rp.wLst) {
                            item.wLotNoDisplay = item.wLotNo.Substring(item.wLotNo.IndexOf('-') + 1, item.wLotNo.Length - item.wLotNo.IndexOf('-') - 1);
                            item.wVendorName = VendorLst.Where(v => v.Key == Convert.ToString(item.wVendorRid)).FirstOrDefault()?.Title ?? "";
                            item.wInWarehouseName = WarehouseLst.Where(v => v.Key == Convert.ToString(item.wInWarehouseRid)).FirstOrDefault()?.Title ?? "";
                            item.wPurchaseTypeName = PurchaseTypeLst.Where(v => v.Key == item.wType).FirstOrDefault()?.Title ?? "";
                            item.wPurchaseStatusName = PurchaseStatusLst.Where(v => v.Key == item.wPurchaseStatus).FirstOrDefault()?.Title ?? "";
                        }

                        return _rp.wLst;
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
            return null;
        }


        private ObservableCollection<Option> LoadStatus() {
            ObservableCollection<Option> statusList = new ObservableCollection<Option>();
            statusList.Add(new Option { Title = Lang.txtAll, Key = "" });
            try {
                if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                    foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "COMMON_STATUS").ToList())
                        statusList.Add(new Option { Title = result.wTitle, Key = result.wCode.ToString() });
                }
                StatusLst = statusList;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
            return statusList;
        }

        private ObservableCollection<Option> LoadPurchaseStatus() {
            ObservableCollection<Option> _lst = new ObservableCollection<Option>();
            _lst.Add(new Option { Title = Lang.txtAll, Key = "" });
            try {
                string _scopeType = "STATE";
                string _processType = "INVENTORY_PURCHASE";
                GetProcessLstRp _rp = __repository.GetProcessLst(new GetProcessLstRt() { pScopeType = _scopeType, pProcessType = _processType, bIp = LoginInfo.wCurrentIp });

                _lst.Add(new Option { Title = Lang.txtAll, Key = "" });
                if (_rp != null && _rp.wLst.Count() > 0) {
                    foreach (var result in _rp.wLst.GroupBy(x => x.wCurrectStepValue).Select(x => new { wCurrectStepValue = x.Key }).ToList()) {
                        //_lst.Add(new Option { Title = RollsMary.Share.Utils.GetLangByKey(_processType + "_" + result.wCurrectStepValue), Key = result.wCurrectStepValue });
                        _lst.Add(new Option { Title = SysInfo.mCRMDBLookup.Where(x => x.wType.Equals(_processType) && x.wCode.Equals(result.wCurrectStepValue)).FirstOrDefault().wTitle, Key = result.wCurrectStepValue });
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
            try {
                if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                    foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "PURCHASE_TYPE").ToList())
                        _lst.Add(new Option { Title = result.wTitle, Key = result.wCode.ToString() });
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
            return _lst;
        }

        private ObservableCollection<Option> LoadVendor() {
            ObservableCollection<Option> _lst = new ObservableCollection<Option>();
            _lst.Add(new Option { Title = Lang.txtAll, Key = "" });
            try {
                GetVendorLstRp _rp = __repository.GetVendorLst(new GetVendorLstRt() { pName = "", pTel = "", pStatus = ' ', pPageNum = 1, pPageSize = 9999, bIp = LoginInfo.wCurrentIp });
                if (_rp != null && _rp.wLst.Count() > 0) {
                    foreach (GetVendorLstResult result in _rp.wLst.ToList())
                        _lst.Add(new Option { Title = (LoginInfo.wUsrSysLang == "zh-TW" ? result.wCName : result.wEName), Key = result.RowID.ToString() });
                }
                VendorLst = _lst;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
            return _lst;
        }

        private DataList<Option> LoadWarehouse(string pDeptCd = "") {
            DataList<Option> _warehouseLst = new DataList<Option>();
            _warehouseLst.Add(new Option { Title = Lang.All, Key = "" });
            try {
                if (!string.IsNullOrEmpty(pDeptCd)) {
                    GetWarehouseLstRp _rp = __repository.GetWarehouseLst(new GetWarehouseLstRt() { pRowID = 0, pName = "", pDepartmentCode = pDeptCd, pCounterRid = 0, pIsDefault = ' ', pWarehouseRidXML = null, pStatus = ' ', pPageNum = 1, pPageSize = int.MaxValue, bIp = LoginInfo.wCurrentIp });
                    foreach (GetWarehouseLstResult _result in _rp.wLst.ToList()) {
                        _warehouseLst.Add(new Option { Title = LoginInfo.wUsrSysLang.ToLower() == "en-gb" ? _result.wEName : _result.wCName, Key = _result.RowID.ToString() });
                    }
                    WarehouseLstResultByLoginData = _rp.wLst.Where(s => s.wDepartmentCode == LoginInfo.wDept && s.wStatus == 'A').ToList();
                } else {
                    WarehouseLstResultByLoginData = new List<GetWarehouseLstResult>();
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
            return _warehouseLst;
        }

        private ObservableCollection<Option> LoadDepartment() {
            ObservableCollection<Option> _departmentLst = new ObservableCollection<Option>();
            _departmentLst.Add(new Option { Title = Lang.txtAll, Key = "" });
            try {
                _departmentLst.AddRange(new ObservableCollection<Option>(RollsMary.Share.Global.OptionLst.DepartmentLst.OptionsForRealDept));
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
            return _departmentLst;
        }
        private ObservableCollection<Option> LoadCategory() {
            ObservableCollection<Option> _lst = new ObservableCollection<Option>();
            _lst.Add(new Option { Title = Lang.txtAll, Key = "" });
            try {
                GetItemCategoryLstRp _rp = __repository.GetItemCategoryLst(new GetItemCategoryLstRt() { pName = "", pStatus = ' ', pPageNum = 1, pPageSize = 99999, bIp = LoginInfo.wCurrentIp });

                if (_rp != null && _rp.wLst.Count() > 0) {
                    foreach (GetItemCategoryLstResult result in _rp.wLst.ToList())
                        _lst.Add(new Option { Title = (LoginInfo.wUsrSysLang == "zh-TW" ? result.wCName : result.wEName), Key = result.RowID.ToString() });
                }
                CategoryLst = _lst;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
            return _lst;
        }
        #endregion

        #region UC      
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

        public SearchPanelViewModel GetSearchPanelVM() {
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

            /*__spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pControl = SearchControl.UcList2,
                    pUcList_ItemListName = Lang.wInWarehouse,
                    pVisibility = true,
                    pSeq = 3,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = WarehouseLst.ToList(),
                    pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });*/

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
                   pControl = SearchControl.AgentCode,
                   _pAgentCode_Text = Lang.txtOrderAccount,
                   pSeq = 5,
                   pVisibility = true,
                   pParentPanel = ParentPanel.NormalPanel
               });
            _spvm.SearchPanelModel.Add(
              new SearchPanelModel {
                  pControl = SearchControl.UcList3,
                  pUcList_ItemListName = Lang.txtItemCategory,
                  pVisibility = true,
                  pSeq = 6,
                  pParentPanel = ParentPanel.NormalPanel,
                  pUcList_ItemList = CategoryLst?.ToList() ?? new List<Option>(),
                  pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                  pUcList_ShowType = UcListShowType.ComboBox
              });
            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pControl = SearchControl.DateTimePeriod,
                    pSeq = 7,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pDatePeriod_txtDatePeriod = Lang.wTime,
                    pDatePeriod_IsShowDateShift = false,
                    pDatePeriod_IsShowTime = false
                });
            _spvm.SearchPanelModel.Add(
                 new SearchPanelModel {
                     pControl = SearchControl.UcList4,
                     pUcList_ItemListName = Lang.wPurchaseStatus,
                     pVisibility = true,
                     pSeq = 8,
                     pParentPanel = ParentPanel.NormalPanel,
                     pUcList_ItemList = PurchaseStatusLst?.ToList() ?? new List<Option>(),
                     pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                     pUcList_ShowType = UcListShowType.ComboBox
                 });

            _spvm.SearchPanelModel.Add(
                 new SearchPanelModel {
                     pControl = SearchControl.UcList5,
                     pUcList_ItemListName = Lang.wStatus,
                     pVisibility = true,
                     pSeq = 9,
                     pParentPanel = ParentPanel.NormalPanel,
                     pUcList_ItemList = StatusLst?.ToList() ?? new List<Option>(),
                     pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                     pUcList_ShowType = UcListShowType.ComboBox
                 });
            return _spvm;
        }

        #endregion

        #region UcPagerVM
        private async void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    this.IsBusy = true;
                    await LoadData();
                    this.IsBusy = false;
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
        private void DelRecord(object pRecord) {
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
                SetPurchaseRp _setRp = __repository.SetPurchase(_setRt);

                if (!_setRp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Purchase - Delete", ParamIn.bActionType.ToString(), _setRp.msg));
                } else {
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
                __searchPanelVM.UcList7VM.ItemList = WarehouseLst.OrderBy(ob => ob.Title).ToList();
                __searchPanelVM.RefreshLayout();
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }
        #endregion
    }
}
