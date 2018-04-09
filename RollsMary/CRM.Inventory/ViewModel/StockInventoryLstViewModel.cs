using CRM.Inventory.InventoryService;
using CRM.Inventory.Service;
using CRM.Inventory.View;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper.Report;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;

namespace CRM.Inventory.ViewModel {
    class StockInventoryLstViewModel : ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (UcPagerVM != null) {
                UcPagerVM.PropertyChanged -= UcPagerVM_PropertyChanged;
                UcPagerVM.Cleanup();
            }
            if (UcPagerVM_PurchaseHist != null) {
                UcPagerVM_PurchaseHist.PropertyChanged -= UcPagerVM_PurchaseHist_PropertyChanged;
                UcPagerVM_PurchaseHist.Cleanup();
            }
            if (UcPagerVM_AdjustmentHist != null) {
                UcPagerVM_AdjustmentHist.PropertyChanged -= UcPagerVM_AdjustmentHist_PropertyChanged;
                UcPagerVM_AdjustmentHist.Cleanup();
            }
            if (UcPagerVM_MovementHist != null) {
                UcPagerVM_MovementHist.PropertyChanged -= UcPagerVM_MovementHist_PropertyChanged;
                UcPagerVM_MovementHist.Cleanup();
            }
            if (UcPagerVM_SalesHist != null) {
                UcPagerVM_SalesHist.PropertyChanged -= UcPagerVM_SalesHist_PropertyChanged;
                UcPagerVM_SalesHist.Cleanup();
            }

            SearchPanelVM.Cleanup();
            base.Cleanup();

            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<StockInventoryLstViewModel>(TypeKey);
            /**************************************************************/
        }

        #region private properties
        private IInventoryRepository __repository;
        private string __lotNoKey = "";
        private string __warehouseKey = "";
        private string __categoryKey = "";
        private string __agentCodeKey = "";
        private string __statusKey = "";
        private string __itemKey = "";
        private string __isHadStockGoods = "";
        #endregion private properties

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
                    __ucPagerVM = new UcPagerViewModel() { PageNum = 1 };
                    __ucPagerVM.PropertyChanged += UcPagerVM_PropertyChanged;
                }

                return __ucPagerVM;
            }
        }

        private UcPagerViewModel __ucPagerVM_PurchaseHist;
        public UcPagerViewModel UcPagerVM_PurchaseHist {
            get {
                if (__ucPagerVM_PurchaseHist == null) {
                    __ucPagerVM_PurchaseHist = new UcPagerViewModel() { PageNum = 1 };
                    __ucPagerVM_PurchaseHist.PropertyChanged += UcPagerVM_PurchaseHist_PropertyChanged;
                }

                return __ucPagerVM_PurchaseHist;
            }
        }

        private UcPagerViewModel __ucPagerVM_AdjustmentHist;
        public UcPagerViewModel UcPagerVM_AdjustmentHist {
            get {
                if (__ucPagerVM_AdjustmentHist == null) {
                    __ucPagerVM_AdjustmentHist = new UcPagerViewModel() { PageNum = 1 };
                    __ucPagerVM_AdjustmentHist.PropertyChanged += UcPagerVM_AdjustmentHist_PropertyChanged;
                }

                return __ucPagerVM_AdjustmentHist;
            }
        }

        private UcPagerViewModel __ucPagerVM_MovementHist;
        public UcPagerViewModel UcPagerVM_MovementHist {
            get {
                if (__ucPagerVM_MovementHist == null) {
                    __ucPagerVM_MovementHist = new UcPagerViewModel() { PageNum = 1 };
                    __ucPagerVM_MovementHist.PropertyChanged += UcPagerVM_MovementHist_PropertyChanged;
                }

                return __ucPagerVM_MovementHist;
            }
        }

        private UcPagerViewModel __ucPagerVM_SalesHist;
        public UcPagerViewModel UcPagerVM_SalesHist {
            get {
                if (__ucPagerVM_SalesHist == null) {
                    __ucPagerVM_SalesHist = new UcPagerViewModel() { PageNum = 1 };
                    __ucPagerVM_SalesHist.PropertyChanged += UcPagerVM_SalesHist_PropertyChanged;
                }

                return __ucPagerVM_SalesHist;
            }
        }

        private Visibility __isVisPurchaseHist = Visibility.Collapsed;
        public Visibility IsVisPurchaseHist {
            get { return __isVisPurchaseHist; }
            set { Set(() => IsVisPurchaseHist, ref __isVisPurchaseHist, value); }
        }

        private Visibility __isVisStockAdjustmentHist = Visibility.Collapsed;
        public Visibility IsVisStockAdjustmentHist {
            get { return __isVisStockAdjustmentHist; }
            set { Set(() => IsVisStockAdjustmentHist, ref __isVisStockAdjustmentHist, value); }
        }

        private Visibility __isVisStockMovementHist = Visibility.Collapsed;
        public Visibility IsVisStockMovementHist {
            get { return __isVisStockMovementHist; }
            set { Set(() => IsVisStockMovementHist, ref __isVisStockMovementHist, value); }
        }

        private Visibility __isVisStockSalesHist = Visibility.Collapsed;
        public Visibility IsVisStockSalesHist {
            get { return __isVisStockSalesHist; }
            set { Set(() => IsVisStockSalesHist, ref __isVisStockSalesHist, value); }
        }

        private ObservableCollection<GetStockInventoryLstResult> __stockInventoryLstData;
        public ObservableCollection<GetStockInventoryLstResult> StockInventoryLstData {
            get { return __stockInventoryLstData; }
            set { Set(() => StockInventoryLstData, ref __stockInventoryLstData, value); }
        }

        private ObservableCollection<GetStockInventorySummaryLstResult> __StockInventorySummaryLstData;
        public ObservableCollection<GetStockInventorySummaryLstResult> StockInventorySummaryLstData {
            get { return __StockInventorySummaryLstData ?? (__StockInventorySummaryLstData = new ObservableCollection<GetStockInventorySummaryLstResult>()); }
        }

        private GetStockInventoryLstResult __currentStockInventoryLstResult;
        public GetStockInventoryLstResult CurrentStockInventoryLstResult {
            get { return __currentStockInventoryLstResult; }
            set { Set(() => CurrentStockInventoryLstResult, ref __currentStockInventoryLstResult, value); }
        }

        private GetStockInventoryLstResult __stockInventoryLstResult;
        public GetStockInventoryLstResult StockInventoryLstResult {
            get { return __stockInventoryLstResult; }
            set {
                Set(() => StockInventoryLstResult, ref __stockInventoryLstResult, value);
                if (value != null) {
                    LoadPurchaseHistData();
                    LoadStockAdjustmentHistData();
                    LoadStockMovementHistData();
                    LoadStockSalesHistData();
                }
            }
        }

        private GetStockInventorySummaryLstResult __stockInventorySummaryLstResult;
        public GetStockInventorySummaryLstResult StockInventorySummaryLstResult {
            get { return __stockInventorySummaryLstResult; }
            set {
                Set(() => StockInventorySummaryLstResult, ref __stockInventorySummaryLstResult, value);
                if (value != null) {
                    LoadPurchaseHistData();
                    LoadStockAdjustmentHistData();
                    LoadStockMovementHistData();
                    LoadStockSalesHistData();
                } else {
                    IsVisPurchaseHist = Visibility.Collapsed;
                    IsVisStockAdjustmentHist = Visibility.Collapsed;
                    IsVisStockMovementHist = Visibility.Collapsed;
                    IsVisStockSalesHist = Visibility.Collapsed;
                }
            }
        }

        private ObservableCollection<GetPurchaseDtlLstByItemResult> __purchaseDtlLstByItemData;
        public ObservableCollection<GetPurchaseDtlLstByItemResult> PurchaseDtlLstByItemData {
            get { return __purchaseDtlLstByItemData; }
            set { Set(() => PurchaseDtlLstByItemData, ref __purchaseDtlLstByItemData, value); }
        }

        private ObservableCollection<GetStockAdjustmentDtlLstByItemResult> __stockAdjustmentDtlLstByItemData;
        public ObservableCollection<GetStockAdjustmentDtlLstByItemResult> StockAdjustmentDtlLstByItemData {
            get { return __stockAdjustmentDtlLstByItemData; }
            set { Set(() => StockAdjustmentDtlLstByItemData, ref __stockAdjustmentDtlLstByItemData, value); }
        }

        private ObservableCollection<GetStockMovementDtlLstByItemResult> __stockMovementDtlLstByItemData;
        public ObservableCollection<GetStockMovementDtlLstByItemResult> StockMovementDtlLstByItemData {
            get { return __stockMovementDtlLstByItemData; }
            set { Set(() => StockMovementDtlLstByItemData, ref __stockMovementDtlLstByItemData, value); }
        }

        private ObservableCollection<GetStockSalesDtlLstByItemResult> __stockSalesDtlLstByItemData;
        public ObservableCollection<GetStockSalesDtlLstByItemResult> StockSalesDtlLstByItemData {
            get { return __stockSalesDtlLstByItemData; }
            set { Set(() => StockSalesDtlLstByItemData, ref __stockSalesDtlLstByItemData, value); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return __statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }

        private ObservableCollection<Option> __purchasestatusLst;
        public ObservableCollection<Option> PurchaseStatusLst {
            get { return __purchasestatusLst; }
            set { Set(() => PurchaseStatusLst, ref __purchasestatusLst, value); }
        }

        private ObservableCollection<Option> __itemLst;
        public ObservableCollection<Option> ItemLst {
            get { return __itemLst; }
            set { Set(() => ItemLst, ref __itemLst, value); }
        }

        private ObservableCollection<Option> __warehouseLst;
        public ObservableCollection<Option> WarehouseLst {
            get { return __warehouseLst; }
            set { Set(() => WarehouseLst, ref __warehouseLst, value); }
        }

        private ObservableCollection<Option> __categoryLst;
        public ObservableCollection<Option> CategoryLst {
            get { return __categoryLst; }
            set { Set(() => CategoryLst, ref __categoryLst, value); }
        }

        private ObservableCollection<Option> __purchaseLst;
        public ObservableCollection<Option> PurchaseLst {
            get { return __purchaseLst; }
            set { Set(() => PurchaseLst, ref __purchaseLst, value); }
        }

        private ObservableCollection<Option> __hadStockGoodsLst;
        public ObservableCollection<Option> HadStockGoodsLst {
            get { return __hadStockGoodsLst; }
            set { Set(() => HadStockGoodsLst, ref __hadStockGoodsLst, value); }
        }
        #endregion

        #region ICOMMAND
        private ICommand __editGrid_PurchaseHist;
        public ICommand editGrid_PurchaseHist {
            get { return __editGrid_PurchaseHist ?? (__editGrid_PurchaseHist = new RelayCommand<object>((param) => EditData_PurchaseHist(param))); }
        }

        private ICommand __editGrid_StockAdjustmentHist;
        public ICommand editGrid_StockAdjustmentHist {
            get { return __editGrid_StockAdjustmentHist ?? (__editGrid_StockAdjustmentHist = new RelayCommand<object>((param) => EditData_StockAdjustmentHist(param))); }
        }

        private ICommand __editGrid_StockMovementHist;
        public ICommand editGrid_StockMovementHist {
            get { return __editGrid_StockMovementHist ?? (__editGrid_StockMovementHist = new RelayCommand<object>((param) => EditData_StockMovementHist(param))); }
        }

        private ICommand __editGrid_StockSalesHist;
        public ICommand editGrid_StockSalesHist {
            get { return __editGrid_StockSalesHist ?? (__editGrid_StockSalesHist = new RelayCommand<object>((param) => EditData_StockSalesHist(param))); }
        }
        #endregion

        #region CONSTRUCTOR
        public StockInventoryLstViewModel(IInventoryRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.STOCKINVENTORYLST;
            ModuleTitle = "STOCKINVENTORYLST";
            TitleName = Lang.txtStockInventoryLst;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.SaveCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);

            this.OnLoaded();
        }

        private async void OnLoaded() {
            this.IsBusy = true;

            await this.LoadSearchPanelData();
            this.SearchPanelVM.ShowShortSearchPanel();
            SearchPanelVM.UcList4VM.SelectedValue = "A";
            __statusKey = "A";

            this.IsBusy = false;

            Run_Base_Command(CommandLst.SearchCommand);
        }

        public override async void Run_ResetCommand() {
            SearchPanelVM.Reset();

            GetFilterResult(true);
            await this.LoadData();
        }

        public override void Run_SearchCommand() {
            SearchStr = SearchPanelVM.GetSearchStr();

            GetFilterResult(false);
            SearchStr_Org = SearchPanelVM.GetSearchStr();
            UcPagerVM.PageNum = 1;
        }

        public override async void Run_ListViewExportAllCommand(object pListView) {
            try {
                this.IsBusy = true;

                if (((ListView)pListView).ItemsSource is ObservableCollection<GetStockInventorySummaryLstResult>) {
                    var list = await this.LoadData(1, int.MaxValue);
                    if (list?.Length > 0)
                        ExportToExcel.ExportFromListView<GetStockInventorySummaryLstResult>(pListView as ListView, list);
                } else if (((ListView)pListView).ItemsSource is ObservableCollection<GetPurchaseDtlLstByItemResult>) {
                    var list = await this.LoadPurchaseHistData(StockInventorySummaryLstResult.wWarehouseRid, StockInventorySummaryLstResult.wPurchaseRid, StockInventorySummaryLstResult.wItemRid, 1, int.MaxValue);
                    if (list?.Length > 0)
                        ExportToExcel.ExportFromListView<GetPurchaseDtlLstByItemResult>(pListView as ListView, list);
                } else if (((ListView)pListView).ItemsSource is ObservableCollection<GetStockAdjustmentDtlLstByItemResult>) {
                    var list = await this.LoadStockAdjustmentHistData(StockInventorySummaryLstResult.wWarehouseRid, StockInventorySummaryLstResult.wPurchaseRid, StockInventorySummaryLstResult.wItemRid, 1, int.MaxValue);
                    if (list?.Length > 0)
                        ExportToExcel.ExportFromListView<GetStockAdjustmentDtlLstByItemResult>(pListView as ListView, list);
                } else if (((ListView)pListView).ItemsSource is ObservableCollection<GetStockMovementDtlLstByItemResult>) {
                    var list = await this.LoadStockMovementHistData(StockInventorySummaryLstResult.wWarehouseRid, StockInventorySummaryLstResult.wItemRid, 1, int.MaxValue);
                    if (list?.Length > 0)
                        ExportToExcel.ExportFromListView<GetStockMovementDtlLstByItemResult>(pListView as ListView, list);
                } else if (((ListView)pListView).ItemsSource is ObservableCollection<GetStockSalesDtlLstByItemResult>) {
                    var list = await this.LoadStockSalesHistData(StockInventorySummaryLstResult.wWarehouseRid, StockInventorySummaryLstResult.wItemRid, 1, int.MaxValue);
                    if (list?.Length > 0)
                        ExportToExcel.ExportFromListView<GetStockSalesDtlLstByItemResult>(pListView as ListView, list);
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }

            this.IsBusy = false;
        }
        #endregion

        #region LOAD DATA
        private async Task LoadSearchPanelData() {
            try {
                ObservableCollection<Option> _hadStockGoodsLst = null;
                ObservableCollection<Option> _statusLst = null;
                ObservableCollection<Option> _warehouseLst = null;
                ObservableCollection<Option> _categoryLst = null;
                ObservableCollection<Option> _itemLst = null;

                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                        () => _hadStockGoodsLst = this.LoadInventoryGoodsLst(),
                        () => _statusLst = this.LoadStatus(),
                        () => _warehouseLst = this.LoadWarehouse(),
                        () => _categoryLst = this.LoadCategory(),
                        () => _itemLst = this.LoadItem());
                });

                HadStockGoodsLst = _hadStockGoodsLst;
                StatusLst = _statusLst;
                WarehouseLst = _warehouseLst;
                CategoryLst = _categoryLst;
                ItemLst = _itemLst;

                this.SearchPanelVM = this.GetSearchPanelVM();
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private ObservableCollection<Option> LoadInventoryGoodsLst() {
            return new ObservableCollection<Option>{
                new Option { Title = Lang.txtAll, Key = "" },
                new Option { Title = Lang.txtYes, Key = "YES" },
                new Option { Title = Lang.txtNo, Key = "NO" }
            };
        }

        private ObservableCollection<Option> LoadStatus() {
            var _statusLst = new ObservableCollection<Option> { new Option { Title = Lang.txtAll, Key = "" } };
            _statusLst.AddRange(SysInfo.mCRMDBLookup?.Where(item => item.wType == "COMMON_STATUS").Select(item => new Option { Title = item.wTitle, Key = item.wCode.ToString() }));

            return _statusLst;

        }

        private ObservableCollection<Option> LoadWarehouse() {
            var _warehouseLst = new ObservableCollection<Option>() { new Option { Title = Lang.txtAll, Key = "" } };
            var _rt = new GetWarehouseLstRt() {
                pRowID = 0,
                pName = "",
                pDepartmentCode = "",
                pCounterRid = 0,
                pIsDefault = ' ',
                pWarehouseRidXML = null,
                pStatus = ' ',
                pPageNum = 1,
                pPageSize = int.MaxValue,
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = __repository.GetWarehouseLst(_rt);
            _warehouseLst.AddRange(_rp?.wLst?.Select(item => new Option { Title = (LoginInfo.wUsrSysLang == "zh-TW" ? item.wCName : item.wEName), Key = item.RowID.ToString() }));

            return _warehouseLst;
        }

        private ObservableCollection<Option> LoadCategory() {
            var _categoryLst = new ObservableCollection<Option>() { new Option { Title = Lang.txtAll, Key = "" } };

            var _rt = new GetItemCategoryLstRt() {
                pName = "",
                pStatus = ' ',
                pPageNum = 1,
                pPageSize = int.MaxValue,
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = __repository.GetItemCategoryLst(_rt);
            _categoryLst.AddRange(_rp?.wLst?.Select(item => new Option { Title = (LoginInfo.wUsrSysLang == "zh-TW" ? item.wCName : item.wEName), Key = item.RowID.ToString() }));

            return _categoryLst;
        }

        private ObservableCollection<Option> LoadItem() {
            var _itemLst = new ObservableCollection<Option>() { new Option { Title = Lang.txtAll, Key = "" } };

            var _rt = new GetItemLstRt() {
                pName = "",
                pIsSerialItem = ' ',
                pStatus = ' ',
                pBarcode = "",
                pCategoryRid = 0,
                pPageNum = 1,
                pPageSize = int.MaxValue,
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = __repository.GetItemLst(_rt);
            _itemLst.AddRange(_rp?.wLst?.Select(item => new Option { Title = (LoginInfo.wUsrSysLang == "zh-TW" ? item.wCName : item.wEName), Key = item.RowID.ToString() }));

            return _itemLst;
        }

        private async Task LoadData() {
            this.IsBusy = true;

            var list = await this.LoadData(UcPagerVM.PageNum, UcPagerVM.PageSize);
            StockInventorySummaryLstData.Clear();

            if (list?.Length > 0) {
                StockInventorySummaryLstData.AddRange(list);
                UcPagerVM.RecordCount = StockInventorySummaryLstData.First()?.wRecordCount ?? 0;

                SearchPanelVM.ShowShortSearchPanel();
            } else {
                StockInventoryLstData?.Clear();
                UcPagerVM.RecordCount = 0;
            }

            this.IsBusy = false;
        }

        private async Task<GetStockInventorySummaryLstResult[]> LoadData(int pPageNum, int pPageSize) {
            GetStockInventorySummaryLstResult[] _list = null;

            try {
                var _rt = new GetStockInventorySummaryLstRt() {
                    pWarehouseRid = string.IsNullOrEmpty(__warehouseKey) ? 0 : Convert.ToInt64(__warehouseKey),
                    pItemRid = string.IsNullOrEmpty(__itemKey) ? 0 : Convert.ToInt64(__itemKey),
                    pCategoryRid = string.IsNullOrEmpty(__categoryKey) ? 0 : Convert.ToInt64(__categoryKey),
                    pAgentCodeIn = __agentCodeKey,
                    pStatus = string.IsNullOrEmpty(__statusKey) ? ' ' : Convert.ToChar(__statusKey),
                    pLotNo = string.IsNullOrEmpty(__lotNoKey) ? "" : __lotNoKey,
                    pHadStockGoods = string.IsNullOrEmpty(__isHadStockGoods) ? "" : __isHadStockGoods,
                    pPageNum = pPageNum,
                    pPageSize = pPageSize,
                    pLang = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };

                var _rp = await Task.Factory.StartNew(() => {
                    var rp = __repository.GetStockInventorySummaryLst(_rt);

                    rp?.wLst?.Foreach(item => {
                        item.wWarehouseName = WarehouseLst.FirstOrDefault(x => x.Key == Convert.ToString(item.wWarehouseRid))?.Title ?? string.Empty;
                        item.wItemName = ItemLst.FirstOrDefault(x => x.Key == Convert.ToString(item.wItemRid))?.Title ?? string.Empty;
                    });

                    return rp;
                });

                if (_rp?.msg == "OK") {
                    if (_rp.wLst?.Length > 0) {
                        _list = _rp.wLst;
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }

            return _list;
        }

        private async void LoadPurchaseHistData() {
            var list = await this.LoadPurchaseHistData(StockInventorySummaryLstResult.wWarehouseRid, StockInventorySummaryLstResult.wPurchaseRid, StockInventorySummaryLstResult.wItemRid, UcPagerVM_PurchaseHist.PageNum, UcPagerVM_PurchaseHist.PageSize);
            if (list?.Length > 0) {
                IsVisPurchaseHist = Visibility.Visible;

                PurchaseDtlLstByItemData = new ObservableCollection<GetPurchaseDtlLstByItemResult>(list);
                UcPagerVM_PurchaseHist.RecordCount = list.FirstOrDefault()?.wRecordCount ?? 0;
            } else {
                IsVisPurchaseHist = Visibility.Collapsed;

                PurchaseDtlLstByItemData?.Clear();
                UcPagerVM_PurchaseHist.RecordCount = 0;
            }
        }

        private async Task<GetPurchaseDtlLstByItemResult[]> LoadPurchaseHistData(long pWarehouseRid, long? pPurchaseRid, long pItemRid, int pPageNum, int pPageSize) {
            GetPurchaseDtlLstByItemResult[] _list = null;

            try {
                var _rt = new GetPurchaseDtlLstByItemRt() {
                    pWarehouseRid = pWarehouseRid,
                    pPurchaseRid = pPurchaseRid,
                    pItemRid = pItemRid,
                    pPageNum = pPageNum,
                    pPageSize = pPageSize,
                    pLang = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };

                var _rp = await Task.Factory.StartNew(() => {
                    var rp = __repository.GetPurchaseDtlLstByItem(_rt);

                    var _purchases = SysInfo.mCRMDBLookup.Where(x => x.wType == "INVENTORY_PURCHASE").ToArray();
                    rp?.wLst?.Foreach(item => item.wPurchaseStatusName = _purchases.FirstOrDefault(x => x.wCode == item.wPurchaseStatus)?.wTitle ?? string.Empty);
                    if (rp != null)
                        rp.wLst = rp?.wLst?.Where(item => item.wStatusDtl != 'T').ToArray();//fixed BUG 庫存查詢管理 - 采购如果沒有到收貨，在列表中就不應顯示

                    return rp;
                });

                if (_rp?.msg == "OK") {
                    _list = _rp.wLst;
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }

            return _list;
        }

        private async void LoadStockAdjustmentHistData() {
            var list = await this.LoadStockAdjustmentHistData(StockInventorySummaryLstResult.wWarehouseRid, StockInventorySummaryLstResult.wPurchaseRid, StockInventorySummaryLstResult.wItemRid, UcPagerVM_AdjustmentHist.PageNum, UcPagerVM_AdjustmentHist.PageSize);
            if (list?.Length > 0) {
                IsVisStockAdjustmentHist = Visibility.Visible;

                StockAdjustmentDtlLstByItemData = new ObservableCollection<GetStockAdjustmentDtlLstByItemResult>(list);
                UcPagerVM_AdjustmentHist.RecordCount = list.FirstOrDefault()?.wRecordCount ?? 0;
            } else {
                IsVisStockAdjustmentHist = Visibility.Collapsed;

                StockAdjustmentDtlLstByItemData?.Clear();
                UcPagerVM_AdjustmentHist.RecordCount = 0;
            }
        }

        private async Task<GetStockAdjustmentDtlLstByItemResult[]> LoadStockAdjustmentHistData(long pWarehouseRid, long? pPurchaseRid, long pItemRid, int pPageNum, int pPageSize) {
            GetStockAdjustmentDtlLstByItemResult[] _list = null;

            try {
                var _rt = new GetStockAdjustmentDtlLstByItemRt() {
                    pWarehouseRid = pWarehouseRid,
                    pPurchaseRid = pPurchaseRid,
                    pItemRid = pItemRid,
                    pPageNum = pPageNum,
                    pPageSize = pPageSize,
                    pLang = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };

                var _rp = await Task.Factory.StartNew(() => {
                    var rp = __repository.GetStockAdjustmentDtlLstByItem(_rt);

                    var _ajustments = SysInfo.mCRMDBLookup.Where(item => item.wType == "INVENTORY_ADJUSTMENT").ToArray();
                    rp?.wLst?.Foreach(item => item.wAdjustmentStatusName = _ajustments.FirstOrDefault(x => x.wCode == item.wAdjustmentStatus)?.wTitle ?? string.Empty);

                    return rp;
                });
                if (_rp?.msg == "OK") {
                    _list = _rp.wLst;
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }

            return _list;
        }

        private async void LoadStockMovementHistData() {
            var list = await this.LoadStockMovementHistData(StockInventorySummaryLstResult.wWarehouseRid, StockInventorySummaryLstResult.wItemRid, UcPagerVM_MovementHist.PageNum, UcPagerVM_MovementHist.PageSize);
            if (list?.Length > 0) {
                IsVisStockMovementHist = Visibility.Visible;

                StockMovementDtlLstByItemData = new ObservableCollection<GetStockMovementDtlLstByItemResult>(list);
                UcPagerVM_MovementHist.RecordCount = list.FirstOrDefault()?.wRecordCount ?? 0;
            } else {
                IsVisStockMovementHist = Visibility.Collapsed;

                StockMovementDtlLstByItemData?.Clear();
                UcPagerVM_MovementHist.RecordCount = 0;
            }
        }

        private async Task<GetStockMovementDtlLstByItemResult[]> LoadStockMovementHistData(long pWarehouseRid, long pItemRid, int pPageNum, int pPageSize) {
            GetStockMovementDtlLstByItemResult[] _list = null;

            try {
                var _rt = new GetStockMovementDtlLstByItemRt() {
                    pWarehouseRid = pWarehouseRid,
                    pItemRid = pItemRid,
                    pPageNum = pPageNum,
                    pPageSize = pPageSize,
                    pLang = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };

                var _rp = await Task.Factory.StartNew(() => {
                    var rp = __repository.GetStockMovementDtlLstByItem(_rt);

                    var _movements = SysInfo.mCRMDBLookup.Where(item => item.wType == "INVENTORY_MOVEMENT").ToArray();
                    rp?.wLst?.Foreach(item => item.wMovementStatusName = _movements.FirstOrDefault(x => x.wCode == item.wMovementStatus)?.wTitle ?? string.Empty);

                    return rp;
                });

                if (_rp?.msg == "OK") {
                    _list = _rp.wLst;
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }

            return _list;
        }

        private async void LoadStockSalesHistData() {
            var list = await this.LoadStockSalesHistData(StockInventorySummaryLstResult.wWarehouseRid, StockInventorySummaryLstResult.wItemRid, UcPagerVM_SalesHist.PageNum, UcPagerVM_SalesHist.PageSize);
            if (list?.Length > 0) {
                IsVisStockSalesHist = Visibility.Visible;

                StockSalesDtlLstByItemData = new ObservableCollection<GetStockSalesDtlLstByItemResult>(list);
                UcPagerVM_SalesHist.RecordCount = list.FirstOrDefault()?.wRecordCount ?? 0;
            } else {
                IsVisStockSalesHist = Visibility.Collapsed;

                StockSalesDtlLstByItemData?.Clear();
                UcPagerVM_SalesHist.RecordCount = 0;
            }
        }

        private async Task<GetStockSalesDtlLstByItemResult[]> LoadStockSalesHistData(long pWarehouseRid, long pItemRid, int pPageNum, int pPageSize) {
            GetStockSalesDtlLstByItemResult[] _list = null;

            try {
                var _rt = new GetStockSalesDtlLstByItemRt() {
                    pWarehouseRid = pWarehouseRid,
                    pItemRid = pItemRid,
                    pPageNum = pPageNum,
                    pPageSize = pPageSize,
                    pLang = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };

                var _rp = await Task.Factory.StartNew(() => {
                    var rp = __repository.GetStockSalesDtlLstByItem(_rt);

                    var _sales = SysInfo.mCRMDBLookup.Where(item => item.wType == "INVENTORY_SALES").ToArray();
                    rp?.wLst?.Foreach(item => item.wSalesStatusName = _sales.FirstOrDefault(x => x.wCode == item.wSalesStatus)?.wTitle ?? string.Empty);

                    return rp;
                });

                if (_rp?.msg == "OK") {
                    _list = _rp.wLst;
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }

            return _list;
        }
        #endregion

        #region Property Changed Events
        private async void UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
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

        private void UcPagerVM_PurchaseHist_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    LoadPurchaseHistData();
                    break;
            }
        }

        private void UcPagerVM_AdjustmentHist_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    LoadStockAdjustmentHistData();
                    break;
            }
        }

        private void UcPagerVM_MovementHist_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    LoadStockMovementHistData();
                    break;
            }
        }

        private void UcPagerVM_SalesHist_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    LoadStockSalesHistData();
                    break;
            }
        }
        #endregion

        #region PRIVATE FUNTIONS
        private void EditData_PurchaseHist(object pRecord) {
            GetPurchaseDtlLstByItemResult result = pRecord as GetPurchaseDtlLstByItemResult;
            ModelBase _param = new ModelBase() { bRowID = result.RowID, bData = result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.STOCKINVENTORYLST };
            CreatePopup(typeof(PurchaseDtlView), "", _param, true, ActionType.UPDATE);

            this.ReloadStockInventorySummaryData();
        }

        private void EditData_StockAdjustmentHist(object pRecord) {
            GetStockAdjustmentDtlLstByItemResult result = pRecord as GetStockAdjustmentDtlLstByItemResult;

            ModelBase _param = new ModelBase() { bRowID = (long)result.wStockAdjustmentRid, bData = result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.STOCKINVENTORYLST };
            CreatePopup(typeof(StockAdjustmentDtlView), "", _param, true, ActionType.UPDATE);

            this.ReloadStockInventorySummaryData();
        }

        private void EditData_StockMovementHist(object pRecord) {
            GetStockMovementDtlLstByItemResult result = pRecord as GetStockMovementDtlLstByItemResult;
            ModelBase _param = new ModelBase() { bRowID = result.wStockMovementRid, bData = result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.STOCKINVENTORYLST };
            CreatePopup(typeof(StockMovementDtlView), "", _param, true, ActionType.UPDATE);

            this.ReloadStockInventorySummaryData();
        }

        private void EditData_StockSalesHist(object pRecord) {
            GetStockSalesDtlLstByItemResult result = pRecord as GetStockSalesDtlLstByItemResult;
            ModelBase _param = new ModelBase() { bRowID = result.wStockSalesRid, bData = result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.STOCKINVENTORYLST };
            CreatePopup(typeof(StockSalesDtlView), "", _param, true, ActionType.UPDATE);

            this.ReloadStockInventorySummaryData();
        }

        private async void ReloadStockInventorySummaryData() {
            CurrentStockInventoryLstResult = StockInventoryLstResult;
            StockInventoryLstResult = new GetStockInventoryLstResult();

            // 上次選中的Record
            var value = this.StockInventorySummaryLstResult;

            await this.LoadData();
            StockInventoryLstResult = CurrentStockInventoryLstResult;

            // 恢復上次選中的Record
            if (value != null)
                Application.Current.Dispatcher.Invoke(() => this.StockInventorySummaryLstResult = this.StockInventorySummaryLstData.FirstOrDefault(item => item.wWarehouseRid == value.wWarehouseRid && item.wCategoryRid == value.wCategoryRid && item.wItemRid == value.wItemRid && item.wLotNo == value.wLotNo));
        }

        private void GetFilterResult(bool pIsInit) {
            __lotNoKey = "";
            __itemKey = "";
            __warehouseKey = "";
            __categoryKey = "";
            __agentCodeKey = "";
            __statusKey = "A";
            __isHadStockGoods = "";
            IsVisPurchaseHist = Visibility.Collapsed;
            IsVisStockAdjustmentHist = Visibility.Collapsed;
            IsVisStockMovementHist = Visibility.Collapsed;
            IsVisStockSalesHist = Visibility.Collapsed;
            if (!pIsInit) {
                __warehouseKey = SearchPanelVM.UcList1VM.Key;
                __itemKey = SearchPanelVM.UcList2VM.Key;
                __categoryKey = SearchPanelVM.UcList3VM.Key;
                __agentCodeKey = Convert.ToString(string.IsNullOrEmpty(SearchPanelVM.UcAgentCodeVM.wAgentCodeIn) ? "" : SearchPanelVM.UcAgentCodeVM.wAgentCodeIn);
                __lotNoKey = SearchPanelVM.wText1;
                __statusKey = SearchPanelVM.UcList4VM.Key;
                __isHadStockGoods = SearchPanelVM.UcList5VM.Key;
                IsVisPurchaseHist = Visibility.Collapsed;
                IsVisStockAdjustmentHist = Visibility.Collapsed;
                IsVisStockMovementHist = Visibility.Collapsed;
                IsVisStockSalesHist = Visibility.Collapsed;
            }
        }

        private SearchPanelViewModel GetSearchPanelVM() {
            var _spvm = new SearchPanelViewModel(this.FunctionCd) {
                SearchPanelModel = new List<SearchPanelModel>()
            };

            _spvm.SearchPanelModel.Add(
               new SearchPanelModel {
                   pControl = SearchControl.UcList1,
                   pUcList_ItemListName = Lang.txtWarehouse,
                   pVisibility = true,
                   pSeq = 1,
                   pParentPanel = ParentPanel.NormalPanel,
                   pUcList_ItemList = WarehouseLst?.ToList() ?? new List<Option>(),
                   pUcList_SelectionMode = SelectionMode.Single,
                   pUcList_ShowType = UcListShowType.ComboBox
               });
            _spvm.SearchPanelModel.Add(
              new SearchPanelModel {
                  pControl = SearchControl.UcList2,
                  pUcList_ItemListName = Lang.wItemName,
                  pVisibility = true,
                  pSeq = 2,
                  pParentPanel = ParentPanel.NormalPanel,
                  pUcList_ItemList = ItemLst?.ToList() ?? new List<Option>(),
                  pUcList_SelectionMode = SelectionMode.Single,
                  pUcList_ShowType = UcListShowType.ComboBox
              });
            _spvm.SearchPanelModel.Add(
              new SearchPanelModel {
                  pControl = SearchControl.UcList3,
                  pUcList_ItemListName = Lang.txtItemCategory,
                  pVisibility = true,
                  pSeq = 3,
                  pParentPanel = ParentPanel.NormalPanel,
                  pUcList_ItemList = CategoryLst?.ToList() ?? new List<Option>(),
                  pUcList_SelectionMode = SelectionMode.Single,
                  pUcList_ShowType = UcListShowType.ComboBox
              });
            _spvm.SearchPanelModel.Add(
              new SearchPanelModel {
                  pControl = SearchControl.Text1,
                  pSeq = 4,
                  pVisibility = true,
                  pParentPanel = ParentPanel.NormalPanel,
                  pText_Text = Lang.wLotNo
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
                pControl = SearchControl.UcList4,
                pUcList_ItemListName = Lang.wStatus,
                pVisibility = true,
                pSeq = 6,
                pParentPanel = ParentPanel.NormalPanel,
                pUcList_ItemList = StatusLst?.ToList() ?? new List<Option>(),
                pUcList_SelectionMode = SelectionMode.Single,
                pUcList_ShowType = UcListShowType.ComboBox
            });
            _spvm.SearchPanelModel.Add(new SearchPanelModel {
                pControl = SearchControl.UcList5,
                pUcList_ItemListName = Lang.wHadStockGoods,
                pVisibility = true,
                pSeq = 7,
                pParentPanel = ParentPanel.NormalPanel,
                pUcList_ItemList = HadStockGoodsLst.ToList(),
                pUcList_SelectionMode = SelectionMode.Single,
                pUcList_ShowType = UcListShowType.ComboBox
            });

            return _spvm;
        }
        #endregion        
    }
}
