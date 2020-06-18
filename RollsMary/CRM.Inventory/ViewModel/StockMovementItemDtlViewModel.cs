using CRM.Inventory.InventoryService;
using CRM.Inventory.Service;
using CRM.Inventory.View;
using CRM.Share.Global.Constants;
using CRM.Share.Global.OptionLst;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper.Report;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Collections.Specialized;
using System.Linq;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;

namespace CRM.Inventory.ViewModel {

    /// <summary>
    /// CRM > 庫存 > 貨品轉倉記錄 > 貨品轉倉產品記錄
    /// </summary>
    public class StockMovementItemDtlViewModel : ViewModelBase {
        #region Clean up
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcAgentVM != null) {
                _UcAgentVM.Reset();
                _UcAgentVM = null;
            }

            if (__StockMovementItemLstSummaryData != null) {
                __StockMovementItemLstSummaryData.CollectionChanged -= StockMovementItemLstSummaryDataCollectionChanged;
            }

            base.Cleanup();

            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<StockMovementItemDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region private properties
        private IInventoryRepository _repository;
        private long _CurrentWarehouseRid;
        private Option _CurrentSalesType;
        private bool _isUpdateGrid = false;

        #endregion private properties
        private string _originalSelectedSalesType;
        private string _originalUcAgentCodeIn;
        private string _originalSelectedCategory;
        private string _originalSelectedItem;
        private int _originalinputQty;
        #region Original Data

        #endregion

        public StockMovementItemDtlViewModel(IInventoryRepository pRepository) {
            _repository = pRepository;
        }
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.STOCKMOVEMENTITEMDTL;
            ModuleTitle = "STOCKMOVEMENTITEMDTL";
            TitleName = Lang.typeSTOCKMOVEMENTITEMDTL_Core;
            base.Set_ViewModel();
        }


        private string _SelectedCategoryId;
        public string SelectedCategoryId {
            get { return this._SelectedCategoryId; }
            set {
                Set(() => SelectedCategoryId, ref _SelectedCategoryId, value);
                if (!string.IsNullOrEmpty(value) && SelectedItem != null) SelectedItem = null;
                LoadItem();
            }
        }

        private ObservableCollection<Option> __CategoryLst;
        public ObservableCollection<Option> CategoryLst {
            get { return this.__CategoryLst; }
            set {
                Set(() => CategoryLst, ref __CategoryLst, value);
                RaisePropertyChanged("CategoryLst");
            }
        }

        private bool _IsEnableSalesType;
        public bool IsEnableSalesType {
            get { return this._IsEnableSalesType; }
            set {
                Set(() => IsEnableSalesType, ref _IsEnableSalesType, value);
                RaisePropertyChanged("IsEnableSalesType");
            }
        }


        private Option _SelectedSalesType;
        public Option SelectedSalesType {
            get { return this._SelectedSalesType; }
            set {
                Set(() => SelectedSalesType, ref _SelectedSalesType, value);
                SetChangeSalesType();
                RaisePropertyChanged("SelectedSalesType");
            }
        }

        private ObservableCollection<Option> __salesTypeLst;
        public ObservableCollection<Option> SalesTypeLst {
            get { return this.__salesTypeLst; }
            set {
                Set(() => SalesTypeLst, ref __salesTypeLst, value);
                //if (__salesTypeLst != null) {
                //    __salesTypeLst.CollectionChanged += SalesTypeLstDataCollectionChanged;
                //}
            }
        }

        //private void SalesTypeLstDataCollectionChanged(object sender, NotifyCollectionChangedEventArgs e) {
        //    if (e.OldItems != null) {

        //    }
        //}


        private string _ItemId;
        public string ItemId {
            get { return this._ItemId; }
            set {
                Set(() => ItemId, ref _ItemId, value);
                RaisePropertyChanged("ItemLst");
            }
        }
        private ObservableCollection<Option> __ItemLst;
        public ObservableCollection<Option> ItemLst {
            get { return this.__ItemLst; }
            set {
                Set(() => ItemLst, ref __ItemLst, value);
                if (value != null) {
                    this.ItemProvider = new Provider.ItemSuggestionProvider(value?.Select(Lst => new Option { Key = Lst.Key, Title = Lst.Title }).ToList());
                }
            }
        }

        private ActionInventoryStockMovementRt __ActionInventoryStockMovementData;
        public ActionInventoryStockMovementRt ActionInventoryStockMovementData {
            get {
                if (__ActionInventoryStockMovementData == null) {
                    __ActionInventoryStockMovementData = new ActionInventoryStockMovementRt();
                }
                return __ActionInventoryStockMovementData;
            }
            set {
                Set(() => ActionInventoryStockMovementData, ref __ActionInventoryStockMovementData, value);
            }
        }


        private List<GetStockInventoryLstResult> __StockInventoryLst;
        public List<GetStockInventoryLstResult> StockInventoryLst {
            get { return this.__StockInventoryLst; }
            set {
                Set(() => StockInventoryLst, ref __StockInventoryLst, value);
                RaisePropertyChanged("StockInventoryLst");
            }
        }

        private string _inputBarcode;
        public string InputBarcode {
            get { return this._inputBarcode; }
            set {
                Set(() => InputBarcode, ref _inputBarcode, value);

            }
        }

        private string _inputSerialNo;
        public string InputSerialNo {
            get { return this._inputSerialNo; }
            set {
                Set(() => InputSerialNo, ref _inputSerialNo, value);
            }
        }

        private int _inputQty;
        public int inputQty {
            get { return this._inputQty; }
            set {
                Set(() => inputQty, ref _inputQty, value);
            }
        }

        private string _txtDataLstInfo;
        public string txtDataLstInfo {
            get { return this._txtDataLstInfo; }
            set {
                Set(() => txtDataLstInfo, ref _txtDataLstInfo, value);
            }
        }

        private string __HideColumns = "";
        public string HideColumns { get { return __HideColumns; } set { Set(() => HideColumns, ref __HideColumns, value); } }

        //private GetStockMovementResult __StockMovementResultData;
        //public GetStockMovementResult StockMovementResultData {
        //    get { return __StockMovementResultData; }
        //    set {
        //        Set(() => StockMovementResultData, ref __StockMovementResultData, value);
        //        RaisePropertyChanged("StockMovementResultData");
        //    }
        //}

        private RollsMary.Base.ViewModel.UserControls.UcAgentViewModel _UcAgentVM;
        public RollsMary.Base.ViewModel.UserControls.UcAgentViewModel UcAgentVM {
            get {
                //Load when using control
                if (_UcAgentVM == null) {
                    _UcAgentVM = new RollsMary.Base.ViewModel.UserControls.UcAgentViewModel(this.FunctionCd);
                    _UcAgentVM.IncludeTerminate = "I";
                }
                return _UcAgentVM;
            }
        }

        #region Command
        private ICommand __SearchBarcodeCmd;
        public ICommand SearchBarcodeCmd {
            get {
                if (__SearchBarcodeCmd == null) {
                    __SearchBarcodeCmd = new RelayCommand(() => SearchBarcode());
                }
                return __SearchBarcodeCmd;
            }
        }
        private ICommand __SearchSerialNoCmd;
        public ICommand SearchSerialNoCmd {
            get {
                if (__SearchSerialNoCmd == null) {
                    __SearchSerialNoCmd = new RelayCommand(() => SearchSerialNo());
                }
                return __SearchSerialNoCmd;
            }
        }


        private ICommand __newDtlCmd;
        public ICommand NewDtlCmd {
            get {
                if (__newDtlCmd == null) {
                    __newDtlCmd = new RelayCommand(() => NewItemDtl());
                }
                return __newDtlCmd;
            }
        }
        private ICommand __ConfirmSelectedCmd;
        public ICommand ConfirmSelectedCmd {
            get {
                if (__ConfirmSelectedCmd == null) {
                    __ConfirmSelectedCmd = new RelayCommand(() => ConfirmSelected());
                }
                return __ConfirmSelectedCmd;
            }
        }

        #endregion

        private Visibility __IsVisEditMode;
        public Visibility IsVisEditMode {
            get { return __IsVisEditMode; }
            set {
                Set(() => IsVisEditMode, ref __IsVisEditMode, value);
            }
        }

        private Visibility __IsVisCtrl;
        public Visibility IsVisCtrl {
            get { return __IsVisCtrl; }
            set {
                Set(() => IsVisCtrl, ref __IsVisCtrl, value);
            }
        }

        private bool __IsEnableCtrl;
        public bool IsEnableCtrl {
            get { return __IsEnableCtrl; }
            set {
                Set(() => IsEnableCtrl, ref __IsEnableCtrl, value);
            }
        }

        private Visibility __IsVisPickup;
        public Visibility IsVisPickup {
            get { return __IsVisPickup; }
            set {
                Set(() => IsVisPickup, ref __IsVisPickup, value);
            }
        }

        private Visibility __IsVisNormal;
        public Visibility IsVisNormal {
            get { return __IsVisNormal; }
            set {
                Set(() => IsVisNormal, ref __IsVisNormal, value);
            }
        }



        private bool __IsEnable_CatergoryLst;
        public bool IsEnable_CatergoryLst {
            get { return __IsEnable_CatergoryLst; }
            set {
                Set(() => IsEnable_CatergoryLst, ref __IsEnable_CatergoryLst, value);
            }
        }

        private bool __IsEnable_ItemLst;
        public bool IsEnable_ItemLst {
            get { return __IsEnable_ItemLst; }
            set {
                Set(() => IsEnable_ItemLst, ref __IsEnable_ItemLst, value);
            }
        }

        private string _SelectedOutWarehouse;
        public string SelectedOutWarehouse {
            get { return this._SelectedOutWarehouse; }
            set {
                Set(() => SelectedOutWarehouse, ref _SelectedOutWarehouse, value);
            }
        }

        private string _SelectedInWarehouse;
        public string SelectedInWarehouse {
            get { return this._SelectedInWarehouse; }
            set {
                Set(() => SelectedInWarehouse, ref _SelectedInWarehouse, value);
            }
        }

        private string _SelectedStatus;
        public string SelectedStatus {
            get { return this._SelectedStatus; }
            set {
                Set(() => SelectedStatus, ref _SelectedStatus, value);
            }
        }
        private ObservableCollection<Option> __StatusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this.__StatusLst; }
            set {
                Set(() => StatusLst, ref __StatusLst, value);
                RaisePropertyChanged("StatusLst");
            }
        }

        private long _CurrentRid;
        public long CurrentRid {
            get { return this._CurrentRid; }
            set {
                Set(() => CurrentRid, ref _CurrentRid, value);

            }
        }


        private GetStockMovementDtlResult __StockMovementDtlResultData;
        public GetStockMovementDtlResult StockMovementDtlResultData {
            get { return __StockMovementDtlResultData; }
            set {
                Set(() => StockMovementDtlResultData, ref __StockMovementDtlResultData, value);
                RaisePropertyChanged("GetStockMovementDtlResultData");
            }
        }


        private GetStockMovementItemResult __StockMovementItemResultData;
        public GetStockMovementItemResult StockMovementItemResultData {
            get { return __StockMovementItemResultData; }
            set {
                Set(() => StockMovementItemResultData, ref __StockMovementItemResultData, value);
                RaisePropertyChanged("GetStockMovementItemResultData");
            }
        }

        private ObservableCollection<GetStockMovementItemLstResult> __StockMovementItemLstData;
        public ObservableCollection<GetStockMovementItemLstResult> StockMovementItemLstData {
            get { return __StockMovementItemLstData; }
            set {
                Set(() => StockMovementItemLstData, ref __StockMovementItemLstData, value);
                //if (StockMovementItemLstData != null && StockMovementItemLstData.Count > 0) {
                //    IsEnable_CatergoryLst = false;
                //    IsEnable_ItemLst = false;
                //} else {
                //    IsEnable_CatergoryLst = true;
                //    IsEnable_ItemLst = true;
                //}
                RaisePropertyChanged("StockMovementItemLstData");
            }
        }

        private ObservableCollection<GetStockMovementItemLstResult> __StockMovementItemLstSummaryData;
        public ObservableCollection<GetStockMovementItemLstResult> StockMovementItemLstSummaryData {
            get { return __StockMovementItemLstSummaryData; }
            set {
                Set(() => StockMovementItemLstSummaryData, ref __StockMovementItemLstSummaryData, value);
                if (StockMovementItemLstSummaryData != null && StockMovementItemLstSummaryData.Count > 0) {
                    IsEnable_CatergoryLst = false;
                    IsEnable_ItemLst = false;
                } else {
                    IsEnable_CatergoryLst = true;
                    IsEnable_ItemLst = true;
                }
                RaisePropertyChanged("StockMovementItemLstSummaryData");
                if (__StockMovementItemLstSummaryData != null) {
                    __StockMovementItemLstSummaryData.CollectionChanged += StockMovementItemLstSummaryDataCollectionChanged;
                }
            }
        }

        private ObservableCollection<GetStockMovementItemLstResult> __StockMovementItemLstTmpData;
        public ObservableCollection<GetStockMovementItemLstResult> StockMovementItemLstTmpData {
            get { return __StockMovementItemLstTmpData; }
            set {
                Set(() => StockMovementItemLstTmpData, ref __StockMovementItemLstTmpData, value);
                RaisePropertyChanged("StockMovementItemLstData");
            }
        }

        private ObservableCollection<GetItemLstResult> __ItemLstData;
        public ObservableCollection<GetItemLstResult> ItemLstData {
            get { return __ItemLstData; }
            set { Set(() => ItemLstData, ref __ItemLstData, value); }
        }

        private Option _selectedCategory;
        public Option SelectedCategory {
            get { return this._selectedCategory; }
            set {
                Set(() => SelectedCategory, ref _selectedCategory, value);
                SelectedCategoryId = value != null ? value.Key : "";
            }
        }
        private string _itemCategoryName;
        public string ItemCategoryName {
            get { return _itemCategoryName; }
            set { Set(() => ItemCategoryName, ref _itemCategoryName, value); }
        }
        private Provider.ItemSuggestionProvider __itemProvider;
        public Provider.ItemSuggestionProvider ItemProvider {
            get { return __itemProvider; }
            set { Set<Provider.ItemSuggestionProvider>(() => ItemProvider, ref __itemProvider, value); }
        }
        private Provider.ItemCategorySuggestionProvider __itemCategoryProvider;
        public Provider.ItemCategorySuggestionProvider ItemCategoryProvider {
            get { return __itemCategoryProvider ?? (__itemCategoryProvider = new Provider.ItemCategorySuggestionProvider()); }
        }
        private Option _selectedItem;
        public Option SelectedItem {
            get { return this._selectedItem; }
            set {
                Set(() => SelectedItem, ref _selectedItem, value);
                ItemId = value != null ? value.Key : "";
            }
        }
        private string _itemName;
        public string ItemName {
            get { return _itemName; }
            set { Set(() => ItemName, ref _itemName, value); }
        }
        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            Set_CommandEnable(CommandLst.ResetCommand, false);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            //Set_CommandEnable(CommandLst.SaveCommand, true);

            UcAgentVM.wIsEnabled = true;
            UcAgentVM.wAgentCodeText = Lang.txtPickupAccount;
            UcAgentVM.IsPopup = false;
            UcAgentVM.IsShowAgentRemark = false;

            SalesTypeLst = LookupLst.Get(CRMConstant.StockSalesType, false, "", false);
            SelectedSalesType = SalesTypeLst.Where(q => q.Key == "NORMAL").FirstOrDefault();
            _CurrentSalesType = SalesTypeLst.Where(q => q.Key == "NORMAL").FirstOrDefault();
            IsEnableSalesType = true;
            IsEnable_CatergoryLst = true;
            IsEnable_ItemLst = true;

            if (ParamIn.bData != null) {
                if (ParamIn.bData is ActionInventoryStockMovementRt) {
                    _CurrentWarehouseRid = ((ActionInventoryStockMovementRt)ParamIn.bData).pLst.Select(s => s.wOutWarehouseRid).FirstOrDefault();
                    if (((ActionInventoryStockMovementRt)ParamIn.bData).pLst.Select(s => s.wMovementStatus).FirstOrDefault() != "OPEN" && ParamIn.bActionType != ActionType.INSERT) {
                        IsEnableSalesType = false;
                    }
                    //ActionInventoryStockMovementData = (ActionInventoryStockMovementRt)ParamIn.bData;
                    ActionInventoryStockMovementData = new ActionInventoryStockMovementRt() { bIp = LoginInfo.wCurrentIp };

                    var _plst = (((ActionInventoryStockMovementRt)ParamIn.bData).pLst.Select(s => Utils.CloneObject(s)).ToArray());
                    List<GetStockMovementResult> _pList = new List<GetStockMovementResult>();
                    foreach (GetStockMovementResult _rc in _plst.ToList()) {
                        _pList.Add((GetStockMovementResult)Utils.CloneObject(_rc));
                    }
                    ActionInventoryStockMovementData.pLst = _pList.ToArray();

                    if (((ActionInventoryStockMovementRt)ParamIn.bData).pDtlLst != null) {
                        var _pDtllst = (((ActionInventoryStockMovementRt)ParamIn.bData).pDtlLst.Select(s => Utils.CloneObject(s)).ToArray());
                        List<GetStockMovementDtlLstResult> _pDtlList = new List<GetStockMovementDtlLstResult>();
                        foreach (GetStockMovementDtlLstResult _rc in _pDtllst.ToList()) {
                            _pDtlList.Add((GetStockMovementDtlLstResult)Utils.CloneObject(_rc));
                        }
                        ActionInventoryStockMovementData.pDtlLst = _pDtlList.ToArray();
                    }

                    if (((ActionInventoryStockMovementRt)ParamIn.bData).pItemLst != null) {
                        var _pItemlst = (((ActionInventoryStockMovementRt)ParamIn.bData).pItemLst.Select(s => Utils.CloneObject(s)).ToArray());
                        List<GetStockMovementItemLstResult> _pItemList = new List<GetStockMovementItemLstResult>();
                        foreach (GetStockMovementItemLstResult _rc in _pItemlst.ToList()) {
                            _pItemList.Add((GetStockMovementItemLstResult)Utils.CloneObject(_rc));
                        }
                        ActionInventoryStockMovementData.pItemLst = _pItemList.ToArray();
                    }

                    ActionInventoryStockMovementData.pIsUnitTest = (((ActionInventoryStockMovementRt)ParamIn.bData).pIsUnitTest);


                } else if (ParamIn.bData is GetStockMovementResult) {
                    _CurrentWarehouseRid = ((GetStockMovementResult)ParamIn.bData).wOutWarehouseRid;
                    if (((GetStockMovementResult)ParamIn.bData).wMovementStatus != "OPEN" && ParamIn.bActionType != ActionType.INSERT) {
                        IsEnableSalesType = false;
                    }
                } else if (ParamIn.bData is GetStockMovementDtlLstByItemResult) {
                    _CurrentWarehouseRid = ((GetStockMovementDtlLstByItemResult)ParamIn.bData).wOutWarehouseRid ?? 0;
                    if (((GetStockMovementDtlLstByItemResult)ParamIn.bData).wMovementStatus != "OPEN" && ParamIn.bActionType != ActionType.INSERT) {
                        IsEnableSalesType = false;
                    }
                }
            }
            LoadStockInventory();

            txtDataLstInfo = "";
            SelectedCategoryId = "";

            LoadCategory();
            IsVisEditMode = Visibility.Visible;
            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                if (ParamIn.bRowID > 0) {
                    LoadData(ParamIn.bRowID);
                    LoadDtlLstData(ParamIn.bRowID);
                    CurrentRid = ParamIn.bRowID;
                    // IsVisEditMode = Visibility.Visible;
                } else {
                    StockMovementDtlResultData.wStatus = 'A';
                }
            } else {
                StockMovementDtlResultData = new GetStockMovementDtlResult {
                    wItemRid = 0,
                    wTotalCostHKD = 0,
                    wItemQty = 0,
                    wStatus = 'A'
                };
                StockMovementDtlResultData.wStockMovementRid = ParamIn.bRowID;
                StockMovementDtlResultData.wStatus = 'A';
                SelectedStatus = "A";
                IsVisCtrl = Visibility.Visible;
                IsEnableCtrl = true;
            }
            LoadStatus();
            if (SelectedSalesType.Key == "PICKUP") {
                IsVisPickup = Visibility.Visible;
                IsVisNormal = Visibility.Collapsed;
                HideColumns = "4";
            } else {
                IsVisPickup = Visibility.Collapsed;
                IsVisNormal = Visibility.Visible;
                HideColumns = "2,3";
            }
            if (CategoryLst != null && CategoryLst.Count > 0 && !string.IsNullOrEmpty(SelectedCategoryId)) {
                SelectedCategory = CategoryLst.FirstOrDefault(obj => obj.Key == SelectedCategoryId);
            }
            if (ItemLst != null && ItemLst.Count > 0 && !string.IsNullOrEmpty(ItemId))
                SelectedItem = ItemLst.FirstOrDefault(obj => obj.Key == ItemId);
            IsInitState = false;
            this.ItemCategoryProvider.LoadData();
            //Set Original Data
            SetOrignalData();
            base.Preload();
        }

        private void ConfirmSelected() {
            if (SelectedSalesType.Key == "PICKUP" && string.IsNullOrEmpty(UcAgentVM.wAgentCodeIn)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtPickupAccount)));
                return;
            } else if (SelectedSalesType.Key == "NORMAL" && inputQty <= 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wQuantity)));
                return;
            } else if (string.IsNullOrEmpty(ItemId)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wItemName)));
                return;
            }

            LoadSummaryDtlLst();
        }

        private void NewItemDtl() {
            if (string.IsNullOrEmpty(ItemId)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wItemName)));
                return;
            } else if (StockInventoryLst == null || StockInventoryLst.Count == 0 || (StockInventoryLst != null && !(StockInventoryLst.Where(q => q.wItemRid == Func.ConvertStringToInt64(ItemId))).Any())) {
                ShowMessage(DialogType.Caution, Lang.msg_ItemNotFoundInWarehouse);
                return;
            }

            ModelBase _param = new ModelBase() { bData = new StockMovementItemDtlView(), bActionType = ActionType.INSERT, bType = SelectedSalesType.Key, bFunctionCd = ViewModelCode.STOCKMOVEMENTITEMDTL };
            _param.bPageActionType = "StockMovementItemDetail";
            _param.bData = StockInventoryLst;
            _param.bRefNo = ItemId;
            _param.bRowID = CurrentRid;
            CreatePopup(typeof(StockMovementLotNoDtlView), "", _param, true, ActionType.INSERT, true, false);
            LoadData(CurrentRid);
            LoadDtlLstData(CurrentRid);
        }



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
        private void EditData(object pRecord) {
            if (string.IsNullOrEmpty(ItemId)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wItemName)));
                return;
            } else if (StockInventoryLst == null || StockInventoryLst.Count == 0 || (StockInventoryLst != null && !(StockInventoryLst.Where(q => q.wItemRid == Func.ConvertStringToInt64(ItemId))).Any())) {
                ShowMessage(DialogType.Caution, Lang.msg_ItemNotFoundInWarehouse);
                return;
            }

            GetStockMovementItemLstResult result = pRecord as GetStockMovementItemLstResult;
            ModelBase _param = new ModelBase() { bRowID = result.RowID, bData = StockInventoryLst, bRefNo = ItemId, bType = SelectedSalesType.Key, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.STOCKMOVEMENTITEMDTL };
            CreatePopup(typeof(StockMovementLotNoDtlView), "", _param, true, ActionType.UPDATE, true, false);
            LoadData(CurrentRid);
            LoadDtlLstData(CurrentRid);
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
            //Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord });
            DelItem(pRecord);
            LoadData(CurrentRid);
            LoadDtlLstData(CurrentRid);
        }
        #endregion

        #region CloseCommand
        public override bool Before_CloseCommand() {
            IsDirty = !CompareOriginalData();
            bool flag = base.Before_CloseCommand();
            if (!flag) {
                return flag;
            } else {
                return true;
            }
        }
        #endregion

        #region ProcessAction
        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            switch (pActionType) {
                case "DELETE":
                    DelItem(pParam.bData);
                    LoadData(CurrentRid);
                    LoadDtlLstData(CurrentRid);
                    break;
            }
        }
        #endregion
        private void LoadData(long pRowID) {
            try {
                /*
                GetStockMovementDtlRp _u = _repository.GetStockMovementDtl(new GetStockMovementDtlRt() {
                    pRowId = pRowID
                });
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetStockMovementDtlResult[] _lst = _u.wLst;
                        StockMovementDtlResultData = _lst.FirstOrDefault();

                        
                        CurrentRid = _lst.FirstOrDefault().RowID;
                        GetItemRp _itemRp = _repository.GetItem(new GetItemRt() { pRowID = StockMovementDtlResultData.wItemRid });
                        if (_itemRp.msg == "OK") {
                            if (_itemRp.wRecordCount > 0) {
                                SelectedCategory = _itemRp.wLst.FirstOrDefault().wCategoryRid.ToString();
                            }
                        }
                        SelectedItem = StockMovementDtlResultData.wItemRid.ToString();
                        SelectedStatus = StockMovementDtlResultData.wStatus.ToString();
                        if (IsInitState) {
                            SelectedSalesType = SalesTypeLst.Where(q => q.Key == StockMovementDtlResultData.wSalesType).FirstOrDefault();
                            _CurrentSalesType = SalesTypeLst.Where(q => q.Key == StockMovementDtlResultData.wSalesType).FirstOrDefault();
                        }

                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }*/

                GetStockMovementDtlLstResult _lst = (ActionInventoryStockMovementData.pDtlLst.Where(q => q.RowID == pRowID).FirstOrDefault());
                StockMovementDtlResultData = _lst.CastWithPropertyNames<GetStockMovementDtlResult>();
                CurrentRid = StockMovementDtlResultData.RowID;
                GetItemRp _itemRp = _repository.GetItem(new GetItemRt() { pRowID = StockMovementDtlResultData.wItemRid, bIp = LoginInfo.wCurrentIp });
                if (_itemRp.msg == "OK") {
                    if (_itemRp.wRecordCount > 0) {
                        SelectedCategoryId = _itemRp.wLst.FirstOrDefault().wCategoryRid.ToString();
                    }
                }
                ItemId = StockMovementDtlResultData.wItemRid.ToString();
                SelectedStatus = StockMovementDtlResultData.wStatus.ToString();

                UcAgentVM.wAgentCodeIn = StockMovementDtlResultData.wAgentCodeIn;

                if (IsInitState) {
                    SelectedSalesType = SalesTypeLst.Where(q => q.Key == StockMovementDtlResultData.wSalesType).FirstOrDefault();
                    _CurrentSalesType = SalesTypeLst.Where(q => q.Key == StockMovementDtlResultData.wSalesType).FirstOrDefault();

                    IsVisPickup = SelectedSalesType.Key == "PICKUP" ? Visibility.Visible : Visibility.Collapsed;
                    IsVisNormal = SelectedSalesType.Key == "NORMAL" ? Visibility.Visible : Visibility.Collapsed;

                    HideColumns = SelectedSalesType.Key == "PICKUP" ? "4" : "2,3";
                    if (ActionInventoryStockMovementData.pLst.Select(s => s.wMovementStatus).FirstOrDefault() != "OPEN") {
                        IsVisCtrl = Visibility.Collapsed;
                        IsEnableCtrl = false;
                        //HideColumns = SelectedSalesType.Key == "PICKUP" ? "2,3" : "2,3";
                        Set_CommandEnable(CommandLst.SaveCommand, false);
                    } else {
                        IsVisCtrl = Visibility.Visible;
                        IsEnableCtrl = true;
                    }
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
        }

        private void LoadDtlLstData(long pRowID) {
            this.IsBusy = true;
            //var list = this.LoadDtlLstData(pRowID, 1, int.MaxValue);

            var list = ActionInventoryStockMovementData.pItemLst.Where(q => q.wStockMovementDtlRid == pRowID && q.wStatus == 'A' && q.RecordState != "D");

            if (list?.Any() == true) {
                list.ToList().ForEach(fe => fe.wIsEnableEdit = (SelectedSalesType.Key == "PICKUP" ? true : false));
                list.ToList().ForEach(fe => fe.wIsEnableConfirmQty = (ActionInventoryStockMovementData.pLst.Select(s => s.wMovementStatus).FirstOrDefault() != "OPEN" ? true : false));

                StockMovementItemLstData = new ObservableCollection<GetStockMovementItemLstResult>(list);

                //  __UcPagerVM.RecordCount = StockMovementItemLstData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;

            } else {
                if (StockMovementItemLstData != null)
                    StockMovementItemLstData.Clear();

                // __UcPagerVM.RecordCount = 0;
            }

            LoadSummaryDtlLst();
            this.IsBusy = false;
        }

        private void RemoveAllLstData(long pRowID) {
            this.IsBusy = true;

            if (StockMovementItemLstData != null)
                StockMovementItemLstData.Clear();

            if (StockMovementItemLstSummaryData != null)
                StockMovementItemLstSummaryData.Clear();

            if (ActionInventoryStockMovementData.pItemLst != null) {
                foreach (GetStockMovementItemLstResult _rc in ActionInventoryStockMovementData.pItemLst.Where(q => q.wStockMovementDtlRid == pRowID).ToList()) {
                    _rc.RecordState = "D";
                }
            }
            this.IsBusy = false;
            /*
            var list = this.LoadDtlLstData(pRowID, 1, int.MaxValue);
            if (list?.Any() == true) {
                try {
                    SetStockMovementItemRt _setRt = new SetStockMovementItemRt();
                    GetStockMovementItemResult _rec = new GetStockMovementItemResult();
                    List<GetStockMovementItemResult> _lst = new List<GetStockMovementItemResult>();
                    ObservableCollection<GetStockMovementItemLstResult> _list = new ObservableCollection<GetStockMovementItemLstResult>(list);
                    foreach (GetStockMovementItemLstResult _result in _list) {
                        _result.wUpdBy = (long)LoginInfo.wUserRid;
                        _result.RecordState = "D";
                        _rec = Utils.CastWithPropertyNames<GetStockMovementItemResult>(_result);
                        _lst.Add(_rec);
                    }
                    _setRt.pLst = _lst.ToArray();
                    _setRt.bMainCompNo = LoginInfo.wCompMainNo;
                    SetStockMovementItemRp _setRp = _repository.SetStockMovementItem(_setRt);

                    if (!_setRp.msg.Equals("OK")) {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Stock Movement Item Details - Lst Delete", ParamIn.bActionType.ToString(), _setRp.msg));
                    } else {
                        ShowMessage(DialogType.Information, Lang.Msg_DelSuccess);
                    }
                } catch (Exception ex) {
                    ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Stock Movement Item Details - Lst Delete", ex.Message));
                }
            }*/
        }
        /*private GetStockMovementItemLstResult[] LoadDtlLstData(long pRowID, int pageNum, int pageSize) {
            try {
                GetStockMovementItemLstRt _rt = new GetStockMovementItemLstRt() {
                    pStockMovementDtlRid = pRowID,
                    pLang = LoginInfo.wUsrSysLang,
                    pStatus = 'A',
                    pPageNum = pageNum,
                    pPageSize = pageSize
                };

                GetStockMovementItemLstRp _u = _repository.GetStockMovementItemLst(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        _u.wLst.ToList().ForEach(fe => fe.wIsEnableEdit = (SelectedSalesType.Key == "PICKUP" ? true : false));
                        GetStockMovementItemLstResult[] _lst = _u.wLst;
                        return _lst;
                    } else {

                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
            return null;
        }*/

        /*private void LoadLstInfo(long pRowID) {
            IsBusy = true;
            txtDataLstInfo = "";
            try {
                GetStockMovementItemLstRt _rt = new GetStockMovementItemLstRt() {
                    pStockMovementDtlRid = pRowID,
                    pStatus = 'A',
                    pPageNum = 1,
                    pPageSize = 99999
                };
                GetStockMovementItemLstRp _u = _repository.GetStockMovementItemLst(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        decimal _ttAmtHKD = _u.wLst.Sum(x => x.wUnitCostHKD);
                        decimal _ttQty = _u.wLst.Sum(x => x.wUnitCostHKD);
                        txtDataLstInfo = string.Format("{0}: {1}, {2}: {3}", Lang.txtTotalQuantity,
                                                                            _ttQty.ToString(ConstantString.STR_AMT_FORMAT),
                                                                            Lang.wSumAmount,
                                                                            _ttAmtHKD.ToString(ConstantString.STR_AMT_FORMAT));
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }*/

        #region SaveCommand
        public override bool Before_SaveCommand() {
            //類別
            if (SelectedCategory == null) {
                if (!string.IsNullOrWhiteSpace(ItemCategoryName) && CategoryLst != null && CategoryLst.Count > 0) {
                    if (CategoryLst.Count(obj => obj.Title == ItemCategoryName) == 0) {
                        ItemCategoryName = string.Empty;
                        ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.txtCategory)));
                        return false;
                    } else {
                        SelectedCategory = CategoryLst.FirstOrDefault(dl => dl.Title == ItemCategoryName);
                    }
                } else if (!string.IsNullOrWhiteSpace(ItemCategoryName) && (CategoryLst == null || CategoryLst.Count == 0)) {
                    ItemCategoryName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.txtCategory)));
                    return false;
                }
            }
            //產品名稱
            if (SelectedItem == null) {
                if (!string.IsNullOrWhiteSpace(ItemName) && ItemLst != null && ItemLst.Count > 0) {
                    if (ItemLst.Count(obj => obj.Title == ItemName) == 0) {
                        ItemName = string.Empty;
                        ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wItemName)));
                        return false;
                    } else {
                        SelectedItem = ItemLst.FirstOrDefault(dl => dl.Title == ItemName);
                    }
                } else if (!string.IsNullOrWhiteSpace(ItemName) && (ItemLst == null || ItemLst.Count == 0)) {
                    ItemName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wItemName)));
                    return false;
                }
            }
            if (string.IsNullOrEmpty(ItemId)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wItemName)));
                return false;
            } else if (StockInventoryLst == null || StockInventoryLst.Count == 0 || (StockInventoryLst != null && !(StockInventoryLst.Where(q => q.wItemRid == Func.ConvertStringToInt64(ItemId))).Any())) {
                ShowMessage(DialogType.Caution, Lang.msg_ItemNotFoundInWarehouse);
                return false;
            } else if (SelectedSalesType.Key == "NORMAL" && (StockMovementItemLstData == null || StockMovementItemLstData.Count == 0)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtItemLotNo)));
                return false;
            }
            if (SelectedSalesType.Key == "PICKUP" && StockMovementItemLstSummaryData != null && StockMovementItemLstSummaryData.Count() > 0) {
                bool _IsInvalid = false;
                foreach (GetStockMovementItemLstResult _rc in StockMovementItemLstSummaryData.ToList()) {
                    if (_rc.wUnSettledQty < 0) {
                        _IsInvalid = true;
                        break;
                    }
                }
                if (_IsInvalid) {
                    ShowMessage(DialogType.Caution, Lang.txtInvalidQuantity);
                    return false;
                }

            }
            if (StockMovementItemLstSummaryData == null) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtItemLotNo)));
                return false;
            }
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            try {
                bool isNoError = SaveResults();
                if (isNoError) {
                    if (ParamIn.bActionType == ActionType.INSERT) {
                        ParamIn.bActionType = ActionType.UPDATE;
                        // IsVisEditMode = Visibility.Visible;
                        //    LoadData(CurrentRid);
                        // } else {                       
                    }

                    ParamOut = ParamIn;
                    ParamOut.bData = ActionInventoryStockMovementData;
                    ParamOut.bType = "SAVE";
                    Run_CloseCommand();
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Stock Movement Item Details", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }

        #region ListViewExportAllCommand
        public override void Run_ListViewExportAllCommand(object pListView) {
            this.IsBusy = true;
            //var list = this.LoadDtlLstData(CurrentRid, 1, int.MaxValue);
            var list = ActionInventoryStockMovementData.pItemLst.Where(q => q.wStockMovementDtlRid == CurrentRid && q.wStatus == 'A');
            if (list?.Any() == true) {
                ExportToExcel.ExportFromListView<GetStockMovementItemLstResult>(pListView as ListView, list);
            }
            base.Run_ListViewExportAllCommand(pListView);
            this.IsBusy = false;
        }
        #endregion

        private bool SaveResults() {
            try {
                //if ((base.UpdateUserRid ?? 0) == 0) {
                //    ShowMessage(DialogType.Error, string.Format("{0} {1}", "Stock Movement Item Details - Missing UpdateUserRid", ParamIn.bActionType.ToString()));
                //    return false;
                //}
                StockMovementDtlResultData.RowID = CurrentRid;
                StockMovementDtlResultData.wSalesType = SelectedSalesType.Key;
                StockMovementDtlResultData.wAgentCodeIn = UcAgentVM.wAgentCodeIn ?? "";
                StockMovementDtlResultData.wItemRid = Convert.ToInt64(ItemId);
                StockMovementDtlResultData.wStatus = Convert.ToChar(SelectedStatus);

                if (ParamIn.bActionType == ActionType.INSERT) {
                    StockMovementDtlResultData.wCrtBy = (long)LoginInfo.wUserRid;  //(long)base.UpdateUserRid;
                }
                StockMovementDtlResultData.wUpdBy = (long)LoginInfo.wUserRid;   //(long)base.UpdateUserRid;
                StockMovementDtlResultData.RecordState = Utils.ParseActionType(ParamIn.bActionType).ToString();
                GetStockMovementDtlResult[] _lst = new GetStockMovementDtlResult[1];
                _lst[0] = StockMovementDtlResultData;

                if (ParamIn.bActionType == ActionType.INSERT) {
                    long _lastRowID = 0;
                    if (ActionInventoryStockMovementData.pDtlLst != null) {
                        _lastRowID = ActionInventoryStockMovementData.pDtlLst.Where(q => q.TempRowID > 0).OrderByDescending(o => o.TempRowID).Select(s => s.TempRowID).FirstOrDefault();
                    }
                    StockMovementDtlResultData.RowID = _lastRowID + 1;

                    GetStockMovementDtlLstResult _newRec = new GetStockMovementDtlLstResult();

                    _newRec = StockMovementDtlResultData.CastWithPropertyNames<GetStockMovementDtlLstResult>();

                    if (SelectedSalesType.Key == "PICKUP") {
                        _newRec.wAgentCode_Display = UcAgentVM.wAgentCode_DisPlay;
                        _newRec.wAgentName = UcAgentVM.wAgentCName;
                    }
                    _newRec.RecordState = "I";
                    _newRec.wIsEnableDel = true;
                    _newRec.wItemName = ItemLst.Where(w => w.Key == _newRec.wItemRid.ToString()).Select(s => s.Title).FirstOrDefault() ?? "";
                    _newRec.TempRowID = _newRec.RowID;
                    _newRec.wCrtDt = System.DateTime.Now;
                    _newRec.wUpdDt = System.DateTime.Now;
                    _newRec.wStatus = 'A';

                    List<GetStockMovementDtlLstResult> _datalst = new List<GetStockMovementDtlLstResult>();
                    GetStockMovementDtlLstResult[] _list = ActionInventoryStockMovementData.pDtlLst;

                    // Clone source
                    if (_list != null) {
                        foreach (GetStockMovementDtlLstResult _rc in _list.ToList()) {
                            _datalst.Add(_rc);
                        }
                    }

                    _datalst.Add(_newRec);
                    ActionInventoryStockMovementData.pDtlLst = _datalst.ToArray();

                    // Item List
                    // Clone Items  source

                    List<GetStockMovementItemLstResult> _itemDatalst = new List<GetStockMovementItemLstResult>();
                    GetStockMovementItemLstResult[] _itemlist = ActionInventoryStockMovementData.pItemLst;
                    if (_itemlist != null) {
                        foreach (GetStockMovementItemLstResult _rc in _itemlist.ToList()) {
                            _itemDatalst.Add(_rc);
                        }
                    }

                    if (SelectedSalesType.Key == "PICKUP") {
                        List<GetStockInventoryLstResult> result = StockInventoryLst.Where(q => q.wItemRid == Func.ConvertStringToInt64(ItemId) && q.wAgentCodeIn == UcAgentVM.wAgentCodeIn && q.wQty > 0).ToList();

                        if (result.Count > 0) {
                            int _qty = 0;
                            foreach (GetStockMovementItemLstResult _rc in StockMovementItemLstSummaryData.Where(q => q.wQty > 0).ToList()) {
                                _qty = _rc.wQty;
                                foreach (GetStockInventoryLstResult _settle in result.Where(q => q.wLotNo == _rc.wLotNo).ToList()) {
                                    GetStockMovementItemLstResult _newItem = new GetStockMovementItemLstResult();
                                    _newItem.RecordState = "I";
                                    _newItem.RowID = StockMovementDtlResultData.RowID;
                                    _newItem.TempRowID = _newRec.RowID;
                                    _newItem.wStockMovementDtlRid = _newRec.RowID;
                                    _newItem.wLotNo = _settle.wLotNo;
                                    _newItem.wPurchaseRid = _settle.wPurchaseRid;
                                    _newItem.wUnitCostHKD = _rc.wUnitCostHKD;
                                    _newItem.wQty = (_qty <= _settle.wQty) ? _qty : _settle.wQty;
                                    _newItem.wCrtDt = System.DateTime.Now;
                                    _newItem.wUpdDt = System.DateTime.Now;
                                    _newItem.wStatus = 'A';
                                    _itemDatalst.Add(_newItem);

                                    if (_qty <= _settle.wQty) {
                                        break;
                                    } else {
                                        _qty = _qty - _settle.wQty;
                                    }
                                }
                            }

                        }

                        // Normal
                    } else {
                        foreach (GetStockMovementItemLstResult _rc in StockMovementItemLstData.Where(q => q.wQty > 0).ToList()) {
                            GetStockMovementItemLstResult _newItem = new GetStockMovementItemLstResult();
                            _newItem.RecordState = "I";
                            _newItem.RowID = StockMovementDtlResultData.RowID;
                            _newItem.TempRowID = _newRec.RowID;
                            _newItem.wStockMovementDtlRid = _newRec.RowID;
                            _newItem.wLotNo = _rc.wLotNo;
                            _newItem.wPurchaseRid = _rc.wPurchaseRid;
                            _newItem.wUnitCostHKD = _rc.wUnitCostHKD;
                            _newItem.wQty = _rc.wQty;
                            _newItem.wCrtDt = System.DateTime.Now;
                            _newItem.wUpdDt = System.DateTime.Now;
                            _newItem.wStatus = 'A';
                            _itemDatalst.Add(_newItem);
                        }
                    }

                    // Add New Item
                    ActionInventoryStockMovementData.pItemLst = _itemDatalst.ToArray();


                    // Edit Mode
                } else {
                    List<GetStockMovementDtlLstResult> _datalst = new List<GetStockMovementDtlLstResult>();
                    GetStockMovementDtlLstResult[] _list = ActionInventoryStockMovementData.pDtlLst;
                    foreach (GetStockMovementDtlLstResult _rc in _list.Where(q => q.RowID != CurrentRid).ToList()) {
                        _datalst.Add(_rc);
                    }
                    _datalst.Add(StockMovementDtlResultData.CastWithPropertyNames<GetStockMovementDtlLstResult>());
                    _datalst.Where(q => q.RowID == CurrentRid).ToList().ForEach(fe => fe.RecordState = "U");
                    _datalst.Where(q => q.RowID == CurrentRid).ToList().ForEach(fe => fe.wStatus = 'A');
                    _datalst.Where(q => q.RowID == CurrentRid).ToList().ForEach(fe => fe.wItemName = ItemLst.Where(w => w.Key == fe.wItemRid.ToString()).Select(s => s.Title).FirstOrDefault() ?? "");
                    ActionInventoryStockMovementData.pDtlLst = _datalst.ToArray();


                    List<GetStockMovementItemLstResult> _itemDatalst = new List<GetStockMovementItemLstResult>();
                    GetStockMovementItemLstResult[] _itemlist = ActionInventoryStockMovementData.pItemLst;
                    if (_itemlist != null) {
                        foreach (GetStockMovementItemLstResult _rc in _itemlist.ToList()) {
                            _itemDatalst.Add(_rc);
                        }
                    }

                    // Item List
                    // Remove All Last Records

                    foreach (GetStockMovementItemLstResult _rc in _itemDatalst.Where(q => q.wStockMovementDtlRid == CurrentRid).ToList()) {
                        _rc.RecordState = "D";
                    }

                    if (SelectedSalesType.Key == "PICKUP") {
                        List<GetStockInventoryLstResult> result = StockInventoryLst.Where(q => q.wItemRid == Func.ConvertStringToInt64(ItemId) && q.wAgentCodeIn == UcAgentVM.wAgentCodeIn && q.wQty > 0).ToList();

                        if (result.Count > 0) {
                            int _qty = 0;
                            foreach (GetStockMovementItemLstResult _rc in StockMovementItemLstSummaryData.Where(q => q.wQty > 0).ToList()) {
                                _qty = _rc.wQty;
                                foreach (GetStockInventoryLstResult _settle in result.Where(q => q.wLotNo == _rc.wLotNo).ToList()) {
                                    GetStockMovementItemLstResult _newItem = new GetStockMovementItemLstResult();
                                    _newItem.RecordState = "I";
                                    _newItem.RowID = CurrentRid;
                                    _newItem.wStockMovementDtlRid = CurrentRid;
                                    _newItem.TempRowID = CurrentRid;
                                    _newItem.wLotNo = _settle.wLotNo;
                                    _newItem.wPurchaseRid = _settle.wPurchaseRid;
                                    _newItem.wUnitCostHKD = _rc.wUnitCostHKD;
                                    _newItem.wQty = (_qty <= _settle.wQty) ? _qty : _settle.wQty;
                                    _newItem.wCrtDt = System.DateTime.Now;
                                    _newItem.wUpdDt = System.DateTime.Now;
                                    _newItem.wStatus = 'A';
                                    _itemDatalst.Add(_newItem);

                                    if (_qty <= _settle.wQty) {
                                        break;
                                    } else {
                                        _qty = _qty - _settle.wQty;
                                    }
                                }
                            }

                        }

                        // Normal
                    } else {
                        foreach (GetStockMovementItemLstResult _rc in StockMovementItemLstData.Where(q => q.wQty > 0).ToList()) {
                            GetStockMovementItemLstResult _newItem = new GetStockMovementItemLstResult();
                            _newItem.RecordState = "I";
                            _newItem.RowID = CurrentRid;
                            _newItem.TempRowID = CurrentRid;
                            _newItem.wStockMovementDtlRid = CurrentRid;
                            _newItem.wLotNo = _rc.wLotNo;
                            _newItem.wPurchaseRid = _rc.wPurchaseRid;
                            _newItem.wUnitCostHKD = _rc.wUnitCostHKD;
                            _newItem.wQty = _rc.wQty;
                            _newItem.wCrtDt = System.DateTime.Now;
                            _newItem.wUpdDt = System.DateTime.Now;
                            _newItem.wStatus = 'A';
                            _itemDatalst.Add(_newItem);
                        }
                    }

                    // Add New Item
                    ActionInventoryStockMovementData.pItemLst = _itemDatalst.ToArray();
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Stock Movement Details", ParamIn.bActionType.ToString(), ex.Message));
                return false;
            }
            return true;
        }
        #endregion

        #region Del Record
        private void DelItem(object pRecord) {
            try {
                GetStockMovementItemLstResult _result = pRecord as GetStockMovementItemLstResult;
                _result.wUpdBy = (long)base.UpdateUserRid;
                _result.RecordState = "D";

                SetStockMovementItemRt _setRt = new SetStockMovementItemRt();
                GetStockMovementItemResult[] _lst = new GetStockMovementItemResult[1];
                _lst[0] = Utils.CastWithPropertyNames<GetStockMovementItemResult>(_result);
                _setRt.pLst = _lst;
                _setRt.bMainCompNo = LoginInfo.wCompMainNo;
                _setRt.bIp = LoginInfo.wCurrentIp;
                SetStockMovementItemRp _setRp = _repository.SetStockMovementItem(_setRt);

                if (!_setRp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Stock Movement Item Details - Lst Delete", ParamIn.bActionType.ToString(), _setRp.msg));
                } else {
                    ShowMessage(DialogType.Information, Lang.Msg_DelSuccess);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Stock Movement Item Details - Lst Delete", ex.Message));
            }
        }
        #endregion

        #region UcPagerVM
        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    LoadDtlLstData(CurrentRid);
                    break;
            }
        }
        #endregion




        private void LoadStatus() {
            //IsBusy = true;
            try {
                ObservableCollection<Option> sList = new ObservableCollection<Option>();
                if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                    foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "COMMON_STATUS").ToList())
                        sList.Add(new Option { Title = result.wTitle, Key = result.wCode.ToString() });
                }
                StatusLst = sList;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                //IsBusy = false;
            }
        }

        private void LoadCategory() {
            IsBusy = true;
            try {
                ObservableCollection<Option> _lst = new ObservableCollection<Option>();
                GetItemCategoryLstRp _rp = _repository.GetItemCategoryLst(new GetItemCategoryLstRt() { pName = "", pStatus = ' ', pPageNum = 1, pPageSize = 999, bIp = LoginInfo.wCurrentIp });
                if (_rp != null && _rp.wLst.Count() > 0) {
                    foreach (GetItemCategoryLstResult result in _rp.wLst.Where(q => q.wStatus == 'A' || q.RowID == Convert.ToInt64(string.IsNullOrEmpty(SelectedCategoryId) ? "0" : SelectedCategoryId)).ToList())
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
                GetItemLstRp _rp = _repository.GetItemLst(new GetItemLstRt() { pName = "", pIsSerialItem = ' ', pStatus = ' ', pBarcode = "", pCategoryRid = Convert.ToInt64(SelectedCategoryId == "" ? "-1" : SelectedCategoryId), pPageNum = 1, pPageSize = 999999, bIp = LoginInfo.wCurrentIp });
                if (_rp != null && _rp.wLst.Count() > 0) {
                    /*foreach (GetItemLstResult result in _rp.wLst.Where(q => q.wStatus == 'A' || q.RowID == Convert.ToInt64(string.IsNullOrEmpty(SelectedItem) ? "0" : SelectedItem)).ToList())
                        if (StockInventoryLst != null && (StockInventoryLst.Where(q => q.wItemRid == result.RowID).Any() || result.RowID == Func.ConvertStringToInt64(SelectedItem))) {
                            _lst.Add(new Option { Title = (LoginInfo.wUsrSysLang == "zh-TW" ? result.wCName : result.wEName), Key = result.RowID.ToString() });
                        }*/
                    foreach (GetItemLstResult result in _rp.wLst.Where(q => q.wStatus == 'A' || q.RowID == Convert.ToInt64(string.IsNullOrEmpty(ItemId) ? "0" : ItemId)).ToList()) {
                        _lst.Add(new Option { Title = (LoginInfo.wUsrSysLang == "zh-TW" ? result.wCName : result.wEName), Key = result.RowID.ToString() });
                    }
                }
                ItemLst = _lst;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadStockInventory() {
            IsBusy = true;
            try {
                GetStockInventoryLstRp _rp = _repository.GetStockInventoryLst(new GetStockInventoryLstRt() { pWarehouseRid = _CurrentWarehouseRid, pItemRid = 0, pCategoryRid = 0, pAgentCodeIn = "", pLang = "zh-TW", pStatus = ' ', pLotNo = "", pPageNum = 1, pPageSize = int.MaxValue, bIp = LoginInfo.wCurrentIp });
                if (_rp != null && _rp.wLst.Count() > 0) {
                    StockInventoryLst = _rp.wLst.ToList();
                } else {
                    StockInventoryLst = new List<GetStockInventoryLstResult>();
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void SearchBarcode() {
            IsBusy = true;
            try {
                if (!string.IsNullOrEmpty(InputBarcode)) {
                    GetItemByKeyRp _rp = _repository.GetItemByKey(new GetItemByKeyRt() { pBarcode = InputBarcode, pSerialNum = "", bIp = LoginInfo.wCurrentIp });
                    if (_rp != null && _rp.wLst.Count() > 0 && StockInventoryLst.Where(s => s.wItemRid == _rp.wLst.Select(x => x.RowID).FirstOrDefault()).Any()) {
                        SelectedCategoryId = _rp.wLst.Select(s => s.wCategoryRid).FirstOrDefault().ToString();
                        ItemId = _rp.wLst.Select(s => s.RowID).FirstOrDefault().ToString();
                    } else if (_rp != null && _rp.wLst.Count() == 0) {
                        ShowMessage(DialogType.Information, Lang.wBarcode + " - " + Lang.global_msgInfoNotFound);
                    }
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }
        private void SearchSerialNo() {
            IsBusy = true;
            try {
                if (!string.IsNullOrEmpty(InputSerialNo)) {
                    GetItemByKeyRp _rp = _repository.GetItemByKey(new GetItemByKeyRt() { pBarcode = "", pSerialNum = InputSerialNo, bIp = LoginInfo.wCurrentIp });
                    if (_rp != null && _rp.wLst.Count() > 0 && StockInventoryLst.Where(s => s.wItemRid == _rp.wLst.Select(x => x.RowID).FirstOrDefault()).Any()) {
                        SelectedCategoryId = _rp.wLst.Select(s => s.wCategoryRid).FirstOrDefault().ToString();
                        ItemId = _rp.wLst.Select(s => s.RowID).FirstOrDefault().ToString();
                    } else if (_rp != null && _rp.wLst.Count() == 0) {
                        ShowMessage(DialogType.Information, Lang.wSerialNo + " - " + Lang.global_msgInfoNotFound);
                    }
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void SetChangeSalesType() {
            if (!IsInitState && _CurrentSalesType != null && SelectedSalesType != null && _CurrentSalesType.Key != SelectedSalesType.Key) {
                _CurrentSalesType = SelectedSalesType;
                RemoveAllLstData(CurrentRid);
                //LoadData(CurrentRid);
                //LoadDtlLstData(CurrentRid);

                SelectedCategoryId = "";
                ItemId = "";
                IsEnable_CatergoryLst = true;
                IsEnable_ItemLst = true;
                if (SelectedSalesType.Key == "PICKUP") {
                    IsVisPickup = Visibility.Visible;
                    IsVisNormal = Visibility.Collapsed;
                    HideColumns = "4";
                } else {
                    IsVisPickup = Visibility.Collapsed;
                    IsVisNormal = Visibility.Visible;
                    HideColumns = "2,3";
                }
            }
        }

        private void LoadSummaryDtlLst() {
            IsBusy = true;
            try {

                if (StockMovementItemLstSummaryData != null) {
                    StockMovementItemLstSummaryData.CollectionChanged -= StockMovementItemLstSummaryDataCollectionChanged;
                }
                StockMovementItemLstSummaryData = new ObservableCollection<GetStockMovementItemLstResult>();
                StockMovementItemLstSummaryData.CollectionChanged += StockMovementItemLstSummaryDataCollectionChanged;

                if (SelectedSalesType.Key == "PICKUP") {
                    List<GetStockInventoryLstResult> result = StockInventoryLst.Where(q => q.wItemRid == Func.ConvertStringToInt64(ItemId) && q.wAgentCodeIn == UcAgentVM.wAgentCodeIn).ToList();
                    // Try to Merge Data List
                    if (result.Count > 0) {

                        var _grpList = result.GroupBy(g => new { g.wLotNo })
                                                .Select(cl => new {
                                                    wLotNo = cl.First().wLotNo,
                                                    wPurchaseRid = cl.First().wPurchaseRid,
                                                    wQty = cl.Sum(c => c.wQty)
                                                }).ToList();

                        foreach (var _rc in _grpList) {
                            GetPurchaseDtlLstByItemRp _PurchaseDtlLstByItemRp = _repository.GetPurchaseDtlLstByItem(new GetPurchaseDtlLstByItemRt() {
                                pWarehouseRid = 0,
                                pPurchaseRid = _rc.wPurchaseRid,
                                pItemRid = Func.ConvertStringToInt64(ItemId),
                                pLang = "zh-TW",
                                pPageNum = 1,
                                pPageSize = int.MaxValue,
                                bIp = LoginInfo.wCurrentIp
                            });
                            decimal _sUnitCost = 0;
                            if (_PurchaseDtlLstByItemRp != null && _PurchaseDtlLstByItemRp.wLst.Count() > 0) {
                                _sUnitCost = _PurchaseDtlLstByItemRp.wLst.Select(s => s.wUnitCost * s.wCurrRate).FirstOrDefault();
                            }
                            GetStockMovementItemLstResult _rec = new GetStockMovementItemLstResult() { wIsEnableConfirmQty = IsEnableCtrl, wLotNo = _rc.wLotNo, wPurchaseRid = _rc.wPurchaseRid, wUnitCostHKD = _sUnitCost, wUnSettledQty = _rc.wQty, wOrgQty = _rc.wQty };

                            bool _isAdd = true;

                            if (!IsInitState && _rec.wUnSettledQty == 0 && StockMovementItemLstData == null || (StockMovementItemLstData != null && StockMovementItemLstData.Count > 0 && !StockMovementItemLstData.Where(q => q.wLotNo == _rc.wLotNo).Any())) {
                                _isAdd = false;
                            }

                            if (_isAdd) {
                                StockMovementItemLstSummaryData.Add(_rec);
                            }
                        }
                        if (IsInitState) {
                            if (StockMovementItemLstData != null && StockMovementItemLstData.Count > 0) {
                                var _grpPickupList = StockMovementItemLstData.GroupBy(g => new { g.wLotNo })
                                                    .Select(cl => new {
                                                        wLotNo = cl.First().wLotNo,
                                                        wPurchaseRid = cl.First().wPurchaseRid,
                                                        wQty = cl.Sum(c => c.wQty)
                                                    }).ToList();
                                foreach (var _rc in _grpPickupList) {
                                    StockMovementItemLstSummaryData.Where(q => q.wLotNo == _rc.wLotNo).ToList().ForEach(fe => fe.wQty = _rc.wQty);
                                    StockMovementItemLstSummaryData.Where(q => q.wLotNo == _rc.wLotNo).ToList().ForEach(fe => fe.wConfirmQty = _rc.wQty);
                                    if (ActionInventoryStockMovementData.pLst.Select(s => s.wMovementStatus).FirstOrDefault() == "OPEN") {
                                        StockMovementItemLstSummaryData.Where(q => q.wLotNo == _rc.wLotNo).ToList().ForEach(fe => fe.wUnSettledQty = fe.wOrgQty - _rc.wQty);
                                    }
                                }
                            }
                        }
                    }

                } else {

                    if (!IsInitState) {
                        StockMovementItemLstData = new ObservableCollection<GetStockMovementItemLstResult>();

                        List<GetStockMovementItemResult> _newlst = new List<GetStockMovementItemResult>();
                        GetStockMovementItemResult _newRec = new GetStockMovementItemResult();
                        GetStockSalesItemLstByItemRp _StockSalesItemLstByItemRp = _repository.GetStockSalesItemLstByItem(new GetStockSalesItemLstByItemRt() {
                            pWarehouseRid = StockInventoryLst.Select(s => s.wWarehouseRid).FirstOrDefault(),
                            pItemRid = Func.ConvertStringToInt64(ItemId),
                            pAgentCodeIn = "",
                            pQty = inputQty,
                            bIp = LoginInfo.wCurrentIp
                        });

                        foreach (GetStockSalesItemLstByItemResult _rc in _StockSalesItemLstByItemRp.wLst.ToList()) {
                            decimal _unitCost = 0;
                            GetPurchaseDtlLstByItemRp _PurchaseDtlLstByItemRp = _repository.GetPurchaseDtlLstByItem(new GetPurchaseDtlLstByItemRt() {
                                pWarehouseRid = 0,
                                pPurchaseRid = _rc.wPurchaseRid,
                                pItemRid = Func.ConvertStringToInt64(ItemId),
                                pLang = "zh-TW",
                                pPageNum = 1,
                                pPageSize = int.MaxValue,
                                bIp = LoginInfo.wCurrentIp
                            });
                            if (_PurchaseDtlLstByItemRp != null && _PurchaseDtlLstByItemRp.wLst.Count() > 0) {
                                _unitCost = _PurchaseDtlLstByItemRp.wLst.Select(s => s.wUnitCost * s.wCurrRate).FirstOrDefault();
                            }

                            GetStockMovementItemLstResult _rec = new GetStockMovementItemLstResult() { wLotNo = _rc.wLotNo, wBatchNo = _rc.wBatchNo, wPurchaseRid = _rc.wPurchaseRid, wUnitCostHKD = _unitCost, wQty = _rc.wQty, wOrgQty = _rc.wQty };


                            StockMovementItemLstData.Add(_rec);
                        }
                    }

                    if (StockMovementItemLstData != null && StockMovementItemLstData.Count() > 0) {
                        var _grpList = StockMovementItemLstData.GroupBy(g => new { g.wLotNo })
                                                 .Select(cl => new {
                                                     wLotNo = cl.First().wLotNo,
                                                     wUnitCostHKD = cl.First().wUnitCostHKD,
                                                     wPurchaseRid = cl.First().wPurchaseRid,
                                                     wQty = cl.Sum(c => c.wQty)
                                                 }).ToList();

                        foreach (var _rc in _grpList) {
                            GetStockMovementItemLstResult _rec = new GetStockMovementItemLstResult() { wLotNo = (SelectedSalesType.Key == "NORMAL" ? _rc.wLotNo : _rc.wLotNo.Substring(7)), wPurchaseRid = _rc.wPurchaseRid, wUnitCostHKD = _rc.wUnitCostHKD, wQty = _rc.wQty, wOrgQty = _rc.wQty };
                            StockMovementItemLstSummaryData.Add(_rec);
                        }
                    }

                }

                if (SelectedSalesType.Key == "NORMAL" && StockMovementItemLstData != null && StockMovementItemLstData.Sum(q => q.wQty) < inputQty) {
                    if (StockMovementItemLstData != null)
                        StockMovementItemLstData.Clear();

                    if (StockMovementItemLstSummaryData != null)
                        StockMovementItemLstSummaryData.Clear();

                    ShowMessage(DialogType.Information, Lang.txtNotEnoughInStock);
                } else if (!IsInitState && StockMovementItemLstSummaryData.Count() == 0) {
                    ShowMessage(DialogType.Information, Lang.msg_ItemNotFoundInWarehouse);
                }
                if (SelectedSalesType.Key == "NORMAL") {
                    StockMovementDtlResultData.wItemQty = StockMovementItemLstSummaryData.Sum(s => s.wQty);
                    StockMovementDtlResultData.wTotalCostHKD = StockMovementItemLstSummaryData.Sum(s => s.wUnitCostHKD * s.wQty);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void StockMovementItemLstSummaryDataCollectionChanged(object sender, NotifyCollectionChangedEventArgs e) {
            if (e.OldItems != null)
                foreach (var oldItem in e.OldItems)
                    ((GetStockMovementItemLstResult)oldItem).PropertyChanged -= StockMovementItemLstSummaryData_PropertyChanged;

            if (e.NewItems != null)
                foreach (var newItem in e.NewItems)
                    ((GetStockMovementItemLstResult)newItem).PropertyChanged += StockMovementItemLstSummaryData_PropertyChanged;

        }
        private void StockMovementItemLstSummaryData_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wConfirmQty":
                    if (!_isUpdateGrid && !IsInitState) {
                        _isUpdateGrid = true;
                        GetStockMovementItemLstResult _rec = (GetStockMovementItemLstResult)sender;
                        if (_rec.wConfirmQty != _rec.wQty && _rec.wConfirmQty <= _rec.wOrgQty) {
                            // update Header
                            //Total Cost Amount
                            _rec.wQty = _rec.wConfirmQty;

                            StockMovementItemLstSummaryData.ToList().ForEach(fe => fe.wQty = fe.wConfirmQty);
                            StockMovementItemLstSummaryData.ToList().ForEach(fe => fe.wUnSettledQty = fe.wOrgQty - fe.wQty);

                            StockMovementDtlResultData.wItemQty = StockMovementItemLstSummaryData.Sum(s => s.wQty);
                            StockMovementDtlResultData.wTotalCostHKD = StockMovementItemLstSummaryData.Sum(s => s.wUnitCostHKD * s.wQty);
                        }


                        _isUpdateGrid = false;
                    }
                    break;

                default:
                    break;
            }

        }

        #region Set/Compare Original Data
        private void SetOrignalData() {
            _originalSelectedSalesType = SelectedSalesType?.Key;
            _originalUcAgentCodeIn = UcAgentVM?.wAgentCodeIn;
            _originalSelectedCategory = SelectedCategoryId;
            _originalSelectedItem = ItemId;
            _originalinputQty = inputQty;
        }

        private bool CompareOriginalData() {
            if (_originalSelectedSalesType != SelectedSalesType?.Key)
                return false;
            if (_originalUcAgentCodeIn != UcAgentVM?.wAgentCodeIn)
                return false;
            if (_originalSelectedCategory != SelectedCategoryId)
                return false;
            if (_originalSelectedItem != ItemId)
                return false;
            if (_originalinputQty != inputQty)
                return false;
            return true;
        }
        #endregion
    }
}
