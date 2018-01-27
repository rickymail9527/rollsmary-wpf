using RollsMary.Base.Model.Messages;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls.Chart;
using RollsMary.Marketing.MarketingService;
using RollsMary.Marketing.Model;
using RollsMary.Marketing.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Marketing.ViewModel.UserControls {
    public class UcMDChartTeamCompareViewModel : ViewModelBase {
        public override void Cleanup() {

            if (BarChartLst != null && BarChartLst.Count > 0) {
                BarChartLst.ForEach(s => s.Cleanup());
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcMDChartIOURtnRatioViewModel>(TypeKey);
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Unregister<ChartDisplayModelMessage>(this, OnCreatePageFromChart);
        }

        private MarketingRepository __repository = new MarketingRepository();

        private GetMD_AgentDataAnalysis_V2Rt __request;



        private List<GetMD_AgentDataAnalysisV2Result> __BarChartList;
        public List<GetMD_AgentDataAnalysisV2Result> BarChartList {
            get { return __BarChartList; }
            set { Set(() => BarChartList, ref __BarChartList, value); }
        }

        private List<GetMD_AgentDataAnalysis_V2_Manage_IOURtnRatioResult> __IOURtnRatioDataLst;
        public List<GetMD_AgentDataAnalysis_V2_Manage_IOURtnRatioResult> IOURtnRatioDataLst {
            get { return __IOURtnRatioDataLst; }
            set { Set(() => IOURtnRatioDataLst, ref __IOURtnRatioDataLst, value); }
        }


        private List<UcChartXYStackedBarV2ViewModel> _BarChartLst;
        public List<UcChartXYStackedBarV2ViewModel> BarChartLst {
            get {
                if (_BarChartLst == null) {
                }
                return _BarChartLst;
            }
            set {
                Set(() => BarChartLst, ref _BarChartLst, value);
            }
        }



        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.UCMDCHARTNOOFDAYS;
            LoadRegisterData();
            base.Set_ViewModel();
        }

        public void LoadData() {
            LoadTeamCompare();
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

        private async void LoadTeamCompare() {
            if (__request == null)
                return;

            try {
                IsBusy = true;
                GetMD_AgentDataAnalysis_V2_Manage_IOURtnRatioRp _u = await __repository.GetMD_AgentDataAnalysis_V2_Manage_IOURtnRatioAsync(__request);
                //PieChartList = new List<GetMD_AgentDataAnalysisV2Result>();
                if (_u.msg == "OK" && _u.wLst != null) {
                    IOURtnRatioDataLst = _u.wLst.ToList();
                    LoadBarCharList(IOURtnRatioDataLst);

                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + _u.msg);
                }
            } catch (System.Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadBarCharList(List<GetMD_AgentDataAnalysis_V2_Manage_IOURtnRatioResult> pList) {
            List<GetMD_AgentDataAnalysisV2Result> _rtn = new List<GetMD_AgentDataAnalysisV2Result>();

            foreach (var item in pList) {
                decimal _percent = 0;
                if (item.wTtlIOU >= 0) _percent = (item.wTtlRTN.Value / item.wTtlIOU.Value) * 100;
                _rtn.Add(new GetMD_AgentDataAnalysisV2Result() {
                    wGroupCode = item.wYearMth,
                    wGroupName = item.wYearMth.Substring(0, 4) + "-" + item.wYearMth.Substring(4, 2),
                    wGroupAmtHKD = _percent,
                    wGroupType = "IOURtnRatio"
                });
            }

            //UcChartXYBarIOURtnRatioVM.BarDataList = ChartDbUtil.GetXYBarDataList(_rtn, MDChartGroupType.IOURtnRatio);
            //UcChartXYBarIOURtnRatioVM.HorizontalBar = false;




        }



        private void LoadRegisterData() {
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Unregister<ChartDisplayModelMessage>(this, OnCreatePageFromChart);
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Register<ChartDisplayModelMessage>(this, OnCreatePageFromChart);
        }

        private void OnCreatePageFromChart(ChartDisplayModelMessage _message) {
            //int a = 0;
            //if (this.IOURtnRatioDataLst != null && IOURtnRatioDataLst.Count > 0 && int.TryParse(_message.wGroupTypeCode, out a))
            //  LoadPieCharList(IOURtnRatioDataLst.Where(x => x.wYearMth == _message.wGroupTypeCode).FirstOrDefault());
        }



    }
}
