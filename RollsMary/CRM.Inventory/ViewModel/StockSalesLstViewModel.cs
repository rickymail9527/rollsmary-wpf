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
    class StockSalesLstViewModel : ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__UcPagerVM != null) {
                __UcPagerVM.PropertyChanged -= UcPagerVM_PropertyChanged;
                __UcPagerVM.Cleanup();
            }

            if (SearchPanelVM != null) {
                SearchPanelVM.UcList4VM.PropertyChanged -= UcList4VM_PropertyChanged;
                SearchPanelVM.Cleanup();
            }
            base.Cleanup();

            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<StockSalesLstViewModel>(TypeKey);
            /**************************************************************/
        }

        #region private properties
        private IInventoryRepository __repository;
        private string __warehouseKey = "";
        private string __refnoKey = "";
        private string __agentCodeKey = "";
        private DateTime? __fromDate;
        private DateTime? __toDate;
        private DateTime? __pickupFromDt;
        private DateTime? __pickupToDt;
        private string __salesStatusKey = "";
        private string __statusKey = "";
        private string __borrowGoodsKey = "";
        private string __departmentKey = "";
        private List<MultipleSelection<long>> __warehouseRidXMLKeys;
        #endregion private properties

        #region properties   
        private UcPagerViewModel __UcPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (__UcPagerVM == null) {
                    __UcPagerVM = new UcPagerViewModel();
                    __UcPagerVM.PageNum = 1;
                    __UcPagerVM.PropertyChanged += UcPagerVM_PropertyChanged;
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

        private ObservableCollection<GetStockSalesLstResult> __stockSalesLst;
        public ObservableCollection<GetStockSalesLstResult> StockSalesLst {
            get { return __stockSalesLst; }
            set { Set(() => StockSalesLst, ref __stockSalesLst, value); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }

        private ObservableCollection<Option> __borrowGoodsLst;
        public ObservableCollection<Option> BorrowGoodsLst {
            get { return __borrowGoodsLst; }
            set { Set(() => BorrowGoodsLst, ref __borrowGoodsLst, value); }
        }

        private ObservableCollection<Option> __WarehouseLst;
        public ObservableCollection<Option> WarehouseLst {
            get { return this.__WarehouseLst; }
            set { Set(() => WarehouseLst, ref __WarehouseLst, value); }
        }

        private ObservableCollection<Option> __salesStatusLst;
        public ObservableCollection<Option> SalesStatusLst {
            get { return this.__salesStatusLst; }
            set { Set(() => SalesStatusLst, ref __salesStatusLst, value); }
        }

        private DataList<Option> __warehouseAllLst;
        public DataList<Option> WarehouseAllLst {
            get { return __warehouseAllLst; }
            set { Set(() => WarehouseAllLst, ref __warehouseAllLst, value); }
        }

        private ObservableCollection<Option> __departmentLst;
        public ObservableCollection<Option> DepartmentLst {
            get { return this.__departmentLst; }
            set { Set(() => DepartmentLst, ref __departmentLst, value); }
        }

        #endregion

        public StockSalesLstViewModel(IInventoryRepository pRepository) {
            __repository = pRepository;
        }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.STOCKSALESLST;
            ModuleTitle = "STOCKSALESLST";
            TitleName = Lang.txtStockSalesLst;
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

            SearchPanelVM.UcList3VM.SelectedValue = "A";
            __statusKey = "A";
            __borrowGoodsKey = "";
            __fromDate = (SearchPanelVM.UcDateTimePeriodVM != null) ? SearchPanelVM.UcDateTimePeriodVM.wFmDate : null;
            __toDate = (SearchPanelVM.UcDateTimePeriodVM != null) ? SearchPanelVM.UcDateTimePeriodVM.wToDate : null;
            __pickupFromDt = (SearchPanelVM.UcDateTimePeriod2VM != null) ? SearchPanelVM.UcDateTimePeriod2VM.wFmDate : null;
            __pickupToDt = (SearchPanelVM.UcDateTimePeriod2VM != null) ? SearchPanelVM.UcDateTimePeriod2VM.wToDate : null;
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
                ObservableCollection<Option> _statusLst = null;
                ObservableCollection<Option> _departmentLst = null;
                ObservableCollection<Option> _salesStatusLst = null;
                DataList<Option> _warehouseLst = null;
                ObservableCollection<Option> _borrowGoodsLst = null;

                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                        () => _statusLst = this.LoadStatus(),
                        () => _departmentLst = this.LoadDepartment(),
                        () => _salesStatusLst = this.LoadSalesStatus(),
                        () => _warehouseLst = this.LoadWarehouse(),
                        () => _borrowGoodsLst = this.LoadBorrowGoods());
                });

                StatusLst = _statusLst;
                DepartmentLst = _departmentLst;
                SalesStatusLst = _salesStatusLst;
                WarehouseAllLst = _warehouseLst;
                BorrowGoodsLst = _borrowGoodsLst;

                this.SearchPanelVM = GetSearchPanelVM();

            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        #region Command
        public override void Run_ResetCommand() {
            SearchPanelVM?.Reset();
            SearchPanelVM.UcList3VM.SelectedValue = "A";
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr = SearchPanelVM.GetSearchStr();
            GetFilterResult(false);
            __UcPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }

        public async override void Run_ListViewExportAllCommand(object pListView) {
            this.IsBusy = true;
            var _rp = await Task.Factory.StartNew(() => this.LoadData(1, int.MaxValue));
            var list = this.LoadDataCallback(_rp);
            if (list?.Length > 0) {
                ExportToExcel.ExportFromListView<GetStockSalesLstResult>(pListView as ListView, list);
            }
            base.Run_ListViewExportAllCommand(pListView);

            this.IsBusy = false;
        }

        public async override void Run_ExportCommand() {
            try {
                this.IsBusy = true;
                GetFilterResult(false);

                var _filterLst = new Dictionary<string, string> {
                    { "pWarehouseRid", __warehouseKey.IsNull("0") },
                    { "pRefNo", __refnoKey },
                    { "pAgentCodeIn", __agentCodeKey },
                    { "pDepartmentCode", __departmentKey },
                    { "pSalesFromDt", __fromDate?.ToString("yyyy-MM-dd HH:mm:ss") },
                    { "pSalesToDt", __toDate?.ToString("yyyy-MM-dd HH:mm:ss") },
                    { "pPickupFromDt", __pickupFromDt?.ToString("yyyy-MM-dd HH:mm:ss") },
                    { "pPickupToDt", __pickupToDt?.ToString("yyyy-MM-dd HH:mm:ss") },
                    { "pSalesStatus", __salesStatusKey },
                    { "pStatus", __statusKey },
                    { "pIsBorrowGoods", __borrowGoodsKey },
                    { "pWarehouseRidXML", __warehouseRidXMLKeys?.Count > 0 ? string.Join(",", __warehouseRidXMLKeys.Select(item => item.SelectionItem)) : null }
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

        public async override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.STOCKSALESLST };
            CreatePopup(typeof(StockSalesDtlView), "", _param, true, ActionType.INSERT);
            this.IsBusy = true;
            await this.LoadData();
            this.IsBusy = false;
            base.Run_AddCommand();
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
            GetStockSalesLstResult result = pRecord as GetStockSalesLstResult;
            ModelBase _param = new ModelBase() { bRowID = result.RowID, bData = result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.STOCKSALESLST };
            CreatePopup(typeof(StockSalesDtlView), "", _param, true, ActionType.UPDATE);
            this.IsBusy = true;
            await this.LoadData();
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
                    await this.DelRecord(pParam.bData);
                    await this.LoadData();
                    this.IsBusy = false;
                    break;
            }
        }
        #endregion    

        #region Function

        private async Task LoadData() {
            try {
                var _rp = await Task.Factory.StartNew(() => this.LoadData(__UcPagerVM.PageNum, __UcPagerVM.PageSize));
                var list = this.LoadDataCallback(_rp);
                if (list?.Length > 0) {
                    StockSalesLst = new ObservableCollection<GetStockSalesLstResult>(list);
                    StockSalesLst.Foreach(fe => {
                        fe.wIsAllowDel = ((fe.wStatus != 'A' || fe.wSalesStatus == "COMPLETE" || !WarehouseAllLst.Where(q => q.Key == fe.wOutWarehouseRid.ToString()).Any()) ? false : true);
                    });

                    __UcPagerVM.RecordCount = StockSalesLst.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                    if (SearchPanelVM != null) {
                        SearchPanelVM.ShowShortSearchPanel();
                    }
                } else {
                    if (StockSalesLst != null)
                        StockSalesLst.Clear();

                    __UcPagerVM.RecordCount = 0;
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
        }

        private GetStockSalesLstRp LoadData(int pageNum, int pageSize) {
            GetStockSalesLstRt _rt = new GetStockSalesLstRt() {
                pWarehouseRid = string.IsNullOrEmpty(__warehouseKey) ? 0 : Convert.ToInt64(__warehouseKey),
                pRefNo = __refnoKey,
                pAgentCodeIn = __agentCodeKey,
                pDepartmentCode = string.IsNullOrEmpty(__departmentKey) ? "" : __departmentKey,
                pWarehouseRidXML = __warehouseRidXMLKeys == null ? null : __warehouseRidXMLKeys.ToArray(),
                pSalesFromDt = __fromDate,
                pSalesToDt = __toDate,
                pPickupFromDt = __pickupFromDt,
                pPickupToDt = __pickupToDt,
                pSalesStatus = string.IsNullOrEmpty(__salesStatusKey) ? "" : __salesStatusKey,
                pLang = LoginInfo.wUsrSysLang,
                pStatus = string.IsNullOrEmpty(__statusKey) ? ' ' : Convert.ToChar(__statusKey),
                pIsBorrowGoods = string.IsNullOrEmpty(__borrowGoodsKey) ? ' ' : Convert.ToChar(__borrowGoodsKey),
                pPageNum = pageNum,
                pPageSize = pageSize,
                bIp = LoginInfo.wCurrentIp
            };
            return __repository.GetStockSalesLst(_rt);
        }

        private GetStockSalesLstResult[] LoadDataCallback(GetStockSalesLstRp _rp) {
            if (_rp?.msg == "OK") {
                if (_rp.wLst?.Length > 0) {
                    // Merge with Sales Status and Warehouse List                                               
                    _rp.wLst.ToList().ForEach(fe => fe.wSalesStatusName = SalesStatusLst.Where(v => v.Key == fe.wSalesStatus).Select(s => s.Title).FirstOrDefault() ?? "");
                    GetStockSalesLstResult[] _lst = _rp.wLst;
                    return _lst;
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp?.msg);
            }
            return null;
        }

        private ObservableCollection<Option> LoadStatus() {
            ObservableCollection<Option> statusList = new ObservableCollection<Option>();
            statusList.Add(new Option { Title = Lang.txtAll, Key = "" });
            if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "COMMON_STATUS"))
                    statusList.Add(new Option { Title = result.wTitle, Key = result.wCode.ToString() });
            }
            return statusList;

        }

        private ObservableCollection<Option> LoadBorrowGoods() {
            ObservableCollection<Option> _borrowGoodsLst = new ObservableCollection<Option>();
            _borrowGoodsLst.Add(new Option { Title = Lang.txtAll, Key = "" });
            _borrowGoodsLst.Add(new Option { Title = Lang.txtStatusYes, Key = "Y" });
            _borrowGoodsLst.Add(new Option { Title = Lang.txtFalse, Key = "N" });
            return _borrowGoodsLst;
        }

        private ObservableCollection<Option> LoadSalesStatus() {
            ObservableCollection<Option> _lst = new ObservableCollection<Option>();
            GetProcessLstRp _rp = __repository.GetProcessLst(new GetProcessLstRt() { pScopeType = "STATE", pProcessType = "INVENTORY_SALES", bIp = LoginInfo.wCurrentIp });

            _lst.Add(new Option { Title = Lang.txtAll, Key = "" });
            if (_rp != null && _rp.wLst.Count() > 0) {
                foreach (var result in _rp.wLst.GroupBy(x => x.wCurrectStepValue).Select(x => new { wCurrectStepValue = x.Key }).ToList()) {
                    _lst.Add(new Option { Title = SysInfo.mCRMDBLookup.Where(x => x.wType.Equals("INVENTORY_SALES") && x.wCode.Equals(result.wCurrectStepValue)).FirstOrDefault().wTitle, Key = result.wCurrectStepValue });
                }
            }
            return _lst;

        }

        private DataList<Option> LoadWarehouse(string pDeptCd = "") {
            DataList<Option> _warehouseLst = new DataList<Option>();
            _warehouseLst.Add(new Option { Title = Lang.All, Key = "", wDescr = "" });
            var _rt = new GetWarehouseLstRt() {
                pRowID = 0,
                pName = "",
                pDepartmentCode = "",
                pCounterRid = 0,
                pIsDefault = ' ',
                pWarehouseRidXML = null,
                pStatus = ' ',
                pPageNum = 1,
                pPageSize = int.MaxValue,
                bIp = LoginInfo.wCurrentIp
            };
            GetWarehouseLstRp _rp = __repository.GetWarehouseLst(_rt);

            foreach (GetWarehouseLstResult _result in _rp?.wLst) {
                _warehouseLst.Add(new Option { Title = LoginInfo.wUsrSysLang.ToLower() == "en-gb" ? _result.wEName : _result.wCName, Key = _result.RowID.ToString(), wDescr = _result.wDepartmentCode });
            }
            return _warehouseLst;
        }

        private ObservableCollection<Option> LoadDepartment() {
            var _departmentLst = new ObservableCollection<Option>();
            _departmentLst.Add(new Option { Title = Lang.txtAll, Key = "" });
            _departmentLst.AddRange(RollsMary.Share.Global.OptionLst.DepartmentLst.OptionsForRealDept);
            return _departmentLst;
        }

        private void GetFilterResult(bool pIsInit) {
            __refnoKey = "";
            __agentCodeKey = "";
            __warehouseKey = "";
            __fromDate = null;
            __toDate = null;
            __pickupFromDt = null;
            __pickupToDt = null;
            __salesStatusKey = "";
            __statusKey = "A";
            __borrowGoodsKey = "";
            __departmentKey = "";
            __warehouseRidXMLKeys = new List<MultipleSelection<long>>();

            if (!pIsInit) {
                __refnoKey = SearchPanelVM.wText1;
                __agentCodeKey = Convert.ToString(string.IsNullOrEmpty(SearchPanelVM.UcAgentCodeVM.wAgentCodeIn) ? "" : SearchPanelVM.UcAgentCodeVM.wAgentCodeIn);
                __fromDate = (SearchPanelVM.UcDateTimePeriodVM != null) ? SearchPanelVM.UcDateTimePeriodVM.wFmDate : null;
                __toDate = (SearchPanelVM.UcDateTimePeriodVM != null) ? SearchPanelVM.UcDateTimePeriodVM.wToDate : null;
                __pickupFromDt = (SearchPanelVM.UcDateTimePeriod2VM != null) ? SearchPanelVM.UcDateTimePeriod2VM.wFmDate : null;
                __pickupToDt = (SearchPanelVM.UcDateTimePeriod2VM != null) ? SearchPanelVM.UcDateTimePeriod2VM.wToDate : null;
                __salesStatusKey = SearchPanelVM.UcList2VM.Key;
                __statusKey = SearchPanelVM.UcList3VM.Key;
                __borrowGoodsKey = SearchPanelVM.UcList6VM.Key;
                __departmentKey = SearchPanelVM.UcList4VM.Key;
                SearchPanelVM.UcList5VM.ItemList.Where(obj => obj.IsSelected == true && obj.Key != "").ToList().ForEach(obj => { __warehouseRidXMLKeys.Add(new MultipleSelection<long>() { SelectionItem = long.Parse(obj.Key) }); });
            }
        }
        #endregion

        #region UC      
        //Search Panel Binding  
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
                    pControl = SearchControl.Text1,
                    pSeq = 3,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pText_Text = Lang.wRefNo
                });

            _spvm.SearchPanelModel.Add(
              new SearchPanelModel {
                  pControl = SearchControl.AgentCode,
                  _pAgentCode_Text = Lang.txtOrderAccount,
                  pSeq = 4,
                  pVisibility = true,
                  pParentPanel = ParentPanel.NormalPanel
              });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pControl = SearchControl.DateTimePeriod,
                    pSeq = 5,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pDatePeriod_txtDatePeriod = Lang.wSalesDateTime,
                    pDatePeriod_IsShowDateShift = false,
                    pDatePeriod_IsShowTime = false
                });

            _spvm.SearchPanelModel.Add(
               new SearchPanelModel {
                   pControl = SearchControl.DateTimePeriod2,
                   pSeq = 6,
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
                     pSeq = 7,
                     pParentPanel = ParentPanel.NormalPanel,
                     pUcList_ItemList = SalesStatusLst?.ToList() ?? new List<Option>(),
                     pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                     pUcList_ShowType = UcListShowType.ComboBox
                 });

            _spvm.SearchPanelModel.Add(
            new SearchPanelModel {
                pControl = SearchControl.UcList6,
                pUcList_ItemListName = Lang.txtBorrowGoods,
                pVisibility = true,
                pSeq = 8,
                pParentPanel = ParentPanel.NormalPanel,
                pUcList_ItemList = BorrowGoodsLst?.ToList() ?? new List<Option>(),
                pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                pUcList_ShowType = UcListShowType.ComboBox
            });

            _spvm.SearchPanelModel.Add(
             new SearchPanelModel {
                 pControl = SearchControl.UcList3,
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
        private async void UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    this.IsBusy = true;
                    await this.LoadData();
                    this.IsBusy = false;
                    break;
            }
        }


        #endregion

        #region Del Record
        private async Task DelRecord(object pRecord) {
            IsBusy = true;
            try {
                GetStockSalesLstResult _result = pRecord as GetStockSalesLstResult;
                _result.wUpdBy = (long)base.UpdateUserRid;
                _result.RecordState = "D";

                SetStockSalesRt _rt = new SetStockSalesRt();
                GetStockSalesResult[] _lst = new GetStockSalesResult[1];
                _lst[0] = Utils.CastWithPropertyNames<GetStockSalesResult>(_result);
                _rt.pLst = _lst;
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.pCompNo = LoginInfo.wCompNo;
                _rt.bIp = LoginInfo.wCurrentIp;

                SetStockSalesRp _setRp = await Task.Factory.StartNew(() => __repository.SetStockSales(_rt));

                if (!_setRp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Stock Sales - Delete", ParamIn.bActionType.ToString(), _setRp.msg));
                } else {
                    ShowMessage(DialogType.Information, Lang.Msg_DelSuccess);
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Stock Sales - Delete", ex.Message));
            } finally {
                IsBusy = false;
            }
        }
        #endregion

        #region SPVM
        private void UcList4VM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            try {
                WarehouseLst = new ObservableCollection<Option>(WarehouseAllLst.Where(item => item.wDescr == (sender as UcListViewModel).SelectedValue));
                SearchPanelVM.UcList5VM.ItemList = WarehouseLst.OrderBy(ob => ob.Title).ToList();
                SearchPanelVM.RefreshLayout();
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }
        #endregion
    }
}
