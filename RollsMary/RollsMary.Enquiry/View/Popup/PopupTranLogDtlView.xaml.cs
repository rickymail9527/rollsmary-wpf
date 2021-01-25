using RollsMary.Base.View;

namespace RollsMary.Enquiry.View.Popup {
    /// <summary>
    /// Interaction logic for PopupAgentDtlLogChangeView.xaml
    /// </summary>
    public partial class PopupTranLogDtlView : BaseCore {

        public PopupTranLogDtlView() {
            this.DataContext = Enquiry.ViewModel.ViewModelLocator.PopupTranLogDtlView(null);
            InitializeComponent();
        }

        public PopupTranLogDtlView(string pKey = null) {
            this.DataContext = Enquiry.ViewModel.ViewModelLocator.PopupTranLogDtlView(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupTranLogDtlView(null);
        }
    }
}
