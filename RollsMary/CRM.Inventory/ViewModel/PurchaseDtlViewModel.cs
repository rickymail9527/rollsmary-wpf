using CRM.Inventory.InventoryService;
using CRM.Inventory.Service;
using CRM.Inventory.View;
using CRM.Share.View.Popup;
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
using System.Windows;
using System.Windows.Input;

namespace CRM.Inventory.ViewModel {

    /// <summary>
    /// CRM > 庫存 > 採購記錄 
    /// </summary>
    public class PurchaseDtlViewModel : ViewModelBase {
        #region Clean up
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm            
            if (_UcAgentVM != null) {
                _UcAgentVM.PropertyChanged -= _UcAgentVM_PropertyChanged;
                _UcAgentVM.Reset();
                _UcAgentVM = null;
            }
            if (__ucAmountVM != null) {
                __ucAmountVM.PropertyChanged -= __ucAmountVM_PropertyChanged;
                __ucAmountVM.Cleanup();
            }
            base.Cleanup();

            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PurchaseDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region private properties
        private IInventoryRepository _repository;
        private string LastCurrCode = "";
        private decimal LastFxRate = 0;
        private string OrgCurrCode = "";
        private decimal OrgFxRate = 0;
        private string OrgPurchaseStatus = "";
        private bool isReadOnly = false;
        private string __nonceGuid = Guid.NewGuid().ToString();
        private string __original_Status = string.Empty;
        #endregion private properties

        #region Original Data
        private string _originalInputLotNo;
        private string _originalVendorName;
        private bool _originalIsCustomerOrder;
        private string _originalUcAgentVMCodeIn;
        private string _originalSelectedhouse;
        private string _originalUcAmountVMCurrCode;
        private decimal _originalUcAmountVMAmount;
        private string _originalSelectedPurchaseType;
        private string _originalRemarks;
        private string _originalStoreLocation;
        private string _originalNoticeRecord;
        private DateTime? _originalMaturityDate;
        private ObservableCollection<GetPurchaseDtlLstResult> _originalPurchaseDtlLstData;
        #endregion
        public PurchaseDtlViewModel(IInventoryRepository pRepository) {
            _repository = pRepository;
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

        private RollsMary.Base.ViewModel.UserControls.UcAgentViewModel _UcAgentVM;
        public RollsMary.Base.ViewModel.UserControls.UcAgentViewModel UcAgentVM {
            get {
                //Load when using control
                if (_UcAgentVM == null) {
                    _UcAgentVM = new RollsMary.Base.ViewModel.UserControls.UcAgentViewModel(this.FunctionCd);
                    _UcAgentVM.PropertyChanged += _UcAgentVM_PropertyChanged;
                }
                return _UcAgentVM;
            }
        }
        #region New Item Command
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
            if (OrgCurrCode != UcAmountVM.wCurrCode || OrgFxRate != UcAmountVM.wFxRate) {
                ShowMessage(DialogType.Caution, Lang.msgCurrencyChanged);
                return;
            } else if (OrgPurchaseStatus != SelectedPurchaseStatus) {
                ShowMessage(DialogType.Caution, Lang.msgPurchaseStatusChanged);
                return;
            }

            ModelBase _param = new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.PURCHASEDTL };
            _param.bPageActionType = "PurchaseItemDetail";
            _param.bData = PurchaseResultData;
            _param.bRowID = CurrentRid;
            _param.bRefNo = SelectedPurchaseStatus;
            _param.bType = isReadOnly ? "Y" : "N";

            CreatePopup(typeof(PurchaseItemDtlView), "", _param, true, ActionType.INSERT, true, false);
            LoadData(CurrentRid);
            LoadDtlLstData(CurrentRid);
        }
        #endregion

        private string _InputLotNo;
        public string InputLotNo {
            get { return this._InputLotNo; }
            set {
                Set(() => InputLotNo, ref _InputLotNo, value);
            }
        }

        private UcAmountViewModel __ucAmountVM;
        public UcAmountViewModel UcAmountVM {
            get {
                if (__ucAmountVM == null) {
                    __ucAmountVM = new UcAmountViewModel();
                    __ucAmountVM.PropertyChanged += __ucAmountVM_PropertyChanged;
                }
                return __ucAmountVM;
            }
        }
        private Visibility __IsVisEditMode;
        public Visibility IsVisEditMode {
            get { return __IsVisEditMode; }
            set {
                Set(() => IsVisEditMode, ref __IsVisEditMode, value);
            }
        }

        private Visibility __IsVisItem;
        public Visibility IsVisItem {
            get { return __IsVisItem; }
            set {
                Set(() => IsVisItem, ref __IsVisItem, value);
            }
        }

        private Visibility _IsVisCustomerOrder;
        public Visibility IsVisCustomerOrder {
            get { return _IsVisCustomerOrder; }
            set {
                Set(() => IsVisCustomerOrder, ref _IsVisCustomerOrder, value);
            }
        }

        private bool _IsEnableCustomerOrder;
        public bool IsEnableCustomerOrder {
            get { return this._IsEnableCustomerOrder; }
            set {
                Set(() => IsEnableCustomerOrder, ref _IsEnableCustomerOrder, value);
            }
        }

        private bool _IsCustomerOrder;
        public bool IsCustomerOrder {
            get { return this._IsCustomerOrder; }
            set {
                Set(() => IsCustomerOrder, ref _IsCustomerOrder, value);
                if (!value && PurchaseResultData != null && PurchaseResultData.wMaturityDate != null) {
                    PurchaseResultData.wMaturityDate = null;
                }
                if (SelectedPurchaseStatus == "COMPLETE" && value && PurchaseResultData.wMaturityDate == null)
                    PurchaseResultData.wMaturityDate = Convert.ToDateTime(DateTime.Now.AddDays(90).ToShortDateString());

            }
        }

        private bool _IsEnable;
        public bool IsEnable {
            get { return this._IsEnable; }
            set {
                Set(() => IsEnable, ref _IsEnable, value);
            }
        }

        private bool _IsEnablePurchaseStatus;
        public bool IsEnablePurchaseStatus {
            get { return this._IsEnablePurchaseStatus; }
            set {
                Set(() => IsEnablePurchaseStatus, ref _IsEnablePurchaseStatus, value);
            }
        }

        private bool _IsAddMode;
        public bool IsAddMode {
            get { return this._IsAddMode; }
            set {
                Set(() => IsAddMode, ref _IsAddMode, value);
            }
        }

        private bool _IsEnableLotNo;
        public bool IsEnableLotNo {
            get { return this._IsEnableLotNo; }
            set {
                Set(() => IsEnableLotNo, ref _IsEnableLotNo, value);
            }
        }

        private string _SelectedVendor;
        public string SelectedVendor {
            get { return this._SelectedVendor; }
            set {
                Set(() => SelectedVendor, ref _SelectedVendor, value);
            }
        }

        private ObservableCollection<Option> __VendorLst;
        public ObservableCollection<Option> VendorLst {
            get { return this.__VendorLst; }
            set {
                Set(() => VendorLst, ref __VendorLst, value);
                RaisePropertyChanged("VendorLst");
            }
        }

        private Provider.WarehouseSuggestionProvider __InWarehouseProvider;
        public Provider.WarehouseSuggestionProvider InWarehouseProvider {
            get { return __InWarehouseProvider; }
            set { Set(() => InWarehouseProvider, ref __InWarehouseProvider, value); }
        }

        private ObservableCollection<Option> __InWarehouseLst;
        public ObservableCollection<Option> InWarehouseLst {
            get { return this.__InWarehouseLst; }
            set {
                Set(() => InWarehouseLst, ref __InWarehouseLst, value);
                if (value != null) {
                    this.InWarehouseProvider = new Provider.WarehouseSuggestionProvider(value?.Select(warehouseLst => new Option { Key = warehouseLst.Key, Title = warehouseLst.Title }).ToList());
                }

            }
        }

        private string _SelectedWarehouse;
        public string SelectedWarehouse {
            get { return this._SelectedWarehouse; }
            set {
                Set(() => SelectedWarehouse, ref _SelectedWarehouse, value);
            }
        }
        private ObservableCollection<Option> __WarehouseLst;
        public ObservableCollection<Option> WarehouseLst {
            get { return this.__WarehouseLst; }
            set {
                Set(() => WarehouseLst, ref __WarehouseLst, value);
                RaisePropertyChanged("WarehouseLst");
            }
        }

        private string _SelectedPurchaseType;
        public string SelectedPurchaseType {
            get { return this._SelectedPurchaseType; }
            set {
                Set(() => SelectedPurchaseType, ref _SelectedPurchaseType, value);
            }
        }
        private ObservableCollection<Option> __PurchaseTypeLst;
        public ObservableCollection<Option> PurchaseTypeLst {
            get { return this.__PurchaseTypeLst; }
            set {
                Set(() => PurchaseTypeLst, ref __PurchaseTypeLst, value);
                RaisePropertyChanged("PurchaseTypeLst");
            }
        }

        private string _SelectedPurchaseStatus;
        public string SelectedPurchaseStatus {
            get { return this._SelectedPurchaseStatus; }
            set {
                Set(() => SelectedPurchaseStatus, ref _SelectedPurchaseStatus, value);
                if (value == "COMPLETE" && IsCustomerOrder && PurchaseResultData.wMaturityDate == null)
                    PurchaseResultData.wMaturityDate = Convert.ToDateTime(DateTime.Now.AddDays(90).ToShortDateString());
            }
        }
        private ObservableCollection<Option> __PurchaseStatusLst;
        public ObservableCollection<Option> PurchaseStatusLst {
            get { return this.__PurchaseStatusLst; }
            set {
                Set(() => PurchaseStatusLst, ref __PurchaseStatusLst, value);
                RaisePropertyChanged("PurchaseStatusLst");
            }
        }

        private string _SelectedStatus;
        public string SelectedStatus {
            get { return this._SelectedStatus; }
            set {
                Set(() => SelectedStatus, ref _SelectedStatus, value);
            }
        }
        private string _vendorName;
        public string VendorName {
            get { return this._vendorName; }
            set {
                Set(() => VendorName, ref _vendorName, value);
            }
        }
        private string _houseName;
        public string HouseName {
            get { return this._houseName; }
            set {
                Set(() => HouseName, ref _houseName, value);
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

        private GetPurchaseResult __PurchaseResultData;
        public GetPurchaseResult PurchaseResultData {
            get { return __PurchaseResultData; }
            set {
                Set(() => PurchaseResultData, ref __PurchaseResultData, value);
                RaisePropertyChanged("GetPurchaseResultData");
            }
        }

        private GetPurchaseResult __PurchaseResultOldData;
        public GetPurchaseResult PurchaseResultOldData {
            get { return __PurchaseResultOldData; }
            set {
                Set(() => PurchaseResultOldData, ref __PurchaseResultOldData, value);
                RaisePropertyChanged("GetPurchaseResultOldData");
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

        private GetPurchaseDtlResult __PurchaseDtlResultData;
        public GetPurchaseDtlResult PurchaseDtlResultData {
            get { return __PurchaseDtlResultData; }
            set {
                Set(() => PurchaseDtlResultData, ref __PurchaseDtlResultData, value);
                RaisePropertyChanged("GetPurchaseDtlResultData");
            }
        }


        private ObservableCollection<GetPurchaseDtlLstResult> __PurchaseDtlLstData;
        public ObservableCollection<GetPurchaseDtlLstResult> PurchaseDtlLstData {
            get { return __PurchaseDtlLstData; }
            set {
                Set(() => PurchaseDtlLstData, ref __PurchaseDtlLstData, value);
                RaisePropertyChanged("PurchaseDtlLstData");
            }
        }

        private ObservableCollection<GetPurchaseDtlLstResult> __PurchaseDtlLstOldData;
        public ObservableCollection<GetPurchaseDtlLstResult> PurchaseDtlLstOldData {
            get { return __PurchaseDtlLstOldData; }
            set {
                Set(() => PurchaseDtlLstOldData, ref __PurchaseDtlLstOldData, value);
                RaisePropertyChanged("PurchaseDtlLstOldData");
            }
        }

        private ObservableCollection<GetPurchaseDtlLstResult> __PurchaseConfirmQtyDtlLstData;
        public ObservableCollection<GetPurchaseDtlLstResult> PurchaseConfirmQtyDtlLstData {
            get { return __PurchaseConfirmQtyDtlLstData; }
            set {
                Set(() => PurchaseConfirmQtyDtlLstData, ref __PurchaseConfirmQtyDtlLstData, value);
                RaisePropertyChanged("PurchaseConfirmQtyDtlLstData");
            }
        }

        private ObservableCollection<GetItemLstResult> __ItemLstData;
        public ObservableCollection<GetItemLstResult> ItemLstData {
            get { return __ItemLstData; }
            set { Set(() => ItemLstData, ref __ItemLstData, value); }
        }

        private Option __selectedVendorName;
        public Option SelectedVendorName {
            get { return this.__selectedVendorName; }
            set {
                Set(() => SelectedVendorName, ref __selectedVendorName, value);
                SelectedVendor = value != null ? value.Key : string.Empty;
            }
        }
        private Option __selectedhouse;
        public Option Selectedhouse {
            get { return this.__selectedhouse; }
            set {
                Set(() => Selectedhouse, ref __selectedhouse, value);
                SelectedWarehouse = value != null ? value.Key : string.Empty;
            }
        }
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.PURCHASEDTL;
            ModuleTitle = "PURCHASEDTL";
            TitleName = Lang.typePURCHASEDTL_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            Set_CommandEnable(CommandLst.ResetCommand, false);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            //Set_CommandEnable(CommandLst.SaveCommand, true);

            IsVisEditMode = Visibility.Collapsed;
            UcAmountVM.IsShowWin = false;
            UcAmountVM.IsShowStore = true;
            UcAmountVM.IsPopup = false;
            UcAmountVM.IsEnabledwCurrCode = false;
            UcAmountVM.VisCompNo = false;
            UcAmountVM.VisCurrCode = Visibility.Visible;
            UcAmountVM.IsTenk = false;
            UcAmountVM.VisLocationGrp = false;
            UcAmountVM.IsShowAllCurr = false;
            UcAmountVM.wTxtAmount = Lang.wCost;
            UcAmountVM.IsReadOnlywAmount = true;


            UcAgentVM.wIsEnabled = true;
            UcAgentVM.wAgentCodeText = Lang.txtOrderAccount;
            UcAgentVM.IsPopup = false;
            UcAgentVM.IsShowAgentRemark = false;

            IsVisCustomerOrder = Visibility.Collapsed;
            IsEnableCustomerOrder = false;

            SelectedVendor = "";
            SelectedWarehouse = "";
            SelectedPurchaseType = "";
            SelectedPurchaseStatus = "";

            PurchaseResultData = new GetPurchaseResult {
                wLotNo = "",
                wBatchNo = "1",
                wVendorRid = 0,
                wInWarehouseRid = 0,
                wCurrCode = "HKD",
                wCurrRate = 1,
                wCost = 0,
                wType = "",
                wRemarks = "",
                wPurchaseStatus = "OPEN",
                wStatus = 'A'
            };

            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                if (ParamIn.bRowID > 0) {
                    LoadData(ParamIn.bRowID);
                    LoadDtlLstData(ParamIn.bRowID);
                    CurrentRid = ParamIn.bRowID;
                    IsVisEditMode = Visibility.Visible;
                    IsVisCustomerOrder = Visibility.Visible;
                    IsEnableLotNo = false;
                } else {
                    PurchaseResultData.wStatus = 'A';
                }
            } else {
                PurchaseResultData.wStatus = 'A';
                SelectedPurchaseStatus = PurchaseResultData.wPurchaseStatus;
                SelectedStatus = "A";
                LastCurrCode = PurchaseResultData.wCurrCode;
                LastFxRate = PurchaseResultData.wCurrRate;
                OrgPurchaseStatus = PurchaseResultData.wPurchaseStatus;
                OrgCurrCode = PurchaseResultData.wCurrCode;
                OrgFxRate = PurchaseResultData.wCurrRate;
                IsVisItem = Visibility.Visible;
                IsEnable = true;
                IsAddMode = true;
                IsVisCustomerOrder = Visibility.Visible;
                IsCustomerOrder = false;
                IsEnableCustomerOrder = true;
                IsEnableLotNo = true;
            }
            LoadVendor();
            LoadWarehouse();
            LoadPurchaseType();
            LoadPurchaseStatus();
            LoadStatus();
            if (VendorLst != null && VendorLst.Count > 0 && !string.IsNullOrEmpty(SelectedVendor)) {
                SelectedVendorName = VendorLst.Where(obj => obj.Key == SelectedVendor).FirstOrDefault();
            }
            if (WarehouseLst != null && WarehouseLst.Count > 0 && !string.IsNullOrEmpty(SelectedWarehouse)) {
                Selectedhouse = WarehouseLst.Where(obj => obj.Key == SelectedWarehouse).FirstOrDefault();
            }

            if (PurchaseResultData.wPurchaseStatus.ToString() == "COMPLETE") {
                Set_CommandEnable(CommandLst.DelCommand, false);
            } else {
                Set_CommandEnable(CommandLst.DelCommand, this.CanDelete &&
                    (string.Equals(PurchaseResultData.wStatus.ToString(), "A", StringComparison.OrdinalIgnoreCase)));
            }

            // If Not Current Department Login (Read Only)
            if (ParamIn.bActionType == ActionType.UPDATE && (WarehouseLstResultData.Where(x => x.RowID == Func.ConvertStringToInt64(SelectedWarehouse)).Select(s => s.wDepartmentCode).FirstOrDefault() != LoginInfo.wDept)) {
                IsVisItem = Visibility.Collapsed;
                IsEnable = false;
                IsEnableCustomerOrder = false;
                Set_CommandEnable(CommandLst.SaveCommand, false);
                Set_CommandEnable(CommandLst.AddCommand, false);
                Set_CommandEnable(CommandLst.DelCommand, false);
                Set_CommandEnable(CommandLst.Ext1Command, false);
                isReadOnly = true;
                if (PurchaseDtlLstData != null && PurchaseDtlLstData.Count > 0) {
                    PurchaseDtlLstData.Foreach(fe => fe.wIsDenyDel = "N");
                    PurchaseDtlLstData.Foreach(fe => fe.wIsEnableConfirmQty = false);
                }
                if (PurchaseDtlLstOldData != null && PurchaseDtlLstOldData.Count > 0) {
                    PurchaseDtlLstOldData.Foreach(fe => fe.wIsDenyDel = "N");
                    PurchaseDtlLstOldData.Foreach(fe => fe.wIsEnableConfirmQty = false);
                }
            }

            if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                if (WarehouseLstResultData.Where(x => x.wCounterRid == LoginInfo.wServiceCounterRid && x.wDepartmentCode == LoginInfo.wDept && x.wIsDefault == 'Y').Any()) {
                    SelectedWarehouse = WarehouseLstResultData.Where(x => x.wCounterRid == LoginInfo.wServiceCounterRid && x.wDepartmentCode == LoginInfo.wDept && x.wIsDefault == 'Y').Select(s => s.RowID).FirstOrDefault().ToString();
                    if (WarehouseLst != null && WarehouseLst.Count > 0 && !string.IsNullOrEmpty(SelectedWarehouse)) {
                        Selectedhouse = WarehouseLst.Where(obj => obj.Key == SelectedWarehouse).FirstOrDefault();
                    }
                }
            }

            __original_Status = PurchaseResultData.wPurchaseStatus;

            //设置初始数据 check click Esc button 要改成詢問是否跳出
            SetOriginalData();
            base.Preload();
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
            if (OrgCurrCode != UcAmountVM.wCurrCode || OrgFxRate != UcAmountVM.wFxRate) {
                ShowMessage(DialogType.Caution, Lang.msgCurrencyChanged);
                return;
            } else if (OrgPurchaseStatus != SelectedPurchaseStatus) {
                ShowMessage(DialogType.Caution, Lang.msgPurchaseStatusChanged);
                return;
            }

            GetPurchaseDtlLstResult result = pRecord as GetPurchaseDtlLstResult;
            ModelBase _param = new ModelBase() { bRowID = result.RowID, bData = PurchaseResultData, bType = isReadOnly ? "Y" : "N", bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.PURCHASEDTL };
            CreatePopup(typeof(PurchaseItemDtlView), "", _param, true, ActionType.UPDATE, true, false);
            LoadData(CurrentRid);
            LoadDtlLstData(CurrentRid);
        }

        private ICommand __editSerialGrid;
        public ICommand editSerialGrid {
            get {
                if (__editSerialGrid == null) {
                    __editSerialGrid = new RelayCommand<object>((param) => EditSerialData(param));
                }
                return __editSerialGrid;
            }
        }
        private void EditSerialData(object pRecord) {
            GetPurchaseDtlLstResult result = pRecord as GetPurchaseDtlLstResult;
            ModelBase _param = new ModelBase() { bRowID = result.wItemRid, bData = PurchaseResultData, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.PURCHASEDTL };
            CreatePopup(typeof(PurchaseItemSerialLstView), "", _param, true, ActionType.UPDATE, true, false);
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
            if (OrgCurrCode != UcAmountVM.wCurrCode || OrgFxRate != UcAmountVM.wFxRate) {
                ShowMessage(DialogType.Caution, Lang.msgCurrencyChanged);
                return;
            }

            Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord });
            //DelItem(pRecord);
            //LoadData(CurrentRid);
            //LoadDtlLstData(CurrentRid);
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

        #region Action buttons
        public override void Run_Ext1Command() {
            switch (Ext1ActionType) {
                case "COMPLETE":
                    SelectedPurchaseStatus = "COMPLETE";
                    Set_CommandEnable(CommandLst.Ext1Command, false);
                    break;
            }
        }
        #endregion

        private void LoadData(long pRowID) {
            try {
                GetPurchaseRp _u = _repository.GetPurchase(new GetPurchaseRt() {
                    pRowID = pRowID,
                    bIp = LoginInfo.wCurrentIp
                });
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetPurchaseResult[] _lst = _u.wLst;
                        PurchaseResultData = _lst.FirstOrDefault();

                        // Keep the Old result
                        PurchaseResultOldData = (GetPurchaseResult)RollsMary.Share.Utils.CloneObject(PurchaseResultData);

                        CurrentRid = _lst.FirstOrDefault().RowID;
                        IsAddMode = false;

                        string _lotNo = PurchaseResultData.wLotNo;
                        string[] _strArr = _lotNo.Split('-');
                        if (_strArr.Count() > 1) {
                            InputLotNo = _lotNo.Substring(_lotNo.IndexOf('-') + 1, _lotNo.Length - _lotNo.IndexOf('-') - 1);
                        }
                        SelectedVendor = PurchaseResultData.wVendorRid.ToString();
                        if (VendorLst != null && VendorLst.Count > 0 && !string.IsNullOrEmpty(SelectedVendor)) {
                            SelectedVendorName = VendorLst.Where(obj => obj.Key == SelectedVendor).FirstOrDefault();
                        }
                        SelectedWarehouse = PurchaseResultData.wInWarehouseRid.ToString();
                        if (WarehouseLst != null && WarehouseLst.Count > 0 && !string.IsNullOrEmpty(SelectedWarehouse)) {
                            Selectedhouse = WarehouseLst.Where(obj => obj.Key == SelectedWarehouse).FirstOrDefault();
                        }
                        UcAgentVM.IncludeTerminate = "Y";
                        UcAgentVM.wAgentCodeIn = PurchaseResultData.wAgentCodeIn;
                        UcAgentVM.IncludeTerminate = string.Empty;
                        UcAmountVM.wCurrCode = PurchaseResultData.wCurrCode;
                        UcAmountVM.wAmount = PurchaseResultData.wCost;
                        SelectedPurchaseType = PurchaseResultData.wType;
                        SelectedPurchaseStatus = PurchaseResultData.wPurchaseStatus;
                        SelectedStatus = PurchaseResultData.wStatus.ToString();

                        LastCurrCode = PurchaseResultData.wCurrCode;
                        LastFxRate = PurchaseResultData.wCurrRate;
                        OrgPurchaseStatus = PurchaseResultData.wPurchaseStatus;
                        OrgCurrCode = PurchaseResultData.wCurrCode;
                        OrgFxRate = PurchaseResultData.wCurrRate;

                        if (SelectedPurchaseStatus == "OPEN" && SelectedStatus == "A") {
                            IsVisItem = Visibility.Visible;
                            IsEnablePurchaseStatus = false;
                            //IsEnable = true;

                            var uriSourceCP1 = new Uri(@"/RollsMary.Share;Component/Resources/images/payment_confirmation.png", UriKind.Relative);
                            ImageSourceExt1 = new System.Windows.Media.Imaging.BitmapImage(uriSourceCP1);
                            LabelExt1 = Lang.global_txtComplete;
                            Ext1ActionType = "COMPLETE";
                            Set_CommandVisibilty(CommandLst.Ext1Command);
                            Set_CommandEnable(CommandLst.Ext1Command, true);
                            Set_CommandEnable(CommandLst.AddCommand, true);
                            IsEnable = true;
                            IsEnableCustomerOrder = true;
                        } else {
                            IsVisItem = Visibility.Collapsed;
                            IsEnable = false;
                            IsEnableCustomerOrder = false;
                            Set_CommandEnable(CommandLst.SaveCommand, false);
                            Set_CommandEnable(CommandLst.AddCommand, false);
                        }

                        // For refresh mode
                        if (isReadOnly) {
                            IsVisItem = Visibility.Collapsed;
                            IsEnable = false;
                            IsEnableCustomerOrder = false;
                            Set_CommandEnable(CommandLst.SaveCommand, false);
                            Set_CommandEnable(CommandLst.AddCommand, false);
                            Set_CommandEnable(CommandLst.Ext1Command, false);
                        }

                        if (!string.IsNullOrEmpty(UcAgentVM.wAgentCodeIn)) {
                            IsCustomerOrder = true;
                            //UcAgentVM.wIsEnabled = false;
                        } else {
                            IsCustomerOrder = false;
                        }
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
        }

        private void LoadDtlLstData(long pRowID) {
            IsBusy = true;

            PurchaseDtlLstOldData = new ObservableCollection<GetPurchaseDtlLstResult>();
            if (PurchaseDtlLstData != null && PurchaseDtlLstData.Count > 0) {
                foreach (GetPurchaseDtlLstResult result in PurchaseDtlLstData.ToList()) {
                    GetPurchaseDtlLstResult _rc = new GetPurchaseDtlLstResult();
                    _rc = Utils.CastWithPropertyNames<GetPurchaseDtlLstResult>(result);
                    PurchaseDtlLstOldData.Add(_rc);
                }
            }
            try {
                GetPurchaseDtlLstRt _rt = new GetPurchaseDtlLstRt() {
                    pPurchaseRid = pRowID,
                    pStatus = 'A',
                    pPageNum = 1,
                    pPageSize = 9999,
                    pLang = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };
                GetPurchaseDtlLstRp _u = _repository.GetPurchaseDtlLst(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetPurchaseDtlLstResult[] _lst = _u.wLst;

                        if (IsVisItem == Visibility.Visible && SelectedPurchaseStatus == "OPEN") {
                            _u.wLst.ToList().ForEach(fe => fe.wIsDenyDel = "Y");
                        } else {
                            _u.wLst.ToList().ForEach(fe => fe.wIsDenyDel = "N");
                        }

                        _u.wLst.ToList().ForEach(fe => fe.wIsEnableConfirmQty = (fe.wIsSerialItem == 'N' && SelectedPurchaseStatus == "OPEN") ? true : false);
                        _u.wLst.ToList().ForEach(fe => fe.wConfirmQty = (fe.wIsSerialItem == 'Y' ? fe.wSerialItemCount : fe.wStockInQty));

                        if (isReadOnly) {
                            _u.wLst.ToList().ForEach(fe => fe.wIsDenyDel = "N");
                            _u.wLst.ToList().ForEach(fe => fe.wIsEnableConfirmQty = false);
                        }

                        PurchaseDtlLstData = new ObservableCollection<GetPurchaseDtlLstResult>(_lst);

                        // Re-Get Current User's Input in UI (Non-Serial Items)
                        if (PurchaseDtlLstOldData != null && PurchaseDtlLstOldData.Count > 0) {
                            PurchaseDtlLstData.Where(p => p.wIsSerialItem != 'Y').ToList().ForEach(fe => fe.wConfirmQty = PurchaseDtlLstOldData.Where(o => o.RowID == fe.RowID).Select(s => s.wConfirmQty).FirstOrDefault());
                        }
                        //__UcPagerVM.RecordCount = PurchaseDtlLstData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;


                        //已到期是當有設定有效期而又過期時, 由系統要自動改其狀態做 "已到期"
                        foreach (var item in PurchaseDtlLstData) {
                            if (item?.wValidDate != null && item.wValidDate?.ToString("yyyy-MM-dd") != "0001-01-01" && DateTime.Now.Date.CompareTo(item.wValidDate) > 0) {
                                item.wHandleStatus = "EXPIRE";
                                item.wHandleStatusName = SysInfo.mCRMDBLookup.FirstOrDefault(obj => obj.wType == "PURCHASE_HANDLE_STATUS" && obj.wStatus == 'A' && obj.wCode == "EXPIRE")?.wTitle ?? "";
                            } else {
                                item.wHandleStatusName = SysInfo.mCRMDBLookup.FirstOrDefault(obj => obj.wType == "PURCHASE_HANDLE_STATUS" && obj.wStatus == 'A' && obj.wCode == item.wHandleStatus)?.wTitle ?? "";
                            }
                        }

                    } else {
                        IsAddMode = true;
                        // __UcPagerVM.RecordCount = 0;
                        if (PurchaseDtlLstData != null)
                            PurchaseDtlLstData.Clear();

                        //__UcPagerVM.RecordCount = 0;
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
        #region Command

        //#region SaveCommand
        public override bool Before_SaveCommand() {
            string _msgStr = "";
            PurchaseConfirmQtyDtlLstData = null;
            //供應商
            if (SelectedVendorName == null) {
                if (!string.IsNullOrWhiteSpace(VendorName) && VendorLst != null && VendorLst.Count > 0) {
                    if (VendorLst.Count(obj => obj.Title == VendorName) == 0) {
                        VendorName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.msgSupplierError);
                        return false;
                    } else {
                        SelectedVendorName = VendorLst.FirstOrDefault(dl => dl.Title == VendorName);
                    }
                } else if (!string.IsNullOrWhiteSpace(VendorName) && (VendorLst == null || VendorLst.Count == 0)) {
                    VendorName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.msgSupplierError);
                    return false;
                }
            }
            //入貨倉庫
            if (Selectedhouse == null) {
                if (!string.IsNullOrWhiteSpace(HouseName) && WarehouseLst != null && WarehouseLst.Count > 0) {
                    if (WarehouseLst.Count(obj => obj.Title == HouseName) == 0) {
                        HouseName = string.Empty;
                        ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wInWarehouse)));
                        return false;
                    } else {
                        Selectedhouse = WarehouseLst.FirstOrDefault(dl => dl.Title == HouseName);
                    }
                } else if (!string.IsNullOrWhiteSpace(HouseName) && (WarehouseLst == null || WarehouseLst.Count == 0)) {
                    HouseName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wInWarehouse)));
                    return false;
                }
            }
            if (string.IsNullOrEmpty(InputLotNo)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wLotNo)));
                return false;
            } else if (string.IsNullOrEmpty(SelectedVendor)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wVendorName)));
                return false;
            } else if (string.IsNullOrEmpty(SelectedWarehouse)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wInWarehouse)));
                return false;
            } else if (string.IsNullOrEmpty(SelectedPurchaseType)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wType)));
                return false;
            } else if (string.IsNullOrEmpty(SelectedPurchaseStatus)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wPurchaseStatus)));
                return false;
            } else if (IsCustomerOrder && string.IsNullOrEmpty(UcAgentVM.wAgentCodeIn)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtOrderAccount)));
                return false;
            } else if (ParamIn.bActionType == ActionType.UPDATE && PurchaseResultOldData != null &&
                                        PurchaseResultOldData.wPurchaseStatus != SelectedPurchaseStatus && SelectedPurchaseStatus == "COMPLETE" &&
                                        (PurchaseDtlLstData == null || (PurchaseDtlLstData != null && PurchaseDtlLstData.Count == 0))) {
                ShowMessage(DialogType.Caution, Lang.msgInvalidData_NoPurchaseDtl_CompleteStatus);
                return false;
            } else if (ParamIn.bActionType == ActionType.UPDATE && PurchaseResultOldData != null &&
                PurchaseResultOldData.wPurchaseStatus != SelectedPurchaseStatus && SelectedPurchaseStatus == "COMPLETE" &&
                PurchaseResultOldData.wStatus != Convert.ToChar(SelectedStatus) && SelectedStatus == "T") {

                _msgStr = "\r\n" + Lang.wPurchaseStatus + ":" + PurchaseStatusLst.Where(q => q.Key == SelectedPurchaseStatus).FirstOrDefault().Title;
                _msgStr += "\r\n" + Lang.wStatus + ":" + StatusLst.Where(q => q.Key == SelectedStatus).FirstOrDefault().Title;
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInvalidInputData, string.Concat(_msgStr)));
                return false;
            }

            if (SelectedPurchaseStatus == "OPEN" && ParamIn.bActionType != ActionType.INSERT && PurchaseDtlLstData != null) {
                string _msg = "";
                if (!CheckValidItemByUpperBound(ref _msg)) {
                    ShowMessage(DialogType.Caution, _msg);
                    return false;
                }
            }
            ////#region Pop- Up in Completed Status ==> generate Next batch No 
            ////if (ParamIn.bActionType == ActionType.UPDATE && PurchaseResultOldData != null &&
            ////        PurchaseResultOldData.wPurchaseStatus != SelectedPurchaseStatus &&
            ////        SelectedPurchaseStatus == "COMPLETE") {

            ////    ModelBase _param = new ModelBase() { bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.PURCHASECONFIRMQTYDTL };
            ////    _param.bPageActionType = "PurchaseConfirmQtyDetail";
            ////    _param.bRowID = CurrentRid;
            ////    _param.bData = PurchaseResultData;
            ////    CreatePopup(typeof(PurchaseConfirmQtyDtlView), "", _param, true, ActionType.UPDATE, true, true);

            ////    if (_param.bPageActionType.Equals("PurchaseConfirmQtyDetail") && _param.bData != null) {
            ////        // add Confirmed List
            ////        PurchaseConfirmQtyDtlLstData = (ObservableCollection<GetPurchaseDtlLstResult>)_param.bData;
            ////        if (PurchaseConfirmQtyDtlLstData != null && PurchaseConfirmQtyDtlLstData.Count > 0) {
            ////            decimal _totalCost = 0;
            ////            _totalCost = PurchaseConfirmQtyDtlLstData.Where(q => q.RecordState == "U" || q.wQty == q.wConfirmQty).Sum(u => u.wUnitCost * u.wQty * u.wCurrRate);
            ////            UcAmountVM.wAmount = PurchaseResultData.wCurrRate == 0 ? 0 : (_totalCost / UcAmountVM.wFxRate);
            ////        }

            ////    } else {
            ////        return false;
            ////    }
            ////}
            ////#endregion
            if (PurchaseResultOldData != null && PurchaseResultOldData.wPurchaseStatus != SelectedPurchaseStatus && SelectedPurchaseStatus == "COMPLETE") {
                string _msg = "";
                if (!CheckValidItem(ref _msg)) {
                    ShowMessage(DialogType.Caution, _msg);
                    return false;
                } else {
                    // add Confirmed List

                    PurchaseConfirmQtyDtlLstData = new ObservableCollection<GetPurchaseDtlLstResult>();
                    // remove exist details and would be ordered by next batch no. (means that product does not receive)
                    foreach (GetPurchaseDtlLstResult result in PurchaseDtlLstData.ToList()) {
                        GetPurchaseDtlLstResult _rc = new GetPurchaseDtlLstResult();
                        _rc = Utils.CastWithPropertyNames<GetPurchaseDtlLstResult>(result);
                        PurchaseConfirmQtyDtlLstData.Add(_rc);
                    }

                    PurchaseConfirmQtyDtlLstData.Where(q => q.wConfirmQty == 0).ToList().ForEach(fe => { fe.RecordState = "D"; fe.wStockInQty = 0; });

                    // Generate New PO Details
                    foreach (GetPurchaseDtlLstResult result in PurchaseConfirmQtyDtlLstData.Where(q => q.wBal > 0).ToList()) {
                        GetPurchaseDtlLstResult _rc = new GetPurchaseDtlLstResult();
                        _rc = Utils.CastWithPropertyNames<GetPurchaseDtlLstResult>(result);

                        _rc.RowID = -1;
                        _rc.wPurchaseRid = 0;
                        _rc.wConfirmQty = 0;
                        _rc.wStockInQty = 0;
                        _rc.wQty = result.wBal;
                        _rc.wBal = 0;
                        _rc.RecordState = "I";
                        PurchaseConfirmQtyDtlLstData.Add(_rc);
                    }

                    // Update the final Qty in Details   
                    PurchaseConfirmQtyDtlLstData.Where(q => q.RowID >= 0 && q.wConfirmQty > 0).ToList().ForEach(fe => { fe.RecordState = "U"; fe.wQty = fe.wConfirmQty; fe.wStockInQty = fe.wConfirmQty; });
                    if (PurchaseConfirmQtyDtlLstData != null && PurchaseConfirmQtyDtlLstData.Count > 0) {
                        decimal _totalCost = 0;
                        _totalCost = PurchaseConfirmQtyDtlLstData.Where(q => q.RecordState == "U" || q.wQty == q.wConfirmQty).Sum(u => u.wUnitCost * u.wQty * u.wCurrRate);
                        UcAmountVM.wAmount = PurchaseResultData.wCurrRate == 0 ? 0 : (_totalCost / UcAmountVM.wFxRate);
                    }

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
                        IsVisEditMode = Visibility.Visible;
                        Set_CommandEnable(CommandLst.AddCommand, true);
                        LoadPurchaseStatus();
                        LoadData(CurrentRid);
                        LoadDtlLstData(CurrentRid);
                        //IsEnableCustomerOrder = false;

                        if (SelectedPurchaseStatus == "OPEN")
                            UcAgentVM.wIsEnabled = true;
                        else
                            UcAgentVM.wIsEnabled = false;

                        IsEnableLotNo = false;
                    } else {
                        Run_CloseCommand();
                    }
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Item Detail", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }


        private bool SaveResults() {
            try {
                if ((base.UpdateUserRid ?? 0) == 0) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1}", "Purchase Details - Missing UpdateUserRid", ParamIn.bActionType.ToString()));
                    return false;
                }
                PurchaseResultData.RowID = CurrentRid;
                PurchaseResultData.wVendorRid = Convert.ToInt64(SelectedVendor);
                PurchaseResultData.wLotNo = SelectedVendor.Substring(0, 2) + SelectedVendor.Substring(SelectedVendor.Length - 4) + "-" + InputLotNo.Replace(" ", "");
                PurchaseResultData.wInWarehouseRid = Convert.ToInt64(SelectedWarehouse);
                PurchaseResultData.wAgentCodeIn = UcAgentVM.wAgentCodeIn ?? "";
                PurchaseResultData.wCurrCode = UcAmountVM.wCurrCode;
                PurchaseResultData.wCurrRate = UcAmountVM.wFxRate;
                PurchaseResultData.wCost = UcAmountVM.wAmount;
                PurchaseResultData.wType = SelectedPurchaseType;
                PurchaseResultData.wPurchaseStatus = SelectedPurchaseStatus;
                PurchaseResultData.wStatus = Convert.ToChar(SelectedStatus);
                PurchaseResultData.wUpdBy = (long)base.UpdateUserRid;

                PurchaseResultData.RecordState = Utils.ParseActionType(ParamIn.bActionType).ToString();

                SetPurchaseRt _rt = new SetPurchaseRt();
                int _hdrCnt = 1;
                int _count = 1;
                if (PurchaseConfirmQtyDtlLstData != null && PurchaseConfirmQtyDtlLstData.Where(q => q.RecordState == "I").ToList().Count > 0) {
                    _hdrCnt++;
                }
                GetPurchaseResult[] _lst = new GetPurchaseResult[_hdrCnt];

                _lst[0] = PurchaseResultData;

                // Clone Header
                if (_hdrCnt > 1) {
                    _lst[1] = Utils.CastWithPropertyNames<GetPurchaseResult>(PurchaseResultData);
                    _lst[1].RowID = 0;
                    _lst[1].wPurchaseStatus = "OPEN";
                    _lst[1].wCrtDt = RollsMary.Share.Utils.Now;
                    _lst[1].wUpdDt = _lst[1].wCrtDt;
                    _lst[1].RecordState = "I";

                    int _newBatchNo = 1;
                    int.TryParse(_lst[0].wBatchNo.ToString(), out _newBatchNo);
                    _newBatchNo++;

                    _lst[1].wBatchNo = _newBatchNo.ToString();
                    _lst[1].wCost = _lst[1].wCurrRate == 0 ? 0 : ((PurchaseConfirmQtyDtlLstData.Where(q => q.RecordState == "I").Sum(u => u.wUnitCost * u.wQty * u.wCurrRate)) / _lst[1].wCurrRate);
                }

                if (PurchaseConfirmQtyDtlLstData != null && PurchaseConfirmQtyDtlLstData.Count > 0) {
                    GetPurchaseDtlResult[] _dtlLst = new GetPurchaseDtlResult[PurchaseConfirmQtyDtlLstData.Count];
                    _count = 0;
                    foreach (var _rc in PurchaseConfirmQtyDtlLstData) {
                        if (_rc.RecordState == "U") {
                            _rc.wStockInQty = _rc.wConfirmQty;
                        }
                        _dtlLst[_count] = Utils.CastWithPropertyNames<GetPurchaseDtlResult>(_rc);
                        //_dtlLst[_count].RecordState = "U";
                        _count++;
                    }

                    _rt.pDtlLst = _dtlLst;
                } else if (PurchaseDtlLstData != null && PurchaseDtlLstData.Count > 0) {
                    GetPurchaseDtlResult[] _dtlLst = new GetPurchaseDtlResult[PurchaseDtlLstData.Count];
                    _count = 0;
                    foreach (var _rc in PurchaseDtlLstData) {
                        _rc.wStockInQty = _rc.wConfirmQty;
                        _dtlLst[_count] = Utils.CastWithPropertyNames<GetPurchaseDtlResult>(_rc);
                        _dtlLst[_count].RecordState = "U";
                        _count++;
                    }
                    _rt.pDtlLst = _dtlLst;
                }

                _rt.pLst = _lst;

                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bIp = LoginInfo.wCurrentIp;

                //datime 转string 转到WCF 解决时区
                if (_rt.pLst != null) {
                    foreach (var item in _rt.pLst) {
                        item.wMaturityDt = item.wMaturityDate?.ToString(ConstantString.STR_DATE);
                        item.wCrtDateTime = item.RecordState == "I" ? DateTime.Now.ToString(ConstantString.STR_DATETIME_LONG) : item.wCrtDt.ToString(ConstantString.STR_DATETIME_LONG);
                        item.wUpDateTime = DateTime.Now.ToString(ConstantString.STR_DATETIME_LONG);
                    }
                }

                if (_rt.pDtlLst != null)
                    _rt.pDtlLst.Foreach(item => item.wValidDt = item.wValidDate?.ToString(ConstantString.STR_DATE));

                SetPurchaseRp _rp = _repository.SetPurchase(_rt);
                if (!_rp.msg.Equals("OK")) {
                    if (_rp.ErrCode == 50001) {
                        ShowMessage(DialogType.Error, Lang.msgDuplicatedRefNo);
                        return false;
                    } else {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Purchase Details", ParamIn.bActionType.ToString(), _rp.msg));
                        return false;
                    }
                } else {
                    if (_rp != null && _rp.wLst.Count() > 0) {
                        PurchaseResultData.RowID = _rp.wLst.FirstOrDefault().RowID;
                        CurrentRid = PurchaseResultData.RowID;
                        LastCurrCode = PurchaseResultData.wCurrCode;
                        LastFxRate = PurchaseResultData.wCurrRate;
                        OrgPurchaseStatus = PurchaseResultData.wPurchaseStatus;
                        OrgCurrCode = PurchaseResultData.wCurrCode;
                        OrgFxRate = PurchaseResultData.wCurrRate;
                    }
                    //设置初始数据 check click Esc button 要改成詢問是否跳出
                    SetOriginalData();
                    ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);

                    if (IsCustomerOrder && __original_Status == "OPEN" && PurchaseResultData.wPurchaseStatus == "COMPLETE"
                        && __original_Status != PurchaseResultData.wPurchaseStatus) {
                        this.SendSMS(PurchaseResultData.RowID);
                    }
                    __original_Status = PurchaseResultData.wPurchaseStatus;
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Purchase Details", ParamIn.bActionType.ToString(), ex.Message));
                return false;
            }
            return true;
        }
        #endregion

        #region Send SMS
        private void SendSMS(long pPurchaseRid) {
            if (pPurchaseRid > 0) {
                try {
                    CreatePopup(typeof(PopupCRMSMSPreviewView), "", new ModelBase() {
                        bPageActionType = SMSTemplateType.SMS_CRM_INVENTORY_PURCHASE,
                        bRowID = pPurchaseRid,
                        bRefNo = "SMS_CRM_INVENTORY_PURCHASE",
                        bGuid = __nonceGuid
                    }, true);
                } catch (Exception ex) {
                    ShowMessage(DialogType.Error, string.Format("{0} - {1}", Lang.global_msgErrSMS, ex.Message));
                }
            }
        }
        #endregion

        #region Del Record
        private void DelItem(object pRecord) {
            IsBusy = true;
            try {
                GetPurchaseDtlLstResult _result = pRecord as GetPurchaseDtlLstResult;
                _result.wUpdBy = (long)base.UpdateUserRid;
                _result.RecordState = "D";

                SetPurchaseDtlRt _setRt = new SetPurchaseDtlRt();
                GetPurchaseDtlResult[] _lst = new GetPurchaseDtlResult[1];
                _lst[0] = Utils.CastWithPropertyNames<GetPurchaseDtlResult>(_result);
                _setRt.pLst = _lst;
                _setRt.bMainCompNo = LoginInfo.wCompMainNo;
                _setRt.bIp = LoginInfo.wCurrentIp;

                SetPurchaseDtlRp _setRp = _repository.SetPurchaseDtl(_setRt);

                if (!_setRp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Purchase Details - Delete", ParamIn.bActionType.ToString(), _setRp.msg));
                } else {
                    ShowMessage(DialogType.Information, Lang.Msg_DelSuccess);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Purchase Details - Delete", ex.Message));
            } finally {
                IsBusy = false;
            }
        }
        public override void Run_AddCommand() {
            NewItemDtl();
            base.Run_AddCommand();
        }
        public override void Run_DelCommand() {
            try {
                PurchaseResultData.wUpdBy = (long)base.UpdateUserRid;
                PurchaseResultData.RecordState = Utils.ParseActionType(ActionType.DELETE).ToString();
                SetPurchaseRt _rt = new SetPurchaseRt();
                int _hdrCnt = 1;
                int _count = 1;
                GetPurchaseResult[] _lst = new GetPurchaseResult[_hdrCnt];
                _lst[0] = PurchaseResultData;
                if (PurchaseConfirmQtyDtlLstData != null && PurchaseConfirmQtyDtlLstData.Count > 0) {
                    GetPurchaseDtlResult[] _dtlLst = new GetPurchaseDtlResult[PurchaseConfirmQtyDtlLstData.Count];
                    _count = 0;
                    foreach (var _rc in PurchaseConfirmQtyDtlLstData) {
                        _dtlLst[_count] = Utils.CastWithPropertyNames<GetPurchaseDtlResult>(_rc);
                        _count++;
                    }

                    _rt.pDtlLst = _dtlLst;
                } else if (PurchaseDtlLstData != null && PurchaseDtlLstData.Count > 0) {
                    GetPurchaseDtlResult[] _dtlLst = new GetPurchaseDtlResult[PurchaseDtlLstData.Count];
                    _count = 0;
                    foreach (var _rc in PurchaseDtlLstData) {
                        _rc.wStockInQty = _rc.wConfirmQty;
                        _dtlLst[_count] = Utils.CastWithPropertyNames<GetPurchaseDtlResult>(_rc);
                        _dtlLst[_count].RecordState = "U";
                        _count++;
                    }
                    _rt.pDtlLst = _dtlLst;
                }

                _rt.pLst = _lst;

                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bIp = LoginInfo.wCurrentIp;

                SetPurchaseRp _rp = _repository.SetPurchase(_rt);
                if (!_rp.msg.Equals("OK")) {
                    if (_rp.ErrCode == 50001) {
                        ShowMessage(DialogType.Error, Lang.msgDuplicatedRefNo);
                    } else {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Purchase Details", ParamIn.bActionType.ToString(), _rp.msg));
                    }
                } else {
                    base.Run_DelCommand();
                    base.Run_CloseCommand();
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Purchase Details", ParamIn.bActionType.ToString(), ex.Message));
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
        #region UcAmountVM
        void __ucAmountVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wCurrCode":
                case "wFxRate":
                    if (LastCurrCode != __ucAmountVM.wCurrCode || LastFxRate != __ucAmountVM.wFxRate) {
                        LoadDtlLstData(CurrentRid);
                        ReCalcCost();
                    }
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
        private void LoadPurchaseType() {
            //IsBusy = true;
            try {
                ObservableCollection<Option> sList = new ObservableCollection<Option>();
                if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                    foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "PURCHASE_TYPE" && (obj.wStatus == 'A' || (!string.IsNullOrEmpty(SelectedPurchaseType) && obj.wCode == SelectedPurchaseType))))
                        sList.Add(new Option { Title = result.wTitle, Key = result.wCode.ToString() });
                }
                PurchaseTypeLst = sList;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                //IsBusy = false;
            }
        }
        private void LoadVendor() {
            IsBusy = true;
            try {
                ObservableCollection<Option> _lst = new ObservableCollection<Option>();
                GetVendorLstRp _rp = _repository.GetVendorLst(new GetVendorLstRt() { pName = "", pTel = "", pStatus = ' ', pPageNum = 1, pPageSize = 99999, bIp = LoginInfo.wCurrentIp });
                if (_rp != null && _rp.wLst.Count() > 0) {
                    foreach (GetVendorLstResult result in _rp.wLst.Where(q => q.wStatus == 'A' || q.RowID == Convert.ToInt64(string.IsNullOrEmpty(SelectedVendor) ? "0" : SelectedVendor)).ToList())
                        _lst.Add(new Option { Title = (LoginInfo.wUsrSysLang == "zh-TW" ? result.wCName : result.wEName), Key = result.RowID.ToString() });
                }
                VendorLst = _lst;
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

                WarehouseLstResultData = new List<GetWarehouseLstResult>();

                GetWarehouseLstRp _rp = _repository.GetWarehouseLst(new GetWarehouseLstRt() { pRowID = 0, pName = "", pDepartmentCode = "", pCounterRid = 0, pIsDefault = ' ', pWarehouseRidXML = null, pStatus = ' ', pPageNum = 1, pPageSize = 99999, bIp = LoginInfo.wCurrentIp });
                if (_rp != null && _rp.wLst.Count() > 0) {
                    foreach (GetWarehouseLstResult result in _rp.wLst.Where(q => (q.wStatus == 'A' || q.RowID == Func.ConvertStringToInt64(SelectedWarehouse)) && ((ParamIn.bActionType == ActionType.UPDATE && q.RowID == Func.ConvertStringToInt64(SelectedWarehouse)) || (q.wDepartmentCode == LoginInfo.wDept && q.wCounterRid == LoginInfo.wServiceCounterRid))).ToList()) {
                        WarehouseLstResultData.Add(result);
                        _lst.Add(new Option { Title = (LoginInfo.wUsrSysLang == "zh-TW" ? result.wCName : result.wEName), Key = result.RowID.ToString() });
                    }

                }
                WarehouseLst = _lst;
                InWarehouseLst = _lst;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }
        private void LoadPurchaseStatus() {
            IsBusy = true;
            try {
                string _scopeType = "STATE";
                string _processType = "INVENTORY_PURCHASE";

                ObservableCollection<Option> _lst = new ObservableCollection<Option>();
                GetProcessLstRp _rp = _repository.GetProcessLst(new GetProcessLstRt() { pScopeType = _scopeType, pProcessType = _processType, bIp = LoginInfo.wCurrentIp });

                // add current status
                //_lst.Add(new Option { Title = RollsMary.Share.Utils.GetLangByKey(_processType + "_" + SelectedPurchaseStatus), Key = SelectedPurchaseStatus });
                _lst.Add(new Option { Title = SysInfo.mCRMDBLookup.Where(x => x.wType.Equals(_processType) && x.wCode.Equals(SelectedPurchaseStatus)).FirstOrDefault().wTitle, Key = SelectedPurchaseStatus });

                if (ParamIn.bActionType == ActionType.UPDATE) {
                    if (_rp != null && _rp.wLst.Count() > 0) {
                        foreach (GetProcessLst_InventoryResult result in _rp.wLst.Where(q => q.wPreviousStepValue == SelectedPurchaseStatus).ToList())
                            //_lst.Add(new Option { Title = RollsMary.Share.Utils.GetLangByKey(_processType + "_" + result.wCurrectStepValue), Key = result.wCurrectStepValue });
                            _lst.Add(new Option { Title = SysInfo.mCRMDBLookup.Where(x => x.wType.Equals(_processType) && x.wCode.Equals(result.wCurrectStepValue)).FirstOrDefault().wTitle, Key = result.wCurrectStepValue });
                    }
                }
                PurchaseStatusLst = _lst;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }
        private void ReCalcCost() {
            decimal _amount = 0;
            if (PurchaseDtlLstData != null && PurchaseDtlLstData.Count() > 0) {
                foreach (GetPurchaseDtlLstResult result in PurchaseDtlLstData.ToList()) {
                    _amount += result.wUnitCost * result.wQty * result.wCurrRate;
                }
            }
            UcAmountVM.wAmount = UcAmountVM.wFxRate == 0 ? 0 : (_amount / UcAmountVM.wFxRate);
            LastCurrCode = UcAmountVM.wCurrCode;
            LastFxRate = PurchaseResultData.wCurrRate;
        }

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
        private bool CheckValidItemByUpperBound(ref string pMsg) {
            bool _rtn;
            _rtn = true;
            pMsg = "";
            foreach (GetPurchaseDtlLstResult result in PurchaseDtlLstData) {
                if (result.wQty < result.wConfirmQty) {
                    pMsg = result.wItemName + "\r\n" + string.Format(Lang.msgNotAllowMoreThan, string.Concat(Lang.wConfirmQty), string.Concat(Lang.wQuantity));
                    _rtn = false;
                    break;
                }
            }
            return _rtn;
        }

        private bool CheckValidItem(ref string pMsg) {
            bool _rtn;
            bool _isAllCancel = true;
            _rtn = true;
            pMsg = "";
            foreach (GetPurchaseDtlLstResult result in PurchaseDtlLstData) {
                if (result.wQty < result.wConfirmQty) {
                    pMsg = result.wItemName + "\r\n" + string.Format(Lang.msgNotAllowMoreThan, string.Concat(Lang.wConfirmQty), string.Concat(Lang.wQuantity));
                    _rtn = false;
                    break;
                } else if ((result.wQty - result.wConfirmQty) != result.wBal) {
                    pMsg = "System Error, (wQty - wConfirmQty) not match with wBal";
                    _rtn = false;
                    break;
                }

                if (result.wConfirmQty > 0) {
                    _isAllCancel = false;
                }
            }
            if (_isAllCancel && _rtn) {
                pMsg = string.Format(Lang.msgNotAllowAllInZero);
                _rtn = false;
            }
            return _rtn;
        }
        #region private function
        private void _UcAgentVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wAgentCodeIn":
                    if (IsCustomerOrder == false && PurchaseResultData.wPurchaseStatus == "OPEN") {
                        IsCustomerOrder = true;
                    }
                    break;
                default:
                    break;
            }
        }
        #endregion

        #region Set/Compare Original Data
        private void SetOriginalData() {
            _originalPurchaseDtlLstData = new ObservableCollection<GetPurchaseDtlLstResult>();
            _originalInputLotNo = InputLotNo;
            _originalVendorName = SelectedVendorName?.Key ?? "";
            _originalIsCustomerOrder = IsCustomerOrder;
            _originalUcAgentVMCodeIn = UcAgentVM?.wAgentCodeIn ?? "";
            _originalSelectedhouse = Selectedhouse?.Key ?? "";
            _originalUcAmountVMCurrCode = UcAmountVM?.wCurrCode ?? "";
            _originalUcAmountVMAmount = UcAmountVM?.wAmount ?? 0;
            _originalSelectedPurchaseType = SelectedPurchaseType;
            _originalRemarks = PurchaseResultData?.wRemarks ?? "";
            _originalStoreLocation = PurchaseResultData?.wStoreLocation ?? "";
            _originalNoticeRecord = PurchaseResultData?.wNoticeRecord ?? "";
            _originalMaturityDate = PurchaseResultData?.wMaturityDate;
            if (PurchaseDtlLstData != null) {
                foreach (var item in PurchaseDtlLstData) {
                    var p = (GetPurchaseDtlLstResult)RollsMary.Share.Utils.CloneObject(item);
                    _originalPurchaseDtlLstData.Add(p);
                }
            } else {
                _originalPurchaseDtlLstData = new ObservableCollection<GetPurchaseDtlLstResult>();
            }
        }

        private bool CompareOriginalData() {
            if (_originalInputLotNo != InputLotNo)
                return false;
            if (_originalVendorName != (SelectedVendorName?.Key ?? ""))
                return false;
            if (_originalIsCustomerOrder != IsCustomerOrder)
                return false;
            if (_originalUcAgentVMCodeIn != (UcAgentVM?.wAgentCodeIn ?? ""))
                return false;
            if (_originalSelectedhouse != (Selectedhouse?.Key ?? ""))
                return false;
            if (_originalUcAmountVMCurrCode != (UcAmountVM?.wCurrCode ?? ""))
                return false;
            if (_originalUcAmountVMAmount != (UcAmountVM?.wAmount ?? 0))
                return false;
            if (_originalSelectedPurchaseType != SelectedPurchaseType)
                return false;
            if (_originalRemarks != (PurchaseResultData?.wRemarks ?? ""))
                return false;
            if (_originalStoreLocation != (PurchaseResultData?.wStoreLocation ?? ""))
                return false;
            if (_originalNoticeRecord != (PurchaseResultData?.wNoticeRecord ?? ""))
                return false;
            if (_originalMaturityDate != (PurchaseResultData?.wMaturityDate))
                return false;
            if (_originalPurchaseDtlLstData.Count != (PurchaseDtlLstData?.Count() ?? 0))
                return false;
            if (PurchaseDtlLstData != null)
                foreach (var item in PurchaseDtlLstData) {
                    foreach (var p in _originalPurchaseDtlLstData) {
                        if (item.RowID == p.RowID && (item.wCurrCode != p.wCurrCode || item.wQty != p.wQty || item.wStatus != p.wStatus || item.wUnitCost != p.wUnitCost || item.wConfirmQty != p.wConfirmQty))
                            return false;
                    }
                }
            return true;
        }

        #endregion

    }

}
