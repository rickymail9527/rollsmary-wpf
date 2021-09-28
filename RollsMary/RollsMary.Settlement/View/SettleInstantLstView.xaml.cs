using RollsMary.Base.View;

namespace RollsMary.Settlement.View {
    /// <summary>
    /// Interaction logic for SettleInstantLstView.xaml
    /// </summary>
    public partial class SettleInstantLstView : BaseCore {
        public SettleInstantLstView() {
            this.DataContext = ViewModel.ViewModelLocator.SettleInstantLst(null);
            InitializeComponent();
        }
        public SettleInstantLstView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.SettleInstantLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.SettleInstantLst(null);
        }
    }
}
