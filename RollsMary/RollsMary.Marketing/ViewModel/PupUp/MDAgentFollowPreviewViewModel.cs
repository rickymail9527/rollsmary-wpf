using RollsMary.Marketing.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;

namespace RollsMary.Marketing.ViewModel.PopUp {
    public class MDAgentFollowPreviewViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<MDAgentFollowPreviewViewModel>(TypeKey);
        }

        private IMarketingRepository _repository;

        public MDAgentFollowPreviewViewModel(IMarketingRepository pRepository) {
            _repository = pRepository;

        }

        #region "getters and setters"





        #endregion "getters and setters"

        #region "public function"
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            //FunctionCd = ViewModelCode.MDAGENTFOLLOWDTL;
            //TitleName = Lang.typeMDAGENTFOLLOWDTL_Core;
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
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }
        #endregion "public function"

        #region "private function"

        private void LoadData() {

        }

        #endregion "private function"


    }


}
