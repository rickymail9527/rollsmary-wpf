using CRM.Inventory.InventoryService;
using CRM.Inventory.Service;
using CRM.Inventory.View;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper.Report;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows.Controls;
using System.Windows.Input;

namespace CRM.Inventory.ViewModel {
    class ItemLstViewModel : ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucPagerVM != null) {
                __ucPagerVM.PropertyChanged -= UcPagerVM_PropertyChanged;
                __ucPagerVM.Cleanup();
            }
            __searchPanelVM.Cleanup();
            base.Cleanup();

            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ItemLstViewModel>(TypeKey);
            /**************************************************************/
        }

        #region private properties
        private IInventoryRepository __repository;
        private string __nameKey = "";
        private string __statusKey = "";
        private string __categoryKey = "";
        private string __barcodeKey = "";
        private string __isSerialItemKey = "";

        #endregion private properties

        public async override void Run_ListViewExportAllCommand(object pListView) {
            this.IsBusy = true;
            var _rp = await Task.Factory.StartNew(() => this.LoadData(__ucPagerVM.PageNum, __ucPagerVM.PageSize));
            var list = this.LoadDataCallback(_rp);
            if (list?.Length > 0) {
                ExportToExcel.ExportFromListView<GetItemLstResult>(pListView as ListView, list);
            }
            base.Run_ListViewExportAllCommand(pListView);

            this.IsBusy = false;
        }

        private UcPagerViewModel __ucPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (__ucPagerVM == null) {
                    __ucPagerVM = new UcPagerViewModel();
                    __ucPagerVM.PageNum = 1;
                    __ucPagerVM.PropertyChanged += UcPagerVM_PropertyChanged;
                }
                return __ucPagerVM;
            }
        }

        #region UC      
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

        public SearchPanelViewModel GetSearchPanelVM() {

            var __spvm = new SearchPanelViewModel(this.FunctionCd) {
                SearchPanelModel = new List<SearchPanelModel>()
            };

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
                    pUcList_ItemListName = Lang.txtCategory,
                    pVisibility = true,
                    pSeq = 2,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = CategoryLst.ToList(),
                    pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });
            __spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pControl = SearchControl.Text2,
                    pSeq = 3,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pText_Text = Lang.wBarcode
                });

            __spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pControl = SearchControl.CheckBox1,
                    pSeq = 5,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pCheckBox_Content = Lang.txtOnlyShowSerialItem
                });

            __spvm.SearchPanelModel.Add(
                 new SearchPanelModel {
                     pControl = SearchControl.UcList2,
                     pUcList_ItemListName = Lang.wStatus,
                     pVisibility = true,
                     pSeq = 6,
                     pParentPanel = ParentPanel.NormalPanel,
                     pUcList_ItemList = StatusLst.ToList(),
                     pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                     pUcList_ShowType = UcListShowType.ComboBox
                 });
            return __spvm;
        }

        #endregion   

        #region Data Binding  
        private ObservableCollection<GetItemLstResult> __itemLst;
        public ObservableCollection<GetItemLstResult> ItemLst {
            get { return __itemLst; }
            set { Set(() => ItemLst, ref __itemLst, value); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }

        private ObservableCollection<Option> __categoryLst;
        public ObservableCollection<Option> CategoryLst {
            get { return this.__categoryLst; }
            set { Set(() => CategoryLst, ref __categoryLst, value); }
        }
        #endregion

        public ItemLstViewModel(IInventoryRepository pRepository) {
            __repository = pRepository;
        }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.ITEMLST;
            ModuleTitle = "ITEMLST";
            TitleName = Lang.txtItemLst;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SaveCommand, false);

            this.OnLoaded();
        }

        public async void OnLoaded() {
            this.IsBusy = true;

            await this.LoadSearchPanelData();
            __searchPanelVM.UcList2VM.SelectedValue = "";

            this.IsBusy = false;

            Run_Base_Command(CommandLst.SearchCommand);
        }

        private async Task LoadSearchPanelData() {
            try {
                ObservableCollection<Option> _statusLst = null;
                ObservableCollection<Option> _categoryLst = null;

                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                        () => _statusLst = this.LoadStatus(),
                        () => _categoryLst = this.LoadCategory());
                });

                StatusLst = _statusLst;
                CategoryLst = _categoryLst;

                this.SearchPanelVM = this.GetSearchPanelVM();

            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        #region Command
        public override void Run_ResetCommand() {
            if (__searchPanelVM != null) {
                __searchPanelVM.Reset();
            }
            __searchPanelVM.UcList2VM.SelectedValue = "A";
            __statusKey = "A";
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr = __searchPanelVM.GetSearchStr();
            SearchStr_Org = __searchPanelVM.GetSearchStr();
            __nameKey = __searchPanelVM.wText1;
            __categoryKey = __searchPanelVM.UcList1VM.Key;
            __statusKey = __searchPanelVM.UcList2VM.Key;
            __barcodeKey = __searchPanelVM.wText2;
            __isSerialItemKey = __searchPanelVM.wCheckBox1 == "N" ? " " : __searchPanelVM.wCheckBox1;
            __ucPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }


        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.ITEMLST };
            CreatePopup(typeof(ItemDtlView), "", _param, true, ActionType.INSERT);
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
            GetItemLstResult result = pRecord as GetItemLstResult;
            ModelBase _param = new ModelBase() { bRowID = result.RowID, bData = result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.ITEMLST };
            CreatePopup(typeof(ItemDtlView), "", _param, true, ActionType.UPDATE);
            this.LoadData();
        }

        #endregion

        #endregion

        #region Function

        private async void LoadData() {
            this.IsBusy = true;

            var _rp = await Task.Factory.StartNew(() => this.LoadData(__ucPagerVM.PageNum, __ucPagerVM.PageSize));
            var list = this.LoadDataCallback(_rp);
            if (list?.Length > 0) {
                ItemLst = new ObservableCollection<GetItemLstResult>(list);
                __ucPagerVM.RecordCount = ItemLst.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                if (__searchPanelVM != null) {
                    __searchPanelVM.ShowShortSearchPanel();
                }
            } else {
                if (ItemLst != null)
                    ItemLst.Clear();

                __ucPagerVM.RecordCount = 0;
            }

            this.IsBusy = false;
        }
        private GetItemLstRp LoadData(int pageNum, int pageSize) {
            GetItemLstRt _rt = new GetItemLstRt() {
                pName = string.IsNullOrEmpty(__nameKey) ? "" : __nameKey,
                pCategoryRid = string.IsNullOrEmpty(__categoryKey) ? 0 : Convert.ToInt64(__categoryKey),
                pBarcode = string.IsNullOrEmpty(__barcodeKey) ? "" : __barcodeKey,
                pIsSerialItem = string.IsNullOrEmpty(__isSerialItemKey) ? ' ' : Convert.ToChar(__isSerialItemKey),
                pStatus = string.IsNullOrEmpty(__statusKey) ? ' ' : Convert.ToChar(__statusKey),
                pPageNum = pageNum,
                pPageSize = pageSize,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };
            return __repository.GetItemLst(_rt);
        }

        private GetItemLstResult[] LoadDataCallback(GetItemLstRp _rp) {
            try {
                if (_rp?.msg == "OK") {
                    if (_rp.wLst?.Length > 0) {
                        _rp.wLst.ToList().ForEach(fe => fe.wCategoryName = CategoryLst.Where(c => c.Key == fe.wCategoryRid.ToString()).Select(s => s.Title).FirstOrDefault() ?? "");

                        return _rp.wLst;
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp?.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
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

        private ObservableCollection<Option> LoadCategory() {
            ObservableCollection<Option> _lst = new ObservableCollection<Option>();
            _lst.Add(new Option { Title = Lang.txtAll, Key = "" });

            GetItemCategoryLstRp _rp = __repository.GetItemCategoryLst(new GetItemCategoryLstRt() { pName = "", pStatus = ' ', pPageNum = 1, pPageSize = 999, bIp = LoginInfo.wCurrentIp });
            if (_rp != null && _rp.wLst.Count() > 0) {
                foreach (GetItemCategoryLstResult result in _rp.wLst.ToList())
                    _lst.Add(new Option { Title = (LoginInfo.wUsrSysLang == "zh-TW" ? result.wCName : result.wEName), Key = result.RowID.ToString() });
            }
            return _lst;
        }
        #endregion

        #region UcPagerVM
        private void UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    if (SearchStr_Org != __searchPanelVM.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        this.LoadData();
                    }

                    break;
            }
        }

        #endregion      
    }
}
