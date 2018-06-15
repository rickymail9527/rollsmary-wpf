using RollsMary.Base.View;

namespace RollsMary.Settlement.View {
    /// <summary>
    /// Interaction logic for SettleInstantV3View.xaml
    /// </summary>
    public partial class SettleInstantV3View : BaseCore {
        public SettleInstantV3View() {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.SettleInstantV3(null);
            InitializeComponent();
        }

        public SettleInstantV3View(string pKey = null) {
            InitializeComponent();
            this.DataContext = Settlement.ViewModel.ViewModelLocator.SettleInstantV3(pKey);
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.SettleInstantV3(null);
        }
    }
}
