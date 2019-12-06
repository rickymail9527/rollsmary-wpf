using RollsMary.Base.View;

namespace RollsMary.Marketing.View.PopUp {
    /// <summary>
    /// Interaction logic for MDAgentFollowPreviewView.xaml
    /// </summary>
    public partial class MDAgentFollowPreviewView : BaseCore {
        public MDAgentFollowPreviewView() {
            this.DataContext = Marketing.ViewModel.ViewModelLocator.MDAgentFollowPreviewView(null);
            InitializeComponent();
        }

        public MDAgentFollowPreviewView(string pKey = null) {
            this.DataContext = Marketing.ViewModel.ViewModelLocator.MDAgentFollowPreviewView(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = Marketing.ViewModel.ViewModelLocator.MDAgentFollowPreviewView(null);
        }
    }
}
