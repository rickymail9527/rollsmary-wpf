using RollsMary.Base.View;

namespace RollsMary.Master.View {
    /// <summary>
    /// Interaction logic for InterestRateLst.xaml
    /// </summary>
    public partial class InterestRateLstView : BaseCore {
        public InterestRateLstView() {
            this.DataContext = Master.ViewModel.ViewModelLocator.InterestRateLst(null);
            InitializeComponent();
        }

        public InterestRateLstView(string pKey = null) {
            this.DataContext = Master.ViewModel.ViewModelLocator.InterestRateLst(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.InterestRateLst(null);
        }
    }
}
