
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
    public class UcMDChartProductViewModel : ViewModelBase {

        public override void Cleanup() {

            if (_UcChartPieProductVM != null) {
                _UcChartPieProductVM.Cleanup();
            }

            if (_UcChartPieProductVM != null) {
                _UcChartPieProductVM.Cleanup();
            }

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcMDChartProductViewModel>(TypeKey);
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


        private UcChartPieViewModel _UcChartPieProductVM;
        public UcChartPieViewModel UcChartPieProductVM {
            get {
                if (_UcChartPieProductVM == null) {
                    _UcChartPieProductVM = new UcChartPieViewModel() {
                        ChartTitle = Lang.txtProductSpread,
                        ColorOptList = MDChartProductColorOptLst.OptionsColor,
                       // ChartWidth = 470,
                      //  ChartHeight = 470,
                        ChartSweepDirection = System.Windows.Media.SweepDirection.Counterclockwise
                    };
                }
                return _UcChartPieProductVM;
            }
        }

        private UcChartPieViewModel _UcChartPieProductDtlVM;
        public UcChartPieViewModel UcChartPieProductDtlVM {
            get { return _UcChartPieProductDtlVM; }
            set { Set(() => UcChartPieProductDtlVM, ref _UcChartPieProductDtlVM, value); }
        }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.UCMDCHARTPRODUCT;
            LoadRegisterData();
            base.Set_ViewModel();
        }

        public async Task LoadData(string pGroupType) {
            await LoadProduct();
            //Load Detail
            if (pGroupType != "PRODUCT") {
                LoadDetail(pGroupType);
                UcChartPieProductVM.ViewPieCommand.Execute(UcChartPieProductVM.PieDataList?.Where(x => x.wGroupTypeCode == pGroupType).Select(x => x.wGroupDisplay).FirstOrDefault());
            }
        }

        public void SetRequest(long pUsrRid, string pYearMth, string pLineGrp, string pRole, long pTeamRID) {
            __request = new GetMD_AgentDataAnalysis_V2Rt() {
                pUsrRid = pUsrRid,
                pYearMonth = pYearMth,
                pLineGrp = pLineGrp,
                pRole = pRole,
                pTeamRID = pTeamRID
                //pUsrRid = 1000000124,
                //pYearMonth = "201510",
                //pLineGrp = pLineGrp,
                //pRole = "LEADER",
                //pTeamRID = 99000000010023
            };
        }

        private async Task LoadProduct() {
            if (__request == null)
                return;

            try {
                IsBusy = true;
                GetMD_AgentDataAnalysis_V2_ProductRp _u = await __repository.GetMD_AgentDataAnalysis_V2_ProductAsync(__request);
                ResultList = new List<GetMD_AgentDataAnalysisV2Result>();
                if (_u.msg == "OK" && _u.wLst != null && _u.wLst.Count() > 0) {
                    _u.wLst.ToList().ForEach(q => ResultList.Add(q.CastWithPropertyNames<GetMD_AgentDataAnalysisV2Result>()));
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError);
                }
                LoadChartPieData(ResultList, MDChartGroupType.TotalRolling);
            } catch (System.Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadChartPieData(List<GetMD_AgentDataAnalysisV2Result> pList, MDChartGroupType pProductSpreadType = MDChartGroupType.TotalRolling, string pDetailTitle = "") {
            if (pList != null) {
                if (pProductSpreadType == MDChartGroupType.TotalRolling) {

                    List<ChartPieModel> _ProductDataList = ChartDbUtil.GetChartPieDataList(pList, pProductSpreadType, MDChartGroupPercentBy.GroupAgentCnt, true);
                    UcChartPieProductVM.PieDataList = _ProductDataList;
                } else {
                    UcChartPieProductDtlVM = new UcChartPieViewModel() {
                        ChartTitle = pDetailTitle + Lang.txtProductSpread,
                        ColorOptList = MDChartLocationColorOptLst.OptionsColor2,
                        ChartWidth = 430,
                        ChartHeight = 430,
                        ChartSweepDirection = System.Windows.Media.SweepDirection.Counterclockwise
                    };
                    List<ChartPieModel> _ProductDetailDataList = ChartDbUtil.GetChartPieDataList(pList, pProductSpreadType, MDChartGroupPercentBy.GroupAgentCnt, true);
                    UcChartPieProductDtlVM.PieDataList = _ProductDetailDataList;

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

            if (ResultList.Where(x => x.wGroupCode.Contains(pType.Replace("TotalRolling", ""))).Any()) {
                return;
            }


            VisDetail = true;
            if (UcChartPieProductDtlVM != null) {
                UcChartPieProductDtlVM.Cleanup();
            }
            try {
                //switch ((MDChartGroupType)Enum.Parse(typeof(MDChartGroupType), pType)) {
                switch (pType) {
                    // case MDChartGroupType.TotalRollingCash:
                    //   LoadChartPieData(ResultList.Where(p => p.wGroupCode.Contains(MDChartProductSpreadType.Cash.ToString())).ToList(), MDChartGroupType.TotalRollingCash, Lang.txtCash);
                    // break;
                    case "TotalRollingCNY":
                        LoadChartPieData(ResultList.Where(p => p.wGroupCode.Contains(MDChartProductSpreadType.CNY.ToString())).ToList(), MDChartGroupType.TotalRollingCNY, Lang.txtCNY);
                        break;
                    //case MDChartGroupType.TotalRollingMarker:
                    //  LoadChartPieData(ResultList.Where(p => p.wGroupCode.Contains(MDChartProductSpreadType.Marker.ToString())).ToList(), MDChartGroupType.TotalRollingMarker, Lang.txtMarker);
                    //break;
                    case "TotalRollingOperate":
                        LoadChartPieData(ResultList.Where(p => p.wGroupCode.Contains(MDChartProductSpreadType.Operate.ToString())).ToList(), MDChartGroupType.TotalRollingOperate, Lang.txtOperate);
                        break;
                    //case "TotalRollingTelebet":
                    //case "TotalRollingTel":
                        //LoadChartPieData(ResultList.Where(p => p.wGroupCode.Contains(MDChartProductSpreadType.Telebet.ToString())).ToList(), MDChartGroupType.TotalRollingTelebet, Lang.txtTelebet);
                        //break;
                    default:
                        break;

                }
            } catch (Exception ex) { }
        }
    }
}

