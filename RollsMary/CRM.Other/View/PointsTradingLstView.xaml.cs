using RollsMary.Base.View;

namespace CRM.Other.View {
    /// <summary>
    /// Interaction logic for PointsTradingLstView.xaml
    /// </summary>
    public partial class PointsTradingLstView : BaseCore {
        public PointsTradingLstView() {
            this.DataContext = Other.ViewModel.ViewModelLocator.PointsTradingLstViewMain(null);
            InitializeComponent();
        }

        public PointsTradingLstView(string pKey = null) {
            this.DataContext = Other.ViewModel.ViewModelLocator.PointsTradingLstViewMain(pKey);
            InitializeComponent();
        }
    }
}
