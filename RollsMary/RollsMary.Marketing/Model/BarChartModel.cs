using RollsMary.Base.ViewModel.UserControls.Chart;

namespace RollsMary.Marketing.Model {
    public class BarChartModel {
        public UcChartXYStackedBarV2ViewModel ChartVM { get; set; }

        public bool VisChart { get; set; }

        public string ChartName { get; set; }
    }
}
