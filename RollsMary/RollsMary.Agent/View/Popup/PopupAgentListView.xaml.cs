using RollsMary.Base.View;

namespace RollsMary.Agent.View.Popup {
    /// <summary>
    /// Interaction logic for PopupListView.xaml
    /// </summary>
    public partial class PopupAgentListView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the PopupActionBy class.
        /// </summary>
        public PopupAgentListView() {
            this.DataContext = ViewModel.ViewModelLocator.PopupAgentList(null);
            InitializeComponent();
        }

        public PopupAgentListView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.PopupAgentList(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupAgentList(null);
        }
    }


}
