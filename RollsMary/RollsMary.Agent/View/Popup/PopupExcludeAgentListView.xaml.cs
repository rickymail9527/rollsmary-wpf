using RollsMary.Base.View;

namespace RollsMary.Agent.View.Popup {
    /// <summary>
    /// Interaction logic for PopupExcludeAgentListView.xaml
    /// </summary>
    public partial class PopupExcludeAgentListView : BaseCore {
        public PopupExcludeAgentListView() {
            this.DataContext = ViewModel.ViewModelLocator.PopupExcludeAgentList(null);
            InitializeComponent();
        }

        public PopupExcludeAgentListView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.PopupExcludeAgentList(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupExcludeAgentList(null);
        }
    }
}
