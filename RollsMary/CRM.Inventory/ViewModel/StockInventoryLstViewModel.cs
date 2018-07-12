using CRM.Inventory.InventoryService;
using CRM.Inventory.Service;
using CRM.Inventory.View;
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
using System.Linq;
using System.Threading.Tasks;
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

        private UcPagerViewModel __ucPagerVMTotalLst;
        public UcPagerViewModel UcPagerVMTotalLst {
            get {
                if (__ucPagerVMTotalLst == null) {
                    __ucPagerVMTotalLst = new UcPagerViewModel() { PageNum = 1 };
                    __ucPagerVMTotalLst.PropertyChanged += UcPagerVMTotal_PropertyChanged;
                }

                return __ucPagerVMTotalLst;
            }
        }

        private ObservableCollection<GetStockInventorySummaryLstResult> __stockInventorySummaryLst;
        public ObservableCollection<GetStockInventorySummaryLstResult> StockInventorySummaryLst {
            get { return __stockInventorySummaryLst ?? (__stockInventorySummaryLst = new ObservableCollection<GetStockInventorySummaryLstResult>()); }
        }

        private ObservableCollection<GetStockInventoryTotalLstResult> __stockInventoryTotalLst;
        public ObservableCollection<GetStockInventoryTotalLstResult> StockInventoryTotalLst {
            get { return __stockInventoryTotalLst ?? (__stockInventoryTotalLst = new ObservableCollection<GetStockInventoryTotalLstResult>()); }
        }


        private GetStockInventoryLstResult __currentStockInventoryLstResult;
        public GetStockInventoryLstResult CurrentStockInventoryLstResult {
            get { return __currentStockInventoryLstResult; }
            set { Set(() => CurrentStockInventoryLstResult, ref __currentStockInventoryLstResult, value); }
        }

        private GetStockInventoryLstResult __stockInventoryLstResult;
        public GetStockInventoryLstResult StockInventoryLstResult {
            get { return __stockInventoryLstResult; }
            set { Set(() => StockInventoryLstResult, ref __stockInventoryLstResult, value); }
        }

        private GetStockInventorySummaryLstResult __stockInventorySummaryLstResult;
        public GetStockInventorySummaryLstResult StockInventorySummaryLstResult {
            get { return __stockInventorySummaryLstResult; }
            set { Set(() => StockInventorySummaryLstResult, ref __stockInventorySummaryLstResult, value); }
        }

        private GetStockInventoryTotalLstResult __stockInventoryTotalLstResult;
        public GetStockInventoryTotalLstResult StockInventoryTotalLstResult {
            get { return __stockInventoryTotalLstResult; }
            set {
                Set(() => StockInventoryTotalLstResult, ref __stockInventoryTotalLstResult, value);
                if (value != null) {
                    var _rp = this.LoadLotNoData(UcPagerVM.PageNum, UcPagerVM.PageSize);
                    this.LoadLotNoDataCallback(_rp);
                }
            }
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

        public override void Run_ResetCommand() {
            SearchPanelVM?.Reset();

            Run_Base_Command(CommandLst.SearchCommand);
        }

        public override void Run_SearchCommand() {
            SearchStr = SearchPanelVM.GetSearchStr();

            GetFilterResult(false);
            SearchStr_Org = SearchPanelVM.GetSearchStr();
            UcPagerVMTotalLst.PageNum = 1;
        }

        public override async void Run_ListViewExportAllCommand(object pListView) {
            try {
                this.IsBusy = true;

                if (((ListView)pListView).ItemsSource is ObservableCollection<GetStockInventoryTotalLstResult>) {
                    var list = await this.LoadData(1, int.MaxValue);
                    if (list?.Length > 0)
                        ExportToExcel.ExportFromListView<GetStockInventoryTotalLstResult>(pListView as ListView, list);
                }

                if (((ListView)pListView).ItemsSource is ObservableCollection<GetStockInventorySummaryLstResult>) {
                    var _rp = await Task.Factory.StartNew(() => this.LoadLotNoData(1, int.MaxValue));
                    _rp.wLst.Foreach(item => {
                        item.wWarehouseName = WarehouseLst.FirstOrDefault(x => x.Key == Convert.ToString(item.wWarehouseRid))?.Title ?? string.Empty;
                        item.wItemName = ItemLst.FirstOrDefault(x => x.Key == Convert.ToString(item.wItemRid))?.Title ?? string.Empty;
                    });
                    if (_rp != null && _rp.wLst?.Length > 0)
                        ExportToExcel.ExportFromListView<GetStockInventorySummaryLstResult>(pListView as ListView, _rp.wLst);
                }

                base.Run_ListViewExportAllCommand(pListView);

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

            var lst = await this.LoadData(UcPagerVMTotalLst.PageNum, UcPagerVMTotalLst.PageSize);
            StockInventoryTotalLst.Clear();
            StockInventorySummaryLst.Clear();
            UcPagerVM.RecordCount = 0;
            if (lst?.Length > 0) {
                StockInventoryTotalLst.AddRange(lst);
                UcPagerVMTotalLst.RecordCount = StockInventoryTotalLst?.First().wRecordCount ?? 0;
                SearchPanelVM.ShowShortSearchPanel();
            } else {
                UcPagerVMTotalLst.RecordCount = 0;
            }

            this.IsBusy = false;
        }

        private async Task<GetStockInventoryTotalLstResult[]> LoadData(int pPageNum, int pPageSize) {
            GetStockInventoryTotalLstResult[] _list = null;

            try {
                var _rt = new GetStockInventoryTotalLstRt() {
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
                    var rp = __repository.GetStockInventoryTotalLst(_rt);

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

        private GetStockInventorySummaryLstRp LoadLotNoData(int pPageNum, int pPageSize) {
            try {
                var _rt = new GetStockInventorySummaryLstRt() {
                    pWarehouseRid = StockInventoryTotalLstResult?.wWarehouseRid ?? 0,
                    pItemRid = StockInventoryTotalLstResult?.wItemRid ?? 0,
                    pCategoryRid = StockInventoryTotalLstResult?.wCategoryRid ?? 0,
                    pAgentCodeIn = __agentCodeKey,
                    pStatus = string.IsNullOrEmpty(__statusKey) ? ' ' : Convert.ToChar(__statusKey),
                    pLotNo = string.IsNullOrEmpty(__lotNoKey) ? "" : __lotNoKey,
                    pHadStockGoods = string.IsNullOrEmpty(__isHadStockGoods) ? "" : __isHadStockGoods,
                    pPageNum = pPageNum,
                    pPageSize = pPageSize,
                    pLang = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };
                return __repository.GetStockInventorySummaryLst(_rt);

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
            return null;
        }


        private void LoadLotNoDataCallback(GetStockInventorySummaryLstRp _rp) {
            StockInventorySummaryLst.Clear();
            if (_rp?.msg == "OK") {
                if (_rp.wLst?.Length > 0) {
                    _rp.wLst.Foreach(item => {
                        item.wWarehouseName = WarehouseLst.FirstOrDefault(x => x.Key == Convert.ToString(item.wWarehouseRid))?.Title ?? string.Empty;
                        item.wItemName = ItemLst.FirstOrDefault(x => x.Key == Convert.ToString(item.wItemRid))?.Title ?? string.Empty;
                    });
                    StockInventorySummaryLst.AddRange(_rp.wLst);
                    UcPagerVM.RecordCount = StockInventorySummaryLst?.First().wRecordCount ?? 0;
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }
        }

        private async void EditData(object pRecord) {
            GetStockInventorySummaryLstResult result = pRecord as GetStockInventorySummaryLstResult;
            ModelBase _param = new ModelBase() { bData = result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.STOCKINVENTORYDETAILLST };
            CreatePopup(typeof(StockInventoryDetailLstView), "", _param, true, ActionType.UPDATE);
            this.IsBusy = true;
            var _rp = await Task.Factory.StartNew(() => this.LoadLotNoData(UcPagerVM.PageNum, UcPagerVM.PageSize));
            this.LoadLotNoDataCallback(_rp);
            this.IsBusy = false;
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
                        var _rp = await Task.Factory.StartNew(() => this.LoadLotNoData(UcPagerVM.PageNum, UcPagerVM.PageSize));
                        this.LoadLotNoDataCallback(_rp);
                        this.IsBusy = false;
                    }
                    break;
            }
        }
        #endregion

        #region Property Changed Events
        private async void UcPagerVMTotal_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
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

        #region PRIVATE FUNTIONS    
        private void GetFilterResult(bool pIsInit) {
            __lotNoKey = "";
            __itemKey = "";
            __warehouseKey = "";
            __categoryKey = "";
            __agentCodeKey = "";
            __statusKey = "A";
            __isHadStockGoods = "";
            if (!pIsInit) {
                __warehouseKey = SearchPanelVM.UcList1VM.Key;
                __itemKey = SearchPanelVM.UcList2VM.Key;
                __categoryKey = SearchPanelVM.UcList3VM.Key;
                __agentCodeKey = Convert.ToString(string.IsNullOrEmpty(SearchPanelVM.UcAgentCodeVM.wAgentCodeIn) ? "" : SearchPanelVM.UcAgentCodeVM.wAgentCodeIn);
                __lotNoKey = SearchPanelVM.wText1;
                __statusKey = SearchPanelVM.UcList4VM.Key;
                __isHadStockGoods = SearchPanelVM.UcList5VM.Key;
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

        #region ICOMMAND
        private ICommand __editCommand;
        public ICommand EditCommand {
            get { return __editCommand ?? (__editCommand = new RelayCommand<object>((param) => EditData(param))); }
        }
        #endregion
    }
}
