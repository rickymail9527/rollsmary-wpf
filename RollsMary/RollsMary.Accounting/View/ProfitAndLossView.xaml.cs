using RollsMary.Base.View;

namespace RollsMary.Accounting.View {
    /// <summary>
    /// Interaction logic for ProfitAndLossView.xaml
    /// </summary>
    public partial class ProfitAndLossView : BaseCore {
        public ProfitAndLossView() {
            this.DataContext = ViewModel.ViewModelLocator.ProfitAndLoss(null);
            InitializeComponent();
        }
        public ProfitAndLossView(string key) {
            this.DataContext = ViewModel.ViewModelLocator.ProfitAndLoss(key);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.ProfitAndLoss(null);
        }

    }
}
