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
    public class UcMDChartContactViewModel : ViewModelBase {

        public override void Cleanup() {

            if (_UcChartPieAreaContactAgentCntVM != null) {
                _UcChartPieAreaContactAgentCntVM.Cleanup();
            }

            if (_UcChartPieAreaContactTypeAgentCntVM != null) {
                _UcChartPieAreaContactTypeAgentCntVM.Cleanup();
            }

            if (_UcChartXYBarContactTypeCntVM != null) {
                _UcChartXYBarContactTypeCntVM.Cleanup();
            }

            if (_UcChartXYBarAgentComplaintCntVM != null) {
                _UcChartXYBarAgentComplaintCntVM.Cleanup();
            }

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcMDChartContactViewModel>(TypeKey);

            base.Cleanup();
        }

        private MarketingRepository __repository = new MarketingRepository();

        private GetMD_AgentDataAnalysis_V2Rt __request;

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

        #region 接觸
        /// <summary>
        /// 接觸-> 本月戶口接觸
        /// </summary>
        private UcChartPieViewModel _UcChartPieAreaContactAgentCntVM;
        public UcChartPieViewModel UcChartPieAreaContactAgentCntVM {
            get {
                if (_UcChartPieAreaContactAgentCntVM == null) {
                    _UcChartPieAreaContactAgentCntVM = new UcChartPieViewModel() {
                        ChartTitle = Lang.txtMDChartGroupType_CurrMthAgentMeetUp,
                        ColorOptList = MDChartContactColorOptLst.OptionsColor,
                        //ChartHeight = 450,
                        //ChartWidth = 450,
                        ChartSweepDirection = System.Windows.Media.SweepDirection.Counterclockwise
                    };

                }
                return _UcChartPieAreaContactAgentCntVM;

            }
        }

        /// <summary>
        ///  接觸-> 本月接觸類型
        /// </summary>
        private UcChartPieViewModel _UcChartPieAreaContactTypeAgentCntVM;
        public UcChartPieViewModel UcChartPieAreaContactTypeAgentCntVM {
            get {
                if (_UcChartPieAreaContactTypeAgentCntVM == null) {
                    _UcChartPieAreaContactTypeAgentCntVM = new UcChartPieViewModel() {
                        ChartTitle = Lang.txtMDChartGroupType_ContactTypeAgentCnt,
                        ColorOptList = MDChartContactColorOptLst.OptionsColor,
                        // ChartHeight = 450,
                        // ChartWidth = 450,
                        ChartSweepDirection = System.Windows.Media.SweepDirection.Counterclockwise
                    };

                }
                return _UcChartPieAreaContactTypeAgentCntVM;

            }
        }

        /// <summary>
        ///  接觸-> 累計約見/需求/投訴
        /// </summary>
        private UcChartXYStackedBarV2ViewModel _UcChartXYBarContactTypeCntVM;
        public UcChartXYStackedBarV2ViewModel UcChartXYBarContactTypeCntVM {
            get {
                if (_UcChartXYBarContactTypeCntVM == null) {
                    _UcChartXYBarContactTypeCntVM = new UcChartXYStackedBarV2ViewModel() {
                        ChartTitle = Lang.txtMDChartGroupType_ContactTypeCnt,
                        ColorOptList = MDChartContactColorOptLst.OptionsContactTypeColor,
                        HorizontalBar = true,
                        AxisXTitle = null,
                        ChartHeight = 400,
                        ChartWidth = 600,
                        TotalMargin = new System.Windows.Thickness(0, 48, 0, 0)

                    };

                }
                return _UcChartXYBarContactTypeCntVM;

            }
        }

        /// <summary>
        ///  接觸-> 需求及投訴個案
        /// </summary>
        private UcChartXYStackedBarV2ViewModel _UcChartXYBarAgentComplaintCntVM;
        public UcChartXYStackedBarV2ViewModel UcChartXYBarAgentComplaintCntVM {
            get {
                if (_UcChartXYBarAgentComplaintCntVM == null) {
                    _UcChartXYBarAgentComplaintCntVM = new UcChartXYStackedBarV2ViewModel() {
                        ChartTitle = Lang.txtMDChartGroupType_AgentComplaintCnt,
                        HorizontalBar = true,
                        ChartHeight = 400,
                        ChartWidth = 600,
                        ColorOptList = MDChartContactColorOptLst.OptionsComplaintColor

                    };

                }
                return _UcChartXYBarAgentComplaintCntVM;
            }
        }
        #endregion


        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.UCMDCHARTCONTACT;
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

        public async void LoadData() {
            if (__request == null)
                return;

            try {
                IsBusy = true;
                GetMD_AgentDataAnalysis_V2_ContactRp _u = await __repository.GetMD_AgentDataAnalysis_V2_ContactAsync(__request);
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
                // 本月戶口接觸
                List<ChartPieModel> _ContactAgentCntList = ChartDbUtil.GetChartPieDataList(ResultList, MDChartGroupType.ContactAgentCnt, MDChartGroupPercentBy.GroupAgentCnt, true);
                UcChartPieAreaContactAgentCntVM.PieDataList = _ContactAgentCntList;

                // 本月接觸類型
                List<ChartPieModel> _AreaContactTypeAgentList = ChartDbUtil.GetChartPieDataList(ResultList, MDChartGroupType.ContactTypeAgentCnt, MDChartGroupPercentBy.GroupAgentCnt, true);
                UcChartPieAreaContactTypeAgentCntVM.PieDataList = _AreaContactTypeAgentList;

                // 累計約見/需求/投訴
                List<ChartXYBarModel> _ContactTypeCntDataList = ChartDbUtil.GetXYBarDataList(ResultList, MDChartGroupType.ContactTypeCnt);
                UcChartXYBarContactTypeCntVM.BarDataList = _ContactTypeCntDataList;

                // 需求及投訴個案
                List<ChartXYBarModel> _AgentComplaintCntDataList = ChartDbUtil.GetXYBarDataList(ResultList, MDChartGroupType.AgentComplaintCnt);
                UcChartXYBarAgentComplaintCntVM.BarDataList = _AgentComplaintCntDataList;
            }
        }

    }
}
