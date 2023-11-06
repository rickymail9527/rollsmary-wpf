using RollsMary.Base.View;

namespace RollsMary.Others.View {
    /// <summary>
    /// Interaction logic for RemittanceTranExchangeView.xaml
    /// </summary>
    public partial class RemittanceTranExchangeView : BaseCore {
        public RemittanceTranExchangeView() {
            this.DataContext = Others.ViewModel.ViewModelLocator.RemittanceTranExchange(null);
            InitializeComponent();
        }

        public RemittanceTranExchangeView(string pKey = null) {
            this.DataContext = Others.ViewModel.ViewModelLocator.RemittanceTranExchange(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.RemittanceTranExchange(null);
        }
    }
}
