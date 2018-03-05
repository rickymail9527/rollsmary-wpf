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
    class StockMovementLstViewModel : ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__UcPagerVM != null) {
                __UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                __UcPagerVM.Cleanup();
            }
            if (__spvm != null) {
                __spvm.UcList5VM.PropertyChanged -= UcList5VM_PropertyChanged;
                __spvm.UcList7VM.PropertyChanged -= UcList7VM_PropertyChanged;
                __spvm.Cleanup();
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
                    //__UcPagerVM.PageSize = 999;
                    __UcPagerVM.PageNum = 1;
                    __UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return __UcPagerVM;
            }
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
            //Set_CommandEnable(CommandLst.SearchCommand, true);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            //Set_CommandEnable(CommandLst.AddCommand, true);
            Set_CommandEnable(CommandLst.SaveCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);

            __spvm.UcDateTimePeriod2VM.wFmDate = null;
            __spvm.UcDateTimePeriod2VM.wToDate = null;
            __InFromDt = null;
            __InToDt = null;
            __spvm.UcList4VM.SelectedValue = "A";
            __statusKey = "A";

            __spvm.UcList5VM.PropertyChanged -= UcList5VM_PropertyChanged;
            __spvm.UcList5VM.PropertyChanged += UcList5VM_PropertyChanged;
            __spvm.UcList5VM.SelectedValue = LoginInfo.wDept;
            __outdepartmentKey = LoginInfo.wDept;

            __spvm.UcList7VM.PropertyChanged -= UcList7VM_PropertyChanged;
            __spvm.UcList7VM.PropertyChanged += UcList7VM_PropertyChanged;
            __spvm.UcList7VM.SelectedValue = LoginInfo.wDept;
            __indepartmentKey = LoginInfo.wDept;

            //LoadData();
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        #region Command
        public override void Run_ResetCommand() {
            if (__spvm != null) {
                __spvm.Reset();
            }

            __spvm.UcList4VM.SelectedValue = "A";

            GetFilterResult(true);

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
            ModelBase _param = new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.STOCKMOVEMENTLST };
            CreatePopup(typeof(StockMovementDtlView), "", _param, true, ActionType.INSERT);
            LoadData();
            base.Run_AddCommand();
        }

        public async override void Run_ListViewExportAllCommand(object pListView) {
            this.IsBusy = true;
            var list = await this.LoadData(1, int.MaxValue);

            if (list?.Any() == true) {
                ExportToExcel.ExportFromListView<GetStockMovementLstResult>(pListView as ListView, list);
            }
            base.Run_ListViewExportAllCommand(pListView);

            this.IsBusy = false;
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
            GetStockMovementLstResult result = pRecord as GetStockMovementLstResult;
            ModelBase _param = new ModelBase() { bRowID = result.RowID, bData = result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.STOCKMOVEMENTLST };
            CreatePopup(typeof(StockMovementDtlView), "", _param, true, ActionType.UPDATE);
            LoadData();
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

        #region Data Binding  
        private ObservableCollection<GetStockMovementLstResult> __StockMovementLstData;
        public ObservableCollection<GetStockMovementLstResult> StockMovementLstData {
            get { return __StockMovementLstData; }
            set {
                Set(() => StockMovementLstData, ref __StockMovementLstData, value);
                RaisePropertyChanged("StockMovementLstData");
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

        private ObservableCollection<Option> __warehouseLst;
        public ObservableCollection<Option> WarehouseLst {
            get { return this.__warehouseLst; }
            set {
                Set(() => WarehouseLst, ref __warehouseLst, value);
                RaisePropertyChanged("WarehousLst");
            }
        }

        private ObservableCollection<Option> __inwarehouseLst;
        public ObservableCollection<Option> InWarehouseLst {
            get { return this.__inwarehouseLst; }
            set {
                Set(() => InWarehouseLst, ref __inwarehouseLst, value);
                RaisePropertyChanged("InWarehousLst");
            }
        }

        private ObservableCollection<Option> __outwarehouseLst;
        public ObservableCollection<Option> OutWarehouseLst {
            get { return this.__outwarehouseLst; }
            set {
                Set(() => OutWarehouseLst, ref __outwarehouseLst, value);
                RaisePropertyChanged("OutWarehousLst");
            }
        }

        private ObservableCollection<Option> __StockMovementLst;
        public ObservableCollection<Option> StockMovementLst {
            get { return this.__StockMovementLst; }
            set {
                Set(() => StockMovementLst, ref __StockMovementLst, value);
                RaisePropertyChanged("StockMovementLst");
            }
        }
        private ObservableCollection<Option> __MovementStatusLst;
        public ObservableCollection<Option> MovementStatusLst {
            get { return this.__MovementStatusLst; }
            set {
                Set(() => MovementStatusLst, ref __MovementStatusLst, value);
                RaisePropertyChanged("MovementStatusLst");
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
                StockMovementLstData = new ObservableCollection<GetStockMovementLstResult>(list);
                //出貨和入貨狀態 都不能刪除record
                StockMovementLstData.Foreach(fe => fe.wIsAllowDel = (fe.wMovementStatus == "STOCK_IN" || fe.wMovementStatus == "STOCK_OUT") ? false : ((fe.wStatus != 'A' || !WarehouseLstResultByLoginData.Where(q => q.RowID == fe.wOutWarehouseRid).Any()) ? false : true));

                __UcPagerVM.RecordCount = StockMovementLstData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                if (__spvm != null) {
                    __spvm.ShowShortSearchPanel();
                }
            } else {
                if (StockMovementLstData != null)
                    StockMovementLstData.Clear();

                __UcPagerVM.RecordCount = 0;
            }
            this.IsBusy = false;
        }

        private async Task<GetStockMovementLstResult[]> LoadData(int pageNum, int pageSize) {
            try {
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
                GetStockMovementLstRp _u = await __repository.GetStockMovementLstAsync(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {

                        // Merge with Vendor, type, StockMovement type and Warehouse List                        
                        _u.wLst.ToList().ForEach(fe => fe.wInWarehouseName = WarehouseLst.Where(v => v.Key == Convert.ToString(fe.wInWarehouseRid)).Select(s => s.Title).FirstOrDefault() ?? "");
                        _u.wLst.ToList().ForEach(fe => fe.wOutWarehouseName = WarehouseLst.Where(v => v.Key == Convert.ToString(fe.wOutWarehouseRid)).Select(s => s.Title).FirstOrDefault() ?? "");
                        _u.wLst.ToList().ForEach(fe => fe.wMovementStatusName = MovementStatusLst.Where(v => v.Key == fe.wMovementStatus).Select(s => s.Title).FirstOrDefault() ?? "");
                        GetStockMovementLstResult[] _lst = _u.wLst;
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


        private void LoadWarehouse() {
            IsBusy = true;
            try {
                ObservableCollection<Option> _lst = new ObservableCollection<Option>();
                _lst.Add(new Option { Title = Lang.txtAll, Key = "" });
                WarehouseLstResultByLoginData = new List<GetWarehouseLstResult>();
                GetWarehouseLstRp _rp = __repository.GetWarehouseLst(new GetWarehouseLstRt() { pRowID = 0, pName = "", pDepartmentCode = "", pCounterRid = 0, pIsDefault = ' ', pWarehouseRidXML = null, pStatus = ' ', pPageNum = 1, pPageSize = 9999, bIp = LoginInfo.wCurrentIp });
                if (_rp != null && _rp.wLst.Count() > 0) {
                    foreach (GetWarehouseLstResult result in _rp.wLst.ToList())
                        _lst.Add(new Option { Title = (LoginInfo.wUsrSysLang == "zh-TW" ? result.wCName : result.wEName), Key = result.RowID.ToString() });

                    WarehouseLstResultByLoginData = _rp.wLst.Where(s => s.wDepartmentCode == LoginInfo.wDept && s.wStatus == 'A').ToList();
                }
                WarehouseLst = _lst;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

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

        private void LoadInWarehouse(string pDeptCd = "") {
            IsBusy = true;
            try {
                DataList<Option> _warehouseLst = new DataList<Option>();
                if (!string.IsNullOrEmpty(pDeptCd)) {
                    GetWarehouseLstRp _rp = __repository.GetWarehouseLst(new GetWarehouseLstRt() { pRowID = 0, pName = "", pDepartmentCode = pDeptCd, pCounterRid = 0, pIsDefault = ' ', pWarehouseRidXML = null, pStatus = ' ', pPageNum = 1, pPageSize = int.MaxValue, bIp = LoginInfo.wCurrentIp });
                    foreach (GetWarehouseLstResult _result in _rp.wLst.ToList()) {
                        _warehouseLst.Add(new Option { Title = LoginInfo.wUsrSysLang.ToLower() == "en-gb" ? _result.wEName : _result.wCName, Key = _result.RowID.ToString() });
                    }
                } else {
                    _warehouseLst.Add(new Option { Title = Lang.All, Key = "" });
                }
                InWarehouseLst = _warehouseLst;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadOutWarehouse(string pDeptCd = "") {
            IsBusy = true;
            try {
                DataList<Option> _warehouseLst = new DataList<Option>();
                if (!string.IsNullOrEmpty(pDeptCd)) {
                    GetWarehouseLstRp _rp = __repository.GetWarehouseLst(new GetWarehouseLstRt() { pRowID = 0, pName = "", pDepartmentCode = pDeptCd, pCounterRid = 0, pIsDefault = ' ', pWarehouseRidXML = null, pStatus = ' ', pPageNum = 1, pPageSize = int.MaxValue, bIp = LoginInfo.wCurrentIp });
                    foreach (GetWarehouseLstResult _result in _rp.wLst.ToList()) {
                        _warehouseLst.Add(new Option { Title = LoginInfo.wUsrSysLang.ToLower() == "en-gb" ? _result.wEName : _result.wCName, Key = _result.RowID.ToString() });
                    }
                } else {
                    _warehouseLst.Add(new Option { Title = Lang.All, Key = "" });
                }
                OutWarehouseLst = _warehouseLst;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadMovementStatus() {
            IsBusy = true;
            try {
                string _scopeType = "STATE";
                string _processType = "INVENTORY_MOVEMENT";
                ObservableCollection<Option> _lst = new ObservableCollection<Option>();
                GetProcessLstRp _rp = __repository.GetProcessLst(new GetProcessLstRt() { pScopeType = _scopeType, pProcessType = _processType, bIp = LoginInfo.wCurrentIp });

                _lst.Add(new Option { Title = Lang.txtAll, Key = "" });
                if (_rp != null && _rp.wLst.Count() > 0) {
                    foreach (var result in _rp.wLst.GroupBy(x => x.wCurrectStepValue).Select(x => new { wCurrectStepValue = x.Key }).ToList()) {
                        //_lst.Add(new Option { Title = RollsMary.Share.Utils.GetLangByKey(_processType + "_" + result.wCurrectStepValue), Key = result.wCurrectStepValue });
                        _lst.Add(new Option { Title = SysInfo.mCRMDBLookup.Where(x => x.wType.Equals(_processType) && x.wCode.Equals(result.wCurrectStepValue)).FirstOrDefault().wTitle, Key = result.wCurrectStepValue });
                    }
                }
                MovementStatusLst = _lst;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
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
                //__warehouseOutKey = __spvm.UcList1VM.Key;
                //__warehouseInKey = __spvm.UcList2VM.Key;
                __OutFromDt = (__spvm.UcDateTimePeriodVM != null) ? __spvm.UcDateTimePeriodVM.wFmDate : null;
                __OutToDt = (__spvm.UcDateTimePeriodVM != null) ? __spvm.UcDateTimePeriodVM.wToDate : null;
                __InFromDt = (__spvm.UcDateTimePeriod2VM != null) ? __spvm.UcDateTimePeriod2VM.wFmDate : null;
                __InToDt = (__spvm.UcDateTimePeriod2VM != null) ? __spvm.UcDateTimePeriod2VM.wToDate : null;
                __movementstatusKey = __spvm.UcList3VM.Key;
                __agentCodeKey = Convert.ToString(string.IsNullOrEmpty(__spvm.UcAgentCodeVM.wAgentCodeIn) ? "" : __spvm.UcAgentCodeVM.wAgentCodeIn);
                __statusKey = __spvm.UcList4VM.Key;
                __outdepartmentKey = __spvm.UcList5VM.Key;
                __spvm.UcList6VM.ItemList.Where(obj => obj.IsSelected == true && obj.Key != "").ToList().ForEach(obj => { __outwarehouseRidXMLKeys.Add(new MultipleSelection<long>() { SelectionItem = long.Parse(obj.Key) }); });
                __indepartmentKey = __spvm.UcList7VM.Key;
                __spvm.UcList8VM.ItemList.Where(obj => obj.IsSelected == true && obj.Key != "").ToList().ForEach(obj => { __inwarehouseRidXMLKeys.Add(new MultipleSelection<long>() { SelectionItem = long.Parse(obj.Key) }); });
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
                    LoadMovementStatus();
                    LoadStatus();
                    LoadDepartment();
                    LoadWarehouse();
                    LoadOutWarehouse();
                    LoadInWarehouse();
                    /*__spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pControl = SearchControl.UcList1,
                            pUcList_ItemListName = Lang.wOutWarehouse,
                            pVisibility = true,
                            pSeq = 1,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = WarehouseLst.ToList(),
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });*/
                    __spvm.SearchPanelModel.Add(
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

                    __spvm.SearchPanelModel.Add(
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

                    __spvm.SearchPanelModel.Add(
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

                    __spvm.SearchPanelModel.Add(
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

                    /*__spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pControl = SearchControl.UcList2,
                            pUcList_ItemListName = Lang.wInWarehouse,
                            pVisibility = true,
                            pSeq = 4,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = WarehouseLst.ToList(),
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });
                        */
                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pControl = SearchControl.DateTimePeriod,
                            pSeq = 5,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pDatePeriod_txtDatePeriod = Lang.wOutStockDt,
                            pDatePeriod_IsShowDateShift = false,
                            pDatePeriod_IsShowTime = false
                        });
                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pControl = SearchControl.DateTimePeriod2,
                            pSeq = 6,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pDatePeriod_txtDatePeriod = Lang.wInStockDt,
                            pDatePeriod_IsShowDateShift = false,
                            pDatePeriod_IsShowTime = false
                        });
                    __spvm.SearchPanelModel.Add(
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
                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pControl = SearchControl.AgentCode,
                            _pAgentCode_Text = Lang.txtOrderAccount,
                            pSeq = 8,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel
                        });
                    __spvm.SearchPanelModel.Add(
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
                GetStockMovementLstResult _result = pRecord as GetStockMovementLstResult;
                _result.wUpdBy = (long)base.UpdateUserRid;
                _result.RecordState = "D";

                SetStockMovementRt _setRt = new SetStockMovementRt();
                GetStockMovementResult[] _lst = new GetStockMovementResult[1];
                _lst[0] = Utils.CastWithPropertyNames<GetStockMovementResult>(_result);
                _setRt.pLst = _lst;
                _setRt.bMainCompNo = LoginInfo.wCompMainNo;
                _setRt.bIp = LoginInfo.wCurrentIp;

                SetStockMovementRp _setRp = __repository.SetStockMovement(_setRt);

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
        private void UcList5VM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            try {
                LoadOutWarehouse((sender as UcListViewModel).SelectedValue);
                __spvm.UcList6VM.ItemList = OutWarehouseLst.OrderBy(ob => ob.Title).ToList();
                __spvm.RefreshLayout();
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        private void UcList7VM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            try {
                LoadInWarehouse((sender as UcListViewModel).SelectedValue);
                __spvm.UcList8VM.ItemList = InWarehouseLst.OrderBy(ob => ob.Title).ToList();
                __spvm.RefreshLayout();
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }
        #endregion
    }
}
