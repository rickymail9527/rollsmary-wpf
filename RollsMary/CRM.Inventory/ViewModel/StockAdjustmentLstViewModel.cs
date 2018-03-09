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
            if (__spvm != null) {
                __spvm.UcList4VM.PropertyChanged -= UcList4VM_PropertyChanged;
                __spvm.Cleanup();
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
            var list = await this.LoadData(1, int.MaxValue);

            if (list?.Any() == true) {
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
            //Set_CommandEnable(CommandLst.SearchCommand, true);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            //Set_CommandEnable(CommandLst.AddCommand, true);
            Set_CommandEnable(CommandLst.SaveCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            __spvm.UcList3VM.SelectedValue = "A";
            __statusKey = "A";

            __spvm.UcList4VM.PropertyChanged -= UcList4VM_PropertyChanged;
            __spvm.UcList4VM.PropertyChanged += UcList4VM_PropertyChanged;
            __spvm.UcList4VM.SelectedValue = LoginInfo.wDept;
            __departmentKey = LoginInfo.wDept;

            //LoadData();
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        #region Command
        public override void Run_ResetCommand() {
            if (__spvm != null) {
                __spvm.Reset();
            }
            __spvm.UcList3VM.SelectedValue = "A";
            GetFilterResult(true);
            LoadWarehouse();
            LoadData();
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr = __spvm.GetSearchStr();
            GetFilterResult(false);
            __UcPagerVM.PageNum = 1;
            LoadData();
            base.Run_SearchCommand();
        }


        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.STOCKADJUSTMENTLST };
            CreatePopup(typeof(StockAdjustmentDtlView), "", _param, true, ActionType.INSERT);
            LoadData();
            base.Run_AddCommand();
        }

        #endregion

        private bool __isReturnBusy = false;
        public bool IsReturnBusy {
            get { return __isReturnBusy; }
            set { Set(() => IsReturnBusy, ref __isReturnBusy, value); }
        }

        #region GridCommand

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
            GetStockAdjustmentLstResult result = pRecord as GetStockAdjustmentLstResult;
            ModelBase _param = new ModelBase() { bRowID = result.RowID, bData = result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.STOCKADJUSTMENTLST };
            CreatePopup(typeof(StockAdjustmentDtlView), "", _param, true, ActionType.UPDATE);
            LoadData();
        }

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
        #endregion

        #endregion

        #region ProcessAction
        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            switch (pActionType) {
                case "DELETE":
                    DelRecord(pParam.bData);
                    LoadData();
                    break;
            }
        }
        #endregion

        #endregion

        #region Data Binding  
        private ObservableCollection<GetStockAdjustmentLstResult> __StockAdjustmentLstData;
        public ObservableCollection<GetStockAdjustmentLstResult> StockAdjustmentLstData {
            get { return __StockAdjustmentLstData; }
            set {
                Set(() => StockAdjustmentLstData, ref __StockAdjustmentLstData, value);
                RaisePropertyChanged("StockAdjustmentLstData");
            }
        }
        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
                RaisePropertyChanged("StatusLst");
            }
        }

        private ObservableCollection<Option> _warehouseLst;
        public ObservableCollection<Option> WarehouseLst {
            get { return this._warehouseLst; }
            set {
                Set(() => WarehouseLst, ref _warehouseLst, value);
                RaisePropertyChanged("WarehouseLst");
            }
        }
        private ObservableCollection<Option> __AdjustmentStatusLst;
        public ObservableCollection<Option> AdjustmentStatusLst {
            get { return this.__AdjustmentStatusLst; }
            set {
                Set(() => StatusLst, ref __AdjustmentStatusLst, value);
                Set(() => AdjustmentStatusLst, ref __AdjustmentStatusLst, value);
                RaisePropertyChanged("AdjustmentStatusLst");
            }
        }

        private List<GetWarehouseLstResult> __WarehouseLstResultByLoginData;
        public List<GetWarehouseLstResult> WarehouseLstResultByLoginData {
            get { return __WarehouseLstResultByLoginData; }
            set {
                Set(() => WarehouseLstResultByLoginData, ref __WarehouseLstResultByLoginData, value);
                RaisePropertyChanged("GetWarehouseLstResultByLoginData");
            }
        }

        private ObservableCollection<Option> __departmentLst;
        public ObservableCollection<Option> DepartmentLst {
            get { return this.__departmentLst; }
            set {
                Set(() => DepartmentLst, ref __departmentLst, value);
                RaisePropertyChanged("DepartmentLst");
            }
        }
        #endregion

        #region Function

        private async void LoadData() {
            this.IsBusy = true;

            var list = await this.LoadData(__UcPagerVM.PageNum, __UcPagerVM.PageSize);
            if (list?.Any() == true) {
                StockAdjustmentLstData = new ObservableCollection<GetStockAdjustmentLstResult>(list);
                StockAdjustmentLstData.Foreach(fe => fe.wIsAllowDel = ((fe.wStatus != 'A' || !WarehouseLstResultByLoginData.Where(q => q.RowID == fe.wWarehouseRid).Any() || fe.wAdjustmentStatus == "COMPLETE") ? false : true));

                __UcPagerVM.RecordCount = StockAdjustmentLstData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                if (__spvm != null) {
                    __spvm.ShowShortSearchPanel();
                }
            } else {
                if (StockAdjustmentLstData != null)
                    StockAdjustmentLstData.Clear();

                __UcPagerVM.RecordCount = 0;
            }

            this.IsBusy = false;
        }

        private async Task<GetStockAdjustmentLstResult[]> LoadData(int pageNum, int pageSize) {

            try {
                GetStockAdjustmentLstRt _rt = new GetStockAdjustmentLstRt() {
                    pWarehouseRid = string.IsNullOrEmpty(__warehouseKey) ? 0 : long.Parse(__warehouseKey),
                    pAdjustFromDt = (__spvm.UcDateTimePeriodVM != null) ? __spvm.UcDateTimePeriodVM.wFmDateTime : null,
                    pAdjustToDt = (__spvm.UcDateTimePeriodVM != null) ? __spvm.UcDateTimePeriodVM.wToDateTime : null,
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
                GetStockAdjustmentLstRp _u = await __repository.GetStockAdjustmentLstAsync(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {

                        // Merge with Adjustment Status List                        
                        _u.wLst.ToList().ForEach(fe => fe.wAdjustmentStatusName = AdjustmentStatusLst.Where(v => v.Key == fe.wAdjustmentStatus).Select(s => s.Title).FirstOrDefault() ?? "");

                        GetStockAdjustmentLstResult[] _lst = _u.wLst;
                        //var list = new ObservableCollection<GetStockAdjustmentLstResult>(_lst);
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

        private void GetFilterResult(bool pIsInit) {
            __statusKey = "A";
            __warehouseKey = "";
            __adjustmentStatusKey = "";
            __agentCodeKey = "";
            __departmentKey = "";
            __warehouseRidXMLKeys = new List<MultipleSelection<long>>();

            if (!pIsInit) {
                // __warehouseKey = __spvm.UcList1VM.Key;
                __statusKey = __spvm.UcList3VM.Key;
                __adjustmentStatusKey = __spvm.UcList2VM.Key;
                __agentCodeKey = Convert.ToString(string.IsNullOrEmpty(__spvm.UcAgentCodeVM.wAgentCodeIn) ? "" : __spvm.UcAgentCodeVM.wAgentCodeIn);
                __departmentKey = __spvm.UcList4VM.Key;
                __spvm.UcList5VM.ItemList.Where(obj => obj.IsSelected == true && obj.Key != "").ToList().ForEach(obj => { __warehouseRidXMLKeys.Add(new MultipleSelection<long>() { SelectionItem = long.Parse(obj.Key) }); });
            }
        }
        private void LoadWarehouse(string pDeptCd = "") {
            IsBusy = true;
            try {
                DataList<Option> _warehouseLst = new DataList<Option>();
                if (!string.IsNullOrEmpty(pDeptCd)) {
                    GetWarehouseLstRp _rp = __repository.GetWarehouseLst(new GetWarehouseLstRt() { pRowID = 0, pName = "", pDepartmentCode = pDeptCd, pCounterRid = 0, pIsDefault = ' ', pWarehouseRidXML = null, pStatus = ' ', pPageNum = 1, pPageSize = int.MaxValue, bIp = LoginInfo.wCurrentIp });
                    foreach (GetWarehouseLstResult _result in _rp.wLst.ToList()) {
                        _warehouseLst.Add(new Option { Title = LoginInfo.wUsrSysLang.ToLower() == "en-gb" ? _result.wEName : _result.wCName, Key = _result.RowID.ToString() });
                    }
                    WarehouseLstResultByLoginData = _rp.wLst.Where(s => s.wDepartmentCode == LoginInfo.wDept && s.wStatus == 'A').ToList();
                } else {
                    WarehouseLstResultByLoginData = new List<GetWarehouseLstResult>();
                    _warehouseLst.Add(new Option { Title = Lang.All, Key = "" });
                }
                WarehouseLst = _warehouseLst;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }
        /*private void LoadWarehouse() {
            IsBusy = true;
            try {
                GetWarehouseLstRt _rt = new GetWarehouseLstRt() {
                    pRowID = 0,
                    pName = string.Empty,
                    pDepartmentCode = string.Empty,
                    pCounterRid = 0,
                    pIsDefault = ' ',
                    pWarehouseRidXML = null,
                    pStatus = 'A',
                    pPageNum = 1,
                    pPageSize = 999,
                    bLangCd = LoginInfo.wUsrSysLang
                };
                GetWarehouseLstRp _u = __repository.GetWarehouseLst(_rt);
                if (_u.msg == "OK") {
                    ObservableCollection<Option> warehouseList = new ObservableCollection<Option>();
                    WarehouseLstResultByLoginData = new List<GetWarehouseLstResult>();

                    warehouseList.Add(new Option { Title = Lang.txtAll, Key = "" });
                    if (_u.wRecordCount > 0) {
                        GetWarehouseLstResult[] _lst = _u.wLst;
                        foreach (GetWarehouseLstResult result in _lst) {
                            warehouseList.Add(new Option { Title = LoginInfo.wUsrSysLang.ToLower() == "en-gb" ? result.wEName : result.wCName, Key = result.RowID.ToString() });
                        }

                        WarehouseLstResultByLoginData = _u.wLst.Where(s => s.wDepartmentCode == LoginInfo.wDept && s.wStatus == 'A').ToList();
                    }
                    WarehouseLst = warehouseList;

                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }*/

        private void LoadDepartment() {
            IsBusy = true;
            try {
                DepartmentLst = new ObservableCollection<Option>();
                DepartmentLst.Add(new Option { Title = Lang.txtAll, Key = "" });
                DepartmentLst.AddRange(new ObservableCollection<Option>(RollsMary.Share.Global.OptionLst.DepartmentLst.OptionsForRealDept));
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadStatus() {
            IsBusy = true;
            try {
                ObservableCollection<Option> statusList = new ObservableCollection<Option>();
                statusList.Add(new Option { Title = Lang.txtAll, Key = "" });
                if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                    foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "COMMON_STATUS").ToList())
                        statusList.Add(new Option { Title = result.wTitle, Key = result.wCode.ToString() });
                }
                StatusLst = statusList;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }
        private void LoadAdjustmentStatus() {
            IsBusy = true;
            try {
                string _scopeType = "STATE";
                string _processType = "INVENTORY_ADJUSTMENT";
                ObservableCollection<Option> _lst = new ObservableCollection<Option>();
                GetProcessLstRp _rp = __repository.GetProcessLst(new GetProcessLstRt() { pScopeType = _scopeType, pProcessType = _processType, bIp = LoginInfo.wCurrentIp });
                _lst.Add(new Option { Title = Lang.txtAll, Key = "" });
                if (_rp != null && _rp.wLst.Count() > 0) {
                    foreach (var result in _rp.wLst.GroupBy(x => x.wCurrectStepValue).Select(x => new { wCurrectStepValue = x.Key }).ToList()) {
                        //_lst.Add(new Option { Title = RollsMary.Share.Utils.GetLangByKey(_processType + "_" + result.wCurrectStepValue), Key = result.wCurrectStepValue });
                        _lst.Add(new Option { Title = SysInfo.mCRMDBLookup.Where(x => x.wType.Equals(_processType) && x.wCode.Equals(result.wCurrectStepValue)).FirstOrDefault().wTitle, Key = result.wCurrectStepValue });
                    }
                }
                AdjustmentStatusLst = _lst;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }
        #endregion

        #region UC      
        //Search Panel Binding
        private SearchPanelViewModel __spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (__spvm == null) {
                    __spvm = new SearchPanelViewModel(this.FunctionCd);
                    __spvm.SearchPanelModel = new List<SearchPanelModel>();

                    LoadDepartment();
                    LoadWarehouse();
                    LoadStatus();
                    LoadAdjustmentStatus();

                    /*__spvm.SearchPanelModel.Add(
                     new SearchPanelModel {
                         pControl = SearchControl.UcList1,
                         pUcList_ItemListName = Lang.txtWarehouse,
                         pVisibility = true,
                         pSeq = 1,
                         pParentPanel = ParentPanel.NormalPanel,
                         pUcList_ItemList = WarehouseLst.ToList(),
                         pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                         pUcList_ShowType = UcListShowType.ComboBox
                     });*/

                    __spvm.SearchPanelModel.Add(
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

                    __spvm.SearchPanelModel.Add(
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
                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.DateTimePeriod,
                        pSeq = 3,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pDatePeriod_txtDatePeriod = Lang.wAdjustDt,
                        pDatePeriod_IsShowDateShift = false,
                        pDatePeriod_IsShowTime = false
                    });
                    __spvm.SearchPanelModel.Add(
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
                    __spvm.SearchPanelModel.Add(
                     new SearchPanelModel {
                         pControl = SearchControl.AgentCode,
                         _pAgentCode_Text = Lang.txtOrderAccount,
                         pSeq = 5,
                         pVisibility = true,
                         pParentPanel = ParentPanel.NormalPanel
                     });

                    __spvm.SearchPanelModel.Add(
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
                }
                return __spvm;
            }
        }

        #endregion

        #region UcPagerVM
        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    LoadData();
                    break;
            }
        }


        #endregion

        #region Del Record
        private void DelRecord(object pRecord) {
            IsBusy = true;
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

                SetStockAdjustmentRp _setRp = __repository.SetStockAdjustment(_setRt);

                if (!_setRp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Stock Adjustment - Delete", ParamIn.bActionType.ToString(), _setRp.msg));
                } else {
                    ShowMessage(DialogType.Information, Lang.Msg_DelSuccess);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Stock Adjustment - Delete", ex.Message));
            } finally {
                IsBusy = false;
            }
        }
        #endregion

        #region SPVM
        private void UcList4VM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            try {
                LoadWarehouse((sender as UcListViewModel).SelectedValue);
                __spvm.UcList5VM.ItemList = WarehouseLst.OrderBy(ob => ob.Title).ToList();
                __spvm.RefreshLayout();
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }
        #endregion
    }
}
