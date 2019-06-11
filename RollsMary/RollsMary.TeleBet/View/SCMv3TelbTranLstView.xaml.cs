using RollsMary.Base.View;

namespace RollsMary.TeleBet.View {
    /// <summary>
    /// Interaction logic for SCMv3TelbTranLstView.xaml
    /// </summary>
    public partial class SCMv3TelbTranLstView : BaseCore {
        public SCMv3TelbTranLstView() {
            this.DataContext = TeleBet.ViewModel.ViewModelLocator.SCMv3TelbTranLst(null);
            InitializeComponent();
        }
        public SCMv3TelbTranLstView(string pKey = null) {
            this.DataContext = TeleBet.ViewModel.ViewModelLocator.SCMv3TelbTranLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.SCMv3TelbTranLst(null);
        }
    }
}
