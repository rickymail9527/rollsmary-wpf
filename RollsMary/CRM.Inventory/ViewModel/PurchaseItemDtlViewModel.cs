using CRM.Inventory.InventoryService;
using CRM.Inventory.Service;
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
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Input;

namespace CRM.Inventory.ViewModel {
    public class PurchaseItemDtlViewModel : ViewModelBase {
        #region CLEANUP
        public override void Cleanup() {
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PurchaseItemDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region FIELDS
        private IInventoryRepository __repository;
        #endregion

        #region PROPERTY
        private UcAmountViewModel __ucAmountVM;
        public UcAmountViewModel UcAmountVM {
            get {
                return __ucAmountVM ?? (__ucAmountVM = new UcAmountViewModel {
                    IsShowWin = false,
                    IsShowStore = true,
                    IsPopup = false,
                    IsEnabledwCurrCode = true,
                    VisCompNo = false,
                    IsTenk = false,
                    VisLocationGrp = false,
                    IsShowAllCurr = false,
                    wTxtAmount = Lang.wCost,
                    VisCurrCode = Visibility.Visible,
                });
            }
        }

        private GetPurchaseDtlResult __oldPurchaseDtlResult = new GetPurchaseDtlResult { };
        private GetPurchaseDtlResult __purchaseDtlResult;
        public GetPurchaseDtlResult PurchaseDtlResult {
            get {
                return __purchaseDtlResult ?? (__purchaseDtlResult = new GetPurchaseDtlResult {
                    wItemRid = 0,
                    wCurrCode = "HKD",
                    wCurrRate = 1,
                    wQty = 0,
                    wStockInQty = 0,
                    wUnitCost = 0,
                    wStatus = 'A',
                    wHandleStatus = "ACTIVE"
                });
            }
            set { Set(() => PurchaseDtlResult, ref __purchaseDtlResult, value); }
        }

        private ObservableCollection<Option> __categoryLst;
        public ObservableCollection<Option> CategoryLst {
            get { return __categoryLst; }
            set { Set(() => CategoryLst, ref __categoryLst, value); }
        }

        private ObservableCollection<Option> __itemLst;
        public ObservableCollection<Option> ItemLst {
            get { return __itemLst; }
            set { Set(() => ItemLst, ref __itemLst, value); }
        }

        private ObservableCollection<Option> __handleStatusLst;
        public ObservableCollection<Option> HandleStatusLst {
            get { return __handleStatusLst; }
            set { Set(() => HandleStatusLst, ref __handleStatusLst, value); }
        }

        private ObservableCollection<Option> __StatusLst;
        public ObservableCollection<Option> StatusLst {
            get { return __StatusLst; }
            set { Set(() => StatusLst, ref __StatusLst, value); }
        }

        private Option __selectedCategory;
        public Option SelectedCategory {
            get { return __selectedCategory; }
            set {
                Set(() => SelectedCategory, ref __selectedCategory, value);
                SelectedCategoryId = (value?.Key).TryParse<long>();
            }
        }

        private long __selectedCategoryId;
        public long SelectedCategoryId {
            get { return __selectedCategoryId; }
            set {
                if (Set(() => SelectedCategoryId, ref __selectedCategoryId, value)) {
                    SelectedItem = null;
                    LoadItem(value);
                }
            }
        }

        private string __itemCategoryName;
        public string ItemCategoryName {
            get { return __itemCategoryName; }
            set { Set(() => ItemCategoryName, ref __itemCategoryName, value); }
        }

        private Option __selectedItem;
        public Option SelectedItem {
            get { return __selectedItem; }
            set {
                Set(() => SelectedItem, ref __selectedItem, value);
                ItemId = (value?.Key).TryParse<long>();
            }
        }

        private long __itemId;
        public long ItemId {
            get { return __itemId; }
            set { Set(() => ItemId, ref __itemId, value); }
        }

        private string __itemName;
        public string ItemName {
            get { return __itemName; }
            set { Set(() => ItemName, ref __itemName, value); }
        }

        private string __selectedHandleStatus = "ACTIVE";
        public string SelectedHandleStatus {
            get { return __selectedHandleStatus; }
            set { Set(() => SelectedHandleStatus, ref __selectedHandleStatus, value); }
        }

        private string __SelectedStatus = "A";
        public string SelectedStatus {
            get { return __SelectedStatus; }
            set { Set(() => SelectedStatus, ref __SelectedStatus, value); }
        }

        private Visibility __isVisSerialItem = Visibility.Collapsed;
        public Visibility IsVisSerialItem {
            get { return __isVisSerialItem; }
            set { Set(() => IsVisSerialItem, ref __isVisSerialItem, value); }
        }

        private bool __isAddMode = true;
        public bool IsAddMode {
            get { return __isAddMode; }
            set { Set(() => IsAddMode, ref __isAddMode, value); }
        }

        private bool __isEnable;
        public bool IsEnable {
            get { return __isEnable; }
            set { Set(() => IsEnable, ref __isEnable, value); }
        }
        #endregion

        #region ICOMMAND
        private ICommand __searchBarcodeCommand;
        public ICommand SearchBarcodeCommand {
            get { return __searchBarcodeCommand ?? (__searchBarcodeCommand = new RelayCommand<string>(SearchBarcode)); }
        }

        private ICommand __searchSerialNoCommand;
        public ICommand SearchSerialNoCommand {
            get { return __searchSerialNoCommand ?? (__searchSerialNoCommand = new RelayCommand<string>(SearchSerialNo)); }
        }
        #endregion

        #region CONSTRUCTOR
        public PurchaseItemDtlViewModel(IInventoryRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.PURCHASEITEMDTL;
            ModuleTitle = "PURCHASEITEMDTL";
            TitleName = Lang.typePURCHASEITEMDTL_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            Set_CommandEnable(CommandLst.ResetCommand, false);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);

            this.Onloaded();
        }

        public async void Onloaded() {
            this.IsBusy = true;

            await this.LoadDropDownData();

            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                var hasError = await LoadPurchaseDtl(ParamIn.bRowID);
                if (hasError) {
                    base.PopupClose();
                    return;
                }

                //已到期是當有設定有效期而又過期時, 由系統要自動改其狀態做 "已到期"
                if (PurchaseDtlResult.wValidDate.GetValueOrDefault().ToString("yyyy-MM-dd") != "0001-01-01" && DateTime.Today.CompareTo(PurchaseDtlResult.wValidDate) > 0) {
                    SelectedHandleStatus = "EXPIRE";
                    PurchaseDtlResult.wHandleStatus = "EXPIRE";
                }
            } else {
                PurchaseDtlResult.wPurchaseRid = ParamIn.bRowID;
            }

            IsEnable = (ParamIn.bData as GetPurchaseResult).wPurchaseStatus == "OPEN" && ParamIn.bType == "N";
            SelectedCategory = CategoryLst?.FirstOrDefault(item => item.Key == SelectedCategoryId.ToString());
            SelectedItem = ItemLst?.FirstOrDefault(item => item.Key == ItemId.ToString());

            this.IsBusy = false;

            base.Preload();
        }

        public override bool Before_SaveCommand() {
            //類別
            if (SelectedCategory == null && !string.IsNullOrWhiteSpace(ItemCategoryName)) {
                SelectedCategory = CategoryLst.FirstOrDefault(item => item.Title == ItemCategoryName);
                if (SelectedCategory == null) {
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, Lang.txtCategory));
                    return false;
                }
            }

            //產品名稱
            if (SelectedItem == null && !string.IsNullOrWhiteSpace(ItemName)) {
                SelectedItem = ItemLst.FirstOrDefault(item => item.Title == ItemName);
                if (SelectedItem == null) {
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, Lang.wItemName));
                    return false;
                }
            }

            if (string.IsNullOrEmpty(UcAmountVM.wCurrCode)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wCurrCode));
                return false;
            } else if (UcAmountVM.wAmount <= 0) {
                ShowMessage(DialogType.Caution, Lang.wUnitCost + " - " + Lang.msgNotAllowLessThanZero);
                return false;
            } else if (PurchaseDtlResult.wQty <= 0) {
                ShowMessage(DialogType.Caution, Lang.wQuantity + " - " + Lang.msgNotAllowLessThanZero);
                return false;
            } else if (ItemId <= 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wItemName));
                return false;
            } else if (IsDuplicatedItem(PurchaseDtlResult.wPurchaseRid, ItemId)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.msgDuplicatedRec, ItemLst.FirstOrDefault(item => item.Key == ItemId.ToString()).Title));
                return false;
            }

            return base.Before_SaveCommand();
        }

        public override async void Run_SaveCommand() {
            if (!this.IsBusy) {
                this.IsBusy = true;

                try {
                    var pUpdBy = base.UpdateUserRid ?? 0;
                    // 如果沒有經手人，拋出異常
                    if (pUpdBy <= 0)
                        throw new ArgumentException(Lang.global_msgMissActionCode);

                    PurchaseDtlResult.wItemRid = ItemId;
                    PurchaseDtlResult.wCurrCode = UcAmountVM.wCurrCode;
                    PurchaseDtlResult.wCurrRate = UcAmountVM.wFxRate;
                    PurchaseDtlResult.wUnitCost = UcAmountVM.wAmount;
                    PurchaseDtlResult.wStatus = SelectedStatus.IsNull(" ")[0];
                    PurchaseDtlResult.wHandleStatus = SelectedHandleStatus;
                    PurchaseDtlResult.wCrtBy = ParamIn.bActionType == ActionType.INSERT ? pUpdBy : PurchaseDtlResult.wCrtBy;
                    PurchaseDtlResult.wUpdBy = pUpdBy;
                    PurchaseDtlResult.RecordState = Utils.ParseActionType(ParamIn.bActionType).ToString();

                    //datime 转string 转到WCF 解决时区
                    PurchaseDtlResult.wValidDt = PurchaseDtlResult.wValidDate?.ToString(ConstantString.STR_DATE);

                    var _rt = new SetPurchaseDtlRt {
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bIp = LoginInfo.wCurrentIp
                    };
                    _rt.pLst = new[] { PurchaseDtlResult };

                    var _rp = await Task.Run(() => __repository.SetPurchaseDtl(_rt));
                    if (_rp.msg == "OK") {
                        ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);

                        Run_CloseCommand();
                        base.Run_SaveCommand();
                    } else {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Purchase Item", ParamIn.bActionType, _rp.msg));
                    }
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Purchase Item", ParamIn.bActionType, e.Message));
                } finally {
                    this.IsBusy = false;
                }
            }
        }

        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                IsDirty = !CompareOriginalData();
            }

            bool result = base.Before_CloseCommand();

            if (!result) {
                Run_Base_Command(CommandLst.SaveCommand);
            }

            return result;
        }
        #endregion

        #region Load Data
        private async Task LoadDropDownData() {
            try {
                ObservableCollection<Option> _categoryLst = null;
                ObservableCollection<Option> _statusLst = null;
                ObservableCollection<Option> _handleStatusLst = null;

                await Task.Run(() => {
                    Parallel.Invoke(
                        () => _categoryLst = this.LoadCategory(),
                        () => _statusLst = CRM.Share.Global.OptionLst.LookupLst.Get("COMMON_STATUS", false, string.Empty, false),
                        () => _handleStatusLst = CRM.Share.Global.OptionLst.LookupLst.Get("PURCHASE_HANDLE_STATUS", false, string.Empty, false));
                });

                CategoryLst = _categoryLst;
                StatusLst = _statusLst;
                HandleStatusLst = _handleStatusLst;
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.typePURCHASEITEMDTL_Core, ParamIn.bActionType, e.Message));
            }
        }

        private ObservableCollection<Option> LoadCategory() {
            var _rt = new GetItemCategoryLstRt() {
                pName = string.Empty,
                pStatus = ' ',
                pPageNum = 1,
                pPageSize = int.MaxValue,
                bIp = LoginInfo.wCurrentIp
            };
            var _rp = __repository.GetItemCategoryLst(_rt);

            var _lst = new ObservableCollection<Option>();
            _lst.AddRange(_rp.wLst?.Select(item => new Option { Title = (LoginInfo.wUsrSysLang == "zh-TW" ? item.wCName : item.wEName), Key = item.RowID.ToString(), IsEnabled = item.wStatus == 'A' }));

            return _lst;
        }

        private void LoadItem(long pCategoryId) {
            try {
                this.IsBusy = true;

                var _rt = new GetItemLstRt() {
                    pName = "",
                    pIsSerialItem = ' ',
                    pStatus = ' ',
                    pBarcode = "",
                    pCategoryRid = pCategoryId,
                    pPageNum = 1,
                    pPageSize = int.MaxValue,
                    bIp = LoginInfo.wCurrentIp
                };
                var _rp = __repository.GetItemLst(_rt);

                var _lst = new ObservableCollection<Option>();
                _lst.AddRange(_rp.wLst?.Select(item => new Option { Title = (LoginInfo.wUsrSysLang == "zh-TW" ? item.wCName : item.wEName), Key = item.RowID.ToString(), IsEnabled = item.wStatus == 'A' }));

                ItemLst = _lst;
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            } finally {
                this.IsBusy = false;
            }
        }

        private async Task<bool> LoadPurchaseDtl(long pRowID) {
            bool hasError = false;
            try {
                var _rt = new GetPurchaseDtlRt() {
                    pPurchaseRid = pRowID,
                    bIp = LoginInfo.wCurrentIp
                };
                var _rp = await Task.Run(() => __repository.GetPurchaseDtl(_rt));

                hasError = await Task.Run(() => this.LoadDataCallback(_rp));
            } catch (Exception e) {
                hasError = true;
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.typePURCHASEITEMDTL_Core, ParamIn.bActionType, e.Message));
            }

            return hasError;
        }

        private async Task<bool> LoadDataCallback(GetPurchaseDtlRp _rp) {
            if (_rp?.msg == "OK") {
                if (_rp.wLst?.Length > 0) {
                    PurchaseDtlResult = _rp.wLst[0];

                    Utils.CopyClassProperties(PurchaseDtlResult, ref __oldPurchaseDtlResult);

                    var _rt = new GetItemRt {
                        pRowID = PurchaseDtlResult.wItemRid,
                        bIp = LoginInfo.wCurrentIp
                    };
                    var _itemRp = await Task.Run(() => __repository.GetItem(_rt));
                    if (_itemRp.msg == "OK" && _itemRp.wLst?.Length > 0) {
                        SelectedCategoryId = _itemRp.wLst[0].wCategoryRid;
                    }

                    ItemId = PurchaseDtlResult.wItemRid;
                    UcAmountVM.wCurrCode = PurchaseDtlResult.wCurrCode;
                    UcAmountVM.wFxRate = PurchaseDtlResult.wCurrRate;
                    UcAmountVM.wAmount = PurchaseDtlResult.wUnitCost;
                    SelectedStatus = PurchaseDtlResult.wStatus.ToString();
                    SelectedHandleStatus = PurchaseDtlResult.wHandleStatus;

                    IsAddMode = false;

                    return false;
                }
            } else {
                if (_rp != null)
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }

            return true;
        }

        private void SearchBarcode(string pInputBarcode) {
            if (!string.IsNullOrEmpty(pInputBarcode)) {
                try {
                    this.IsBusy = true;

                    var _rt = new GetItemByKeyRt() {
                        pBarcode = pInputBarcode,
                        pSerialNum = string.Empty,
                        bIp = LoginInfo.wCurrentIp

                    };

                    var _rp = __repository.GetItemByKey(_rt);
                    if (_rp?.msg == "OK") {
                        if (_rp.wLst?.Length > 0) {
                            SelectedCategoryId = _rp.wLst[0].wCategoryRid;
                            ItemId = _rp.wLst.FirstOrDefault()?.RowID ?? 0;
                        } else {
                            ShowMessage(DialogType.Information, Lang.wBarcode + " - " + Lang.global_msgInfoNotFound);
                        }
                    } else {
                        if (_rp != null)
                            ShowMessage(DialogType.Error, _rp.msg);
                    }
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
                } finally {
                    this.IsBusy = false;
                }
            }
        }

        private void SearchSerialNo(string pInputSerialNo) {
            if (!string.IsNullOrEmpty(pInputSerialNo)) {
                try {
                    this.IsBusy = true;

                    var _rt = new GetItemByKeyRt() {
                        pBarcode = string.Empty,
                        pSerialNum = pInputSerialNo,
                        bIp = LoginInfo.wCurrentIp

                    };

                    var _rp = __repository.GetItemByKey(_rt);
                    if (_rp?.msg == "OK") {
                        if (_rp.wLst?.Length > 0) {
                            SelectedCategoryId = _rp.wLst[0].wCategoryRid;
                            ItemId = _rp.wLst.FirstOrDefault()?.RowID ?? 0;
                        } else {
                            ShowMessage(DialogType.Information, Lang.wBarcode + " - " + Lang.global_msgInfoNotFound);
                        }
                    } else {
                        if (_rp != null)
                            ShowMessage(DialogType.Error, _rp.msg);
                    }
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
                } finally {
                    this.IsBusy = false;
                }
            }
        }
        #endregion


        #region PRIVATE FUNCTION
        private bool IsDuplicatedItem(long pPurchaseRid, long pItemRid) {
            try {
                var _rt = new GetPurchaseDtlLstRt() {
                    pPurchaseRid = pPurchaseRid,
                    pLangCd = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };
                var _rp = __repository.GetPurchaseDtlLst(_rt);

                if (_rp.wLst?.Count(item => item.wItemRid == pItemRid && (PurchaseDtlResult.RowID == 0 || item.RowID != PurchaseDtlResult.RowID)) > 0) {
                    return true;
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            } finally {
                IsBusy = false;
            }

            return false;
        }

        private bool CompareOriginalData() {
            if (PurchaseDtlResult.wItemRid != ItemId)
                return false;
            if (PurchaseDtlResult.wCurrCode != UcAmountVM.wCurrCode)
                return false;
            if (PurchaseDtlResult.wCurrRate != UcAmountVM.wFxRate)
                return false;
            if (PurchaseDtlResult.wUnitCost != UcAmountVM.wAmount)
                return false;
            if (__oldPurchaseDtlResult.wQty != PurchaseDtlResult.wQty)
                return false;
            if (__oldPurchaseDtlResult.wStatus.ToString() != SelectedStatus)
                return false;

            return true;
        }
        #endregion
    }
}