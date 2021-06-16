using RollsMary.Base.View;

namespace RollsMary.Settlement.View {
    /// <summary>
    /// Interaction logic for SettleInstantView.xaml
    /// </summary>
    public partial class SettleInstantView : BaseCore {
        public SettleInstantView() {
            //this.DataContext = Agent.ViewModel.ViewModelLocator.SettleInstant(null);
            this.DataContext = Settlement.ViewModel.ViewModelLocator.SettleInstant(null);
            InitializeComponent();
        }

        public SettleInstantView(string pKey = null) {
            //this.DataContext = Agent.ViewModel.ViewModelLocator.SettleInstant(pKey);
            this.DataContext = Settlement.ViewModel.ViewModelLocator.SettleInstant(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.SettleInstant(null);
        }
    }
}
