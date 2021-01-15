using RollsMary.Base.View;

namespace RollsMary.Settlement.View {
    /// <summary>
    /// Interaction logic for MonthEndAdjustRptView.xaml
    /// </summary>
    public partial class MonthEndAdjustView : BaseCore {
        public MonthEndAdjustView() {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.MonthEndAdjust(null);
            InitializeComponent();
        }

        public MonthEndAdjustView(string pKey = null) {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.MonthEndAdjust(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.MonthEndAdjust(null);
        }
    }
}
