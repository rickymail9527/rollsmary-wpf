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
using System.Windows.Controls;
using System.Windows.Input;

namespace CRM.Inventory.ViewModel {
    class PurchaseLstViewModel : ViewModelBase {

        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__UcPagerVM != null) {
                __UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                __UcPagerVM.Cleanup();
            }
            if (__spvm != null) {
                __spvm.UcList6VM.PropertyChanged -= UcList6VM_PropertyChanged;
                __spvm.Cleanup();
            }

            base.Cleanup();

            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PurchaseLstViewModel>(TypeKey);
            /**************************************************************/
        }

        #region private properties
        private IInventoryRepository __repository;

        private string __lotNoKey = "";
        private string __vendorKey = "";
        private string __warehouseKey = "";
        private string __categoryKey = "";
        private string __agentCodeKey = "";
        private DateTime? __fromDate;
        private DateTime? __toDate;
        private string __purchaseStatusKey = "";
        private string __statusKey = "";
        private string __departmentKey = "";
        private List<MultipleSelection<long>> __warehouseRidXMLKeys;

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

        public PurchaseLstViewModel(IInventoryRepository pRepository) {
            __repository = pRepository;
        }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.PURCHASELST;
            ModuleTitle = "PURCHASELST";
            TitleName = Lang.txtPurchaseLst;
            base.Set_ViewModel();
        }

        public override void Preload() {
            //Set_CommandEnable(CommandLst.SearchCommand, true);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            //Set_CommandEnable(CommandLst.AddCommand, true);
            Set_CommandEnable(CommandLst.SaveCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            __spvm.UcList5VM.SelectedValue = "A";
            __statusKey = "A";
            __fromDate = (__spvm.UcDateTimePeriodVM != null) ? __spvm.UcDateTimePeriodVM.wFmDate : null;
            __toDate = (__spvm.UcDateTimePeriodVM != null) ? __spvm.UcDateTimePeriodVM.wToDate : null;

            __spvm.UcList6VM.PropertyChanged -= UcList6VM_PropertyChanged;
            __spvm.UcList6VM.PropertyChanged += UcList6VM_PropertyChanged;
            __spvm.UcList6VM.SelectedValue = LoginInfo.wDept;
            __departmentKey = LoginInfo.wDept;


            //LoadData();
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        public override void Run_ListViewExportAllCommand(object pListView) {
            this.IsBusy = true;

            var list = this.LoadData(1, int.MaxValue);
            if (list?.Any() == true) {
                ExportToExcel.ExportFromListView<GetPurchaseLstResult>(pListView as ListView, list);
            }

            base.Run_ListViewExportAllCommand(pListView);

            this.IsBusy = false;
        }

        #region Command
        public override void Run_ResetCommand() {
            if (__spvm != null) {
                __spvm.Reset();
            }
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

        private void GetFilterResult(bool pIsInit) {
            __lotNoKey = "";
            __vendorKey = "";
            __warehouseKey = "";
            __categoryKey = "";
            __agentCodeKey = "";
            __fromDate = null;
            __toDate = null;
            __purchaseStatusKey = "";
            //__spvm.UcList5VM.SelectedValue = "A";
            __statusKey = "A";
            __departmentKey = "";
            __warehouseRidXMLKeys = new List<MultipleSelection<long>>();

            if (!pIsInit) {
                __lotNoKey = __spvm.wText1;
                __vendorKey = __spvm.UcList1VM.Key;
                // __warehouseKey = __spvm.UcList2VM.Key;
                __categoryKey = __spvm.UcList3VM.Key;
                __agentCodeKey = Convert.ToString(string.IsNullOrEmpty(__spvm.UcAgentCodeVM.wAgentCodeIn) ? "" : __spvm.UcAgentCodeVM.wAgentCodeIn);
                __fromDate = (__spvm.UcDateTimePeriodVM != null) ? __spvm.UcDateTimePeriodVM.wFmDate : null;
                __toDate = (__spvm.UcDateTimePeriodVM != null) ? __spvm.UcDateTimePeriodVM.wToDate : null;
                __purchaseStatusKey = __spvm.UcList4VM.Key;
                __statusKey = __spvm.UcList5VM?.Key ?? __statusKey;
                __departmentKey = __spvm.UcList6VM.Key;
                __spvm.UcList7VM.ItemList.Where(obj => obj.IsSelected == true && obj.Key != "").ToList().ForEach(obj => { __warehouseRidXMLKeys.Add(new MultipleSelection<long>() { SelectionItem = long.Parse(obj.Key) }); });
            }
        }


        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.PURCHASELST };
            CreatePopup(typeof(PurchaseDtlView), "", _param, true, ActionType.INSERT);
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
            GetPurchaseLstResult result = pRecord as GetPurchaseLstResult;
            ModelBase _param = new ModelBase() { bRowID = result.RowID, bData = result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.PURCHASELST };
            CreatePopup(typeof(PurchaseDtlView), "", _param, true, ActionType.UPDATE);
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

        #region Data Binding  
        private ObservableCollection<GetPurchaseLstResult> __PurchaseLstData;
        public ObservableCollection<GetPurchaseLstResult> PurchaseLstData {
            get { return __PurchaseLstData; }
            set {
                Set(() => PurchaseLstData, ref __PurchaseLstData, value);
                RaisePropertyChanged("PurchaseLstData");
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

        private ObservableCollection<Option> __purchasestatusLst;
        public ObservableCollection<Option> PurchaseStatusLst {
            get { return this.__purchasestatusLst; }
            set {
                Set(() => PurchaseStatusLst, ref __purchasestatusLst, value);
                RaisePropertyChanged("PurchaseStatusLst");
            }
        }

        private ObservableCollection<Option> __purchasetypeLst;
        public ObservableCollection<Option> PurchaseTypeLst {
            get { return this.__purchasetypeLst; }
            set {
                Set(() => PurchaseTypeLst, ref __purchasetypeLst, value);
                RaisePropertyChanged("PurchaseTypeLst");
            }
        }

        private ObservableCollection<Option> __vendorLst;
        public ObservableCollection<Option> VendorLst {
            get { return this.__vendorLst; }
            set {
                Set(() => VendorLst, ref __vendorLst, value);
                RaisePropertyChanged("VendorLst");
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
        private ObservableCollection<Option> __categoryLst;
        public ObservableCollection<Option> CategoryLst {
            get { return this.__categoryLst; }
            set {
                Set(() => CategoryLst, ref __categoryLst, value);
                RaisePropertyChanged("CategoryLst");
            }
        }

        private ObservableCollection<Option> __purchaseLst;
        public ObservableCollection<Option> PurchaseLst {
            get { return this.__purchaseLst; }
            set {
                Set(() => PurchaseLst, ref __purchaseLst, value);
                RaisePropertyChanged("PurchaseLst");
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

        private void LoadData() {
            this.IsBusy = true;

            var list = this.LoadData(__UcPagerVM.PageNum, __UcPagerVM.PageSize);
            if (list?.Any() == true) {
                PurchaseLstData = new ObservableCollection<GetPurchaseLstResult>(list);
                PurchaseLstData.Foreach(item => item.wIsAllowDel = ((item.wStatus != 'A' || item.wPurchaseStatus == "COMPLETE" || !WarehouseLstResultByLoginData.Where(q => q.RowID == item.wInWarehouseRid).Any()) ? false : true));
                __UcPagerVM.RecordCount = PurchaseLstData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                if (__spvm != null) {
                    __spvm.ShowShortSearchPanel();
                }
            } else {
                if (PurchaseLstData != null)
                    PurchaseLstData.Clear();

                __UcPagerVM.RecordCount = 0;
            }

            this.IsBusy = false;
        }

        private GetPurchaseLstResult[] LoadData(int pageNum, int pageSize) {

            try {

                GetPurchaseLstRt _rt = new GetPurchaseLstRt() {
                    pLotNo = string.IsNullOrEmpty(__lotNoKey) ? "" : __lotNoKey,
                    pVendorRid = string.IsNullOrEmpty(__vendorKey) ? 0 : Convert.ToInt64(__vendorKey),
                    pWarehouseRid = string.IsNullOrEmpty(__warehouseKey) ? 0 : Convert.ToInt64(__warehouseKey),
                    pCategoryRid = string.IsNullOrEmpty(__categoryKey) ? 0 : Convert.ToInt64(__categoryKey),
                    pAgentCodeIn = __agentCodeKey,
                    pFromDt = __fromDate,
                    pToDt = __toDate,
                    pPurchaseStatus = string.IsNullOrEmpty(__purchaseStatusKey) ? "" : __purchaseStatusKey,
                    pDepartmentCode = string.IsNullOrEmpty(__departmentKey) ? "" : __departmentKey,
                    pWarehouseRidXML = __warehouseRidXMLKeys == null ? null : __warehouseRidXMLKeys.ToArray(),
                    pLang = LoginInfo.wUsrSysLang,
                    pStatus = string.IsNullOrEmpty(__statusKey) ? ' ' : Convert.ToChar(__statusKey),
                    pPageNum = pageNum,
                    pPageSize = pageSize,
                    bIp = LoginInfo.wCurrentIp
                };
                GetPurchaseLstRp _u = __repository.GetPurchaseLst(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {

                        // Merge with Vendor, type, Purchase type and Warehouse List                         
                        _u.wLst.ToList().ForEach(fe => fe.wLotNoDisplay = fe.wLotNo.Substring(fe.wLotNo.IndexOf('-') + 1, fe.wLotNo.Length - fe.wLotNo.IndexOf('-') - 1));
                        _u.wLst.ToList().ForEach(fe => fe.wVendorName = VendorLst.Where(v => v.Key == Convert.ToString(fe.wVendorRid)).Select(s => s.Title).FirstOrDefault() ?? "");
                        _u.wLst.ToList().ForEach(fe => fe.wInWarehouseName = WarehouseLst.Where(v => v.Key == Convert.ToString(fe.wInWarehouseRid)).Select(s => s.Title).FirstOrDefault() ?? "");
                        _u.wLst.ToList().ForEach(fe => fe.wPurchaseTypeName = PurchaseTypeLst.Where(v => v.Key == fe.wType).Select(s => s.Title).FirstOrDefault() ?? "");
                        _u.wLst.ToList().ForEach(fe => fe.wPurchaseStatusName = PurchaseStatusLst.Where(v => v.Key == fe.wPurchaseStatus).Select(s => s.Title).FirstOrDefault() ?? "");

                        GetPurchaseLstResult[] _lst = _u.wLst;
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

        private void LoadPurchaseStatus() {
            IsBusy = true;
            try {
                string _scopeType = "STATE";
                string _processType = "INVENTORY_PURCHASE";
                ObservableCollection<Option> _lst = new ObservableCollection<Option>();
                GetProcessLstRp _rp = __repository.GetProcessLst(new GetProcessLstRt() { pScopeType = _scopeType, pProcessType = _processType, bIp = LoginInfo.wCurrentIp });

                _lst.Add(new Option { Title = Lang.txtAll, Key = "" });
                if (_rp != null && _rp.wLst.Count() > 0) {
                    foreach (var result in _rp.wLst.GroupBy(x => x.wCurrectStepValue).Select(x => new { wCurrectStepValue = x.Key }).ToList()) {
                        //_lst.Add(new Option { Title = RollsMary.Share.Utils.GetLangByKey(_processType + "_" + result.wCurrectStepValue), Key = result.wCurrectStepValue });
                        _lst.Add(new Option { Title = SysInfo.mCRMDBLookup.Where(x => x.wType.Equals(_processType) && x.wCode.Equals(result.wCurrectStepValue)).FirstOrDefault().wTitle, Key = result.wCurrectStepValue });
                    }
                }
                PurchaseStatusLst = _lst;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }
        private void LoadPurchaseType() {
            IsBusy = true;
            try {
                ObservableCollection<Option> _lst = new ObservableCollection<Option>();
                _lst.Add(new Option { Title = Lang.txtAll, Key = "" });
                if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                    foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "PURCHASE_TYPE").ToList())
                        _lst.Add(new Option { Title = result.wTitle, Key = result.wCode.ToString() });
                }
                PurchaseTypeLst = _lst;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadVendor() {
            IsBusy = true;
            try {
                ObservableCollection<Option> _lst = new ObservableCollection<Option>();
                _lst.Add(new Option { Title = Lang.txtAll, Key = "" });

                GetVendorLstRp _rp = __repository.GetVendorLst(new GetVendorLstRt() { pName = "", pTel = "", pStatus = ' ', pPageNum = 1, pPageSize = 9999, bIp = LoginInfo.wCurrentIp });
                if (_rp != null && _rp.wLst.Count() > 0) {
                    foreach (GetVendorLstResult result in _rp.wLst.ToList())
                        _lst.Add(new Option { Title = (LoginInfo.wUsrSysLang == "zh-TW" ? result.wCName : result.wEName), Key = result.RowID.ToString() });
                }
                VendorLst = _lst;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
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
                    _warehouseLst.Add(new Option { Title = Lang.All, Key = "" });
                    WarehouseLstResultByLoginData = new List<GetWarehouseLstResult>();
                }
                WarehouseLst = _warehouseLst;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
            /* IsBusy = true;
             try {
                 ObservableCollection<Option> _lst = new ObservableCollection<Option>();
                 _lst.Add(new Option { Title = Lang.txtAll, Key = "" });
                 GetWarehouseLstRp _rp = __repository.GetWarehouseLst(new GetWarehouseLstRt() { pRowID = 0, pName = "", pDepartmentCode = "", pCounterRid = 0, pIsDefault = ' ', pWarehouseRidXML = null, pStatus = ' ', pPageNum = 1, pPageSize = 9999 });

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
             }*/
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
        private void LoadCategory() {
            IsBusy = true;
            try {
                ObservableCollection<Option> _lst = new ObservableCollection<Option>();
                _lst.Add(new Option { Title = Lang.txtAll, Key = "" });
                GetItemCategoryLstRp _rp = __repository.GetItemCategoryLst(new GetItemCategoryLstRt() { pName = "", pStatus = ' ', pPageNum = 1, pPageSize = 99999, bIp = LoginInfo.wCurrentIp });

                if (_rp != null && _rp.wLst.Count() > 0) {
                    foreach (GetItemCategoryLstResult result in _rp.wLst.ToList())
                        _lst.Add(new Option { Title = (LoginInfo.wUsrSysLang == "zh-TW" ? result.wCName : result.wEName), Key = result.RowID.ToString() });
                }
                CategoryLst = _lst;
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

                    LoadStatus();
                    LoadVendor();
                    LoadDepartment();
                    LoadWarehouse();
                    LoadCategory();
                    LoadPurchaseStatus();
                    LoadPurchaseType();

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pControl = SearchControl.Text1,
                            pSeq = 1,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pText_Text = Lang.wLotNo
                        });
                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pControl = SearchControl.UcList1,
                            pUcList_ItemListName = Lang.wVendorName,
                            pVisibility = true,
                            pSeq = 2,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = VendorLst?.ToList() ?? new List<Option>(),
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    /*__spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pControl = SearchControl.UcList2,
                            pUcList_ItemListName = Lang.wInWarehouse,
                            pVisibility = true,
                            pSeq = 3,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = WarehouseLst.ToList(),
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });*/

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pControl = SearchControl.UcList6,
                            pUcList_ItemListName = Lang.wDepartment,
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
                       pControl = SearchControl.UcList7,
                       pSeq = 4,
                       pVisibility = true,
                       pParentPanel = ParentPanel.NormalPanel,
                       pUcList_ItemList = WarehouseLst?.ToList() ?? new List<Option>(),
                       pUcList_ItemListName = Lang.txtWarehouse,
                       pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Multiple,
                       pUcList_ShowType = UcListShowType.ListBox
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
                          pUcList_ItemListName = Lang.txtItemCategory,
                          pVisibility = true,
                          pSeq = 6,
                          pParentPanel = ParentPanel.NormalPanel,
                          pUcList_ItemList = CategoryLst?.ToList() ?? new List<Option>(),
                          pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                          pUcList_ShowType = UcListShowType.ComboBox
                      });
                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pControl = SearchControl.DateTimePeriod,
                            pSeq = 7,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pDatePeriod_txtDatePeriod = Lang.wTime,
                            pDatePeriod_IsShowDateShift = false,
                            pDatePeriod_IsShowTime = false
                        });
                    __spvm.SearchPanelModel.Add(
                         new SearchPanelModel {
                             pControl = SearchControl.UcList4,
                             pUcList_ItemListName = Lang.wPurchaseStatus,
                             pVisibility = true,
                             pSeq = 8,
                             pParentPanel = ParentPanel.NormalPanel,
                             pUcList_ItemList = PurchaseStatusLst?.ToList() ?? new List<Option>(),
                             pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                             pUcList_ShowType = UcListShowType.ComboBox
                         });

                    __spvm.SearchPanelModel.Add(
                         new SearchPanelModel {
                             pControl = SearchControl.UcList5,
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

        #region Del Record
        private void DelRecord(object pRecord) {
            IsBusy = true;
            try {

                GetPurchaseLstResult _result = pRecord as GetPurchaseLstResult;
                _result.wUpdBy = (long)base.UpdateUserRid;
                _result.RecordState = "D";

                SetPurchaseRt _setRt = new SetPurchaseRt();
                GetPurchaseResult[] _lst = new GetPurchaseResult[1];
                _lst[0] = Utils.CastWithPropertyNames<GetPurchaseResult>(_result);
                _setRt.pLst = _lst;
                _setRt.bMainCompNo = LoginInfo.wCompMainNo;
                _setRt.bIp = LoginInfo.wCurrentIp;
                SetPurchaseRp _setRp = __repository.SetPurchase(_setRt);

                if (!_setRp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Purchase - Delete", ParamIn.bActionType.ToString(), _setRp.msg));
                } else {
                    ShowMessage(DialogType.Information, Lang.Msg_DelSuccess);
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Purchase - Delete", ex.Message));
            } finally {
                IsBusy = false;
            }
        }
        #endregion

        #region SPVM
        private void UcList6VM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            try {
                LoadWarehouse((sender as UcListViewModel).SelectedValue);
                __spvm.UcList7VM.ItemList = WarehouseLst.OrderBy(ob => ob.Title).ToList();
                __spvm.RefreshLayout();
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }
        #endregion
    }
}
