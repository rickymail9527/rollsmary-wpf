using CRM.Inventory.InventoryService;
using CRM.Inventory.Provider;
using CRM.Inventory.Service;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows.Input;

namespace CRM.Inventory.ViewModel {
    public class StockAdjustmentItemDtlViewModel : ViewModelBase {
        #region Clean up
        public override void Cleanup() {
            base.Cleanup();

            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<StockAdjustmentItemDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region PRIVATE VARIABLES
        private IInventoryRepository __repository;

        // eStockAdjustment.RowID
        private long __stockAdjustmentRid = 0;
        // 調整狀態
        private string __stockAdjustmentStatus = string.Empty;
        // 調整倉庫
        private long __warehouseRid = 0;
        // 調整組別
        private int __adjustGroup = 0;
        // 修改庫存調整
        private GetStockAdjustmentDtlLstResult __editStockAdjustmentDtl;
        // 調整的所有產品
        private GetStockAdjustmentDtlLstResult[] __stockAdjustmentDtlLst;
        #endregion

        #region PROPERTY
        // 是否可以修改
        private bool __isEnable_Details = true;
        public bool IsEnable_Details {
            get { return __isEnable_Details; }
            set { Set(() => IsEnable_Details, ref __isEnable_Details, value); }
        }

        // 調整產品列表
        private ObservableCollection<GetStockAdjustmentItemLstResult> __stockAdjustmentItemLst;
        public ObservableCollection<GetStockAdjustmentItemLstResult> StockAdjustmentItemLst {
            get { return __stockAdjustmentItemLst ?? (__stockAdjustmentItemLst = new ObservableCollection<GetStockAdjustmentItemLstResult>()); }
            set { Set(() => StockAdjustmentItemLst, ref __stockAdjustmentItemLst, value); }
        }

        // 倉庫有什麽產品（倉庫沒有那種產品不可以調整）
        private GetStockInventoryLstResult[] __stockInventoryLst;
        public GetStockInventoryLstResult[] StockInventoryLst {
            get { return __stockInventoryLst ?? (__stockInventoryLst = new GetStockInventoryLstResult[0]); }
            set {
                Set(() => StockInventoryLst, ref __stockInventoryLst, value);

                var _lst = new ObservableCollection<Option>();
                _lst.AddRange(value?.GroupBy(item => new { item.wPurchaseRid, item.wLotNo, item.wBatchNo }).Select(group => new Option { Title = group.Key.wLotNo + "/" + group.Key.wBatchNo, Key = group.Key.wPurchaseRid.ToString() }));
                this.LotNoProvider = new LotNoSuggestionProvider(_lst);
            }
        }

        // 條碼搜尋批次號
        public GetItemByKeyResult[] SerialLotNoResult { get; set; }
        private ObservableCollection<Option> __serialLotNoLst;
        public ObservableCollection<Option> SerialLotNoLst {
            get { return __serialLotNoLst ?? (__serialLotNoLst = new ObservableCollection<Option>()); }
            set { Set(() => SerialLotNoLst, ref __serialLotNoLst, value); }
        }

        // 產品搜尋批次號
        private ObservableCollection<Option> __itemLotNoLst;
        public ObservableCollection<Option> ItemLotNoLst {
            get { return __itemLotNoLst ?? (__itemLotNoLst = new ObservableCollection<Option>()); }
            set { Set(() => ItemLotNoLst, ref __itemLotNoLst, value); }
        }

        // 產品類別
        private ObservableCollection<Option> __itemCategoryLst;
        public ObservableCollection<Option> ItemCategoryLst {
            get { return __itemCategoryLst; }
            set {
                Set(() => ItemCategoryLst, ref __itemCategoryLst, value);
                this.ItemCategoryProvider = new ItemCategorySuggestionProvider(value);
            }
        }

        // 產品類別
        private ItemCategorySuggestionProvider __itemCategoryProvider;
        public ItemCategorySuggestionProvider ItemCategoryProvider {
            get { return __itemCategoryProvider; }
            private set { Set(() => ItemCategoryProvider, ref __itemCategoryProvider, value); }
        }

        // 產品名稱
        private GetItemLstResult[] __itemLst;
        public GetItemLstResult[] ItemLst {
            get { return __itemLst; }
            set { Set(() => ItemLst, ref __itemLst, value); }
        }

        // 產品名稱
        private ItemSuggestionProvider __itemProvider;
        public ItemSuggestionProvider ItemProvider {
            get { return __itemProvider; }
            private set { Set(() => ItemProvider, ref __itemProvider, value); }
        }

        // 批次號
        private LotNoSuggestionProvider __lotNoProvider;
        public LotNoSuggestionProvider LotNoProvider {
            get { return __lotNoProvider; }
            private set { Set(() => LotNoProvider, ref __lotNoProvider, value); }
        }

        // 批次所有產品
        private ObservableCollection<GetStockInventoryLstResult> __lotNoItemLst;
        public ObservableCollection<GetStockInventoryLstResult> LotNoItemLst {
            get { return __lotNoItemLst ?? (__lotNoItemLst = new ObservableCollection<GetStockInventoryLstResult>()); }
            set { Set(() => LotNoItemLst, ref __lotNoItemLst, value); }
        }

        // 選擇產品類別
        private Option __selectedItemCategory;
        public Option SelectedItemCategory {
            get { return __selectedItemCategory; }
            set {
                Set(() => SelectedItemCategory, ref __selectedItemCategory, value);
                SelectedItemCategoryRid = (value?.Key).IsNull(string.Empty);
            }
        }

        // 選擇產品類別
        private string __selectedItemCategoryRid;
        public string SelectedItemCategoryRid {
            get { return __selectedItemCategoryRid; }
            set {
                Set(() => SelectedItemCategoryRid, ref __selectedItemCategoryRid, value);

                if (!string.IsNullOrWhiteSpace(value))
                    SelectedItem = null;

                this.ItemProvider = new ItemSuggestionProvider(this.ItemLst?.Where(item => string.IsNullOrWhiteSpace(value) || item.wCategoryRid.ToString() == value).Select(item => new Option { Key = $"{item.RowID}", Title = item.wCName }));
            }
        }

        // 選擇產品名稱
        private Option __selectedItem;
        public Option SelectedItem {
            get { return __selectedItem; }
            set {
                Set(() => SelectedItem, ref __selectedItem, value);
                SelectedItemRid = (value?.Key).IsNull(string.Empty);
            }
        }

        // 選擇產品名稱
        private string __selectedItemRid;
        public string SelectedItemRid {
            get { return __selectedItemRid; }
            set {
                Set(() => SelectedItemRid, ref __selectedItemRid, value);
                ItemLotNoLst = this.GetLotNoByItemRid(value.TryParse<long>());
                this.SelectedSearchItemLotNoIndex = 0;
            }
        }

        // 選擇同一批次所有產品
        private bool __isSelectedAllItem;
        public bool IsSelectedAllItem {
            get { return __isSelectedAllItem; }
            set { Set(() => IsSelectedAllItem, ref __isSelectedAllItem, value); }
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

        // 批次搜尋批次號
        private Option __selectedSearchLotNo;
        public Option SelectedSearchLotNo {
            get { return __selectedSearchLotNo; }
            set { Set(() => SelectedSearchLotNo, ref __selectedSearchLotNo, value); }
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

        // 條碼搜尋
        private ICommand __addStockAdjustItemBySerialCommand;
        public ICommand AddStockAdjustItemBySerialCommand {
            get { return __addStockAdjustItemBySerialCommand ?? (__addStockAdjustItemBySerialCommand = new RelayCommand<Option>(AddStockAdjustItemBySerial)); }
        }

        // 產品搜尋
        private ICommand __addStockAdjustItemByItemCommand;
        public ICommand AddStockAdjustItemByItemCommand {
            get { return __addStockAdjustItemByItemCommand ?? (__addStockAdjustItemByItemCommand = new RelayCommand<Option>(AddStockAdjustItemByItem)); }
        }

        private ICommand __addStockAdjustItemByLotNoCommand;
        public ICommand AddStockAdjustItemByLotNoCommand {
            get { return __addStockAdjustItemByLotNoCommand ?? (__addStockAdjustItemByLotNoCommand = new RelayCommand(AddStockAdjustItemByLotNo)); }
        }

        private ICommand __removeStockAdjustItemCommand;
        public ICommand RemoveStockAdjustItemCommand {
            get { return __removeStockAdjustItemCommand ?? (__removeStockAdjustItemCommand = new RelayCommand<GetStockAdjustmentItemLstResult>(result => StockAdjustmentItemLst.Remove(result))); }
        }
        #endregion

        #region CONSTRUCTOR
        public StockAdjustmentItemDtlViewModel(IInventoryRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.STOCKADJUSTMENTITEMDTL;
            ModuleTitle = "STOCKADJUSTMENTITEMDTL";
            TitleName = Lang.typeSTOCKADJUSTMENTITEMDTL_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            Set_CommandEnable(CommandLst.ResetCommand, false);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);

            this.OnLoaded();
        }

        public async void OnLoaded() {
            this.IsBusy = true;

            var _data = ParamIn.bData as Tuple<long, long, int, string, GetStockAdjustmentDtlLstResult, GetStockAdjustmentDtlLstResult[]>;
            this.__stockAdjustmentRid = _data.Item1;
            this.__stockAdjustmentStatus = _data.Item4;
            this.__warehouseRid = _data.Item2;
            this.__adjustGroup = _data.Item3;
            this.__editStockAdjustmentDtl = _data.Item5;
            this.__stockAdjustmentDtlLst = _data.Item6;

            await this.LoadDropDownData(__warehouseRid);

            if (ParamIn.bActionType == ActionType.INSERT) {

            } else if (ParamIn.bActionType == ActionType.UPDATE) {
                if (__editStockAdjustmentDtl == null) {
                    base.PopupClose();
                    return;
                }

                var _lst = this.__stockAdjustmentDtlLst?.Where(item => item.wAdjustGroup == this.__editStockAdjustmentDtl.wAdjustGroup);

                if (_lst != null) {
                    foreach (var item in _lst) {
                        // 同一批次採購的產品，只能添加一條調整記錄
                        if (StockAdjustmentItemLst.Count(x => x.wPurchaseRid == item.wPurchaseRid && x.wCategoryRid == item.wCategoryRid && x.wItemRid == item.wItemRid) == 0) {
                            var _result = new GetStockAdjustmentItemLstResult {
                                RowID = item.wStockAdjustmentItemRid.GetValueOrDefault(0),
                                wIsEnableConfirmQty = true,
                                RecordState = item.RecordState == "I" ? "I" : "U",
                                wStockAdjustmentDtlRid = item.RowID,
                                wItemRid = item.wItemRid,
                                wItemName = item.wItemName,
                                wCategoryRid = item.wCategoryRid.GetValueOrDefault(),
                                wCategoryName = item.wCategoryName,
                                wPurchaseRid = item.wPurchaseRid.GetValueOrDefault(0),
                                wLotNo = item.wLotNo,
                                wBatchNo = item.wBatchNo,
                                wUnitCostHKD = item.wUnitCostHKD,
                                //wUnitCostHKD = this.StockInventoryLst.FirstOrDefault(x => x.wPurchaseRid == item.wPurchaseRid && x.wItemRid == item.wItemRid)?.wUnitCost ?? 0,
                                wOrgQty = item.wItemQty > 0 ? 0 : -1 * item.wItemQty, //調整數量，只此值為了update wConfirmQty
                                wConfirmQty = item.wItemQty,
                                wQty = item.wItemQty,
                                wCrtDt = DateTime.Now,
                                wUpdDt = DateTime.Now,
                                wStatus = 'A'
                            };

                            // 庫存剩餘數量
                            _result.wOrgQty = StockInventoryLst.Where(x => x.wItemRid == item.wItemRid).Select(x => x.wQty - x.wOnHoldQty).FirstOrDefault();

                            StockAdjustmentItemLst.Add(_result);
                        }
                    }
                }
            }

            if (this.__stockAdjustmentStatus == "COMPLETE" || this.__stockAdjustmentStatus == "CANCEL") {
                IsEnable_Details = false;
                Set_CommandEnable(CommandLst.SaveCommand, false);
                Set_CommandEnable(CommandLst.DelCommand, false);
            }

            IsInitState = false;
            this.IsBusy = false;
            base.Preload();
        }

        public override bool Before_SaveCommand() {
            if (StockAdjustmentItemLst.Count > 0 && StockAdjustmentItemLst.Count(item => item.wConfirmQty == 0) > 0) {
                ShowMessage(DialogType.Caution, Lang.msg_QuantityCanNotBeZero);
                return false;
            } else {
                return base.Before_SaveCommand();
            }
        }

        public override void Run_SaveCommand() {
            ParamIn.bData = this.SaveResult();
            Run_CloseCommand();
        }
        #endregion

        #region Load DropDown
        private async Task LoadDropDownData(long pWarehouseRid) {
            try {
                GetItemLstResult[] _itemLst = null;
                ObservableCollection<Option> _itemCategoryLst = null;
                GetStockInventoryLstResult[] _stockInventoryLst = null;

                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                        () => _itemLst = this.LoadItem(),
                        () => _itemCategoryLst = this.LoadItemCategory(),
                        () => _stockInventoryLst = this.LoadStockInventory(pWarehouseRid));
                });

                ItemLst = _itemLst;
                ItemCategoryLst = _itemCategoryLst;
                StockInventoryLst = _stockInventoryLst;
                StockInventoryLst.Foreach(item => item.wItemName = ItemLst?.FirstOrDefault(x => x.RowID == item.wItemRid)?.wCName);
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.typeSTOCKADJUSTMENTITEMDTL_Core, ParamIn.bActionType.ToString(), e.Message));
            }
        }

        private GetItemLstResult[] LoadItem() {
            var _rt = new GetItemLstRt() {
                pCategoryRid = 0,
                pIsSerialItem = ' ',
                pStatus = 'A',
                pBarcode = string.Empty,
                pName = string.Empty,
                pPageNum = 1,
                pPageSize = int.MaxValue,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = __repository.GetItemLst(_rt);

            return _rp?.wLst;
        }

        private ObservableCollection<Option> LoadItemCategory() {
            var _rt = new GetItemCategoryLstRt() {
                pName = string.Empty,
                pStatus = 'A',
                pPageNum = 1,
                pPageSize = int.MaxValue,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = __repository.GetItemCategoryLst(_rt);
            var _lst = new ObservableCollection<Option>();
            _lst.AddRange(_rp?.wLst?.Select(item => new Option { Title = (LoginInfo.wUsrSysLang == "zh-TW" ? item.wCName : item.wEName), Key = item.RowID.ToString() }));

            return _lst;
        }

        private GetStockInventoryLstResult[] LoadStockInventory(long pWarehouseRid) {
            var _rt = new GetStockInventoryLstRt() {
                pWarehouseRid = pWarehouseRid,
                pItemRid = 0,
                pCategoryRid = 0,
                pAgentCodeIn = string.Empty,
                pLotNo = string.Empty,
                pStatus = 'A',
                pPageNum = 1,
                pPageSize = int.MaxValue,
                pLang = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = pWarehouseRid <= 0 ? null : __repository.GetStockInventoryLst(_rt);

            return _rp?.wLst;
        }
        #endregion

        #region 編碼搜尋
        private async void SearchBarcode(string pSearchBarcode) {
            try {
                this.IsBusy = true;

                if (!string.IsNullOrWhiteSpace(pSearchBarcode)) {
                    var _rp = await Task.Run(() => this.GetItemByBarcode(pSearchBarcode));
                    if (_rp?.msg == "OK") {
                        this.SerialLotNoLst.Clear();
                        this.SerialLotNoResult = _rp.wLst;

                        var _lst = _rp.wLst?.Where(item => this.StockInventoryLst?.Count(x => x.wPurchaseRid == item.wPurchaseRid) > 0)
                                            .Where(item => !string.IsNullOrWhiteSpace(item.wLotNo))
                                            .GroupBy(item => new { item.wPurchaseRid, item.wLotNo, item.wBatchNo })
                                            .Select(result => new Option { Title = result.Key.wLotNo + "/" + result.Key.wBatchNo, Key = result.Key.wPurchaseRid.ToString(), wDescr = $"pSearchBarcode={pSearchBarcode}" }).ToArray();
                        if (_lst?.Length > 0) {
                            this.SerialLotNoLst.AddRange(_lst);
                            this.SelectedSearchSerialLotNoIndex = 0;
                        } else {
                            ShowMessage(DialogType.Information, Lang.txtSearchByBarcode + " - " + Lang.global_msgInfoNotFound);
                        }
                    } else {
                        if (_rp != null)
                            ShowMessage(DialogType.Error, Lang.global_msgError + _rp.msg);
                    }
                } else {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.txtSearchByBarcode));
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            } finally {
                this.IsBusy = false;
            }
        }

        private GetItemByKeyRp GetItemByBarcode(string pSearchBarcode) {
            var _rt = new GetItemByKeyRt() {
                pBarcode = pSearchBarcode,
                bIp = LoginInfo.wCurrentIp
            };

            return string.IsNullOrWhiteSpace(pSearchBarcode) ? null : __repository.GetItemByKey(_rt);
        }

        private async void SearchSerialNo(string pSearchSerialNo) {
            try {
                this.IsBusy = true;

                if (!string.IsNullOrWhiteSpace(pSearchSerialNo)) {
                    var _rp = await Task.Run(() => this.GetItemBySerialNo(pSearchSerialNo));
                    if (_rp?.msg == "OK") {
                        this.SerialLotNoLst.Clear();
                        this.SerialLotNoResult = _rp.wLst;

                        var _lst = _rp.wLst?.Where(item => this.StockInventoryLst?.Count(x => x.wPurchaseRid == item.wPurchaseRid) > 0)
                                            .Where(item => !string.IsNullOrWhiteSpace(item.wLotNo))
                                            .GroupBy(item => new { item.wPurchaseRid, item.wLotNo, item.wBatchNo })
                                            .Select(item => new Option { Title = item.Key.wLotNo + "/" + item.Key.wBatchNo, Key = item.Key.wPurchaseRid.ToString(), wDescr = $"pSearchSerialNo={pSearchSerialNo}" }).ToArray();
                        if (_lst?.Length > 0) {
                            this.SerialLotNoLst.AddRange(_lst);
                            this.SelectedSearchSerialLotNoIndex = 0;
                        } else {
                            ShowMessage(DialogType.Information, Lang.txtSearchBySerialNo + " - " + Lang.global_msgInfoNotFound);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + _rp.msg);
                    }
                } else {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.txtSearchBySerialNo));
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            } finally {
                this.IsBusy = false;
            }
        }

        private GetItemByKeyRp GetItemBySerialNo(string pSearchSerialNo) {
            var _rt = new GetItemByKeyRt() {
                pSerialNum = pSearchSerialNo,
                bIp = LoginInfo.wCurrentIp
            };

            return string.IsNullOrWhiteSpace(pSearchSerialNo) ? null : __repository.GetItemByKey(_rt);
        }

        private void AddStockAdjustItemBySerial(Option pPurchase) {
            if (pPurchase != null) {
                var _list = this.SerialLotNoResult?.Where(item => item.wPurchaseRid == pPurchase.Key.TryParse<long>() && ($"pSearchBarcode={item.wBarcode}" == pPurchase.wDescr || $"pSearchSerialNo={item.wSerialNo}" == pPurchase.wDescr)).ToArray();

                var _lst = this.StockInventoryLst?.Where(item => _list?.Count(x => x.wPurchaseRid == item.wPurchaseRid && x.wCategoryRid == item.wCategoryRid && x.RowID == item.wItemRid) > 0);

                if (_lst != null) {
                    foreach (var item in _lst) {
                        // 同一批次採購的產品，只能添加一條調整記錄
                        if (StockAdjustmentItemLst.Count(x => x.wPurchaseRid == item.wPurchaseRid && x.wCategoryRid == item.wCategoryRid && x.wItemRid == item.wItemRid) == 0) {
                            StockAdjustmentItemLst.Add(new GetStockAdjustmentItemLstResult {
                                wIsEnableConfirmQty = true,
                                RecordState = "I",
                                wStockAdjustmentDtlRid = 0,
                                wItemRid = item.wItemRid,
                                wItemName = item.wItemName,
                                wCategoryRid = item.wCategoryRid.GetValueOrDefault(),
                                wCategoryName = item.wCategoryName,
                                wPurchaseRid = item.wPurchaseRid,
                                wLotNo = item.wLotNo,
                                wBatchNo = item.wBatchNo,
                                wUnitCostHKD = item.wUnitCost,
                                wConfirmQty = 0,
                                wQty = 0,
                                wOrgQty = StockInventoryLst.Where(x => x.wPurchaseRid == item.wPurchaseRid && x.wCategoryRid == item.wCategoryRid && x.wItemRid == item.wItemRid).Select(x => x.wQty - x.wOnHoldQty).FirstOrDefault(),
                                wCrtDt = DateTime.Now,
                                wUpdDt = DateTime.Now,
                                wStatus = 'A'
                            });
                        }
                    }
                }
            }
        }
        #endregion

        #region 產品搜尋
        private ObservableCollection<Option> GetLotNoByItemRid(long pItemRid) {
            var _lst = new ObservableCollection<Option>();
            _lst.AddRange(StockInventoryLst?.Where(item => item.wItemRid == pItemRid).Select(result => new Option { Title = result.wLotNo + "/" + result.wBatchNo, Key = result.wPurchaseRid.ToString() }));

            return _lst;
        }

        private void AddStockAdjustItemByItem(Option pPurchase) {
            if (pPurchase != null) {
                var _lst = this.StockInventoryLst?.Where(x => $"{x.wPurchaseRid}" == pPurchase.Key && $"{x.wItemRid}" == this.SelectedItemRid);

                if (_lst != null) {
                    foreach (var item in _lst) {
                        // 同一批次採購的產品，只能添加一條調整記錄
                        if (StockAdjustmentItemLst.Count(x => x.wPurchaseRid == item.wPurchaseRid && x.wCategoryRid == item.wCategoryRid && x.wItemRid == item.wItemRid) == 0) {
                            StockAdjustmentItemLst.Add(new GetStockAdjustmentItemLstResult {
                                wIsEnableConfirmQty = true,
                                RecordState = "I",
                                wStockAdjustmentDtlRid = 0,
                                wItemRid = item.wItemRid,
                                wItemName = item.wItemName,
                                wCategoryRid = item.wCategoryRid.GetValueOrDefault(),
                                wCategoryName = item.wCategoryName,
                                wPurchaseRid = item.wPurchaseRid,
                                wLotNo = item.wLotNo,
                                wBatchNo = item.wBatchNo,
                                wUnitCostHKD = item.wUnitCost,
                                wConfirmQty = 0,
                                wQty = 0,
                                wOrgQty = StockInventoryLst.Where(x => x.wPurchaseRid == item.wPurchaseRid && x.wCategoryRid == item.wCategoryRid && x.wItemRid == item.wItemRid).Select(x => x.wQty - x.wOnHoldQty).FirstOrDefault(),
                                wCrtDt = DateTime.Now,
                                wUpdDt = DateTime.Now,
                                wStatus = 'A'
                            });
                        }
                    }
                }
            }
        }
        #endregion

        #region 批次搜尋
        private void SearchLotNo(Option pLotNo) {
            var _purchaseRid = this.LotNoProvider?.FirstOrDefault(item => item.Title == pLotNo?.Title)?.Key;
            var _lst = this.GetStockInventoryLst(_purchaseRid.TryParse<long>());

            this.IsSelectedAllItem = false;
            this.LotNoItemLst.Clear();
            this.LotNoItemLst.AddRange(_lst?.Foreach(item => item.wIsSelected = false));
        }

        private GetStockInventoryLstResult[] GetStockInventoryLst(long pPurchaseRid) {
            return this.StockInventoryLst?.Where(item => item.wPurchaseRid == pPurchaseRid).ToArray();
        }

        private void AddStockAdjustItemByLotNo() {
            var _lst = this.LotNoItemLst?.Where(item => item.wIsSelected).Where(item => StockAdjustmentItemLst.FirstOrDefault(x => x.wPurchaseRid == item.wPurchaseRid && x.wCategoryRid == item.wCategoryRid && x.wItemRid == item.wItemRid) == null).ToArray();

            if (_lst != null) {
                foreach (var item in _lst) {
                    // 同一批次採購的產品，只能添加一條調整記錄
                    if (StockAdjustmentItemLst.Count(x => x.wPurchaseRid == item.wPurchaseRid && x.wCategoryRid == item.wCategoryRid && x.wItemRid == item.wItemRid) == 0) {
                        StockAdjustmentItemLst.Add(new GetStockAdjustmentItemLstResult {
                            wIsEnableConfirmQty = true,
                            RecordState = "I",
                            wStockAdjustmentDtlRid = 0,
                            wItemRid = item.wItemRid,
                            wItemName = item.wItemName,
                            wCategoryRid = item.wCategoryRid.GetValueOrDefault(),
                            wCategoryName = item.wCategoryName,
                            wPurchaseRid = item.wPurchaseRid,
                            wLotNo = item.wLotNo,
                            wBatchNo = item.wBatchNo,
                            wUnitCostHKD = item.wUnitCost,
                            wConfirmQty = 0,
                            wQty = 0,
                            wOrgQty = StockInventoryLst.Where(x => x.wPurchaseRid == item.wPurchaseRid && x.wCategoryRid == item.wCategoryRid && x.wItemRid == item.wItemRid).Select(x => x.wQty - x.wOnHoldQty).FirstOrDefault(),
                            wCrtDt = DateTime.Now,
                            wUpdDt = DateTime.Now,
                            wStatus = 'A'
                        });
                    }
                }
            }
        }
        #endregion

        #region Save Result
        private GetStockAdjustmentDtlLstResult[] SaveResult() {
            return this.StockAdjustmentItemLst.Select(item => new GetStockAdjustmentDtlLstResult {
                RowID = item.wStockAdjustmentDtlRid,
                wStockAdjustmentItemRid = item.RowID,
                wPurchaseRid = item.wPurchaseRid,
                wAdjustGroup = this.__adjustGroup,
                RecordState = item.RecordState,
                wStockAdjustmentRid = this.__stockAdjustmentRid,
                wItemRid = item.wItemRid,
                wItemName = item.wItemName,
                wItemQty = item.wConfirmQty,
                wUnitCostHKD = item.wUnitCostHKD,
                wTotalCostHKD = item.wConfirmQty * item.wUnitCostHKD.GetValueOrDefault(0),
                wStatus = item.wStatus == 'T' ? 'T' : 'A',
                wLotNo = item.wLotNo,
                wBatchNo = item.wBatchNo,
                wCategoryRid = item.wCategoryRid,
                wCategoryName = item.wCategoryName,
                wCrtBy = item.wCrtBy,
                wUpdBy = item.wUpdBy,
                wCrtDt = item.wCrtDt,
                wUpdDt = item.wUpdDt,
                wCrtByName = item.wCrtByName,
                wUpdByName = item.wUpdByName
            }).ToArray();
        }
        #endregion
    }
}
