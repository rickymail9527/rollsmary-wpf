namespace RollsMary.Base.ViewModel.UserControls.CRMBar {
    public class UcCRMBarAgentLastCheckInViewModel : ViewModelBase {

        public override void Cleanup() {

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcCRMBarAgentLastCheckInViewModel>(TypeKey);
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
        private string __Title;
        public string Title {
            get { return __Title; }
            set {
                Set(() => Title, ref __Title, value);
            }
        }

        private string __LastCheck_AMT;
        public string LastCheck_AMT {
            get { return __LastCheck_AMT; }
            set {
                Set(() => LastCheck_AMT, ref __LastCheck_AMT, value);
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





        #endregion private functions
    }
}
