using RollsMary.Base.View;

namespace RollsMary.Rolling.View {
    /// <summary>
    /// Interaction logic for RollingCapitalLst.xaml
    /// </summary>
    public partial class CounterRollOutSideView : BaseCore {
        public CounterRollOutSideView() {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.CounterRollOutSide(null);
            InitializeComponent();
        }

        public CounterRollOutSideView(string pKey = null) {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.CounterRollOutSide(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.CounterRollOutSide(null);
        }
    }
}
