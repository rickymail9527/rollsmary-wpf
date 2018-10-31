using GalaSoft.MvvmLight.Command;
using RollsMary.Agent.AgentService;
using RollsMary.Agent.Service;
using RollsMary.Agent.View.ProfileAgent;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Agent.ViewModel.ProfileAgent {
    /// <summary>
    /// Agent 個人化設定首頁
    /// </summary>
    public class ProfileAgentMthEndLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }
            _spvm.Cleanup();
            base.Cleanup();
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<RoveLstViewModel>(TypeKey);
        }

        #region private properties
        private IAgentRepository _repository;
        #endregion private properties


        public ProfileAgentMthEndLstViewModel(IAgentRepository pRepository) {
            _repository = pRepository;
        }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.PROFILEAGENTMTHENDLST;
            TitleName = Lang.typePROFILEAGENTMTHENDLST_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {

            base.Set_ViewModel();
            Run_Base_Command(CommandLst.SearchCommand);

            base.Preload();
        }

        public override void Run_ResetCommand() {
            _spvm.Reset();
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            SearchStr = _spvm.GetSearchStr();

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr_Org = _spvm.GetSearchStr();
            _UcPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }

        private ObservableCollection<GetProfileAgent_MthEndListResult> _ProfileAgentMthEndLstResult;

        public ObservableCollection<GetProfileAgent_MthEndListResult> ProfileAgentMthEndLstResult {
            get { return _ProfileAgentMthEndLstResult; }
            set { Set(() => ProfileAgentMthEndLstResult, ref _ProfileAgentMthEndLstResult, value); }
        }

        //Search Panel Binding
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    //Agent
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.AgentCode, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });

                    //連下線
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.CheckBox1, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pCheckBox_Text = "連下線" });

                }
                return _spvm;
            }
            set {
                _spvm = value;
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

        //Command Function
        public override void Run_AddCommand() {

            //CreatePage(typeof(OperateMasterFollowShiftDtlView).Module.Name, typeof(OperateMasterFollowShiftDtlView).FullName, MenuFunctionCd, new EditCustomerMessage() { RowId = -1, bActionType = ActionType.INSERT, bFunctionCd = FunctionCd }, ActionType.INSERT);

            base.Run_AddCommand();
        }


        // Command
        private ICommand _editGrid;
        public ICommand editGrid {
            get {
                if (_editGrid == null) {
                    _editGrid = new RelayCommand<object>((param) => EditData(param));
                }
                return _editGrid;
            }
        }

        private ICommand _PopUnilCommand;
        public ICommand PopUnilCommand {
            get {
                if (_PopUnilCommand == null) {
                    _PopUnilCommand = new RelayCommand<object>((param) => OnPopUnil());
                }
                return _PopUnilCommand;
            }
        }



        #region Function
        private async void LoadData() {
            try {
                IsBusy = true;
                GetProfileAgent_MthEndListRt _rt = new GetProfileAgent_MthEndListRt();
                _rt.pAgentCodeIn = (_spvm.UcAgentCodeVM != null && _spvm.UcAgentCodeVM.AgentData != null) ? _spvm.UcAgentCodeVM.AgentData.wAgentCodeIn : string.Empty;
                _rt.pIncludeSubAgent = _spvm.wCheckBox1 ?? "N";

                _rt.bPageNum = _UcPagerVM.PageNum;
                _rt.bPageSize = _UcPagerVM.PageSize;
                GetProfileAgent_MthEndListRp _a = await _repository.GetProfileAgent_MthEndList(_rt);
                if (_a.msg == "OK") {
                    if (_a.wLst.Count() > 0) {
                        ProfileAgentMthEndLstResult = new ObservableCollection<GetProfileAgent_MthEndListResult>(_a.wLst);
                        _UcPagerVM.RecordCount = ProfileAgentMthEndLstResult.Select(s => s.wRecordCount).FirstOrDefault() ?? 0; ;
                        if (_spvm != null) {
                            _spvm.ShowShortSearchPanel();
                        }
                    } else {
                        if (ProfileAgentMthEndLstResult != null) {
                            ProfileAgentMthEndLstResult.Clear();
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

        private void EditData(object pRecord) {
            Check_ActionCodeProcess("EDIT", new ModelBase() { bAgentCodeIn = ((GetProfileAgent_MthEndListResult)pRecord).wAgentCodeIn, bActionType = ActionType.EDIT });
        }

        private void OnPopUnil() {
            CreatePage(typeof(ProfileAgentMthEndUtilView).Module.Name, typeof(ProfileAgentMthEndUtilView).FullName, ViewModelCode.PROFILEAGENTMTHENDUTIL, new ModelBase() { });
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {

            CreatePage(typeof(ProfileAgentMthEndDtlView).Module.Name, typeof(ProfileAgentMthEndDtlView).FullName, MenuFunctionCd, pParam, pParam.bActionType);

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