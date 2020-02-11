namespace RollsMary.Base.ViewModel.UserControls.CRMBar {
    public class UcCRMBarRecentTradeViewModel : ViewModelBase {

        public override void Cleanup() {

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcCRMBarRecentTradeViewModel>(TypeKey);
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


        private string __wLastHLDate;
        public string wLastHLDate {
            get { return __wLastHLDate; }
            set {
                Set(() => wLastHLDate, ref __wLastHLDate, value);
            }
        }

        #endregion

        #region public functions
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = "UCAGENTRECENTTRADE";
        }

        #endregion public functions

        #region private functions




        #endregion private functions
    }
}
