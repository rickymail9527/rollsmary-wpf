using RollsMary.Base.View;


namespace RollsMary.Settlement.View {
    /// <summary>
    /// Interaction logic for PopUpSettleRemark
    /// </summary>
    public partial class SettleRemarkDtlView : BaseCore {
        public SettleRemarkDtlView() {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.SettleRemarkDtl(null);
            InitializeComponent();
        }

        public SettleRemarkDtlView(string pKey = null) {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.SettleRemarkDtl(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.SettleRemarkDtl(null);
        }
    }
}
