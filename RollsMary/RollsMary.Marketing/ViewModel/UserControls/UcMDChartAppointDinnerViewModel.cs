using RollsMary.Base.Model.Messages;
using RollsMary.Base.View.UserControls.Chart;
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
    public class UcMDChartAppointDinnerViewModel : ViewModelBase {

        public override void Cleanup() {

            if (UcChartPieViewModel_AppointDinnerVM != null) {
                UcChartPieViewModel_AppointDinnerVM.Cleanup();
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcMDChartAppointDinnerViewModel>(TypeKey);
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Unregister<ChartDisplayModelMessage>(this, OnCreatePageFromChart);
        }

        private MarketingRepository __repository = new MarketingRepository();
        private bool __visActive = true;
        private GetMD_AgentDataAnalysis_V2_MarkerCommRt __request;

        public bool VisActive {
            get { return __visActive; }
            set { Set(() => VisActive, ref __visActive, value); }
        }

        private bool __visInactive = false;
        public bool VisInactive {
            get { return __visInactive; }
            set { Set(() => VisInactive, ref __visInactive, value); }
        }

        private List<GetMD_AgentDataAnalysis_V2_AppointDinnerResult> __resultList;
        public List<GetMD_AgentDataAnalysis_V2_AppointDinnerResult> ResultList {
            get { return __resultList; }
            set { Set(() => ResultList, ref __resultList, value); }
        }


        private UcChartPieViewModel _UcChartPieViewModel_AppointDinnerVM;
        public UcChartPieViewModel UcChartPieViewModel_AppointDinnerVM {
            get {
                if (_UcChartPieViewModel_AppointDinnerVM == null) {
                    _UcChartPieViewModel_AppointDinnerVM = new UcChartPieViewModel() {
                        ChartTitle = Lang.txtAppointDinnerOverview,
                        ChartHeight = 400,
                        ChartWidth = 500,
                        ChartRotation = 45,
                        ColorOptList = MDChartAccountStructureV2ColorOptLst.OptionFinishUnFinish,
                        ChartSweepDirection = System.Windows.Media.SweepDirection.Counterclockwise

                    };
                }
                return _UcChartPieViewModel_AppointDinnerVM;
            }
        }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.UCMDCHARTAPPOINTDINNER;
            LoadRegisterData();
            base.Set_ViewModel();
        }

        private void LoadRegisterData() {
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Unregister<ChartDisplayModelMessage>(this, OnCreatePageFromChart);
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Register<ChartDisplayModelMessage>(this, OnCreatePageFromChart);
        }

        private void OnCreatePageFromChart(ChartDisplayModelMessage _message) {
  
        }

        public void LoadData(List<GetMD_AgentDataAnalysis_V2_AppointDinnerResult> pList) {
            try {
                LoadRegisterData();
                IsBusy = true;
                ResultList = new List<GetMD_AgentDataAnalysis_V2_AppointDinnerResult>();
                if (pList.Count() > 0) {
                    ResultList = pList;
                    LoadChart(ResultList);
                } else {
                    LoadChart(ResultList);
                }
            } catch (System.Exception _ex) {
               ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {
                IsBusy = false;
            }
        }

     
        public void LoadChart(List<GetMD_AgentDataAnalysis_V2_AppointDinnerResult> plist) {
            List<GetMD_AgentDataAnalysisV2Result> _rtn = new List<GetMD_AgentDataAnalysisV2Result>();
            string _agentList;

            decimal totAgentCnt = plist.Sum(s => s.wGroupAgentCnt).Value;

            foreach (var item in plist) {
                _agentList = string.Empty;

                _rtn.Add(new GetMD_AgentDataAnalysisV2Result() {
                    wGroupType = item.wGroupType,
                    wGroupCode = item.wGroupCode,
                    wGroupName = item.wGroupName,
                    wGroupAmtHKD = item.wGroupAmtHKD,
                    wGroupAgentCnt = item.wGroupAgentCnt,
                  //  wGroupPercent = totAgentCnt > 0 ? System.Math.Round((plist.Where(s => s.wFirstGroupCode == "Rolling12Mths").Sum(s => s.wGroupAgentCnt).Value / totAgentCnt) * 100, 0) : 0,
                    wGroupAgentList = item.wGroupAgentList
                });

            }
            List<ChartPieModel> _DataList = ChartDbUtil.GetChartPieDataList(_rtn, MDChartGroupType.APPOINTDINNER, MDChartGroupPercentBy.GroupAgentCnt, true);
            UcChartPieViewModel_AppointDinnerVM.PieDataList = _DataList;
        }

    }

}

