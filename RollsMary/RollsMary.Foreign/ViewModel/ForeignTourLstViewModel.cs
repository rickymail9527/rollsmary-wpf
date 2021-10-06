using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Foreign.ForeignService;
using RollsMary.Foreign.Service;
using RollsMary.Foreign.View;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Controls;
using System.Windows.Input;

namespace RollsMary.Foreign.ViewModel {
    public class ForeignTourLstViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ForeignTourLstViewModel>(TypeKey);
        }

        #region properties

        private IForeignRepository __repository;

        #endregion

        public ForeignTourLstViewModel() {
            __repository = new ForeignRepository();
            ShowNameColumnCommand = new RelayCommand(OnShowNameColumnCommand);
        }


        #region getter and setter

        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<SearchPanelModel>();
                    //戶口
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.AgentCode,
                        pSeq = 1,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel
                    });

                    //賭場名稱
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.UcList1,
                        pVisibility = true,
                        pSeq = 2,
                        pUcList_ItemListName = Lang.txtGameSiteName,
                        pUcList_ItemList = Share.Global.OptionLst.ForeignGameSiteList.OptionsAll.OrderBy(x => x.Title).ToList(),
                        pUcList_ShowType = UcListShowType.ComboBox,
                        pParentPanel = ParentPanel.NormalPanel
                    });
                    //海外團號碼
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.Text1,
                        pVisibility = true,
                        pSeq = 3,
                        pText_Text = Lang.wTelSMSForeign,
                        pParentPanel = ParentPanel.NormalPanel
                    });
                    //營運狀態
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.UcList2,
                        pVisibility = true,
                        pSeq = 4,
                        pUcList_ItemListName = Lang.wStatusOperate,
                        pUcList_ItemList = Share.Global.OptionLst.TourTypeLst.Options,
                        pUcList_ShowType = UcListShowType.ComboBox,
                        pParentPanel = ParentPanel.NormalPanel
                    });
                    //啟程日期
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.DateTimePeriod,
                        pSeq = 5,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel
                    });
                    _spvm.UcDateTimePeriodVM.txtDate = Lang.txtForeignStartDate;
                    _spvm.UcDateTimePeriodVM.Reset();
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

        private ObservableCollection<GetForeignTourLstResult> _ForeignTourLst;
        public ObservableCollection<GetForeignTourLstResult> ForeignTourLst { get { return _ForeignTourLst; } set { Set(() => ForeignTourLst, ref _ForeignTourLst, value); } }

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

        public RelayCommand ShowNameColumnCommand { get; private set; }

        private bool __VisNameColumn = false;

        public bool VisNameColumn {
            get { return __VisNameColumn; }
            set { Set(() => VisNameColumn, ref __VisNameColumn, value); }
        }

        #endregion

        #region public functions

        public override void Preload() {
            Run_Base_Command(CommandLst.SearchCommand);
        }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.FOREIGNTOURLST;
            this.TitleName = Lang.typeFOREIGNTOURLST_Core;
            ModuleTitle = "ForeignTour Lst";
            base.Set_ViewModel();
        }

        public override bool Before_SearchCommand() {
            SearchStr = _spvm.GetSearchStr();
            __PageAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn;

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            //LoadData();
            SearchStr_Org = _spvm.GetSearchStr();
            _UcPagerVM.PageNum = 1;
        }

        public override void Run_ResetCommand() {
            if (_spvm != null) {
                _spvm.Reset();
                InitControl();
            }
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override void Run_AddCommand() {
            CreatePopup(typeof(ForeignTourView), "",
                  new ModelBase() {
                      bRowID = -1,
                      bActionType = ActionType.INSERT,
                      bFunctionCd = ViewModelCode.FOREIGNTOUR
                  },
                  true,
                  ActionType.INSERT
                  );
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            LoadData();
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    //GetForeignTourLstResult
        //    base.Base_ListViewExport<GetForeignTourLstResult>(pListView);
        //}

        public override async void Run_ListViewExportAllCommand(object pListView) {
            if (pListView is ListView) {
                List<GetForeignTourLstResult> _temp = new List<GetForeignTourLstResult>();
                GetForeignTourLstRt _rt = new GetForeignTourLstRt() {
                    pGameSite = _spvm.UcList1VM.SelectedItem == null ? "" : _spvm.UcList1VM.SelectedItem.Key,
                    pForeignTourNo = _spvm.wText1,
                    pTourType = _spvm.UcList2VM.SelectedItem == null ? "" : _spvm.UcList2VM.SelectedItem.Key,
                    pLineGrp = LoginInfo.wLineGrp,
                    bPageNum = 1,
                    bPageSize = Int32.MaxValue
                };
                GetForeignTourLstRp _rp = await __repository.GetForeignTourLst(_rt);
                if (_rp.msg == "OK" && _rp.wRecordCount > 0) {
                    _temp = _rp.wLst.ToList();
                    Share.Helper.Report.ExportToExcel.ExportFromListView<GetForeignTourLstResult>(pListView as ListView, _temp);
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            }
        }

        #endregion

        #region private functions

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

        private void InitControl() {
            _spvm.UcList1VM.SelectedItem = _spvm.UcList1VM.ItemList.Where(e => e.Key == "").FirstOrDefault();
            _spvm.UcList2VM.SelectedItem = null;
            _spvm.wText1 = "";
        }

        private async void LoadData() {
            try {
                IsBusy = true;
                GetForeignTourLstRt _rt = new GetForeignTourLstRt() {
                    pGameSite = _spvm.UcList1VM.SelectedItem == null ? "" : _spvm.UcList1VM.SelectedItem.Key,
                    pForeignTourNo = _spvm.wText1,
                    pTourType = _spvm.UcList2VM.SelectedItem == null ? "" : _spvm.UcList2VM.SelectedItem.Key,
                    pAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn,
                    pBeginForeignStartDate = _spvm.UcDateTimePeriodVM.wFmDateTime,
                    pEndForeignStartDate = _spvm.UcDateTimePeriodVM.wToDateTime,
                    pLineGrp = LoginInfo.wLineGrp,
                    bPageNum = _UcPagerVM.PageNum,
                    bPageSize = _UcPagerVM.PageSize
                };
                GetForeignTourLstRp _rp = await __repository.GetForeignTourLst(_rt);
                if (_rp.msg == "OK" && _rp.wRecordCount > 0) {
                    ForeignTourLst = new ObservableCollection<GetForeignTourLstResult>(_rp.wLst);
                    _UcPagerVM.RecordCount = ForeignTourLst.FirstOrDefault().wCnt ?? 0;
                    if (_spvm != null) {
                        _spvm.ShowShortSearchPanel();
                    }
                } else {
                    if (ForeignTourLst != null) {
                        ForeignTourLst.Clear();
                    }
                    _UcPagerVM.RecordCount = 0;
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } finally {
                IsBusy = false;
            }
        }

        private void EditData(object pData) {
            if (pData != null) {
                GetForeignTourLstResult _data = pData as GetForeignTourLstResult;
                CreatePopup(typeof(ForeignTourView), ViewModelCode.FOREIGNTOUR,
                    new ModelBase() {
                        bRowID = _data.RowID,
                        bActionType = ActionType.EDIT,
                        bFunctionCd = ViewModelCode.FOREIGNTOUR
                    },
                    true,
                    ActionType.EDIT
                    );
            }
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            if (pActionType == "SEARCH_SECRET" && pFunctionCd == ViewModelCode.FOREIGNTOURLST) {
                if (pParam.bType == "ShowNameColumn") {
                    VisNameColumn = true;
                    return;
                }
            }
        }

        private void OnShowNameColumnCommand() {

            if (!VisNameColumn) {

                SearchStr = "海外 - 海外開團管理 - 戶口";
                Check_ActionCodeProcess("SEARCH_SECRET", new ModelBase { bFunctionCd = ViewModelCode.FOREIGNTOURLST, bType = "ShowNameColumn" }, ViewModelCode.FOREIGNTOURLST);

                SearchStr = "";

            }
        }

        #endregion
    }
}
