using RollsMary.Base.View;

namespace RollsMary.TeleBet.View {
    /// <summary>
    /// Interaction logic for CustomerTelbLstView.xaml
    /// </summary>
    public partial class CustomerTelbLstView : BaseCore {
        public CustomerTelbLstView() {
            this.DataContext = TeleBet.ViewModel.ViewModelLocator.CustomerTelbLst(null);
            InitializeComponent();
        }

        public CustomerTelbLstView(string pKey = null) {
            this.DataContext = TeleBet.ViewModel.ViewModelLocator.CustomerTelbLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.CustomerTelbLst(null);
        }
    }

}
