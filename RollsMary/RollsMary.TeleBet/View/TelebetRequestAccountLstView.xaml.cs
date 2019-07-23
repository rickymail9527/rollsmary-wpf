using RollsMary.Base.View;

namespace RollsMary.TeleBet.View {
    /// <summary>
    /// Interaction logic for TelebetRequestAccountLstView.xaml
    /// </summary>
    public partial class TelebetRequestAccountLstView : BaseCore {

        public TelebetRequestAccountLstView() {
            this.DataContext = TeleBet.ViewModel.ViewModelLocator.TelebetRequestAccountLst(null);
            InitializeComponent();
        }

        public TelebetRequestAccountLstView(string pKey = null) {

            this.DataContext = TeleBet.ViewModel.ViewModelLocator.TelebetRequestAccountLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.TelebetRequestAccountLst(null);
        }
    }
}
