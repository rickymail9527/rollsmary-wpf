
namespace RollsMary.Base.View.Popup {
    /// <summary>
    /// Interaction logic for PopupSMSPreviewView.xaml
    /// </summary>
    public partial class PopupExpenseSMSPreviewView : BaseCore {
        public PopupExpenseSMSPreviewView() {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupExpenseSMSPreviewView(null);
            InitializeComponent();
        }

        public PopupExpenseSMSPreviewView(string pKey = null) {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupExpenseSMSPreviewView(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupExpenseSMSPreviewView(null);
        }
    }
}
