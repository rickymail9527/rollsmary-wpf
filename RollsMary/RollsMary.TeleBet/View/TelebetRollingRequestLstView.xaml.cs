using RollsMary.Base.View;
namespace RollsMary.TeleBet.View {
    /// <summary>
    /// Interaction logic for TelebetRollingRequestLstView.xaml
    /// </summary>
    public partial class TelebetRollingRequestLstView : BaseCore {

        public TelebetRollingRequestLstView() {
            this.DataContext = TeleBet.ViewModel.ViewModelLocator.TelebetRollingRequestLst(null);
            InitializeComponent();
        }

        public TelebetRollingRequestLstView(string pKey = null) {

            this.DataContext = TeleBet.ViewModel.ViewModelLocator.TelebetRollingRequestLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.TelebetRollingRequestLst(null);
        }
    }
}
