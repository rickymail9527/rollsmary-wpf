using RollsMary.Base.View;
namespace RollsMary.TeleBet.View {
    /// <summary>
    /// Interaction logic for TelebetPropsChipTranListView.xaml
    /// </summary>
    public partial class PropsChipTranLstView : BaseCore {
        public PropsChipTranLstView() {
            this.DataContext = TeleBet.ViewModel.ViewModelLocator.PropsChipTranLst(null);
            InitializeComponent();
        }

        public PropsChipTranLstView(string pKey = null) {

            this.DataContext = TeleBet.ViewModel.ViewModelLocator.PropsChipTranLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PropsChipTranLst(null);
        }
    }


}
