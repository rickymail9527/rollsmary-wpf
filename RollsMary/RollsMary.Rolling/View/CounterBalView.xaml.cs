using RollsMary.Base.View;


namespace RollsMary.Rolling.View {
    /// <summary>
    /// Interaction logic for CounterBalView.xaml
    /// </summary>
    public partial class CounterBalView : BaseCore {
        public CounterBalView() {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.CounterBal(null);
            InitializeComponent();
        }

        public CounterBalView(string pKey = null) {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.CounterBal(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.CounterBal(null);
        }
    }
}
