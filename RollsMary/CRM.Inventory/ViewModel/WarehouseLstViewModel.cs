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
using System.Threading.Tasks;
using System.Windows.Controls;
using System.Windows.Input;

namespace CRM.Inventory.ViewModel {
    class WarehouseLstViewModel : ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__UcPagerVM != null) {
                __UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                __UcPagerVM.Cleanup();
            }
            if (__spvm != null) {
                __spvm.UcList1VM.PropertyChanged -= UcList1VM_PropertyChanged;
                __spvm.Cleanup();
            }
            base.Cleanup();

            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<WarehouseLstViewModel>(TypeKey);
            /**************************************************************/
        }

        #region private properties
        private IInventoryRepository __repository;
        //private string __nonceGuid = Guid.NewGuid().ToString();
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

        public WarehouseLstViewModel(IInventoryRepository pRepository) {
            __repository = pRepository;
        }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.WAREHOUSELST;
            ModuleTitle = "WAREHOUSELST";
            TitleName = Lang.txtWarehouseLst;
            base.Set_ViewModel();
        }

        public override void Preload() {
            //Set_CommandEnable(CommandLst.SearchCommand, true);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            //Set_CommandEnable(CommandLst.AddCommand, true);
            Set_CommandEnable(CommandLst.SaveCommand, false);


            //__statusKey = "A";


            //Avoid repeating property change after StartLoadingCustomQueryView
            __spvm.UcList1VM.PropertyChanged -= UcList1VM_PropertyChanged;
            __spvm.UcList1VM.PropertyChanged += UcList1VM_PropertyChanged;
            __spvm.UcList1VM.SelectedValue = LoginInfo.wDept;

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
            __spvm.UcList2VM.SelectedValue = "A";
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr = __spvm.GetSearchStr();
            GetFilterResult(false);
            SearchStr_Org = __spvm.GetSearchStr();
            __UcPagerVM.PageNum = 1;
            //LoadData();This command is run inside __UcPagerVM Property Changed.
            base.Run_SearchCommand();
        }

        public async override void Real_Run_ListViewExportAllCommand(object pListView) {
            this.IsBusy = true;
            var list = await this.LoadData(1, int.MaxValue);

            if (list?.Any() == true) {
                ExportToExcel.ExportFromListView<GetWarehouseLstResult>(pListView as ListView, list);
            }
            base.Run_ListViewExportAllCommand(pListView);

            this.IsBusy = false;
        }


        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.WAREHOUSELST };
            CreatePopup(typeof(WarehouseDtlView), "", _param, true, ActionType.INSERT);
            Run_Base_Command(CommandLst.SearchCommand);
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
            GetWarehouseLstResult result = pRecord as GetWarehouseLstResult;
            ModelBase _param = new ModelBase() { bRowID = result.RowID, bData = result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.WAREHOUSELST };
            CreatePopup(typeof(WarehouseDtlView), "", _param, true, ActionType.UPDATE);
            LoadData();
        }

        #endregion

        #endregion

        #region Data Binding  
        private ObservableCollection<GetWarehouseLstResult> __WarehouseLstData;
        public ObservableCollection<GetWarehouseLstResult> WarehouseLstData {
            get { return __WarehouseLstData; }
            set {
                Set(() => WarehouseLstData, ref __WarehouseLstData, value);
                RaisePropertyChanged("WarehouseLstData");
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

        private ObservableCollection<Option> __departmentLst;
        public ObservableCollection<Option> DepartmentLst {
            get { return this.__departmentLst; }
            set {
                Set(() => DepartmentLst, ref __departmentLst, value);
                RaisePropertyChanged("DepartmentLst");
            }
        }

        private DataList<Option> __warehouseLst;
        public DataList<Option> WarehouseLst {
            get { return __warehouseLst; }
            set {
                Set(() => WarehouseLst, ref __warehouseLst, value);
            }
        }
        #endregion

        #region Function
        private async void LoadData() {
            this.IsBusy = true;

            var list = await this.LoadData(__UcPagerVM.PageNum, __UcPagerVM.PageSize);
            if (list?.Any() == true) {
                WarehouseLstData = new ObservableCollection<GetWarehouseLstResult>(list);
                __UcPagerVM.RecordCount = WarehouseLstData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                if (__spvm != null) {
                    __spvm.ShowShortSearchPanel();
                }
            } else {
                if (WarehouseLstData != null)
                    WarehouseLstData.Clear();

                __UcPagerVM.RecordCount = 0;
            }

            this.IsBusy = false;
        }
        private async Task<GetWarehouseLstResult[]> LoadData(int pageNum, int pageSize) {
            try {
                GetWarehouseLstRt _rt = new GetWarehouseLstRt() {
                    pRowID = 0,
                    pName = string.IsNullOrEmpty(__spvm.wText1) ? "" : __spvm.wText1,
                    pDepartmentCode = string.IsNullOrEmpty(__departmentKey) ? "" : __departmentKey,
                    pCounterRid = 0,
                    pIsDefault = ' ',
                    pWarehouseRidXML = __warehouseRidXMLKeys == null ? null : __warehouseRidXMLKeys.ToArray(),
                    pStatus = string.IsNullOrEmpty(__statusKey) ? ' ' : Convert.ToChar(__statusKey),
                    pPageNum = pageNum,
                    pPageSize = pageSize,
                    bLangCd = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };
                GetWarehouseLstRp _u = await __repository.GetWarehouseLstAsync(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetWarehouseLstResult[] _lst = _u.wLst;
                        return _lst;
                    } else {
                        __UcPagerVM.RecordCount = 0;
                        if (WarehouseLstData != null)
                            WarehouseLstData.Clear();

                        __UcPagerVM.RecordCount = 0;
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
        private void LoadWarehouse(string pDeptCd = "") {
            IsBusy = true;
            try {
                DataList<Option> _warehouseLst = new DataList<Option>();
                if (!string.IsNullOrEmpty(pDeptCd)) {
                    GetWarehouseLstRp _rp = __repository.GetWarehouseLst(new GetWarehouseLstRt() { pRowID = 0, pName = "", pDepartmentCode = pDeptCd, pCounterRid = 0, pIsDefault = ' ', pWarehouseRidXML = null, pStatus = ' ', pPageNum = 1, pPageSize = int.MaxValue, bIp = LoginInfo.wCurrentIp });
                    foreach (GetWarehouseLstResult _result in _rp.wLst.ToList()) {
                        _warehouseLst.Add(new Option { Title = LoginInfo.wUsrSysLang.ToLower() == "en-gb" ? _result.wEName : _result.wCName, Key = _result.RowID.ToString() });
                    }
                    //if (_warehouseLst != null && _warehouseLst.Count() == 0) {
                    //    _warehouseLst.Add(new Option { Title = Lang.All, Key = "" });
                    // }
                } else {
                    _warehouseLst.Add(new Option { Title = Lang.All, Key = "" });
                }
                WarehouseLst = _warehouseLst;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }
        private void GetFilterResult(bool pIsInit) {
            __statusKey = "A";
            __departmentKey = "";
            __warehouseRidXMLKeys = new List<MultipleSelection<long>>();
            if (!pIsInit) {
                __departmentKey = __spvm.UcList1VM.Key;
                __statusKey = __spvm.UcList2VM.Key;
                __spvm.UcList3VM.ItemList.Where(obj => obj.IsSelected == true && obj.Key != "").ToList().ForEach(obj => { __warehouseRidXMLKeys.Add(new MultipleSelection<long>() { SelectionItem = long.Parse(obj.Key) }); });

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
                    LoadDepartment();
                    LoadWarehouse();

                    __spvm.SearchPanelModel.Add(
                      new SearchPanelModel {
                          pControl = SearchControl.Text1,
                          pSeq = 1,
                          pVisibility = true,
                          pParentPanel = ParentPanel.NormalPanel,
                          pText_Text = Lang.wName
                      });


                    __spvm.SearchPanelModel.Add(
                     new SearchPanelModel {
                         pControl = SearchControl.UcList1,
                         pUcList_ItemListName = Lang.wDepartment,
                         pVisibility = true,
                         pSeq = 2,
                         pParentPanel = ParentPanel.NormalPanel,
                         pUcList_ItemList = DepartmentLst.ToList(),
                         pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                         pUcList_ShowType = UcListShowType.ComboBox
                     });


                    __spvm.SearchPanelModel.Add(
                   new SearchPanelModel {
                       pName = "pWarehouseRidXML",
                       pControl = SearchControl.UcList3,
                       pSeq = 3,
                       pVisibility = true,
                       pParentPanel = ParentPanel.NormalPanel,
                       pUcList_ItemList = WarehouseLst.ToList(),
                       pUcList_ItemListName = Lang.txtWarehouse,
                       pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Multiple,
                       pUcList_ShowType = UcListShowType.ListBox
                   });

                    __spvm.SearchPanelModel.Add(
                 new SearchPanelModel {
                     pControl = SearchControl.UcList2,
                     pUcList_ItemListName = Lang.wStatus,
                     pVisibility = true,
                     pSeq = 4,
                     pParentPanel = ParentPanel.NormalPanel,
                     pUcList_ItemList = StatusLst.ToList(),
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
                    if (SearchStr_Org != __spvm.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        LoadData();
                    }

                    break;
            }
        }

        #endregion

        #region SPVM
        private void UcList1VM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            try {
                /*CustomQueryData.StartLoadingCustomQueryView(false, FunctionCd, __spvm, LoginInfo.wUsrSysLang, typeof(GetBookingHeliLstResult), "", 0, (sender as Option).Key);
                if ((sender as Option).Key != "")
                    AddPropertyChangedForColumnCheckBox();

                SortedCustomQueryColumn = CustomQueryData.SortedColumn;
                SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
                SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;
                */
                //GetFilterResult(false);
                //if ((sender as UcListViewModel).SelectedValue  "") {
                LoadWarehouse((sender as UcListViewModel).SelectedValue);
                __spvm.UcList3VM.ItemList = WarehouseLst.ToList();
                //}
                //__UcPagerVM.PageNum = 1;
                //LoadData(); This command is run inside __UcPagerVM Property Changed.
                __spvm.RefreshLayout();
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }
        #endregion
    }
}
