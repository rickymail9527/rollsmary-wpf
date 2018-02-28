using GalaSoft.MvvmLight.Command;
using RollsMary.Base.BaseService;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Base.ViewModel.UserControls.CRMBar {
    public class UcCRMBarAgentFollowViewModel : ViewModelBase {

        public override void Cleanup() {

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcCRMBarAgentFollowViewModel>(TypeKey);
        }

        #region private properties
        //private string __wAuthCName = "";
        //private string __wAgentCodeIn = "";
        //private string __wAuthAgentCodeIn = null;

        private Service.BaseRepository __repository = new Service.BaseRepository();
        public UcCRMBarAgentFollowViewModel() {
            NextAgentFollowCommand = new RelayCommand(OnNextAgentFollowCommand);
            PreAgentFollowCommand = new RelayCommand(OnPreAgentFollowCommand);
        }
        #endregion private properties

        #region commands


        #endregion commands

        #region getters and setters
        public RelayCommand NextAgentFollowCommand { get; private set; }
        public RelayCommand PreAgentFollowCommand { get; private set; }


        private List<SUNCRM_GetAgentFollowResult> __AgentFollowLst;
        public List<SUNCRM_GetAgentFollowResult> AgentFollowLst {
            get { return __AgentFollowLst; }
            set {
                Set(() => AgentFollowLst, ref __AgentFollowLst, value);
            }
        }

        private string __wTeamName;
        public string wTeamName {
            get { return __wTeamName; }
            set {
                Set(() => wTeamName, ref __wTeamName, value);
            }
        }

        private string __wUsrCName;
        public string wUsrCName {
            get { return __wUsrCName; }
            set {
                Set(() => wUsrCName, ref __wUsrCName, value);
            }
        }

        private string __wPhone;
        public string wPhone {
            get { return __wPhone; }
            set {
                Set(() => wPhone, ref __wPhone, value);
            }
        }

        private bool __wIsMDTranFollow;
        public bool wIsMDTranFollow {
            get { return __wIsMDTranFollow; }
            set {
                Set(() => wIsMDTranFollow, ref __wIsMDTranFollow, value);
            }
        }

        private bool __wIsMainInCharge;
        public bool wIsMainInCharge {
            get { return __wIsMainInCharge; }
            set {
                Set(() => wIsMainInCharge, ref __wIsMainInCharge, value);
            }
        }

        private string __wTitleLeader;
        public string wTitleLeader {
            get { return __wTitleLeader; }
            set {
                Set(() => wTitleLeader, ref __wTitleLeader, value);
            }
        }

        private bool __wHasLeader;
        public bool wHasLeader {
            get { return __wHasLeader; }
            set {
                Set(() => wHasLeader, ref __wHasLeader, value);
            }
        }

        private string __wLeaderCName;
        public string wLeaderCName {
            get { return __wLeaderCName; }
            set {
                Set(() => wLeaderCName, ref __wLeaderCName, value);
            }
        }

        private string __wLeaderPhone;
        public string wLeaderPhone {
            get { return __wLeaderPhone; }
            set {
                Set(() => wLeaderPhone, ref __wLeaderPhone, value);
            }
        }

        private int __AgentIndex;
        public int AgentIndex {
            get { return __AgentIndex; }
            set {
                Set(() => AgentIndex, ref __AgentIndex, value);
                LoadAgentFollow();
            }
        }

        private int __MaxAgentIndex;
        public int MaxAgentIndex {
            get { return __MaxAgentIndex; }
            set {
                Set(() => MaxAgentIndex, ref __MaxAgentIndex, value);
            }
        }
        #endregion

        #region public functions
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = "UCAGENTAUTH";
        }

        public void LoadAgentFollow() {
            if (AgentFollowLst.Count > 0) {
                wTeamName = AgentFollowLst[AgentIndex].wTeamName;
                wUsrCName = AgentFollowLst[AgentIndex].wDeptCode_CRM + " | " + AgentFollowLst[AgentIndex].wUsrCName;
                wPhone = AgentFollowLst[AgentIndex].wPhone;
                wIsMDTranFollow = AgentFollowLst[AgentIndex].wIsMDTranFollow == "Y" ? true : false;
               //跟Design 2018-02-27 23:19  wIsMainInCharge = AgentFollowLst[AgentIndex].wIsMainInCharge == 'Y' ? true : false;

                //var leader = AgentFollowLst.Find(x => x.wIsMainInCharge == 'Y' && x.wTeamRid == AgentFollowLst[AgentIndex].wTeamRid);
               
            }
        }

        public void SetAgentFollowLstAndLeader(List<SUNCRM_GetAgentFollowResult> pAllFollowList) {
            SUNCRM_GetAgentFollowResult _leader = null;
            if (pAllFollowList==null) {
                AgentFollowLst = new List<SUNCRM_GetAgentFollowResult>();
            } else {
                AgentFollowLst = pAllFollowList.Where(s => s.wIsMainInCharge == 'N').ToList();
                _leader = pAllFollowList.Where(s => s.wIsMainInCharge == 'Y').FirstOrDefault();

            }

            if (_leader != null) {
                wHasLeader = true;
                wTitleLeader = Lang.txtLeader;
                wLeaderCName = _leader.wDeptCode_CRM + " | " +_leader.wUsrCName;
                wLeaderPhone = _leader.wPhone;
            } else {
                wHasLeader = false;
                wTitleLeader = "";
                wLeaderCName = "";
                wLeaderPhone = "";
            }


        }
        #endregion public functions

        #region private functions





        private void OnNextAgentFollowCommand() {
            if (AgentFollowLst != null) {
                if (AgentIndex + 1 <= MaxAgentIndex - 1) {
                    AgentIndex = AgentIndex + 1;
                }
            }
        }

        private void OnPreAgentFollowCommand() {
            if (AgentFollowLst != null) {
                if (AgentIndex - 1 >= 0) {
                    AgentIndex = AgentIndex - 1;
                }
            }
        }

        #endregion private functions
    }
}
