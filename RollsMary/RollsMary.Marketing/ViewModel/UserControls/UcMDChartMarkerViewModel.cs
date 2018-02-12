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
    public class UcMDChartMarkerViewModel : ViewModelBase {
        public override void Cleanup() {

            if (_UcChartPieAreaCreditVM != null) {
                _UcChartPieAreaCreditVM.Cleanup();
            }

            if (_UcChartPieAreaOverdueVM != null) {
                _UcChartPieAreaOverdueVM.Cleanup();
            }

            if (_UcChartPieAreaDayPassVM != null) {
                _UcChartPieAreaDayPassVM.Cleanup();
            }

            if (_UcChartPieAreaRollingRatioVM != null) {
                _UcChartPieAreaRollingRatioVM.Cleanup();
            }

            if (_UcChartXYBarNewCreditAgentCntVM != null) {
                _UcChartXYBarNewCreditAgentCntVM.Cleanup();
            }

            if (_UcChartPieNewCreditAgentUsageVM != null) {
                _UcChartPieNewCreditAgentUsageVM.Cleanup();
            }

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcMDChartMarkerViewModel>(TypeKey);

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

        /// <summary>
        /// 批額戶口
        /// </summary>
        private UcChartPieViewModel _UcChartPieAreaCreditVM;
        public UcChartPieViewModel UcChartPieAreaCreditVM {
            get {
                if (_UcChartPieAreaCreditVM == null) {
                    _UcChartPieAreaCreditVM = new UcChartPieViewModel() {
                        ChartTitle = Lang.txtCreditAccount,
                        ColorOptList = MDChartMarkerColorOptLst.OptionsColor,
                      //  ChartHeight = 470,
                      //  ChartWidth = 470,
                        ChartSweepDirection = System.Windows.Media.SweepDirection.Counterclockwise
                    };

                }
                return _UcChartPieAreaCreditVM;

            }
        }

        /// <summary>
        /// 過期額
        /// </summary>
        private UcChartPieViewModel _UcChartPieAreaOverdueVM;
        public UcChartPieViewModel UcChartPieAreaOverdueVM {
            get {
                if (_UcChartPieAreaOverdueVM == null) {
                    _UcChartPieAreaOverdueVM = new UcChartPieViewModel() {
                        ChartTitle = Lang.global_txtTtlExpireOutstanding + Lang.global_txtAmt,
                        ColorOptList = MDChartMarkerColorOptLst.OptionsColor,
                       // ChartHeight = 470,
                        //ChartWidth = 470,
                        ChartSweepDirection = System.Windows.Media.SweepDirection.Counterclockwise
                    };

                }
                return _UcChartPieAreaOverdueVM;

            }
        }

        /// <summary>
        /// 最長過期天數
        /// </summary>
        private UcChartPieViewModel _UcChartPieAreaDayPassVM;
        public UcChartPieViewModel UcChartPieAreaDayPassVM {
            get {
                if (_UcChartPieAreaDayPassVM == null) {
                    _UcChartPieAreaDayPassVM = new UcChartPieViewModel() {
                        ChartTitle = Lang.txtCRMMaxOverdueDay,
                        ColorOptList = MDChartMarkerColorOptLst.OptionsColor,
                        //ChartHeight = 470,
                       // ChartWidth = 470,
                        ChartSweepDirection = System.Windows.Media.SweepDirection.Counterclockwise
                    };

                }
                return _UcChartPieAreaDayPassVM;

            }
        }

        /// <summary>
        /// 本月批額轉碼倍數
        /// </summary>
        private UcChartPieViewModel _UcChartPieAreaRollingRatioVM;
        public UcChartPieViewModel UcChartPieAreaRollingRatioVM {
            get {
                if (_UcChartPieAreaRollingRatioVM == null) {
                    _UcChartPieAreaRollingRatioVM = new UcChartPieViewModel() {
                        ChartTitle = Lang.txtCurrentMonth + Lang.txtCashType_Credit + Lang.txtForeignExtraRollTime,
                        ColorOptList = MDChartMarkerColorOptLst.OptionsColor,
                       // ChartHeight = 470,
                       // ChartWidth = 470,
                        ChartSweepDirection = System.Windows.Media.SweepDirection.Counterclockwise
                    };

                }
                return _UcChartPieAreaRollingRatioVM;

            }
        }

        /// <summary>
        /// 新增批額戶口
        /// </summary>
        private UcChartXYStackedBarViewModel _UcChartXYBarNewCreditAgentCntVM;
        public UcChartXYStackedBarViewModel UcChartXYBarNewCreditAgentCntVM {
            get {
                if (_UcChartXYBarNewCreditAgentCntVM == null) {
                    _UcChartXYBarNewCreditAgentCntVM = new UcChartXYStackedBarViewModel() {
                        ChartTitle = Lang.action_INSERT_type + Lang.txtCreditAccount,
                        ChartHeight = 400,
                        AxisYTitle = "(" + Lang.txtPlaceInAgentCnt + ")"
                    };
                }
                return _UcChartXYBarNewCreditAgentCntVM;
            }
        }

        /// <summary>
        /// 新批額使用狀況
        /// </summary>
        private UcChartPieViewModel _UcChartPieNewCreditAgentUsageVM;
        public UcChartPieViewModel UcChartPieNewCreditAgentUsageVM {
            get {
                if (_UcChartPieNewCreditAgentUsageVM == null) {
                    _UcChartPieNewCreditAgentUsageVM = new UcChartPieViewModel() {
                        ChartTitle = Lang.txtNewCreditAgentUsage,
                        ColorOptList = MDChartMarkerColorOptLst.OptionsColor,
                       // ChartHeight = 470,
                       // ChartWidth = 470,
                        ChartSweepDirection = System.Windows.Media.SweepDirection.Counterclockwise
                    };

                }
                return _UcChartPieNewCreditAgentUsageVM;

            }
        }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.UCMDCHARTMARKER;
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
                GetMD_AgentDataAnalysis_V2_MarkerRp _u = await __repository.GetMD_AgentDataAnalysis_V2_MarkerAsync(__request);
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
                // 批額戶口
                List<ChartPieModel> _AreaCreditDataList = ChartDbUtil.GetChartPieDataList(ResultList, MDChartGroupType.Credit, MDChartGroupPercentBy.GroupAgentCnt, true);
                UcChartPieAreaCreditVM.PieDataList = _AreaCreditDataList;

                // 過期額
                List<ChartPieModel> _OverdueDataList = ChartDbUtil.GetChartPieDataList(ResultList, MDChartGroupType.Overdue, MDChartGroupPercentBy.GroupAgentCnt, true);
                UcChartPieAreaOverdueVM.PieDataList = _OverdueDataList;

                // 最長過期天數
                List<ChartPieModel> _AreaDayPassDataList = ChartDbUtil.GetChartPieDataList(ResultList, MDChartGroupType.DayPass, MDChartGroupPercentBy.GroupAgentCnt, true);
                UcChartPieAreaDayPassVM.PieDataList = _AreaDayPassDataList;

                // 本月批額轉碼倍數
                List<ChartPieModel> _AreaRollingRatioDataList = ChartDbUtil.GetChartPieDataList(ResultList, MDChartGroupType.RollingRatio, MDChartGroupPercentBy.GroupAgentCnt, true);
                UcChartPieAreaRollingRatioVM.PieDataList = _AreaRollingRatioDataList;

                // 新增批額戶口
                List<ChartXYBarModel> _NewCreditDataList = ChartDbUtil.GetXYBarDataList(ResultList, MDChartGroupType.NewCreditAgentCnt);
                UcChartXYBarNewCreditAgentCntVM.BarDataList = _NewCreditDataList;

                // 新批額使用狀況
                List<ChartPieModel> _NewCreditAgentUsageDataList = ChartDbUtil.GetChartPieDataList(ResultList, MDChartGroupType.NewCreditAgentUsage, MDChartGroupPercentBy.GroupAgentCnt, true);
                UcChartPieNewCreditAgentUsageVM.PieDataList = _NewCreditAgentUsageDataList;

            }
        }

    }
}
