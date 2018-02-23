using RollsMary.Base.View;


namespace RollsMary.Settlement.View {
    /// <summary>
    /// Interaction logic for PopUpSettleRemark
    /// </summary>
    public partial class SettleRemarkComplexDtlView : BaseCore {
        public SettleRemarkComplexDtlView() {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.SettleRemarkComplexDtl(null);
            InitializeComponent();
        }

        public SettleRemarkComplexDtlView(string pKey = null) {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.SettleRemarkComplexDtl(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.SettleRemarkComplexDtl(null);
        }
    }
}
