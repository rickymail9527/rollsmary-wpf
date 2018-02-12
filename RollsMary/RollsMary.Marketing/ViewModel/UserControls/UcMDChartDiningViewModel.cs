using RollsMary.Base.Model.Messages;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls.Chart;
using RollsMary.Marketing.Helpers;
using RollsMary.Marketing.MarketingService;
using RollsMary.Marketing.Model;
using RollsMary.Marketing.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst.Marketing;
using RollsMary.Share.Models.Chart;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;

namespace RollsMary.Marketing.ViewModel.UserControls {
    public class UcMDChartDiningViewModel : ViewModelBase {

        public override void Cleanup() {
            if (_UcChartXYBarDinnerTypeOverviewVM != null) {
                _UcChartXYBarDinnerTypeOverviewVM.Cleanup();
            }
            if (_UcChartPieDinnerTypeVM != null) {
                _UcChartPieDinnerTypeVM.Cleanup();
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcMDChartDiningViewModel>(TypeKey);
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Unregister<ChartDisplayModelMessage>(this, OnCreatePageFromChart);
        }

        private IMarketingRepository __repository = new MarketingRepository();
        private GetMD_AgentDataAnalysis_V2Rt __request;

        private List<GetMD_AgentDataAnalysis_V2_Manage_DinnerResult> __resultList;
        public List<GetMD_AgentDataAnalysis_V2_Manage_DinnerResult> ResultList {
            get { return __resultList; }
            set { Set(() => ResultList, ref __resultList, value); }
        }

        private UcChartXYStackedVerticalViewModel _UcChartXYBarDinnerTypeOverviewVM;
        public UcChartXYStackedVerticalViewModel UcChartXYBarDinnerTypeOverviewVM {
            get {
                if (_UcChartXYBarDinnerTypeOverviewVM == null) {

                    _UcChartXYBarDinnerTypeOverviewVM = new UcChartXYStackedVerticalViewModel() {
                        ChartTitle = Lang.txtDiningTypeOverview,
                        ColorOptList = MDChartTeamAnalysisColorOptLst.OptionsDiningColor,
                        AxisXTitle = "(" + Lang.txtDiningType + ")",
                        AxisYTitle = "(" + "飯局數" + ")",
                        TotalMargin = new System.Windows.Thickness(0, 48, 0, 0),
                        ChartHeight = 400,
                        ChartWidth = 800
                    };
                }
                return _UcChartXYBarDinnerTypeOverviewVM;
            }
        }


        private UcChartPieViewModel _UcChartPieDinnerTypeVM;
        public UcChartPieViewModel UcChartPieDinnerTypeVM {
            get {
                if (_UcChartPieDinnerTypeVM == null) {
                    _UcChartPieDinnerTypeVM = new UcChartPieViewModel() {
                        ChartTitle = Lang.txtDiningType,
                        ColorOptList = MDChartTeamAnalysisColorOptLst.OptionsDiningColor,
                        // ChartWidth = 450,
                        //ChartHeight = 450,
                        ChartSweepDirection = System.Windows.Media.SweepDirection.Counterclockwise
                    };
                }
                return _UcChartPieDinnerTypeVM;
            }
        }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.UCMDCHARTDINING;
            LoadRegisterData();
            base.Set_ViewModel();
        }

        public void SetRequest(long pUsrRid, string pYearMth, string pLineGrp, string pRole) {
            __request = new GetMD_AgentDataAnalysis_V2Rt() {
                pUsrRid = pUsrRid,
                pYearMonth = pYearMth,
                pLineGrp = pLineGrp,
                pRole = pRole
            };
        }

        public async Task LoadData() {
            await LoadDining();
        }

        private async Task LoadDining() {
            if (__request == null)
                return;

            try {
                IsBusy = true;
                GetMD_AgentDataAnalysis_V2_Manage_DinnerRp _u = await __repository.GetMD_AgentDataAnalysis_V2_Manage_DinnerAsync(__request);
                ResultList = new List<GetMD_AgentDataAnalysis_V2_Manage_DinnerResult>();
                if (_u.msg == "OK" && _u.wLst != null && _u.wLst.Count() > 0) {
                    ResultList = _u.wLst.ToList();

                    UcChartXYBarDinnerTypeOverviewVM.BarDataList = ChartDbUtil.GetXYBarDataList(ResultList, MDChartGroupType.Dinner, wColorCnt: UcChartXYBarDinnerTypeOverviewVM.ColorOptList.Count());
                    LoadPieChart(ResultList);

                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + _u.msg);
                    List<ChartPieModel> _DataList = ChartDbUtil.GetChartPieDataList(new List<GetMD_AgentDataAnalysisV2Result>(), MDChartGroupType.Dinner, MDChartGroupPercentBy.GroupAgentCnt, true);
                    UcChartPieDinnerTypeVM.PieDataList = _DataList;
                }
            } catch (System.Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadPieChart(List<GetMD_AgentDataAnalysis_V2_Manage_DinnerResult> pList) {
            List<GetMD_AgentDataAnalysisV2Result> _rtn = new List<GetMD_AgentDataAnalysisV2Result>();
            string _agentList;

            decimal totAgentCnt = pList.Sum(s => s.wGroupAgentCnt).Value;

            if (totAgentCnt > 0)
                foreach (var item in pList) {
                    if (item.wFirstGroupCode == "Rolling100M" && item.wSecondGroupCode == "Y") {
                        _agentList = pList.Where(s => s.wFirstGroupCode == "Rolling100M").Select(s => s.wGroupAgentList).Aggregate((current, next) => current + "," + next) ?? string.Empty;
                        _agentList = string.Join(",", _agentList.Split(',').Distinct()).Trim(',');

                        _rtn.Add(new GetMD_AgentDataAnalysisV2Result() {
                            wGroupType = item.wGroupType,
                            wGroupCode = item.wFirstGroupCode,
                            wGroupName = item.wFirstGroupName,
                            wGroupAmtHKD = item.wGroupAmtHKD,
                            wGroupAgentCnt = pList.Where(s => s.wFirstGroupCode == "Rolling100M").Sum(s => s.wGroupAgentCnt).Value,
                            wGroupPercent = System.Math.Round((pList.Where(s => s.wFirstGroupCode == "Rolling100M").Sum(s => s.wGroupAgentCnt).Value / totAgentCnt) * 100, 0),
                            wGroupAgentList = _agentList

                        });
                    }

                    if (item.wFirstGroupCode == "CreditOver20M" && item.wSecondGroupCode == "Y") {
                        _agentList = pList.Where(s => s.wFirstGroupCode == "CreditOver20M").Select(s => s.wGroupAgentList).Aggregate((current, next) => current + "," + next) ?? string.Empty;
                        _agentList = string.Join(",", _agentList.Split(',').Distinct()).Trim(',');

                        _rtn.Add(new GetMD_AgentDataAnalysisV2Result() {
                            wGroupType = item.wGroupType,
                            wGroupCode = item.wFirstGroupCode,
                            wGroupName = item.wFirstGroupName,
                            wGroupAmtHKD = item.wGroupAmtHKD,
                            wGroupAgentCnt = pList.Where(s => s.wFirstGroupCode == "CreditOver20M").Sum(s => s.wGroupAgentCnt).Value,
                            wGroupPercent = System.Math.Round((pList.Where(s => s.wFirstGroupCode == "CreditOver20M").Sum(s => s.wGroupAgentCnt).Value / totAgentCnt) * 100, 0),
                            wGroupAgentList = _agentList
                        });
                    }

                    if (item.wFirstGroupCode == "RiseRolling200M" && item.wSecondGroupCode == "Y") {
                        _agentList = pList.Where(s => s.wFirstGroupCode == "RiseRolling200M").Select(s => s.wGroupAgentList).Aggregate((current, next) => current + "," + next) ?? string.Empty;
                        _agentList = string.Join(",", _agentList.Split(',').Distinct()).Trim(',');

                        _rtn.Add(new GetMD_AgentDataAnalysisV2Result() {
                            wGroupType = item.wGroupType,
                            wGroupCode = item.wFirstGroupCode,
                            wGroupName = item.wFirstGroupName,
                            wGroupAmtHKD = item.wGroupAmtHKD,
                            wGroupAgentCnt = pList.Where(s => s.wFirstGroupCode == "RiseRolling200M").Sum(s => s.wGroupAgentCnt).Value,
                            wGroupPercent = System.Math.Round((pList.Where(s => s.wFirstGroupCode == "RiseRolling200M").Sum(s => s.wGroupAgentCnt).Value / totAgentCnt) * 100, 0),
                            wGroupAgentList = _agentList
                        });
                    }

                    if (item.wFirstGroupCode == "RiseWinLoss10M" && item.wSecondGroupCode == "Y") {
                        _agentList = pList.Where(s => s.wFirstGroupCode == "RiseWinLoss10M").Select(s => s.wGroupAgentList).Aggregate((current, next) => current + "," + next) ?? string.Empty;
                        _agentList = string.Join(",", _agentList.Split(',').Distinct()).Trim(',');

                        _rtn.Add(new GetMD_AgentDataAnalysisV2Result() {
                            wGroupType = item.wGroupType,
                            wGroupCode = item.wFirstGroupCode,
                            wGroupName = item.wFirstGroupName,
                            wGroupAmtHKD = item.wGroupAmtHKD,
                            wGroupAgentCnt = pList.Where(s => s.wFirstGroupCode == "RiseWinLoss10M").Sum(s => s.wGroupAgentCnt).Value,
                            wGroupPercent = System.Math.Round((pList.Where(s => s.wFirstGroupCode == "RiseWinLoss10M").Sum(s => s.wGroupAgentCnt).Value / totAgentCnt) * 100, 0),
                            wGroupAgentList = _agentList
                        });
                    }

                    if (item.wFirstGroupCode == "CurMthWinLossNRollingRank" && item.wSecondGroupCode == "Y") {
                        _agentList = pList.Where(s => s.wFirstGroupCode == "CurMthWinLossNRollingRank").Select(s => s.wGroupAgentList).Aggregate((current, next) => current + "," + next) ?? string.Empty;
                        _agentList = string.Join(",", _agentList.Split(',').Distinct()).Trim(',');

                        _rtn.Add(new GetMD_AgentDataAnalysisV2Result() {
                            wGroupType = item.wGroupType,
                            wGroupCode = item.wFirstGroupCode,
                            wGroupName = item.wFirstGroupName,
                            wGroupAmtHKD = item.wGroupAmtHKD,
                            wGroupAgentCnt = pList.Where(s => s.wFirstGroupCode == "CurMthWinLossNRollingRank").Sum(s => s.wGroupAgentCnt).Value,
                            wGroupPercent = System.Math.Round((pList.Where(s => s.wFirstGroupCode == "CurMthWinLossNRollingRank").Sum(s => s.wGroupAgentCnt).Value / totAgentCnt) * 100, 0),
                            wGroupAgentList = _agentList
                        });
                    }

                }

            List<ChartPieModel> _DataList = ChartDbUtil.GetChartPieDataList(_rtn, MDChartGroupType.Dinner, MDChartGroupPercentBy.GroupAgentCnt, true);
            UcChartPieDinnerTypeVM.PieDataList = _DataList;
        }

        private void LoadRegisterData() {
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Unregister<ChartDisplayModelMessage>(this, OnCreatePageFromChart);
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Register<ChartDisplayModelMessage>(this, OnCreatePageFromChart);
        }

        private void OnCreatePageFromChart(ChartDisplayModelMessage _message) {
            int a = 0;
            //if (this.DiningDataLst != null && DiningDataLst.Count > 0 && int.TryParse(_message.wGroupTypeCode, out a))
            //    LoadPieCharList(DiningDataLst.Where(x => x.wYearMth == _message.wGroupTypeCode).FirstOrDefault());
        }

    }
}
