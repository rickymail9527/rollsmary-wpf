using RollsMary.Base.Model.Messages;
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
    public class UcMDChartAccountStructureViewModel : ViewModelBase {

        public override void Cleanup() {

            if (_UcChartPieAccountMainStructureActiveVM != null) {
                _UcChartPieAccountMainStructureActiveVM.Cleanup();
            }

            if (_UcChartPieAccountMainStructureInactiveVM != null) {
                _UcChartPieAccountMainStructureInactiveVM.Cleanup();
            }

            if (_UcChartPieAccountMainStructure_SummaryVM != null) {
                _UcChartPieAccountMainStructure_SummaryVM.Cleanup();
            }

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcMDChartAccountStructureViewModel>(TypeKey);
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Unregister<ChartDisplayModelMessage>(this, OnCreatePageFromChart);

            base.Cleanup();
        }

        private MarketingRepository __repository = new MarketingRepository();

        private GetMD_AgentDataAnalysis_V2_AccountStructureRt __request;

        private bool __visActive = false;
        public bool VisActive {
            get { return __visActive; }
            set { Set(() => VisActive, ref __visActive, value); }
        }

        private bool __visInactive = false;
        public bool VisInactive {
            get { return __visInactive; }
            set { Set(() => VisInactive, ref __visInactive, value); }
        }

        private List<GetMD_AgentDataAnalysisV2Result> __resultList;
        public List<GetMD_AgentDataAnalysisV2Result> ResultList {
            get { return __resultList; }
            set { Set(() => ResultList, ref __resultList, value); }
        }

        private UcChartPieViewModel _UcChartPieAccountMainStructureActiveVM;
        public UcChartPieViewModel UcChartPieAccountMainStructureActiveVM {
            get {
                if (_UcChartPieAccountMainStructureActiveVM == null) {
                    _UcChartPieAccountMainStructureActiveVM = new UcChartPieViewModel() {
                        ChartTitle = Lang.txtAccountMainStructureV2_Active,
                        ColorOptList = MDChartAccountStructureV2ColorOptLst.OptionsActiveColor,
                        ChartWidth = 400,
                        ChartHeight = 400,
                        ChartRotation = 45,
                        ChartSweepDirection = System.Windows.Media.SweepDirection.Counterclockwise
                    };
                }
                return _UcChartPieAccountMainStructureActiveVM;
            }
        }

        private UcChartPieViewModel _UcChartPieAccountMainStructureInactiveVM;
        public UcChartPieViewModel UcChartPieAccountMainStructureInactiveVM {
            get {
                if (_UcChartPieAccountMainStructureInactiveVM == null) {
                    _UcChartPieAccountMainStructureInactiveVM = new UcChartPieViewModel() {
                        ChartTitle = Lang.txtAccountMainStructureV2_Inactive,
                        ColorOptList = MDChartAccountStructureV2ColorOptLst.OptionsInActiveColor,
                        ChartWidth = 400,
                        ChartHeight = 400,
                        ChartRotation = 45,
                        ChartSweepDirection = System.Windows.Media.SweepDirection.Counterclockwise
                    };
                }
                return _UcChartPieAccountMainStructureInactiveVM;
            }
        }

        private UcChartPieViewModel _UcChartPieAccountMainStructure_SummaryVM;
        public UcChartPieViewModel UcChartPieAccountMainStructure_SummaryVM {
            get {
                if (_UcChartPieAccountMainStructure_SummaryVM == null) {
                    _UcChartPieAccountMainStructure_SummaryVM = new UcChartPieViewModel() {
                        ChartTitle = Lang.txtAccountMainStructure,
                        ColorOptList = MDChartAccountStructureV2ColorOptLst.OptionsSummaryColor,
                        ChartWidth = 400,
                        ChartHeight = 400,
                        ChartRotation = 45,
                        ChartSweepDirection = System.Windows.Media.SweepDirection.Counterclockwise
                    };
                }
                return _UcChartPieAccountMainStructure_SummaryVM;
            }
        }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.UCMDCHARTACCOUNTSTRUCTURE;
            LoadRegisterData();
            base.Set_ViewModel();
        }

        public void LoadData() {
            LoadAccountMainStructure();
        }

        public void SetRequest(long pUsrRid, string pYearMth, string pLineGrp, string pRole, long pTeamRID) {
            __request = new GetMD_AgentDataAnalysis_V2_AccountStructureRt() {
                pUsrRid = pUsrRid,
                pYearMonth = pYearMth,
                pLineGrp = pLineGrp,
                pRole = pRole,
                pTeamRID = pTeamRID,
                pIsReturnTable = 'Y',
                pRtnTableXML = null
            };
        }

        private async void LoadAccountMainStructure() {
            if (__request == null)
                return;

            try {
                IsBusy = true;
                GetMD_AgentDataAnalysis_V2_AccountStructureRp _u = await __repository.GetMD_AgentDataAnalysis_V2_AccountStructureAsync(__request);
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
                //1 戶口結構-> 戶口主結構(總結)
                List<ChartPieModel> _AccountMainStructure_SummaryDataList = ChartDbUtil.GetChartPieDataList(ResultList, MDChartGroupType.AccountMainStructureV2_Summary, MDChartGroupPercentBy.GroupAgentCnt, true);
                UcChartPieAccountMainStructure_SummaryVM.PieDataList = _AccountMainStructure_SummaryDataList;

                //2 戶口結構-> 戶口主結構-有效
                List<GetMD_AgentDataAnalysisV2Result> _activeList = ResultList.Where(s => s.wGroupCode == "Active_NoCredit" || s.wGroupCode == "Credit_Active" || s.wGroupCode == "Credit_InActive" || s.wGroupCode == "Boss_Special_Credit_Active" || s.wGroupCode == "Boss_Special_Credit_InActive" || s.wGroupCode == "Boss_Special_NoCredit_Active" || s.wGroupCode == "Boss_Special_NoCredit_InActive").ToList();
                List<ChartPieModel> _AccountMainStructure_ActiveDataList = ChartDbUtil.GetChartPieDataList(_activeList, MDChartGroupType.AccountMainStructureV2_Active, MDChartGroupPercentBy.GroupAgentCnt, true);
                UcChartPieAccountMainStructureActiveVM.PieDataList = _AccountMainStructure_ActiveDataList;

                //3 戶口結構-> 戶口主結構-不活躍
                List<GetMD_AgentDataAnalysisV2Result> _inActiveList = ResultList.Where(s => s.wGroupCode == "Inactive" || s.wGroupCode == "Inactive_NoReturn").ToList();
                List<ChartPieModel> _AccountMainStructure_InActiveDataList = ChartDbUtil.GetChartPieDataList(_inActiveList, MDChartGroupType.AccountMainStructureV2_Inactive, MDChartGroupPercentBy.GroupAgentCnt, true);
                UcChartPieAccountMainStructureInactiveVM.PieDataList = _AccountMainStructure_InActiveDataList;
            }
        }

        private void LoadRegisterData() {
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Unregister<ChartDisplayModelMessage>(this, OnCreatePageFromChart);
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Register<ChartDisplayModelMessage>(this, OnCreatePageFromChart);
        }

        private void OnCreatePageFromChart(ChartDisplayModelMessage _message) {
            switch (_message.wGroupTypeCode) {
                case "Account_Main_Structure_SummaryV2_Active":
                    this.VisActive = true;
                    this.VisInactive = false;
                    break;
                case "Account_Main_Structure_SummaryV2_Inactive":
                    this.VisActive = false;
                    this.VisInactive = true;
                    break;
            }
        }
    }
}
