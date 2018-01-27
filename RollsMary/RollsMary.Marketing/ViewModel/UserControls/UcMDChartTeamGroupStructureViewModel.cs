using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls.Chart;
using RollsMary.Marketing.MarketingService;
using RollsMary.Marketing.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst.Marketing;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Marketing.ViewModel.UserControls {
    public class UcMDChartTeamGroupStructureViewModel : ViewModelBase {

        public override void Cleanup() {

            if (_UcChartXYTeamAgentVM != null) {
                _UcChartXYTeamAgentVM.Cleanup();
            }

            if (_UcChartXYTeamPlayerVM != null) {
                _UcChartXYTeamPlayerVM.Cleanup();
            }

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcMDChartTeamGroupStructureViewModel>(TypeKey);

            base.Cleanup();
        }

        private MarketingRepository __repository = new MarketingRepository();

        private GetMD_AgentDataAnalysis_V2_Manage_TeamGroupRt __request;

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

        private List<GetMD_AgentDataAnalysis_V2_Manage_TeamGroupResult> __resultList;
        public List<GetMD_AgentDataAnalysis_V2_Manage_TeamGroupResult> ResultList {
            get { return __resultList; }
            set { Set(() => ResultList, ref __resultList, value); }
        }

        private UcChartXYStackedBarViewModel _UcChartXYTeamPlayerVM;
        public UcChartXYStackedBarViewModel UcChartXYTeamPlayerVM {
            get {
                if (_UcChartXYTeamPlayerVM == null) {
                    _UcChartXYTeamPlayerVM = new UcChartXYStackedBarViewModel() {
                        ChartTitle = Lang.txtMDChartTeam,
                        ColorOptList = MDChartTeamAnalysisColorOptLst.OptionsTeamColor,
                        AxisXTitle = null,
                        TotalMargin = new System.Windows.Thickness(0, 48, 0, 0)
                    };
                }
                return _UcChartXYTeamPlayerVM;
            }
            set { Set(() => UcChartXYTeamPlayerVM, ref _UcChartXYTeamPlayerVM, value); }
        }

        private UcChartXYStackedBarViewModel _UcChartXYTeamAgentVM;
        public UcChartXYStackedBarViewModel UcChartXYTeamAgentVM {
            get {
                if (_UcChartXYTeamAgentVM == null) {
                    _UcChartXYTeamAgentVM = new UcChartXYStackedBarViewModel() {
                        ChartTitle = Lang.txtMDChartTeam,
                        ColorOptList = MDChartTeamAnalysisColorOptLst.OptionsTeamColor,
                        AxisXTitle = null,
                        TotalMargin = new System.Windows.Thickness(0, 48, 0, 0)
                    };
                }
                return _UcChartXYTeamAgentVM;
            }
            set {
                Set(() => UcChartXYTeamAgentVM, ref _UcChartXYTeamAgentVM, value);
            }
        }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.UCMDTEAMSTRUCTURE;
            base.Set_ViewModel();
        }

        public void SetRequest(long pUsrRid, string pYearMth, string pLineGrp, string pRole) {
            __request = new GetMD_AgentDataAnalysis_V2_Manage_TeamGroupRt() {
                pUsrRid = pUsrRid,
                pYearMonth = pYearMth,
                pLineGrp = pLineGrp,
                pRole = pRole
            };
        }

        public async void LoadData() {
            if (__request == null)
                return;

            try {
                IsBusy = true;
                GetMD_AgentDataAnalysis_V2_Manage_TeamGroupRp _u = await __repository.GetMD_AgentDataAnalysis_V2_Manage_TeamGroupAsync(__request);
                ResultList = new List<GetMD_AgentDataAnalysis_V2_Manage_TeamGroupResult>();
                if (_u.msg == "OK" && _u.wLst != null) {
                    LoadChartBarData();
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + _u.msg);
                }
            } catch (System.Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadChartBarData() {
            if (ResultList != null) {
                foreach (var item in ResultList) {
                    if (item.wGroupType == "AgentGroup") {
                        UcChartXYTeamAgentVM.BarDataList.Add(new Share.Models.Chart.ChartXYBarModel() {
                            wArgumentDesc = item.wFirstGroupName,
                            wBarValue = item.wGroupAgentCnt ?? 0,
                            wGroupTypeCode = item.wGroupType,
                            wBarDesc = item.wGroupAgentCnt?.ToString()
                        });
                    } else {
                        UcChartXYTeamPlayerVM.BarDataList.Add(new Share.Models.Chart.ChartXYBarModel() {
                            wArgumentDesc = item.wFirstGroupName,
                            wBarValue = item.wGroupAgentCnt ?? 0,
                            wGroupTypeCode = item.wGroupType,
                            wBarDesc = item.wGroupAgentCnt?.ToString()
                        });
                    }
                }
            }
        }

    }
}
