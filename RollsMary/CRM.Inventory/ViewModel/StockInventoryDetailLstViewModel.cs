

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
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows.Input;

namespace CRM.Inventory.ViewModel {
    class StockInventoryDetailLstViewModel : ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm         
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

        private ObservableCollection<GetPurchaseDtlLstByItemResult> __purchaseDtlLstByItem;
        public ObservableCollection<GetPurchaseDtlLstByItemResult> PurchaseDtlLstByItem {
            get { return __purchaseDtlLstByItem; }
            set { Set(() => PurchaseDtlLstByItem, ref __purchaseDtlLstByItem, value); }
        }

        private GetStockInventorySummaryLstResult __stockInventorySummaryLstResult;
        public GetStockInventorySummaryLstResult StockInventorySummaryLstResult {
            get { return __stockInventorySummaryLstResult; }
            set { Set(() => StockInventorySummaryLstResult, ref __stockInventorySummaryLstResult, value); }
        }

        private ObservableCollection<GetStockAdjustmentDtlLstByItemResult> __stockAdjustmentDtlLstByItem;
        public ObservableCollection<GetStockAdjustmentDtlLstByItemResult> StockAdjustmentDtlLstByItem {
            get { return __stockAdjustmentDtlLstByItem; }
            set { Set(() => StockAdjustmentDtlLstByItem, ref __stockAdjustmentDtlLstByItem, value); }
        }

        private ObservableCollection<GetStockMovementDtlLstByItemResult> __stockMovementDtlLstByItem;
        public ObservableCollection<GetStockMovementDtlLstByItemResult> StockMovementDtlLstByItem {
            get { return __stockMovementDtlLstByItem; }
            set { Set(() => StockMovementDtlLstByItem, ref __stockMovementDtlLstByItem, value); }
        }

        private ObservableCollection<GetStockSalesDtlLstByItemResult> __stockSalesDtlLstByItem;
        public ObservableCollection<GetStockSalesDtlLstByItemResult> StockSalesDtlLstByItem {
            get { return __stockSalesDtlLstByItem; }
            set { Set(() => StockSalesDtlLstByItem, ref __stockSalesDtlLstByItem, value); }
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

        // preload完data，設置窗口居中
        private bool __isWindowCenterScreen;
        public bool IsWindowCenterScreen {
            get { return __isWindowCenterScreen; }
            set { Set(() => IsWindowCenterScreen, ref __isWindowCenterScreen, value); }
        }

        #endregion

        #region CONSTRUCTOR
        public StockInventoryDetailLstViewModel(IInventoryRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.STOCKINVENTORYDETAILLST;
            ModuleTitle = "STOCKINVENTORYDETAILLST";
            TitleName = Lang.txtStockProcess;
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

            StockInventorySummaryLstResult = ParamIn.bData as GetStockInventorySummaryLstResult;

            if (StockInventorySummaryLstResult != null) {
                var hasError = await this.LoadData();
                if (hasError) {
                    base.PopupClose();
                    return;
                }
            }

            this.IsBusy = false;

            // preload完data，設置窗口居中
            this.IsWindowCenterScreen = true;
        }

        private async Task<bool> LoadData() {
            bool hasError = false;
            try {
                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                        () => this.LoadPurchaseHistData(),
                        () => this.LoadStockAdjustmentHistData(),
                        () => this.LoadStockMovementHistData(),
                        () => this.LoadStockSalesHistData());
                });
            } catch (Exception e) {
                hasError = true;
                ShowMessage(DialogType.Error, string.Format("{0} {1} ", Lang.txtStockProcess, e.Message));
            }
            return hasError;
        }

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

        private async void LoadPurchaseHistData() {
            var list = await this.LoadPurchaseHistData(StockInventorySummaryLstResult.wWarehouseRid, StockInventorySummaryLstResult.wPurchaseRid, StockInventorySummaryLstResult.wItemRid, UcPagerVM_PurchaseHist.PageNum, UcPagerVM_PurchaseHist.PageSize);
            if (list?.Length > 0) {
                PurchaseDtlLstByItem = new ObservableCollection<GetPurchaseDtlLstByItemResult>(list);
                UcPagerVM_PurchaseHist.RecordCount = list.FirstOrDefault()?.wRecordCount ?? 0;
            } else {
                PurchaseDtlLstByItem?.Clear();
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
                StockAdjustmentDtlLstByItem = new ObservableCollection<GetStockAdjustmentDtlLstByItemResult>(list);
                UcPagerVM_AdjustmentHist.RecordCount = list.FirstOrDefault()?.wRecordCount ?? 0;
            } else {

                StockAdjustmentDtlLstByItem?.Clear();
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
                StockMovementDtlLstByItem = new ObservableCollection<GetStockMovementDtlLstByItemResult>(list);
                UcPagerVM_MovementHist.RecordCount = list.FirstOrDefault()?.wRecordCount ?? 0;
            } else {
                StockMovementDtlLstByItem?.Clear();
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
                StockSalesDtlLstByItem = new ObservableCollection<GetStockSalesDtlLstByItemResult>(list);
                UcPagerVM_SalesHist.RecordCount = list.FirstOrDefault()?.wRecordCount ?? 0;
            } else {
                StockSalesDtlLstByItem?.Clear();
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

        #region Private funtions
        private async void EditData_PurchaseHist(object pRecord) {
            GetPurchaseDtlLstByItemResult result = pRecord as GetPurchaseDtlLstByItemResult;
            ModelBase _param = new ModelBase() { bRowID = result.RowID, bData = result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.STOCKINVENTORYLST };
            CreatePopup(typeof(PurchaseDtlView), "", _param, true, ActionType.UPDATE);

            this.IsBusy = true;
            await this.LoadData();
            this.IsBusy = false;
        }

        private async void EditData_StockAdjustmentHist(object pRecord) {
            GetStockAdjustmentDtlLstByItemResult result = pRecord as GetStockAdjustmentDtlLstByItemResult;

            ModelBase _param = new ModelBase() { bRowID = (long)result.wStockAdjustmentRid, bData = result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.STOCKINVENTORYLST };
            CreatePopup(typeof(StockAdjustmentDtlView), "", _param, true, ActionType.UPDATE);

            this.IsBusy = true;
            await this.LoadData();
            this.IsBusy = false;
        }

        private async void EditData_StockMovementHist(object pRecord) {
            GetStockMovementDtlLstByItemResult result = pRecord as GetStockMovementDtlLstByItemResult;
            ModelBase _param = new ModelBase() { bRowID = result.wStockMovementRid, bData = result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.STOCKINVENTORYLST };
            CreatePopup(typeof(StockMovementDtlView), "", _param, true, ActionType.UPDATE);

            this.IsBusy = true;
            await this.LoadData();
            this.IsBusy = false;
        }

        private async void EditData_StockSalesHist(object pRecord) {
            GetStockSalesDtlLstByItemResult result = pRecord as GetStockSalesDtlLstByItemResult;
            ModelBase _param = new ModelBase() { bRowID = result.wStockSalesRid, bData = result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.STOCKINVENTORYLST };
            CreatePopup(typeof(StockSalesDtlView), "", _param, true, ActionType.UPDATE);

            this.IsBusy = true;
            await this.LoadData();
            this.IsBusy = false;
        }

        #endregion
    }
}
