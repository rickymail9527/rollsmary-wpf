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
    public class UcMDChartDatingViewModel : ViewModelBase {

        public override void Cleanup() {
            if (_UcChartXYBarDatingTypeOverviewVM != null) {
                _UcChartXYBarDatingTypeOverviewVM.Cleanup();
            }
            if (_UcChartPieDatingTypeVM != null) {
                _UcChartPieDatingTypeVM.Cleanup();
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcMDChartDatingViewModel>(TypeKey);
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Unregister<ChartDisplayModelMessage>(this, OnCreatePageFromChart);
        }

        private IMarketingRepository __repository = new MarketingRepository();
        private GetMD_AgentDataAnalysis_V2Rt __request;

        private List<GetMD_AgentDataAnalysis_V2_Manage_MeetingResult> __DatingDataLst;
        public List<GetMD_AgentDataAnalysis_V2_Manage_MeetingResult> DatingDataLst {
            get { return __DatingDataLst; }
            set { Set(() => DatingDataLst, ref __DatingDataLst, value); }
        }

        private UcChartXYStackedVerticalViewModel _UcChartXYBarDatingTypeOverviewVM;
        public UcChartXYStackedVerticalViewModel UcChartXYBarDatingTypeOverviewVM {
            get {
                if (_UcChartXYBarDatingTypeOverviewVM == null) {

                    _UcChartXYBarDatingTypeOverviewVM = new UcChartXYStackedVerticalViewModel() {
                        ChartTitle = Lang.txtDatingTypeOverview,
                        ColorOptList = MDChartTeamAnalysisColorOptLst.OptionsDatingColor,
                        AxisXTitle = "(" + Lang.txtDatingType + ")",
                        AxisYTitle = "(" + "戶口數" + ")",
                        TotalMargin = new System.Windows.Thickness(0, 48, 0, 0),
                        ChartWidth = 1000,
                        ChartHeight = 450
                    };
                }
                return _UcChartXYBarDatingTypeOverviewVM;
            }
        }


        private UcChartPieViewModel _UcChartPieDatingTypeVM;
        public UcChartPieViewModel UcChartPieDatingTypeVM {
            get {
                if (_UcChartPieDatingTypeVM == null) {
                    _UcChartPieDatingTypeVM = new UcChartPieViewModel() {
                        ChartTitle = Lang.txtDatingType,
                        ColorOptList = MDChartTeamAnalysisColorOptLst.OptionsDatingColor,
                        //ChartWidth = 450,
                        //ChartHeight = 450,
                        ChartSweepDirection = System.Windows.Media.SweepDirection.Counterclockwise
                    };
                }
                return _UcChartPieDatingTypeVM;
            }
        }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.UCMDCHARTDATING;
            LoadRegisterData();
            base.Set_ViewModel();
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

        public async Task LoadData() {
            await LoadDating();
        }

        private async Task LoadDating() {
            if (__request == null)
                return;

            try {
                IsBusy = true;
                GetMD_AgentDataAnalysis_V2_Manage_MeetingRp _u = await __repository.GetMD_AgentDataAnalysis_V2_Manage_MeetingAsync(__request);
                DatingDataLst = new List<GetMD_AgentDataAnalysis_V2_Manage_MeetingResult>();
                if (_u.msg == "OK" && _u.wLst != null && _u.wLst.Count() > 0) {
                    DatingDataLst = _u.wLst.ToList();

                    UcChartXYBarDatingTypeOverviewVM.BarDataList = ChartDbUtil.GetXYBarDataList(DatingDataLst, MDChartGroupType.Dating, wColorCnt: UcChartXYBarDatingTypeOverviewVM.ColorOptList.Count());
                    LoadPieChar(DatingDataLst);

                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + _u.msg);


                    List<ChartPieModel> _DataList = ChartDbUtil.GetChartPieDataList(new List<GetMD_AgentDataAnalysisV2Result>(), MDChartGroupType.Dating, MDChartGroupPercentBy.GroupAgentCnt, true);
                    UcChartPieDatingTypeVM.PieDataList = _DataList;
                }
            } catch (System.Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadPieChar(List<GetMD_AgentDataAnalysis_V2_Manage_MeetingResult> pList) {
            List<GetMD_AgentDataAnalysisV2Result> _rtn = new List<GetMD_AgentDataAnalysisV2Result>();
            string _agentList;

            decimal totAgentCnt = pList.Sum(s => s.wGroupAgentCnt).Value;

            foreach (var item in pList) {
                _agentList = string.Empty;

                if (item.wFirstGroupCode == "Rolling12Mths" && item.wSecondGroupCode == "Y") {
                    _agentList = pList.Where(s => s.wFirstGroupCode == "Rolling12Mths").Select(s => s.wGroupAgentList).Aggregate((current, next) => current + "," + next) ?? string.Empty;
                    _agentList = string.Join(",", _agentList.Split(',').Distinct()).Trim(',');


                    _rtn.Add(new GetMD_AgentDataAnalysisV2Result() {
                        wGroupType = item.wGroupType,
                        wGroupCode = item.wFirstGroupCode,
                        wGroupName = item.wFirstGroupName,
                        wGroupAmtHKD = item.wGroupAmtHKD,
                        wGroupAgentCnt = pList.Where(s => s.wFirstGroupCode == "Rolling12Mths").Sum(s => s.wGroupAgentCnt).Value,
                        wGroupPercent = totAgentCnt > 0 ? System.Math.Round((pList.Where(s => s.wFirstGroupCode == "Rolling12Mths").Sum(s => s.wGroupAgentCnt).Value / totAgentCnt) * 100, 0) : 0,
                        wGroupAgentList = _agentList
                    });
                }

                if (item.wFirstGroupCode == "Credit500M" && item.wSecondGroupCode == "Y") {
                    _agentList = pList.Where(s => s.wFirstGroupCode == "Credit500M").Select(s => s.wGroupAgentList).Aggregate((current, next) => current + "," + next) ?? string.Empty;
                    _agentList = string.Join(",", _agentList.Split(',').Distinct()).Trim(',');

                    _rtn.Add(new GetMD_AgentDataAnalysisV2Result() {
                        wGroupType = item.wGroupType,
                        wGroupCode = item.wFirstGroupCode,
                        wGroupName = item.wFirstGroupName,
                        wGroupAmtHKD = item.wGroupAmtHKD,
                        wGroupAgentCnt = pList.Where(s => s.wFirstGroupCode == "Credit500M").Sum(s => s.wGroupAgentCnt).Value,
                        wGroupPercent = totAgentCnt > 0 ? System.Math.Round((pList.Where(s => s.wFirstGroupCode == "Credit500M").Sum(s => s.wGroupAgentCnt).Value / totAgentCnt) * 100, 0) : 0,
                        wGroupAgentList = _agentList
                    });
                }

                if (item.wFirstGroupCode == "FallRolling3Mths" && item.wSecondGroupCode == "Y") {
                    _agentList = pList.Where(s => s.wFirstGroupCode == "FallRolling3Mths").Select(s => s.wGroupAgentList).Aggregate((current, next) => current + "," + next) ?? string.Empty;
                    _agentList = string.Join(",", _agentList.Split(',').Distinct()).Trim(',');

                    _rtn.Add(new GetMD_AgentDataAnalysisV2Result() {
                        wGroupType = item.wGroupType,
                        wGroupCode = item.wFirstGroupCode,
                        wGroupName = item.wFirstGroupName,
                        wGroupAmtHKD = item.wGroupAmtHKD,
                        wGroupAgentCnt = pList.Where(s => s.wFirstGroupCode == "FallRolling3Mths").Sum(s => s.wGroupAgentCnt).Value,
                        wGroupPercent = totAgentCnt > 0 ? System.Math.Round((pList.Where(s => s.wFirstGroupCode == "FallRolling3Mths").Sum(s => s.wGroupAgentCnt).Value / totAgentCnt) * 100, 0) : 0,
                        wGroupAgentList = _agentList
                    });
                }

                if (item.wFirstGroupCode == "NewCredit3MthsLt5" && item.wSecondGroupCode == "Y") {
                    _agentList = pList.Where(s => s.wFirstGroupCode == "NewCredit3MthsLt5").Select(s => s.wGroupAgentList).Aggregate((current, next) => current + "," + next) ?? string.Empty;
                    _agentList = string.Join(",", _agentList.Split(',').Distinct()).Trim(',');

                    _rtn.Add(new GetMD_AgentDataAnalysisV2Result() {
                        wGroupType = item.wGroupType,
                        wGroupCode = item.wFirstGroupCode,
                        wGroupName = item.wFirstGroupName,
                        wGroupAmtHKD = item.wGroupAmtHKD,
                        wGroupAgentCnt = pList.Where(s => s.wFirstGroupCode == "NewCredit3MthsLt5").Sum(s => s.wGroupAgentCnt).Value,
                        wGroupPercent = totAgentCnt > 0 ? System.Math.Round((pList.Where(s => s.wFirstGroupCode == "NewCredit3MthsLt5").Sum(s => s.wGroupAgentCnt).Value / totAgentCnt) * 100, 0) : 0,
                        wGroupAgentList = _agentList
                    });
                }

                if (item.wFirstGroupCode == "Credit3MthsLt5" && item.wSecondGroupCode == "Y") {
                    _agentList = pList.Where(s => s.wFirstGroupCode == "Credit3MthsLt5").Select(s => s.wGroupAgentList).Aggregate((current, next) => current + "," + next) ?? string.Empty;
                    _agentList = string.Join(",", _agentList.Split(',').Distinct()).Trim(',');

                    _rtn.Add(new GetMD_AgentDataAnalysisV2Result() {
                        wGroupType = item.wGroupType,
                        wGroupCode = item.wFirstGroupCode,
                        wGroupName = item.wFirstGroupName,
                        wGroupAmtHKD = item.wGroupAmtHKD,
                        wGroupAgentCnt = pList.Where(s => s.wFirstGroupCode == "Credit3MthsLt5").Sum(s => s.wGroupAgentCnt).Value,
                        wGroupPercent = totAgentCnt > 0 ? System.Math.Round((pList.Where(s => s.wFirstGroupCode == "Credit3MthsLt5").Sum(s => s.wGroupAgentCnt).Value / totAgentCnt) * 100, 0) : 0,
                        wGroupAgentList = _agentList
                    });
                }

                if (item.wFirstGroupCode == "Credit60DaysNoRolling" && item.wSecondGroupCode == "Y") {
                    _agentList = pList.Where(s => s.wFirstGroupCode == "Credit60DaysNoRolling").Select(s => s.wGroupAgentList).Aggregate((current, next) => current + "," + next) ?? string.Empty;
                    _agentList = string.Join(",", _agentList.Split(',').Distinct()).Trim(',');

                    _rtn.Add(new GetMD_AgentDataAnalysisV2Result() {
                        wGroupType = item.wGroupType,
                        wGroupCode = item.wFirstGroupCode,
                        wGroupName = item.wFirstGroupName,
                        wGroupAmtHKD = item.wGroupAmtHKD,
                        wGroupAgentCnt = pList.Where(s => s.wFirstGroupCode == "Credit60DaysNoRolling").Sum(s => s.wGroupAgentCnt).Value,
                        wGroupPercent = totAgentCnt > 0 ? System.Math.Round((pList.Where(s => s.wFirstGroupCode == "Credit60DaysNoRolling").Sum(s => s.wGroupAgentCnt).Value / totAgentCnt) * 100, 0) : 0,
                        wGroupAgentList = _agentList

                    });
                }

                if (item.wFirstGroupCode == "CurMthNewCreditNComms" && item.wSecondGroupCode == "Y") {
                    _agentList = pList.Where(s => s.wFirstGroupCode == "CurMthNewCreditNComms").Select(s => s.wGroupAgentList).Aggregate((current, next) => current + "," + next) ?? string.Empty;
                    _agentList = string.Join(",", _agentList.Split(',').Distinct()).Trim(',');

                    _rtn.Add(new GetMD_AgentDataAnalysisV2Result() {
                        wGroupType = item.wGroupType,
                        wGroupCode = item.wFirstGroupCode,
                        wGroupName = item.wFirstGroupName,
                        wGroupAmtHKD = item.wGroupAmtHKD,
                        wGroupAgentCnt = pList.Where(s => s.wFirstGroupCode == "CurMthNewCreditNComms").Sum(s => s.wGroupAgentCnt).Value,
                        wGroupPercent = totAgentCnt > 0 ? System.Math.Round((pList.Where(s => s.wFirstGroupCode == "CurMthNewCreditNComms").Sum(s => s.wGroupAgentCnt).Value / totAgentCnt) * 100, 0) : 0,
                        wGroupAgentList = _agentList
                    });
                }
            }

            List<ChartPieModel> _DataList = ChartDbUtil.GetChartPieDataList(_rtn, MDChartGroupType.Dating, MDChartGroupPercentBy.GroupAgentCnt, true);
            UcChartPieDatingTypeVM.PieDataList = _DataList;
        }

        private void LoadRegisterData() {
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Unregister<ChartDisplayModelMessage>(this, OnCreatePageFromChart);
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Register<ChartDisplayModelMessage>(this, OnCreatePageFromChart);
        }

        private void OnCreatePageFromChart(ChartDisplayModelMessage _message) {
            int a = 0;
            //if (this.DatingDataLst != null && DatingDataLst.Count > 0 && int.TryParse(_message.wGroupTypeCode, out a))
            //    LoadPieCharList(DatingDataLst.Where(x => x.wYearMth == _message.wGroupTypeCode).FirstOrDefault());
        }

    }
}
