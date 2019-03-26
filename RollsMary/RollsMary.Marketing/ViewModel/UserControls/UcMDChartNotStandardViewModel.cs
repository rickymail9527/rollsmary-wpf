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
using System;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Marketing.ViewModel.UserControls {
    public class UcMDChartNotStandardViewModel : ViewModelBase {

        public override void Cleanup() {

            if (_UcChartXYBarEntertainVM != null) {
                _UcChartXYBarEntertainVM.Cleanup();
            }

            if (_UcChartXYBarMeetingVM != null) {
                _UcChartXYBarMeetingVM.Cleanup();
            }

            if (_UcChartPieSummaryVM != null) {
                _UcChartPieSummaryVM.Cleanup();
            }

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcMDChartNotStandardViewModel>(TypeKey);
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Unregister<ChartDisplayModelMessage>(this, OnCreatePageFromChart);

            base.Cleanup();
        }

        private MarketingRepository __repository = new MarketingRepository();

        private GetMD_AgentDataAnalysis_V2Rt __request;

        private List<GetMD_AgentDataAnalysis_V2_Manage_ContactResult> __DataList;
        public List<GetMD_AgentDataAnalysis_V2_Manage_ContactResult> DataList {
            get { return __DataList; }
            set { Set(() => DataList, ref __DataList, value); }
        }

        private bool __visDetail = false;
        public bool VisDetail {
            get { return __visDetail; }
            set { Set(() => VisDetail, ref __visDetail, value); }
        }

        private List<GetMD_AgentDataAnalysisV2Result> __resultList;
        public List<GetMD_AgentDataAnalysisV2Result> ResultList {
            get { return __resultList; }
            set { Set(() => ResultList, ref __resultList, value); }
        }

        private UcChartXYStackedVerticalViewModel _UcChartXYBarEntertainVM;
        public UcChartXYStackedVerticalViewModel UcChartXYBarEntertainVM {
            get { return _UcChartXYBarEntertainVM; }
            set { Set(() => UcChartXYBarEntertainVM, ref _UcChartXYBarEntertainVM, value); }
        }

        private UcChartXYStackedVerticalViewModel _UcChartXYBarMeetingVM;
        public UcChartXYStackedVerticalViewModel UcChartXYBarMeetingVM {
            get { return _UcChartXYBarMeetingVM; }
            set { Set(() => UcChartXYBarMeetingVM, ref _UcChartXYBarMeetingVM, value); }
        }

        private UcChartPieViewModel _UcChartPieSummaryVM;
        public UcChartPieViewModel UcChartPieSummaryVM {
            get {
                if (_UcChartPieSummaryVM == null) {
                    _UcChartPieSummaryVM = new UcChartPieViewModel() {
                        ChartTitle = Lang.txtNotStandardContact + Lang.txtSituation,
                        ColorOptList = MDChartLocationColorOptLst.OptionsColor,
                        // ChartWidth = 470,
                        // ChartHeight = 470,
                        ChartSweepDirection = System.Windows.Media.SweepDirection.Counterclockwise
                    };
                }
                return _UcChartPieSummaryVM;
            }
        }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.UCMDCHARTNOTSTANDARD;
            LoadRegisterData();
            base.Set_ViewModel();
        }

        public void LoadData(List<GetMD_AgentDataAnalysis_V2_Manage_ContactResult> pList = null) {
            IsBusy = true;

            DataList = new List<GetMD_AgentDataAnalysis_V2_Manage_ContactResult>();
            DataList = pList;

            ResultList = new List<GetMD_AgentDataAnalysisV2Result>();

            string _agentListStrY = string.Empty;
            List<string> _agentListY = new List<string>();
            string _agentListStrN = string.Empty;
            List<string> _agentListN = new List<string>();

            decimal totAgentCnt = 0;

            decimal _tolY = 0;
            decimal _tolN = 0;

            try {
                if (DataList.Count > 0) {
                    _agentListStrY = pList.Where(s => s.wHasContact == "Y").Select(s => s.wGroupAgentList).Aggregate((current, next) => current + "," + next) ?? string.Empty;
                    _agentListY = _agentListStrY.Split(',').Distinct().ToList();
                    _tolY = _agentListY.Count();
                    _agentListStrY = string.Join(",", _agentListY).Trim(',');

                    _agentListStrN = pList.Where(s => s.wHasContact == "N").Select(s => s.wGroupAgentList).Aggregate((current, next) => current + "," + next) ?? string.Empty;
                    _agentListN = _agentListStrN.Split(',').Distinct().ToList();
                    _tolN = _agentListN.Count();
                    _agentListStrN = string.Join(",", _agentListN).Trim(',');

                    totAgentCnt = _tolY + _tolN;

                    ResultList.Add(new GetMD_AgentDataAnalysisV2Result() {
                        wGroupType = MDChartGroupType.NotStandardContactSummary.ToString(),
                        wGroupCode = "Y",
                        wGroupName = Lang.global_txtComplete,
                        wGroupAmtHKD = 0,
                        wGroupAgentCnt = Convert.ToInt32(_tolY),
                        wGroupPercent = Math.Round((_tolY / totAgentCnt) * 100, 2),
                        wGroupAgentList = _agentListStrY

                    });

                    ResultList.Add(new GetMD_AgentDataAnalysisV2Result() {
                        wGroupType = MDChartGroupType.NotStandardContactSummary.ToString(),
                        wGroupCode = "N",
                        wGroupName = Lang.txtInComplete,
                        wGroupAmtHKD = 0,
                        wGroupAgentCnt = Convert.ToInt32(_tolN),
                        wGroupPercent = Math.Round((_tolN / totAgentCnt) * 100, 2),
                        wGroupAgentList = _agentListStrN

                    });
                }


                LoadChartPieData(ResultList, MDChartGroupType.NotStandardContactSummary);
                LoadDetail("NotStandardContactSummaryN");
            } catch (System.Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {
                IsBusy = false;
            }
        }


        private void LoadChartPieData(List<GetMD_AgentDataAnalysisV2Result> pList, MDChartGroupType pMDContactType = MDChartGroupType.NotStandardContact, string pDetailTitle = "") {
            if (pList != null) {
                if (pMDContactType == MDChartGroupType.NotStandardContactSummary) {
                    List<ChartPieModel> _SummaryDataList = ChartDbUtil.GetChartPieDataList(pList.Where(m => m.wGroupType == pMDContactType.ToString()).ToList(), pMDContactType, MDChartGroupPercentBy.GroupAgentCnt, true);
                    UcChartPieSummaryVM.PieDataList = _SummaryDataList;
                }
            }
        }

        private void LoadChartXYBarData(List<GetMD_AgentDataAnalysisV2Result> pList, MDChartGroupType pMDContactType = MDChartGroupType.NotStandardContact, string pDetailTitle = "") {
            if (pList != null) {
                UcChartXYBarMeetingVM = new UcChartXYStackedVerticalViewModel() {
                    ChartTitle = pDetailTitle + Lang.txtMeetingType,
                    ColorOptList = MDChartTeamAnalysisColorOptLst.OptionsDatingColor,
                    ChartWidth = 1000,
                    ChartHeight = 450,
                    AxisXTitle = "(" + Lang.txtDiningType + ")",
                    AxisYTitle = "(" + "戶口數" + ")",
                    TotalMargin = new System.Windows.Thickness(0, 48, 0, 0)
                };
                List<ChartXYBarModel> _MeetingDataList = ChartDbUtil.GetXYBarDataList(pList.Where(m => m.wGroupType == MDChartGroupType.NotStandardContact_MEETING.ToString()).ToList(), MDChartGroupType.NotStandardContact_MEETING);
                UcChartXYBarMeetingVM.BarDataList = _MeetingDataList;

                UcChartXYBarEntertainVM = new UcChartXYStackedVerticalViewModel() {
                    ChartTitle = pDetailTitle + Lang.txtEntertainType,
                    ColorOptList = MDChartTeamAnalysisColorOptLst.OptionsDiningColor,
                    ChartWidth = 1000,
                    ChartHeight = 450,
                    AxisXTitle = "(" + Lang.txtDiningType + ")",
                    AxisYTitle = "(" + "戶口數" + ")",
                    TotalMargin = new System.Windows.Thickness(0, 48, 0, 0)
                };
                List<ChartXYBarModel> _DinnerDataList = ChartDbUtil.GetXYBarDataList(pList.Where(m => m.wGroupType == MDChartGroupType.NotStandardContact_ENTERTAIN.ToString()).ToList(), MDChartGroupType.NotStandardContact_ENTERTAIN);
                UcChartXYBarEntertainVM.BarDataList = _DinnerDataList;
            }
        }

        private void LoadRegisterData() {
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Unregister<ChartDisplayModelMessage>(this, OnCreatePageFromChart);
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Register<ChartDisplayModelMessage>(this, OnCreatePageFromChart);
        }

        private void OnCreatePageFromChart(ChartDisplayModelMessage _message) {
            LoadDetail(_message.wGroupTypeCode);
        }

        private void LoadDetail(string pType) {
            if ((DataList == null || DataList.Count() <= 0) || !pType.Contains("NotStandardContactSummary"))
                return;

            ResultList = new List<GetMD_AgentDataAnalysisV2Result>();

            VisDetail = true;
            if (_UcChartXYBarEntertainVM != null) {
                _UcChartXYBarEntertainVM.Cleanup();
            }
            if (_UcChartXYBarMeetingVM != null) {
                _UcChartXYBarMeetingVM.Cleanup();
            }

            string _title = string.Empty;
            string _Type = string.Empty;

            try {

                switch (pType) {
                    case "NotStandardContactSummaryY":
                        _title = Lang.global_txtComplete;
                        _Type = "Y";
                        break;
                    case "NotStandardContactSummaryN":
                        _title = Lang.txtInComplete;
                        _Type = "N";
                        break;
                }

                var _tmpLst = DataList.Where(m => m.wHasContact == _Type).ToList();

                foreach (var item in _tmpLst) {
                    ResultList.Add(new GetMD_AgentDataAnalysisV2Result() {
                        wGroupType = MDChartGroupType.NotStandardContact.ToString() + "_" + item.wType,
                        wGroupCode = item.wCategory,
                        wGroupName = item.wCategoryName,
                        wGroupAmtHKD = 0,
                        wGroupAgentCnt = item.wGroupAgentCnt.Value,
                        wGroupPercent = Math.Round((Convert.ToDecimal(item.wGroupAgentCnt.Value) / Convert.ToDecimal(_tmpLst.Where(m => m.wType == item.wType).Sum(s => s.wGroupAgentCnt).Value)) * 100, 2),
                        wGroupAgentList = item.wGroupAgentList
                    });
                }

                LoadChartXYBarData(ResultList, MDChartGroupType.NotStandardContact, _title);

            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }
    }
}
