using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls.Chart;
using RollsMary.Share.Global.OptionLst.Marketing;
using RollsMary.Share.Resources;

namespace RollsMary.Marketing.ViewModel.UserControls {
    public class UcMDChartDatingViewModel : ViewModelBase {

        public override void Cleanup() {
            if (_UcChartXYBarDatingVM != null) {
                _UcChartXYBarDatingVM.Cleanup();
            }
            //if (UcChartXYBarTeamMembersVMList != null && UcChartXYBarTeamMembersVMList.Count > 0) {
            //    UcChartXYBarTeamMembersVMList.ForEach(s => s.Cleanup());
            //}

            //if (_UcChartPieLocationVM != null) {
            //    _UcChartPieLocationVM.Cleanup();
            //}

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcMDChartDatingViewModel>(TypeKey);
        }


        private UcChartXYStackedVerticalViewModel _UcChartXYBarDatingVM;
        public UcChartXYStackedVerticalViewModel UcChartXYBarDatingVM {
            get {
                if (_UcChartXYBarDatingVM == null) {
                    _UcChartXYBarDatingVM = new UcChartXYStackedVerticalViewModel() {
                        ChartTitle = Lang.txtMDChartTeam,
                        ColorOptList = MDChartTeamAnalysisColorOptLst.OptionsTeamColor,
                        AxisXTitle = null,
                        TotalMargin = new System.Windows.Thickness(0, 48, 0, 0)
                    };
                }
                return _UcChartXYBarDatingVM;
            }
        }


        private UcChartPieViewModel _UcChartPieDatingVM;
        public UcChartPieViewModel UcChartPieDatingVM {
            get {
                if (_UcChartPieDatingVM == null) {
                    _UcChartPieDatingVM = new UcChartPieViewModel() {
                        ChartTitle = Lang.txtLocation,
                        ColorOptList = MDChartTeamAnalysisColorOptLst.OptionsLocationColor,
                        ChartWidth = 430,
                        ChartHeight = 430,
                        ChartSweepDirection = System.Windows.Media.SweepDirection.Counterclockwise
                    };
                }
                return _UcChartPieDatingVM;
            }
        }

    }
}
