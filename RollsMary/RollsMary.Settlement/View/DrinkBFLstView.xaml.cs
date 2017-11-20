using RollsMary.Base.View;

namespace RollsMary.Settlement.View {
    /// <summary>
    /// Interaction logic for DrinkBFLstView.xaml
    /// </summary>
    public partial class DrinkBFLstView : BaseCore {
        public DrinkBFLstView() {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.DrinkBFLst(null);
            InitializeComponent();
        }

        public DrinkBFLstView(string pKey = null) {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.DrinkBFLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.DrinkBFLst(null);
        }
    }
}
