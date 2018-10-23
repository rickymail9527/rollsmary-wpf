using RollsMary.Base.View;

namespace RollsMary.Others.View {
    /// <summary>
    /// Interaction logic for OtherJunketDtlView.xaml
    /// </summary>
    public partial class OtherJunketDtlView : BaseCore {
        public OtherJunketDtlView() {
            this.DataContext = Others.ViewModel.ViewModelLocator.OtherJunketDtl(null);
            InitializeComponent();
        }
        public OtherJunketDtlView(string pKey = null) {
            this.DataContext = Others.ViewModel.ViewModelLocator.OtherJunketDtl(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.OtherJunketDtl(null);
        }
    }
}
