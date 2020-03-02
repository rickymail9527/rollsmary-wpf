using RollsMary.Base.View;
namespace RollsMary.Settlement.View {
    /// <summary>
    /// Interaction logic for SettleInstantSetLstView.xaml
    /// </summary>
    public partial class SettleInstantSetLstView : BaseCore {

        public SettleInstantSetLstView() {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.SettleInstantSetLst(null);
            InitializeComponent();
        }

        public SettleInstantSetLstView(string pKey = null) {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.SettleInstantSetLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.SettleInstantSetLst(null);
        }
    }
}
