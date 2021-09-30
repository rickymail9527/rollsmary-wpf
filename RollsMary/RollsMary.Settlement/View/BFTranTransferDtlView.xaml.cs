using RollsMary.Base.View;

namespace RollsMary.Settlement.View {
    /// <summary>
    /// DrinkBFTransferDtlView.xaml 的交互逻辑
    /// </summary>
    public partial class BFTranTransferDtlView : BaseCore {
        public BFTranTransferDtlView() {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.BFTranTransferDtl(null);
            InitializeComponent();
        }

        public BFTranTransferDtlView(string pKey = null) {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.BFTranTransferDtl(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.BFTranTransferDtl(null);
        }
    }
}
