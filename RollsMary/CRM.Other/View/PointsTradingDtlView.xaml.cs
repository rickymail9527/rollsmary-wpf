using CRM.Other.ViewModel;
using RollsMary.Base.View;

namespace CRM.Other.View {
    /// <summary>
    /// Interaction logic for Points Trading Detail
    /// </summary>
    public partial class PointsTradingDtlView : BaseCore {
        public PointsTradingDtlView() {
            this.DataContext = ViewModelLocator.PointsTradingDtlViewMain(null);
            InitializeComponent();
        }

        public PointsTradingDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.PointsTradingDtlViewMain(pKey);
            InitializeComponent();
        }
    }
}
