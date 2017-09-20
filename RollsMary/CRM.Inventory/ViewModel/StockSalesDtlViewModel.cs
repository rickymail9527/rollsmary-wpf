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
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Input;
using System.Windows.Controls;

namespace CRM.Inventory.ViewModel {

    /// <summary>
    /// CRM > 庫存 > 銷售管理 > 貨品銷售記錄 
    /// </summary>
    public class StockSalesDtlViewModel : ViewModelBase {
        #region Clean up
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__UcPagerVM != null) {
                __UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                __UcPagerVM.Cleanup();
            }
            if (_UcAgentVM != null) {
                _UcAgentVM.Reset();
                _UcAgentVM = null;
            }
            if (_UcAgentVM_Recipient != null) {
                _UcAgentVM_Recipient.Reset();
                _UcAgentVM_Recipient = null;
            }
            base.Cleanup();

            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<StockSalesDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region private properties
        private IInventoryRepository _repository;
        private string _lastWarehouse = string.Empty;
        #endregion private properties
        public StockSalesDtlViewModel(IInventoryRepository pRepository) {
            _repository = pRepository;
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

        private RollsMary.Base.ViewModel.UserControls.UcAgentViewModel _UcAgentVM_Recipient;
        public RollsMary.Base.ViewModel.UserControls.UcAgentViewModel UcAgentVM_Recipient {
            get {

                if (_UcAgentVM_Recipient == null) {
                    _UcAgentVM_Recipient = new RollsMary.Base.ViewModel.UserControls.UcAgentViewModel(this.FunctionCd);
                }
                return _UcAgentVM_Recipient;
            }
        }

        private Option __selectedDepartment;

        public Option SelectedDepartment {
            get {
                return __selectedDepartment;
            }
            set {
                Set(() => SelectedDepartment, ref __selectedDepartment, value);
                wDepartment = value != null ? value.Key : string.Empty;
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

        private string __wStaff;

        public string wStaff {
            get { return this.__wStaff; }
            set {
                Set(() => wStaff, ref __wStaff, value);
            }
        }

        private bool __isUpdate;
        public bool IsUpdate {
            get { return this.__isUpdate; }
            set {
                Set(() => IsUpdate, ref __isUpdate, value);
            }
        }

        private string __wStaffName;

        public string wStaffName {
            get { return this.__wStaffName; }
            set {
                Set(() => wStaffName, ref __wStaffName, value);
            }
        }

        private string __wDepartment;

        public string wDepartment {
            get { return this.__wDepartment; }
            set {
                if (__wDepartment == value)
                    return;

                Set(() => wDepartment, ref __wDepartment, value);
                if (!IsUpdate) {
                    if (!string.IsNullOrEmpty(__wDepartment)) {
                        MUsersLists = _repository.GetUsers_ByDept(new GetUsers_ByDeptRt { pDept = __wDepartment, pStatus = "ACTIVE", bLangCd = LoginInfo.wUsrSysLang });
                        if (MUsersLists.msg.Equals("OK") && MUsersLists.wRecordCount > 0) {
                            StaffLst = MUsersLists.wLst.ToList();
                            __tmpStaffLst = StaffLst.Select(s => s).ToList();
                        }
                    } else {
                        StaffLst = new List<GetUsers_ByDeptResult>();
                        __tmpStaffLst = new List<GetUsers_ByDeptResult>();
                        wStaffName = string.Empty;
                        wStaff = string.Empty;
                    }
                }
                if (!string.IsNullOrEmpty(__wDepartment)) {
                    MUsersLists = _repository.GetUsers_ByDept(new GetUsers_ByDeptRt { pDept = __wDepartment, pStatus = "ACTIVE", bLangCd = LoginInfo.wUsrSysLang });
                    if (MUsersLists.msg.Equals("OK") && MUsersLists.wRecordCount > 0) {
                        StaffLst = MUsersLists.wLst.ToList();
                        __tmpStaffLst = StaffLst.Select(s => s).ToList();
                    }
                }
            }
        }

        private ObservableCollection<Option> __departmentLst;

        public ObservableCollection<Option> DepartmentLst {
            get { return this.__departmentLst; }
            set {
                Set(() => DepartmentLst, ref __departmentLst, value);
            }
        }


        private ICommand _getStaffSalesCommand;

        public ICommand GetStaffSalesCommand {
            get {
                if (_getStaffSalesCommand == null) {
                    _getStaffSalesCommand = new RelayCommand<object>((param) => OnGetStaffSalesCommand((param as string)));
                }
                return _getStaffSalesCommand;
            }
        }

        private string __comboText;
        public string ComboText {
            get {
                return __comboText;
            }
            set {
                Set(() => ComboText, ref __comboText, value);
                IsDirty = true;
            }
        }

        private string __cmbStaffText;
        public string cmbStaffText {
            get {
                return __cmbStaffText;
            }
            set {
                if (__cmbStaffText == value)
                    return;

                Set(() => cmbStaffText, ref __cmbStaffText, value);
                if (__tmpStaffLst != null) {
                    if (!string.IsNullOrEmpty(value))
                        StaffLst = __tmpStaffLst.Where(obj => obj.wCName.ToLower().Contains(value.ToLower())).ToList();
                    else
                        StaffLst = __tmpStaffLst.ToList();
                }

                if (!IsInitState) {
                    ComboText = value;
                }
                RaisePropertyChanged("ShowStaffDropDown");
            }
        }

        private List<GetUsers_ByDeptResult> __tmpStaffLst;
        private List<GetUsers_ByDeptResult> __staffLst;
        public List<GetUsers_ByDeptResult> StaffLst {
            get { return this.__staffLst; }
            set {
                Set(() => StaffLst, ref __staffLst, value);
                if (StaffLst != null)
                    System.Diagnostics.Debug.WriteLine("####StaffLst" + StaffLst.Count().ToString() + cmbStaffText);
            }
        }

        private GetUsers_ByDeptResult __selectedStaff;

        public GetUsers_ByDeptResult SelectedStaff {
            get { return this.__selectedStaff; }
            set {
                Set(() => SelectedStaff, ref __selectedStaff, value);
                if (__selectedStaff != null) {
                    wStaffName = __selectedStaff.wCName;
                    wStaff = __selectedStaff.RowID.ToString();
                }
            }
        }
        #endregion

        private UcAmountViewModel __ucAmountVM;
        public UcAmountViewModel UcAmountVM {
            get {
                if (__ucAmountVM == null) {
                    __ucAmountVM = new UcAmountViewModel();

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

        private bool __IsEnable_Warehouse;
        public bool IsEnable_Warehouse {
            get { return __IsEnable_Warehouse; }
            set {
                Set(() => IsEnable_Warehouse, ref __IsEnable_Warehouse, value);
            }
        }

        private string _SelectedOutWarehouse;
        public string SelectedOutWarehouse {
            get { return this._SelectedOutWarehouse; }
            set {
                Set(() => SelectedOutWarehouse, ref _SelectedOutWarehouse, value);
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

        private string _SelectedPaymentMethod;
        public string SelectedPaymentMethod {
            get { return this._SelectedPaymentMethod; }
            set {
                Set(() => SelectedPaymentMethod, ref _SelectedPaymentMethod, value);
                IsVisAgentVM_Recipient = _SelectedPaymentMethod == "GC" ? Visibility.Visible : Visibility.Collapsed;
            }
        }
        private ObservableCollection<Option> __PaymentMethodLst;
        public ObservableCollection<Option> PaymentMethodLst {
            get { return this.__PaymentMethodLst; }
            set {
                Set(() => PaymentMethodLst, ref __PaymentMethodLst, value);
                RaisePropertyChanged("PaymentMethodLst");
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

        private string _SelectedSalesStatus;
        public string SelectedSalesStatus {
            get { return this._SelectedSalesStatus; }
            set {
                Set(() => SelectedSalesStatus, ref _SelectedSalesStatus, value);
            }
        }
        private ObservableCollection<Option> __SalesStatusLst;
        public ObservableCollection<Option> SalesStatusLst {
            get { return this.__SalesStatusLst; }
            set {
                Set(() => SalesStatusLst, ref __SalesStatusLst, value);
                RaisePropertyChanged("SalesStatusLst");
            }
        }

        private long _CurrentRid;
        public long CurrentRid {
            get { return this._CurrentRid; }
            set {
                Set(() => CurrentRid, ref _CurrentRid, value);

            }
        }

        private GetStockSalesResult __StockSalesResultData;
        public GetStockSalesResult StockSalesResultData {
            get { return __StockSalesResultData; }
            set {
                Set(() => StockSalesResultData, ref __StockSalesResultData, value);
                RaisePropertyChanged("GetStockSalesResultData");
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

        private ObservableCollection<GetStockSalesDtlLstResult> __StockSalesDtlLstData;
        public ObservableCollection<GetStockSalesDtlLstResult> StockSalesDtlLstData {
            get { return __StockSalesDtlLstData; }
            set {
                Set(() => StockSalesDtlLstData, ref __StockSalesDtlLstData, value);
                RaisePropertyChanged("StockSalesDtlLstData");
            }
        }

        private ObservableCollection<GetItemLstResult> __ItemLstData;
        public ObservableCollection<GetItemLstResult> ItemLstData {
            get { return __ItemLstData; }
            set { Set(() => ItemLstData, ref __ItemLstData, value); }
        }
        private Option __selectedhouse;
        public Option Selectedhouse {
            get { return this.__selectedhouse; }
            set {
                Set(() => Selectedhouse, ref __selectedhouse, value);
                SelectedOutWarehouse = value != null ? value.Key : string.Empty;
            }
        }

        private GetUsers_ByDeptRp __mUsersLists;
        public GetUsers_ByDeptRp MUsersLists {
            get { return this.__mUsersLists; }
            set {
                Set(() => MUsersLists, ref __mUsersLists, value);
            }
        }

        private Visibility __IsVisAgentVM_Recipient;
        public Visibility IsVisAgentVM_Recipient {
            get { return __IsVisAgentVM_Recipient; }
            set {
                Set(() => IsVisAgentVM_Recipient, ref __IsVisAgentVM_Recipient, value);
            }
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.STOCKSALESDTL;
            ModuleTitle = "STOCKSALESDTL";
            TitleName = Lang.typeSTOCKSALESDTL_Core;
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
            UcAmountVM.IsEnabledwCurrCode = true;
            UcAmountVM.VisCompNo = false;
            UcAmountVM.VisCurrCode = Visibility.Collapsed;
            UcAmountVM.IsTenk = false;
            UcAmountVM.VisLocationGrp = false;
            UcAmountVM.IsShowAllCurr = false;
            UcAmountVM.wTxtAmount = Lang.wTotalPrice;


            UcAgentVM.wIsEnabled = true;
            UcAgentVM.wAgentCodeText = Lang.wDebitAgent;
            UcAgentVM.IsPopup = false;
            UcAgentVM.IsShowAgentRemark = false;

            UcAgentVM_Recipient.wIsEnabled = true;
            UcAgentVM_Recipient.wAgentCodeText = Lang.txtRecipientAgent;
            UcAgentVM_Recipient.IsPopup = false;
            UcAgentVM_Recipient.IsShowAgentRemark = false;
            IsVisAgentVM_Recipient = Visibility.Collapsed;

            LoadDepartment();

            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                if (ParamIn.bRowID > 0) {
                    LoadData(ParamIn.bRowID);
                    LoadDtlLstData(ParamIn.bRowID);
                    CurrentRid = ParamIn.bRowID;
                    IsVisEditMode = Visibility.Visible;

                } else {
                    StockSalesResultData.wStatus = 'A';
                }
            } else {
                StockSalesResultData = new GetStockSalesResult {
                    wOutWarehouseRid = 0,
                    wPaymentMethod = "",
                    wRefNo = "",
                    wDebitAgentCodeIn = "",
                    wSalesDt = DateTime.UtcNow.AddHours(8),
                    wSalesDeptCd = "",
                    wSalesmanRid = 0,
                    wSalesTotalPrice = 0,
                    wSalesStatus = "OPEN",
                    wStatus = 'A'
                };
                SelectedOutWarehouse = "";
                SelectedSalesStatus = StockSalesResultData.wSalesStatus;
                IsEnable_Warehouse = true;
                SelectedStatus = "A";
                SelectedDepartment = DepartmentLst.Where(q => q.Key == LoginInfo.wDept).FirstOrDefault();
                SelectedStaff = StaffLst.Where(q => q.RowID == LoginInfo.wUserRid).FirstOrDefault();
            }

            LoadOutWarehouse();
            LoadPaymentMethod();
            LoadSalesStatus();
            LoadStatus();
            Set_CommandEnable(CommandLst.DelCommand, this.CanDelete &&
                (string.Equals(StockSalesResultData.wStatus.ToString(), "A", StringComparison.OrdinalIgnoreCase)));
            base.Preload();
        }

        private void NewItemDtl() {
            ModelBase _param = new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.STOCKSALESDTL };
            //_param.bPageActionType = "StockSalesItemDetail";
            _param.bData = StockSalesDtlLstData;
            _param.bRowID = CurrentRid;
            _param.bRefNo = SelectedOutWarehouse;           // For generate Item Lot No.
            CreatePopup(typeof(StockSalesItemDtlView), "", _param, true, ActionType.INSERT, true, false);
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
            GetStockSalesDtlLstResult result = pRecord as GetStockSalesDtlLstResult;
            ModelBase _param = new ModelBase() { bRowID = result.RowID, bData = result, bActionType = ActionType.UPDATE, bRefNo = SelectedOutWarehouse, bFunctionCd = ViewModelCode.STOCKSALESDTL };
            CreatePopup(typeof(StockSalesItemDtlView), "", _param, true, ActionType.UPDATE, true, false);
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

        public override void Run_DelCommand() {
            try {
                StockSalesResultData.wUpdBy = (long)base.UpdateUserRid;
                StockSalesResultData.RecordState = Utils.ParseActionType(ActionType.DELETE).ToString();

                SetStockSalesRt _rt = new SetStockSalesRt();
                GetStockSalesResult[] _lst = new GetStockSalesResult[1];
                _lst[0] = StockSalesResultData;
                _rt.pLst = _lst;
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.pCompNo = LoginInfo.wCompNo;

                SetStockSalesRp _rp = _repository.SetStockSales(_rt);
                if (!_rp.msg.Equals("OK")) {
                    if (_rp.ErrCode == 50001) {
                        ShowMessage(DialogType.Error, Lang.msgDuplicatedRefNo);
                    } else {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Stock Sales Details", ParamIn.bActionType.ToString(), _rp.msg));
                    }
                } else {
                    base.Run_DelCommand();
                    base.Run_CloseCommand();
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Stock Sales Details", ParamIn.bActionType.ToString(), ex.Message));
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
                GetStockSalesRp _u = _repository.GetStockSales(new GetStockSalesRt() {
                    pRowID = pRowID
                });
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetStockSalesResult[] _lst = _u.wLst;
                        StockSalesResultData = _lst.FirstOrDefault();
                        CurrentRid = _lst.FirstOrDefault().RowID;
                        SelectedOutWarehouse = StockSalesResultData.wOutWarehouseRid.ToString();
                        if (OutWarehouseLst != null && OutWarehouseLst.Count > 0 && !string.IsNullOrEmpty(SelectedOutWarehouse)) {
                            Selectedhouse = OutWarehouseLst.Where(obj => obj.Key == SelectedOutWarehouse).FirstOrDefault();
                        }
                        SelectedPaymentMethod = StockSalesResultData.wPaymentMethod;
                        UcAgentVM.wAgentCodeIn = StockSalesResultData.wDebitAgentCodeIn;
                        UcAgentVM_Recipient.wAgentCodeIn = StockSalesResultData.wRecipientAgentCodeIn;
                        UcAmountVM.wAmount = StockSalesResultData.wSalesTotalPrice;
                        SelectedSalesStatus = StockSalesResultData.wSalesStatus.ToString();
                        SelectedStatus = StockSalesResultData.wStatus.ToString();
                        SelectedDepartment = DepartmentLst.Where(q => q.Key == StockSalesResultData.wSalesDeptCd).FirstOrDefault();
                        SelectedStaff = StaffLst.Where(q => q.RowID == StockSalesResultData.wSalesmanRid).FirstOrDefault();
                        _lastWarehouse = SelectedOutWarehouse;
                        IsEnable_Warehouse = false;
                    }
                    //LoadUsers();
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
                StockSalesDtlLstData = new ObservableCollection<GetStockSalesDtlLstResult>(list);
                __UcPagerVM.RecordCount = StockSalesDtlLstData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;

            } else {
                if (StockSalesDtlLstData != null)
                    StockSalesDtlLstData.Clear();

                __UcPagerVM.RecordCount = 0;
            }

            this.IsBusy = false;
        }

        private GetStockSalesDtlLstResult[] LoadDtlLstData(long pRowID, int pageNum, int pageSize) {
            IsBusy = true;
            try {

                GetItemLstRp _itemRp = _repository.GetItemLst(new GetItemLstRt() { pName = "", pIsSerialItem = ' ', pStatus = ' ', pBarcode = "", pCategoryRid = 0, pPageNum = 1, pPageSize = 999999 });

                GetStockSalesDtlLstRt _rt = new GetStockSalesDtlLstRt() {
                    pStockSalesRid = pRowID,
                    pLang = LoginInfo.wUsrSysLang,
                    pStatus = 'A',
                    pPageNum = pageNum,
                    pPageSize = pageSize
                };
                GetStockSalesDtlLstRp _u = _repository.GetStockSalesDtlLst(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetStockSalesDtlLstResult[] _lst = _u.wLst;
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
            if (string.IsNullOrEmpty(SelectedOutWarehouse)) {
                ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.msgOutWarehouseError)));
                return false;
            }
            /*else if (string.IsNullOrEmpty(StockSalesResultData.wRefNo)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wRefNo)));
                return false;
            } */
            else if (string.IsNullOrEmpty(SelectedPaymentMethod)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wPaymentMethod)));
                return false;
            } else if (StockSalesResultData.wSalesDt == null) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wSalesDateTime)));
                return false;
            } else if (string.IsNullOrEmpty(SelectedDepartment.Key)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtDeptForSales)));
                return false;
            } else if (SelectedStaff == null || SelectedStaff.RowID <= 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtStaffForSales)));
                return false;
            } else if (string.IsNullOrEmpty(UcAgentVM.wAgentCodeIn)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wDebitAgent)));
                return false;
            }  else if (string.IsNullOrEmpty(UcAgentVM_Recipient.wAgentCodeIn) && SelectedPaymentMethod == "GC") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtRecipientAgent)));
                return false;
            } else if (string.IsNullOrEmpty(SelectedSalesStatus)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wSalesStatus)));
                return false;
            } else if (IsExistItemTran()) {
                ShowMessage(DialogType.Caution, string.Format(Lang.msgWarehouseChanged, string.Concat(Lang.btnProcItemLotNo)));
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
                        LoadSalesStatus();
                        LoadData(CurrentRid);
                    } else {
                        Run_CloseCommand();
                    }

                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Stock Sales Detail", ParamIn.bActionType.ToString(), ex.Message));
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
                ExportToExcel.ExportFromListView<GetStockSalesDtlLstResult>(pListView as ListView, list);
            }
            base.Run_ListViewExportAllCommand(pListView);
            this.IsBusy = false;
        }
        #endregion

        private bool SaveResults() {
            try {
                if ((base.UpdateUserRid ?? 0) == 0) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1}", "Stock Sales Detail - Missing UpdateUserRid", ParamIn.bActionType.ToString()));
                    return false;
                }
                StockSalesResultData.RowID = CurrentRid;
                StockSalesResultData.wOutWarehouseRid = Convert.ToInt64(SelectedOutWarehouse);
                StockSalesResultData.wPaymentMethod = SelectedPaymentMethod;
                StockSalesResultData.wDebitAgentCodeIn = UcAgentVM.wAgentCodeIn;
                StockSalesResultData.wRecipientAgentCodeIn = SelectedPaymentMethod == "GC" ? UcAgentVM_Recipient.wAgentCodeIn : "";
                StockSalesResultData.wSalesTotalPrice = UcAmountVM.wAmount;
                StockSalesResultData.wSalesStatus = SelectedSalesStatus;
                StockSalesResultData.wStatus = Convert.ToChar(SelectedStatus);
                StockSalesResultData.wSalesDeptCd = SelectedDepartment.Key;
                StockSalesResultData.wSalesmanRid = SelectedStaff.RowID;

                if (ParamIn.bActionType == ActionType.INSERT) {
                    StockSalesResultData.wCrtBy = (long)base.UpdateUserRid;
                }
                StockSalesResultData.wUpdBy = (long)base.UpdateUserRid;
                StockSalesResultData.RecordState = Utils.ParseActionType(ParamIn.bActionType).ToString();

                SetStockSalesRt _rt = new SetStockSalesRt();
                GetStockSalesResult[] _lst = new GetStockSalesResult[1];
                _lst[0] = StockSalesResultData;
                _rt.pLst = _lst;                
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.pCompNo = LoginInfo.wCompNo;

                SetStockSalesRp _rp = _repository.SetStockSales(_rt);
                if (!_rp.msg.Equals("OK")) {
                    if (_rp.ErrCode == 50001) {
                        ShowMessage(DialogType.Error, Lang.msgDuplicatedRefNo);
                        return false;
                    } else {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Stock Sales Details", ParamIn.bActionType.ToString(), _rp.msg));
                        return false;
                    }
                } else {
                    if (_rp != null && _rp.wLst.Count() > 0) {
                        StockSalesResultData.RowID = _rp.wLst.FirstOrDefault().RowID;
                        CurrentRid = StockSalesResultData.RowID;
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
                GetStockSalesDtlLstResult _result = pRecord as GetStockSalesDtlLstResult;
                _result.RecordState = "D";
                SetStockSalesDtlRt _setRt = new SetStockSalesDtlRt();
                GetStockSalesDtlResult[] _dtlLst = new GetStockSalesDtlResult[1];
                _dtlLst[0] = Utils.CastWithPropertyNames<GetStockSalesDtlResult>(_result);
                _setRt.pLst = _dtlLst;
                _setRt.bMainCompNo = LoginInfo.wCompMainNo;
                _setRt.pCompNo = LoginInfo.wCompNo;
                SetStockSalesDtlRp _setRp = _repository.SetStockSalesDtl(_setRt);

                if (!_setRp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Stock Sales Details - Delete", ParamIn.bActionType.ToString(), _setRp.msg));
                } else {
                    ShowMessage(DialogType.Information, Lang.Msg_DelSuccess);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Stock Sales Details - Delete", ex.Message));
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
        private void LoadPaymentMethod() {
            //IsBusy = true;
            try {
                ObservableCollection<Option> sList = new ObservableCollection<Option>();
                if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                    foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "PAYMENT_TYPE").ToList())
                        sList.Add(new Option { Title = result.wTitle, Key = result.wCode.ToString() });
                }
                PaymentMethodLst = sList;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                //IsBusy = false;
            }
        }
        private void LoadSalesStatus() {
            IsBusy = true;
            try {
                string _scopeType = "STATE";
                string _processType = "INVENTORY_SALES";

                ObservableCollection<Option> _lst = new ObservableCollection<Option>();
                GetProcessLstRp _rp = _repository.GetProcessLst(new GetProcessLstRt() { pScopeType = _scopeType, pProcessType = _processType });

                // add current status
                //_lst.Add(new Option { Title = RollsMary.Share.Utils.GetLangByKey(_processType + "_" + SelectedSalesStatus), Key = SelectedSalesStatus });
                _lst.Add(new Option { Title = SysInfo.mCRMDBLookup.Where(x => x.wType.Equals(_processType) && x.wCode.Equals(SelectedSalesStatus)).FirstOrDefault().wTitle, Key = SelectedSalesStatus });

                if (ParamIn.bActionType == ActionType.UPDATE) {
                    if (_rp != null && _rp.wLst.Count() > 0) {
                        foreach (GetProcessLst_InventoryResult result in _rp.wLst.Where(q => q.wPreviousStepValue == SelectedSalesStatus).ToList())
                            //_lst.Add(new Option { Title = RollsMary.Share.Utils.GetLangByKey(_processType + "_" + result.wCurrectStepValue), Key = result.wCurrectStepValue });
                            _lst.Add(new Option { Title = SysInfo.mCRMDBLookup.Where(x => x.wType.Equals(_processType) && x.wCode.Equals(result.wCurrectStepValue)).FirstOrDefault().wTitle, Key = result.wCurrectStepValue });
                    }
                }
                SalesStatusLst = _lst;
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
                GetWarehouseLstRp _rp = _repository.GetWarehouseLst(new GetWarehouseLstRt() { pName = "", pWarehouseCd = "", pStatus = ' ', pPageNum = 1, pPageSize = 99999 });
                if (_rp != null && _rp.wLst.Count() > 0) {
                    foreach (GetWarehouseLstResult result in _rp.wLst.Where(q => q.wStatus == 'A' || q.RowID == Convert.ToInt64(string.IsNullOrEmpty(SelectedOutWarehouse) ? "0" : SelectedOutWarehouse)).ToList())
                        _lst.Add(new Option { Title = (LoginInfo.wUsrSysLang == "zh-TW" ? result.wCName : result.wEName), Key = result.RowID.ToString() });
                }
                OutWarehouseLst = _lst;
                if (OutWarehouseLst != null && OutWarehouseLst.Count > 0 && !string.IsNullOrEmpty(SelectedOutWarehouse)) {
                    Selectedhouse = OutWarehouseLst.Where(obj => obj.Key == SelectedOutWarehouse).FirstOrDefault();
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadDepartment() {
            DepartmentLst = new ObservableCollection<Option>(RollsMary.Share.Global.OptionLst.DepartmentLst.OptionsForRealDeptWithCode);

            // Do not show the first element by default.
            if (DepartmentLst.Count > 0) {
                if (DepartmentLst.Where(w => w.Key == LoginInfo.wDept).Any())
                    SelectedDepartment = DepartmentLst.Where(w => w.Key == LoginInfo.wDept).FirstOrDefault();
                else
                    SelectedDepartment = DepartmentLst[0];
            }
        }

        private bool IsExistItemTran() {
            bool _rtn = false;
            if (ParamIn.bActionType == ActionType.UPDATE && _lastWarehouse != SelectedOutWarehouse) {
                GetStockSalesDtlRp _rp = _repository.GetStockSalesDtl(new GetStockSalesDtlRt() {
                    pRowID = CurrentRid
                });
                if (_rp != null && _rp.wLst.Count() > 0) {
                    if (_rp.wLst.FirstOrDefault().wQty > 0) {
                        _rtn = true;
                    }
                }
            }
            return _rtn;
        }
        public void OnGetStaffSalesCommand(string pInputStaff) {
        }
    }

}
