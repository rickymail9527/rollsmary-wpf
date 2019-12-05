

using RollsMary.Base.View;
namespace RollsMary.Settlement.View {
    /// <summary>
    /// Interaction logic for InterestRateLstView.xaml
    /// </summary>
    public partial class InterestRateLstView : BaseCore {
        public InterestRateLstView() {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.InterestRateLst(null);
            InitializeComponent();
        }

        public InterestRateLstView(string pKey = null) {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.InterestRateLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.InterestRateLst(null);
        }
    }
}
