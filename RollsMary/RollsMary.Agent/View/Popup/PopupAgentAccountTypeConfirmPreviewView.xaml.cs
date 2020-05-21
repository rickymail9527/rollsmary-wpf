using RollsMary.Base.View;
namespace RollsMary.Agent.View.Popup {
    /// <summary>
    /// Interaction logic for PopupAgentAccountTypeConfirmPreviewView.xaml
    /// </summary>
    public partial class PopupAgentAccountTypeConfirmPreviewView : BaseCore {
        public PopupAgentAccountTypeConfirmPreviewView() {
            this.DataContext = ViewModel.ViewModelLocator.PopupAgentAccountTypeConfirmPreview(null);
            InitializeComponent();
        }

        public PopupAgentAccountTypeConfirmPreviewView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.PopupAgentAccountTypeConfirmPreview(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupAgentAccountTypeConfirmPreview(null);
        }
    }
}
