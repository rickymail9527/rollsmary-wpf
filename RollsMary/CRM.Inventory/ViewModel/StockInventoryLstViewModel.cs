using GalaSoft.MvvmLight.Command;
using CRM.Inventory.InventoryService;
using CRM.Inventory.Service;
using CRM.Inventory.View;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Input;


namespace CRM.Inventory.ViewModel {
    class StockInventoryLstViewModel : ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__UcPagerVM != null) {
                __UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                __UcPagerVM.Cleanup();
            }
            if (__UcPagerVM_PurchaseHist != null) {
                __UcPagerVM_PurchaseHist.PropertyChanged -= _UcPagerVM_PurchaseHist_PropertyChanged;
                __UcPagerVM_PurchaseHist.Cleanup();
            }
            if (__UcPagerVM_AdjustmentHist != null) {
                __UcPagerVM_AdjustmentHist.PropertyChanged -= _UcPagerVM_AdjustmentHist_PropertyChanged;
                __UcPagerVM_AdjustmentHist.Cleanup();
            }
            if (__UcPagerVM_MovementHist != null) {
                __UcPagerVM_MovementHist.PropertyChanged -= _UcPagerVM_MovementHist_PropertyChanged;
                __UcPagerVM_MovementHist.Cleanup();
            }
            if (__UcPagerVM_SalesHist != null) {
                __UcPagerVM_SalesHist.PropertyChanged -= _UcPagerVM_SalesHist_PropertyChanged;
                __UcPagerVM_SalesHist.Cleanup();
            }

            __spvm.Cleanup();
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
        #endregion private properties

        private UcPagerViewModel __UcPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (__UcPagerVM == null) {
                    __UcPagerVM = new UcPagerViewModel();
                    __UcPagerVM.PageNum = 1;
                    __UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return __UcPagerVM;
            }
        }

        private UcPagerViewModel __UcPagerVM_PurchaseHist;
        public UcPagerViewModel UcPagerVM_PurchaseHist {
            get {
                if (__UcPagerVM_PurchaseHist == null) {
                    __UcPagerVM_PurchaseHist = new UcPagerViewModel();
                    __UcPagerVM_PurchaseHist.PageNum = 1;
                    __UcPagerVM_PurchaseHist.PropertyChanged += _UcPagerVM_PurchaseHist_PropertyChanged;
                }
                return __UcPagerVM_PurchaseHist;
            }
        }
        private UcPagerViewModel __UcPagerVM_AdjustmentHist;
        public UcPagerViewModel UcPagerVM_AdjustmentHist {
            get {
                if (__UcPagerVM_AdjustmentHist == null) {
                    __UcPagerVM_AdjustmentHist = new UcPagerViewModel();
                    __UcPagerVM_AdjustmentHist.PageNum = 1;
                    __UcPagerVM_AdjustmentHist.PropertyChanged += _UcPagerVM_AdjustmentHist_PropertyChanged;
                }
                return __UcPagerVM_AdjustmentHist;
            }
        }
        private UcPagerViewModel __UcPagerVM_MovementHist;
        public UcPagerViewModel UcPagerVM_MovementHist {
            get {
                if (__UcPagerVM_MovementHist == null) {
                    __UcPagerVM_MovementHist = new UcPagerViewModel();
                    __UcPagerVM_MovementHist.PageNum = 1;
                    __UcPagerVM_MovementHist.PropertyChanged += _UcPagerVM_MovementHist_PropertyChanged;
                }
                return __UcPagerVM_MovementHist;
            }
        }
        private UcPagerViewModel __UcPagerVM_SalesHist;
        public UcPagerViewModel UcPagerVM_SalesHist {
            get {
                if (__UcPagerVM_SalesHist == null) {
                    __UcPagerVM_SalesHist = new UcPagerViewModel();
                    __UcPagerVM_SalesHist.PageNum = 1;
                    __UcPagerVM_SalesHist.PropertyChanged += _UcPagerVM_SalesHist_PropertyChanged;
                }
                return __UcPagerVM_SalesHist;
            }
        }

        private Visibility __IsVisPurchaseHist;
        public Visibility IsVisPurchaseHist {
            get { return __IsVisPurchaseHist; }
            set {
                Set(() => IsVisPurchaseHist, ref __IsVisPurchaseHist, value);
                RaisePropertyChanged("IsVisPurchaseHist");
            }
        }

        private Visibility __IsVisStockAdjustmentHist;
        public Visibility IsVisStockAdjustmentHist {
            get { return __IsVisStockAdjustmentHist; }
            set {
                Set(() => IsVisStockAdjustmentHist, ref __IsVisStockAdjustmentHist, value);
                RaisePropertyChanged("IsVisStockAdjustmentHist");
            }
        }

        private Visibility __IsVisStockMovementHist;
        public Visibility IsVisStockMovementHist {
            get { return __IsVisStockMovementHist; }
            set {
                Set(() => IsVisStockMovementHist, ref __IsVisStockMovementHist, value);
                RaisePropertyChanged("IsVisStockMovementHist");
            }
        }
        private Visibility __IsVisStockSalesHist;
        public Visibility IsVisStockSalesHist {
            get { return __IsVisStockSalesHist; }
            set {
                Set(() => IsVisStockSalesHist, ref __IsVisStockSalesHist, value);
                RaisePropertyChanged("IsVisStockSalesHist");
            }
        }
        public StockInventoryLstViewModel(IInventoryRepository pRepository) {
            __repository = pRepository;
        }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.STOCKINVENTORYLST;
            ModuleTitle = "STOCKINVENTORYLST";
            TitleName = Lang.txtStockInventoryLst;
            base.Set_ViewModel();
        }

        public override void Preload() {
            //Set_CommandEnable(CommandLst.SearchCommand, true);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.SaveCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            IsVisPurchaseHist = Visibility.Collapsed;
            IsVisStockAdjustmentHist = Visibility.Collapsed;
            IsVisStockMovementHist = Visibility.Collapsed;
            IsVisStockSalesHist = Visibility.Collapsed;
            __spvm.UcList4VM.SelectedValue = "A";
            __statusKey = "A";
            LoadData();

            base.Preload();
        }

        #region Command
        public override void Run_ResetCommand() {
            if (__spvm != null) {
                __spvm.Reset();
            }
            __lotNoKey = "";
            __itemKey = "";
            __warehouseKey = "";
            __categoryKey = "";
            __agentCodeKey = "";
            __spvm.UcList4VM.SelectedValue = "A";
            __statusKey = "A";
            IsVisPurchaseHist = Visibility.Collapsed;
            IsVisStockAdjustmentHist = Visibility.Collapsed;
            IsVisStockMovementHist = Visibility.Collapsed;
            IsVisStockSalesHist = Visibility.Collapsed;
            LoadData();
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr = __spvm.GetSearchStr();
            __warehouseKey = __spvm.UcList1VM.Key;
            __itemKey = __spvm.UcList2VM.Key;
            __categoryKey = __spvm.UcList3VM.Key;
            __agentCodeKey = Convert.ToString(string.IsNullOrEmpty(__spvm.UcAgentCodeVM.wAgentCodeIn) ? "" : __spvm.UcAgentCodeVM.wAgentCodeIn);
            __lotNoKey = __spvm.wText1;
            __statusKey = __spvm.UcList4VM.Key;
            IsVisPurchaseHist = Visibility.Collapsed;
            IsVisStockAdjustmentHist = Visibility.Collapsed;
            IsVisStockMovementHist = Visibility.Collapsed;
            IsVisStockSalesHist = Visibility.Collapsed;
            LoadData();
            base.Run_SearchCommand();
        }

        #endregion

        #region ICommand
        private ICommand __editGrid_PurchaseHist;
        public ICommand editGrid_PurchaseHist {
            get {
                if (__editGrid_PurchaseHist == null) {
                    __editGrid_PurchaseHist = new RelayCommand<object>((param) => EditData_PurchaseHist(param));
                }
                return __editGrid_PurchaseHist;
            }
        }
        private void EditData_PurchaseHist(object pRecord) {
            GetPurchaseDtlLstByItemResult result = pRecord as GetPurchaseDtlLstByItemResult;
            ModelBase _param = new ModelBase() { bRowID = result.RowID, bData = result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.STOCKINVENTORYLST };
            CreatePopup(typeof(PurchaseDtlView), "", _param, true, ActionType.UPDATE);
            LoadPurchaseHistData();
        }

        private ICommand __editGrid_StockAdjustmentHist;
        public ICommand editGrid_StockAdjustmentHist {
            get {
                if (__editGrid_StockAdjustmentHist == null) {
                    __editGrid_StockAdjustmentHist = new RelayCommand<object>((param) => EditData_StockAdjustmentHist(param));
                }
                return __editGrid_StockAdjustmentHist;
            }
        }

        private void EditData_StockAdjustmentHist(object pRecord) {
            GetStockAdjustmentDtlLstByItemResult result = pRecord as GetStockAdjustmentDtlLstByItemResult;
            ModelBase _param = new ModelBase() { bRowID = result.RowID, bData = result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.STOCKINVENTORYLST };
            CreatePopup(typeof(StockAdjustmentLotNoDtlView), "", _param, true, ActionType.UPDATE);
            LoadStockAdjustmentHistData();
        }

        private ICommand __editGrid_StockMovementHist;
        public ICommand editGrid_StockMovementHist {
            get {
                if (__editGrid_StockMovementHist == null) {
                    __editGrid_StockMovementHist = new RelayCommand<object>((param) => EditData_StockMovementHist(param));
                }
                return __editGrid_StockMovementHist;
            }
        }

        private void EditData_StockMovementHist(object pRecord) {
            GetStockMovementDtlLstByItemResult result = pRecord as GetStockMovementDtlLstByItemResult;
            ModelBase _param = new ModelBase() { bRowID = result.RowID, bData = result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.STOCKINVENTORYLST };
            CreatePopup(typeof(StockMovementItemDtlView), "", _param, true, ActionType.UPDATE);
            LoadStockMovementHistData();
        }
        private ICommand __editGrid_StockSalesHist;
        public ICommand editGrid_StockSalesHist {
            get {
                if (__editGrid_StockSalesHist == null) {
                    __editGrid_StockSalesHist = new RelayCommand<object>((param) => EditData_StockSalesHist(param));
                }
                return __editGrid_StockSalesHist;
            }
        }

        private void EditData_StockSalesHist(object pRecord) {
            GetStockSalesDtlLstByItemResult result = pRecord as GetStockSalesDtlLstByItemResult;
            ModelBase _param = new ModelBase() { bRowID = result.RowID, bData = result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.STOCKINVENTORYLST };
            CreatePopup(typeof(StockSalesItemDtlView), "", _param, true, ActionType.UPDATE);
            LoadStockSalesHistData();
        }
        #endregion

        private bool __isReturnBusy = false;
        public bool IsReturnBusy {
            get { return __isReturnBusy; }
            set { Set(() => IsReturnBusy, ref __isReturnBusy, value); }
        }




        #region Data Binding  
        private ObservableCollection<GetStockInventoryLstResult> __StockInventoryLstData;
        public ObservableCollection<GetStockInventoryLstResult> StockInventoryLstData {
            get { return __StockInventoryLstData; }
            set {
                Set(() => StockInventoryLstData, ref __StockInventoryLstData, value);
                RaisePropertyChanged("StockInventoryLstData");
            }
        }



        private GetStockInventoryLstResult _StockInventoryLstResult;
        public GetStockInventoryLstResult StockInventoryLstResult {
            get {
                return _StockInventoryLstResult;
            }
            set {
                Set(() => StockInventoryLstResult, ref _StockInventoryLstResult, value);
                if (_StockInventoryLstResult != null) {
                    LoadPurchaseHistData();
                    LoadStockAdjustmentHistData();
                    LoadStockMovementHistData();
                    LoadStockSalesHistData();
                }
            }
        }

        private ObservableCollection<GetPurchaseDtlLstByItemResult> __PurchaseDtlLstByItemData;
        public ObservableCollection<GetPurchaseDtlLstByItemResult> PurchaseDtlLstByItemData {
            get { return __PurchaseDtlLstByItemData; }
            set {
                Set(() => PurchaseDtlLstByItemData, ref __PurchaseDtlLstByItemData, value);
                RaisePropertyChanged("PurchaseDtlLstByItemData");
            }
        }

        private ObservableCollection<GetStockAdjustmentDtlLstByItemResult> __StockAdjustmentDtlLstByItemData;
        public ObservableCollection<GetStockAdjustmentDtlLstByItemResult> StockAdjustmentDtlLstByItemData {
            get { return __StockAdjustmentDtlLstByItemData; }
            set {
                Set(() => StockAdjustmentDtlLstByItemData, ref __StockAdjustmentDtlLstByItemData, value);
                RaisePropertyChanged("StockAdjustmentDtlLstByItemData");
            }
        }

        private ObservableCollection<GetStockMovementDtlLstByItemResult> __StockMovementDtlLstByItemData;
        public ObservableCollection<GetStockMovementDtlLstByItemResult> StockMovementDtlLstByItemData {
            get { return __StockMovementDtlLstByItemData; }
            set {
                Set(() => StockMovementDtlLstByItemData, ref __StockMovementDtlLstByItemData, value);
                RaisePropertyChanged("StockMovementDtlLstByItemData");
            }
        }

        private ObservableCollection<GetStockSalesDtlLstByItemResult> __StockSalesDtlLstByItemData;
        public ObservableCollection<GetStockSalesDtlLstByItemResult> StockSalesDtlLstByItemData {
            get { return __StockSalesDtlLstByItemData; }
            set {
                Set(() => StockSalesDtlLstByItemData, ref __StockSalesDtlLstByItemData, value);
                RaisePropertyChanged("StockSalesDtlLstByItemData");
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

        private ObservableCollection<Option> __ItemLst;
        public ObservableCollection<Option> ItemLst {
            get { return this.__ItemLst; }
            set {
                Set(() => ItemLst, ref __ItemLst, value);
                RaisePropertyChanged("ItemLst");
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
        #endregion

        #region Function

        private void LoadData() {
            IsBusy = true;
            try {
                GetStockInventoryLstRt _rt = new GetStockInventoryLstRt() {
                    pWarehouseRid = string.IsNullOrEmpty(__warehouseKey) ? 0 : Convert.ToInt64(__warehouseKey),
                    pItemRid = string.IsNullOrEmpty(__itemKey) ? 0 : Convert.ToInt64(__itemKey),
                    pCategoryRid = string.IsNullOrEmpty(__categoryKey) ? 0 : Convert.ToInt64(__categoryKey),
                    pAgentCodeIn = __agentCodeKey,
                    pLang = LoginInfo.wUsrSysLang,
                    pStatus = string.IsNullOrEmpty(__statusKey) ? ' ' : Convert.ToChar(__statusKey),
                    pLotNo = string.IsNullOrEmpty(__lotNoKey) ? "" : __lotNoKey,
                    pPageNum = UcPagerVM.PageNum,
                    pPageSize = UcPagerVM.PageSize
                };
                GetStockInventoryLstRp _u = __repository.GetStockInventoryLst(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        _u.wLst.ToList().ForEach(fe => fe.wWarehouseName = WarehouseLst.Where(v => v.Key == Convert.ToString(fe.wWarehouseRid)).Select(s => s.Title).FirstOrDefault() ?? "");
                        _u.wLst.ToList().ForEach(fe => fe.wItemName = ItemLst.Where(v => v.Key == Convert.ToString(fe.wItemRid)).Select(s => s.Title).FirstOrDefault() ?? "");

                        GetStockInventoryLstResult[] _lst = _u.wLst;
                        StockInventoryLstData = new ObservableCollection<GetStockInventoryLstResult>(_lst);
                        __UcPagerVM.RecordCount = StockInventoryLstData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        if (__spvm != null) {
                            __spvm.ShowShortSearchPanel();
                        }
                    } else {
                        __UcPagerVM.RecordCount = 0;
                        if (StockInventoryLstData != null)
                            StockInventoryLstData.Clear();

                        __UcPagerVM.RecordCount = 0;
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadStatus() {
            IsBusy = true;
            try {
                ObservableCollection<Option> statusList = new ObservableCollection<Option>();
                statusList.Add(new Option { Title = Lang.txtAll, Key = "" });
                if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                    foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "COMMON_STATUS").ToList())
                        statusList.Add(new Option { Title = result.wTitle, Key = result.wCode.ToString() });
                }
                StatusLst = statusList;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }
        private void LoadWarehouse() {
            IsBusy = true;
            try {
                ObservableCollection<Option> _lst = new ObservableCollection<Option>();
                _lst.Add(new Option { Title = Lang.txtAll, Key = "" });
                GetWarehouseLstRp _rp = __repository.GetWarehouseLst(new GetWarehouseLstRt() { pName = "", pWarehouseCd = "", pStatus = ' ', pPageNum = 1, pPageSize = 9999 });

                if (_rp != null && _rp.wLst.Count() > 0) {
                    foreach (GetWarehouseLstResult result in _rp.wLst.ToList())
                        _lst.Add(new Option { Title = (LoginInfo.wUsrSysLang == "zh-TW" ? result.wCName : result.wEName), Key = result.RowID.ToString() });
                }
                WarehouseLst = _lst;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }
        private void LoadCategory() {
            IsBusy = true;
            try {
                ObservableCollection<Option> _lst = new ObservableCollection<Option>();
                _lst.Add(new Option { Title = Lang.txtAll, Key = "" });
                GetItemCategoryLstRp _rp = __repository.GetItemCategoryLst(new GetItemCategoryLstRt() { pName = "", pStatus = ' ', pPageNum = 1, pPageSize = 99999 });

                if (_rp != null && _rp.wLst.Count() > 0) {
                    foreach (GetItemCategoryLstResult result in _rp.wLst.ToList())
                        _lst.Add(new Option { Title = (LoginInfo.wUsrSysLang == "zh-TW" ? result.wCName : result.wEName), Key = result.RowID.ToString() });
                }
                CategoryLst = _lst;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }
        private void LoadItem() {
            IsBusy = true;
            try {
                ObservableCollection<Option> _lst = new ObservableCollection<Option>();
                _lst.Add(new Option { Title = Lang.txtAll, Key = "" });
                GetItemLstRp _rp = __repository.GetItemLst(new GetItemLstRt() { pName = "", pIsSerialItem = ' ', pStatus = ' ', pBarcode = "", pCategoryRid = 0, pPageNum = 1, pPageSize = 999999 });

                if (_rp != null && _rp.wLst.Count() > 0) {
                    foreach (GetItemLstResult result in _rp.wLst.ToList())
                        _lst.Add(new Option { Title = (LoginInfo.wUsrSysLang == "zh-TW" ? result.wCName : result.wEName), Key = result.RowID.ToString() });
                }
                ItemLst = _lst;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }
        #endregion

        #region UC      
        //Search Panel Binding
        private SearchPanelViewModel __spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (__spvm == null) {
                    __spvm = new SearchPanelViewModel(this.FunctionCd);
                    __spvm.SearchPanelModel = new List<SearchPanelModel>();

                    LoadWarehouse();
                    LoadCategory();
                    LoadItem();
                    LoadStatus();

                    __spvm.SearchPanelModel.Add(
                       new SearchPanelModel {
                           pControl = SearchControl.UcList1,
                           pUcList_ItemListName = Lang.txtWarehouse,
                           pVisibility = true,
                           pSeq = 1,
                           pParentPanel = ParentPanel.NormalPanel,
                           pUcList_ItemList = WarehouseLst.ToList(),
                           pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                           pUcList_ShowType = UcListShowType.ComboBox
                       });
                    __spvm.SearchPanelModel.Add(
                      new SearchPanelModel {
                          pControl = SearchControl.UcList2,
                          pUcList_ItemListName = Lang.wItemName,
                          pVisibility = true,
                          pSeq = 2,
                          pParentPanel = ParentPanel.NormalPanel,
                          pUcList_ItemList = ItemLst.ToList(),
                          pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                          pUcList_ShowType = UcListShowType.ComboBox
                      });
                    __spvm.SearchPanelModel.Add(
                      new SearchPanelModel {
                          pControl = SearchControl.UcList3,
                          pUcList_ItemListName = Lang.txtItemCategory,
                          pVisibility = true,
                          pSeq = 3,
                          pParentPanel = ParentPanel.NormalPanel,
                          pUcList_ItemList = CategoryLst.ToList(),
                          pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                          pUcList_ShowType = UcListShowType.ComboBox
                      });
                    __spvm.SearchPanelModel.Add(
                      new SearchPanelModel {
                          pControl = SearchControl.Text1,
                          pSeq = 4,
                          pVisibility = true,
                          pParentPanel = ParentPanel.NormalPanel,
                          pText_Text = Lang.wLotNo
                      });
                    __spvm.SearchPanelModel.Add(
                     new SearchPanelModel {
                         pControl = SearchControl.AgentCode,
                         _pAgentCode_Text = Lang.txtOrderAccount,
                         pSeq = 5,
                         pVisibility = true,
                         pParentPanel = ParentPanel.NormalPanel
                     });
                    __spvm.SearchPanelModel.Add(
                    new SearchPanelModel {
                        pControl = SearchControl.UcList4,
                        pUcList_ItemListName = Lang.wStatus,
                        pVisibility = true,
                        pSeq = 6,
                        pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ItemList = StatusLst.ToList(),
                        pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                        pUcList_ShowType = UcListShowType.ComboBox
                    });
                }
                return __spvm;
            }
        }

        #endregion

        #region UcPagerVM
        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    LoadData();
                    break;
            }
        }
        void _UcPagerVM_PurchaseHist_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    LoadPurchaseHistData();
                    break;
            }
        }
        void _UcPagerVM_AdjustmentHist_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    LoadStockAdjustmentHistData();
                    break;
            }
        }
        void _UcPagerVM_MovementHist_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    LoadStockMovementHistData();
                    break;
            }
        }
        void _UcPagerVM_SalesHist_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    LoadStockSalesHistData();
                    break;
            }
        }



        #endregion

        private void LoadPurchaseHistData() {
            IsBusy = true;
            IsVisPurchaseHist = Visibility.Collapsed;
            try {
                GetPurchaseDtlLstByItemRt _rt = new GetPurchaseDtlLstByItemRt() {
                    pWarehouseRid = StockInventoryLstResult.wWarehouseRid,
                    pPurchaseRid = StockInventoryLstResult.wPurchaseRid,
                    pItemRid = StockInventoryLstResult.wItemRid,
                    pLang = LoginInfo.wUsrSysLang,
                    pPageNum = UcPagerVM_PurchaseHist.PageNum,
                    pPageSize = UcPagerVM_PurchaseHist.PageSize
                };
                GetPurchaseDtlLstByItemRp _u = __repository.GetPurchaseDtlLstByItem(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        IsVisPurchaseHist = Visibility.Visible;
                        //_u.wLst.ToList().ForEach(fe => fe.wPurchaseStatusName = RollsMary.Share.Utils.GetLangByKey("INVENTORY_PURCHASE_" + fe.wPurchaseStatus) ?? "");
                        _u.wLst.ToList().ForEach(fe => fe.wPurchaseStatusName = SysInfo.mCRMDBLookup.Where(x => x.wType.Equals("INVENTORY_PURCHASE") && x.wCode.Equals(fe.wPurchaseStatus)).FirstOrDefault().wTitle ?? "");
                        GetPurchaseDtlLstByItemResult[] _lst = _u.wLst;
                        PurchaseDtlLstByItemData = new ObservableCollection<GetPurchaseDtlLstByItemResult>(_lst);
                        __UcPagerVM_PurchaseHist.RecordCount = PurchaseDtlLstByItemData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                    } else {
                        __UcPagerVM_PurchaseHist.RecordCount = 0;
                        if (PurchaseDtlLstByItemData != null)
                            PurchaseDtlLstByItemData.Clear();

                        __UcPagerVM_PurchaseHist.RecordCount = 0;
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }
        private void LoadStockAdjustmentHistData() {
            IsVisStockAdjustmentHist = Visibility.Collapsed;
            IsBusy = true;
            try {
                GetStockAdjustmentDtlLstByItemRt _rt = new GetStockAdjustmentDtlLstByItemRt() {
                    pWarehouseRid = StockInventoryLstResult.wWarehouseRid,
                    pPurchaseRid = StockInventoryLstResult.wPurchaseRid,
                    pItemRid = StockInventoryLstResult.wItemRid,
                    pLang = LoginInfo.wUsrSysLang,
                    pPageNum = UcPagerVM_PurchaseHist.PageNum,
                    pPageSize = UcPagerVM_PurchaseHist.PageSize
                };
                GetStockAdjustmentDtlLstByItemRp _u = __repository.GetStockAdjustmentDtlLstByItem(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        IsVisStockAdjustmentHist = Visibility.Visible;
                        //_u.wLst.ToList().ForEach(fe => fe.wAdjustmentStatusName = RollsMary.Share.Utils.GetLangByKey("INVENTORY_ADJUSTMENT_" + fe.wAdjustmentStatus) ?? "");
                        _u.wLst.ToList().ForEach(fe => fe.wAdjustmentStatusName = SysInfo.mCRMDBLookup.Where(x => x.wType.Equals("INVENTORY_ADJUSTMENT") && x.wCode.Equals(fe.wAdjustmentStatus)).FirstOrDefault().wTitle ?? "");
                        GetStockAdjustmentDtlLstByItemResult[] _lst = _u.wLst;
                        StockAdjustmentDtlLstByItemData = new ObservableCollection<GetStockAdjustmentDtlLstByItemResult>(_lst);
                        __UcPagerVM_AdjustmentHist.RecordCount = StockAdjustmentDtlLstByItemData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                    } else {
                        __UcPagerVM_AdjustmentHist.RecordCount = 0;
                        if (StockAdjustmentDtlLstByItemData != null)
                            StockAdjustmentDtlLstByItemData.Clear();

                        __UcPagerVM_AdjustmentHist.RecordCount = 0;
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }
        private void LoadStockMovementHistData() {
            IsVisStockMovementHist = Visibility.Collapsed;
            IsBusy = true;
            try {
                GetStockMovementDtlLstByItemRt _rt = new GetStockMovementDtlLstByItemRt() {
                    pWarehouseRid = StockInventoryLstResult.wWarehouseRid,
                    pItemRid = StockInventoryLstResult.wItemRid,
                    pLang = LoginInfo.wUsrSysLang,
                    pPageNum = UcPagerVM_PurchaseHist.PageNum,
                    pPageSize = UcPagerVM_PurchaseHist.PageSize
                };
                GetStockMovementDtlLstByItemRp _u = __repository.GetStockMovementDtlLstByItem(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        IsVisStockMovementHist = Visibility.Visible;
                        //_u.wLst.ToList().ForEach(fe => fe.wMovementStatusName = RollsMary.Share.Utils.GetLangByKey("INVENTORY_MOVEMENT_" + fe.wMovementStatus) ?? "");
                        _u.wLst.ToList().ForEach(fe => fe.wMovementStatusName = SysInfo.mCRMDBLookup.Where(x=>x.wType.Equals("INVENTORY_MOVEMENT") && x.wCode.Equals(fe.wMovementStatus)).FirstOrDefault().wTitle  ?? "");
                        GetStockMovementDtlLstByItemResult[] _lst = _u.wLst;
                        StockMovementDtlLstByItemData = new ObservableCollection<GetStockMovementDtlLstByItemResult>(_lst);
                        __UcPagerVM_MovementHist.RecordCount = StockMovementDtlLstByItemData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                    } else {
                        __UcPagerVM_MovementHist.RecordCount = 0;
                        if (StockMovementDtlLstByItemData != null)
                            StockMovementDtlLstByItemData.Clear();

                        __UcPagerVM_MovementHist.RecordCount = 0;
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }
        private void LoadStockSalesHistData() {
            IsVisStockSalesHist = Visibility.Collapsed;
            IsBusy = true;
            try {
                GetStockSalesDtlLstByItemRt _rt = new GetStockSalesDtlLstByItemRt() {
                    pWarehouseRid = StockInventoryLstResult.wWarehouseRid,
                    pItemRid = StockInventoryLstResult.wItemRid,
                    pLang = LoginInfo.wUsrSysLang,
                    pPageNum = UcPagerVM_PurchaseHist.PageNum,
                    pPageSize = UcPagerVM_PurchaseHist.PageSize
                };
                GetStockSalesDtlLstByItemRp _u = __repository.GetStockSalesDtlLstByItem(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        IsVisStockSalesHist = Visibility.Visible;
                        //_u.wLst.ToList().ForEach(fe => fe.wSalesStatusName = RollsMary.Share.Utils.GetLangByKey("INVENTORY_SALES_" + fe.wSalesStatus) ?? "");
                        _u.wLst.ToList().ForEach(fe => fe.wSalesStatusName = SysInfo.mCRMDBLookup.Where(x => x.wType.Equals("INVENTORY_SALES") && x.wCode.Equals(fe.wSalesStatus)).FirstOrDefault().wTitle ?? "");
                        GetStockSalesDtlLstByItemResult[] _lst = _u.wLst;
                        StockSalesDtlLstByItemData = new ObservableCollection<GetStockSalesDtlLstByItemResult>(_lst);
                        __UcPagerVM_SalesHist.RecordCount = StockSalesDtlLstByItemData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                    } else {
                        __UcPagerVM_SalesHist.RecordCount = 0;
                        if (StockSalesDtlLstByItemData != null)
                            StockSalesDtlLstByItemData.Clear();

                        __UcPagerVM_SalesHist.RecordCount = 0;
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }
    }
}
