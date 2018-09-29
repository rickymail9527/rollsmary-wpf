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
    class StockAdjustmentLstViewModel : ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__UcPagerVM != null) {
                __UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                __UcPagerVM.Cleanup();
            }
            if (SearchPanelVM != null) {
                SearchPanelVM.UcList4VM.PropertyChanged -= UcList4VM_PropertyChanged;
                SearchPanelVM.Cleanup();
            }
            base.Cleanup();

            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<StockAdjustmentLstViewModel>(TypeKey);
            /**************************************************************/
        }

        #region private properties
        private IInventoryRepository __repository;
        //private string __nonceGuid = Guid.NewGuid().ToString();
        private string __statusKey = "";
        private string __warehouseKey = "";
        private string __adjustmentStatusKey = "";
        private string __agentCodeKey = "";
        private string __departmentKey = "";
        private List<MultipleSelection<long>> __warehouseRidXMLKeys;

        #endregion private properties

        public async override void Run_ListViewExportAllCommand(object pListView) {
            this.IsBusy = true;
            var _rp = await Task.Factory.StartNew(() => this.LoadData(1, int.MaxValue));
            var list = this.LoadDataCallback(_rp);

            if (list?.Length > 0) {
                ExportToExcel.ExportFromListView<GetStockAdjustmentLstResult>(pListView as ListView, list);
            }
            base.Run_ListViewExportAllCommand(pListView);

            this.IsBusy = false;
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

        public StockAdjustmentLstViewModel(IInventoryRepository pRepository) {
            __repository = pRepository;
        }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.STOCKADJUSTMENTLST;
            ModuleTitle = "STOCKADJUSTMENTLST";
            TitleName = Lang.txtStockAdjustmentLst;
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
            this.SearchPanelVM.ShowShortSearchPanel();
            SearchPanelVM.UcList3VM.SelectedValue = "A";
            __statusKey = "A";
            SearchPanelVM.UcList4VM.PropertyChanged -= UcList4VM_PropertyChanged;
            SearchPanelVM.UcList4VM.PropertyChanged += UcList4VM_PropertyChanged;
            SearchPanelVM.UcList4VM.SelectedValue = LoginInfo.wDept;
            __departmentKey = LoginInfo.wDept;

            this.IsBusy = false;

            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        private async Task LoadSearchPanelData() {
            try {
                ObservableCollection<Option> _departmentlst = null;
                ObservableCollection<Option> _statusLst = null;
                ObservableCollection<Option> _adjustmentStatusLst = null;

                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                        () => _departmentlst = this.LoadDepartment(),
                        () => _statusLst = this.LoadStatus(),
                        () => _adjustmentStatusLst = this.LoadAdjustmentStatus());
                });

                DepartmentLst = _departmentlst;
                StatusLst = _statusLst;
                AdjustmentStatusLst = _adjustmentStatusLst;

                this.SearchPanelVM = this.GetSearchPanelVM();
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.txtStockAdjustmentLst + e.Message);
            }
        }


        #region Command
        public async override void Run_ResetCommand() {
            SearchPanelVM?.Reset();
            SearchPanelVM.UcList3VM.SelectedValue = "A";

            this.IsBusy = true;
            var _rp = await Task.Factory.StartNew(() => this.LoadWarehouse());
            WarehouseLst = this.LoadWarehouseCallback(_rp);
            this.IsBusy = false;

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
            ModelBase _param = new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.STOCKADJUSTMENTLST };
            CreatePopup(typeof(StockAdjustmentDtlView), "", _param, true, ActionType.INSERT);
            Run_Base_Command(CommandLst.SearchCommand);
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
            GetStockAdjustmentLstResult result = pRecord as GetStockAdjustmentLstResult;
            ModelBase _param = new ModelBase() { bRowID = result.RowID, bData = result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.STOCKADJUSTMENTLST };
            CreatePopup(typeof(StockAdjustmentDtlView), "", _param, true, ActionType.UPDATE);
            this.IsBusy = true;
            await this.LoadData();
            this.IsBusy = false;
        }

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
                    DelRecord(pParam.bData);
                    await this.LoadData();
                    this.IsBusy = false;
                    break;
            }
        }
        #endregion

        #endregion

        #region Data Binding  
        private ObservableCollection<GetStockAdjustmentLstResult> __StockAdjustmentLstData;
        public ObservableCollection<GetStockAdjustmentLstResult> StockAdjustmentLstData {
            get { return __StockAdjustmentLstData; }
            set { Set(() => StockAdjustmentLstData, ref __StockAdjustmentLstData, value); }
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
        private ObservableCollection<Option> __AdjustmentStatusLst;
        public ObservableCollection<Option> AdjustmentStatusLst {
            get { return this.__AdjustmentStatusLst; }
            set {
                Set(() => StatusLst, ref __AdjustmentStatusLst, value);
                Set(() => AdjustmentStatusLst, ref __AdjustmentStatusLst, value);
            }
        }

        private ObservableCollection<Option> __departmentLst;
        public ObservableCollection<Option> DepartmentLst {
            get { return this.__departmentLst; }
            set { Set(() => DepartmentLst, ref __departmentLst, value); }
        }
        #endregion

        #region Function

        private async Task LoadData() {
            var _rp = await Task.Factory.StartNew(() => this.LoadData(__UcPagerVM.PageNum, __UcPagerVM.PageSize));
            var list = this.LoadDataCallback(_rp);
            if (list?.Length > 0) {
                StockAdjustmentLstData = new ObservableCollection<GetStockAdjustmentLstResult>(list);
                StockAdjustmentLstData.Foreach(fe => fe.wIsAllowDel = ((fe.wStatus != 'A' || !WarehouseLst.Where(q => q.Key == fe.wWarehouseRid.ToString()).Any() || fe.wAdjustmentStatus == "COMPLETE") ? false : true));

                __UcPagerVM.RecordCount = StockAdjustmentLstData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                if (SearchPanelVM != null) {
                    SearchPanelVM.ShowShortSearchPanel();
                }
            } else {
                if (StockAdjustmentLstData != null)
                    StockAdjustmentLstData.Clear();

                __UcPagerVM.RecordCount = 0;
            }
        }

        private GetStockAdjustmentLstRp LoadData(int pageNum, int pageSize) {
            GetStockAdjustmentLstRt _rt = new GetStockAdjustmentLstRt() {
                pWarehouseRid = string.IsNullOrEmpty(__warehouseKey) ? 0 : long.Parse(__warehouseKey),
                pAdjustFromDt = (SearchPanelVM.UcDateTimePeriodVM != null) ? SearchPanelVM.UcDateTimePeriodVM.wFmDateTime : null,
                pAdjustToDt = (SearchPanelVM.UcDateTimePeriodVM != null) ? SearchPanelVM.UcDateTimePeriodVM.wToDateTime : null,
                pAdjustmentStatus = string.IsNullOrEmpty(__adjustmentStatusKey) ? "" : __adjustmentStatusKey,
                pAgentCodeIn = __agentCodeKey,
                pDepartmentCode = string.IsNullOrEmpty(__departmentKey) ? "" : __departmentKey,
                pWarehouseRidXML = __warehouseRidXMLKeys == null ? null : __warehouseRidXMLKeys.ToArray(),
                pLang = LoginInfo.wUsrSysLang,
                pStatus = string.IsNullOrEmpty(__statusKey) ? ' ' : Convert.ToChar(__statusKey),
                pPageNum = pageNum,
                pPageSize = pageSize,
                bIp = LoginInfo.wCurrentIp
            };
            return __repository.GetStockAdjustmentLst(_rt);
        }

        private GetStockAdjustmentLstResult[] LoadDataCallback(GetStockAdjustmentLstRp _rp) {
            GetStockAdjustmentLstResult[] list = null;
            if (_rp != null && _rp.msg == "OK") {
                if (_rp.wLst?.Length > 0) {
                    // Merge with Adjustment Status List                        
                    _rp.wLst.ToList().ForEach(fe => fe.wAdjustmentStatusName = AdjustmentStatusLst.Where(v => v.Key == fe.wAdjustmentStatus).Select(s => s.Title).FirstOrDefault() ?? "");
                    list = _rp.wLst;
                    return list;
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }
            return null;
        }

        private void GetFilterResult(bool pIsInit) {
            __statusKey = "A";
            __warehouseKey = "";
            __adjustmentStatusKey = "";
            __agentCodeKey = "";
            __departmentKey = "";
            __warehouseRidXMLKeys = new List<MultipleSelection<long>>();

            if (!pIsInit) {
                // __warehouseKey = __spvm.UcList1VM.Key;
                __statusKey = SearchPanelVM.UcList3VM.Key;
                __adjustmentStatusKey = SearchPanelVM.UcList2VM.Key;
                __agentCodeKey = Convert.ToString(string.IsNullOrEmpty(SearchPanelVM.UcAgentCodeVM.wAgentCodeIn) ? "" : SearchPanelVM.UcAgentCodeVM.wAgentCodeIn);
                __departmentKey = SearchPanelVM.UcList4VM.Key;
                SearchPanelVM.UcList5VM.ItemList.Where(obj => obj.IsSelected == true && obj.Key != "").ToList().ForEach(obj => { __warehouseRidXMLKeys.Add(new MultipleSelection<long>() { SelectionItem = long.Parse(obj.Key) }); });
            }
        }

        private GetWarehouseLstRp LoadWarehouse(string pDeptCd = "") {
            try {
                if (!string.IsNullOrEmpty(pDeptCd)) {

                    var _rt = new GetWarehouseLstRt() {
                        pRowID = 0,
                        pName = "",
                        pDepartmentCode = pDeptCd,
                        pCounterRid = 0,
                        pIsDefault = ' ',
                        pWarehouseRidXML = null,
                        pStatus = ' ',
                        pPageNum = 1,
                        pPageSize = int.MaxValue,
                        bIp = LoginInfo.wCurrentIp
                    };

                    return __repository.GetWarehouseLst(_rt);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }

            return null;
        }

        private DataList<Option> LoadWarehouseCallback(GetWarehouseLstRp _rp) {
            DataList<Option> _warehouseLst = new DataList<Option>();
            try {
                if (_rp != null && _rp.wLst?.Length > 0) {
                    foreach (GetWarehouseLstResult _result in _rp.wLst) {
                        _warehouseLst.Add(new Option { Title = LoginInfo.wUsrSysLang.ToLower() == "en-gb" ? _result.wEName : _result.wCName, Key = _result.RowID.ToString() });
                    }
                } else {
                    _warehouseLst.Add(new Option { Title = Lang.All, Key = "" });
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }

            return _warehouseLst;
        }


        private ObservableCollection<Option> LoadDepartment() {
            var _lst = new ObservableCollection<Option>();
            _lst.Add(new Option { Title = Lang.txtAll, Key = "" });
            _lst.AddRange(new ObservableCollection<Option>(RollsMary.Share.Global.OptionLst.DepartmentLst.OptionsForRealDept));
            return _lst;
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
        private ObservableCollection<Option> LoadAdjustmentStatus() {
            ObservableCollection<Option> _lst = new ObservableCollection<Option>();
            _lst.Add(new Option { Title = Lang.txtAll, Key = "" });
            try {
                GetProcessLstRp _rp = __repository.GetProcessLst(new GetProcessLstRt() { pScopeType = "STATE", pProcessType = "INVENTORY_ADJUSTMENT", bIp = LoginInfo.wCurrentIp });
                if (_rp != null && _rp.wLst.Count() > 0) {
                    foreach (var result in _rp.wLst.GroupBy(x => x.wCurrectStepValue).Select(x => new { wCurrectStepValue = x.Key }).ToList()) {
                        _lst.Add(new Option { Title = SysInfo.mCRMDBLookup.Where(x => x.wType.Equals("INVENTORY_ADJUSTMENT") && x.wCode.Equals(result.wCurrectStepValue)).FirstOrDefault().wTitle, Key = result.wCurrectStepValue });
                    }
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
            return _lst;
        }
        #endregion

        #region UC      
        public SearchPanelViewModel GetSearchPanelVM() {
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
                    pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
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
                    pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Multiple,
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
                     pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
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
        private async void DelRecord(object pRecord) {
            try {

                GetStockAdjustmentResult _result = pRecord as GetStockAdjustmentResult;
                if (_result == null) {
                    _result = new GetStockAdjustmentResult();
                    GetStockAdjustmentLstResult tmp = pRecord as GetStockAdjustmentLstResult;
                    if (tmp != null) {
                        _result.RowID = tmp.RowID;
                        _result.wAdjustDt = tmp.wAdjustDt;
                        _result.wAdjustmentStatus = tmp.wAdjustmentStatus;
                        _result.wApprovalByRid = tmp.wApprovalByRid;
                        _result.ExtensionData = tmp.ExtensionData;
                        _result.wCrtBy = tmp.wCrtBy;
                        _result.wCrtDt = tmp.wCrtDt;
                        _result.wRemarks = tmp.wRemarks;
                        _result.wUpdDt = tmp.wUpdDt;
                        _result.wStatus = tmp.wStatus;
                    }
                }
                _result.wUpdBy = (long)base.UpdateUserRid;
                _result.RecordState = "D";

                SetStockAdjustmentRt _setRt = new SetStockAdjustmentRt();
                GetStockAdjustmentResult[] _lst = new GetStockAdjustmentResult[1];
                _lst[0] = Utils.CastWithPropertyNames<GetStockAdjustmentResult>(_result);
                _setRt.pLst = _lst;
                _setRt.bMainCompNo = LoginInfo.wCompMainNo;
                _setRt.bIp = LoginInfo.wCurrentIp;

                SetStockAdjustmentRp _setRp = await Task.Factory.StartNew(() => __repository.SetStockAdjustment(_setRt));

                if (!_setRp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Stock Adjustment - Delete", ParamIn.bActionType.ToString(), _setRp.msg));
                } else {
                    ShowMessage(DialogType.Information, Lang.Msg_DelSuccess);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Stock Adjustment - Delete", ex.Message));
            }
        }
        #endregion

        #region SPVM
        private async void UcList4VM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            try {
                this.IsBusy = true;
                var _rp = await Task.Factory.StartNew(() => this.LoadWarehouse((sender as UcListViewModel).SelectedValue));
                WarehouseLst = this.LoadWarehouseCallback(_rp);
                this.IsBusy = false;

                SearchPanelVM.UcList5VM.ItemList = WarehouseLst.OrderBy(ob => ob.Title).ToList();
                SearchPanelVM.RefreshLayout();
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }
        #endregion
    }
}
