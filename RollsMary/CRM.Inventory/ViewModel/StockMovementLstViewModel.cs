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
using System.Threading.Tasks;
using System.Windows.Controls;
using System.Windows.Input;

namespace CRM.Inventory.ViewModel {
    class StockMovementLstViewModel : ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__UcPagerVM != null) {
                __UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                __UcPagerVM.Cleanup();
            }
            if (SearchPanelVM != null) {
                SearchPanelVM.UcList5VM.PropertyChanged -= UcList5VM_PropertyChanged;
                SearchPanelVM.UcList7VM.PropertyChanged -= UcList7VM_PropertyChanged;
                SearchPanelVM.Cleanup();
            }
            base.Cleanup();

            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<StockMovementLstViewModel>(TypeKey);
            /**************************************************************/
        }

        #region private properties
        private IInventoryRepository __repository;

        private string __warehouseOutKey = "";
        private string __warehouseInKey = "";
        private DateTime? __OutFromDt;
        private DateTime? __OutToDt;
        private DateTime? __InFromDt;
        private DateTime? __InToDt;
        private string __movementstatusKey = "";
        private string __agentCodeKey = "";
        private string __statusKey = "";
        private string __outdepartmentKey = "";
        private List<MultipleSelection<long>> __outwarehouseRidXMLKeys;
        private string __indepartmentKey = "";
        private List<MultipleSelection<long>> __inwarehouseRidXMLKeys;
        #endregion private properties

        private UcPagerViewModel __UcPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (__UcPagerVM == null) {
                    __UcPagerVM = new UcPagerViewModel();
                    __UcPagerVM.PageNum = 1;
                    __UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return __UcPagerVM;
            }
        }

        //Search Panel Binding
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
            set { Set(() => SearchPanelVM, ref __searchPanelVM, value); }
        }

        public StockMovementLstViewModel(IInventoryRepository pRepository) {
            __repository = pRepository;
        }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.STOCKMOVEMENTLST;
            ModuleTitle = "STOCKMOVEMENTLST";
            TitleName = Lang.txtStockMovementLst;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SaveCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);

            this.OnLoaded();
        }

        public async void OnLoaded() {
            this.IsBusy = true;

            await this.LoadSearchPanelData();

            SearchPanelVM.UcDateTimePeriod2VM.wFmDate = null;
            SearchPanelVM.UcDateTimePeriod2VM.wToDate = null;
            __InFromDt = null;
            __InToDt = null;
            SearchPanelVM.UcList4VM.SelectedValue = "A";
            __statusKey = "A";

            SearchPanelVM.UcList5VM.PropertyChanged -= UcList5VM_PropertyChanged;
            SearchPanelVM.UcList5VM.PropertyChanged += UcList5VM_PropertyChanged;
            SearchPanelVM.UcList5VM.SelectedValue = LoginInfo.wDept;
            __outdepartmentKey = LoginInfo.wDept;

            SearchPanelVM.UcList7VM.PropertyChanged -= UcList7VM_PropertyChanged;
            SearchPanelVM.UcList7VM.PropertyChanged += UcList7VM_PropertyChanged;
            SearchPanelVM.UcList7VM.SelectedValue = LoginInfo.wDept;
            __indepartmentKey = LoginInfo.wDept;
            this.IsBusy = false;

            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        #region Command
        public override void Run_ResetCommand() {
            SearchPanelVM?.Reset();
            SearchPanelVM.UcList4VM.SelectedValue = "A";
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr = SearchPanelVM.GetSearchStr();
            GetFilterResult(false);
            SearchStr_Org = SearchPanelVM.GetSearchStr();
            __UcPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }


        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.STOCKMOVEMENTLST };
            CreatePopup(typeof(StockMovementDtlView), "", _param, true, ActionType.INSERT);
            Run_Base_Command(CommandLst.SearchCommand);
        }

        public async override void Real_Run_ListViewExportAllCommand(object pListView) {
            this.IsBusy = true;
            var _rp = await Task.Factory.StartNew(() => this.LoadData(1, int.MaxValue));
            var list = this.LoadDataCallback(_rp);
            if (list?.Length > 0) {
                ExportToExcel.ExportFromListView<GetStockMovementLstResult>(pListView as ListView, list);
            }
            base.Run_ListViewExportAllCommand(pListView);

            this.IsBusy = false;
        }

        public async override void Run_ExportCommand() {
            try {
                this.IsBusy = true;

                this.GetFilterResult(false);

                var _filterLst = new Dictionary<string, string>() {
                    { "pOutFromDt",  SearchPanelVM.UcDateTimePeriodVM?.wFmDateTime?.ToString("yyyy-MM-dd")},
                    { "pOutToDt", SearchPanelVM.UcDateTimePeriodVM?.wToDateTime?.ToString("yyyy-MM-dd") },
                    { "pInFromDt",  SearchPanelVM.UcDateTimePeriod2VM?.wFmDateTime?.ToString("yyyy-MM-dd")},
                    { "pInToDt", SearchPanelVM.UcDateTimePeriod2VM?.wToDateTime?.ToString("yyyy-MM-dd") },
                    { "pMovementStatus", __movementstatusKey },
                    { "pAgentCodeIn",  __agentCodeKey},
                    { "pOutDepartmentCode", __outdepartmentKey},
                    { "pInDepartmentCode", __indepartmentKey},
                    { "pOutWarehouseRid", __outwarehouseRidXMLKeys?.Count > 0 ? string.Join(",", __outwarehouseRidXMLKeys.Select(item => item.SelectionItem)) : null},
                    { "pInWarehouseRid", __inwarehouseRidXMLKeys?.Count > 0 ? string.Join(",", __inwarehouseRidXMLKeys.Select(item => item.SelectionItem)) : null},
                    { "pStatus", __statusKey }
                };

                var _rt = new GetStockMovementReportRt() {
                    pXMLFilter = $"<Filter {string.Join(" ", _filterLst.Where(x => !string.IsNullOrWhiteSpace(x.Value)).Select(x => $"{x.Key}=\"{x.Value}\""))}/>",
                    pLangCd = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };

                var _rp = await Task.Run(() => __repository.GetStockMovementReport(_rt));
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
        #endregion

        #region GridCommand

        #region EditCommand
        private ICommand __editGrid;
        public ICommand EditGrid {
            get {
                if (__editGrid == null) {
                    __editGrid = new RelayCommand<object>((param) => EditData(param));
                }
                return __editGrid;
            }
        }

        private async void EditData(object pRecord) {
            GetStockMovementLstResult result = pRecord as GetStockMovementLstResult;
            ModelBase _param = new ModelBase() { bRowID = result.RowID, bData = result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.STOCKMOVEMENTLST };
            CreatePopup(typeof(StockMovementDtlView), "", _param, true, ActionType.UPDATE);

            this.IsBusy = true;
            await LoadData();
            this.IsBusy = false;
        }

        #endregion

        #region DelCommand
        private ICommand __delGrid;
        public ICommand DelGrid {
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
        #endregion

        #endregion

        #region ProcessAction
        public async override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            switch (pActionType) {
                case "DELETE":
                    this.IsBusy = true;
                    await DelRecord(pParam.bData);
                    await LoadData();
                    this.IsBusy = false;
                    break;
            }
        }
        #endregion

        #region Data Binding  
        private ObservableCollection<GetStockMovementLstResult> __StockMovementLstData;
        public ObservableCollection<GetStockMovementLstResult> StockMovementLstData {
            get { return __StockMovementLstData; }
            set { Set(() => StockMovementLstData, ref __StockMovementLstData, value); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }

        private ObservableCollection<Option> __warehouseLst;
        public ObservableCollection<Option> WarehouseLst {
            get { return this.__warehouseLst; }
            set { Set(() => WarehouseLst, ref __warehouseLst, value); }
        }

        private ObservableCollection<Option> __inwarehouseLst;
        public ObservableCollection<Option> InWarehouseLst {
            get { return this.__inwarehouseLst; }
            set { Set(() => InWarehouseLst, ref __inwarehouseLst, value); }
        }

        private ObservableCollection<Option> __outwarehouseLst;
        public ObservableCollection<Option> OutWarehouseLst {
            get { return this.__outwarehouseLst; }
            set { Set(() => OutWarehouseLst, ref __outwarehouseLst, value); }
        }

        private ObservableCollection<Option> __StockMovementLst;
        public ObservableCollection<Option> StockMovementLst {
            get { return this.__StockMovementLst; }
            set { Set(() => StockMovementLst, ref __StockMovementLst, value); }
        }
        private ObservableCollection<Option> __MovementStatusLst;
        public ObservableCollection<Option> MovementStatusLst {
            get { return this.__MovementStatusLst; }
            set { Set(() => MovementStatusLst, ref __MovementStatusLst, value); }
        }

        private List<GetWarehouseLstResult> __WarehouseLstResultByLoginData;
        public List<GetWarehouseLstResult> WarehouseLstResultByLoginData {
            get { return __WarehouseLstResultByLoginData; }
            set { Set(() => WarehouseLstResultByLoginData, ref __WarehouseLstResultByLoginData, value); }
        }

        private ObservableCollection<Option> __departmentLst;
        public ObservableCollection<Option> DepartmentLst {
            get { return this.__departmentLst; }
            set { Set(() => DepartmentLst, ref __departmentLst, value); }
        }

        #endregion

        #region Function
        private async Task LoadData() {
            this.IsBusy = true;
            var _rp = await Task.Factory.StartNew(() => this.LoadData(__UcPagerVM.PageNum, __UcPagerVM.PageSize));
            var list = this.LoadDataCallback(_rp);
            if (list?.Length > 0) {
                StockMovementLstData = new ObservableCollection<GetStockMovementLstResult>(list);
                //出貨和入貨狀態 都不能刪除record
                StockMovementLstData.Foreach(fe => fe.wIsAllowDel = (fe.wMovementStatus == "STOCK_IN" || fe.wMovementStatus == "STOCK_OUT") ? false : ((fe.wStatus != 'A' || !WarehouseLstResultByLoginData.Where(q => q.RowID == fe.wOutWarehouseRid).Any()) ? false : true));

                __UcPagerVM.RecordCount = StockMovementLstData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                if (SearchPanelVM != null) {
                    SearchPanelVM.ShowShortSearchPanel();
                }
            } else {
                if (StockMovementLstData != null)
                    StockMovementLstData.Clear();

                __UcPagerVM.RecordCount = 0;
            }
            this.IsBusy = false;
        }

        private GetStockMovementLstRp LoadData(int pageNum, int pageSize) {
            GetStockMovementLstRt _rt = new GetStockMovementLstRt() {
                pWarehouseOutRid = string.IsNullOrEmpty(__warehouseOutKey) ? 0 : Convert.ToInt64(__warehouseOutKey),
                pWarehouseInRid = string.IsNullOrEmpty(__warehouseInKey) ? 0 : Convert.ToInt64(__warehouseInKey),
                pOutFromDt = __OutFromDt,
                pOutToDt = __OutToDt,
                pInFromDt = __InFromDt,
                pInToDt = __InToDt,
                pMovementStatus = __movementstatusKey,
                pAgentCodeIn = __agentCodeKey,
                pOutDepartmentCode = string.IsNullOrEmpty(__outdepartmentKey) ? "" : __outdepartmentKey,
                pOutWarehouseRidXML = __outwarehouseRidXMLKeys == null ? null : __outwarehouseRidXMLKeys.ToArray(),
                pInDepartmentCode = string.IsNullOrEmpty(__indepartmentKey) ? "" : __indepartmentKey,
                pInWarehouseRidXML = __inwarehouseRidXMLKeys == null ? null : __inwarehouseRidXMLKeys.ToArray(),
                pLang = LoginInfo.wUsrSysLang,
                pStatus = string.IsNullOrEmpty(__statusKey) ? ' ' : Convert.ToChar(__statusKey),
                pPageNum = pageNum,
                pPageSize = pageSize,
                bIp = LoginInfo.wCurrentIp
            };
            return __repository.GetStockMovementLst(_rt);
        }

        private GetStockMovementLstResult[] LoadDataCallback(GetStockMovementLstRp _rp) {
            if (_rp != null && _rp.msg == "OK") {
                if (_rp.wRecordCount > 0) {
                    // Merge with Vendor, type, StockMovement type and Warehouse List                                          
                    foreach (var item in _rp.wLst) {
                        item.wInWarehouseName = WarehouseLst.Where(v => v.Key == Convert.ToString(item.wInWarehouseRid)).Select(s => s.Title).FirstOrDefault() ?? "";
                        item.wOutWarehouseName = WarehouseLst.Where(v => v.Key == Convert.ToString(item.wOutWarehouseRid)).Select(s => s.Title).FirstOrDefault() ?? "";
                        item.wMovementStatusName = MovementStatusLst.Where(v => v.Key == item.wMovementStatus).Select(s => s.Title).FirstOrDefault() ?? "";
                    }
                    return _rp.wLst;
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }
            return null;
        }

        private ObservableCollection<Option> LoadStatus() {
            ObservableCollection<Option> statusList = new ObservableCollection<Option>();
            statusList.Add(new Option { Title = Lang.txtAll, Key = "" });
            if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "COMMON_STATUS").ToList())
                    statusList.Add(new Option { Title = result.wTitle, Key = result.wCode.ToString() });
            }
            return statusList;
        }


        private ObservableCollection<Option> LoadWarehouse() {
            ObservableCollection<Option> _lst = new ObservableCollection<Option>();
            _lst.Add(new Option { Title = Lang.txtAll, Key = "" });
            WarehouseLstResultByLoginData = new List<GetWarehouseLstResult>();
            GetWarehouseLstRp _rp = __repository.GetWarehouseLst(new GetWarehouseLstRt() { pRowID = 0, pName = "", pDepartmentCode = "", pCounterRid = 0, pIsDefault = ' ', pWarehouseRidXML = null, pStatus = ' ', pPageNum = 1, pPageSize = 9999, bIp = LoginInfo.wCurrentIp });
            if (_rp != null && _rp.wLst.Count() > 0) {
                foreach (GetWarehouseLstResult result in _rp.wLst.ToList())
                    _lst.Add(new Option { Title = (LoginInfo.wUsrSysLang == "zh-TW" ? result.wCName : result.wEName), Key = result.RowID.ToString() });

                WarehouseLstResultByLoginData = _rp.wLst.Where(s => s.wDepartmentCode == LoginInfo.wDept && s.wStatus == 'A').ToList();
            }
            return _lst;

        }

        private ObservableCollection<Option> LoadDepartment() {
            var _departmentLst = new ObservableCollection<Option>();
            _departmentLst.Add(new Option { Title = Lang.txtAll, Key = "" });
            _departmentLst.AddRange(RollsMary.Share.Global.OptionLst.DepartmentLst.OptionsForRealDept);
            return _departmentLst;
        }

        private DataList<Option> LoadInWarehouse(string pDeptCd = "") {
            DataList<Option> _warehouseLst = new DataList<Option>();
            if (!string.IsNullOrEmpty(pDeptCd)) {
                GetWarehouseLstRp _rp = __repository.GetWarehouseLst(new GetWarehouseLstRt() { pRowID = 0, pName = "", pDepartmentCode = pDeptCd, pCounterRid = 0, pIsDefault = ' ', pWarehouseRidXML = null, pStatus = ' ', pPageNum = 1, pPageSize = int.MaxValue, bIp = LoginInfo.wCurrentIp });
                foreach (GetWarehouseLstResult _result in _rp.wLst.ToList()) {
                    _warehouseLst.Add(new Option { Title = LoginInfo.wUsrSysLang.ToLower() == "en-gb" ? _result.wEName : _result.wCName, Key = _result.RowID.ToString() });
                }
            } else {
                _warehouseLst.Add(new Option { Title = Lang.All, Key = "" });
            }
            return _warehouseLst;
        }

        private DataList<Option> LoadOutWarehouse(string pDeptCd = "") {
            DataList<Option> _warehouseLst = new DataList<Option>();
            if (!string.IsNullOrEmpty(pDeptCd)) {
                GetWarehouseLstRp _rp = __repository.GetWarehouseLst(new GetWarehouseLstRt() { pRowID = 0, pName = "", pDepartmentCode = pDeptCd, pCounterRid = 0, pIsDefault = ' ', pWarehouseRidXML = null, pStatus = ' ', pPageNum = 1, pPageSize = int.MaxValue, bIp = LoginInfo.wCurrentIp });
                foreach (GetWarehouseLstResult _result in _rp.wLst.ToList()) {
                    _warehouseLst.Add(new Option { Title = LoginInfo.wUsrSysLang.ToLower() == "en-gb" ? _result.wEName : _result.wCName, Key = _result.RowID.ToString() });
                }
            } else {
                _warehouseLst.Add(new Option { Title = Lang.All, Key = "" });
            }
            return _warehouseLst;

        }

        private ObservableCollection<Option> LoadMovementStatus() {

            ObservableCollection<Option> _lst = new ObservableCollection<Option>();
            GetProcessLstRp _rp = __repository.GetProcessLst(new GetProcessLstRt() { pScopeType = "STATE", pProcessType = "INVENTORY_MOVEMENT", bIp = LoginInfo.wCurrentIp });

            _lst.Add(new Option { Title = Lang.txtAll, Key = "" });
            if (_rp != null && _rp.wLst.Count() > 0) {
                foreach (var result in _rp.wLst.GroupBy(x => x.wCurrectStepValue).Select(x => new { wCurrectStepValue = x.Key }).ToList()) {
                    _lst.Add(new Option { Title = SysInfo.mCRMDBLookup.Where(x => x.wType.Equals("INVENTORY_MOVEMENT") && x.wCode.Equals(result.wCurrectStepValue)).FirstOrDefault().wTitle, Key = result.wCurrectStepValue });
                }
            }
            return _lst;
        }
        private void GetFilterResult(bool pIsInit) {
            __warehouseOutKey = "";
            __warehouseInKey = "";
            __OutFromDt = null;
            __OutToDt = null;
            __InFromDt = null;
            __InToDt = null;
            __movementstatusKey = "";
            __agentCodeKey = "";
            __statusKey = "A";
            __outdepartmentKey = "";
            __outwarehouseRidXMLKeys = new List<MultipleSelection<long>>();
            __indepartmentKey = "";
            __inwarehouseRidXMLKeys = new List<MultipleSelection<long>>();

            if (!pIsInit) {
                __OutFromDt = (SearchPanelVM.UcDateTimePeriodVM != null) ? SearchPanelVM.UcDateTimePeriodVM.wFmDate : null;
                __OutToDt = (SearchPanelVM.UcDateTimePeriodVM != null) ? SearchPanelVM.UcDateTimePeriodVM.wToDate : null;
                __InFromDt = (SearchPanelVM.UcDateTimePeriod2VM != null) ? SearchPanelVM.UcDateTimePeriod2VM.wFmDate : null;
                __InToDt = (SearchPanelVM.UcDateTimePeriod2VM != null) ? SearchPanelVM.UcDateTimePeriod2VM.wToDate : null;
                __movementstatusKey = SearchPanelVM.UcList3VM.Key;
                __agentCodeKey = Convert.ToString(string.IsNullOrEmpty(SearchPanelVM.UcAgentCodeVM.wAgentCodeIn) ? "" : SearchPanelVM.UcAgentCodeVM.wAgentCodeIn);
                __statusKey = SearchPanelVM.UcList4VM.Key;
                __outdepartmentKey = SearchPanelVM.UcList5VM.Key;
                SearchPanelVM.UcList6VM.ItemList.Where(obj => obj.IsSelected == true && obj.Key != "").ToList().ForEach(obj => { __outwarehouseRidXMLKeys.Add(new MultipleSelection<long>() { SelectionItem = long.Parse(obj.Key) }); });
                __indepartmentKey = SearchPanelVM.UcList7VM.Key;
                SearchPanelVM.UcList8VM.ItemList.Where(obj => obj.IsSelected == true && obj.Key != "").ToList().ForEach(obj => { __inwarehouseRidXMLKeys.Add(new MultipleSelection<long>() { SelectionItem = long.Parse(obj.Key) }); });
            }
        }

        private async Task LoadSearchPanelData() {
            try {
                ObservableCollection<Option> _movementStatusLst = null;
                ObservableCollection<Option> _statusLst = null;
                ObservableCollection<Option> _departmentLst = null;
                ObservableCollection<Option> _warehouseLst = null;
                DataList<Option> _outWarehouseLst = null;
                DataList<Option> _inWarehouseLst = null;
                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                        () => _movementStatusLst = this.LoadMovementStatus(),
                        () => _statusLst = this.LoadStatus(),
                        () => _departmentLst = this.LoadDepartment(),
                        () => _warehouseLst = this.LoadWarehouse(),
                        () => _outWarehouseLst = this.LoadOutWarehouse(),
                        () => _inWarehouseLst = this.LoadInWarehouse());
                });

                MovementStatusLst = _movementStatusLst;
                StatusLst = _statusLst;
                DepartmentLst = _departmentLst;
                WarehouseLst = _warehouseLst;
                OutWarehouseLst = _outWarehouseLst;
                InWarehouseLst = _inWarehouseLst;

                this.SearchPanelVM = this.GetSearchPanelVM();
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        #endregion

        #region UC      

        public SearchPanelViewModel GetSearchPanelVM() {
            var _spvm = new SearchPanelViewModel(this.FunctionCd) {
                SearchPanelModel = new List<SearchPanelModel>()
            };
            _spvm.SearchPanelModel.Add(
                  new SearchPanelModel {
                      pControl = SearchControl.UcList5,
                      pUcList_ItemListName = Lang.txtStockOutDepartment,
                      pVisibility = true,
                      pSeq = 1,
                      pParentPanel = ParentPanel.NormalPanel,
                      pUcList_ItemList = DepartmentLst?.ToList() ?? new List<Option>(),
                      pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                      pUcList_ShowType = UcListShowType.ComboBox
                  });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pWarehouseRidXML",
                    pControl = SearchControl.UcList6,
                    pSeq = 2,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = OutWarehouseLst?.ToList() ?? new List<Option>(),
                    pUcList_ItemListName = Lang.wOutWarehouse,
                    pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Multiple,
                    pUcList_ShowType = UcListShowType.ListBox
                });

            _spvm.SearchPanelModel.Add(
                  new SearchPanelModel {
                      pControl = SearchControl.UcList7,
                      pUcList_ItemListName = Lang.txtStockInDepartment,
                      pVisibility = true,
                      pSeq = 3,
                      pParentPanel = ParentPanel.NormalPanel,
                      pUcList_ItemList = DepartmentLst?.ToList() ?? new List<Option>(),
                      pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                      pUcList_ShowType = UcListShowType.ComboBox
                  });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pWarehouseRidXML",
                    pControl = SearchControl.UcList8,
                    pSeq = 4,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = InWarehouseLst?.ToList() ?? new List<Option>(),
                    pUcList_ItemListName = Lang.wInWarehouse,
                    pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Multiple,
                    pUcList_ShowType = UcListShowType.ListBox
                });
            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pControl = SearchControl.DateTimePeriod,
                    pSeq = 5,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pDatePeriod_txtDatePeriod = Lang.wOutStockDt,
                    pDatePeriod_IsShowDateShift = false,
                    pDatePeriod_IsShowTime = false
                });
            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pControl = SearchControl.DateTimePeriod2,
                    pSeq = 6,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pDatePeriod_txtDatePeriod = Lang.wInStockDt,
                    pDatePeriod_IsShowDateShift = false,
                    pDatePeriod_IsShowTime = false
                });
            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pControl = SearchControl.UcList3,
                    pUcList_ItemListName = Lang.wMovementStatus,
                    pVisibility = true,
                    pSeq = 7,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = MovementStatusLst?.ToList() ?? new List<Option>(),
                    pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });
            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pControl = SearchControl.AgentCode,
                    _pAgentCode_Text = Lang.txtOrderAccount,
                    pSeq = 8,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel
                });
            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pControl = SearchControl.UcList4,
                    pUcList_ItemListName = Lang.wStatus,
                    pVisibility = true,
                    pSeq = 9,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = StatusLst?.ToList() ?? new List<Option>(),
                    pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });
            return _spvm;
        }

        #endregion

        #region UcPagerVM
        private async void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    if (SearchStr_Org != SearchPanelVM.GetSearchStr()) {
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

        #region Del Record
        private async Task DelRecord(object pRecord) {
            IsBusy = true;
            try {
                GetStockMovementLstResult _result = pRecord as GetStockMovementLstResult;
                _result.wUpdBy = (long)base.UpdateUserRid;
                _result.RecordState = "D";

                SetStockMovementRt _setRt = new SetStockMovementRt();
                GetStockMovementResult[] _lst = new GetStockMovementResult[1];
                _lst[0] = Utils.CastWithPropertyNames<GetStockMovementResult>(_result);
                _setRt.pLst = _lst;
                _setRt.bMainCompNo = LoginInfo.wCompMainNo;
                _setRt.bIp = LoginInfo.wCurrentIp;

                SetStockMovementRp _setRp = await Task.Factory.StartNew(() => __repository.SetStockMovement(_setRt));

                if (!_setRp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Stock Movement - Delete", ParamIn.bActionType.ToString(), _setRp.msg));
                } else {
                    ShowMessage(DialogType.Information, Lang.Msg_DelSuccess);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Stock Movement - Delete", ex.Message));
            } finally {
                IsBusy = false;
            }
        }
        #endregion

        #region SPVM
        private async void UcList5VM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            try {
                this.IsBusy = true;
                OutWarehouseLst = await Task.Factory.StartNew(() => LoadOutWarehouse((sender as UcListViewModel).SelectedValue));
                SearchPanelVM.UcList6VM.ItemList = OutWarehouseLst.OrderBy(ob => ob.Title).ToList();
                SearchPanelVM.RefreshLayout();
                this.IsBusy = false;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        private async void UcList7VM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            try {
                this.IsBusy = true;
                InWarehouseLst = await Task.Factory.StartNew(() => LoadInWarehouse((sender as UcListViewModel).SelectedValue));
                SearchPanelVM.UcList8VM.ItemList = InWarehouseLst.OrderBy(ob => ob.Title).ToList();
                SearchPanelVM.RefreshLayout();
                this.IsBusy = false;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }
        #endregion
    }
}
