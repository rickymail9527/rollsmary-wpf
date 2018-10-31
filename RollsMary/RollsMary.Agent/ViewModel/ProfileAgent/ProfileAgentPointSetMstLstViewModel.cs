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
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Windows.Input;

namespace RollsMary.Agent.ViewModel.ProfileAgent {
    public class ProfileAgentPointSetMstLstViewModel : ViewModelBase {
        public override void Cleanup() {
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }
            if (_spvm != null) {
                _spvm.UcCompanyVM.PropertyChanged -= UcCompanyVM_PropertyChanged;
                _spvm.Cleanup();
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ProfileAgentPointSetMstLstViewModel>(TypeKey);
        }

        #region private properties
        private IAgentRepository _repository;
        #endregion private properties

        #region Constructor
        public ProfileAgentPointSetMstLstViewModel(IAgentRepository pRepository) {
            _repository = pRepository;
        }
        #endregion

        #region public function
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.PROFILEAGENTPOINTSETMSTLST;
            TitleName = Lang.typePROFILEAGENTPOINTSETMSTLST_Core;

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
            _UcPagerVM.PageSize = 9999;
            _UcPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }

        public override void Run_AddCommand() {

            //CreatePage(typeof(ProfileAgentPointSetMstDtlView).Module.Name, typeof(ProfileAgentPointSetMstDtlView).FullName, MenuFunctionCd, new ModelBase() { bData = "", bActionType = ActionType.INSERT, bFunctionCd = FunctionCd }, ActionType.INSERT);

            base.Run_AddCommand();
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {

            CreatePage(typeof(ProfileAgentPointSetMstDtlView).Module.Name, typeof(ProfileAgentPointSetMstDtlView).FullName, MenuFunctionCd, pParam, pParam.bActionType);

        }

        #endregion

        #region ICommands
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

        #region Getter / Setter
        private ObservableCollection<GetProfileAgent_PointSetMstListResult> _ProfileAgent_PointSetMstListtResult;

        public ObservableCollection<GetProfileAgent_PointSetMstListResult> ProfileAgent_PointSetMstListResult {
            get { return _ProfileAgent_PointSetMstListtResult; }
            set { Set(() => ProfileAgent_PointSetMstListResult, ref _ProfileAgent_PointSetMstListtResult, value); }
        }

        //Search Panel Binding
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Company, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pCompIsShowLocation = true, pCompIsShowCurrCode = false, pCompIsShowAllLocation = true, pCompIsShowAllCurrency = false });
                    _spvm.UcCompanyVM.wCompNo = 0;
                    _spvm.UcCompanyVM.PropertyChanged += UcCompanyVM_PropertyChanged;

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
        #endregion

        private void UcCompanyVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wLocation") {
                _spvm.UcCompanyVM.wCompNo = 0;
            }
        }

        #region private Function
        private async void LoadData() {
            try {
                IsBusy = true;
                GetProfileAgent_PointSetMstListRt _rt = new GetProfileAgent_PointSetMstListRt() { };
                _rt.pRegionGrp = _spvm.UcCompanyVM.SelectedLocation != null ? _spvm.UcCompanyVM.SelectedLocation.wLocation : string.Empty;
                _rt.pCompNo = _spvm.UcCompanyVM.wCompNo;
                _rt.pCageCodeIn = _spvm.UcCompanyVM.wCageCodeIn;

                _rt.bPageNum = _UcPagerVM.PageNum;
                _rt.bPageSize = _UcPagerVM.PageSize;
                GetProfileAgent_PointSetMstListRp _c = await _repository.GetProfileAgent_PointSetMstList(_rt);
                if (_c.msg == "OK") {
                    if (_c.wLst != null && _c.wLst.Length > 0) {
                        ProfileAgent_PointSetMstListResult = new ObservableCollection<GetProfileAgent_PointSetMstListResult>(_c.wLst);
                        _UcPagerVM.RecordCount = ProfileAgent_PointSetMstListResult.Count;
                        if (_spvm != null) {
                            _spvm.ShowShortSearchPanel();
                        }
                    } else {
                        _UcPagerVM.RecordCount = 0;
                        if (ProfileAgent_PointSetMstListResult != null) {
                            ProfileAgent_PointSetMstListResult.Clear();
                        }
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _c.msg);
                }
            } catch (Exception) {
                throw;
            } finally {
                IsBusy = false;
            }
        }

        private void EditData(object pRecord) {
            Check_ActionCodeProcess("EDIT", new ModelBase() { bData = ((GetProfileAgent_PointSetMstListResult)pRecord).wLocGrp, bActionType = ActionType.EDIT });
        }

        private void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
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
