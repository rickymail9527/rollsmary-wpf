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
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Input;

namespace CRM.Inventory.ViewModel {

    /// <summary>
    /// CRM > 庫存 > 貨品轉倉記錄 
    /// </summary>
    public class StockMovementDtlViewModel : ViewModelBase {
        #region Clean up
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            //if (__UcPagerVM != null) {
            //    __UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
            //    __UcPagerVM.Cleanup();
            //}
            base.Cleanup();

            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<StockMovementDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region private properties
        private IInventoryRepository _repository;
        private bool isReadOnly = false;
        private string _currentDeptCd = "";
        private long _currentServiceCounter = 0;

        #endregion private properties

        #region original data
        private GetStockMovementResult _originalStockMovementResultData;
        private UcUserViewModel _originalUcUserVM_Out;
        private UcUserViewModel _originalUcUserVM_In;
        private string _originalOuthouseName;
        private string _originalSelectedServCounter;
        private string _originalInhouseName;
        private string _originalSelectedMovementStatus;
        private string _originalSelectedStatus;
        private ObservableCollection<GetStockMovementDtlLstResult> _originalStockMovementDtlLstData;
        #endregion

        public StockMovementDtlViewModel(IInventoryRepository pRepository) {
            _repository = pRepository;
        }
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.STOCKMOVEMENTDTL;
            ModuleTitle = "STOCKMOVEMENTDTL";
            TitleName = Lang.typeSTOCKMOVEMENTDTL_Core;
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
        private UcUserViewModel __ucUserVM_Out;
        public UcUserViewModel UcUserVM_Out {
            get {
                if (__ucUserVM_Out == null) {
                    __ucUserVM_Out = new UcUserViewModel();
                    __ucUserVM_Out.PropertyChanged += __ucUserVM_Out_PropertyChanged;
                }
                return __ucUserVM_Out;
            }
        }

        private void __ucUserVM_Out_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wUsrRid":
                    if (StockMovementResultData != null) {
                        StockMovementResultData.wOutUsrRid = __ucUserVM_Out.wUsrRid ?? 0;
                    }
                    break;
                default:
                    break;
            }
            if (e.PropertyName == "wUsrRid") {

            } else if (e.PropertyName == "UsrDataIndex") {

            }
        }

        private UcUserViewModel __ucUserVM_In;
        public UcUserViewModel UcUserVM_In {
            get {
                if (__ucUserVM_In == null) {
                    __ucUserVM_In = new UcUserViewModel();
                    __ucUserVM_In.PropertyChanged += __ucUserVM_In_PropertyChanged;
                }
                return __ucUserVM_In;
            }
        }

        private void __ucUserVM_In_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wUsrRid":
                    if (StockMovementResultData != null) {
                        StockMovementResultData.wInUsrRid = __ucUserVM_In.wUsrRid ?? 0;
                    }
                    break;
                default:
                    break;
            }
            if (e.PropertyName == "wUsrRid") {

            } else if (e.PropertyName == "UsrDataIndex") {

            }
        }

        #region Command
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

        private Visibility _isShowOutUser;
        public Visibility IsShowOutUser {
            get { return _isShowOutUser; }
            set { Set(() => IsShowOutUser, ref _isShowOutUser, value); }
        }

        private Visibility _isShowInUser;
        public Visibility IsShowInUser {
            get { return _isShowInUser; }
            set { Set(() => IsShowInUser, ref _isShowInUser, value); }
        }

        private bool __IsEnableTopSection;
        public bool IsEnableTopSection {
            get { return __IsEnableTopSection; }
            set {
                Set(() => IsEnableTopSection, ref __IsEnableTopSection, value);
            }
        }

        private bool __IsEnableCtrl;
        public bool IsEnableCtrl {
            get { return __IsEnableCtrl; }
            set {
                Set(() => IsEnableCtrl, ref __IsEnableCtrl, value);
            }
        }



        private string _SelectedOutWarehouse;
        public string SelectedOutWarehouse {
            get { return this._SelectedOutWarehouse; }
            set {
                if (Set(() => SelectedOutWarehouse, ref _SelectedOutWarehouse, value)) {
                    SetChangeOutWarehouse();
                }
            }
        }

        private string _SelectedInWarehouse;
        public string SelectedInWarehouse {
            get { return this._SelectedInWarehouse; }
            set {
                Set(() => SelectedInWarehouse, ref _SelectedInWarehouse, value);
            }
        }



        private Provider.DeptSuggestionProvider __OutDepartmentProvider;
        public Provider.DeptSuggestionProvider OutDepartmentProvider {
            get { return __OutDepartmentProvider; }
            set { Set(() => OutDepartmentProvider, ref __OutDepartmentProvider, value); }
        }

        private ObservableCollection<Option> __OutDepartmentList;
        public ObservableCollection<Option> OutDepartmentList {
            get { return this.__OutDepartmentList; }
            set {
                Set(() => OutDepartmentList, ref __OutDepartmentList, value);
                if (value != null) {
                    this.OutDepartmentProvider = new Provider.DeptSuggestionProvider(value?.Select(departmentLst => new Option { Key = departmentLst.Key, Title = departmentLst.Title }).ToList());
                }
            }
        }


        private Provider.WarehouseSuggestionProvider __InWarehouseProvider;
        public Provider.WarehouseSuggestionProvider InWarehouseProvider {
            get { return __InWarehouseProvider; }
            set { Set(() => InWarehouseProvider, ref __InWarehouseProvider, value); }
        }

        private ObservableCollection<Option> __InWarehouseList;
        public ObservableCollection<Option> InWarehouseList {
            get { return this.__InWarehouseList; }
            set {
                Set(() => InWarehouseList, ref __InWarehouseList, value);
                if (value != null) {
                    this.InWarehouseProvider = new Provider.WarehouseSuggestionProvider(value?.Select(warehouseLst => new Option { Key = warehouseLst.Key, Title = warehouseLst.Title }).ToList());
                }
            }
        }

        private Provider.WarehouseSuggestionProvider __OutWarehouseProvider;
        public Provider.WarehouseSuggestionProvider OutWarehouseProvider {
            get { return __OutWarehouseProvider; }
            set { Set(() => OutWarehouseProvider, ref __OutWarehouseProvider, value); }
        }

        private ObservableCollection<Option> __OutWarehouseList;
        public ObservableCollection<Option> OutWarehouseList {
            get { return this.__OutWarehouseList; }
            set {
                Set(() => OutWarehouseList, ref __OutWarehouseList, value);
                if (value != null) {
                    this.OutWarehouseProvider = new Provider.WarehouseSuggestionProvider(value?.Select(warehouseLst => new Option { Key = warehouseLst.Key, Title = warehouseLst.Title }).ToList());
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

        private List<GetWarehouseLstResult> __AllWarehouseLstResultData;
        public List<GetWarehouseLstResult> AllWarehouseLstResultData {
            get { return __AllWarehouseLstResultData; }
            set {
                Set(() => AllWarehouseLstResultData, ref __AllWarehouseLstResultData, value);
                RaisePropertyChanged("GetWarehouseLstResultDataAll");
            }
        }

        private ObservableCollection<Option> __DepartmentLst;
        public ObservableCollection<Option> DepartmentLst {
            get { return this.__DepartmentLst; }
            set {
                Set(() => DepartmentLst, ref __DepartmentLst, value);
                RaisePropertyChanged("DepartmentLst");
            }
        }


        private ObservableCollection<Option> __InWarehouseLst;
        public ObservableCollection<Option> InWarehouseLst {
            get { return this.__InWarehouseLst; }
            set {
                Set(() => InWarehouseLst, ref __InWarehouseLst, value);
                RaisePropertyChanged("InWarehouseLst");
            }
        }

        private ObservableCollection<Option> __OutWarehouseLst;
        public ObservableCollection<Option> OutWarehouseLst {
            get { return this.__OutWarehouseLst; }
            set {
                Set(() => OutWarehouseLst, ref __OutWarehouseLst, value);
                RaisePropertyChanged("OutWarehouseLst");
            }
        }

        private string _SelectedMovementStatus;
        public string SelectedMovementStatus {
            get { return this._SelectedMovementStatus; }
            set {
                Set(() => SelectedMovementStatus, ref _SelectedMovementStatus, value);
                if (_SelectedMovementStatus == "OPEN" || _SelectedMovementStatus == "CANCEL") {
                    IsShowOutUser = Visibility.Collapsed;
                } else {
                    IsShowOutUser = Visibility.Visible;
                }

                if (_SelectedMovementStatus == "STOCK_IN") {
                    IsShowInUser = Visibility.Visible;
                } else {
                    IsShowInUser = Visibility.Collapsed;
                }

                if (_SelectedMovementStatus == "STOCK_OUT" && StockMovementResultData?.wOutDt == null) {
                    StockMovementResultData.wOutDt = DateTime.UtcNow.AddHours(8);
                }
                if (_SelectedMovementStatus == "STOCK_IN" && StockMovementResultData?.wInDt == null) {
                    StockMovementResultData.wInDt = DateTime.UtcNow.AddHours(8);
                }

                if (_SelectedMovementStatus == "STOCK_OUT" && (StockMovementResultData?.wOutUsrRid ?? 0) <= 0) {
                    UcUserVM_Out.SetUsrData(LoginInfo.wUserRid ?? 0);
                }

                if (_SelectedMovementStatus == "STOCK_IN" && (StockMovementResultData?.wInUsrRid ?? 0) <= 0) {
                    UcUserVM_In.SetUsrData(LoginInfo.wUserRid ?? 0);
                }
            }
        }

        private ObservableCollection<Option> __MovementStatusLst;
        public ObservableCollection<Option> MovementStatusLst {
            get { return this.__MovementStatusLst; }
            set {
                Set(() => MovementStatusLst, ref __MovementStatusLst, value);
                RaisePropertyChanged("MovementStatusLst");
            }
        }


        private string _SelectedStatus;
        public string SelectedStatus {
            get { return this._SelectedStatus; }
            set {
                Set(() => SelectedStatus, ref _SelectedStatus, value);
            }
        }
        private string _outhouseName;
        public string OuthouseName {
            get { return this._outhouseName; }
            set {
                Set(() => OuthouseName, ref _outhouseName, value);
            }
        }
        private string _inhouseName;
        public string InhouseName {
            get { return this._inhouseName; }
            set {
                Set(() => InhouseName, ref _inhouseName, value);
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

        private GetStockMovementResult __StockMovementResultData;
        public GetStockMovementResult StockMovementResultData {
            get { return __StockMovementResultData; }
            set {
                Set(() => StockMovementResultData, ref __StockMovementResultData, value);
                RaisePropertyChanged("GetStockMovementResultData");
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

        private ActionInventoryStockMovementRt __ActionInventoryStockMovementData;
        public ActionInventoryStockMovementRt ActionInventoryStockMovementData {
            get {
                if (__ActionInventoryStockMovementData == null) {
                    __ActionInventoryStockMovementData = new ActionInventoryStockMovementRt() { bIp = LoginInfo.wCurrentIp };
                }
                return __ActionInventoryStockMovementData;
            }
            set {
                Set(() => ActionInventoryStockMovementData, ref __ActionInventoryStockMovementData, value);
            }
        }

        private ObservableCollection<GetStockMovementDtlLstResult> __StockMovementDtlLstData;
        public ObservableCollection<GetStockMovementDtlLstResult> StockMovementDtlLstData {
            get { return __StockMovementDtlLstData; }
            set {
                Set(() => StockMovementDtlLstData, ref __StockMovementDtlLstData, value);
                RaisePropertyChanged("StockMovementDtlLstData");
            }
        }

        private ObservableCollection<GetItemLstResult> __ItemLstData;
        public ObservableCollection<GetItemLstResult> ItemLstData {
            get { return __ItemLstData; }
            set { Set(() => ItemLstData, ref __ItemLstData, value); }
        }
        private Option __selectedOuthouse;
        public Option SelectedOuthouse {
            get { return this.__selectedOuthouse; }
            set {
                Set(() => SelectedOuthouse, ref __selectedOuthouse, value);
                SelectedOutWarehouse = value != null ? value.Key : string.Empty;
            }
        }
        private Option __selectedInhouse;
        public Option SelectedInhouse {
            get { return this.__selectedInhouse; }
            set {
                Set(() => SelectedInhouse, ref __selectedInhouse, value);
                SelectedInWarehouse = value != null ? value.Key : string.Empty;
            }
        }

        private Option __SelectedServiceCounter;
        public Option SelectedServiceCounter {
            get { return this.__SelectedServiceCounter; }
            set {
                Set(() => SelectedServiceCounter, ref __SelectedServiceCounter, value);
                SelectedServCounter = value != null ? value.Key : string.Empty;
            }
        }

        private string _SelectedServCounter;
        public string SelectedServCounter {
            get { return this._SelectedServCounter; }
            set {
                Set(() => SelectedServCounter, ref _SelectedServCounter, value);
                _currentServiceCounter = Func.ConvertStringToInt64(_SelectedServCounter);
                LoadInWarehouse();
                SelectedInhouse = new Option { Key = string.Empty, Title = "" };
            }
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            Set_CommandEnable(CommandLst.ResetCommand, false);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            this.OnLoadData();
        }

        public async void OnLoadData() {

            this.IsBusy = true;

            IsVisEditMode = Visibility.Visible;
            IsEnableTopSection = true;
            isReadOnly = false;
            _currentDeptCd = "";

            IsShowOutUser = Visibility.Collapsed;
            IsShowInUser = Visibility.Collapsed;

            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                if (ParamIn.bRowID > 0) {
                    //LoadData(ParamIn.bRowID);
                    //LoadDtlLstData(ParamIn.bRowID);
                    var hasError = await this.LoadDataDetail(ParamIn.bRowID);
                    if (hasError) {
                        base.PopupClose();
                        return;
                    }
                    CurrentRid = ParamIn.bRowID;
                    //IsVisEditMode = Visibility.Visible;
                } else {
                    StockMovementResultData.wStatus = 'A';
                }
            } else {
                StockMovementResultData = new GetStockMovementResult {
                    wOutWarehouseRid = 0,
                    wInWarehouseRid = 0,
                    wInDt = null,  // DateTime.UtcNow.AddHours(8),
                    wOutDt = DateTime.UtcNow.AddHours(8),
                    wRemarks = "",
                    wMovementStatus = "OPEN",
                    wStatus = 'A'
                };
                SelectedOutWarehouse = "";
                SelectedInWarehouse = "";
                SelectedMovementStatus = StockMovementResultData.wMovementStatus;
                SelectedStatus = "A";
                IsEnableCtrl = true;
                IsDirty = true;
            }

            //LoadOutWarehouse();
            //LoadMovementStatus();
            //LoadStatus();
            //LoadDepartment();

            await this.LoadDropDownData();

            if (ParamIn.bActionType == ActionType.UPDATE) {
                _currentDeptCd = AllWarehouseLstResultData.Where(q => q.RowID == StockMovementResultData.wOutWarehouseRid).Select(s => s.wDepartmentCode).FirstOrDefault();
                _currentServiceCounter = AllWarehouseLstResultData.Where(q => q.RowID == StockMovementResultData.wOutWarehouseRid).Select(s => s.wCounterRid).FirstOrDefault();
                SelectedServCounter = _currentServiceCounter.ToString();
                if (SysInfo.mServiceCounter != null && SysInfo.mServiceCounter.Count > 0) {
                    mServiceCounterModel _rec = SysInfo.mServiceCounter.Where(q => q.RowID == _currentServiceCounter).FirstOrDefault();
                    SelectedServiceCounter = new Option { Title = _rec.wCode.Trim() + " - " + _rec.wName.Trim(), Key = _currentServiceCounter.ToString() };
                }
            } else {
                _currentDeptCd = LoginInfo.wDept;
            }

            if (ParamIn.bActionType == ActionType.UPDATE) {
                SelectedInWarehouse = StockMovementResultData.wInWarehouseRid.ToString();
                LoadInWarehouse();
                if (InWarehouseLst != null && InWarehouseLst.Count > 0 && SelectedInWarehouse != null) {
                    SelectedInhouse = InWarehouseLst.Where(obj => obj.Key == SelectedInWarehouse).FirstOrDefault();
                }
            }


            if (InWarehouseLst != null && InWarehouseLst.Count > 0 && !string.IsNullOrEmpty(SelectedInWarehouse)) {
                SelectedInhouse = InWarehouseLst.Where(obj => obj.Key == SelectedInWarehouse).FirstOrDefault();
            }
            if (OutWarehouseLst != null && OutWarehouseLst.Count > 0 && !string.IsNullOrEmpty(SelectedOutWarehouse)) {
                SelectedOuthouse = OutWarehouseLst.Where(obj => obj.Key == SelectedOutWarehouse).FirstOrDefault();
            }
            Set_CommandEnable(CommandLst.DelCommand, this.CanDelete &&
                (string.Equals(StockMovementResultData.wStatus.ToString(), "A", StringComparison.OrdinalIgnoreCase)));

            // If Not Current Department Login (Read Only)
            if (ParamIn.bActionType == ActionType.UPDATE && (WarehouseLstResultData.Where(x => x.RowID == Func.ConvertStringToInt64(SelectedOutWarehouse)).Select(s => s.wDepartmentCode).FirstOrDefault() != LoginInfo.wDept)) {
                Set_CommandEnable(CommandLst.SaveCommand, false);
                Set_CommandEnable(CommandLst.AddCommand, false);
                Set_CommandEnable(CommandLst.DelCommand, false);
                Set_CommandEnable(CommandLst.Ext1Command, false);
                Set_CommandEnable(CommandLst.Ext2Command, false);
                IsVisCtrl = Visibility.Collapsed;
                IsEnableCtrl = false;
                IsEnableTopSection = false;
                isReadOnly = true;
            }

            if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                if (WarehouseLstResultData.Where(x => x.wCounterRid == LoginInfo.wServiceCounterRid && x.wDepartmentCode == LoginInfo.wDept && x.wIsDefault == 'Y').Any()) {
                    SelectedOutWarehouse = WarehouseLstResultData.Where(x => x.wCounterRid == LoginInfo.wServiceCounterRid && x.wDepartmentCode == LoginInfo.wDept && x.wIsDefault == 'Y').Select(s => s.RowID).FirstOrDefault().ToString();
                    if (OutWarehouseLst != null && OutWarehouseLst.Count > 0 && !string.IsNullOrEmpty(SelectedOutWarehouse)) {
                        SelectedOuthouse = OutWarehouseLst.Where(obj => obj.Key == SelectedOutWarehouse).FirstOrDefault();
                    }
                }
            }

            if (SelectedMovementStatus != "OPEN") {
                IsShowOutUser = Visibility.Visible;
            }

            if (SelectedMovementStatus == "STOCK_IN") {
                IsShowInUser = Visibility.Visible;
            }

            if (SelectedMovementStatus == "STOCK_IN" || SelectedMovementStatus == "STOCK_OUT") {
                Set_CommandEnable(CommandLst.DelCommand, false);
                MovementStatusLst.Remove(MovementStatusLst.Where(x => x.Key == "CANCEL").FirstOrDefault());
            }

            IsInitState = false;
            SetOriginalData();
            base.Preload();
            this.IsBusy = false;
        }

        private void NewItemDtl() {
            if (string.IsNullOrEmpty(SelectedOutWarehouse)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wOutWarehouse)));
                return;
            }
            StockMovementResultData.wOutWarehouseRid = Func.ConvertStringToInt64(SelectedOutWarehouse);
            GetStockMovementResult[] _lst = new GetStockMovementResult[1];
            _lst[0] = StockMovementResultData;
            ActionInventoryStockMovementData.pLst = _lst;
            ModelBase _param = new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.STOCKMOVEMENTDTL };
            _param.bPageActionType = "StockMovementDetail";
            _param.bData = ActionInventoryStockMovementData;            //StockMovementResultData;
            _param.bRowID = CurrentRid;
            CreatePopup(typeof(StockMovementItemDtlView), "", _param, true, ActionType.INSERT, true, false);

            if (_param.bData is ActionInventoryStockMovementRt && !string.IsNullOrEmpty(_param.bType) && _param.bType == "SAVE") {
                ActionInventoryStockMovementData = (ActionInventoryStockMovementRt)_param.bData;
            }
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
            StockMovementResultData.wOutWarehouseRid = Func.ConvertStringToInt64(SelectedOutWarehouse);
            GetStockMovementResult[] _lst = new GetStockMovementResult[1];
            _lst[0] = StockMovementResultData;
            ActionInventoryStockMovementData.pLst = _lst;
            GetStockMovementDtlLstResult result = pRecord as GetStockMovementDtlLstResult;
            StockMovementResultData.wOutWarehouseRid = Func.ConvertStringToInt64(SelectedOutWarehouse);
            ModelBase _param = new ModelBase() { bRowID = result.RowID, bData = ActionInventoryStockMovementData, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.STOCKMOVEMENTDTL };
            CreatePopup(typeof(StockMovementItemDtlView), "", _param, true, ActionType.UPDATE, true, false);

            if (_param.bData is ActionInventoryStockMovementRt && !string.IsNullOrEmpty(_param.bType) && _param.bType == "SAVE") {
                ActionInventoryStockMovementData = (ActionInventoryStockMovementRt)_param.bData;
            }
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
            // Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord });
            DelItem(pRecord);
            LoadData(CurrentRid);
            LoadDtlLstData(CurrentRid);
        }

        public override void Run_DelCommand() {
            try {
                StockMovementResultData.wUpdBy = (long)base.UpdateUserRid;
                StockMovementResultData.RecordState = Utils.ParseActionType(ActionType.DELETE).ToString();

                SetStockMovementRt _rt = new SetStockMovementRt();
                GetStockMovementResult[] _lst = new GetStockMovementResult[1];
                _lst[0] = StockMovementResultData;
                _rt.pLst = _lst;
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bIp = LoginInfo.wCurrentIp;

                SetStockMovementRp _rp = _repository.SetStockMovement(_rt);
                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Stock Movement Details", ParamIn.bActionType.ToString(), _rp.msg));
                } else {
                    base.Run_DelCommand();
                    base.Run_CloseCommand();
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Stock Movement Details", ParamIn.bActionType.ToString(), ex.Message));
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

        #region  async Load  Data Detail
        private async Task<bool> LoadDataDetail(long pRowID) {
            bool hasError = false;
            try {
                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                        () => LoadData(pRowID),
                        () => LoadDtlLstData(pRowID));
                });
            } catch (Exception ex) {
                hasError = true;
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.txtStockMovementHist, ParamIn.bActionType.ToString(), ex.Message));
            }
            return hasError;
        }
        #endregion

        private void LoadData(long pRowID) {
            try {
                GetStockMovementRp _u = _repository.GetStockMovement(new GetStockMovementRt() {
                    pRowID = pRowID,
                    bIp = LoginInfo.wCurrentIp
                });
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetStockMovementResult[] _lst = _u.wLst;
                        StockMovementResultData = _lst.FirstOrDefault();

                        CurrentRid = _lst.FirstOrDefault().RowID;
                        SelectedOutWarehouse = StockMovementResultData.wOutWarehouseRid.ToString();
                        if (OutWarehouseLst != null && OutWarehouseLst.Count > 0 && SelectedOutWarehouse != null) {
                            SelectedOuthouse = OutWarehouseLst.Where(obj => obj.Key == SelectedOutWarehouse).FirstOrDefault();
                        }
                        UcUserVM_Out.SetUsrData(StockMovementResultData.wOutUsrRid);

                        SelectedInWarehouse = StockMovementResultData.wInWarehouseRid.ToString();
                        if (InWarehouseLst != null && InWarehouseLst.Count > 0 && SelectedInWarehouse != null) {
                            SelectedInhouse = InWarehouseLst.Where(obj => obj.Key == SelectedInWarehouse).FirstOrDefault();
                        }
                        UcUserVM_In.SetUsrData(StockMovementResultData.wInUsrRid);
                        SelectedMovementStatus = StockMovementResultData.wMovementStatus;
                        SelectedStatus = StockMovementResultData.wStatus.ToString();

                        if (SelectedMovementStatus != "OPEN") {
                            IsVisCtrl = Visibility.Collapsed;
                            IsEnableCtrl = false;
                            if (SelectedMovementStatus == "STOCK_IN") {
                                isReadOnly = true;
                                IsEnableTopSection = false;
                            }
                        } else {
                            IsVisCtrl = Visibility.Visible;
                            IsEnableCtrl = true;
                        }

                        /*ObservableCollection<GetStockMovementResult> _datalst = new ObservableCollection<GetStockMovementResult>();
                        foreach (GetStockMovementResult _rc in _lst.ToList() ) {
                            _datalst.Add(_rc);
                        }*/
                        ActionInventoryStockMovementData.pLst = _lst;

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

            if (IsInitState) {
                var list = this.LoadDtlLstData(pRowID, 1, int.MaxValue);
                if (list?.Any() == true) {
                    StockMovementDtlLstData = new ObservableCollection<GetStockMovementDtlLstResult>(list);
                    if (StockMovementDtlLstData != null) {
                        StockMovementDtlLstData.ToList().ForEach(fe => fe.wIsEnableDel = SelectedMovementStatus != "OPEN" ? false : true);
                    }
                    ActionInventoryStockMovementData.pDtlLst = StockMovementDtlLstData.ToArray();
                    List<GetStockMovementItemLstResult> _itemlst = new List<GetStockMovementItemLstResult>();

                    _itemlst = new List<GetStockMovementItemLstResult>();
                    foreach (GetStockMovementDtlLstResult _rc in StockMovementDtlLstData.ToList()) {
                        GetStockMovementItemLstRp _rp = _repository.GetStockMovementItemLst(new GetStockMovementItemLstRt { pStockMovementDtlRid = _rc.RowID, pLang = LoginInfo.wUsrSysLang, pStatus = 'A', pPageNum = 1, pPageSize = int.MaxValue, bIp = LoginInfo.wCurrentIp });
                        if (_rp != null && _rp.wLst.Count() > 0) {
                            foreach (GetStockMovementItemLstResult _itemRec in _rp.wLst.ToList()) {
                                _itemlst.Add(_itemRec);
                            }
                        }
                    }

                    ActionInventoryStockMovementData.pItemLst = _itemlst.ToArray();

                    // __UcPagerVM.RecordCount = StockMovementDtlLstData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;

                } else {
                    if (StockMovementDtlLstData != null)
                        StockMovementDtlLstData.Clear();

                    // __UcPagerVM.RecordCount = 0;
                }

            } else {                        // Get from Memory
                StockMovementDtlLstData = new ObservableCollection<GetStockMovementDtlLstResult>();
                if (ActionInventoryStockMovementData.pDtlLst?.Any() == true) {
                    StockMovementDtlLstData = new ObservableCollection<GetStockMovementDtlLstResult>(ActionInventoryStockMovementData.pDtlLst.Where(q => q.RecordState != "D").ToList());
                }
            }

            this.IsBusy = false;
        }

        private GetStockMovementDtlLstResult[] LoadDtlLstData(long pRowID, int pageNum, int pageSize) {
            try {

                GetItemLstRp _itemRp = _repository.GetItemLst(new GetItemLstRt() { pName = "", pIsSerialItem = ' ', pStatus = ' ', pBarcode = "", pCategoryRid = 0, pPageNum = 1, pPageSize = 999999, bIp = LoginInfo.wCurrentIp });
                GetStockMovementDtlLstRt _rt = new GetStockMovementDtlLstRt() {
                    pStockMovementRid = pRowID,
                    pLang = LoginInfo.wUsrSysLang,
                    pStatus = 'A',
                    pPageNum = pageNum,
                    pPageSize = pageSize,
                    bIp = LoginInfo.wCurrentIp
                };
                GetStockMovementDtlLstRp _u = _repository.GetStockMovementDtlLst(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetStockMovementDtlLstResult[] _lst = _u.wLst;
                        _u.wLst.ToList().ForEach(fe => fe.wItemName = _itemRp.wLst.Where(v => v.RowID == fe.wItemRid).Select(s => LoginInfo.wUsrSysLang == "zh-TW" ? s.wCName : s.wEName).FirstOrDefault() ?? "");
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
        }

        #region Command

        //#region SaveCommand
        public override bool Before_SaveCommand() {
            //出貨倉庫
            if (SelectedOuthouse == null) {
                if (!string.IsNullOrWhiteSpace(OuthouseName) && OutWarehouseLst != null && OutWarehouseLst.Count > 0) {
                    if (OutWarehouseLst.Where(obj => obj.Title == OuthouseName).ToList().Count == 0) {
                        OuthouseName = string.Empty;
                        ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wOutWarehouse)));
                        return false;
                    } else {
                        SelectedOuthouse = OutWarehouseLst.Where(dl => dl.Title == OuthouseName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(OuthouseName) && (OutWarehouseLst == null || OutWarehouseLst.Count == 0)) {
                    OuthouseName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wOutWarehouse)));
                    return false;
                }
            }
            //入貨倉庫
            if (SelectedInhouse == null) {
                if (!string.IsNullOrWhiteSpace(InhouseName) && InWarehouseLst != null && InWarehouseLst.Count > 0) {
                    if (InWarehouseLst.Where(obj => obj.Title == InhouseName).ToList().Count == 0) {
                        InhouseName = string.Empty;
                        ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wInWarehouse)));
                        return false;
                    } else {
                        SelectedInhouse = InWarehouseLst.Where(dl => dl.Title == InhouseName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(InhouseName) && (InWarehouseLst == null || InWarehouseLst.Count == 0)) {
                    InhouseName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wInWarehouse)));
                    return false;
                }
            }
            if (string.IsNullOrEmpty(SelectedOutWarehouse)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wOutWarehouse)));
                return false;
            } else if (string.IsNullOrEmpty(SelectedInWarehouse)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wInWarehouse)));
                return false;
            } else if (SelectedInWarehouse == SelectedOutWarehouse) {
                ShowMessage(DialogType.Caution, string.Format("{0}/{1} - {2}", Lang.wInWarehouse, Lang.wOutWarehouse, Lang.msgNotAllowInSame));
                return false;
            } else if ((SelectedMovementStatus == "STOCK_OUT" || SelectedMovementStatus == "STOCK_IN") && (UcUserVM_Out == null || UcUserVM_Out.UsrData == null || UcUserVM_Out.UsrData.RowID == 0)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wOutUsr)));
                return false;
            } else if (SelectedMovementStatus == "STOCK_IN" && (UcUserVM_In == null || UcUserVM_In.UsrData == null || UcUserVM_In.UsrData.RowID == 0)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wInUsr)));
                return false;
            } else if (SelectedMovementStatus == "STOCK_IN" && StockMovementResultData.wInDt == null) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wInStockDt)));
                return false;
            } else if ((SelectedMovementStatus == "STOCK_OUT" || SelectedMovementStatus == "STOCK_IN") && StockMovementResultData.wOutDt == null) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wOutStockDt)));
                return false;
            } else if (SelectedMovementStatus == "STOCK_IN" && StockMovementResultData.wInDt != null && StockMovementResultData.wOutDt > StockMovementResultData.wInDt) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgFieldATimeLessThanFieldBTime, string.Concat(Lang.wOutStockDt), string.Concat(Lang.wInStockDt)));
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
                        IsDirty = false;
                    }

                    // Clear Memory
                    ActionInventoryStockMovementData.pLst = null;
                    ActionInventoryStockMovementData.pDtlLst = null;
                    ActionInventoryStockMovementData.pItemLst = null;

                    IsInitState = true;
                    LoadData(CurrentRid);
                    LoadDtlLstData(CurrentRid);
                    LoadMovementStatus();

                    SelectedMovementStatus = StockMovementResultData.wMovementStatus;

                    // reload setting
                    _currentDeptCd = AllWarehouseLstResultData.Where(q => q.RowID == StockMovementResultData.wOutWarehouseRid).Select(s => s.wDepartmentCode).FirstOrDefault();
                    _currentServiceCounter = AllWarehouseLstResultData.Where(q => q.RowID == StockMovementResultData.wOutWarehouseRid).Select(s => s.wCounterRid).FirstOrDefault();
                    SelectedServCounter = _currentServiceCounter.ToString();
                    if (SysInfo.mServiceCounter != null && SysInfo.mServiceCounter.Count > 0) {
                        mServiceCounterModel _rec = SysInfo.mServiceCounter.Where(q => q.RowID == _currentServiceCounter).FirstOrDefault();
                        SelectedServiceCounter = new Option { Title = _rec.wCode.Trim() + " - " + _rec.wName.Trim(), Key = _currentServiceCounter.ToString() };
                    }

                    SelectedInWarehouse = StockMovementResultData.wInWarehouseRid.ToString();
                    LoadInWarehouse();
                    if (InWarehouseLst != null && InWarehouseLst.Count > 0 && SelectedInWarehouse != null) {
                        SelectedInhouse = InWarehouseLst.Where(obj => obj.Key == SelectedInWarehouse).FirstOrDefault();
                    }
                    IsInitState = false;

                    //} else {
                    //    Run_CloseCommand();
                    //}
                    //  IsVisEditMode = Visibility.Visible;
                    // LoadMovementStatus();
                    // LoadData(CurrentRid);
                    //} else {

                    //}

                    if (SelectedMovementStatus == "STOCK_IN" || SelectedMovementStatus == "STOCK_OUT") {
                        Set_CommandEnable(CommandLst.DelCommand, false);
                        MovementStatusLst.Remove(MovementStatusLst.Where(x => x.Key == "CANCEL").FirstOrDefault());
                    }

                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Stock Movement Details", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }

        #region ListViewExportAllCommand

        /*public override void Run_ListViewExportAllCommand(object pListView) {
            this.IsBusy = true;
            var list = this.LoadDtlLstData(CurrentRid, 1, int.MaxValue);
            if (list?.Any() == true) {
                ExportToExcel.ExportFromListView<GetStockMovementDtlLstResult>(pListView as ListView, list);
            }
            base.Run_ListViewExportAllCommand(pListView);
            this.IsBusy = false;
        }*/
        #endregion

        private bool SaveResults() {
            try {
                if ((base.UpdateUserRid ?? 0) == 0) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1}", "Stock Movement Details - Missing UpdateUserRid", ParamIn.bActionType.ToString()));
                    return false;
                }
                StockMovementResultData.RowID = CurrentRid;
                if (StockMovementResultData.wInDt != null && StockMovementResultData.wInDt <= Convert.ToDateTime("1900-01-01")) {
                    StockMovementResultData.wInDt = null;
                }
                StockMovementResultData.wOutWarehouseRid = Convert.ToInt64(SelectedOutWarehouse);
                StockMovementResultData.wOutUsrRid = UcUserVM_Out?.UsrData?.RowID ?? 0;
                StockMovementResultData.wInWarehouseRid = Convert.ToInt64(SelectedInWarehouse);
                StockMovementResultData.wInUsrRid = UcUserVM_In?.UsrData?.RowID ?? 0;
                StockMovementResultData.wMovementStatus = SelectedMovementStatus;
                StockMovementResultData.wStatus = Convert.ToChar(SelectedStatus);
                if (ParamIn.bActionType == ActionType.INSERT) {
                    StockMovementResultData.wCrtBy = (long)base.UpdateUserRid;
                }
                StockMovementResultData.wUpdBy = (long)base.UpdateUserRid;

                StockMovementResultData.RecordState = Utils.ParseActionType(ParamIn.bActionType).ToString();

                //SetStockMovementRt _rt = new SetStockMovementRt();
                ActionInventoryStockMovementRt _rt = new ActionInventoryStockMovementRt();
                GetStockMovementResult[] _lst = new GetStockMovementResult[1];
                _lst[0] = StockMovementResultData;
                _rt.pLst = _lst;
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bIp = LoginInfo.wCurrentIp;
                _rt.pDtlLst = ActionInventoryStockMovementData.pDtlLst;
                _rt.pItemLst = ActionInventoryStockMovementData.pItemLst;

                //SetStockMovementRp _rp = _repository.SetStockMovement(_rt);
                ActionInventoryStockMovementRp _rp = _repository.ActionInventoryStockMovement(_rt);
                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Stock Movement Details", ParamIn.bActionType.ToString(), _rp.msg));
                    return false;
                } else {
                    if (_rp != null && _rp.wLst.Count() > 0) {
                        StockMovementResultData.RowID = _rp.wLst.FirstOrDefault().RowID;
                        CurrentRid = StockMovementResultData.RowID;
                    }
                    //save 成功要重置原始数据
                    SetOriginalData();
                    ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);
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
                GetStockMovementDtlLstResult _result = pRecord as GetStockMovementDtlLstResult;

                // Details
                if (ActionInventoryStockMovementData.pDtlLst != null) {
                    foreach (GetStockMovementDtlLstResult _rc in ActionInventoryStockMovementData.pDtlLst.Where(q => q.RowID == _result.RowID).ToList()) {
                        _rc.RecordState = "D";
                    }
                }

                // Items List
                if (ActionInventoryStockMovementData.pItemLst != null) {
                    foreach (GetStockMovementItemLstResult _rc in ActionInventoryStockMovementData.pItemLst.Where(q => q.wStockMovementDtlRid == _result.RowID).ToList()) {
                        _rc.RecordState = "D";
                    }
                }

                /*   GetStockMovementDtlLstResult _result = pRecord as GetStockMovementDtlLstResult;
                   _result.wUpdBy = (long)base.UpdateUserRid;
                   _result.RecordState = "D";

                   SetStockMovementDtlRt _setRt = new SetStockMovementDtlRt();
                   GetStockMovementDtlResult[] _lst = new GetStockMovementDtlResult[1];
                   _lst[0] = Utils.CastWithPropertyNames<GetStockMovementDtlResult>(_result);
                   _setRt.pLst = _lst;
                   _setRt.bMainCompNo = LoginInfo.wCompMainNo;

                   SetStockMovementDtlRp _setRp = _repository.SetStockMovementDtl(_setRt);
                   if (!_setRp.msg.Equals("OK")) {
                       ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Stock Movement Details - Delete", ParamIn.bActionType.ToString(), _setRp.msg));
                   } else {
                       ShowMessage(DialogType.Information, Lang.Msg_DelSuccess);
                   }*/
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Stock Movement Details - Delete", ex.Message));
            }
        }

        private void DelAllDtl() {
            try {
                // Details
                if (ActionInventoryStockMovementData.pDtlLst != null) {
                    foreach (GetStockMovementDtlLstResult _rc in ActionInventoryStockMovementData.pDtlLst.ToList()) {
                        _rc.RecordState = "D";
                    }
                }
                // Items List
                if (ActionInventoryStockMovementData.pItemLst != null) {
                    foreach (GetStockMovementItemLstResult _rc in ActionInventoryStockMovementData.pItemLst.ToList()) {
                        _rc.RecordState = "D";
                    }
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Stock Movement Details - Delete", ex.Message));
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


        #region async Load DropDownData
        private async Task LoadDropDownData() {
            try {
                ObservableCollection<Option> _salesTypeLst = new ObservableCollection<Option>();
                await Task.Factory.StartNew(() => {
                    if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                        Parallel.Invoke(
                            () => LoadOutWarehouse(),
                            () => LoadMovementStatus(),
                            () => LoadStatus(),
                            () => LoadDepartment()
                            //() => _salesTypeLst = Share.Helper.Utils.GetLookupList(CRMConstant.StockSalesType, false, "", false),
                            //() => LoadCategory()
                            );
                    } else {
                        Parallel.Invoke(
                            () => LoadOutWarehouse(),
                            () => LoadMovementStatus(),
                            () => LoadStatus(),
                            () => LoadDepartment(),
                            () => LoadInWarehouse()
                            //() => _salesTypeLst = Share.Helper.Utils.GetLookupList(CRMConstant.StockSalesType, false, "", false),
                            //() => LoadCategory()
                            );
                    }
                });
                //SalesTypeLst = _salesTypeLst ?? new ObservableCollection<Option>();
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.txtStockMovementHist, ParamIn.bActionType.ToString(), ex.Message));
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
        private void LoadMovementStatus() {
            IsBusy = true;
            try {
                string _scopeType = "STATE";
                string _processType = "INVENTORY_MOVEMENT";

                ObservableCollection<Option> _lst = new ObservableCollection<Option>();
                GetProcessLstRp _rp = _repository.GetProcessLst(new GetProcessLstRt() { pScopeType = _scopeType, pProcessType = _processType, bIp = LoginInfo.wCurrentIp });

                // add current status
                //_lst.Add(new Option { Title = RollsMary.Share.Utils.GetLangByKey(_processType + "_" + SelectedMovementStatus), Key = SelectedMovementStatus });
                _lst.Add(new Option { Title = SysInfo.mCRMDBLookup.Where(x => x.wType.Equals(_processType) && x.wCode.Equals(SelectedMovementStatus)).FirstOrDefault().wTitle, Key = SelectedMovementStatus });

                if (ParamIn.bActionType == ActionType.UPDATE) {
                    if (_rp != null && _rp.wLst.Count() > 0) {
                        foreach (GetProcessLst_InventoryResult result in _rp.wLst.Where(q => q.wPreviousStepValue == SelectedMovementStatus).ToList())
                            //_lst.Add(new Option { Title = RollsMary.Share.Utils.GetLangByKey(_processType + "_" + result.wCurrectStepValue), Key = result.wCurrectStepValue });
                            _lst.Add(new Option { Title = SysInfo.mCRMDBLookup.Where(x => x.wType.Equals(_processType) && x.wCode.Equals(result.wCurrectStepValue)).FirstOrDefault().wTitle, Key = result.wCurrectStepValue });
                    }
                }
                MovementStatusLst = _lst;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadInWarehouse() {
            IsBusy = true;
            try {
                ObservableCollection<Option> _lst = new ObservableCollection<Option>();

                if (!string.IsNullOrEmpty(_currentDeptCd) && _currentServiceCounter > 0) {
                    GetWarehouseLstRp _rp = _repository.GetWarehouseLst(new GetWarehouseLstRt() { pRowID = 0, pName = "", pDepartmentCode = "", pCounterRid = 0, pIsDefault = ' ', pWarehouseRidXML = null, pStatus = ' ', pPageNum = 1, pPageSize = 99999, bIp = LoginInfo.wCurrentIp });
                    if (_rp != null && _rp.wLst.Count() > 0) {
                        if (LoginInfo.wDept == "CENTRALPURCHASE") {
                            //if (SelectedServiceCounter == null || SelectedServiceCounter.Key == "") {
                            foreach (GetWarehouseLstResult result in _rp.wLst.Where(q => (q.wStatus == 'A' || q.RowID == Func.ConvertStringToInt64(SelectedInWarehouse)) && ((ParamIn.bActionType == ActionType.UPDATE && q.RowID == Func.ConvertStringToInt64(SelectedInWarehouse)) || (q.wCounterRid == _currentServiceCounter))).ToList()) {
                                _lst.Add(new Option { Title = (LoginInfo.wUsrSysLang == "zh-TW" ? result.wCName : result.wEName), Key = result.RowID.ToString() });
                            }
                            //} else {
                            //    foreach (GetWarehouseLstResult result in _rp.wLst.Where(q => q.wStatus == 'A' && q.wCounterRid == _currentServiceCounter).ToList()) {
                            //        _lst.Add(new Option { Title = (LoginInfo.wUsrSysLang == "zh-TW" ? result.wCName : result.wEName), Key = result.RowID.ToString() });
                            //    }
                            //}
                        } else {
                            foreach (GetWarehouseLstResult result in _rp.wLst.Where(q => (q.wStatus == 'A' || q.RowID == Func.ConvertStringToInt64(SelectedInWarehouse)) && ((ParamIn.bActionType == ActionType.UPDATE && q.RowID == Func.ConvertStringToInt64(SelectedInWarehouse)) || (q.wDepartmentCode == _currentDeptCd && q.wCounterRid == _currentServiceCounter))).ToList()) {
                                _lst.Add(new Option { Title = (LoginInfo.wUsrSysLang == "zh-TW" ? result.wCName : result.wEName), Key = result.RowID.ToString() });
                            }

                        }
                        // Load Special Option for Central Purchase Dept's Service Counters
                        List<GetWarehouseLstResult> _list = AllWarehouseLstResultData.Where(q => q.wDepartmentCode == "CENTRALPURCHASE" && q.wCounterRid == _currentServiceCounter && !_lst.Where(x => x.Key == q.RowID.ToString()).Any()).ToList();
                        foreach (GetWarehouseLstResult _rc in _list) {
                            _lst.Add(new Option { Title = (LoginInfo.wUsrSysLang == "zh-TW" ? _rc.wCName : _rc.wEName), Key = _rc.RowID.ToString() });
                        }
                    }
                }
                InWarehouseList = _lst;
                InWarehouseLst = _lst;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadOutDepartment() {
            IsBusy = true;
            try {

                ObservableCollection<Option> _lst = new ObservableCollection<Option>();

                if (!string.IsNullOrEmpty(SelectedOutWarehouse)) {
                    List<Option> _optlst = new ObservableCollection<Option>(RollsMary.Share.Global.OptionLst.DepartmentLst.OptionsForRealDept).ToList();
                    string _deptCd = AllWarehouseLstResultData.Where(q => q.RowID == Func.ConvertStringToInt64(SelectedOutWarehouse)).Select(s => s.wDepartmentCode).FirstOrDefault();
                    foreach (Option result in _optlst.Where(q => q.Key == _deptCd).ToList()) {
                        _lst.Add(new Option { Title = result.Title, Key = result.Key });
                    }
                }
                OutDepartmentList = _lst;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadOutWarehouse() {
            IsBusy = true;
            try {
                ObservableCollection<Option> _lst = new ObservableCollection<Option>();
                WarehouseLstResultData = new List<GetWarehouseLstResult>();

                AllWarehouseLstResultData = new List<GetWarehouseLstResult>();

                GetWarehouseLstRp _rp = _repository.GetWarehouseLst(new GetWarehouseLstRt() { pRowID = 0, pName = "", pDepartmentCode = "", pCounterRid = 0, pIsDefault = ' ', pWarehouseRidXML = null, pStatus = ' ', pPageNum = 1, pPageSize = 99999, bIp = LoginInfo.wCurrentIp });
                if (_rp != null && _rp.wLst.Count() > 0) {
                    foreach (GetWarehouseLstResult result in _rp.wLst.Where(q => (q.wStatus == 'A' || q.RowID == Func.ConvertStringToInt64(SelectedOutWarehouse)) && ((ParamIn.bActionType == ActionType.UPDATE && q.RowID == Func.ConvertStringToInt64(SelectedOutWarehouse)) || (q.wDepartmentCode == LoginInfo.wDept && q.wCounterRid == LoginInfo.wServiceCounterRid))).ToList()) {
                        WarehouseLstResultData.Add(result);
                        _lst.Add(new Option { Title = (LoginInfo.wUsrSysLang == "zh-TW" ? result.wCName : result.wEName), Key = result.RowID.ToString() });
                    }

                    // All Warehouse
                    AllWarehouseLstResultData = _rp.wLst.ToList();
                }
                OutWarehouseList = _lst;
                OutWarehouseLst = _lst;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void SetChangeOutWarehouse() {
            if (!IsInitState) {
                DelAllDtl();
                LoadDtlLstData(CurrentRid);
                LoadOutDepartment();
            }
        }

        private void LoadDepartment() {
            try {
                DepartmentLst = new ObservableCollection<Option>(RollsMary.Share.Global.OptionLst.DepartmentLst.OptionsForRealDept);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
        }

        #region set/compare original data 
        private void SetOriginalData() {

            _originalStockMovementResultData = new GetStockMovementResult();
            _originalUcUserVM_Out = new UcUserViewModel();
            _originalUcUserVM_In = new UcUserViewModel();
            _originalStockMovementDtlLstData = new ObservableCollection<InventoryService.GetStockMovementDtlLstResult>();

            _originalStockMovementResultData = (GetStockMovementResult)RollsMary.Share.Utils.CloneObject(StockMovementResultData);
            _originalUcUserVM_Out = (UcUserViewModel)RollsMary.Share.Utils.CloneObject(UcUserVM_Out);
            _originalUcUserVM_In = (UcUserViewModel)RollsMary.Share.Utils.CloneObject(UcUserVM_In);
            _originalOuthouseName = SelectedOuthouse?.Key;
            _originalSelectedServCounter = SelectedServiceCounter?.Key;
            _originalInhouseName = SelectedInhouse?.Key;
            _originalSelectedMovementStatus = SelectedMovementStatus;
            _originalSelectedStatus = SelectedStatus;
            if (StockMovementDtlLstData != null) {
                foreach (var item in StockMovementDtlLstData) {
                    var p = (GetStockMovementDtlLstResult)RollsMary.Share.Utils.CloneObject(item);
                    _originalStockMovementDtlLstData.Add(p);
                }
            } else {
                _originalStockMovementDtlLstData = new ObservableCollection<GetStockMovementDtlLstResult>();
            }

            if (_originalStockMovementResultData == null) {
                _originalStockMovementResultData = new GetStockMovementResult();
            }
            if (_originalUcUserVM_Out == null) {
                _originalUcUserVM_Out = new UcUserViewModel();
            }
            if (_originalUcUserVM_In == null) {
                _originalUcUserVM_In = new UcUserViewModel();
            }
        }

        private bool CompareOriginalData() {
            if (_originalOuthouseName != SelectedOuthouse?.Key)
                return false;
            if (_originalSelectedServCounter != SelectedServiceCounter?.Key)
                return false;
            if (_originalInhouseName != SelectedInhouse?.Key)
                return false;
            if (_originalSelectedMovementStatus != SelectedMovementStatus)
                return false;
            if (_originalSelectedStatus != SelectedStatus)
                return false;
            if (_originalUcUserVM_Out?.wUsrRid != UcUserVM_Out?.wUsrRid)
                return false;
            if (_originalUcUserVM_In?.wUsrRid != UcUserVM_In?.wUsrRid)
                return false;
            if (_originalStockMovementResultData.wOutDt != StockMovementResultData.wOutDt)
                return false;
            if (_originalStockMovementResultData.wInDt != StockMovementResultData.wInDt)
                return false;
            if (_originalStockMovementResultData.wRemarks != StockMovementResultData.wRemarks)
                return false;
            if (_originalStockMovementDtlLstData.Count != (StockMovementDtlLstData?.Count ?? 0))
                return false;
            if (StockMovementDtlLstData != null)
                foreach (var item in StockMovementDtlLstData) {
                    foreach (var p in _originalStockMovementDtlLstData) {
                        if (item.RowID == p.RowID && item.wItemQty != p.wItemQty)
                            return false;
                    }
                }
            return true;
        }
        #endregion

    }
}
