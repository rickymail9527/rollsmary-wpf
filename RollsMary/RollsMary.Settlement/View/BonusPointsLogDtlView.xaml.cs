using RollsMary.Base.View;

namespace RollsMary.Settlement.View {
    /// <summary>
    /// Interaction logic for BonusPointsLogDtlView.xaml
    /// </summary>
    public partial class BonusPointsLogDtlView : BaseCore {
        public BonusPointsLogDtlView() {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.BonusPointsLogDtl(null);
            InitializeComponent();
        }

        public BonusPointsLogDtlView(string pKey = null) {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.BonusPointsLogDtl(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.BonusPointsLogDtl(null);
        }
    }
}
