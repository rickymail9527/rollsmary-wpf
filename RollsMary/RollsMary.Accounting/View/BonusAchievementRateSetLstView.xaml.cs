using RollsMary.Base.View;

namespace RollsMary.Accounting.View {
    /// <summary>
    /// Interaction logic for BonusRateSetLstView.xaml
    /// </summary>
    public partial class BonusAchievementRateSetLstView : BaseCore {
        public BonusAchievementRateSetLstView() {
            this.DataContext = ViewModel.ViewModelLocator.BonusAchievementRateSetLst(null);
            InitializeComponent();
        }

        public BonusAchievementRateSetLstView(string key) {
            this.DataContext = ViewModel.ViewModelLocator.BonusAchievementRateSetLst(key);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.BonusAchievementRateSetLst(null);
        }
    }
}
