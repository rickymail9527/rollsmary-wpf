using CRM.Inventory.InventoryService;
using CRM.Inventory.Service;
using CRM.Inventory.View;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper.Report;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Input;
using System.Windows.Controls;
using System.Collections.Generic;
using System.Collections.Specialized;
using CRM.Share.Global.Constants;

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


        private string _SelectedCategory;
        public string SelectedCategory {
            get { return this._SelectedCategory; }
            set {
                Set(() => SelectedCategory, ref _SelectedCategory, value);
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


        private string _SelectedItem;
        public string SelectedItem {
            get { return this._SelectedItem; }
            set {
                Set(() => SelectedItem, ref _SelectedItem, value);
                RaisePropertyChanged("ItemLst");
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

        private string _txtDataLstInfo;
        public string txtDataLstInfo {
            get { return this._txtDataLstInfo; }
            set {
                Set(() => txtDataLstInfo, ref _txtDataLstInfo, value);
            }
        }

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

            SalesTypeLst = Share.Helper.Utils.GetLookupList(CRMConstant.StockSalesType, false, "", false);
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
                    ActionInventoryStockMovementData = (ActionInventoryStockMovementRt)ParamIn.bData;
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
            SelectedCategory = "";

            LoadCategory();
            IsVisEditMode = Visibility.Collapsed;
            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                if (ParamIn.bRowID > 0) {
                    LoadData(ParamIn.bRowID);
                    LoadDtlLstData(ParamIn.bRowID);
                    CurrentRid = ParamIn.bRowID;
                    IsVisEditMode = Visibility.Visible;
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
            }
            LoadStatus();
            IsInitState = false;
            base.Preload();
        }

        private void ConfirmSelected() {
            if (SelectedSalesType.Key == "PICKUP" && string.IsNullOrEmpty(UcAgentVM.wAgentCodeIn)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtPickupAccount)));
                return;
            } else if (SelectedSalesType.Key == "NORMAL" && string.IsNullOrEmpty(UcAgentVM.wAgentCodeIn)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtPickupAccount)));
                return;
            } else if (string.IsNullOrEmpty(SelectedItem)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wItemName)));
                return;
            }

            LoadSummaryDtlLst();
        }

        private void NewItemDtl() {
            if (string.IsNullOrEmpty(SelectedItem)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wItemName)));
                return;
            } else if (StockInventoryLst == null || StockInventoryLst.Count == 0 || (StockInventoryLst != null && !(StockInventoryLst.Where(q => q.wItemRid == Func.ConvertStringToInt64(SelectedItem))).Any())) {
                ShowMessage(DialogType.Caution, Lang.msg_ItemNotFoundInWarehouse);
                return;
            }

            ModelBase _param = new ModelBase() { bData = new StockMovementItemDtlView(), bActionType = ActionType.INSERT, bType = SelectedSalesType.Key, bFunctionCd = ViewModelCode.STOCKMOVEMENTITEMDTL };
            _param.bPageActionType = "StockMovementItemDetail";
            _param.bData = StockInventoryLst;
            _param.bRefNo = SelectedItem;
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
            if (string.IsNullOrEmpty(SelectedItem)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wItemName)));
                return;
            } else if (StockInventoryLst == null || StockInventoryLst.Count == 0 || (StockInventoryLst != null && !(StockInventoryLst.Where(q => q.wItemRid == Func.ConvertStringToInt64(SelectedItem))).Any())) {
                ShowMessage(DialogType.Caution, Lang.msg_ItemNotFoundInWarehouse);
                return;
            }

            GetStockMovementItemLstResult result = pRecord as GetStockMovementItemLstResult;
            ModelBase _param = new ModelBase() { bRowID = result.RowID, bData = StockInventoryLst, bRefNo = SelectedItem, bType = SelectedSalesType.Key, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.STOCKMOVEMENTITEMDTL };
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
            Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord });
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
                GetItemRp _itemRp = _repository.GetItem(new GetItemRt() { pRowID = StockMovementDtlResultData.wItemRid });
                if (_itemRp.msg == "OK") {
                    if (_itemRp.wRecordCount > 0) {
                        SelectedCategory = _itemRp.wLst.FirstOrDefault().wCategoryRid.ToString();
                    }
                }
                SelectedItem = StockMovementDtlResultData.wItemRid.ToString();
                SelectedStatus = StockMovementDtlResultData.wStatus.ToString();

                UcAgentVM.wAgentCodeIn = StockMovementDtlResultData.wAgentCodeIn;

                if (IsInitState) {
                    SelectedSalesType = SalesTypeLst.Where(q => q.Key == StockMovementDtlResultData.wSalesType).FirstOrDefault();
                    _CurrentSalesType = SalesTypeLst.Where(q => q.Key == StockMovementDtlResultData.wSalesType).FirstOrDefault();

                    IsVisPickup = SelectedSalesType.Key == "PICKUP" ? Visibility.Visible : Visibility.Collapsed;

                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
        }

        private void LoadDtlLstData(long pRowID) {
            this.IsBusy = true;
            //var list = this.LoadDtlLstData(pRowID, 1, int.MaxValue);

            var list = ActionInventoryStockMovementData.pItemLst.Where(q => q.wStockMovementDtlRid == pRowID && q.wStatus == 'A');

            if (list?.Any() == true) {
                list.ToList().ForEach(fe => fe.wIsEnableEdit = (SelectedSalesType.Key == "PICKUP" ? true : false));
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

        private void RemoveAllDtlLstData(long pRowID) {
            this.IsBusy = true;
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

            this.IsBusy = false;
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
            if (string.IsNullOrEmpty(SelectedItem)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wItemName)));
                return false;
            } else if (StockInventoryLst == null || StockInventoryLst.Count == 0 || (StockInventoryLst != null && !(StockInventoryLst.Where(q => q.wItemRid == Func.ConvertStringToInt64(SelectedItem))).Any())) {
                ShowMessage(DialogType.Caution, Lang.msg_ItemNotFoundInWarehouse);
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
                        IsVisEditMode = Visibility.Visible;
                        //    LoadData(CurrentRid);
                        // } else {                       
                    }

                    ParamOut = ParamIn;
                    ParamOut.bData = ActionInventoryStockMovementData;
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
                if ((base.UpdateUserRid ?? 0) == 0) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1}", "Stock Movement Item Details - Missing UpdateUserRid", ParamIn.bActionType.ToString()));
                    return false;
                }
                StockMovementDtlResultData.RowID = CurrentRid;
                StockMovementDtlResultData.wSalesType = SelectedSalesType.Key;
                StockMovementDtlResultData.wAgentCodeIn = UcAgentVM.wAgentCodeIn;
                StockMovementDtlResultData.wItemRid = Convert.ToInt64(SelectedItem);
                StockMovementDtlResultData.wStatus = Convert.ToChar(SelectedStatus);
                
                if (ParamIn.bActionType == ActionType.INSERT) {
                    StockMovementDtlResultData.wCrtBy = (long)LoginInfo.wUserRid;  //(long)base.UpdateUserRid;
                }
                StockMovementDtlResultData.wUpdBy = (long)LoginInfo.wUserRid;   //(long)base.UpdateUserRid;
                StockMovementDtlResultData.RecordState = Utils.ParseActionType(ParamIn.bActionType).ToString();
                GetStockMovementDtlResult[] _lst = new GetStockMovementDtlResult[1];
                _lst[0] = StockMovementDtlResultData;

                if (ParamIn.bActionType == ActionType.INSERT) {
                    long _lastRowID = ActionInventoryStockMovementData.pDtlLst.Where(q => q.TempRowID > 0).OrderByDescending(o => o.TempRowID).Select(s => s.TempRowID).FirstOrDefault();
                    StockMovementDtlResultData.RowID = _lastRowID + 1;

                    GetStockMovementDtlLstResult _newRec = new GetStockMovementDtlLstResult();
                    _newRec = StockMovementDtlResultData.CastWithPropertyNames<GetStockMovementDtlLstResult>();
                    _newRec.TempRowID = _newRec.RowID;
                    _newRec.wCrtDt = System.DateTime.Now;
                    _newRec.wUpdDt = System.DateTime.Now;

                    List<GetStockMovementDtlLstResult> _datalst = new List<GetStockMovementDtlLstResult>();
                    GetStockMovementDtlLstResult[] _list = ActionInventoryStockMovementData.pDtlLst;
                    foreach (GetStockMovementDtlLstResult _rc in _list.ToList()) {
                        _datalst.Add(_rc);
                    }
                    _datalst.Add(_newRec);
                    ActionInventoryStockMovementData.pDtlLst = _datalst.ToArray();


                } else {
                    List<GetStockMovementDtlLstResult> _datalst = new List<GetStockMovementDtlLstResult>();
                    GetStockMovementDtlLstResult[] _list = ActionInventoryStockMovementData.pDtlLst;
                    foreach (GetStockMovementDtlLstResult _rc in _list.Where(q => q.RowID != CurrentRid).ToList()) {
                        _datalst.Add(_rc);
                    }
                    _datalst.Add(StockMovementDtlResultData.CastWithPropertyNames<GetStockMovementDtlLstResult>());
                    _datalst.Where(q => q.RowID == CurrentRid).ToList().ForEach(fe => fe.wItemName = ItemLst.Where(w => w.Key == fe.wItemRid.ToString()).Select(s => s.Title).FirstOrDefault() ?? "");
                    ActionInventoryStockMovementData.pDtlLst = _datalst.ToArray();
                }

                /*
                SetStockMovementDtlRt _rt = new SetStockMovementDtlRt();
                GetStockMovementDtlResult[] _lst = new GetStockMovementDtlResult[1];
                _lst[0] = StockMovementDtlResultData;
                _rt.pLst = _lst;
                _rt.bMainCompNo = LoginInfo.wCompMainNo;

                
                SetStockMovementDtlRp _rp = _repository.SetStockMovementDtl(_rt);
                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Stock Movement Details", ParamIn.bActionType.ToString(), _rp.msg));
                    return false;
                } else {
                    if (_rp != null && _rp.wLst.Count() > 0) {
                        StockMovementDtlResultData.RowID = _rp.wLst.FirstOrDefault().RowID;
                        CurrentRid = StockMovementDtlResultData.RowID;
                    }
                    ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);
                }*/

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
                GetItemCategoryLstRp _rp = _repository.GetItemCategoryLst(new GetItemCategoryLstRt() { pName = "", pStatus = ' ', pPageNum = 1, pPageSize = 999 });
                if (_rp != null && _rp.wLst.Count() > 0) {
                    foreach (GetItemCategoryLstResult result in _rp.wLst.Where(q => q.wStatus == 'A' || q.RowID == Convert.ToInt64(string.IsNullOrEmpty(SelectedCategory) ? "0" : SelectedCategory)).ToList())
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
                GetItemLstRp _rp = _repository.GetItemLst(new GetItemLstRt() { pName = "", pIsSerialItem = ' ', pStatus = ' ', pBarcode = "", pCategoryRid = Convert.ToInt64(SelectedCategory == "" ? "-1" : SelectedCategory), pPageNum = 1, pPageSize = 999999 });
                if (_rp != null && _rp.wLst.Count() > 0) {
                    /*foreach (GetItemLstResult result in _rp.wLst.Where(q => q.wStatus == 'A' || q.RowID == Convert.ToInt64(string.IsNullOrEmpty(SelectedItem) ? "0" : SelectedItem)).ToList())
                        if (StockInventoryLst != null && (StockInventoryLst.Where(q => q.wItemRid == result.RowID).Any() || result.RowID == Func.ConvertStringToInt64(SelectedItem))) {
                            _lst.Add(new Option { Title = (LoginInfo.wUsrSysLang == "zh-TW" ? result.wCName : result.wEName), Key = result.RowID.ToString() });
                        }*/
                    foreach (GetItemLstResult result in _rp.wLst.Where(q => q.wStatus == 'A' || q.RowID == Convert.ToInt64(string.IsNullOrEmpty(SelectedItem) ? "0" : SelectedItem)).ToList()) {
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
                GetStockInventoryLstRp _rp = _repository.GetStockInventoryLst(new GetStockInventoryLstRt() { pWarehouseRid = _CurrentWarehouseRid, pItemRid = 0, pCategoryRid = 0, pAgentCodeIn = "", pLang = "zh-TW", pStatus = ' ', pLotNo = "", pPageNum = 1, pPageSize = int.MaxValue });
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
                    GetItemByKeyRp _rp = _repository.GetItemByKey(new GetItemByKeyRt() { pBarcode = InputBarcode, pSerialNum = "" });
                    if (_rp != null && _rp.wLst.Count() > 0 && StockInventoryLst.Where(s => s.wItemRid == _rp.wLst.Select(x => x.RowID).FirstOrDefault()).Any()) {
                        SelectedCategory = _rp.wLst.Select(s => s.wCategoryRid).FirstOrDefault().ToString();
                        SelectedItem = _rp.wLst.Select(s => s.RowID).FirstOrDefault().ToString();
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
                    GetItemByKeyRp _rp = _repository.GetItemByKey(new GetItemByKeyRt() { pBarcode = "", pSerialNum = InputSerialNo });
                    if (_rp != null && _rp.wLst.Count() > 0 && StockInventoryLst.Where(s => s.wItemRid == _rp.wLst.Select(x => x.RowID).FirstOrDefault()).Any()) {
                        SelectedCategory = _rp.wLst.Select(s => s.wCategoryRid).FirstOrDefault().ToString();
                        SelectedItem = _rp.wLst.Select(s => s.RowID).FirstOrDefault().ToString();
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
            if (_CurrentSalesType != null && SelectedSalesType != null && _CurrentSalesType.Key != SelectedSalesType.Key && StockMovementItemLstData != null && StockMovementItemLstData.Count() > 0) {
                if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                    _CurrentSalesType = SelectedSalesType;
                    RemoveAllDtlLstData(CurrentRid);
                    LoadData(CurrentRid);
                    LoadDtlLstData(CurrentRid);

                    IsEnable_CatergoryLst = true;
                    IsEnable_ItemLst = true;

                    // Wait for Next  to handle 
                    //Check_ActionCodeProcess("DELETE", new ModelBase() { bData = StockMovementItemLstData });
                } else {
                    SalesTypeLst = Share.Helper.Utils.GetLookupList(CRMConstant.StockSalesType, false, "", false);
                    SelectedSalesType = SalesTypeLst.Where(q => q.Key == _CurrentSalesType.Key).FirstOrDefault();
                    RaisePropertyChanged("SelectedSalesType");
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

                List<GetStockInventoryLstResult> result = StockInventoryLst.Where(q => q.wItemRid == Func.ConvertStringToInt64(SelectedItem) && q.wAgentCodeIn != "").ToList();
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
                            pWarehouseRid = StockInventoryLst.Select(s => s.wWarehouseRid).FirstOrDefault(),
                            pPurchaseRid = _rc.wPurchaseRid,
                            pItemRid = Func.ConvertStringToInt64(SelectedItem),
                            pLang = "zh-TW",
                            pPageNum = 1,
                            pPageSize = int.MaxValue
                        });
                        decimal _sUnitCost = 0;
                        if (_PurchaseDtlLstByItemRp != null && _PurchaseDtlLstByItemRp.wLst.Count() > 0) {
                            _sUnitCost = _PurchaseDtlLstByItemRp.wLst.Select(s => s.wUnitCost * s.wCurrRate).FirstOrDefault();
                        }
                        GetStockMovementItemLstResult _rec = new GetStockMovementItemLstResult() { wLotNo = _rc.wLotNo, wPurchaseRid = _rc.wPurchaseRid, wUnitCostHKD = _sUnitCost, wUnSettledQty = _rc.wQty, wOrgQty = _rc.wQty };
                        StockMovementItemLstSummaryData.Add(_rec);
                    }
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
                    /*
                    if (!_isUpdateGrid && !IsInitState) {
                        GetStockMovementItemLstResult _rec = (GetStockMovementItemLstResult)sender;

                        if (_rec.wConfirmQty != _rec.wQty && _rec.wConfirmQty <= _rec.wOrgQty) {
                            _isUpdateGrid = true;
                            int _tmpQty = _rec.wConfirmQty;

                            // Remove Temp Grid Data
                            StockSalesItemLstData = new DataList<GetStockSalesItemLstResult>();
                            foreach (GetStockSalesItemLstResult _rc in StockSalesItemLstTmpData.Where(x => x.wStockSalesDtlRid == _rec.RowID).ToList()) {
                                StockSalesItemLstTmpData.Remove(_rc);
                            }

                            if (_rec.wConfirmQty > 0) {
                                foreach (GetStockSalesItemLstByAgentResult _rc in StockSalesItemLstByAgentData.Where(x => x.wItemRid == _rec.wItemRid).OrderBy(o => o.wLotNo).ThenBy(o => o.wBatchNo).ToList()) {
                                    if (_tmpQty >= _rc.wQty) {
                                        GetStockSalesItemLstResult _itemRec = new GetStockSalesItemLstResult() {
                                            RecordState = "I",
                                            RowID = 0,
                                            wItemRid = _rec.wItemRid,
                                            wStockSalesDtlRid = _rec.RowID,
                                            wPurchaseRid = _rc.wPurchaseRid,
                                            wLotNo = _rc.wLotNo.Substring(7),
                                            wBatchNo = _rc.wBatchNo,
                                            wQty = _rc.wQty ?? 0,
                                            wOrgQty = _rc.wQty ?? 0,
                                            wUnitCostHKD = _rc.wCost ?? 0,
                                            wStatus = 'A'
                                        };
                                        StockSalesItemLstData.Add(_itemRec);
                                        StockSalesItemLstTmpData.Add(_itemRec);
                                    } else {
                                        GetStockSalesItemLstResult _itemRec = new GetStockSalesItemLstResult() {
                                            RecordState = "I",
                                            RowID = 0,
                                            wItemRid = _rec.wItemRid,
                                            wStockSalesDtlRid = _rec.RowID,
                                            wPurchaseRid = _rc.wPurchaseRid,
                                            wLotNo = _rc.wLotNo.Substring(7),
                                            wBatchNo = _rc.wBatchNo,
                                            wQty = _tmpQty,
                                            wOrgQty = _rc.wQty ?? 0,
                                            wUnitCostHKD = _rc.wCost ?? 0,
                                            wStatus = 'A'
                                        };
                                        StockSalesItemLstData.Add(_itemRec);
                                        StockSalesItemLstTmpData.Add(_itemRec);
                                    }
                                    _tmpQty -= _rc.wQty ?? 0;

                                    if (_tmpQty <= 0)
                                        break;
                                }
                            }

                            if (_rec.RecordState == "N") {
                                StockSalesDtlLstData.Where(s => s.wItemRid == _rec.wItemRid).ToList().ForEach(fe => fe.RecordState = "U");
                            }
                            StockSalesDtlLstData.Where(s => s.wItemRid == _rec.wItemRid).ToList().ForEach(fe => fe.wQty = fe.wConfirmQty);
                            StockSalesDtlLstData.Where(s => s.wItemRid == _rec.wItemRid).ToList().ForEach(fe => fe.wUnSettledQty = fe.wOrgQty - fe.wQty);
                            StockSalesDtlLstData.Where(s => s.wItemRid == _rec.wItemRid).ToList().ForEach(fe => fe.wTotalPriceHKD = fe.wQty * fe.wUnitPriceHKD);

                            // Update Detail 
                            decimal _ttlCost = 0;
                            _ttlCost = StockSalesItemLstTmpData.Where(x => x.wItemRid == _rec.wItemRid).Sum(s => s.wQty * s.wUnitCostHKD);
                            StockSalesDtlLstData.Where(s => s.wItemRid == _rec.wItemRid).ToList().ForEach(fe => fe.wTotalCostHKD = _ttlCost);


                            // update Header
                            //Total Sales Amount
                            StockSalesResultData.wSalesTotalPrice = StockSalesDtlLstData.Sum(s => s.wTotalPriceHKD);
                            StockSalesResultData.wExpenseAmount = StockSalesResultData.wSalesTotalPrice;

                            _isUpdateGrid = false;
                            StockSalesDtlLstResult = StockSalesDtlLstData.FirstOrDefault();
                        }
                    }
                    */
                    break;

                default:
                    break;
            }

        }
    }
}
