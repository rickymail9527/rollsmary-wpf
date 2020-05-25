using RollsMary.Base.View;

namespace RollsMary.Agent.View.Popup {
    /// <summary>
    /// Interaction logic for PopUpAgentAccTypeImportPreviewView.xaml
    /// </summary>
    public partial class PopUpAgentAccTypeImportPreviewView : BaseCore {

        public PopUpAgentAccTypeImportPreviewView() {
            this.DataContext = ViewModel.ViewModelLocator.PopUpAgentAccTypeImportPreview(null);
            InitializeComponent();
        }

        public PopUpAgentAccTypeImportPreviewView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.PopUpAgentAccTypeImportPreview(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopUpAgentAccTypeImportPreview(null);
        }
    }


}
