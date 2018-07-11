using RollsMary.Base.View;

namespace RollsMary.Settlement.View {
    /// <summary>
    /// Interaction logic for BonusPointsApproveView.xaml
    /// </summary>
    public partial class BonusPointsApproveView : BaseCore {
        public BonusPointsApproveView() {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.BonusPointsApprove(null);
            InitializeComponent();
        }

        public BonusPointsApproveView(string pKey = null) {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.BonusPointsApprove(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.BonusPointsApprove(null);
        }
    }
}
