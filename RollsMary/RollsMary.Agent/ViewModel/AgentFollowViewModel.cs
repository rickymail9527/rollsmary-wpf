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
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Agent.ViewModel {
    public class AgentFollowViewModel : RollsMary.Base.ViewModel.ViewModelBase {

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

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<AgentFollowViewModel>(TypeKey);
        }


        #region private properties
        private IAgentRepository _repository;
        private int __tempRid = 1;
        #endregion private properties

        #region Constructor
        public AgentFollowViewModel(IAgentRepository pRepository) {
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
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList1, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = Share.Global.OptionLst.DepartmentLst.OptionsAll, pUcList_ItemListName = Lang.txtDept, pUcList_ShowType = UcListShowType.ComboBox });

                    _spvm.UcAgentCodeVM.IncludeTerminate = "I";
                }
                return _spvm;
            }
        }

        private DataList<GetAgentFollowResult> __AgentFollowList = new DataList<GetAgentFollowResult>();
        public DataList<GetAgentFollowResult> AgentFollowList { get { return __AgentFollowList; } set { Set(() => AgentFollowList, ref __AgentFollowList, value); } }

        private GetAgentFollowResult __AgentFollowData = new GetAgentFollowResult();
        public GetAgentFollowResult AgentFollowData {
            get { return __AgentFollowData; }
            set {
                Set(() => AgentFollowData, ref __AgentFollowData, value);
                if (AgentFollowData != null) {
                    GetAgentFollowDtl(AgentFollowData.RowID);
                }
            }
        }

        private DataList<GetAgentFollowDtlResult> __AgentFollowDtlList = new DataList<GetAgentFollowDtlResult>();
        public DataList<GetAgentFollowDtlResult> AgentFollowDtlList { get { return __AgentFollowDtlList; } set { Set(() => AgentFollowDtlList, ref __AgentFollowDtlList, value); } }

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
            FunctionCd = ViewModelCode.AGENTFOLLOW;
            TitleName = Lang.typeAGENTFOLLOW_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            //LoadTeamList();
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
            ModelBase _param = new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.AGENTFOLLOWDTL };
            CreatePage(typeof(AgentFollowDtlView).Module.Name, typeof(AgentFollowDtlView).FullName, _param.bFunctionCd, _param, _param.bActionType);

            base.Run_AddCommand();
        }


        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            // Core View
            if (pParam.bActionType == ActionType.DELETE) {
                if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel) != MessageBoxResult.OK) {
                    return;
                }
            } else {

            }
        }

        #endregion

        #region private Function
        private async void LoadData() {
            try {
                IsBusy = true;

                GetAgentFollowRt _rt = new GetAgentFollowRt();
                _rt.pAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn ?? "";
                _rt.pDeptRid = SearchPanelVM.UcList1VM.SelectedItem == null ? 0 : SearchPanelVM.UcList1VM.KeyID ?? 0;
                _rt.pLineGrp = LoginInfo.wLineGrp;
                _rt.pStatus = 'A';
                _rt.bPageNum = _UcPagerVM.PageNum;
                _rt.bPageSize = _UcPagerVM.PageSize;

                GetAgentFollowRp _c = await _repository.GetAgentFollowAsync(_rt);
                if (_c.msg == "OK") {
                    if (_c.wRecordCount > 0) {
                        AgentFollowList = new DataList<GetAgentFollowResult>(_c.wLst);
                        _UcPagerVM.RecordCount = AgentFollowList.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        if (_spvm != null) {
                            _spvm.ShowShortSearchPanel();
                        }
                    } else {
                        _UcPagerVM.RecordCount = 0;
                        AgentFollowList = new DataList<GetAgentFollowResult>();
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

        private async void GetAgentFollowDtl(long pAgentFollowRid) {
            try {
                IsBusy = true;

                GetAgentFollowDtlRt _AgentFollowDtlRt = new GetAgentFollowDtlRt();
                _AgentFollowDtlRt.pAgentFollowRid = pAgentFollowRid;
                _AgentFollowDtlRt.pStatus = 'A';

                GetAgentFollowDtlRp _AgentFollowDtlRp = await _repository.GetAgentFollowDtlAsync(_AgentFollowDtlRt);
                if (_AgentFollowDtlRp.msg == "OK") {
                    if (_AgentFollowDtlRp.wRecordCount > 0) {
                        AgentFollowDtlList = new DataList<GetAgentFollowDtlResult>(_AgentFollowDtlRp.wLst);
                    } else {
                        //_UcPagerVM.RecordCount = 0;
                        AgentFollowDtlList = new DataList<GetAgentFollowDtlResult>();
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _AgentFollowDtlRp.msg);
                }
            } catch (System.Exception) {
                throw;
            } finally {
                IsBusy = false;
            }
        }

        private void EditData(object pRecord) {
            GetAgentFollowResult AgentFollowData = pRecord as GetAgentFollowResult;
            ModelBase _param = new ModelBase() { bData = AgentFollowData, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.AGENTFOLLOWDTL, bRowID = AgentFollowData.RowID };

            CreatePage(typeof(AgentFollowDtlView).Module.Name, typeof(AgentFollowDtlView).FullName, _param.bFunctionCd, _param, _param.bActionType);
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
