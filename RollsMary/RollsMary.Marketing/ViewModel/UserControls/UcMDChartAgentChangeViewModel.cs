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
    public class UcMDChartAgentChangeViewModel : ViewModelBase {
        public override void Cleanup() {

            if (_UcChartPieAgentChangeVM != null) {
                _UcChartPieAgentChangeVM.Cleanup();
            }

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcMDChartAgentChangeViewModel>(TypeKey);
            base.Cleanup();
        }

        private MarketingRepository __repository = new MarketingRepository();

        private GetMD_AgentDataAnalysis_V2Rt __request;

        private List<GetMD_AgentDataAnalysisV2Result> __resultList;
        public List<GetMD_AgentDataAnalysisV2Result> ResultList {
            get { return __resultList; }
            set { Set(() => ResultList, ref __resultList, value); }
        }

        private UcChartPieViewModel _UcChartPieAgentChangeVM;
        public UcChartPieViewModel UcChartPieAgentChangeVM {
            get {
                if (_UcChartPieAgentChangeVM == null) {
                    _UcChartPieAgentChangeVM = new UcChartPieViewModel() {
                        ChartTitle = Lang.txtAgentChange,
                        ColorOptList = MDChartAgentChangeColorOptLst.OptionsColor,
                       // ChartWidth = 470,
                       // ChartHeight = 470,
                        ChartSweepDirection = System.Windows.Media.SweepDirection.Counterclockwise
                    };
                }
                return _UcChartPieAgentChangeVM;
            }
        }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.UCMDCHARTAGENT;
            base.Set_ViewModel();
        }

        public void LoadData() {
            LoadAgent();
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

        private async void LoadAgent() {
            if (__request == null)
                return;

            try {
                IsBusy = true;
                GetMD_AgentDataAnalysis_V2_AgentChangeRp _u = await __repository.GetMD_AgentDataAnalysis_V2_AgentChangeAsync(__request);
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
            if (ResultList != null) {
                //1 戶口變動
                List<ChartPieModel> _AgentChangeDataList = ChartDbUtil.GetChartPieDataList(ResultList, MDChartGroupType.AgentChange, MDChartGroupPercentBy.GroupAgentCnt, true);
                UcChartPieAgentChangeVM.PieDataList = _AgentChangeDataList;
            }
        }
    }
}
