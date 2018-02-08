using RollsMary.Base.View;

namespace RollsMary.Settlement.View {
    /// <summary>
    /// Interaction logic for IOUPenaltySetDtlView.xaml
    /// </summary>
    public partial class IOUPenaltySetDtlView : BaseCore {
        public IOUPenaltySetDtlView() {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.IOUPenaltySetDtl(null);
            InitializeComponent();
        }

        public IOUPenaltySetDtlView(string pKey = null) {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.IOUPenaltySetDtl(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.IOUPenaltySetDtl(null);
        }
    }
}
