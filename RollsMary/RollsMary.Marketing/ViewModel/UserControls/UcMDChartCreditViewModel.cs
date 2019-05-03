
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
    public class UcMDChartCreditViewModel : ViewModelBase {

        public override void Cleanup() {

            //if (_UcChartPieLocationDetailVM != null) {
            //    _UcChartPieLocationDetailVM.Cleanup();
            //}

            if (_UcChartPieCreditVM != null) {
                _UcChartPieCreditVM.Cleanup();
            }

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcMDChartLocationViewModel>(TypeKey);
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Unregister<ChartDisplayModelMessage>(this);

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

        //private UcChartPieViewModel _UcChartPieLocationDetailVM;
        //public UcChartPieViewModel UcChartPieLocationDetailVM {
        //    get { return _UcChartPieLocationDetailVM; }
        //    set { Set(() => UcChartPieLocationDetailVM, ref _UcChartPieLocationDetailVM, value); }
        //}

        private UcChartPieViewModel _UcChartPieCreditVM;
        public UcChartPieViewModel UcChartPieCreditVM {
            get {
                if (_UcChartPieCreditVM == null) {
                    _UcChartPieCreditVM = new UcChartPieViewModel() {
                        ChartTitle = Lang.txtNewCredit,
                        ColorOptList = MDChartCreditColorOptLst.OptionsColor,
                        // ChartWidth = 600,
                        //ChartHeight = 600,
                        ChartSweepDirection = System.Windows.Media.SweepDirection.Counterclockwise
                    };
                }
                return _UcChartPieCreditVM;
            }
        }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.UCMDCHARTCREDIT;
            //LoadRegisterData();
            base.Set_ViewModel();
        }

        public void LoadData() {
            LoadCredit();
            //Load Detail
            // if (pGroupType != MDChartGroupType.LocationSummary.ToString().ToUpper())
            //   LoadDetail(pGroupType);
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

        private async void LoadCredit() {
            if (__request == null)
                return;

            try {
                IsBusy = true;
                GetMD_AgentDataAnalysis_V2_CreditRp _u = await __repository.GetMD_AgentDataAnalysis_V2_CreditAsync(__request);
                ResultList = new List<GetMD_AgentDataAnalysisV2Result>();
                if (_u.msg == "OK" && _u.wLst != null) {
                    _u.wLst.ToList().ForEach(q => ResultList.Add(q.CastWithPropertyNames<GetMD_AgentDataAnalysisV2Result>()));
                    LoadChartPieData(ResultList, MDChartGroupType.New_Credit);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + _u.msg);
                }
            } catch (System.Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadChartPieData(List<GetMD_AgentDataAnalysisV2Result> pList, MDChartGroupType pCreditType = MDChartGroupType.New_Credit, string pDetailTitle = "") {
            if (pList != null) {

                //1 地區-> 本月開工地區分佈
                List<ChartPieModel> _CreditDataList = ChartDbUtil.GetChartPieDataList(pList, pCreditType, MDChartGroupPercentBy.GroupAgentCnt, true);
                UcChartPieCreditVM.PieDataList = _CreditDataList;

            }
        }

        //private void LoadRegisterData() {
        //    GalaSoft.MvvmLight.Messaging.Messenger.Default.Unregister<ChartDisplayModelMessage>(this, OnCreatePageFromChart);
        //    GalaSoft.MvvmLight.Messaging.Messenger.Default.Register<ChartDisplayModelMessage>(this, OnCreatePageFromChart);
        //}

        //private void OnCreatePageFromChart(ChartDisplayModelMessage _message) {
        //    LoadDetail(_message.wGroupTypeCode);
        //}

        //private void LoadDetail(string pType) {
        //    if (ResultList == null || ResultList.Count() <= 0)
        //        return;

        //    VisDetail = true;
        //    if (_UcChartPieLocationDetailVM != null) {
        //        _UcChartPieLocationDetailVM.Cleanup();
        //    }

        //    switch ((MDChartGroupType)Enum.Parse(typeof(MDChartGroupType), pType)) {
        //        case MDChartGroupType.LocationMacau:
        //            LoadChartPieData(ResultList.Where(p => p.wGroupCode.Contains(MDChartLocationSummaryType.Macau.ToString())).ToList(), MDChartGroupType.LocationMacau, Lang.txtMacau);
        //            break;
        //        case MDChartGroupType.LocationPhilippines:
        //            LoadChartPieData(ResultList.Where(p => p.wGroupCode.Contains(MDChartLocationSummaryType.Philippines.ToString())).ToList(), MDChartGroupType.LocationPhilippines, Lang.txtPhilippines);
        //            break;
        //        case MDChartGroupType.LocationKorea:
        //            LoadChartPieData(ResultList.Where(p => p.wGroupCode.Contains(MDChartLocationSummaryType.Korea.ToString())).ToList(), MDChartGroupType.LocationKorea, Lang.txtKorea);
        //            break;
        //        case MDChartGroupType.LocationAustralia:
        //            LoadChartPieData(ResultList.Where(p => p.wGroupCode.Contains(MDChartLocationSummaryType.Australia.ToString())).ToList(), MDChartGroupType.LocationAustralia, Lang.txtAustralia);
        //            break;
        //        case MDChartGroupType.LocationVietnam:
        //            LoadChartPieData(ResultList.Where(p => p.wGroupCode.Contains(MDChartLocationSummaryType.Vietnam.ToString())).ToList(), MDChartGroupType.LocationVietnam, Lang.txtVietnam);
        //            break;
        //        case MDChartGroupType.LocationCambodia:
        //            LoadChartPieData(ResultList.Where(p => p.wGroupCode.Contains(MDChartLocationSummaryType.Cambodia.ToString())).ToList(), MDChartGroupType.LocationCambodia, Lang.txtCambodia);
        //            break;
        //        case MDChartGroupType.LocationForeign:
        //            LoadChartPieData(ResultList.Where(p => p.wGroupCode.Contains(MDChartLocationSummaryType.Foreign.ToString())).ToList(), MDChartGroupType.LocationForeign, Lang.txtForeign);
        //            break;
        //    }
        //}
    }
}
