using RollsMary.Base.View;


namespace RollsMary.Settlement.View {
    /// <summary>
    /// Interaction logic for DevicesLstView.xaml
    /// </summary>
    public partial class SettleItemDrinkSetLstView : BaseCore {
        public SettleItemDrinkSetLstView() {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.SettleItemDrinkSetLst(null);
            InitializeComponent();
        }

        public SettleItemDrinkSetLstView(string pKey = null) {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.SettleItemDrinkSetLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.SettleItemDrinkSetLst(null);
        }
    }
}
