using RollsMary.Base.View;
namespace RollsMary.Accounting.View {
    /// <summary>
    /// Interaction logic for AccountingSupportCompDtlView.xaml
    /// </summary>
    public partial class SupportCompDtlView  : BaseCore {
        public SupportCompDtlView() {
            this.DataContext = ViewModel.ViewModelLocator.SupportCompDtl(null);
            InitializeComponent();
        }

        public SupportCompDtlView(string key = null) {
            this.DataContext = ViewModel.ViewModelLocator.SupportCompDtl(key);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.SupportCompDtl(null);
        }

    }
}
