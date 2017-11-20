using CRM.Inventory.InventoryService;
using CRM.Inventory.Service;
using CRM.Inventory.View;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using RollsMary.Share.Helper.Report;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Input;
using System.Windows.Controls;

namespace CRM.Inventory.ViewModel {

    /// <summary>
    /// CRM > 庫存 > 貨存調整管理 > 貨存調整記錄 > 貨存調整產品記錄
    /// </summary>
    public class StockAdjustmentItemDtlViewModel : ViewModelBase {

        #region Clean up
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__UcPagerVM != null) {
                __UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                __UcPagerVM.Cleanup();
            }
            base.Cleanup();

            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<StockAdjustmentItemDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region private properties
        private IInventoryRepository _repository;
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


        private string _SelectedItem;
        public string SelectedItem {
            get { return this._SelectedItem; }
            set {
                Set(() => SelectedItem, ref _SelectedItem, value);
                RaisePropertyChanged("ItemLst");
            }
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

        private ObservableCollection<Option> __ItemLst;
        public ObservableCollection<Option> ItemLst {
            get { return this.__ItemLst; }
            set {
                Set(() => ItemLst, ref __ItemLst, value);
                RaisePropertyChanged("ItemLst");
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
                    IsEnable_CatergoryLst = false;
                    IsEnable_ItemLst = false;
                } else {
                    IsEnable_CatergoryLst = true;
                    IsEnable_ItemLst = true;
                }
                RaisePropertyChanged("StockAdjustmentItemLstData");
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

            if (ParamIn.bData != null) {
                if (ParamIn.bData is GetStockAdjustmentResult) {
                    StockAdjustmentResultData = (GetStockAdjustmentResult)ParamIn.bData;

                    if ((StockAdjustmentResultData.wAdjustmentStatus == "COMPLETE") || (StockAdjustmentResultData.wAdjustmentStatus == "CANCEL")) {
                        IsEnable_Details = false;
                        IsVisAddButton = Visibility.Collapsed;
                        Set_CommandEnable(CommandLst.SaveCommand, false);
                    }
                }
            }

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
            LoadStatus();
            base.Preload();
        }

        private void NewItemDtl() {
            ModelBase _param = new ModelBase() { bData = new StockAdjustmentItemDtlView(), bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.STOCKADJUSTMENTITEMDTL };
            _param.bPageActionType = "StockAdjustmentItemDetail";
            _param.bData = StockAdjustmentResultData;
            _param.bRefNo = SelectedItem;
            _param.bRowID = CurrentRid;
            CreatePopup(typeof(StockAdjustmentLotNoDtlView), "", _param, true, ActionType.INSERT, true, false);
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
            GetStockAdjustmentItemLstResult result = pRecord as GetStockAdjustmentItemLstResult;
            ModelBase _param = new ModelBase() { bRowID = result.RowID, bData = StockAdjustmentResultData, bRefNo = SelectedItem, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.STOCKADJUSTMENTITEMDTL };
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
            Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord });
        }
        #endregion

        #region ListViewExportAllCommand
        public override void Run_ListViewExportAllCommand(object pListView) {
            this.IsBusy = true;

            var list = this.LoadDtlLstData(CurrentRid, 1, int.MaxValue);
            if (list?.Any() == true) {
                ExportToExcel.ExportFromListView<GetStockAdjustmentItemLstResult>(pListView as ListView, list);
            }

            base.Run_ListViewExportAllCommand(pListView);
            this.IsBusy = false;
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
                GetStockAdjustmentDtlRp _u = _repository.GetStockAdjustmentDtl(new GetStockAdjustmentDtlRt() {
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
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
        }

        private void LoadDtlLstData(long pRowID) {
            this.IsBusy = true;

            var list = this.LoadDtlLstData(pRowID, __UcPagerVM.PageNum, __UcPagerVM.PageSize);
            if (list?.Any() == true) {
                StockAdjustmentItemLstData = new ObservableCollection<GetStockAdjustmentItemLstResult>(list);
                __UcPagerVM.RecordCount = StockAdjustmentItemLstData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;

            } else {
                if (StockAdjustmentItemLstData != null)
                    StockAdjustmentItemLstData.Clear();

                __UcPagerVM.RecordCount = 0;
            }

            this.IsBusy = false;
        }
        private GetStockAdjustmentItemLstResult[] LoadDtlLstData(long pRowID, int pageNum, int pageSize) {
            IsBusy = true;
            try {
                GetStockAdjustmentItemLstRt _rt = new GetStockAdjustmentItemLstRt() {
                    pStockAdjustmentDtlRid = pRowID,
                    pLang = LoginInfo.wUsrSysLang,
                    pStatus = 'A',
                    pPageNum = pageNum,
                    pPageSize = pageSize
                };

                GetStockAdjustmentItemLstRp _u = _repository.GetStockAdjustmentItemLst(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetStockAdjustmentItemLstResult[] _rtn = _u.wLst;
                        return _rtn;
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
        }

        #region SaveCommand
        public override bool Before_SaveCommand() {
            if (string.IsNullOrEmpty(SelectedItem)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wItemName)));
                return false;
            }
            GetStockInventoryLstRp _rp = _repository.GetStockInventoryLst(new GetStockInventoryLstRt() {
                pWarehouseRid = StockAdjustmentResultData.wWarehouseRid,
                pItemRid = Func.ConvertStringToInt64(SelectedItem),
                pCategoryRid = 0,
                pAgentCodeIn = "",
                pLang = "zh-TW",
                pStatus = 'A',
                pLotNo = string.Empty,
                pPageNum = 1,
                pPageSize = 1
            });

            if (_rp == null || _rp.wLst.Count() == 0) {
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
                        LoadData(CurrentRid);
                    } else {
                        Run_CloseCommand();
                    }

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
                if ((base.UpdateUserRid ?? 0) == 0) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1}", "Stock Adjustment Item Details - Missing UpdateUserRid", ParamIn.bActionType.ToString()));
                    return false;
                }
                StockAdjustmentDtlResultData.RowID = CurrentRid;
                StockAdjustmentDtlResultData.wItemRid = Convert.ToInt64(SelectedItem);
                StockAdjustmentDtlResultData.wStatus = Convert.ToChar(SelectedStatus);
                if (ParamIn.bActionType == ActionType.INSERT) {
                    StockAdjustmentDtlResultData.wCrtBy = (long)base.UpdateUserRid;
                }
                StockAdjustmentDtlResultData.wUpdBy = (long)base.UpdateUserRid;

                StockAdjustmentDtlResultData.RecordState = Utils.ParseActionType(ParamIn.bActionType).ToString();

                SetStockAdjustmentDtlRt _rt = new SetStockAdjustmentDtlRt();
                GetStockAdjustmentDtlResult[] _lst = new GetStockAdjustmentDtlResult[1];
                _lst[0] = StockAdjustmentDtlResultData;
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
                }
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
                    foreach (GetItemLstResult result in _rp.wLst.Where(q => q.wStatus == 'A' || q.RowID == Convert.ToInt64(string.IsNullOrEmpty(SelectedItem) ? "0" : SelectedItem)).ToList())
                        _lst.Add(new Option { Title = (LoginInfo.wUsrSysLang == "zh-TW" ? result.wCName : result.wEName), Key = result.RowID.ToString() });
                }
                ItemLst = _lst;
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
                    if (_rp != null && _rp.wLst.Count() > 0) {
                        SelectedCategory = _rp.wLst.FirstOrDefault().wCategoryRid.ToString();
                        SelectedItem = _rp.wLst.FirstOrDefault().RowID.ToString();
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
                    if (_rp != null && _rp.wLst.Count() > 0) {
                        SelectedCategory = _rp.wLst.FirstOrDefault().wCategoryRid.ToString();
                        SelectedItem = _rp.wLst.FirstOrDefault().RowID.ToString();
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

    }
}
