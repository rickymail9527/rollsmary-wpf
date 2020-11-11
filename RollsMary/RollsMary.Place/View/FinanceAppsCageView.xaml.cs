using RollsMary.Base.View;
using RollsMary.Place.ViewModel;

namespace RollsMary.Place.View {
    /// <summary>
    /// Interaction logic for FinanceAppsCageView.xaml
    /// </summary>
    public partial class FinanceAppsCageView : BaseCore {
        public FinanceAppsCageView() {
            this.DataContext = ViewModelLocator.FinanceAppsCage(null);
            InitializeComponent();
        }

        public FinanceAppsCageView(string pKey) {
            this.DataContext = ViewModelLocator.FinanceAppsCage(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.FinanceAppsCage(null);
        }
    }
}
