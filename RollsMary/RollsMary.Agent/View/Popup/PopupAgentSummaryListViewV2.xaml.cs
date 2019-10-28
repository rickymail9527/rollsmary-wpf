using RollsMary.Base.View;

namespace RollsMary.Agent.View.Popup {

    /// <summary>
    /// Description for PopupActionBy.
    /// </summary>
    public partial class PopupAgentSummaryListViewV2 : BaseCore {

        /// <summary>
        /// Initializes a new instance of the PopupActionBy class.
        /// </summary>
        public PopupAgentSummaryListViewV2() {
            this.DataContext = ViewModel.ViewModelLocator.PopupAgentSummaryListV2(null);
            InitializeComponent();
        }

        public PopupAgentSummaryListViewV2(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.PopupAgentSummaryListV2(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupAgentSummaryListV2(null);
        }
    }
}