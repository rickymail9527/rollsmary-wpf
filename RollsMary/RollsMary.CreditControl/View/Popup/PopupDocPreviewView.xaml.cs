using RollsMary.Base.View;

namespace RollsMary.CreditControl.Popup.View {
    /// <summary>
    /// Interaction logic for PopupByCageItem.xaml
    /// </summary>
    public partial class PopupDocPreviewView : BaseCore {
        public PopupDocPreviewView() {
            this.DataContext = CreditControl.ViewModel.ViewModelLocator.PopupDocPreview(null);
            InitializeComponent();
        }

        public PopupDocPreviewView(string pKey = null) {
            this.DataContext = CreditControl.ViewModel.ViewModelLocator.PopupDocPreview(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupDocPreview(null);
        }
    }
}
