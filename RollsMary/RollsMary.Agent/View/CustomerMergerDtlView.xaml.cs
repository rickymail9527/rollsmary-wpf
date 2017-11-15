using RollsMary.Base.View;

namespace RollsMary.Agent.View {
    /// <summary>
    /// Interaction logic for CustomerMergerDtlView.xaml
    /// </summary>
    public partial class CustomerMergerDtlView : BaseCore {
        public CustomerMergerDtlView() {
            this.DataContext = Agent.ViewModel.ViewModelLocator.CustomerMergerDtl(null);
            InitializeComponent();
        }

        public CustomerMergerDtlView(string pKey = null) {
            this.DataContext = Agent.ViewModel.ViewModelLocator.CustomerMergerDtl(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.CustomerMergerDtl(null);
        }
    }
}
