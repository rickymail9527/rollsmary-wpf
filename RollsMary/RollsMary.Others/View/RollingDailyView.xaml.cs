using RollsMary.Base.View;

namespace RollsMary.Others.View {
    /// <summary>
    /// Interaction logic for RollingDailyView.xaml
    /// </summary>
    public partial class RollingDailyView : BaseCore {
        public RollingDailyView() {
            this.DataContext = Others.ViewModel.ViewModelLocator.RollingDaily(null);
            InitializeComponent();
        }

        public RollingDailyView(string pKey = null) {
            this.DataContext = Others.ViewModel.ViewModelLocator.RollingDaily(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.RollingDaily(null);
        }
    }
}
