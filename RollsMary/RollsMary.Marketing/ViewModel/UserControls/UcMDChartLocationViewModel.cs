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
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;

namespace RollsMary.Marketing.ViewModel.UserControls {
    public class UcMDChartLocationViewModel : ViewModelBase {

        public override void Cleanup() {

            if (_UcChartPieLocationDetailVM != null) {
                _UcChartPieLocationDetailVM.Cleanup();
            }

            if (_UcChartPieLocationSummaryVM != null) {
                _UcChartPieLocationSummaryVM.Cleanup();
            }

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcMDChartLocationViewModel>(TypeKey);
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Unregister<ChartDisplayModelMessage>(this, OnCreatePageFromChart);

            base.Cleanup();
        }

        private MarketingRepository __repository = new MarketingRepository();

        private GetMD_AgentDataAnalysis_V2Rt __request;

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

        private UcChartPieViewModel _UcChartPieLocationDetailVM;
        public UcChartPieViewModel UcChartPieLocationDetailVM {
            get { return _UcChartPieLocationDetailVM; }
            set { Set(() => UcChartPieLocationDetailVM, ref _UcChartPieLocationDetailVM, value); }
        }

        private UcChartPieViewModel _UcChartPieLocationSummaryVM;
        public UcChartPieViewModel UcChartPieLocationSummaryVM {
            get {
                if (_UcChartPieLocationSummaryVM == null) {
                    _UcChartPieLocationSummaryVM = new UcChartPieViewModel() {
                        ChartTitle = Lang.txtLocation,
                        ColorOptList = MDChartLocationColorOptLst.OptionsColor,
                       // ChartWidth = 470,
                       // ChartHeight = 470,
                        ChartSweepDirection = System.Windows.Media.SweepDirection.Counterclockwise
                    };
                }
                return _UcChartPieLocationSummaryVM;
            }
        }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.UCMDCHARTLOCATION;
            LoadRegisterData();
            base.Set_ViewModel();
        }

        public async Task LoadData(string pGroupType, List<string> agentList = null) {
            await LoadLocation();
            //Load Detail
            if (pGroupType != MDChartGroupType.LocationSummary.ToString().ToUpper()) {
                LoadDetail(pGroupType);
                UcChartPieLocationSummaryVM.ViewPieCommand.Execute(UcChartPieLocationSummaryVM.PieDataList?.Where(x => x.wGroupTypeCode == pGroupType).Select(x => x.wGroupDisplay).FirstOrDefault());
            }
        }

        public async Task<string> LoadDataAsync(string pGroupType, List<string> agentList = null) {
            string result = "";
            await LoadLocation();
            if (agentList != null) {
                UcChartPieLocationSummaryVM.PieDataList.ForEach(x => agentList.AddRange(x.wGroupAgentList.Split(',').ToList()));
                agentList = agentList.Distinct().ToList();
                foreach (var item in agentList) {
                    if (!string.IsNullOrEmpty(result))
                        result += ",";
                    result += item;
                }
            }
            return result;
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

        private async Task LoadLocation() {
            if (__request == null)
                return;

            try {
                IsBusy = true;
                GetMD_AgentDataAnalysis_V2_LocationRp _u = await __repository.GetMD_AgentDataAnalysis_V2_LocationAsync(__request);
                ResultList = new List<GetMD_AgentDataAnalysisV2Result>();
                if (_u.msg == "OK" && _u.wLst != null && _u.wLst.Count() > 0) {
                    _u.wLst.ToList().ForEach(q => ResultList.Add(q.CastWithPropertyNames<GetMD_AgentDataAnalysisV2Result>()));

                } else {
                    ShowMessage(DialogType.Caution, Lang.txtNoData);
                }

                LoadChartPieData(ResultList, MDChartGroupType.LocationSummary);
            } catch (System.Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadChartPieData(List<GetMD_AgentDataAnalysisV2Result> pList, MDChartGroupType pLocationType = MDChartGroupType.LocationSummary, string pDetailTitle = "") {
            if (pList != null) {
                if (pLocationType == MDChartGroupType.LocationSummary) {
                    //1 地區-> 本月開工地區分佈
                    List<ChartPieModel> _LocationSummaryDataList = ChartDbUtil.GetChartPieDataList(pList, pLocationType, MDChartGroupPercentBy.GroupAgentCnt, true);
                    UcChartPieLocationSummaryVM.PieDataList = _LocationSummaryDataList;
                } else {
                    //2 澳門/菲律賓/韓國/澳洲/越南/海外開工概況
                    UcChartPieLocationDetailVM = new UcChartPieViewModel() {
                        ChartTitle = pDetailTitle + Lang.txtWorkingStatus,
                        ColorOptList = MDChartLocationColorOptLst.OptionsColor2,
                        ChartWidth = 430,
                        ChartHeight = 430,
                        ChartSweepDirection = System.Windows.Media.SweepDirection.Counterclockwise
                    };
                    List<ChartPieModel> _LocationDetailDataList = ChartDbUtil.GetChartPieDataList(pList, pLocationType, MDChartGroupPercentBy.GroupAgentCnt, true);
                    UcChartPieLocationDetailVM.PieDataList = _LocationDetailDataList;
                }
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
            if (ResultList == null || ResultList.Count() <= 0)
                return;
            if (!ResultList.Where(p => p.wGroupCode == pType).Any())
                return;

            VisDetail = true;
            if (_UcChartPieLocationDetailVM != null) {
                _UcChartPieLocationDetailVM.Cleanup();
            }

            try {

                switch ((MDChartGroupType)Enum.Parse(typeof(MDChartGroupType), pType)) {
                    case MDChartGroupType.LocationMacau:
                        LoadChartPieData(ResultList.Where(p => p.wGroupCode.Contains(MDChartLocationSummaryType.Macau.ToString())).ToList(), MDChartGroupType.LocationMacau, Lang.txtMacau);
                        break;
                    case MDChartGroupType.LocationPhilippines:
                        LoadChartPieData(ResultList.Where(p => p.wGroupCode.Contains(MDChartLocationSummaryType.Philippines.ToString())).ToList(), MDChartGroupType.LocationPhilippines, Lang.txtPhilippines);
                        break;
                    case MDChartGroupType.LocationKorea:
                        LoadChartPieData(ResultList.Where(p => p.wGroupCode.Contains(MDChartLocationSummaryType.Korea.ToString())).ToList(), MDChartGroupType.LocationKorea, Lang.txtKorea);
                        break;
                    case MDChartGroupType.LocationAustralia:
                        LoadChartPieData(ResultList.Where(p => p.wGroupCode.Contains(MDChartLocationSummaryType.Australia.ToString())).ToList(), MDChartGroupType.LocationAustralia, Lang.txtAustralia);
                        break;
                    case MDChartGroupType.LocationVietnam:
                        LoadChartPieData(ResultList.Where(p => p.wGroupCode.Contains(MDChartLocationSummaryType.Vietnam.ToString())).ToList(), MDChartGroupType.LocationVietnam, Lang.txtVietnam);
                        break;
                    case MDChartGroupType.LocationCambodia:
                        LoadChartPieData(ResultList.Where(p => p.wGroupCode.Contains(MDChartLocationSummaryType.Cambodia.ToString())).ToList(), MDChartGroupType.LocationCambodia, Lang.txtCambodia);
                        break;
                    case MDChartGroupType.LocationForeign:
                        LoadChartPieData(ResultList.Where(p => p.wGroupCode.Contains(MDChartLocationSummaryType.Foreign.ToString())).ToList(), MDChartGroupType.LocationForeign, Lang.txtForeign);
                        break;
                }
            } catch (Exception ex) {

            }
        }
    }
}
