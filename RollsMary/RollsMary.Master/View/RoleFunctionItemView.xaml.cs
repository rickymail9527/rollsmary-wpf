using RollsMary.Base.View;

namespace RollsMary.Master.View {
    /// <summary>
    /// Interaction logic for RoleFunctionItemView.xaml
    /// </summary>
    public partial class RoleFunctionItemView : BaseCore {
        public RoleFunctionItemView() {
            this.DataContext = Master.ViewModel.ViewModelLocator.RoleFunctionItem(null);
            InitializeComponent();
        }

        public RoleFunctionItemView(string pKey = null) {
            this.DataContext = Master.ViewModel.ViewModelLocator.RoleFunctionItem(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.RoleFunctionItem(null);
        }
    }
}
