using RollsMary.Base.View;

namespace RollsMary.Accounting.View {
    /// <summary>
    /// Interaction logic for ProfitAndLossStandardView.xaml
    /// </summary>
    public partial class ProfitAndLossStandardView : BaseCore {
        public ProfitAndLossStandardView() {
            this.DataContext = ViewModel.ViewModelLocator.ProfitAndLossStandard(null);
            InitializeComponent();
        }
        public ProfitAndLossStandardView(string key) {
            this.DataContext = ViewModel.ViewModelLocator.ProfitAndLossStandard(key);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.ProfitAndLossStandard(null);
        }
    }
}
