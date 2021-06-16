using CRM.Inventory.InventoryService;
using CRM.Inventory.Service;
using CRM.Inventory.View;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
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
    public class StockAdjustmentLstViewModel : ViewModelBase {
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucPagerVM != null) {
                __ucPagerVM.PropertyChanged -= UcPagerVM_PropertyChanged;
                __ucPagerVM.Cleanup();
            }

            SearchPanelVM.Cleanup();

            base.Cleanup();

            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<StockAdjustmentLstViewModel>(TypeKey);
            /**************************************************************/
        }

        #region PRIVATE VARIABLES
        private IInventoryRepository __repository;

        private string __statusKey = "A";
        private string __warehouseKey = string.Empty;
        private string __adjustmentStatusKey = string.Empty;
        private string __agentCodeKey = string.Empty;
        private string __departmentKey = LoginInfo.wDept;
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
                    __ucPagerVM = new UcPagerViewModel { PageNum = 1, PageSize = 100 };
                    __ucPagerVM.PropertyChanged += UcPagerVM_PropertyChanged;
                }

                return __ucPagerVM;
            }
        }

        private ObservableCollection<GetStockAdjustmentLstResult> __stockAdjustmentLst;
        public ObservableCollection<GetStockAdjustmentLstResult> StockAdjustmentLst {
            get { return __stockAdjustmentLst; }
            set { Set(() => StockAdjustmentLst, ref __stockAdjustmentLst, value); }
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

        private ObservableCollection<Option> __warehouseLst;
        public ObservableCollection<Option> WarehouseLst {
            get { return __warehouseLst; }
            set { Set(() => WarehouseLst, ref __warehouseLst, value); }
        }

        private ObservableCollection<Option> __adjustmentStatusLst;
        public ObservableCollection<Option> AdjustmentStatusLst {
            get { return __adjustmentStatusLst; }
            set { Set(() => AdjustmentStatusLst, ref __adjustmentStatusLst, value); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return __statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }
        #endregion

        #region ICOMMAND
        private ICommand __editStockAdjustmentCommand;
        public ICommand EditStockAdjustmentCommand {
            get { return __editStockAdjustmentCommand ?? (__editStockAdjustmentCommand = new RelayCommand<GetStockAdjustmentLstResult>(EditStockAdjustment)); }
        }

        private ICommand __deleteStockAdjustmentCommand;
        public ICommand DeleteStockAdjustmentCommand {
            get { return __deleteStockAdjustmentCommand ?? (__deleteStockAdjustmentCommand = new RelayCommand<GetStockAdjustmentLstResult>(DeleteStockAdjustment)); }
        }
        #endregion

        #region CONSTRUCTOR
        public StockAdjustmentLstViewModel(IInventoryRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.STOCKADJUSTMENTLST;
            ModuleTitle = "STOCKADJUSTMENTLST";
            TitleName = Lang.txtStockAdjustmentLst;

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
            this.SearchPanelVM.UcList4VM.SelectedValue = LoginInfo.wDept;
            this.SearchPanelVM.ShowShortSearchPanel();

            this.IsBusy = false;

            Run_Base_Command(CommandLst.SearchCommand);
        }

        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.STOCKADJUSTMENTLST };
            CreatePopup(typeof(StockAdjustmentDtlView), string.Empty, _param, true, ActionType.INSERT);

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
                    ExportToExcel.ExportFromListView<GetStockAdjustmentLstResult>(pListView as ListView, list);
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

                var _filterLst = new Dictionary<string, string>() {
                    { "pAdjustFromDt",  SearchPanelVM.UcDateTimePeriodVM?.wFmDateTime?.ToString("yyyy-MM-dd")},
                    { "pAdjustToDt", SearchPanelVM.UcDateTimePeriodVM?.wToDateTime?.ToString("yyyy-MM-dd") },
                    { "pAdjustmentStatus", __adjustmentStatusKey },
                    { "pAgentCodeIn",  __agentCodeKey},
                    { "pDepartmentCode", __departmentKey},
                    { "pWarehouseRid", __warehouseRidXMLKeys?.Count > 0 ? string.Join(",", __warehouseRidXMLKeys.Select(item => item.SelectionItem)) : null},
                    { "pStatus", __statusKey }
                };

                var _rt = new GetStockAdjustmentReportRt() {
                    pXMLFilter = $"<Filter {string.Join(" ", _filterLst.Where(x => !string.IsNullOrWhiteSpace(x.Value)).Select(x => $"{x.Key}=\"{x.Value}\""))}/>",
                    pLangCd = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };

                var _rp = await Task.Run(() => __repository.GetStockAdjustmentReport(_rt));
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
                this.ShowMessage(DialogType.Error, e.Message);
            } finally {
                this.IsBusy = false;
            }
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteStockAdjustment(pParam.bData as GetStockAdjustmentLstResult);
        }
        #endregion

        #region PROPERTY CHANGED EVENTS
        private async void UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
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
                ObservableCollection<Option> _departmentlst = null;
                ObservableCollection<Option> _warehouseLst = null;
                ObservableCollection<Option> _adjustmentStatusLst = null;
                ObservableCollection<Option> _statusLst = null;

                await Task.Run(() => {
                    Parallel.Invoke(
                        () => Thread.Sleep(500),
                        () => _departmentlst = this.LoadDepartment(),
                        () => _warehouseLst = this.LoadWarehouse(),
                        () => _statusLst = this.LoadStatus(),
                        () => _adjustmentStatusLst = this.LoadAdjustmentStatus());
                });

                DepartmentLst = _departmentlst;
                AllWarehouseLst = _warehouseLst;
                AdjustmentStatusLst = _adjustmentStatusLst;
                StatusLst = _statusLst;

                this.SearchPanelVM = this.SetSearchPanelVM();
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.txtStockAdjustmentLst + e.Message);
            }
        }

        private ObservableCollection<Option> LoadDepartment() {
            var _lst = new ObservableCollection<Option> { new Option { Title = Lang.txtAll, Key = string.Empty } };
            _lst.AddRange(RollsMary.Share.Global.OptionLst.DepartmentLst.OptionsForRealDept?.Select(item => new Option { Title = item.Title, Key = item.Key }));

            return _lst;
        }

        private ObservableCollection<Option> LoadWarehouse() {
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

            var _lst = new ObservableCollection<Option>();
            if (_rp?.wLst?.Length > 0) {
                _lst.AddRange(_rp.wLst.Select(item => new Option { wDescr = item.wDepartmentCode, Title = LoginInfo.wUsrSysLang.ToLower() == "en-gb" ? item.wEName : item.wCName, Key = item.RowID.ToString() }));
            }

            return _lst;
        }

        private ObservableCollection<Option> LoadAdjustmentStatus() {
            var _lst = new ObservableCollection<Option> { new Option { Title = Lang.txtAll, Key = string.Empty } };

            var _rt = new GetProcessLstRt() {
                pScopeType = "STATE",
                pProcessType = "INVENTORY_ADJUSTMENT",
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = __repository.GetProcessLst(_rt);
            if (_rp?.wLst?.Length > 0) {
                foreach (var result in _rp.wLst.GroupBy(x => x.wCurrectStepValue).Select(x => new { wCurrectStepValue = x.Key })) {
                    _lst.Add(new Option { Title = SysInfo.mCRMDBLookup.FirstOrDefault(x => x.wType.Equals("INVENTORY_ADJUSTMENT") && x.wCode.Equals(result.wCurrectStepValue))?.wTitle, Key = result.wCurrectStepValue });
                }
            }

            return _lst;
        }

        private ObservableCollection<Option> LoadStatus() {
            var _lst = new ObservableCollection<Option> { new Option { Title = Lang.txtAll, Key = string.Empty } };
            _lst.AddRange(SysInfo.mCRMDBLookup.Where(item => item.wType == "COMMON_STATUS").Select(item => new Option { Title = item.wTitle, Key = item.wCode.ToString() }));

            return _lst;
        }

        private async Task LoadData() {
            try {
                var _rp = await Task.Run(() => this.LoadData(UcPagerVM.PageNum, UcPagerVM.PageSize));
                var list = this.LoadDataCallback(_rp);
                if (list?.Length > 0) {
                    list.Foreach(item => item.wIsDeleteEnabled = item.wStatus == 'A' && item.wAdjustmentStatus != "COMPLETE" && WarehouseLst?.Any(x => x.Key == item.wWarehouseRid.ToString()) == true);

                    StockAdjustmentLst = new ObservableCollection<GetStockAdjustmentLstResult>(list);
                    UcPagerVM.RecordCount = list.First().wRecordCount ?? 0;

                    SearchPanelVM.ShowShortSearchPanel();
                } else {
                    StockAdjustmentLst?.Clear();
                    UcPagerVM.RecordCount = 0;
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private GetStockAdjustmentLstRp LoadData(int pPageNum, int pPageSize) {
            var _rt = new GetStockAdjustmentLstRt() {
                pWarehouseRid = __warehouseKey.TryParse<long>(),
                pAdjustFromDt = SearchPanelVM.UcDateTimePeriodVM?.wFmDateTime,
                pAdjustToDt = SearchPanelVM.UcDateTimePeriodVM?.wToDateTime,
                pAdjustmentStatus = __adjustmentStatusKey.IsNull(string.Empty),
                pAgentCodeIn = __agentCodeKey,
                pDepartmentCode = __departmentKey.IsNull(string.Empty),
                pWarehouseRidXML = __warehouseRidXMLKeys?.ToArray(),
                pStatus = __statusKey.IsNull(" ")[0],
                pPageNum = pPageNum,
                pPageSize = pPageSize,
                pLang = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return __repository.GetStockAdjustmentLst(_rt);
        }

        private GetStockAdjustmentLstResult[] LoadDataCallback(GetStockAdjustmentLstRp _rp) {
            GetStockAdjustmentLstResult[] list = null;
            if (_rp?.msg == "OK") {
                if (_rp.wLst?.Length > 0) {
                    _rp.wLst.Foreach(item => item.wAdjustmentStatusName = AdjustmentStatusLst?.FirstOrDefault(x => x.Key == item.wAdjustmentStatus)?.Title ?? string.Empty);

                    list = _rp.wLst;
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } else {
                if (_rp != null)
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }

            return list;
        }
        #endregion

        #region PRIVATE FUNCTIONS
        private async void EditStockAdjustment(GetStockAdjustmentLstResult result) {
            ModelBase _param = new ModelBase() {
                bRowID = result.RowID,
                bData = result,
                bActionType = ActionType.UPDATE,
                bFunctionCd = ViewModelCode.STOCKADJUSTMENTLST
            };
            CreatePopup(typeof(StockAdjustmentDtlView), string.Empty, _param, true, ActionType.UPDATE);

            this.IsBusy = true;
            await this.LoadData();
            this.IsBusy = false;
        }

        private void DeleteStockAdjustment(GetStockAdjustmentLstResult result) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = result });
            }
        }

        private async void OnDeleteStockAdjustment(GetStockAdjustmentLstResult result) {
            if (result?.RowID > 0) {
                try {
                    // Check經手人，如果沒有，提示經手人錯誤
                    long _wUpdBy = base.UpdateUserRid.GetValueOrDefault(0);
                    if (_wUpdBy <= 0) {
                        throw new ArgumentException(Lang.global_msgMissActionCode);
                    } else {
                        IsBusy = true;

                        var _result = new GetStockAdjustmentResult {
                            RowID = result.RowID,
                            wAdjustDt = result.wAdjustDt,
                            wAdjustmentStatus = result.wAdjustmentStatus,
                            wApprovalByRid = result.wApprovalByRid,
                            wWarehouseRid = result.wWarehouseRid,
                            wRemarks = result.wRemarks,
                            wUpdDt = result.wUpdDt,
                            wStatus = result.wStatus,
                            wCrtBy = result.wCrtBy,
                            wCrtDt = result.wCrtDt,
                            wUpdBy = _wUpdBy,
                            RecordState = "D"
                        };

                        var _rt = new SetStockAdjustmentRt {
                            pLst = new[] { _result },
                            bMainCompNo = LoginInfo.wCompMainNo,
                            bIp = LoginInfo.wCurrentIp
                        };

                        var _rp = await Task.Run(() => __repository.SetStockAdjustment(_rt));
                        if (_rp.msg != "OK") {
                            ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Stock Adjustment Delete", ParamIn.bActionType.ToString(), _rp.msg));
                        } else {
                            await this.LoadData();

                            ShowMessage(DialogType.Information, Lang.Msg_DelSuccess);
                        }
                    }
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Stock Adjustment - Delete", e.Message));
                } finally {
                    this.IsBusy = false;
                }
            }
        }

        private void GetFilterResult(bool pIsInit) {
            __statusKey = "A";
            __warehouseKey = string.Empty;
            __adjustmentStatusKey = string.Empty;
            __agentCodeKey = string.Empty;
            __departmentKey = string.Empty;
            __warehouseRidXMLKeys = new List<MultipleSelection<long>>();

            if (!pIsInit) {
                // __warehouseKey = __spvm.UcList1VM.Key;
                __statusKey = SearchPanelVM.UcList3VM.Key;
                __adjustmentStatusKey = SearchPanelVM.UcList2VM.Key;
                __agentCodeKey = SearchPanelVM.UcAgentCodeVM.wAgentCodeIn.IsNull(string.Empty);
                __departmentKey = SearchPanelVM.UcList4VM.Key;
                SearchPanelVM.UcList5VM.ItemList.Where(item => item.IsSelected && !string.IsNullOrWhiteSpace(item.Key)).Foreach(item => { __warehouseRidXMLKeys.Add(new MultipleSelection<long>() { SelectionItem = long.Parse(item.Key) }); });
            }
        }

        private SearchPanelViewModel SetSearchPanelVM() {
            var _spvm = new SearchPanelViewModel(this.FunctionCd) {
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
                    pControl = SearchControl.DateTimePeriod,
                    pSeq = 3,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pDatePeriod_txtDatePeriod = Lang.wAdjustDt,
                    pDatePeriod_IsShowDateShift = false,
                    pDatePeriod_IsShowTime = false
                });
            _spvm.SearchPanelModel.Add(
                 new SearchPanelModel {
                     pControl = SearchControl.UcList2,
                     pUcList_ItemListName = Lang.wAdjustmentStatus,
                     pVisibility = true,
                     pSeq = 4,
                     pParentPanel = ParentPanel.NormalPanel,
                     pUcList_ItemList = AdjustmentStatusLst?.ToList() ?? new List<Option>(),
                     pUcList_SelectionMode = SelectionMode.Single,
                     pUcList_ShowType = UcListShowType.ComboBox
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
                     pControl = SearchControl.UcList3,
                     pUcList_ItemListName = Lang.wStatus,
                     pVisibility = true,
                     pSeq = 6,
                     pParentPanel = ParentPanel.NormalPanel,
                     pUcList_ItemList = StatusLst?.ToList() ?? new List<Option>(),
                     pUcList_SelectionMode = SelectionMode.Single,
                     pUcList_ShowType = UcListShowType.ComboBox
                 });

            _spvm.UcList3VM.SelectedValue = "A";

            _spvm.UcList4VM.PropertyChanged -= UcList4VM_PropertyChanged;
            _spvm.UcList4VM.PropertyChanged += UcList4VM_PropertyChanged;

            return _spvm;
        }

        private void UcList4VM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            WarehouseLst = new ObservableCollection<Option>();
            WarehouseLst.AddRange(this.AllWarehouseLst?.Where(item => item.wDescr == (sender as UcListViewModel).SelectedValue));

            if (WarehouseLst.Count == 0)
                WarehouseLst.Add(new Option { Title = Lang.All, Key = string.Empty });

            SearchPanelVM.UcList5VM.ItemList = WarehouseLst.OrderBy(item => item.Title).ToList();
            SearchPanelVM.RefreshLayout();
        }
        #endregion
    }
}
