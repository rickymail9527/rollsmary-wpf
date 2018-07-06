namespace RollsMary.Base.View.Popup {
    /// <summary>
    /// Interaction logic for PopupSMSPreviewView.xaml
    /// </summary>
    public partial class PopupSMSPreviewView : BaseCore {
        public PopupSMSPreviewView() {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupSMSPreview(null);
            InitializeComponent();
        }

        public PopupSMSPreviewView(string pKey = null) {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupSMSPreview(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupSMSPreview(null);
        }
    }
}
