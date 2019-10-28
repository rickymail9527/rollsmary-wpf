using RollsMary.Base.ViewModel;
using RollsMary.CreditControl.CreditControlService;
using RollsMary.Share.Global.Constants;
using System.Collections.Generic;


namespace RollsMary.CreditControl.ViewModel.UserControls {
    public class UcAgentFollowViewModel : ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcAgentFollowViewModel>(TypeKey);
        }

        private Service.ICreditControlRepository __repository;

        public UcAgentFollowViewModel(Service.ICreditControlRepository pRepository) {
            __repository = pRepository;
        }
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.UCAGENTFOLLOW;
        }

        #region Binding

        private string __wTeamName = "";
        public string wTeamName { get { return __wTeamName; } set { Set(() => wTeamName, ref __wTeamName, value); } }


        private List<GetAgentFollowDtl_ByAgentCodeInResult> __TeamStaffLst = new List<GetAgentFollowDtl_ByAgentCodeInResult>();
        public List<GetAgentFollowDtl_ByAgentCodeInResult> TeamStaffLst { get { return __TeamStaffLst; } set { Set(() => TeamStaffLst, ref __TeamStaffLst, value); } }



        #endregion Binding

    }
}
