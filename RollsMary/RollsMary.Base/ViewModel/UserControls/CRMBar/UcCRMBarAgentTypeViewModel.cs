using RollsMary.Base.BaseService;
using System.Collections.ObjectModel;

namespace RollsMary.Base.ViewModel.UserControls.CRMBar {
    public class UcCRMBarAgentTypeViewModel : ViewModelBase {
        public override void Cleanup() {

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcCRMBarAgentTypeViewModel>(TypeKey);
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
        //private SUNCRM_GetAgentType_tagsResult __AgentType_tags;
        //public SUNCRM_GetAgentType_tagsResult AgentType_tags {
        //    get { return __AgentType_tags; }
        //    set {
        //        Set(() => AgentType_tags, ref __AgentType_tags, value);
        //    }
        //}

        private ObservableCollection<SUNCRM_GetAgentType_tagsResult> __AgentType_tagsList;
        public ObservableCollection<SUNCRM_GetAgentType_tagsResult> AgentType_tagsList { get { return __AgentType_tagsList; } set { Set(() => AgentType_tagsList, ref __AgentType_tagsList, value); } }



        #endregion

        #region public functions
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = "UCAGENTAUTH";
        }

        #endregion public functions

        #region private functions




        #endregion private functions
    }
}
