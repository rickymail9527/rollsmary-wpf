using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Foreign.ForeignService;
using RollsMary.Foreign.Service;
using RollsMary.Foreign.View;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Controls;
using System.Windows.Input;

namespace RollsMary.Foreign.ViewModel {
    public class ForeignGameSiteLstViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ForeignGameSiteLstViewModel>(TypeKey);
        }

        #region private members
        private IForeignRepository __repository;
        #endregion

        public ForeignGameSiteLstViewModel(IForeignRepository pRepository) {
            __repository = pRepository;
        }

        #region data binding
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<SearchPanelModel>();
                    //賭場名稱
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.UcList1,
                        pVisibility = true,
                        pSeq = 1,
                        pUcList_ItemListName = Lang.txtGameSiteName,
                        pUcList_ItemList = Share.Global.OptionLst.ForeignGameSiteList.OptionsAll.OrderBy(x => x.Title).ToList(),
                        pUcList_ShowType = UcListShowType.ComboBox,
                        pParentPanel = ParentPanel.NormalPanel
                    });
                    //貨幣
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.UcList2,
                        pVisibility = true,
                        pSeq = 2,
                        pUcList_ItemListName = Lang.wCurrCode,
                        pUcList_ItemList = Share.Global.OptionLst.CurrCodeLst.OptionsAll,
                        pUcList_ShowType = UcListShowType.ComboBox,
                        pParentPanel = ParentPanel.NormalPanel
                    });
                    InitControl();
                }
                return _spvm;
            }
        }

        private RollsMary.Base.ViewModel.UserControls.UcPagerViewModel _UcPagerVM;
        public RollsMary.Base.ViewModel.UserControls.UcPagerViewModel UcPagerVM {
            get {
                if (_UcPagerVM == null) {
                    _UcPagerVM = new Base.ViewModel.UserControls.UcPagerViewModel();
                    _UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return _UcPagerVM;
            }
        }

        private ObservableCollection<GetForeignGameSiteLstResult> _ForeignGameSiteLst;
        public ObservableCollection<GetForeignGameSiteLstResult> ForeignGameSiteLst { get { return _ForeignGameSiteLst; } set { Set(() => ForeignGameSiteLst, ref _ForeignGameSiteLst, value); } }
        #endregion 

        #region ICommand
        private ICommand _GridEdit;
        public ICommand GridEdit {
            get {
                if (_GridEdit == null) {
                    _GridEdit = new RelayCommand<object>(EditData);
                }
                return _GridEdit;
            }
        }
        #endregion

        #region public functions
        public override void Preload() {
            Run_Base_Command(CommandLst.SearchCommand);
        }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.FOREIGNGAMESITELST;
            this.TitleName = Lang.typeFOREIGNGAMESITELST_Core;
            ModuleTitle = "ForeignGameSite Lst";
            base.Set_ViewModel();
        }

        public override bool Before_SearchCommand() {
            SearchStr = _spvm.GetSearchStr();

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            //LoadData();
            SearchStr_Org = _spvm.GetSearchStr();
            _UcPagerVM.PageNum = 1;
        }

        public override void Run_ResetCommand() {
            InitControl();

            Run_Base_Command(CommandLst.SearchCommand);

            base.Run_ResetCommand();
        }

        public override void Run_AddCommand() {
            CreatePopup(typeof(ForeignGameSiteView), ViewModelCode.FOREIGNGAMESITE,
                  new ModelBase() {
                      bRowID = -1,
                      bActionType = ActionType.INSERT,
                      bFunctionCd = ViewModelCode.FOREIGNGAMESITE
                  }, true, ActionType.INSERT);
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
            LoadData();
        }

        public override void Run_ListViewExportAllCommand(object pListView) {
            if (pListView is ListView) {
                if (UcPagerVM.RecordCount > 0) {
                    Share.Helper.Report.ExportToExcel.ExportFromListView<GetForeignGameSiteLstResult>(pListView as ListView, ForeignGameSiteLst);
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            }
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetForeignGameSiteLstResult>(pListView);
        //}

        #endregion

        #region private functions
        private void InitControl() {
            _spvm.UcList1VM.SelectedItem = null;
            _spvm.UcList2VM.SelectedItem = null;
            UcPagerVM.PageNum = 1;
            UcPagerVM.PageSize = 20;
        }

        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    if (SearchStr_Org != _spvm.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        LoadData();
                    }
                    break;
            };
        }

        private void EditData(object pData) {
            if (pData != null) {
                GetForeignGameSiteLstResult _data = pData as GetForeignGameSiteLstResult;
                CreatePopup(typeof(ForeignGameSiteView), ViewModelCode.FOREIGNGAMESITE,
                    new ModelBase() {
                        bRowID = _data.RowID,
                        bActionType = ActionType.EDIT,
                        bFunctionCd = ViewModelCode.FOREIGNGAMESITE,
                    },
                    true, ActionType.EDIT);
            }
        }

        private async void LoadData() {
            try {
                IsBusy = true;
                var pGameSiteCode = SearchPanelVM.UcList1VM.SelectedItem == null ? "" : SearchPanelVM.UcList1VM.SelectedItem.Key;
                var pCurrCode = SearchPanelVM.UcList2VM.SelectedItem == null ? "" : SearchPanelVM.UcList2VM.SelectedItem.Key;
                var _rp = await __repository.GetForeignGameSiteLst(pCurrCode, pGameSiteCode, UcPagerVM.PageNum, UcPagerVM.PageSize);

                if (_rp.msg == "OK" && _rp.wRecordCount > 0) {
                    ForeignGameSiteLst = new ObservableCollection<GetForeignGameSiteLstResult>(_rp.wLst);
                    _UcPagerVM.RecordCount = ForeignGameSiteLst.FirstOrDefault().wCnt ?? 0;
                    if (_spvm != null) {
                        _spvm.ShowShortSearchPanel();
                    }
                } else {
                    if (ForeignGameSiteLst != null) {
                        ForeignGameSiteLst.Clear();
                    }
                    _UcPagerVM.RecordCount = 0;
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } finally {
                IsBusy = false;
            }
        }
        #endregion
    }
}
