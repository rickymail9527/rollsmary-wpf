using RollsMary.Base.View;

namespace RollsMary.VIP.View.PopUp {
    /// <summary>
    /// Interaction logic for VIPServicePopUpView.xaml
    /// </summary>
    public partial class VIPServicePopUpView : BaseCore {
        public VIPServicePopUpView() {
            this.DataContext = ViewModel.ViewModelLocator.VIPServicePopUpView(null);
            InitializeComponent();
        }
        public VIPServicePopUpView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.VIPServicePopUpView(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.VIPServicePopUpView(null);
        }
    }
}
