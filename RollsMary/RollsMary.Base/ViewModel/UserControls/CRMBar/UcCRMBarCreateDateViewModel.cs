using RollsMary.Base.BaseService;
using System.Windows;

namespace RollsMary.Base.ViewModel.UserControls.CRMBar {
    public class UcCRMBarCreateDateViewModel : ViewModelBase {

        public override void Cleanup() {

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcCRMBarCreateDateViewModel>(TypeKey);
        }

        #region private properties
        //private string __wAuthCName = "";
        //private string __wAgentCodeIn = "";
        //private string __wAuthAgentCodeIn = null;

        private Service.BaseRepository __repository = new Service.BaseRepository();
        #endregion private properties

        #region commands


        #endregion commands

        #region getters and setters
        private SUNCRM_GetAgentProfileResult __AgentCreateDate;
        public SUNCRM_GetAgentProfileResult AgentCreateDate {
            get { return __AgentCreateDate; }
            set {
                Set(() => AgentCreateDate, ref __AgentCreateDate, value);
            }
        }

        private string __wCreateDateStr;
        public string wCreateDateStr {
            get { return __wCreateDateStr; }
            set {
                Set(() => wCreateDateStr, ref __wCreateDateStr, value);
            }
        }

        private Visibility __wIsNewRegistered;

        public Visibility wIsNewRegistered {
            get { return __wIsNewRegistered; }
            set {
                Set(() => wIsNewRegistered, ref __wIsNewRegistered, value);
            }

        }

        private Visibility __AgentTypeVis;
        public Visibility AgentTypeVis {
            get { return __AgentTypeVis; }
            set {
                Set(() => AgentTypeVis, ref __AgentTypeVis, value);
            }
        }

        private string __AgentTypeStr;
        public string AgentTypeStr {
            get { return __AgentTypeStr; }
            set {
                Set(() => AgentTypeStr, ref __AgentTypeStr, value);
            }
        }

        private string __AgentTypeBackColor;
        public string AgentTypeBackColor {
            get { return __AgentTypeBackColor; }
            set {
                Set(() => AgentTypeBackColor, ref __AgentTypeBackColor, value);
            }
        }

        #endregion

        #region public functions
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = "UCAGENTAUTH";
        }

        #endregion public functions

        #region private functions





        //public async void GetAgentProfile(string pAgentCodeIn) {
        //    GetAgentCRMBarByKeyRt _rt = new GetAgentCRMBarByKeyRt() {
        //        AgentCodeIn = pAgentCodeIn
        //    };
        //    GetAgentProfileRp _rtn = await __repository.GetAgentProfileAsync(_rt);
        //    if (_rtn != null) {
        //        AgentProfile = _rtn.wData;
        //    } else {
        //        AgentProfile = null;
        //    }
        //}


        #endregion private functions
    }
}
