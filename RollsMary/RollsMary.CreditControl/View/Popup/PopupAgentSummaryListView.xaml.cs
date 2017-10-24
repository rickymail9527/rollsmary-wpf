using RollsMary.Base.View;

namespace RollsMary.CreditControl.View.Popup {

    /// <summary>
    /// Description for PopupActionBy.
    /// </summary>
    public partial class PopupAgentSummaryListView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the PopupActionBy class.
        /// </summary>
        public PopupAgentSummaryListView() {
            this.DataContext = ViewModel.ViewModelLocator.PopupAgentSummaryList(null);
            InitializeComponent();
        }

        public PopupAgentSummaryListView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.PopupAgentSummaryList(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupAgentSummaryList(null);
        }
    }
}