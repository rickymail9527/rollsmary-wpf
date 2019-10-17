using RollsMary.Base.View;
namespace RollsMary.Place.View.UserControls {
    /// <summary>
    /// Interaction logic for UcCaptialRollDtlView.xaml
    /// </summary>
    public partial class UcCaptialRollDtlView : BaseCore {
        public UcCaptialRollDtlView() {
            this.DataContext = Place.ViewModel.ViewModelLocator.UcCaptialRollDtl(null);
            InitializeComponent();
        }

        public UcCaptialRollDtlView(string pKey = null) {
            this.DataContext = Place.ViewModel.ViewModelLocator.UcCaptialRollDtl(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.UcCaptialRollDtl(null);
        }
    }
}
