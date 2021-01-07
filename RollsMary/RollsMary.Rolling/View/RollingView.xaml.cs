using RollsMary.Base.View;

namespace RollsMary.Rolling.View {
    /// <summary>
    /// Interaction logic for RollingView.xaml
    /// </summary>
    public partial class RollingView : BaseCore {
        public RollingView() {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.Rolling(null);
            InitializeComponent();
        }

        public RollingView(string pKey = null) {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.Rolling(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.Rolling(null);
        }
    }
}
