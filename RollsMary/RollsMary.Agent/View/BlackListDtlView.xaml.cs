using RollsMary.Base.View;


namespace RollsMary.Agent.View {
    /// <summary>
    /// Interaction logic for BlackListDtlView.xaml
    /// </summary>
    public partial class BlackListDtlView : BaseCore {
        public BlackListDtlView() {
            this.DataContext = Agent.ViewModel.ViewModelLocator.BlackListDtl(null);
            InitializeComponent();
        }

        public BlackListDtlView(string pKey = null) {
            this.DataContext = Agent.ViewModel.ViewModelLocator.BlackListDtl(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.BlackListDtl(null);
        }

        private void BaseCore_Loaded(object sender, System.Windows.RoutedEventArgs e) {

        }
    }
}
