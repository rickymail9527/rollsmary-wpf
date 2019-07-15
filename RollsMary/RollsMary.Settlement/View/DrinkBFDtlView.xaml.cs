using RollsMary.Base.View;

namespace RollsMary.Settlement.View {
    /// <summary>
    /// Interaction logic for DrinkBFLstView.xaml
    /// </summary>
    public partial class DrinkBFDtlView : BaseCore {
        public DrinkBFDtlView() {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.DrinkBFDtl(null);
            InitializeComponent();
        }

        public DrinkBFDtlView(string pKey = null) {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.DrinkBFDtl(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.DrinkBFDtl(null);
        }
    }
}
