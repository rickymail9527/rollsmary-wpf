using RollsMary.Base.View;

namespace RollsMary.Settlement.View {
    /// <summary>
    /// Interaction logic for SettleInstantV3View.xaml
    /// </summary>
    public partial class SettleInstantV3_ByTranNoView : BaseCore {
        public SettleInstantV3_ByTranNoView() {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.SettleInstantV3_ByTranNo(null);
            InitializeComponent();
        }

        public SettleInstantV3_ByTranNoView(string pKey = null) {
            InitializeComponent();
            this.DataContext = Settlement.ViewModel.ViewModelLocator.SettleInstantV3_ByTranNo(pKey);
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.SettleInstantV3_ByTranNo(null);
        }
    }
}
