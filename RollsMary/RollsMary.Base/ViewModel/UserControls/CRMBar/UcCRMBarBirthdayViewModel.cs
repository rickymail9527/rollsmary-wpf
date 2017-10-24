using RollsMary.Base.BaseService;

namespace RollsMary.Base.ViewModel.UserControls.CRMBar {

    public class UcCRMBarBirthdayViewModel : ViewModelBase {

        public override void Cleanup() {

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcCRMBarBirthdayViewModel>(TypeKey);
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
        private SUNCRM_GetAgentProfileResult __AgentBirth;
        public SUNCRM_GetAgentProfileResult AgentBirth {
            get { return __AgentBirth; }
            set {
                Set(() => AgentBirth, ref __AgentBirth, value);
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
