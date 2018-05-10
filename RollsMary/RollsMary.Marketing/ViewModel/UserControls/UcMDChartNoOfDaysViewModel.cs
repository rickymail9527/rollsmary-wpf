using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls.Chart;
using RollsMary.Marketing.Helpers;
using RollsMary.Marketing.MarketingService;
using RollsMary.Marketing.Model;
using RollsMary.Marketing.Service;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst.Marketing;
using RollsMary.Share.Models.Chart;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Marketing.ViewModel.UserControls {
    public class UcMDChartNoOfDaysViewModel : ViewModelBase {
        public override void Cleanup() {

            if (_UcChartPieNoOfDaysVM != null) {
                _UcChartPieNoOfDaysVM.Cleanup();
            }

            if (_UcChartLineDayTrendVM != null) {
                _UcChartLineDayTrendVM.Cleanup();
            }

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcMDChartNoOfDaysViewModel>(TypeKey);

            base.Cleanup();
        }

        private MarketingRepository __repository = new MarketingRepository();

        private GetMD_AgentDataAnalysis_V2Rt __request;

        private List<GetMD_AgentDataAnalysisV2Result> __resultList;
        public List<GetMD_AgentDataAnalysisV2Result> ResultList {
            get { return __resultList; }
            set { Set(() => ResultList, ref __resultList, value); }
        }

        private UcChartPieViewModel _UcChartPieNoOfDaysVM;
        public UcChartPieViewModel UcChartPieNoOfDaysVM {
            get {
                if (_UcChartPieNoOfDaysVM == null) {
                    _UcChartPieNoOfDaysVM = new UcChartPieViewModel() {
                        ChartTitle = Lang.txtNoOfDays,
                        ColorOptList = MDChartNoOfDaysColorOptLst.OptionsColor,
                       // ChartWidth = 470,
                       // ChartHeight = 470,
                        ChartSweepDirection = System.Windows.Media.SweepDirection.Counterclockwise
                    };
                }
                return _UcChartPieNoOfDaysVM;
            }
        }

        private UcChartStepLine2DViewModel _UcChartLineDayTrendVM;
        public UcChartStepLine2DViewModel UcChartLineDayTrendVM {
            get {
                if (_UcChartLineDayTrendVM == null) {
                    _UcChartLineDayTrendVM = new UcChartStepLine2DViewModel() {
                        ChartTitle = Lang.txtPlaceInDayTrend,
                        ChartWidth = 1000,
                        ChartHeight = 400
                    };
                }
                return _UcChartLineDayTrendVM;
            }
        }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.UCMDCHARTNOOFDAYS;
            base.Set_ViewModel();
        }

        public void LoadData() {
            LoadNoOfDays();
        }

        public void SetRequest(long pUsrRid, string pYearMth, string pLineGrp, string pRole, long pTeamRID) {
            __request = new GetMD_AgentDataAnalysis_V2Rt() {
                pUsrRid = pUsrRid,
                pYearMonth = pYearMth,
                pLineGrp = pLineGrp,
                pRole = pRole,
                pTeamRID = pTeamRID
            };
        }

        private async void LoadNoOfDays() {
            if (__request == null)
                return;

            try {
                IsBusy = true;
                GetMD_AgentDataAnalysis_V2_NoOfDaysRp _u = await __repository.GetMD_AgentDataAnalysis_V2_NoOfDaysAsync(__request);
                ResultList = new List<GetMD_AgentDataAnalysisV2Result>();
                if (_u.msg == "OK" && _u.wLst != null) {
                    _u.wLst.ToList().ForEach(q => ResultList.Add(q.CastWithPropertyNames<GetMD_AgentDataAnalysisV2Result>()));
                    LoadChartPieData();
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + _u.msg);
                }
            } catch (System.Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadChartPieData() {
            //1 戶口入場天數走勢
            int _kpi_avg_agent_inplace = ResultList.Where(t => t.wGroupCode == "KPI_AVG_AGENT_INPLACE").Select(t => t.wGroupOtherCnt).FirstOrDefault() ?? 0;
            int _kpi_day_trend_target = ResultList.Where(t => t.wGroupCode == "KPI_DAY_TREND_TARGET").Select(t => t.wGroupOtherCnt).FirstOrDefault() ?? 0;
            List<ChartStepLineModel> _dayTrendDataList = ChartDbUtil.GetChartStepLineDataList(ResultList, MDChartGroupType.DaysTrend);
            UcChartLineDayTrendVM.LineDataList = _dayTrendDataList;
            UcChartLineDayTrendVM.AxisYTitle = "(" + _kpi_avg_agent_inplace + Lang.txtDayTrendNoOfDayOrAboveAgentCnt + ")";
            UcChartLineDayTrendVM.TargetValue = _kpi_day_trend_target;

            //2 入場天數分佈
            List<ChartPieModel> _NoOfDaysDataList = ChartDbUtil.GetChartPieDataList(ResultList, MDChartGroupType.NoOfDays, MDChartGroupPercentBy.GroupAgentCnt, true);
            UcChartPieNoOfDaysVM.PieDataList = _NoOfDaysDataList;
        }
    }
}
