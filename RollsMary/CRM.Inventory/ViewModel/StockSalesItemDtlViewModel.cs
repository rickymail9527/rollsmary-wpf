using GalaSoft.MvvmLight.Command;
using CRM.Inventory.InventoryService;
using CRM.Inventory.Service;
using CRM.Inventory.View;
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
using System.ComponentModel;
using System.Collections.Generic;
using System.Windows.Controls;

namespace CRM.Inventory.ViewModel {

    /// <summary>
    /// CRM > 庫存 > 貨品銷售記錄 > 貨品銷售貨品記錄
    /// </summary>
    public class StockSalesItemDtlViewModel : ViewModelBase {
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
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<StockSalesItemDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region private properties
        private IInventoryRepository _repository;
        private string _lastItemRid = null;
        private int _lastQty = 0;

        #endregion private properties
        public StockSalesItemDtlViewModel(IInventoryRepository pRepository) {
            _repository = pRepository;
        }
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.STOCKSALESITEMDTL;
            ModuleTitle = "STOCKSALESITEMDTL";
            TitleName = Lang.typeSTOCKSALESITEMDTL_Core;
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

        private UcAgentViewModel _UcAgentVM;
        public UcAgentViewModel UcAgentVM {
            get {
                if (_UcAgentVM == null) {
                    _UcAgentVM = new UcAgentViewModel(this.FunctionCd);
                }
                return _UcAgentVM;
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

        private bool __IsEnable_Qty;
        public bool IsEnable_Qty {
            get { return __IsEnable_Qty; }
            set {
                Set(() => IsEnable_Qty, ref __IsEnable_Qty, value);
            }
        }

        private Visibility __IsVisEditMode;
        public Visibility IsVisEditMode {
            get { return __IsVisEditMode; }
            set {
                Set(() => IsVisEditMode, ref __IsVisEditMode, value);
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


        private GetStockSalesDtlResult __StockSalesDtlResultData;
        public GetStockSalesDtlResult StockSalesDtlResultData {
            get { return __StockSalesDtlResultData; }
            set {
                Set(() => StockSalesDtlResultData, ref __StockSalesDtlResultData, value);
                RaisePropertyChanged("GetStockSalesDtlResultData");
            }
        }

        private GetStockSalesItemResult __StockSalesItemResultData;
        public GetStockSalesItemResult StockSalesItemResultData {
            get { return __StockSalesItemResultData; }
            set {
                Set(() => StockSalesItemResultData, ref __StockSalesItemResultData, value);
                RaisePropertyChanged("GetStockSalesItemResultData");
            }
        }

        private DataList<GetStockSalesItemLstResult> __StockSalesItemLstData;
        public DataList<GetStockSalesItemLstResult> StockSalesItemLstData {
            get { return __StockSalesItemLstData; }
            set {
                Set(() => StockSalesItemLstData, ref __StockSalesItemLstData, value);
                RaisePropertyChanged("StockSalesItemLstData");
            }
        }

        private DataList<GetItemLstResult> __ItemLstData;
        public DataList<GetItemLstResult> ItemLstData {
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
            UcAgentVM.wAgentCodeText = Lang.txtOrderAccount;
            UcAgentVM.IsPopup = false;
            UcAgentVM.IsShowAgentRemark = false;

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
                    StockSalesDtlResultData.wStatus = 'A';
                }
            } else {
                StockSalesDtlResultData = new GetStockSalesDtlResult {
                    wItemRid = 0,
                    wTotalCostHKD = 0,
                    wTotalPriceHKD = 0,
                    wQty = 0,
                    wStatus = 'A'
                };
                StockSalesDtlResultData.wStockSalesRid = ParamIn.bRowID;
                StockSalesDtlResultData.wStatus = 'A';
                SelectedStatus = "A";
                IsEnable_Qty = false;
            }
            LoadStatus();
            base.Preload();
        }

        private void NewItemDtl() {
            /*
            ModelBase _param = new ModelBase() {bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.STOCKSALESITEMDTL };
            _param.bPageActionType = "StockSalesItemDetail";
            _param.bData = StockSalesItemLstData;
            _param.bRowID = CurrentRid;
            CreatePopup(typeof(StockSalesLotNoDtlView), "", _param, true, ActionType.INSERT);
            LoadData(CurrentRid);
            LoadDtlLstData(CurrentRid);
            */
            if (string.IsNullOrEmpty(SelectedItem)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wItemName)));
                return;
            } else if (StockSalesDtlResultData.wQty < 0) {
                ShowMessage(DialogType.Caution, Lang.msgNotAllowLessThanZero + " " + string.Concat(Lang.wItemQuantity));
                return;
            }
            Check_ActionCodeProcess("UPDATE", new ModelBase() { });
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
            GetStockSalesItemLstResult result = pRecord as GetStockSalesItemLstResult;
            ModelBase _param = new ModelBase() { bRowID = result.RowID, bData = result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.STOCKSALESITEMDTL };
            CreatePopup(typeof(StockSalesLotNoDtlView), "", _param, true, ActionType.UPDATE, true, false);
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

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            switch (pActionType) {
                case "UPDATE":
                    ProcessGenItemLotNo();
                    LoadData(CurrentRid);
                    LoadDtlLstData(CurrentRid);
                    break;
                case "DELETE":
                    DelItem(pParam.bData);
                    LoadData(CurrentRid);
                    LoadDtlLstData(CurrentRid);
                    break;

            }
        }
        private void LoadData(long pRowID) {
            try {
                GetStockSalesDtlRp _u = _repository.GetStockSalesDtl(new GetStockSalesDtlRt() {
                    pRowID = pRowID,
                    bIp = LoginInfo.wCurrentIp
                });
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetStockSalesDtlResult[] _lst = _u.wLst;
                        StockSalesDtlResultData = _lst.FirstOrDefault();
                        CurrentRid = _lst.FirstOrDefault().RowID;
                        GetItemRp _itemRp = _repository.GetItem(new GetItemRt() { pRowID = StockSalesDtlResultData.wItemRid, bIp = LoginInfo.wCurrentIp });
                        if (_itemRp.msg == "OK") {
                            if (_itemRp.wRecordCount > 0) {
                                SelectedCategory = _itemRp.wLst.FirstOrDefault().wCategoryRid.ToString();
                            }
                        }
                        SelectedItem = StockSalesDtlResultData.wItemRid.ToString();
                        SelectedStatus = StockSalesDtlResultData.wStatus.ToString();
                        _lastItemRid = SelectedItem;
                        _lastQty = StockSalesDtlResultData.wQty;
                        IsEnable_Qty = true;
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
                StockSalesItemLstData = new DataList<GetStockSalesItemLstResult>(list);
                __UcPagerVM.RecordCount = StockSalesItemLstData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;

            } else {
                if (StockSalesItemLstData != null)
                    StockSalesItemLstData.Clear();

                __UcPagerVM.RecordCount = 0;
            }

            this.IsBusy = false;
        }
        private GetStockSalesItemLstResult[] LoadDtlLstData(long pRowID, int pageNum, int pageSize) {
            IsBusy = true;
            try {
                GetStockSalesItemLstRt _rt = new GetStockSalesItemLstRt() {
                    pStockSalesDtlRid = pRowID,
                    pLang = LoginInfo.wUsrSysLang,
                    pStatus = 'A',
                    pPageNum = pageNum,
                    pPageSize = pageSize,
                    bIp = LoginInfo.wCurrentIp
                };

                GetStockSalesItemLstRp _u = _repository.GetStockSalesItemLst(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        return _u.wLst;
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
            } else if (_lastItemRid != SelectedItem && ParamIn.bActionType == ActionType.UPDATE) {
                ShowMessage(DialogType.Caution, string.Format(Lang.msgItemChanged, string.Concat(Lang.btnProcItemLotNo)));
                return false;
            } else if (_lastQty != StockSalesDtlResultData.wQty && ParamIn.bActionType == ActionType.UPDATE) {
                ShowMessage(DialogType.Caution, string.Format(Lang.msgQtyChanged, string.Concat(Lang.btnProcItemLotNo)));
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
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Stock Sales Item Details", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }

        #region ListViewExportAllCommand
        public override void Run_ListViewExportAllCommand(object pListView) {
            this.IsBusy = true;
            var list = this.LoadDtlLstData(CurrentRid, 1, int.MaxValue);
            if (list?.Any() == true) {
                ExportToExcel.ExportFromListView<GetStockSalesItemLstResult>(pListView as ListView, list);
            }
            base.Run_ListViewExportAllCommand(pListView);
            this.IsBusy = false;
        }
        #endregion

        private bool SaveResults() {
            try {
                if ((base.UpdateUserRid ?? 0) == 0) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1}", "Stock Sales Item Details - Missing UpdateUserRid", ParamIn.bActionType.ToString()));
                    return false;
                }
                StockSalesDtlResultData.RowID = CurrentRid;
                StockSalesDtlResultData.wItemRid = Convert.ToInt64(SelectedItem);
                StockSalesDtlResultData.wStatus = Convert.ToChar(SelectedStatus);
                if (ParamIn.bActionType == ActionType.INSERT) {
                    StockSalesDtlResultData.wCrtBy = (long)base.UpdateUserRid;
                }
                StockSalesDtlResultData.wUpdBy = (long)base.UpdateUserRid;
                StockSalesDtlResultData.RecordState = Utils.ParseActionType(ParamIn.bActionType).ToString();

                SetStockSalesDtlRt _rt = new SetStockSalesDtlRt();
                GetStockSalesDtlResult[] _lst = new GetStockSalesDtlResult[1];
                _lst[0] = StockSalesDtlResultData;
                _rt.pLst = _lst;
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.pCompNo = LoginInfo.wCompNo;
                _rt.bIp = LoginInfo.wCurrentIp;

                SetStockSalesDtlRp _rp = _repository.SetStockSalesDtl(_rt);
                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Stock Sales Details", ParamIn.bActionType.ToString(), _rp.msg));
                    return false;
                } else {
                    if (_rp != null && _rp.wLst.Count() > 0) {
                        StockSalesDtlResultData.RowID = _rp.wLst.FirstOrDefault().RowID;
                        CurrentRid = StockSalesDtlResultData.RowID;
                    }
                    ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Stock Sales Details", ParamIn.bActionType.ToString(), ex.Message));
                return false;
            }
            return true;
        }
        #endregion

        #region Del Record
        private void DelItem(object pRecord) {
            try {
                GetStockSalesItemLstResult _result = pRecord as GetStockSalesItemLstResult;
                _result.wUpdBy = (long)base.UpdateUserRid;
                _result.RecordState = "D";

                SetStockSalesItemRt _setRt = new SetStockSalesItemRt();
                GetStockSalesItemResult[] _lst = new GetStockSalesItemResult[1];
                _lst[0] = Utils.CastWithPropertyNames<GetStockSalesItemResult>(_result);
                _setRt.pLst = _lst;
                _setRt.bMainCompNo = LoginInfo.wCompMainNo;
                _setRt.pCompNo = LoginInfo.wCompNo;
                _setRt.bIp = LoginInfo.wCurrentIp;
                SetStockSalesItemRp _setRp = _repository.SetStockSalesItem(_setRt);
                if (!_setRp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Stock Sales Item Details - Lst Delete", ParamIn.bActionType.ToString(), _setRp.msg));
                } else {
                    ShowMessage(DialogType.Information, Lang.Msg_DelSuccess);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Stock Sales Item Details - Lst Delete", ex.Message));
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
                GetItemLstRp _rp = _repository.GetItemLst(new GetItemLstRt() { pName = "", pIsSerialItem = ' ', pStatus = ' ', pBarcode = "", pCategoryRid = Convert.ToInt64(SelectedCategory == "" ? "-1" : SelectedCategory), pPageNum = 1, pPageSize = 999999, bIp = LoginInfo.wCurrentIp });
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
                    GetItemByKeyRp _rp = _repository.GetItemByKey(new GetItemByKeyRt() { pBarcode = InputBarcode, pSerialNum = "" , bIp = LoginInfo.wCurrentIp });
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
                    GetItemByKeyRp _rp = _repository.GetItemByKey(new GetItemByKeyRt() { pBarcode = "", pSerialNum = InputSerialNo, bIp = LoginInfo.wCurrentIp });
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
        private void ProcessGenItemLotNo() {
            try {
                GetStockSalesItemResult _rec = new GetStockSalesItemResult();
                _rec.RowID = -999;
                _rec.wStockSalesDtlRid = CurrentRid;
                _rec.wQty = StockSalesDtlResultData.wQty;
                _rec.wUpdBy = (long)base.UpdateUserRid;
                _rec.wPurchaseRid = Convert.ToInt64(ParamIn.bRefNo);        //Warehouse Rid
                _rec.wCrtBy = Convert.ToInt64(SelectedItem);                //For SelectedItem Rid               
                _rec.RecordState = "D";

                SetStockSalesItemRt _setRt = new SetStockSalesItemRt();
                GetStockSalesItemResult[] _dtlLst = new GetStockSalesItemResult[1];
                _dtlLst[0] = _rec;
                _setRt.pLst = _dtlLst;
                _setRt.pAgentCodeIn = UcAgentVM.wAgentCodeIn ?? "";
                _setRt.bMainCompNo = LoginInfo.wCompMainNo;
                _setRt.pCompNo = LoginInfo.wCompNo;
                _setRt.bIp = LoginInfo.wCurrentIp;
                SetStockSalesItemRp _setRp = _repository.SetStockSalesItem(_setRt);
                if (!_setRp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Stock Sales Item Details - Process Item Lot No", ParamIn.bActionType.ToString(), _setRp.msg));
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Stock Sales Item Details - Process Item Lot No", ex.Message));
            } finally {
                IsBusy = false;
            }
        }
    }
}
