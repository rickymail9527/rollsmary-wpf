using RollsMary.Base.View;

namespace RollsMary.Accounting.View {
    /// <summary>
    /// Interaction logic for BonusRateSetDtlView.xaml
    /// </summary>
    public partial class BonusAchievementRateSetDtlView : BaseCore {
        public BonusAchievementRateSetDtlView() {
            this.DataContext = ViewModel.ViewModelLocator.BonusAchievementRateSetDtl(null);
            InitializeComponent();
        }

        public BonusAchievementRateSetDtlView(string key = null) {
            this.DataContext = ViewModel.ViewModelLocator.BonusAchievementRateSetDtl(key);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.BonusAchievementRateSetDtl(null);
        }
    }
}
