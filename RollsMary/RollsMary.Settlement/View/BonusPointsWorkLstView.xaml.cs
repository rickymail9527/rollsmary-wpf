using RollsMary.Base.View;

namespace RollsMary.Settlement.View {
    /// <summary>
    /// Interaction logic for BonusPointsWorkLstView.xaml
    /// </summary>
    public partial class BonusPointsWorkLstView : BaseCore {
        public BonusPointsWorkLstView() {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.BonusPointsWorkLst(null);
            InitializeComponent();
        }

        public BonusPointsWorkLstView(string pKey = null) {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.BonusPointsWorkLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.BonusPointsWorkLst(null);
        }
    }
}
