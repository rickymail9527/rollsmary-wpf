using RollsMary.Base.View;

namespace RollsMary.Settlement.View {
    /// <summary>
    /// Interaction logic for SettleInstantView.xaml
    /// </summary>
    public partial class SettleInstantV2View : BaseCore {
        public SettleInstantV2View() {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.SettleInstantV2(null);
            InitializeComponent();
        }

        public SettleInstantV2View(string pKey = null) {
            //this.DataContext = Agent.ViewModel.ViewModelLocator.SettleInstant(pKey);
            this.DataContext = Settlement.ViewModel.ViewModelLocator.SettleInstantV2(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.SettleInstantV2(null);
        }
    }
}
