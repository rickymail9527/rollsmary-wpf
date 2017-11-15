using RollsMary.Base.View;

namespace RollsMary.Rolling.View {
    /// <summary>
    /// Interaction logic for OperationCounterBalView.xaml
    /// </summary>
    public partial class OperationCounterBalView : BaseCore {
        public OperationCounterBalView() {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.OperationCounterBal(null);
            InitializeComponent();
        }

        public OperationCounterBalView(string pKey = null) {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.OperationCounterBal(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.OperationCounterBal(null);
        }
    }
}
