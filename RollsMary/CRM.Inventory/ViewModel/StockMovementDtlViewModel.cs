using CRM.Inventory.InventoryService;
using CRM.Inventory.Provider;
using CRM.Inventory.Service;
using CRM.Inventory.View;
using CRM.Share.Global.Constants;
using CRM.Share.Global.OptionLst;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Collections.Specialized;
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
            if (_UcAgentVM != null) {
                _UcAgentVM.PropertyChanged -= UcAgentVM_PropertyChanged;
                _UcAgentVM.Cleanup();
            }
            base.Cleanup();

            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<StockMovementDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region private properties
        private IInventoryRepository __repository;
        private bool isReadOnly = false;
        private bool __isUpdateGrid = false;
        private string __currentDeptCd = "";
        private long __currentServiceCounter = 0;
        private long __DtlRowID = 0;
        private bool __isDeleteDtl = false;

        #endregion private properties

        #region original data
        private GetStockMovementResult __originalStockMovementResultData;
        private UcUserViewModel __originalUcUserVM_Out;
        private UcUserViewModel __originalUcUserVM_In;
        private string __originalOuthouseName;
        private string __originalSelectedServCounter;
        private string __originalInhouseName;
        private string __originalSelectedMovementStatus;
        private string __originalSelectedStatus;
        private ObservableCollection<GetStockMovementDtlLstResult> __originalStockMovementDtlLstData;
        #endregion

        public StockMovementDtlViewModel(IInventoryRepository pRepository) {
            __repository = pRepository;
        }
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.STOCKMOVEMENTDTL;
            ModuleTitle = "STOCKMOVEMENTDTL";
            TitleName = Lang.typeSTOCKMOVEMENTDTL_Core;
            base.Set_ViewModel();
        }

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

        private List<GetWarehouseLstResult> __WarehouseLstResultData;
        public List<GetWarehouseLstResult> WarehouseLstResultData {
            get { return __WarehouseLstResultData; }
            set { Set(() => WarehouseLstResultData, ref __WarehouseLstResultData, value); }
        }

        private List<GetWarehouseLstResult> __AllWarehouseLstResultData;
        public List<GetWarehouseLstResult> AllWarehouseLstResultData {
            get { return __AllWarehouseLstResultData; }
            set { Set(() => AllWarehouseLstResultData, ref __AllWarehouseLstResultData, value); }
        }

        private ObservableCollection<Option> __DepartmentLst;
        public ObservableCollection<Option> DepartmentLst {
            get { return this.__DepartmentLst; }
            set { Set(() => DepartmentLst, ref __DepartmentLst, value); }
        }

        private ObservableCollection<Option> __InWarehouseLst;
        public ObservableCollection<Option> InWarehouseLst {
            get { return this.__InWarehouseLst; }
            set { Set(() => InWarehouseLst, ref __InWarehouseLst, value); }
        }

        private ObservableCollection<Option> __OutWarehouseLst;
        public ObservableCollection<Option> OutWarehouseLst {
            get { return this.__OutWarehouseLst; }
            set {
                Set(() => OutWarehouseLst, ref __OutWarehouseLst, value);
                if (value != null) {
                    this.OutWarehouseProvider = new Provider.WarehouseSuggestionProvider(value?.Select(warehouseLst => new Option { Key = warehouseLst.Key, Title = warehouseLst.Title }).ToList());
                }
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

                    if (StockMovementResultData?.wInDt == null)
                        StockMovementResultData.wInDt = DateTime.UtcNow.AddHours(8);

                    if ((StockMovementResultData?.wInUsrRid ?? 0) <= 0) {
                        UcUserVM_In.SetUsrData(LoginInfo.wUserRid ?? 0);
                    }

                    IsShowInUser = Visibility.Visible;
                } else {
                    IsShowInUser = Visibility.Collapsed;
                }

                if (_SelectedMovementStatus == "STOCK_OUT") {

                    if (StockMovementResultData?.wOutDt == null)
                        StockMovementResultData.wOutDt = DateTime.UtcNow.AddHours(8);

                    if ((StockMovementResultData?.wOutUsrRid ?? 0) <= 0)
                        UcUserVM_Out.SetUsrData(LoginInfo.wUserRid ?? 0);
                }
            }
        }

        private ObservableCollection<Option> __MovementStatusLst;
        public ObservableCollection<Option> MovementStatusLst {
            get { return this.__MovementStatusLst; }
            set { Set(() => MovementStatusLst, ref __MovementStatusLst, value); }
        }


        private string _SelectedStatus;
        public string SelectedStatus {
            get { return this._SelectedStatus; }
            set { Set(() => SelectedStatus, ref _SelectedStatus, value); }
        }
        private string _outhouseName;
        public string OuthouseName {
            get { return this._outhouseName; }
            set { Set(() => OuthouseName, ref _outhouseName, value); }
        }
        private string _inhouseName;
        public string InhouseName {
            get { return this._inhouseName; }
            set { Set(() => InhouseName, ref _inhouseName, value); }
        }

        private ObservableCollection<Option> __StatusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this.__StatusLst; }
            set { Set(() => StatusLst, ref __StatusLst, value); }
        }

        private long _CurrentRid;
        public long CurrentRid {
            get { return this._CurrentRid; }
            set { Set(() => CurrentRid, ref _CurrentRid, value); }
        }

        // 編碼搜尋批次號
        private int __selectedSearchSerialLotNoIndex;
        public int SelectedSearchSerialLotNoIndex {
            get { return __selectedSearchSerialLotNoIndex; }
            set { Set(() => SelectedSearchSerialLotNoIndex, ref __selectedSearchSerialLotNoIndex, value); }
        }

        // 產品搜尋批次號
        private int __selectedSearchItemLotNoIndex;
        public int SelectedSearchItemLotNoIndex {
            get { return __selectedSearchItemLotNoIndex; }
            set { Set(() => SelectedSearchItemLotNoIndex, ref __selectedSearchItemLotNoIndex, value); }
        }

        // 選擇同一批次所有產品
        private bool __isSelectedAllItem;
        public bool IsSelectedAllItem {
            get { return __isSelectedAllItem; }
            set { Set(() => IsSelectedAllItem, ref __isSelectedAllItem, value); }
        }

        // 批次號
        private LotNoSuggestionProvider __lotNoProvider;
        public LotNoSuggestionProvider LotNoProvider {
            get { return __lotNoProvider; }
            private set { Set(() => LotNoProvider, ref __lotNoProvider, value); }
        }

        // 批次搜尋批次號
        private Option __selectedSearchLotNo;
        public Option SelectedSearchLotNo {
            get { return __selectedSearchLotNo; }
            set {
                Set(() => SelectedSearchLotNo, ref __selectedSearchLotNo, value);
            }
        }

        // 產品搜尋批次號
        private ObservableCollection<Option> __itemLotNoLst;
        public ObservableCollection<Option> ItemLotNoLst {
            get { return __itemLotNoLst ?? (__itemLotNoLst = new ObservableCollection<Option>()); }
            set { Set(() => ItemLotNoLst, ref __itemLotNoLst, value); }
        }

        // 條碼搜尋批次號
        public GetItemByKeyResult[] SerialLotNoResult { get; set; }
        private ObservableCollection<Option> __serialLotNoLst;
        public ObservableCollection<Option> SerialLotNoLst {
            get { return __serialLotNoLst ?? (__serialLotNoLst = new ObservableCollection<Option>()); }
            set { Set(() => SerialLotNoLst, ref __serialLotNoLst, value); }
        }

        // 倉庫有什麽產品（倉庫沒有那種產品不可以調整）
        private GetStockInventoryLstResult[] __curStockInventoryLst;
        public GetStockInventoryLstResult[] CurStockInventoryLst {
            get { return __curStockInventoryLst ?? (__curStockInventoryLst = new GetStockInventoryLstResult[0]); }
            set {
                Set(() => CurStockInventoryLst, ref __curStockInventoryLst, value);

                var _lst = new ObservableCollection<Option>();
                //_lst.AddRange(value?.Where(x => x.wQty > 0)?.GroupBy(item => new { item.wPurchaseRid, item.wLotNo, item.wBatchNo }).Select(group => new Option { Title = group.Key.wLotNo + "/" + group.Key.wBatchNo, Key = group.Key.wPurchaseRid.ToString() }));
                _lst.AddRange(value?.Where(x => x.wQty > 0)?.GroupBy(item => item.wLotNo).Select(group => new Option { Title = group.Key, Key = group.Key }));
                this.LotNoProvider = new LotNoSuggestionProvider(_lst);
            }
        }

        // 批次所有產品
        private ObservableCollection<GetStockInventoryLstResult> __lotNoItemLst;
        public ObservableCollection<GetStockInventoryLstResult> LotNoItemLst {
            get { return __lotNoItemLst ?? (__lotNoItemLst = new ObservableCollection<GetStockInventoryLstResult>()); }
            set { Set(() => LotNoItemLst, ref __lotNoItemLst, value); }
        }

        // 條碼搜尋
        private ICommand __addPickUpItemDtlBySerialCommand;
        public ICommand AddPickUpItemDtlBySerialCommand {
            get { return __addPickUpItemDtlBySerialCommand ?? (__addPickUpItemDtlBySerialCommand = new RelayCommand<Option>(AddPickUpItemDtlBySerial)); }
        }

        // 產品搜尋
        private ICommand __addPickUpItemDtlByItemCommand;
        public ICommand AddPickUpItemDtlByItemCommand {
            get { return __addPickUpItemDtlByItemCommand ?? (__addPickUpItemDtlByItemCommand = new RelayCommand<Option>(AddPickUpItemDtlByItem)); }
        }

        private ICommand __addPickUpItemDtlByLotNoCommand;
        public ICommand AddPickUpItemDtlByLotNoCommand {
            get { return __addPickUpItemDtlByLotNoCommand ?? (__addPickUpItemDtlByLotNoCommand = new RelayCommand(AddPickUpItemDtlByLotNo)); }
        }

        // 批次搜尋
        private ICommand __searchLotNoCommand;
        public ICommand SearchLotNoCommand {
            get { return __searchLotNoCommand ?? (__searchLotNoCommand = new RelayCommand<Option>(SearchLotNo)); }
        }

        private ICommand __selectedAllLotNoItemCommand;
        public ICommand SelectedAllLotNoItemCommand {
            get {
                return __selectedAllLotNoItemCommand ?? (__selectedAllLotNoItemCommand = new RelayCommand<bool>(value => {
                    this.LotNoItemLst.Foreach(item => item.wIsSelected = value);
                }));
            }
        }

        private ICommand __selectedLotNoItemCommand;
        public ICommand SelectedLotNoItemCommand {
            get {
                return __selectedLotNoItemCommand ?? (__selectedLotNoItemCommand = new RelayCommand<bool>(value => {
                    this.IsSelectedAllItem = this.LotNoItemLst.All(item => item.wIsSelected);
                }));
            }
        }

        private GetStockMovementResult __StockMovementResultData;
        public GetStockMovementResult StockMovementResultData {
            get { return __StockMovementResultData; }
            set { Set(() => StockMovementResultData, ref __StockMovementResultData, value); }
        }

        private GetStockMovementDtlResult __StockMovementDtlResultData;
        public GetStockMovementDtlResult StockMovementDtlResultData {
            get { return __StockMovementDtlResultData; }
            set { Set(() => StockMovementDtlResultData, ref __StockMovementDtlResultData, value); }
        }

        private ActionInventoryStockMovementRt __ActionInventoryStockMovementData;
        public ActionInventoryStockMovementRt ActionInventoryStockMovementData {
            get {
                if (__ActionInventoryStockMovementData == null) {
                    __ActionInventoryStockMovementData = new ActionInventoryStockMovementRt() { bIp = LoginInfo.wCurrentIp };
                }
                return __ActionInventoryStockMovementData;
            }
            set { Set(() => ActionInventoryStockMovementData, ref __ActionInventoryStockMovementData, value); }
        }

        private ObservableCollection<GetStockMovementDtlLstResult> __stockMovementDtlLstData;
        public ObservableCollection<GetStockMovementDtlLstResult> StockMovementDtlLstData {
            get { return __stockMovementDtlLstData; }
            set {
                Set(() => StockMovementDtlLstData, ref __stockMovementDtlLstData, value);
                this.SetStockMovementDtlPropertyChanged(value);
                if (__stockMovementDtlLstData != null) {
                    __stockMovementDtlLstData.CollectionChanged += StockMovementDtlLstDataCollectionChanged;
                }
            }
        }

        private GetItemLstResult[] __ItemLst;
        public GetItemLstResult[] ItemLst {
            get { return __ItemLst; }
            set { Set(() => ItemLst, ref __ItemLst, value); }
        }

        private Option __selectedOuthouse;
        public Option SelectedOuthouse {
            get { return this.__selectedOuthouse; }
            set {
                Set(() => SelectedOuthouse, ref __selectedOuthouse, value);
                SelectedOutWarehouse = value != null ? value.Key : string.Empty;
                if (SelectedSalesType?.Key == "PICKUP" && !string.IsNullOrEmpty(SelectedOutWarehouse))
                    LoadCurStockInventoryLst();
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
                __currentServiceCounter = value != null ? Func.ConvertStringToInt64(value.Key) : 0;
                LoadInWarehouse(WarehouselstRp);
                SelectedInhouse = new Option { Key = string.Empty, Title = "" };
            }
        }

        private GetWarehouseLstRp _warehouselstRp;
        public GetWarehouseLstRp WarehouselstRp {
            get { return this._warehouselstRp; }
            set { Set(() => WarehouselstRp, ref _warehouselstRp, value); }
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
            __currentDeptCd = "";
            UcAgentVM.IsPopup = false;
            UcAgentVM.IsShowAgentRemark = false;

            IsShowOutUser = Visibility.Collapsed;
            IsShowInUser = Visibility.Collapsed;

            await Task.Factory.StartNew(() => ItemLst = this.GetItemLst());

            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                if (ParamIn.bRowID > 0) {
                    var hasError = await this.LoadDataDetail(ParamIn.bRowID);
                    if (hasError) {
                        base.PopupClose();
                        return;
                    }
                    CurrentRid = ParamIn.bRowID;
                } else {
                    StockMovementResultData.wStatus = 'A';
                }
            } else {
                StockMovementResultData = new GetStockMovementResult {
                    wOutWarehouseRid = 0,
                    wInWarehouseRid = 0,
                    wInDt = null,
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

            await this.LoadDropDownData();

            if (ParamIn.bActionType == ActionType.UPDATE) {
                __currentDeptCd = AllWarehouseLstResultData.Where(q => q.RowID == StockMovementResultData.wOutWarehouseRid).Select(s => s.wDepartmentCode).FirstOrDefault();
                __currentServiceCounter = AllWarehouseLstResultData.Where(q => q.RowID == StockMovementResultData.wOutWarehouseRid).Select(s => s.wCounterRid).FirstOrDefault();
                if (SysInfo.mServiceCounter != null && SysInfo.mServiceCounter.Count > 0) {
                    mServiceCounterModel _rec = SysInfo.mServiceCounter.Where(q => q.RowID == __currentServiceCounter).FirstOrDefault();
                    SelectedServiceCounter = new Option { Title = _rec.wCode.Trim() + " - " + _rec.wName.Trim(), Key = __currentServiceCounter.ToString() };
                }
                SelectedInWarehouse = StockMovementResultData.wInWarehouseRid.ToString();

                Set_CommandEnable(CommandLst.DelCommand, this.CanDelete &&
                (string.Equals(StockMovementResultData.wStatus.ToString(), "A", StringComparison.OrdinalIgnoreCase)));

                // If Not Current Department Login (Read Only)
                if (WarehouseLstResultData.Where(x => x.RowID == Func.ConvertStringToInt64(SelectedOutWarehouse)).Select(s => s.wDepartmentCode).FirstOrDefault() != LoginInfo.wDept) {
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

                if (StockMovementDtlLstData != null && StockMovementDtlLstData.Where(item => item.wAgentCodeIn != "").Any()) {
                    SelectedSalesType = SalesTypeLst.Where(item => item.Key == "PICKUP").FirstOrDefault();
                    //查库存设置未提货数
                    if (StockMovementDtlLstData != null) {
                        foreach (var item in StockMovementDtlLstData) {
                            GetStockInventoryLstRt _rt = new GetStockInventoryLstRt() {
                                pWarehouseRid = Func.ConvertStringToInt64(SelectedOutWarehouse ?? "0"),
                                pItemRid = item.wItemRid,
                                pCategoryRid = 0,
                                pAgentCodeIn = item.wAgentCodeIn ?? "",
                                pLang = "zh-TW",
                                pStatus = 'A',
                                pLotNo = item.wLotNo,
                                pPageNum = 1,
                                pPageSize = int.MaxValue,
                                bIp = LoginInfo.wCurrentIp
                            };
                            var _rp = await Task.Factory.StartNew(() => this.GetStockInventoryLst(_rt));
                            //如果状态是出货或者入货 则库存已经减掉提货数量了
                            int _sum = _rp.wLst.Where(x => x.wPurchaseRid == item.wPurchaseRid).Sum(result => result.wQty);
                            item.wUnSettledQty = SelectedMovementStatus == "OPEN" ? (_sum - item.wItemQty < 0 ? 0 : _sum - item.wItemQty) : _sum;
                            ActionInventoryStockMovementData.pDtlLst.Where(result => result.RowID == item.RowID).Foreach(result => result.wUnSettledQty = item.wUnSettledQty);
                        }
                    }
                } else {
                    SelectedSalesType = SalesTypeLst.Where(item => item.Key == "NORMAL").FirstOrDefault();
                }

            } else {
                __currentDeptCd = LoginInfo.wDept;
            }

            if (InWarehouseLst != null && InWarehouseLst.Count > 0 && !string.IsNullOrEmpty(SelectedInWarehouse)) {
                SelectedInhouse = InWarehouseLst.Where(obj => obj.Key == SelectedInWarehouse).FirstOrDefault();
            }
            if (OutWarehouseLst != null && OutWarehouseLst.Count > 0 && !string.IsNullOrEmpty(SelectedOutWarehouse)) {
                SelectedOuthouse = OutWarehouseLst.Where(obj => obj.Key == SelectedOutWarehouse).FirstOrDefault();
            }

            if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                if (WarehouseLstResultData.Where(x => x.wCounterRid == LoginInfo.wServiceCounterRid && x.wDepartmentCode == LoginInfo.wDept && x.wIsDefault == 'Y').Any()) {
                    SelectedOutWarehouse = WarehouseLstResultData.Where(x => x.wCounterRid == LoginInfo.wServiceCounterRid && x.wDepartmentCode == LoginInfo.wDept && x.wIsDefault == 'Y').Select(s => s.RowID).FirstOrDefault().ToString();
                    if (OutWarehouseLst != null && OutWarehouseLst.Count > 0 && !string.IsNullOrEmpty(SelectedOutWarehouse)) {
                        SelectedOuthouse = OutWarehouseLst.Where(obj => obj.Key == SelectedOutWarehouse).FirstOrDefault();
                    }
                }

                StockMovementDtlResultData = new GetStockMovementDtlResult {
                    wItemRid = 0,
                    wTotalCostHKD = 0,
                    wItemQty = 0,
                    wStatus = 'A'
                };
                SelectedSalesType = SalesTypeLst.Where(item => item.Key == "NORMAL").FirstOrDefault();
            }

            IsInitState = false;
            SetOriginalData();

            this.IsBusy = false;
            base.Preload();
        }

        private async void NewItemDtl() {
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

            this.IsBusy = true;
            await LoadDtlLstData(CurrentRid);
            this.IsBusy = false;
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
        private async void EditData(object pRecord) {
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

            this.IsBusy = true;
            await LoadDtlLstData(CurrentRid);
            this.IsBusy = false;
        }
        #endregion

        #region DelCommand
        private ICommand __delGrid;
        public ICommand DelGrid {
            get {
                if (__delGrid == null) {
                    __delGrid = new RelayCommand<GetStockMovementDtlLstResult>(result => {
                        if (result != null) {
                            if (SelectedSalesType?.Key != "PICKUP") { // 一般銷售
                                this.DelData(result);
                            } else { // 提貨，// 刪除同一批次的所有貨品
                                var _lst = StockMovementDtlLstData.Where(item => item.wLotNo == result.wLotNo).ToArray();

                                _lst.Foreach(item => this.DelData(item));
                            }
                        }
                    });
                }
                return __delGrid;
            }
        }
        private async void DelData(GetStockMovementDtlLstResult result) {
            this.IsBusy = true;
            DelItem(result);

            await LoadData(CurrentRid);
            await LoadDtlLstData(CurrentRid);

            this.IsBusy = false;
        }

        public async override void Run_DelCommand() {
            try {
                StockMovementResultData.wUpdBy = (long)base.UpdateUserRid;
                StockMovementResultData.RecordState = Utils.ParseActionType(ActionType.DELETE).ToString();

                SetStockMovementRt _rt = new SetStockMovementRt();
                GetStockMovementResult[] _lst = new GetStockMovementResult[1];
                _lst[0] = StockMovementResultData;
                _rt.pLst = _lst;
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bIp = LoginInfo.wCurrentIp;

                var _rp = await Task.Factory.StartNew(() => __repository.SetStockMovement(_rt));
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
        public async override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            switch (pActionType) {
                case "DELETE":
                    this.IsBusy = true;

                    DelItem(pParam.bData as GetStockMovementDtlLstResult);

                    await LoadData(CurrentRid);
                    await LoadDtlLstData(CurrentRid);

                    this.IsBusy = false;
                    break;
            }
        }
        #endregion

        #region  async Load  Data Detail
        private async Task<bool> LoadDataDetail(long pRowID) {
            bool hasError = false;
            try {
                hasError = await this.LoadData(pRowID);
                if (!hasError)
                    hasError = await LoadDtlLstData(pRowID);


            } catch (Exception ex) {
                hasError = true;
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.txtStockMovementHist, ParamIn.bActionType.ToString(), ex.Message));
            }

            return hasError;
        }
        #endregion

        private async Task<bool> LoadData(long pRowID) {
            bool hasError = true;
            try {
                GetStockMovementRp _u = await Task.Factory.StartNew(() => __repository.GetStockMovement(new GetStockMovementRt() {
                    pRowID = pRowID,
                    bIp = LoginInfo.wCurrentIp
                }));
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

                        ActionInventoryStockMovementData.pLst = _lst;

                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
                hasError = false;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
            return hasError;
        }

        private async Task<bool> LoadDtlLstData(long pRowID) {
            bool hasError = true;
            try {
                if (IsInitState) {
                    var _dtlrp = await Task.Factory.StartNew(() => this.LoadDtlLstData(pRowID, 1, int.MaxValue));
                    var list = this.LoadDtlLstDataCallback(_dtlrp);
                    if (list != null && list?.Length > 0) {
                        StockMovementDtlLstData = new ObservableCollection<GetStockMovementDtlLstResult>(list);
                        if (StockMovementDtlLstData != null) {
                            StockMovementDtlLstData.Foreach(fe => fe.wIsEnableDel = SelectedMovementStatus != "OPEN" ? false : true);
                            StockMovementDtlLstData.Foreach(fe => fe.wOrgQty = fe.wItemQty);
                        }
                        ActionInventoryStockMovementData.pDtlLst = StockMovementDtlLstData.ToArray();
                        List<GetStockMovementItemLstResult> _itemlst = new List<GetStockMovementItemLstResult>();

                        _itemlst = new List<GetStockMovementItemLstResult>();
                        foreach (GetStockMovementDtlLstResult _rc in StockMovementDtlLstData) {
                            var _rt = new GetStockMovementItemLstRt {
                                pStockMovementDtlRid = _rc.RowID,
                                pLang = LoginInfo.wUsrSysLang,
                                pStatus = 'A',
                                pPageNum = 1,
                                pPageSize = int.MaxValue,
                                bIp = LoginInfo.wCurrentIp
                            };
                            var _rp = await Task.Factory.StartNew(() => __repository.GetStockMovementItemLst(_rt));

                            if (_rp != null && _rp.wLst.Count() > 0) {
                                foreach (GetStockMovementItemLstResult _itemRec in _rp.wLst) {
                                    _itemlst.Add(_itemRec);
                                }
                            }
                        }

                        ActionInventoryStockMovementData.pItemLst = _itemlst.ToArray();

                    } else {
                        if (StockMovementDtlLstData != null)
                            StockMovementDtlLstData.Clear();
                    }
                } else {                        // Get from Memory
                    StockMovementDtlLstData = new ObservableCollection<GetStockMovementDtlLstResult>();
                    if (ActionInventoryStockMovementData.pDtlLst?.Any() == true) {
                        StockMovementDtlLstData = new ObservableCollection<GetStockMovementDtlLstResult>(ActionInventoryStockMovementData.pDtlLst.Where(q => q.RecordState != "D").ToList());
                    }
                }
                hasError = false;
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
            return hasError;

        }

        private GetStockMovementDtlLstRp LoadDtlLstData(long pRowID, int pageNum, int pageSize) {
            var _rt = new GetStockMovementDtlLstRt() {
                pStockMovementRid = pRowID,
                pLang = LoginInfo.wUsrSysLang,
                pStatus = 'A',
                pPageNum = pageNum,
                pPageSize = pageSize,
                bIp = LoginInfo.wCurrentIp
            };
            return __repository.GetStockMovementDtlLst(_rt);
        }

        private GetStockMovementDtlLstResult[] LoadDtlLstDataCallback(GetStockMovementDtlLstRp _rp) {
            if (_rp != null && _rp.msg == "OK") {
                if (_rp.wLst?.Length > 0) {
                    GetStockMovementDtlLstResult[] _lst = _rp.wLst;
                    _rp.wLst.Foreach(fe => fe.wItemName = ItemLst?.Where(v => v.RowID == fe.wItemRid).Select(s => LoginInfo.wUsrSysLang == "zh-TW" ? s.wCName : s.wEName).FirstOrDefault() ?? "");
                    return _lst;
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }
            return null;
        }

        private GetItemLstResult[] GetItemLst() {
            var _rt = new GetItemLstRt() {
                pName = "",
                pIsSerialItem = ' ',
                pStatus = ' ',
                pBarcode = "",
                pCategoryRid = 0,
                pPageNum = 1,
                pPageSize = 999999,
                bIp = LoginInfo.wCurrentIp
            };
            return __repository.GetItemLst(_rt)?.wLst;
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
            } else if (__isDeleteDtl && SelectedMovementStatus == "STOCK_OUT") {
                StockMovementResultData.wOutUsrRid = 0;
                SelectedMovementStatus = "OPEN";
                ShowMessage(DialogType.Caution, Lang.wStockMovementMsg);
                return false;
            }
            //提貨數量必須大於0
            if (StockMovementDtlLstData?.Count(obj => obj.wItemQty <= 0) > 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgErrMinLargerThanMax, string.Concat(Lang.wItemQuantity), 0));
                return false;
            }

            if (StockMovementResultData.wMovementStatus == "OPEN" && SelectedMovementStatus == "STOCK_OUT") {
                ObservableCollection<GetStockMovementDtlLstResult> temDtl = new ObservableCollection<GetStockMovementDtlLstResult>();
                bool? isDeassign = false;
                __repository.CheckIsStockEnough(StockMovementResultData.RowID, "MOVEMENT", ref isDeassign);


                if (isDeassign ?? false) {//重新分配

                    foreach (var item in StockMovementDtlLstData) {
                        temDtl.Add((GetStockMovementDtlLstResult)Utils.CloneObject(item));
                    }

                    StockMovementDtlLstData.Clear();

                    List<GetStockMovementDtlLstResult> _pDtlList = new List<GetStockMovementDtlLstResult>();
                    var _pIDtlLst = ActionInventoryStockMovementData?.pDtlLst?.Select(item => Utils.CloneObject(item))?.ToArray();
                    if (_pIDtlLst != null) {
                        foreach (GetStockMovementDtlLstResult _rc in _pIDtlLst) {
                            _pDtlList.Add((GetStockMovementDtlLstResult)Utils.CloneObject(_rc));
                        }
                    }

                    List<GetStockMovementItemLstResult> _pItemLst = new List<GetStockMovementItemLstResult>();
                    var _pIItemLst = ActionInventoryStockMovementData?.pItemLst?.Select(item => Utils.CloneObject(item))?.ToArray();
                    if (_pIItemLst != null) {
                        foreach (GetStockMovementItemLstResult _rc in _pIItemLst) {
                            _pItemLst.Add((GetStockMovementItemLstResult)Utils.CloneObject(_rc));
                        }
                    }

                    ActionInventoryStockMovementData?.pItemLst?.Foreach(item => { item.wStatus = 'T'; item.RecordState = "D"; });
                    ActionInventoryStockMovementData?.pDtlLst?.Foreach(item => { item.wStatus = 'T'; item.RecordState = "D"; });

                    if (SelectedSalesType.Key == "NORMAL") {
                        foreach (var item in temDtl) {
                            ItemId = item.wItemRid.ToString();
                            wQty = item.wItemQty;
                            bool _isNotEnoughInStock = AddNewNormalItemDtl();
                            if (!_isNotEnoughInStock) {
                                ActionInventoryStockMovementData.pItemLst = _pItemLst.ToArray();
                                ActionInventoryStockMovementData.pDtlLst = _pDtlList.ToArray();
                                StockMovementDtlLstData = new ObservableCollection<GetStockMovementDtlLstResult>(_pDtlList.Where(result => result.RecordState != "D"));
                                return false;
                            }
                        }
                    }

                    if (SelectedSalesType.Key == "PICKUP") {
                        foreach (var item in temDtl) {
                            ItemId = item.wItemRid.ToString();
                            UcAgentVM.wAgentCodeIn = item.wAgentCodeIn;
                            bool _isNotEnoughInStock = AddNewPickUpItemDtl(item.wItemQty);
                            if (!_isNotEnoughInStock) {
                                ActionInventoryStockMovementData.pItemLst = _pItemLst.ToArray();
                                ActionInventoryStockMovementData.pDtlLst = _pDtlList.ToArray();
                                StockMovementDtlLstData = new ObservableCollection<GetStockMovementDtlLstResult>(_pDtlList.Where(result => result.RecordState != "D"));
                                return false;
                            }
                            StockMovementDtlLstData.Where(result => result.wItemRid == item.wItemRid).Foreach(result => result.wItemQty = item.wItemQty);
                        }
                        UcAgentVM.wAgentCodeIn = "";
                    }


                }

            }

            return base.Before_SaveCommand();
        }

        public async override void Run_SaveCommand() {
            this.IsBusy = true;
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

                    await LoadData(CurrentRid);
                    await LoadDtlLstData(CurrentRid);

                    MovementStatusLst = LoadMovementStatus();
                    SelectedMovementStatus = StockMovementResultData.wMovementStatus;
                    //查库存设置未提货数
                    if (SelectedSalesType.Key == "PICKUP" && StockMovementDtlLstData != null) {
                        foreach (var item in StockMovementDtlLstData) {
                            GetStockInventoryLstRt _rt = new GetStockInventoryLstRt() {
                                pWarehouseRid = Func.ConvertStringToInt64(SelectedOutWarehouse ?? "0"),
                                pItemRid = item.wItemRid,
                                pCategoryRid = 0,
                                pAgentCodeIn = item.wAgentCodeIn ?? "",
                                pLang = "zh-TW",
                                pStatus = 'A',
                                pLotNo = item.wLotNo,
                                pPageNum = 1,
                                pPageSize = int.MaxValue,
                                bIp = LoginInfo.wCurrentIp
                            };
                            var _rp = await Task.Factory.StartNew(() => this.GetStockInventoryLst(_rt));
                            //如果状态是出货或者入货 则库存已经减掉提货数量了
                            int _sum = _rp.wLst.Where(x => x.wPurchaseRid == item.wPurchaseRid).Sum(result => result.wQty);
                            item.wUnSettledQty = SelectedMovementStatus == "OPEN" ? (_sum - item.wItemQty < 0 ? 0 : _sum - item.wItemQty) : _sum;
                        }
                    }
                    // reload setting
                    __currentDeptCd = AllWarehouseLstResultData.Where(q => q.RowID == StockMovementResultData.wOutWarehouseRid).Select(s => s.wDepartmentCode).FirstOrDefault();
                    __currentServiceCounter = AllWarehouseLstResultData.Where(q => q.RowID == StockMovementResultData.wOutWarehouseRid).Select(s => s.wCounterRid).FirstOrDefault();
                    if (SysInfo.mServiceCounter != null && SysInfo.mServiceCounter.Count > 0) {
                        mServiceCounterModel _rec = SysInfo.mServiceCounter.Where(q => q.RowID == __currentServiceCounter).FirstOrDefault();
                        SelectedServiceCounter = new Option { Title = _rec.wCode.Trim() + " - " + _rec.wName.Trim(), Key = __currentServiceCounter.ToString() };
                    }

                    SelectedInWarehouse = StockMovementResultData.wInWarehouseRid.ToString();
                    LoadInWarehouse(WarehouselstRp);
                    if (InWarehouseLst != null && InWarehouseLst.Count > 0 && SelectedInWarehouse != null) {
                        SelectedInhouse = InWarehouseLst.Where(obj => obj.Key == SelectedInWarehouse).FirstOrDefault();
                    }
                    IsInitState = false;

                    if (SelectedMovementStatus == "STOCK_IN" || SelectedMovementStatus == "STOCK_OUT") {
                        Set_CommandEnable(CommandLst.DelCommand, false);
                        MovementStatusLst.Remove(MovementStatusLst.Where(x => x.Key == "CANCEL").FirstOrDefault());
                    }
                    __isDeleteDtl = false;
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

                ActionInventoryStockMovementRt _rt = new ActionInventoryStockMovementRt();
                GetStockMovementResult[] _lst = new GetStockMovementResult[1];
                _lst[0] = StockMovementResultData;
                _rt.pLst = _lst;
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bIp = LoginInfo.wCurrentIp;
                _rt.pDtlLst = ActionInventoryStockMovementData.pDtlLst;
                _rt.pItemLst = ActionInventoryStockMovementData.pItemLst;

                ActionInventoryStockMovementRp _rp = __repository.ActionInventoryStockMovement(_rt);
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
        private void DelItem(GetStockMovementDtlLstResult result) {
            try {
                //如果删除的不是新增的
                if (result.RowID > 1000) {
                    __isDeleteDtl = true;
                }
                // Details
                if (ActionInventoryStockMovementData.pDtlLst != null) {
                    foreach (GetStockMovementDtlLstResult _rc in ActionInventoryStockMovementData.pDtlLst.Where(q => q.RowID == result.RowID)) {
                        _rc.RecordState = "D";
                    }
                }

                // Items List
                if (ActionInventoryStockMovementData.pItemLst != null) {
                    foreach (GetStockMovementItemLstResult _rc in ActionInventoryStockMovementData.pItemLst.Where(q => q.wStockMovementDtlRid == result.RowID)) {
                        _rc.RecordState = "D";
                    }
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Stock Movement Details - Delete", ex.Message));
            }
        }

        private void DelAllDtl() {
            try {
                // Details
                if (ActionInventoryStockMovementData.pDtlLst != null) {
                    foreach (GetStockMovementDtlLstResult _rc in ActionInventoryStockMovementData.pDtlLst) {
                        _rc.RecordState = "D";
                    }
                }
                // Items List
                if (ActionInventoryStockMovementData.pItemLst != null) {
                    foreach (GetStockMovementItemLstResult _rc in ActionInventoryStockMovementData.pItemLst) {
                        _rc.RecordState = "D";
                    }
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Stock Movement Details - Delete", ex.Message));
            }
        }
        #endregion

        #region UcPagerVM
        private async void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    this.IsBusy = true;
                    await LoadDtlLstData(CurrentRid);
                    this.IsBusy = false;
                    break;
            }
        }
        #endregion


        #region async Load DropDownData
        private async Task LoadDropDownData() {
            try {
                ObservableCollection<Option> _salesTypeLst = null;
                GetWarehouseLstRp _warehouselstRp = null;
                ObservableCollection<Option> _movementStatusLst = null;
                ObservableCollection<Option> _statusLst = null;
                ObservableCollection<Option> _departmentLst = null;
                WarehouseLstResultData = new List<GetWarehouseLstResult>();
                AllWarehouseLstResultData = new List<GetWarehouseLstResult>();

                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                        () => _warehouselstRp = this.LoadWarehouseLst(),
                        () => _movementStatusLst = this.LoadMovementStatus(),
                        () => _statusLst = this.LoadStatus(),
                        () => _departmentLst = this.LoadDepartment(),
                        () => _salesTypeLst = LookupLst.Get(CRMConstant.StockSalesType, false, "", false),
                        () => this.ItemCategoryProvider.LoadData(),
                        () => this.ServiceCounterProvider.LoadData());
                });

                SalesTypeLst = _salesTypeLst ?? new ObservableCollection<Option>();
                WarehouselstRp = _warehouselstRp;
                MovementStatusLst = _movementStatusLst;
                StatusLst = _statusLst;
                DepartmentLst = _departmentLst;

                if (WarehouselstRp != null && WarehouselstRp.msg == "OK" && WarehouselstRp.wLst?.Length > 0) {
                    this.LoadOutWarehouse(WarehouselstRp);
                    this.LoadInWarehouse(WarehouselstRp);
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.txtStockMovementHist, ParamIn.bActionType.ToString(), ex.Message));
            }
        }
        #endregion

        private ObservableCollection<Option> LoadStatus() {
            ObservableCollection<Option> sList = new ObservableCollection<Option>();
            if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "COMMON_STATUS"))
                    sList.Add(new Option { Title = result.wTitle, Key = result.wCode.ToString() });
            }
            return sList;
        }

        private ObservableCollection<Option> LoadMovementStatus() {
            ObservableCollection<Option> _lst = new ObservableCollection<Option>();
            GetProcessLstRp _rp = __repository.GetProcessLst(new GetProcessLstRt() { pScopeType = "STATE", pProcessType = "INVENTORY_MOVEMENT", bIp = LoginInfo.wCurrentIp });

            // add current status
            _lst.Add(new Option { Title = SysInfo.mCRMDBLookup.Where(x => x.wType.Equals("INVENTORY_MOVEMENT") && x.wCode.Equals(SelectedMovementStatus)).FirstOrDefault().wTitle, Key = SelectedMovementStatus });

            if (ParamIn.bActionType == ActionType.UPDATE) {
                if (_rp != null && _rp.wLst.Count() > 0) {
                    foreach (GetProcessLst_InventoryResult result in _rp.wLst.Where(q => q.wPreviousStepValue == SelectedMovementStatus))
                        _lst.Add(new Option { Title = SysInfo.mCRMDBLookup.Where(x => x.wType.Equals("INVENTORY_MOVEMENT") && x.wCode.Equals(result.wCurrectStepValue)).FirstOrDefault().wTitle, Key = result.wCurrectStepValue });
                }
            }
            return _lst;
        }

        private void LoadInWarehouse(GetWarehouseLstRp warehouseLst) {
            ObservableCollection<Option> _lst = new ObservableCollection<Option>();
            if (!string.IsNullOrEmpty(__currentDeptCd) && __currentServiceCounter > 0) {
                GetWarehouseLstRp _rp = warehouseLst;
                if (_rp != null && _rp.wLst?.Length > 0) {
                    if (LoginInfo.wDept == "CENTRALPURCHASE") {
                        foreach (GetWarehouseLstResult result in _rp.wLst.Where(q => (ParamIn.bActionType == ActionType.UPDATE && q.RowID == Func.ConvertStringToInt64(SelectedInWarehouse)) || (q.wStatus == 'A' && q.wCounterRid == __currentServiceCounter))) {
                            _lst.Add(new Option { Title = (LoginInfo.wUsrSysLang == "zh-TW" ? result.wCName : result.wEName), Key = result.RowID.ToString() });
                        }
                    } else {
                        foreach (GetWarehouseLstResult result in _rp.wLst.Where(q => (ParamIn.bActionType == ActionType.UPDATE && q.RowID == Func.ConvertStringToInt64(SelectedInWarehouse)) || (q.wStatus == 'A' && q.wDepartmentCode == __currentDeptCd && q.wCounterRid == __currentServiceCounter))) {
                            _lst.Add(new Option { Title = (LoginInfo.wUsrSysLang == "zh-TW" ? result.wCName : result.wEName), Key = result.RowID.ToString() });
                        }

                    }
                    // Load Special Option for Central Purchase Dept's Service Counters
                    List<GetWarehouseLstResult> _list = AllWarehouseLstResultData.Where(q => q.wDepartmentCode == "CENTRALPURCHASE" && q.wCounterRid == __currentServiceCounter && !_lst.Where(x => x.Key == q.RowID.ToString()).Any()).ToList();
                    foreach (GetWarehouseLstResult _rc in _list) {
                        _lst.Add(new Option { Title = (LoginInfo.wUsrSysLang == "zh-TW" ? _rc.wCName : _rc.wEName), Key = _rc.RowID.ToString() });
                    }
                }
            }
            InWarehouseList = _lst;
            InWarehouseLst = _lst;
        }

        private void LoadOutDepartment() {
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
            }
        }

        private void LoadOutWarehouse(GetWarehouseLstRp warehouseLst) {
            ObservableCollection<Option> _lst = new ObservableCollection<Option>();
            WarehouseLstResultData = new List<GetWarehouseLstResult>();

            AllWarehouseLstResultData = new List<GetWarehouseLstResult>();

            GetWarehouseLstRp _rp = warehouseLst;
            if (_rp != null && _rp.wLst?.Length > 0) {
                // R#53017，開放同部門下的 其他櫃台的倉庫，讓用戶可以為其他服務櫃台旳同事填入資料
                // foreach (GetWarehouseLstResult result in _rp.wLst.Where(item => item.RowID == Func.ConvertStringToInt64(SelectedOutWarehouse) || (item.wStatus == 'A' && item.wDepartmentCode == LoginInfo.wDept && item.wCounterRid == LoginInfo.wServiceCounterRid))) {
                foreach (GetWarehouseLstResult result in _rp.wLst.Where(item => item.RowID == Func.ConvertStringToInt64(SelectedOutWarehouse) || (item.wStatus == 'A' && item.wDepartmentCode == LoginInfo.wDept))) {
                    WarehouseLstResultData.Add(result);
                    _lst.Add(new Option { Title = (LoginInfo.wUsrSysLang == "zh-TW" ? result.wCName : result.wEName), Key = result.RowID.ToString() });
                }

                // All Warehouse
                AllWarehouseLstResultData = _rp.wLst.ToList();
            }

            OutWarehouseLst = _lst;
        }


        private GetWarehouseLstRp LoadWarehouseLst() {
            var _rt = new GetWarehouseLstRt() {
                pRowID = 0,
                pName = "",
                pDepartmentCode = "",
                pCounterRid = 0,
                pIsDefault = ' ',
                pWarehouseRidXML = null,
                pStatus = ' ',
                pPageNum = 1,
                pPageSize = 99999,
                bIp = LoginInfo.wCurrentIp
            };
            return __repository.GetWarehouseLst(_rt);
        }

        private async void SetChangeOutWarehouse() {
            if (!IsInitState) {
                this.IsBusy = true;

                DelAllDtl();
                await LoadDtlLstData(CurrentRid);
                LoadOutDepartment();

                this.IsBusy = false;
            }
        }

        private ObservableCollection<Option> LoadDepartment() {
            return new ObservableCollection<Option>(RollsMary.Share.Global.OptionLst.DepartmentLst.OptionsForRealDept);
        }

        private void LoadCurStockInventoryLst() {
            if (!IsInitState)
                ResetPickupSelectedDtl();

            //check 庫存是否有記錄
            GetStockInventoryLstRt _rt = new GetStockInventoryLstRt() {
                pWarehouseRid = Func.ConvertStringToInt64(SelectedOutWarehouse),
                pItemRid = 0,
                pCategoryRid = 0,
                pAgentCodeIn = UcAgentVM.wAgentCodeIn,
                pLang = LoginInfo.wUsrSysLang,
                pStatus = 'A',
                pLotNo = string.Empty,
                pPageNum = 1,
                pPageSize = int.MaxValue,
                bIp = LoginInfo.wCurrentIp
            };
            var _rp = this.GetStockInventoryLst(_rt);
            if (_rp != null && _rp.wLst.Count() > 0) {
                CurStockInventoryLst = _rp.wLst;
                CurStockInventoryLst.Foreach(item => item.wItemName = ItemLst?.FirstOrDefault(x => x.RowID == item.wItemRid)?.wCName);
            } else {
                CurStockInventoryLst = null;
            }
        }
        #region 把選擇item 的介面, 跟貨品轉倉記錄的介面合併

        private string __HideColumns = "";
        public string HideColumns {
            get { return __HideColumns; }
            set { Set(() => HideColumns, ref __HideColumns, value); }
        }

        private Visibility _isVisPickup;
        public Visibility IsVisPickup {
            get { return _isVisPickup; }
            set { Set(() => IsVisPickup, ref _isVisPickup, value); }
        }

        private Visibility _isVisNormal;
        public Visibility IsVisNormal {
            get { return _isVisNormal; }
            set { Set(() => IsVisNormal, ref _isVisNormal, value); }
        }

        private RollsMary.Base.ViewModel.UserControls.UcAgentViewModel _UcAgentVM;
        public RollsMary.Base.ViewModel.UserControls.UcAgentViewModel UcAgentVM {
            get {
                //Load when using control
                if (_UcAgentVM == null) {
                    _UcAgentVM = new RollsMary.Base.ViewModel.UserControls.UcAgentViewModel(this.FunctionCd);
                    _UcAgentVM.IncludeTerminate = "I";
                    _UcAgentVM.PropertyChanged += UcAgentVM_PropertyChanged;
                }
                return _UcAgentVM;
            }
        }

        private ObservableCollection<Option> __salesTypeLst;
        public ObservableCollection<Option> SalesTypeLst {
            get { return this.__salesTypeLst; }
            set { Set(() => SalesTypeLst, ref __salesTypeLst, value); }
        }

        private Option _SelectedSalesType;
        public Option SelectedSalesType {
            get { return this._SelectedSalesType; }
            set {
                if (Set(() => SelectedSalesType, ref _SelectedSalesType, value)) {
                    IsVisPickup = value?.Key == "PICKUP" ? Visibility.Visible : Visibility.Collapsed;
                    IsVisNormal = value?.Key != "PICKUP" ? Visibility.Visible : Visibility.Collapsed;
                    HideColumns = value?.Key != "PICKUP" ? "1,2,3,4,7" : "";

                    //UcAgentVM.wAgentCodeIn = "";
                    //UcAgentVM.wAgentCode_DisPlay = "";
                    UcAgentVM.Reset();
                    //Delete old Item and Dtl data
                    if (!IsInitState)
                        DelAllItem();
                }
            }
        }

        private ItemCategorySuggestionProvider __itemCategoryProvider;
        public ItemCategorySuggestionProvider ItemCategoryProvider {
            get { return __itemCategoryProvider ?? (__itemCategoryProvider = new ItemCategorySuggestionProvider()); }
        }

        private ServiceCounterSuggestionProvider __serviceCounterProvider;
        public ServiceCounterSuggestionProvider ServiceCounterProvider {
            get { return __serviceCounterProvider ?? (__serviceCounterProvider = new ServiceCounterSuggestionProvider()); }
        }

        private Option _selectedCategory;
        public Option SelectedCategory {
            get { return this._selectedCategory; }
            set {
                Set(() => SelectedCategory, ref _selectedCategory, value);
                SelectedCategoryId = value != null ? value.Key : "";
            }
        }

        private string _SelectedCategoryId;
        public string SelectedCategoryId {
            get { return this._SelectedCategoryId; }
            set {
                if (Set(() => SelectedCategoryId, ref _SelectedCategoryId, value)) {
                    ItemProvider.Load(value);
                }

            }
        }

        private ItemSuggestionProvider __itemProvider;
        public ItemSuggestionProvider ItemProvider {
            get { return __itemProvider ?? (__itemProvider = new ItemSuggestionProvider()); }
        }

        private Option _selectedItem;
        public Option SelectedItem {
            get { return this._selectedItem; }
            set {
                Set(() => SelectedItem, ref _selectedItem, value);
                ItemId = value != null ? value.Key : "";
            }
        }

        private string _ItemId;
        public string ItemId {
            get { return this._ItemId; }
            set {
                Set(() => ItemId, ref _ItemId, value);
                ItemLotNoLst = this.GetLotNoByItemRid(value.TryParse<long>());
                this.SelectedSearchItemLotNoIndex = 0;
            }
        }

        #region SearchBarcode

        private string _inputBarcode;
        public string InputBarcode {
            get { return this._inputBarcode; }
            set {
                Set(() => InputBarcode, ref _inputBarcode, value);

            }
        }

        private ICommand __SearchBarcodeCmd;
        public ICommand SearchBarcodeCmd {
            get {
                if (__SearchBarcodeCmd == null) {
                    __SearchBarcodeCmd = new RelayCommand(() => SearchBarcode());
                }
                return __SearchBarcodeCmd;
            }
        }
        private void SearchBarcode() {
            IsBusy = true;
            try {
                if (!string.IsNullOrEmpty(InputBarcode)) {
                    if (SelectedSalesType.Key == "PICKUP") {
                        if (string.IsNullOrEmpty(SelectedOutWarehouse)) {
                            ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.msgOutWarehouseError)));
                            return;
                        } else if (string.IsNullOrEmpty(UcAgentVM.wAgentCodeIn) && IsEnableCtrl) {
                            ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtPickupAccount)));
                            return;
                        }
                    }

                    GetItemByKeyRp _rp = this.GetItemByKey("SearchBarcode"); ;
                    if (_rp != null && _rp.wLst.Count() > 0) {
                        if (SelectedSalesType.Key == "PICKUP") {
                            this.SerialLotNoLst?.Clear();
                            this.SerialLotNoResult = _rp.wLst;

                            var _lst = _rp.wLst?.Where(item => this.CurStockInventoryLst?.Count(x => x.wPurchaseRid == item.wPurchaseRid && x.wQty > 0) > 0)
                                            .Where(item => !string.IsNullOrWhiteSpace(item.wLotNo))
                                            .GroupBy(item => new { item.wPurchaseRid, item.wLotNo, item.wBatchNo })
                                            .Select(result => new Option { Title = result.Key.wLotNo + "/" + result.Key.wBatchNo, Key = result.Key.wPurchaseRid.ToString(), wDescr = $"pSearchBarcode={InputBarcode}" }).ToArray();
                            if (_lst?.Length > 0) {
                                this.SerialLotNoLst.AddRange(_lst);
                                this.SelectedSearchSerialLotNoIndex = 0;
                            } else {
                                ShowMessage(DialogType.Information, Lang.wBarcode + " - " + Lang.global_msgInfoNotFound);
                            }

                        } else {
                            SelectedCategoryId = _rp.wLst.Select(s => s.wCategoryRid).FirstOrDefault().ToString();
                            ItemId = _rp.wLst.Select(s => s.RowID).FirstOrDefault().ToString();
                            SelectedCategory = ItemCategoryProvider.ItemCategory.Where(item => item.Key == SelectedCategoryId).FirstOrDefault();
                            SelectedItem = ItemProvider.ItemLst.Where(item => item.Key == ItemId).FirstOrDefault();
                        }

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
        #endregion

        #region SearchSerialNo
        private string _inputSerialNo;
        public string InputSerialNo {
            get { return this._inputSerialNo; }
            set {
                Set(() => InputSerialNo, ref _inputSerialNo, value);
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

        private void SearchSerialNo() {
            IsBusy = true;
            try {
                if (!string.IsNullOrEmpty(InputSerialNo)) {

                    if (SelectedSalesType.Key == "PICKUP") {
                        if (string.IsNullOrEmpty(SelectedOutWarehouse)) {
                            ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.msgOutWarehouseError)));
                            return;
                        } else if (string.IsNullOrEmpty(UcAgentVM.wAgentCodeIn) && IsEnableCtrl) {
                            ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtPickupAccount)));
                            return;
                        }
                    }

                    GetItemByKeyRp _rp = this.GetItemByKey("SearchSerialNo");
                    if (_rp != null && _rp.wLst.Count() > 0) {
                        if (SelectedSalesType.Key == "PICKUP") {
                            this.SerialLotNoLst?.Clear();
                            this.SerialLotNoResult = _rp.wLst;

                            var _lst = _rp.wLst?.Where(item => this.CurStockInventoryLst?.Count(x => x.wPurchaseRid == item.wPurchaseRid && x.wQty > 0) > 0)
                                            .Where(item => !string.IsNullOrWhiteSpace(item.wLotNo))
                                            .GroupBy(item => new { item.wPurchaseRid, item.wLotNo, item.wBatchNo })
                                            .Select(result => new Option { Title = result.Key.wLotNo + "/" + result.Key.wBatchNo, Key = result.Key.wPurchaseRid.ToString(), wDescr = $"pSearchSerialNo={InputSerialNo}" }).ToArray();
                            if (_lst?.Length > 0) {
                                this.SerialLotNoLst.AddRange(_lst);
                                this.SelectedSearchSerialLotNoIndex = 0;
                            } else {
                                ShowMessage(DialogType.Information, Lang.wSerialNo + " - " + Lang.global_msgInfoNotFound);
                            }
                        } else {
                            SelectedCategoryId = _rp.wLst.Select(s => s.wCategoryRid).FirstOrDefault().ToString();
                            ItemId = _rp.wLst.Select(s => s.RowID).FirstOrDefault().ToString();
                            SelectedCategory = ItemCategoryProvider.ItemCategory.Where(item => item.Key == SelectedCategoryId).FirstOrDefault();
                            SelectedItem = ItemProvider.ItemLst.Where(item => item.Key == ItemId).FirstOrDefault();
                        }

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
        #endregion         

        private GetItemByKeyRp GetItemByKey(string wType) {
            GetItemByKeyRt _rt = null; ;
            if (wType == "SearchBarcode") {
                _rt = new GetItemByKeyRt() { pBarcode = InputBarcode, pSerialNum = "", bIp = LoginInfo.wCurrentIp };
            } else if (wType == "SearchSerialNo") {
                _rt = new GetItemByKeyRt() { pBarcode = "", pSerialNum = InputSerialNo, bIp = LoginInfo.wCurrentIp };
            }
            return __repository.GetItemByKey(_rt);
        }

        private int __wQty;
        public int wQty {
            get {
                return __wQty;
            }
            set {
                Set(() => wQty, ref __wQty, value);
            }
        }

        private ICommand __addNewNormalDtlCmd;
        public ICommand AddNewNormalDtlCmd {
            get {
                if (__addNewNormalDtlCmd == null) {
                    __addNewNormalDtlCmd = new RelayCommand(() => AddNewNormalItemDtl());
                }
                return __addNewNormalDtlCmd;
            }
        }


        private bool AddNewNormalItemDtl() {
            try {
                if (string.IsNullOrEmpty(SelectedOutWarehouse)) {
                    ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.msgOutWarehouseError)));
                    return false;
                } else if (string.IsNullOrEmpty(ItemId)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wItemName)));
                    return false;
                } else if (wQty <= 0) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wQuantity)));
                    return false;
                }

                if (StockMovementDtlLstData == null) {
                    StockMovementDtlLstData = new ObservableCollection<GetStockMovementDtlLstResult>();
                }
                int _preQty = StockMovementDtlLstData.Where(item => item.wItemRid == Func.ConvertStringToInt64(ItemId)).Sum(item => item.wItemQty);

                var _rp = __repository.GetStockSalesItemLstByItem(new GetStockSalesItemLstByItemRt() {
                    pWarehouseRid = Func.ConvertStringToInt64(SelectedOutWarehouse),
                    pItemRid = Func.ConvertStringToInt64(ItemId),
                    pAgentCodeIn = "",
                    pQty = wQty,
                    bIp = LoginInfo.wCurrentIp
                });

                if (_rp == null || _rp.wLst.Count() <= 0 || _rp.wLst.Max(item => item.wRunningTotalQty) < wQty) {
                    ShowMessage(DialogType.Caution, Lang.txtNotEnoughInStock);
                    return false;
                }
                int _RunningTtalQty = _rp.wLst.Max(item => item.wRunningTotalQty).Value;
                if (_RunningTtalQty < wQty || _RunningTtalQty < (wQty + _preQty)) {
                    ShowMessage(DialogType.Caution, Lang.txtNotEnoughInStock);
                    return false;
                }
                __DtlRowID++;

                //copy old Dtl list
                List<GetStockMovementDtlLstResult> _pDtlList = new List<GetStockMovementDtlLstResult>();
                var _pIDtlLst = ActionInventoryStockMovementData?.pDtlLst?.Select(item => Utils.CloneObject(item))?.ToArray();
                if (_pIDtlLst != null) {
                    foreach (GetStockMovementDtlLstResult _rc in _pIDtlLst) {
                        _pDtlList.Add((GetStockMovementDtlLstResult)Utils.CloneObject(_rc));
                    }
                }

                //Add new Dtl List
                GetStockMovementDtlLstResult _pStockMovementDtlLstResultData = new GetStockMovementDtlLstResult() {
                    RowID = __DtlRowID,
                    TempRowID = __DtlRowID,
                    wSalesType = SelectedSalesType?.Key ?? "",
                    wAgentCodeIn = UcAgentVM.wAgentCodeIn ?? "",
                    wItemRid = Convert.ToInt64(ItemId),
                    wItemName = ItemLst?.Where(result => result.RowID.ToString() == ItemId)?.Select(result => result.wCName)?.FirstOrDefault() ?? "",
                    wStatus = 'A',
                    RecordState = "I",
                    wStockMovementRid = StockMovementResultData.RowID,
                    wItemQty = wQty,
                    wTotalCostHKD = 0,
                    wIsEnableDel = true,
                    wIsEnableConfirmQty = false,
                    wCrtDt = DateTime.Now,
                    wUpdDt = DateTime.Now,
                    wCrtBy = (long)LoginInfo.wUserRid,
                    wUpdBy = (long)LoginInfo.wUserRid
                };

                //copy old item list
                List<GetStockMovementItemLstResult> _pItemList = new List<GetStockMovementItemLstResult>();
                var _pItemLst = ActionInventoryStockMovementData?.pItemLst?.Select(item => Utils.CloneObject(item))?.ToArray();
                if (_pItemLst != null) {
                    foreach (GetStockMovementItemLstResult _rc in _pItemLst) {
                        _pItemList.Add((GetStockMovementItemLstResult)Utils.CloneObject(_rc));
                    }
                }

                //Add new item List
                foreach (var item in _rp.wLst) {
                    GetStockMovementItemLstResult _pStockMovementItemLstResultData = new GetStockMovementItemLstResult() {
                        RowID = __DtlRowID,
                        TempRowID = __DtlRowID,
                        wStockMovementDtlRid = __DtlRowID,
                        wPurchaseRid = item.wPurchaseRid,
                        wQty = item.wQty,
                        wUnitCostHKD = item.wUnitCost * item.wCurrRate,
                        wStatus = 'A',
                        wCrtDt = DateTime.Now,
                        wCrtBy = (long)LoginInfo.wUserRid,
                        wUpdBy = (long)LoginInfo.wUserRid,
                        wUpdDt = DateTime.Now,
                        wLotNo = item.wLotNo,
                        RecordState = "I"
                    };

                    //get item  wUnitCost
                    //decimal _unitCost = 0;
                    //var _PurchaseDtlLstByItemRp = __repository.GetPurchaseDtlLstByItem(new GetPurchaseDtlLstByItemRt() {
                    //    pWarehouseRid = 0,
                    //    pPurchaseRid = item.wPurchaseRid,
                    //    pItemRid = Func.ConvertStringToInt64(ItemId),
                    //    pLang = "zh-TW",
                    //    pPageNum = 1,
                    //    pPageSize = int.MaxValue,
                    //    bIp = LoginInfo.wCurrentIp
                    //});
                    //if (_PurchaseDtlLstByItemRp != null && _PurchaseDtlLstByItemRp.wLst.Count() > 0) {
                    //    _unitCost = _PurchaseDtlLstByItemRp.wLst.Select(s => s.wUnitCost * s.wCurrRate).FirstOrDefault();
                    //}
                    //_pStockMovementItemLstResultData.wUnitCostHKD = _unitCost;
                    _pStockMovementDtlLstResultData.wTotalCostHKD += _pStockMovementItemLstResultData.wUnitCostHKD * _pStockMovementItemLstResultData.wQty;

                    _pItemList.Add(_pStockMovementItemLstResultData);
                }

                _pDtlList.Add(_pStockMovementDtlLstResultData);
                StockMovementDtlLstData = new ObservableCollection<GetStockMovementDtlLstResult>(_pDtlList.Where(q => q.RecordState != "D"));

                ActionInventoryStockMovementData.pDtlLst = _pDtlList.ToArray();
                ActionInventoryStockMovementData.pItemLst = _pItemList.ToArray();


            } catch (Exception e) {
                return false;
            } finally {
                // Reset Input           
                InputBarcode = "";
                InputSerialNo = "";
                wQty = 0;
            }
            return true;
        }


        private ICommand __addNewPickUpDtlCmd;
        public ICommand AddNewPickUpDtlCmd {
            get {
                if (__addNewPickUpDtlCmd == null) {
                    __addNewPickUpDtlCmd = new RelayCommand(() => AddNewPickUpItemDtl());
                }
                return __addNewPickUpDtlCmd;
            }
        }

        private bool AddNewPickUpItemDtl(int _pQty = -999) {
            try {
                if (string.IsNullOrEmpty(SelectedOutWarehouse)) {
                    ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.msgOutWarehouseError)));
                    return false;
                } else if (string.IsNullOrEmpty(ItemId)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wItemName)));
                    return false;
                } else if (string.IsNullOrEmpty(UcAgentVM.wAgentCodeIn)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtPickupAccount)));
                    return false;
                }

                if (StockMovementDtlLstData.Any(item => item.wItemRid.ToString() == ItemId)) {
                    return true;
                }

                if (StockMovementDtlLstData == null) {
                    StockMovementDtlLstData = new ObservableCollection<GetStockMovementDtlLstResult>();
                }
                List<GetStockInventoryLstResult> StockInventoryLst = new List<GetStockInventoryLstResult>();
                //check 庫存是否有記錄
                GetStockInventoryLstRt _rt = new GetStockInventoryLstRt() {
                    pWarehouseRid = Func.ConvertStringToInt64(SelectedOutWarehouse),
                    pItemRid = Func.ConvertStringToInt64(ItemId),
                    pCategoryRid = Func.ConvertStringToInt64(SelectedCategoryId),
                    pAgentCodeIn = UcAgentVM.wAgentCodeIn ?? "",
                    pLang = "zh-TW",
                    pStatus = 'A',
                    pLotNo = "",
                    pPageNum = 1,
                    pPageSize = int.MaxValue,
                    bIp = LoginInfo.wCurrentIp
                };
                var _rp = this.GetStockInventoryLst(_rt);
                if (_rp != null && _rp.wLst.Count() > 0) {
                    StockInventoryLst = _rp.wLst.ToList();
                } else {
                    ShowMessage(DialogType.Caution, Lang.global_msgErrRecordNotFound);
                    return false;
                }

                //只针对自动分配功能,数量仓库确实不足够
                if (_pQty != -999 && _rp.wLst.Where(result => result.wItemRid.ToString() == ItemId).Sum(result => result.wQty) < _pQty) {
                    ShowMessage(DialogType.Caution, Lang.global_msgErrRecordNotFound);
                    return false;
                }

                //copy old Dtl list
                List<GetStockMovementDtlLstResult> _pDtlList = new List<GetStockMovementDtlLstResult>();
                var _pIDtlLst = ActionInventoryStockMovementData?.pDtlLst?.Select(item => Utils.CloneObject(item))?.ToArray();
                if (_pIDtlLst != null) {
                    foreach (GetStockMovementDtlLstResult _rc in _pIDtlLst) {
                        _pDtlList.Add((GetStockMovementDtlLstResult)Utils.CloneObject(_rc));
                    }
                }

                //copy old item list
                List<GetStockMovementItemLstResult> _pItemList = new List<GetStockMovementItemLstResult>();
                var _pItemLst = ActionInventoryStockMovementData?.pItemLst?.Select(item => Utils.CloneObject(item))?.ToArray();
                if (_pItemLst != null) {
                    foreach (GetStockMovementItemLstResult _rc in _pItemLst) {
                        _pItemList.Add((GetStockMovementItemLstResult)Utils.CloneObject(_rc));
                    }
                }

                //Add new Dtl List
                __DtlRowID++;
                GetStockMovementDtlLstResult _pStockMovementDtlLstResultData = new GetStockMovementDtlLstResult() {
                    RowID = __DtlRowID,
                    TempRowID = __DtlRowID,
                    wSalesType = SelectedSalesType?.Key ?? "",
                    wAgentCodeIn = UcAgentVM.wAgentCodeIn ?? "",
                    wAgentCode_Display = UcAgentVM.wAgentCode_DisPlay,
                    wItemRid = Convert.ToInt64(ItemId),
                    wItemName = ItemLst?.Where(result => result.RowID.ToString() == ItemId)?.Select(result => result.wCName)?.FirstOrDefault() ?? "",
                    wStatus = 'A',
                    RecordState = "I",
                    wStockMovementRid = StockMovementResultData.RowID,
                    wItemQty = 0,
                    wOrgQty = 0,
                    wUnSettledQty = 0,
                    wTotalCostHKD = 0,
                    wIsEnableDel = true,
                    wIsEnableConfirmQty = true,
                    wCrtDt = DateTime.Now,
                    wUpdDt = DateTime.Now,
                    wCrtBy = (long)LoginInfo.wUserRid,
                    wUpdBy = (long)LoginInfo.wUserRid
                };

                //Add new item List
                foreach (var item in StockInventoryLst) {
                    GetStockMovementItemLstResult _pStockMovementItemLstResultData = new GetStockMovementItemLstResult() {
                        RowID = __DtlRowID,
                        TempRowID = __DtlRowID,
                        wStockMovementDtlRid = __DtlRowID,
                        wPurchaseRid = item.wPurchaseRid,
                        wQty = 0,
                        wUnSettledQty = item.wQty,
                        wUnitCostHKD = item.wUnitCost ?? 0,
                        wStatus = 'A',
                        wCrtDt = DateTime.Now,
                        wCrtBy = (long)LoginInfo.wUserRid,
                        wUpdBy = (long)LoginInfo.wUserRid,
                        wUpdDt = DateTime.Now,
                        wLotNo = item.wLotNo
                    };

                    ////get item  wUnitCost
                    //decimal _unitCost = 0;
                    //var _PurchaseDtlLstByItemRp = __repository.GetPurchaseDtlLstByItem(new GetPurchaseDtlLstByItemRt() {
                    //    pWarehouseRid = 0,
                    //    pPurchaseRid = item.wPurchaseRid,
                    //    pItemRid = Func.ConvertStringToInt64(ItemId),
                    //    pLang = "zh-TW",
                    //    pPageNum = 1,
                    //    pPageSize = int.MaxValue,
                    //    bIp = LoginInfo.wCurrentIp
                    //});
                    //if (_PurchaseDtlLstByItemRp != null && _PurchaseDtlLstByItemRp.wLst.Count() > 0) {
                    //    _unitCost = _PurchaseDtlLstByItemRp.wLst.Select(s => s.wUnitCost * s.wCurrRate).FirstOrDefault();
                    //}
                    //_pStockMovementItemLstResultData.wUnitCostHKD = _unitCost;

                    _pStockMovementDtlLstResultData.wUnSettledQty += _pStockMovementItemLstResultData.wUnSettledQty;

                    _pItemList.Add(_pStockMovementItemLstResultData);
                }

                _pDtlList.Add(_pStockMovementDtlLstResultData);
                StockMovementDtlLstData = new ObservableCollection<GetStockMovementDtlLstResult>(_pDtlList.Where(item => item.RecordState != "D"));

                ActionInventoryStockMovementData.pDtlLst = _pDtlList.ToArray();
                ActionInventoryStockMovementData.pItemLst = _pItemList.ToArray();

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
                return false;
            }
            return true;
        }

        private void AddPickUpItemDtlBySerial(Option pPurchase) {
            if (pPurchase != null) {
                var _list = this.SerialLotNoResult?.Where(item => item.wPurchaseRid == pPurchase.Key.TryParse<long>() && ($"pSearchBarcode={item.wBarcode}" == pPurchase.wDescr || $"pSearchSerialNo={item.wSerialNo}" == pPurchase.wDescr)).ToArray();

                var _lst = this.CurStockInventoryLst?.Where(item => _list?.Count(x => x.wPurchaseRid == item.wPurchaseRid && x.wCategoryRid == item.wCategoryRid && x.RowID == item.wItemRid) > 0);

                if (StockMovementDtlLstData == null) {
                    StockMovementDtlLstData = new ObservableCollection<GetStockMovementDtlLstResult>();
                }

                //copy old Dtl list
                List<GetStockMovementDtlLstResult> _pDtlList = new List<GetStockMovementDtlLstResult>();
                var _pIDtlLst = ActionInventoryStockMovementData?.pDtlLst?.Select(item => Utils.CloneObject(item))?.ToArray();
                if (_pIDtlLst != null) {
                    foreach (GetStockMovementDtlLstResult _rc in _pIDtlLst) {
                        _pDtlList.Add((GetStockMovementDtlLstResult)Utils.CloneObject(_rc));
                    }
                }

                //copy old item list
                List<GetStockMovementItemLstResult> _pItemList = new List<GetStockMovementItemLstResult>();
                var _pItemLst = ActionInventoryStockMovementData?.pItemLst?.Select(item => Utils.CloneObject(item))?.ToArray();
                if (_pItemLst != null) {
                    foreach (GetStockMovementItemLstResult _rc in _pItemLst) {
                        _pItemList.Add((GetStockMovementItemLstResult)Utils.CloneObject(_rc));
                    }
                }

                if (_lst != null) {
                    foreach (var item in _lst) {
                        // 同一批次採購的產品，只能添加一條調整記錄
                        if (StockMovementDtlLstData.Count(x => x.wPurchaseRid == item.wPurchaseRid && x.wItemRid == item.wItemRid) == 0) {
                            //Add new Dtl List
                            __DtlRowID++;
                            GetStockMovementDtlLstResult _pStockMovementDtlLstResultData = new GetStockMovementDtlLstResult() {
                                RowID = __DtlRowID,
                                TempRowID = __DtlRowID,
                                wSalesType = SelectedSalesType?.Key ?? "",
                                wAgentCodeIn = UcAgentVM.wAgentCodeIn ?? "",
                                wAgentCode_Display = UcAgentVM.wAgentCode_DisPlay,
                                wItemRid = item.wItemRid,
                                wItemName = ItemLst?.Where(result => result.RowID == item.wItemRid)?.Select(result => result.wCName)?.FirstOrDefault() ?? "",
                                wStatus = 'A',
                                RecordState = "I",
                                wStockMovementRid = StockMovementResultData.RowID,
                                wItemQty = 0,
                                wOrgQty = 0,
                                wUnSettledQty = 0,
                                wTotalCostHKD = 0,
                                wIsEnableDel = true,
                                wIsEnableConfirmQty = true,
                                wCrtDt = DateTime.Now,
                                wUpdDt = DateTime.Now,
                                wCrtBy = (long)LoginInfo.wUserRid,
                                wUpdBy = (long)LoginInfo.wUserRid,
                                wPurchaseRid = item.wPurchaseRid,
                                wCategoryName = item.wCategoryName,
                                wLotNo = item.wLotNo,
                                wBatchNo = item.wBatchNo
                            };

                            //Add new item List
                            GetStockMovementItemLstResult _pStockMovementItemLstResultData = new GetStockMovementItemLstResult() {
                                RowID = __DtlRowID,
                                TempRowID = __DtlRowID,
                                wStockMovementDtlRid = __DtlRowID,
                                wPurchaseRid = item.wPurchaseRid,
                                wQty = 0,
                                wUnSettledQty = item.wQty,
                                wUnitCostHKD = item.wUnitCost ?? 0,
                                wStatus = 'A',
                                wCrtDt = DateTime.Now,
                                wCrtBy = (long)LoginInfo.wUserRid,
                                wUpdBy = (long)LoginInfo.wUserRid,
                                wUpdDt = DateTime.Now,
                                wLotNo = item.wLotNo
                            };
                            _pStockMovementDtlLstResultData.wUnSettledQty += _pStockMovementItemLstResultData.wUnSettledQty;

                            _pItemList.Add(_pStockMovementItemLstResultData);
                            _pDtlList.Add(_pStockMovementDtlLstResultData);
                        }
                    }
                    StockMovementDtlLstData = new ObservableCollection<GetStockMovementDtlLstResult>(_pDtlList.Where(item => item.RecordState != "D"));

                    ActionInventoryStockMovementData.pDtlLst = _pDtlList.ToArray();
                    ActionInventoryStockMovementData.pItemLst = _pItemList.ToArray();
                }
            }
        }
        private void UcAgentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wAgentCodeIn":
                    if (SelectedSalesType?.Key == "PICKUP" && !string.IsNullOrEmpty(UcAgentVM?.wAgentCodeIn))
                        LoadCurStockInventoryLst();
                    break;
            }
        }
        private void StockMovementDtlLstDataCollectionChanged(object sender, NotifyCollectionChangedEventArgs e) {
            if (e.OldItems != null)
                foreach (var oldItem in e.OldItems)
                    ((GetStockMovementDtlLstResult)oldItem).PropertyChanged -= StockMovementDtlLstData_PropertyChanged;

            if (e.NewItems != null)
                foreach (var newItem in e.NewItems)
                    ((GetStockMovementDtlLstResult)newItem).PropertyChanged += StockMovementDtlLstData_PropertyChanged;

        }

        private void SetStockMovementDtlPropertyChanged(IEnumerable<GetStockMovementDtlLstResult> list) {
            if (list?.Any() == true) {
                foreach (var item in list) {
                    item.PropertyChanged -= StockMovementDtlLstData_PropertyChanged;
                    item.PropertyChanged += StockMovementDtlLstData_PropertyChanged;
                }
            }
        }

        private void StockMovementDtlLstData_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wItemQty":
                    if (!__isUpdateGrid && !IsInitState) {
                        GetStockMovementDtlLstResult _rec = (GetStockMovementDtlLstResult)sender;
                        //改变了提货数量
                        if (_rec.wItemQty != _rec.wOrgQty) {
                            __isUpdateGrid = true;
                            int _tmpItemQty = _rec.wItemQty;

                            //copy old item list
                            List<GetStockMovementItemLstResult> _pItemList = new List<GetStockMovementItemLstResult>();
                            var _pItemLst = ActionInventoryStockMovementData?.pItemLst?.Select(item => Utils.CloneObject(item))?.ToArray();
                            if (_pItemLst != null) {
                                foreach (GetStockMovementItemLstResult _rc in _pItemLst) {
                                    _pItemList.Add((GetStockMovementItemLstResult)Utils.CloneObject(_rc));
                                }
                            }

                            //如果修改的提货数量小于原来的提货数量+未提货数
                            if (_rec.wItemQty <= _rec.wOrgQty + _rec.wUnSettledQty) {
                                decimal _tmpTotalCostHKD = 0;
                                foreach (var result in _pItemList.OrderBy(item => item.wUnSettledQty)) {
                                    if (result.wStockMovementDtlRid == _rec.RowID) {
                                        if (_tmpItemQty >= result.wUnSettledQty + result.wQty) {
                                            result.wQty = result.wUnSettledQty;
                                            result.RecordState = "I";
                                            _tmpTotalCostHKD = _tmpTotalCostHKD + result.wQty * result.wUnitCostHKD;
                                        } else {
                                            if (_tmpItemQty > 0) {
                                                result.wQty = _tmpItemQty;
                                                _tmpTotalCostHKD = _tmpTotalCostHKD + result.wQty * result.wUnitCostHKD;
                                                result.RecordState = "I";
                                            } else {
                                                //多余的item 要delete
                                                result.RecordState = "D";
                                            }
                                        }
                                        _tmpItemQty = _tmpItemQty - result.wQty;
                                    }
                                }

                                //更新Dtl
                                foreach (var result in ActionInventoryStockMovementData.pDtlLst) {
                                    if (result.RowID == _rec.RowID) {
                                        result.wUnSettledQty = result.wUnSettledQty + _rec.wOrgQty - _rec.wItemQty;
                                        result.wItemQty = _rec.wItemQty;
                                        result.wOrgQty = _rec.wItemQty;
                                        result.wTotalCostHKD = _tmpTotalCostHKD;
                                    }
                                }

                                ActionInventoryStockMovementData.pItemLst = _pItemList.ToArray();
                            } else {
                                _rec.wUnSettledQty = _rec.wOrgQty + _rec.wUnSettledQty;
                                _rec.wItemQty = 0;
                                _rec.wOrgQty = 0;
                            }
                            __isUpdateGrid = false;
                        }

                    }
                    break;

                default:
                    break;
            }

        }

        private async void DelAllItem() {
            try {
                this.IsBusy = true;
                // Delete Dtl List
                ActionInventoryStockMovementData.pDtlLst?.Foreach(item => item.RecordState = "D");
                // Delete Items List
                ActionInventoryStockMovementData.pItemLst?.Foreach(item => item.RecordState = "D");

                ResetPickupSelectedDtl();

                //Reload Dtl Data
                await LoadDtlLstData(CurrentRid);

                this.IsBusy = false;

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Stock Movement Details - Delete", ex.Message));
            }
        }

        private GetStockInventoryLstRp GetStockInventoryLst(GetStockInventoryLstRt _rt) {
            return __repository.GetStockInventoryLst(_rt);
        }

        private void ResetPickupSelectedDtl() {
            InputBarcode = string.Empty;
            InputSerialNo = string.Empty;
            this.SerialLotNoLst?.Clear();
            SelectedCategory = null;
            SelectedItem = null;
            CurStockInventoryLst = null;
            this.LotNoItemLst?.Clear();
        }
        #endregion


        #region set/compare original data 
        private void SetOriginalData() {

            __originalStockMovementResultData = new GetStockMovementResult();
            __originalUcUserVM_Out = new UcUserViewModel();
            __originalUcUserVM_In = new UcUserViewModel();
            __originalStockMovementDtlLstData = new ObservableCollection<InventoryService.GetStockMovementDtlLstResult>();

            __originalStockMovementResultData = (GetStockMovementResult)RollsMary.Share.Utils.CloneObject(StockMovementResultData);
            __originalUcUserVM_Out = (UcUserViewModel)RollsMary.Share.Utils.CloneObject(UcUserVM_Out);
            __originalUcUserVM_In = (UcUserViewModel)RollsMary.Share.Utils.CloneObject(UcUserVM_In);
            __originalOuthouseName = SelectedOuthouse?.Key;
            __originalSelectedServCounter = SelectedServiceCounter?.Key;
            __originalInhouseName = SelectedInhouse?.Key;
            __originalSelectedMovementStatus = SelectedMovementStatus;
            __originalSelectedStatus = SelectedStatus;
            if (StockMovementDtlLstData != null) {
                foreach (var item in StockMovementDtlLstData) {
                    var p = (GetStockMovementDtlLstResult)RollsMary.Share.Utils.CloneObject(item);
                    __originalStockMovementDtlLstData.Add(p);
                }
            } else {
                __originalStockMovementDtlLstData = new ObservableCollection<GetStockMovementDtlLstResult>();
            }

            if (__originalStockMovementResultData == null) {
                __originalStockMovementResultData = new GetStockMovementResult();
            }
            if (__originalUcUserVM_Out == null) {
                __originalUcUserVM_Out = new UcUserViewModel();
            }
            if (__originalUcUserVM_In == null) {
                __originalUcUserVM_In = new UcUserViewModel();
            }
        }

        private bool CompareOriginalData() {
            if (__originalOuthouseName != SelectedOuthouse?.Key)
                return false;
            if (__originalSelectedServCounter != SelectedServiceCounter?.Key)
                return false;
            if (__originalInhouseName != SelectedInhouse?.Key)
                return false;
            if (__originalSelectedMovementStatus != SelectedMovementStatus)
                return false;
            if (__originalSelectedStatus != SelectedStatus)
                return false;
            if (__originalUcUserVM_Out?.wUsrRid != UcUserVM_Out?.wUsrRid)
                return false;
            if (__originalUcUserVM_In?.wUsrRid != UcUserVM_In?.wUsrRid)
                return false;
            if (__originalStockMovementResultData.wOutDt != StockMovementResultData.wOutDt)
                return false;
            if (__originalStockMovementResultData.wInDt != StockMovementResultData.wInDt)
                return false;
            if (__originalStockMovementResultData.wRemarks != StockMovementResultData.wRemarks)
                return false;
            if (__originalStockMovementDtlLstData.Count != (StockMovementDtlLstData?.Count ?? 0))
                return false;
            if (StockMovementDtlLstData != null)
                foreach (var item in StockMovementDtlLstData) {
                    foreach (var p in __originalStockMovementDtlLstData) {
                        if (item.RowID == p.RowID && item.wItemQty != p.wItemQty)
                            return false;
                    }
                }
            return true;
        }
        #endregion

        #region 戶口提貨-產品搜尋
        private ObservableCollection<Option> GetLotNoByItemRid(long pItemRid) {
            var _lst = new ObservableCollection<Option>();
            //LoadCurStockInventoryLst();
            _lst.AddRange(CurStockInventoryLst?.Where(item => item.wItemRid == pItemRid && item.wQty > 0).Select(result => new Option { Title = result.wLotNo + "/" + result.wBatchNo, Key = result.wPurchaseRid.ToString() }));

            return _lst;
        }

        private void AddPickUpItemDtlByItem(Option pPurchase) {
            if (SelectedSalesType?.Key == "PICKUP") {
                if (string.IsNullOrEmpty(SelectedOutWarehouse)) {
                    ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.msgOutWarehouseError)));
                    return;
                } else if (string.IsNullOrEmpty(UcAgentVM.wAgentCodeIn) && IsEnableCtrl) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtPickupAccount)));
                    return;
                }
            }
            if (pPurchase != null) {
                var _lst = this.CurStockInventoryLst?.Where(x => $"{x.wPurchaseRid}" == pPurchase.Key && $"{x.wItemRid}" == this.ItemId);

                //copy old Dtl list
                List<GetStockMovementDtlLstResult> _pDtlList = new List<GetStockMovementDtlLstResult>();
                var _pIDtlLst = ActionInventoryStockMovementData?.pDtlLst?.Select(item => Utils.CloneObject(item))?.ToArray();
                if (_pIDtlLst != null) {
                    foreach (GetStockMovementDtlLstResult _rc in _pIDtlLst) {
                        _pDtlList.Add((GetStockMovementDtlLstResult)Utils.CloneObject(_rc));
                    }
                }

                //copy old item list
                List<GetStockMovementItemLstResult> _pItemList = new List<GetStockMovementItemLstResult>();
                var _pItemLst = ActionInventoryStockMovementData?.pItemLst?.Select(item => Utils.CloneObject(item))?.ToArray();
                if (_pItemLst != null) {
                    foreach (GetStockMovementItemLstResult _rc in _pItemLst) {
                        _pItemList.Add((GetStockMovementItemLstResult)Utils.CloneObject(_rc));
                    }
                }

                if (_lst != null) {
                    foreach (var item in _lst) {
                        // 同一批次採購的產品，只能添加一條調整記錄
                        if (StockMovementDtlLstData.Count(x => x.wPurchaseRid == item.wPurchaseRid && x.wItemRid == item.wItemRid) == 0) {
                            //Add new Dtl List
                            __DtlRowID++;
                            GetStockMovementDtlLstResult _pStockMovementDtlLstResultData = new GetStockMovementDtlLstResult() {
                                RowID = __DtlRowID,
                                TempRowID = __DtlRowID,
                                wSalesType = SelectedSalesType?.Key ?? "",
                                wAgentCodeIn = UcAgentVM.wAgentCodeIn ?? "",
                                wAgentCode_Display = UcAgentVM.wAgentCode_DisPlay,
                                wItemRid = item.wItemRid,
                                wItemName = ItemLst?.Where(result => result.RowID == item.wItemRid)?.Select(result => result.wCName)?.FirstOrDefault() ?? "",
                                wStatus = 'A',
                                RecordState = "I",
                                wStockMovementRid = StockMovementResultData.RowID,
                                wItemQty = 0,
                                wOrgQty = 0,
                                wUnSettledQty = 0,
                                wTotalCostHKD = 0,
                                wIsEnableDel = true,
                                wIsEnableConfirmQty = true,
                                wCrtDt = DateTime.Now,
                                wUpdDt = DateTime.Now,
                                wCrtBy = (long)LoginInfo.wUserRid,
                                wUpdBy = (long)LoginInfo.wUserRid,
                                wPurchaseRid = item.wPurchaseRid,
                                wCategoryName = item.wCategoryName,
                                wLotNo = item.wLotNo,
                                wBatchNo = item.wBatchNo
                            };

                            //Add new item List
                            GetStockMovementItemLstResult _pStockMovementItemLstResultData = new GetStockMovementItemLstResult() {
                                RowID = __DtlRowID,
                                TempRowID = __DtlRowID,
                                wStockMovementDtlRid = __DtlRowID,
                                wPurchaseRid = item.wPurchaseRid,
                                wQty = 0,
                                wUnSettledQty = item.wQty,
                                wUnitCostHKD = item.wUnitCost ?? 0,
                                wStatus = 'A',
                                wCrtDt = DateTime.Now,
                                wCrtBy = (long)LoginInfo.wUserRid,
                                wUpdBy = (long)LoginInfo.wUserRid,
                                wUpdDt = DateTime.Now,
                                wLotNo = item.wLotNo
                            };
                            _pStockMovementDtlLstResultData.wUnSettledQty += _pStockMovementItemLstResultData.wUnSettledQty;

                            _pItemList.Add(_pStockMovementItemLstResultData);
                            _pDtlList.Add(_pStockMovementDtlLstResultData);
                        }
                    }
                    StockMovementDtlLstData = new ObservableCollection<GetStockMovementDtlLstResult>(_pDtlList.Where(item => item.RecordState != "D"));

                    ActionInventoryStockMovementData.pDtlLst = _pDtlList.ToArray();
                    ActionInventoryStockMovementData.pItemLst = _pItemList.ToArray();
                }
            }
        }
        #endregion

        #region 批次搜尋
        private void SearchLotNo(Option pLotNo) {
            if (SelectedSalesType?.Key == "PICKUP") {
                if (string.IsNullOrEmpty(SelectedOutWarehouse)) {
                    ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.msgOutWarehouseError)));
                    SelectedSearchLotNo = null;
                    return;
                } else if (string.IsNullOrEmpty(UcAgentVM.wAgentCodeIn) && IsEnableCtrl) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtPickupAccount)));
                    SelectedSearchLotNo = null;
                    return;
                }
            }
            //var _purchaseRid = this.LotNoProvider?.FirstOrDefault(item => item.Title == pLotNo?.Title)?.Key;
            //var _lst = this.GetStockInventoryLstByPurchaseRid(_purchaseRid.TryParse<long>());
            var _lst = this.GetStockInventoryLstByLotNo(pLotNo?.Key);

            this.IsSelectedAllItem = false;
            this.LotNoItemLst?.Clear();
            this.LotNoItemLst.AddRange(_lst?.Foreach(item => item.wIsSelected = false));

            // 提取整個批次的貨品
            this.AddPickUpItemDtlByLotNo();
        }
        private GetStockInventoryLstResult[] GetStockInventoryLstByPurchaseRid(long pPurchaseRid) {
            return this.CurStockInventoryLst?.Where(item => item.wPurchaseRid == pPurchaseRid && item.wQty > 0).ToArray();
        }
        private GetStockInventoryLstResult[] GetStockInventoryLstByLotNo(string pLotNo) {
            return this.CurStockInventoryLst?.Where(item => item.wLotNo == pLotNo && item.wQty > 0).ToArray();
        }
        private void AddPickUpItemDtlByLotNo() {
            // OP#25483：銷售，轉倉 要跟制只可以整個批次去處理, 不能單獨只做銷售或轉倉其中一件貨品
            this.LotNoItemLst?.Foreach(item => item.wIsSelected = true);

            var _lst = this.LotNoItemLst?.Where(item => item.wIsSelected).Where(item => StockMovementDtlLstData.FirstOrDefault(x => x.wPurchaseRid == item.wPurchaseRid && x.wItemRid == item.wItemRid) == null).ToArray();

            //copy old Dtl list
            List<GetStockMovementDtlLstResult> _pDtlList = new List<GetStockMovementDtlLstResult>();
            var _pIDtlLst = ActionInventoryStockMovementData?.pDtlLst?.Select(item => Utils.CloneObject(item))?.ToArray();
            if (_pIDtlLst != null) {
                foreach (GetStockMovementDtlLstResult _rc in _pIDtlLst) {
                    _pDtlList.Add((GetStockMovementDtlLstResult)Utils.CloneObject(_rc));
                }
            }

            //copy old item list
            List<GetStockMovementItemLstResult> _pItemList = new List<GetStockMovementItemLstResult>();
            var _pItemLst = ActionInventoryStockMovementData?.pItemLst?.Select(item => Utils.CloneObject(item))?.ToArray();
            if (_pItemLst != null) {
                foreach (GetStockMovementItemLstResult _rc in _pItemLst) {
                    _pItemList.Add((GetStockMovementItemLstResult)Utils.CloneObject(_rc));
                }
            }

            if (_lst != null) {
                foreach (var item in _lst) {
                    // 同一批次採購的產品，只能添加一條調整記錄
                    if (StockMovementDtlLstData.Count(x => x.wPurchaseRid == item.wPurchaseRid && x.wItemRid == item.wItemRid) == 0) {
                        //Add new Dtl List
                        __DtlRowID++;
                        GetStockMovementDtlLstResult _pStockMovementDtlLstResultData = new GetStockMovementDtlLstResult() {
                            RowID = __DtlRowID,
                            TempRowID = __DtlRowID,
                            wSalesType = SelectedSalesType?.Key ?? "",
                            wAgentCodeIn = UcAgentVM.wAgentCodeIn ?? "",
                            wAgentCode_Display = UcAgentVM.wAgentCode_DisPlay,
                            wItemRid = item.wItemRid,
                            wItemName = ItemLst?.Where(result => result.RowID == item.wItemRid)?.Select(result => result.wCName)?.FirstOrDefault() ?? "",
                            wStatus = 'A',
                            RecordState = "I",
                            wStockMovementRid = StockMovementResultData.RowID,
                            wItemQty = 0,
                            wOrgQty = 0,
                            wUnSettledQty = 0,
                            wTotalCostHKD = 0,
                            wIsEnableDel = true,
                            wIsEnableConfirmQty = true,
                            wCrtDt = DateTime.Now,
                            wUpdDt = DateTime.Now,
                            wCrtBy = (long)LoginInfo.wUserRid,
                            wUpdBy = (long)LoginInfo.wUserRid,
                            wPurchaseRid = item.wPurchaseRid,
                            wCategoryName = item.wCategoryName,
                            wLotNo = item.wLotNo,
                            wBatchNo = item.wBatchNo
                        };

                        //Add new item List
                        GetStockMovementItemLstResult _pStockMovementItemLstResultData = new GetStockMovementItemLstResult() {
                            RowID = __DtlRowID,
                            TempRowID = __DtlRowID,
                            wStockMovementDtlRid = __DtlRowID,
                            wPurchaseRid = item.wPurchaseRid,
                            wQty = 0,
                            wUnSettledQty = item.wQty,
                            wUnitCostHKD = item.wUnitCost ?? 0,
                            wStatus = 'A',
                            wCrtDt = DateTime.Now,
                            wCrtBy = (long)LoginInfo.wUserRid,
                            wUpdBy = (long)LoginInfo.wUserRid,
                            wUpdDt = DateTime.Now,
                            wLotNo = item.wLotNo
                        };
                        _pStockMovementDtlLstResultData.wUnSettledQty += _pStockMovementItemLstResultData.wUnSettledQty;

                        _pItemList.Add(_pStockMovementItemLstResultData);
                        _pDtlList.Add(_pStockMovementDtlLstResultData);
                    }
                }
                StockMovementDtlLstData = new ObservableCollection<GetStockMovementDtlLstResult>(_pDtlList.Where(item => item.RecordState != "D"));

                ActionInventoryStockMovementData.pDtlLst = _pDtlList.ToArray();
                ActionInventoryStockMovementData.pItemLst = _pItemList.ToArray();

                // OP#25483：銷售，轉倉 要跟制只可以整個批次去處理, 不能單獨只做銷售或轉倉其中一件貨品
                StockMovementDtlLstData.Foreach(x => x.wItemQty = x.wUnSettledQty);
            }
        }
        #endregion

    }
}
