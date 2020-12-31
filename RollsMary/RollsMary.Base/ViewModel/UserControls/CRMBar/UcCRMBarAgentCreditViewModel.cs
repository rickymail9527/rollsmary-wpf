namespace RollsMary.Base.ViewModel.UserControls.CRMBar {
    public class UcCRMBarAgentCreditViewModel : ViewModelBase {

        public override void Cleanup() {

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcCRMBarAgentCreditViewModel>(TypeKey);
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
        private string __CreditRemark;
        public string CreditRemark {
            get { return __CreditRemark; }
            set {
                Set(() => CreditRemark, ref __CreditRemark, value);
            }
        }
        private string __HasCredit;
        public string HasCredit {
            get { return __HasCredit; }
            set {
                Set(() => HasCredit, ref __HasCredit, value);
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
