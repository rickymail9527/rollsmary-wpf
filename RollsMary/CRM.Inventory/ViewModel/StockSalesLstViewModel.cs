using CRM.Inventory.InventoryService;
using CRM.Inventory.Service;
using CRM.Inventory.View;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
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
using System.Threading;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;

namespace CRM.Inventory.ViewModel {
    public class StockSalesLstViewModel : ViewModelBase {
        #region CLEANUP
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucPagerVM != null) {
                __ucPagerVM.PropertyChanged -= UcPagerVM_PropertyChanged;
                __ucPagerVM.Cleanup();
            }

            SearchPanelVM.Cleanup();

            base.Cleanup();

            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<StockSalesLstViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region PRIVATE VARIABLES
        private IInventoryRepository __repository;

        private string __statusKey = "A";
        private string __refnoKey = string.Empty;
        private string __agentCodeKey = string.Empty;
        private string __recipientAgentCodeKey = string.Empty;
        private string __salesStatusKey = string.Empty;
        private string __borrowGoodsKey = string.Empty;
        private string __departmentKey = string.Empty;
        private DateTime? __fromDate;
        private DateTime? __toDate;
        private DateTime? __pickupFromDt;
        private DateTime? __pickupToDt;
        private List<MultipleSelection<long>> __warehouseRidXMLKeys;
        #endregion

        #region PROPERTY   
        private SearchPanelViewModel __searchPanelVM;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (__searchPanelVM == null) {
                    __searchPanelVM = new SearchPanelViewModel(this.FunctionCd) {
                        SearchPanelModel = new List<SearchPanelModel>()
                    };
                    __searchPanelVM.ShowShortSearchPanel();
                }

                return __searchPanelVM;
            }
            private set { Set(() => SearchPanelVM, ref __searchPanelVM, value); }
        }

        private UcPagerViewModel __ucPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (__ucPagerVM == null) {
                    __ucPagerVM = new UcPagerViewModel { PageNum = 1 };
                    __ucPagerVM.PropertyChanged += UcPagerVM_PropertyChanged;
                }

                return __ucPagerVM;
            }
        }

        private ObservableCollection<GetStockSalesLstResult> __stockSalesLst;
        public ObservableCollection<GetStockSalesLstResult> StockSalesLst {
            get { return __stockSalesLst; }
            set { Set(() => StockSalesLst, ref __stockSalesLst, value); }
        }

        private ObservableCollection<Option> __departmentLst;
        public ObservableCollection<Option> DepartmentLst {
            get { return __departmentLst; }
            set { Set(() => DepartmentLst, ref __departmentLst, value); }
        }

        private ObservableCollection<Option> __allWarehouseLst;
        public ObservableCollection<Option> AllWarehouseLst {
            get { return __allWarehouseLst; }
            set { Set(() => AllWarehouseLst, ref __allWarehouseLst, value); }
        }

        private ObservableCollection<Option> __WarehouseLst;
        public ObservableCollection<Option> WarehouseLst {
            get { return __WarehouseLst; }
            set { Set(() => WarehouseLst, ref __WarehouseLst, value); }
        }

        private ObservableCollection<Option> __borrowGoodsLst;
        public ObservableCollection<Option> BorrowGoodsLst {
            get { return __borrowGoodsLst; }
            set { Set(() => BorrowGoodsLst, ref __borrowGoodsLst, value); }
        }

        private ObservableCollection<Option> __salesStatusLst;
        public ObservableCollection<Option> SalesStatusLst {
            get { return __salesStatusLst; }
            set { Set(() => SalesStatusLst, ref __salesStatusLst, value); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return __statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }
        #endregion

        #region ICOMMAND
        private ICommand __editStockSalesCommand;
        public ICommand EditStockSalesCommand {
            get { return __editStockSalesCommand ?? (__editStockSalesCommand = new RelayCommand<GetStockSalesLstResult>(EditStockSales)); }
        }

        private ICommand __deleteStockSalesCommand;
        public ICommand DeleteStockSalesCommand {
            get { return __deleteStockSalesCommand ?? (__deleteStockSalesCommand = new RelayCommand<GetStockSalesLstResult>(DeleteStockSales)); }
        }
        #endregion

        #region CONSTRUCTOR
        public StockSalesLstViewModel(IInventoryRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.STOCKSALESLST;
            ModuleTitle = "STOCKSALESLST";
            TitleName = Lang.txtStockSalesLst;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SaveCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);

            this.SearchStr = null;

            this.OnLoaded();
        }

        public async void OnLoaded() {
            this.IsBusy = true;

            await this.LoadSearchPanelData();
            SearchPanelVM.UcList3VM.SelectedValue = "A";
            SearchPanelVM.UcList4VM.SelectedValue = LoginInfo.wDept;

            this.IsBusy = false;

            Run_Base_Command(CommandLst.SearchCommand);
        }

        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.STOCKSALESLST };
            CreatePopup(typeof(StockSalesDtlView), string.Empty, _param, true, ActionType.INSERT);

            Run_Base_Command(CommandLst.SearchCommand);
        }

        public override void Run_ResetCommand() {
            SearchPanelVM.Reset();
            SearchPanelVM.UcList3VM.SelectedValue = "A";
            SearchPanelVM.UcList4VM.SelectedValue = LoginInfo.wDept;

            Run_Base_Command(CommandLst.SearchCommand);
        }

        public override void Run_SearchCommand() {
            SearchStr = SearchPanelVM.GetSearchStr();
            GetFilterResult(false);

            UcPagerVM.PageNum = 1;
        }

        public async override void Real_Run_ListViewExportAllCommand(object pListView) {
            try {
                this.IsBusy = true;

                var _rp = await Task.Run(() => this.LoadData(1, int.MaxValue));
                var list = this.LoadDataCallback(_rp);
                if (list?.Length > 0)
                    ExportToExcel.ExportFromListView<GetStockSalesLstResult>(pListView as ListView, list);
            } catch (Exception e) {
                ShowMessage(DialogType.Error, e.Message);
            } finally {
                this.IsBusy = false;
            }
        }

        public async override void Run_ExportCommand() {
            try {
                this.IsBusy = true;

                this.GetFilterResult(false);

                var _datetimeFormat = "yyyy-MM-dd HH:mm:ss";
                var _filterLst = new Dictionary<string, string> {
                    { "pRefNo", __refnoKey },
                    { "pAgentCodeIn", __agentCodeKey },
                    { "pDepartmentCode", __departmentKey },
                    { "pSalesFromDt", __fromDate?.ToString(_datetimeFormat) },
                    { "pSalesToDt", __toDate?.ToString(_datetimeFormat) },
                    { "pPickupFromDt", __pickupFromDt?.ToString(_datetimeFormat) },
                    { "pPickupToDt", __pickupToDt?.ToString(_datetimeFormat) },
                    { "pSalesStatus", __salesStatusKey },
                    { "pIsBorrowGoods", __borrowGoodsKey },
                    { "pStatus", __statusKey },
                    { "pWarehouseRid", __warehouseRidXMLKeys?.Count > 0 ? string.Join(",", __warehouseRidXMLKeys.Select(item => item.SelectionItem)) : null }
                };

                var _rt = new GetStockSalesReportRt() {
                    pXMLFilter = $"<Filter {string.Join(" ", _filterLst.Select(x => $"{x.Key}=\"{x.Value}\""))}/>",
                    bPageNum = 1,
                    bPageSize = int.MaxValue,
                    bLangCd = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };

                var _rp = await Task.Run(() => __repository.GetStockSalesReport(_rt));
                if (_rp?.msg == "OK") {
                    if (_rp.wData?.Length > 0) {
                        Open_Files(_rp.wData, this.FunctionCd, ExportFileType.EXCEL, 0);
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    if (_rp != null)
                        ShowMessage(DialogType.Error, _rp.msg);
                }
            } catch (Exception e) {
                this.ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            } finally {
                this.IsBusy = false;
            }
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteStockSales(pParam.bData as GetStockSalesLstResult);
        }
        #endregion

        #region PROPERTY CHANGED EVENTS
        private async void UcPagerVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    // 翻頁時，如果搜索條件有改變，必須要輸入行動碼才能Load數據
                    if (SearchStr != SearchPanelVM.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        this.IsBusy = true;
                        await this.LoadData();
                        this.IsBusy = false;
                    }
                    break;
            }
        }
        #endregion

        #region ASYNC CALLS
        private async Task LoadSearchPanelData() {
            try {
                ObservableCollection<Option> _departmentLst = null;
                ObservableCollection<Option> _warehouseLst = null;
                ObservableCollection<Option> _borrowGoodsLst = null;
                ObservableCollection<Option> _salesStatusLst = null;
                ObservableCollection<Option> _statusLst = null;

                await Task.Run(() => {
                    Parallel.Invoke(
                        () => Thread.Sleep(500),
                        () => _departmentLst = this.LoadDepartment(),
                        () => _warehouseLst = this.LoadWarehouse(),
                        () => _borrowGoodsLst = this.LoadBorrowGoods(),
                        () => _salesStatusLst = this.LoadSalesStatus(),
                        () => _statusLst = this.LoadStatus());
                });


                DepartmentLst = _departmentLst;
                AllWarehouseLst = _warehouseLst;
                BorrowGoodsLst = _borrowGoodsLst;
                SalesStatusLst = _salesStatusLst;
                StatusLst = _statusLst;

                this.SearchPanelVM = GetSearchPanelVM();
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private ObservableCollection<Option> LoadDepartment() {
            var _lst = new ObservableCollection<Option> { new Option { Title = Lang.txtAll, Key = string.Empty } };
            _lst.AddRange(RollsMary.Share.Global.OptionLst.DepartmentLst.OptionsForRealDept?.Select(item => new Option { Title = item.Title, Key = item.Key }));

            return _lst;
        }

        private ObservableCollection<Option> LoadWarehouse(string pDeptCd = "") {
            var _lst = new ObservableCollection<Option> { new Option { Title = Lang.All, Key = string.Empty, wDescr = string.Empty } };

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
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = __repository.GetWarehouseLst(_rt);

            _lst.AddRange(_rp?.wLst?.Select(item => new Option { Title = LoginInfo.wUsrSysLang.ToLower() == "en-gb" ? item.wEName : item.wCName, Key = item.RowID.ToString(), wDescr = item.wDepartmentCode }));

            return _lst;
        }

        private ObservableCollection<Option> LoadBorrowGoods() {
            return new ObservableCollection<Option> {
                new Option { Title = Lang.txtAll, Key = "" },
                new Option { Title = Lang.txtStatusYes, Key = "Y" },
                new Option { Title = Lang.txtFalse, Key = "N" }
            };
        }

        private ObservableCollection<Option> LoadSalesStatus() {
            var _lst = new ObservableCollection<Option> { new Option { Title = Lang.txtAll, Key = string.Empty } };

            var _rt = new GetProcessLstRt() {
                pScopeType = "STATE",
                pProcessType = "INVENTORY_SALES",
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = __repository.GetProcessLst(_rt);
            if (_rp?.wLst?.Length > 0) {
                foreach (var item in _rp.wLst.GroupBy(item => item.wCurrectStepValue).Select(item => new { wCurrectStepValue = item.Key })) {
                    _lst.Add(new Option { Title = SysInfo.mCRMDBLookup.FirstOrDefault(x => x.wType == "INVENTORY_SALES" && x.wCode == item.wCurrectStepValue)?.wTitle, Key = item.wCurrectStepValue });
                }
            }

            return _lst;
        }

        private ObservableCollection<Option> LoadStatus() {
            var _lst = new ObservableCollection<Option> { new Option { Title = Lang.txtAll, Key = string.Empty } };
            _lst.AddRange(SysInfo.mCRMDBLookup?.Where(item => item.wType == "COMMON_STATUS").Select(item => new Option { Title = item.wTitle, Key = item.wCode }));

            return _lst;

        }

        private async Task LoadData() {
            try {
                var _rp = await Task.Run(() => this.LoadData(UcPagerVM.PageNum, UcPagerVM.PageSize));
                var list = this.LoadDataCallback(_rp);
                if (list?.Length > 0) {
                    list.Foreach(item => item.wIsAllowDel = item.wStatus == 'A' && item.wSalesStatus == "OPEN" && AllWarehouseLst.Any(x => x.Key == item.wOutWarehouseRid.ToString()));

                    StockSalesLst = new ObservableCollection<GetStockSalesLstResult>(list);
                    UcPagerVM.RecordCount = list.First().wRecordCount ?? 0;

                    SearchPanelVM.ShowShortSearchPanel();
                } else {
                    StockSalesLst?.Clear();
                    UcPagerVM.RecordCount = 0;
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private GetStockSalesLstRp LoadData(int pPageNum, int pPageSize) {
            var _rt = new GetStockSalesLstRt() {
                pRefNo = __refnoKey.IsNull(string.Empty),
                pRecipientAgentCodeIn = __recipientAgentCodeKey.IsNull(string.Empty),
                pAgentCodeIn = __agentCodeKey.IsNull(string.Empty),
                pDepartmentCode = __departmentKey.IsNull(string.Empty),
                pWarehouseRidXML = __warehouseRidXMLKeys?.ToArray(),
                pSalesFromDt = __fromDate,
                pSalesToDt = __toDate,
                pPickupFromDt = __pickupFromDt,
                pPickupToDt = __pickupToDt,
                pSalesStatus = __salesStatusKey.IsNull(string.Empty),
                pStatus = __statusKey.IsNull(" ")[0],
                pIsBorrowGoods = __borrowGoodsKey.IsNull(" ")[0],
                pPageNum = pPageNum,
                pPageSize = pPageSize,
                pLang = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return __repository.GetStockSalesLst(_rt);
        }

        private GetStockSalesLstResult[] LoadDataCallback(GetStockSalesLstRp _rp) {
            GetStockSalesLstResult[] _lst = null;

            if (_rp?.msg == "OK") {
                if (_rp.wLst?.Length > 0) {
                    _rp.wLst.Foreach(item => item.wSalesStatusName = SalesStatusLst.FirstOrDefault(x => x.Key == item.wSalesStatus)?.Title ?? string.Empty);

                    _lst = _rp.wLst;
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } else {
                if (_rp != null)
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }

            return _lst;
        }
        #endregion

        #region PRIVATE FUNCTIONS
        private async void EditStockSales(GetStockSalesLstResult result) {
            ModelBase _param = new ModelBase() {
                bRowID = result.RowID,
                bData = result,
                bActionType = ActionType.UPDATE,
                bFunctionCd = ViewModelCode.STOCKSALESLST
            };
            CreatePopup(typeof(StockSalesDtlView), string.Empty, _param, true, ActionType.UPDATE);

            this.IsBusy = true;
            await this.LoadData();
            this.IsBusy = false;
        }

        private void DeleteStockSales(GetStockSalesLstResult result) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = result });
            }
        }

        private async void OnDeleteStockSales(GetStockSalesLstResult result) {
            if (result?.RowID > 0) {
                try {
                    // Check經手人，如果沒有，提示經手人錯誤
                    long _wUpdBy = base.UpdateUserRid.GetValueOrDefault(0);
                    if (_wUpdBy <= 0) {
                        throw new ArgumentException(Lang.global_msgMissActionCode);
                    } else {
                        IsBusy = true;

                        var _result = Utils.CastWithPropertyNames<GetStockSalesResult>(result);
                        _result.wUpdBy = _wUpdBy;
                        _result.wUpdDt = DateTime.Now;
                        _result.RecordState = "D";

                        var _rt = new SetStockSalesRt {
                            pLst = new[] { _result },
                            pCompNo = LoginInfo.wCompNo,
                            bMainCompNo = LoginInfo.wCompMainNo,
                            bIp = LoginInfo.wCurrentIp
                        };

                        var _rp = await Task.Run(() => __repository.SetStockSales(_rt));

                        if (_rp.msg != "OK") {
                            ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Stock Sales - Delete", ParamIn.bActionType.ToString(), _rp.msg));
                        } else {
                            await this.LoadData();

                            ShowMessage(DialogType.Information, Lang.Msg_DelSuccess);
                        }
                    }
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Stock Sales - Delete", e.Message));
                } finally {
                    IsBusy = false;
                }
            }
        }

        private void GetFilterResult(bool pIsInit) {
            __refnoKey = string.Empty;
            __agentCodeKey = string.Empty;
            __recipientAgentCodeKey = string.Empty;
            __fromDate = null;
            __toDate = null;
            __pickupFromDt = null;
            __pickupToDt = null;
            __salesStatusKey = string.Empty;
            __statusKey = "A";
            __borrowGoodsKey = string.Empty;
            __departmentKey = string.Empty;
            __warehouseRidXMLKeys = new List<MultipleSelection<long>>();

            if (!pIsInit) {
                __refnoKey = SearchPanelVM.wText1;
                __recipientAgentCodeKey = SearchPanelVM.UcAgentCodeVM2.wAgentCodeIn.IsNull(string.Empty);
                __agentCodeKey = SearchPanelVM.UcAgentCodeVM.wAgentCodeIn.IsNull(string.Empty);
                __fromDate = SearchPanelVM.UcDateTimePeriodVM?.wFmDate;
                __toDate = SearchPanelVM.UcDateTimePeriodVM?.wToDate;
                __pickupFromDt = SearchPanelVM.UcDateTimePeriod2VM?.wFmDate;
                __pickupToDt = SearchPanelVM.UcDateTimePeriod2VM?.wToDate;
                __salesStatusKey = SearchPanelVM.UcList2VM.Key;
                __statusKey = SearchPanelVM.UcList3VM.Key;
                __borrowGoodsKey = SearchPanelVM.UcList6VM.Key;
                __departmentKey = SearchPanelVM.UcList4VM.Key;
                SearchPanelVM.UcList5VM.ItemList.Where(item => item.IsSelected && !string.IsNullOrWhiteSpace(item.Key)).Foreach(item => { __warehouseRidXMLKeys.Add(new MultipleSelection<long>() { SelectionItem = long.Parse(item.Key) }); });
            }
        }

        public SearchPanelViewModel GetSearchPanelVM() {
            var _spvm = new SearchPanelViewModel(this.FunctionCd) {
                ItemList = new DataList<Option>(),
                SelectedItem = new Option(),
                ItemListConfig = true,
                SearchPanelModel = new List<SearchPanelModel>()
            };

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pControl = SearchControl.UcList4,
                    pUcList_ItemListName = Lang.wDepartment,
                    pVisibility = true,
                    pSeq = 1,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = DepartmentLst?.ToList() ?? new List<Option>(),
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pWarehouseRidXML",
                    pControl = SearchControl.UcList5,
                    pSeq = 2,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = WarehouseLst?.ToList() ?? new List<Option>(),
                    pUcList_ItemListName = Lang.txtWarehouse,
                    pUcList_SelectionMode = SelectionMode.Multiple,
                    pUcList_ShowType = UcListShowType.ListBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pControl = SearchControl.Text1,
                    pSeq = 3,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pText_Text = Lang.wRefNo
                });
            _spvm.SearchPanelModel.Add(
              new SearchPanelModel {
                  pControl = SearchControl.AgentCode2,
                  _pAgentCode_Text = Lang.txtPickupAccount,
                  pSeq = 4,
                  pVisibility = true,
                  pParentPanel = ParentPanel.NormalPanel
              });

            _spvm.SearchPanelModel.Add(
              new SearchPanelModel {
                  pControl = SearchControl.AgentCode,
                  _pAgentCode_Text = Lang.txtOrderAccount,
                  pSeq = 5,
                  pVisibility = true,
                  pParentPanel = ParentPanel.NormalPanel
              });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pControl = SearchControl.DateTimePeriod,
                    pSeq = 6,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pDatePeriod_txtDatePeriod = Lang.wSalesDateTime,
                    pDatePeriod_IsShowDateShift = false,
                    pDatePeriod_IsShowTime = false
                });

            _spvm.SearchPanelModel.Add(
               new SearchPanelModel {
                   pControl = SearchControl.DateTimePeriod2,
                   pSeq = 7,
                   pVisibility = true,
                   pParentPanel = ParentPanel.NormalPanel,
                   pDatePeriod_txtDatePeriod = Lang.txtPickupDt,
                   pDatePeriod_IsShowDateShift = false,
                   pDatePeriod_IsShowTime = false
               });

            _spvm.SearchPanelModel.Add(
                 new SearchPanelModel {
                     pControl = SearchControl.UcList2,
                     pUcList_ItemListName = Lang.wSalesStatus,
                     pVisibility = true,
                     pSeq = 8,
                     pParentPanel = ParentPanel.NormalPanel,
                     pUcList_ItemList = SalesStatusLst?.ToList() ?? new List<Option>(),
                     pUcList_SelectionMode = SelectionMode.Single,
                     pUcList_ShowType = UcListShowType.ComboBox
                 });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pControl = SearchControl.UcList6,
                    pUcList_ItemListName = Lang.txtBorrowGoods,
                    pVisibility = true,
                    pSeq = 9,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = BorrowGoodsLst?.ToList() ?? new List<Option>(),
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                 new SearchPanelModel {
                     pControl = SearchControl.UcList3,
                     pUcList_ItemListName = Lang.wStatus,
                     pVisibility = true,
                     pSeq = 10,
                     pParentPanel = ParentPanel.NormalPanel,
                     pUcList_ItemList = StatusLst?.ToList() ?? new List<Option>(),
                     pUcList_SelectionMode = SelectionMode.Single,
                     pUcList_ShowType = UcListShowType.ComboBox
                 });

            _spvm.UcList4VM.PropertyChanged -= UcList4VM_PropertyChanged;
            _spvm.UcList4VM.PropertyChanged += UcList4VM_PropertyChanged;

            return _spvm;
        }

        private void UcList4VM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            WarehouseLst = new ObservableCollection<Option>();
            WarehouseLst.AddRange(AllWarehouseLst?.Where(item => item.wDescr == (sender as UcListViewModel).SelectedValue));

            if (WarehouseLst.Count == 0)
                WarehouseLst.Add(new Option { Title = Lang.All, Key = string.Empty });

            SearchPanelVM.UcList5VM.ItemList = WarehouseLst.OrderBy(item => item.Title).ToList();
            SearchPanelVM.RefreshLayout();
        }
        #endregion
    }
}
