using CRM.Inventory.InventoryService;
using CRM.Inventory.Service;
using CRM.Inventory.View;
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
using System.ComponentModel;
using System.Linq;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;

namespace CRM.Inventory.ViewModel {

    /// <summary>
    /// CRM > 庫存 > 供應商記錄 
    /// </summary>
    public class StockAdjustmentDtlViewModel : ViewModelBase {
        public override void Cleanup() {
            if (_UcUserVM != null) {
                _UcUserVM.PropertyChanged -= _UcUserVM_PropertyChanged;
                _UcUserVM.Cleanup();
                _UcUserVM = null;
            }
            //if (__UcPagerVM != null) {
            //    __UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
            //    __UcPagerVM.Cleanup();
            //}
            base.Cleanup();

            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<StockAdjustmentDtlViewModel>(TypeKey);
            /**************************************************************/
        }

        #region private properties
        private IInventoryRepository _repository;
        private string __orgWarehouse = "";
        private bool isReadOnly = false;
        #endregion private properties

        #region Original Data
        private string _originalHouseName;
        private long _originalUcUserVMAgentCodeIn;
        private DateTime? _originalwAdjustDt;
        private string _originalwRemark;
        private ObservableCollection<GetStockAdjustmentDtlLstResult> _originalStockAdjustmentDtlLstData;
        #endregion

        public StockAdjustmentDtlViewModel(IInventoryRepository pRepository) {
            _repository = pRepository;
        }
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.STOCKADJUSTMENTDTL;
            ModuleTitle = "STOCKADJUSTMENTDTL";
            TitleName = Lang.typeSTOCKADJUSTMENTDTL_Core;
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

        private string _SelectedAdjustmentStatus;
        public string SelectedAdjustmentStatus {
            get { return this._SelectedAdjustmentStatus; }
            set {
                Set(() => SelectedAdjustmentStatus, ref _SelectedAdjustmentStatus, value);
            }
        }

        private string _SelectedStatus;
        public string SelectedStatus {
            get { return this._SelectedStatus; }
            set {
                Set(() => SelectedStatus, ref _SelectedStatus, value);
            }
        }

        private Provider.WarehouseSuggestionProvider __WarehouseProvider;
        public Provider.WarehouseSuggestionProvider WarehouseProvider {
            get { return __WarehouseProvider; }
            set { Set(() => WarehouseProvider, ref __WarehouseProvider, value); }
        }

        private ObservableCollection<Option> __AdjWarehouseLst;
        public ObservableCollection<Option> AdjWarehouseLst {
            get { return this.__AdjWarehouseLst; }
            set {
                Set(() => AdjWarehouseLst, ref __AdjWarehouseLst, value);
                if (value != null) {
                    this.WarehouseProvider = new Provider.WarehouseSuggestionProvider(value?.Select(warehouseLst => new Option { Key = warehouseLst.Key, Title = warehouseLst.Title }).ToList());
                }
            }
        }
        private List<GetWarehouseLstResult> __WarehouseLstResultData;
        public List<GetWarehouseLstResult> WarehouseLstResultData {
            get { return __WarehouseLstResultData; }
            set {
                Set(() => WarehouseLstResultData, ref __WarehouseLstResultData, value);
                RaisePropertyChanged("GetWarehouseLstResultData");
            }
        }

        private string _SelectedWarehouse;
        public string SelectedWarehouse {
            get { return this._SelectedWarehouse; }
            set {
                Set(() => SelectedWarehouse, ref _SelectedWarehouse, value);
            }
        }
        private string _HouseName;
        public string HouseName {
            get { return this._HouseName; }
            set {
                Set(() => HouseName, ref _HouseName, value);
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

        private ObservableCollection<Option> __AdjustmentStatusLst;
        public ObservableCollection<Option> AdjustmentStatusLst {
            get { return this.__AdjustmentStatusLst; }
            set {
                Set(() => StatusLst, ref __AdjustmentStatusLst, value);
                Set(() => AdjustmentStatusLst, ref __AdjustmentStatusLst, value);
                RaisePropertyChanged("AdjustmentStatusLst");
            }
        }

        private ObservableCollection<Option> _warehouseLst;
        public ObservableCollection<Option> WarehouseLst {
            get { return this._warehouseLst; }
            set {
                Set(() => WarehouseLst, ref _warehouseLst, value);
                RaisePropertyChanged("WarehouseLst");
            }
        }

        private long _StockAdjustmentRid;
        public long StockAdjustmentRid {
            get { return this._StockAdjustmentRid; }
            set {
                Set(() => StockAdjustmentRid, ref _StockAdjustmentRid, value);

            }
        }

        private ActionInventoryStockAdjustmentRt __ActionInventoryStockAdjustmentData;
        public ActionInventoryStockAdjustmentRt ActionInventoryStockAdjustmentData {
            get {
                if (__ActionInventoryStockAdjustmentData == null) {
                    __ActionInventoryStockAdjustmentData = new ActionInventoryStockAdjustmentRt() { bIp = LoginInfo.wCurrentIp };
                }
                return __ActionInventoryStockAdjustmentData;
            }
            set {
                Set(() => ActionInventoryStockAdjustmentData, ref __ActionInventoryStockAdjustmentData, value);
            }
        }

        private GetStockAdjustmentResult __StockAdjustmentResultData;
        public GetStockAdjustmentResult StockAdjustmentResultData {
            get { return __StockAdjustmentResultData; }
            set {
                Set(() => StockAdjustmentResultData, ref __StockAdjustmentResultData, value);
                RaisePropertyChanged("GetStockAdjustmentResultData");
            }
        }

        private ObservableCollection<GetStockAdjustmentLstResult> __StockAdjustmentLstData;
        public ObservableCollection<GetStockAdjustmentLstResult> StockAdjustmentLstData {
            get { return __StockAdjustmentLstData; }
            set { Set(() => StockAdjustmentLstData, ref __StockAdjustmentLstData, value); }
        }

        private ObservableCollection<GetStockAdjustmentDtlLstResult> __StockAdjustmentDtlLstData;
        public ObservableCollection<GetStockAdjustmentDtlLstResult> StockAdjustmentDtlLstData {
            get { return __StockAdjustmentDtlLstData; }
            set {
                Set(() => StockAdjustmentDtlLstData, ref __StockAdjustmentDtlLstData, value);
                RaisePropertyChanged("StockAdjustmentDtlLstData");
            }
        }

        private bool __IsEnable_Details;
        public bool IsEnable_Details {
            get { return __IsEnable_Details; }
            set {
                Set(() => IsEnable_Details, ref __IsEnable_Details, value);
            }
        }

        private bool __IsEnable_Warehouse;
        public bool IsEnable_Warehouse {
            get { return __IsEnable_Warehouse; }
            set {
                Set(() => IsEnable_Warehouse, ref __IsEnable_Warehouse, value);
            }
        }

        private Visibility __IsVisEditMode;
        public Visibility IsVisEditMode {
            get { return __IsVisEditMode; }
            set {
                Set(() => IsVisEditMode, ref __IsVisEditMode, value);
            }
        }
        private Option __selectedhouse;
        public Option Selectedhouse {
            get { return this.__selectedhouse; }
            set {
                if (Set(() => Selectedhouse, ref __selectedhouse, value)) {
                    SelectedWarehouse = value != null ? value.Key : string.Empty;
                    if (!IsInitState && StockAdjustmentDtlLstData != null && StockAdjustmentDtlLstData.Count > 0) {
                        foreach (var item in StockAdjustmentDtlLstData) {
                            DelRecord(item);
                        }
                        LoadStockAdjustment(StockAdjustmentRid);
                        LoadDtlLstData(StockAdjustmentRid);
                    }
                }
            }
        }

        #region NewCommand
        private ICommand __newDtlCmd;
        public ICommand NewDtlCmd {
            get {
                if (__newDtlCmd == null) {
                    __newDtlCmd = new RelayCommand(() => NewItemDtl());
                }
                return __newDtlCmd;
            }
        }
        private void NewItemDtl() {
            /*
            if (__orgWarehouse != SelectedWarehouse) {
                ShowMessage(DialogType.Caution, Lang.msg_saveFirst_WarehouseChanged);
                return;
            }
            
            ModelBase _param = new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.STOCKADJUSTMENTDTL };
            _param.bPageActionType = "StockAdjustmentDetail";
            _param.bData = StockAdjustmentResultData;
            _param.bRowID = StockAdjustmentRid;
            CreatePopup(typeof(StockAdjustmentItemDtlView), "", _param, true, ActionType.INSERT, true, false);
            LoadDtlLstData(StockAdjustmentRid);
            */

            if (string.IsNullOrEmpty(SelectedWarehouse)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtWarehouse)));
                return;
            }
            StockAdjustmentResultData.wWarehouseRid = Func.ConvertStringToInt64(SelectedWarehouse);

            // Keep exist Currrent Data
            GetStockAdjustmentResult[] _lst = new GetStockAdjustmentResult[1];
            _lst[0] = StockAdjustmentResultData;
            ActionInventoryStockAdjustmentData.pLst = _lst;
            ModelBase _param = new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.STOCKADJUSTMENTDTL };
            _param.bPageActionType = "StockAdjustmentDetail";
            _param.bData = ActionInventoryStockAdjustmentData;           // StockAdjustmentResultData;
            _param.bRowID = StockAdjustmentRid;
            CreatePopup(typeof(StockAdjustmentItemDtlView), "", _param, true, ActionType.INSERT, true, false);

            if (_param.bData is ActionInventoryStockAdjustmentRt && !string.IsNullOrEmpty(_param.bType) && _param.bType == "SAVE") {
                ActionInventoryStockAdjustmentData = (ActionInventoryStockAdjustmentRt)_param.bData;
            }
            LoadDtlLstData(StockAdjustmentRid);
        }
        #endregion

        #region EditCommand
        private ICommand __editGrid;
        public ICommand editGrid {
            get {
                if (__editGrid == null) {
                    __editGrid = new RelayCommand<object>((param) => EditItemDtl(param));
                }
                return __editGrid;
            }
        }
        private void EditItemDtl(object pRecord) {
            /*if (__orgWarehouse != SelectedWarehouse) {
                ShowMessage(DialogType.Caution, Lang.msg_saveFirst_WarehouseChanged);
                return;
            }
            GetStockAdjustmentDtlLstResult result = pRecord as GetStockAdjustmentDtlLstResult;
            ModelBase _param = new ModelBase() { bRowID = result.RowID, bData = StockAdjustmentResultData, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.STOCKADJUSTMENTDTL };
            CreatePopup(typeof(StockAdjustmentItemDtlView), "", _param, true, ActionType.UPDATE, true, false);
            LoadDtlLstData(StockAdjustmentRid);
            */

            // Checking
            if (string.IsNullOrEmpty(SelectedWarehouse)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtWarehouse)));
                return;
            }

            StockAdjustmentResultData.wWarehouseRid = Func.ConvertStringToInt64(SelectedWarehouse);
            GetStockAdjustmentResult[] _lst = new GetStockAdjustmentResult[1];
            _lst[0] = StockAdjustmentResultData;
            ActionInventoryStockAdjustmentData.pLst = _lst;
            GetStockAdjustmentDtlLstResult result = pRecord as GetStockAdjustmentDtlLstResult;
            StockAdjustmentResultData.wWarehouseRid = Func.ConvertStringToInt64(SelectedWarehouse);

            ModelBase _param = new ModelBase() { bRowID = result.RowID, bData = ActionInventoryStockAdjustmentData, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.STOCKADJUSTMENTDTL };
            CreatePopup(typeof(StockAdjustmentItemDtlView), "", _param, true, ActionType.UPDATE, true, false);

            if (_param.bData is ActionInventoryStockAdjustmentRt && !string.IsNullOrEmpty(_param.bType) && _param.bType == "SAVE") {
                ActionInventoryStockAdjustmentData = (ActionInventoryStockAdjustmentRt)_param.bData;
            }
            LoadDtlLstData(StockAdjustmentRid);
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
            DelRecord(pRecord);
            LoadStockAdjustment(StockAdjustmentRid);
            LoadDtlLstData(StockAdjustmentRid);
        }

        #region Action buttons
        public override void Run_Ext1Command() {
            switch (Ext1ActionType) {
                case "COMPLETE":
                    SelectedAdjustmentStatus = "COMPLETE";
                    Set_CommandEnable(CommandLst.Ext1Command, false);
                    Set_CommandEnable(CommandLst.Ext2Command, false);
                    Set_CommandEnable(CommandLst.AddCommand, false);
                    break;
            }
        }
        #endregion

        public override void Run_Ext2Command() {
            switch (Ext2ActionType) {
                case "CANCEL":
                    SelectedAdjustmentStatus = "CANCEL";
                    Set_CommandEnable(CommandLst.Ext1Command, false);
                    Set_CommandEnable(CommandLst.Ext2Command, false);
                    Set_CommandEnable(CommandLst.AddCommand, false);
                    break;
            }
        }
        public override void Run_AddCommand() {
            NewItemDtl();
            base.Run_AddCommand();
        }

        public override void Run_DelCommand() {
            try {
                StockAdjustmentResultData.RecordState = Utils.ParseActionType(ActionType.DELETE).ToString();
                StockAdjustmentResultData.wUpdBy = (long)base.UpdateUserRid;

                SetStockAdjustmentRt _rt = new SetStockAdjustmentRt();
                GetStockAdjustmentResult[] _lst = new GetStockAdjustmentResult[1];
                _lst[0] = StockAdjustmentResultData;
                _rt.pLst = _lst;
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bIp = LoginInfo.wCurrentIp;

                SetStockAdjustmentRp _rp = _repository.SetStockAdjustment(_rt);
                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Stock Adjustment Details", ParamIn.bActionType.ToString(), _rp.msg));
                } else {
                    base.Run_DelCommand();
                    base.Run_CloseCommand();
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "StockAdjustment Details", ParamIn.bActionType.ToString(), ex.Message));
            }
        }
        #endregion

        #region CloseCommand
        public override bool Before_CloseCommand() {
            IsDirty = !CompareOriginalData();
            bool flag = base.Before_CloseCommand();
            if (!flag) {
                Run_Base_Command(CommandLst.SaveCommand);
                return flag;
            } else {
                return true;
            }
        }
        #endregion

        #region ListViewExportAllCommand
        public override void Run_ListViewExportAllCommand(object pListView) {
            this.IsBusy = true;

            var list = this.LoadDtlLstData(StockAdjustmentRid, 1, int.MaxValue);
            if (list?.Any() == true) {
                ExportToExcel.ExportFromListView<GetStockAdjustmentDtlLstResult>(pListView as ListView, list);
            }

            base.Run_ListViewExportAllCommand(pListView);

            this.IsBusy = false;
        }
        #endregion


        //#region ProcessAction
        //public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
        //    switch (pActionType) {
        //        case "DELETE":
        //            DelRecord(pParam.bData);
        //            LoadStockAdjustment(StockAdjustmentRid);
        //            LoadDtlLstData(StockAdjustmentRid);
        //            break;
        //    }
        //}
        //#endregion
        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            Set_CommandEnable(CommandLst.ResetCommand, false);
            Set_CommandEnable(CommandLst.AddCommand, true);
            Set_CommandEnable(CommandLst.DelCommand, false);
            //Set_CommandEnable(CommandLst.SaveCommand, true);            
            IsEnable_Warehouse = true;
            IsVisEditMode = Visibility.Visible;
            StockAdjustmentResultData = new GetStockAdjustmentResult();

            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                if (ParamIn.bRowID > 0) {
                    LoadStockAdjustment(ParamIn.bRowID);
                    LoadDtlLstData(ParamIn.bRowID);
                    StockAdjustmentRid = ParamIn.bRowID;
                } else {
                    StockAdjustmentResultData.wStatus = 'A';
                }
                IsEnable_Warehouse = SelectedAdjustmentStatus == "OPEN" ? true : false;
            } else {
                StockAdjustmentResultData.wStatus = 'A';
                SelectedStatus = "A";
                SelectedAdjustmentStatus = "OPEN";
                SelectedWarehouse = "0";
                StockAdjustmentResultData.wAdjustDt = Utils.Now;
                StockAdjustmentResultData.wRemarks = "";
                IsEnable_Details = true;
                IsEnable_Warehouse = true;
            }
            LoadStatus();
            LoadAdjustmentStatus();
            LoadWarehouse();
            if (WarehouseLst != null && WarehouseLst.Count > 0 && SelectedWarehouse != null && SelectedWarehouse != "0") {
                Selectedhouse = WarehouseLst.Where(obj => obj.Key == SelectedWarehouse).FirstOrDefault();
            }
            Set_CommandEnable(CommandLst.DelCommand, this.CanDelete &&
                (string.Equals(StockAdjustmentResultData.wStatus.ToString(), "A", StringComparison.OrdinalIgnoreCase)) && StockAdjustmentResultData.wAdjustmentStatus != "COMPLETE");

            // If Not Current Department Login (Read Only)
            if (ParamIn.bActionType == ActionType.UPDATE && (WarehouseLstResultData.Where(x => x.RowID == Func.ConvertStringToInt64(SelectedWarehouse)).Select(s => s.wDepartmentCode).FirstOrDefault() != LoginInfo.wDept)) {
                Set_CommandEnable(CommandLst.SaveCommand, false);
                Set_CommandEnable(CommandLst.AddCommand, false);
                Set_CommandEnable(CommandLst.DelCommand, false);
                Set_CommandEnable(CommandLst.Ext1Command, false);
                Set_CommandEnable(CommandLst.Ext2Command, false);

                IsEnable_Details = false;
                isReadOnly = true;
            }

            if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                if (WarehouseLstResultData.Where(x => x.wCounterRid == LoginInfo.wServiceCounterRid && x.wDepartmentCode == LoginInfo.wDept && x.wIsDefault == 'Y').Any()) {
                    SelectedWarehouse = WarehouseLstResultData.Where(x => x.wCounterRid == LoginInfo.wServiceCounterRid && x.wDepartmentCode == LoginInfo.wDept && x.wIsDefault == 'Y').Select(s => s.RowID).FirstOrDefault().ToString();
                    if (WarehouseLst != null && WarehouseLst.Count > 0 && !string.IsNullOrEmpty(SelectedWarehouse)) {
                        Selectedhouse = WarehouseLst.Where(obj => obj.Key == SelectedWarehouse).FirstOrDefault();
                    }
                }
            }

            IsInitState = false;
            SetOriginalData();
            base.Preload();
        }

        private void LoadStockAdjustment(long pRowID) {
            try {
                if (IsInitState) {
                    GetStockAdjustmentRt _rt = new GetStockAdjustmentRt() {
                        pRowID = pRowID,
                        bIp = LoginInfo.wCurrentIp
                    };
                    GetStockAdjustmentRp _u = _repository.GetStockAdjustment(_rt);
                    if (_u.msg == "OK") {
                        if (_u.wRecordCount > 0) {
                            GetStockAdjustmentResult[] _lst = _u.wLst;
                            StockAdjustmentResultData = _lst.FirstOrDefault();
                            StockAdjustmentRid = _lst.FirstOrDefault().RowID;
                            SelectedAdjustmentStatus = StockAdjustmentResultData.wAdjustmentStatus;
                            SelectedStatus = StockAdjustmentResultData.wStatus.ToString();
                            SelectedWarehouse = StockAdjustmentResultData.wWarehouseRid.ToString();
                            if (WarehouseLst != null && WarehouseLst.Count > 0 && SelectedWarehouse != null) {
                                Selectedhouse = WarehouseLst.Where(obj => obj.Key == SelectedWarehouse).FirstOrDefault();
                            }
                            UcUserVM.SetUsrData(StockAdjustmentResultData.wApprovalByRid);
                            __orgWarehouse = SelectedWarehouse;

                            IsEnable_Details = true;
                            if (SelectedAdjustmentStatus == "OPEN" && SelectedStatus == "A") {
                                var uriSourceCP1 = new Uri(@"/RollsMary.Share;Component/Resources/images/payment_confirmation.png", UriKind.Relative);
                                ImageSourceExt1 = new System.Windows.Media.Imaging.BitmapImage(uriSourceCP1);
                                LabelExt1 = Lang.global_txtComplete;
                                Ext1ActionType = "COMPLETE";
                                Set_CommandVisibilty(CommandLst.Ext1Command);
                                Set_CommandEnable(CommandLst.Ext1Command, true);

                                // Cancel button
                                var uriSourceCL = new Uri(@"/RollsMary.Share;Component/Resources/images/cancel_booking.png", UriKind.Relative);
                                ImageSourceExt2 = new System.Windows.Media.Imaging.BitmapImage(uriSourceCL);
                                LabelExt2 = Lang.action_CANCELLED_type;
                                Ext2ActionType = "CANCEL";
                                Set_CommandVisibilty(CommandLst.Ext2Command);
                                Set_CommandEnable(CommandLst.Ext2Command, true);

                                Set_CommandEnable(CommandLst.AddCommand, true);
                            } else {
                                Set_CommandEnable(CommandLst.SaveCommand, false);
                                Set_CommandEnable(CommandLst.AddCommand, false);
                                IsEnable_Details = false;
                            }

                            // Load to Memory
                            ActionInventoryStockAdjustmentData.pLst = _lst;
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                    }
                } else {                        // Get from Memory
                    StockAdjustmentDtlLstData = new ObservableCollection<GetStockAdjustmentDtlLstResult>();
                    if (ActionInventoryStockAdjustmentData.pDtlLst?.Any() == true) {
                        StockAdjustmentDtlLstData = new ObservableCollection<GetStockAdjustmentDtlLstResult>(ActionInventoryStockAdjustmentData.pDtlLst.Where(q => q.RecordState != "D").ToList());
                    }
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
        }

        private void LoadDtlLstData(long pRowID) {
            this.IsBusy = true;
            if (IsInitState) {
                var list = this.LoadDtlLstData(pRowID, 1, int.MaxValue);
                if (list?.Any() == true) {
                    StockAdjustmentDtlLstData = new ObservableCollection<GetStockAdjustmentDtlLstResult>(list);
                    StockAdjustmentDtlLstData.ToList().ForEach(fe => fe.wIsEnableDel = (ActionInventoryStockAdjustmentData.pLst.Select(s => s.wAdjustmentStatus).FirstOrDefault() == "OPEN" ? true : false));
                    //__UcPagerVM.RecordCount = StockAdjustmentDtlLstData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;

                    ActionInventoryStockAdjustmentData.pDtlLst = StockAdjustmentDtlLstData.ToArray();
                    List<GetStockAdjustmentItemLstResult> _itemlst = new List<GetStockAdjustmentItemLstResult>();

                    foreach (GetStockAdjustmentDtlLstResult _rc in StockAdjustmentDtlLstData.ToList()) {
                        GetStockAdjustmentItemLstRp _rp = _repository.GetStockAdjustmentItemLst(new GetStockAdjustmentItemLstRt { pStockAdjustmentDtlRid = _rc.RowID, pLang = LoginInfo.wUsrSysLang, pStatus = 'A', pPageNum = 1, pPageSize = int.MaxValue, bIp = LoginInfo.wCurrentIp });
                        if (_rp != null && _rp.wLst.Count() > 0) {
                            foreach (GetStockAdjustmentItemLstResult _itemRec in _rp.wLst.ToList()) {
                                _itemlst.Add(_itemRec);
                            }
                        }
                    }

                    ActionInventoryStockAdjustmentData.pItemLst = _itemlst.ToArray();

                } else {
                    if (StockAdjustmentDtlLstData != null)
                        StockAdjustmentDtlLstData.Clear();

                    //__UcPagerVM.RecordCount = 0;
                }

                //if (StockAdjustmentDtlLstData != null && StockAdjustmentDtlLstData.Count() > 0) {
                //    IsEnable_Warehouse = false;
                //}

            } else {                        // Get from Memory
                StockAdjustmentDtlLstData = new ObservableCollection<GetStockAdjustmentDtlLstResult>();
                if (ActionInventoryStockAdjustmentData.pDtlLst?.Any() == true) {
                    StockAdjustmentDtlLstData = new ObservableCollection<GetStockAdjustmentDtlLstResult>(ActionInventoryStockAdjustmentData.pDtlLst.Where(q => q.RecordState != "D").ToList());
                }
            }

            this.IsBusy = false;
        }

        private GetStockAdjustmentDtlLstResult[] LoadDtlLstData(long pRowID, int pageNum, int pageSize) {
            try {
                GetItemLstRp _itemRp = _repository.GetItemLst(new GetItemLstRt() { pName = "", pIsSerialItem = ' ', pStatus = ' ', pBarcode = "", pCategoryRid = 0, pPageNum = 1, pPageSize = 999999, bIp = LoginInfo.wCurrentIp });
                GetStockAdjustmentDtlLstRt _rt = new GetStockAdjustmentDtlLstRt() {
                    pStockAdjustmentRid = pRowID,
                    pLang = LoginInfo.wUsrSysLang,
                    pStatus = 'A',
                    pPageNum = pageNum,
                    pPageSize = pageSize,
                    bIp = LoginInfo.wCurrentIp
                };
                GetStockAdjustmentDtlLstRp _u = _repository.GetStockAdjustmentDtlLst(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetStockAdjustmentDtlLstResult[] _lst = _u.wLst;
                        _u.wLst.ToList().ForEach(fe => fe.wItemName = _itemRp.wLst.Where(v => v.RowID == fe.wItemRid).Select(s => LoginInfo.wUsrSysLang == "zh-TW" ? s.wCName : s.wEName).FirstOrDefault() ?? "");
                        _u.wLst.ToList().ForEach(fe => fe.wIsEnableDel = SelectedAdjustmentStatus == "OPEN" ? true : false);

                        //StockAdjustmentDtlLstData = new ObservableCollection<GetStockAdjustmentDtlLstResult>(_lst);
                        GetStockAdjustmentDtlLstResult[] _rtn = _u.wLst;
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
            //倉庫
            if (Selectedhouse == null) {
                if (!string.IsNullOrWhiteSpace(HouseName) && WarehouseLst != null && WarehouseLst.Count > 0) {
                    if (WarehouseLst.Where(obj => obj.Title == HouseName).ToList().Count == 0) {
                        HouseName = string.Empty;
                        ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.txtWarehouse)));
                        return false;
                    } else {
                        Selectedhouse = WarehouseLst.Where(dl => dl.Title == HouseName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(HouseName) && (WarehouseLst == null || WarehouseLst.Count == 0)) {
                    HouseName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.txtWarehouse)));
                    return false;
                }
            }
            if (string.IsNullOrWhiteSpace(SelectedWarehouse)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtWarehouse)));
                return false;
            } else if (StockAdjustmentResultData.wApprovalByRid == 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtApprovePerson)));
                return false;
            } else if (StockAdjustmentResultData.wAdjustDt == default(DateTime) || StockAdjustmentResultData.wAdjustDt == null) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wAdjustDt)));
                return false;
            } else if (string.IsNullOrWhiteSpace(SelectedAdjustmentStatus)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wAdjustmentStatus)));
                return false;
            } else if (string.IsNullOrWhiteSpace(SelectedStatus)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wStatus)));
                return false;
            }
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            try {
                bool isNoError = SaveResults();
                IsVisEditMode = Visibility.Visible;
                if (isNoError) {
                    if (ParamIn.bActionType == ActionType.INSERT) {
                        ParamIn.bActionType = ActionType.UPDATE;
                    }
                    //    LoadAdjustmentStatus();
                    //    LoadStockAdjustment(StockAdjustmentRid);
                    //} else {
                    Run_CloseCommand();
                    //}
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "StockAdjustment Detail", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }
        #region UcPagerVM
        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    LoadDtlLstData(StockAdjustmentRid);
                    break;
            }
        }
        #endregion


        private bool SaveResults() {
            try {
                if ((base.UpdateUserRid ?? 0) == 0) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1}", "Stock Adjustment Details - Missing UpdateUserRid", ParamIn.bActionType.ToString()));
                    return false;
                }
                StockAdjustmentResultData.RowID = StockAdjustmentRid;
                StockAdjustmentResultData.wStatus = Convert.ToChar(SelectedStatus);
                StockAdjustmentResultData.wAdjustmentStatus = SelectedAdjustmentStatus;
                StockAdjustmentResultData.RecordState = Utils.ParseActionType(ParamIn.bActionType).ToString();
                StockAdjustmentResultData.wWarehouseRid = long.Parse(SelectedWarehouse);
                if (ParamIn.bActionType == ActionType.INSERT) {
                    StockAdjustmentResultData.wCrtBy = (long)base.UpdateUserRid;
                }
                StockAdjustmentResultData.wUpdBy = (long)base.UpdateUserRid;
                ActionInventoryStockAdjustmentRt _rt = new ActionInventoryStockAdjustmentRt();
                GetStockAdjustmentResult[] _lst = new GetStockAdjustmentResult[1];
                _lst[0] = StockAdjustmentResultData;
                _rt.pLst = _lst;
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.pDtlLst = ActionInventoryStockAdjustmentData.pDtlLst;
                _rt.pItemLst = ActionInventoryStockAdjustmentData.pItemLst;
                _rt.bIp = LoginInfo.wCurrentIp;

                ActionInventoryStockAdjustmentRp _rp = _repository.ActionInventoryStockAdjustment(_rt);
                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Stock Adjustment Details", ParamIn.bActionType.ToString(), _rp.msg));
                    return false;
                } else {
                    if (_rp != null && _rp.wLst.Count() > 0) {
                        StockAdjustmentResultData.RowID = _rp.wLst.FirstOrDefault().RowID;
                        StockAdjustmentRid = _rp.wLst.FirstOrDefault().RowID;
                    }
                    SetOriginalData();
                    ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "StockAdjustment Details", ParamIn.bActionType.ToString(), ex.Message));
                return false;
            }
            return true;
        }
        #endregion
        #region UC
        private RollsMary.Base.ViewModel.UserControls.UcUserViewModel _UcUserVM;
        public RollsMary.Base.ViewModel.UserControls.UcUserViewModel UcUserVM {
            get {
                //Load when using control
                if (_UcUserVM == null) {
                    _UcUserVM = new RollsMary.Base.ViewModel.UserControls.UcUserViewModel();
                    _UcUserVM.PropertyChanged += _UcUserVM_PropertyChanged;
                }
                return _UcUserVM;
            }
        }

        private void _UcUserVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            if (e.PropertyName == "wUsrRid") {
                if (StockAdjustmentResultData != null) {
                    StockAdjustmentResultData.wApprovalByRid = _UcUserVM.wUsrRid ?? 0;
                }
            }

            //if (e.PropertyName == "UsrDataIndex") {
            //    if (DepartmentLst != null) {
            //        var _q = DepartmentLst.Where(q => q.Key == _UcUserVM.wDeptCd);
            //        if (_q.Any()) {
            //            ContactTranUsrResultData.wDeptCd = _UcUserVM.wDeptCd;
            //        }
            //    }
            //}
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

        private void LoadAdjustmentStatus() {
            IsBusy = true;
            try {
                string _scopeType = "STATE";
                string _processType = "INVENTORY_ADJUSTMENT";
                ObservableCollection<Option> _lst = new ObservableCollection<Option>();
                GetProcessLstRp _rp = _repository.GetProcessLst(new GetProcessLstRt() { pScopeType = _scopeType, pProcessType = _processType, bIp = LoginInfo.wCurrentIp });
                // add current status
                //_lst.Add(new Option { Title = RollsMary.Share.Utils.GetLangByKey(_processType + "_" + SelectedAdjustmentStatus), Key = SelectedAdjustmentStatus });
                _lst.Add(new Option { Title = SysInfo.mCRMDBLookup.Where(x => x.wType.Equals(_processType) && x.wCode.Equals(SelectedAdjustmentStatus)).FirstOrDefault().wTitle, Key = SelectedAdjustmentStatus });

                if (ParamIn.bActionType == ActionType.UPDATE) {
                    if (_rp != null && _rp.wLst.Count() > 0) {
                        foreach (GetProcessLst_InventoryResult result in _rp.wLst.Where(q => q.wPreviousStepValue == SelectedAdjustmentStatus).ToList())
                            //_lst.Add(new Option { Title = RollsMary.Share.Utils.GetLangByKey(_processType + "_" + result.wCurrectStepValue), Key = result.wCurrectStepValue });
                            _lst.Add(new Option { Title = SysInfo.mCRMDBLookup.Where(x => x.wType.Equals(_processType) && x.wCode.Equals(result.wCurrectStepValue)).FirstOrDefault().wTitle, Key = result.wCurrectStepValue });
                    }
                }
                /*
                if (ParamIn.bActionType == ActionType.UPDATE) {
                    if (_rp != null && _rp.wLst.Count() > 0) {
                        foreach (GetProcessLst_InventoryResult result in _rp.wLst.ToList())
                            _lst.Add(new Option { Title = RollsMary.Share.Utils.GetLangByKey(_processType + "_" + result.wCurrectStepValue), Key = result.wCurrectStepValue });
                    }
                }*/
                AdjustmentStatusLst = _lst;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadWarehouse() {
            IsBusy = true;
            try {
                GetWarehouseLstRt _rt = new GetWarehouseLstRt() {
                    pRowID = 0,
                    pName = string.Empty,
                    pDepartmentCode = string.Empty,
                    pCounterRid = 0,
                    pIsDefault = ' ',
                    pWarehouseRidXML = null,
                    pStatus = 'A',
                    pPageNum = 1,
                    pPageSize = 999,
                    bLangCd = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };
                GetWarehouseLstRp _u = _repository.GetWarehouseLst(_rt);
                if (_u.msg == "OK") {
                    ObservableCollection<Option> warehouseList = new ObservableCollection<Option>();

                    WarehouseLstResultData = new List<GetWarehouseLstResult>();

                    //warehouseList.Add(new Option { Title = "", Key = "" });
                    if (_u.wRecordCount > 0) {
                        GetWarehouseLstResult[] _lst = _u.wLst;
                        //foreach (GetWarehouseLstResult result in _lst) {
                        foreach (GetWarehouseLstResult result in _u.wLst.Where(q => (q.wStatus == 'A' || q.RowID == Func.ConvertStringToInt64(SelectedWarehouse)) && ((ParamIn.bActionType == ActionType.UPDATE && q.RowID == Func.ConvertStringToInt64(SelectedWarehouse)) || (q.wDepartmentCode == LoginInfo.wDept && q.wCounterRid == LoginInfo.wServiceCounterRid))).ToList()) {
                            WarehouseLstResultData.Add(result);
                            warehouseList.Add(new Option { Title = LoginInfo.wUsrSysLang.ToLower() == "en-gb" ? result.wEName : result.wCName, Key = result.RowID.ToString() });
                        }
                    }
                    AdjWarehouseLst = warehouseList;
                    WarehouseLst = warehouseList;
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        #region Del Record
        private void DelRecord(object pRecord) {
            IsBusy = true;
            try {
                GetStockAdjustmentDtlLstResult _result = pRecord as GetStockAdjustmentDtlLstResult;

                // Details
                if (ActionInventoryStockAdjustmentData.pDtlLst != null) {
                    foreach (GetStockAdjustmentDtlLstResult _rc in ActionInventoryStockAdjustmentData.pDtlLst.Where(q => q.RowID == _result.RowID).ToList()) {
                        _rc.RecordState = "D";
                    }
                }

                // Items List
                if (ActionInventoryStockAdjustmentData.pItemLst != null) {
                    foreach (GetStockAdjustmentItemLstResult _rc in ActionInventoryStockAdjustmentData.pItemLst.Where(q => q.wStockAdjustmentDtlRid == _result.RowID).ToList()) {
                        _rc.RecordState = "D";
                    }
                }

                /* GetStockAdjustmentDtlLstResult _result = pRecord as GetStockAdjustmentDtlLstResult;
                 _result.wUpdBy = (long)base.UpdateUserRid;
                 _result.RecordState = "D";

                 SetStockAdjustmentDtlRt _setRt = new SetStockAdjustmentDtlRt();
                 GetStockAdjustmentDtlResult[] _lst = new GetStockAdjustmentDtlResult[1];
                 _lst[0] = Utils.CastWithPropertyNames<GetStockAdjustmentDtlResult>(_result);
                 _setRt.pLst = _lst;
                 _setRt.bMainCompNo = LoginInfo.wCompMainNo;

                 SetStockAdjustmentDtlRp _setRp = _repository.SetStockAdjustmentDtl(_setRt);

                 if (!_setRp.msg.Equals("OK")) {
                     ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Stock Adjustment Details - Delete", ParamIn.bActionType.ToString(), _setRp.msg));
                 } else {
                     ShowMessage(DialogType.Information, Lang.Msg_DelSuccess);
                 }*/
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Stock Adjustment Details - Delete", ex.Message));
            } finally {
                IsBusy = false;
            }
        }
        #endregion

        #region Set/Compare Original Data
        private void SetOriginalData() {
            _originalStockAdjustmentDtlLstData = new ObservableCollection<GetStockAdjustmentDtlLstResult>();
            _originalHouseName = Selectedhouse?.Key;
            _originalUcUserVMAgentCodeIn = UcUserVM?.wUsrRid ?? 0;
            _originalwAdjustDt = StockAdjustmentResultData?.wAdjustDt;
            _originalwRemark = StockAdjustmentResultData?.wRemarks;
            if (StockAdjustmentDtlLstData != null) {
                foreach (var item in StockAdjustmentDtlLstData) {
                    var p = (GetStockAdjustmentDtlLstResult)RollsMary.Share.Utils.CloneObject(item);
                    _originalStockAdjustmentDtlLstData.Add(p);
                }
            } else {
                _originalStockAdjustmentDtlLstData = new ObservableCollection<GetStockAdjustmentDtlLstResult>();
            }
        }
        private bool CompareOriginalData() {
            if (_originalHouseName != Selectedhouse?.Key)
                return false;
            if (_originalUcUserVMAgentCodeIn != UcUserVM?.wUsrRid)
                return false;
            if (_originalwAdjustDt != StockAdjustmentResultData?.wAdjustDt)
                return false;
            if (_originalwRemark != StockAdjustmentResultData?.wRemarks)
                return false;
            if (_originalStockAdjustmentDtlLstData.Count != (StockAdjustmentDtlLstData?.Count ?? 0))
                return false;
            if (StockAdjustmentDtlLstData != null)
                foreach (var item in StockAdjustmentDtlLstData) {
                    foreach (var p in _originalStockAdjustmentDtlLstData) {
                        if (item.RowID == p.RowID && (item.wItemQty != p.wItemQty || item.wTotalCostHKD != p.wTotalCostHKD || item.wStatus != p.wStatus))
                            return false;
                    }
                }
            return true;
        }
        #endregion

    }

}
