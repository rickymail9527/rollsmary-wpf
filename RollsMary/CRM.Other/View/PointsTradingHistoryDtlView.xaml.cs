using CRM.Other.ViewModel;
using RollsMary.Base.View;

namespace CRM.Other.View {
    /// <summary>
    /// Interaction logic for Points Trading Detail
    /// </summary>
    public partial class PointsTradingHistoryDtlView : BaseCore {
        public PointsTradingHistoryDtlView() {
            this.DataContext = ViewModelLocator.PointsTradingHistoryDtlViewMain(null);
            InitializeComponent();
        }

        public PointsTradingHistoryDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.PointsTradingHistoryDtlViewMain(pKey);
            InitializeComponent();
        }
    }
}
