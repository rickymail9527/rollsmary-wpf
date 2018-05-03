using RollsMary.Base.View;

namespace RollsMary.CreditControl.View.UserControls {

    /// <summary>
    /// Description for LyncsonCreditRptLstView.
    /// </summary>
    public partial class LyncsonCreditRptLstView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the LyncsonCreditRptLstView class.
        /// </summary>

        public LyncsonCreditRptLstView() {
            string pKey = null;
            this.DataContext = CreditControl.ViewModel.ViewModelLocator.LyncsonCreditRptLst(pKey);
            InitializeComponent();
            // DataContext = this;
        }
        public LyncsonCreditRptLstView(string pKey = null) {

            this.DataContext = CreditControl.ViewModel.ViewModelLocator.LyncsonCreditRptLst(pKey);
            InitializeComponent();
            // DataContext = this;
        }
    }
}