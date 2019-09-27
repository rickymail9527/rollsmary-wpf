using RollsMary.Base.BaseService;
using RollsMary.Base.Service;
using System.Collections.ObjectModel;

namespace RollsMary.Base.ViewModel.UserControls {
    public class UcAgentCRMListViewModel : ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcAgentCRMListViewModel>(TypeKey);
        }

        private BaseRepository __repository = new BaseRepository();

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = "UCAGENTCRMList";
            ModuleTitle = "Uc Agent CRM List";
        }

        public UcAgentCRMListViewModel() {
            //HideColumns = LoginInfo.wLineGrp == "" ? "1,2" : "3,4";
        }

        #region Data Binding
        private string _wAgentCodeIn;

        public string wAgentCodeIn {
            get { return _wAgentCodeIn; }
            set {
                Set(() => wAgentCodeIn, ref _wAgentCodeIn, value);
                Load_AgentAuthListData(wAgentCodeIn);
                Load_AgentSubLevelListData(wAgentCodeIn);
                Load_AgentCustomerListData(wAgentCodeIn);
            }
        }

        //private string __HideColumns = "30";

        //public string HideColumns { get { return __HideColumns; } set { Set(() => HideColumns, ref __HideColumns, value); } }

        private ObservableCollection<GetAgentAuthList_ByAgentCodeInResult> _AgentAuthListData;
        public ObservableCollection<GetAgentAuthList_ByAgentCodeInResult> AgentAuthListData {
            get { return _AgentAuthListData; }
            set {
                if (AgentAuthListData == value) return;
                Set(() => AgentAuthListData, ref _AgentAuthListData, value);
            }
        }

        private ObservableCollection<GetAgentSubLevelList_ByAgentCodeInResult> _AgentSubLevelListData;
        public ObservableCollection<GetAgentSubLevelList_ByAgentCodeInResult> AgentSubLevelListData {
            get { return _AgentSubLevelListData; }
            set {
                if (AgentSubLevelListData == value) return;
                Set(() => AgentSubLevelListData, ref _AgentSubLevelListData, value);
            }
        }

        private ObservableCollection<GetAgentCustomerList_ByAgentCodeInResult> _AgentCustomerListData;
        public ObservableCollection<GetAgentCustomerList_ByAgentCodeInResult> AgentCustomerListData {
            get { return _AgentCustomerListData; }
            set {
                if (AgentCustomerListData == value) return;
                Set(() => AgentCustomerListData, ref _AgentCustomerListData, value);
            }
        }

        #endregion

        #region Function
        private async void Load_AgentAuthListData(string pAgentCodeIn) {
            if (!string.IsNullOrEmpty(pAgentCodeIn)) {
                GetAgentAuthList_ByAgentCodeInRp _u = await __repository.GetAgentAuthList_ByAgentCodeInAsync(new GetByAgentCodeIn_Base() { pAgentCodeIn = pAgentCodeIn });

                if (_u.wRecordCount > 0) {
                    AgentAuthListData = new ObservableCollection<GetAgentAuthList_ByAgentCodeInResult>(_u.wLst);
                } else {
                    AgentAuthListData = null;
                }
            } else {
                AgentAuthListData = null;
            }
        }

        private async void Load_AgentSubLevelListData(string pAgentCodeIn) {
            if (!string.IsNullOrEmpty(pAgentCodeIn)) {
                GetAgentSubLevelList_ByAgentCodeInRp _u = await __repository.GetAgentSubLevelList_ByAgentCodeInAsync(new GetByAgentCodeIn_Base() { pAgentCodeIn = pAgentCodeIn });

                if (_u.wRecordCount > 0) {
                    AgentSubLevelListData = new ObservableCollection<GetAgentSubLevelList_ByAgentCodeInResult>(_u.wLst);
                } else {
                    AgentSubLevelListData = null;
                }
            } else {
                AgentSubLevelListData = null;
            }
        }

        private async void Load_AgentCustomerListData(string pAgentCodeIn) {
            if (!string.IsNullOrEmpty(pAgentCodeIn)) {
                GetAgentCustomerList_ByAgentCodeInRp _u = await __repository.GetAgentCustomerList_ByAgentCodeInAsync(new GetByAgentCodeIn_Base() { pAgentCodeIn = pAgentCodeIn });

                if (_u.wRecordCount > 0) {
                    AgentCustomerListData = new ObservableCollection<GetAgentCustomerList_ByAgentCodeInResult>(_u.wLst);
                } else {
                    AgentCustomerListData = null;
                }
            } else {
                AgentCustomerListData = null;
            }
        }
        #endregion

    }
}