using RollsMary.Base.View;

namespace RollsMary.CreditControl.View {
    /// <summary>
    /// Description for CreditControlAssessView.
    /// </summary>
    public partial class CreditControlNoticeView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the CreditControlAssessView class.
        /// </summary>
        public CreditControlNoticeView() {
            this.DataContext = CreditControl.ViewModel.ViewModelLocator.CreditControlNotice(null);
            InitializeComponent();
        }

        public CreditControlNoticeView(string pKey = null) {
            this.DataContext = CreditControl.ViewModel.ViewModelLocator.CreditControlNotice(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.CreditControlNotice(null);
        }
    }
}