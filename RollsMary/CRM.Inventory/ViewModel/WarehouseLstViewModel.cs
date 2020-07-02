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
using System.Windows.Controls;
using System.Windows.Input;

namespace CRM.Inventory.ViewModel {
    public class WarehouseLstViewModel : ViewModelBase {
        #region CLEANUP
        public override void Cleanup() {
            if (__ucPagerVM != null) {
                __ucPagerVM.PropertyChanged -= UcPagerVM_PropertyChanged;
                __ucPagerVM.Cleanup();
            }

            if (__searchPanelVM != null) {
                __searchPanelVM.UcList1VM.PropertyChanged -= UcList1VM_PropertyChanged;
                __searchPanelVM.Cleanup();
            }

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<WarehouseLstViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region FIELDS
        private IInventoryRepository __repository;

        private string __status;
        private string __department = LoginInfo.wDept;
        private List<MultipleSelection<long>> __warehouseRidXML;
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
                    __ucPagerVM = new UcPagerViewModel() { PageSize = 100, PageNum = 1 };
                    __ucPagerVM.PropertyChanged += UcPagerVM_PropertyChanged;
                }

                return __ucPagerVM;
            }
        }

        private ObservableCollection<GetWarehouseLstResult> __warehouseLst;
        public ObservableCollection<GetWarehouseLstResult> WarehouseLst {
            get { return __warehouseLst; }
            set { Set(() => WarehouseLst, ref __warehouseLst, value); }
        }

        private ObservableCollection<Option> __warehouseOptLst;
        public ObservableCollection<Option> WarehouseOptLst {
            get { return __warehouseOptLst; }
            set { Set(() => WarehouseOptLst, ref __warehouseOptLst, value); }
        }

        private ObservableCollection<Option> __departmentLst;
        public ObservableCollection<Option> DepartmentLst {
            get { return __departmentLst; }
            set { Set(() => DepartmentLst, ref __departmentLst, value); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return __statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }
        #endregion

        #region ICOMMAND
        private ICommand __editCommand;
        public ICommand EditCommand {
            get { return __editCommand ?? (__editCommand = new RelayCommand<GetWarehouseLstResult>(Edit)); }
        }
        #endregion

        #region CONSTRUCTOR
        public WarehouseLstViewModel(IInventoryRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.WAREHOUSELST;
            ModuleTitle = "WAREHOUSELST";
            TitleName = Lang.txtWarehouseLst;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SaveCommand, false);

            this.SearchStr = null;

            this.OnLoaded();
        }

        private async void OnLoaded() {
            this.IsBusy = true;

            await this.LoadSearchPanelData();
            this.SearchPanelVM.ShowShortSearchPanel();
            this.SearchPanelVM.UcList1VM.PropertyChanged -= UcList1VM_PropertyChanged;
            this.SearchPanelVM.UcList1VM.PropertyChanged += UcList1VM_PropertyChanged;
            this.SearchPanelVM.UcList1VM.SelectedValue = LoginInfo.wDept;

            this.IsBusy = false;

            Run_Base_Command(CommandLst.SearchCommand);
        }

        public override void Run_AddCommand() {
            var _param = new ModelBase {
                bActionType = ActionType.INSERT,
                bFunctionCd = ViewModelCode.WAREHOUSELST
            };
            CreatePopup(typeof(WarehouseDtlView), string.Empty, _param, true, ActionType.INSERT);

            Run_Base_Command(CommandLst.SearchCommand);
        }

        public override void Run_ResetCommand() {
            SearchPanelVM.Reset();

            SearchPanelVM.UcList2VM.SelectedValue = "A";

            Run_Base_Command(CommandLst.SearchCommand);

        }

        public override void Run_SearchCommand() {
            SearchStr = SearchPanelVM.GetSearchStr();
            GetFilterResult(false);

            UcPagerVM.PageNum = 1;
        }

        public async override void Run_ListViewExportAllCommand(object pListView) {
            try {
                this.IsBusy = true;

                var _rp = await Task.Run(() => this.LoadData(1, int.MaxValue));
                var list = this.LoadDataCallback(_rp);
                if (list?.Length > 0)
                    ExportToExcel.ExportFromListView<GetWarehouseLstResult>(pListView as ListView, list);
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            } finally {
                this.IsBusy = false;
            }
        }
        #endregion

        #region PROPERTY CHANGED EVENT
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

        #region Load Data
        private async Task LoadSearchPanelData() {
            try {
                ObservableCollection<Option> _statusLst = null;
                ObservableCollection<Option> _department = null;
                ObservableCollection<Option> _warehouseLst = null;

                await Task.Run(() => {
                    Parallel.Invoke(
                        () => Thread.Sleep(500), // 此處要加個延時，否則線程切換會導致界面卡比較長時間
                        () => _statusLst = this.LoadStatus(),
                        () => _department = this.LoadDepartment(),
                        () => _warehouseLst = this.LoadWarehouse(string.Empty));
                });

                StatusLst = _statusLst;
                DepartmentLst = _department;
                WarehouseOptLst = _warehouseLst;

                this.SearchPanelVM = this.GetSearchPanelVM();
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private ObservableCollection<Option> LoadStatus() {
            var _lst = new ObservableCollection<Option> { new Option { Title = Lang.txtAll, Key = string.Empty } };
            _lst.AddRange(CRM.Share.Global.OptionLst.LookupLst.Get("COMMON_STATUS", false, string.Empty, false));

            return _lst;
        }

        private ObservableCollection<Option> LoadDepartment() {
            var _lst = new ObservableCollection<Option> { new Option { Title = Lang.txtAll, Key = string.Empty } };
            _lst.AddRange(RollsMary.Share.Global.OptionLst.DepartmentLst.OptionsForRealDept);

            return _lst;
        }

        private ObservableCollection<Option> LoadWarehouse(string pDeptCd) {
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
            var _rp = string.IsNullOrWhiteSpace(pDeptCd) ? null : __repository.GetWarehouseLst(_rt);

            var _lst = new ObservableCollection<Option> { new Option { Title = Lang.All, Key = string.Empty } };
            _lst.AddRange(_rp?.wLst?.Select(item => new Option { Title = LoginInfo.wUsrSysLang.ToLower() == "en-gb" ? item.wEName : item.wCName, Key = item.RowID.ToString() }));

            return _lst;
        }

        private async Task LoadData() {
            try {
                var _rp = await Task.Run(() => this.LoadData(UcPagerVM.PageNum, UcPagerVM.PageSize));
                var list = this.LoadDataCallback(_rp);
                if (list?.Length > 0) {
                    WarehouseLst = new ObservableCollection<GetWarehouseLstResult>(list);
                    UcPagerVM.RecordCount = list.First()?.wRecordCount ?? 0;

                    SearchPanelVM.ShowShortSearchPanel();
                } else {
                    WarehouseLst?.Clear();
                    UcPagerVM.RecordCount = 0;
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private GetWarehouseLstRp LoadData(int pPageNum, int pPageSize) {
            var _rt = new GetWarehouseLstRt {
                pRowID = 0,
                pName = SearchPanelVM.wText1.IsNull(string.Empty),
                pDepartmentCode = __department.IsNull(string.Empty),
                pCounterRid = 0,
                pIsDefault = ' ',
                pWarehouseRidXML = __warehouseRidXML?.ToArray(),
                pStatus = __status.IsNull(" ")[0],
                pPageNum = pPageNum,
                pPageSize = pPageSize,
                bIp = LoginInfo.wCurrentIp
            };

            return __repository.GetWarehouseLst(_rt);
        }

        private GetWarehouseLstResult[] LoadDataCallback(GetWarehouseLstRp _rp) {
            var _lst = default(GetWarehouseLstResult[]);

            if (_rp?.msg == "OK") {
                if (_rp.wLst?.Length > 0) {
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

        #region PRIVATE FUNCTION
        private async void Edit(GetWarehouseLstResult result) {
            var _param = new ModelBase {
                bRowID = result.RowID,
                bData = result,
                bActionType = ActionType.UPDATE,
                bFunctionCd = ViewModelCode.WAREHOUSELST
            };
            CreatePopup(typeof(WarehouseDtlView), string.Empty, _param, true, ActionType.UPDATE);

            this.IsBusy = true;
            await this.LoadData();
            this.IsBusy = false;
        }

        private void GetFilterResult(bool pIsInit) {
            __status = "A";
            __department = "";
            __warehouseRidXML = new List<MultipleSelection<long>>();

            if (!pIsInit) {
                __department = SearchPanelVM.UcList1VM.Key;
                __status = SearchPanelVM.UcList2VM.Key;
                SearchPanelVM.UcList3VM.ItemList.Where(item => item.IsSelected && !string.IsNullOrWhiteSpace(item.Key)).Foreach(item => __warehouseRidXML.Add(new MultipleSelection<long>() { SelectionItem = item.Key.TryParse<long>() }));
            }
        }

        private SearchPanelViewModel GetSearchPanelVM() {
            var _spvm = new SearchPanelViewModel(this.FunctionCd) {
                ItemList = new DataList<Option>(),
                SelectedItem = new Option(),
                SearchPanelModel = new List<SearchPanelModel>(),
                ItemListConfig = true
            };

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pControl = SearchControl.Text1,
                    pSeq = 1,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pText_Text = Lang.wName
                });


            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pControl = SearchControl.UcList1,
                    pUcList_ItemListName = Lang.wDepartment,
                    pVisibility = true,
                    pSeq = 2,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = DepartmentLst.ToList(),
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });


            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pWarehouseRidXML",
                    pControl = SearchControl.UcList3,
                    pSeq = 3,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = WarehouseOptLst.ToList(),
                    pUcList_ItemListName = Lang.txtWarehouse,
                    pUcList_SelectionMode = SelectionMode.Multiple,
                    pUcList_ShowType = UcListShowType.ListBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pControl = SearchControl.UcList2,
                    pUcList_ItemListName = Lang.wStatus,
                    pVisibility = true,
                    pSeq = 4,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = StatusLst.ToList(),
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            return _spvm;

        }

        private void UcList1VM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            try {
                WarehouseOptLst = LoadWarehouse((sender as UcListViewModel).SelectedValue);
                SearchPanelVM.UcList3VM.ItemList = WarehouseOptLst.ToList();
                SearchPanelVM.RefreshLayout();
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
        }
        #endregion
    }
}
