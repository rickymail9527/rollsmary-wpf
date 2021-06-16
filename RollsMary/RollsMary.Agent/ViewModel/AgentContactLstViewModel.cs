using GalaSoft.MvvmLight.Command;
using RollsMary.Agent.AgentService;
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
using System.Windows.Input;

namespace RollsMary.Agent.ViewModel {
    public class AgentContactLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }
            if (_spvm != null) {
                _spvm.Cleanup();
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<AgentContactLstViewModel>(TypeKey);
        }

        #region private properties
        private IAgentRepository _repository;
        #endregion

        #region Constructor
        public AgentContactLstViewModel(IAgentRepository pRepository) {
            _repository = pRepository;

        }
        #endregion

        #region getters and setters
        //Search Panel Binding
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.AgentCode, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcDepartment, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList1, pSeq = 3, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = Share.Global.OptionLst.AgentContactMethodLst.OptionsAll, pUcList_ItemListName = Lang.wContactMethod });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.DateTimePeriod, pSeq = 4, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });

                    SetInitSearchPanel();
                }
                return _spvm;
            }
        }

        private DataList<GetAgentContactResult> _AgentContactList = new DataList<GetAgentContactResult>();
        public DataList<GetAgentContactResult> AgentContactList { get { return _AgentContactList; } set { Set(() => AgentContactList, ref _AgentContactList, value); } }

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

        #endregion

        #region Command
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
        #endregion

        #region public function
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.AGENTCONTACTLST;
            TitleName = Lang.typeAGENTCONTACTLST_CORE;

            base.Set_ViewModel();
        }

        public override void Preload() {
            //LoadTeamList();
            _spvm.UcAgentCodeVM.wAgentCodeIn = ParamIn.bAgentCodeIn ?? "";

            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        public override void Run_ResetCommand() {
            if (_spvm != null) {
                _spvm.Reset();
            }
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            SearchStr = _spvm.GetSearchStr();

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr_Org = _spvm.GetSearchStr();
            LoadData();
            base.Run_SearchCommand();
        }

        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.AGENTFOLLOWDTL, bAgentCodeIn = ParamIn.bAgentCodeIn };

            //CreatePage(typeof(AgentContactDtlView).Module.Name, typeof(AgentContactDtlView).FullName, _param.bFunctionCd, _param, _param.bActionType);
            CreatePopup(typeof(AgentContactDtlView).Module.Name, typeof(AgentContactDtlView).FullName, "AGENTCONTACTDTLVIEW", _param, true, _param.bActionType, false);

            base.Run_AddCommand();
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            //LoadData();
            if (pFunctionCd == "AGENTCONTACTDTLVIEW" && pRtnType == PopupResultType.Success) {
                Run_Base_Command(CommandLst.SearchCommand);
            }            
        }

        #endregion

        #region private Function
        private void SetInitSearchPanel() {

            // 部門, 小組, 組員
            _spvm.UcDepartmentVM.wDepartmentRid = 0;
            _spvm.UcDepartmentVM.wTeamRid = 0;
            _spvm.UcDepartmentVM.wTeamMemberRid = 0;
            //_spvm.UcDepartmentVM.IsShowTeamMember = false;

            _spvm.UcDateTimePeriodVM.IsShowDateShift = false;
        }

        private async void LoadData() {
            try {
                IsBusy = true;

                GetAgentContactRt _rt = new GetAgentContactRt();
                _rt.pAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn ?? "";
                _rt.pDeptRid = 0;
                _rt.pTeamRid = 0;
                _rt.pUsrRid = 0;
                _rt.pContactMethod = SearchPanelVM.UcList1VM.SelectedItem == null ? "" : SearchPanelVM.UcList1VM.Key ?? "";
                _rt.pLineGrp = LoginInfo.wLineGrp; //2017-05-15 R#30577 加上wLineGrp處理
                _rt.pFmDate = _spvm.UcDateTimePeriodVM.wFmDateTime;
                _rt.pToDate = _spvm.UcDateTimePeriodVM.wToDateTime;
                _rt.pPageNum = _UcPagerVM.PageNum;
                _rt.pPageSize = _UcPagerVM.PageSize;

                GetAgentContactRp _c = await _repository.GetAgentContact(_rt);
                if (_c.msg == "OK") {
                    if (_c.wRecordCount > 0) {
                        AgentContactList = new DataList<GetAgentContactResult>(_c.wLst);
                        _UcPagerVM.RecordCount = (int)AgentContactList[0].wRecordCount;
                        if (_spvm != null) {
                            _spvm.ShowShortSearchPanel();
                        }
                    } else {
                        _UcPagerVM.RecordCount = 0;
                        AgentContactList = new DataList<GetAgentContactResult>();
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _c.msg);
                }
            } catch (System.Exception) {
                throw;
            } finally {
                IsBusy = false;
            }
        }

        private void EditData(object pRecord) {
            GetAgentContactResult AgentContactData = pRecord as GetAgentContactResult;
            ModelBase _param = new ModelBase() { bData = AgentContactData, bActionType = ActionType.EDIT, bFunctionCd = ViewModelCode.AGENTFOLLOWDTL, bRowID = AgentContactData.RowID };

            //CreatePage(typeof(AgentContactDtlView).Module.Name, typeof(AgentContactDtlView).FullName, _param.bFunctionCd, _param, _param.bActionType);
            CreatePopup(typeof(AgentContactDtlView).Module.Name, typeof(AgentContactDtlView).FullName, "", _param, true, _param.bActionType, false);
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

        #endregion

    }

}