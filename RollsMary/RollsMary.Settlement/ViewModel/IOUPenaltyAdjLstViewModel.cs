using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Settlement.Service;
using RollsMary.Settlement.SettlementService;
using RollsMary.Settlement.View;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Input;


namespace RollsMary.Settlement.ViewModel {
    public class IOUPenaltyAdjLstViewModel : ViewModelBase {

        public override void Cleanup() {
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
            }
            if (_UcPagerVMRtn != null) {
                _UcPagerVMRtn.PropertyChanged -= _UcPagerVMRtn_PropertyChanged;
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<IOUPenaltyAdjLstViewModel>(TypeKey);
        }

        #region private members
        private ISettlementRepository __repository;

        private string __PenaltyType;
        #endregion

        public IOUPenaltyAdjLstViewModel(ISettlementRepository pRepository) {
            __repository = pRepository;
            ShowNameColumnCommand = new RelayCommand(OnShowNameColumnCommand);
            ShowRtnNameColumnCommand = new RelayCommand(OnShowRtnNameColumnCommand);

        }

        //Search Panel Binding
        #region data binding
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();

                    var source = new List<Option>();
                    source.Add(new Option() { IsSelected = false, Title = Lang.global_txtAll, Key = "A" });
                    source.Add(new Option() { IsSelected = false, Title = Lang.txtShowSettle, Key = "S" });
                    source.Add(new Option() { IsSelected = true, Title = Lang.txtPenaltyOutstanding, Key = "O" });

                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Company, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.AgentCode, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Date, pSeq = 3, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pDateIsShowYearMth = true, pDateIsShowDate = false });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.CheckBox1, pSeq = 4, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pCheckBox_Content = Lang.txtShowCurrentMth });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList1, pSeq = 5, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = source, pUcList_ItemListName = Lang.txtDisplay });

                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text1, pSeq = 6, pVisibility = true, pParentPanel = ParentPanel.AdvPanel, pText_Text = Lang.txtLineGrp, pText_Text_Ext = "(A-Z)" });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text2, pSeq = 7, pVisibility = true, pParentPanel = ParentPanel.AdvPanel, pText_Text = Lang.global_txtRefNo });
                    _spvm.UcCompanyVM.wLocationText = Lang.txtArea;
                    SetInitSearchPanel();
                }
                return _spvm;
            }
        }

        private UcPagerViewModel _UcPagerVM;

        public UcPagerViewModel UcPagerVM {
            get {
                if (_UcPagerVM == null) {
                    _UcPagerVM = new UcPagerViewModel();
                    _UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return _UcPagerVM;
            }
        }

        private UcPagerViewModel _UcPagerVMRtn;

        public UcPagerViewModel UcPagerVMRtn {
            get {
                if (_UcPagerVMRtn == null) {
                    _UcPagerVMRtn = new UcPagerViewModel();
                    _UcPagerVMRtn.PropertyChanged += _UcPagerVMRtn_PropertyChanged;
                }
                return _UcPagerVMRtn;
            }
        }

        private ObservableCollection<GetIOUPenaltyListResult> _IOUPenaltyLst;
        public ObservableCollection<GetIOUPenaltyListResult> IOUPenaltyLst { get { return _IOUPenaltyLst; } set { Set(() => IOUPenaltyLst, ref _IOUPenaltyLst, value); } }

        private ObservableCollection<GetIOUPenaltyRtnResult> _IOUPenaltyRtnDtlLst;
        public ObservableCollection<GetIOUPenaltyRtnResult> IOUPenaltyRtnDtlLst { get { return _IOUPenaltyRtnDtlLst; } set { Set(() => IOUPenaltyRtnDtlLst, ref _IOUPenaltyRtnDtlLst, value); } }

        private ObservableCollection<GetIOUPenaltyRtnListResult> _IOUPenaltyRtnLst;
        public ObservableCollection<GetIOUPenaltyRtnListResult> IOUPenaltyRtnLst { get { return _IOUPenaltyRtnLst; } set { Set(() => IOUPenaltyRtnLst, ref _IOUPenaltyRtnLst, value); } }

        private bool __isRtnBusy;
        public bool IsRtnBusy { get { return __isRtnBusy; } set { Set(() => IsRtnBusy, ref __isRtnBusy, value); } }

        private bool __isRtnDtlBusy;
        public bool IsRtnDtlBusy { get { return __isRtnDtlBusy; } set { Set(() => IsRtnDtlBusy, ref __isRtnDtlBusy, value); } }

        private string _AddNewButtonContent;
        public string AddNewButtonContent { get { return _AddNewButtonContent; } set { Set(() => AddNewButtonContent, ref _AddNewButtonContent, value); } }

        private string _AddNewRtnButtonContent;
        public string AddNewRtnButtonContent { get { return _AddNewRtnButtonContent; } set { Set(() => AddNewRtnButtonContent, ref _AddNewRtnButtonContent, value); } }

        private string _GridTitle;
        public string GridTitle { get { return _GridTitle; } set { Set(() => GridTitle, ref _GridTitle, value); } }

        private string _GridRtnTitle;
        public string GridRtnTitle { get { return _GridRtnTitle; } set { Set(() => GridRtnTitle, ref _GridRtnTitle, value); } }
        #endregion

        #region ICommand
        private ICommand _AddNewPenaltyCommand;
        public ICommand AddNewPenaltyCommand {
            get {
                if (_AddNewPenaltyCommand == null) {
                    _AddNewPenaltyCommand = new RelayCommand(() => AddNewPenalty());
                }
                return _AddNewPenaltyCommand;
            }
        }

        private ICommand _AddNewPenaltyRtnCommand;
        public ICommand AddNewPenaltyRtnCommand {
            get {
                if (_AddNewPenaltyRtnCommand == null) {
                    _AddNewPenaltyRtnCommand = new RelayCommand(() => AddNewPenaltyRtn());
                }
                return _AddNewPenaltyRtnCommand;
            }
        }

        private ICommand _editGrid;
        public ICommand editGrid {
            get {
                if (_editGrid == null) {
                    _editGrid = new RelayCommand<object>((param) => EditPenalty(param));
                }
                return _editGrid;
            }
        }

        private ICommand _returnGrid;
        public ICommand returnGrid {
            get {
                if (_returnGrid == null) {
                    _returnGrid = new RelayCommand<object>((param) => ReturnPenalty(param));
                }
                return _returnGrid;
            }
        }

        private ICommand _editRtnGrid;
        public ICommand editRtnGrid {
            get {
                if (_editRtnGrid == null) {
                    _editRtnGrid = new RelayCommand<object>((param) => EditPenaltyRtn(param));
                }
                return _editRtnGrid;
            }
        }

        private ICommand _LoadPenaltyRtnDtlCommand;
        public ICommand LoadPenaltyRtnDtlCommand {
            get {
                if (_LoadPenaltyRtnDtlCommand == null) {
                    _LoadPenaltyRtnDtlCommand = new RelayCommand<object>((param) => LoadPenaltyRtnDtl(param));
                }
                return _LoadPenaltyRtnDtlCommand;
            }
        }

        public RelayCommand ShowNameColumnCommand { get; private set; }

        private bool __VisNameColumn = false;

        public bool VisNameColumn {
            get { return __VisNameColumn; }
            set { Set(() => VisNameColumn, ref __VisNameColumn, value); }
        }

        public RelayCommand ShowRtnNameColumnCommand { get; private set; }

        private bool __VisRtnNameColumn = false;

        public bool VisRtnNameColumn {
            get { return __VisRtnNameColumn; }
            set { Set(() => VisRtnNameColumn, ref __VisRtnNameColumn, value); }
        }

        #endregion

        #region public functions


        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.IOUPENALTYADJLST_IOU;
            TitleName = Lang.typeIOUPENALTYADJLST_IOU_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            InitPage();
            base.Preload();
        }

        public override void Run_AddCommand() {
            AddNewPenalty();
            base.Run_AddCommand();
        }

        public override void Run_ResetCommand() {
            if (_spvm != null) {
                _spvm.Reset();
                SetInitSearchPanel();
            }
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            SearchStr = _spvm.GetSearchStr();
            __PageAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn;

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr_Org = _spvm.GetSearchStr();
            //LoadData();
            _UcPagerVM.PageNum = 1;
            //LoadRtnData();
            _UcPagerVMRtn.PageNum = 1;
            base.Run_SearchCommand();
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {

            if (pActionType == "SEARCH_SECRET" && (pFunctionCd == ViewModelCode.IOUPENALTYADJLST_IOU|| pFunctionCd == ViewModelCode.IOUPENALTYADJLST_F|| pFunctionCd == ViewModelCode.IOUPENALTYADJLST_Y)) {
                if (pParam.bType == "ShowNameColumn") {
                    VisNameColumn = true;
                    return;
                }

                if (pParam.bType == "ShowRtnNameColumn") {
                    VisRtnNameColumn = true;
                    return;
                }

            } else

            CreatePage(typeof(IOUPenaltyAdjDtlView).Module.Name, typeof(IOUPenaltyAdjDtlView).FullName, FunctionCd.Replace("LST", "DTL"), pParam, pParam.bActionType);

            //Jacky ??
            //Messenger.Default.Send<FunctionMessage>(new FunctionMessage() {
            //    pLibraryName = typeof(IOUPenaltyAdjDtlView).Module.Name,
            //    pNamespace = typeof(IOUPenaltyAdjDtlView).FullName,
            //    pViewType = typeof(IOUPenaltyAdjDtlView),
            //    pMenuFunctionCd = FunctionCd.Replace("LST","DTL"),
            //    pParentTypeKey = TypeKey,
            //    pParam = pParam,
            //    pViewModelInitObject = pParam.bData,
            //    //pPassBackObject = pParam,
            //    pActionType = pParam.bActionType
            //});
        }


        //public override void Run_ListViewExportCommand(object pListView) {
        //    string _tag = Func.GetListViewTag(pListView);
        //    switch (_tag) {
        //        case "GetIOUPenaltyListResult":
        //            base.Base_ListViewExport<GetIOUPenaltyListResult>(pListView);
        //            break;
        //        case "GetIOUPenaltyRtnListResult":
        //            base.Base_ListViewExport<GetIOUPenaltyRtnListResult>(pListView);
        //            break;
        //        case "GetIOUPenaltyRtnResult":
        //            base.Base_ListViewExport<GetIOUPenaltyRtnResult>(pListView);
        //            break;
        //    }

        //}

        #endregion

        #region private functions
        private void InitPage() {
            FunctionCd = base.MenuFunctionCd;
            if (base.MenuFunctionCd == ViewModelCode.IOUPENALTYADJLST_IOU) {
                TitleName = Lang.typeIOUPENALTYADJLST_IOU_Core;
                __PenaltyType = "IOU";
                GridTitle = Lang.txtPenaltyInfo + "(" + Lang.PenaltyTypeIOU + ")";
                GridRtnTitle = Lang.txtPenaltyRtnInfo + "(" + Lang.PenaltyTypeIOU + ")";
                AddNewButtonContent = Lang.global_btnAddNewPenalty + "(" + Lang.PenaltyTypeIOU + ")";
                AddNewRtnButtonContent = Lang.global_btnAddNewPenaltyRtn + "(" + Lang.PenaltyTypeIOU + ")";
            } else if (base.MenuFunctionCd == ViewModelCode.IOUPENALTYADJLST_F) {
                TitleName = Lang.typeIOUPENALTYADJLST_F_Core;
                __PenaltyType = "F";
                GridTitle = Lang.txtPenaltyInfo + "(" + Lang.PenaltyTypeF + ")";
                GridRtnTitle = Lang.txtPenaltyRtnInfo + "(" + Lang.PenaltyTypeF + ")";
                AddNewButtonContent = Lang.global_btnAddNewPenalty + "(" + Lang.PenaltyTypeF + ")";
                AddNewRtnButtonContent = Lang.global_btnAddNewPenaltyRtn + "(" + Lang.PenaltyTypeF + ")";
            } else if (base.MenuFunctionCd == ViewModelCode.IOUPENALTYADJLST_Y) {
                TitleName = Lang.typeIOUPENALTYADJLST_Y_Core;
                __PenaltyType = "Y";
                GridTitle = Lang.txtPenaltyInfo + "(" + Lang.PenaltyTypeY + ")";
                GridRtnTitle = Lang.txtPenaltyRtnInfo + "(" + Lang.PenaltyTypeY + ")";
                AddNewButtonContent = Lang.global_btnAddNewPenalty + "(" + Lang.PenaltyTypeY + ")";
                AddNewRtnButtonContent = Lang.global_btnAddNewPenaltyRtn + "(" + Lang.PenaltyTypeY + ")";
            }
            foreach (CommandLst command in Enum.GetValues(typeof(CommandLst))) {
                Set_CommandEnable(command, true, false);
            }
            base.Set_ViewModel();

            Run_Base_Command(CommandLst.SearchCommand);
        }
        private void SetInitSearchPanel() {
            //_spvm.UcCompanyVM.wCompNo = LoginInfo.wCompNo;
            _spvm.UcCompanyVM.wCageCodeIn = LoginInfo.wCageCodeIn;
            _spvm.UcCompanyVM.SelectedCompany = Share.Global.SysInfo.UcCompany.Where(q => q.wLocation == _spvm.UcCompanyVM.wLocation && q.wCageCodeIn == LoginInfo.wCageCodeIn).FirstOrDefault();

            _spvm.UcCompanyVM.IsShowCurrCode = _spvm.UcCompanyVM.IsShowDropDownComp = _spvm.UcCompanyVM.IsShowCurrCode = true;
            _spvm.UcCompanyVM.VisCurrCode = Visibility.Visible;
            if (!String.IsNullOrWhiteSpace(LoginInfo.wPeriodCodeIn)) {
                var array = LoginInfo.wPeriodCodeIn.Split('_');
                _spvm.UcDateVM.wYearMth = array[1];
            }

            SearchPanelVM.UcList1VM.SelectedItem = SearchPanelVM.UcList1VM.ItemList.Last();
        }

        private void AddNewPenalty() {
            Check_ActionCodeProcess(ActionType.INSERT.ToString(), new ModelBase() { bActionType = ActionType.INSERT, bRowID = 0 });
        }
        private void AddNewPenaltyRtn() {
            Check_ActionCodeProcess(ActionType.INSERT.ToString(), new ModelBase() { bActionType = ActionType.INSERT, bRowID = -1 });
        }
        private void EditPenalty(object pRecord) {
            if (pRecord != null) {
                var obj = pRecord as GetIOUPenaltyListResult;
                Check_ActionCodeProcess(ActionType.EDIT.ToString(), new ModelBase() { bActionType = ActionType.EDIT, bRowID = 0, bData = obj.RowID });
            }
        }

        //還款
        private void ReturnPenalty(object pRecord) {
            if (pRecord != null) {
                var obj = pRecord as GetIOUPenaltyListResult;
                Check_ActionCodeProcess(ActionType.INSERT.ToString(), new ModelBase() { bActionType = ActionType.INSERT, bRowID = -1, bData = obj.RowID });
            }
        }

        private void EditPenaltyRtn(object pRecord) {
            if (pRecord != null) {
                var obj = pRecord as GetIOUPenaltyRtnListResult;
                Check_ActionCodeProcess(ActionType.EDIT.ToString(), new ModelBase() { bActionType = ActionType.EDIT, bRowID = -1, bData = obj.RowID });
            }
        }

        private async void LoadPenaltyRtnDtl(object pRecord) {
            if (pRecord != null) {
                IsRtnDtlBusy = true;
                try {
                    var _u = await __repository.GetIOUPenaltyRtn(((GetIOUPenaltyListResult)pRecord).RowID);
                    IOUPenaltyRtnDtlLst = new ObservableCollection<GetIOUPenaltyRtnResult>(_u.wLst);
                } finally {
                    IsRtnDtlBusy = false;
                }
            }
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
            }
        }

        void _UcPagerVMRtn_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    if (SearchStr_Org != _spvm.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        LoadRtnData();
                    }
                    break;
            }
        }

        //first grid
        private async void LoadData() {
            try {
                IsBusy = true;

                var rt = new GetIOUPenaltyListRt() {
                    pCompLocation = _spvm.UcCompanyVM.wLocation != null ? _spvm.UcCompanyVM.wLocation : LoginInfo.wLocation,
                    pCompLocationGrp = _spvm.UcCompanyVM.SelectedLocation != null ? _spvm.UcCompanyVM.SelectedLocation.wLocationGrp : LoginInfo.wCompLocationGrp,
                    pCurrCode = _spvm.UcCompanyVM.wCurrCode,
                    pCompNo = _spvm.UcCompanyVM.wCompNo,
                    pCageCodeIn = _spvm.UcCompanyVM.wCageCodeIn,
                    pMType = __PenaltyType,
                    pActionType = "",
                    pLineGrp = String.IsNullOrWhiteSpace(_spvm.wText1) ? LoginInfo.wLineGrp : _spvm.wText1,
                    pRefNo = _spvm.wText2,
                    pAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn ?? "",
                    pYearMth = _spvm.UcDateVM.wYearMth,
                    pShowType = SearchPanelVM.UcList1VM.SelectedItem.Key,//A,S,O(所有，已歸還，尚欠費)
                    pIsShowCurrentMth = _spvm.wCheckBox1 == "Y",
                    bUsrId = LoginInfo.wUserId,
                    bPageNum = _UcPagerVM.PageNum,
                    bPageSize = _UcPagerVM.PageSize,
                };
                var _u = await __repository.GetIOUPenaltyList(rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        IOUPenaltyLst = new ObservableCollection<GetIOUPenaltyListResult>(_u.wLst);
                        _UcPagerVM.RecordCount = IOUPenaltyLst.FirstOrDefault().wRecordCount ?? 0;
                        if (_spvm != null) {
                            _spvm.ShowShortSearchPanel();
                        }
                    } else {
                        _UcPagerVM.RecordCount = 0;
                        if (IOUPenaltyLst != null)
                            IOUPenaltyLst.Clear();

                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } finally {
                IsBusy = false;
            }
        }
        //third grid
        private async void LoadRtnData() {
            IsRtnBusy = true;
            try {
                var _u = await __repository.GetIOUPenaltyRtnList(new GetIOUPenaltyRtnListRt() {
                    pCompLocation = _spvm.UcCompanyVM.wLocation != null ? _spvm.UcCompanyVM.wLocation : LoginInfo.wLocation,
                    pCompLocationGrp = _spvm.UcCompanyVM.SelectedLocation != null ? _spvm.UcCompanyVM.SelectedLocation.wLocationGrp : LoginInfo.wCompLocationGrp,
                    pCurrCode = _spvm.UcCompanyVM.wCurrCode,
                    pCompNo = _spvm.UcCompanyVM.wCompNo,
                    pCageCodeIn = _spvm.UcCompanyVM.wCageCodeIn,
                    pMType = __PenaltyType,
                    pActionType = "ADJ",
                    pLineGrp = String.IsNullOrWhiteSpace(_spvm.wText1) ? LoginInfo.wLineGrp : _spvm.wText1,
                    pAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn ?? "",
                    pYearMth = _spvm.UcDateVM.wYearMth,
                    pIsShowCurrentMth = true,
                    pShowType = "A",
                    bUsrId = LoginInfo.wUserId,
                    bPageNum = _UcPagerVMRtn.PageNum,
                    bPageSize = _UcPagerVMRtn.PageSize,
                });

                if (_u.wRecordCount > 0) {
                    IOUPenaltyRtnLst = new ObservableCollection<GetIOUPenaltyRtnListResult>(_u.wLst);
                    _UcPagerVMRtn.RecordCount = IOUPenaltyRtnLst.FirstOrDefault().wRecordCount ?? 0;
                } else {
                    _UcPagerVMRtn.RecordCount = 0;
                    if (IOUPenaltyRtnLst != null)
                        IOUPenaltyRtnLst.Clear();

                    //ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } finally {
                IsRtnBusy = false;
            }
        }

        private void OnShowNameColumnCommand() {
            if (!VisNameColumn) {
                if (base.MenuFunctionCd == ViewModelCode.IOUPENALTYADJLST_IOU) {
                    SearchStr = "月結 - 罰息調整管理 - 中文名字";
                    Check_ActionCodeProcess("SEARCH_SECRET", new ModelBase { bFunctionCd = ViewModelCode.IOUPENALTYADJLST_IOU, bType = "ShowNameColumn" }, ViewModelCode.IOUPENALTYADJLST_IOU);
                }
            
                if (base.MenuFunctionCd == ViewModelCode.IOUPENALTYADJLST_Y) {
                    SearchStr = "月結 - 罰息調整管理 (營運) - 中文名字";
                    Check_ActionCodeProcess("SEARCH_SECRET", new ModelBase { bFunctionCd = ViewModelCode.IOUPENALTYADJLST_Y, bType = "ShowNameColumn" }, ViewModelCode.IOUPENALTYADJLST_Y);
                }

                if (base.MenuFunctionCd == ViewModelCode.IOUPENALTYADJLST_F) {
                    SearchStr = "月結 - 罰息調整管理 (海外) - 中文名字";
                    Check_ActionCodeProcess("SEARCH_SECRET", new ModelBase { bFunctionCd = ViewModelCode.IOUPENALTYADJLST_F, bType = "ShowNameColumn" }, ViewModelCode.IOUPENALTYADJLST_F);
                }
                SearchStr = "";
                return;
            }
        }

        private void OnShowRtnNameColumnCommand() {
            if (!VisRtnNameColumn) {
                if (base.MenuFunctionCd == ViewModelCode.IOUPENALTYADJLST_IOU) {
                    SearchStr = "月結 - 罰息調整管理 - 罰息歸還 - 中文名字";
                    Check_ActionCodeProcess("SEARCH_SECRET", new ModelBase { bFunctionCd = ViewModelCode.IOUPENALTYADJLST_IOU, bType = "ShowRtnNameColumn" }, ViewModelCode.IOUPENALTYADJLST_IOU);
                }
                if (base.MenuFunctionCd == ViewModelCode.IOUPENALTYADJLST_Y) {
                    SearchStr = "月結 - 罰息調整管理 (營運) - 罰息歸還 - 中文名字";
                    Check_ActionCodeProcess("SEARCH_SECRET", new ModelBase { bFunctionCd = ViewModelCode.IOUPENALTYADJLST_Y, bType = "ShowRtnNameColumn" }, ViewModelCode.IOUPENALTYADJLST_Y);
                }
                if (base.MenuFunctionCd == ViewModelCode.IOUPENALTYADJLST_F) {
                    SearchStr = "月結 - 罰息調整管理 (海外) - 罰息歸還 - 中文名字";
                    Check_ActionCodeProcess("SEARCH_SECRET", new ModelBase { bFunctionCd = ViewModelCode.IOUPENALTYADJLST_F, bType = "ShowRtnNameColumn" }, ViewModelCode.IOUPENALTYADJLST_F);
                }
            SearchStr = "";
            return;
            }
        }

        #endregion
    }
}
