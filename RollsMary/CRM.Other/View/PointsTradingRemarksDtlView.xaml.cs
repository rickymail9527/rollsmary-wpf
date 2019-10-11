using CRM.Other.ViewModel;
using RollsMary.Base.View;

namespace CRM.Other.View {
    /// <summary>
    /// Interaction logic for Points Trading Detail
    /// </summary>
    public partial class PointsTradingRemarksDtlView : BaseCore {
        public PointsTradingRemarksDtlView() {
            this.DataContext = ViewModelLocator.PointsTradingRemarksDtlViewMain(null);
            InitializeComponent();
        }

        public PointsTradingRemarksDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.PointsTradingRemarksDtlViewMain(pKey);
            InitializeComponent();
        }
    }
}
