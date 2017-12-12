using DevExpress.Xpf.Charts;
using System.Collections.Generic;
using static RollsMary.Base.ViewModel.UserControls.Chart.UcChartSidebySideStackedBarViewModel;

namespace RollsMary.Base.View.UserControls.Chart {
    /// <summary>
    /// Interaction logic for UcChartSidebySideStackedBarView.xaml
    /// </summary>
    public partial class UcChartSidebySideStackedBarView : BaseCore {
        public UcChartSidebySideStackedBarView() {
            InitializeComponent();

            chart.DataSource = GetDemoList();

            List<AllInfo> allinfo = (List<AllInfo>)chart.DataSource;

            int i = 0;
            foreach (BarSideBySideStackedSeries2D series in chart.Diagram.Series) {
                series.StackedGroup = allinfo[i].GenderAge.Gender;
                i++;
            }
        }

        private void chart_DataContextChanged(object sender, System.Windows.DependencyPropertyChangedEventArgs e) {
            //List<AllInfo> allinfo = (List<AllInfo>)chart.DataSource;

            //int i = 0;
            //foreach (BarSideBySideStackedSeries2D series in chart.Diagram.Series) {
            //    series.StackedGroup = allinfo[i].GenderAge.Gender;
            //    i++;
            //}
        }

        public List<AllInfo> GetDemoList() {
            var aa = new AllInfo[] {
                new AllInfo() {
                    GenderAge = new GenderAgeInfo() { Gender= "總戶口", Age = "計流量戶"},
                    Country = "A-HUNK",
                    Population = 10
                },
                new AllInfo() {
                    GenderAge = new GenderAgeInfo() { Gender= "總戶口", Age = "不計流量戶"},
                    Country = "A-HUNK",
                    Population = 5
                },
                new AllInfo() {
                    GenderAge = new GenderAgeInfo() { Gender= "批額戶", Age = "計流量戶"},
                    Country = "A-HUNK",
                    Population = 15
                },
                new AllInfo() {
                    GenderAge = new GenderAgeInfo() { Gender= "批額戶", Age = "不計流量戶"},
                    Country = "A-HUNK",
                    Population = 20
                },

                new AllInfo() {
                    GenderAge = new GenderAgeInfo() { Gender= "總戶口", Age = "計流量戶"},
                    Country = "A-冬",
                    Population = 25
                },
                new AllInfo() {
                    GenderAge = new GenderAgeInfo() { Gender= "總戶口", Age = "不計流量戶"},
                    Country = "A-冬",
                    Population = 5
                },
                new AllInfo() {
                    GenderAge = new GenderAgeInfo() { Gender= "批額戶", Age = "計流量戶"},
                    Country = "A-冬",
                    Population = 5
                },
                new AllInfo() {
                    GenderAge = new GenderAgeInfo() { Gender= "批額戶", Age = "不計流量戶"},
                    Country = "A-冬",
                    Population = 10
                },

                new AllInfo() {
                    GenderAge = new GenderAgeInfo() { Gender= "總戶口", Age = "計流量戶"},
                    Country = "A-JJ",
                    Population = 5
                },
                new AllInfo() {
                    GenderAge = new GenderAgeInfo() { Gender= "總戶口", Age = "不計流量戶"},
                    Country = "A-JJ",
                    Population = 3
                },
                new AllInfo() {
                    GenderAge = new GenderAgeInfo() { Gender= "批額戶", Age = "計流量戶"},
                    Country = "A-JJ",
                    Population = 4
                },
                new AllInfo() {
                    GenderAge = new GenderAgeInfo() { Gender= "批額戶", Age = "不計流量戶"},
                    Country = "A-JJ",
                    Population = 1
                },
            };

            return new List<AllInfo>(aa);
        }
    }
}