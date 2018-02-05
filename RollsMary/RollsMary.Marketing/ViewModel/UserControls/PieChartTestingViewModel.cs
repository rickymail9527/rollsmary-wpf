using DevExpress.Xpf.Charts;
using GalaSoft.MvvmLight.Command;

using RollsMary.Base.Model;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst.Marketing;
using RollsMary.Share.Models;
using RollsMary.Share.Models.Chart;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Data;
using System.Windows.Input;
using System.Windows.Media;
using Telerik.Windows.Controls.Charting;

namespace RollsMary.Base.ViewModel.UserControls.Chart {
    public class PieChartTestingViewModel : ViewModelBase {
        public override void Cleanup() {

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PieChartTestingViewModel>(TypeKey);
        }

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


        private int _chartWidth = 400;
        /// <summary>
        /// 寬度
        /// </summary>
        public int ChartWidth {
            get { return _chartWidth; }
            set { Set(() => ChartWidth, ref _chartWidth, value); }
        }

        private int _chartHeight = 250;
        /// <summary>
        /// 高度
        /// </summary>
        public int ChartHeight {
            get { return _chartHeight; }
            set { Set(() => ChartHeight, ref _chartHeight, value); }
        }

        private List<PieData> _pieDataList;

        public List<PieData> PieDataList {
            get { return _pieDataList; }
            set { Set(() => PieDataList, ref _pieDataList, value); }
        }

        private ReadOnlyDataPointCollection _SelectedValue;

        public ReadOnlyDataPointCollection SelectedValue {
            get { return _SelectedValue; }
            set { Set(() => SelectedValue, ref _SelectedValue, value); }
        }

        private object _SelectedPointOffset;

        public object SelectedPointOffset {
            get { return _SelectedPointOffset; }
            set { Set(() => SelectedPointOffset, ref _SelectedPointOffset, value); }
        }

        



        private List<Option> _colorOptist = MDChartAchieveColorOptLst.OptionsColor;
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

        private string _wTitle = "";
        public string wTitle {
            get { return _wTitle; }
            set { Set(() => wTitle, ref _wTitle, value); }
        }


        private SweepDirection _chartSweepDirection = SweepDirection.Clockwise;
        /// <summary>
        /// 方向
        /// </summary>
        public SweepDirection ChartSweepDirection {
            get { return _chartSweepDirection; }
            set { Set(() => ChartSweepDirection, ref _chartSweepDirection, value); }
        }

        private int _ChartRotation = 0;
        public int ChartRotation {
            get { return _ChartRotation; }
            set { Set(() => ChartRotation, ref _ChartRotation, value); }
        }
        private bool __IsVisChartTitle = true;
        public bool IsVisChartTitle {
            get { return __IsVisChartTitle; }
            set { Set(() => IsVisChartTitle, ref __IsVisChartTitle, value); }
        }


        private Visibility _IsVisChartLastDesc = Visibility.Visible;
        public Visibility IsVisChartLastDesc {
            get { return _IsVisChartLastDesc; }
            set { Set(() => IsVisChartLastDesc, ref _IsVisChartLastDesc, value); }
        }
        private ResolveOverlappingMode _chartResolveOverlappingMode = ResolveOverlappingMode.Default;
        public ResolveOverlappingMode ChartResolveOverlappingMode {
            get {
                return _chartResolveOverlappingMode;
            }
            set {
                Set(() => ChartResolveOverlappingMode, ref _chartResolveOverlappingMode, value);

            }
        }


        #endregion getter and setter

        #region "Command"

        private ICommand _viewPieCommand;
        public ICommand ViewPieCommand {
            get {
                if (_viewPieCommand == null) {
                    _viewPieCommand = new RelayCommand<object>((param) => OnViewPieCommand((param)));
                }
                return _viewPieCommand;
            }
        }
        #endregion "Command"

        #region "private function"

        private void SetColorsToCustomPalette() {
            _piePalette.Colors.Clear();
            _colorOptist.ForEach(s => _piePalette.Colors.Add(s.Color.Color));
            RaisePropertyChanged("PiePalette");

        }

        private void CommandBinding_Executed(object sender, ExecutedRoutedEventArgs e) {

            string _str = string.Empty;
        }

        private void OnViewPieCommand(object Obj) {
            try {

                SelectedValue = (ReadOnlyDataPointCollection)Obj;
                SelectedPointOffset = Obj;
                //  ChartPieDisplayModel _pieDisplay = JsonConvert.DeserializeObject<ChartPieDisplayModel>(Obj.ToString());

                //ChartDisplayModelMessage _message = new ChartDisplayModelMessage() { wGroupTypeCode = _pieDisplay.wGroupTypeCode, wGroupAgentList = _pieDisplay.wGroupAgentList };
                //GalaSoft.MvvmLight.Messaging.Messenger.Default.Send(_message);

                // Pop_Page(_pieDisplay);
                // ShowPageInfo(_pieDisplay);
            } catch (System.Exception _ex) {


            }


        }

        private void ShowPageInfo(ChartPieDisplayModel pPieData) {
            string _msg = string.Format("{0}:{1}, {2}", pPieData.wPointName, pPieData.wSubDesc, pPieData.wLastDesc);
            MessageBox.Show(_msg);
        }

        private void Pop_Page(ChartPieDisplayModel pData) {
            List<ChartPieDisplayModel> _dataList = new List<ChartPieDisplayModel>();
            _dataList.Add(pData);
            var _GridView = new GridView();
            Share.Helper.Converters.Amount10kConvertor __converter_10K = new Share.Helper.Converters.Amount10kConvertor();
            // Text
            GridViewColumn _Col_wName = new GridViewColumn { Header = Lang.wName, DisplayMemberBinding = new Binding("wPointName") };
            GridViewColumn _Col_wAmt = new GridViewColumn { Header = Lang.wCapitalAmt, DisplayMemberBinding = new Binding("wCapitalAmt") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };

            _GridView.Columns.Add(_Col_wName);
            _GridView.Columns.Add(_Col_wAmt);

            CreatePopup_List(new PopupListModel() {
                pView = _GridView,
                pDataSet = new List<object>(_dataList),
                pTitle = Lang.txtDetailInfo
            });
        }

        public void CreatePopup_List(PopupListModel pListModel) {

            //    Messenger.Default.Send(new Model.FunctionMessage {
            //        pViewType = typeof(View.Popup.PopupListView),
            //        pRtnToken = "",
            //        pParam = pListModel,
            //        pAuthorized = Authorized,
            //        pParentTypeKey = TypeKey,
            //        pCallMethod = CallMethod.Popup,
            //        IsPopupButton = true,
            //        pActionType = ActionType.NONE,
            //        IsPopupAutoLocation = true
            //    });
        }
        #endregion "private function"
    }

    public class PieData {

        public decimal? wValue { get; set; }
        public string wPointTitle { get; set; }
        public string wDesc { get; set; }
        public string wColor { get; set; }
    }
}

