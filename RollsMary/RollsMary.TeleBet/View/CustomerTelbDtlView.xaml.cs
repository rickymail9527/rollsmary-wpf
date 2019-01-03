using RollsMary.Base.View;

namespace RollsMary.TeleBet.View {
    /// <summary>
    /// Interaction logic for CustomerTelbDtlView.xaml
    /// </summary>
    public partial class CustomerTelbDtlView : BaseCore {
        public CustomerTelbDtlView() {
            this.DataContext = TeleBet.ViewModel.ViewModelLocator.CustomerTelbDtl(null);
            InitializeComponent();
        }

        public CustomerTelbDtlView(string pKey = null) {
            this.DataContext = TeleBet.ViewModel.ViewModelLocator.CustomerTelbDtl(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.CustomerTelbDtl(null);
        }
    }
}
