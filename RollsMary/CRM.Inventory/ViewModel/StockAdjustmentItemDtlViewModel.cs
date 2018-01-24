using CRM.Inventory.InventoryService;
using CRM.Inventory.Service;
using CRM.Inventory.View;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Collections.Specialized;
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace CRM.Inventory.ViewModel {

    /// <summary>
    /// CRM > 庫存 > 貨存調整管理 > 貨存調整記錄 > 貨存調整產品記錄
    /// </summary>
    public class StockAdjustmentItemDtlViewModel : ViewModelBase {

        #region Clean up
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            //if (__UcPagerVM != null) {
            //    __UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
            //    __UcPagerVM.Cleanup();
            //}
            if (__StockAdjustmentItemLstData != null) {
                __StockAdjustmentItemLstData.CollectionChanged -= StockAdjustmentItemLstDataCollectionChanged;
            }

            base.Cleanup();

            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<StockAdjustmentItemDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region private properties
        private IInventoryRepository _repository;
        private bool _isUpdateGrid = false;
        #endregion private properties
        public StockAdjustmentItemDtlViewModel(IInventoryRepository pRepository) {
            _repository = pRepository;
        }
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.STOCKADJUSTMENTITEMDTL;
            ModuleTitle = "STOCKADJUSTMENTITEMDTL";
            TitleName = Lang.typeSTOCKADJUSTMENTITEMDTL_Core;
            base.Set_ViewModel();
        }

        //private UcPagerViewModel __UcPagerVM;
        //public UcPagerViewModel UcPagerVM {
        //    get {
        //        if (__UcPagerVM == null) {
        //            __UcPagerVM = new UcPagerViewModel();
        //            //__UcPagerVM.PageSize = 999;
        //            __UcPagerVM.PageNum = 1;
        //            __UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
        //        }
        //        return __UcPagerVM;
        //    }
        //}


        private string _ItemId;
        public string ItemId {
            get { return this._ItemId; }
            set {
                Set(() => ItemId, ref _ItemId, value);
                LoadLotNo();
                RaisePropertyChanged("ItemLst");
            }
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
            set { Set(() => CategoryLst, ref __CategoryLst, value); }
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

        private string _SelectedLotNo;
        public string SelectedLotNo {
            get { return this._SelectedLotNo; }
            set {
                Set(() => SelectedLotNo, ref _SelectedLotNo, value);
                RaisePropertyChanged("SelectedLotNo");
            }
        }

        private ObservableCollection<Option> __LotNoLst;
        public ObservableCollection<Option> LotNoLst {
            get { return this.__LotNoLst; }
            set {
                Set(() => LotNoLst, ref __LotNoLst, value);
                RaisePropertyChanged("LotNoLst");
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

        private string _txtDataLstInfo;
        public string txtDataLstInfo {
            get { return this._txtDataLstInfo; }
            set {
                Set(() => txtDataLstInfo, ref _txtDataLstInfo, value);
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
        #endregion

        private bool __IsEnable_SearchItem;
        public bool IsEnable_SearchItem {
            get { return __IsEnable_SearchItem; }
            set {
                Set(() => IsEnable_SearchItem, ref __IsEnable_SearchItem, value);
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

        private bool __IsEnable_Details;
        public bool IsEnable_Details {
            get { return __IsEnable_Details; }
            set {
                Set(() => IsEnable_Details, ref __IsEnable_Details, value);
            }
        }


        private Visibility __IsVisEditMode;
        public Visibility IsVisEditMode {
            get { return __IsVisEditMode; }
            set {
                Set(() => IsVisEditMode, ref __IsVisEditMode, value);
            }
        }

        private Visibility __IsVisAddButton;
        public Visibility IsVisAddButton {
            get { return __IsVisAddButton; }
            set {
                Set(() => IsVisAddButton, ref __IsVisAddButton, value);
            }
        }

        private Visibility __IsVisCtrl;
        public Visibility IsVisCtrl {
            get { return __IsVisCtrl; }
            set {
                Set(() => IsVisCtrl, ref __IsVisCtrl, value);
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

        private ActionInventoryStockAdjustmentRt __ActionInventoryStockAdjustmentDtlData;
        public ActionInventoryStockAdjustmentRt ActionInventoryStockAdjustmentDtlData {
            get {
                /*if (__ActionInventoryStockAdjustmentDtlData == null) {
                    __ActionInventoryStockAdjustmentDtlData = new ActionInventoryStockAdjustmentRt();
                }*/
                return __ActionInventoryStockAdjustmentDtlData;
            }
            set {
                Set(() => ActionInventoryStockAdjustmentDtlData, ref __ActionInventoryStockAdjustmentDtlData, value);
                RaisePropertyChanged("ActionInventoryStockAdjustmentRt");
            }
        }

        private GetStockAdjustmentDtlResult __StockAdjustmentDtlResultData;
        public GetStockAdjustmentDtlResult StockAdjustmentDtlResultData {
            get { return __StockAdjustmentDtlResultData; }
            set {
                Set(() => StockAdjustmentDtlResultData, ref __StockAdjustmentDtlResultData, value);
                RaisePropertyChanged("GetStockAdjustmentDtlResultData");
            }
        }

        private GetStockAdjustmentItemResult __StockAdjustmentItemResultData;
        public GetStockAdjustmentItemResult StockAdjustmentItemResultData {
            get { return __StockAdjustmentItemResultData; }
            set {
                Set(() => StockAdjustmentItemResultData, ref __StockAdjustmentItemResultData, value);
                RaisePropertyChanged("GetStockAdjustmentItemResultData");
            }
        }

        private ObservableCollection<GetStockAdjustmentItemLstResult> __StockAdjustmentItemLstData;
        public ObservableCollection<GetStockAdjustmentItemLstResult> StockAdjustmentItemLstData {
            get { return __StockAdjustmentItemLstData; }
            set {
                Set(() => StockAdjustmentItemLstData, ref __StockAdjustmentItemLstData, value);
                if (StockAdjustmentItemLstData != null && StockAdjustmentItemLstData.Count > 0) {
                    IsEnable_SearchItem = false;
                    IsEnable_CatergoryLst = false;
                    IsEnable_ItemLst = false;
                } else {
                    IsEnable_SearchItem = true;
                    IsEnable_CatergoryLst = true;
                    IsEnable_ItemLst = true;
                }
                RaisePropertyChanged("StockAdjustmentItemLstData");
                if (__StockAdjustmentItemLstData != null) {
                    __StockAdjustmentItemLstData.CollectionChanged += StockAdjustmentItemLstDataCollectionChanged;
                }
            }
        }

        private ObservableCollection<GetItemLstResult> __ItemLstData;
        public ObservableCollection<GetItemLstResult> ItemLstData {
            get { return __ItemLstData; }
            set { Set(() => ItemLstData, ref __ItemLstData, value); }
        }


        private GetStockAdjustmentResult __StockAdjustmentResultData;
        public GetStockAdjustmentResult StockAdjustmentResultData {
            get { return __StockAdjustmentResultData; }
            set {
                Set(() => StockAdjustmentResultData, ref __StockAdjustmentResultData, value);
                RaisePropertyChanged("StockAdjustmentResultData");
            }
        }

        private List<GetStockInventoryLstResult> __StockInventoryLstResultData;
        public List<GetStockInventoryLstResult> StockInventoryLstResultData {
            get { return __StockInventoryLstResultData; }
            set {
                Set(() => StockInventoryLstResultData, ref __StockInventoryLstResultData, value);
                RaisePropertyChanged("StockInventoryLstResultData");
            }
        }

        private string _itemCategoryName;
        public string ItemCategoryName {
            get { return _itemCategoryName; }
            set { Set(() => ItemCategoryName, ref _itemCategoryName, value); }
        }
        private Option _selectedCategory;
        public Option SelectedCategory {
            get { return this._selectedCategory; }
            set {
                Set(() => SelectedCategory, ref _selectedCategory, value);
                SelectedCategoryId = value != null ? value.Key : "";
            }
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

            IsEnable_CatergoryLst = true;
            IsEnable_ItemLst = true;
            IsEnable_Details = true;
            IsVisAddButton = Visibility.Visible;
            IsVisCtrl = Visibility.Visible;

            if (ParamIn.bData != null) {
                if (ParamIn.bData is ActionInventoryStockAdjustmentRt) {

                    ActionInventoryStockAdjustmentDtlData = new ActionInventoryStockAdjustmentRt() { bIp = LoginInfo.wCurrentIp };

                    var _plst = (((ActionInventoryStockAdjustmentRt)ParamIn.bData).pLst.Select(s => Utils.CloneObject(s)).ToArray());
                    List<GetStockAdjustmentResult> _pList = new List<GetStockAdjustmentResult>();
                    foreach (GetStockAdjustmentResult _rc in _plst.ToList()) {
                        _pList.Add((GetStockAdjustmentResult)Utils.CloneObject(_rc));
                    }
                    ActionInventoryStockAdjustmentDtlData.pLst = _pList.ToArray();

                    if (((ActionInventoryStockAdjustmentRt)ParamIn.bData).pDtlLst != null) {
                        var _pDtllst = (((ActionInventoryStockAdjustmentRt)ParamIn.bData).pDtlLst.Select(s => Utils.CloneObject(s)).ToArray());
                        List<GetStockAdjustmentDtlLstResult> _pDtlList = new List<GetStockAdjustmentDtlLstResult>();
                        foreach (GetStockAdjustmentDtlLstResult _rc in _pDtllst.ToList()) {
                            _pDtlList.Add((GetStockAdjustmentDtlLstResult)Utils.CloneObject(_rc));
                        }
                        ActionInventoryStockAdjustmentDtlData.pDtlLst = _pDtlList.ToArray();
                    }

                    if (((ActionInventoryStockAdjustmentRt)ParamIn.bData).pItemLst != null) {
                        var _pItemlst = (((ActionInventoryStockAdjustmentRt)ParamIn.bData).pItemLst.Select(s => Utils.CloneObject(s)).ToArray());
                        List<GetStockAdjustmentItemLstResult> _pItemList = new List<GetStockAdjustmentItemLstResult>();
                        foreach (GetStockAdjustmentItemLstResult _rc in _pItemlst.ToList()) {
                            _pItemList.Add((GetStockAdjustmentItemLstResult)Utils.CloneObject(_rc));
                        }
                        ActionInventoryStockAdjustmentDtlData.pItemLst = _pItemList.ToArray();
                    }

                    ActionInventoryStockAdjustmentDtlData.pIsUnitTest = (((ActionInventoryStockAdjustmentRt)ParamIn.bData).pIsUnitTest);

                    /*
                    List<GetStockAdjustmentResult> _pLst = new List<GetStockAdjustmentResult>();

                    _pLst =((GetStockAdjustmentResult)Utils.CloneObject(_data.pLst.ToList());
                    ActionInventoryStockAdjustmentDtlData.pLst = _pLst.ToArray();
                    */
                    /*
                    var _pDtlLst = Utils.CloneObject(((ActionInventoryStockAdjustmentRt)ParamIn.bData).pDtlLst);
                    ActionInventoryStockAdjustmentDtlData.pDtlLst = Utils.CastWithPropertyNames<GetStockAdjustmentDtlLstResult[]>(_pDtlLst);

                    var _pItemLst = Utils.CloneObject(((ActionInventoryStockAdjustmentRt)ParamIn.bData).pDtlLst);
                    ActionInventoryStockAdjustmentDtlData.pItemLst = Utils.CastWithPropertyNames<GetStockAdjustmentItemLstResult[]>(_pItemLst);

                    ActionInventoryStockAdjustmentDtlData.pIsUnitTest = ((ActionInventoryStockAdjustmentRt)ParamIn.bData).pIsUnitTest;
                    */
                    if (ActionInventoryStockAdjustmentDtlData.pLst != null) {
                        StockAdjustmentResultData = ActionInventoryStockAdjustmentDtlData.pLst.FirstOrDefault();
                        if ((StockAdjustmentResultData.wAdjustmentStatus == "COMPLETE") || (StockAdjustmentResultData.wAdjustmentStatus == "CANCEL")) {
                            IsEnable_Details = false;
                            IsVisAddButton = Visibility.Collapsed;
                            Set_CommandEnable(CommandLst.SaveCommand, false);
                            IsVisCtrl = Visibility.Collapsed;
                        }
                    }
                } else if (ParamIn.bData is GetStockAdjustmentResult) {
                    StockAdjustmentResultData = (GetStockAdjustmentResult)ParamIn.bData;

                    if ((StockAdjustmentResultData.wAdjustmentStatus == "COMPLETE") || (StockAdjustmentResultData.wAdjustmentStatus == "CANCEL")) {
                        IsEnable_Details = false;
                        IsVisAddButton = Visibility.Collapsed;
                        Set_CommandEnable(CommandLst.SaveCommand, false);
                        IsVisCtrl = Visibility.Collapsed;
                    }
                }
            }

            txtDataLstInfo = "";
            SelectedCategoryId = "";
            LoadCategory();
            LoadStockInventoryLst();
            IsVisEditMode = Visibility.Visible;

            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                if (ParamIn.bRowID > 0) {
                    LoadData(ParamIn.bRowID);
                    LoadDtlLstData(ParamIn.bRowID);
                    CurrentRid = ParamIn.bRowID;
                    //IsVisEditMode = Visibility.Visible;
                    if (StockAdjustmentResultData?.wAdjustmentStatus == "COMPLETE")
                        Set_CommandEnable(CommandLst.DelCommand, false);
                } else {
                    StockAdjustmentDtlResultData.wStatus = 'A';
                }
            } else {
                StockAdjustmentDtlResultData = new GetStockAdjustmentDtlResult {
                    wItemRid = 0,
                    wTotalCostHKD = 0,
                    wItemQty = 0,
                    wStatus = 'A'
                };
                StockAdjustmentDtlResultData.wStockAdjustmentRid = ParamIn.bRowID;
                StockAdjustmentDtlResultData.wStatus = 'A';
                SelectedStatus = "A";
            }
            if (CategoryLst != null && CategoryLst.Count > 0 && !string.IsNullOrEmpty(SelectedCategoryId)) {
                SelectedCategory = CategoryLst.FirstOrDefault(obj => obj.Key == SelectedCategoryId);
            }
            if (ItemLst != null && ItemLst.Count > 0 && !string.IsNullOrEmpty(ItemId))
                SelectedItem = ItemLst.FirstOrDefault(obj => obj.Key == ItemId);
            LoadStatus();
            this.ItemCategoryProvider.LoadData();
            IsInitState = false;
            base.Preload();
        }

        private void NewItemDtl() {

            if (string.IsNullOrEmpty(ItemId)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wItemName)));
                return;
            } else if (string.IsNullOrEmpty(SelectedLotNo)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtLotNoAndBatchNo)));
                return;
            } else if (StockAdjustmentItemLstData != null && StockAdjustmentItemLstData.Count > 0 && StockAdjustmentItemLstData.Where(q => q.wPurchaseRid == Func.ConvertStringToInt64(SelectedLotNo)).Any()) {
                ShowMessage(DialogType.Caution, string.Concat(Lang.global_msgCannotInputDuplicate, " - ", Lang.txtLotNoAndBatchNo));
                return;
            }

            long _lastRowID = 0;
            decimal _sUnitCost = 0;
            string _sLotNo = "";
            string _sBatchNo = "";

            if (StockAdjustmentItemLstData != null) {
                _lastRowID = StockAdjustmentItemLstData.Where(q => q.TempRowID > 0).OrderByDescending(o => o.TempRowID).Select(s => s.TempRowID).FirstOrDefault();
            } else {
                StockAdjustmentItemLstData = new ObservableCollection<GetStockAdjustmentItemLstResult>();
            }
            /*
            GetPurchaseDtlLstByItemRp _PurchaseDtlLstByItemRp = _repository.GetPurchaseDtlLstByItem(new GetPurchaseDtlLstByItemRt() {
                pWarehouseRid = ActionInventoryStockAdjustmentDtlData.pLst.Select(s => s.wWarehouseRid).FirstOrDefault(),
                pPurchaseRid = Func.ConvertStringToInt64(SelectedLotNo),
                pItemRid = Func.ConvertStringToInt64(SelectedItem),
                pLang = "zh-TW",
                pPageNum = 1,
                pPageSize = int.MaxValue
            });*/

            GetPurchaseDtlLstRp _PurchaseDtlLstRp = _repository.GetPurchaseDtlLst(new GetPurchaseDtlLstRt() {
                pPurchaseRid = Func.ConvertStringToInt64(SelectedLotNo),
                pStatus = 'A',
                pLang = "zh-TW",
                pPageNum = 1,
                pPageSize = int.MaxValue,
                bIp = LoginInfo.wCurrentIp
            });

            if (_PurchaseDtlLstRp != null && _PurchaseDtlLstRp.wLst.Count() > 0) {
                GetPurchaseDtlLstResult _rc = new GetPurchaseDtlLstResult();
                _rc = _PurchaseDtlLstRp.wLst.Where(x => x.wItemRid == Func.ConvertStringToInt64(ItemId)).FirstOrDefault();
                if (_rc != null) {
                    _sUnitCost = _rc.wUnitCost * _rc.wCurrRate;
                    _sLotNo = _rc.wLotNo.Substring(7);
                    _sBatchNo = _rc.wBatchNo;
                }
            }

            GetStockAdjustmentItemLstResult _newItem = new GetStockAdjustmentItemLstResult();
            _newItem.wIsEnableConfirmQty = true;
            _newItem.RecordState = "I";
            _newItem.RowID = _lastRowID + 1;
            _newItem.TempRowID = _lastRowID + 1;
            _newItem.wStockAdjustmentDtlRid = CurrentRid;
            _newItem.wPurchaseRid = Func.ConvertStringToInt64(SelectedLotNo);
            _newItem.wLotNo = _sLotNo;
            _newItem.wBatchNo = _sBatchNo;
            _newItem.wUnitCostHKD = _sUnitCost;
            _newItem.wConfirmQty = 0;
            _newItem.wQty = 0;
            _newItem.wOrgQty = StockInventoryLstResultData.Where(q => q.wItemRid == Func.ConvertStringToInt64(ItemId)).Select(s => s.wQty - s.wOnHoldQty).FirstOrDefault();
            _newItem.wCrtDt = System.DateTime.Now;
            _newItem.wUpdDt = System.DateTime.Now;
            _newItem.wStatus = 'A';
            StockAdjustmentItemLstData.Add(_newItem);

            IsEnable_SearchItem = false;
            IsEnable_CatergoryLst = false;
            IsEnable_ItemLst = false;

            /*  ModelBase _param = new ModelBase() { bData = new StockAdjustmentItemDtlView(), bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.STOCKADJUSTMENTITEMDTL };
              _param.bPageActionType = "StockAdjustmentItemDetail";
              _param.bData = StockAdjustmentResultData;
              _param.bRefNo = SelectedItem;
              _param.bRowID = CurrentRid;
              CreatePopup(typeof(StockAdjustmentLotNoDtlView), "", _param, true, ActionType.INSERT, true, false);
              LoadData(CurrentRid);
              LoadDtlLstData(CurrentRid);*/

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
            GetStockAdjustmentItemLstResult result = pRecord as GetStockAdjustmentItemLstResult;
            ModelBase _param = new ModelBase() { bRowID = result.RowID, bData = StockAdjustmentResultData, bRefNo = ItemId, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.STOCKADJUSTMENTITEMDTL };
            CreatePopup(typeof(StockAdjustmentLotNoDtlView), "", _param, true, ActionType.UPDATE, true, false);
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
            //LoadData(CurrentRid);
            //LoadDtlLstData(CurrentRid);
        }
        #endregion

        //#region ListViewExportAllCommand
        //public override void Run_ListViewExportAllCommand(object pListView) {
        //    this.IsBusy = true;

        //    var list = this.LoadDtlLstData(CurrentRid, 1, int.MaxValue);
        //    if (list?.Any() == true) {
        //        ExportToExcel.ExportFromListView<GetStockAdjustmentItemLstResult>(pListView as ListView, list);
        //    }

        //    base.Run_ListViewExportAllCommand(pListView);
        //    this.IsBusy = false;
        //}
        //#endregion

        //#region ProcessAction
        //public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
        //    switch (pActionType) {
        //        case "DELETE":
        //            DelItem(pParam.bData);
        //            LoadData(CurrentRid);
        //            LoadDtlLstData(CurrentRid);
        //            break;
        //    }
        //}
        //#endregion

        private void LoadData(long pRowID) {
            try {
                /*GetStockAdjustmentDtlRp _u = _repository.GetStockAdjustmentDtl(new GetStockAdjustmentDtlRt() {
                    pRowID = pRowID
                });
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetStockAdjustmentDtlResult[] _lst = _u.wLst;
                        StockAdjustmentDtlResultData = _lst.FirstOrDefault();
                        CurrentRid = _lst.FirstOrDefault().RowID;
                        GetItemRp _itemRp = _repository.GetItem(new GetItemRt() { pRowID = StockAdjustmentDtlResultData.wItemRid });
                        if (_itemRp.msg == "OK") {
                            if (_itemRp.wRecordCount > 0) {
                                SelectedCategory = _itemRp.wLst.FirstOrDefault().wCategoryRid.ToString();
                            }
                        }
                        SelectedItem = StockAdjustmentDtlResultData.wItemRid.ToString();
                        SelectedStatus = StockAdjustmentDtlResultData.wStatus.ToString();
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }*/

                GetStockAdjustmentDtlLstResult _lst = (ActionInventoryStockAdjustmentDtlData.pDtlLst.Where(q => q.RowID == pRowID).FirstOrDefault());
                StockAdjustmentDtlResultData = _lst.CastWithPropertyNames<GetStockAdjustmentDtlResult>();
                CurrentRid = StockAdjustmentDtlResultData.RowID;
                GetItemRp _itemRp = _repository.GetItem(new GetItemRt() { pRowID = StockAdjustmentDtlResultData.wItemRid, bIp = LoginInfo.wCurrentIp });
                if (_itemRp.msg == "OK") {
                    if (_itemRp.wRecordCount > 0) {
                        SelectedCategoryId = _itemRp.wLst.FirstOrDefault().wCategoryRid.ToString();
                    }
                }

                ItemId = StockAdjustmentDtlResultData.wItemRid.ToString();
                SelectedStatus = StockAdjustmentDtlResultData.wStatus.ToString();

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
        }

        private void LoadDtlLstData(long pRowID) {
            this.IsBusy = true;

            /* var list = this.LoadDtlLstData(pRowID, __UcPagerVM.PageNum, __UcPagerVM.PageSize);
             if (list?.Any() == true) {
                 StockAdjustmentItemLstData = new ObservableCollection<GetStockAdjustmentItemLstResult>(list);
                 __UcPagerVM.RecordCount = StockAdjustmentItemLstData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;

             } else {
                 if (StockAdjustmentItemLstData != null)
                     StockAdjustmentItemLstData.Clear();

                 __UcPagerVM.RecordCount = 0;
             }*/

            if (StockAdjustmentItemLstData != null) {
                StockAdjustmentItemLstData.CollectionChanged -= StockAdjustmentItemLstDataCollectionChanged;
            }
            StockAdjustmentItemLstData = new ObservableCollection<GetStockAdjustmentItemLstResult>();
            StockAdjustmentItemLstData.CollectionChanged += StockAdjustmentItemLstDataCollectionChanged;

            var list = ActionInventoryStockAdjustmentDtlData.pItemLst.Where(q => q.wStockAdjustmentDtlRid == pRowID && q.wStatus == 'A' && q.RecordState != "D").ToList();

            if (list?.Any() == true) {
                list.ToList().ForEach(fe => fe.wIsEnableConfirmQty = (ActionInventoryStockAdjustmentDtlData.pLst.Select(s => s.wAdjustmentStatus).FirstOrDefault() == "OPEN" ? true : false));
                //StockAdjustmentItemLstData = new ObservableCollection<GetStockAdjustmentItemLstResult>(list);                
                foreach (GetStockAdjustmentItemLstResult _rc in list) {
                    _isUpdateGrid = true;
                    _rc.wOrgQty = StockInventoryLstResultData.Where(q => q.wItemRid == Func.ConvertStringToInt64(ItemId)).Select(s => s.wQty - s.wOnHoldQty).FirstOrDefault();
                    // _rc.wConfirmQty = _rc.wQty;                   
                    _isUpdateGrid = false;
                    GetStockAdjustmentItemLstResult _rec = new GetStockAdjustmentItemLstResult();
                    _rec = _rc.CastWithPropertyNames<GetStockAdjustmentItemLstResult>();
                    StockAdjustmentItemLstData.Add(_rec);
                }
                if (StockAdjustmentItemLstData != null && StockAdjustmentItemLstData.Count > 0) {
                    StockAdjustmentItemLstData.Foreach(fe => fe.wConfirmQty = fe.wQty);
                }
                IsEnable_SearchItem = false;
                IsEnable_CatergoryLst = false;
                IsEnable_ItemLst = false;

            } else {
                if (StockAdjustmentItemLstData != null)
                    StockAdjustmentItemLstData.Clear();

                if (ActionInventoryStockAdjustmentDtlData.pLst.Select(s => s.wAdjustmentStatus).FirstOrDefault() == "OPEN") {
                    IsEnable_SearchItem = true;
                    IsEnable_CatergoryLst = true;
                    IsEnable_ItemLst = true;
                }
            }
            this.IsBusy = false;
        }
        //private GetStockAdjustmentItemLstResult[] LoadDtlLstData(long pRowID, int pageNum, int pageSize) {
        //    IsBusy = true;
        //    try {
        //        GetStockAdjustmentItemLstRt _rt = new GetStockAdjustmentItemLstRt() {
        //            pStockAdjustmentDtlRid = pRowID,
        //            pLang = LoginInfo.wUsrSysLang,
        //            pStatus = 'A',
        //            pPageNum = pageNum,
        //            pPageSize = pageSize
        //        };

        //        GetStockAdjustmentItemLstRp _u = _repository.GetStockAdjustmentItemLst(_rt);
        //        if (_u.msg == "OK") {
        //            if (_u.wRecordCount > 0) {
        //                GetStockAdjustmentItemLstResult[] _rtn = _u.wLst;
        //                return _rtn;
        //            } else {
        //                ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
        //            }
        //        } else {
        //            ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
        //        }
        //    } catch (Exception ex) {
        //        ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
        //    }
        //    return null;
        //}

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
            }
            GetStockInventoryLstRp _rp = _repository.GetStockInventoryLst(new GetStockInventoryLstRt() {
                pWarehouseRid = StockAdjustmentResultData.wWarehouseRid,
                pItemRid = Func.ConvertStringToInt64(ItemId),
                pCategoryRid = 0,
                pAgentCodeIn = "",
                pLang = "zh-TW",
                pStatus = 'A',
                pLotNo = string.Empty,
                pPageNum = 1,
                pPageSize = 1,
                bIp = LoginInfo.wCurrentIp
            });

            if (_rp == null || _rp.wLst.Count() == 0) {
                ShowMessage(DialogType.Caution, Lang.msg_ItemNotFoundInWarehouse);
                return false;
            }
            if (StockAdjustmentItemLstData != null && StockAdjustmentItemLstData.Count > 0) {
                if (StockAdjustmentItemLstData.Where(q => q.wQty == 0).Any()) {
                    ShowMessage(DialogType.Caution, Lang.msg_QuantityCanNotBeZero);
                    return false;
                }
            }
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            try {
                bool isNoError = SaveResults();
                if (isNoError) {
                    if (ParamIn.bActionType == ActionType.INSERT) {
                        ParamIn.bActionType = ActionType.UPDATE;
                    }
                    //IsVisEditMode = Visibility.Visible;
                    // LoadData(CurrentRid);
                    //} else {
                    ParamOut = ParamIn;
                    ParamOut.bData = ActionInventoryStockAdjustmentDtlData;
                    ParamOut.bType = "SAVE";
                    Run_CloseCommand();
                    // }

                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Stock Adjustment Item Details", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }


        private bool SaveResults() {
            try {
                //if ((base.UpdateUserRid ?? 0) == 0) {
                //    ShowMessage(DialogType.Error, string.Format("{0} {1}", "Stock Adjustment Item Details - Missing UpdateUserRid", ParamIn.bActionType.ToString()));
                //    return false;
                //}
                StockAdjustmentDtlResultData.RowID = CurrentRid;
                StockAdjustmentDtlResultData.wItemRid = Convert.ToInt64(ItemId);
                StockAdjustmentDtlResultData.wStatus = Convert.ToChar(SelectedStatus);
                if (ParamIn.bActionType == ActionType.INSERT) {
                    StockAdjustmentDtlResultData.wCrtBy = (long)LoginInfo.wUserRid; //(long)base.UpdateUserRid;
                }
                StockAdjustmentDtlResultData.wUpdBy = (long)LoginInfo.wUserRid;     // (long)base.UpdateUserRid;

                StockAdjustmentDtlResultData.RecordState = Utils.ParseActionType(ParamIn.bActionType).ToString();

                SetStockAdjustmentDtlRt _rt = new SetStockAdjustmentDtlRt() { bIp = LoginInfo.wCurrentIp };
                GetStockAdjustmentDtlResult[] _lst = new GetStockAdjustmentDtlResult[1];
                _lst[0] = StockAdjustmentDtlResultData;

                if (ParamIn.bActionType == ActionType.INSERT) {
                    long _lastRowID = 0;
                    if (ActionInventoryStockAdjustmentDtlData.pDtlLst != null) {
                        _lastRowID = ActionInventoryStockAdjustmentDtlData.pDtlLst.Where(q => q.TempRowID > 0).OrderByDescending(o => o.TempRowID).Select(s => s.TempRowID).FirstOrDefault();
                    }
                    StockAdjustmentDtlResultData.RowID = _lastRowID + 1;

                    GetStockAdjustmentDtlLstResult _newRec = new GetStockAdjustmentDtlLstResult();

                    _newRec = StockAdjustmentDtlResultData.CastWithPropertyNames<GetStockAdjustmentDtlLstResult>();

                    _newRec.RecordState = "I";
                    _newRec.wIsEnableDel = true;
                    _newRec.wItemName = ItemLst.Where(w => w.Key == _newRec.wItemRid.ToString()).Select(s => s.Title).FirstOrDefault() ?? "";
                    _newRec.TempRowID = _newRec.RowID;
                    _newRec.wCrtDt = System.DateTime.Now;
                    _newRec.wUpdDt = System.DateTime.Now;
                    _newRec.wStatus = 'A';

                    List<GetStockAdjustmentDtlLstResult> _datalst = new List<GetStockAdjustmentDtlLstResult>();
                    GetStockAdjustmentDtlLstResult[] _list = ActionInventoryStockAdjustmentDtlData.pDtlLst;

                    // Clone source
                    if (_list != null) {
                        foreach (GetStockAdjustmentDtlLstResult _rc in _list.ToList()) {
                            _datalst.Add(_rc);
                        }
                    }

                    _datalst.Add(_newRec);
                    ActionInventoryStockAdjustmentDtlData.pDtlLst = _datalst.ToArray();

                    // Item List
                    // Clone Items  source

                    List<GetStockAdjustmentItemLstResult> _itemDatalst = new List<GetStockAdjustmentItemLstResult>();
                    GetStockAdjustmentItemLstResult[] _itemlist = ActionInventoryStockAdjustmentDtlData.pItemLst;
                    if (_itemlist != null) {
                        foreach (GetStockAdjustmentItemLstResult _rc in _itemlist.ToList()) {
                            _itemDatalst.Add(_rc);
                        }
                    }
                    if (StockAdjustmentItemLstData != null)
                        foreach (GetStockAdjustmentItemLstResult _rc in StockAdjustmentItemLstData.Where(q => q.wQty != 0).ToList()) {
                            GetStockAdjustmentItemLstResult _newItem = new GetStockAdjustmentItemLstResult();
                            _newItem.RecordState = "I";
                            _newItem.RowID = 0;
                            _newItem.TempRowID = _newRec.RowID;
                            _newItem.wStockAdjustmentDtlRid = _newRec.RowID;
                            _newItem.wPurchaseRid = _rc.wPurchaseRid;
                            _newItem.wLotNo = _rc.wLotNo;
                            _newItem.wBatchNo = _rc.wBatchNo;
                            _newItem.wUnitCostHKD = _rc.wUnitCostHKD ?? 0;
                            _newItem.wConfirmQty = _rc.wConfirmQty;
                            _newItem.wQty = _rc.wQty;
                            _newItem.wOrgQty = _rc.wOrgQty;
                            _newItem.wCrtDt = System.DateTime.Now;
                            _newItem.wUpdDt = System.DateTime.Now;
                            _newItem.wStatus = 'A';
                            _itemDatalst.Add(_newItem);
                        }

                    // Add New Item
                    ActionInventoryStockAdjustmentDtlData.pItemLst = _itemDatalst?.ToArray();


                    // Edit Mode
                } else {
                    List<GetStockAdjustmentDtlLstResult> _datalst = new List<GetStockAdjustmentDtlLstResult>();
                    GetStockAdjustmentDtlLstResult[] _list = ActionInventoryStockAdjustmentDtlData.pDtlLst;
                    foreach (GetStockAdjustmentDtlLstResult _rc in _list.Where(q => q.RowID != CurrentRid).ToList()) {
                        _datalst.Add(_rc);
                    }
                    _datalst.Add(StockAdjustmentDtlResultData.CastWithPropertyNames<GetStockAdjustmentDtlLstResult>());
                    _datalst.Where(q => q.RowID == CurrentRid).ToList().ForEach(fe => fe.wIsEnableDel = true);
                    _datalst.Where(q => q.RowID == CurrentRid).ToList().ForEach(fe => fe.RecordState = "U");
                    _datalst.Where(q => q.RowID == CurrentRid).ToList().ForEach(fe => fe.wStatus = 'A');
                    _datalst.Where(q => q.RowID == CurrentRid).ToList().ForEach(fe => fe.wItemName = ItemLst.Where(w => w.Key == fe.wItemRid.ToString()).Select(s => s.Title).FirstOrDefault() ?? "");
                    ActionInventoryStockAdjustmentDtlData.pDtlLst = _datalst.ToArray();


                    List<GetStockAdjustmentItemLstResult> _itemDatalst = new List<GetStockAdjustmentItemLstResult>();
                    GetStockAdjustmentItemLstResult[] _itemlist = ActionInventoryStockAdjustmentDtlData.pItemLst;
                    if (_itemlist != null) {
                        foreach (GetStockAdjustmentItemLstResult _rc in _itemlist.ToList()) {
                            _itemDatalst.Add(_rc);
                        }
                    }

                    // Item List
                    // Remove All Last Records

                    foreach (GetStockAdjustmentItemLstResult _rc in _itemDatalst.Where(q => q.wStockAdjustmentDtlRid == CurrentRid).ToList()) {
                        _rc.RecordState = "D";
                    }

                    foreach (GetStockAdjustmentItemLstResult _rc in StockAdjustmentItemLstData.Where(q => q.wQty != 0).ToList()) {
                        GetStockAdjustmentItemLstResult _newItem = new GetStockAdjustmentItemLstResult();
                        _newItem.RecordState = "I";
                        _newItem.RowID = 0;
                        _newItem.TempRowID = CurrentRid;
                        _newItem.wStockAdjustmentDtlRid = CurrentRid;
                        _newItem.wPurchaseRid = _rc.wPurchaseRid;
                        _newItem.wLotNo = _rc.wLotNo;
                        _newItem.wBatchNo = _rc.wBatchNo;
                        _newItem.wUnitCostHKD = _rc.wUnitCostHKD ?? 0;
                        _newItem.wConfirmQty = _rc.wConfirmQty;
                        _newItem.wQty = _rc.wQty;
                        _newItem.wOrgQty = _rc.wOrgQty;
                        _newItem.wCrtDt = System.DateTime.Now;
                        _newItem.wUpdDt = System.DateTime.Now;
                        _newItem.wStatus = 'A';
                        _itemDatalst.Add(_newItem);
                    }
                    // Add New Item
                    ActionInventoryStockAdjustmentDtlData.pItemLst = _itemDatalst.ToArray();
                }

                /*
                _rt.pLst = _lst;
                _rt.bMainCompNo = LoginInfo.wCompMainNo;

                SetStockAdjustmentDtlRp _rp = _repository.SetStockAdjustmentDtl(_rt);
                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Stock Adjustment Details", ParamIn.bActionType.ToString(), _rp.msg));
                    return false;
                } else {
                    if (_rp != null && _rp.wLst.Count() > 0) {
                        StockAdjustmentDtlResultData.RowID = _rp.wLst.FirstOrDefault().RowID;
                        CurrentRid = StockAdjustmentDtlResultData.RowID;
                    }
                    ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);
                }*/
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Stock Adjustment Details", ParamIn.bActionType.ToString(), ex.Message));
                return false;
            }
            return true;
        }
        #endregion

        #region Del Record
        private void DelItem(object pRecord) {
            try {

                GetStockAdjustmentItemLstResult _result = pRecord as GetStockAdjustmentItemLstResult;
                StockAdjustmentItemLstData.Remove(_result);

                StockAdjustmentDtlResultData.wItemQty = StockAdjustmentItemLstData.Where(q => q.RecordState != "D").Sum(s => s.wQty);
                StockAdjustmentDtlResultData.wTotalCostHKD = StockAdjustmentItemLstData.Where(q => q.RecordState != "D").Sum(s => s.wUnitCostHKD * s.wQty) ?? 0;

                if (StockAdjustmentItemLstData != null && StockAdjustmentItemLstData.Count > 0) {
                    IsEnable_SearchItem = false;
                    IsEnable_CatergoryLst = false;
                    IsEnable_ItemLst = false;
                } else {
                    if (ActionInventoryStockAdjustmentDtlData.pLst.Select(s => s.wAdjustmentStatus).FirstOrDefault() == "OPEN") {
                        IsEnable_SearchItem = true;
                        IsEnable_CatergoryLst = true;
                        IsEnable_ItemLst = true;
                    }
                }
                //StockAdjustmentDtlResultData.wItemQty = StockAdjustmentItemLstData.Where(q=>q.RecordState!="D").Sum(s => s.wQty);
                //StockAdjustmentDtlResultData.wTotalCostHKD = StockAdjustmentItemLstData.Where(q => q.RecordState != "D").Sum(s => s.wUnitCostHKD * s.wQty) ?? 0;



            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Stock Movement Item Details - Lst Delete", ex.Message));
            }
            /*try {
                GetStockAdjustmentItemLstResult _result = pRecord as GetStockAdjustmentItemLstResult;
                _result.wUpdBy = (long)base.UpdateUserRid;
                _result.RecordState = "D";

                SetStockAdjustmentItemRt _setRt = new SetStockAdjustmentItemRt();
                GetStockAdjustmentItemResult[] _lst = new GetStockAdjustmentItemResult[1];
                _lst[0] = Utils.CastWithPropertyNames<GetStockAdjustmentItemResult>(_result);
                _setRt.pLst = _lst;
                _setRt.bMainCompNo = LoginInfo.wCompMainNo;

                SetStockAdjustmentItemRp _setRp = _repository.SetStockAdjustmentItem(_setRt);

                if (!_setRp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Stock Adjustment Item Details - Lst Delete", ParamIn.bActionType.ToString(), _setRp.msg));
                } else {
                    ShowMessage(DialogType.Information, Lang.Msg_DelSuccess);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Stock Adjustment Item Details - Lst Delete", ex.Message));
            }*/
        }
        #endregion

        //#region UcPagerVM
        //void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
        //    switch (e.PropertyName) {
        //        case "PageNum":
        //        case "PageSize":
        //        case "SortParam":
        //            LoadDtlLstData(CurrentRid);
        //            break;
        //    }
        //}
        //#endregion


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
                    foreach (GetItemLstResult result in _rp.wLst.Where(q => q.wStatus == 'A' || q.RowID == Convert.ToInt64(string.IsNullOrEmpty(ItemId) ? "0" : ItemId)).ToList())
                        _lst.Add(new Option { Title = (LoginInfo.wUsrSysLang == "zh-TW" ? result.wCName : result.wEName), Key = result.RowID.ToString() });
                }
                ItemLst = _lst;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadStockInventoryLst() {
            IsBusy = true;
            try {

                StockInventoryLstResultData = new List<GetStockInventoryLstResult>();
                GetStockInventoryLstRp _rp = _repository.GetStockInventoryLst(new GetStockInventoryLstRt() { pWarehouseRid = ActionInventoryStockAdjustmentDtlData.pLst.Select(s => s.wWarehouseRid).FirstOrDefault(), pItemRid = 0, pCategoryRid = 0, pAgentCodeIn = "", pLang = "zh-TW", pStatus = 'A', pLotNo = "", pPageNum = 1, pPageSize = int.MaxValue, bIp = LoginInfo.wCurrentIp });
                if (_rp != null && _rp.wLst.Count() > 0) {
                    StockInventoryLstResultData = _rp.wLst.ToList();
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadLotNo() {
            IsBusy = true;
            try {
                ObservableCollection<Option> _lst = new ObservableCollection<Option>();
                if (!string.IsNullOrEmpty(ItemId)) {
                    if (StockInventoryLstResultData != null) {
                        foreach (GetStockInventoryLstResult result in StockInventoryLstResultData.Where(q => q.wItemRid == Func.ConvertStringToInt64(ItemId)).ToList()) {
                            _lst.Add(new Option { Title = result.wLotNo + "/" + result.wBatchNo, Key = result.wPurchaseRid.ToString() });
                        }
                    }
                }
                LotNoLst = _lst;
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
                    if (_rp != null && _rp.wLst.Count() > 0) {
                        SelectedCategoryId = _rp.wLst.FirstOrDefault().wCategoryRid.ToString();
                        ItemId = _rp.wLst.FirstOrDefault().RowID.ToString();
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
                    if (_rp != null && _rp.wLst.Count() > 0) {
                        SelectedCategoryId = _rp.wLst.FirstOrDefault().wCategoryRid.ToString();
                        ItemId = _rp.wLst.FirstOrDefault().RowID.ToString();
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

        private void StockAdjustmentItemLstDataCollectionChanged(object sender, NotifyCollectionChangedEventArgs e) {
            if (e.OldItems != null)
                foreach (var oldItem in e.OldItems)
                    ((GetStockAdjustmentItemLstResult)oldItem).PropertyChanged -= StockAdjustmentItemLstData_PropertyChanged;

            if (e.NewItems != null)
                foreach (var newItem in e.NewItems)
                    ((GetStockAdjustmentItemLstResult)newItem).PropertyChanged += StockAdjustmentItemLstData_PropertyChanged;

        }
        private void StockAdjustmentItemLstData_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wConfirmQty":
                    if (!_isUpdateGrid && !IsInitState) {
                        _isUpdateGrid = true;
                        GetStockAdjustmentItemLstResult _rec = (GetStockAdjustmentItemLstResult)sender;
                        if (_rec.wConfirmQty != _rec.wQty && _rec.wConfirmQty + _rec.wOrgQty >= 0) {
                            // update Header
                            //Total Cost Amount
                            _rec.wQty = _rec.wConfirmQty;

                            StockAdjustmentItemLstData.ToList().ForEach(fe => fe.wQty = fe.wConfirmQty);

                            StockAdjustmentDtlResultData.wItemQty = StockAdjustmentItemLstData.Sum(s => s.wQty);
                            StockAdjustmentDtlResultData.wTotalCostHKD = StockAdjustmentItemLstData.Sum(s => s.wUnitCostHKD * s.wQty) ?? 0;
                        }


                        _isUpdateGrid = false;
                    }
                    break;

                default:
                    break;
            }

        }
    }
}
