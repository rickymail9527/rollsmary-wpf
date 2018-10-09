using CRM.Inventory.InventoryService;
using CRM.Inventory.Provider;
using CRM.Inventory.Service;
using CRM.Inventory.View;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Helper.Report;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows.Controls;
using System.Windows.Input;

namespace CRM.Inventory.ViewModel {
    public class StockAdjustmentDtlViewModel : ViewModelBase {
        public override void Cleanup() {
            if (__ucUserVM != null) {
                __ucUserVM.PropertyChanged -= UcUserVM_PropertyChanged;
                __ucUserVM.Cleanup();
            }

            base.Cleanup();

            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<StockAdjustmentDtlViewModel>(TypeKey);
            /**************************************************************/
        }

        #region PRIVATE VARIABLES
        private IInventoryRepository __repository;

        private long __oldUserRid;
        private string __oldRemark;
        private string __oldWarehouseRid;
        private DateTime? __oldAdjustDt;
        private ObservableCollection<GetStockAdjustmentDtlLstResult> __oldStockAdjustmentDtlLst;
        #endregion

        #region PROPERTY
        private bool __isDetailEnable = true;
        public bool IsDetailEnable {
            get { return __isDetailEnable; }
            set { Set(() => IsDetailEnable, ref __isDetailEnable, value); }
        }

        private UcUserViewModel __ucUserVM;
        public UcUserViewModel UcUserVM {
            get {
                if (__ucUserVM == null) {
                    __ucUserVM = new UcUserViewModel();
                    __ucUserVM.PropertyChanged += UcUserVM_PropertyChanged;
                }

                return __ucUserVM;
            }
        }

        private GetStockAdjustmentResult __stockAdjustmentResult;
        public GetStockAdjustmentResult StockAdjustmentResult {
            get { return __stockAdjustmentResult ?? (__stockAdjustmentResult = new GetStockAdjustmentResult()); }
            set { Set(() => StockAdjustmentResult, ref __stockAdjustmentResult, value); }
        }

        private ObservableCollection<GetStockAdjustmentDtlLstResult> __stockAdjustmentDtlLst;
        public ObservableCollection<GetStockAdjustmentDtlLstResult> StockAdjustmentDtlLst {
            get { return __stockAdjustmentDtlLst ?? (__stockAdjustmentDtlLst = new ObservableCollection<GetStockAdjustmentDtlLstResult>()); }
            set { Set(() => StockAdjustmentDtlLst, ref __stockAdjustmentDtlLst, value); }
        }

        // 所有產品名稱
        private GetItemLstResult[] __itemLst;
        public GetItemLstResult[] ItemLst {
            get { return __itemLst; }
            set { Set(() => ItemLst, ref __itemLst, value); }
        }

        // 倉庫名稱
        private GetWarehouseLstResult[] __warehouseLst;
        public GetWarehouseLstResult[] WarehouseLst {
            get { return __warehouseLst; }
            set { Set(() => WarehouseLst, ref __warehouseLst, value); }
        }

        private ObservableCollection<Option> __warehouseOptionLst;
        public ObservableCollection<Option> WarehouseOptionLst {
            get { return __warehouseOptionLst; }
            set {
                Set(() => WarehouseOptionLst, ref __warehouseOptionLst, value);
                this.WarehouseProvider = new WarehouseSuggestionProvider(value);
            }
        }

        private WarehouseSuggestionProvider __warehouseProvider;
        public WarehouseSuggestionProvider WarehouseProvider {
            get { return __warehouseProvider; }
            set { Set(() => WarehouseProvider, ref __warehouseProvider, value); }
        }

        private Option __selectedWarehouse;
        public Option SelectedWarehouse {
            get { return __selectedWarehouse; }
            set {
                if (Set(() => SelectedWarehouse, ref __selectedWarehouse, value)) {
                    SelectedWarehouseRid = (value?.Key).IsNull(string.Empty);
                    // 更換調整倉庫，調整記錄全部清空
                    if (!IsInitState)
                        StockAdjustmentDtlLst.Clear();
                }
            }
        }

        private string __selectedWarehouseRid;
        public string SelectedWarehouseRid {
            get { return __selectedWarehouseRid; }
            set { Set(() => SelectedWarehouseRid, ref __selectedWarehouseRid, value); }
        }

        private string __WarehouseName;
        public string WarehouseName {
            get { return __WarehouseName; }
            set { Set(() => WarehouseName, ref __WarehouseName, value); }
        }

        private bool __isWarehouseEnable = true;
        public bool IsWarehouseEnable {
            get { return __isWarehouseEnable; }
            set { Set(() => IsWarehouseEnable, ref __isWarehouseEnable, value); }
        }
        #endregion

        #region ICOMMAND
        private ICommand __editStockAdjustmentCommand;
        public ICommand EditStockAdjustmentCommand {
            get { return __editStockAdjustmentCommand ?? (__editStockAdjustmentCommand = new RelayCommand<GetStockAdjustmentDtlLstResult>(EditStockAdjustmentDtl)); }
        }

        private ICommand __deleteStockAdjustmentCommand;
        public ICommand DeleteStockAdjustmentCommand {
            get { return __deleteStockAdjustmentCommand ?? (__deleteStockAdjustmentCommand = new RelayCommand<GetStockAdjustmentDtlLstResult>(DeleteStockAdjustmentDtl)); }
        }
        #endregion

        #region constructor
        public StockAdjustmentDtlViewModel(IInventoryRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.STOCKADJUSTMENTDTL;
            ModuleTitle = "STOCKADJUSTMENTDTL";
            TitleName = Lang.typeSTOCKADJUSTMENTDTL_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            Set_CommandEnable(CommandLst.ResetCommand, false);
            Set_CommandEnable(CommandLst.AddCommand, true);
            Set_CommandEnable(CommandLst.DelCommand, false);

            this.OnLoaded();
        }

        public async void OnLoaded() {
            this.IsBusy = true;

            await this.LoadDropDownData();

            if (ParamIn.bActionType == ActionType.INSERT) {
                SelectedWarehouseRid = "0";
                StockAdjustmentResult.wStatus = 'A';
                StockAdjustmentResult.wAdjustmentStatus = "OPEN";
                StockAdjustmentResult.wAdjustDt = Utils.Now;
                StockAdjustmentResult.wRemarks = string.Empty;
            } else {
                if (ParamIn.bRowID > 0) {
                    bool hasError = await this.LoadData(ParamIn.bRowID);
                    if (hasError) {
                        base.PopupClose();
                        return;
                    }
                }
                IsWarehouseEnable = StockAdjustmentResult.wAdjustmentStatus == "OPEN";
            }

            // 考慮到倉庫中止，把Update WarehouseLst放到LoadData后，Lst需要包含記錄的倉庫，否則如果倉庫中止，倉庫欄位會空白
            this.SetWarehouse();

            if (SelectedWarehouseRid != "0")
                SelectedWarehouse = WarehouseOptionLst?.FirstOrDefault(item => item.Key == SelectedWarehouseRid);

            Set_CommandEnable(CommandLst.DelCommand, this.CanDelete && StockAdjustmentResult.wStatus == 'A' && StockAdjustmentResult.wAdjustmentStatus != "COMPLETE");

            // 仓库是非登录者部门仓库，只读
            if (ParamIn.bActionType == ActionType.UPDATE && WarehouseLst?.FirstOrDefault(item => item.RowID == SelectedWarehouseRid.TryParse<long>())?.wDepartmentCode != LoginInfo.wDept) {
                IsDetailEnable = false;

                Set_CommandEnable(CommandLst.SaveCommand, false);
                Set_CommandEnable(CommandLst.AddCommand, false);
                Set_CommandEnable(CommandLst.DelCommand, false);
                Set_CommandEnable(CommandLst.Ext1Command, false);
                Set_CommandEnable(CommandLst.Ext2Command, false);
            }

            // 部门默认仓库
            if (ParamIn.bActionType == ActionType.INSERT) {
                var _defaultWarehouse = WarehouseLst.FirstOrDefault(item => item.wStatus == 'A' && item.wIsDefault == 'Y' && item.wCounterRid == LoginInfo.wServiceCounterRid && item.wDepartmentCode == LoginInfo.wDept);
                if (_defaultWarehouse != null) {
                    SelectedWarehouseRid = _defaultWarehouse.RowID.ToString();
                    if (WarehouseOptionLst?.Count > 0)
                        SelectedWarehouse = WarehouseOptionLst.FirstOrDefault(item => item.Key == SelectedWarehouseRid);
                }
            }

            KeepOldStockAdjustmentResult();

            base.Preload();

            this.IsInitState = false;
            this.IsBusy = false;
        }

        public override bool Before_SaveCommand() {
            //倉庫
            if (SelectedWarehouse == null) {
                if (!string.IsNullOrWhiteSpace(WarehouseName) && WarehouseOptionLst?.Count > 0) {
                    if (WarehouseOptionLst.Count(item => item.Title == WarehouseName) == 0) {
                        WarehouseName = string.Empty;
                        ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.txtWarehouse)));
                        return false;
                    } else {
                        SelectedWarehouse = WarehouseOptionLst.FirstOrDefault(item => item.Title == WarehouseName);
                    }
                } else if (!string.IsNullOrWhiteSpace(WarehouseName) && !(WarehouseOptionLst?.Count > 0)) {
                    WarehouseName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.txtWarehouse)));
                    return false;
                }
            }

            if (SelectedWarehouseRid.TryParse<long>() <= 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtWarehouse)));
                return false;
            } else if (StockAdjustmentResult.wApprovalByRid == 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtApprovePerson)));
                return false;
            } else if (StockAdjustmentResult.wAdjustDt == default(DateTime)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wAdjustDt)));
                return false;
            }

            return base.Before_SaveCommand();
        }

        public override async void Run_SaveCommand() {
            if (!this.IsBusy) {
                bool hasError = await SaveResult(base.UpdateUserRid.GetValueOrDefault(0));
                if (!hasError) {
                    Run_CloseCommand();
                    base.Run_SaveCommand();
                }
            }
        }

        public override void Run_Ext1Command() {
            switch (Ext1ActionType) {
                case "COMPLETE":
                    StockAdjustmentResult.wAdjustmentStatus = "COMPLETE";
                    Set_CommandEnable(CommandLst.Ext1Command, false);
                    Set_CommandEnable(CommandLst.Ext2Command, false);
                    Set_CommandEnable(CommandLst.AddCommand, false);
                    break;
            }
        }

        public override void Run_Ext2Command() {
            switch (Ext2ActionType) {
                case "CANCEL":
                    StockAdjustmentResult.wAdjustmentStatus = "CANCEL";
                    Set_CommandEnable(CommandLst.Ext1Command, false);
                    Set_CommandEnable(CommandLst.Ext2Command, false);
                    Set_CommandEnable(CommandLst.AddCommand, false);
                    break;
            }
        }

        public override bool Before_CloseCommand() {
            IsDirty = !CompareDataChanges();

            if (!base.Before_CloseCommand()) {
                Run_Base_Command(CommandLst.SaveCommand);
                return false;
            } else {
                return true;
            }
        }

        public override void Run_AddCommand() {
            AddNewStockAdjustItem();
        }

        public async override void Run_DelCommand() {
            if (!this.IsBusy) {

                try {
                    this.IsBusy = true;

                    var _wUpdBy = base.UpdateUserRid.GetValueOrDefault();

                    // 如果沒有經手人，拋出異常
                    if (_wUpdBy <= 0)
                        throw new ArgumentException(Lang.global_msgMissActionCode);

                    StockAdjustmentResult.RecordState = "D";
                    StockAdjustmentResult.wUpdBy = _wUpdBy;

                    var _rt = new SetStockAdjustmentRt {
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bIp = LoginInfo.wCurrentIp
                    };
                    _rt.pLst = new[] { StockAdjustmentResult };

                    var _rp = await Task.Run(() => __repository.SetStockAdjustment(_rt));
                    if (_rp.msg != "OK") {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Stock Adjustment", ParamIn.bActionType.ToString(), _rp.msg));
                    } else {
                        base.Run_DelCommand();
                        base.Run_CloseCommand();
                    }
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Stock Adjustment", ParamIn.bActionType.ToString(), e.Message));
                } finally {
                    this.IsBusy = false;
                }
            }
        }

        public async override void Run_ListViewExportAllCommand(object pListView) {
            try {
                this.IsBusy = true;

                var _rp = await Task.Run(() => this.LoadStockAdjustmentDtlLst(StockAdjustmentResult.RowID));
                var list = this.LoadStockAdjustmentDtlLstCallback(_rp);
                if (list?.Length > 0)
                    ExportToExcel.ExportFromListView<GetStockAdjustmentDtlLstResult>(pListView as ListView, list);
            } catch (Exception e) {
                ShowMessage(DialogType.Error, e.Message);
            } finally {
                this.IsBusy = false;
            }
        }
        #endregion

        #region PROPERTY CHANGED EVENTS
        private void UcUserVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            if (e.PropertyName == "wUsrRid") {
                StockAdjustmentResult.wApprovalByRid = UcUserVM.wUsrRid ?? 0;
            }
        }
        #endregion

        #region Load DropDown
        private async Task LoadDropDownData() {
            try {
                GetItemLstResult[] _itemLst = null;
                GetWarehouseLstResult[] _warehouseLst = null;

                await Task.Run(() => {
                    Parallel.Invoke(
                        () => _itemLst = this.LoadItem(),
                        () => _warehouseLst = this.LoadWarehouse());
                });

                ItemLst = _itemLst;
                WarehouseLst = _warehouseLst;
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.typeSTOCKADJUSTMENTDTL_Core, ParamIn.bActionType.ToString(), e.Message));
            }
        }

        private GetItemLstResult[] LoadItem() {
            var _rt = new GetItemLstRt() {
                pName = string.Empty,
                pIsSerialItem = ' ',
                pStatus = ' ',
                pBarcode = string.Empty,
                pCategoryRid = 0,
                pPageNum = 1,
                pPageSize = int.MaxValue,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = __repository.GetItemLst(_rt);

            return _rp?.wLst;
        }

        private GetWarehouseLstResult[] LoadWarehouse() {
            var _rt = new GetWarehouseLstRt() {
                pRowID = 0,
                pName = string.Empty,
                pDepartmentCode = string.Empty,
                pCounterRid = 0,
                pIsDefault = ' ',
                pWarehouseRidXML = null,
                pStatus = ' ',
                pPageNum = 1,
                pPageSize = int.MaxValue,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = __repository.GetWarehouseLst(_rt);

            return _rp?.wLst;
        }

        private void SetWarehouse() {
            var _lst = WarehouseLst?.Where(item => (item.wStatus == 'A' || item.RowID == SelectedWarehouseRid.TryParse<long>()) && ((ParamIn.bActionType == ActionType.UPDATE && item.RowID == SelectedWarehouseRid.TryParse<long>()) || (item.wDepartmentCode == LoginInfo.wDept && item.wCounterRid == LoginInfo.wServiceCounterRid))).ToArray();

            var _warehouseLst = new List<GetWarehouseLstResult>();
            var _warehouseOptionLst = new ObservableCollection<Option>();

            _warehouseLst.AddRange(_lst);
            _warehouseOptionLst.AddRange(_lst.Select(item => new Option { Title = LoginInfo.wUsrSysLang.ToLower() == "en-gb" ? item.wEName : item.wCName, Key = item.RowID.ToString() }));

            this.WarehouseLst = _warehouseLst.ToArray();
            this.WarehouseOptionLst = _warehouseOptionLst;
        }
        #endregion

        #region Load Stock Adjustment
        private async Task<bool> LoadData(long pStockAdjustmentRid) {
            bool hasError = false;

            try {
                var _rp = await Task.Run(() => this.LoadStockAdjustment(pStockAdjustmentRid));
                hasError = this.LoadStockAdjustmentCallback(_rp);

                if (!hasError)
                    await LoadStockAdjustmentDtl(pStockAdjustmentRid);
            } catch (Exception e) {
                hasError = true;
                ShowMessage(DialogType.Error, e.Message);
            }

            return hasError;
        }

        private GetStockAdjustmentRp LoadStockAdjustment(long pStockAdjustmentRid) {
            var _rt = new GetStockAdjustmentRt() {
                pRowID = pStockAdjustmentRid,
                bIp = LoginInfo.wCurrentIp
            };

            return pStockAdjustmentRid <= 0 ? null : __repository.GetStockAdjustment(_rt);
        }

        private bool LoadStockAdjustmentCallback(GetStockAdjustmentRp _rp) {
            bool hasError = true;

            if (_rp?.msg == "OK") {
                if (_rp.wLst?.Length > 0) {
                    IsDetailEnable = true;

                    StockAdjustmentResult = _rp.wLst.First();
                    SelectedWarehouseRid = StockAdjustmentResult.wWarehouseRid.ToString();
                    UcUserVM.SetUsrData(StockAdjustmentResult.wApprovalByRid);

                    if (StockAdjustmentResult.wAdjustmentStatus == "OPEN" && StockAdjustmentResult.wStatus == 'A') {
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
                        IsDetailEnable = false;
                    }

                    hasError = false;
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } else {
                if (_rp != null)
                    ShowMessage(DialogType.Error, _rp.msg);
            }


            return hasError;
        }

        private async Task LoadStockAdjustmentDtl(long pStockAdjustmentRid) {
            var _rp = await Task.Run(() => this.LoadStockAdjustmentDtlLst(pStockAdjustmentRid));
            var list = this.LoadStockAdjustmentDtlLstCallback(_rp);

            if (list?.Length > 0) {
                StockAdjustmentDtlLst = new ObservableCollection<GetStockAdjustmentDtlLstResult>(list);
            } else {
                StockAdjustmentDtlLst.Clear();
            }
        }

        private GetStockAdjustmentDtlLstRp LoadStockAdjustmentDtlLst(long pStockAdjustmentRid) {
            var _rt = new GetStockAdjustmentDtlLstRt() {
                pStockAdjustmentRid = pStockAdjustmentRid,
                pStatus = 'A',
                pPageNum = 1,
                pPageSize = int.MaxValue,
                pLang = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pStockAdjustmentRid <= 0 ? null : __repository.GetStockAdjustmentDtlLst(_rt);
        }

        private GetStockAdjustmentDtlLstResult[] LoadStockAdjustmentDtlLstCallback(GetStockAdjustmentDtlLstRp _rp) {
            GetStockAdjustmentDtlLstResult[] _lst = null;

            if (_rp?.msg == "OK") {
                if (_rp.wLst?.Length > 0) {
                    _lst = _rp.wLst;

                    _lst.Foreach(item => {
                        item.wIsEnableDel = StockAdjustmentResult.wAdjustmentStatus == "OPEN";
                        item.wItemName = ItemLst.Where(x => x.RowID == item.wItemRid).Select(x => LoginInfo.wUsrSysLang == "zh-TW" ? x.wCName : x.wEName).FirstOrDefault() ?? string.Empty;
                    });
                }
            } else {
                if (_rp != null)
                    ShowMessage(DialogType.Error, _rp.msg);
            }

            return _lst;
        }
        #endregion

        #region Save Result
        private async Task<bool> SaveResult(long pUpdBy) {
            var hasError = true;

            if (!this.IsBusy) {
                try {
                    // 如果沒有經手人，拋出異常
                    if (pUpdBy <= 0)
                        throw new ArgumentException(Lang.global_msgMissActionCode);

                    this.IsBusy = true;

                    var _rt = new ActionInventoryStockAdjustmentRt {
                        bActionType = ParamIn.bActionType.ToString()[0],
                        bNonceToken = Guid.NewGuid().ToString(),
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bIp = LoginInfo.wCurrentIp
                    };

                    _rt.pLst = this.SetStockAdjustmentResult(pUpdBy);
                    _rt.pDtlLst = this.SetStockAdjustmentDtlResult(pUpdBy);
                    _rt.pItemLst = this.SetStockAdjustmentItemResult(pUpdBy);

                    var _rp = await Task.Run(() => __repository.ActionInventoryStockAdjustment(_rt));
                    if (_rp.msg != "OK") {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Stock Adjustment", ParamIn.bActionType.ToString(), _rp.msg));
                    } else {
                        hasError = false;

                        if (_rp.wLst?.Length > 0)
                            StockAdjustmentResult.RowID = _rp.wLst[0].RowID;

                        if (ParamIn.bActionType == ActionType.INSERT)
                            ParamIn.bActionType = ActionType.UPDATE;

                        ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);

                        KeepOldStockAdjustmentResult();
                    }
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Stock Adjustment", ParamIn.bActionType.ToString(), e.Message));
                } finally {
                    this.IsBusy = false;
                }
            }

            return hasError;
        }

        private GetStockAdjustmentResult[] SetStockAdjustmentResult(long pUpdBy) {
            return new[] {
                new GetStockAdjustmentResult {
                    RowID = StockAdjustmentResult.RowID,
                    wWarehouseRid = SelectedWarehouseRid.TryParse<long>(),
                    wApprovalByRid =StockAdjustmentResult.wApprovalByRid,
                    wAdjustDt = StockAdjustmentResult.wAdjustDt,
                    wAdjustmentStatus = StockAdjustmentResult.wAdjustmentStatus,
                    wStatus = StockAdjustmentResult.wStatus == 'T' ? 'T' : 'A',
                    RecordState = Utils.ParseActionType(ParamIn.bActionType).ToString(),
                    wRemarks = StockAdjustmentResult.wRemarks.IsNull(string.Empty),
                    wCrtBy = StockAdjustmentResult.RowID > 0 ? StockAdjustmentResult.wCrtBy : pUpdBy,
                    wCrtDt = StockAdjustmentResult.RowID > 0 ? StockAdjustmentResult.wCrtDt : DateTime.Now,
                    wUpdBy = pUpdBy,
                    wUpdDt = DateTime.Now
                }
            };
        }

        private GetStockAdjustmentDtlLstResult[] SetStockAdjustmentDtlResult(long pUpdBy) {
            var _lst = new List<GetStockAdjustmentDtlLstResult>();

            _lst.AddRange(this.StockAdjustmentDtlLst.Select(item => new GetStockAdjustmentDtlLstResult {
                RowID = item.RowID,
                TempRowID = item.TempRowID,
                wStockAdjustmentRid = StockAdjustmentResult.RowID,
                wAdjustGroup = item.wAdjustGroup,
                wItemRid = item.wItemRid,
                wItemQty = item.wItemQty,
                wTotalCostHKD = item.wTotalCostHKD,
                wStatus = item.wStatus == 'T' ? 'T' : 'A',
                RecordState = item.RecordState,
                wCrtBy = item.RowID > 0 ? item.wCrtBy : pUpdBy,
                wCrtDt = item.RowID > 0 ? item.wCrtDt : DateTime.Now,
                wUpdBy = pUpdBy,
                wUpdDt = DateTime.Now
            }));

            // 刪除的調整記錄
            _lst.AddRange(this.__oldStockAdjustmentDtlLst?.Where(item => this.StockAdjustmentDtlLst.Count(x => x.RowID == item.RowID) == 0).Select(item => new GetStockAdjustmentDtlLstResult {
                RowID = item.RowID,
                TempRowID = item.TempRowID,
                wStockAdjustmentRid = StockAdjustmentResult.RowID,
                wAdjustGroup = item.wAdjustGroup,
                wItemRid = item.wItemRid,
                wItemQty = item.wItemQty,
                wTotalCostHKD = item.wTotalCostHKD,
                wStatus = 'T',
                RecordState = "D",
                wCrtBy = item.RowID > 0 ? item.wCrtBy : pUpdBy,
                wCrtDt = item.RowID > 0 ? item.wCrtDt : DateTime.Now,
                wUpdBy = pUpdBy,
                wUpdDt = DateTime.Now
            }));

            return _lst.ToArray();
        }

        private GetStockAdjustmentItemLstResult[] SetStockAdjustmentItemResult(long pUpdBy) {
            var _lst = new List<GetStockAdjustmentItemLstResult>();

            _lst.AddRange(this.StockAdjustmentDtlLst.Select(item => new GetStockAdjustmentItemLstResult {
                RowID = item.wStockAdjustmentItemRid.GetValueOrDefault(0),
                TempRowID = item.TempRowID,
                wStockAdjustmentDtlRid = item.RowID,
                wPurchaseRid = item.wPurchaseRid.GetValueOrDefault(0),
                wQty = item.wItemQty,
                wUnitCostHKD = item.wUnitCostHKD.GetValueOrDefault(0),
                wStatus = item.wStatus == 'T' ? 'T' : 'A',
                RecordState = item.RecordState,
                wCrtBy = item.RowID > 0 ? item.wCrtBy : pUpdBy,
                wCrtDt = item.RowID > 0 ? item.wCrtDt : DateTime.Now,
                wUpdBy = pUpdBy,
                wUpdDt = DateTime.Now
            }));

            // 刪除的調整記錄
            _lst.AddRange(this.__oldStockAdjustmentDtlLst?.Where(item => this.StockAdjustmentDtlLst.Count(x => x.RowID == item.RowID) == 0).Select(item => new GetStockAdjustmentItemLstResult {
                RowID = item.wStockAdjustmentItemRid.GetValueOrDefault(0),
                TempRowID = item.TempRowID,
                wStockAdjustmentDtlRid = item.RowID,
                wPurchaseRid = item.wPurchaseRid.GetValueOrDefault(0),
                wQty = item.wItemQty,
                wUnitCostHKD = item.wUnitCostHKD.GetValueOrDefault(0),
                wStatus = 'T',
                RecordState = "D",
                wCrtBy = item.RowID > 0 ? item.wCrtBy : pUpdBy,
                wCrtDt = item.RowID > 0 ? item.wCrtDt : DateTime.Now,
                wUpdBy = pUpdBy,
                wUpdDt = DateTime.Now
            }));

            return _lst.ToArray();
        }
        #endregion

        #region private functions
        private void AddNewStockAdjustItem() {
            if (SelectedWarehouseRid.TryParse<long>() < 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtWarehouse)));
            } else {
                ModelBase _param = new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.STOCKADJUSTMENTDTL };
                _param.bData = new Tuple<long, long, int, string, GetStockAdjustmentDtlLstResult, GetStockAdjustmentDtlLstResult[]>(StockAdjustmentResult.RowID, SelectedWarehouseRid.TryParse<long>(), (this.StockAdjustmentDtlLst.Max(item => (int?)item.wAdjustGroup) ?? 0) + 1, StockAdjustmentResult.wAdjustmentStatus, null, this.StockAdjustmentDtlLst.ToArray());
                CreatePopup(typeof(StockAdjustmentItemDtlView), string.Empty, _param, true, ActionType.INSERT, true, false);

                var _lst = _param.bData as GetStockAdjustmentDtlLstResult[];
                if (_lst?.Length > 0) {
                    _lst.Foreach(item => item.wIsEnableDel = StockAdjustmentResult.wAdjustmentStatus == "OPEN");

                    this.StockAdjustmentDtlLst.AddRange(_lst);

                    var _tempRid = 1;
                    StockAdjustmentDtlLst.Foreach(item => item.TempRowID = _tempRid++);
                }
            }
        }

        private void EditStockAdjustmentDtl(GetStockAdjustmentDtlLstResult result) {
            if (SelectedWarehouseRid.TryParse<long>() < 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtWarehouse)));
            } else {
                ModelBase _param = new ModelBase() { bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.STOCKADJUSTMENTDTL };
                _param.bData = new Tuple<long, long, int, string, GetStockAdjustmentDtlLstResult, GetStockAdjustmentDtlLstResult[]>(StockAdjustmentResult.RowID, SelectedWarehouseRid.TryParse<long>(), result.wAdjustGroup, StockAdjustmentResult.wAdjustmentStatus, result, this.StockAdjustmentDtlLst.ToArray());
                CreatePopup(typeof(StockAdjustmentItemDtlView), string.Empty, _param, true, ActionType.UPDATE, true, false);

                var _lst = _param.bData as GetStockAdjustmentDtlLstResult[];
                if (_lst?.Length > 0) {
                    GetStockAdjustmentDtlLstResult _result = null;
                    while ((_result = this.StockAdjustmentDtlLst.FirstOrDefault(item => item.wAdjustGroup == result.wAdjustGroup)) != null) {
                        this.StockAdjustmentDtlLst.Remove(_result);
                    }

                    _lst.Foreach(item => item.wIsEnableDel = StockAdjustmentResult.wAdjustmentStatus == "OPEN");
                    this.StockAdjustmentDtlLst.AddRange(_lst);

                    var _tempRid = 1;
                    StockAdjustmentDtlLst.Foreach(item => item.TempRowID = _tempRid++);
                }
            }
        }

        private void DeleteStockAdjustmentDtl(GetStockAdjustmentDtlLstResult result) {
            this.StockAdjustmentDtlLst.Remove(result);
        }

        private void KeepOldStockAdjustmentResult() {
            __oldUserRid = UcUserVM.wUsrRid ?? 0;
            __oldWarehouseRid = SelectedWarehouse?.Key;
            __oldAdjustDt = StockAdjustmentResult.wAdjustDt;
            __oldRemark = StockAdjustmentResult.wRemarks;

            __oldStockAdjustmentDtlLst = new ObservableCollection<GetStockAdjustmentDtlLstResult>();
            __oldStockAdjustmentDtlLst.AddRange(StockAdjustmentDtlLst.Select(item => (GetStockAdjustmentDtlLstResult)Utils.CloneObject(item)));
        }
        #endregion

        #region Validate Or Compare
        private bool CompareDataChanges() {
            if (__oldWarehouseRid != SelectedWarehouse?.Key)
                return false;

            if (__oldUserRid != UcUserVM?.wUsrRid)
                return false;

            if (__oldAdjustDt != StockAdjustmentResult?.wAdjustDt)
                return false;

            if (__oldRemark != StockAdjustmentResult?.wRemarks)
                return false;

            if (__oldStockAdjustmentDtlLst.Count != (StockAdjustmentDtlLst?.Count ?? 0))
                return false;

            foreach (var item in StockAdjustmentDtlLst) {
                foreach (var p in __oldStockAdjustmentDtlLst) {
                    if (item.RowID == p.RowID && (item.wItemQty != p.wItemQty || item.wTotalCostHKD != p.wTotalCostHKD || item.wStatus != p.wStatus))
                        return false;
                }
            }

            return true;
        }
        #endregion

    }

}
