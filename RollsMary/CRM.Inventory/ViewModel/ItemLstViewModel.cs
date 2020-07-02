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
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
using System.Windows.Controls;
using System.Windows.Input;

namespace CRM.Inventory.ViewModel {
    public class ItemLstViewModel : ViewModelBase {
        #region CLEANUP
        public override void Cleanup() {
            if (__ucPagerVM != null) {
                __ucPagerVM.PropertyChanged -= UcPagerVM_PropertyChanged;
                __ucPagerVM.Cleanup();
            }

            if (__searchPanelVM != null) {
                __searchPanelVM.Cleanup();
            }

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ItemLstViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region FIELDS
        private IInventoryRepository __repository;

        private string __name;
        private string __status;
        private string __category;
        private string __barcode;
        private string __isSerialItem;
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

        private ObservableCollection<GetItemLstResult> __itemLst;
        public ObservableCollection<GetItemLstResult> ItemLst {
            get { return __itemLst; }
            set { Set(() => ItemLst, ref __itemLst, value); }
        }

        private ObservableCollection<Option> __categoryLst;
        public ObservableCollection<Option> CategoryLst {
            get { return __categoryLst; }
            set { Set(() => CategoryLst, ref __categoryLst, value); }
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
            get { return __editCommand ?? (__editCommand = new RelayCommand<GetItemLstResult>(Edit)); }
        }
        #endregion

        #region CONSTRUCTOR
        public ItemLstViewModel(IInventoryRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.ITEMLST;
            ModuleTitle = "ITEMLST";
            TitleName = Lang.txtItemLst;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SaveCommand, false);

            this.SearchStr = null;

            this.OnLoaded();
        }

        public async void OnLoaded() {
            this.IsBusy = true;

            await this.LoadSearchPanelData();
            this.SearchPanelVM.ShowShortSearchPanel();

            this.IsBusy = false;

            Run_Base_Command(CommandLst.SearchCommand);
        }

        public override void Run_AddCommand() {
            var _param = new ModelBase() {
                bActionType = ActionType.INSERT,
                bFunctionCd = ViewModelCode.ITEMLST
            };
            CreatePopup(typeof(ItemDtlView), string.Empty, _param, true, ActionType.INSERT);

            Run_Base_Command(CommandLst.SearchCommand);
        }

        public override void Run_ResetCommand() {
            SearchPanelVM.Reset();

            SearchPanelVM.UcList2VM.SelectedValue = "A";

            Run_Base_Command(CommandLst.SearchCommand);
        }

        public override void Run_SearchCommand() {
            SearchStr = SearchPanelVM.GetSearchStr();

            __name = SearchPanelVM.wText1;
            __category = SearchPanelVM.UcList1VM.Key;
            __status = SearchPanelVM.UcList2VM.Key;
            __barcode = SearchPanelVM.wText2;
            __isSerialItem = SearchPanelVM.wCheckBox1 == "N" ? string.Empty : __searchPanelVM.wCheckBox1;

            UcPagerVM.PageNum = 1;
        }

        public async override void Run_ListViewExportAllCommand(object pListView) {
            try {
                this.IsBusy = true;

                var _rp = await Task.Run(() => this.LoadData(1, int.MaxValue));
                var list = this.LoadDataCallback(_rp);
                if (list?.Length > 0)
                    ExportToExcel.ExportFromListView<GetItemLstResult>(pListView as ListView, list);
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
                ObservableCollection<Option> _categoryLst = null;

                await Task.Run(() => {
                    Parallel.Invoke(
                        () => Thread.Sleep(500), // 此處要加個延時，否則線程切換會導致界面卡比較長時間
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

        private ObservableCollection<Option> LoadStatus() {
            var _lst = new ObservableCollection<Option> { new Option { Title = Lang.txtAll, Key = string.Empty } };
            _lst.AddRange(CRM.Share.Global.OptionLst.LookupLst.Get("COMMON_STATUS", false, string.Empty, false));

            return _lst;
        }

        private ObservableCollection<Option> LoadCategory() {
            var _rt = new GetItemCategoryLstRt() {
                pName = string.Empty,
                pStatus = 'A',
                pPageNum = 1,
                pPageSize = int.MaxValue,
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = __repository.GetItemCategoryLst(_rt);

            var _lst = new ObservableCollection<Option> { new Option { Title = Lang.txtAll, Key = string.Empty } };
            _lst.AddRange(_rp.wLst.Select(item => new Option { Title = LoginInfo.wUsrSysLang == "zh-TW" ? item.wCName : item.wEName, Key = item.RowID.ToString(), KeyID = item.RowID }));

            return _lst;
        }

        private async Task LoadData() {
            try {
                var _rp = await Task.Run(() => this.LoadData(UcPagerVM.PageNum, UcPagerVM.PageSize));
                var list = this.LoadDataCallback(_rp);
                if (list?.Length > 0) {
                    ItemLst = new ObservableCollection<GetItemLstResult>(list);
                    UcPagerVM.RecordCount = list.First()?.wRecordCount ?? 0;

                    SearchPanelVM.ShowShortSearchPanel();
                } else {
                    ItemLst?.Clear();
                    UcPagerVM.RecordCount = 0;
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private GetItemLstRp LoadData(int pPageNum, int pPageSize) {
            var _rt = new GetItemLstRt() {
                pName = __name.IsNull(string.Empty),
                pCategoryRid = __category.TryParse<long>(),
                pBarcode = __barcode.IsNull(string.Empty),
                pIsSerialItem = __isSerialItem.IsNull(" ")[0],
                pStatus = __status.IsNull(" ")[0],
                pPageNum = pPageNum,
                pPageSize = pPageSize,
                bIp = LoginInfo.wCurrentIp
            };

            return __repository.GetItemLst(_rt);
        }

        private GetItemLstResult[] LoadDataCallback(GetItemLstRp _rp) {
            var _lst = default(GetItemLstResult[]);

            if (_rp?.msg == "OK") {
                if (_rp.wLst?.Length > 0) {
                    _lst = _rp.wLst;

                    _lst.Foreach(item => item.wCategoryName = CategoryLst.FirstOrDefault(x => x.KeyID == item.wCategoryRid)?.Title);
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
        private async void Edit(GetItemLstResult result) {
            var _param = new ModelBase() {
                bRowID = result.RowID,
                bData = result,
                bActionType = ActionType.UPDATE,
                bFunctionCd = ViewModelCode.ITEMLST
            };
            CreatePopup(typeof(ItemDtlView), string.Empty, _param, true, ActionType.UPDATE);

            this.IsBusy = true;
            await this.LoadData();
            this.IsBusy = false;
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
                    pUcList_ItemListName = Lang.txtCategory,
                    pVisibility = true,
                    pSeq = 2,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = CategoryLst.ToList(),
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pControl = SearchControl.Text2,
                    pSeq = 3,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pText_Text = Lang.wBarcode
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pControl = SearchControl.CheckBox1,
                    pSeq = 5,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pCheckBox_Content = Lang.txtOnlyShowSerialItem
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pControl = SearchControl.UcList2,
                    pUcList_ItemListName = Lang.wStatus,
                    pVisibility = true,
                    pSeq = 6,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = StatusLst.ToList(),
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            return _spvm;
        }
        #endregion
    }
}
