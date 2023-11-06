using RollsMary.Base.View;

namespace RollsMary.Rolling.View {
    /// <summary>
    /// Interaction logic for CounterBalSettleView.xaml
    /// </summary>
    public partial class CounterBalSettleView : BaseCore {
        public CounterBalSettleView() {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.CounterBalSettle(null);
            InitializeComponent();
        }

        public CounterBalSettleView(string pKey = null) {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.CounterBalSettle(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.CounterBalSettle(null);
        }
    }
}
