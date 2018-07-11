using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Foreign.ForeignService;
using RollsMary.Foreign.Service;
using RollsMary.Foreign.View.Popup;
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
    public class ForeignTranLstViewModel : ViewModelBase {

        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }
            _spvm.Cleanup();
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ForeignTranLstViewModel>(TypeKey);
        }

        #region properties
        private IForeignRepository __repository = new ForeignRepository();
        #endregion

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.FOREIGNTRANLST;
            TitleName = Lang.typeFOREIGNTRANLST_Core;
            ModuleTitle = Lang.typeFOREIGNTRANLST_Core;

            base.Set_ViewModel();
        }

        #region getter and setter
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();

                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.AgentCode,
                        pSeq = 1,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel
                    });

                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.DateTimePeriod,
                        pSeq = 2,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pDatePeriod_HasAllCompShift = true
                    });

                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.Text1,
                        pSeq = 3,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pText_Text = Lang.wRefNo
                    });

                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.Date,
                        pSeq = 4,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pDate_DateText = Lang.txtSettlementDate,
                        pDateIsShowDate = true
                    });

                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcList1,
                        pSeq = 5,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ShowType = UcListShowType.ListBox,
                        pUcList_ItemList = Share.Global.OptionLst.Foreign.ForeignStatusLst.Options_All,
                        pUcList_ItemListName = Lang.txtStatusForeign,
                        pUcList_SelectionMode = SelectionMode.Multiple
                    });

                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.Text2,
                        pSeq = 6,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pText_Text = Lang.txtForeignTourNo
                    });

                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcList2,
                        pSeq = 7,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ShowType = UcListShowType.ComboBox,
                        pUcList_ItemList = Share.Global.OptionLst.Foreign.ForeignStatusLst.Options_TourStatus,
                        pUcList_ItemListName = Lang.txtIsTourFinish
                    });

                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcList3,
                        pSeq = 8,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ShowType = UcListShowType.ListBox,
                        pUcList_ItemList = Share.Global.OptionLst.ForeignGameSiteList.Options.OrderBy(x => x.Title).ToList(),
                        pUcList_ItemListName = Lang.txtGameSiteName,
                        pUcList_SelectionMode = SelectionMode.Multiple
                    });
                }

                _spvm.UcDateTimePeriodVM.wDateShift = string.Empty;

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

        private ObservableCollection<GetForeignTranDtlV2Result> _ForeignTranLst;
        public ObservableCollection<GetForeignTranDtlV2Result> ForeignTranLst { get { return _ForeignTranLst; } set { Set(() => ForeignTranLst, ref _ForeignTranLst, value); } }


        private GetForeignTranDtlV2Result _ForeignTranDtlItem;
        public GetForeignTranDtlV2Result ForeignTranDtlItem { get { return _ForeignTranDtlItem; } set { Set(() => ForeignTranDtlItem, ref _ForeignTranDtlItem, value); Load_Ratio_Data(value); } }


        private ObservableCollection<GetForeignTranAgentResult> _ForeignTranRatioData;
        public ObservableCollection<GetForeignTranAgentResult> ForeignTranRatioData { get { return _ForeignTranRatioData; } set { Set(() => ForeignTranRatioData, ref _ForeignTranRatioData, value); } }

        #endregion

        #region ICommand

        private ICommand __EditCommand;
        public ICommand EditCommand {
            get {
                if (__EditCommand == null) {
                    __EditCommand = new RelayCommand<object>((param) => Edit_Data((GetForeignTranDtlV2Result)param));
                }
                return __EditCommand;
            }
        }

        private ICommand __ContinueCommand;
        public ICommand ContinueCommand {
            get {
                if (__ContinueCommand == null) {
                    __ContinueCommand = new RelayCommand<object>((param) => Continue_Data((GetForeignTranDtlV2Result)param));
                }
                return __ContinueCommand;
            }
        }

        private ICommand _showForeignTranDtl;
        public ICommand ShowForeignTranDtl {
            get {
                if (_showForeignTranDtl == null) {
                    _showForeignTranDtl = new RelayCommand<GetForeignTranDtlV2Result>((param) => ShowForeignTranDtl_Data(param));
                }
                return _showForeignTranDtl;
            }
        }
        #endregion

        #region public functions

        public override void Preload() {
            Run_Base_Command(CommandLst.SearchCommand);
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
            //LoadData();
            if (_spvm != null) {
                _spvm.Reset();
            }
            InitControl();
            _spvm.UcDateVM.wDate = null;
            Run_Base_Command(CommandLst.SearchCommand);
        }

        public override void Run_AddCommand() {
            if (SysInfo.GetLoginInfoSysParam("IS_ENABLE_FOREIGNV2", "") == "Y") {
                CreatePage(typeof(View.ForeignTranDtlV2View).Module.Name, typeof(View.ForeignTranDtlV2View).FullName, ViewModelCode.FOREIGNTRANDTLV2, new Model.ForeignModel() { }, ActionType.INSERT);
            } else {
                CreatePage(typeof(View.ForeignTranDtlView).Module.Name, typeof(View.ForeignTranDtlView).FullName, ViewModelCode.FOREIGNTRANDTL, new Model.ForeignModel() { }, ActionType.INSERT);
            }
            base.Run_AddCommand();
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            switch (pFunctionCd) {
                case ViewModelCode.FOREIGNTRANDTL:
                    LoadData();
                    break;
            }
            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }

        public override async void Run_ListViewExportAllCommand(object pListView) {
            if (pListView is ListView) {
                List<GetForeignTourLstResult> _temp = new List<GetForeignTourLstResult>();
                GetForeignTourLstRt _rt = new GetForeignTourLstRt() {
                    pGameSite = _spvm.UcList1VM.SelectedItem == null ? "" : _spvm.UcList1VM.SelectedItem.Key,
                    pForeignTourNo = _spvm.wText1,
                    //pTourType = _spvm.UcList2VM.SelectedItem == null ? "" : _spvm.UcList2VM.SelectedItem.Key,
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
            //_spvm.UcList2VM.SelectedItem = null;
            _spvm.wText1 = "";
        }

        private async void LoadData() {
            try {
                IsBusy = true;
                string _pStatus = string.Join(",", _spvm.UcList1VM.ItemList.Where(q => q.IsSelected == true).Select(s => s.Key.ToString()).ToArray());
                string _pGameSite = string.Join(",", _spvm.UcList3VM.ItemList.Where(q => q.IsSelected == true).Select(s => s.Key.ToString()).ToArray());

                GetForeignTranDtlRt _rt = new GetForeignTranDtlRt() {
                    pAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn,
                    pStartDate = _spvm.UcDateTimePeriodVM.wFmDateTime,
                    pEndDate = _spvm.UcDateTimePeriodVM.wToDateTime,
                    pRefNo = _spvm.wText1,
                    pSettleDate = _spvm.UcDateVM.wDate,
                    pStatus = _pStatus,
                    pForeignTourNo = _spvm.wText2,
                    pIsShowAll = 'N',
                    pIsTourFinish = _spvm.UcList2VM.SelectedValue,
                    pGameSite = _pGameSite,
                    pLineGrp = LoginInfo.wLineGrp,
                    bPageNum = _UcPagerVM.PageNum,
                    bPageSize = _UcPagerVM.PageSize
                };
                GetForeignTranDtlV2Rp _rp = await __repository.GetForeignTranDtlV2Async(_rt);
                if (_rp.msg == "OK" && _rp.wRecordCount > 0) {
                    ForeignTranLst = new ObservableCollection<GetForeignTranDtlV2Result>(_rp.wLst);
                    _UcPagerVM.RecordCount = ForeignTranLst.FirstOrDefault().wCnt ?? 0;
                    if (_spvm != null) {
                        _spvm.ShowShortSearchPanel();
                    }
                } else {
                    if (ForeignTranLst != null) {
                        ForeignTranLst.Clear();
                    }
                    _UcPagerVM.RecordCount = 0;
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } finally {
                IsBusy = false;
            }
        }

        private async void Load_Ratio_Data(GetForeignTranDtlV2Result pItem) {
            ForeignTranRatioData = null;

            if (pItem != null) {
                GetForeignTranAgentRp _u = await __repository.GetForeignTranAgentAsync(new GetForeignRt() { pForeignTranRID = pItem.wForeignTranRID });
                if (_u.wRecordCount > 0) {
                    ForeignTranRatioData = new ObservableCollection<GetForeignTranAgentResult>(_u.wLst);


                } else {
                    ForeignTranRatioData = new ObservableCollection<GetForeignTranAgentResult>();
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            }
        }

        private void Edit_Data(GetForeignTranDtlV2Result pRecord) {
            if (SysInfo.GetLoginInfoSysParam("IS_ENABLE_FOREIGNV2", "") == "Y") {
                CreatePage(typeof(View.ForeignTranDtlV2View).Module.Name, typeof(View.ForeignTranDtlV2View).FullName, ViewModelCode.FOREIGNTRANDTLV2, new Model.ForeignModel() { bRowID = pRecord.RowID, pTourNo = pRecord.wForeignTourNo, bRefNo = pRecord.wRefNo, pForeignTranRID = pRecord.wForeignTranRID }, ActionType.EDIT);
            } else {
                CreatePage(typeof(View.ForeignTranDtlView).Module.Name, typeof(View.ForeignTranDtlView).FullName, ViewModelCode.FOREIGNTRANDTL, new Model.ForeignModel() { bRowID = pRecord.RowID, pTourNo = pRecord.wForeignTourNo, bRefNo = pRecord.wRefNo, pForeignTranRID = pRecord.wForeignTranRID }, ActionType.EDIT);
            }
        }
        private void Continue_Data(GetForeignTranDtlV2Result pRecord) {
            if (SysInfo.GetLoginInfoSysParam("IS_ENABLE_FOREIGNV2", "") == "Y") {
                CreatePage(typeof(View.ForeignTranDtlV2View).Module.Name, typeof(View.ForeignTranDtlV2View).FullName, ViewModelCode.FOREIGNTRANDTLV2, new Model.ForeignModel() { bRowID = pRecord.RowID, pTourNo = pRecord.wForeignTourNo, bRefNo = pRecord.wRefNo, pForeignTranRID = pRecord.wForeignTranRID }, ActionType.CONTINUE);
            } else {
                CreatePage(typeof(View.ForeignTranDtlView).Module.Name, typeof(View.ForeignTranDtlView).FullName, ViewModelCode.FOREIGNTRANDTL, new Model.ForeignModel() { bRowID = pRecord.RowID, pTourNo = pRecord.wForeignTourNo, bRefNo = pRecord.wRefNo, pForeignTranRID = pRecord.wForeignTranRID }, ActionType.CONTINUE);
            }
        }

        private void ShowForeignTranDtl_Data(GetForeignTranDtlV2Result pRecord) {
            CreatePopup(typeof(PopupForeignTranDtlView), "", new Model.ForeignModel() { bRefNo = pRecord.wRefNo }, true);
        }

        #endregion
    }
}
