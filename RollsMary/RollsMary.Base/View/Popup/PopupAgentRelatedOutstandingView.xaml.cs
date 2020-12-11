namespace RollsMary.Base.View.Popup {
    /// <summary>
    /// Description for CreditControlLst.
    /// </summary>
    public partial class PopupAgentRelatedOutstandingView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the CreditControlLst class.
        /// </summary>
        public PopupAgentRelatedOutstandingView() {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupAgentRelatedOutstanding(null);
            InitializeComponent();
        }
        public PopupAgentRelatedOutstandingView(string pKey = null) {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupAgentRelatedOutstanding(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupAgentRelatedOutstanding(null);
        }

    }
}