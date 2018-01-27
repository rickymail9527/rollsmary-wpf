using RollsMary.Base.Model.Messages;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls.Chart;
using RollsMary.Marketing.Helpers;
using RollsMary.Marketing.MarketingService;
using RollsMary.Marketing.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst.Marketing;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Marketing.ViewModel.UserControls {
    public class UcMDChartDatingViewModel : ViewModelBase {

        public override void Cleanup() {
            if (_UcChartXYBarDatingTypeOverviewVM != null) {
                _UcChartXYBarDatingTypeOverviewVM.Cleanup();
            }
            if (_UcChartPieDatingTypeVM != null) {
                _UcChartPieDatingTypeVM.Cleanup();
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcMDChartDatingViewModel>(TypeKey);
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Unregister<ChartDisplayModelMessage>(this, OnCreatePageFromChart);
        }

        private IMarketingRepository __repository = new MarketingRepository();
        private GetMD_AgentDataAnalysis_V2Rt __request;

        private List<GetMD_AgentDataAnalysis_V2_Manage_MeetingResult> __DatingDataLst;
        public List<GetMD_AgentDataAnalysis_V2_Manage_MeetingResult> DatingDataLst {
            get { return __DatingDataLst; }
            set { Set(() => DatingDataLst, ref __DatingDataLst, value); }
        }

        private UcChartXYStackedVerticalViewModel _UcChartXYBarDatingTypeOverviewVM;
        public UcChartXYStackedVerticalViewModel UcChartXYBarDatingTypeOverviewVM {
            get {
                if (_UcChartXYBarDatingTypeOverviewVM == null) {

                    _UcChartXYBarDatingTypeOverviewVM = new UcChartXYStackedVerticalViewModel() {
                        ChartTitle = Lang.txtDatingTypeOverview,
                        ColorOptList = MDChartTeamAnalysisColorOptLst.OptionsLocationColor,
                        AxisYTitle = "(" + Lang.txtDatingType + ")",
                        AxisXTitle = "(" + "位" + ")",
                        TotalMargin = new System.Windows.Thickness(0, 48, 0, 0)
                    };
                }
                return _UcChartXYBarDatingTypeOverviewVM;
            }
        }


        private UcChartPieViewModel _UcChartPieDatingTypeVM;
        public UcChartPieViewModel UcChartPieDatingTypeVM {
            get {
                if (_UcChartPieDatingTypeVM == null) {
                    _UcChartPieDatingTypeVM = new UcChartPieViewModel() {
                        ChartTitle = Lang.txtDatingType,
                        ColorOptList = MDChartTeamAnalysisColorOptLst.OptionsLocationColor,
                        ChartWidth = 430,
                        ChartHeight = 430,
                        ChartSweepDirection = System.Windows.Media.SweepDirection.Counterclockwise
                    };
                }
                return _UcChartPieDatingTypeVM;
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
                GetMD_AgentDataAnalysis_V2_Manage_MeetingRp _u = await __repository.GetMD_AgentDataAnalysis_V2_Manage_MeetingAsync(__request);
                if (_u.msg == "OK" && _u.wLst != null) {
                    DatingDataLst = _u.wLst.ToList();

                    UcChartXYBarDatingTypeOverviewVM.BarDataList = ChartDbUtil.GetXYBarDataList(DatingDataLst, MDChartGroupType.Dating);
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
