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
   public class ProfileAgentSettleInstantMstLstViewModel : ViewModelBase {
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

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ProfileAgentMthEndMstLstViewModel>(TypeKey);
        }

        #region private properties
        private IAgentRepository _repository;
        #endregion private properties

        public ProfileAgentSettleInstantMstLstViewModel(IAgentRepository pRepository) {
            _repository = pRepository;
        }
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.PROFILEAGENTSETTLEINSTANTMSTLST;
            TitleName = Lang.typePROFILEAGENTSETTLEINSTANTMSTLST_Core;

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


        private ObservableCollection<GetProfileAgent_MthEndMstListResult> _ProfileAgentMthEndMstLstResult;

        public ObservableCollection<GetProfileAgent_MthEndMstListResult> ProfileAgentMthEndMstLstResult {
            get { return _ProfileAgentMthEndMstLstResult; }
            set { Set(() => ProfileAgentMthEndMstLstResult, ref _ProfileAgentMthEndMstLstResult, value); }
        }

        //Search Panel Binding
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Company, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pCompIsShowLocation = true, pCompIsShowCurrCode = true, pCompIsShowAllLocation = true, pCompIsShowAllCurrency = true });
                    _spvm.UcCompanyVM.wCurrCode = "";
                    _spvm.UcCompanyVM.wCompNo = 0;
                    _spvm.UcCompanyVM.PropertyChanged += UcCompanyVM_PropertyChanged;

                }
                return _spvm;
            }
            set {
                _spvm = value;
            }
        }

        private void UcCompanyVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wLocation") {
                _spvm.UcCompanyVM.wCurrCode = "";
                _spvm.UcCompanyVM.wCompNo = 0;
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
        #region Function
        private async void LoadData() {
            try {
                IsBusy = true;
                GetProfileAgent_MthEndMstListRt _rt = new GetProfileAgent_MthEndMstListRt() { };
                _rt.pSetType = "MTHEND";
                _rt.pCageCodeIn = _spvm.UcCompanyVM.wCageCodeIn;
                _rt.pCompNo = _spvm.UcCompanyVM.wCompNo;
                _rt.pCurrCode = _spvm.UcCompanyVM.wCurrCode;
                _rt.pRegionGrp = _spvm.UcCompanyVM.SelectedLocation != null ? _spvm.UcCompanyVM.SelectedLocation.wLocation : string.Empty; ;

                _rt.bPageNum = _UcPagerVM.PageNum;
                _rt.bPageSize = _UcPagerVM.PageSize;
                GetProfileAgent_MthEndMstListRp _c = await _repository.GetProfileAgent_MthEndMstList(_rt);
                if (_c.msg == "OK") {
                    if (_c.wLst != null && _c.wLst.Length > 0) {
                        ProfileAgentMthEndMstLstResult = new ObservableCollection<GetProfileAgent_MthEndMstListResult>(_c.wLst);
                        _UcPagerVM.RecordCount = ProfileAgentMthEndMstLstResult.Count;
                        if (_spvm != null) {
                            _spvm.ShowShortSearchPanel();
                        }
                    } else {
                        _UcPagerVM.RecordCount = 0;
                        if (ProfileAgentMthEndMstLstResult != null) {
                            ProfileAgentMthEndMstLstResult.Clear();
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
            Check_ActionCodeProcess("EDIT", new ModelBase() { bData = ((GetProfileAgent_MthEndMstListResult)pRecord).wLocGrp, bActionType = ActionType.EDIT });
        }


        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {

            CreatePage(typeof(ProfileAgentSettleInstantMstDtlView).Module.Name, typeof(ProfileAgentSettleInstantMstDtlView).FullName, MenuFunctionCd, pParam, pParam.bActionType);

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
