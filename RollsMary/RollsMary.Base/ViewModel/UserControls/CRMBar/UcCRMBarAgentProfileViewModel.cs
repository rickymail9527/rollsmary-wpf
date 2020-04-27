
using RollsMary.Base.BaseService;

namespace RollsMary.Base.ViewModel.UserControls.CRMBar {

    public class UcCRMBarAgentProfileViewModel : ViewModelBase {

        public override void Cleanup() {

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcCRMBarAgentProfileViewModel>(TypeKey);
        }

        #region private properties
        private string __wAgentCode = "";

        private Service.BaseRepository __repository = new Service.BaseRepository();
        #endregion private properties

        #region commands


        #endregion commands

        #region getters and setters
        private SUNCRM_GetAgentProfileResult __AgentProfile;
        public SUNCRM_GetAgentProfileResult AgentProfile {
            get { return __AgentProfile; }
            set {
                Set(() => AgentProfile, ref __AgentProfile, value);
            }
        }

        //private string __AgentColor;
        //public string AgentColor {
        //    get { return __AgentColor; }
        //    set {
        //        Set(() => AgentColor, ref __AgentColor, value);
        //    }
        //}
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