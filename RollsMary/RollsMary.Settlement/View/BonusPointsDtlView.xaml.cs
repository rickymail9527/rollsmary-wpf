using RollsMary.Base.View;

namespace RollsMary.Settlement.View {
    /// <summary>
    /// Interaction logic for BonusPointsDtlView.xaml
    /// </summary>
    public partial class BonusPointsDtlView : BaseCore {
        public BonusPointsDtlView() {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.BonusPointsDtl(null);
            InitializeComponent();
        }

        public BonusPointsDtlView(string pKey = null) {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.BonusPointsDtl(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.BonusPointsDtl(null);
        }
    }
}
