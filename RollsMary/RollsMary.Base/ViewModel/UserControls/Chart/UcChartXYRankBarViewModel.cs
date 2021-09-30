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


namespace RollsMary.Base.ViewModel.UserControls.Chart {
    public class UcChartXYRankBarViewModel : ViewModelBase {
        public override void Cleanup() {

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcChartXYRankBarViewModel>(TypeKey);
        }

        public UcChartXYRankBarViewModel() {
            SetColorsToCustomPalette();
        }



        #region "getter and setter"


        private bool __IsUseBarColorizer = false;
        public bool IsUseBarColorizer { get { return __IsUseBarColorizer; } set { Set(() => IsUseBarColorizer, ref __IsUseBarColorizer, value); } }


        protected int _rangeMaxValue = 10;
        public int RangeMaxValue {
            get { return _rangeMaxValue; }
        }


        protected int _rangeMinValue = 0;
        public int RangeMinValue {
            get { return _rangeMinValue; }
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

        private string _AxisYTitle = "(" + Lang.global_txtTenk + ")";
        public string AxisYTitle {
            get { return _AxisYTitle; }
            set {
                Set(() => AxisYTitle, ref _AxisYTitle, value);
            }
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

        private KeyColorColorizer _BarColorizer = new KeyColorColorizer();
        public KeyColorColorizer BarColorizer {
            get { return _BarColorizer; }
            set { Set(() => BarColorizer, ref _BarColorizer, value); }
        }


        private List<ChartXYRankBarModel> _barDataList;
        public List<ChartXYRankBarModel> BarDataList {
            get { return _barDataList; }
            set {
                if (value != null && value.Count > 0) {
                    decimal _maxValue = value.Select(s => s.wBarValue).Max();
                    int _modelValue = (int)(_maxValue / RangeMultipleValue);
                    if (_modelValue * RangeMultipleValue != _maxValue) {
                        _maxValue = (_modelValue + 1) * RangeMultipleValue;
                    }
                    _rangeMaxValue = (int)_maxValue;
                    RaisePropertyChanged("RangeMaxValue");

                    decimal _minValue = value.Select(s => s.wBarValue).Min();
                    if (_minValue < 0) {
                        int _minModelValue = (int)(_minValue / RangeMultipleValue);
                        if (_minModelValue * RangeMultipleValue != _minValue) {
                            _minValue = (_minModelValue - 1) * RangeMultipleValue;
                        }
                        _rangeMinValue = (int)_minValue;
                        RaisePropertyChanged("RangeMinValue");
                    }
                }

                SetColorsToCustomPalette();
                Set(() => BarDataList, ref _barDataList, value);

            }
        }


        private List<ChartXYRankBarModel> _bar2DataList;
        public List<ChartXYRankBarModel> Bar2DataList {
            get { return _bar2DataList; }
            set { Set(() => Bar2DataList, ref _bar2DataList, value); }
        }


        #endregion "getter and setter"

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

        #region "Private function"

        private void SetColorsToCustomPalette() {
            _piePalette.Colors.Clear();


            if (IsUseBarColorizer) {
                BarColorizer = new KeyColorColorizer();

                CustomPalette _cp = new CustomPalette();
                _colorOptist.ForEach(s => _cp.Colors.Add(s.Color.Color));
                BarColorizer.Palette = _cp;

                foreach (var item in _colorOptist) {
                    BarColorizer.Keys.Add(item.Key);
                }

                RaisePropertyChanged("BarColorizer");
            } else {

                _colorOptist.ForEach(s => _piePalette.Colors.Add(s.Color.Color));

                RaisePropertyChanged("PiePalette");
            }
        }

        private void OnViewBarCommand(object pParam) {
            try {
                ChartXYRankBarDisplayModel _barDisplay = JsonConvert.DeserializeObject<ChartXYRankBarDisplayModel>(pParam.ToString());
                //ShowPageInfo(_barDisplay);
                ChartDisplayModelMessage _message = new ChartDisplayModelMessage() { wGroupTypeCode = _barDisplay.wGroupTypeCode };
                GalaSoft.MvvmLight.Messaging.Messenger.Default.Send(_message);

            } catch (System.Exception _ex) {


            }


        }
        private void ShowPageInfo(ChartXYRankBarDisplayModel pBarData) {
            string _msg = string.Format("{0}:{1}", pBarData.wRankDisplay, pBarData.wRank);
            MessageBox.Show(_msg);
        }
        #endregion "Private function"
    }
}
