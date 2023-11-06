using RollsMary.Base.View;


namespace RollsMary.Agent.View {
    /// <summary>
    /// Interaction logic for AgentRoveDtlView.xaml
    /// </summary>
    public partial class CustBlackListDtlView : BaseCore {
        public CustBlackListDtlView() {
            this.DataContext = Agent.ViewModel.ViewModelLocator.CustBlackListDtl(null);
            InitializeComponent();
        }

        public CustBlackListDtlView(string pKey = null) {
            this.DataContext = Agent.ViewModel.ViewModelLocator.CustBlackListDtl(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.CustBlackListDtl(null);
        }

        private void BaseCore_Loaded(object sender, System.Windows.RoutedEventArgs e) {

        }
    }
}
