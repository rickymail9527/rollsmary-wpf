using RollsMary.Base.View;

namespace RollsMary.Agent.View.Popup {
    /// <summary>
    /// Interaction logic for PopupListView.xaml
    /// </summary>
    public partial class PopupAgentContactListView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the PopupActionBy class.
        /// </summary>
        public PopupAgentContactListView() {
            this.DataContext = ViewModel.ViewModelLocator.PopupAgentContactList(null);
            InitializeComponent();
        }

        public PopupAgentContactListView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.PopupAgentContactList(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupAgentContactList(null);
        }
    }


}
