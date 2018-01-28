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

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcMDChartDatingViewModel>(TypeKey);
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Unregister<ChartDisplayModelMessage>(this, OnCreatePageFromChart);
        }

        private IMarketingRepository __repository = new MarketingRepository();
        private GetMD_AgentDataAnalysis_V2Rt __request;

        private List<GetMD_AgentDataAnalysis_V2_Manage_DinnerResult> __DinnerDataLst;
        public List<GetMD_AgentDataAnalysis_V2_Manage_DinnerResult> DinnerDataLst {
            get { return __DinnerDataLst; }
            set { Set(() => DinnerDataLst, ref __DinnerDataLst, value); }
        }

        private UcChartXYStackedVerticalViewModel _UcChartXYBarDinnerTypeOverviewVM;
        public UcChartXYStackedVerticalViewModel UcChartXYBarDinnerTypeOverviewVM {
            get {
                if (_UcChartXYBarDinnerTypeOverviewVM == null) {

                    _UcChartXYBarDinnerTypeOverviewVM = new UcChartXYStackedVerticalViewModel() {
                        ChartTitle = Lang.txtDatingTypeOverview,
                        ColorOptList = MDChartTeamAnalysisColorOptLst.OptionsLocationColor,
                        AxisYTitle = "(" + Lang.txtDatingType + ")",
                        AxisXTitle = "(" + "位" + ")",
                        TotalMargin = new System.Windows.Thickness(0, 48, 0, 0)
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
                        ChartTitle = Lang.txtDatingType,
                        ColorOptList = MDChartTeamAnalysisColorOptLst.OptionsLocationColor,
                        ChartWidth = 430,
                        ChartHeight = 430,
                        ChartSweepDirection = System.Windows.Media.SweepDirection.Counterclockwise
                    };
                }
                return _UcChartPieDinnerTypeVM;
            }
        }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.UCMDCHARTDATING;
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

        public void LoadData() {
            LoadDating();
        }

        private async void LoadDating() {
            if (__request == null)
                return;

            try {
                IsBusy = true;
                GetMD_AgentDataAnalysis_V2_Manage_DinnerRp _u = await __repository.GetMD_AgentDataAnalysis_V2_Manage_DinnerAsync(__request);
                DinnerDataLst = new List<GetMD_AgentDataAnalysis_V2_Manage_DinnerResult>();
                if (_u.msg == "OK" && _u.wLst != null) {
                    DinnerDataLst = _u.wLst.ToList();

                    UcChartXYBarDinnerTypeOverviewVM.BarDataList = ChartDbUtil.GetXYBarDataList(DinnerDataLst, MDChartGroupType.Dating);
                    //UcChartXYBarDatingTypeOverviewVM.HorizontalBar = false;

                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + _u.msg);
                }
            } catch (System.Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadPieChar(List<GetMD_AgentDataAnalysis_V2_Manage_DinnerResult> pList) {
            List<GetMD_AgentDataAnalysisV2Result> _rtn = new List<GetMD_AgentDataAnalysisV2Result>();

            decimal totAgentCnt = pList.Sum(s => s.wGroupAgentCnt).Value;

            foreach (var item in pList) {
                if (item.wFirstGroupCode == "Rolling100M" && item.wSecondGroupCode == "Y") {
                    _rtn.Add(new GetMD_AgentDataAnalysisV2Result() {
                        wGroupType = item.wGroupType,
                        wGroupCode = item.wFirstGroupCode,
                        wGroupName = item.wFirstGroupName,
                        wGroupAmtHKD = item.wGroupAmtHKD,
                        wGroupAgentCnt = pList.Where(s => s.wFirstGroupCode == "Rolling12Mths").Sum(s => s.wGroupAgentCnt).Value,
                        wGroupPercent = (pList.Where(s => s.wFirstGroupCode == "Rolling12Mths").Sum(s => s.wGroupAgentCnt).Value / totAgentCnt) * 100

                    });
                }

                if (item.wFirstGroupCode == "CreditOver20M" && item.wSecondGroupCode == "Y") {
                    _rtn.Add(new GetMD_AgentDataAnalysisV2Result() {
                        wGroupType = item.wGroupType,
                        wGroupCode = item.wFirstGroupCode,
                        wGroupName = item.wFirstGroupName,
                        wGroupAmtHKD = item.wGroupAmtHKD,
                        wGroupAgentCnt = pList.Where(s => s.wFirstGroupCode == "Credit500M").Sum(s => s.wGroupAgentCnt).Value,
                        wGroupPercent = (pList.Where(s => s.wFirstGroupCode == "Credit500M").Sum(s => s.wGroupAgentCnt).Value / totAgentCnt) * 100
                    });
                }

                if (item.wFirstGroupCode == "RiseRolling200M" && item.wSecondGroupCode == "Y") {
                    _rtn.Add(new GetMD_AgentDataAnalysisV2Result() {
                        wGroupType = item.wGroupType,
                        wGroupCode = item.wFirstGroupCode,
                        wGroupName = item.wFirstGroupName,
                        wGroupAmtHKD = item.wGroupAmtHKD,
                        wGroupAgentCnt = pList.Where(s => s.wFirstGroupCode == "FallRolling3Mths").Sum(s => s.wGroupAgentCnt).Value,
                        wGroupPercent = (pList.Where(s => s.wFirstGroupCode == "FallRolling3Mths").Sum(s => s.wGroupAgentCnt).Value / totAgentCnt) * 100
                    });
                }

                if (item.wFirstGroupCode == "RiseWinLoss10M" && item.wSecondGroupCode == "Y") {
                    _rtn.Add(new GetMD_AgentDataAnalysisV2Result() {
                        wGroupType = item.wGroupType,
                        wGroupCode = item.wFirstGroupCode,
                        wGroupName = item.wFirstGroupName,
                        wGroupAmtHKD = item.wGroupAmtHKD,
                        wGroupAgentCnt = pList.Where(s => s.wFirstGroupCode == "NewCredit3MthsLt5").Sum(s => s.wGroupAgentCnt).Value,
                        wGroupPercent = (pList.Where(s => s.wFirstGroupCode == "NewCredit3MthsLt5").Sum(s => s.wGroupAgentCnt).Value / totAgentCnt) * 100
                    });
                }

                if (item.wFirstGroupCode == "CurMthWinLossNRollingRank" && item.wSecondGroupCode == "Y") {
                    _rtn.Add(new GetMD_AgentDataAnalysisV2Result() {
                        wGroupType = item.wGroupType,
                        wGroupCode = item.wFirstGroupCode,
                        wGroupName = item.wFirstGroupName,
                        wGroupAmtHKD = item.wGroupAmtHKD,
                        wGroupAgentCnt = pList.Where(s => s.wFirstGroupCode == "Credit3MthsLt5").Sum(s => s.wGroupAgentCnt).Value,
                        wGroupPercent = (pList.Where(s => s.wFirstGroupCode == "Credit3MthsLt5").Sum(s => s.wGroupAgentCnt).Value / totAgentCnt) * 100
                    });
                }

            }

            List<ChartPieModel> _DataList = ChartDbUtil.GetChartPieDataList(_rtn, MDChartGroupType.Dining, MDChartGroupPercentBy.GroupAgentCnt, true);
            UcChartPieDinnerTypeVM.PieDataList = _DataList;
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
