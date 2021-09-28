using RollsMary.Base.View;

namespace RollsMary.Settlement.View {
    /// <summary>
    /// DrinkBFTransferLstView.xaml 的交互逻辑
    /// </summary>
    public partial class BFTranTransferLstView : BaseCore {
        public BFTranTransferLstView() {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.BFTranTransferLst(null);
            InitializeComponent();
        }

        public BFTranTransferLstView(string pKey = null) {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.BFTranTransferLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.BFTranTransferLst(null);
        }
    }
}
