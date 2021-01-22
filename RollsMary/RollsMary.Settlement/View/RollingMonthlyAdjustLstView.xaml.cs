using RollsMary.Base.View;
//using RollsMary.Base.ViewModel;
//using RollsMary.Share.Resources;

namespace RollsMary.Settlement.View {
    /// <summary>
    /// Interaction logic for RollingMonthlyAdjustLstView.xaml
    /// </summary>
    public partial class RollingMonthlyAdjustLstView : BaseCore {
        public RollingMonthlyAdjustLstView() {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.RollingMonthlyAdjustLst(null);
            InitializeComponent();
        }

        public RollingMonthlyAdjustLstView(string pKey = null) {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.RollingMonthlyAdjustLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.RollingMonthlyAdjustLst(null);
        }
    }
}
