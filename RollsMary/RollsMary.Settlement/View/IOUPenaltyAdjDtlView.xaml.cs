using RollsMary.Base.View;

namespace RollsMary.Settlement.View {
    /// <summary>
    /// Interaction logic for IOUPenaltyAdjDtlView.xaml
    /// </summary>
    public partial class IOUPenaltyAdjDtlView : BaseCore {
        public IOUPenaltyAdjDtlView() {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.IOUPenaltyAdjDtl(null);
            InitializeComponent();
        }

        public IOUPenaltyAdjDtlView(string pKey = null) {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.IOUPenaltyAdjDtl(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.IOUPenaltyAdjDtl(null);
        }
    }
}
