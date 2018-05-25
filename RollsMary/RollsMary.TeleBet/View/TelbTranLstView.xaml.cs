using RollsMary.Base.View;

namespace RollsMary.TeleBet.View {
    /// <summary>
    /// Interaction logic for CustomerTelbLstView.xaml
    /// </summary>
    public partial class TelbTranLstView : BaseCore {
        public TelbTranLstView() {
            this.DataContext = TeleBet.ViewModel.ViewModelLocator.TelbTranLst(null);
            InitializeComponent();
        }

        public TelbTranLstView(string pKey = null) {
            this.DataContext = TeleBet.ViewModel.ViewModelLocator.TelbTranLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.TelbTranLst(null);
        }
    }

}
