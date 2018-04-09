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
            if (__UcPagerVM != null) {
                __UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                __UcPagerVM.Cleanup();
            }
            __spvm.Cleanup();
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
            var list = await this.LoadData(1, int.MaxValue);

            if (list?.Any() == true) {
                ExportToExcel.ExportFromListView<GetItemLstResult>(pListView as ListView, list);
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
            //Set_CommandEnable(CommandLst.SearchCommand, true);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            //Set_CommandEnable(CommandLst.AddCommand, true);
            Set_CommandEnable(CommandLst.SaveCommand, false);

            __spvm.UcList2VM.SelectedValue = "";
            //LoadData();
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        #region Command
        public override void Run_ResetCommand() {
            if (__spvm != null) {
                __spvm.Reset();
            }
            __nameKey = "";
            __spvm.UcList2VM.SelectedValue = "A";
            __statusKey = "A";
            __categoryKey = "";
            __barcodeKey = "";
            __isSerialItemKey = "";
            LoadData();
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr = __spvm.GetSearchStr();
            SearchStr_Org = __spvm.GetSearchStr();
            __nameKey = __spvm.wText1;
            __categoryKey = __spvm.UcList1VM.Key;
            __statusKey = __spvm.UcList2VM.Key;
            __barcodeKey = __spvm.wText2;
            __isSerialItemKey = __spvm.wCheckBox1 == "N" ? " " : __spvm.wCheckBox1;
            __UcPagerVM.PageNum = 1;
            //LoadData();This command is run inside __UcPagerVM Property Changed.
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
            LoadData();
        }

        #endregion

        #endregion

        #region Data Binding  
        private ObservableCollection<GetItemLstResult> __ItemLstData;
        public ObservableCollection<GetItemLstResult> ItemLstData {
            get { return __ItemLstData; }
            set {
                Set(() => ItemLstData, ref __ItemLstData, value);
                RaisePropertyChanged("ItemLstData");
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

        private ObservableCollection<Option> __categoryLst;
        public ObservableCollection<Option> CategoryLst {
            get { return this.__categoryLst; }
            set {
                Set(() => CategoryLst, ref __categoryLst, value);
                RaisePropertyChanged("CategoryLst");
            }
        }
        #endregion

        #region Function

        private async void LoadData() {
            this.IsBusy = true;

            var list = await this.LoadData(__UcPagerVM.PageNum, __UcPagerVM.PageSize);
            if (list?.Any() == true) {
                ItemLstData = new ObservableCollection<GetItemLstResult>(list);
                __UcPagerVM.RecordCount = ItemLstData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                if (__spvm != null) {
                    __spvm.ShowShortSearchPanel();
                }
            } else {
                if (ItemLstData != null)
                    ItemLstData.Clear();

                __UcPagerVM.RecordCount = 0;
            }

            this.IsBusy = false;
        }
        private async Task<GetItemLstResult[]> LoadData(int pageNum, int pageSize) {
            try {

                #region Load Category List (Get ALL records)
                List<GetItemCategoryLstResult> _categoryLst = new List<GetItemCategoryLstResult>();
                GetItemCategoryLstRt _categoryRt = new GetItemCategoryLstRt() {
                    pName = "",
                    pStatus = ' ',
                    pPageNum = 1,
                    pPageSize = int.MaxValue,
                    bIp = LoginInfo.wCurrentIp
                };
                GetItemCategoryLstRp _r = __repository.GetItemCategoryLst(_categoryRt);
                if (_r != null && _r.wRecordCount > 0) {
                    _categoryLst = _r.wLst.ToList();
                }
                #endregion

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
                GetItemLstRp _u = __repository.GetItemLst(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {

                        #region Merage with Category List
                        if (LoginInfo.wUsrSysLang == "zh-TW") {
                            _u.wLst.ToList().ForEach(fe => fe.wCategoryName = _categoryLst.Where(c => c.RowID == fe.wCategoryRid).Select(s => s.wCName).FirstOrDefault() ?? "");
                        } else {
                            _u.wLst.ToList().ForEach(fe => fe.wCategoryName = _categoryLst.Where(c => c.RowID == fe.wCategoryRid).Select(s => s.wEName).FirstOrDefault() ?? "");
                        }
                        #endregion

                        GetItemLstResult[] _lst = _u.wLst;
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

        private void LoadCategory() {
            IsBusy = true;
            try {
                ObservableCollection<Option> _lst = new ObservableCollection<Option>();
                _lst.Add(new Option { Title = Lang.txtAll, Key = "" });

                GetItemCategoryLstRp _rp = __repository.GetItemCategoryLst(new GetItemCategoryLstRt() { pName = "", pStatus = ' ', pPageNum = 1, pPageSize = 999, bIp = LoginInfo.wCurrentIp });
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
                    LoadCategory();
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
    }
}
