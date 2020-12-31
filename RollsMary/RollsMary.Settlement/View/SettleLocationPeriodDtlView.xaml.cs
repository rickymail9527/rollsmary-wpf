using RollsMary.Base.View;

namespace RollsMary.Settlement.View {
    /// <summary>
    /// Interaction logic  for PopUpSettleLocationPeriod
    /// </summary>
    public partial class SettleLocationPeriodDtlView : BaseCore {
        public SettleLocationPeriodDtlView() {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.SettleLocationPeriodDtl(null);
            InitializeComponent();
        }

        public SettleLocationPeriodDtlView(string pKey = null) {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.SettleLocationPeriodDtl(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.SettleLocationPeriodDtl(null);
        }
    }
}
