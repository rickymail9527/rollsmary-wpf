using RollsMary.Base.View;

namespace RollsMary.Store.View {
    /// <summary>
    /// Interaction logic for ChipTranWithdraw.xaml
    /// </summary>
    public partial class ChipTranWithdrawView : BaseCore {
        public ChipTranWithdrawView() {
            this.DataContext = Store.ViewModel.ViewModelLocator.ChipTranWithdraw(null);
            InitializeComponent();
        }

        public ChipTranWithdrawView(string pKey = null) {
            this.DataContext = Store.ViewModel.ViewModelLocator.ChipTranWithdraw(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.ChipTranWithdraw(null);
        }
    }
}
