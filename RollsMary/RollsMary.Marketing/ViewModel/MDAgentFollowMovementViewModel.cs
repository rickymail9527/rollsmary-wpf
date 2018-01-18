using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Marketing.MarketingService;
using RollsMary.Marketing.Service;
using RollsMary.Marketing.View;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Windows.Input;

namespace RollsMary.Marketing.ViewModel {
    public class MDAgentFollowMovementViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }
            if (_spvm != null) {
                _spvm.UcList3VM.PropertyChanged -= UcList3VM_PropertyChanged;
                _spvm.Cleanup();
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<MDAgentFollowMovementViewModel>(TypeKey);
        }

        private IMarketingRepository _repository;

        public MDAgentFollowMovementViewModel(IMarketingRepository pRepository) {
            _repository = pRepository;

        }

        #region "getters and setters"

        //Search Panel Binding
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    //戶口
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.AgentCode,
                        pSeq = 1,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel
                    });

                    InitControl();

                }
                return _spvm;
            }

        }

        private UcPagerViewModel _UcPagerVM;

        public UcPagerViewModel UcPagerVM {
            get {
                if (_UcPagerVM == null) {
                    _UcPagerVM = new UcPagerViewModel();
                    _UcPagerVM.PageSize = 20;
                    _UcPagerVM.PageNum = 1;
                    _UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return _UcPagerVM;
            }
        }

        private ObservableCollection<GetMDAgentFollowMovementResult> _MDAgentFollowMovementList;
        public ObservableCollection<GetMDAgentFollowMovementResult> MDAgentFollowMovementList {
            get {
                return _MDAgentFollowMovementList;
            }
            set {
                Set(() => MDAgentFollowMovementList, ref _MDAgentFollowMovementList, value);
            }
        }


        #endregion "getters and setters"

        #region "Command"
        private ICommand _EditGrid;
        public ICommand EditGrid {
            get {
                if (_EditGrid == null) {
                    _EditGrid = new RelayCommand<object>((param) => EditData(param));
                }
                return _EditGrid;
            }
        }
        #endregion "Command"

        #region "public function"
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.MDAGENTFOLLOWMOVEMENT;
            TitleName = Lang.typeMDAGENTFOLLOWMOVEMENT_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        public override void Run_SearchCommand() {
            LoadData();

            base.Run_SearchCommand();
        }


        public override void Run_ResetCommand() {
            InitControl();
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override void Run_AddCommand() {
            CreatePage(typeof(MDAgentFollowMovementDtlView).Module.Name, typeof(MDAgentFollowMovementDtlView).FullName, ViewModelCode.OPERATETRANDTL, new ModelBase() { bActionType = ActionType.INSERT, bRowID = 0 }, ActionType.INSERT);
            base.Run_AddCommand();
        }

        #endregion "public function"

        #region "private function"
        private void InitControl() {
            _spvm.Reset();
        }

        private void UcList3VM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {

        }

        private async void LoadData() {
            try {
                IsBusy = true;
                GetMDAgentFollowMovementRt _rt = new GetMDAgentFollowMovementRt() { pUsrRid = LoginInfo.wUserRid ?? 0, pLineGrp = LoginInfo.wLineGrp };
                GetMDAgentFollowMovementRp _rp = await _repository.GetMDAgentFollowMovementAsync(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        MDAgentFollowMovementList = new ObservableCollection<GetMDAgentFollowMovementResult>(_rp.wLst);
                    } else {
                        if (MDAgentFollowMovementList != null) {
                            MDAgentFollowMovementList.Clear();
                        }
                    }

                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _rp.msg);
                }


            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    LoadData();
                    break;
            }
        }

        private void EditData(object pRecord) {
            if (pRecord != null && pRecord is GetMDAgentFollowMovementResult) {
                GetMDAgentFollowMovementResult _model = (GetMDAgentFollowMovementResult)pRecord;
                CreatePage(typeof(MDAgentFollowMovementDtlView).Module.Name, typeof(MDAgentFollowMovementDtlView).FullName, ViewModelCode.OPERATETRANDTL, new ModelBase() { bRowID = _model.RowID, bData = _model, bActionType = ActionType.UPDATE }, ActionType.EDIT);
            }

        }

        #endregion "private function"


    }


}
