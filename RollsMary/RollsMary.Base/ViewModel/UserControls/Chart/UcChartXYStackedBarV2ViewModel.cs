
using DevExpress.Xpf.Charts;
using GalaSoft.MvvmLight.Command;
using Newtonsoft.Json;
using RollsMary.Base.Model.Messages;
using RollsMary.Share.Global.OptionLst.Marketing;
using RollsMary.Share.Models;
using RollsMary.Share.Models.Chart;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Linq;
using System.Windows;
using System.Windows.Input;
using System.Windows.Media;

namespace RollsMary.Base.ViewModel.UserControls.Chart {
    public class UcChartXYStackedBarV2ViewModel : ViewModelBase {
        public override void Cleanup() {

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcChartXYStackedBarViewModel>(TypeKey);
        }
        public UcChartXYStackedBarV2ViewModel() {
            SetColorsToCustomPalette();
        }
        #region "Command"

        private ICommand _viewBarCommand;
        public ICommand ViewBarCommand {
            get {
                if (_viewBarCommand == null) {
                    _viewBarCommand = new RelayCommand<object>((param) => OnViewBarCommand((param)));
                }
                return _viewBarCommand;
            }
        }
        #endregion "Command"

        #region "getter and setter"

        private bool __HorizontalBar = true;

        public bool HorizontalBar {
            get { return __HorizontalBar; }
            set { Set(() => HorizontalBar, ref __HorizontalBar, value); }
        }

        private string _AxisYTitle = "(" + Lang.txtNumberOfTimes + ")";
        /// <summary>
        ///  Y軸標題
        /// </summary>
        /// 
        public string AxisYTitle {
            get { return _AxisYTitle; }
            set {
                Set(() => AxisYTitle, ref _AxisYTitle, value);
            }
        }

        private string _AxisXTitle = "(" + Lang.wMontly + ")";
        /// <summary>
        ///  X軸標題
        /// </summary>
        public string AxisXTitle {
            get { return _AxisXTitle; }
            set {
                Set(() => AxisXTitle, ref _AxisXTitle, value);
            }
        }

        private string _chartTitle;
        /// <summary>
        ///  Chart最上面的標題
        /// </summary>
        public string ChartTitle {
            get { return _chartTitle; }
            set {
                Set(() => ChartTitle, ref _chartTitle, value);
            }
        }

        private Thickness _TotalMargin = new Thickness(0, 33, 0, 0);
        public Thickness TotalMargin {
            get { return _TotalMargin; }
            set {
                Set(() => TotalMargin, ref _TotalMargin, value);
            }
        }


        private int _rangeMaxValue = 10;
        public int RangeMaxValue {
            get { return _rangeMaxValue; }
        }

        private int _rangeMultipleValue = 5;
        /// <summary>
        /// Value Bar顯示的值的倍數，
        /// 根據這個來算，頁面Value Bar要顯示的值 .e.g.RangeMultipleValue=5，
        /// 則bar只會顯示5/10/15/20/..., e.g.如果此時Data的最大值為49，則RangeMaxValue= 50(5*10)
        /// </summary>
        public int RangeMultipleValue {
            get { return _rangeMultipleValue; }
            set { Set(() => RangeMultipleValue, ref _rangeMultipleValue, value); }
        }

        private int _chartWidth = 430;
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


        private List<Option> _colorOptist = MDChartMarkerColorOptLst.OptionsBarColor;
        public List<Option> ColorOptList {
            get { return _colorOptist; }
            set {
                Set(() => ColorOptList, ref _colorOptist, value);
                SetColorsToCustomPalette();
            }
        }
        private CustomPalette _piePalette = new CustomPalette();
        public CustomPalette PiePalette {
            get { return _piePalette; }
        }

        private List<ChartXYBarModel> _barDataList;
        public List<ChartXYBarModel> BarDataList {
            get { return _barDataList; }
            set {
                if (value != null && value.Count > 0) {
                    int _maxValue = value.Select(s => s.wBarValue).Max();
                    int _modelValue = (int)(_maxValue / RangeMultipleValue);
                    if (_modelValue * RangeMultipleValue != _maxValue) {
                        _maxValue = (_modelValue + 1) * RangeMultipleValue;
                    }
                    _rangeMaxValue = _maxValue + 10;
                    if (_rangeMaxValue < 50) {
                        _rangeMaxValue = 50;
                    }
                    RaisePropertyChanged("RangeMaxValue");
                }
                Set(() => BarDataList, ref _barDataList, value);
            }
        }


        private List<ChartXYBarModel> _bar2DataList;
        public List<ChartXYBarModel> Bar2DataList {
            get { return _bar2DataList; }
            set { Set(() => Bar2DataList, ref _bar2DataList, value); }
        }

        private SolidColorBrush __ConstantLineColor = new SolidColorBrush(Color.FromRgb(132, 242, 203));
        public SolidColorBrush ConstantLineColor {
            get { return __ConstantLineColor; }
            set { Set(() => ConstantLineColor, ref __ConstantLineColor, value); }
        }
        private bool __isShowConstantLine = false;
        public bool isShowConstantLine {
            get { return __isShowConstantLine; }
            set { Set(() => isShowConstantLine, ref __isShowConstantLine, value); }
        }


        private decimal __ConstantLineValue;
        public decimal ConstantLineValue {
            get { return __ConstantLineValue; }
            set { Set(() => ConstantLineValue, ref __ConstantLineValue, value); }
        }

        private string __ConstantLineText;
        public string ConstantLineText {
            get { return __ConstantLineText; }
            set { Set(() => ConstantLineText, ref __ConstantLineText, value); }
        }

        private SolidColorBrush __ConstantLine2Color = new SolidColorBrush(Color.FromRgb(132, 242, 203));
        public SolidColorBrush ConstantLine2Color {
            get { return __ConstantLine2Color; }
            set { Set(() => ConstantLine2Color, ref __ConstantLine2Color, value); }
        }
        private bool __isShowConstant2Line = false;
        public bool isShowConstant2Line {
            get { return __isShowConstant2Line; }
            set { Set(() => isShowConstant2Line, ref __isShowConstant2Line, value); }
        }


        private decimal __ConstantLine2Value;
        public decimal ConstantLine2Value {
            get { return __ConstantLine2Value; }
            set { Set(() => ConstantLine2Value, ref __ConstantLine2Value, value); }
        }

        private string __ConstantLine2Text;
        public string ConstantLine2Text {
            get { return __ConstantLine2Text; }
            set { Set(() => ConstantLine2Text, ref __ConstantLine2Text, value); }
        }


        private bool _IsShowLegend = true;
        public bool IsShowLegend {
            get { return _IsShowLegend; }
            set { Set(() => IsShowLegend, ref _IsShowLegend, value); }
        }
        #endregion "getter and setter"


        #region "Private function"

        private void SetColorsToCustomPalette() {
            _piePalette.Colors.Clear();
            _colorOptist.ForEach(s => _piePalette.Colors.Add(s.Color.Color));
            RaisePropertyChanged("PiePalette");

        }
        private void OnViewBarCommand(object pParam) {
            try {
                ChartXYBarDisplayModel _barDisplay = JsonConvert.DeserializeObject<ChartXYBarDisplayModel>(pParam.ToString());
                //ShowPageInfo(_barDisplay);
                ChartDisplayModelMessage _message = new ChartDisplayModelMessage() { wGroupTypeCode = _barDisplay.wGroupTypeCode, wGroupAgentList = _barDisplay.wGroupAgentList };
                GalaSoft.MvvmLight.Messaging.Messenger.Default.Send(_message);
            } catch (System.Exception _ex) {


            }


        }

        private void ShowPageInfo(ChartXYBarDisplayModel pBarData) {
            string _msg = string.Format("{0}:{1}", pBarData.wArgumentDesc, pBarData.wBarDesc);
            MessageBox.Show(_msg);
        }

        #endregion "Private function"
    }
}
