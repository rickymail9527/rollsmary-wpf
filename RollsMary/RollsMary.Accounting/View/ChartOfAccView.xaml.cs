using RollsMary.Base.View;

namespace RollsMary.Accounting.View {
    /// <summary>
    /// Interaction logic for ChartOfAcc.xaml
    /// </summary>
    public partial class ChartOfAccView : BaseCore {
        public ChartOfAccView() {
            this.DataContext = Accounting.ViewModel.ViewModelLocator.ChartOfAcc(null);
            InitializeComponent();
        }

        public ChartOfAccView(string pKey = null) {
            this.DataContext = Accounting.ViewModel.ViewModelLocator.ChartOfAcc(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.ChartOfAcc(null);
        }
    }
}
