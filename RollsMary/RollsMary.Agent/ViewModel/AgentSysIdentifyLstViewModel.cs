using GalaSoft.MvvmLight.Command;
using RollsMary.Agent.AgentService;
using RollsMary.Agent.Service;
using RollsMary.Agent.View;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Agent.ViewModel {
    public class AgentSysIdentifyLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<AgentSysIdentifyLstViewModel>(TypeKey);
        }

        private AgentRepository _repository = new AgentRepository();
        public AgentSysIdentifyLstViewModel() {


        }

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
        #region "getters and setters"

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

        private ObservableCollection<GetAgentTypeImportListResult> _GetAgentTypeImportList;
        public ObservableCollection<GetAgentTypeImportListResult> GetAgentTypeImportList {
            get {
                return _GetAgentTypeImportList;
            }
            set {
                Set(() => GetAgentTypeImportList, ref _GetAgentTypeImportList, value);
            }
        }
        #endregion


        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.AGENTSYSIDENTIFYLST;
            SetDtlTitleName(Lang.txtAgentDtl);
            ModuleTitle = Lang.txtAgentDtl;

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


        public override void Run_AddCommand() {
            CreatePage(typeof(AgentSysIdentifyDtlView).Module.Name, typeof(AgentSysIdentifyDtlView).FullName, ViewModelCode.AGENTSYSIDENTIFYLST, new ModelBase() { bActionType = ActionType.INSERT, bRowID = 0 }, ActionType.INSERT);
            base.Run_AddCommand();
        }

        private async void LoadData() {
            try {
                IsBusy = true;
                GetAgentTypeImportListRt _rt = new GetAgentTypeImportListRt() { pPageNum = UcPagerVM.PageNum, pPageSize = UcPagerVM.PageSize };
                GetAgentTypeImportListRp _rp = await _repository.GetAgentTypeImportListAsync(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        GetAgentTypeImportList = new ObservableCollection<GetAgentTypeImportListResult>(_rp.wLst);
                        UcPagerVM.RecordCount = _rp.wLst.Select(p => p.wRecordCount).FirstOrDefault() ?? 0;
                    } else {
                        if (GetAgentTypeImportList != null) {
                            GetAgentTypeImportList.Clear();
                        }
                        UcPagerVM.RecordCount = 0;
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
            if (pRecord != null && pRecord is GetAgentTypeImportListResult) {
                GetAgentTypeImportListResult _model = (GetAgentTypeImportListResult)pRecord;
                CreatePage(typeof(AgentSysIdentifyDtlView).Module.Name, typeof(AgentSysIdentifyDtlView).FullName, ViewModelCode.AGENTSYSIDENTIFYDTL, new ModelBase() {
                    bData = _model, bActionType = ActionType.EDIT
                }, ActionType.EDIT);
            }

        }

    }

}
