using DevExpress.Xpf.Charts;
using System.Linq;
using System.Windows;

namespace RollsMary.Base.View.UserControls.Chart {
    /// <summary>
    /// Interaction logic for UcChartPieView.xaml
    /// </summary>
    public partial class UcChartPieV2View : BaseCore {
        public UcChartPieV2View() {
            InitializeComponent();
        }

        private void chartControl_BoundDataChanged(object sender, RoutedEventArgs e) {
            SeriesPoint[] allPoints = ((SimpleDiagram2D)((ChartControl)sender).Diagram).Series.OfType<PieSeries2D>().SelectMany(s => s.Points).ToArray();

            foreach (SeriesPoint point in allPoints)
                PieSeries2D.SetExplodedDistance(point, 0.05);
        }
    }
}


