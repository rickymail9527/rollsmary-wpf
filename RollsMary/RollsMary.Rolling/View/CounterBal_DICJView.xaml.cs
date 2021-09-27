using RollsMary.Base.View;


namespace RollsMary.Rolling.View {
    /// <summary>
    /// Interaction logic for CounterBalView.xaml
    /// </summary>
    public partial class CounterBal_DICJView : BaseCore {
        public CounterBal_DICJView() {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.CounterBal_DICJ(null);
            InitializeComponent();
        }

        public CounterBal_DICJView(string pKey = null) {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.CounterBal_DICJ(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.CounterBal_DICJ(null);
        }
    }
}
