using System.Collections.Generic;

namespace RollsMary.Base.ViewModel.UserControls.CRMBar {
    public class UcCRMBarAgentExpensesViewModel : ViewModelBase {

        public override void Cleanup() {

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcCRMBarAgentExpensesViewModel>(TypeKey);
        }

        private Service.BaseRepository __repository = new Service.BaseRepository();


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

        private string __wAvgExpAmtHKD;
        public string wAvgExpAmtHKD {
            get { return __wAvgExpAmtHKD; }
            set {
                Set(() => wAvgExpAmtHKD, ref __wAvgExpAmtHKD, value);
            }
        }
        private string __wSuggestRefuneAmtHKD;
        public string wSuggestRefuneAmtHKD {
            get { return __wSuggestRefuneAmtHKD; }
            set {
                Set(() => wSuggestRefuneAmtHKD, ref __wSuggestRefuneAmtHKD, value);
            }
        }

        private List<Icon> __IconList;
        public List<Icon> IconList {
            get { return __IconList; }
            set {
                Set(() => IconList, ref __IconList, value);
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

    public class Icon {

        public string RatioColor { get; set; }
        public string BackColor { get; set; }
        public decimal RatioOffset { get; set; }
        public decimal BackOffset { get; set; }
        public string Text { get; set; }


    }
}
