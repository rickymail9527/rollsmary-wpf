using GalaSoft.MvvmLight.Command;
using RollsMary.Agent.AgentService;
using RollsMary.Agent.Model;
using RollsMary.Agent.Service;
using RollsMary.Agent.View;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Agent.ViewModel {
    /// <summary>
    /// 戶口資料 > 戶口列表
    /// </summary>
    public class AgentLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }

            if (UcUnderPagerVM != null) {
                UcUnderPagerVM.PropertyChanged -= _UcUnderPagerVM_PropertyChanged;
                UcUnderPagerVM.Cleanup();
            }

            _spvm.Cleanup();
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<AgentLstViewModel>(TypeKey);
        }

        //private AgentRepository _repository = new AgentRepository();

        private IAgentRepository _repository;
        //private AuthorizedModel __Authorized = null;

        public AgentLstViewModel(IAgentRepository pRepository) {
            _repository = pRepository;
            ShowNameColumnCommand = new RelayCommand(OnShowNameColumnCommand);
            ShowNickNameColumnCommand = new RelayCommand(OnShowNickNameColumnCommand);
            ShowUNameColumnCommand = new RelayCommand(OnShowUNameColumnCommand);
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.AGENTLST;
            ModuleTitle = "Agent Lst";

            this.TitleName = Lang.txtAgentLst;
            base.Set_ViewModel();
        }

        private bool __isUnderBusy;
        public bool IsUnderBusy { get { return __isUnderBusy; } set { Set(() => IsUnderBusy, ref __isUnderBusy, value); } }

        private ObservableCollection<GetAgentListResult> _AgentListResult;

        public ObservableCollection<GetAgentListResult> AgentListResult {
            get { return _AgentListResult; }
            set { Set(() => AgentListResult, ref _AgentListResult, value); }
        }

        private GetAgentListResult _AgentResult;
        public GetAgentListResult AgentResult {
            get {
                return _AgentResult;
            }
            set {
                Set(() => AgentResult, ref _AgentResult, value);
                _UcUnderPagerVM.PageNum = 1;
            }
        }

        private ObservableCollection<GetAgentListResult> _AgentUpderListResult;

        public ObservableCollection<GetAgentListResult> AgentUnderListResult {
            get { return _AgentUpderListResult; }
            set { Set(() => AgentUnderListResult, ref _AgentUpderListResult, value); }
        }


        //private GetAgentListResult _SelectedUnderResult;

        //Search Panel Binding
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    //Agent
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.AgentCode, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    //層，戶口類型，狀態
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList1, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = Share.Global.OptionLst.LeveSetOptLst.OptionsAll, pUcList_ItemListName = Lang.global_txtLevel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList2, pSeq = 3, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = Share.Global.OptionLst.AgentTypeOptLst.OptionsAll, pUcList_ItemListName = Lang.txtAgentType });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList3, pSeq = 4, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = Share.Global.OptionLst.AgentStatusLst.OptionsAll, pUcList_ItemListName = Lang.wStatus });
                    //開戶日期,出生日期,公司,
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.DateTimePeriod, pSeq = 5, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pDatePeriod_txtDatePeriod = Lang.wAgentCreateDate });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.DateTimePeriod2, pSeq = 6, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pDatePeriod_txtDatePeriod = Lang.global_txtDateOfBirth });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Company, pSeq = 7, pVisibility = true, pCompIsShowAllCompany = true, pParentPanel = ParentPanel.NormalPanel });

                    //上線
                    _spvm.UcAgentCodeVM.wAgentCodeText = Lang.global_txtUpperAgent;

                    _spvm.UcDateTimePeriodVM.IsShowDateShift = _spvm.UcDateTimePeriodVM.IsShowTime = false;
                    _spvm.UcDateTimePeriodVM.wFmDate = _spvm.UcDateTimePeriodVM.wToDate = null;
                    _spvm.UcDateTimePeriodVM.txtDate = Lang.wAgentCreateDate;
                    _spvm.UcDateTimePeriod2VM.IsShowDateShift = _spvm.UcDateTimePeriod2VM.IsShowTime = false;
                    _spvm.UcDateTimePeriod2VM.wFmDate = _spvm.UcDateTimePeriod2VM.wToDate = null;
                    _spvm.UcDateTimePeriod2VM.txtDate = Lang.wBirthDate;
                    _spvm.UcCompanyVM.IsShowAllCompany = true;
                    //戶口號碼，姓名，電話
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text1, pSeq = 8, pVisibility = true, pParentPanel = ParentPanel.AdvPanel, pText_Text = Lang.wAgentCode });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text2, pSeq = 9, pVisibility = true, pParentPanel = ParentPanel.AdvPanel, pText_Text = Lang.global_txtName });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text3, pSeq = 10, pVisibility = true, pParentPanel = ParentPanel.AdvPanel, pText_Text = Lang.wNickName });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text4, pSeq = 11, pVisibility = true, pParentPanel = ParentPanel.AdvPanel, pText_Text = Lang.global_txtTel });
                    //ID
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text5, pSeq = 12, pVisibility = true, pParentPanel = ParentPanel.AdvPanel, pText_Text = Lang.global_txtIDNo });

                    _spvm.UcCompanyVM.IsShowAllLocation = _spvm.UcCompanyVM.IsShowComp = _spvm.UcCompanyVM.IsShowCurrCode = _spvm.UcCompanyVM.IsShowLocation = false;
                    _spvm.UcCompanyVM.IsShowDropDownComp = true;
                    _spvm.UcCompanyVM.wCompNo = 0;

                    SetInitSearchPanel();

                }
                return _spvm;
            }
        }

        private void SetInitSearchPanel() {
            //status有效
            //_spvm.UcList3VM.SelectedItem = Share.Global.OptionLst.AgentStatusLst.OptionsAll.Where(x => x.Key == "A").FirstOrDefault();
            //_spvm.UcList3VM.SelectedItem = _spvm.UcList3VM.ItemList.Where(x => x.Key == "A").FirstOrDefault();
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


        private UcPagerViewModel _UcUnderPagerVM;

        public UcPagerViewModel UcUnderPagerVM {
            get {
                if (_UcUnderPagerVM == null) {
                    _UcUnderPagerVM = new UcPagerViewModel();
                    _UcUnderPagerVM.PropertyChanged += _UcUnderPagerVM_PropertyChanged;
                }
                return _UcUnderPagerVM;
            }
        }

        public override void Preload() {
            //OP#1022, no auto load data
            //LoadData();
            if (ParamIn != null && ParamIn.bRt != null && (ParamIn.bRt as GetAgentListRt) != null) {
                GetAgentListRt _rt = (ParamIn.bRt as GetAgentListRt);
                //SearchPanelVM.wText1 = _rt.pAgentCode;
                _spvm.wText2 = _rt.pCName;
                Run_Base_Command(CommandLst.SearchCommand);
            } //else {
              //_spvm.UcList2VM.SelectedItem = _spvm.UcList2VM.ItemList.Where(x => x.Key == "AGENT").FirstOrDefault();
              //}

            base.Preload();
        }

        //Command Function
        public override void Run_AddCommand() {
            ModelBase _param = new EditAgentMessage() { RowId = -1, bActionType = ActionType.INSERT, pActionType = 'I', Key = "NewStore" };
            CreatePageAgentDtl(_param);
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
            if (_spvm.UcAgentCodeVM.AgentData != null || (_spvm.UcDateTimePeriodVM.wFmDate != null || _spvm.UcDateTimePeriodVM.wToDate != null) || (_spvm.UcDateTimePeriod2VM.wFmDate != null || _spvm.UcDateTimePeriod2VM.wToDate != null)
                || !string.IsNullOrEmpty(_spvm.wText1) || !string.IsNullOrEmpty(_spvm.wText2) || !string.IsNullOrEmpty(_spvm.wText3) || !string.IsNullOrEmpty(_spvm.wText4) || !string.IsNullOrEmpty(_spvm.wText5)) {
                return base.Before_SearchCommand();
            } else {
                ShowMessage(DialogType.Error, Lang.txtMsgPlsInputOneSearchField);
                return false;
            }
        }

        public override void Run_SearchCommand() {
            SearchStr_Org = _spvm.GetSearchStr();
            //LoadData();
            _UcPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetAgentListResult>(pListView);
        //    /* 同樣的Class，不用再判斷tag. comment by simon 
        //    string _tag = Func.GetListViewTag(pListView);
        //    if (_tag == "GetAgentListResult") {
        //        base.Base_ListViewExport<GetAgentListResult>(pListView);
        //    }
        //    else {
        //        base.Base_ListViewExport<GetAgentListResult>(pListView);
        //    }
        //     * */
        //}

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            //LoadData();
            Run_Base_Command(CommandLst.SearchCommand);
        }

        #region  ICommand

        //Grid Command
        private ICommand _editGrid;
        public ICommand editGrid {
            get {
                if (_editGrid == null) {
                    _editGrid = new RelayCommand<object>((param) => EditData(param));
                }
                return _editGrid;
            }
        }

        private ICommand _agentSummaryCommand;
        public ICommand AgentSummaryCommand {
            get {
                if (_agentSummaryCommand == null) {
                    _agentSummaryCommand = new RelayCommand<object>((param) => OnAgentSummaryCommand(param));
                }
                return _agentSummaryCommand;
            }
        }


        private ICommand _newAuthorizeCommand;
        public ICommand NewAuthorizeCommand {
            get {
                if (_newAuthorizeCommand == null) {
                    _newAuthorizeCommand = new RelayCommand<object>((param) => OnNewAuthorizeCommand(param));
                }
                return _newAuthorizeCommand;
            }
        }

        private ICommand _newUnderAgentCommand;
        public ICommand NewUnderAgentCommand {
            get {
                if (_newUnderAgentCommand == null) {
                    _newUnderAgentCommand = new RelayCommand<object>((param) => OnNewUnderAgentCommand(param));
                }
                return _newUnderAgentCommand;
            }
        }

        /*
        private ICommand _selectionChangedCommand;
        public ICommand SelectionChangedCommand {
            get {
                if (_selectionChangedCommand == null) {
                    _selectionChangedCommand = new RelayCommand<GetAgentListResult>((param) => OnSelectionChangedCommand(param));
                }
                return _selectionChangedCommand;
            }
        }
        */

        private ICommand _ShowTelCommand;
        public ICommand ShowTelCommand {
            get {
                if (_ShowTelCommand == null) {
                    _ShowTelCommand = new RelayCommand<object>((param) => OnShowTel());
                }
                return _ShowTelCommand;
            }
        }


        public RelayCommand ShowNameColumnCommand { get; private set; }

        private bool __VisNameColumn = false;

        public bool VisNameColumn {
            get { return __VisNameColumn; }
            set { Set(() => VisNameColumn, ref __VisNameColumn, value); }
        }

     

        public RelayCommand ShowNickNameColumnCommand { get; private set; }

        private bool __VisNickNameColumn = false;

        public bool VisNickNameColumn {
            get { return __VisNickNameColumn; }
            set { Set(() => VisNickNameColumn, ref __VisNickNameColumn, value); }
        }

        public RelayCommand ShowUNameColumnCommand { get; private set; }

        private bool __VisUNameColumn = false;

        public bool VisUNameColumn {
            get { return __VisUNameColumn; }
            set { Set(() => VisUNameColumn, ref __VisUNameColumn, value); }
        }




        #endregion

        #region Function
        //GetAgentListRt _rt = new GetAgentListRt();
        //_rt.pAgentCode = (_spvm.UcAgentCodeVM != null && _spvm.UcAgentCodeVM.AgentData != null) ? _spvm.UcAgentCodeVM.AgentData.wAgentCode : string.Empty;
        //_rt.pAgentCodeIn = (_spvm.UcAgentCodeVM != null && _spvm.UcAgentCodeVM.AgentData != null) ? _spvm.UcAgentCodeVM.AgentData.wAgentCodeIn : string.Empty;
        //_rt.pShowLevel = "0";
        //_rt.pStype = "0";
        //_rt.pTel = string.Empty;
        //_rt.pCName = string.Empty;
        //_rt.bUserLineGrp = LoginInfo.wLineGrp;
        //_rt.pCompNo = LoginInfo.wCompNo;
        //GetAgentListRp _a = await _repository.GetAgentList(_rt);
        //if (_a.wRecordCount>0) {
        //    AgentListResult = new ObservableCollection<GetAgentListResult>(_a.wLst);
        //}
        //else {
        //    if (AgentListResult!=null) {
        //        AgentListResult.Clear();
        //    }
        //    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
        //}

        private async void LoadData() {
            try {
                IsBusy = true;
                if (AgentUnderListResult != null) {
                    AgentUnderListResult.Clear();
                }
                GetAgentListRt _rt = new GetAgentListRt();
                //  _rt.pAgentCode = (_spvm.UcAgentCodeVM != null && _spvm.UcAgentCodeVM.AgentData != null) ? _spvm.UcAgentCodeVM.AgentData.wAgentCode : string.Empty;
                _rt.pAgentCodeIn = (_spvm.UcAgentCodeVM != null && _spvm.UcAgentCodeVM.AgentData != null) ? _spvm.UcAgentCodeVM.AgentData.wAgentCodeIn : string.Empty;
                _rt.pShowLevel = (_spvm.UcList1VM != null) ? _spvm.UcList1VM.Key : "0";
                _rt.pAgentType = (_spvm.UcList2VM != null) ? _spvm.UcList2VM.Key : "";
                _rt.pStatus = (_spvm.UcList3VM != null) ? _spvm.UcList3VM.Key : string.Empty;
                _rt.pBeginCreateDate = (_spvm.UcDateTimePeriodVM != null) ? _spvm.UcDateTimePeriodVM.wFmDate : null;
                _rt.pEndCreateDate = (_spvm.UcDateTimePeriodVM != null) ? _spvm.UcDateTimePeriodVM.wToDate : null;
                _rt.pBeginBirthDate = (_spvm.UcDateTimePeriod2VM != null) ? _spvm.UcDateTimePeriod2VM.wFmDate : null;
                _rt.pEndBirthDate = (_spvm.UcDateTimePeriod2VM != null) ? _spvm.UcDateTimePeriod2VM.wToDate : null; ;
                _rt.pCompNo = (_spvm.UcCompanyVM != null) ? _spvm.UcCompanyVM.wCompNo : LoginInfo.wCompNo;
                _rt.pCageCodeIn = (_spvm.UcCompanyVM != null) ? _spvm.UcCompanyVM.wCageCodeIn : LoginInfo.wCageCodeIn;
                _rt.pAgentCode = _spvm.wText1;
                _rt.pCName = _spvm.wText2;
                _rt.pNickName = _spvm.wText3;
                _rt.pTel = _spvm.wText4;
                _rt.pStype = "1";
                _rt.pType = "0";
                _rt.bUserLineGrp = LoginInfo.wLineGrp;
                _rt.pIDNo = _spvm.wText5;
                _rt.bPageNum = _UcPagerVM.PageNum;
                _rt.bPageSize = _UcPagerVM.PageSize;
                GetAgentListRp _a = await _repository.GetAgentList(_rt);
                if (_a.msg == "OK") {
                    if (_a.wRecordCount > 0) {
                        AgentListResult = new ObservableCollection<GetAgentListResult>(_a.wLst);
                        AgentResult = AgentListResult.FirstOrDefault();
                        _UcPagerVM.RecordCount = AgentListResult.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        if (_spvm != null) {
                            _spvm.ShowShortSearchPanel();
                        }
                    } else {
                        if (AgentListResult != null) {
                            AgentListResult.Clear();
                        }
                        if (AgentResult != null) {
                            AgentResult = null;
                        }
                        _UcPagerVM.RecordCount = 0;
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _a.msg);
                }
            } finally {
                IsBusy = false;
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

        //_UcUnderPagerVM_PropertyChanged
        void _UcUnderPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    if (SearchStr_Org != _spvm.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        LoadUnderData();
                    }
                    break;
            }
        }

        /*
        private void OnSelectionChangedCommand(GetAgentListResult g) {
            try {
                //  ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                if (g != null) {
                    _SelectedUnderResult = g;
                    //LoadUnderData();
                    _UcUnderPagerVM.PageNum = 1;
                }
            }

            catch (Exception) {

            }
        }
        */

        private void OnAgentSummaryCommand(object pRecord) {
            var _data = ((GetAgentListResult)pRecord);

            CreatePage(typeof(AgentSummaryView).Module.Name, typeof(AgentSummaryView).FullName, "AGENTSUMMARY", new ModelBase() { bAgentCodeIn = _data.wAgentCodeIn });

        }

        private async void OnNewAuthorizeCommand(object pRecord) {
            var _data = ((GetAgentListResult)pRecord);
            //GetAgentList.sql was changed by hk on 15-9-17, need to add reload since some properties below(like wGroupNo) are null ;
            var rp = await _repository.GetAgent_ByKey(_data.RowID);
            if (rp.msg == "OK" && rp.wResult != null) {
                Check_ActionCodeProcess("INSERT", new EditAgentMessage() {
                    RowId = ((GetAgentListResult)pRecord).RowID ?? 0,
                    pActionType = 'I',
                    bActionType = ActionType.INSERT,
                    Key = "NewAuthorize",
                    Agent = rp.wResult
                    //new GetAgent_ByKeyResult() {
                    //    RowID = _data.RowID,
                    //    wAgentCode = _data.wAgentCode,
                    //    wGroupNo = _data.wGroupNo,
                    //    wAgentNo = _data.wAgentNo,
                    //    wAgentCode_Src = _data.wAgentCode_Src,
                    //    wAgentCode_Old = _data.wAgentCode_Old,
                    //    wAgentCode_Display = _data.wAgentCode_Display,
                    //    wAgentCodeIn = _data.wAgentCodeIn,
                    //    wCName = _data.wCName,
                    //    wAgentLevel = _data.wAgentLevel,
                    //    wShareGrp = _data.wShareGrp,
                    //    wLineGrp = _data.wLineGrp
                    //}
                });
            }
        }

        private async void OnNewUnderAgentCommand(object pRecord) {
            var _data = ((GetAgentListResult)pRecord);
            //GetAgentList.sql was changed by hk on 15-9-17, need to add reload since some properties below(like wGroupNo) are null ;
            var rp = await _repository.GetAgent_ByKey(_data.RowID);
            if (rp.msg == "OK" && rp.wResult != null) {
                Check_ActionCodeProcess("INSERT", new EditAgentMessage() {
                    RowId = _data.RowID ?? 0,
                    pActionType = 'I',
                    bActionType = ActionType.INSERT,
                    Key = "NewUnderAgent",
                    Agent = rp.wResult
                    //new GetAgent_ByKeyResult() {
                    //    RowID = _data.RowID,
                    //    wAgentCode = _data.wAgentCode,
                    //    wGroupNo = _data.wGroupNo,
                    //    wAgentCodeIn = _data.wAgentCodeIn,
                    //    wCName = _data.wCName,
                    //    wAgentLevel = _data.wAgentLevel,
                    //    wIsShareGrp = _data.wIsShareGrp,
                    //    wShareLevel = _data.wShareLevel,
                    //    wShareGrp = _data.wShareGrp,
                    //    wLineGrp = _data.wLineGrp
                    //}
                });
            }
        }

        private void EditData(object pRecord) {
            var obj = (GetAgentListResult)pRecord;
            string _helpKey = "EditAgent";
            if (obj.wType == "STORE") {
                _helpKey = "EditStore";
            }

            __PageAgentCodeIn = obj.wAgentCodeIn;

            if (obj.wAuthIdentity == "MDBOSS") {
                Check_ActionCodeProcess("MDEDIT", new EditAgentMessage() {
                    RowId = obj.RowID ?? 0,
                    pActionType = 'U',
                    bActionType = ActionType.EDIT,
                    Key = _helpKey,
                    UpLvlAgentCodeIn = obj.wUpLvlAgentCodeIn,
                    pAgentType = obj.wType
                });
            } else {
                Check_ActionCodeProcess("EDIT", new EditAgentMessage() {
                    RowId = obj.RowID ?? 0,
                    pActionType = 'U',
                    bActionType = ActionType.EDIT,
                    Key = _helpKey,
                    UpLvlAgentCodeIn = obj.wUpLvlAgentCodeIn,
                    pAgentType = obj.wType
                });
            }

        }

        private async void LoadUnderData() {
            if (AgentResult != null) {
                try {
                    IsUnderBusy = true;
                    GetAgentListRt _upderRt = new GetAgentListRt();
                    _upderRt.bIp = string.Empty;
                    _upderRt.bUsrId = LoginInfo.wUserId;
                    _upderRt.bToken = string.Empty;
                    _upderRt.bPageSize = _UcUnderPagerVM.PageSize;
                    _upderRt.bPageNum = _UcUnderPagerVM.PageNum;

                    _upderRt.pAgentCodeIn = AgentResult.wAgentCodeIn;
                    _upderRt.pShowLevel = "";
                    _upderRt.pStype = "0";
                    _upderRt.pAgentCode = "";
                    _upderRt.pTel = "";
                    _upderRt.pCName = "";
                    _upderRt.bUserLineGrp = "";
                    _upderRt.pType = "1";
                    //if (AgentUnderListResult != null) {
                    //    AgentUnderListResult.Clear();
                    //    _UcUnderPagerVM.RecordCount = 0;
                    //}
                    GetAgentListRp _a = await _repository.GetAgentList(_upderRt);
                    if (_a.msg == "OK") {
                        if (_a.wRecordCount > 0) {
                            AgentUnderListResult = new ObservableCollection<GetAgentListResult>(_a.wLst);
                            _UcUnderPagerVM.RecordCount = _a.wLst.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        } else {
                            if (AgentUnderListResult != null) {
                                AgentUnderListResult.Clear();
                            }
                            _UcUnderPagerVM.RecordCount = 0;

                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _a.msg);
                    }
                } finally {
                    IsUnderBusy = false;
                }
            }
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
 
            if (pActionType == "SEARCH_SECRET" && pFunctionCd == ViewModelCode.AGENTLST) {
                if (pParam.bType == "ShowNameColumn") { VisNameColumn = true; return; }
                if (pParam.bType == "ShowNickNameColumn") {VisNickNameColumn = true; return;}
                if (pParam.bType == "ShowUNameColumn") {VisUNameColumn = true;  return;}
            }

            
           // Core View
            if (pActionType == "MDEDIT") {
                CreatePageAgentDtl_MD(pParam);
            } else if (pActionType == "SHOWTEL") {
                if (AgentListResult.Count > 0) {
                    AgentListResult.ToList().ForEach(q => q.wIsShowTel = true);
                }
            } else {
                CreatePageAgentDtl(pParam);
            }


        }

        private void CreatePageAgentDtl(ModelBase pParam) {

            if (base.BaseIsTelB) {
                CreatePage(typeof(AgentDtlV2View).Module.Name, typeof(AgentDtlV2View).FullName, "AGENTDTL", pParam, pParam.bActionType);
            } else {
                CreatePage(typeof(AgentDtlView).Module.Name, typeof(AgentDtlView).FullName, "AGENTDTL", pParam, pParam.bActionType);
            }

        }

        private void CreatePageAgentDtl_MD(ModelBase pParam) {
            CreatePage(typeof(AgentDtlMDBossView).Module.Name, typeof(AgentDtlMDBossView).FullName, "AGENTDTL", pParam, pParam.bActionType);
        }

        private void OnShowTel() {
            Check_ActionCodeProcess("SHOWTEL", new ModelBase() { }, "AGENTLST");
        }
        #endregion



        private void OnShowNameColumnCommand() {

            if (!VisNameColumn) {
                //AuthorizedModel _Authorized = __Authorized;
                //__Authorized = null;

                SearchStr = "戶口列表 - 中文名字";
                Check_ActionCodeProcess("SEARCH_SECRET", new ModelBase { bFunctionCd = ViewModelCode.AGENTLST, bType = "ShowNameColumn" }, ViewModelCode.AGENTLST);

                SearchStr = "";

            }
        }

        private void OnShowNickNameColumnCommand() {

            if (!VisNickNameColumn) {
                //AuthorizedModel _Authorized = __Authorized;
                //__Authorized = null;

                SearchStr = "戶口列表 - 別名";
                Check_ActionCodeProcess("SEARCH_SECRET", new ModelBase { bFunctionCd = ViewModelCode.AGENTLST, bType = "ShowNickNameColumn" }, ViewModelCode.AGENTLST);

                SearchStr = "";

            }
        }

        private void OnShowUNameColumnCommand() {

            if (!VisUNameColumn) {
                //AuthorizedModel _Authorized = __Authorized;
                //__Authorized = null;

                SearchStr = "戶口列表 - 下線中文名字";
                Check_ActionCodeProcess("SEARCH_SECRET", new ModelBase { bFunctionCd = ViewModelCode.AGENTLST, bType = "ShowUNameColumn" }, ViewModelCode.AGENTLST);

                SearchStr = "";

            }
        }


    }
}
