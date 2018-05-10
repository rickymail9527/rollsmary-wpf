using RollsMary.Share.Models.Chart;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Base.ViewModel.UserControls.Chart {
    public class UcChartStepLine2DViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcChartStepLine2DViewModel>(TypeKey);
        }

        #region Constructor
        public UcChartStepLine2DViewModel() {

        }
        #endregion

        #region getter and setter
        private string _chartTitle;
        /// <summary>
        /// Pie Chart最上面的標題
        /// </summary>
        public string ChartTitle {
            get { return _chartTitle; }
            set {
                Set(() => ChartTitle, ref _chartTitle, value);
            }
        }

        private string _AxisYTitle;
        /// <summary>
        ///  Y軸標題
        /// </summary>
        public string AxisYTitle {
            get { return _AxisYTitle; }
            set {
                Set(() => AxisYTitle, ref _AxisYTitle, value);
            }
        }

        private string _AxisXTitle = "(" + Lang.wDate + ")";
        /// <summary>
        ///  X軸標題
        /// </summary>
        public string AxisXTitle {
            get { return _AxisXTitle; }
            set {
                Set(() => AxisXTitle, ref _AxisXTitle, value);
            }
        }

        private int _chartWidth = 1000;
        /// <summary>
        /// 寬度
        /// </summary>
        public int ChartWidth {
            get { return _chartWidth; }
            set { Set(() => ChartWidth, ref _chartWidth, value); }
        }

        private int _chartHeight = 430;
        /// <summary>
        /// 高度
        /// </summary>
        public int ChartHeight {
            get { return _chartHeight; }
            set { Set(() => ChartHeight, ref _chartHeight, value); }
        }

        private int _rangeMaxValueForAxisY = 10;
        public int RangeMaxValueForAxisY {
            get { return _rangeMaxValueForAxisY; }
        }


        private int _rangeMinValueForAxisY = 0;
        public int RangeMinValueForAxisY {
            get { return _rangeMinValueForAxisY; }
        }

        private int _rangeMinValueForAxisX = 1;
        public int RangeMinValueForAxisX {
            get { return _rangeMinValueForAxisX; }
        }

        private int _rangeMaxValueForAxisX = 31;
        public int RangeMaxValueForAxisX {
            get { return _rangeMaxValueForAxisX; }
        }

        private string _TargetTitle = Lang.txtDayTrendTarget50Percent;
        public string TargetTitle {
            get { return _TargetTitle; }
            set { Set(() => TargetTitle, ref _TargetTitle, value); }
        }

        private int _TargetValue;
        public int TargetValue {
            get { return _TargetValue; }
            set {
                _TargetVisible = (value > 0);
                RaisePropertyChanged("TargetVisible");
                Set(() => TargetValue, ref _TargetValue, value);
            }
        }

        private bool _TargetVisible = false;
        public bool TargetVisible {
            get { return _TargetVisible; }
            set { Set(() => TargetVisible, ref _TargetVisible, value); }
        }

        /// <summary>
        /// Value Bar顯示的值的倍數，
        /// 根據這個來算，頁面Value Bar要顯示的值 .e.g.RangeMultipleValue=5，
        /// 則bar只會顯示5/10/15/20/..., e.g.如果此時Data的最大值為49，則RangeMaxValue= 50(5*10)
        /// </summary>
        private int _rangeMultipleValueForAxisY = 5;
        public int RangeMultipleValueForAxisY {
            get { return _rangeMultipleValueForAxisY; }
            set { Set(() => RangeMultipleValueForAxisY, ref _rangeMultipleValueForAxisY, value); }
        }

        private List<ChartStepLineModel> _lineDataList;
        public List<ChartStepLineModel> LineDataList {
            get { return _lineDataList; }
            set {
                if (value != null && value.Count > 0) {
                    int _maxValue = value.Select(s => s.wLineValue).Max();
                    int _modelValue = (int)(_maxValue / RangeMultipleValueForAxisY);
                    _maxValue = (_modelValue + 2) * RangeMultipleValueForAxisY;
                    _rangeMaxValueForAxisY = _maxValue;
                    RaisePropertyChanged("RangeMaxValueForAxisY");
                }

                Set(() => LineDataList, ref _lineDataList, value);
            }
        }
        #endregion        
    }
}
