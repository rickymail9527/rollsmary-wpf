using RollsMary.Base.View;

namespace RollsMary.CreditControl.View.UserControls {

    /// <summary>
    /// Description for LyncsonCreditRptLstView.
    /// </summary>
    public partial class LyncsonCreditRptDtlView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the LyncsonCreditRptLstView class.
        /// </summary>
        public LyncsonCreditRptDtlView() {
            string pKey = null;
            this.DataContext = CreditControl.ViewModel.ViewModelLocator.LyncsonCreditRptDtl(pKey);
            InitializeComponent();
           // DataContext = this;
        }
        public LyncsonCreditRptDtlView(string pKey = null) {
           
            this.DataContext = CreditControl.ViewModel.ViewModelLocator.LyncsonCreditRptDtl(pKey);
            InitializeComponent();
            // DataContext = this;
        }

    }
}