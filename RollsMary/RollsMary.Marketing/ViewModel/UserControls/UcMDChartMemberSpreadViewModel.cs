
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
using System.Collections.Generic;
using System.Linq;
using System.Windows.Media;

namespace RollsMary.Marketing.ViewModel.UserControls {
    public class UcMDChartMemberSpreadViewModel : ViewModelBase {
        public override void Cleanup() {
            if (_UcChartXYBarAccountStructureVM != null) {
                _UcChartXYBarAccountStructureVM.Cleanup();
            }

            if (_UcChartPieAgentChangeVM != null) {
                _UcChartPieAgentChangeVM.Cleanup();
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcMDChartMemberSpreadViewModel>(TypeKey);
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Unregister<ChartDisplayModelMessage>(this, OnCreatePageFromChart);
        }

        private MarketingRepository __repository = new MarketingRepository();

        private GetMD_AgentDataAnalysis_V2Rt __request;


        private List<GetMD_AgentDataAnalysisV2Result> __PieChartList;
        public List<GetMD_AgentDataAnalysisV2Result> PieChartList {
            get { return __PieChartList; }
            set { Set(() => PieChartList, ref __PieChartList, value); }
        }

        private List<GetMD_AgentDataAnalysisV2Result> __BarChartList;
        public List<GetMD_AgentDataAnalysisV2Result> BarChartList {
            get { return __BarChartList; }
            set { Set(() => BarChartList, ref __BarChartList, value); }
        }

        private List<GetMD_AgentDataAnalysis_V2_Manage_AccountStructureResult> __ManageAccountLst;
        public List<GetMD_AgentDataAnalysis_V2_Manage_AccountStructureResult> ManageAccountLst {
            get { return __ManageAccountLst; }
            set { Set(() => ManageAccountLst, ref __ManageAccountLst, value); }
        }



        //LoadedLst
        //FilterLst


        private UcChartXYStackedBarV2ViewModel _UcChartXYBarAccountStructureVM;
        public UcChartXYStackedBarV2ViewModel UcChartXYBarAccountStructureVM {
            get {
                if (_UcChartXYBarAccountStructureVM == null) {

                    List<Share.Models.Option> _color = new List<Share.Models.Option>();
                    _color.Add(new Share.Models.Option {
                        Key = "1",
                        Title = "#2ca4de",
                        Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#2ca4de"))
                    });

                    _UcChartXYBarAccountStructureVM = new UcChartXYStackedBarV2ViewModel() {
                        ChartTitle = Lang.txtMemberAccountSpread,
                        ColorOptList = _color,
                        AxisYTitle = "(" + Lang.global_txtYearMth + ")",
                        AxisXTitle = "(" + "%" + ")",
                        TotalMargin = new System.Windows.Thickness(0, 48, 0, 0),
                        //ChartHeight = 500,
                        ChartWidth = 520,
                        HorizontalBar = false,
                        IsShowLegend = false,
                        ConstantLineValue = 98,
                        ConstantLineText = "98%"


                    };
                }
                return _UcChartXYBarAccountStructureVM;
            }
        }


        private UcChartPieViewModel _UcChartPieAgentChangeVM;
        public UcChartPieViewModel UcChartPieAgentChangeVM {
            get {
                if (_UcChartPieAgentChangeVM == null) {
                    _UcChartPieAgentChangeVM = new UcChartPieViewModel() {
                        ChartTitle = Lang.txtMemberAccountStructureSpread,
                        ColorOptList = MDChartTeamAnalysisColorOptLst.OptionsLocationColor,
                        ChartWidth = 430,
                        ChartHeight = 430,
                        ChartSweepDirection = System.Windows.Media.SweepDirection.Counterclockwise
                    };
                }
                return _UcChartPieAgentChangeVM;
            }
        }



        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.UCMDCHARTNOOFDAYS;
            LoadRegisterData();
            base.Set_ViewModel();
        }

        public void LoadData() {
            LoadAgentSpread();
        }

        public void SetRequest(long pUsrRid, string pYearMth, string pLineGrp, string pRole, long pTeamID) {
            __request = new GetMD_AgentDataAnalysis_V2Rt() {
                pUsrRid = pUsrRid,
                pYearMonth = pYearMth,
                pLineGrp = pLineGrp,
                pRole = pRole,
                pTeamRID = pTeamID


            };
        }

        private async void LoadAgentSpread() {
            if (__request == null)
                return;

            try {
                IsBusy = true;
                PieChartList = new List<GetMD_AgentDataAnalysisV2Result>();

                GetMD_AgentDataAnalysis_V2_Manage_AccountStructureRp _u = await __repository.GetMD_AgentDataAnalysis_V2_Manage_AccountStructureAsync(__request);

                if (_u.msg == "OK" && _u.wLst != null) {
                    ManageAccountLst = _u.wLst.ToList();
                    LoadBarCharList(ManageAccountLst);
                    LoadPieCharList(ManageAccountLst);

                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + _u.msg);
                }
            } catch (System.Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadBarCharList(List<GetMD_AgentDataAnalysis_V2_Manage_AccountStructureResult> pList) {
            List<GetMD_AgentDataAnalysisV2Result> _rtn = new List<GetMD_AgentDataAnalysisV2Result>();



            var _list = from p in pList
                        group p by new { p.wSecondGroupCode, p.wSecondGroupName } into g
                        select new {
                            wUsrId = g.Key.wSecondGroupCode,
                            wUsrName = g.Key.wSecondGroupName,
                            wAgentCnt = g.Sum(x => x.wGroupAgentCnt)

                        };

            int _TotalAgentCnt = _list.Sum(x => x.wAgentCnt) ?? 0;
            int _TotaTeamCnt = _list.Count();

            foreach (var item in _list) {

                _rtn.Add(new GetMD_AgentDataAnalysisV2Result() {
                    wGroupCode = item.wUsrId,
                    wGroupName = item.wUsrName,
                    wGroupAgentCnt = item.wAgentCnt,
                    wGroupType = "MemberSpread",


                });
            }

            UcChartXYBarAccountStructureVM.BarDataList = ChartDbUtil.GetXYBarDataList(_rtn, MDChartGroupType.MemberSpread);
            UcChartXYBarAccountStructureVM.HorizontalBar = false;
            UcChartXYBarAccountStructureVM.ConstantLineValue = (_TotalAgentCnt / _TotaTeamCnt);




        }

        private void LoadPieCharList(List<GetMD_AgentDataAnalysis_V2_Manage_AccountStructureResult> pManageAccountLst) {
            List<GetMD_AgentDataAnalysisV2Result> _rtn = new List<GetMD_AgentDataAnalysisV2Result>();
            int _TotalCnt = 0;

            PieChartList = new List<GetMD_AgentDataAnalysisV2Result>();
            _TotalCnt = pManageAccountLst.Sum(x => x.wGroupAgentCnt) ?? 0;

            var wFirstGroupCodeLst = ManageAccountLst.Select(x => x.wFirstGroupCode).Distinct();


            foreach (var item in wFirstGroupCodeLst) {
                _rtn.Add(new GetMD_AgentDataAnalysisV2Result() {
                    wGroupType = "MemberSpread",
                    wGroupCode = ManageAccountLst.Where(x => x.wFirstGroupCode == item).FirstOrDefault().wSecondGroupCode,
                    wGroupName = ManageAccountLst.Where(x => x.wFirstGroupCode == item).FirstOrDefault().wFirstGroupName,
                    wGroupAgentCnt = ManageAccountLst.Where(x => x.wFirstGroupCode == item).Sum(x => x.wGroupAgentCnt) ?? 0,
                    wGroupPercent = _TotalCnt > 0 ? ((ManageAccountLst.Where(x => x.wFirstGroupCode == item).Sum(x => x.wGroupAgentCnt) ?? 0) / _TotalCnt * 100) : 0

                });
            }





            PieChartList = _rtn;
            List<ChartPieModel> _DataList = ChartDbUtil.GetChartPieDataList(_rtn, MDChartGroupType.MemberSpread, MDChartGroupPercentBy.GroupAgentCnt, true);
            UcChartPieAgentChangeVM.PieDataList = _DataList;



        }


        private void LoadRegisterData() {
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Unregister<ChartDisplayModelMessage>(this, OnCreatePageFromChart);
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Register<ChartDisplayModelMessage>(this, OnCreatePageFromChart);
        }

        private void OnCreatePageFromChart(ChartDisplayModelMessage _message) {
            int a = 0;
            if (this.ManageAccountLst != null && ManageAccountLst.Count > 0 && int.TryParse(_message.wGroupTypeCode, out a))
                LoadPieCharList(ManageAccountLst.Where(x => x.wSecondGroupCode == _message.wGroupTypeCode).ToList());
        }



    }
}

